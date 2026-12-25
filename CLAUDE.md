# BPlusTreeImplementation   (project code BPLUS)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-24. Fill in every <...>; delete sections that don't apply. Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): reviews and merges into main (in branch mode Claude makes its own claude/ branches, KIT-D053; in owner-commits mode the owner makes them), approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker: 🌳 BPlusTreeImplementation**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role: 🌳 BPlusTreeImplementation·UI. -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open   <!-- KIT-D042. Files and folders Claude must never read, search, copy or check, even when asked indirectly. Each line here ALSO gets deny rules in .claude/settings.json, so Claude Code enforces it: "Read(/<path>)", "Edit(/<path>)" and "Bash(*<distinctive part of the name>*)" (a single leading / means "from the repo root"; use /<folder>/** for a whole folder). Never "//C:/...": with the colon it matches nothing (sandbox test 2026-12-07). The Read rule stops Claude's file tools and cat; only the Bash rule stops Windows type and Get-Content; the rule in the global CLAUDE.md covers everything else (scripts, MATLAB, wildcard names). Delete this section only if the repo has no such files. -->
- (none: Sean Brennan, 2026-12-24)

## Git
- GitHub: ivsg-psu/FeatureExtraction_AllanVariance_BplusTreeDatabaseImplementation
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json. To switch modes, the repo owner runs the kit's update_repo_kit.ps1 -GitMode branch (or owner): it changes this line and the settings together, keeping the repo's own rules. Details: skill git-workflow. -->
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) No `LargeData/` folder yet. `Functions/test_data.csv` is 16.3 MB, close to the limit.

## Purpose
Estimates Allan variance (AVAR) from data stored in a B+ tree: each level of the tree groups the samples into nodes, and the differences between neighboring node means give the AVAR at that level's average node size (from Functions/BplusTree.py:248-285). MATLAB scripts make the noise test signals and compare the tree's estimate with the FAVAR algorithm and its confidence bounds (from Functions/script_compareBtreeWithFavar.m:3). Who uses it: waiting on Sean.

State: research code by Rinith Pakala and Satya Prasad (from the file headers). `README.md` was rewritten on 2026-12-24 and waits for Sean's review (W001). Tests exist for the Python tree only and have not been run yet (W003). No demo, no installer (from the file list).

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_BPlusTreeImplementation`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_BPlusTreeImplementation_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
None of these has been run by Claude. All need `Functions/` as the current folder, since files are named without a path. The order:
1. Test signals: `script_synthesizeNoise2TestBptree` in MATLAB; it writes `test_data.csv` only with `flag_save = true` (from Functions/script_synthesizeNoise2TestBptree.m:20,31-37).
2. Tree estimate: `python BplusTree.py`; needs pandas and matplotlib. As committed it does only the white noise + random walk column; the other two columns are commented-out blocks, to be used one at a time since all fill the same tree (from the end of Functions/BplusTree.py).
3. Comparison, 4 figures: `script_compareBtreeWithFavar` in MATLAB (from Functions/script_compareBtreeWithFavar.m).
- Tests of the tree: `python -m unittest -v test_BplusTree`; they write nothing in the repo (from Functions/test_BplusTree.py). The MATLAB functions have no tests here.
- Demo script: none.

## Layout (only what differs from the profile's standard)
- `Functions/`: the Python tree, the MATLAB functions and scripts, and also the data: `test_data.csv` and the results `bpTree_*AVAR.csv` (from the file list).
- `Images/`: figures as .eps, .svg and .fig; no script saves them, so probably saved by hand (from a search of `Functions/`).
- No `Data/`, `Installer/` or root demo script (from the file list).

## Single sources ("one list in one place")
- The shared `fcn_AVAR_` functions: AllanVarianceClassLibrary; the six copies in `Functions/` follow it (from D002).
- Input types and their error messages: `Functions/fcn_AVAR_checkInputsToFunctions.m`, itself one of those copies (from its lines 17-59).
- Not single: the noise settings (0.0004, 0.02, 50 Hz, 2^18+1 samples) are typed in both scripts; change both together (from Functions/script_synthesizeNoise2TestBptree.m:16-19 and Functions/script_compareBtreeWithFavar.m:22-25).   <!-- Other files point to the list instead of copying it (example: "what never goes to the student repo: README.md, 'What stays in this repo'"). -->

## Conventions for this repo
- Units: time in s, sampling frequency in Hz, noise density in unit^2 s, random walk coefficient in unit/sqrt(s), AVAR in unit^2; "unit" is the signal's own (from Functions/script_compareBtreeWithFavar.m:22-24,53). No axes or coordinates.
- Correlation intervals are counted in samples, not seconds (from Functions/script_compareBtreeWithFavar.m:54).
- FAVAR data length is 2^p+1, and intervals are powers of 2 in a row (from Functions/fcn_AVAR_favar.m:13-15).
- Two languages: Python builds the tree, MATLAB does the rest; they exchange CSV files. The MATLAB part needs the Statistics and Machine Learning Toolbox (`normrnd`, `icdf`).

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- AllanVarianceClassLibrary: home of the shared `fcn_AVAR_` functions; this repo holds copies of six and does not call the library itself (from D002 and the file list). A fix to one of them goes there as a request.
- No code here calls DebugTools (from a search of `Functions/`).

## Glossary
- AVAR: Allan variance. FAVAR: the fast, recursive way to compute it for intervals that are powers of 2 (from Functions/fcn_AVAR_favar.m:4-7).
- B+ tree: a sorted tree whose data sits only in the bottom (leaf) nodes; "order" is the most children a node may have, 4 here (from Functions/BplusTree.py:292-295).
- WN, RW, WNpRW: white noise, random walk, white noise plus random walk (from Functions/script_compareBtreeWithFavar.m:16-18).
- DOF: degrees of freedom, used for the confidence bounds (from Functions/fcn_AVAR_empiricalDOFofAVARofNoise.m:5).

## Gotchas
- Running `BplusTree.py` overwrites the tracked `bpTree_WNpRWAVAR.csv`, writes `AVAR_whiterandom.png` (not git-ignored) and opens a plot window; importing it does none of this since the main guard of 2026-12-24 (from the end of Functions/BplusTree.py).
- Two samples with the same time are summed but counted as one, so the AVAR is wrong (W006; from Functions/BplusTree.py:256-261).
- `script_synthesizeNoise2TestBptree` overwrites the tracked `test_data.csv` when `flag_save` is true; it is false as committed (from its lines 20 and 36).
- Both MATLAB scripts start with `clear all`, `close all` and `clc`: never in Sean's own MATLAB (from their lines 10-12).
- `BplusTree.find` uses a node field that does not exist, so any call would stop; nothing calls it (W002; from Functions/BplusTree.py:129-137).
- The comparison skips the first row of each result file, the level with only two nodes (from Functions/script_compareBtreeWithFavar.m:47).
