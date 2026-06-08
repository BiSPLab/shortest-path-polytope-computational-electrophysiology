function T = solveActivationMapLP(model, source)
% SOLVEACTIVATIONMAPLP Compute activation times through repeated LP solves.
%
% Syntax
%   T = solveActivationMapLP(model, source)
%
% Inputs
%   model  - Model structure with model.G and edge weights.
%   source - Source node of the activation spread.
%
% Outputs
%   T - N x 1 vector of the shortest conduction time from the source node to
%       each target node.
%
% Description
%   Solves a separate shortest-path LP for each target node. This is useful
%   for demonstrating the LP formulation on small graphs, but much less
%   efficient than Dijkstra for large graphs.

N = numnodes(model.G);
T = inf(N,1);

for target = 1:N
    if target == source
        T(target) = 0;
        continue;
    end

    res = solveShortestPathLP(model, source, target);

    if res.exitflag > 0
        T(target) = res.fval;
    else
        T(target) = inf;
    end
end
end
