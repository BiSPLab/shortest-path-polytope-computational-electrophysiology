# Shortes Path Problems in Computational Cardio-Electrophysiology - Graph-Based Simulation of Electrophysiological Activation

This project models electrophysiological activation spread on weighted graphs.
A two-dimensional grid is interpreted as a cardiac tissue model; local fibre
directions, anisotropic conduction velocities, scar regions and
slow-conduction zones determine the edge weights. The resulting model is used
to study graph-based shortest-path algorithms and linear programmes for
shortest paths and activation maps.

## Execution

The scripts are designed for MATLAB and should be started from the project
root directory.

1. `main_generate_graph.m`
   Creates the graph model, saves `cardiac_graph_model.mat` and exports a
   visualisation of the weighted graph.

2. `main_run_graph_algorithms.m`
   Loads the saved model, computes Dijkstra activation times and determines an
   A* path between source and target nodes.

3. `main_run_lp_solver.m`
   Solves the shortest-path problem as primal and dual linear programmes,
   compares the objective values and visualises paths, potentials and tight
   dual edges.

## Requirements

- MATLAB with `graph`/`digraph`
- Optimization Toolbox for `linprog`
- Write access in the project folder for generated `.mat` and `.pdf` files

## Project Structure

.
|-- main_generate_graph.m              # Model construction and initial visualisation
|-- main_run_graph_algorithms.m        # Dijkstra and A* experiments
|-- main_run_lp_solver.m               # Primal and dual LP experiments
|-- cardiac_graph_model.mat            # Saved graph model
|-- graph_generation/                  # Grid, fibres and edge weights
|-- graph_algorithms/                  # Dijkstra, A* and path reconstruction
|-- graph_visualization/               # Plot and PDF export functions
|-- lp_models/                         # LP construction and solver functions
```

## Data Model

`main_generate_graph.m` saves a structure named `model` in
`cardiac_graph_model.mat`. The most important fields are:

- `model.P`: node coordinates as an `N x 2` matrix
- `model.edges`: edge list of the graph edges used
- `model.weights`: conduction time per edge
- `model.fiber`: local fibre direction per node
- `model.params`: parameters for grid, fibres and pathological regions
- `model.G`: MATLAB `graph` or `digraph` with weighted edges

## Notes

Several visualisation functions export to fixed default file names such as
`weightedGraph.pdf` or `activationMap.pdf`. These files may be overwritten
when the scripts are run repeatedly.
