function result = solveShortestPathLP(model, source, target)
% SOLVESHORTESTPATHLP Solve the primal shortest-path LP with linprog.
%
% Syntax
%   result = solveShortestPathLP(model, source, target)
%
% Inputs
%   model  - Model structure with model.G and edge weights.
%   source - Source node of the s-t problem.
%   target - Target node of the s-t problem.
%
% Outputs
%   result - Structure with solution vector, objective value, solver status,
%            LP data, selected arcs and their indices.
%
% Description
%   Builds the LP with buildShortestPathLP, solves it with linprog and
%   extracts the arcs whose flow variable is active in the optimal path.

lp = buildShortestPathLP(model, source, target);

options = optimoptions("linprog", ...
    "Display", "none", ...
    "Algorithm", "dual-simplex");

[x, fval, exitflag, output] = linprog( ...
    lp.f, ...
    [], [], ...
    lp.Aeq, lp.beq, ...
    lp.lb, lp.ub, ...
    options);

result.x = x;
result.fval = fval;
result.exitflag = exitflag;
result.output = output;
result.lp = lp;

% Extract path arcs from x
tol = 1e-7;
chosen = find(x > 1 - tol);

result.chosenArcs = lp.arcs(chosen,:);
result.chosenArcIds = chosen;
end
