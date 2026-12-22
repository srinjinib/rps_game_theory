# Rock, Paper, Scissors – Predicting the Next Move

An empirical study of Rock-Paper-Scissors using game theory and statistical analysis to examine human decision-making, strategic patterns and deviations from Nash equilibrium.

## Overview

This project investigates whether human players follow the mixed-strategy Nash equilibrium, which requires choosing Rock, Paper and Scissors independently with equal probability (1/3 each).

Using experimental data, the analysis examines move frequencies, individual preferences, repeated choices and the influence of previous game outcomes.

## Dataset

- **Dataset:** WXZ2014
- **Source:** R package `stratEst`
- **Participants:** 72
- **Observations:** 21,600 moves
- **Rounds:** 300 per participant

Based on the experiment by Wang, Xu and Zhou (2014).

## Methods

- Descriptive statistics and chi-square goodness-of-fit tests
- Individual-level analysis of move frequencies
- Transition probability matrices
- Confidence intervals and hypothesis testing
- Expected payoff calculations for potential counter-strategies
- Analysis of move choices following wins, losses and draws

## Key Findings

- Rock was chosen slightly more frequently than Paper and Scissors.
- Individual players displayed substantial variation in move preferences.
- Players repeated their previous move more often than expected under independent random selection.
- Previous outcomes, particularly losses, were associated with identifiable patterns in subsequent choices.
- These patterns suggested potential opportunities for strategic exploitation.

## Files

- `rps_analysis.R` – R script for the statistical analysis and figure generation.
- `figure1.png` – Observed move frequencies and Nash equilibrium prediction.
- `figure2.png` – Transition probabilities between successive moves.
- `figure3.png` – Move choices following previous outcomes.
- `figure4.png` – Stay, upgrade and downgrade patterns.

## Reproducing the Analysis

Install the required R package:

```r
install.packages("stratEst")
```

Run `rps_analysis.R` in RStudio to reproduce the analysis and generate the figures.

## Author

**Srinjini Bandyopadhyay**  
B.Sc. Statistics, St. Xavier's College (Autonomous), Kolkata.
