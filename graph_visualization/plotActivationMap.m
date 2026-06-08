function h = plotActivationMap(model, T, pdfFile)
% PLOTACTIVATIONMAP Plot activation times per node.
%
% Syntax
%   h = plotActivationMap(model, T)
%   h = plotActivationMap(model, T, pdfFile)
%
% Inputs
%   model   - Model structure with model.P as N x 2 node coordinates.
%   T       - N x 1 vector of activation times.
%   pdfFile - Optional PDF file name, default is "activationMap.pdf".
%
% Outputs
%   h - Handle of the scatter plot.
%
% Description
%   Creates a colour-coded activation map, formats axes and colour scale and
%   exports the figure as a vector PDF.

    if nargin < 3
        pdfFile = "activationMap.pdf";
    end

    P = model.P;

    % New figure with a white background
    fig = figure("Color", "w");

    % Fixed figure size for clean export
    fig.Units = "centimeters";
    fig.Position = [2 2 18 14];

    % Plot activation map
    h = scatter(P(:,1), P(:,2), ...
        55, ...
        T, ...
        "filled", ...
        "MarkerEdgeColor", "k", ...
        "LineWidth", 0.25);

    % Set colormap
    colormap turbo;

    % Set colour scale to the available activation times
    clim([min(T), max(T)]);

    % Colourbar
    cb = colorbar;
    cb.Label.String = "Activation time";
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

    title("Activation map", ...
        "FontSize", 18, ...
        "FontWeight", "bold");

    grid on;
    axis equal;

    % Tighten axis limits around the actual point cloud
    xmin = min(P(:,1));
    xmax = max(P(:,1));
    ymin = min(P(:,2));
    ymax = max(P(:,2));

    xrange = xmax - xmin;
    yrange = ymax - ymin;

    if xrange == 0
        xrange = 1;
    end

    if yrange == 0
        yrange = 1;
    end

    paddingFactor = 0.03;

    xpad = paddingFactor * xrange;
    ypad = paddingFactor * yrange;

    xlim([xmin - xpad, xmax + xpad]);
    ylim([ymin - ypad, ymax + ypad]);

    drawnow;

    % Optimise layout for export
    set(fig, "PaperPositionMode", "auto");

    % Export as PDF
    exportgraphics(fig, pdfFile, ...
        "ContentType", "vector", ...
        "Resolution", 300);

end
