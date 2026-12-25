# Work queue: BPlusTreeImplementation   (updated 2026-12-25)
Next IDs: Q005 · S001 · W011 · D004 · T001 · B003 · L001 · R001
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
*As of: 2026-12-25 00:59*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 Draft demos show what the tree does
*Three short demos from saved data are in the menu of script_demo_BplusTree, marked "draft, not yet seen by Sean". They run clean when hidden; their pictures are in Documents/Documentation_BplusTree_NightReview_2026_12_25.md.*
- **Status:** Now
- **Goal:** G1
- **What:** Sean watches the demos: how a tree gives the Allan variance; the tree against the ordinary Allan variance; three kinds of noise.
- **Why:** Claude can check the numbers, but not whether the order, wording and pace suit a newcomer.
- **How:** Run `script_demo_BplusTree` in MATLAB and press Enter in the menu for each demo.
- **Then:** Claude makes the changes and takes the word "draft" out.
- **Next by:** Sean
- **Next:** Watch the three demos and say what to change.
- **Sean's part:** Light: 5 minutes
- **Duration:** Claude 10 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-25 00:52
- **ID:** W008

### #2 The comparison plots are the same in every MATLAB release
*Found on 2026-12-25: the saved plots leave out the tree's top level, which has only two nodes; running the script today in R2025b would draw it.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Make `script_compareBtreeWithFavar.m` treat the header line of `bpTree_*AVAR.csv` the same way in every release.
- **Why:** The script drops the first row that `readmatrix` returns. That was the top level when the plots were saved, and is the header in R2025b.
- **How:** Read with `'NumHeaderLines', 1`, then drop the first row or not, as Q004 decides.
- **Then:** Run the script once and compare with the saved plots. Look at the legend too: a hidden run showed its superscript command as text.
- **Next by:** Sean
- **Next:** Answer Q004 (whether the plots show the top level).
- **Sean's part:** Light: one answer
- **Duration:** Claude 5 min, Sean 1 min
- **Can start:** after Q004 is answered
- **Waits on:** Q004
- **As of:** 2026-12-25 00:59
- **ID:** W009

### #3 The library runs here without a warning
*Waiting on AllanVarianceClassLibrary: REQ_BPlusTreeImplementation_W010. Two small faults in its release AVAR_2026_12_25; no result is affected.*
- **Status:** Blocked
- **Goal:** G1
- **What:** The library's checks name an input type that DebugTools does not know, which prints a warning in the comparison; and its release lists no dependencies.
- **Why:** A newcomer who repeats the comparison sees a warning that looks like a fault here.
- **How:** The fix is in the library; here only the newer release is installed.
- **Then:** Run the comparison once and check that the warning is gone.
- **Next by:** AllanVarianceClassLibrary
- **Next:** Answer the request.
- **Sean's part:** Unattended
- **Duration:** Claude 5 min
- **Can start:** after the library's next release
- **Waits on:** a later release of AllanVarianceClassLibrary
- **As of:** 2026-12-25 00:59
- **ID:** W010

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q003** Who uses the B+ tree code of BPlusTreeImplementation? The answer goes into CLAUDE.md, under Purpose, and may change what the README explains.
  - (A) Nobody else at present: it supports a thesis or paper, and is kept so that its results can be repeated.
  - (B) IVSG students or projects that use the tree on their own data.
  - (C) Someone else, in Sean's words.
- **Q004** Should the comparison plots of `script_compareBtreeWithFavar.m` show the tree's top level, at 131072 samples? It has only two nodes, so its value rests on one difference. The saved plots leave it out; R2025b would draw it. Nothing is changed until Sean answers. (W009)
  - (A) Leave it out in every MATLAB release: the plots stay as saved.
  - (B) Show it: the plots get one more point, far from the curve.

### Set aside for Sean
*Steps of the unattended night of 2026-12-25 that need Sean.*
- The merge of `claude/2026-12-25-after-merge`: one merge for the whole branch; it is complete.
- The fix of `script_compareBtreeWithFavar.m` (Q004, W009): it changes what the plots show.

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
- **W007, change list** (template v1.10; MUST and SHOULD as in skill matlab-ivsg-style):
  1. `script_demo_BplusTree.m`, new, with the bootstrap block copied unchanged (MUST 6).
  2. `Installer/fcn_DebugTools_autoInstallRepos.m`, new, unchanged copy (MUST 6).
  3. `dependencies.json`, new: `[]` until AllanVarianceClassLibrary is released (W004).
  4. `Functions/`: `fcn_BplusTree_demoPanels`, `_demoMenu`, `_demoIcon` with their test scripts, copied and renamed.
  5. `DemoScripts/` and `Data/README_DATA.md`, new. The data files stay in `Functions/`, because the study scripts open them there by name.
  6. `Images/README_IMAGES.md`, new; existing pictures keep their names.
  7. `.gitignore`: the demo menu's memory file. README: the new folders, installation, demos.
  8. Not changed: the two study scripts, `BplusTree.py`, and the six `fcn_AVAR_` copies, which have no test scripts here (their home is the library). No code zips, nothing over 20 MB found.

## Finished (newest first)
- 2026-12-25 W004, the shared AVAR functions come from the library: AVAR_2026_12_25 is listed in `dependencies.json` and installed by the main demo; the four old copies are in `Archive/`, off the path. The two noise generators stay here, since the library does not have them under these names. Results the same to the last digit; both MATLAB study scripts run and match the saved signals and plots, confidence bounds included, apart from the top level (W009). Merge pending.
- 2026-12-25 W007, the repo follows the IVSG template, release v1.10: main demo with the unchanged bootstrap block, installer, `dependencies.json`, `DemoScripts/`, `Data/`; the three copied demo functions pass their test scripts. Merge pending.
- 2026-12-25 The saved signals, FAVAR curves and tree points checked against the scripts: all the same, apart from the top level (W009). The confidence bounds are left for W004.
- 2026-12-25 W001, the README describes this repo: merged into main by Sean with the tests, the repairs and the kit files (pull request 1, commit e78ed7d).
- 2026-12-25 W003, a test checks the tree's numbers: 15 tests in Functions/test_BplusTree.py, all passing with Python 3.12.10, pandas 3.1.2 and matplotlib 3.11.2.
- 2026-12-25 W002 and B001, `BplusTree.find` stopped with an AttributeError on every call. Cause: it read `values`, which a node does not have. Fix: it searches the leaf's keys; the key now comes first, as in `insert`. No callers. Guard: `test_find`, `test_find_in_a_larger_tree`.
- 2026-12-25 W006 and B002, samples with the same time were summed but counted as one (test signal: 10.89 instead of 4.5). Cause: `AVAR_calculation_at_level` counted keys. Fix: it counts samples. The stored results are unchanged. Guard: `test_repeated_time`.
- 2026-12-24 W005, the flicker-noise formula: joined to W004. The Kit reports that the library's version already has the square that the copy here lacks.
- 2026-12-24 CLAUDE.md and the records filled in from the repo (skill bc-setup, broadcast BC007).
- 2026-12-24 Project set up from Claude_BrennanStarterKit (core, matlab).
