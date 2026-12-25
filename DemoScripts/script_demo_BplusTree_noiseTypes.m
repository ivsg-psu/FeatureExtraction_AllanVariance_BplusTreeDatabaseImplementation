%% script_demo_BplusTree_noiseTypes
% Demo: the B+ tree's Allan variance (AVAR) of three signals, white noise,
% a random walk, and their sum, shows which noise rules at which block
% length, and which block length is best for averaging.
%
% DRAFT, not yet seen by Sean Brennan (2026_12_25).
%
% How to run: first run script_demo_BplusTree from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_BplusTree_noiseTypes
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 4; script_demo_BplusTree_noiseTypes
%
% It shows its work as panels in one figure, played by
% fcn_BplusTree_demoPanels. It prints nothing to the Command Window. It
% ends when the reader presses Close (or q, or Escape) or closes the
% figure.
%
% The tree's results are read from the files Functions/bpTree_*AVAR.csv,
% which BplusTree.py wrote; no Python is needed.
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
secondsPerStep = 3; % how long each panel shows while playing

% The noise settings used for the stored signals, the same as in
% script_synthesizeNoise2TestBptree
powerSpectralDensity = 0.0004;  % of the white noise [unit^2 s]
randomWalkCoefficient = 0.02;   % [unit/sqrt(s)]
samplingFrequency = 50;         % [Hz]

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
goalText = sprintf('%s: read the kind of noise from the tree''s curve', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The tree's stored results, shortest block first. The columns are the row
% number, the AVAR and the interval; the one header line is skipped by
% number, so that every MATLAB release reads the same rows.
dataFolder = fileparts(which('fcn_BplusTree_demoPanels'));
readTree = @(fileName) sortrows(readmatrix(fullfile(dataFolder, fileName), 'NumHeaderLines', 1), 3);
whiteResults = readTree('bpTree_WNAVAR.csv');
walkResults = readTree('bpTree_RWAVAR.csv');
sumResults = readTree('bpTree_WNpRWAVAR.csv');

% What theory gives for blocks of m samples
whiteVariance = powerSpectralDensity*samplingFrequency;     % of one sample
stepVariance = randomWalkCoefficient^2/samplingFrequency;   % of one step of the walk
theoryIntervals = logspace(0, 5.2, 200)';
whiteTheory = whiteVariance./theoryIntervals;
walkTheory = stepVariance*(2*theoryIntervals.^2+1)./(6*theoryIntervals);

% The best block length for averaging: the lowest point of the sum. Theory
% puts it where s/m and q*m/3 are equal, at m = sqrt(3*s/q)
[~, lowestIndex] = min(sumResults(:,2));
bestIntervalTree = sumResults(lowestIndex,3);
bestIntervalTheory = sqrt(3*whiteVariance/stepVariance);

% What the drawing function needs, in one structure
sceneData.WhiteResults = whiteResults;
sceneData.WalkResults = walkResults;
sceneData.SumResults = sumResults;
sceneData.TheoryIntervals = theoryIntervals;
sceneData.WhiteTheory = whiteTheory;
sceneData.WalkTheory = walkTheory;
sceneData.LowestPoint = sumResults(lowestIndex,[3 2]);
sceneData.BestIntervalTheory = bestIntervalTheory;

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): tell from the Allan variance (AVAR) which kind of noise a signal holds'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({'Panel 2: white noise averages out, so its AVAR falls as the blocks get longer (dashed: theory)'}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: a random walk drifts away, so its AVAR rises as the blocks get longer'}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: a signal with both follows the white noise for short blocks and the random walk for long ones'}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: its lowest point is the best block length for averaging: %.0f samples in the tree, %.0f in theory.', ...
	bestIntervalTree, bestIntervalTheory); ...
	'The tree''s block lengths are about three times apart, so it finds the lowest point only roughly.'}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({'Panel 6 (summary): falling means white noise, rising means a random walk, and the lowest point lies between.'; ...
	'Notice: at the right, a level has only a few blocks, so the points scatter around the theory.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_BplusTree_demoPanels(panels, Goal=goalText, FigureTag='script_demo_BplusTree_noiseTypes', StartPanel=startPanel);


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
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage)
% Draws the scene up to a stage (1 the empty plot, 2 white noise, 3 the
% random walk, 4 their sum, 5 the lowest point) into cleared axes
stepLines = {};
set(demoAxes, 'XScale', 'log', 'YScale', 'log');
grid(demoAxes,'on');
xlim(demoAxes,[1 1e6]);
ylim(demoAxes,[1e-9 1]);
xlabel(demoAxes,'block length (samples)');
ylabel(demoAxes,'Allan variance (unit^2)');

whiteColor = [0.2 0.4 0.8];
walkColor = [0.1 0.5 0.2];
sumColor = [0.8 0.2 0.1];
if stage >= 2
	plot(demoAxes, sceneData.TheoryIntervals, sceneData.WhiteTheory, '--', 'Color', whiteColor, 'HandleVisibility', 'off');
	plot(demoAxes, sceneData.WhiteResults(:,3), sceneData.WhiteResults(:,2), 'o', 'Color', whiteColor, ...
		'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', 'White noise');
end
if stage >= 3
	plot(demoAxes, sceneData.TheoryIntervals, sceneData.WalkTheory, '--', 'Color', walkColor, 'HandleVisibility', 'off');
	plot(demoAxes, sceneData.WalkResults(:,3), sceneData.WalkResults(:,2), 's', 'Color', walkColor, ...
		'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', 'Random walk');
end
if stage >= 4
	plot(demoAxes, sceneData.TheoryIntervals, sceneData.WhiteTheory+sceneData.WalkTheory, '--', 'Color', sumColor, 'HandleVisibility', 'off');
	plot(demoAxes, sceneData.SumResults(:,3), sceneData.SumResults(:,2), '.', 'Color', sumColor, ...
		'MarkerSize', 22, 'DisplayName', 'Both together');
end
if stage >= 5
	plot(demoAxes, sceneData.LowestPoint(1), sceneData.LowestPoint(2), 'p', 'MarkerSize', 18, 'MarkerFaceColor', [1 0.8 0.1], ...
		'MarkerEdgeColor', 'k', 'DisplayName', 'Lowest point');
end
if stage >= 2
	legend(demoAxes);
end
end % Ends fcn_INTERNAL_drawScene
