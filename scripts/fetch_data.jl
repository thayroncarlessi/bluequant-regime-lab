using Pkg
Pkg.activate(joinpath(@__DIR__, ".."))

using BlueQuantRegimeLab
using Dates

destination = joinpath(@__DIR__, "..", "data", "market_weekly.csv")
panel = write_market_panel(destination; start_date=Date(2017, 1, 1))

println("Wrote $(size(panel, 1)) weekly observations to $destination")
println("Range: $(first(panel.date)) to $(last(panel.date))")
