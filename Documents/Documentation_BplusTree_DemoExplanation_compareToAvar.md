# Demo: the tree against the ordinary Allan variance

*Script `DemoScripts/script_demo_BplusTree_compareToAvar.m`; it compares the stored results of `BplusTree.py` with an ordinary calculation. Menu option 2 of `script_demo_BplusTree`. **Draft, not yet seen by Sean Brennan (2026-12-25).***

## How to run it

After `script_demo_BplusTree` has run once (it sets the path), type:
```
script_demo_BplusTree_compareToAvar
```
To open it at the comparison, panel 5:
```
demoStartPanel = 5; script_demo_BplusTree_compareToAvar
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 7 | The goal: do both ways give the same Allan variance (AVAR)? | Both axes are logarithmic |
| 2 of 7 | The test signal: 262145 samples, white noise plus a random walk | Fast scatter on a slow drift |
| 3 of 7 | Ten blocks of 162 samples and their means | The means move much less than the samples |
| 4 of 7 (11 steps) | The ordinary AVAR, one block length at a time | It falls, then rises |
| 5 of 7 | The tree's results on top | The circles lie on the curve, except the last two |
| 6 of 7 | The ratio of the two, with the number of blocks | Close to 1 down to 20 blocks; not at 7 and 2 |
| 7 of 7 | The summary | Within 1.0% where there are at least 50 blocks |

## The idea

The ordinary way cuts the signal into equal blocks of `m` samples:

```
blockMeans = mean(reshape(signalValues(1:m*floor(end/m)), m, []), 1);
avar = 0.5*mean(diff(blockMeans).^2);
```

The tree's blocks are the nodes of one level. They are nearly equal in size, so the two agree while there are many blocks. At the top of the tree there are only a few nodes, their sizes differ more, and the two ways cut the signal in different places.

## The last panel

![The ordinary Allan variance as a blue curve and the tree's results as red circles on it, from blocks of 2 to 131072 samples](../Images/DemoExplanation_compareToAvar_lastPanel.png)

## Try this

- Change `exampleInterval` to 18: the block means in panel 3 scatter more.
- Read `bpTree_WNAVAR.csv` and column 2 of the signals instead, for white noise alone.

## Where it is tested

`Functions/test_BplusTree.py` checks that `BplusTree.py` gives the stored results again (`TestStoredResults`).
