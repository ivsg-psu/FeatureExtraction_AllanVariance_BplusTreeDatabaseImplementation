%% script_demo_BplusTree_treeToAvar
% Demo: how a B+ tree of 17 samples gives the Allan variance (AVAR) at two
% block lengths, one for each level below the root.
%
% DRAFT, not yet seen by Sean Brennan (2026_12_25).
%
% How to run: first run script_demo_BplusTree from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_BplusTree_treeToAvar
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_BplusTree_treeToAvar
%
% It shows its work as panels in one figure, played by
% fcn_BplusTree_demoPanels. It prints nothing to the Command Window. It
% ends when the reader presses Close (or q, or Escape) or closes the
% figure.
%
% The tree is the one in Images/AVAR_BplusTree.svg. Its grouping is written
% below by hand, because the tree itself is in Python; test_BplusTree.py
% checks that BplusTree.py makes the same groups.
%
% This script was written on 2026_12_25 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script, in draft form

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 3;   % how long each panel shows while playing
secondsPerBlock = 1;  % how long each block shows, in the panels that add them one by one
signalValues = [3 1 4 1 5 9 2 6 5 3 5 8 9 7 9 3 2]'; % 17 samples, one per time step
leafSizes = [2 2 2 2 2 2 2 3];  % samples in each leaf of the tree
middleSizes = [6 6 5];          % samples below each node of the middle level

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_BplusTree_demoPanels','file')
	error('Run script_demo_BplusTree first, from the repo root: it puts this repo''s folders on the path.');
end

%% The goal, and the panel to start at
% The menu sets demoMenuChoice just before it runs this script, so the
% figure carries the option's number. A reader (or an explanation file)
% may set demoStartPanel to open the demo at that panel.
if exist('demoMenuChoice','var')
	demoLabel = sprintf('Demo %s', demoMenuChoice);
	clear demoMenuChoice
else
	demoLabel = 'Demo';
end
goalText = sprintf('%s: from a tree of 17 samples to the Allan variance', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The mean of each block (tree node), then the Allan variance of the level:
% half the mean squared difference between neighboring blocks, each pair
% weighted by the product of its two block sizes
leafMeans = fcn_INTERNAL_blockMeans(signalValues, leafSizes);
middleMeans = fcn_INTERNAL_blockMeans(signalValues, middleSizes);
leafWeights = leafSizes(1:end-1).*leafSizes(2:end);
middleWeights = middleSizes(1:end-1).*middleSizes(2:end);
avarLeaves = sum(leafWeights.*diff(leafMeans).^2)/(2*sum(leafWeights));
avarMiddle = sum(middleWeights.*diff(middleMeans).^2)/(2*sum(middleWeights));

% The block length reported for a level is the mean block size, rounded
intervalLeaves = round(mean(leafSizes));
intervalMiddle = round(mean(middleSizes));

% What the drawing function needs, in one structure
sceneData.SignalValues = signalValues;
sceneData.LeafSizes = leafSizes;
sceneData.MiddleSizes = middleSizes;
sceneData.LeafMeans = leafMeans;
sceneData.MiddleMeans = middleMeans;
sceneData.AvarText = { ...
	sprintf('Leaves: block length %.0f, AVAR = %.2f', intervalLeaves, avarLeaves); ...
	sprintf('Middle level: block length %.0f, AVAR = %.2f', intervalMiddle, avarMiddle)};

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): how much does the average of this signal change from one block of samples to the next?'; ...
	'The Allan variance (AVAR) answers that for each block length.'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({'Panel 2 (setup): the 17 samples are stored in a B+ tree, sorted by time.'; ...
	'The tree was made for searching, but every node is also a block of neighboring samples.'}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: each leaf, at the bottom of the tree, is a short block. Take its mean.'}, ...
	numel(leafSizes), secondsPerBlock, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: each node of the middle level covers two or three leaves, so it is a longer block.'}, ...
	numel(middleSizes), secondsPerBlock, drawStage(4)); ...
	fcn_INTERNAL_makePanel({'Panel 5: AVAR is half the mean squared step from one block''s mean to the next.'; ...
	'Pairs of larger blocks count for more, because the blocks are not all the same size.'}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): one tree gives one AVAR per level: %.2f for blocks of %.0f, %.2f for blocks of %.0f.', ...
	avarLeaves, intervalLeaves, avarMiddle, intervalMiddle); ...
	'Notice: a longer signal makes a taller tree, and so more points on the AVAR curve, with no extra sorting.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_BplusTree_demoPanels(panels, Goal=goalText, FigureTag='script_demo_BplusTree_treeToAvar', StartPanel=startPanel);


%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_makePanel
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction)
% One panel, with the fields fcn_BplusTree_demoPanels reads
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_blockMeans
function blockMeans = fcn_INTERNAL_blockMeans(signalValues, blockSizes)
% The mean of each block, for blocks of the given sizes, one after the other
blockOfSample = repelem(1:numel(blockSizes), blockSizes)';
blockMeans = accumarray(blockOfSample, signalValues, [], @mean)';
end % Ends fcn_INTERNAL_blockMeans

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex)
% Draws the scene of a stage (1 the signal, 2 the tree, 3 the means of the
% leaves, 4 the means of the middle level, 5 both with the results) into
% cleared axes. At stages 3 and 4, stepIndex is how many blocks are shown.
stepLines = {};
numSamples = numel(sceneData.SignalValues);

if 2 == stage
	fcn_INTERNAL_drawTree(demoAxes, sceneData);
	return;
end

grid(demoAxes,'on');
xlim(demoAxes,[0 numSamples+1]);
ylim(demoAxes,[0 12]);
xlabel(demoAxes,'sample number (time)');
ylabel(demoAxes,'signal');
plot(demoAxes, 1:numSamples, sceneData.SignalValues, '.', 'Color', [0.2 0.4 0.8], 'MarkerSize', 20, 'DisplayName', 'Samples');

leafColor = [0.8 0.2 0.1];
middleColor = [0.1 0.5 0.2];
if 3 == stage
	fcn_INTERNAL_drawMeans(demoAxes, sceneData.LeafSizes, sceneData.LeafMeans, stepIndex, leafColor, 'Mean of each leaf');
	stepLines = {sprintf('Leaf %.0f: %.0f samples, mean %.2f', stepIndex, sceneData.LeafSizes(stepIndex), sceneData.LeafMeans(stepIndex))};
elseif 4 == stage
	fcn_INTERNAL_drawMeans(demoAxes, sceneData.MiddleSizes, sceneData.MiddleMeans, stepIndex, middleColor, 'Mean of each middle node');
	stepLines = {sprintf('Middle node %.0f: %.0f samples, mean %.2f', stepIndex, sceneData.MiddleSizes(stepIndex), sceneData.MiddleMeans(stepIndex))};
elseif 5 == stage
	fcn_INTERNAL_drawMeans(demoAxes, sceneData.LeafSizes, sceneData.LeafMeans, inf, leafColor, 'Mean of each leaf');
	fcn_INTERNAL_drawMeans(demoAxes, sceneData.MiddleSizes, sceneData.MiddleMeans, inf, middleColor, 'Mean of each middle node');
	text(demoAxes, 0.02, 0.97, sceneData.AvarText, 'Units', 'normalized', ...
		'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', 'BackgroundColor', 'w', 'EdgeColor', 'k');
end
legend(demoAxes);
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_drawMeans
function fcn_INTERNAL_drawMeans(demoAxes, blockSizes, blockMeans, numShown, lineColor, lineName)
% Each block's mean as a flat line over its samples, up to block numShown
lastSamples = cumsum(blockSizes);
firstSamples = lastSamples - blockSizes + 1;
for ith_block = 1:min(numShown, numel(blockSizes))
	meanLine = plot(demoAxes, [firstSamples(ith_block)-0.4 lastSamples(ith_block)+0.4], blockMeans(ith_block)*[1 1], '-', ...
		'Color', lineColor, 'LineWidth', 4, 'DisplayName', lineName);
	if ith_block > 1
		meanLine.HandleVisibility = 'off'; % one legend entry for all blocks
	end
end
end % Ends fcn_INTERNAL_drawMeans

%% fcn_INTERNAL_drawTree
function fcn_INTERNAL_drawTree(demoAxes, sceneData)
% The tree: a box per node, with the samples it covers, over those samples
numSamples = numel(sceneData.SignalValues);
xlim(demoAxes,[0 numSamples+1]);
ylim(demoAxes,[-0.5 2.6]);
xlabel(demoAxes,'sample number (time)');
set(demoAxes, 'YTick', [0 1 2], 'YTickLabel', {'leaves','middle','root'});

leafEnds = cumsum(sceneData.LeafSizes);
leafStarts = leafEnds - sceneData.LeafSizes + 1;
middleEnds = cumsum(sceneData.MiddleSizes);
middleStarts = middleEnds - sceneData.MiddleSizes + 1;
rootX = (numSamples+1)/2;

% Lines first, so the boxes cover their ends
for ith_middle = 1:numel(middleEnds)
	middleX = (middleStarts(ith_middle)+middleEnds(ith_middle))/2;
	plot(demoAxes, [rootX middleX], [2 1], '-', 'Color', [0.5 0.5 0.5]);
	for ith_leaf = find(leafStarts>=middleStarts(ith_middle) & leafEnds<=middleEnds(ith_middle))
		plot(demoAxes, [middleX (leafStarts(ith_leaf)+leafEnds(ith_leaf))/2], [1 0], '-', 'Color', [0.5 0.5 0.5]);
	end
end
for ith_leaf = 1:numel(leafEnds)
	fcn_INTERNAL_drawNode(demoAxes, leafStarts(ith_leaf), leafEnds(ith_leaf), 0, [0.8 0.2 0.1]);
end
for ith_middle = 1:numel(middleEnds)
	fcn_INTERNAL_drawNode(demoAxes, middleStarts(ith_middle), middleEnds(ith_middle), 1, [0.1 0.5 0.2]);
end
fcn_INTERNAL_drawNode(demoAxes, 1, numSamples, 2, [0 0 0]);
end % Ends fcn_INTERNAL_drawTree

%% fcn_INTERNAL_drawNode
function fcn_INTERNAL_drawNode(demoAxes, firstSample, lastSample, height, edgeColor)
% One node: a box centered over its samples, labeled with their numbers
centerX = (firstSample+lastSample)/2;
halfWidth = 0.9;
if height > 0
	halfWidth = 1.6;
end
patch(demoAxes, centerX+halfWidth*[-1 1 1 -1], height+0.2*[-1 -1 1 1], 'w', 'EdgeColor', edgeColor, 'LineWidth', 2);
text(demoAxes, centerX, height, sprintf('%.0f-%.0f', firstSample, lastSample), 'HorizontalAlignment', 'center');
end % Ends fcn_INTERNAL_drawNode
