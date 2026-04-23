# preprocess_data.R
# Clean and prepare data for modeling

library(lubridate)

data_path <- "data/hurricane_intensity_ml_dataset.csv"
dat <- read.csv(data_path, stringsAsFactors = FALSE)

complete <- rowSums(is.na(dat)) == 0
dat <- dat[complete, ]

ID        <- dat$StormID
lead_time <- dat$lead_time
basin     <- ifelse(dat$basin == "atlantic", 1, 0)
Y         <- dat$VMAX

X  <- as.matrix(dat[, 5:22])
Xs <- scale(X)

HWRF <- dat$HWRF
NHC  <- dat$NHC
year <- year(as.Date(dat$Date))

lead_times <- sort(unique(lead_time))
nleads     <- length(lead_times)

test  <- year == 2017
train <- !test

cat("After removing NA rows:", nrow(dat), "\n")
cat("Train size:", sum(train), "\n")
cat("Test size:", sum(test), "\n")

save(
  dat, ID, lead_time, basin, Y,
  X, Xs, HWRF, NHC, year,
  lead_times, nleads, train, test,
  file = "processed_data.RData"
)

cat("Saved: processed_data.RData\n")