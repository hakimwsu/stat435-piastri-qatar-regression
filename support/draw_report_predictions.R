# Draw the fixed 2025 predictions; no model is fitted by this script.
# Run from outputs/STAT435_Qatar_Project.
d <- read.csv("results/historical_2025_predictions.csv")
prediction_columns <- c("Mean_baseline", "OLS", "Ridge")
stopifnot(
  nrow(d) == 47L,
  all(d$Year == 2025L),
  length(unique(d$Stint)) == 3L,
  !anyDuplicated(d$LapNumber),
  all(is.finite(as.matrix(d[, c("LapNumber", "LapTime", prediction_columns)])))
)
d <- d[order(d$LapNumber), ]
stint_rows <- split(seq_len(nrow(d)), d$Stint)
stopifnot(sum(lengths(stint_rows)) == 47L,
          identical(sort(unlist(stint_rows, use.names = FALSE)), seq_len(47L)))

model_colors <- c(Mean_baseline = "#707070", OLS = "#0072B2", Ridge = "#7B3294")
model_line_types <- c(Mean_baseline = 2, OLS = 1, Ridge = 1)
stint_ranges <- lapply(stint_rows, function(i) range(d$LapNumber[i]))
stint_centers <- vapply(stint_ranges, mean, numeric(1))
stint_dividers <- vapply(seq_len(length(stint_ranges) - 1L), function(k) {
  mean(c(stint_ranges[[k]][2], stint_ranges[[k + 1L]][1]))
}, numeric(1))

png("figures/08_report_2025_predictions.png", width = 6.3, height = 4.2,
    units = "in", res = 200, pointsize = 12, bg = "white")
layout(matrix(c(1, 2), ncol = 1), heights = c(0.42, 3.78))

# A separate legend strip leaves the data area unobstructed.
par(mar = c(0, 0, 0, 0))
plot.new()
legend("center", legend = c("Observed", "Mean baseline", "OLS", "Ridge"),
       col = c("black", model_colors), pch = c(16, NA, NA, NA),
       lty = c(NA, model_line_types), lwd = c(NA, 1.8, 2.1, 2.1),
       ncol = 4, bty = "n", cex = 0.90, x.intersp = 0.65)

par(mar = c(3.8, 4.2, 1.0, 0.65), mgp = c(2.65, 0.75, 0), las = 1)
plot(d$LapNumber, d$LapTime, type = "n", xlim = c(1, 58),
     ylim = c(82.5, 89.5), xaxs = "i", yaxs = "i", axes = FALSE,
     xlab = "Race lap number", ylab = "Lap time (seconds)")
abline(h = 83:89, col = "#EBEBEB", lwd = 0.7)
abline(v = stint_dividers, col = "#C7C7C7", lty = 3, lwd = 0.8)
axis(1, at = c(2, 10, 20, 30, 40, 50, 57))
axis(2, at = 83:89)
box(col = "#606060")

# Each model uses all 47 saved predictions, with no segment across a stint boundary.
plotted_prediction_counts <- setNames(integer(length(prediction_columns)), prediction_columns)
for (model in prediction_columns) {
  for (i in stint_rows) {
    lines(d$LapNumber[i], d[[model]][i], col = model_colors[model],
          lty = model_line_types[model], lwd = if (model == "Mean_baseline") 1.8 else 2.1)
    plotted_prediction_counts[model] <- plotted_prediction_counts[model] + length(i)
  }
}
points(d$LapNumber, d$LapTime, pch = 16, col = "black", cex = 0.62)
stint_labels <- vapply(stint_rows, function(i) {
  paste("Stint", d$Stint[i[1]], "-", d$Compound[i[1]])
}, character(1))
mtext(stint_labels, side = 3, at = stint_centers, line = 0.15, cex = 0.80)
dev.off()

stopifnot(all(plotted_prediction_counts == 47L))
cat("Observed points: ", nrow(d), "; predictions per model: ",
    paste(plotted_prediction_counts, collapse = ", "), "\n", sep = "")
for (i in stint_rows) {
  errors <- lapply(prediction_columns, function(model) d$LapTime[i] - d[[model]][i])
  cat("Stint ", d$Stint[i[1]], " (", d$Compound[i[1]], "), n=", length(i),
      ": RMSE [Mean, OLS, Ridge] = ",
      paste(sprintf("%.6f", vapply(errors, function(e) sqrt(mean(e^2)), numeric(1))),
            collapse = ", "), "\n", sep = "")
}
