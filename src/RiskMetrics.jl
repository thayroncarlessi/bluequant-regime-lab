function require_observations(values, minimum::Int=2)
    length(values) >= minimum || throw(ArgumentError("at least $minimum observations are required"))
    all(isfinite, values) || throw(ArgumentError("observations must be finite"))
    return Float64.(values)
end

function log_returns(prices::AbstractVector{<:Real})
    clean = require_observations(prices)
    all(>(0), clean) || throw(ArgumentError("prices must be positive"))
    return diff(log.(clean))
end

function annualized_return(returns::AbstractVector{<:Real}; periods::Int=52)
    clean = require_observations(returns, 1)
    return exp(mean(clean) * periods) - 1
end

function annualized_volatility(returns::AbstractVector{<:Real}; periods::Int=52)
    clean = require_observations(returns)
    return std(clean; corrected=true) * sqrt(periods)
end

function maximum_drawdown(prices::AbstractVector{<:Real})
    clean = require_observations(prices)
    all(>(0), clean) || throw(ArgumentError("prices must be positive"))
    peaks = accumulate(max, clean)
    return minimum(clean ./ peaks .- 1)
end

function historical_var(returns::AbstractVector{<:Real}; confidence::Float64=0.95)
    0 < confidence < 1 || throw(ArgumentError("confidence must be between zero and one"))
    clean = require_observations(returns)
    return -quantile(clean, 1 - confidence)
end

function expected_shortfall(returns::AbstractVector{<:Real}; confidence::Float64=0.95)
    0 < confidence < 1 || throw(ArgumentError("confidence must be between zero and one"))
    clean = require_observations(returns)
    cutoff = quantile(clean, 1 - confidence)
    tail = clean[clean .<= cutoff]
    return -mean(tail)
end

function fractional_kelly(
    returns::AbstractVector{<:Real};
    fraction::Float64=0.25,
    cap::Float64=0.25,
)
    0 < fraction <= 1 || throw(ArgumentError("fraction must be in (0, 1]"))
    cap > 0 || throw(ArgumentError("cap must be positive"))
    clean = require_observations(returns)
    variance = var(clean; corrected=true)
    variance > eps(Float64) || return 0.0
    return clamp(fraction * mean(clean) / variance, -cap, cap)
end
