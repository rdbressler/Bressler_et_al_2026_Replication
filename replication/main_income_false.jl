include("../src/main_model.jl")
include("../src/mcs.jl")
include("../src/scc.jl")
include("../replication/intermediate_data.jl")
include("../replication/price_level_inflator.jl")

output_dir = joinpath(@__DIR__, "output", "income_false")

our_seed = 24523438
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

compute_intermediate_data(num_trials=num_trials, seed=our_seed, output_dir=output_dir,
    income_heat_vulnerability_reduction=false)

save_intermediate_data(output_dir, false)



