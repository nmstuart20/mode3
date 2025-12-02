%% Mode 3/A and C IFF Signal Generation Demo
% This script demonstrates the usage of generate_mode3ac_iq function
% to create realistic IFF interrogation and response signals.

clear; close all; clc;

%% Basic Parameters
sample_rate = 100e6;  % 100 MHz sample rate

%% Example 1: Single Mode 3/A Interrogation and Response
fprintf('Example 1: Mode 3/A Interrogation followed by Response\n');

pdw1 = table();
pdw1.toa = [0; 25e-6];                        % TOA in seconds
pdw1.frequency = [0; 0];                       % Frequency offset (Hz)
pdw1.type = {'interrogate'; 'response'};       % Signal type
pdw1.mode = {'3A'; '3A'};                      % Mode 3/A
pdw1.code = [0; 1234];                         % Octal code 1234 for response
pdw1.amplitude = [1.0; 0.8];                   % Amplitude scaling

[iq1, t1] = generate_mode3ac_iq(pdw1, sample_rate, 'SNR_dB', 30, 'PulseShape', 'gaussian');

figure('Name', 'Example 1: Mode 3/A');
subplot(3,1,1);
plot(t1*1e6, real(iq1), 'b', t1*1e6, imag(iq1), 'r');
xlabel('Time (\mus)'); ylabel('Amplitude');
title('Mode 3/A Interrogation + Response (I/Q)');
legend('I', 'Q');
xlim([0 60]);

subplot(3,1,2);
plot(t1*1e6, abs(iq1), 'k', 'LineWidth', 1.5);
xlabel('Time (\mus)'); ylabel('Magnitude');
title('Signal Envelope');
xlim([0 60]);

subplot(3,1,3);
plot(t1*1e6, unwrap(angle(iq1))*180/pi, 'g');
xlabel('Time (\mus)'); ylabel('Phase (degrees)');
title('Instantaneous Phase');
xlim([0 60]);

%% Example 2: Mode C Altitude Response
fprintf('Example 2: Mode C Interrogation and Altitude Response\n');

pdw2 = table();
pdw2.toa = [0; 35e-6];
pdw2.frequency = [0; 0];
pdw2.type = {'interrogate'; 'response'};
pdw2.mode = {'C'; 'C'};
pdw2.code = [0; 35000];  % 35,000 feet altitude
pdw2.amplitude = [1.0; 0.7];

[iq2, t2] = generate_mode3ac_iq(pdw2, sample_rate, 'SNR_dB', 25);

figure('Name', 'Example 2: Mode C');
subplot(2,1,1);
plot(t2*1e6, abs(iq2), 'b', 'LineWidth', 1.2);
xlabel('Time (\mus)'); ylabel('Magnitude');
title('Mode C Interrogation + Response (35,000 ft)');
xlim([0 80]);

% Mark interrogation P1-P3 spacing
hold on;
xline(0, '--r', 'P1');
xline(2, '--r', 'P2');
xline(21, '--r', 'P3');
xline(35, '--g', 'F1');
xline(35+20.3, '--g', 'F2');
hold off;
legend('Signal', 'P1', 'P2', 'P3', 'F1', 'F2');

subplot(2,1,2);
spectrogram(iq2, 256, 250, 256, sample_rate, 'centered', 'yaxis');
title('Spectrogram');

%% Example 3: Multiple Signals with Different Frequencies
fprintf('Example 3: Multiple signals at different frequency offsets\n');

pdw3 = table();
pdw3.toa = [0; 5e-6; 50e-6; 55e-6; 100e-6; 105e-6];
pdw3.frequency = [0; 0; 1e6; 1e6; -500e3; -500e3];  % Different freq offsets
pdw3.type = {'interrogate'; 'interrogate'; 'response'; 'response'; 'interrogate'; 'response'};
pdw3.mode = {'3A'; 'C'; '3A'; 'C'; '3A'; '3A'};
pdw3.code = [0; 0; 7654; 25000; 0; 1111];
pdw3.amplitude = [1; 0.9; 0.7; 0.6; 0.8; 0.5];

[iq3, t3] = generate_mode3ac_iq(pdw3, sample_rate, 'SNR_dB', 20, 'PulseShape', 'raised_cosine');

figure('Name', 'Example 3: Multiple Signals');
subplot(2,1,1);
plot(t3*1e6, abs(iq3));
xlabel('Time (\mus)'); ylabel('Magnitude');
title('Multiple Interrogations and Responses');

subplot(2,1,2);
spectrogram(iq3, 512, 500, 512, sample_rate, 'centered', 'yaxis');
title('Spectrogram showing frequency offsets');
colorbar;

%% Example 4: Signal with Multipath and Phase Noise
fprintf('Example 4: Realistic channel effects (multipath + phase noise)\n');

pdw4 = table();
pdw4.toa = [0; 25e-6];
pdw4.frequency = [0; 0];
pdw4.type = {'interrogate'; 'response'};
pdw4.mode = {'3A'; '3A'};
pdw4.code = [0; 4567];
pdw4.amplitude = [1; 0.8];

% Without channel effects
[iq_clean, t4] = generate_mode3ac_iq(pdw4, sample_rate, 'SNR_dB', 30, 'Seed', 42);

% With multipath
[iq_multipath, ~] = generate_mode3ac_iq(pdw4, sample_rate, 'SNR_dB', 30, ...
    'AddMultipath', true, 'MultipathDelay', 0.5e-6, 'MultipathAtten', 6, 'Seed', 42);

% With phase noise
[iq_phasenoise, ~] = generate_mode3ac_iq(pdw4, sample_rate, 'SNR_dB', 30, ...
    'PhaseNoise', true, 'PhaseNoiseLevel', -60, 'Seed', 42);

figure('Name', 'Example 4: Channel Effects');
subplot(3,1,1);
plot(t4*1e6, abs(iq_clean));
xlabel('Time (\mus)'); ylabel('Magnitude');
title('Clean Signal (SNR = 30 dB)');
xlim([0 60]);

subplot(3,1,2);
plot(t4*1e6, abs(iq_multipath));
xlabel('Time (\mus)'); ylabel('Magnitude');
title('With Multipath (0.5 \mus delay, 6 dB attenuation)');
xlim([0 60]);

subplot(3,1,3);
plot(t4*1e6, abs(iq_phasenoise));
xlabel('Time (\mus)'); ylabel('Magnitude');
title('With Phase Noise (-60 dBc/Hz @ 10kHz)');
xlim([0 60]);

%% Example 5: Low SNR Scenario
fprintf('Example 5: Low SNR environment\n');

pdw5 = table();
pdw5.toa = [10e-6];
pdw5.frequency = [0];
pdw5.type = {'response'};
pdw5.mode = {'3A'};
pdw5.code = [7777];  % Emergency code
pdw5.amplitude = [1];

snr_values = [30, 15, 5, 0];

figure('Name', 'Example 5: SNR Comparison');
for i = 1:length(snr_values)
    [iq_snr, t5] = generate_mode3ac_iq(pdw5, sample_rate, 'SNR_dB', snr_values(i), 'Seed', 123);
    
    subplot(length(snr_values), 1, i);
    plot(t5*1e6, real(iq_snr), 'b');
    xlabel('Time (\mus)'); ylabel('Amplitude');
    title(sprintf('Mode 3/A Response (Code 7777) - SNR = %d dB', snr_values(i)));
    xlim([5 40]);
end

%% Example 6: Pulse Shape Comparison
fprintf('Example 6: Pulse shape comparison\n');

pdw6 = table();
pdw6.toa = [0];
pdw6.frequency = [0];
pdw6.type = {'interrogate'};
pdw6.mode = {'3A'};
pdw6.code = [0];
pdw6.amplitude = [1];

shapes = {'rectangular', 'gaussian', 'raised_cosine'};

figure('Name', 'Example 6: Pulse Shapes');
for i = 1:length(shapes)
    [iq_shape, t6] = generate_mode3ac_iq(pdw6, sample_rate, 'SNR_dB', 40, ...
        'PulseShape', shapes{i}, 'RiseTime', 0.15e-6);
    
    subplot(length(shapes), 1, i);
    plot(t6*1e6, abs(iq_shape), 'LineWidth', 1.5);
    xlabel('Time (\mus)'); ylabel('Magnitude');
    title(sprintf('Mode 3/A Interrogation - %s pulse', shapes{i}));
    xlim([-1 12]);
    grid on;
end

%% Example 7: Frequency Spectrum Analysis
fprintf('Example 7: Frequency spectrum analysis\n');

pdw7 = table();
pdw7.toa = [0; 30e-6];
pdw7.frequency = [0; 2e6];  % Second signal offset by 2 MHz
pdw7.type = {'response'; 'response'};
pdw7.mode = {'3A'; '3A'};
pdw7.code = [1234; 5678];
pdw7.amplitude = [1; 0.7];

[iq7, t7] = generate_mode3ac_iq(pdw7, sample_rate, 'SNR_dB', 25);

figure('Name', 'Example 7: Spectrum Analysis');
subplot(2,1,1);
plot(t7*1e6, abs(iq7));
xlabel('Time (\mus)'); ylabel('Magnitude');
title('Two Mode 3/A Responses (0 Hz and +2 MHz offset)');

subplot(2,1,2);
N = length(iq7);
f = (-N/2:N/2-1) * sample_rate / N / 1e6;
spectrum = fftshift(abs(fft(iq7)));
plot(f, 20*log10(spectrum/max(spectrum)));
xlabel('Frequency (MHz)'); ylabel('Power (dB)');
title('Frequency Spectrum');
xlim([-10 10]);
grid on;

%% Summary
fprintf('\nDemo complete. Generated %d figures showing various scenarios.\n', 7);
fprintf('Key features demonstrated:\n');
fprintf('  - Mode 3/A and Mode C interrogations\n');
fprintf('  - Mode 3/A responses with octal codes\n');
fprintf('  - Mode C responses with altitude encoding\n');
fprintf('  - Multiple frequency offsets\n');
fprintf('  - Multipath and phase noise effects\n');
fprintf('  - Various SNR levels\n');
fprintf('  - Different pulse shapes\n');
