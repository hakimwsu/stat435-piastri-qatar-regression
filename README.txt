STAT 435 -- HAKIM NIZAM -- QATAR LAP-TIME PROJECT

SUBMISSION CONTENTS
The main write-up is STAT435_Hakim_Nizam_Report.pdf (20 pages, including references).
The project folder supplies the data and executable R code requested by the assignment.
Keep the folder structure intact after extracting the submission ZIP.
The separate LaTeX ZIP is an editing bundle; it does not replace the data-and-code project.

Main files:
- STAT435_Hakim_Nizam_Report.pdf: complete project report.
- analysis.R: reproducible analysis comparing the mean baseline, OLS, and ridge.
- data/qatar_source_archive.json: archived historical source data.
- support/export_results.R: exports analysis tables, figures, and metadata.
- support/draw_report_predictions.R: draws the saved 2025 predictions without fitting models.
- results/: saved predictions, comparisons, checks, analysis objects, and package information.
- figures/: eight exported figures used by the report and optional guides.
- STAT435_Hakim_Nizam_Report.Rmd and .tex: earlier editable report sources; see the version note below.
- STAT435_Qatar_Project.Rproj: RStudio project file.
- render_report.R: helper for rendering an R Markdown source to PDF.

PDF VERSION NOTE
The report PDF is the final PDF supplied by Hakim Nizam on December 12, 2026,
copied exactly as provided. The included .Rmd and .tex files are the earlier
editable version and differ from this PDF in wording and layout. Rendering or
compiling those sources recreates the earlier version and can overwrite the
supplied PDF. Keep a separate copy of the final PDF before regenerating a report.
The reproduction instructions below apply to the analysis and editable sources.

The two code guides are optional explanatory material, not additional required reports.
If using them, read the main report, then STAT435_Code_Guide_1_Validation.pdf
(9 pages), then STAT435_Code_Guide_2_Evaluation.pdf (7 pages).
Their matching .Rmd and .tex sources are included. Guide 1 explains group folds,
scaling, tuning, and held-out predictions; Guide 2 explains historical predictions,
RMSE/MAE, paired losses, and diagnostics using the same analysis.

REPRODUCING THE ANALYSIS
Use this extracted project folder as the working directory. Open the .Rproj in
RStudio, run the script from another R editor, or use a terminal in this folder.
Required analysis packages: jsonlite and glmnet. The saved run used R 4.6.1 and glmnet 5.1.
If needed, install the packages in R with install.packages(c("jsonlite", "glmnet")).
Run source("analysis.R") in R, or run:
Rscript --vanilla analysis.R

The script rebuilds the saved results and figures from the included JSON archive.
No API authentication, live download, or earlier MATH 420 file path is required.
The earlier MATH 420 Python/VS Code work supplied the archived data; R performs
the current statistical analysis. RStudio is an optional editor.

RENDERING THE R MARKDOWN DOCUMENTS
Rendering requires rmarkdown, knitr, Pandoc, and a LaTeX installation with booktabs
and float. The optional guides also require the LaTeX package fvextra.
The documents read the supplied saved outputs; the guides also read analysis.R.
After changing the analysis, run analysis.R before rendering the documents.
From this project folder, run:
Rscript --vanilla render_report.R
Rscript --vanilla render_report.R STAT435_Code_Guide_1_Validation.Rmd
Rscript --vanilla render_report.R STAT435_Code_Guide_2_Evaluation.Rmd
The last two commands are needed only when regenerating the optional guides.
The main report can also be knitted in RStudio, or rendered with source("render_report.R").

LATEX / OVERLEAF
The .tex files contain finished tables, equations, references, and code listings.
Compiling them does not require R, RStudio, Pandoc, BibTeX, or shell escape.
Keep the supplied figures/ folder beside the .tex files. Use pdfLaTeX and compile
twice. For the main report, run each of these commands:
pdflatex -interaction=nonstopmode -halt-on-error STAT435_Hakim_Nizam_Report.tex
pdflatex -interaction=nonstopmode -halt-on-error STAT435_Hakim_Nizam_Report.tex
For Overleaf, upload the LaTeX ZIP as a new project and select
STAT435_Hakim_Nizam_Report.tex as the main document. See README_LaTeX.txt.
Rendering an .Rmd regenerates its .tex, so preserve direct .tex edits separately.

STUDY AND REPRODUCIBILITY RECORD
Development: 79 screened Qatar 2023-2024 laps in six year-and-stint validation groups.
Historical evaluation: 47 screened Qatar 2025 laps, previously explored in MATH 420.
Predictors: LapNumber, TyreLife, and a numeric Hard indicator; unpenalized intercept.
Ridge uses alpha=0, Gaussian loss, training-fold scaling, and 100 penalties from
1000 to 0.0001. The selected penalty minimizes six-group validation MSE:
0.774263682681127. Scores give equal weight to each lap.
2025 RMSE (seconds): mean 1.656481, OLS 1.766276, ridge 1.559279.
2025 MAE (seconds): mean 1.377297, OLS 1.606117, ridge 1.440516.
Ridge has the lowest RMSE; the mean baseline has the lowest MAE.
These are historical predictions of screened laps conditional on recorded tyre
information. The report explains prior data exposure, dependence, and scope limits.
results/run_metadata.csv records the archive MD5, penalty, metric rules, and versions.
The earlier editable report sources record reused data and AI assistance for
coding guidance, mathematical explanations, and drafting/editing.
