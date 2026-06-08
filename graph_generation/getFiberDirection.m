function fiber = getFiberDirection(P, params)
% GETFIBERDIRECTION Compute local fibre directions for all nodes.
%
% Syntax
%   fiber = getFiberDirection(P, params)
%
% Inputs
%   P      - N x 2 matrix of node coordinates.
%   params - Structure with fiberMode and mode-dependent parameters.
%
% Outputs
%   fiber - N x 2 matrix of normalised fibre directions.
%
% Description
%   Supports constant, rotating, radial and circumferential fibre
%   orientations. The fibre direction is later used for anisotropic edge
%   weighting.

N = size(P,1);
fiber = zeros(N,2);

switch params.fiberMode
    case "constant"
        f = params.constantFiber(:)';
        f = f / norm(f);
        fiber(:,:) = repmat(f, N, 1);

    case "rotating"
        % Example: fibre direction rotates with the x-coordinate
        x = P(:,1);
        xNorm = (x - min(x)) / max(eps, (max(x)-min(x)));

        angle0 = 0;
        angle1 = pi/2;

        theta = angle0 + (angle1-angle0)*xNorm;
        fiber = [cos(theta), sin(theta)];

    case "radial"
        center = mean(P,1);
        vec = P - center;
        len = vecnorm(vec,2,2);
        len(len == 0) = 1;
        fiber = vec ./ len;

    case "circumferential"
        center = mean(P,1);
        vec = P - center;
        tang = [-vec(:,2), vec(:,1)];
        len = vecnorm(tang,2,2);
        len(len == 0) = 1;
        fiber = tang ./ len;

    otherwise
        error("Unknown fiberMode: %s", params.fiberMode);
end
end
