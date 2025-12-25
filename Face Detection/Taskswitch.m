clc, clear

% Stimulus definitions for baseline condition
letters = {'b', 'i', 'n', 'v'};
shapes = {'cross', 'hexagon', 'parallelogram', 'triangle'};

% to Create all possible trial combinations, we diffrentiate between:
% OMO_dimension: 1=letters, 2=shapes (2 ta)
% OMO_stimulus: which letter/shape is the different one (4 ta)
% OMO_location: where OMO appears (4 ta)
% distractor_stimulus: what the other 3 are ( 3 ta)



max_combinations = 2 * 4 * 4 * 3; % max possible combinations
trial_combinations = zeros(max_combinations, 4);% Pre-allocate for efficiency
combo_count = 0;

for omo_dim = 1:2  % letters or shapes
    for omo_stim = 1:4  % which stimulus is the odd one
        for omo_loc = 1:4  % location of odd stimulus
            for dist_stim = 1:4  % what the distractors are
                if omo_stim ~= dist_stim  % odd one must be different
                    combo_count = combo_count + 1;
                    trial_combinations(combo_count, :) = [omo_dim, omo_stim, omo_loc, dist_stim];
                end
            end
        end
    end
end

% Trim to actual size
trial_combinations = trial_combinations(1:combo_count, :);

% Generate 128 trials 
nTrials = 128;
trial_order = zeros(nTrials, 4); 
idx = 1;

while idx <= nTrials
    remaining = nTrials - idx + 1;
    if remaining >= size(trial_combinations, 1)
        end_idx = idx + size(trial_combinations, 1) - 1;
        trial_order(idx:end_idx, :) = trial_combinations;
        idx = end_idx + 1;
    else
        trial_order(idx:end, :) = trial_combinations(1:remaining, :);
        break;
    end
end

% Shuffling the trials
shuffle_idx = randperm(nTrials);
trial_order = trial_order(shuffle_idx, :);

% data storage
reactiontime = nan(1, nTrials);
response = nan(1, nTrials);  % 1-4 for location responses
accuracy = nan(1, nTrials);
trial_data = trial_order;

% Get user code
usercode = input('Enter your code: ', 's');

% now entering psychtoolbox
commandwindow;
Screen('Preference', 'SkipSyncTests', 1);
[wPtr, rect] = Screen('OpenWindow', max(Screen('Screens')), [0 0 0]); %[0 0 1500 1000]);  % Black background

W = rect(3);
H = rect(4);

% Define positions for 4 stimuli (Ofogi)
margin = 0.15;
stim_size = 0.15 * min(W, H);
fontsize = round(stim_size * 0.8);

positions = [
    W * (0.5 - margin), H * (0.5 - margin);  % position 1
    W * (0.5 + margin), H * (0.5 - margin);  % position 2
    W * (0.5 - margin), H * (0.5 + margin);  % position 3
    W * (0.5 + margin), H * (0.5 + margin)   % position 4
];

% Instructions
Screen('TextSize', wPtr, 24);
instructions = 'Find the odd stimulus and press the corresponding key:\n\nA = Position 1 (leftmost)\nS = Position 2\nD = Position 3\nF = Position 4 (rightmost)\n\nPress any key to start...';
DrawFormattedText(wPtr, instructions, 'center', 'center', [255 255 255]);  % White text
Screen('Flip', wPtr);
KbStrokeWait;

% Main experiment loop
for trial = 1:nTrials
    
    % Get trial parameters
    omo_dim = trial_data(trial, 1);      % 1=letters, 2=shapes
    omo_stim = trial_data(trial, 2);     % which stimulus is odd
    omo_loc = trial_data(trial, 3);      % where odd stimulus goes
    dist_stim = trial_data(trial, 4);    % what distractors are
    
    % Prepare stimuli for this trial
    if omo_dim == 1  % letters
        stimuli = cell(1, 4);
        odd_stimulus = letters{omo_stim};
        dist_stimulus = letters{dist_stim};
        
        for pos = 1:4
            if pos == omo_loc
                stimuli{pos} = odd_stimulus;
            else
                stimuli{pos} = dist_stimulus;
            end
        end
    else  % shapes
        stimuli = cell(1, 4);
        odd_stimulus = shapes{omo_stim};
        dist_stimulus = shapes{dist_stim};
        
        for pos = 1:4
            if pos == omo_loc
                stimuli{pos} = odd_stimulus;
            else
                stimuli{pos} = dist_stimulus;
            end
        end
    end
    
    % Fixation cross
    DrawFormattedText(wPtr, '+', 'center', 'center', [255 255 255]);  % White cross
    Screen('Flip', wPtr);
    WaitSecs(0.5);
    
    % Present stimuli
    Screen('FillRect', wPtr, [0 0 0]);  % clear screen to black
    Screen('TextSize', wPtr, fontsize);
    
    for pos = 1:4
        cx = positions(pos, 1);
        cy = positions(pos, 2);
        
        if omo_dim == 1  % letters - draw white text
            DrawFormattedText(wPtr, stimuli{pos}, cx - stim_size/4, cy, [255 255 255]);
        else  % shapes - draw with FramePoly
            switch stimuli{pos}
                case 'cross'
                    % Draw a cross using lines
                    cross_size = stim_size/3;
                    Screen('DrawLine', wPtr, [255 255 255], cx-cross_size, cy, cx+cross_size, cy, 3);
                    Screen('DrawLine', wPtr, [255 255 255], cx, cy-cross_size, cx, cy+cross_size, 3);
                    
                case 'hexagon'
                    % Draw hexagon using FramePoly
                    hex_size = stim_size/3;
                    angles = 0:60:300;  % 6 points
                    hex_x = cx + hex_size * cosd(angles);
                    hex_y = cy + hex_size * sind(angles);
                    hex_points = [hex_x; hex_y];
                    Screen('FramePoly', wPtr, [255 255 255], hex_points', 3);
                    
                case 'parallelogram'
                    % Draw parallelogram using FramePoly
                    para_size = stim_size/3;
                    para_points = [cx - para_size, cy - para_size/2;
                                   cx + para_size/2, cy - para_size/2;
                                   cx + para_size, cy + para_size/2;
                                   cx - para_size/2, cy + para_size/2];
                    Screen('FramePoly', wPtr, [255 255 255], para_points, 3);
                    
                case 'triangle'
                    % Draw triangle using FramePoly
                    tri_size = stim_size/3;
                    tri_points = [cx, cy - tri_size;
                                  cx - tri_size, cy + tri_size/2;
                                  cx + tri_size, cy + tri_size/2];
                    Screen('FramePoly', wPtr, [255 255 255], tri_points, 3);
            end
        end
    end
    
    Screen('Flip', wPtr);
    
    % Collect response
    RestrictKeysForKbCheck([KbName('a'), KbName('s'), KbName('d'), KbName('f')]);
    
    start_time = GetSecs;
    keyWasPressed = false;
    
    while ~keyWasPressed
        [pressed, ~, keycode] = KbCheck;
        if pressed
            rt = GetSecs - start_time;
            if keycode(KbName('a'))
                response(trial) = 1;  % position 1
            elseif keycode(KbName('s'))
                response(trial) = 2;  % position 2
            elseif keycode(KbName('d'))
                response(trial) = 3;  % position 3
            elseif keycode(KbName('f'))
                response(trial) = 4;  % position 4
            end
            reactiontime(trial) = rt;
            keyWasPressed = true;
        end
    end
    
    % Check accuracy
    if response(trial) == omo_loc
        accuracy(trial) = 1;
    else
        accuracy(trial) = 0;
    end
    
    % Inter-trial interval
    Screen('FillRect', wPtr, [0 0 0]);  % Black screen
    Screen('Flip', wPtr);
    WaitSecs(0.5);
    
    % Progress feedback every 32 trials
    if mod(trial, 32) == 0
        progress_text = sprintf('Progress: %d/%d trials completed\n\nPress any key to continue...', trial, nTrials);
        DrawFormattedText(wPtr, progress_text, 'center', 'center', [255 255 255]);  % White text
        Screen('Flip', wPtr);
        KbStrokeWait;
    end
end

% Close screen
sca;

% Calculate overall accuracy
overall_accuracy = mean(accuracy) * 100;
mean_rt = mean(reactiontime, 'omitnan');

fprintf('Experiment completed!\n');
fprintf('Overall accuracy: %.1f%%\n', overall_accuracy);
fprintf('Mean reaction time: %.3f seconds\n', mean_rt);

% Save data
AllData = [trial_data, response(:), accuracy(:), reactiontime(:)];
% Columns: OMO_dimension, OMO_stimulus, OMO_location, distractor_stimulus, response, accuracy, reaction_time

save([usercode '_baseline.mat'], 'AllData', 'letters', 'shapes');

% Simple analysis plot
figure;
subplot(2,2,1);
histogram(reactiontime, 20);
xlabel('Reaction Time (s)');
ylabel('Frequency');
title('Reaction Time Distribution');

subplot(2,2,2);
bar([mean(accuracy(trial_data(:,1)==1)), mean(accuracy(trial_data(:,1)==2))]);
set(gca, 'XTickLabel', {'Letters', 'Shapes'});
ylabel('Accuracy');
title('Accuracy by Stimulus Type');

subplot(2,2,3);
accuracy_by_position = [mean(accuracy(trial_data(:,3)==1)), mean(accuracy(trial_data(:,3)==2)), ...
                       mean(accuracy(trial_data(:,3)==3)), mean(accuracy(trial_data(:,3)==4))];
bar(accuracy_by_position);
set(gca, 'XTickLabel', {'Pos1', 'Pos2', 'Pos3', 'Pos4'});
ylabel('Accuracy');
title('Accuracy by OMO Position');

subplot(2,2,4);
rt_by_position = [mean(reactiontime(trial_data(:,3)==1), 'omitnan'), mean(reactiontime(trial_data(:,3)==2), 'omitnan'), ...
                  mean(reactiontime(trial_data(:,3)==3), 'omitnan'), mean(reactiontime(trial_data(:,3)==4), 'omitnan')];
bar(rt_by_position);
set(gca, 'XTickLabel', {'Pos1', 'Pos2', 'Pos3', 'Pos4'});
ylabel('Reaction Time (s)');
title('RT by OMO Position');

sgtitle(sprintf('Baseline Task Results - %s', usercode));

fprintf('\nData saved as: %s_baseline.mat\n', usercode);