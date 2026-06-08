function plotSearchStep(model, step, mode)
% PLOTSEARCHSTEP Visualise a stored search step.
%
% Syntax
%   plotSearchStep(model, step, mode)
%
% Inputs
%   model - Model structure with model.G and model.P.
%   step  - Search-step structure from dijkstraActivation or astarSingleTarget.
%   mode  - Algorithm mode: "dijkstra" or "astar".
%
% Outputs
%   None.
%
% Description
%   Draws the weighted graph and highlights visited, open and currently
%   inspected nodes depending on the algorithm.

G = model.G;
P = model.P;

plotWeightedGraph(model);
hold on;

switch mode
    case "dijkstra"
        visited = step.visited;
        current = step.current;

        scatter(P(visited,1), P(visited,2), 30, "filled");
        scatter(P(current,1), P(current,2), 80, "filled");

        title(sprintf("Dijkstra step, current node = %d", current));

    case "astar"
        openSet = step.openSet;
        closedSet = step.closedSet;
        current = step.current;

        scatter(P(closedSet,1), P(closedSet,2), 30, "filled");
        scatter(P(openSet,1), P(openSet,2), 30);
        scatter(P(current,1), P(current,2), 80, "filled");

        title(sprintf("A* step, current node = %d", current));

    otherwise
        error("Unknown mode.");
end

hold off;
drawnow;
end
