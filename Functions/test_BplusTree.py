#!/usr/bin/env python3
# Tests for BplusTree.py. Run them from the Functions folder with:
#     python -m unittest -v test_BplusTree
#
# The expected answers do not come from BplusTree.py itself:
#   - the shapes of the trees are read from the figures in the Images folder
#   - the Allan variances (AVAR) of the short signals are worked out by hand below
#   - the long signals are compared with the bpTree_*AVAR.csv files in this folder
#
# The tests write nothing in the repository.
# The long test inserts 262145 samples three times, so it takes much longer than
# all the others together.

import csv
import os
import random
import subprocess
import sys
import tempfile
import unittest

import BplusTree

FUNCTIONS_FOLDER = os.path.dirname(os.path.abspath(__file__))
ORDER = 4   # Same order as in BplusTree.py: at most 4 children, or 3 samples in a leaf


def tree_from_values(values):
    # Insert the values in time order, with times 1, 2, 3, ...
    tree = BplusTree.BplusTree(ORDER)
    for i, value in enumerate(values):
        tree.insert(i + 1, value)
    return tree


def groups_at_level(tree, level):
    # The samples below each node of one level, as plain lists of numbers
    groups = []
    for node_data in BplusTree.leafDataAtNodeLevel(tree.root, level):
        groups.append([value for leaf_values in node_data for value in leaf_values])
    return groups


def nodes_at_level(node, level):
    if level == 0:
        return [node]
    nodes = []
    for child in node.children:
        nodes.extend(nodes_at_level(child, level - 1))
    return nodes


class TestTreeShape(unittest.TestCase):
    # In these tests each value equals its time, so the groups show where samples went

    def test_nine_samples(self):
        # Images/BplusTree_insert1.svg
        tree = tree_from_values(range(1, 10))
        self.assertEqual(BplusTree.treeDepth(tree.root), 2)
        self.assertEqual(groups_at_level(tree, 1), [[1, 2], [3, 4], [5, 6], [7, 8, 9]])

    def test_ten_samples_add_a_level(self):
        # Images/BplusTree_insert2.svg
        tree = tree_from_values(range(1, 11))
        self.assertEqual(BplusTree.treeDepth(tree.root), 3)
        self.assertEqual(groups_at_level(tree, 1), [[1, 2, 3, 4, 5, 6], [7, 8, 9, 10]])
        self.assertEqual(groups_at_level(tree, 2), [[1, 2], [3, 4], [5, 6], [7, 8], [9, 10]])

    def test_seventeen_samples(self):
        # Images/AVAR_BplusTree.svg
        tree = tree_from_values(range(1, 18))
        self.assertEqual(BplusTree.treeDepth(tree.root), 3)
        self.assertEqual([float(key) for key in tree.root.keys], [7, 13])
        self.assertEqual(groups_at_level(tree, 1),
                         [[1, 2, 3, 4, 5, 6], [7, 8, 9, 10, 11, 12], [13, 14, 15, 16, 17]])
        self.assertEqual(groups_at_level(tree, 2),
                         [[1, 2], [3, 4], [5, 6], [7, 8], [9, 10], [11, 12], [13, 14], [15, 16, 17]])

    def test_samples_inserted_out_of_order(self):
        # The tree must sort the samples by time, whatever the order they arrive in
        times = list(range(1, 201))
        random.Random(1).shuffle(times)     # The same shuffle at every run
        tree = BplusTree.BplusTree(ORDER)
        for time in times:
            tree.insert(time, 10 * time)

        depth = BplusTree.treeDepth(tree.root)
        for level in range(depth):
            for node in nodes_at_level(tree.root, level):
                # Every node keeps to the rules of a B+ tree of this order
                self.assertLess(len(node.keys), ORDER)
                self.assertEqual(node.check_leaf, level == depth - 1)
                if node.check_leaf:
                    self.assertEqual(len(node.children), len(node.keys))
                else:
                    self.assertEqual(len(node.children), len(node.keys) + 1)
                    for child in node.children:
                        self.assertIs(child.parent, node)

        # Walk along the bottom of the tree, from each leaf to the next
        leaf = nodes_at_level(tree.root, depth - 1)[0]
        found_times, found_values = [], []
        while leaf is not None:
            found_times.extend(float(key) for key in leaf.keys)
            for leaf_values in leaf.children:
                found_values.extend(leaf_values)
            leaf = leaf.nextKey
        self.assertEqual(found_times, list(range(1, 201)))
        self.assertEqual(found_values, [10 * time for time in range(1, 201)])


class TestFind(unittest.TestCase):

    def test_find(self):
        # Reading the code shows that find uses "values", which a node does not have,
        # so this test is expected to stop with an AttributeError until find is
        # repaired (W002 in Documents/Claude/work_queue.md).
        # In find(value, key) the names are swapped compared with insert(key, value):
        # the time comes first in both.
        tree = BplusTree.BplusTree(ORDER)
        tree.insert(1, 5)
        self.assertTrue(tree.find(1, 5))
        self.assertFalse(tree.find(1, 6))   # The time exists, with another value
        self.assertFalse(tree.find(2, 5))   # The time does not exist


class TestAllanVariance(unittest.TestCase):

    def test_equal_nodes(self):
        # Four nodes of two samples, with means 2, 4, 4 and 5.
        # Squared differences of neighbors: 4, 0 and 1. Half their mean: 5/6.
        tree = tree_from_values([1, 3, 2, 6, 4, 4, 9, 1])
        avar, intervals = BplusTree.AVAR_calculation_All_Levels(tree.root)
        self.assertEqual(intervals, [2])
        self.assertEqual(len(avar), 1)
        self.assertAlmostEqual(avar[0], 5 / 6, places=12)

    def test_unequal_nodes(self):
        # Eleven samples, grouped as in Images/BplusTree_insert3.svg.
        # Each squared difference is weighted by the product of the two node sizes.
        # Upper level: means 23/6 and 21/5, so AVAR = (11/30)^2 / 2 = 121/1800.
        # Leaves: means 2, 5/2, 7, 4, 13/3 and sizes 2, 2, 2, 2, 3, so
        #   AVAR = (4*(1/4) + 4*(81/4) + 4*9 + 6*(1/9)) / (2*(4+4+4+6)) = 89/27.
        # Interval: the mean node size, rounded. 11/2 = 5.5 gives 6, 11/5 = 2.2 gives 2.
        tree = tree_from_values([3, 1, 4, 1, 5, 9, 2, 6, 5, 3, 5])
        avar, intervals = BplusTree.AVAR_calculation_All_Levels(tree.root)
        self.assertEqual(intervals, [6, 2])
        self.assertEqual(len(avar), 2)
        self.assertAlmostEqual(avar[0], 121 / 1800, places=12)
        self.assertAlmostEqual(avar[1], 89 / 27, places=12)

    def test_constant_signal(self):
        # A signal that never changes has no Allan variance at any level
        tree = tree_from_values([7] * 50)
        avar, intervals = BplusTree.AVAR_calculation_All_Levels(tree.root)
        self.assertEqual(len(avar), BplusTree.treeDepth(tree.root) - 1)
        for level_avar in avar:
            self.assertEqual(level_avar, 0)


class TestStoredResults(unittest.TestCase):

    def check_column(self, column, result_file):
        # Recompute one stored result from test_data.csv
        tree = BplusTree.BplusTree(ORDER)
        with open(os.path.join(FUNCTIONS_FOLDER, 'test_data.csv'), newline='') as file:
            for row in csv.DictReader(file):
                tree.insert(float(row['Time']), float(row[column]))
        avar, intervals = BplusTree.AVAR_calculation_All_Levels(tree.root)

        with open(os.path.join(FUNCTIONS_FOLDER, result_file), newline='') as file:
            stored = list(csv.DictReader(file))
        self.assertEqual(intervals, [int(row['correlation_interval']) for row in stored])
        self.assertEqual(len(avar), len(stored))
        for computed, row in zip(avar, stored):
            expected = float(row['AVAR'])
            # Equal to one part in a million; the last digits may differ by computer
            self.assertAlmostEqual(computed / expected, 1, delta=1e-6)

    def test_white_noise(self):
        self.check_column('WhiteNoise', 'bpTree_WNAVAR.csv')

    def test_random_walk(self):
        self.check_column('RandomWalk', 'bpTree_RWAVAR.csv')

    def test_white_noise_plus_random_walk(self):
        self.check_column('White_Random', 'bpTree_WNpRWAVAR.csv')


class TestImport(unittest.TestCase):

    def test_import_writes_nothing(self):
        # Import BplusTree in a separate Python, started in an empty folder
        environment = dict(os.environ)
        environment['PYTHONPATH'] = FUNCTIONS_FOLDER
        environment['PYTHONDONTWRITEBYTECODE'] = '1'
        environment['MPLBACKEND'] = 'Agg'   # No plot window, whatever happens
        with tempfile.TemporaryDirectory() as empty_folder:
            exit_code = subprocess.call([sys.executable, '-c', 'import BplusTree'],
                                        cwd=empty_folder, env=environment)
            self.assertEqual(exit_code, 0)
            self.assertEqual(os.listdir(empty_folder), [])


if __name__ == '__main__':
    unittest.main()
