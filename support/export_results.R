dir.create("results", showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)
write.csv(cv_results, "results/validation_results.csv", row.names = FALSE)
write.csv(test_results, "results/historical_2025_results.csv", row.names = FALSE)
write.csv(coefficient_check, "results/coefficient_check.csv", row.names = FALSE)
write.csv(svd_summary, "results/svd_shrinkage.csv", row.names = FALSE)
validation_predictions <- data.frame(qatar_train, Fold = fold_id, Mean_baseline = mean_cv_pred, OLS = ols_cv_pred, Ridge = ridge_cv_pred)
evaluation_predictions <- data.frame(qatar_test, Mean_baseline = mean_test_pred, OLS = ols_test_pred, Ridge = ridge_test_pred)
write.csv(validation_predictions, "results/validation_predictions.csv", row.names = FALSE)
write.csv(evaluation_predictions, "results/historical_2025_predictions.csv", row.names = FALSE)
bias <- tapply(residuals(ols_model), qatar_train$Year, mean)
year_bias <- data.frame(Year = names(bias), Mean_residual_seconds = as.numeric(bias))
write.csv(year_bias, "results/training_year_bias.csv", row.names = FALSE)
data_summary <- do.call(rbind, lapply(qatar_data$sessions, function(s) {
  flags <- vapply(s$laps, function(lap) lap$eligible_green_slick, logical(1))
  data.frame(Year = s$year, Recorded = length(s$laps), Eligible = sum(flags), Excluded = sum(!flags))
}))
write.csv(data_summary, "results/data_summary.csv", row.names = FALSE)
write.csv(as.data.frame(table(qatar_train$Group)), "results/validation_group_sizes.csv", row.names = FALSE)
capture.output(sessionInfo(), file = "results/session_info.txt")
run_metadata <- data.frame(
  Item = c("Archive_MD5", "Archived_retrieval_time", "Development_years", "Evaluation_year",
    "Training_laps", "Evaluation_laps", "Validation_groups", "Selected_lambda", "Lambda_rule",
    "Primary_metric", "Secondary_metric", "R_version", "glmnet_version"),
  Value = c(unname(tools::md5sum(qatar_file)), qatar_data$retrieved_utc, "2023-2024", "2025",
    nrow(qatar_train), nrow(qatar_test), nlevels(qatar_train$Group), format(lambda_best, digits = 16),
    "Minimum six-group validation MSE", "RMSE (seconds)", "MAE (seconds)",
    R.version.string, as.character(packageVersion("glmnet")))
)
write.csv(run_metadata, "results/run_metadata.csv", row.names = FALSE)
save(qatar_data, qatar_train, qatar_test, ols_model, ridge_cv, cv_results, test_results,
  coefficient_check, svd_summary, shrinkage, lambda_best, n_train,
  qatar_colors, year_colors, absolute_gain, squared_gain,
  plot_loss_comparison, plot_svd_shrinkage, validation_predictions,
  evaluation_predictions, year_bias, data_summary, run_metadata, file = "results/analysis_objects.RData")
export_plot <- function(filename, width, height, drawing) {
  png(file.path("figures", filename), width = width, height = height, units = "in", res = 180)
  on.exit(dev.off())
  force(drawing)
}
export_plot("01_qatar_2023_exploration.png", 7.5, 5, {
  plot(qatar_2023_candidates$LapNumber, qatar_2023_candidates$LapTime,
    pch = 19, col = qatar_colors[qatar_2023_candidates$Compound],
    xlab = "Race lap number", ylab = "Lap time (seconds)",
    main = "Qatar 2023: screened lap times")
  legend("topright", legend = names(qatar_colors), col = qatar_colors, pch = 19, bty = "n")
})
export_plot("02_training_residuals_by_year.png", 7.5, 5, {
  plot(fitted(ols_model), residuals(ols_model), pch = 19,
    col = year_colors[as.character(qatar_train$Year)],
    xlab = "Fitted lap time (seconds)", ylab = "Residual (seconds)",
    main = "OLS training residuals by year")
  abline(h = 0, lty = 2, col = "gray40")
  legend("topleft", legend = names(year_colors), col = year_colors, pch = 19, bty = "n")
})
export_plot("03_ridge_validation_curve.png", 7.5, 5.5, {
  par(mar = c(6.2, 5, 3.5, 1.5))
  plot(ridge_cv)
})
export_plot("04_historical_loss_comparison.png", 8, 7, plot_loss_comparison())
export_plot("05_svd_shrinkage.png", 7.5, 5.5, plot_svd_shrinkage())
export_plot("06_report_residuals.png", 6.3, 3.4, {
  par(mar = c(4.2, 4.3, 2.3, 1), mgp = c(2.7, 0.8, 0))
  plot(fitted(ols_model), residuals(ols_model), pch = 19,
    col = year_colors[as.character(qatar_train$Year)],
    xlab = "Fitted lap time (seconds)", ylab = "Residual (seconds)",
    main = "OLS training residuals by year")
  abline(h = 0, lty = 2, col = "gray40")
  legend("topleft", legend = names(year_colors), col = year_colors, pch = 19, bty = "n")
})
export_plot("07_report_loss_comparison.png", 6.3, 4.7, {
  par(mfrow = c(2, 1), mar = c(3.7, 4.6, 2.1, 0.9), mgp = c(2.6, 0.7, 0))
  plot(qatar_test$LapNumber, absolute_gain, pch = 19,
    col = qatar_colors[qatar_test$Compound],
    xlab = "Race lap number", ylab = "Mean - ridge (seconds)",
    main = "Absolute-error difference")
  abline(h = 0, lty = 2, col = "gray40")
  legend("bottomright", legend = names(qatar_colors), col = qatar_colors,
    pch = 19, bty = "n", cex = 0.85)
  plot(qatar_test$LapNumber, squared_gain, pch = 19,
    col = qatar_colors[qatar_test$Compound],
    xlab = "Race lap number", ylab = expression("Mean - ridge (" * s^2 * ")"),
    main = "Squared-error difference")
  abline(h = 0, lty = 2, col = "gray40")
})
source(file.path("support", "draw_report_predictions.R"))
