%% LAB 3 - ADVANCED APPLICATIONS: SHEAR WAVE ELASTOGRAPHY
%
% In this lab we work with a "simplified" version of the elastography
% computation. We refer to the paper: "Shear wave elasticity imaging: A new
% ultrasonic technology of medical diagnostics", A. Sarvazyan et al.
%
% Requests 1, 3 and 4 run several simulations (each one takes a few seconds):
% the whole script needs a few minutes. Every section can be run on its own
% (Run Section) once the "Parameters" section has been executed.

clc; clear; close all;

%% Parameters

% The relation E = 3*rho*v^2 links the tissue elasticity to the shear wave
% velocity (with rho ~ 1000 kg/m^3 and E in kPa, E = 3*v^2). Reasonable
% elasticity values are in the interval [2, 200] kPa, hence the possible
% shear wave velocities lie in [sqrt(2/3), sqrt(200/3)] m/s.
% We create a vector of possible velocities and pick one of them as the
% velocity of the simulated shear wave.

vals = exp(linspace(log(sqrt(2/3)), log(sqrt(200/3)), 20));
Vs = vals(1);

% Central frequency of the transmitted pulse
fc = 4e6;                           % reasonable values: 2e6 - 8e6

% Simplification: the probe is assumed circular and fully active. The
% activation (i.e. increasing or decreasing the aperture) is simulated by
% weighting the probe with a 2D gaussian map: a larger STD of the gaussian
% means a larger aperture and vice versa.
% In a way, we are working in the continuous world instead of the discrete one.

% s_ap is the aperture, i.e. the STD of the gaussian
s_ap = 5e-3;                        % reasonable values: from millimeters to centimeters

% Transmit focal depth
focD = 4e-2;

% Depths at which the shear wave is estimated: some depths around the focus
z = linspace(-3e-2, 2e-2, 6) + focD;

% Timing of the pulses
Times.dur = 800e-6;                 % duration of the push pulse
Times.dur_t = 300e-6;               % duration of the track pulse
Times.pause = 3000e-6;              % pause between two tracks
Times.totalTime = 150000e-6;        % total time of the exam
Times.sampl = 50/1e6;               % temporal sampling step

% Lateral coordinates of the tracking lines
x = [0.006  0.009 0.012 0.016];

% Features of the Bessel function grid
Bessel.max = 40000;
Bessel.num = 10000;

% Features of the propagation field
Field.c = 1540;
Field.rho = 1000;
Field.b = 1;            % factor for the attenuation
Field.nufact = 0.5;     % factor for the viscosity, relative to the density
Field.p0 = 1.4e6;       % normalized pressure on the probe surface

%% Shear wave simulation
shear = shearWavesSimulation(Field, s_ap, focD, fc, Vs, x, z, Times, Bessel);

%% Plots
half = round(length(z)/2);
figure
for i = 1 : half
    subplot(2, half, i)
    waterfall(shear.displacement(:,:,i))
    title(['Depth = ' num2str(z(i))])

    subplot(2, half, i + half)
    waterfall(shear.displacement(:,:,i + half))
    title(['Depth = ' num2str(z(i + half))])
end

figure
for i = 1 : half
    subplot(2, half, i)
    for j = 1 : length(x)
        plot(shear.timesShear, 1e6 * squeeze(shear.displacement(:,j,i)));
        hold on
    end
    title(['Depth = ' num2str(z(i))])
    xlabel('time [msec]');
    ylabel('[um]')

    subplot(2, half, i + half)
    for j = 1 : length(x)
        plot(shear.timesShear, 1e6 * squeeze(shear.displacement(:,j,i + half)));
        hold on
    end
    title(['Depth = ' num2str(z(i + half))])
    xlabel('time [msec]');
    ylabel('[um]')
end

%% Request 1
% Evaluate how the shape of the shear waves changes when:
%   a) the propagation velocity changes
%   b) the transmit frequency changes
%   c) the variance of the gaussian that sets the aperture changes
%   d) the factor that sets the viscosity changes
%
% For every parameter we simulate three values (all the other parameters are
% kept at the default value) and plot the displacement curves of the four
% tracking lines at the depth z(zIdx) (the one closest to the focus).
%
% Results obtained with the default parameters (checked on the peak amplitude
% and on the peak arrival sample of the four tracking lines):
%   a) the faster the shear wave, the earlier the peak reaches each tracking
%      line and the smaller the delay between neighbouring lines (the
%      slope of the arrival times is 1/v); the amplitude decreases a lot
%      (the factor G0 contains 1/ct).
%   b) the frequency mostly changes the amplitude (higher frequency =
%      stronger attenuation = lower amplitude at depth); the arrival times
%      are practically unchanged.
%   c) a larger aperture (larger sigma) strongly increases the amplitude
%      (G0 ~ sigma^2); the arrival times change only slightly.
%   d) a larger viscosity lowers the peaks and delays their arrival
%      (the delay grows with the distance from the source).

zIdx = length(z) - 1;                                   % depth near the focus
sweepNames  = {'Vs [m/s]', 'fc [MHz]', 'sigma [mm]', 'nufact'};
sweepFields = {'Vs', 'fc', 's_ap', 'nufact'};
sweepValues = {vals([1 8 14]), [2e6 4e6 8e6], [2e-3 5e-3 1e-2], [0.1 0.5 2]};
sweepScale  = [1, 1e-6, 1e3, 1];                        % scale used only for the titles

defaults.Vs = Vs;
defaults.fc = fc;
defaults.s_ap = s_ap;
defaults.nufact = Field.nufact;

for s = 1 : length(sweepFields)
    figure
    for k = 1 : length(sweepValues{s})
        p = defaults;
        p.(sweepFields{s}) = sweepValues{s}(k);

        F = Field;
        F.nufact = p.nufact;
        sh = shearWavesSimulation(F, p.s_ap, focD, p.fc, p.Vs, x, z(zIdx), Times, Bessel, false);

        subplot(1, length(sweepValues{s}), k)
        hold on
        for j = 1 : length(x)
            plot(sh.timesShear, 1e6 * squeeze(sh.displacement(:,j,1)));
        end
        grid on
        title([sweepNames{s} ' = ' num2str(sweepValues{s}(k) * sweepScale(s))])
        xlabel('time [msec]');
        ylabel('[um]')
    end
end

%% Velocity estimation from the shear waves
%% Request 2
% Complete the function for the linear fit of the velocities (see
% velocityEstimation.m) and verify that the arrival times of the peaks lie
% on a line whose slope is 1/v. The red line is the one of the true velocity.

[vel, offset] = velocityEstimation(x, z, Vs, Times, shear);

fprintf('True velocity: %.4f m/s\n', Vs);
fprintf('Estimated velocities for the %d depths:\n', length(z));
disp(vel)

%% Request 3
% Evaluate how the estimated velocity changes when the viscosity changes.
%
% Result obtained with the default parameters (Vs = 0.82 m/s): the estimated
% velocity decreases as the viscosity grows (about 0.79 m/s for nufact = 0.1,
% 0.75 for 0.5, 0.72 for 1 and 0.69 for 2) and the residual of the linear fit
% grows too. Viscosity broadens and delays the peaks, so the arrival times
% are no longer a perfect line and the velocity is underestimated.

nuValues = [0.1 0.5 1 2];
velNu = zeros(length(nuValues), length(z));
resNu = zeros(length(nuValues), length(z));

for k = 1 : length(nuValues)
    F = Field;
    F.nufact = nuValues(k);
    sh = shearWavesSimulation(F, s_ap, focD, fc, Vs, x, z, Times, Bessel, false);
    [velNu(k,:), ~, resNu(k,:)] = velocityEstimation(x, z, Vs, Times, sh, false);
end

figure
subplot(1,2,1)
plot(z * 1e2, velNu', '-o');
hold on
plot(z * 1e2, Vs * ones(size(z)), 'k--');
grid on
xlabel('depth [cm]'); ylabel('estimated velocity [m/s]')
legend([arrayfun(@(v) ['nufact = ' num2str(v)], nuValues, 'UniformOutput', false), {'true velocity'}], ...
       'Location', 'northeast')
title('Estimated velocity vs depth')

subplot(1,2,2)
plot(nuValues, mean(velNu, 2), '-o');
hold on
plot(nuValues, Vs * ones(size(nuValues)), 'k--');
grid on
xlabel('nufact'); ylabel('mean estimated velocity [m/s]')
title('Mean velocity vs viscosity')

%% Request 4
% Changing the depths at which we compute the shear wave and moving towards
% the probe, does the linear estimate of the velocity still hold? One point
% is enough: recompute the two functions choosing a suitable z.
%
% Result obtained with the default parameters: in this simulation the linear
% estimate still holds close to the probe (about 0.76 m/s at 0.5 cm against
% 0.75 m/s at the focus, 4 cm) and the residual of the fit is not larger there.
% Note that the arrival times are quantized by the sampling step (50 us), so
% small differences are at the resolution limit of the estimate. The
% estimates are all slightly below the true velocity (0.82 m/s) because of
% the viscosity (see Request 3).

zNear = [0.5 1 1.5 2 3 4] * 1e-2;          % the last one is the focal depth

shearNear = shearWavesSimulation(Field, s_ap, focD, fc, Vs, x, zNear, Times, Bessel, false);
[velNear, ~, resNear] = velocityEstimation(x, zNear, Vs, Times, shearNear);

fprintf('\n%-12s %-14s %-14s\n', 'depth [cm]', 'velocity [m/s]', 'fit residual');
for i = 1 : length(zNear)
    fprintf('%-12.2f %-14.4f %-14.3e\n', zNear(i) * 1e2, velNear(i), resNear(i));
end

figure
subplot(1,2,1)
plot(zNear * 1e2, velNear, '-o'); hold on
plot(zNear * 1e2, Vs * ones(size(zNear)), 'k--');
grid on; xlabel('depth [cm]'); ylabel('estimated velocity [m/s]')
title('Velocity estimate close to the probe')
subplot(1,2,2)
semilogy(zNear * 1e2, resNear, '-o');
grid on; xlabel('depth [cm]'); ylabel('residual of the linear fit [s]')
title('Quality of the linear fit')
