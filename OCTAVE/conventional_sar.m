
clc;
clear;
close all;

% Conventional 10-bit SAR ADC
N = 10;
Vref = 1.0;
Vin = 0.6;

% Initialize digital output
D = 0;

% Successive approximation
for k = N-1:-1:0

    % Try setting the current bit
    D_trial = D + 2^k;

    % DAC output voltage
    Vdac = (D_trial / 2^N) * Vref;

    % Comparator decision
    if Vin >= Vdac
        D = D_trial;
    end

    fprintf("Bit %d: Trial DAC = %.9f V, Code = %d\n", ...
             k, Vdac, D);
end

% Final output
fprintf("\nFinal decimal output = %d\n", D);
fprintf("Final binary output = %s\n", dec2bin(D,N));

% Reconstructed voltage
Vout = (D / 2^N) * Vref;

fprintf("Reconstructed voltage = %.9f V\n", Vout);
fprintf("Quantization error = %.9f V\n", Vin - Vout);

