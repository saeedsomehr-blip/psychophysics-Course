# Task 1 / Foundations

## Summary
- `Sotoudemehr1_Initial.m` walks through basic matrix construction, transposition, random matrices, and simple statistics that introduce MATLAB indexing and built-in functions.
- `Sotoudemehr2_Spiral.m` builds a nested 13?13 matrix whose rings decrement from 5 to 0 and puts `NaN` in the center to illustrate structured assignment.
- `Sotoudemehr_facedetection.m` runs a Psychtoolbox-based face vs. object discrimination experiment, adds salt-and-pepper noise levels, randomizes trials, collects reaction times, plots responses, and saves `AllData.mat`.

## Running
1. Make sure Psychtoolbox is installed and the script runs from a folder that contains `faces/` and `objects/` (see `Face Detection/faces` and `Face Detection/objects` for the example stimuli).
2. Run `Sotoudemehr_facedetection` to load the images, present the trial loop, and generate `AllData.mat` with accuracy/reaction-time data.
3. The two shorter scripts can be run separately for their matrix demonstrations.
