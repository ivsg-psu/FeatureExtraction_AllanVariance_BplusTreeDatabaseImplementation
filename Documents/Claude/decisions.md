# Decisions: BPlusTreeImplementation
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-24 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-24, before 23:24 ET · Sean Brennan (relayed by the Kit's session, not in Sean's own words)
AllanVarianceClassLibrary is the home of the shared `fcn_AVAR_` functions, and the copies in the other AllanVariance repos follow it.  ← Kit Q322 A
Why: not given in the relayed message.
Affects: the six `fcn_AVAR_` functions in Functions/, W004, W005.

## D003 · 2026-12-24, before 23:41 ET · Sean Brennan (clicked in the Kit's chat, relayed by the Kit's session, not in Sean's own words)
Both draft goals (G1, G2) are accepted. The first work is the tests and the README together. The README is written new from the code headers and figures, for Sean to review.  ← Q001, Q002 (Kit Q325)
Why: not given in the relayed message.
Affects: W001, W002, W003, README.md, Functions/BplusTree.py, Functions/test_BplusTree.py.
