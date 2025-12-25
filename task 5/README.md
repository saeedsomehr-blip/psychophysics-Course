# Task 5 / Visual stimuli and figure exercises

## Summary
- `Sotoudemehr6_figure.m` is a multi-part script that (1) plots random data as a line/scatter pair, (2) loads `task 5/pic/1.jpg`, converts it to grayscale, crops and adds noise, and (3) saves and reloads simple variables (`var.mat`).
- `lesson9.m` demonstrates how to open a Psychtoolbox window, display `1.jpg`, and wait for a key press before closing; it supports the static stimulus presentation used in the figure exercises.
- The `pic/` directory holds the source images used in the scripts plus a `noise.jpg` output and a copy of the figure files in `Sotoudemehr6_figure.rar`.

## Running
1. Run `Sotoudemehr6_figure.m` so you can inspect the plotting pipeline, grayscale/noise steps, and the saved `var.mat` file.
2. Launch `lesson9.m` to push `1.jpg` to the screen via Psychtoolbox?ensure Psychtoolbox is initialized and the `pic` folder is reachable from the current working directory.
3. Reuse the saved `noise.jpg` and `var.mat` in downstream experiments or documentation for this task.
