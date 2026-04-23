# run_all.R
# Run the full hurricane intensity forecasting pipeline

source("01_load_data.R")
source("02_preprocess_data.R")
source("03_train_ffnn_by_lead_time.R")
source("04_evaluate_models.R")
source("05_plot_results.R")

cat("Pipeline complete.\n")
