# Oscillating Heat Pipe: Liquid Plug Through a Single U-Bend (MATLAB)

Models the driving force on one liquid slug as it travels through a single 180° bend of a serpentine oscillating (pulsating) heat pipe. Every bend in the serpentine is assumed identical, so one bend stands in for the whole device.

## Physics

An oscillating heat pipe moves heat by vapor bubbles and liquid plugs sloshing between a hot and a cold end. The plug moves because the vapor pressure behind it differs from the vapor pressure in front of it.

- **Wall temperature along the path.** Straight hot section, then a bend where the wall dips by `dT_bend` (a smooth parabolic dip that is zero at the edges and largest mid-bend), then straight again.
- **Vapor pressure.** The bubble on each side of the plug is assumed saturated at the local wall temperature, using the Clausius-Clapeyron relation
  `P(T) = Pref · exp(-(L/R)(1/T − 1/Tref))`.
- **Tangential acceleration** of the plug along arc length `s`:
  `a(s) = A·(P_back − P_front)/m − g·sin φ(s)`,
  where `φ` sweeps from 0 to π through the bend so gravity's component changes along the turn.

## Outputs

Four stacked plots against arc length: wall temperature, tube angle φ, front and back bubble pressures, and the pressure, gravity and total accelerations.

## How to run

Open `ohp_single_bend.m` in MATLAB and run it. No toolboxes are needed. Geometry (`buffer`, `Lbend`, `D`, `Lplug`), hot temperature `Thot` and the bend temperature dip `dT_bend` are set at the top.

Working fluid is water. Viscous drag and capillary forces are not yet included.

## Skills shown

Two-phase heat transfer, thermodynamics (Clausius-Clapeyron), 1-D dynamics along a curved path, MATLAB scripting and visualization.
