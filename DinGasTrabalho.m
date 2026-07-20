% Gas Dynamics
% Alexandre Lopes & Hernâni Máquina
% Analytical Calculations of the Shock Tube

clear; clc; close all;

% Initial Conditions
gama = 1.4;
R = 287;

% Region 1 
P1 = 6894.76; T1 = 231.11; rho1 = 0.1039;
a1 = sqrt(gama * R * T1); 

% Region 4
P4 = 68947.6; T4 = 288.89; rho4 = 0.8316;
a4 = sqrt(gama * R * T4); 
t = 2.11725e-4;

% Pressures
P41 = P4 / P1;
shock_eq = @(P21) P21 * (1 - ((gama-1)*(a1/a4)*(P21-1)) / ...
    sqrt(2*gama*(2*gama + (gama+1)*(P21-1))))^(-2*gama/(gama-1)) - P41;
P21 = fzero(shock_eq, 3.0); 

% Final States
P2 = P21 * P1; P3 = P2;
T2 = T1 * P21 * (((gama+1)/(gama-1)) + P21) / (1 + ((gama+1)/(gama-1))*P21);
rho2 = rho1 * (1 + ((gama+1)/(gama-1))*P21) / (((gama+1)/(gama-1)) + P21);
u2 = a1 * (P21 - 1) / gama * sqrt((2*gama/(gama+1)) / (P21 + (gama-1)/(gama+1)));
a2 = sqrt(gama * R * T2);

u3 = u2;
T3 = T4 * (P3/P4)^((gama-1)/gama);
rho3 = rho4 * (P3/P4)^(1/gama);
a3 = sqrt(gama * R * T3);

% Wave Speeds
W = a1 * sqrt((gama-1)/(2*gama) + ((gama+1)/(2*gama))*P21); 
Ucp = u2; 
Vtail = u3 - a3; 
Vhead = -a4; 

% Spatial Grid
x_min = -0.15; x_max = 0.15; N = 1000;
x = linspace(x_min, x_max, N);

P = zeros(1, N); rho = zeros(1, N);
T = zeros(1, N); u = zeros(1, N);
Mach = zeros(1, N);

% Spatial Distribution
for i = 1:N
    if x(i) < Vhead * t
        P(i) = P4; rho(i) = rho4; T(i) = T4; u(i) = 0; Mach(i) = 0;
        
    elseif x(i) >= Vhead * t && x(i) < Vtail * t
        u_fan = 2/(gama+1) * (a4 + x(i)/t);
        a_fan = a4 - (gama-1)/2 * u_fan;
        T_fan = T4 * (a_fan/a4)^2;
        P(i) = P4 * (T_fan/T4)^(gama/(gama-1));
        rho(i) = rho4 * (T_fan/T4)^(1/(gama-1));
        T(i) = T_fan; u(i) = u_fan;
        Mach(i) = u_fan / a_fan;
        
    elseif x(i) >= Vtail * t && x(i) < Ucp * t
        P(i) = P3; rho(i) = rho3; T(i) = T3; u(i) = u3; Mach(i) = u3 / a3;
        
    elseif x(i) >= Ucp * t && x(i) < W * t
        P(i) = P2; rho(i) = rho2; T(i) = T2; u(i) = u2; Mach(i) = u2 / a2;
        
    elseif x(i) >= W * t
        P(i) = P1; rho(i) = rho1; T(i) = T1; u(i) = 0; Mach(i) = 0;
    end
end

figure('Name', 'Shock Tube - Results', 'Position', [100, 50, 1000, 800]);

% Gráfico 1: Pressão
subplot(2,3,1);
plot(x, P / 1000, 'LineWidth', 2, 'Color', [0 0.4470 0.7410]);
title('Pressure'); xlabel('x (m)'); ylabel('p (kPa)');
xlim([-0.1 0.15]); ylim([0 75]); grid on;

% Gráfico 2: Densidade
subplot(2,3,2);
plot(x, rho, 'LineWidth', 2, 'Color', [0.8500 0.3250 0.0980]);
title('Density'); xlabel('x (m)'); ylabel('\rho (kg/m^3)');
xlim([-0.1 0.15]); ylim([0 1.1]); grid on;

% Gráfico 3: Mach
subplot(2,3,3);
plot(x, Mach, 'LineWidth', 2, 'Color', [0.4660 0.6740 0.1880]);
title('Mach Number'); xlabel('x (m)'); ylabel('M');
xlim([-0.1 0.15]); ylim([-0.1 1.2]); grid on;

% Gráfico 4: Temperatura
subplot(2,3,4);
plot(x, T, 'LineWidth', 2, 'Color', [0.9290 0.6940 0.1250]);
title('Temperature'); xlabel('x (m)'); ylabel('T (K)');
xlim([-0.1 0.15]); ylim([180 350]); grid on;

% Gráfico 5: Speed
subplot(2,3,5);
plot(x, u, 'LineWidth', 2, 'Color', [0.4940 0.1840 0.5560]);
title('Speed'); xlabel('x (m)'); ylabel('u (m/s)');
xlim([-0.1 0.15]); ylim([-20 300]); grid on;

sgtitle(sprintf('Analytical Solution (t = %g s)', t));