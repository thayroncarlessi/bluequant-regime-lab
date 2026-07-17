const REGIME_LABELS = [:risk_on, :defensive]

"""
Classify each week using only information available at that date.

Risk-on requires positive trailing S&P 500 momentum and a VIX level no higher
than its trailing median. The warm-up window is returned as `missing`.
"""
function observable_regimes(
    sp500::AbstractVector{<:Real},
    vix::AbstractVector{<:Real};
    lookback::Int=13,
)
    length(sp500) == length(vix) || throw(DimensionMismatch("series must have equal length"))
    lookback >= 4 || throw(ArgumentError("lookback must be at least four weeks"))
    length(sp500) > lookback || throw(ArgumentError("not enough observations for lookback"))

    states = Vector{Union{Missing,Symbol}}(missing, length(sp500))
    for index in (lookback + 1):length(sp500)
        momentum = log(Float64(sp500[index]) / Float64(sp500[index - lookback]))
        vix_reference = median(Float64.(vix[(index - lookback + 1):index]))
        states[index] = momentum > 0 && vix[index] <= vix_reference ? :risk_on : :defensive
    end
    return states
end

function transition_matrix(states::AbstractVector)
    counts = zeros(Int, 2, 2)
    index = Dict(label => position for (position, label) in enumerate(REGIME_LABELS))

    for position in 1:(length(states) - 1)
        current, following = states[position], states[position + 1]
        if !ismissing(current) && !ismissing(following)
            counts[index[current], index[following]] += 1
        end
    end

    probabilities = zeros(Float64, 2, 2)
    for row in axes(counts, 1)
        total = sum(counts[row, :])
        total > 0 && (probabilities[row, :] .= counts[row, :] ./ total)
    end

    return (labels=copy(REGIME_LABELS), counts=counts, probabilities=probabilities)
end

"""Expanding-window one-step regime validation with a persistence benchmark."""
function walk_forward_validation(states::AbstractVector; minimum_train::Int=52)
    minimum_train >= 10 || throw(ArgumentError("minimum_train must be at least ten"))
    label_index = Dict(label => position for (position, label) in enumerate(REGIME_LABELS))
    model_hits = 0
    persistence_hits = 0
    observations = 0

    for endpoint in minimum_train:(length(states) - 1)
        current, actual = states[endpoint], states[endpoint + 1]
        (ismissing(current) || ismissing(actual)) && continue

        model = transition_matrix(states[1:endpoint])
        row = model.probabilities[label_index[current], :]
        prediction = sum(row) > 0 ? model.labels[argmax(row)] : current

        model_hits += prediction == actual
        persistence_hits += current == actual
        observations += 1
    end

    observations > 0 || throw(ArgumentError("no valid walk-forward observations"))
    return (
        observations=observations,
        hit_rate=model_hits / observations,
        persistence_hit_rate=persistence_hits / observations,
    )
end
