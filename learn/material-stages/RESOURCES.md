# Material stages resources

## Knowledge

- [Northwestern University master spec, 01 77 00 Closeout Procedures (PDF)](https://www.northwestern.edu/facilities/docs/construction/design_guidelines/01_general_requirements/NU_01%207700%20-%20CLOSEOUT%20PROCEDURES.pdf)
  Use for: substantial vs final completion, punch list, warranties, maintenance materials, training.
- [Northwestern University master spec, 01 33 00 Submittal Procedures (PDF)](https://www.northwestern.edu/facilities/docs/construction/design_guidelines/01_general_requirements/NU_01%203300%20-%20SUBMITTAL%20PROCEDURES.pdf)
  Use for: approval before work proceeds; the submittal schedule built from the construction
  schedule; 15-day reviews; no time extension for late submittals.
- [Procore library: Construction procurement log template](https://www.procore.com/library/construction-procurement-log-template)
  Vendor education. Use for: the date columns a GC's procurement log tracks.
- [Fieldwire construction glossary](https://www.fieldwire.com/resources/construction-glossary/)
  Use for: closeout, punch list, substantial completion, O&M manual, procurement log.
- [VA Section 26 13 13 Medium-Voltage Switchgear (PDF, WBDG)](https://www.wbdg.org/FFC/VA/VAASC/VA%2026%2013%2013.pdf)
  A real equipment spec. Use for: approval before fabrication, certified factory tests, field tests.
- Krane code: `platform/packages/db/migrations/20261117120200_add_material_lifecycle_tables.ts`,
  `core-api/internal/modules/inventory/services/materialcache/derive.go`,
  `apps/packages/web/src/features/sourcing/requirements/requirement-terms.ts`.
  Use for: the six stages, milestones, four dates, what's derived today, on-screen labels.
  Date chain and risk: `core-api/internal/modules/inventory/services/inventorydates/dates.go`;
  defaults in `platform/packages/db/constants/appConstants.ts`.
- krane-docs `erd/core/17-material-model.md` on origin/main: the four dates and the date chain.
  `15-lifecycle.md` is stale (nine phases).

## Wisdom (Communities)

- Our own customer calls (Wispr Flow "customer calls" folder). Anonymize before quoting.

## Gaps

- A GC's full procurement sequence from a non-vendor source. JE Dunn's article was down (503) on
  Dec 22: https://jedunn.com/blog/leveraging-procurement-to-keep-project-schedules-intact/
- A non-spec source on factory acceptance tests (the eepower article refused the fetch).
