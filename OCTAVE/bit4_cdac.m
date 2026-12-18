clc;
clear;

close all;

N=4;
Vref = 1;
C_arry =[8 4 2 1];
C_dummy =1;
C_total=sum(C_arry)+C_dummy;
fprintf("Total cpacitance = %.0f C\n",C_total);
D=0:15;
Vdac = zeros(1,length(D));
for i= 1:length(D)
  Vdac(i)=(D(i)/2^N)*Vref;

  fprintf("code=%2d,DAC voltage= %.4f V\n",D(i),Vdac(i));

end
figure;
stairs (D,Vdac, 'Linewidth', 2);
xlabel("Digital Input Code");
ylabel("DAC Output Voltage (V)");
title ("4-bit CDAC Output ");

