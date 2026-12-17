% Prob 11.24 - Blandford  p. 662
%
% F. Frigo
% Marquette University
% Nov 27, 2023
% Dec 16, 2026

N = 4000; % Number of points
Fs = 1000;T = 1/fs;  % Sampling freq = 1000 Hz
t = 0:T:(N-1)*T;

% create an input signal
x = zeros([1 N]);
t1 = 0:T:(1000-1)*T;
x(1:1000) = 1.0*cos(50*2*pi*t1);
t2 = 0:T:(1400-1)*T;
x(1001:2400) = 1.2*cos(60*2*pi*t2);
t3 = 0:T:(300-1)*T;
x(2401:2700) = 1.65*cos(90*2*pi*t3);
x(2801:3100) = 1.65*cos(90*2*pi*t3);
x(3201:3500) = 1.65*cos(90*2*pi*t3);
x(3601:3900) = 1.65*cos(90*2*pi*t3);

%
% plot input signal
%
figure();
plot( t, x);
title('input signal');
xlabel('seconds');

% FFT
y = fft(x);
figure();
x1 = linspace(0,500,2000);
plot (x1, abs(y(1:2000)));
title('fft')
xlabel('frequency in Hz')

% Spectrogram
figure();
spectrogram(x, 'yaxis');

%
% Continuous Wavelet Transform  with y-axis in Hz
figure();
cwt( x, Fs, 'morse');
title("Magnitude Scalogram with Frequency for Y-axis")

% Compute CWT coefficients (without relying on auto-plotting)
% This is the format used for Blandford Problem 11.24, part B
% Fs = 1000;
% t = (0:numel(x)-1) / Fs;

% 1. Define legacy scale vector (1 to 64)
legacy_scales = 1:64;

% 2. Convert legacy scales to frequencies using Scale = 900 / f
target_freqs = 900 ./ legacy_scales;

% 3. Build a CWT filter bank covering that exact frequency range (14.06 Hz to 500 Hz)
% Note: Max frequency for Fs = 1000 Hz is Nyquist (500 Hz), corresponding to Scale = 1.8
fb = cwtfilterbank('SignalLength', numel(x), ...
    'SamplingFrequency', Fs, ...
    'Wavelet', 'amor', ... % Analytic Morlet (closest to legacy 'morl')
    'FrequencyLimits', [min(target_freqs) Fs/2]);

[cfs, f] = wt(fb, x);

% 4. Convert modern CWT frequencies back to your legacy scale numbers (Scale = 900 / f)
plot_scales = 900 ./ f;

% 5. Plot with Scale 64 at the top and lower scales going down
figure
surface(t, plot_scales, abs(cfs))
ylim([1 64])          % Forces y-axis from 1 (bottom) to 64 (top)
axis tight
shading flat
xlabel("Time (s)")
ylabel("Scale")
colorbar
title("Magnitude Scalogram with Wavelet Dilation Scale for Y-axis")
