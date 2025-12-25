pic=imread('1.jpg');
commandwindow;
Screen('Preference', 'SkipSyncTests', 1);
[wPtr, rect] = Screen('OpenWindow', max(Screen('Screens')), [255 255 255]); %,[0 0 1000 500]);

texture=Screen('MakeTexture',wPtr,pic);
Screen('DrawTexture',wPtr,texture);
Screen('Flip',wPtr);
KbWait();
WaitSecs(0.3);
sca;
