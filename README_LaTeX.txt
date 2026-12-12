STAT 435 -- LATEX EDITING AND COMPILATION

The editable document is STAT435_Hakim_Nizam_Report.tex.
The included PDF is the final 20-page report supplied by Hakim Nizam on
December 12, 2026, copied exactly as provided. The .tex file is the earlier
editable version and differs from this PDF in wording and layout. Compiling
the .tex recreates the earlier version, not the exact supplied final PDF.
This bundle contains that editable source, the supplied PDF, and all three figures.
It is an editing/compilation bundle. The full submission project supplies the
archived data and executable R analysis requested by the assignment.

OPEN IN OVERLEAF
1. Upload the LaTeX ZIP as a new project, preserving its figures/ folder.
2. Select STAT435_Hakim_Nizam_Report.tex as the main document.
3. Use the pdfLaTeX compiler and recompile.

COMPILE LOCALLY
From the folder containing the .tex and figures/ directory, run twice:
pdflatex -interaction=nonstopmode -halt-on-error STAT435_Hakim_Nizam_Report.tex
pdflatex -interaction=nonstopmode -halt-on-error STAT435_Hakim_Nizam_Report.tex

The source contains the prose, equations, finished tables, references, and R code
listings. The three supplied figures use these relative paths:
figures/06_report_residuals.png
figures/07_report_loss_comparison.png
figures/08_report_2025_predictions.png
Keep figures/ beside the .tex file when moving or uploading the project.

Compiling requires a LaTeX installation with the packages named in the preamble.
It does not require R, RStudio, Pandoc, BibTeX, or shell escape. All references
are embedded in the source; no .bib file is needed. Displayed R code is text;
LaTeX compilation does not execute the statistical analysis.

EDITING AND SUBMISSION
Edit the .tex directly for a LaTeX workflow. Its matching R Markdown source is
available in the full project. Rendering that .Rmd regenerates and overwrites
the .tex, so preserve direct .tex edits separately before returning to R Markdown.
Use STAT435_Hakim_Nizam_Report.pdf as the write-up and include the full project
to supply its data and R code. The two code guides in the full project are
optional explanatory material. The earlier editable source includes its
data-reuse and AI-assistance disclosure.
