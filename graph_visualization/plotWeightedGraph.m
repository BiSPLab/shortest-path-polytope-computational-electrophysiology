function h = plotWeightedGraph(model, pdfFile)
% PLOTWEIGHTEDGRAPH Plot a weighted graph.
%
% Syntax
%   h = plotWeightedGraph(model)
%   h = plotWeightedGraph(model, pdfFile)
%
% Inputs
%   model   - Model structure with model.G and model.P.
%   pdfFile - Optional PDF file name, default is "weightedGraph.pdf".
%
% Outputs
%   h - Handle of the MATLAB graph plot.
%
% Description
%   Plots the graph at the stored node coordinates, colours the edges by
%   G.Edges.Weight and exports the figure as a vector PDF.

    if nargin < 2
        pdfFile = "weightedGraph.pdf";
    end

    G = model.G;
    P = model.P;

    % New figure with a white background
    fig = figure("Color", "w");

    % Optional fixed figure size for clean export
    fig.Units = "centimeters";
    fig.Position = [2 2 18 14];

    % Plot graph
    h = plot(G, ...
        "XData", P(:,1), ...
        "YData", P(:,2), ...
        "NodeLabel", {}, ...
        "MarkerSize", 3);

    % Read edge weights
    weights = G.Edges.Weight;

    % Colour edges by weight
    h.EdgeCData = weights;
    clim(prctile(weights, [2 98]));
    h.LineWidth = 3;
    h.MarkerSize = 2;

    % Set colormap
    colormap jet;

    % Colourbar
    cb = colorbar;
    cb.Label.String = "Edge weight / Conduction delay";
    cb.Label.FontSize = 18;
    cb.FontSize = 16;
    cb.LineWidth = 1.2;

    % Axis formatting
    ax = gca;
    ax.FontSize = 16;
    ax.LineWidth = 1.2;
    ax.TickDir = "out";

    xlabel("x", "FontSize", 18);
    ylabel("y", "FontSize", 18);

    grid on;
    axis equal;

    % Tighten axis limits around the actual point cloud
    xmin = min(P(:,1));
    xmax = max(P(:,1));
    ymin = min(P(:,2));
    ymax = max(P(:,2));

    xrange = xmax - xmin;
    yrange = ymax - ymin;

    % Handle the case where all points have the same x or y coordinate
    if xrange == 0
        xrange = 1;
    end

    if yrange == 0
        yrange = 1;
    end

    % Small margin around the graph
    paddingFactor = 0.03;

    xpad = paddingFactor * xrange;
    ypad = paddingFactor * yrange;

    xlim([xmin - xpad, xmax + xpad]);
    ylim([ymin - ypad, ymax + ypad]);

    % Optimise layout for export
    set(fig, "PaperPositionMode", "auto");

    % Export as PDF
    exportgraphics(fig, pdfFile, ...
        "ContentType", "vector", ...
        "Resolution", 300);

end
