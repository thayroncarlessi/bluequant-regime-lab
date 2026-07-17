const RETURN_COLUMNS = [:sp500, :vix, :usd, :btc]
const ALLOCATABLE_COLUMNS = [:sp500, :usd, :btc]

function return_frame(panel::DataFrame)
    frame = DataFrame(date=panel.date[2:end])
    for column in RETURN_COLUMNS
        frame[!, column] = log_returns(panel[!, column])
    end
    frame[!, :real10y] = diff(Float64.(panel.real10y))
    return frame
end

function metric_table(panel::DataFrame, returns::DataFrame)
    metrics = DataFrame(
        asset=String[],
        annual_return=Float64[],
        annual_volatility=Float64[],
        max_drawdown=Float64[],
        var_95=Float64[],
        expected_shortfall_95=Float64[],
        quarter_kelly=Float64[],
    )

    for column in ALLOCATABLE_COLUMNS
        asset_returns = returns[!, column]
        push!(metrics, (
            String(column),
            annualized_return(asset_returns),
            annualized_volatility(asset_returns),
            maximum_drawdown(panel[!, column]),
            historical_var(asset_returns),
            expected_shortfall(asset_returns),
            fractional_kelly(asset_returns),
        ))
    end
    return metrics
end

function analyze_panel(panel::DataFrame; lookback::Int=13, minimum_train::Int=52)
    required = [:date, :sp500, :vix, :usd, :btc, :real10y]
    all(column -> column in propertynames(panel), required) ||
        throw(ArgumentError("panel is missing one or more required columns"))
    nrow(panel) > minimum_train + lookback || throw(ArgumentError("panel is too short"))

    returns = return_frame(panel)
    states = observable_regimes(panel.sp500, panel.vix; lookback)
    transitions = transition_matrix(states)
    validation = walk_forward_validation(states; minimum_train)
    matrix = Matrix(select(returns, Not(:date)))

    return (
        metrics=metric_table(panel, returns),
        returns=returns,
        correlation=cor(matrix),
        correlation_labels=Symbol.(names(returns, Not(:date))),
        regimes=states,
        transition=transitions,
        walk_forward=validation,
    )
end
