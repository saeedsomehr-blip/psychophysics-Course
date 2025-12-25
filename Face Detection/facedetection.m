clc, clear

% Adding faces and non faces to the path
pathfaces = [cd, '\faces'];
faces = dir(pathfaces);
faces = faces(3:end);

pathobjects = [cd, '\objects'];
objects = dir(pathobjects);
objects = objects(3:end);

% creating the variables so the code runs smoother
N = length(faces);
Faces = cell(1, N);
Objects = cell(1, N);

noiselevels = [0, 0.2, 0.5, 0.8, 1];
NN = length(noiselevels);
noisyfaces = cell(1, N * NN);
noisyobjects = cell(1, N * NN);

% preparing the pictures as requested
for i = 1:N
    Faces{i} = rgb2gray(imread([pathfaces, '\', faces(i).name]));
    Objects{i} = rgb2gray(imread([pathobjects, '\', objects(i).name]));
end

% create noisy images (optimized indexing)
for i = 1:N
    for n = 1:NN
        idx = (i-1)*NN + n;
        noisyfaces{idx} = imnoise(Faces{i}, 'salt & pepper', noiselevels(n));
        noisyobjects{idx} = imnoise(Objects{i}, 'salt & pepper', noiselevels(n));
    end
end

signalface = [100, 80, 50, 20, 0];
signalnonface = signalface * (-1);

% creating the final variables + adding the 5 times repetition
repeatCount = 5;
FaceOrNot = [ones(1, N*NN), zeros(1, N*NN)];
VisualSignals = [repmat(signalface, 1, N), repmat(signalnonface, 1, N)];
FaceOrNot = repmat(FaceOrNot, 1, repeatCount);
VisualSignals = repmat(VisualSignals, 1, repeatCount);

nTrial = length(FaceOrNot);
reactiontime = nan(1, nTrial);
response = strings(1, nTrial);
accuracy = nan(1, nTrial);

Color = [170, 215, 255];

% Get user code
userCode = input('Enter your code: ', 's');

% now entering psychtoolbox
commandwindow;
Screen('Preference', 'SkipSyncTests', 1);
[wPtr, rect] = Screen('OpenWindow', max(Screen('Screens')), [255 255 255]);%[0 0 1500 1000]);

W = rect(3);
H = rect(4);

fontsize = round(W * 0.05);
side = 0.4 * W;

r = W / 20;
rightCir = [0.85*W - r, H/2 - r, 0.85*W + r, H/2 + r];
leftCir  = [0.15*W - r, H/2 - r, 0.15*W + r, H/2 + r];

% resize images
finalfaces = cell(1, length(noisyfaces));
finalobjects = cell(1, length(noisyobjects));
for i = 1:length(finalfaces)
    finalfaces{i} = imresize(noisyfaces{i}, [side, side]);
    finalobjects{i} = imresize(noisyobjects{i}, [side, side]);
end

allpics = [finalfaces, finalobjects];
allpics = repmat(allpics, 1, repeatCount);

order = randperm(length(allpics));
Allpics = allpics(order);
FaceOrNot = FaceOrNot(order);
VisualSignals = VisualSignals(order);

% now running the trial
for i = 1:length(Allpics)

    % Fixation Cross
    DrawFormattedText(wPtr, '+', 'center', 'center', [0 0 0]);
    Screen('Flip', wPtr);
    WaitSecs(0.5);

    % Stimulus
    texturepics = Screen('MakeTexture', wPtr, double(Allpics{i}));
    Screen('DrawTexture', wPtr, texturepics)
    Screen('Flip', wPtr)
    WaitSecs(0.3);

    % Stimulus + Response options
    Screen('DrawTexture', wPtr, texturepics)
    Screen('FillOval', wPtr, Color, leftCir);
    Screen('FillOval', wPtr, Color, rightCir);

    Screen('TextSize', wPtr, fontsize);
    DrawFormattedText(wPtr, 'F', 'center', 'center', [0 0 0], [], [], [], [], [], rightCir-[0,fontsize/4,0,fontsize/4]);
    DrawFormattedText(wPtr, 'N', 'center', 'center', [0 0 0], [], [], [], [], [], leftCir-[0,fontsize/4,0,fontsize/4]);

    Screen('Flip', wPtr)

    % Response collection
    RestrictKeysForKbCheck([KbName('Right'), KbName('Left')]);

    Start = GetSecs;
    keyWasPressed = false;

    while GetSecs - Start < 0.5
        [pressed, ~, keycode] = KbCheck;
        if pressed
            if keycode(KbName('Right'))
                reactiontime(i) = GetSecs - Start;
                response(i) = "face";
                keyWasPressed = true;
                break;
            elseif keycode(KbName('Left'))
                reactiontime(i) = GetSecs - Start;
                response(i) = "non-face";
                keyWasPressed = true;
                break;
            end
        end
    end

    if ~keyWasPressed
        reactiontime(i) = NaN;
        response(i) = "";
    end

end

sca

% calculating the accuracy
accuracy(strcmp(response, "face") & FaceOrNot == 1) = 1;
accuracy(strcmp(response, "non-face") & FaceOrNot == 0) = 1;
accuracy(response == "") = NaN;
accuracy(isnan(accuracy)) = 0;

% creating the face to VS ratio
signals = [-100, -80, -50, -20, 0, 20, 50, 80, 100];
face_counts = zeros(size(signals));
total_counts = zeros(size(signals));

for s = 1:length(signals)
    idx = (VisualSignals == signals(s));
    total_counts(s) = sum(idx);
    if total_counts(s)
        face_counts(s) = sum(strcmp(response(idx), 'face'));
    end
end

face_ratio = face_counts ./ total_counts;

figure;
plot(signals, face_ratio)
xlabel('Visual Signal', 'FontSize', 17);
ylabel('Proportion of "Face" Responses', 'FontSize', 12);
title('Face Responses per Visual Signal Level', 'FontSize', 20);

% Saving the data
AllData = [FaceOrNot(:), accuracy(:), VisualSignals(:), reactiontime(:)];
save([userCode '.mat'], 'AllData');
