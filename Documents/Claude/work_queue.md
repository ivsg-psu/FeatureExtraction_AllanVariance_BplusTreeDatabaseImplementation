# Work queue: BPlusTreeImplementation   (updated 2026-12-24)
Next IDs: Q003 · S001 · W006 · D003 · T001 · B001 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 (draft) A newcomer can understand this repo and repeat its comparison from the README alone.** Done when: the README describes the B+ tree work and its steps run as written.
- **G2 (draft) The B+ tree estimate of the Allan variance is shown to be right by tests, not only by plots.** Done when: a test compares the tree's numbers with a direct calculation and passes.

## Names
- **AVAR, FAVAR**: Allan variance, and the fast algorithm for it (`fcn_AVAR_favar`).
- **AllanVarianceClassLibrary**: the IVSG repo that is the home of the shared `fcn_AVAR_` functions; six are copied here.
- **BreakDataIntoLaps**: another IVSG repo, whose README was copied here.

## Priorities
*As of: 2026-12-24 23:26*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 The README describes this repo
*README.md is the BreakDataIntoLaps README, unchanged since the first commit. Its demo script, functions and pictures were removed from this repo in January 2024 (commit 9bbb35a).*
- **Status:** Waiting
- **Goal:** G1
- **What:** Replace README.md with one about estimating Allan variance with a B+ tree.
- **Why:** Its title, purpose, clone address, dependencies and examples all belong to another repo, so a reader is sent to the wrong code.
- **How:** Write it from the file headers, the three run steps in CLAUDE.md and the figures in `Images/`.
- **Then:** Sean reviews and merges it.
- **Next by:** Sean
- **Next:** Answer Q001 (what the new README is based on).
- **Sean's part:** Light: one answer, then a review
- **Duration:** Claude 10 min, Sean 15 min
- **Can start:** after Q001 is answered
- **Waits on:** Q001
- **As of:** 2026-12-24 23:26
- **ID:** W001

### #2 The tree's search function works or is gone
*Found by reading Functions/BplusTree.py:127-135; not run. Nothing calls it, so the published results are not affected.*
- **Status:** Waiting
- **Goal:** G2
- **What:** `BplusTree.find` reads `l.values`, but a node has only `keys` and `children`, so every call would stop with an AttributeError.
- **Why:** Anyone who uses the tree to look up a sample meets the error at once.
- **How:** Small test: insert the pair (1, 5), then call `find(1, 5)`. If it stops, record a bug, then fix or remove the function.
- **Then:** Sean reviews and merges the fix.
- **Next by:** Sean
- **Next:** Answer Q002 (the first goal).
- **Sean's part:** Light: one answer, then a merge
- **Duration:** Claude 5 min, Sean 5 min
- **Can start:** after Q002 is answered
- **Waits on:** Q002
- **As of:** 2026-12-24 23:26
- **ID:** W002

### #3 A test checks the tree's numbers
*No file here is a test. BplusTree.py runs its whole calculation as soon as it is imported, so a test cannot load the tree without overwriting a result file.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Add a test that compares the tree's AVAR with a direct calculation on a small signal.
- **Why:** The match with FAVAR is only judged by eye on four figures.
- **How:** Move the code at the bottom of BplusTree.py under a main guard, so that importing it runs nothing; then test tree order, node counts and AVAR on a few samples.
- **Then:** Sean reviews and merges it.
- **Next by:** Sean
- **Next:** Answer Q002 (the first goal).
- **Sean's part:** Light: one answer, then a merge
- **Duration:** Claude 15 min, Sean 10 min
- **Can start:** after Q002 is answered
- **Waits on:** Q002
- **As of:** 2026-12-24 23:26
- **ID:** W003

### #4 The copied AVAR functions match the library's
*Six `fcn_AVAR_` functions are copied here, and the copies follow AllanVarianceClassLibrary (D002). They were not compared: that repo is outside this session's approved folders.*
- **Status:** Blocked
- **Goal:** G2
- **What:** Bring the six copies in line with the library once its suspected errors are settled.
- **Why:** The copies show the same suspected errors the library's setup report lists: a wrong AVAR when the interval list starts at 4 or higher, an interval list replaced when data is trimmed, and "Assertion failed" instead of the real message.
- **How:** After the library's fix, compare each copy with the library's version and take that one.
- **Then:** Rerun the comparison script and check that the figures agree.
- **Next by:** AllanVarianceClassLibrary
- **Next:** Test and fix the suspected errors there (its W001 to W003).
- **Sean's part:** Light: approve reading that repo from here
- **Duration:** Claude 15 min, Sean 5 min
- **Can start:** after the library's fix
- **Waits on:** AllanVarianceClassLibrary's W001 to W003
- **As of:** 2026-12-24 23:26
- **ID:** W004

### #5 The flicker-noise confidence formula is checked against its source
*Suspected from reading Functions/fcn_AVAR_empiricalDOFofAVARofNoise.m:112-113. No script here uses flicker noise, so the results here are not affected.*
- **Status:** Waiting
- **Goal:** G2
- **What:** For an interval of 1 sample the formula 2(N-2)/(2.3N-4.9) gives about 0.87 degrees of freedom for any long signal, while an interval of 2 gives about 0.6 N. A square on (N-2) may be missing.
- **Why:** If it is wrong, the flicker-noise confidence bounds at the shortest interval are far too wide.
- **How:** Small test: compare the formula with the published table (Claude recalls a squared term, not looked up), and the value at interval 1 with the spread over many simulated signals.
- **Then:** If confirmed, a change request goes to AllanVarianceClassLibrary, the function's home.
- **Next by:** Sean
- **Next:** Answer Q002 (the first goal).
- **Sean's part:** Unattended: nothing after Q002
- **Duration:** Claude 10 min
- **Can start:** after Q002 is answered
- **Waits on:** Q002
- **As of:** 2026-12-24 23:26
- **ID:** W005

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q001** What should the new README of BPlusTreeImplementation be based on? Today's README.md is a copy of the BreakDataIntoLaps one. (W001)
  - (A) Claude writes it from the code headers and figures, and Sean reviews it.
  - (B) Sean or Satya Prasad supplies the text, such as from a thesis or paper.
  - (C) Only a short correct README now, the full one later.
- **Q002** What is the first goal for BPlusTreeImplementation? The answer also confirms or replaces the draft goals G1 and G2.
  - (A) The README first (G1, W001).
  - (B) Tests of the tree's numbers first (G2, W002 and W003).
  - (C) Another goal, in Sean's words, including who uses this repo.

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
- 2026-12-24 CLAUDE.md and the records filled in from the repo (skill bc-setup, broadcast BC007).
- 2026-12-24 Project set up from Claude_BrennanStarterKit (core, matlab).
