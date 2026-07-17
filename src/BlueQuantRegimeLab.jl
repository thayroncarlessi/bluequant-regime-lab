module BlueQuantRegimeLab

using CSV
using DataFrames
using Dates
using Downloads
using LinearAlgebra
using Statistics

include("DataPipeline.jl")
include("RiskMetrics.jl")
include("RegimeModel.jl")
include("Analysis.jl")

export FRED_SERIES,
       fetch_fred_series,
       fetch_market_panel,
       write_market_panel,
       log_returns,
       annualized_return,
       annualized_volatility,
       maximum_drawdown,
       historical_var,
       expected_shortfall,
       fractional_kelly,
       observable_regimes,
       transition_matrix,
       walk_forward_validation,
       analyze_panel

end
