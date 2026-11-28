%% Shear wave velocity estimation by linear regression
%
% For every depth, the velocity is estimated with a linear regression of the
% arrival time of the displacement peak versus the lateral position of the
% tracking line.
%
% Inputs:
%   x      lateral coordinates of the tracking lines [m]
%   z      depths at which the shear wave has been simulated [m]
%   ct     true shear wave velocity [m/s] (only used for the reference line
%          and for the offset)
%   Time   struct with the time information (uses Time.sampl)
%   shear  output of shearWavesSimulation (uses shear.index)
%   doPlot (optional, default true) plot the data and the fitted lines
%
% Outputs:
%   vel     estimated velocity for every depth [m/s]
%   offset  estimated offset (expressed as a distance) for every depth [m]
%   res     norm of the regression residual for every depth: a large value
%           means that the arrival times are not well described by a line
%
% Model (for each depth):
%       t_j = x_j * (1/v) + t_offset
%   i.e.  T = [1 | x] * [t_offset ; 1/v]
%   where
%       T        arrival times of the peak (peak index * sampling step)
%       [1 | x]  matrix with a column of ones (unknown offset at which the
%                peak starts) and a column with the distances
%   The least-squares solution is coeff = A \ T, then v = 1/coeff(2).

function [vel, offset, res] = velocityEstimation(x, z, ct, Time, shear, doPlot)

    if nargin < 6
        doPlot = true;
    end

    % Extract the information from the structures
    Tsamp = Time.sampl;
    index = shear.index;

    vel = zeros(size(z));
    offset = zeros(size(z));
    res = zeros(size(z));
    x = x(:);                       % column vector

    if doPlot
        figure
        hold on
    end

    for j = 1 : length(z)
        % Arrival times of the displacement peaks for the j-th depth
        times = squeeze(index(:,j)) * Tsamp;
        times = times(:);

        % Linear regression: A * coeff = times
        A = [ones(size(x)), x];
        coeff = A \ times;

        if doPlot
            plot([0, x(end)], [coeff(1), coeff(1) + coeff(2)*x(end)]);
            plot(x, times, '+');
        end

        vel(j) = 1 / coeff(2);
        offset(j) = coeff(1) * ct;
        res(j) = norm(A * coeff - times);
    end

    if doPlot
        % Reference line: arrival times for the true velocity
        plot([0, x(end)], [0, x(end)/ct], 'r', 'LineWidth', 1.5);
        xlabel('x [m]')
        ylabel('arrival time of the peak [s]')
        title('Linear fit of the arrival times (red: true velocity)')
        grid on
    end
end
