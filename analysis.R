# STAT 435: Historical Qatar F1 Lap-Time Analysis
# Hakim Nizam
# Qatar analysis adapted from the saved learning script; all required files are included.
# Run from this project folder. Packaging changes paths, not the fitted models.
library(jsonlite)
if (!interactive()) grDevices::pdf(file = NULL, width = 8, height = 6)

make_lap_row <- function(lap) {
  data.frame(
    LapNumber = lap$LapNumber,
    LapTime = lap$LapTime,
    TyreLife = lap$TyreLife,
    Compound = lap$Compound
  )
}

# Load the Qatar archive
qatar_file <- file.path("data", "qatar_source_archive.json")

qatar_data <- fromJSON(
  qatar_file,
  simplifyVector = FALSE
)

# Verify the archive identity before relying on session positions.
session_years <- vapply(qatar_data$sessions, function(s) as.integer(s$year), integer(1))
stopifnot(identical(session_years, c(2023L, 2024L, 2025L)))
stopifnot(all(vapply(qatar_data$sessions, function(s) {
  identical(s$event, "Qatar Grand Prix") && identical(s$session_code, "R") &&
    isTRUE(s$legal_history_default) &&
    all(vapply(s$laps, function(lap) identical(as.character(lap$DriverNumber), "81"), logical(1)))
}, logical(1))))

# Check the number of sessions and their years
length(qatar_data$sessions)

lapply(
  qatar_data$sessions,
  function(session) session$year
)


# Read the data source and screening rules
qatar_data$source
qatar_data$eligibility

# Select the 2023 Qatar session
qatar_2023 <- qatar_data$sessions[[1]]
qatar_2023$event

# Extract the eligibility flag for each lap
qatar_2023_eligible <- unlist(lapply(
  qatar_2023$laps,
  function(lap) lap$eligible_green_slick
))

# Count excluded and eligible laps
table(qatar_2023_eligible)


# Turn each recorded lap into a table row
qatar_lap_rows <- lapply(qatar_2023$laps, make_lap_row)

# Stack the rows into one table
qatar_2023_table <- do.call(rbind, qatar_lap_rows)

# Add stint information and screening flags
qatar_2023_table$Stint <- unlist(lapply(
  qatar_2023$laps,
  function(lap) lap$Stint
))

qatar_2023_table$InitialEligible <- qatar_2023_eligible

# Keep the laps that passed the initial screen
qatar_2023_candidates <- qatar_2023_table[
  qatar_2023_table$InitialEligible,
]

# Inspect the resulting table
dim(qatar_2023_candidates)
head(qatar_2023_candidates)

table(qatar_2023_candidates$Compound)


# Assign a color to each tyre compound
qatar_colors <- c(
  HARD = "steelblue",
  MEDIUM = "darkorange"
)

# Plot candidate lap times across the race
plot(
  x = qatar_2023_candidates$LapNumber,
  y = qatar_2023_candidates$LapTime,
  col = qatar_colors[qatar_2023_candidates$Compound],
  pch = 19,
  xlab = "Race lap number",
  ylab = "Lap time (seconds)",
  main = "Piastri - Qatar 2023: candidate laps"
)

legend(
  "topright",
  legend = names(qatar_colors),
  col = qatar_colors,
  pch = 19,
  bty = "n",
  cex = 0.8
)


# Build a candidate-lap table for one session
make_candidate_table <- function(session) {
  rows <- lapply(session$laps, make_lap_row)
  lap_table <- do.call(rbind, rows)
  
  lap_table$Year <- session$year
  
  lap_table$Stint <- unlist(lapply(
    session$laps,
    function(lap) lap$Stint
  ))
  
  lap_table$InitialEligible <- unlist(lapply(
    session$laps,
    function(lap) lap$eligible_green_slick
  ))
  
  lap_table[lap_table$InitialEligible, ]
}


# Apply the function to the first two sessions
training_tables <- lapply(
  qatar_data$sessions[1:2],
  make_candidate_table
)

# Combine the two years
qatar_train <- do.call(rbind, training_tables)

# Check the combined data
dim(qatar_train)
table(qatar_train$Year)


# Represent tyre compound with a numeric indicator
stopifnot(nrow(qatar_train) == 79L,
  all(complete.cases(qatar_train)),
  all(is.finite(as.matrix(qatar_train[, c("LapNumber", "LapTime", "TyreLife", "Stint", "Year")]))),
  all(qatar_train$LapTime > 0), all(qatar_train$TyreLife > 0),
  all(qatar_train$Compound %in% c("HARD", "MEDIUM")),
  anyDuplicated(qatar_train[, c("Year", "LapNumber")]) == 0L)

qatar_train$Hard <- as.integer(
  qatar_train$Compound == "HARD"
)

# Fit ordinary least squares
ols_model <- lm(
  LapTime ~ LapNumber + TyreLife + Hard,
  data = qatar_train
)

# Inspect the fitted model
summary(ols_model)


# Compare observed times with fitted times
head(data.frame(
  Observed = qatar_train$LapTime,
  Fitted = fitted(ols_model),
  Residual = residuals(ols_model)
))

# Calculate training root mean squared error
train_rmse <- sqrt(mean(residuals(ols_model)^2))
train_rmse


# Assign colors to the two training years
year_colors <- c(
  "2023" = "darkorange",
  "2024" = "steelblue"
)

# Plot residuals against fitted lap times
plot(
  x = fitted(ols_model),
  y = residuals(ols_model),
  col = year_colors[as.character(qatar_train$Year)],
  pch = 19,
  xlab = "Fitted lap time (seconds)",
  ylab = "Residual (seconds)",
  main = "OLS residuals by year"
)

abline(h = 0, lty = 2, col = "gray40")

legend(
  "topright",
  legend = names(year_colors),
  col = year_colors,
  pch = 19,
  bty = "n",
  cex = 0.8
)

# Calculate the mean residual within each year
tapply(residuals(ols_model), qatar_train$Year, mean)


# Identify each year-and-stint combination
qatar_train$Group <- interaction(
  qatar_train$Year,
  qatar_train$Stint,
  sep = "_",
  drop = TRUE
)

# Inspect group sizes and the number of groups
table(qatar_train$Group)
nlevels(qatar_train$Group)


# Store the three predictors in a numeric matrix
x_train <- as.matrix(
  qatar_train[, c("LapNumber", "TyreLife", "Hard")]
)

# Store the response
y_train <- qatar_train$LapTime

# Assign each group an integer validation-fold label
fold_id <- as.integer(qatar_train$Group)

stopifnot(length(fold_id) == nrow(x_train), nlevels(qatar_train$Group) == 6L,
  all(table(fold_id) > 0), qr(cbind(1, x_train))$rank == ncol(x_train) + 1L)

# Check the inputs
dim(x_train)
length(y_train)
table(fold_id)


library(glmnet)

# Try 100 penalty strengths, from strong to weak
lambda_grid <- 10^seq(3, -4, length.out = 100)

# Tune ridge using our six whole-stint folds
ridge_cv <- cv.glmnet(
  x = x_train,
  y = y_train,
  family = gaussian(),
  alpha = 0,
  lambda = lambda_grid,
  foldid = fold_id,
  type.measure = "mse",
  standardize = TRUE,
  intercept = TRUE,
  grouped = TRUE,
  keep = TRUE
)

# Inspect the selected penalty and validation RMSE
ridge_cv$lambda.min
sqrt(min(ridge_cv$cvm))

# Plot validation error across penalty strengths
plot(ridge_cv)


# Create spaces for held-out predictions
ols_cv_pred <- rep(NA_real_, length(y_train))
mean_cv_pred <- rep(NA_real_, length(y_train))

# Hold out one complete group at a time
for (k in sort(unique(fold_id))) {
  held_out <- fold_id == k

  # Every fitting fold must support a unique OLS coefficient vector.
  stopifnot(qr(cbind(1, x_train[!held_out, , drop = FALSE]))$rank == ncol(x_train) + 1L)
  
  fold_ols <- lm(
    LapTime ~ LapNumber + TyreLife + Hard,
    data = qatar_train[!held_out, ]
  )
  
  ols_cv_pred[held_out] <- predict(
    fold_ols,
    newdata = qatar_train[held_out, ]
  )
  
  mean_cv_pred[held_out] <- mean(y_train[!held_out])
}

# Retrieve ridge's held-out predictions at its selected penalty
ridge_index <- match(ridge_cv$lambda.min, ridge_cv$lambda)
ridge_cv_pred <- ridge_cv$fit.preval[, ridge_index]
stopifnot(all(is.finite(c(ols_cv_pred, mean_cv_pred, ridge_cv_pred))))

# Define two prediction-error measures
rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}

mae <- function(actual, predicted) {
  mean(abs(actual - predicted))
}

# Compare all three methods using the same held-out laps
cv_results <- data.frame(
  Model = c("Mean baseline", "OLS", "Ridge"),
  CV_RMSE = c(
    rmse(y_train, mean_cv_pred),
    rmse(y_train, ols_cv_pred),
    rmse(y_train, ridge_cv_pred)
  ),
  CV_MAE = c(
    mae(y_train, mean_cv_pred),
    mae(y_train, ols_cv_pred),
    mae(y_train, ridge_cv_pred)
  )
)

cv_results


# Calculate predictor means and population standard deviations
x_mean <- colMeans(x_train)
x_sd <- apply(
  x_train, 2,
  function(v) sqrt(mean((v - mean(v))^2))
)

# Standardize predictors and center the response
Z_train <- scale(x_train, center = x_mean, scale = x_sd)
y_centered <- y_train - mean(y_train)

n_train <- nrow(Z_train)
lambda_best <- ridge_cv$lambda.min

# Solve the ridge normal equations
b_ridge <- solve(
  crossprod(Z_train) +
    n_train * lambda_best * diag(ncol(Z_train)),
  crossprod(Z_train, y_centered)
)

# Convert coefficients back to the original predictor units
ridge_slopes <- as.numeric(b_ridge) / x_sd
ridge_intercept <- mean(y_train) - sum(x_mean * ridge_slopes)
ridge_manual <- c(ridge_intercept, ridge_slopes)

# Retrieve the package's coefficients
ridge_package <- as.numeric(coef(ridge_cv, s = "lambda.min"))

# Compare the two calculations with OLS
coefficient_check <- data.frame(
  Term = c("(Intercept)", colnames(x_train)),
  OLS = as.numeric(coef(ols_model)),
  Ridge_manual = as.numeric(ridge_manual),
  Ridge_glmnet = ridge_package
)

coefficient_check
coefficient_difference <- max(abs(ridge_manual - ridge_package))
coefficient_difference
stopifnot(is.finite(coefficient_difference), coefficient_difference < 1e-5)


# Build the 2025 historical evaluation table
qatar_test <- make_candidate_table(qatar_data$sessions[[3]])
qatar_test$Hard <- as.integer(qatar_test$Compound == "HARD")

stopifnot(nrow(qatar_test) == 47L, all(qatar_test$Year == 2025),
  all(complete.cases(qatar_test)),
  all(is.finite(as.matrix(qatar_test[, c("LapNumber", "LapTime", "TyreLife", "Stint", "Year")]))),
  all(qatar_test$LapTime > 0), all(qatar_test$TyreLife > 0),
  all(qatar_test$Compound %in% c("HARD", "MEDIUM")),
  anyDuplicated(qatar_test[, c("Year", "LapNumber")]) == 0L)

# Preserve the training predictor order
x_test <- as.matrix(qatar_test[, colnames(x_train)])
y_test <- qatar_test$LapTime

# Generate predictions using the fitted models
mean_test_pred <- rep(mean(y_train), length(y_test))

ols_test_pred <- predict(
  ols_model,
  newdata = qatar_test
)

ridge_test_pred <- as.numeric(predict(
  ridge_cv,
  newx = x_test,
  s = "lambda.min"
))
stopifnot(all(is.finite(c(mean_test_pred, ols_test_pred, ridge_test_pred))))

# Compare historical evaluation errors
test_results <- data.frame(
  Model = c("Mean baseline", "OLS", "Ridge"),
  RMSE = c(
    rmse(y_test, mean_test_pred),
    rmse(y_test, ols_test_pred),
    rmse(y_test, ridge_test_pred)
  ),
  MAE = c(
    mae(y_test, mean_test_pred),
    mae(y_test, ols_test_pred),
    mae(y_test, ridge_test_pred)
  )
)

table(qatar_test$Year)
table(qatar_test$Compound)
test_results


# Compare the two methods' errors on each evaluation lap
mean_errors <- y_test - mean_test_pred
ridge_errors <- y_test - ridge_test_pred

absolute_gain <- abs(mean_errors) - abs(ridge_errors)
squared_gain <- mean_errors^2 - ridge_errors^2

# Define a reusable figure for the report
plot_loss_comparison <- function() {
  old_par <- par(no.readonly = TRUE)
  on.exit(par(old_par))

  par(mfrow = c(2, 1), mar = c(4, 4, 2, 1))

  plot(
    qatar_test$LapNumber, absolute_gain,
    pch = 19,
    col = qatar_colors[qatar_test$Compound],
    xlab = "Race lap number",
    ylab = "Mean - ridge (seconds)",
    main = "Absolute-error difference"
  )
  abline(h = 0, lty = 2)

  legend(
    "bottomright",
    legend = names(qatar_colors),
    col = qatar_colors,
    pch = 19,
    bty = "n",
    cex = 0.8
  )

  plot(
    qatar_test$LapNumber, squared_gain,
    pch = 19,
    col = qatar_colors[qatar_test$Compound],
    xlab = "Race lap number",
    ylab = "Mean - ridge (seconds squared)",
    main = "Squared-error difference"
  )
  abline(h = 0, lty = 2)
}

plot_loss_comparison()


# Decompose the standardized training matrix
svd_train <- svd(Z_train)

# Calculate the fraction retained in each SVD direction
shrinkage <- svd_train$d^2 /
  (svd_train$d^2 + n_train * lambda_best)

svd_summary <- data.frame(
  Direction = seq_along(shrinkage),
  Singular_value = svd_train$d,
  Fraction_retained = shrinkage
)

svd_summary

# Define the mathematical explanation figure
plot_svd_shrinkage <- function() {
  positions <- barplot(
    shrinkage,
    names.arg = paste("Direction", seq_along(shrinkage)),
    ylim = c(0, 1),
    col = "steelblue",
    xlab = "Singular-vector direction",
    ylab = "Fraction of OLS component retained",
    main = "How ridge shrinks the SVD directions"
  )
  
  abline(h = 1, lty = 2, col = "gray50")
  text(positions, shrinkage, round(shrinkage, 3), pos = 3)
}

plot_svd_shrinkage()

# Export the results generated above
source(file.path("support", "export_results.R"))
if (!interactive()) grDevices::dev.off()
