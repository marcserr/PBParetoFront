# PBParetoFront

This Julia project is used to calculate the Pareto front of an MSPB problem in the format outputted by project [PBtoJulia](https://github.com/marcserr/PBtoJulia.git).

## Project files

This project contains:

- The "PB_analyser.jl" file: A Julia file that reads a file with participatory budgeting data, computes the Pareto Front, and stores this data in a new file.
- The "data" directory contains the input PB data, these files can be generated with project [PBtoJulia](https://github.com/marcserr/PBtoJulia.git). Apart from basic PB information, each data file contains the pre-computed and normalised utilities (citizen satisfaction, government alignment, and non-participant alignment) for each PB project.
- The "results" directory contains the output produced when running PB_analyser.jl for each dataset in the data directory.

## Dependencies

To run the code you need Julia and the following packages:
- JuMP
- HiGHS
- MultiObjectiveAlgorithms

The code has been successfully executed on MacOS 26.1 with Julia 1.12.1, JuMP 1.29.3, HiGHS 1.20.1, and MultiObjectiveAlgorithms 1.7.0

## Installation instructions

1. Clone this repository in a directory of your choice
2. Install the Julia programming language for your operating system following the instructions at https://julialang.org/downloads/platform/
3. Run Julia
4. From Julia, install the JUMP package by typing the following commands:
>import Pkg 
> 
>Pkg.add("HiGHS")
5. From Julia, install the HiGHS package by typing the following commands:

>import Pkg 
> 
>Pkg.add("HiGHS")

5. From Julia, install the MultiObjectiveAlgorithms package by typing the following commands:

> import Pkg
> 
> Pkg.add("MultiObjectiveAlgorithms")

## How to run the code

First, make sure that you can run Julia in your computer. If so, open a terminal window in the directory of the project.

From there, simply run julia as follows:

> yourpath> julia PB_analyser.jl dataset_name

where dataset_name must be one of the following ones:

Barcelona
Warszawa23
Warszawa24

If everything goes well, PB_analyser.jl will create a log file in the results directory containing:
- the points in the Pareto Front
- the proposals that are part of each solution in the Pareto front

For example, the results file for the Warszawa23 dataset will be a file called PB_Warszawa23.txt within the results directory.