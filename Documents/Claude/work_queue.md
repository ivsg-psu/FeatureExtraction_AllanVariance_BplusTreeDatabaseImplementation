# Work queue: BPlusTreeImplementation   (updated 2026-12-24)
Next IDs: Q004 · S001 · W007 · D004 · T001 · B001 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Accepted by Sean on 2026-12-24 (D003).*
- **G1 A newcomer can understand this repo and repeat its comparison from the README alone.** Done when: the README describes the B+ tree work and its steps run as written.
- **G2 The B+ tree estimate of the Allan variance is shown to be right by tests, not only by plots.** Done when: a test compares the tree's numbers with a direct calculation and passes.

## Names
- **AVAR, FAVAR**: Allan variance, and the fast algorithm for it (`fcn_AVAR_favar`).
- **AllanVarianceClassLibrary**: the IVSG repo that is the home of the shared `fcn_AVAR_` functions; six are copied here.
- **BreakDataIntoLaps**: another IVSG repo, whose README was copied here.

## Priorities
*As of: 2026-12-24 23:44*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 A test checks the tree's numbers
*The tests are written (Functions/test_BplusTree.py), and BplusTree.py now runs its calculation only when started as a script, so a test can import it. Nothing has been run: this computer has no Python yet.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Run the 12 tests: tree shape, Allan variance of short signals, the three stored results, `find`, and that importing writes nothing.
- **Why:** Until they run, the tree's match with FAVAR is only judged by eye, and the new main guard is checked by reading only.
- **How:** From `Functions/`: `python -m unittest -v test_BplusTree`. Expected: 11 pass, and `test_find` stops with an AttributeError.
- **Then:** Fix what fails, take the "not run yet" line out of the README, and ask Sean for the one merge of this batch.
- **Next by:** Sean
- **Next:** Install Python 3 with pandas and matplotlib, and tell Claude when it is there.
- **Sean's part:** Light: the installation, then one permission click for the test run
- **Duration:** Claude 5 min, Sean 15 min
- **Can start:** after Python is installed
- **Waits on:** Python on this computer (Sean installs it)
- **As of:** 2026-12-24 23:44
- **ID:** W003

### #2 The README describes this repo
*Rewritten on 2026-12-24 from the code headers and the figures (D003). Its table of expected results compares the stored numbers with theory.*
- **Status:** Now
- **Goal:** G1
- **What:** Sean reads the new README.md and says what to change.
- **Why:** It replaces the README of another repo, and Claude cannot judge whether it tells the story Sean wants told.
- **How:** Read it on the branch claude/2026-12-24-kit-add on GitHub, where the figures show.
- **Then:** Claude makes the changes; the README goes into the batch's one merge.
- **Next by:** Sean
- **Next:** Review README.md.
- **Sean's part:** Light: 10 minutes of reading
- **Duration:** Claude 5 min, Sean 10 min
- **Can start:** now
- **As of:** 2026-12-24 23:44
- **ID:** W001

### #3 The tree's search function works or is gone
*Found by reading Functions/BplusTree.py:129-137. Nothing calls it, so the published results are not affected. `test_find` is written to show the fault.*
- **Status:** Waiting
- **Goal:** G2
- **What:** `BplusTree.find` reads `l.values`, but a node has only `keys` and `children`, so every call would stop with an AttributeError.
- **Why:** Anyone who uses the tree to look up a sample meets the error at once.
- **How:** Run `test_find`. If it stops as expected, record a bug, then repair `find` so that the test passes.
- **Then:** The fix joins the batch's one merge.
- **Next by:** Claude
- **Next:** Run `test_find` once Python is there.
- **Sean's part:** Unattended
- **Duration:** Claude 5 min
- **Can start:** after Python is installed
- **Waits on:** Python on this computer (Sean installs it)
- **As of:** 2026-12-24 23:44
- **ID:** W002

### #4 Samples with the same time are averaged correctly
*Found by reading Functions/BplusTree.py:256-261; not run. The test signals here have no repeated times, so the published results are not affected.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Two samples with the same time are summed but counted as one, so the node's mean and weight are wrong.
- **Why:** Real recordings can repeat a time stamp, and the estimate would then be wrong with no message.
- **How:** Small test: 8 samples of value 7, one time used twice. The AVAR should be 0. If it is not, record a bug and count samples instead of times.
- **Then:** The fix joins this batch or the next; the README's Known Limits line comes out.
- **Next by:** Claude
- **Next:** Run the small test once Python is there.
- **Sean's part:** Unattended
- **Duration:** Claude 5 min
- **Can start:** after Python is installed
- **Waits on:** Python on this computer (Sean installs it)
- **As of:** 2026-12-24 23:44
- **ID:** W006

### #5 The copied AVAR functions match the library's
*Six `fcn_AVAR_` functions are copied here, and the copies follow AllanVarianceClassLibrary (D002). The Kit reports that the faults are fixed there on a branch, not released yet. Not checked from here.*
- **Status:** Blocked
- **Goal:** G2
- **What:** Replace the six copies with the library's released versions.
- **Why:** The copies still have the old faults: a wrong AVAR when the interval list starts at 4 or higher, an interval list replaced when data is trimmed, "Assertion failed" instead of the real message, and a missing square in the flicker-noise degrees of freedom (was W005).
- **How:** After the library's release, compare each copy with the library's version and take that one.
- **Then:** Rerun the comparison script and check that the figures agree.
- **Next by:** AllanVarianceClassLibrary
- **Next:** Release the fixed functions.
- **Sean's part:** Light: the library's release, and approval to read that repo from here
- **Duration:** Claude 15 min, Sean 5 min
- **Can start:** after the library's release
- **Waits on:** a release of AllanVarianceClassLibrary
- **As of:** 2026-12-24 23:44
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
- 2026-12-24 W005, the flicker-noise formula: joined to W004. The Kit reports that the library's version already has the square that the copy here lacks.
- 2026-12-24 CLAUDE.md and the records filled in from the repo (skill bc-setup, broadcast BC007).
- 2026-12-24 Project set up from Claude_BrennanStarterKit (core, matlab).
