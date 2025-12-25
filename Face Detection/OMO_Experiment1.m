function OMO_Experiment1()
    % Odd-Man-Out Task - Experiment 1 (Corrected & Polished)
    % Based on Ravizza & Carter (2008/2009 PMC)
    %
    % Requires Psychtoolbox.
    %
    % Author: revised from Claudia's version

    clear; clc; close all;
    KbName('UnifyKeyNames');

    % ==== Detect Psychtoolbox / Simulation Mode ====
    simulate = false;
    try
        Screen('Version');
    catch
        fprintf('Psychtoolbox not found. Running in SIMULATION mode.\n');
        simulate = true;
    end

    % ==== Configuration ====
    config = setupConfiguration(simulate);

    % ==== Screen ====
    if ~config.simulate
        [w, rect] = initializeScreen(config);
    else
        w = []; rect = [0 0 1280 800]; %#ok<NASGU>
    end

    % ==== Participant ====
    participant_id = input('Enter participant ID: ', 's');
    if isempty(participant_id), participant_id = sprintf('P%03d', randi(999)); end
    fprintf('\n=== ODD-MAN-OUT EXPERIMENT ===\nParticipant: %s\nDate: %s\n\n', ...
        participant_id, datestr(now));

    % ==== Condition order ====
    if rand < 0.5
        condition_order = {'baseline','perceptual','rule'};
    else
        condition_order = {'rule','baseline','perceptual'};
    end
    fprintf('Condition order: %s\n\n', strjoin(condition_order, ' → '));

    % ==== Run ====
    all_data = struct();

    try
        for i = 1:numel(condition_order)
            cond = condition_order{i};
            fprintf('=== CONDITION %d: %s ===\n', i, upper(cond));

            if strcmp(cond,'rule')
                ok = trainSRMappings(w, config);
                if ~ok
                    fprintf('Training failed. Skipping RULE condition.\n');
                    all_data.(cond) = table(); %#ok<STRNU>
                    continue;
                end
            end

            cond_data = runCondition(w, config, cond);
            all_data.(cond) = cond_data;

            if i < numel(condition_order)
                fprintf('\nTake a short break. Press any key to continue...\n');
                if ~config.simulate
                    KbStrokeWait();
                else
                    pause(1);
                end
            end
        end
    catch ME
        if ~config.simulate, Screen('CloseAll'); end
        rethrow(ME);
    end

    % ==== Cleanup display ====
    if ~config.simulate
        Screen('CloseAll');
    end

    % ==== Analyze & Save ====
    results = analyzeResults(all_data, participant_id);
    saveResults(all_data, results, participant_id);
    fprintf('\n=== EXPERIMENT COMPLETED ===\n');
    displaySummary(results);
end

% ========================= Helpers ==============================

function config = setupConfiguration(simulateFlag)
    config = struct();

    % Stimuli (baseline & perceptual)
    config.base_letters = {'b','i','n','v'};
    config.base_shapes  = {'cross','hexagon','parallelogram','triangle'};

    % Stimuli (rule)
    config.rule_letters = {'o','s','t','x'};
    config.rule_shapes  = {'circle','diamond','pentagon','square'};

    % Trial counts
    config.nTrials_baseline   = 128;
    config.nTrials_switching  = 256;

    % Timing
    config.ITI   = 0.5;     % 500 ms
    config.switchProb = 0.5;

    % Display
    config.bgColor   = [40 40 40];
    config.txtColor  = [255 255 255];
    config.txtSize   = 40;

    % Simulation
    config.simulate = logical(simulateFlag);

    % Spatial response keys (row on keyboard): positions 1..4
    % Use KbName codes, not ASCII
    config.spatial_keys = [KbName('1!') KbName('2@') KbName('3#') KbName('4$')];

    % Rule mapping keys (right hand: index→J, middle→K, ring→L, little→;)
    config.rule_keys = [KbName('j') KbName('k') KbName('l') KbName('semicolon')];

    % Build stimulus→key maps for RULE condition
    % Letters in order: s, x, t, o  mapped to J,K,L,;
    % Shapes in order: circle, diamond, pentagon, square mapped to J,K,L,;
    config.rule_map = containers.Map();
    config.rule_map('s') = config.rule_keys(1);
    config.rule_map('x') = config.rule_keys(2);
    config.rule_map('t') = config.rule_keys(3);
    config.rule_map('o') = config.rule_keys(4);

    config.rule_map('circle')   = config.rule_keys(1);
    config.rule_map('diamond')  = config.rule_keys(2);
    config.rule_map('pentagon') = config.rule_keys(3);
    config.rule_map('square')   = config.rule_keys(4);

    % For perceptual/baseline rendering
    config.itemRadius = 60;   % size for shapes
    config.posOffset  = 160;  % distance from center (diamond layout)

    fprintf('Configuration loaded. SIMULATE = %d\n', config.simulate);
end

function [w, rect] = initializeScreen(config)
    Screen('Preference','SkipSyncTests',1);
    scr = max(Screen('Screens'));
    [w, rect] = Screen('OpenWindow', scr, config.bgColor);
    Screen('TextSize', w, config.txtSize);
    Screen('TextFont', w, 'Arial');
    HideCursor();
    fprintf('Screen initialized: %dx%d\n', rect(3), rect(4));
end

function ok = trainSRMappings(w, config)
    % Training for RULE condition (min 48, max 128 trials, need ≥90% correct)
    fprintf('\n--- TRAINING PHASE (RULE) ---\n');

    all_stim = [config.rule_letters, config.rule_shapes];
    getKey = @(s) config.rule_map(s);

    if config.simulate
        fprintf('Simulation: training auto-pass.\n');
        ok = true; return;
    end

    msg = [...
        'Memorize the mappings (use RIGHT-HAND keys):\n\n' ...
        'Letters:\n' ...
        '  s → J     x → K     t → L     o → ;\n\n' ...
        'Shapes:\n' ...
        '  circle → J   diamond → K   pentagon → L   square → ;\n\n' ...
        'Press any key to start training...'];
    showCenteredText(w, msg, config.txtColor, config.bgColor);
    KbStrokeWait();

    total = 0; correct = 0; minTrials = 48; maxTrials = 128;

    % Restrict allowed keys to rule keys only
    RestrictKeysForKbCheck(config.rule_keys);

    while (total < minTrials) || ((correct/max(1,total)) < 0.90 && total < maxTrials)
        total = total + 1;

        s = all_stim{randi(numel(all_stim))};
        ck = getKey(s);

        % draw stimulus (letter or shape)
        Screen('FillRect', w, config.bgColor);
        drawStimulus(w, s, [], config, 'centered');
        Screen('Flip', w);

        % wait response
        [respKey, RT] = waitForAllowedKey(config.rule_keys); %#ok<ASGLU>

        isCorrect = (respKey == ck);
        correct = correct + isCorrect;

        % feedback
        if isCorrect
            showCenteredText(w, 'Correct!', [0 255 0], config.bgColor, 0.6);
        else
            showCenteredText(w, sprintf('Wrong! Correct key for "%s".', s), [255 60 60], config.bgColor, 0.9);
        end

        if mod(total,10)==0
            fprintf('Training %3d: Acc = %5.1f%%\n', total, 100*correct/total);
        end
    end

    RestrictKeysForKbCheck([]); % clear restriction

    acc = correct/total;
    ok = acc >= 0.90;

    if ok
        showCenteredText(w, sprintf('Training complete!\nAccuracy: %.1f%%\n\nPress any key...', 100*acc), [0 255 0], config.bgColor);
    else
        showCenteredText(w, sprintf('Training failed.\nAccuracy: %.1f%%\n\nPress any key...', 100*acc), [255 60 60], config.bgColor);
    end
    KbStrokeWait();
end

function cond_table = runCondition(w, config, condition)
    % Returns a table with trial-wise data

    switch condition
        case 'baseline'
            nTrials = config.nTrials_baseline;
            letters = config.base_letters; shapes = config.base_shapes;
        case 'perceptual'
            nTrials = config.nTrials_switching;
            letters = config.base_letters; shapes = config.base_shapes;
        case 'rule'
            nTrials = config.nTrials_switching;
            letters = config.rule_letters; shapes = config.rule_shapes;
        otherwise
            error('Unknown condition.');
    end

    % Positions (diamond)
    center = getScreenCenter(w, config);
    pos = [ center + [0 -config.posOffset];          % 1 Top
            center + [ config.posOffset 0];          % 2 Right
            center + [0  config.posOffset];          % 3 Bottom
            center + [-config.posOffset 0] ];        % 4 Left

    % data containers
    Trial       = (1:nTrials).';
    IsSwitch    = zeros(nTrials,1);
    FeatureType = zeros(nTrials,1); % 1=letters, 2=shapes (type of OMO)
    TargetPos   = zeros(nTrials,1);
    OMOStimulus = strings(nTrials,1);
    RespKey     = zeros(nTrials,1);
    RT_ms       = NaN(nTrials,1);
    Accuracy    = zeros(nTrials,1);

    lastFeature = []; % for switching logic

    fprintf('Running %d trials...\n', nTrials);

    for t = 1:nTrials
        % --- Generate trial respecting switch prob (for perceptual & rule) ---
        [stimuli, target_pos, feature_type, omo_stim] = ...
            generateTrial(condition, letters, shapes, lastFeature, config);

        % Determine switch
        if isempty(lastFeature)
            is_switch = 0;
        else
            is_switch = (feature_type ~= lastFeature);
        end

        % --- Display and response ---
        if ~config.simulate
            switch condition
                case {'baseline','perceptual'}
                    allowed = config.spatial_keys;
                case 'rule'
                    allowed = config.rule_keys;
            end
            RestrictKeysForKbCheck(allowed);

            Screen('FillRect', w, config.bgColor);
            drawArray(w, stimuli, pos, config);
            Screen('Flip', w);

            [respKey, RT] = waitForAllowedKey(allowed);

            % ITI
            Screen('FillRect', w, config.bgColor);
            Screen('Flip', w);
            WaitSecs(config.ITI);

            RestrictKeysForKbCheck([]);
        else
            % Simulate RT and key
            RT = max(0.3, 0.75 + 0.20*randn());
            if strcmp(condition,'rule')
                respKey = getCorrectRuleKey(omo_stim, config);
            else
                respKey = allowedSpatialKeyForPos(target_pos, config);
            end
        end

        % --- Accuracy ---
        acc = checkAccuracy(respKey, target_pos, omo_stim, condition, config);

        % --- Store ---
        IsSwitch(t)     = is_switch;
        FeatureType(t)  = feature_type;
        TargetPos(t)    = target_pos;
        OMOStimulus(t)  = string(omo_stim);
        RespKey(t)      = respKey;
        RT_ms(t)        = RT*1000;
        Accuracy(t)     = acc;

        lastFeature = feature_type;

        if mod(t,50)==0
            fprintf('  %d/%d (%.0f%%)\n', t, nTrials, 100*t/nTrials);
        end
    end

    cond_table = table(Trial, IsSwitch, FeatureType, TargetPos, OMOStimulus, RespKey, RT_ms, Accuracy);
end

function [stimuli, target_pos, feature_type, omo_stim] = generateTrial(condition, letters, shapes, lastFeature, config)
    % feature_type = 1 if OMO is a letter; 2 if OMO is a shape (only meaningful when set mixes)
    % For baseline and rule, display is "pure" (all from same set, 3 same + 1 different).
    % For perceptual, display is mixed (3 from one set ALL DIFFERENT + 1 from the other set).

    % Decide OMO feature_type with switch prob for perceptual & rule
    if strcmp(condition,'baseline')
        % No switching rule needed; pick display set randomly
        feature_type = randi(2); % 1 letter set, 2 shape set (just a tag)
    else
        if isempty(lastFeature)
            feature_type = randi(2);
        else
            if rand < config.switchProb
                feature_type = 3 - lastFeature; % flip 1<->2
            else
                feature_type = lastFeature;
            end
        end
    end

    target_pos = randi(4);

    if strcmp(condition,'perceptual')
        % Mixed: if OMO is letter -> 3 shapes (all different) + 1 letter (OMO)
        %        if OMO is shape  -> 3 letters (all different) + 1 shape (OMO)
        if feature_type == 1
            omo_stim = letters{randi(numel(letters))};
            bk = pickNDistinct(shapes, 3);
        else
            omo_stim = shapes{randi(numel(shapes))};
            bk = pickNDistinct(letters, 3);
        end
        stimuli = cell(1,4);
        dIdx = 1;
        for i=1:4
            if i==target_pos
                stimuli{i} = omo_stim;
            else
                stimuli{i} = bk{dIdx}; dIdx = dIdx+1;
            end
        end

    elseif strcmp(condition,'baseline') || strcmp(condition,'rule')
        % Pure: choose one set; 3 identical + 1 different (OMO)
        if feature_type == 1
            setA = letters;
        else
            setA = shapes;
        end
        bk = setA{randi(numel(setA))};
        omo_stim = setA{randi(numel(setA))};
        while strcmp(omo_stim, bk)
            omo_stim = setA{randi(numel(setA))};
        end
        stimuli = repmat({bk},1,4);
        stimuli{target_pos} = omo_stim;
    else
        error('Unknown condition.');
    end
end

function drawArray(w, stimuli, positions, config)
    % Draw 4 stimuli at the 4 positions
    for i = 1:4
        drawStimulus(w, stimuli{i}, positions(i,:), config);
    end
end

function drawStimulus(w, s, xy, config, mode)
    % s can be a letter ('b','i',...) or a shape name ('circle', 'hexagon', ...)
    if nargin < 5, mode = 'atpos'; end
    isLetter = ismember(s, [config.base_letters, config.rule_letters]);

    if strcmp(mode,'centered')
        cxcy = getScreenCenter(w, config);
    else
        cxcy = xy;
    end

    if isLetter
        % render letter as text
        bounds = Screen('TextBounds', w, upper(s));
        Screen('DrawText', w, upper(s), cxcy(1) - bounds(3)/2, cxcy(2) - bounds(4)/2, config.txtColor);
    else
        % render geometric shapes
        drawShape(w, s, cxcy, config.itemRadius, config.txtColor);
    end
end

function drawShape(w, name, center, R, color)
    % Simple vector drawings for shapes used
    switch lower(name)
        case 'circle'
            Screen('FrameOval', w, color, CenterRectOnPoint([0 0 2*R 2*R], center(1), center(2)), 3);
        case 'square'
            rect = CenterRectOnPoint([-R -R R R], center(1), center(2));
            Screen('FrameRect', w, color, rect, 3);
        case 'diamond'
            pts = [0 -R; R 0; 0 R; -R 0]';
            Screen('FramePoly', w, color, (pts + center'), 3);
        case 'triangle'
            pts = [0 -R; -R 0.8*R; R 0.8*R]';
            Screen('FramePoly', w, color, (pts + center'), 3);
        case 'pentagon'
            th = (0:4)*(2*pi/5) - pi/2;
            pts = [R*cos(th); R*sin(th)];
            Screen('FramePoly', w, color, (pts + center'), 3);
        case 'hexagon'
            th = (0:5)*(2*pi/6) - pi/2;
            pts = [R*cos(th); R*sin(th)];
            Screen('FramePoly', w, color, (pts + center'), 3);
        case 'parallelogram'
            wR = 1.2*R; hR = 0.8*R; skew = 0.5*R;
            pts = [-wR -hR; wR -hR; wR+skew hR; -wR+skew hR]';
            Screen('FramePoly', w, color, (pts + center'), 3);
        case 'cross'
            % draw a plus sign
            Screen('DrawLine', w, color, center(1)-R, center(2), center(1)+R, center(2), 4);
            Screen('DrawLine', w, color, center(1), center(2)-R, center(1), center(2)+R, 4);
        otherwise
            % fallback: text
            bounds = [0 0 0 0];
            try
                bounds = Screen('TextBounds', w, name);
            end
            Screen('DrawText', w, name, center(1) - bounds(3)/2, center(2) - bounds(4)/2, color);
    end
end

function showCenteredText(w, msg, col, bg, waitSec)
    if nargin < 5, waitSec = []; end
    DrawFormattedText(w, msg, 'center', 'center', col);
    Screen('Flip', w);
    if ~isempty(waitSec), WaitSecs(waitSec); end
end

function [respKey, RT] = waitForAllowedKey(allowedKeys)
    t0 = GetSecs();
    while true
        [down, t, code] = KbCheck();
        if down
            idx = find(code);
            k = idx(1);
            if any(k == allowedKeys)
                respKey = k; RT = t - t0;
                break;
            else
                % ignore other keys
            end
        end
    end
    WaitSecs(0.08); % debounce
end

function key = allowedSpatialKeyForPos(pos, config)
    key = config.spatial_keys(pos);
end

function key = getCorrectRuleKey(stimulus, config)
    % stimulus: char vector or string
    s = char(stimulus);
    if isKey(config.rule_map, s)
        key = config.rule_map(s);
    else
        key = NaN;
    end
end

function acc = checkAccuracy(resp_key, target_pos, omo_stimulus, condition, config)
    switch condition
        case {'baseline','perceptual'}
            correct_key = config.spatial_keys(target_pos);
        case 'rule'
            correct_key = getCorrectRuleKey(omo_stimulus, config);
        otherwise
            error('Unknown condition.');
    end
    acc = double(resp_key == correct_key);
end

function c = getScreenCenter(w, config)
    if config.simulate
        c = [640 400];
    else
        rect = Screen('Rect', w);
        c = [ (rect(3)+rect(1))/2, (rect(4)+rect(2))/2 ];
    end
end

function items = pickNDistinct(pool, n)
    % returns cellstr of n distinct elements from pool
    idx = randperm(numel(pool), n);
    items = pool(idx);
end

% ========================= Analysis / Save ==============================

function results = analyzeResults(all_data, participant_id)
    results = struct();
    results.participant_id = participant_id;
    results.analysis_date  = datestr(now);

    conds = {'baseline','perceptual','rule'};
    for i=1:numel(conds)
        c = conds{i};
        if ~isfield(all_data,c) || isempty(all_data.(c))
            continue;
        end
        T = all_data.(c);

        results.(c).mean_RT = mean(T.RT_ms,'omitnan');
        results.(c).mean_accuracy = mean(T.Accuracy);

        % Switch vs Repeat
        sw  = T(T.IsSwitch==1,:);
        rep = T(T.IsSwitch==0,:);
        if ~isempty(sw) && ~isempty(rep)
            results.(c).switch_RT   = mean(sw.RT_ms,'omitnan');
            results.(c).repeat_RT   = mean(rep.RT_ms,'omitnan');
            results.(c).switch_cost = results.(c).switch_RT - results.(c).repeat_RT;

            results.(c).switch_acc  = mean(sw.Accuracy);
            results.(c).repeat_acc  = mean(rep.Accuracy);
        else
            results.(c).switch_RT   = NaN;
            results.(c).repeat_RT   = NaN;
            results.(c).switch_cost = NaN;
        end

        results.(c).n_switches = sum(T.IsSwitch==1);
        results.(c).n_repeats  = sum(T.IsSwitch==0);
        results.(c).n_trials   = height(T);
    end
end

function displaySummary(results)
    fprintf('\n=== SUMMARY RESULTS ===\nParticipant: %s\n\n', results.participant_id);
    conds = {'baseline','perceptual','rule'};
    expected_costs = [6, 383, 162]; % ms (from paper)
    fprintf('SWITCH COSTS (ms):\n');
    fprintf('%-12s %8s %8s %8s\n', 'Condition','Observed','Expected','Diff');
    fprintf('%-12s %8s %8s %8s\n', '---------','--------','--------','----');

    for i=1:numel(conds)
        c = conds{i};
        if isfield(results,c) && isfield(results.(c),'switch_cost')
            obs = results.(c).switch_cost;
            expc = expected_costs(i);
            if ~isnan(obs)
                fprintf('%-12s %8.1f %8.1f %+8.1f\n', upper(c), obs, expc, obs-expc);
            end
        end
    end

    fprintf('\nACCURACY:\n');
    for i=1:numel(conds)
        c = conds{i};
        if isfield(results,c) && isfield(results.(c),'mean_accuracy')
            fprintf('%-12s %5.1f%%\n', upper(c), 100*results.(c).mean_accuracy);
        end
    end
end

function saveResults(all_data, results, participant_id)
    ts = datestr(now,'yyyymmdd_HHMMSS');
    matfile = sprintf('OMO_Results_%s_%s.mat', participant_id, ts);
    save(matfile, 'all_data', 'results');
    fprintf('\nResults saved to: %s\n', matfile);

    % Save per-trial CSV
    conds = fieldnames(all_data);
    OUT = {}; % cell for writecell
    header = {'Condition','Trial','IsSwitch','FeatureType','TargetPos','OMOStimulus','RespKey','RT_ms','Accuracy'};
    OUT(end+1,:) = header;

    for i=1:numel(conds)
        c = conds{i};
        T = all_data.(c);
        if isempty(T), continue; end
        for r=1:height(T)
            OUT(end+1,:) = {c, T.Trial(r), T.IsSwitch(r), T.FeatureType(r), ...
                T.TargetPos(r), char(T.OMOStimulus(r)), T.RespKey(r), T.RT_ms(r), T.Accuracy(r)}; %#ok<AGROW>
        end
    end

    csvfile = sprintf('OMO_Data_%s_%s.csv', participant_id, ts);
    writecell(OUT, csvfile);
    fprintf('Data saved to: %s\n', csvfile);
end
