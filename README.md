# AHB2APB Bridge Design (Cleaned & Simulation Ready)

This repository contains a cleaned and simulation-ready Verilog implementation of an AHB-to-APB bridge.
The modules were reconstructed from the provided PDF and formatted/fixed for simulation in ModelSim/Questa.

Contents:
- src/: Verilog source modules (AHB slave, APB controller, Bridge top, AHB master tasks, APB interface model)
- tb/: Testbenches (AHB slave TB, APB controller TB, Bridge TB, top_tb for integration)

Simulation:
1. Open ModelSim/Questa or your simulator.
2. Add all files under src/ and tb/.
3. Run `vsim work.top_tb` (or your simulator's equivalent) to run the integration simulation.

Notes:
- The APB peripheral (APB_interface) returns pseudo-random read data when Penable && ~Pwrite.
- The AHB_Master is a procedural helper (contains tasks) used in top_tb to drive stimulus.
