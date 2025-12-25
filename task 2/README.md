# Task 2 / Basic scripting and reusable functions

## Summary
- `Sotoudemehr3_Basics1.m` shows how to build random RGB colors, permute and repeat image IDs, and confirm a double-entry password via the command window.
- `Sotoudemehr4_func.m` is a helper that fills a matrix with random scores, sums a target column (dropping the minimum value), and reports the total for a given `usercode`.
- `Sotoudemehr4_script.m` prompts for the inputs expected by the helper and calls it, so you can test different matrix sizes and columns from the REPL.

## Running
1. Open `Sotoudemehr4_script.m` and provide the `usercode`, matrix size (e.g., `[5 4]`), and target column when prompted.
2. Observe the console output for the summed scores and reuse the helper anywhere else you need random data with reported stats.
3. Use `Sotoudemehr3_Basics1.m` to explore random vectors, collections, and basic password handling.
