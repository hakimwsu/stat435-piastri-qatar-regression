# STAT 435: Qatar F1 Lap-Time Regression

**[Read the final project report (PDF)](STAT435_Hakim_Nizam_Report.pdf)** · [Browse the data](data/) · [View the R analysis](analysis.R) · [Explore saved results](results/)

Hakim Nizam's STAT 435 project compares ordinary least squares (OLS) and ridge regression with a training-mean baseline for historical Qatar Grand Prix lap-time prediction. The three predictors are lap number, tyre life, and a numeric indicator for hard tyres.

## Study and results

The analysis uses 79 screened laps from 2023–2024 for development, with six year-and-stint validation groups, and evaluates predictions on 47 screened laps from 2025. Ridge's penalty is selected by minimum grouped validation MSE; scaling is fitted within each training fold.

Historical 2025 errors, in seconds (rounded to six decimal places):

| Model | RMSE | MAE |
| --- | ---: | ---: |
| Mean baseline | 1.656481 | 1.377297 |
| OLS | 1.766276 | 1.606117 |
| Ridge | 1.559279 | 1.440516 |

Ridge has the lowest RMSE; the mean baseline has the lowest MAE. Full-precision values are in [historical_2025_results.csv](results/historical_2025_results.csv).

These are historical predictions of screened laps conditional on recorded tyre information. The 2025 data had previously been explored in MATH 420, so this evaluation is not an untouched prospective test. The report discusses this prior exposure, dependence among laps, and the limits of the study.

## Reproduce the analysis

Run from the repository's root folder with R and the `jsonlite` and `glmnet` packages installed:

```r
install.packages(c("jsonlite", "glmnet"))
```

```sh
Rscript --vanilla analysis.R
```

The script rebuilds the saved results and figures from the included [JSON archive](data/qatar_source_archive.json). No live download or API authentication is required. The saved run used R 4.6.1 and glmnet 5.1; [run_metadata.csv](results/run_metadata.csv) and [session_info.txt](results/session_info.txt) record the analysis settings and environment. RStudio is optional; an [RStudio project](STAT435_Qatar_Project.Rproj) is included.

## Repository contents

| Location | Contents |
| --- | --- |
| [Final report](STAT435_Hakim_Nizam_Report.pdf) | Main project write-up |
| [analysis.R](analysis.R) | Data preparation, grouped validation, model fitting, and evaluation |
| [data/](data/) | Archived source data |
| [results/](results/) | Predictions, metrics, checks, saved analysis objects, and metadata |
| [figures/](figures/) | Exported report and guide figures |
| [support/](support/) | Result-export and prediction-plot helpers |
| [README.txt](README.txt) | Detailed reproduction, rendering, and provenance notes |
| [README_LaTeX.txt](README_LaTeX.txt) | LaTeX compilation instructions |

## Report sources and optional guides

The final PDF supplied by Hakim Nizam is the primary report. The included [R Markdown](STAT435_Hakim_Nizam_Report.Rmd) and [LaTeX](STAT435_Hakim_Nizam_Report.tex) sources are an earlier editable version and differ from the final PDF in wording and layout. Rendering or compiling those sources recreates that earlier version and can overwrite the final PDF; preserve a separate copy before regenerating. See [README.txt](README.txt) for rendering requirements and commands.

Two optional code guides explain the analysis in more detail. Read them after the main report, in this order:

1. [Guide 1: Validation](STAT435_Code_Guide_1_Validation.pdf) — group folds, scaling, tuning, and held-out predictions.
2. [Guide 2: Evaluation](STAT435_Code_Guide_2_Evaluation.pdf) — historical predictions, error metrics, paired losses, and diagnostics.

Matching editable sources are included. The existing report sources and reproduction notes retain the record of reused data and AI assistance with coding guidance, mathematical explanations, and drafting/editing.
