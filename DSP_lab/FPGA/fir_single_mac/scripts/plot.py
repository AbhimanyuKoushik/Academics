import pandas as pd
import matplotlib.pyplot as plt
import os

# --- Configuration ---
script_dir = os.path.dirname(os.path.abspath(__file__))
csv_file = os.path.join(script_dir, '../data/captured_100k.csv')
fraction_bits = 14

# --- Parse Quartus CSV ---
# Find where the actual data table starts to skip the preamble
skip_rows = 0
with open(csv_file, 'r') as f:
    for i, line in enumerate(f):
        # Strictly match the start of the data block
        if line.startswith("time unit: ns"):
            skip_rows = i
            break

# Load data, skipping the "Groups:" section entirely
df = pd.read_csv(csv_file, skiprows=skip_rows)
df.columns = df.columns.str.strip()

# Find the exact signed decimal columns (ignoring the bit-level arrays)
col_in = [c for c in df.columns if 'input_signal' in c and '[' not in c][0]
col_out = [c for c in df.columns if 'output_signal' in c and '[' not in c][0]

# Convert to numeric. This turns the Quartus 'X' (uninitialized state) into NaN, which we drop.
in_data = pd.to_numeric(df[col_in], errors='coerce').dropna()
out_data = pd.to_numeric(df[col_out], errors='coerce').dropna()

# --- Reverse Q2.14 Quantization ---
in_float = in_data / (2**fraction_bits)
out_float = out_data / (2**fraction_bits)

# --- Visualization ---
plt.figure(figsize=(14, 6))

plt.plot(in_float.values, label="Input: Input Signal", color='lightcoral', alpha=0.8, linewidth=1.5)
plt.plot(out_float.values, label="Output: Filtered Signal", color='darkred', linewidth=2)

plt.title("Hardware FIR Filter Response")
plt.xlabel("Samples (Valid MAC Outputs)")
plt.ylabel("Amplitude")
plt.grid(True, linestyle='--', alpha=0.6)
plt.legend(loc="upper right")
plt.tight_layout()

# Zoom in to see the structure of the wave
plt.xlim(0, 500) 

plt.show()