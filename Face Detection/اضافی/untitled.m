clc,clear

%Adding faces and non faces to the path

pathfaces=[cd,'\faces'];

faces=dir(pathfaces);
faces=faces(3:end);

pathobjects=[cd,'\objects'];

objects=dir(pathobjects);
objects=objects(3:end);

%creating the variables so the code runs smoother

N=length(faces);
Faces = cell(1, N);
Objects = cell(1, N);
BWfaces = cell(1, N);
BWobjects = cell(1, N);

noiselevels = [0, 0.2, 0.5, 0.8, 1];
NN=length(noiselevels);
noisyfaces = cell(1, N * NN);
noisyobjects = cell(1, N * NN);

%preparing the pictures as requested

for i = 1:N
    Faces{i} = imread([pathfaces, '\', faces(i).name]);
    Objects{i} = imread([pathobjects, '\', objects(i).name]);
    BWfaces{i}=rgb2gray(Faces{i});
    BWobjects{i}=rgb2gray(Objects{i});
end

k= 1;
for i = 1:N
    for n=1:NN
        noisyfaces{k} = imnoise(BWfaces{i}, 'salt & pepper', noiselevels(n));
        noisyobjects{k} = imnoise(BWobjects{i}, 'salt & pepper', noiselevels(n));
        k=k+1;
    end
end

%creating some more variables

finalfaces = cell (1, length(noisyfaces));
finalobjects = cell (1, length(noisyobjects));

signalface=[100,80,50,20,0];
signalnonface=signalface*(-1);

%creating the final variables + adding the 5 times repetition

repeatCount = 5;
allpics = repmat([finalfaces, finalobjects], 1, repeatCount);
nTrial = length(allpics);

FaceOrNot = nan(1, nTrial);
VisualSignals = nan(1, nTrial);
reactiontime = nan(1, nTrial);
response = strings(1, nTrial);
accuracy = nan(1, nTrial);

Color= [170, 215, 255];

%singnals for faces
k = 1;
for i = 1:N
    for j = 1:length(noiselevels)
        FaceOrNot(k) = 1; % 1 means face
        VisualSignals(k) = signalface(j);
        k = k + 1;
    end
end

%singnals for non-faces

for i = 1:N
    for j = 1:length(noiselevels)
        FaceOrNot(k) = 0; % 0 means Object
        VisualSignals(k) = signalnonface(j);
        k = k + 1;
    end
end

FaceOrNot = repmat(FaceOrNot, 1, repeatCount);
VisualSignals = repmat(VisualSignals, 1, repeatCount);

%Get user code
userCode = input('Enter your code: ', 's');

%now entering psychtoolbox
commandwindow;
Screen('Preference', 'SkipSyncTests', 1);
[wPtr, rect] = Screen('OpenWindow', max(Screen('Screens')), [255 255 255],[0 0 1500 1000]);

W=rect(3);
H=rect(4);

fontsize = round(W * 0.05); 

side=0.4*W;

r=W/20;
rightCir=[0.85*W-r,H/2-r,0.85*W+r,H/2+r];
leftCir =[0.15*W-r,H/2-r,0.15*W+r,H/2+r];

for i=1:length(finalfaces)
    finalfaces{i}=imresize(noisyfaces{i},[side,side]);
    finalobjects{i}=imresize(noisyobjects{i},[side,side]);
end

allpics = [finalfaces, finalobjects];
allpics = repmat(allpics, 1, repeatCount);

order = randperm(length(allpics));
Allpics = allpics(order);
FaceOrNot = FaceOrNot(order);
VisualSignals = VisualSignals(order);
%now running the trial

for i= 1:length(Allpics)

    % Fixation Cross
    DrawFormattedText(wPtr, '+', 'center', 'center', [0 0 0]); %sorry for using +, couldn't remember the diameters of the cross
    Screen('Flip',wPtr);
    WaitSecs(0.5);

    % Stimulus
    texturepics=Screen('MakeTexture',wPtr,double(Allpics{i}));
    Screen('DrawTexture',wPtr,texturepics)
    Screen('Flip',wPtr)
    WaitSecs(0.3);

    % Stimulus + Response options
    Screen('DrawTexture',wPtr,texturepics)
    Screen('FillOval',wPtr,Color,leftCir);
    Screen('FillOval',wPtr,Color,rightCir);

    Screen('TextSize', wPtr, fontsize);
    DrawFormattedText(wPtr, 'F', 'center', 'center', [0 0 0], [], [], [], [], [], rightCir-[0,fontsize/4,0,fontsize/4]);
    DrawFormattedText(wPtr, 'N', 'center', 'center', [0 0 0], [], [], [], [], [], leftCir-[0,fontsize/4,0,fontsize/4]);

    Screen('Flip',wPtr)

    %Resposne collcetion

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

%calculating the accuracy
for i = 1:nTrial
    if strcmp(response(i), "face") && FaceOrNot(i) == 1
        accuracy(i) = 1;

    elseif strcmp(response(i), "non-face") && FaceOrNot(i) == 0
        accuracy(i) = 1;

    elseif response(i) == ""
        accuracy(i) = NaN;
    else
        accuracy(i) = 0; % Incorrect
    end
end

%creating the face to VS ratio

signals=[-100,-80,-50,-20,0,20,50,80,100];

face_counts = zeros(size(signals));
total_counts = zeros(size(signals));

for s = 1:length(signals)
    idx = VisualSignals == signals(s);
    total_counts(s) = sum(idx);
    face_counts(s) = sum(strcmp(response(idx), 'face'));

end

face_ratio = face_counts ./ total_counts;

figure;
plot(signals,face_ratio)
xlabel('Visual Signal', 'FontSize', 17);
ylabel('Proportion of "Face" Responses', 'FontSize', 12);
title('Face Responses per Visual Signal Level', 'FontSize', 20);

%Saving the data
AllData = [FaceOrNot(:), accuracy(:), VisualSignals(:), reactiontime(:)];
save('AllData.mat', 'AllData');
save([userCode '.mat'], 'AllData');