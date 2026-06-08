function edgeInfo = addScarAndSlowZones(P, edges, edgeInfo, params)
% ADDSCARANDSLOWZONES Mark scar and slow-conduction edges.
%
% Syntax
%   edgeInfo = addScarAndSlowZones(P, edges, edgeInfo, params)
%
% Inputs
%   P        - N x 2 matrix of node coordinates.
%   edges    - M x 2 edge list.
%   edgeInfo - Structure with at least weight, v_eff, isScar and isSlow.
%   params   - Structure with optional scar and slow-conduction parameters.
%
% Outputs
%   edgeInfo - Updated edge information with marked scar edges and adjusted
%              slow-conduction weights.
%
% Description
%   Classifies edges using their midpoint. Scar edges are marked, while
%   slow-conduction edges receive a reduced effective velocity and therefore
%   an increased conduction time.

I = edges(:,1);
J = edges(:,2);

mid = 0.5 * (P(I,:) + P(J,:));

% Scar
if isfield(params, "useScar") && params.useScar
    dScar = vecnorm(mid - params.scarCenter, 2, 2);
    isScar = dScar <= params.scarRadius;
    edgeInfo.isScar = isScar;
end

% Slow conduction
if isfield(params, "useSlow") && params.useSlow
    dSlow = vecnorm(mid - params.slowCenter, 2, 2);
    isSlow = dSlow <= params.slowRadius;

    edgeInfo.isSlow = isSlow;

    % Slow conduction: lower velocity, higher weight.
    % Since weight = length / velocity, slowFactor < 1 means:
    edgeInfo.weight(isSlow) = edgeInfo.weight(isSlow) / params.slowFactor;
    edgeInfo.v_eff(isSlow) = edgeInfo.v_eff(isSlow) * params.slowFactor;
end
end
