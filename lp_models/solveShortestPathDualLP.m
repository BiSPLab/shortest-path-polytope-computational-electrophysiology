function result = solveShortestPathDualLP(model, source, target)
% SOLVESHORTESTPATHDUALLP Solve the dual shortest-path LP.
%
% Syntax
%   result = solveShortestPathDualLP(model, source, target)
%
% Inputs
%   model  - Model structure with model.G and edge weights.
%   source - Source node of the s-t problem.
%   target - Target node of the s-t problem.
%
% Outputs
%   result - Structure with dual potentials pi, objective value, solver
%            status, LP data, shortest distance and slacks.
%
% Description
%   Solves the dual problem
%       max pi_s - pi_t
%       s.t. pi_u - pi_v <= w_uv for all arcs (u,v)
%   with the normalisation pi_t = 0. The dual slacks identify tight arcs,
%   which are candidates for shortest paths.

lp = buildShortestPathLP(model, source, target);

Ainc = lp.Aeq;
b = lp.beq;
w = lp.f;
N = lp.numNodes;

% linprog minimises, so max b'pi = min -b'pi
f_dual = -b;

% Dual constraints:
% Ainc' * pi <= w
A_ub = Ainc';
b_ub = w;

% Potentials are free
lb = -inf(N,1);
ub = inf(N,1);

% Normalisation pi_t = 0
Aeq_dual = sparse(1, target, 1, 1, N);
beq_dual = 0;

options = optimoptions("linprog", ...
    "Display", "none", ...
    "Algorithm", "dual-simplex-highs");

[pi, fval, exitflag, output] = linprog( ...
    f_dual, ...
    A_ub, b_ub, ...
    Aeq_dual, beq_dual, ...
    lb, ub, ...
    options);

result.pi = pi;
result.dualObjective = -fval;
result.exitflag = exitflag;
result.output = output;
result.lp = lp;

% Interpretation:
% Since pi_t = 0, pi_s should be the shortest s-t distance.
result.shortestPathDistance = pi(source) - pi(target);

% Slacks of the dual constraints
% slack_a = w_a - (pi_u - pi_v)
result.slack = w - Ainc' * pi;

end
