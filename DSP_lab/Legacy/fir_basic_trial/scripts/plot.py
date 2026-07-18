import matplotlib.pyplot as plt
import numpy as np

# --- Configuration ---
csv_file = "data/captured_waves.csv"
fraction_bits = 14
total_bits = 17

def binary_to_signed_decimal(bin_str, bits):
    """Converts a two's complement binary string to a signed integer."""
    val = int(bin_str, 2)
    if val & (1 << (bits - 1)):  # If sign bit is set
        val -= (1 << bits)
    return val

time_data = []
input_data = []
output_data = []

# --- Custom CSV Parser ---
with open(csv_file, 'r') as f:
    lines = f.readlines()

data_started = False
header_indices = {}

for line in lines:
    line = line.strip()
    if not line:
        continue
        
    # Detect the start of the actual data
    if line.startswith("time unit"):
        data_started = True
        headers = [h.strip() for h in line.split(',')]
        header_indices['time'] = 0
        header_indices['in'] = headers.index('test_signal')
        header_indices['out'] = headers.index('output_signal')
        continue
        
    if data_started:
        cols = [c.strip() for c in line.split(',')]
        
        # Skip incomplete rows
        if len(cols) <= header_indices['out']:
            continue
            
        t_str = cols[header_indices['time']]
        in_str = cols[header_indices['in']]
        out_str = cols[header_indices['out']]
        
        # Skip the initial uninitialized (X) states
        if 'X' in in_str or 'X' in out_str:
            continue
            
        # Parse Time
        time_data.append(int(t_str))
        
        # Parse and scale fixed-point binary back to floating point amplitude (-1.0 to 1.0)
        in_val = binary_to_signed_decimal(in_str, total_bits) / (2**fraction_bits)
        out_val = binary_to_signed_decimal(out_str, total_bits) / (2**fraction_bits)
        
        input_data.append(in_val)
        output_data.append(out_val)

# --- Visualization ---
plt.figure(figsize=(12, 6))

# Plot the noisy input
plt.plot(time_data, input_data, label="Input: 900Hz + 2000Hz (Mixed)", color='lightcoral', linewidth=1.5, alpha=0.8)

# Plot the clean output
plt.plot(time_data, output_data, label="Output: 900Hz (Filtered)", color='darkred', linewidth=2.5)

plt.title("Hardware FIR Filter Response (Q2.14 Fixed-Point)")
plt.xlabel("Time (ns)")
plt.ylabel("Amplitude")
plt.grid(True, linestyle='--', alpha=0.7)
plt.legend(loc="upper right")
plt.tight_layout()

plt.show()