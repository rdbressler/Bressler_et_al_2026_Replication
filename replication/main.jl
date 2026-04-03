using MimiGIVE, Mimi, DataFrames, CSVFiles, Query, Statistics, Printf, Random

include("../src/main_model.jl")
include("../src/mcs.jl")
include("../src/scc.jl")
include("../replication/price_level_inflator.jl")


# ===== SETUP ============
output_dir = joinpath(@__DIR__, "output")
mkpath(output_dir)

seed = 24523438
num_trials = if length(ARGS) == 0
    10_000
elseif length(ARGS) == 1
    parse_result = tryparse(Int, ARGS[1])
    if parse_result === nothing
        error("The command line argument must be an integer representing the number of trials.")
    else
        parse_result
    end
else
    error("Only one command line argument is accepted.")
end


# ===== DISCOUNT RATE SETUP ============
discount_rates = [
    # Unweighted rates
    (label="unweighted_eta_1.4_rho_.2",  prtp=0.0019745879362491614, eta=1.4),           #rate1  Main
    (label="unweighted_eta_1.4_rho_.1",  prtp=0.001,                 eta=1.4),           #rate2  Secondary
    (label="unweighted_eta_1.4_rho_0",   prtp=0.0,                   eta=1.4),           #rate3  Implied A4
    (label="unweighted_eta_1.24_rho_.2", prtp=0.0019745879362491614, eta=1.244458999),   #rate4  EPA SC-GHG
    (label="unweighted_eta_1_rho_1",     prtp=0.01,                  eta=1.0),           #rate5  Germany
    (label="unweighted_eta_1_rho_.2",    prtp=0.0019745879362491614, eta=1.0),           #rate10 Figure 4
    (label="unweighted_eta_1.25_rho_.2", prtp=0.0019745879362491614, eta=1.25),          #rate11 Figure 4
    (label="unweighted_eta_1.75_rho_.2", prtp=0.0019745879362491614, eta=1.75),          #rate12 Figure 4
    (label="unweighted_eta_2_rho_.2",    prtp=0.0019745879362491614, eta=2.0),           #rate13 Figure 4
    # Equity-weighted (globe)
    (label="weighted_globe_eta_1.4_rho_.1",  prtp=0.001,                 eta=1.4,         ew=:gdp, ew_norm_region="globe"), #rate6  Secondary
    (label="weighted_globe_eta_1.4_rho_0",   prtp=0.0,                   eta=1.4,         ew=:gdp, ew_norm_region="globe"), #rate7  Implied A4
    (label="weighted_globe_eta_1.24_rho_.2", prtp=0.0019745879362491614, eta=1.244458999, ew=:gdp, ew_norm_region="globe"), #rate8  EPA SC-GHG
    (label="weighted_globe_eta_1_rho_1",     prtp=0.01,                  eta=1.0,         ew=:gdp, ew_norm_region="globe"), #rate9  Germany
    (label="weighted_globe_eta_1_rho_.2",    prtp=0.0019745879362491614, eta=1.0,         ew=:gdp, ew_norm_region="globe"), #rate14 Figure 4
    (label="weighted_globe_eta_1.25_rho_.2", prtp=0.0019745879362491614, eta=1.25,        ew=:gdp, ew_norm_region="globe"), #rate15 Figure 4
    (label="weighted_globe_eta_1.4_rho_.2",  prtp=0.0019745879362491614, eta=1.4,         ew=:gdp, ew_norm_region="globe"), #rate16 Figure 4/Main
    (label="weighted_globe_eta_1.75_rho_.2", prtp=0.0019745879362491614, eta=1.75,        ew=:gdp, ew_norm_region="globe"), #rate17 Figure 4
    (label="weighted_globe_eta_2_rho_.2",    prtp=0.0019745879362491614, eta=2.0,         ew=:gdp, ew_norm_region="globe"), #rate18 Figure 4
    # Equity-weighted (country-specific)
    (label="weighted_USA_eta_1.4_rho_.2", prtp=0.0019745879362491614, eta=1.4, ew=:gdp, ew_norm_region="USA"), #rate19 Table 1
    (label="weighted_CHN_eta_1.4_rho_.2", prtp=0.0019745879362491614, eta=1.4, ew=:gdp, ew_norm_region="CHN"), #rate20 Table 1
    (label="weighted_IND_eta_1.4_rho_.2", prtp=0.0019745879362491614, eta=1.4, ew=:gdp, ew_norm_region="IND"), #rate21 Table 1
    (label="weighted_COD_eta_1.4_rho_.2", prtp=0.0019745879362491614, eta=1.4, ew=:gdp, ew_norm_region="COD"), #rate22 Table 1
]

# ===== COMPUTE SCC ============
m = get_modified_model(income_heat_vulnerability_reduction=true)
#update_param!(m, :DamageAggregator, :include_slr, false) # for speed remove slr calculations, note do not do this for finals runs
println("Model Compiled")

Random.seed!(seed)

#Compute SCC
results = compute_scc(m;
    year=2025,
    last_year=2300,
    discount_rates=discount_rates,
    n=num_trials,
    output_dir=output_dir,
    compute_sectoral_values=true
)

#Save SCCs
df_final = DataFrame(scc=Float64[], sector=Symbol[], dr=String[])
for (k, v) in results[:scc]
    df = DataFrame(scc=v.sccs .* pricelevel_2005_to_2020)
    df[!, :sector] .= k.sector
    df[!, :dr] .= k.dr_label
    append!(df_final, df)
end
df_final |> save(joinpath(output_dir, "scc_all_dr.csv"))



