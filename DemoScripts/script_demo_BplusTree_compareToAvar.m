%% script_demo_BplusTree_compareToAvar
% Demo: the Allan variance (AVAR) that the B+ tree gave for a signal of
% 262145 samples, against the ordinary Allan variance of the same signal.
%
% DRAFT, not yet seen by Sean Brennan (2026_12_25).
%
% How to run: first run script_demo_BplusTree from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_BplusTree_compareToAvar
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 5; script_demo_BplusTree_compareToAvar
%
% It shows its work as panels in one figure, played by
% fcn_BplusTree_demoPanels. It prints nothing to the Command Window. It
% ends when the reader presses Close (or q, or Escape) or closes the
% figure.
%
% The tree's results are read from Functions/bpTree_WNpRWAVAR.csv, which
% BplusTree.py wrote; no Python is needed. The ordinary AVAR is computed
% here, from the same signal in Functions/test_data.csv.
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
secondsPerStep = 3;       % how long each panel shows while playing
secondsPerInterval = 0.5; % how long each new point of the ordinary AVAR shows
exampleInterval = 162;    % the block length shown on the signal, in samples
exampleBlocks = 10;       % how many of those blocks are shown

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
goalText = sprintf('%s: the tree against the ordinary Allan variance', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The signal (white noise plus a random walk) and the tree's stored results.
% The result file's columns are the row number, the AVAR and the interval;
% its one header line is skipped by number, so that every MATLAB release
% reads the same rows.
dataFolder = fileparts(which('fcn_BplusTree_demoPanels'));
testSignals = readmatrix(fullfile(dataFolder, 'test_data.csv'), 'NumHeaderLines', 1);
timeValues = testSignals(:,1);
signalValues = testSignals(:,4);
treeResults = sortrows(readmatrix(fullfile(dataFolder, 'bpTree_WNpRWAVAR.csv'), 'NumHeaderLines', 1), 3);
treeAvar = treeResults(:,2);
intervals = treeResults(:,3);

% The ordinary AVAR at the same intervals: cut the signal into blocks of
% equal length, take their means, then half the mean squared difference of
% neighbors
numIntervals = numel(intervals);
ordinaryAvar = zeros(numIntervals,1);
numBlocks = floor(numel(signalValues)./intervals);
for ith_interval = 1:numIntervals
	blocks = reshape(signalValues(1:intervals(ith_interval)*numBlocks(ith_interval)), intervals(ith_interval), []);
	ordinaryAvar(ith_interval) = 0.5*mean(diff(mean(blocks,1)).^2);
end

% How closely they agree, where a level has at least 50 blocks
avarRatio = treeAvar./ordinaryAvar;
flagManyBlocks = numBlocks >= 50;
largestDifference = max(abs(avarRatio(flagManyBlocks)-1));

% What the drawing function needs, in one structure
exampleIndices = 1:exampleInterval*exampleBlocks;
sceneData.TimeValues = timeValues;
sceneData.SignalValues = signalValues;
sceneData.ExampleTimes = reshape(timeValues(exampleIndices), exampleInterval, []);
sceneData.ExampleValues = reshape(signalValues(exampleIndices), exampleInterval, []);
sceneData.Intervals = intervals;
sceneData.NumBlocks = numBlocks;
sceneData.TreeAvar = treeAvar;
sceneData.OrdinaryAvar = ordinaryAvar;
sceneData.AvarRatio = avarRatio;

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): does the B+ tree give the same Allan variance (AVAR) as the ordinary calculation?'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): the test signal, %.0f samples at 50 Hz: white noise plus a random walk (every 50th sample shown)', numel(signalValues))}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: the ordinary way cuts the signal into equal blocks, here %.0f samples long, and takes each mean.', exampleInterval); ...
	'AVAR is half the mean squared step from one mean to the next.'}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: the same for blocks of other lengths gives the ordinary AVAR curve.'}, ...
	numIntervals, secondsPerInterval, drawStage(4)); ...
	fcn_INTERNAL_makePanel({'Panel 5: the tree''s results, one point per level of the tree, lie on that curve.'}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({'Panel 6: the ratio of the two. The number of blocks is written at each point.'; ...
	'With only a few long blocks, small differences in where the blocks are cut matter a lot.'}, ...
	1, secondsPerStep, drawStage(6)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 7 (summary): with 50 blocks or more, the tree and the ordinary AVAR agree within %.1f%%.', 100*largestDifference); ...
	'Notice: the curve is lowest near blocks of 100 samples. Averaging works best there.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_BplusTree_demoPanels(panels, Goal=goalText, FigureTag='script_demo_BplusTree_compareToAvar', StartPanel=startPanel);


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

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex)
% Draws the scene of a stage (1 the empty AVAR plot, 2 the signal, 3 blocks
% of the signal and their means, 4 the ordinary AVAR up to interval number
% stepIndex, 5 with the tree's points, 6 the ratio) into cleared axes.
stepLines = {};
grid(demoAxes,'on');

switch stage
	case 2
		plot(demoAxes, sceneData.TimeValues(1:50:end), sceneData.SignalValues(1:50:end), '-', 'Color', [0.2 0.4 0.8]);
		xlabel(demoAxes,'time (s)');
		ylabel(demoAxes,'signal (unit)');
	case 3
		plot(demoAxes, sceneData.ExampleTimes(:), sceneData.ExampleValues(:), '.', 'Color', [0.6 0.7 0.9], 'DisplayName', 'Samples');
		blockMeans = mean(sceneData.ExampleValues,1);
		meanTimes = [sceneData.ExampleTimes([1 end],:); nan(1,numel(blockMeans))];
		meanValues = [blockMeans; blockMeans; nan(1,numel(blockMeans))];
		plot(demoAxes, meanTimes(:), meanValues(:), '-', 'Color', [0.8 0.2 0.1], 'LineWidth', 4, 'DisplayName', 'Mean of each block');
		xlabel(demoAxes,'time (s)');
		ylabel(demoAxes,'signal (unit)');
		legend(demoAxes);
	case 6
		semilogx(demoAxes, sceneData.Intervals, sceneData.AvarRatio, 'o-', 'Color', [0.8 0.2 0.1], 'LineWidth', 2);
		text(demoAxes, sceneData.Intervals, sceneData.AvarRatio+0.08, compose('%d', sceneData.NumBlocks), 'HorizontalAlignment', 'center');
		set(demoAxes, 'XScale', 'log');
		xlim(demoAxes,[1 1e6]);
		ylim(demoAxes,[0 1.6]);
		xlabel(demoAxes,'block length (samples)');
		ylabel(demoAxes,'AVAR of the tree / ordinary AVAR');
	otherwise
		set(demoAxes, 'XScale', 'log', 'YScale', 'log');
		xlim(demoAxes,[1 1e6]);
		ylim(demoAxes,[1e-4 1]);
		xlabel(demoAxes,'block length (samples)');
		ylabel(demoAxes,'Allan variance (unit^2)');
		if stage >= 4
			numShown = numel(sceneData.Intervals);
			if 4 == stage
				numShown = stepIndex;
				stepLines = {sprintf('Blocks of %.0f samples: AVAR = %.2g', sceneData.Intervals(numShown), sceneData.OrdinaryAvar(numShown))};
			end
			plot(demoAxes, sceneData.Intervals(1:numShown), sceneData.OrdinaryAvar(1:numShown), '.-', 'Color', [0.2 0.4 0.8], ...
				'LineWidth', 2, 'MarkerSize', 18, 'DisplayName', 'Ordinary AVAR');
			if stage >= 5
				plot(demoAxes, sceneData.Intervals, sceneData.TreeAvar, 'o', 'Color', [0.8 0.2 0.1], ...
					'LineWidth', 2, 'MarkerSize', 11, 'DisplayName', 'B+ tree');
			end
			legend(demoAxes);
		end
end
end % Ends fcn_INTERNAL_drawScene
