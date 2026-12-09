%% Single 180-degree bend - full tangential acceleration along arc length s
% Models one U-turn: straight-in (hot) -> bend -> straight-out (cold).
% All other bends in the serpentine are assumed identical, so this one
% bend's result generalizes directly.
% =================================================================

clear; clc; close all;

%% ---------- Fluid (water) ----------
fluid.R       = 461.5;
fluid.L       = 2.257e6;
fluid.Tref    = 373.15;
fluid.Pref    = 101325;
fluid.rho_liq = 958;

%% ---------- Geometry ----------
buffer = 0.02;     % straight section on each side of the bend [m]
Lbend  = 0.01;     % arc length of the 180-degree bend [m]
Ltotal = 2*buffer + Lbend;

D     = 2e-3;
A     = pi*D^2/4;
Lplug = 15e-3;
m     = fluid.rho_liq*A*Lplug;
g     = 9.81;       % gravity [m/s^2]

%% ---------- Hot / cold plateau temperatures ----------
Thot  = 533.15;   % 260 C, entering the bend
dT_bend = 5;  % negative change in temperature at the star and end of the u-turn

%% ---------- Clausius-Clapeyron & pressure-driven acceleration ----------
Psat    = @(T) fluid.Pref .* exp( -(fluid.L./fluid.R) .* (1./T - 1./fluid.Tref) );
a_press = @(Pf, Pb) (A .* (Pb - Pf)) ./ m;

%% ---------- Arc length array through the bend ----------
s = linspace(0, Ltotal, 1000);

%% ---------- Wall temperature and bend angle along s ----------
Twall = arrayfun(@(si) bendWallTemp(si, buffer, Lbend, Thot, dT_bend), s);
phi   = arrayfun(@(si) bendAngle(si, buffer, Lbend), s);   % [rad], 0 -> pi across the bend

%% ---------- Front/back bubble temps and pressures ----------
sfront = min(s + Lplug/2, Ltotal);
sback  = max(s - Lplug/2, 0);

Tfront = arrayfun(@(si) bendWallTemp(si, buffer, Lbend, Thot, dT_bend), sfront);
Tback  = arrayfun(@(si) bendWallTemp(si, buffer, Lbend, Thot, dT_bend), sback);

Pfront = Psat(Tfront);
Pback  = Psat(Tback);

%% ---------- Full tangential acceleration: a = a_pressure - g*sin(phi(s)) ----------
a_pressure_term = a_press(Pfront, Pback);
a_gravity_term  = -g .* sin(phi);
a_total         = a_pressure_term + a_gravity_term;

%% ---------- Plots ----------
figure('Name', 'Single bend - full tangential acceleration');

subplot(4,1,1);
plot(s, Twall, 'm', 'LineWidth', 1.5);
ylabel('Wall T [K]'); title('Wall temperature through the bend'); grid on;

subplot(4,1,2);
plot(s, rad2deg(phi), 'c', 'LineWidth', 1.5);
ylabel('\phi [deg]'); title('Tube angle from horizontal, \phi(s)'); grid on;

subplot(4,1,3);
plot(s, Pback, 'r', s, Pfront, 'b', 'LineWidth', 1.5);
legend('P_{back}', 'P_{front}', 'Location', 'best');
ylabel('Pressure [Pa]'); title('Front/back bubble pressure'); grid on;

subplot(4,1,4);
plot(s, a_pressure_term, 'b:', 'LineWidth', 1.2); hold on;
plot(s, a_gravity_term, 'r:', 'LineWidth', 1.2);
plot(s, a_total, 'g', 'LineWidth', 1.8);
legend('a_{pressure}', 'a_{gravity}', 'a_{total}', 'Location', 'best');
xlabel('Arc length s [m]'); ylabel('Acceleration [m/s^2]');
title('Tangential acceleration through the bend'); grid on;

%% ================= Local functions =================

function T = bendWallTemp(s, buffer, Lbend, Thot, dT_bend)
    % 5 degrees cooler at the start and 5 degrees cooler at the end.
    if s <= buffer
        T = Thot;
    elseif s <= buffer + Lbend
        frac = (s - buffer) / Lbend;
        dip = dT_bend * 4*frac*(1-frac);   % 0 at both edges, max at the middle

        T = Thot - dip;
    else
        T = Thot;
    end
end

function phi = bendAngle(s, buffer, Lbend)
    % Tube angle from horizontal: 0 in straight sections, sweeps
    % 0 -> pi across the bend (fully vertical at the bend's midpoint).
    if s <= buffer
        phi = 0;
    elseif s <= buffer + Lbend
        frac = (s - buffer) / Lbend;
        phi = pi * frac;
    else
        phi = 0;   % horizontal again, now pointing the opposite way
    end
end
