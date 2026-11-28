%% Compute and plot the spectrum of a signal
%
% Inputs:
%   signal   vector with the samples of the signal
%   fs       sampling frequency [Hz]
%
% Outputs:
%   spectrum     spectrum of the signal in dB (20*log10 of the magnitude)
%   spectrumLin  complex spectrum in linear scale (output of the FFT)
%   H            handle of the figure with the plots

function [spectrum, spectrumLin, H] = calcSpectrum(signal, fs)
    H = figure;
    subplot(2,1,1)

    % Plot the input signal. If it is complex, real and imaginary parts are
    % plotted separately. The time axis goes from 1/fs to length(signal)/fs
    % with step 1/fs.
    t = (1:length(signal)) / fs;
    if isreal(signal)
        plot(t, signal)
        title('Signal in time')
    else
        plot(t, real(signal), 'DisplayName', 'Real')
        hold on
        plot(t, imag(signal), 'r', 'DisplayName', 'Imag')
        title('Signal in time')
        legend('show')
    end
    xlabel('[sec]')
    grid on

    % 1D FFT of the signal. The linear spectrum is converted to decibel with
    %   y [dB] = 10*log10(|x|^2) = 20*log10(|x|)
    signal = signal(:).';
    spectrumLin = fft(signal);
    spectrum = 20 * log10(abs(spectrumLin));

    subplot(2,1,2);
    freq = (0:length(signal)-1) * fs / length(signal);
    plot(freq, spectrum)
    xlabel('[Hz]')
    ylabel('[dB]')
    grid on
    title('Spectrum in dB');
end
