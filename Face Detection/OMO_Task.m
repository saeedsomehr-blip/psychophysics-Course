function OMO_Task()
    % Odd-Man-Out Task Implementation based on Ravizza & Carter (2008)
    % Three conditions: Baseline, Perceptual Switching, Rule Switching
    
    %% Setup
    Screen('Preference', 'SkipSyncTests', 1); % Skip for development
    screenid = max(Screen('Screens'));
    [w, rect] = Screen('OpenWindow', screenid, [128 128 128]);
    
    % Task parameters
    letters = {'b', 'i', 'n', 'v'};  % For baseline/perceptual
    shapes = {'cross', 'hexagon', 'parallelogram', 'triangle'};
    rule_letters = {'o', 's', 't', 'x'};  % For rule condition
    rule_shapes = {'circle', 'diamond', 'pentagon', 'square'};
    
    % Response mappings for rule condition
    letter_keys = {'s', 'x', 't', 'o'}; % Index-Little finger mapping
    shape_keys = {'c', 'd', 'p', 'q'}; % Circle, Diamond, Pentagon, sQuare
    
    % Timing parameters
    ITI = 0.5; % Inter-trial interval (500ms)
    
    %% Condition 1: Baseline
    fprintf('Running Baseline Condition...\n');
    baseline_data = runCondition(w, rect, 'baseline', letters, shapes, ...
                                 letter_keys, shape_keys, 128, ITI);
    
    %% Condition 2: Perceptual Switching  
    fprintf('Running Perceptual Switching Condition...\n');
    perceptual_data = runCondition(w, rect, 'perceptual', letters, shapes, ...
                                   letter_keys, shape_keys, 256, ITI);
    
    %% Condition 3: Rule Switching
    fprintf('Running Rule Switching Condition...\n');
    % First train S-R mappings
    trainSRMappings(w, rect, rule_letters, rule_shapes, letter_keys, shape_keys);
    
    rule_data = runCondition(w, rect, 'rule', rule_letters, rule_shapes, ...
                            letter_keys, shape_keys, 256, ITI);
    
    %% Cleanup
    Screen('CloseAll');
    
    %% Analyze Results
    analyzeResults(baseline_data, perceptual_data, rule_data);
end

function data = runCondition(w, rect, condition, letters, shapes, ...
                           letter_keys, shape_keys, nTrials, ITI)
    
    data = [];
    centerX = rect(3)/2;
    centerY = rect(4)/2;
    
    % Define positions for 4 stimuli (corners of diamond/square)
    positions = [centerX-100, centerY-100;  % Top-left
                 centerX+100, centerY-100;  % Top-right  
                 centerX+100, centerY+100;  % Bottom-right
                 centerX-100, centerY+100]; % Bottom-left
    
    for trial = 1:nTrials
        
        % Determine trial parameters
        if strcmp(condition, 'baseline')
            [stimuli, target_pos, feature_type, is_switch] = ...
                generateBaslineTrial(trial, letters, shapes);
        elseif strcmp(condition, 'perceptual')
            [stimuli, target_pos, feature_type, is_switch] = ...
                generatePerceptualTrial(trial, letters, shapes);
        else % rule condition
            [stimuli, target_pos, feature_type, is_switch] = ...
                generateRuleTrial(trial, letters, shapes);
        end
        
        % Display stimuli
        Screen('FillRect', w, [128 128 128]); % Clear screen
        for i = 1:length(stimuli)
            DrawFormattedText(w, stimuli{i}, positions(i,1)-20, positions(i,2), [255 255 255]);
        end
        Screen('Flip', w);
        
        % Get response
        start_time = GetSecs();
        [resp_key, RT] = getResponse(condition, feature_type, target_pos, ...
                                   letter_keys, shape_keys);
        
        % Inter-trial interval
        Screen('FillRect', w, [128 128 128]);
        Screen('Flip', w);
        WaitSecs(ITI);
        
        % Store data
        data = [data; trial, is_switch, feature_type, target_pos, ...
               resp_key, RT, checkAccuracy(resp_key, target_pos, condition, feature_type)];
        
        % Show progress
        if mod(trial, 50) == 0
            fprintf('Trial %d/%d completed\n', trial, nTrials);
        end
    end
end

function [stimuli, target_pos, feature_type, is_switch] = generateBaslineTrial(trial, letters, shapes)
    % Generate baseline trial (only one feature type present)
    
    persistent last_feature_type;
    if isempty(last_feature_type), last_feature_type = 1; end
    
    % Determine feature type (1=letters, 2=shapes)
    if rand < 0.5
        feature_type = 1; % Letters
        stimulus_set = letters;
    else
        feature_type = 2; % Shapes  
        stimulus_set = shapes;
    end
    
    is_switch = (feature_type ~= last_feature_type);
    last_feature_type = feature_type;
    
    % Generate 3 identical + 1 different
    target_pos = randi(4);
    background_stim = stimulus_set{randi(length(stimulus_set))};
    target_stim = stimulus_set{randi(length(stimulus_set))};
    
    % Ensure target is different
    while strcmp(target_stim, background_stim)
        target_stim = stimulus_set{randi(length(stimulus_set))};
    end
    
    stimuli = repmat({background_stim}, 1, 4);
    stimuli{target_pos} = target_stim;
end

function [resp_key, RT] = getResponse(condition, feature_type, target_pos, ...
                                    letter_keys, shape_keys)
    % Get keyboard response based on condition
    
    start_time = GetSecs();
    
    while true
        [keyIsDown, secs, keyCode] = KbCheck();
        if keyIsDown
            RT = secs - start_time;
            pressed_keys = find(keyCode);
            resp_key = pressed_keys(1); % Take first key if multiple
            break;
        end
    end
end

function accuracy = checkAccuracy(resp_key, target_pos, condition, feature_type)
    % Check if response was correct based on condition rules
    
    if strcmp(condition, 'baseline') || strcmp(condition, 'perceptual')
        % Spatial response: 1=left, 2=right, etc.
        expected_keys = [37, 38, 39, 40]; % Arrow keys for positions
        accuracy = (resp_key == expected_keys(target_pos));
    else % rule condition
        % Check against S-R mapping
        % This would need the specific stimulus identity
        accuracy = 1; % Placeholder - implement based on your mapping
    end
end

function trainSRMappings(w, rect, letters, shapes, letter_keys, shape_keys)
    % Train stimulus-response mappings for rule condition
    
    fprintf('Training S-R mappings...\n');
    fprintf('Letters: %s\n', strjoin(letters, ', '));
    fprintf('Keys: %s\n', strjoin(letter_keys, ', '));
    fprintf('Shapes: %s\n', strjoin(shapes, ', '));  
    fprintf('Keys: %s\n', strjoin(shape_keys, ', '));
    
    % Implementation: Show each stimulus and require correct response
    % Continue until 90% accuracy achieved
    
    DrawFormattedText(w, 'Memorize the key mappings\nPress SPACE to continue', ...
                     'center', 'center', [255 255 255]);
    Screen('Flip', w);
    KbStrokeWait();
end

function analyzeResults(baseline_data, perceptual_data, rule_data)
    % Analyze switch costs and other behavioral measures
    
    fprintf('\n=== RESULTS ===\n');
    
    % Calculate switch costs for each condition
    baseline_switch_cost = calculateSwitchCost(baseline_data);
    perceptual_switch_cost = calculateSwitchCost(perceptual_data);
    rule_switch_cost = calculateSwitchCost(rule_data);
    
    fprintf('Switch Costs (ms):\n');
    fprintf('Baseline: %.1f\n', baseline_switch_cost);
    fprintf('Perceptual: %.1f\n', perceptual_switch_cost);
    fprintf('Rule: %.1f\n', rule_switch_cost);
    
    % Expected pattern from paper:
    % Baseline: ~6ms, Perceptual: ~383ms, Rule: ~162ms
end

function switch_cost = calculateSwitchCost(data)
    % Calculate switch cost (switch RT - repeat RT)
    
    if isempty(data)
        switch_cost = 0;
        return;
    end
    
    % Columns: trial, is_switch, feature_type, target_pos, resp_key, RT, accuracy
    switch_trials = data(data(:,2) == 1, 6); % RT for switch trials
    repeat_trials = data(data(:,2) == 0, 6); % RT for repeat trials
    
    if isempty(switch_trials) || isempty(repeat_trials)
        switch_cost = 0;
    else
        switch_cost = (mean(switch_trials) - mean(repeat_trials)) * 1000; % Convert to ms
    end
end