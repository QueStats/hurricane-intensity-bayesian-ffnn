# load_data.R
# Load hurricane intensity dataset from local folder

data_path <- "data/hurricane_intensity_ml_dataset.csv"
dat_raw <- read.csv(data_path, stringsAsFactors = FALSE)

cat("Rows:", nrow(dat_raw), "\n")
cat("Columns:", ncol(dat_raw), "\n")
cat("Column names:\n")
print(names(dat_raw))