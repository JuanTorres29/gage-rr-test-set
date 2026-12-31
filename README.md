# Gage R&R test set

Seven small data sets to check a program that calculates crossed Gage R&R studies by analysis of variance, with the numbers that it should give.

A Gage R&R study asks how much of the variation in a set of measurements comes from the measuring itself, that is, from the gage and from the people who use it. The first two files are textbook examples. In the other five, the program has to make a choice: drop an interaction or keep it, and what to do with a component that comes out negative.

| File | What it checks | Total Gage R&R, variance | % Study Variation | Distinct categories |
| --- | --- | ---: | ---: | ---: |
| [1-aiag.csv](data/1-aiag.csv) | The example of the AIAG manual and of Minitab’s help | 0.0914285375 | 27.86 | 4 |
| [2-montgomery.csv](data/2-montgomery.csv) | 20 parts and two repeats, with a negative interaction | 0.8937925170 | 28.32 | 4 |
| [3-interaction-p-0.10.csv](data/3-interaction-p-0.10.csv) | An interaction with p = 0.10, which leaves the model | 0.1029707028 | 29.45 | 4 |
| [4-interaction-p-0.03.csv](data/4-interaction-p-0.03.csv) | An interaction with p = 0.03, which stays | 0.1098688889 | 30.38 | 4 |
| [5-operators-with-the-same-average.csv](data/5-operators-with-the-same-average.csv) | A negative operator component, which counts as zero | 0.0399732764 | 18.84 | 7 |
| [6-same-average-and-interaction.csv](data/6-same-average-and-interaction.csv) | The two together: the interaction stays, and the operators count as zero | 0.0603602881 | 23.01 | 5 |
| [7-parts-nearly-alike.csv](data/7-parts-nearly-alike.csv) | A negative component for the parts, and never less than one category | 0.0914285375 | 100.00 | 1 |

## Use it

Each data file has one measurement per row: `part`, `operator`, `trial`, and `y`.

- **By hand.** Load a file, run a crossed study with a limit of 0.05 for the interaction, and compare with the table.
- **In automated tests.** [expected.json](expected.json) and [expected.csv](expected.csv) have the variance, % contribution, standard deviation, study variation, and % study variation of every source, to 12 decimals, and the p-value of the interaction.

If you run it in a program and something does not agree, open an issue and tell me what you got.

## Where the numbers come from

[reference.R](reference.R) gets them from the function `ss.rr` of the R package [SixSigma](https://cran.r-project.org/package=SixSigma), version 0.11.1. It works them out again from the mean squares of base R, and stops if the two differ by more than 0.000000000001.

[minitab-printed.csv](minitab-printed.csv) has the 44 numbers that Minitab prints for file 1 on [its help page](https://support.minitab.com/en-us/minitab/help-and-how-to/quality-and-process-improvement/measurement-system-analysis/how-to/gage-study/crossed-gage-r-r-study/before-you-start/example/), without the interaction. [check.R](check.R) compares them, and all of them agree to the last digit printed. For file 2, Montgomery’s book gets 0.88 + 0.01 = 0.89.

GitHub also runs both scripts with the current versions of R and SixSigma, and [shows each run](https://github.com/JuanTorres29/gage-rr-test-set/actions).

## The choices behind the numbers

- Parts and operators are random.
- The interaction leaves the model when its p-value is not below 0.05, and its sum of squares then goes to repeatability. Some programs let you choose another limit. With 0.25, the interaction of file 3 stays, and its % Study Variation is 29.74.
- A negative component counts as zero.
- The study variation is six standard deviations.
- The number of distinct categories is 1.41 times the standard deviation of the parts over that of the gage. It is cut down to a whole number, and it is never less than 1. A program that rounds instead gives 5 for files 1 to 3, and 6 for file 6.

## What it does not cover

Nested or expanded studies, attribute agreement, missing measurements, tolerances, charts, and the average and range method. That method can give another answer with the same data: for file 1, the AIAG manual gets 26.68% and five categories.

## Whose data they are

- **File 1:** the 90 measurements in the AIAG’s *Measurement Systems Analysis*, fourth edition, 2010, which Minitab uses in its help.
- **File 2:** Example 13.2 of D. C. Montgomery’s *Design and Analysis of Experiments*, as told in [lesson 13 of STAT 503](https://online.stat.psu.edu/stat503/Lesson13), Penn State.
- **Files 3 to 7:** file 1, with a constant added to some groups of measurements. The spread of the repeats does not change.

The rest is mine, and you can use it and change it without asking ([CC0](LICENSE)). It is not affiliated with the AIAG, Minitab, or the authors of SixSigma.

Juan Torres, Bogotá
