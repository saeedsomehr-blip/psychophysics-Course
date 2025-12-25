clc;
clear;

% Get subject ID
subject_id = input('Enter subject ID: ', 's');

max_trials = 100;
max_same = 20;
total_score = 0;

% Phase 1: A vs B
disp(' A and B ?');
phase1_choices = {};
phase1_scores = [];
same_count = 0;
last_choice = '';

for i = 1:max_trials
    fprintf('\nTrial %d - Total Score: %d\n', i, total_score);
    choice = upper(input('Your choice: ', 's'));
    
    while ~ismember(choice, {'A','B'})
        disp('Invalid input!');
        choice = upper(input('Your choice: ', 's'));
    end

    phase1_choices{end+1} = choice;

    if strcmp(choice, last_choice)
        same_count = same_count + 1;
    else
        same_count = 1;
        last_choice = choice;
    end

    if strcmp(choice, 'A')
        if rand < 0.6
            score = randi([80 100]);
        else
            score = randi([-65 -55]);
        end
    else % B
        if rand < 0.6
            score = randi([-60 -30]);
        else
            score = randi([105 115]);
        end
    end

    phase1_scores(end+1) = score;
    total_score = total_score + score;
    fprintf('Score: %d\n', score);

    if same_count == max_same
        disp('20 same choices in a row. Ending Phase 1.');
        break;
    end
end

% Phase 2: C vs D
disp(' C or D ?');
phase2_choices = {};
phase2_scores = [];
same_count = 0;
last_choice = '';

for i = 1:max_trials
    fprintf('\nTrial %d - Total Score: %d\n', i, total_score);
    choice = upper(input('Your choice: ', 's'));
    
    while ~ismember(choice, {'C','D'})
        disp('Invalid input!');
        choice = upper(input('Your choice: ', 's'));
    end

    phase2_choices{end+1} = choice;

    if strcmp(choice, last_choice)
        same_count = same_count + 1;
    else
        same_count = 1;
        last_choice = choice;
    end

    if strcmp(choice, 'C')
        if rand < 0.6
            score = randi([80 100]);
        else
            score = randi([-65 -55]);
        end
    else % D
        if rand < 0.6
            score = randi([-80 -20]);
        else
            score = randi([90 160]);
        end
    end

    phase2_scores(end+1) = score;
    total_score = total_score + score;
    fprintf('Score: %d\n', score);

    if same_count == max_same
        disp('20 same choices in a row. Ending Phase 2.');
        break;
    end
end

% Phase 3: A vs C (no feedback)
disp(' A or C (no feedback) ');
phase3_choices = {};
for i = 1:10
    choice = upper(input('Your choice: ', 's'));
    while ~ismember(choice, {'A','C'})
        disp('Invalid input!');
        choice = upper(input('Your choice: ', 's'));
    end
    phase3_choices{end+1} = choice;
end

% Save results
filename = [subject_id '_data.mat'];
save(filename, 'subject_id', 'phase1_choices', 'phase1_scores', ...
    'phase2_choices', 'phase2_scores', 'phase3_choices');
disp(['Data saved to: ' filename]);

% scatter plots
figure;
subplot(3,1,1);
scatter(1:length(phase1_choices), strcmp(phase1_choices, 'B'));
title('Phase 1: A vs B');
ylabel('Choice (0=A, 1=B)');

subplot(3,1,2);
scatter(1:length(phase2_choices), strcmp(phase2_choices, 'D'));
title('Phase 2: C vs D');
ylabel('Choice (0=C, 1=D)');

subplot(3,1,3);
scatter(1:length(phase3_choices), strcmp(phase3_choices, 'C'));
title('Phase 3: A vs C');
ylabel('Choice (0=A, 1=C)');
xlabel('Trial');
