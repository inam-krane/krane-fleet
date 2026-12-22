// Quiz and drill widgets shared by every lesson. Load with <script src="../assets/quiz.js" defer>.
//
// Multiple choice:
//   <div class="quiz" data-answer="2">            (1-based index of the right option)
//     <p class="q">Question</p>
//     <ol><li>Option</li>...</ol>
//     <p class="why">Shown after the first pick. Explain the right answer.</p>
//   </div>
//
// Number drill:
//   <div class="drill" data-answer="11">
//     <p class="q">Question</p>
//     <p class="why">Worked answer, shown after a check.</p>
//   </div>
//
// Optional <p class="score" data-score></p> anywhere on the page counts first-try answers.

(function () {
  const items = [];

  function updateScore() {
    const out = document.querySelector("[data-score]");
    if (!out) return;
    const done = items.filter((i) => i.done);
    const right = done.filter((i) => i.firstTryRight).length;
    out.textContent = `${right} of ${items.length} right on the first try` +
      (done.length < items.length ? ` · ${items.length - done.length} to go` : "");
  }

  function numberQuestions() {
    let n = 0;
    document.querySelectorAll(".quiz .q, .drill .q").forEach((q) => {
      n += 1;
      const tag = document.createElement("span");
      tag.className = "n";
      tag.textContent = `${n}.`;
      q.prepend(tag);
    });
  }

  function setUpQuiz(el) {
    const state = { done: false, firstTryRight: false };
    items.push(state);
    const answer = Number(el.dataset.answer);
    const why = el.querySelector(".why");
    if (why) why.hidden = true;

    el.querySelectorAll("ol > li").forEach((li, index) => {
      const button = document.createElement("button");
      button.type = "button";
      button.className = "opt";
      button.innerHTML = li.innerHTML;
      li.replaceChildren(button);

      button.addEventListener("click", () => {
        const right = index + 1 === answer;
        if (!state.done) {
          state.done = true;
          state.firstTryRight = right;
          updateScore();
        }
        button.classList.add(right ? "right" : "wrong");
        if (why) why.hidden = false;
        if (right) {
          el.querySelectorAll("button.opt").forEach((b) => (b.disabled = true));
        } else {
          button.disabled = true;
        }
      });
    });
  }

  function setUpDrill(el) {
    const state = { done: false, firstTryRight: false };
    items.push(state);
    const answer = Number(el.dataset.answer);
    const why = el.querySelector(".why");
    if (why) why.hidden = true;

    const row = document.createElement("p");
    const input = document.createElement("input");
    input.type = "number";
    input.inputMode = "numeric";
    input.setAttribute("aria-label", "Your answer");
    const button = document.createElement("button");
    button.type = "button";
    button.className = "check";
    button.textContent = "Check";
    const verdict = document.createElement("span");
    verdict.className = "score";
    verdict.style.marginLeft = "0.75rem";
    verdict.setAttribute("aria-live", "polite");
    row.append(input, button, verdict);
    el.querySelector(".q").after(row);

    function check() {
      if (input.value === "") return;
      const right = Number(input.value) === answer;
      if (!state.done) {
        state.done = true;
        state.firstTryRight = right;
        updateScore();
      }
      el.classList.toggle("right", right);
      el.classList.toggle("wrong", !right);
      verdict.textContent = right ? "Right." : "Not quite. Read the working below, then try again.";
      if (why) why.hidden = false;
    }
    button.addEventListener("click", check);
    input.addEventListener("keydown", (e) => { if (e.key === "Enter") check(); });
  }

  document.addEventListener("DOMContentLoaded", () => {
    numberQuestions();
    document.querySelectorAll(".quiz").forEach(setUpQuiz);
    document.querySelectorAll(".drill").forEach(setUpDrill);
    updateScore();
  });
})();
