const FRED_SERIES = [
    :sp500 => "SP500",
    :vix => "VIXCLS",
    :usd => "DTWEXBGS",
    :btc => "CBBTCUSD",
    :real10y => "DFII10",
]

const FRED_CSV_URL = "https://fred.stlouisfed.org/graph/fredgraph.csv?id="

"""Download one FRED series and normalize it to `date` plus a named value column."""
function fetch_fred_series(name::Symbol, series_id::AbstractString)
    path = tempname() * ".csv"
    try
        Downloads.download(FRED_CSV_URL * series_id, path)
        raw = CSV.read(path, DataFrame; missingstring=[".", ""])
        ncol(raw) >= 2 || error("FRED returned an invalid table for $series_id")

        dates = Date.(string.(raw[!, 1]))
        values = map(raw[!, 2]) do value
            ismissing(value) ? missing : Float64(value)
        end

        result = DataFrame(date=dates)
        result[!, name] = values
        dropmissing!(result, name)
        sort!(result, :date)
        return result
    finally
        rm(path; force=true)
    end
end

function forward_fill!(frame::DataFrame)
    for column in Symbol.(names(frame, Not(:date)))
        previous = missing
        for row in axes(frame, 1)
            value = frame[row, column]
            if ismissing(value)
                frame[row, column] = previous
            else
                previous = value
            end
        end
    end
    return frame
end

"""
Build a Friday-close panel from FRED observations.

Missing market-holiday observations are forward-filled before Friday sampling. This
keeps all inputs on one weekly clock without fabricating intraweek returns.
"""
function fetch_market_panel(; start_date::Date=Date(2017, 1, 1))
    frames = [fetch_fred_series(name, id) for (name, id) in FRED_SERIES]
    panel = reduce((left, right) -> outerjoin(left, right; on=:date), frames)
    sort!(panel, :date)
    forward_fill!(panel)
    filter!(row -> row.date >= start_date && dayofweek(row.date) == Friday, panel)
    dropmissing!(panel)
    disallowmissing!(panel)
    return panel
end

function write_market_panel(path::AbstractString; start_date::Date=Date(2017, 1, 1))
    panel = fetch_market_panel(; start_date)
    mkpath(dirname(path))
    CSV.write(path, panel)
    return panel
end
