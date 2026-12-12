# Run from the project folder after saving the report source.
if (!rmarkdown::pandoc_available()) {
  bundled_pandoc <- "C:/Program Files/RStudio/resources/app/bin/quarto/bin/tools"
  if (dir.exists(bundled_pandoc)) Sys.setenv(RSTUDIO_PANDOC = bundled_pandoc)
}
options(tinytex.install_packages = FALSE)
report_args <- commandArgs(trailingOnly = TRUE)
report_input <- if (length(report_args)) report_args[1] else "STAT435_Hakim_Nizam_Report.Rmd"
rmarkdown::render(report_input, output_format = "pdf_document")
