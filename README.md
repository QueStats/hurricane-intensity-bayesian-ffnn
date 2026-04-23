# Bayesian Feed-Forward Neural Network for Hurricane Intensity Prediction

## Overview

This project implements a machine learning approach using a Bayesian feed-forward neural network (FFNN) to predict hurricane intensity (VMAX). Models are trained on 2014–2016 data and evaluated on out-of-sample forecasts from 2017. Performance is compared against National Hurricane Center (NHC) and HWRF forecasts.

The workflow is fully reproducible, from data loading through model training, evaluation, and visualization.

---

## Objective

Evaluate whether a Bayesian neural network improves hurricane intensity forecasts relative to operational baselines and analyze how predictor importance changes across forecast lead times.

---

## Data

The dataset is stored in:

`data/hurricane_intensity_ml_dataset.csv`

Key variables:

* **Response**

  * `VMAX` — maximum sustained wind speed (knots)

* **Predictors**

  * Environmental variables (e.g., SST)
  * Forecast inputs (e.g., HWRF)
  * Storm characteristics (e.g., initial intensity)

* **Other**

  * `lead_time` — forecast horizon (hours)
  * `StormID`, `Date`, `basin`

Preprocessing (see `R/preprocess_data.R`):

* Removed missing observations
* Standardized predictors
* Train/test split:

  * Train: 2014–2016
  * Test: 2017

---

## Methods

### Model

A Bayesian feed-forward neural network (single hidden layer) is implemented in:

`FFNN_HS.R`

Inference uses:

* Gibbs sampling (intercept, coefficients, variances)
* Hamiltonian Monte Carlo (network weights)

Models are trained separately for each lead time.

---

### Model Configurations

Implemented in `R/train_model.R`:

* FFNN (10 hidden units)
* FFNN (20 hidden units)

---

### Evaluation

Performed in `R/evaluate_models.R` using:

* Mean Absolute Error (MAE)
* Benchmarks:

  * NHC
  * HWRF

---

### Variable Importance

Computed from posterior weight magnitudes and visualized across lead times.

---

## Results

### Forecast Accuracy

![MAE by Lead Time](results/mae_by_lead_time.png)

* Forecast error increases with lead time
* FFNN models are competitive with NHC and HWRF
* Model size (10 vs 20 neurons) affects generalization

---

### Variable Importance

![Variable Importance by Lead Time](results/variable_importance_by_lead_time.png)

Key predictors:

* HWRF forecast input
* Sea surface temperature (SST)
* Initial storm intensity (VMAX at time 0)

---

## Repository Structure

```
hurricane-intensity-bayesian-ffnn/
├── README.md
├── FFNN_HS.R
├── data/
│   └── hurricane_intensity_ml_dataset.csv
├── R/
│   ├── load_data.R
│   ├── preprocess_data.R
│   ├── train_model.R
│   ├── evaluate_models.R
│   ├── plot_results.R
│   └── run_all.R
├── results/
│   ├── mae_by_lead_time.png
│   ├── variable_importance_by_lead_time.png
│   └── mae_summary.csv
```

---

## How to Run

From the project root:

```r
source("R/run_all.R")
```