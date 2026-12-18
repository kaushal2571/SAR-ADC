clc;
clear;
close all;

% 10-bit CDAC
N = 10;
Vref = 1;

% Unit capacitor
C = 1;  % Normalized capacitance

% Binary weighted capacitor array
C_array = zeros(1,N);

for k = 1:N
    C_array(k) = 2^(N-k)*C;
end

% Dummy capacitor
C_dummy = C;

% Total capacitance
C_total = sum(C_array) + C_dummy;

fprintf("Capacitor weights:\n");

for k = 1:N
    fprintf("Bit %d: %.0f C\n", N-k, C_array(k));
end

fprintf("Dummy capacitor: %.0f C\n", C_dummy);
fprintf("Total capacitance: %.0f C\n", C_total);

% Test different digital codes
D = [0 256 512 768 1023];

fprintf("\nCDAC output voltages:\n");

for i = 1:length(D)

    Vdac = (D(i)/2^N)*Vref;

    fprintf("Code = %4d, Voltage = %.6f V\n", ...
             D(i), Vdac);
end


