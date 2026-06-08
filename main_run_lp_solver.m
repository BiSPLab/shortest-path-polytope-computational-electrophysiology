%% main_run_lp_solver
% Solve shortest-path problems on the cardiac graph model with primal and
% dual linear programmes.
%
% Purpose
%   Formulates the shortest s-t path as a flow LP, solves the corresponding
%   dual potential problem and compares both objective values.
%
% LP formulations
%   Primal:
%       min w' x
%       s.t. A x = b
%            x >= 0
%
%   Dual:
%       max pi_s - pi_t
%       s.t. pi_u - pi_v <= w_uv for all arcs (u,v)
%
% Workflow
%   1. Load cardiac_graph_model.mat and set source/target.
%   2. Solve the primal LP and plot the optimal path.
%   3. Optionally solve one LP per target node for an activation map.
%   4. Solve the dual LP, show potentials and check complementary slackness.
%
% Requirements
%   cardiac_graph_model.mat must exist. linprog requires the Optimization
%   Toolbox.
%
% Generated files
%   shortesPath.pdf
%   activationMap_repeatedLP.pdf
%   weightedGraph.pdf

clear; clc; close all;

addpath("graph_visualization");
addpath("lp_models");

load("cardiac_graph_model.mat", "model");

G = model.G;
P = model.P;

source = 1;
target = numnodes(G);
%target = 50;

fprintf("Source node: %d\n", source);
fprintf("Target node: %d\n\n", target);

%% ------------------------------------------------------------
% 1. Solve primal shortest-path LP
% ------------------------------------------------------------

primalRes = solveShortestPathLP(model, source, target);

fprintf("=== Primal LP ===\n");
fprintf("Exitflag: %d\n", primalRes.exitflag);
fprintf("Primal objective value: %.6f\n\n", primalRes.fval);

%% Plot primal shortest path


plotWeightedGraph(model);
hold on;

arcs = primalRes.chosenArcs;

for k = 1:size(arcs,1)
    u = arcs(k,1);
    v = arcs(k,2);

    plot(P([u v],1), P([u v],2), ...
        "k-", ...
        "LineWidth", 4);
end

scatter(P(source,1), P(source,2), 100, "filled");
scatter(P(target,1), P(target,2), 100, "filled");

title(sprintf("Primal LP shortest path, objective = %.4f", primalRes.fval));
% Optimise layout for export
set(gcf, "PaperPositionMode", "auto");

% Export as PDF
exportgraphics(gcf, "shortesPath.pdf", ...
    "ContentType", "vector", ...
    "Resolution", 300);
hold off;


%% ------------------------------------------------------------
% 2. Optional: primal activation map by repeated LP solves
% ------------------------------------------------------------
% This solves one LP per target node.
% It is useful for demonstration, but inefficient for large graphs.

maxNodesForRepeatedLP = 150;

if numnodes(G) <= maxNodesForRepeatedLP
    fprintf("Computing primal activation map by repeated LP solves...\n");

    T_primal_lp = solveActivationMapLP(model, source);

    
    plotActivationMap(model, T_primal_lp, "activationMap_repeatedLP.pdf");
    title("Primal LP activation map: one shortest-path LP per target");
else
    fprintf("Graph has %d nodes. Skipping repeated LP activation map.\n\n", numnodes(G));
end


%% ------------------------------------------------------------
% 3. Solve dual shortest-path LP
% ------------------------------------------------------------

dualRes = solveShortestPathDualLP(model, source, target);

fprintf("\n=== Dual LP ===\n");
fprintf("Exitflag: %d\n", dualRes.exitflag);
fprintf("Dual objective value: %.6f\n", dualRes.dualObjective);
fprintf("Potential difference pi_s - pi_t: %.6f\n\n", ...
    dualRes.shortestPathDistance);

fprintf("Primal-dual gap: %.6e\n\n", ...
    abs(primalRes.fval - dualRes.dualObjective));


%% ------------------------------------------------------------
% 4. Plot dual node potentials
% ------------------------------------------------------------
% These are potentials for the fixed pair (source,target).
% They are not necessarily the activation times to all nodes.

pi = dualRes.pi;


scatter(P(:,1), P(:,2), 45, pi, "filled");
axis equal;
grid on;
xlabel("x");
ylabel("y");
colormap turbo;
cb = colorbar;
cb.Label.String = "Dual potential \pi_v";
title("Dual potentials for fixed source-target pair");

hold on;
scatter(P(source,1), P(source,2), 100, "filled");
scatter(P(target,1), P(target,2), 100, "filled");
hold off;


%% ------------------------------------------------------------
% 5. Plot transformed dual potentials
% ------------------------------------------------------------
% d_potential(v) = pi_s - pi_v
%
% For v = target, this equals the shortest s-t distance.
% For other nodes, this should be interpreted only as a potential-derived
% quantity, not as a guaranteed activation time map.

d_potential = pi(source) - pi;


scatter(P(:,1), P(:,2), 45, d_potential, "filled");
axis equal;
grid on;
xlabel("x");
ylabel("y");
colormap turbo;
cb = colorbar;
cb.Label.String = "\pi_s - \pi_v";
title("Transformed dual potentials: not a full activation map");

hold on;
scatter(P(source,1), P(source,2), 100, "filled");
scatter(P(target,1), P(target,2), 100, "filled");
hold off;


%% ------------------------------------------------------------
% 6. Plot dual tight arcs
% ------------------------------------------------------------
% A dual constraint for arc (u,v) is tight if:
%
%   pi_u - pi_v = w_uv
%
% Tight arcs are candidates for shortest paths.
% All arcs used by the primal optimal path should be tight.

tol = 1e-7;

slack = dualRes.slack;
tightArcIds = find(abs(slack) <= tol);

lp = dualRes.lp;
tightArcs = lp.arcs(tightArcIds,:);


plotWeightedGraph(model);
hold on;

for k = 1:size(tightArcs,1)
    u = tightArcs(k,1);
    v = tightArcs(k,2);

    plot(P([u v],1), P([u v],2), ...
        "r-", ...
        "LineWidth", 3);
end

scatter(P(source,1), P(source,2), 100, "filled");
scatter(P(target,1), P(target,2), 100, "filled");

title("Dual tight arcs: arcs with zero dual slack");
hold off;


%% ------------------------------------------------------------
% 7. Plot primal path over dual tight arcs
% ------------------------------------------------------------


plotWeightedGraph(model);
hold on;

% First plot tight arcs
for k = 1:size(tightArcs,1)
    u = tightArcs(k,1);
    v = tightArcs(k,2);

    plot(P([u v],1), P([u v],2), ...
        "r-", ...
        "LineWidth", 2);
end

% Then plot primal optimal path on top
primalArcs = primalRes.chosenArcs;

for k = 1:size(primalArcs,1)
    u = primalArcs(k,1);
    v = primalArcs(k,2);

    plot(P([u v],1), P([u v],2), ...
        "k-", ...
        "LineWidth", 5);
end

scatter(P(source,1), P(source,2), 100, "filled");
scatter(P(target,1), P(target,2), 100, "filled");

title("Primal optimal path on top of dual tight arcs");
hold off;


%% ------------------------------------------------------------
% 8. Print complementary slackness check
% ------------------------------------------------------------

fprintf("=== Complementary slackness check ===\n");

chosenArcIds = primalRes.chosenArcIds;
chosenSlacks = slack(chosenArcIds);

fprintf("Maximum absolute dual slack on primal chosen arcs: %.6e\n", ...
    max(abs(chosenSlacks)));

fprintf("Number of primal chosen arcs: %d\n", numel(chosenArcIds));
fprintf("Number of dual tight arcs: %d\n", numel(tightArcIds));

fprintf("\nDone.\n");
