using JuMP
import HiGHS
import MultiObjectiveAlgorithms as MOA

"Build the Pareto Front of the MSPB problem of name PBname"
function ParetoFront(PBname, time_limit)

    # Initialise the path of the input file and the file where we will save the results
    input_file = string("data/",PBname,".txt")
    results_file = string("results/PB_",PBname,".txt")

    # Open the input file and read it
    open(input_file) do f

        # Line number
        line = 0

            # Read until end of file
            while ! eof(f)

                # Read the next line and save the data in the appropriate variable
                s = readline(f)
                line += 1
                token = split(s)[3]
                if line == 1
                    global citsat = parse.(Float64, split(chop(token; head=1, tail=1), ','))
                elseif line == 2
                    global govalignment = parse.(Float64, split(chop(token; head=1, tail=1), ','))
                elseif line == 3
                    global nparalignment = parse.(Float64, split(chop(token; head=1, tail=1), ','))
                elseif line == 4
                    global cost = parse.(Float64, split(chop(token; head=1, tail=1), ','))
                elseif line == 5
                    global budget = parse(Float64,token)
                elseif line == 6
                    global citybudget = parse(Float64,token)
                elseif line == 7
                    global pop = parse(Float64, token)
                elseif line == 8
                    global numpar = parse(Float64, token)
                end

            end
    end

    # Get the number of proposals
    N = length(citsat)

    # Initialise the optimisation model
    model = Model()

    # Assign a binary variable to each PB proposal (depending on whether it is selected or not)
    @variable(model, x[1:N], Bin)

    # Constraint the selection of proposals to its cost not being larger than the budget
    @constraint(model, sum(cost[i] * x[i] for i in 1:N) <= budget)

    # We want to consider 3 utilities: citizen satisfaction, government alignment, and non-participant alignment
    @expression(model, citsat_expr, sum(citsat[i] * x[i] for i in 1:N))
    @expression(model, govalignment_expr, sum(govalignment[i] * x[i] for i in 1:N))
    @expression(model, nparalignment_expr, sum(nparalignment[i] * x[i] for i in 1:N))

    # The objective is to maximise these 3 utilities
    @objective(model, Max, [citsat_expr, govalignment_expr, nparalignment_expr])

    # We set the optimisation algorithm and other optimisation parameters
    set_optimizer(model, () -> MOA.Optimizer(HiGHS.Optimizer))
    set_silent(model)
    set_time_limit_sec(model, time_limit)
    set_attribute(model, MOA.Algorithm(), MOA.DominguezRios())

    # Find all Pareto optimal solutions
    optimize!(model)
    solution_summary(model)

    # This is the number of Pareto optimal solutions
    number_of_solutions = result_count(model)


    # Compute selected proposals per solution
    selected_proposals = Vector{Vector{Int}}(undef, number_of_solutions)
    for i in 1:number_of_solutions
        selected_proposals[i] = [j for j in 1:N if value(x[j]; result = i) > 0]
    end
    println(number_of_solutions)

    # Log results in the results file path
    open(results_file,"w") do io
         println(io,"# Pareto front points: solution index, citizen satisfaction, government alignment, non-participant alignment")
         for i in 1:number_of_solutions
             println(io, i,",", value(citsat_expr; result = i),",",value(govalignment_expr; result = i),",",value(nparalignment_expr; result = i))
         end
         println(io,"# solution index , list of selected proposals")
         for i in 1:number_of_solutions
             println(io, i,",",join(selected_proposals[i],","))
         end
    end
end

"Check the PB process name given through the call argument is valid and, if it is, run ParetoFront"
function main(name, time_limit = 3600.0)

    if name == "Barcelona" || name == "Warszawa23" || name == "Warszawa24"
        ParetoFront(name, time_limit)
    else
        println("Invalid PB process name, valid names are: Barcelona, Warszawa23, Warszawa24")
    end
end

if length(ARGS) > 1
    main(ARGS[1], parse(Float64, ARGS[2]))
else
    main(ARGS[1])
end
