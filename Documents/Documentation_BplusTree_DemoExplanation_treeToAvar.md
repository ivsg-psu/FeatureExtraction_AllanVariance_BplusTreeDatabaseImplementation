# Demo: from a tree of 17 samples to the Allan variance

*Script `DemoScripts/script_demo_BplusTree_treeToAvar.m`; it shows the method of `BplusTree.py` on a signal small enough to follow by eye. Menu option 1 of `script_demo_BplusTree`. **Draft, not yet seen by Sean Brennan (2026-12-25).***

## How to run it

After `script_demo_BplusTree` has run once (it sets the path), type:
```
script_demo_BplusTree_treeToAvar
```
To open it at the leaves, panel 3:
```
demoStartPanel = 3; script_demo_BplusTree_treeToAvar
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: how much the average changes from block to block | 17 samples |
| 2 of 6 | The tree that stores them: a root, three middle nodes, eight leaves | Every node covers neighboring samples |
| 3 of 6 (8 steps) | The mean of each leaf | Seven leaves of 2 samples, one of 3 |
| 4 of 6 (3 steps) | The mean of each middle node | Longer blocks, so the means differ less |
| 5 of 6 | The Allan variance (AVAR) of both levels (a box) | 3.64 for blocks of 2, 0.58 for blocks of 6 |
| 6 of 6 | The summary | A longer signal gives more levels, so more points on the curve |

## The idea

A B+ tree keeps its samples sorted and splits a node whenever it gets too full. So each level of the tree cuts the signal into blocks of similar length, which is what the Allan variance needs:

```
leafWeights = leafSizes(1:end-1).*leafSizes(2:end);
avarLeaves = sum(leafWeights.*diff(leafMeans).^2)/(2*sum(leafWeights));
```

The weights make a pair of large blocks count for more than a pair of small ones.

## The last panel

![The 17 samples as dots, with the mean of each leaf in red and of each middle node in green, and the two Allan variances in a box](../Images/DemoExplanation_treeToAvar_lastPanel.png)

## Try this

- Change `signalValues` to a steady rise, `(1:17)'`: the AVAR now grows with the block length.
- Give every sample the same value: both AVARs are 0.

## Where it is tested

`Functions/test_BplusTree.py` checks that `BplusTree.py` groups 17 samples as in panel 2 (`test_seventeen_samples`), and checks the same formula by hand on 11 samples (`test_unequal_nodes`).
