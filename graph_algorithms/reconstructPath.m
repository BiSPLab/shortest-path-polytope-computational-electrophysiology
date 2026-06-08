function path = reconstructPath(prev, target)
% RECONSTRUCTPATH Reconstruct a path from predecessor indices.
%
% Syntax
%   path = reconstructPath(prev, target)
%
% Inputs
%   prev   - Vector of predecessor nodes; 0 terminates the path.
%   target - Target node from which the path is reconstructed backwards.
%
% Outputs
%   path - Column vector of the node sequence from source to target.
%
% Description
%   Follows the predecessor chain backwards from target and returns the nodes
%   in forward order.

path = target;

current = target;
while prev(current) ~= 0
    current = prev(current);
    path = [current; path]; %#ok<AGROW>
end
end
