# Final Project

## Summary
- `FinalProject_Sotoude.m` implements a Psychtoolbox oddball/change-detection experiment where the participant searches for the odd letter or shape among four stimuli, reacts via `A/S/D/F` keys, and the trial sequence randomly alternates between letter and shape blocks with 50% shift probability.
- The script tracks shift costs, accuracy, and reaction times, plots the shift vs. no-shift reaction times, and saves `<subject>_baseline.mat` together with the computed switch-cost summary.
- Supporting materials include the Persian `??????? ?????` document/PDF and the NIHMS paper, which describe the theoretical background and experimental design, while `123_baseline.mat` stores sample baseline responses.

## Running
1. Open MATLAB with Psychtoolbox installed, change into this folder, and run `FinalProject_Sotoude.m`.
2. Follow the on-screen instructions: press any key to start, then use `A/S/D/F` to report which of the four stimuli is different while the code monitors shift vs. repeat trials.
3. After the session the script prints the switch cost, displays a simple bar graph comparing reaction times, and saves the trial data for later analysis. Consult the Persian documentation for trial parameters or to prepare a report for Dr. Rezayat.
