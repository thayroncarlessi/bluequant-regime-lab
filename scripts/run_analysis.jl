using Pkg
Pkg.activate(joinpath(@__DIR__, ".."))

using BlueQuantRegimeLab
using CSV
using DataFrames

panel = CSV.read(joinpath(@__DIR__, "..", "data", "market_weekly.csv"), DataFrame)
analysis = analyze_panel(panel)

println("BLUEQUANT REGIME LAB")
println("====================")
show(analysis.metrics; allrows=true, allcols=true)
println("\n\nTransition probabilities [risk_on, defensive]:")
display(analysis.transition.probabilities)
println("\nWalk-forward: $(analysis.walk_forward)")
