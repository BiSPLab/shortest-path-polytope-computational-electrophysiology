function result = dijkstraActivation(G, sourceNodes, sourceTimes, doStoreSteps)
% DIJKSTRAACTIVATION Compute activation times with multi-source Dijkstra.
%
% Syntax
%   result = dijkstraActivation(G, sourceNodes)
%   result = dijkstraActivation(G, sourceNodes, sourceTimes)
%   result = dijkstraActivation(G, sourceNodes, sourceTimes, doStoreSteps)
%
% Inputs
%   G            - graph or digraph with edge weights in G.Edges.Weight.
%   sourceNodes  - Vector of source nodes.
%   sourceTimes  - Optional source times, with the same length as sourceNodes.
%   doStoreSteps - Optional logical flag for storing search steps.
%
% Outputs
%   result - Structure with dist, prev, visited and optionally steps.
%
% Description
%   Interprets edge weights as conduction times and computes the earliest
%   activation time of each reachable node from one or more sources.

if nargin < 3 || isempty(sourceTimes)
    sourceTimes = zeros(size(sourceNodes));
end

if nargin < 4
    doStoreSteps = false;
end

N = numnodes(G);

dist = inf(N,1);
visited = false(N,1);
prev = zeros(N,1);

for k = 1:numel(sourceNodes)
    dist(sourceNodes(k)) = sourceTimes(k);
end

steps = {};

while true
    candidates = find(~visited);
    if isempty(candidates)
        break;
    end

    [bestVal, idx] = min(dist(candidates));
    if isinf(bestVal)
        break;
    end

    u = candidates(idx);
    visited(u) = true;

    if doStoreSteps
        step.dist = dist;
        step.visited = visited;
        step.current = u;
        steps{end+1} = step; %#ok<AGROW>
    end

    neigh = neighbors(G, u);

    for r = 1:numel(neigh)
        v = neigh(r);

        if visited(v)
            continue;
        end

        eid = findedge(G, u, v);
        if eid == 0
            continue;
        end

        w = G.Edges.Weight(eid);

        alt = dist(u) + w;

        if alt < dist(v)
            dist(v) = alt;
            prev(v) = u;
        end
    end
end

result.dist = dist;
result.prev = prev;
result.visited = visited;
result.steps = steps;
end
