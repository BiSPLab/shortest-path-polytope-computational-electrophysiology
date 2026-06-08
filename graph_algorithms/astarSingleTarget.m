function result = astarSingleTarget(G, P, source, target, vmax, doStoreSteps)
% ASTARSINGLETARGET Find a shortest path with A*.
%
% Syntax
%   result = astarSingleTarget(G, P, source, target, vmax)
%   result = astarSingleTarget(G, P, source, target, vmax, doStoreSteps)
%
% Inputs
%   G            - graph or digraph with edge weights in G.Edges.Weight.
%   P            - N x 2 matrix of node coordinates.
%   source       - Source node.
%   target       - Target node.
%   vmax         - Maximum conduction velocity used by the heuristic.
%   doStoreSteps - Optional logical flag for storing search steps.
%
% Outputs
%   result - Structure with dist, path, cameFrom and optionally steps.
%
% Description
%   Uses the admissible heuristic Euclidean distance / vmax to find a
%   shortest path between source and target more efficiently than an
%   uninformed search.

if nargin < 6
    doStoreSteps = false;
end

N = numnodes(G);

gScore = inf(N,1);
fScore = inf(N,1);
cameFrom = zeros(N,1);

openSet = false(N,1);
closedSet = false(N,1);

gScore(source) = 0;
fScore(source) = heuristic(P, source, target, vmax);
openSet(source) = true;

steps = {};

while any(openSet)
    openIdx = find(openSet);
    [~, k] = min(fScore(openIdx));
    current = openIdx(k);

    if doStoreSteps
        step.gScore = gScore;
        step.fScore = fScore;
        step.openSet = openSet;
        step.closedSet = closedSet;
        step.current = current;
        steps{end+1} = step; %#ok<AGROW>
    end

    if current == target
        path = reconstructPath(cameFrom, current);
        result.dist = gScore(target);
        result.path = path;
        result.cameFrom = cameFrom;
        result.steps = steps;
        return;
    end

    openSet(current) = false;
    closedSet(current) = true;

    neigh = neighbors(G, current);

    for r = 1:numel(neigh)
        nb = neigh(r);

        if closedSet(nb)
            continue;
        end

        eid = findedge(G, current, nb);
        if eid == 0
            continue;
        end

        tentative = gScore(current) + G.Edges.Weight(eid);

        if ~openSet(nb)
            openSet(nb) = true;
        elseif tentative >= gScore(nb)
            continue;
        end

        cameFrom(nb) = current;
        gScore(nb) = tentative;
        fScore(nb) = tentative + heuristic(P, nb, target, vmax);
    end
end

result.dist = inf;
result.path = [];
result.cameFrom = cameFrom;
result.steps = steps;
end

function h = heuristic(P, i, target, vmax)
% HEURISTIC Estimate the remaining conduction time to the target node.
%
% Syntax
%   h = heuristic(P, i, target, vmax)
%
% Inputs
%   P      - N x 2 matrix of node coordinates.
%   i      - Current node.
%   target - Target node.
%   vmax   - Maximum conduction velocity.
%
% Outputs
%   h - Lower bound on the remaining conduction time.

h = norm(P(i,:) - P(target,:)) / vmax;
end
