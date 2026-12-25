# Work queue: BPlusTreeImplementation   (updated 2026-12-25)
Next IDs: Q004 · S001 · W007 · D004 · T001 · B003 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Accepted by Sean on 2026-12-24 (D003).*
- **G1 A newcomer can understand this repo and repeat its comparison from the README alone.** Done when: the README describes the B+ tree work and its steps run as written.
- **G2 The B+ tree estimate of the Allan variance is shown to be right by tests, not only by plots.** Done when: a test compares the tree's numbers with a direct calculation and passes. Reached on 2026-12-25 for the Python tree (W003).

## Names
- **AVAR, FAVAR**: Allan variance, and the fast algorithm for it (`fcn_AVAR_favar`).
- **AllanVarianceClassLibrary**: the IVSG repo that is the home of the shared `fcn_AVAR_` functions; six are copied here.
- **BreakDataIntoLaps**: another IVSG repo, whose README was copied here.

## Priorities
*As of: 2026-12-25 00:30*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 The copied AVAR functions match the library's
*Six `fcn_AVAR_` functions are copied here, and the copies follow AllanVarianceClassLibrary (D002). The Kit reports that the faults are fixed there on a branch, not released yet. Not checked from here.*
- **Status:** Blocked
- **Goal:** G2
- **What:** Replace the six copies with the library's released versions.
- **Why:** The copies still have the old faults: a wrong AVAR when the interval list starts at 4 or higher, an interval list replaced when data is trimmed, "Assertion failed" instead of the real message, and a missing square in the flicker-noise degrees of freedom (was W005).
- **How:** After the library's release, compare each copy with the library's version and take that one.
- **Then:** Run the README's MATLAB steps, which Claude has not run yet (goal G1), and check that the comparison figures agree.
- **Next by:** AllanVarianceClassLibrary
- **Next:** Release the fixed functions.
- **Sean's part:** Light: the library's release, and approval to read that repo from here
- **Duration:** Claude 15 min, Sean 5 min
- **Can start:** after the library's release
- **Waits on:** a release of AllanVarianceClassLibrary
- **As of:** 2026-12-25 00:30
- **ID:** W004

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q003** Who uses the B+ tree code of BPlusTreeImplementation? The answer goes into CLAUDE.md, under Purpose, and may change what the README explains.
  - (A) Nobody else at present: it supports a thesis or paper, and is kept so that its results can be repeated.
  - (B) IVSG students or projects that use the tree on their own data.
  - (C) Someone else, in Sean's words.

### Tests to run
*T-step ranges and the design file they are in.*
- none

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- none

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- none

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*

## Finished (newest first)
- 2026-12-25 W001, the README describes this repo: merged into main by Sean with the tests, the repairs and the kit files (pull request 1, commit e78ed7d).
- 2026-12-25 W003, a test checks the tree's numbers: 15 tests in Functions/test_BplusTree.py, all passing with Python 3.12.10, pandas 3.1.2 and matplotlib 3.11.2.
- 2026-12-25 W002 and B001, `BplusTree.find` stopped with an AttributeError on every call. Cause: it read `values`, which a node does not have. Fix: it searches the leaf's keys; the key now comes first, as in `insert`. No callers. Guard: `test_find`, `test_find_in_a_larger_tree`.
- 2026-12-25 W006 and B002, samples with the same time were summed but counted as one (test signal: 10.89 instead of 4.5). Cause: `AVAR_calculation_at_level` counted keys. Fix: it counts samples. The stored results are unchanged. Guard: `test_repeated_time`.
- 2026-12-24 W005, the flicker-noise formula: joined to W004. The Kit reports that the library's version already has the square that the copy here lacks.
- 2026-12-24 CLAUDE.md and the records filled in from the repo (skill bc-setup, broadcast BC007).
- 2026-12-24 Project set up from Claude_BrennanStarterKit (core, matlab).
