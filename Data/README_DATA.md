# README_DATA.md
Last update: 2026-12-25 by S. Brennan (drafted with Claude)

IVSG template: README_DATA v1.0 (2026-11-29)

## Description

This folder holds no data of its own. The data files of this repo are in `Functions/`, because the Python and MATLAB study scripts open them there by name only:

| File in `Functions/` | What it holds | Made by |
|---|---|---|
| `test_data.csv` | 262145 samples at 50 Hz: time (s), white noise, random walk, and their sum | `script_synthesizeNoise2TestBptree.m`, with `flag_save = true` |
| `bpTree_WNAVAR.csv` | the tree's Allan variance of the white noise, one row per level of the tree | `BplusTree.py` |
| `bpTree_RWAVAR.csv` | the same for the random walk | `BplusTree.py` |
| `bpTree_WNpRWAVAR.csv` | the same for the sum | `BplusTree.py` |

The three result files have one header line, then: row number, Allan variance (unit^2), and correlation interval (samples). To read them in MATLAB, skip the header by number, `readmatrix(fileName, 'NumHeaderLines', 1)`: left to itself, `readmatrix` in R2025b returns the header as a row of NaN.

The demo menu of `script_demo_BplusTree` keeps its marks of demos already shown in this folder, in `answersSoFar_BplusTree_demo.mat`. Git ignores that file.
