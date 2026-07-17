using BlueQuantRegimeLab
using CSV
using DataFrames
using Dates
using Test

@testset "Risk metrics" begin
    prices = [100.0, 105.0, 103.0, 110.0, 90.0, 99.0]
    returns = log_returns(prices)

    @test length(returns) == 5
    @test maximum_drawdown(prices) ≈ (90.0 / 110.0 - 1)
    @test annualized_volatility(returns) > 0
    @test historical_var(returns) > 0
    @test expected_shortfall(returns) >= historical_var(returns)
    @test abs(fractional_kelly(returns)) <= 0.25
    @test_throws ArgumentError log_returns([100.0, 0.0])
end

@testset "Markov transitions" begin
    states = Union{Missing,Symbol}[
        missing,
        :risk_on,
        :risk_on,
        :defensive,
        :defensive,
        :risk_on,
    ]
    model = transition_matrix(states)

    @test model.counts == [1 1; 1 1]
    @test model.probabilities == [0.5 0.5; 0.5 0.5]
end

@testset "Real frozen market panel" begin
    path = joinpath(@__DIR__, "..", "data", "market_weekly.csv")
    @test isfile(path)
    panel = CSV.read(path, DataFrame)
    analysis = analyze_panel(panel)

    @test size(panel, 1) > 300
    @test issorted(panel.date)
    @test all(Dates.value.(diff(panel.date)) .>= 6)
    @test size(analysis.correlation) == (5, 5)
    @test all(isfinite, analysis.correlation)
    @test analysis.walk_forward.observations > 200
    @test 0 <= analysis.walk_forward.hit_rate <= 1
    @test all(abs.(analysis.metrics.quarter_kelly) .<= 0.25)
end
