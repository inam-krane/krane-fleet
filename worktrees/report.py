#!/usr/bin/env python3
"""Read-only report of every git worktree under ~/work/krane and ~/work/krane-fleet.

  worktrees/report.py                    print the table
  worktrees/report.py --json             print the same data as JSON
  worktrees/report.py --remove           remove every worktree in the safe group
  worktrees/report.py --remove --only <repo>:<branch> [--only ...]
                                         remove only these, if they're still safe

Each worktree lands in one group:
  safe     merged or nothing unique, no local changes, every commit on GitHub: fine to delete
  look     local changes, commits not on GitHub, or an open PR with no activity for 14+ days
  in use   an active T3 thread owns it, or its open PR moved in the last 14 days
Worktrees T3 didn't make are marked "manual"; T3's cleanup never touches them.
Without --remove it changes nothing. --remove checks each worktree again first, removes only the
safe ones with a plain `git worktree remove` (which refuses unsaved changes), never touches look or
in use, keeps every branch, and skips a kai-api or core-api worktree unless Docker confirms the
shared container isn't serving it.
"""
import json, os, sqlite3, subprocess, sys, time
from pathlib import Path

HOME = Path.home()
ROOTS = sorted(p for p in (HOME / "work/krane").iterdir() if (p / ".git").is_dir()) + [HOME / "work/krane-fleet"]
T3_DIR = HOME / ".t3/worktrees"
T3_DB = HOME / ".t3/userdata/statev2.sqlite"
STALE_DAYS = 14


def run(args, cwd=None):
    r = subprocess.run(args, cwd=cwd, capture_output=True, text=True)
    return r.stdout.strip() if r.returncode == 0 else ""


def gh_token():
    return run(["gh", "auth", "token", "--user", "inam-krane"])


def worktrees(repo):
    out, cur = [], {}
    for line in run(["git", "-C", str(repo), "worktree", "list", "--porcelain"]).splitlines():
        if not line:
            if cur: out.append(cur); cur = {}
            continue
        k, _, v = line.partition(" ")
        cur[k] = v or True
    if cur: out.append(cur)
    return out[1:]  # the first entry is the repo's own checkout


def active_thread_paths():
    """Worktree paths of T3 threads that aren't archived or deleted."""
    try:
        db = sqlite3.connect(f"file:{T3_DB}?mode=ro", uri=True, timeout=5)
        rows = db.execute("select worktree_path, title from projection_threads "
                          "where worktree_path is not null and archived_at is null and deleted_at is null").fetchall()
        return {os.path.realpath(p): t for p, t in rows}
    except sqlite3.Error:
        return {}


def size(path):
    return run(["du", "-sh", path]).split("\t")[0] or "?"


def pr_info(repo, branch, token):
    if not branch or not token: return None
    remote = run(["git", "-C", str(repo), "remote", "get-url", "origin"])
    slug = remote.split("github.com")[-1].lstrip(":/").removesuffix(".git") if "github.com" in remote else ""
    if not slug: return None
    env = {**os.environ, "GH_TOKEN": token}
    r = subprocess.run(["gh", "pr", "list", "-R", slug, "--head", branch, "--state", "all", "--limit", "1",
                        "--json", "number,state,updatedAt,headRefOid"], capture_output=True, text=True, env=env)
    try:
        prs = json.loads(r.stdout or "[]")
    except json.JSONDecodeError:
        return None
    return prs[0] if prs else None


def classify(repo, wt, threads, token):
    path = wt["worktree"]
    branch = wt.get("branch", "").removeprefix("refs/heads/")
    if not os.path.isdir(path):
        return {"group": "safe", "repo": repo.name, "branch": branch or "(detached)", "path": path,
                "age_days": None, "pr": "-", "manual": not path.startswith(str(T3_DIR)), "size": "0",
                "why": "folder is gone; `git worktree prune` clears the entry"}
    g = ["git", "-C", path]
    default = run(g + ["rev-parse", "--abbrev-ref", "origin/HEAD"]) or "origin/main"
    dirty = len(run(g + ["status", "--porcelain"]).splitlines())
    unpushed = int(run(g + ["rev-list", "HEAD", "--not", "--remotes", "--count"]) or 0)
    in_default = subprocess.run(g + ["merge-base", "--is-ancestor", "HEAD", default]).returncode == 0
    last = int(run(g + ["log", "-1", "--format=%ct"]) or 0)
    age_days = int((time.time() - last) / 86400) if last else None
    pr = pr_info(repo, branch, token)
    head = run(g + ["rev-parse", "HEAD"])
    if pr and pr["state"] == "MERGED" and head == pr.get("headRefOid"):
        unpushed = 0  # a squash merge deletes the branch, but these are the PR's own commits
    owner = threads.get(os.path.realpath(path))
    manual = not os.path.realpath(path).startswith(str(T3_DIR))

    why = []
    if dirty: why.append(f"{dirty} local change{'s' if dirty > 1 else ''}")
    if unpushed: why.append(f"{unpushed} commit{'s' if unpushed > 1 else ''} not on GitHub")
    pr_text = f"#{pr['number']} {pr['state'].lower()}" if pr else "no PR"
    pr_age = (time.time() - time.mktime(time.strptime(pr["updatedAt"][:19], "%Y-%m-%dT%H:%M:%S"))) / 86400 if pr else None

    if dirty or unpushed:
        group = "look"
    elif owner:
        group = "in use"; why.append(f"thread: {owner}")
    elif pr and pr["state"] == "MERGED":
        group = "safe"; why.append("PR merged")
    elif pr and pr["state"] == "OPEN":
        group = "in use" if pr_age is not None and pr_age < STALE_DAYS else "look"
        why.append(f"PR open, last activity {int(pr_age)}d ago")
    elif in_default:
        group = "safe"; why.append(f"nothing beyond {default}")
    else:
        group = "look"; why.append("pushed work with no open PR" if not pr else f"PR {pr['state'].lower()}")
    return {"group": group, "repo": repo.name, "branch": branch or "(detached)", "path": path,
            "age_days": age_days, "pr": pr_text, "manual": manual, "size": size(path), "why": "; ".join(why)}


BACKENDS = {"kai-api": "kai", "core-api": "core"}


def backend_serves(repo_name):
    """The folder the shared container serves, or None if Docker can't say."""
    out = run(["bash", str(HOME / "work/krane-fleet/worktrees/backend.sh"), BACKENDS[repo_name], "which"])
    path = out.split("serves:")[-1].strip() if "serves:" in out else ""
    return None if not path or path == "unknown" else os.path.realpath(path)


def remove(rows, only):
    removed, skipped = [], []
    for r in rows:
        key = f"{r['repo']}:{r['branch']}"
        if only and key not in only:
            continue
        if r["group"] != "safe":
            skipped.append((key, f"{r['group']}: {r['why']}")); continue
        main_checkout = HOME / "work/krane" / r["repo"] if r["repo"] != "krane-fleet" else HOME / "work/krane-fleet"
        if not os.path.isdir(r["path"]):
            run(["git", "-C", str(main_checkout), "worktree", "prune"])
            removed.append((key, "pruned the entry; the folder was already gone")); continue
        if r["repo"] in BACKENDS:
            serving = backend_serves(r["repo"])
            if serving is None:
                skipped.append((key, "Docker can't say which folder the shared container serves; start Docker and run again")); continue
            if serving == os.path.realpath(r["path"]):
                skipped.append((key, "the shared container serves this folder; run Restore main backend first")); continue
        res = subprocess.run(["git", "-C", str(main_checkout), "worktree", "remove", r["path"]], capture_output=True, text=True)
        if res.returncode == 0:
            removed.append((key, f"removed {r['path']} ({r['size']}); branch kept"))
        else:
            skipped.append((key, "git refused: " + (res.stderr.strip().splitlines() or ["unknown error"])[-1]))
    for key in only - {f"{r['repo']}:{r['branch']}" for r in rows}:
        skipped.append((key, "no such worktree"))
    for title, items in (("Removed", removed), ("Skipped", skipped)):
        print(f"{title}: {len(items)}")
        for key, why in items:
            print(f"  - {key}: {why}")


def main():
    token = gh_token()
    threads = active_thread_paths()
    rows = [classify(repo, wt, threads, token) for repo in ROOTS for wt in worktrees(repo)]
    if "--remove" in sys.argv:
        args = sys.argv[1:]
        only = {args[i + 1] for i, a in enumerate(args) if a == "--only" and i + 1 < len(args)}
        remove(rows, only); return
    if "--json" in sys.argv:
        print(json.dumps(rows, indent=2)); return
    if not rows:
        print("No worktrees besides the main checkouts."); return
    order = {"look": 0, "safe": 1, "in use": 2}
    icon = {"look": "🟡 look", "safe": "🟢 safe", "in use": "🔵 in use"}
    rows.sort(key=lambda r: (order[r["group"]], r["repo"], r["branch"]))
    print("| Group | Repo | Branch | Age | PR | Made by | Size | Why |")
    print("|---|---|---|---|---|---|---|---|")
    for r in rows:
        age = f"{r['age_days']}d" if r["age_days"] is not None else "?"
        made = "manual" if r["manual"] else "T3"
        print(f"| {icon[r['group']]} | {r['repo']} | `{r['branch']}` | {age} | {r['pr']} | {made} | {r['size']} | {r['why']} |")
    counts = {g: sum(r["group"] == g for r in rows) for g in order}
    print(f"\n{counts['safe']} safe to delete, {counts['look']} need a look, {counts['in use']} in use. Nothing was changed.")


if __name__ == "__main__":
    main()
