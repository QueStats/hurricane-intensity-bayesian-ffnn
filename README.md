# Bayesian Feed-Forward Neural Network for Hurricane Intensity Prediction

## Overview
This project develops a Bayesian feed-forward neural network (FFNN) to predict hurricane intensity using historical storm and environmental data. Models are trained on data from 2014–2016 and evaluated on out-of-sample forecasts from 2017. Performance is compared against established operational forecasts from the National Hurricane Center (NHC) and the Hurricane Weather Research and Forecasting model (HWRF).

The project focuses on both predictive accuracy and interpretability, examining how forecast performance changes across lead times and identifying the most influential covariates.

---

## Objective
The goal is to evaluate whether a neural network model can improve hurricane intensity forecasts relative to standard forecasting systems, and to understand which predictors drive model performance at different forecast horizons.

---

## Data
The dataset contains historical hurricane observations and forecast variables, including:

- **Response variable**:  
  - `VMAX` (maximum sustained wind speed, knots)

- **Predictors**:  
  - Environmental variables (e.g., sea surface temperature)  
  - Operational forecast inputs (e.g., HWRF predictions)  
  - Storm characteristics (e.g., initial intensity)

- **Other variables**:  
  - `lead_time` (forecast horizon in hours)  
  - `basin` (Atlantic indicator)  
  - `StormID`, `Date`

Preprocessing steps:
- Removed incomplete observations
- Standardized predictor matrix
- Split data by year:
  - Training: 2014–2016  
  - Testing: 2017

---

## Methods

### Model
A Bayesian feed-forward neural network was implemented using a single hidden layer. The model estimates posterior distributions of parameters using a combination of:

- Gibbs sampling (for regression coefficients and variance terms)
- Hamiltonian Monte Carlo (for network weights)

Separate models are trained for each forecast lead time.

### Model Configurations
Two architectures were evaluated:
- FFNN with 10 hidden neurons
- FFNN with 20 hidden neurons

### Evaluation
Model performance was assessed using:

- **Mean Absolute Error (MAE)** on test data (2017)
- Comparison against:
  - NHC forecasts
  - HWRF forecasts

### Variable Importance
Variable importance was summarized using posterior weight magnitudes across lead times to assess how predictor influence changes over forecast horizons.

---

## Results

### Forecast Accuracy
Model performance was evaluated across lead times and compared to NHC and HWRF benchmarks.

Key observations:
- Forecast error generally increases with lead time
- Neural network models are competitive with operational forecasts
- Differences between 10- and 20-neuron models highlight tradeoffs between model complexity and generalization

(See `figures/mae_by_lead_time.png`)

### Variable Importance
The importance of predictors varies across lead times. Key drivers include:

- HWRF forecast input
- Sea surface temperature (SST)
- Initial storm intensity (VMAX at time 0)

(See `figures/variable_importance_by_lead_time.png`)

---

## Repository Structure
