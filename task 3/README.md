# Task 3 / Grade calculations and clinical triage

## Summary
- `Classscores.m` is a simple loader that pulls the variables from `ClassScores.mat` into the MATLAB workspace so the rest of the scripts can consume `scores`.
- `Sotoudemehr3_Basics2.m` loads the class scores, applies the given weights for homework, mids, and the final, then reports how many students passed, their average, and the standard deviation.
- `Sotoudemehr5_Platform1.m` reads BAI/BDI questionnaire values and routes the participant into one of four intervention protocols, with extra questions for suicidal ideation before choosing protocols 2?4.

## Running
1. Run `Sotoudemehr3_Basics2.m` after ensuring `ClassScores.mat` is in this directory so it can compute the final grades and print the pass statistics.
2. Execute `Sotoudemehr5_Platform1.m` to see how different anxiety and depression scores map to intervention paths.
3. Use `Classscores.m` directly if you need to import additional `.mat` data into the workspace for exploration.
