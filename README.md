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

2. For the tree: Python 3 with the packages `pandas` and `matplotlib`.
3. For the test signals and the comparison: MATLAB R2019a or newer, with the Statistics and Machine Learning Toolbox.

No other IVSG repo is needed. The MATLAB functions used here are copies of functions whose home is the AllanVarianceClassLibrary repo; corrections to them are made there.

## Repo Structure

- `Functions/`: all code, the test signals (`test_data.csv`) and the results of the tree (`bpTree_WNAVAR.csv`, `bpTree_RWAVAR.csv`, `bpTree_WNpRWAVAR.csv`).
- `Images/`: the figures, as `.svg` and `.eps`, and the MATLAB plots as `.fig` and `.eps`.
- `Documents/`: notes on the work in this repo.

In the file names, WN stands for white noise, RW for random walk, and WNpRW for white noise plus random walk.

## Functions

### Python: `BplusTree.py`

- `BplusTree`: the tree. `insert(key, value)` adds one sample, with its time as the key.
- `treeDepth`: the number of levels, the root included.
- `leafDataAtNodeLevel`: the samples below each node of one level.
- `AVAR_calculation_at_level`: the AVAR and the correlation interval of one level.
- `AVAR_calculation_All_Levels`: the same for every level below the root, longest interval first.
- `printBTree`, `printBTreeChild`: print the times, or the samples, of all leaves.

### MATLAB scripts

- `script_synthesizeNoise2TestBptree`: makes the three test signals and plots them.
- `script_compareBtreeWithFavar`: plots the AVAR from the tree against the FAVAR estimate and its 95% confidence bounds.

### MATLAB functions

- `fcn_AVAR_favar`: the FAVAR algorithm, a fast way to compute the AVAR for correlation intervals that are powers of 2.
- `fcn_AVAR_avarEmpiricalConfidenceCurves`: the FAVAR estimate with its confidence bounds.
- `fcn_AVAR_empiricalDOFofAVARofNoise`: the degrees of freedom behind those bounds, by noise type.
- `fcn_AVAR_generateWhiteNoise`, `fcn_AVAR_generateRandomWalk`: the noise generators.
- `fcn_AVAR_checkInputsToFunctions`: the input checks that the other functions share.

## Usage

### Use the tree on your own data

```python
from BplusTree import BplusTree, AVAR_calculation_All_Levels

tree = BplusTree(4)
for time, value in samples:         # samples: your own pairs of time and value
    tree.insert(time, value)
avar, intervals = AVAR_calculation_All_Levels(tree.root)
```

The times must all be different (see [Known Limits](#known-limits)).

### Repeat the comparison

Run every step from the `Functions` folder, because the files are opened by name only.

1. **Test signals.** `test_data.csv` is already in the repo: 262145 samples at 50 Hz. To make it again, set `flag_save = true` in `script_synthesizeNoise2TestBptree.m` and run that script in MATLAB. This overwrites the file.
2. **The tree's estimate.** Run

   ```sh
   python BplusTree.py
   ```

   It reads the white noise plus random walk signal, **overwrites** `bpTree_WNpRWAVAR.csv`, saves a plot as `AVAR_whiterandom.png` and shows it. The white noise and the random walk have their own blocks of code near the end of the file, commented out. Use one block at a time: all three fill the same tree.
3. **The comparison.** Run `script_compareBtreeWithFavar` in MATLAB. It clears the workspace and closes all figures first, then draws the comparison for each of the three signals.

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

The tests compare the tree's shape with the figures above, the AVAR of short signals with values worked out by hand, and the AVAR of the three test signals with the stored results. They write nothing in the repo.

**Status, December 2026:** the tests are written but have not been run yet. `test_find` is expected to fail until `find` is repaired (next section). The MATLAB functions have no tests in this repo.

## Known Limits

- **Repeated times.** Two samples with the same time are stored together and counted as one, so the node's mean comes out wrong. Give every sample its own time.
- **`BplusTree.find`** does not work: it uses a part of the node that does not exist. Nothing else in the repo calls it.
- **Blocks do not overlap** in the tree, while FAVAR uses overlapping blocks. The tree's estimate therefore scatters more, mostly at long intervals.

## License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for more information.

## Contact

Sean Brennan - sbrennan@psu.edu

The tree was written by Rinith Pakala and updated by Satya Prasad, who also wrote the MATLAB code.

Project link: <https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_BplusTreeDatabaseImplementation>
