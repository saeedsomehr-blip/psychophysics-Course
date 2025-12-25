# Face Detection Experiments

## Summary
- `facedetection.m` is the Psychtoolbox experiment from the face-detection unit: it loads the grayscale images from the local `faces/` and `objects/` subfolders, corrupts them with salt-and-pepper noise at five levels, randomizes presentations, collects ?face?/?non-face? responses, and saves `AllData.mat` that includes accuracy, reaction time, and signal strength for each user code.
- The folder also contains earlier pilot scripts (`OMO_Experiment1.m`, `OMO_Experiment2.m`, `OMO_Task.m`, `Taskswitch.m`) along with data files (e.g., `123.mat`, `task_data.mat`) plus documentation (`Face Detection.pdf`, `nature2006.pdf`) illustrating how the stimuli and protocols were designed.
- `dafadsf.m` and `finalone.m` house auxiliary utilities from the broader project, and `facedetection.asv` and `Taskswitch.asv` track recent workspace state for MATLAB.

## Running
1. Install Psychtoolbox, open MATLAB in this folder, and ensure the `faces/` and `objects/` directories contain the stimulus bitmaps.
2. Execute `facedetection.m`, provide a user code when prompted, and follow the fixation/stimulus/response loop (press the right arrow for faces, left for non-faces).
3. After the session the script plots face-response ratios versus signal levels and saves a `<userCode>.mat` file replicating `AllData.mat`; you can use the PDF instructions to reproduce the noise levels or extend the trial order.
