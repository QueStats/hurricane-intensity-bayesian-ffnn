# run_all.R
# Run the full hurricane intensity forecasting pipeline

source("R/load_data.R")
source("R/preprocess_data.R")
source("R/train_model.R")
source("R/evaluate_models.R")
source("R/plot_results.R")

cat("Pipeline complete.\n")
