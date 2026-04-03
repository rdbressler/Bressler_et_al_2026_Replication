# Replication Code for Bressler et al. 2026

# Preparing the software environment

You need to install [Julia](https://julialang.org/) to run this model. We tested this code on Julia version 1.10.11. Figures and related analysis were produced in R version 4.5.3. 

Make sure to install Julia and R in such a way that the Julia and R binaries are on the `PATH`.

All shell commands in the rest of this README must be started from the root folder of this replication archive.

Run the following command from a shell to make sure you have Julia 1.10.11 installed:

```shell
juliaup add 1.10.11
```

Run the following command from a shell to install all required Julia packages for the replication code:

```shell
julia +1.10.11 --project=. -e "using Pkg; Pkg.instantiate()"
```

To ensure that you have the correct version of R on your `PATH`, you can run the following command from a shell:

```shell
$env:Path = "C:\Program Files\R\R-4.5.3\bin\x64;" + $env:Path
```
Run the following command from a shell to install all required R packages for the replication code:

```shell
Rscript -e "install.packages(c('dplyr','readr','Hmisc','ggplot2','data.table','dtplyr','lubridate','binsreg','tidyquant','readxl','stargazer','RColorBrewer','reshape2','xtable','countrycode','viridis','colorspace','scales','here','ragg','maps'), repos='https://cloud.r-project.org')"
```

# Running the model and replication scripts

To run the model to produce the data for the study, run the following commands:

```shell
julia +1.10.11 --project=. replication/main.jl
julia +1.10.11 --project=. replication/main_income_true.jl
julia +1.10.11 --project=. replication/main_income_false.jl
```

You can run these three commands at the same time to speed computations up.

You can also pass an optional parameter to all three scripts that controls how many Monte Carlo simulations you want to run.
The default is 10,000. The commands to run everything with a 1,000 Monte Carlo simulations would be:

```shell
julia +1.10.11 --project=. replication/main.jl 1000
julia +1.10.11 --project=. replication/main_income_true.jl 1000
julia +1.10.11 --project=. replication/main_income_false.jl 1000
```

This will produce the output data required to make the figures and tables in the paper.

To produce the figures and tables for this paper, run the following command in a shell:

```shell
Rscript replication/create_figures_tables.R
```
