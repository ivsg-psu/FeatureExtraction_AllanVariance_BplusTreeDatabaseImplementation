# FeatureExtraction_AllanVariance_BplusTreeDatabaseImplementation

This code estimates the Allan variance of a signal from the way the signal is stored in a B+ tree, the kind of sorted tree that databases use to index their data. Each level of the tree already groups the samples into blocks of similar size, and the Allan variance compares the means of neighboring blocks. So one tree gives one estimate per level, from short blocks at the bottom to long blocks near the top.

![A small B+ tree beside an Allan variance curve; each level of the tree points to one height on the curve](Images/BplusTreeVSfavar.svg)

*Each level of the tree corresponds to one correlation interval on the Allan variance curve.*

## Table of Contents

1. [About the Project](#about-the-project)
2. [Getting Started](#getting-started)
3. [Repo Structure](#repo-structure)
4. [Functions](#functions)
5. [Usage](#usage)
6. [Expected Results](#expected-results)
7. [Tests](#tests)
8. [Known Limits](#known-limits)
9. [License](#license)
10. [Contact](#contact)

## About the Project

### Allan variance in one paragraph

The Allan variance (AVAR) shows how much the average of a signal changes from one block of samples to the next, for blocks of different lengths. The block length is called the correlation interval. White noise averages out, so its AVAR falls as the blocks get longer. A random walk drifts, so its AVAR rises. When a signal holds both, the lowest point of the curve marks the block length at which averaging works best.

### How the tree gives the Allan variance

The samples are inserted into the tree with their time as the key. All samples sit in the bottom nodes, called leaves, and every node higher up covers the samples of the leaves below it. The tree here has order 4: a node has at most 4 children, and a leaf holds at most 3 times.

![A B+ tree of 17 samples, with the mean and the weight of two leaves and of the node above them](Images/AVAR_BplusTree.svg)

*A tree of 17 samples. The weight w of a node is the number of samples below it, and its mean is the weighted mean of its children.*

For each level below the root, the code takes the mean and the weight of every node and computes

```
AVAR = sum( w(i) * w(i+1) * (mean(i) - mean(i+1))^2 ) / ( 2 * sum( w(i) * w(i+1) ) )
```

over all pairs of neighboring nodes. The weights are needed because the nodes of one level do not all hold the same number of samples. The correlation interval reported for the level is the mean node size, rounded.

### How the tree grows

When a leaf gets a fourth time, it splits in two. When a node higher up gets too many children, it splits as well, and the tree can gain a level.

| After 9 samples | After 10 samples |
|---|---|
| ![A tree of two levels: a root above four leaves](Images/BplusTree_insert1.svg) | ![A tree of three levels: a root, two middle nodes and five leaves](Images/BplusTree_insert2.svg) |

## Getting Started

1. Clone the repo:

   ```sh
   git clone https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_BplusTreeDatabaseImplementation
   ```

2. For the demos: MATLAB. The code is tested on R2025b and needs at least R2021a. In MATLAB, run `script_demo_BplusTree.m` from the root of the repo. It installs the libraries this repo needs, sets the MATLAB path and opens a menu of demos. The first run needs an internet connection.
3. To compute the tree yourself: Python 3 with the packages `pandas` and `matplotlib`.
4. To repeat the test signals and the comparison: also MATLAB's Statistics and Machine Learning Toolbox.

### Dependencies

The MATLAB scripts use one IVSG library, [AllanVarianceClassLibrary](https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_AllanVarianceClassLibrary), listed in `dependencies.json`. The demo script downloads its latest release, and [DebugTools](https://github.com/ivsg-psu/Errata_Tutorials_DebugTools), which it needs, into a `Utilities/` folder. The Python code needs no IVSG library.

## Repo Structure

- `script_demo_BplusTree.m`: the script to run first. It sets the path and opens the demo menu.
- `DemoScripts/`: the demos in that menu.
- `Functions/`: all other code, the test signals (`test_data.csv`) and the results of the tree (`bpTree_WNAVAR.csv`, `bpTree_RWAVAR.csv`, `bpTree_WNpRWAVAR.csv`).
- `Images/`: the figures, as `.svg` and `.eps`, and the MATLAB plots as `.fig` and `.eps`.
- `Documents/`: an explanation of each demo, and notes on the work in this repo.
- `Data/`: a description of the data files, which are in `Functions/`.
- `Installer/`: the standard IVSG installer, which the demo script uses.
- `Utilities/`: the installed libraries. Made by the first run of the demo script; not part of the repo.
- `Archive/`: old copies of library functions, no longer used and not on the path.

In the file names, WN stands for white noise, RW for random walk, and WNpRW for white noise plus random walk.

## Functions

### Python: `BplusTree.py`

- `BplusTree`: the tree. `insert(key, value)` adds one sample, with its time as the key; `find(key, value)` tells whether that sample is in the tree.
- `treeDepth`: the number of levels, the root included.
- `leafDataAtNodeLevel`: the samples below each node of one level.
- `AVAR_calculation_at_level`: the AVAR and the correlation interval of one level.
- `AVAR_calculation_All_Levels`: the same for every level below the root, longest interval first.
- `printBTree`, `printBTreeChild`: print the times, or the samples, of all leaves.

### MATLAB scripts

- `script_synthesizeNoise2TestBptree`: makes the three test signals and plots them.
- `script_compareBtreeWithFavar`: plots the AVAR from the tree against the FAVAR estimate and its 95% confidence bounds.

### MATLAB functions

In this repo:

- `fcn_AVAR_generateWhiteNoise`, `fcn_AVAR_generateRandomWalk`: the noise generators.

From AllanVarianceClassLibrary:

- `fcn_AVAR_favar`: the FAVAR algorithm, a fast way to compute the AVAR for correlation intervals that are powers of 2.
- `fcn_AVAR_avarEmpiricalConfidenceCurves`: the FAVAR estimate with its confidence bounds.
- `fcn_AVAR_empiricalDOFofAVARofNoise`: the degrees of freedom behind those bounds, by noise type.
- `fcn_AVAR_checkInputsToFunctions`: the input checks that the other functions share.

From the IVSG template:

- `fcn_BplusTree_demoMenu`, `fcn_BplusTree_demoPanels`, `fcn_BplusTree_demoIcon`: the demo menu, the demo player and its button icons, copied from the IVSG template. Each has a test script, `script_test_fcn_BplusTree_...`.

## Usage

### Watch the demos

Run `script_demo_BplusTree` in MATLAB and choose a demo from its menu. Each takes less than half a minute, reads stored results and needs no Python. They are drafts.

| Demo | Shows | Explanation |
|---|---|---|
| 1 | From a tree of 17 samples to the Allan variance | [treeToAvar](Documents/Documentation_BplusTree_DemoExplanation_treeToAvar.md) |
| 2 | The tree against the ordinary Allan variance | [compareToAvar](Documents/Documentation_BplusTree_DemoExplanation_compareToAvar.md) |
| 3 | Read the kind of noise from the tree's curve | [noiseTypes](Documents/Documentation_BplusTree_DemoExplanation_noiseTypes.md) |

![The ordinary Allan variance as a blue curve and the tree's results as red circles on it](Images/DemoExplanation_compareToAvar_lastPanel.png)

*Demo 2: with 50 blocks or more, the tree and the ordinary Allan variance agree within 1.0%.*

### Use the tree on your own data

```python
from BplusTree import BplusTree, AVAR_calculation_All_Levels

tree = BplusTree(4)
for time, value in samples:         # samples: your own pairs of time and value
    tree.insert(time, value)
avar, intervals = AVAR_calculation_All_Levels(tree.root)
```

The samples may arrive in any order. For repeated times, see [Known Limits](#known-limits).

### Repeat the comparison

Run `script_demo_BplusTree` once first in MATLAB, so that the library is on the path. Then run every step from the `Functions` folder, because the files are opened by name only.

1. **Test signals.** `test_data.csv` is already in the repo: 262145 samples at 50 Hz. To make it again, set `flag_save = true` in `script_synthesizeNoise2TestBptree.m` and run that script in MATLAB. This overwrites the file.
2. **The tree's estimate.** Run

   ```sh
   python BplusTree.py
   ```

   It reads the white noise plus random walk signal, **overwrites** `bpTree_WNpRWAVAR.csv`, saves a plot as `AVAR_whiterandom.png` and shows it. The white noise and the random walk have their own blocks of code near the end of the file, commented out. Use one block at a time: all three fill the same tree.
3. **The comparison.** Run `script_compareBtreeWithFavar` in MATLAB. It clears the workspace and closes all figures first, then draws the comparison for each of the three signals, in less than a minute. In R2025b it shows one more point of the tree than the saved plots in `Images/`, at 131072 samples; see [Known Limits](#known-limits).

## Expected Results

The tree's estimates for white noise plus random walk, from `bpTree_WNpRWAVAR.csv`, beside the values that theory gives for the noise settings used:

| Correlation interval (samples) | AVAR from the tree (unit²) | AVAR from theory (unit²) |
|---:|---:|---:|
| 2 | 9.95e-3 | 1.00e-2 |
| 6 | 3.35e-3 | 3.35e-3 |
| 18 | 1.16e-3 | 1.16e-3 |
| 54 | 5.05e-4 | 5.14e-4 |
| 162 | 5.48e-4 | 5.55e-4 |
| 486 | 1.26e-3 | 1.34e-3 |

At longer intervals a level has few nodes, so its estimate scatters more. The theory column is `s/m + q*(2*m^2 + 1)/(6*m)` for an interval of `m` samples, with `s = 0.0004*50` the variance of the white noise and `q = 0.02^2/50` the variance of one step of the random walk.

The comparison plots are in `Images/`, for viewing in MATLAB: `bpTree_WhiteNoiseAVAR.fig`, `bpTree_RandomWalkAVAR.fig` and `bpTree_WNpRWAVAR.fig`.

## Tests

From the `Functions` folder:

```sh
python -m unittest -v test_BplusTree
```

The tests compare the tree's shape with the figures above, the AVAR of short signals with values worked out by hand, and the AVAR of the three test signals with the stored results. They write nothing in the repo and open no window. The run takes about a minute.

All 15 tests passed on 2026-12-25 with Python 3.12.10, pandas 3.1.2 and matplotlib 3.11.2. In MATLAB, `script_test_fcn_BplusTree_demoPanels`, `_demoMenu` and `_demoIcon` test the demo functions. The two noise generators have no tests in this repo.

## Known Limits

- **Repeated times.** Samples with the same time stay together in one leaf and are all counted. A leaf then holds more samples than usual, so many repeats make the block sizes uneven.
- **The longest interval in the comparison plots.** The top level of the tree has only two nodes, so its estimate means little. `script_compareBtreeWithFavar` drops the first row that `readmatrix` returns. In the saved plots that row was this level; in MATLAB R2025b it is the header line of the file, so the point is drawn.
- **Blocks do not overlap** in the tree, while FAVAR uses overlapping blocks. The tree's estimate therefore scatters more, mostly at long intervals.

## License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for more information.

## Contact

Sean Brennan - sbrennan@psu.edu

The tree was written by Rinith Pakala and updated by Satya Prasad, who also wrote the MATLAB code.

Project link: <https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_BplusTreeDatabaseImplementation>
