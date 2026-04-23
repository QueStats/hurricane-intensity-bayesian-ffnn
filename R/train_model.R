# train_model.R
# Train Bayesian FFNN models by lead time

load("processed_data.RData")
source("FFNN_HS.R")

pred1 <- rep(NA, length(Y))
pred2 <- rep(NA, length(Y))
sigw  <- matrix(0, nleads, ncol(X))

for (t in 1:nleads) {
  cat("Fitting lead time:", lead_times[t], "hours\n")
  
  tr <- train & lead_time == lead_times[t]
  te <- test  & lead_time == lead_times[t]
  
  if (sum(tr) == 0 || sum(te) == 0) next
  
  fit1 <- FFNN(
    X  = Xs[tr, ],
    Y  = Y[tr],
    Xp = Xs[te, ],
    M  = 10
  )
  
  pred1[te] <- fit1$pred_mn
  sigw[t, ] <- colMeans(fit1$sigw)[-1]
  
  fit2 <- FFNN(
    X  = Xs[tr, ],
    Y  = Y[tr],
    Xp = Xs[te, ],
    M  = 20
  )
  
  pred2[te] <- fit2$pred_mn
}

save(
  pred1, pred2, sigw,
  file = "model_outputs.RData"
)

cat("Saved: model_outputs.RData\n")