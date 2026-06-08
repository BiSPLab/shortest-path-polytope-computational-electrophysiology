function edgeInfo = computeEdgeWeights(P, edges, fiber, params)
% COMPUTEEDGEWEIGHTS Compute anisotropic conduction times for each edge.
%
% Syntax
%   edgeInfo = computeEdgeWeights(P, edges, fiber, params)
%
% Inputs
%   P      - N x 2 matrix of node coordinates.
%   edges  - M x 2 edge list.
%   fiber  - N x 2 matrix of local fibre directions at each node.
%   params - Structure with v_parallel and v_perp.
%
% Outputs
%   edgeInfo - Structure containing length, direction, fibre alignment,
%              effective velocity, edge weight and scar/slow markers.
%
% Description
%   Determines the geometric length, alignment with the local fibre direction
%   and resulting anisotropic effective conduction velocity for each edge.
%   The edge weight is length / effective velocity.

I = edges(:,1);
J = edges(:,2);

vec = P(J,:) - P(I,:);
len = vecnorm(vec, 2, 2);

dir = vec ./ max(len, eps);

fibI = fiber(I,:);
fibI = fibI ./ max(vecnorm(fibI,2,2), eps);

alignment = abs(sum(dir .* fibI, 2));

v_parallel = params.v_parallel;
v_perp = params.v_perp;

% Simple anisotropic model
v_eff = v_perp + (v_parallel - v_perp) .* alignment;

weight = len ./ v_eff;

edgeInfo.length = len;
edgeInfo.direction = dir;
edgeInfo.alignment = alignment;
edgeInfo.v_eff = v_eff;
edgeInfo.weight = weight;
edgeInfo.isScar = false(size(weight));
edgeInfo.isSlow = false(size(weight));
end
