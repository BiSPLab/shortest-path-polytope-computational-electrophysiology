function [P, edges] = generateGridGraph2D(params)
% GENERATEGRIDGRAPH2D Create a two-dimensional grid graph.
%
% Syntax
%   [P, edges] = generateGridGraph2D(params)
%
% Inputs
%   params - Structure with the fields nx, ny, dx, dy, connectivity and
%            optionally directed.
%
% Outputs
%   P     - N x 2 matrix of node coordinates.
%   edges - M x 2 edge list with MATLAB node indices.
%
% Description
%   Builds a regular Cartesian grid with 4- or 8-neighbour connectivity. For
%   directed graphs, both edge directions are created explicitly.

nx = params.nx;
ny = params.ny;
dx = params.dx;
dy = params.dy;

[X, Y] = meshgrid(1:nx, 1:ny);
P = [(X(:)-1)*dx, (Y(:)-1)*dy];

nodeId = @(i,j) (j-1)*nx + i;

edges = [];

for j = 1:ny
    for i = 1:nx
        u = nodeId(i,j);

        % von Neumann neighbourhood
        neighbors = [
            i+1, j;
            i, j+1
        ];
        % Moore neighbourhood
        if params.connectivity == 8
            neighbors = [
                neighbors;
                i+1, j+1;
                i+1, j-1
            ];
        end

        for k = 1:size(neighbors,1)
            ii = neighbors(k,1);
            jj = neighbors(k,2);

            if ii >= 1 && ii <= nx && jj >= 1 && jj <= ny
                v = nodeId(ii,jj);
                edges = [edges; u, v]; 

                if isfield(params, "directed") && params.directed
                    edges = [edges; v, u]; 
                end
            end
        end
    end
end
end
