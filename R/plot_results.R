# plot_results.R
# Create project plots

load("processed_data.RData")
load("model_outputs.RData")

mae <- function(x) {
  mean(abs(x), na.rm = TRUE)
}

MAE_NHC <- aggregate(Y[test] - NHC[test],   list(lead_time[test]), mae)
MAE_HWRF <- aggregate(Y[test] - HWRF[test], list(lead_time[test]), mae)
FFNN10 <- aggregate(Y[test] - pred1[test],  list(lead_time[test]), mae)
FFNN20 <- aggregate(Y[test] - pred2[test],  list(lead_time[test]), mae)

png("results/mae_by_lead_time.png", width = 1000, height = 800)

plot(
  MAE_NHC, type = "b", ylim = c(2, 12),
  xlab = "Lead time (hr)",
  ylab = "Mean absolute error (kt)",
  cex.axis = 1.3, cex.lab = 1.3
)
lines(MAE_HWRF, lty = 2)
points(MAE_HWRF, pch = 2)
lines(FFNN10, lty = 3)
points(FFNN10, pch = 3)
lines(FFNN20, lty = 4)
points(FFNN20, pch = 4)

legend(
  "bottomright",
  c("NHC", "HWRF", "FFNN10", "FFNN20"),
  lty = 1:4, pch = 1:4,
  bty = "n", ncol = 2, cex = 1.2
)

dev.off()

png("results/variable_importance_by_lead_time.png", width = 1000, height = 800)

matplot(
  lead_times, sigw,
  type = "l", col = gray(0.5), lty = 1,
  xlab = "Lead time (hr)",
  ylab = "Variable importance"
)
lines(lead_times, sigw[, 18], lwd = 2, lty = 1)
lines(lead_times, sigw[, 6],  lwd = 2, lty = 2)
lines(lead_times, sigw[, 17], lwd = 2, lty = 3)
legend(
  "topright",
  c("HWRF", "SST", "VMAX_T0"),
  lwd = 2, lty = 1:3, bty = "n", cex = 1.2
)

dev.off()

cat("Saved plots to results/\n")