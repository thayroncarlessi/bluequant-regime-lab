### A Pluto.jl notebook ###
# v0.20.17

using Markdown
using InteractiveUtils

# ╔═╡ 0dcf9a72-c14a-4a54-9254-65f4ecf97440
begin
    import Pkg
    Pkg.activate(joinpath(@__DIR__, ".."))
    using BlueQuantRegimeLab
    using CSV
    using DataFrames
end

# ╔═╡ 3d65483a-ce88-4084-a653-d58afd110581
md"""
# BlueQuant Regime Explorer

A reproducible weekly regime study built from public FRED observations.
"""

# ╔═╡ 553fa932-1789-4fe6-a0f3-12648795587d
panel = CSV.read(joinpath(@__DIR__, "..", "data", "market_weekly.csv"), DataFrame)

# ╔═╡ 31be51b8-226d-4cd4-8bc7-fbca5866486e
analysis = analyze_panel(panel)

# ╔═╡ 207e410d-bae3-467f-a355-17c399c2991b
analysis.metrics

# ╔═╡ 20db8723-3947-4dfc-b981-bcb0b5742f7e
analysis.transition.probabilities

# ╔═╡ 4d70210f-c70c-43f5-a7cf-d88f02e20902
analysis.walk_forward

# ╔═╡ Cell order:
# ╠═0dcf9a72-c14a-4a54-9254-65f4ecf97440
# ╟─3d65483a-ce88-4084-a653-d58afd110581
# ╠═553fa932-1789-4fe6-a0f3-12648795587d
# ╠═31be51b8-226d-4cd4-8bc7-fbca5866486e
# ╠═207e410d-bae3-467f-a355-17c399c2991b
# ╠═20db8723-3947-4dfc-b981-bcb0b5742f7e
# ╠═4d70210f-c70c-43f5-a7cf-d88f02e20902
