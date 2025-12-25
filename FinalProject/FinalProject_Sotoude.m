clc, clear

% preparing all the needed variables in one place
% stimulus type
letters = {'b', 'i', 'n', 'v'};
shapes = {'cross', 'hexagon', 'parallelogram', 'triangle'};
%other variables
nTrials = 128;
alltrials = nan(nTrials, 4);
letter_trials = nan(48,4);
shape_trials = nan(48,4);
reactiontime = nan(1, nTrials);
response = nan(1, nTrials);
accuracy = nan(1, nTrials);
shiftTrials = zeros(1, nTrials); % 1 if shift happened, 0 if not

% creating all possible trials
li = 1;
si = 1;

for type = 1:2  % letters or shapes
    for odd = 1:4  % which one is different
        for location = 1:4  % where it goes
            for distractors = 1:4  % what others are
                if odd ~= distractors
                    if type == 1
                        letter_trials(li,:) = [type, odd, location, distractors];
                        li = li + 1;
                    else
                        shape_trials(si,:) = [type, odd, location, distractors];
                        si = si + 1;
                    end
                end
            end
        end
    end
end



% randomly start trials with letters (1) or shapes (2)
TrialType = randi(2);

% creating trials with 50% shift probability
for trial = 1:nTrials
    % from the 2nd trial onward، decide if we should shift (with 50% probability)
    if trial > 1
        if rand <= 0.5
            % switch to the other type of stimilus
            if TrialType == 1
                TrialType = 2;  % switch from letters to shapes
            else
                TrialType = 1;  % switch from shapes to letters
            end
            shiftTrials(trial) = 1; % save that this trial was a shift
        end
    end

    % now choose a random trial from the current type
    if TrialType == 1
        SelectedTrial = randi(size(letter_trials, 1));  % randomly select one row from  letter trials
        alltrials(trial, :) = letter_trials(SelectedTrial, :);% copy the selected letter trial to our main trials
    else %doing the same for the shapes
        SelectedTrial = randi(size(shape_trials, 1));
        alltrials(trial, :) = shape_trials(SelectedTrial, :);
    end
end


%getting the user's code
subject= input('Enter your code: ', 's');

% psychtoolbox setup
commandwindow;
Screen('Preference', 'SkipSyncTests', 1);
[wPtr, rect] = Screen('OpenWindow', max(Screen('Screens')), [0 0 0]); %[0 0 1500 1000]); #black_background

W = rect(3);
H = rect(4);

% sizes and positions
stimsize = 0.15 *W ;
fontsize = round(stimsize/3);
shape_size = stimsize/3;

cross1=[W/2-H/20,H/2-H/200,W/2+H/20,H/2+H/200];
cross2=[W/2-H/200,H/2-H/20,W/2+H/200,H/2+H/20];

positions = [W * 0.2, H * 0.5; W * 0.4, H * 0.5; W * 0.6, H * 0.5; W * 0.8, H * 0.5];

%drawing the points for each shape

hex_first_points = [
    -shape_size, -shape_size/2;
    -shape_size/2, -shape_size;
    shape_size/2, -shape_size;
    shape_size, -shape_size/2;
    shape_size, shape_size/2;
    shape_size/2, shape_size;
    -shape_size/2, shape_size;
    -shape_size, shape_size/2
    ];

para_first_points = [
    -shape_size, -shape_size/2;
    shape_size/2, -shape_size/2;
    shape_size, shape_size/2;
    -shape_size/2, shape_size/2
    ];

tri_first_points = [
    0, -shape_size;
    -shape_size, shape_size/2;
    shape_size, shape_size/2
    ];

% before trial instructions
Screen('TextSize', wPtr, round(H/40));
intro = 'Find the odd stimulus and press:\n\nA = leftmost\n\nS = second\n\nD = third\n\nF = rightmost\n\nPress any key to start...';
DrawFormattedText(wPtr, intro, 'center', 'center', [255 255 255]);
Screen('Flip', wPtr);
KbStrokeWait; %kbwait kar nemikard nemidonam chera, be jash az in estefadeh kardam

% main loop
for trial = 1:nTrials

    % data
    type = alltrials(trial, 1);
    odd_stim = alltrials(trial, 2);
    odd_loc = alltrials(trial, 3);
    dist_stim = alltrials(trial, 4);

    % make stimuli
    stimuli = cell(1, 4);
    if type == 1  % letters
        Screen('TextSize', wPtr, fontsize);
        odd_one = letters{odd_stim};
        others = letters{dist_stim};
    else  % shapes
        odd_one = shapes{odd_stim};
        others = shapes{dist_stim};
    end

    for pos = 1:4
        if pos == odd_loc
            stimuli{pos} = odd_one;
        else
            stimuli{pos} = others;
        end
    end

    % fixation cross
    Screen('FillRect',wPtr,[255 255 255],cross1);
    Screen('FillRect',wPtr,[255 255 255],cross2);
    Screen('Flip', wPtr);
    WaitSecs(0.5);

    % show stimuli
    Screen('Flip', wPtr);
    for pos = 1:4
        cx = positions(pos, 1);
        cy = positions(pos, 2);

        if type == 1  % letters
            DrawFormattedText(wPtr, stimuli{pos}, 'center', 'center', [255 255 255], [], [], [], [], [], [cx-stimsize/2, cy-stimsize/2, cx+stimsize/2, cy+stimsize/2]);
        else  % shapes
            switch stimuli{pos}
                case 'cross'
                    Screen('DrawLine', wPtr, [255 255 255], cx-shape_size, cy, cx+shape_size, cy, 4);
                    Screen('DrawLine', wPtr, [255 255 255], cx, cy-shape_size, cx, cy+shape_size, 4);
                case 'hexagon'
                    hex_final_points = hex_first_points + [cx, cy]; %moving it to the correct position
                    Screen('FramePoly', wPtr, [255 255 255], hex_final_points, 4);
                case 'parallelogram'
                    para_final_points = para_first_points + [cx, cy]; %moving it to the correct position
                    Screen('FramePoly', wPtr, [255 255 255], para_final_points, 4);
                case 'triangle'
                    tri_final_points = tri_first_points + [cx, cy]; %moving it to the correct position
                    Screen('FramePoly', wPtr, [255 255 255], tri_final_points, 4);
            end
        end
    end

    Screen('Flip', wPtr);

    % get response
    RestrictKeysForKbCheck([KbName('a'), KbName('s'), KbName('d'), KbName('f')]);

    start_time = GetSecs;
    keyWasPressed = false;

    while ~keyWasPressed
        [pressed, ~, keycode] = KbCheck;
        if pressed
            rt = GetSecs - start_time;
            if keycode(KbName('a'))
                response(trial) = 1;
            elseif keycode(KbName('s'))
                response(trial) = 2;
            elseif keycode(KbName('d'))
                response(trial) = 3;
            elseif keycode(KbName('f'))
                response(trial) = 4;
            end
            reactiontime(trial) = rt;
            keyWasPressed = true;
        end
    end

    % check if correct
    if response(trial) == odd_loc
        accuracy(trial) = 1;
    else
        accuracy(trial) = 0;
    end

end

sca

fprintf('Done!\n')

% calculating switch cost
ShiftCorrect = (shiftTrials == 1) & (accuracy == 1);
NoShiftCorrect = (shiftTrials == 0) & (accuracy == 1);

ShiftRT = mean(reactiontime(ShiftCorrect));
NoShiftRT = mean(reactiontime(NoShiftCorrect));

SwitchCostRT  = ShiftRT - NoShiftRT;

fprintf('Switch cost for reaction time: %.3f seconds\n', SwitchCostRT);


% save data
AllData = [alltrials, response(:), accuracy(:), reactiontime(:), shiftTrials(:)];
save([subject '_baseline.mat'], 'AllData', 'ShiftRT', 'NoShiftRT', 'SwitchCostRT');

figure

bar([ShiftRT, NoShiftRT])
set(gca,'XTickLabel',{'No-Shift','  Shift'})
title('RT: No-shift vs Shift (Correct Trials Only)')
ylabel('RT (s)')
