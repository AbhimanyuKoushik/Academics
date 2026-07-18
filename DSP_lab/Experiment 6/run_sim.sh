#!/bin/bash

# Exit script immediately if any command fails
set -e

echo "=== 1. Setting up directories ==="
mkdir -p data sim figures

echo "=== 2. Running Python Generators ==="
python3 scripts/generate_twiddle_factor.py
python3 scripts/generate_signal.py

echo "=== 3. Compiling Verilog ==="
# Compiles all RTL files and the testbench into a single binary in the sim/ folder
iverilog -o sim/fft_sim.out rtl/*.v tb/tb_r2sdf.v

echo "=== 4. Running Simulation ==="
# Executes the compiled binary from the root directory so data/ paths resolve
vvp sim/fft_sim.out

echo "=== 5. Verifying & Plotting ==="
python3 scripts/verify_fft.py

echo "=== Pipeline Complete. Check figures/ for plots. ==="