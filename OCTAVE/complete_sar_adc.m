
clc;
clear;
close all;

% 10-bit SAR ADC

N = 10;
Vref = 1.0;
Vin = 0.6;

% Initialize digital output
D = 0;

% SAR conversion process
fprintf("SAR ADC Conversion Started\n\n");

for k = N-1:-1:0

    % Set the current trial bit
    D_trial = D + 2^k;

    % CDAC generates trial voltage
    Vdac = (D_trial / 2^N) * Vref;

    % Comparator decision
    if Vin >= Vdac

        D = D_trial;
        decision = "Accepted";

    else

        decision = "Rejected";

    end

    % Display conversion process
    fprintf("Bit %d | Trial Voltage = %.6f V | %s\n", ...
             k, Vdac, decision);

end

% Final digital output
fprintf("\nFinal ADC Output:\n");

fprintf("Decimal Code = %d\n", D);

fprintf("Binary Code = %s\n", dec2bin(D,N));

% Reconstructed analog voltage
Vout = (D / 2^N) * Vref;

fprintf("Input Voltage = %.6f V\n", Vin);
fprintf("Output Voltage = %.6f V\n", Vout);

% Quantization error
Error = Vin - Vout;

fprintf("Quantization Error = %.9f V\n", Error);

