# Butcher Task

## Summary
- Implements the multi-phase gambling task described in `Butcher.pdf` where participants choose between two gambles (A/B, then C/D) until 20 repeated responses end each phase, followed by a short feedback-free A vs C block.
- Scores are probabilistically sampled to simulate reward and punishment, and per-trial choices are collected for plotting and saving.
- `S1_data.mat` is expected to store each subject?s phase data, while `Butcher_tutorial.mp4` documents the task flow.

## Running
1. Start MATLAB, place the `butcher task` folder as the current directory, and run `Butcher.m`.
2. Enter the subject ID when prompted and respond with `A/B`, `C/D`, and later `A/C` trials as guided; the script enforces valid letters and terminates phases when a response repeats 20 times.
3. After trials finish, the data are saved to `<subject_id>_data.mat`, and figures showing choice streams across phases appear. Use the PDF/video for instructions or to demo the task to collaborators.
