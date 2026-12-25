# Demo: read the kind of noise from the tree's curve

*Script `DemoScripts/script_demo_BplusTree_noiseTypes.m`; it shows the stored results of `BplusTree.py` for three signals. Menu option 3 of `script_demo_BplusTree`. **Draft, not yet seen by Sean Brennan (2026-12-25).***

## How to run it

After `script_demo_BplusTree` has run once (it sets the path), type:
```
script_demo_BplusTree_noiseTypes
```
To open it at the combined signal, panel 4:
```
demoStartPanel = 4; script_demo_BplusTree_noiseTypes
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: tell the kind of noise from the Allan variance (AVAR) | Both axes are logarithmic |
| 2 of 6 | White noise | Its AVAR falls as the blocks get longer |
| 3 of 6 | A random walk | Its AVAR rises |
| 4 of 6 | Both together | It follows the larger of the two |
| 5 of 6 | The lowest point (a star) | 54 samples in the tree, 87 in theory: the tree's block lengths are about three times apart |
| 6 of 6 | The summary | At the right, with few blocks, the points leave the theory |

## The idea

For blocks of `m` samples, white noise of variance `s` gives an AVAR of `s/m`. A random walk whose steps have variance `q` gives about `q*m/3`. The sum is lowest where the two are equal:

```
bestIntervalTheory = sqrt(3*whiteVariance/stepVariance);
```

Averaging over that many samples removes most of the white noise before the drift takes over.

## The last panel

![Allan variance against block length for white noise, a random walk and both together, with theory as dashed lines and a star at the lowest point](../Images/DemoExplanation_noiseTypes_lastPanel.png)

## Try this

- Change `randomWalkCoefficient` to 0.002: only the dashed theory lines move, since the stored results belong to 0.02. The gap shows how AVAR tells the settings of a sensor's noise.

## Where it is tested

`Functions/test_BplusTree.py` checks that `BplusTree.py` gives all three stored results again (`TestStoredResults`).
