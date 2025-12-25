function OMO_Experiment1()
    % Odd-Man-Out Task - Experiment 1 Implementation
    % Based on Ravizza & Carter (2008)
    
    clear; clc; close all;
    
    % Check if Psychtoolbox is available
    try
        Screen('Version');
    catch
        fprintf('Psychtoolbox not found. Running in simulation mode.\n');
        SIMULATION_MODE = true;
    end
    
    %% Configuration
    config = setupConfiguration();
    
    %% Initialize display
    if ~exist('SIMULATION_MODE', 'var')
        [w, rect] = initializeScreen();
    else
        w = []; rect = [0 0 800 600];
    end
    
    %% Get participant info
    participant_id = input('Enter participant ID: ', 's');
    if isempty(participant_id)
        participant_id = sprintf('P%03d', randi(999));
    end
    
    fprintf('\n=== ODD-MAN-OUT EXPERIMENT ===\n');
    fprintf('Participant: %s\n', participant_id);
    fprintf('Date: %s\n\n', datestr(now));
    
    %% Run experiment
    all_data = struct();
    
    % Randomize condition order
    if rand < 0.5
        condition_order = {'baseline', 'perceptual', 'rule'};
    else
        condition_order = {'rule', 'baseline', 'perceptual'};
    end
    
    fprintf('Condition order: %s\n\n', strjoin(condition_order, ' → '));
    
    for i = 1:length(condition_order)
        condition = condition_order{i};
        fprintf('=== CONDITION %d: %s ===\n', i, upper(condition));
        
        % Special training for rule condition
        if strcmp(condition, 'rule')
            fprintf('Starting S-R mapping training...\n');
            training_success = trainSRMappings(w, rect, config);
            if ~training_success
                fprintf('Training failed. Skipping rule condition.\n');
                continue;
            end
        end
        
        % Run condition
        condition_data = runCondition(w, rect, config, condition);
        all_data.(condition) = condition_data;
        
        % Short break
        if i < length(condition_order)
            fprintf('\nTake a short break. Press any key to continue...\n');
            if ~exist('SIMULATION_MODE', 'var')
                KbStrokeWait();
            else
                pause(1);
            end
        end
    end
    
    %% Cleanup
    if ~exist('SIMULATION_MODE', 'var')
        Screen('CloseAll');
    end
    
    %% Analyze and save results
    results = analyzeResults(all_data, participant_id);
    saveResults(all_data, results, participant_id);
    
    fprintf('\n=== EXPERIMENT COMPLETED ===\n');
    displaySummary(results);
end

function config = setupConfiguration()
    % Setup experiment configuration
    
    config = struct();
    
    % Stimuli for baseline and perceptual conditions
    config.baseline_letters = {'b', 'i', 'n', 'v'};
    config.baseline_shapes = {'cross', 'hex', 'para', 'tri'};
    
    % Stimuli for rule condition  
    config.rule_letters = {'o', 's', 't', 'x'};
    config.rule_shapes = {'circle', 'diamond', 'pentagon', 'square'};
    
    % Response mappings
    config.spatial_keys = [49, 50, 51, 52]; % Keys '1', '2', '3', '4'
    config.letter_keys = [115, 120, 116, 111]; % 's', 'x', 't', 'o'
    config.shape_keys = [99, 100, 112, 113]; % 'c', 'd', 'p', 'q'
    
    % Trial counts
    config.baseline_trials = 128;
    config.switching_trials = 256;
    
    % Timing
    config.ITI = 0.5; % 500ms
    config.switch_probability = 0.5;
    
    % Display parameters
    config.text_size = 40;
    config.text_color = [255 255 255];
    config.bg_color = [50 50 50];
    
    fprintf('Configuration loaded.\n');
end

function [w, rect] = initializeScreen()
    % Initialize Psychtoolbox screen
    
    Screen('Preference', 'SkipSyncTests', 1);
    screenid = max(Screen('Screens'));
    [w, rect] = Screen('OpenWindow', screenid, [50 50 50]);
    
    % Text settings
    Screen('TextSize', w, 40);
    Screen('TextFont', w, 'Arial');
    
    fprintf('Screen initialized: %dx%d\n', rect(3), rect(4));
end

function success = trainSRMappings(w, rect, config)
    % Train stimulus-response mappings for rule condition
    
    fprintf('\n--- TRAINING PHASE ---\n');
    fprintf('Memorize these mappings:\n');
    fprintf('Letters: o→o, s→s, t→t, x→x\n');
    fprintf('Shapes: circle→c, diamond→d, pentagon→p, square→q\n\n');
    
    % Combined training set
    all_stimuli = [config.rule_letters, config.rule_shapes];
    all_keys = [config.letter_keys, config.shape_keys];
    
    correct_count = 0;
    total_trials = 0;
    max_trials = 128;
    
    if exist('SIMULATION_MODE', 'var')
        fprintf('Simulation mode: Training automatically passed.\n');
        success = true;
        return;
    end
    
    fprintf('Press any key to start training...\n');
    KbStrokeWait();
    
    while (correct_count / max(total_trials, 1)) < 0.9 && total_trials < max_trials
        total_trials = total_trials + 1;
        
        % Select random stimulus
        stim_idx = randi(length(all_stimuli));
        stimulus = all_stimuli{stim_idx};
        correct_key = all_keys(stim_idx);
        
        % Display stimulus
        Screen('FillRect', w, config.bg_color);
        DrawFormattedText(w, stimulus, 'center', 'center', config.text_color);
        Screen('Flip', w);
        
        % Get response
        [~, keyCode] = KbStrokeWait();
        pressed_key = find(keyCode, 1);
        
        % Check accuracy
        if pressed_key == correct_key
            correct_count = correct_count + 1;
            feedback = 'Correct!';
            feedback_color = [0 255 0];
        else
            feedback = sprintf('Wrong! Correct key: %s', char(correct_key));
            feedback_color = [255 0 0];
        end
        
        % Show feedback
        Screen('FillRect', w, config.bg_color);
        DrawFormattedText(w, feedback, 'center', 'center', feedback_color);
        Screen('Flip', w);
        WaitSecs(1);
        
        % Progress update
        if mod(total_trials, 10) == 0
            accuracy = correct_count / total_trials;
            fprintf('Trial %d: Accuracy = %.1f%% (need 90%%)\n', ...
                   total_trials, accuracy * 100);
        end
    end
    
    final_accuracy = correct_count / total_trials;
    success = final_accuracy >= 0.9;
    
    if success
        fprintf('Training completed! Final accuracy: %.1f%%\n', final_accuracy * 100);
    else
        fprintf('Training failed. Accuracy: %.1f%% after %d trials\n', ...
               final_accuracy * 100, total_trials);
    end
    
    % Final message
    Screen('FillRect', w, config.bg_color);
    if success
        DrawFormattedText(w, 'Training Complete!\nPress any key to continue...', ...
                         'center', 'center', [0 255 0]);
    else
        DrawFormattedText(w, 'Training Failed.\nPress any key to continue...', ...
                         'center', 'center', [255 0 0]);
    end
    Screen('Flip', w);
    KbStrokeWait();
end

function condition_data = runCondition(w, rect, config, condition)
    % Run a single condition
    
    % Get trial count
    if strcmp(condition, 'baseline')
        nTrials = config.baseline_trials;
    else
        nTrials = config.switching_trials;
    end
    
    % Initialize data storage
    condition_data = [];
    
    % Get stimuli sets
    if strcmp(condition, 'rule')
        letters = config.rule_letters;
        shapes = config.rule_shapes;
    else
        letters = config.baseline_letters;
        shapes = config.baseline_shapes;
    end
    
    % Define positions (diamond formation)
    centerX = rect(3)/2;
    centerY = rect(4)/2;
    offset = 120;
    positions = [centerX, centerY-offset;      % Top
                 centerX+offset, centerY;      % Right
                 centerX, centerY+offset;      % Bottom
                 centerX-offset, centerY];     % Left
    
    % Track switch history
    last_feature_type = []; % 1=letters, 2=shapes
    
    fprintf('Running %d trials...\n', nTrials);
    
    for trial = 1:nTrials
        
        % Generate trial
        [stimuli, target_pos, feature_type, omo_stimulus] = ...
            generateTrial(condition, letters, shapes, last_feature_type, config);
        
        % Determine if this is a switch trial
        if isempty(last_feature_type)
            is_switch = 0;
        else
            is_switch = (feature_type ~= last_feature_type);
        end
        
        % Display trial
        if ~exist('SIMULATION_MODE', 'var')
            displayTrial(w, rect, stimuli, positions, config);
            
            % Get response
            start_time = GetSecs();
            [resp_key, RT] = getResponse();
            
            % Clear screen for ITI
            Screen('FillRect', w, config.bg_color);
            Screen('Flip', w);
            WaitSecs(config.ITI);
        else
            % Simulation mode
            RT = 0.8 + randn()*0.2; % Simulate RT
            if strcmp(condition, 'baseline') || strcmp(condition, 'perceptual')
                resp_key = config.spatial_keys(target_pos);
            else
                resp_key = getCorrectRuleKey(omo_stimulus, config);
            end
        end
        
        % Check accuracy
        accuracy = checkAccuracy(resp_key, target_pos, omo_stimulus, condition, config);
        
        % Store trial data
        trial_data = [trial, is_switch, feature_type, target_pos, ...
                     double(omo_stimulus(1)), resp_key, RT*1000, accuracy];
        condition_data = [condition_data; trial_data];
        
        % Update for next trial
        last_feature_type = feature_type;
        
        % Progress update
        if mod(trial, 50) == 0
            fprintf('  %d/%d trials completed (%.1f%%)\n', ...
                   trial, nTrials, (trial/nTrials)*100);
        end
    end
    
    fprintf('%s condition completed!\n\n', upper(condition));
end

function [stimuli, target_pos, feature_type, omo_stimulus] = ...
    generateTrial(condition, letters, shapes, last_feature_type, config)
    % Generate stimuli for one trial
    
    % Determine feature type
    if strcmp(condition, 'baseline')
        % Random choice between letters and shapes
        feature_type = randi(2);
    elseif strcmp(condition, 'perceptual')
        % Always mixed (both letters and shapes present)
        feature_type = randi(2); % Which one is the OMO
    else % rule condition
        % Random choice with switch probability
        if isempty(last_feature_type)
            feature_type = randi(2);
        else
            if rand < config.switch_probability
                feature_type = 3 - last_feature_type; % Switch (1↔2)
            else
                feature_type = last_feature_type;     % Repeat
            end
        end
    end
    
    % Select stimulus sets
    if feature_type == 1
        target_set = letters;
        distractor_set = shapes;
    else
        target_set = shapes;
        distractor_set = letters;
    end
    
    % Generate OMO pattern
    target_pos = randi(4);
    
    if strcmp(condition, 'perceptual')
        % Mixed display: 3 from one set + 1 OMO from other set
        if feature_type == 1 % OMO is letter
            background_stim = distractor_set{randi(length(distractor_set))}; % shapes
            omo_stimulus = target_set{randi(length(target_set))}; % letter
        else % OMO is shape
            background_stim = distractor_set{randi(length(distractor_set))}; % letters
            omo_stimulus = target_set{randi(length(target_set))}; % shape
        end
        
        stimuli = repmat({background_stim}, 1, 4);
        stimuli{target_pos} = omo_stimulus;
        
    else % baseline or rule condition
        % Pure display: all from same set, 3 identical + 1 different
        background_stim = target_set{randi(length(target_set))};
        omo_stimulus = target_set{randi(length(target_set))};
        
        % Ensure OMO is different
        while strcmp(omo_stimulus, background_stim)
            omo_stimulus = target_set{randi(length(target_set))};
        end
        
        stimuli = repmat({background_stim}, 1, 4);
        stimuli{target_pos} = omo_stimulus;
    end
end

function displayTrial(w, rect, stimuli, positions, config)
    % Display the trial stimuli
    
    Screen('FillRect', w, config.bg_color);
    
    % Draw each stimulus
    for i = 1:length(stimuli)
        DrawFormattedText(w, stimuli{i}, ...
                         positions(i,1)-50, positions(i,2), config.text_color);
    end
    
    % Draw position numbers for reference (in development)
    % for i = 1:4
    %     DrawFormattedText(w, num2str(i), ...
    %                      positions(i,1)-50, positions(i,2)+40, [100 100 100]);
    % end
    
    Screen('Flip', w);
end

function [resp_key, RT] = getResponse()
    % Get keyboard response with timing
    
    start_time = GetSecs();
    
    while true
        [keyIsDown, secs, keyCode] = KbCheck();
        if keyIsDown
            RT = secs - start_time;
            pressed_keys = find(keyCode);
            resp_key = pressed_keys(1); % Take first key if multiple pressed
            break;
        end
    end
    
    % Brief pause to avoid multiple detections
    WaitSecs(0.1);
end

function correct_key = getCorrectRuleKey(stimulus, config)
    % Get the correct key for rule condition
    
    % Check if it's a letter
    letter_idx = find(strcmp(stimulus, config.rule_letters));
    if ~isempty(letter_idx)
        correct_key = config.letter_keys(letter_idx);
        return;
    end
    
    % Check if it's a shape
    shape_idx = find(strcmp(stimulus, config.rule_shapes));
    if ~isempty(shape_idx)
        correct_key = config.shape_keys(shape_idx);
        return;
    end
    
    correct_key = 0; % Error case
end

function accuracy = checkAccuracy(resp_key, target_pos, omo_stimulus, condition, config)
    % Check if response was correct
    
    if strcmp(condition, 'baseline') || strcmp(condition, 'perceptual')
        % Spatial response
        correct_key = config.spatial_keys(target_pos);
        accuracy = (resp_key == correct_key);
    else % rule condition
        % Rule-based response
        correct_key = getCorrectRuleKey(omo_stimulus, config);
        accuracy = (resp_key == correct_key);
    end
end

function results = analyzeResults(all_data, participant_id)
    % Analyze behavioral results
    
    results = struct();
    results.participant_id = participant_id;
    results.analysis_date = datestr(now);
    
    conditions = fieldnames(all_data);
    
    for i = 1:length(conditions)
        condition = conditions{i};
        data = all_data.(condition);
        
        if isempty(data)
            continue;
        end
        
        % Column indices: trial, is_switch, feature_type, target_pos, 
        %                 omo_stimulus, resp_key, RT, accuracy
        
        % Overall performance
        results.(condition).mean_RT = mean(data(:,7));
        results.(condition).mean_accuracy = mean(data(:,8));
        results.(condition).total_trials = size(data, 1);
        
        % Switch vs Repeat analysis
        switch_trials = data(data(:,2) == 1, :);
        repeat_trials = data(data(:,2) == 0, :);
        
        if ~isempty(switch_trials) && ~isempty(repeat_trials)
            results.(condition).switch_RT = mean(switch_trials(:,7));
            results.(condition).repeat_RT = mean(repeat_trials(:,7));
            results.(condition).switch_cost = results.(condition).switch_RT - ...
                                             results.(condition).repeat_RT;
            
            results.(condition).switch_accuracy = mean(switch_trials(:,8));
            results.(condition).repeat_accuracy = mean(repeat_trials(:,8));
        else
            results.(condition).switch_RT = NaN;
            results.(condition).repeat_RT = NaN;
            results.(condition).switch_cost = NaN;
        end
        
        % Count switches
        results.(condition).n_switches = sum(data(:,2));
        results.(condition).n_repeats = sum(data(:,2) == 0);
    end
end

function displaySummary(results)
    % Display summary of results
    
    fprintf('\n=== SUMMARY RESULTS ===\n');
    fprintf('Participant: %s\n\n', results.participant_id);
    
    conditions = {'baseline', 'perceptual', 'rule'};
    expected_costs = [6, 383, 162]; % From paper
    
    fprintf('SWITCH COSTS (ms):\n');
    fprintf('%-12s %8s %8s %8s\n', 'Condition', 'Observed', 'Expected', 'Diff');
    fprintf('%-12s %8s %8s %8s\n', '---------', '--------', '--------', '----');
    
    for i = 1:length(conditions)
        condition = conditions{i};
        if isfield(results, condition) && isfield(results.(condition), 'switch_cost')
            observed = results.(condition).switch_cost;
            expected = expected_costs(i);
            diff = observed - expected;
            fprintf('%-12s %8.1f %8.1f %+8.1f\n', ...
                   upper(condition), observed, expected, diff);
        end
    end
    
    fprintf('\nACCURACY:\n');
    for i = 1:length(conditions)
        condition = conditions{i};
        if isfield(results, condition)
            fprintf('%s: %.1f%%\n', upper(condition), ...
                   results.(condition).mean_accuracy * 100);
        end
    end
end

function saveResults(all_data, results, participant_id)
    % Save results to file
    
    filename = sprintf('OMO_Results_%s_%s.mat', participant_id, ...
                      datestr(now, 'yyyymmdd_HHMMSS'));
    
    save(filename, 'all_data', 'results');
    fprintf('\nResults saved to: %s\n', filename);
    
    % Also save CSV for easy analysis
    csv_filename = sprintf('OMO_Data_%s_%s.csv', participant_id, ...
                          datestr(now, 'yyyymmdd_HHMMSS'));
    
    % Combine all data
    all_trials = [];
    conditions = fieldnames(all_data);
    
    for i = 1:length(conditions)
        condition = conditions{i};
        data = all_data.(condition);
        if ~isempty(data)
            % Add condition column
            condition_col = repmat(i, size(data, 1), 1);
            data_with_condition = [condition_col, data];
            all_trials = [all_trials; data_with_condition];
        end
    end
    
    % Create header
    header = {'Condition', 'Trial', 'IsSwitch', 'FeatureType', 'TargetPos', ...
             'OMOStimulus', 'RespKey', 'RT_ms', 'Accuracy'};
    
    % Write CSV
    writematrix([header; num2cell(all_trials)], csv_filename);
    fprintf('Data saved to: %s\n', csv_filename);
end

% Helper function to run the complete experiment
function runCompleteExperiment()
    % Wrapper function to run everything
    
    fprintf('=== ODD-MAN-OUT TASK ===\n');
    fprintf('Based on Ravizza & Carter (2008)\n');
    fprintf('Experiment 1: Behavioral Study\n\n');
    
    try
        OMO_Experiment1();
    catch ME
        fprintf('Error occurred: %s\n', ME.message);
        if exist('w', 'var')
            Screen('CloseAll');
        end
        rethrow(ME);
    end
end