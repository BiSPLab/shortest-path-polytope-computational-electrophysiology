function lp = buildShortestPathLP(model, source, target)
% BUILDSHORTESTPATHLP Build the primal shortest-path LP formulation.
%
% Syntax
%   lp = buildShortestPathLP(model, source, target)
%
% Inputs
%   model  - Model structure with model.G as graph or digraph.
%   source - Source node of the s-t problem.
%   target - Target node of the s-t problem.
%
% Outputs
%   lp - Structure with objective, constraints, bounds, arcs and dimensions
%        for linprog.
%
% Description
%   Formulates the shortest path as a flow-conservation LP
%       min w' x,  s.t. Aeq x = beq,  0 <= x <= 1.
%   For undirected graphs, both directions are created as directed arcs.

G = model.G;
P = model.P;

N = numnodes(G);

E = G.Edges.EndNodes;
wUndir = G.Edges.Weight;

% If graph: create both directions
if isa(G, "graph")
    arcs = [E(:,1), E(:,2); E(:,2), E(:,1)];
    w = [wUndir; wUndir];
else
    arcs = E;
    w = wUndir;
end

M = size(arcs,1);

rows = [];
cols = [];
vals = [];

for k = 1:M
    u = arcs(k,1);
    v = arcs(k,2);

    rows = [rows; u; v]; %#ok<AGROW>
    cols = [cols; k; k]; %#ok<AGROW>
    vals = [vals; 1; -1]; %#ok<AGROW>
end

Aeq = sparse(rows, cols, vals, N, M);

beq = zeros(N,1);
beq(source) = 1;
beq(target) = -1;

lb = zeros(M,1);
ub = ones(M,1);

lp.f = w;
lp.Aeq = Aeq;
lp.beq = beq;
lp.lb = lb;
lp.ub = ub;
lp.arcs = arcs;
lp.numNodes = N;
lp.numArcs = M;
end
