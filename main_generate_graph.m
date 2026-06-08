%% main_generate_graph
% Create the graph model for simulating electrophysiological activation
% spread on an anisotropically weighted two-dimensional grid graph.
%
% Purpose
%   Defines model parameters, creates nodes and edges, computes local fibre
%   directions and anisotropic edge conduction times, and optionally applies
%   scar and slow-conduction zones.
%
% Workflow
%   1. Prepare the workspace and add helper folders to the MATLAB path.
%   2. Set grid, conduction, fibre and pathology parameters.
%   3. Build the graph with edge weights and save it as a model structure.
%   4. Visualise the weighted graph.
%
% Requirements
%   graph_generation/ and graph_visualization/ must be present in the
%   project.
%
% Generated files
%   cardiac_graph_model.mat
%   weightedGraph.pdf

%% Prepare workspace
clear; clc; close all;

addpath("graph_generation");
addpath("graph_visualization");

%% Parameters
params.nx = 10;         % number of nodes in the x-direction
params.ny = 10;         % number of nodes in the y-direction
params.dx = 1.0;        % distance between grid points in the x-direction
params.dy = 1.0;        % distance between grid points in the y-direction

params.connectivity = 4;      % 4(van Neumann) or 8(Moore) neighbourhood
params.directed = false;      % undirected graph

% Conduction velocities
params.v_parallel = 0.6;        % longitudinal conduction velocity                          
params.anisotropyRatio = 3.0;   % anisotropy ratio
params.v_perp = params.v_parallel / params.anisotropyRatio; % transverse conduction velocity

% Fibre direction
params.fiberMode = "constant"; 
% Options: "constant", "rotating", "radial", "custom"

params.constantFiber = [0, 1];

% Pathological regions
params.useScar = false;
params.useSlow = true;

% Scar circle
params.scarCenter = [5, 5];
params.scarRadius = 3.0;

% Slow-conduction circle
params.slowCenter = [5, 5];
params.slowRadius = 3.0;
params.slowFactor = 0.7;

%% Generate graph
[P, edges] = generateGridGraph2D(params);

fiber = getFiberDirection(P, params);

edgeInfo = computeEdgeWeights(P, edges, fiber, params);

edgeInfo = addScarAndSlowZones(P, edges, edgeInfo, params);

% Remove scar edges
keep = ~edgeInfo.isScar;

edges_kept = edges(keep,:);
weights_kept = edgeInfo.weight(keep);

N = size(P,1);

if params.directed
    G = digraph(edges_kept(:,1), edges_kept(:,2), weights_kept, N);
else
    G = graph(edges_kept(:,1), edges_kept(:,2), weights_kept, N);
end

% Save attributes
model.P = P;
model.edges = edges_kept;
model.weights = weights_kept;
model.fiber = fiber;
model.params = params;
model.G = G;

save("cardiac_graph_model.mat", "model");

%% Plot
plotWeightedGraph(model);
title("Cardiac graph with conduction-time edge weights");
