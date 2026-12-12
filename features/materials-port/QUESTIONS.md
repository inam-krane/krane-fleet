# Material port: open questions

## Prajwal

- **Heads-up, not a question: grid keyboard navigation and copy/paste go into the shared
  `components/data-table`.** Prajwal built it in apps #5330. Blocks: the keyboard/copy-paste slice.
  Tell him before changing it, so his benchmarks and the submittal log stay green.

## Answered

- **Inam (Q12): Does renaming the nav to "Material log" need product sign-off?** Answered: product
  has already agreed. Web's nav and title become "Material log".
- **Inam (Q7/Q10): Who fixes the core-api permission holes?** Answered: Inam, as part of the port.
  That covers the field-level check on `PATCH` (status needs `material/status:edit`) and making
  the delete and bulk-link permission keys match. It ships before web shows edit controls to subs.
- **Inam (Q24): Bulk field edits?** Answered: no. Bulk actions match core (link/unlink, delete).
