# Review: the night of 2026-12-25

*For Sean Brennan, from Claude. What was added while Sean was away, what was checked, and what needs a decision. Branch `claude/2026-12-25-after-merge`.*

## Review now

1. Watch the three draft demos (section 1): run `script_demo_BplusTree` in MATLAB. Do the order, the wording and the pace suit a newcomer?
2. Decide Q004 (section 3): should the comparison plots show the tree's top level?

## 1. The draft demos

### Demo 1: from a tree of 17 samples to the Allan variance

![The last panel of demo 1: samples, leaf means, middle-node means and the two Allan variances](../Images/DemoExplanation_treeToAvar_lastPanel.png)

### Demo 2: the tree against the ordinary Allan variance

![The last panel of demo 2: the tree's results as circles on the ordinary Allan variance curve](../Images/DemoExplanation_compareToAvar_lastPanel.png)

### Demo 3: read the kind of noise from the tree's curve

![The last panel of demo 3: white noise falling, random walk rising, both together with the lowest point marked](../Images/DemoExplanation_noiseTypes_lastPanel.png)

## 2. The saved results against the scripts

Checked on 2026-12-25 in MATLAB R2025b, reading only:

| Saved | Compared with | Result |
|---|---|---|
| `test_data.csv` | the signals made again by the synthesis script's settings | the same to 1e-14 |
| The three signal plots, `bpTree_WhiteNoise.fig`, `bpTree_RandomWalk.fig`, `bpTree_WNpRW.fig` | `test_data.csv` | the same to 1e-14 |
| The FAVAR curve in the three `bpTree_*AVAR.fig` | `fcn_AVAR_favar`, the copy in this repo | the same to 1e-15 |
| The tree's points in the same plots | the stored results `bpTree_*AVAR.csv` | the same, but without the top level (section 3) |
| The stored results | the ordinary Allan variance of the same signal | within 1.0% for white noise plus random walk, where there are at least 50 blocks; far apart at 7 and 2 blocks |

Then the library was installed (AVAR_2026_12_25) in place of the four old copies, and both MATLAB study scripts were run, hidden. They were run once more with its second release, AVAR_2026_12_25b, with the same results; the comparison with the old copies (first row) was made with the first release only:

| Run | Result |
|---|---|
| The library's functions against the old copies, on the three stored signals | the same to the last digit; only the flicker-noise value at an interval of 1, which nothing here uses, is corrected |
| `script_compareBtreeWithFavar` against the saved plots: FAVAR curve and both 95% bounds | the same to 1e-14 |
| The tree's points in those plots | the same, plus the top level (section 3) |
| `script_synthesizeNoise2TestBptree` against `test_data.csv` | the same to 1e-14 |

Not run on the full signals: `python BplusTree.py` itself. Its calculation is covered by `test_BplusTree.py`.

## 3. The top level of the tree in the comparison plots (Q004, W009)

The top level has two nodes, so its Allan variance rests on a single difference. The saved plots leave it out. `script_compareBtreeWithFavar.m` drops the first row that `readmatrix` returns. When the plots were saved, that row was the top level; in R2025b it is the header line, so running the script today draws one point more, at 131072 samples. Nothing was changed.

![The comparison plot for white noise plus random walk as R2025b draws it: the tree's curve drops at its last point](../Images/NightReview_2026_12_25_comparisonR2025b.png)

*As drawn by a hidden run in R2025b. The tree's last point, at the right, is the top level. The legend also shows its superscript command as text; whether it does so in a normal window was not checked.*

- **(A)** Leave the point out in every MATLAB release: read with `'NumHeaderLines', 1` and keep dropping the first row. The plots stay as saved.
- **(B)** Show the point: read with `'NumHeaderLines', 1` and drop nothing.

## Change log

- 2026-12-25, Claude: first version; later the same night, the library in place of the copies, and the first run of both study scripts (section 2).
