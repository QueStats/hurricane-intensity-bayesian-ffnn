# evaluate_models.R
# Evaluate model performance by lead time

load("processed_data.RData")
load("model_outputs.RData")

mae <- function(x) {
  mean(abs(x), na.rm = TRUE)
}

MAE_NHC <- aggregate(Y[test] - NHC[test],   list(lead_time[test]), mae)
MAE_HWRF <- aggregate(Y[test] - HWRF[test], list(lead_time[test]), mae)
FFNN10 <- aggregate(Y[test] - pred1[test],  list(lead_time[test]), mae)
FFNN20 <- aggregate(Y[test] - pred2[test],  list(lead_time[test]), mae)

colnames(MAE_NHC)  <- c("lead_time", "mae_nhc")
colnames(MAE_HWRF) <- c("lead_time", "mae_hwrf")
colnames(FFNN10)   <- c("lead_time", "mae_ffnn10")
colnames(FFNN20)   <- c("lead_time", "mae_ffnn20")

mae_summary <- Reduce(
  function(x, y) merge(x, y, by = "lead_time", all = TRUE),
  list(MAE_NHC, MAE_HWRF, FFNN10, FFNN20)
)

print(mae_summary)

write.csv(mae_summary, "results/mae_summary.csv", row.names = FALSE)
cat("Saved: results/mae_summary.csv\n")