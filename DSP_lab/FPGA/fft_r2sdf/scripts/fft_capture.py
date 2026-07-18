import csv
import numpy as np
import matplotlib.pyplot as plt

real_data, imag_data = [], []

# 1. Robust CSV Parsing for Quartus Signal Tap
with open("data/fft_capture.csv", "r") as f:
    reader = csv.reader(f)
    real_idx, imag_idx = -1, -1
    
    for row in reader:
        if not row:
            continue
            
        # Step A: Identify the data header row
        if "time unit:" in row[0].lower() or "time" in row[0].lower():
            for i, col in enumerate(row):
                col_clean = col.strip().lower()
                # Find the Real Bus (looks for 'real' and the bus brackets '..')
                if 'real' in col_clean and '..' in col_clean:
                    real_idx = i
                # Find the Imag Bus (matches your 'fft_imag' alias)
                elif col_clean == 'fft_imag':
                    imag_idx = i
            continue
            
        # Step B: Extract data, ignoring Quartus 'X' states
        if real_idx != -1 and imag_idx != -1:
            try:
                r_val = row[real_idx].strip()
                i_val = row[imag_idx].strip()
                
                # Skip the undefined hardware startup cycles
                if r_val == 'X' or i_val == 'X' or not r_val or not i_val:
                    continue
                    
                real_data.append(float(r_val))
                imag_data.append(float(i_val))
            except (IndexError, ValueError):
                pass

# 2. Slice exactly one 8-point frame (Bin 0 to Bin 7)
real_frame = np.array(real_data[:8])
imag_frame = np.array(imag_data[:8])

# 3. Calculate Complex Magnitude: sqrt(Re^2 + Im^2)
magnitude = np.sqrt(real_frame**2 + imag_frame**2)

# 4. Plot the isolated frame
plt.figure(figsize=(9, 5))
plt.stem(range(8), magnitude, basefmt=" ")
plt.title("Hardware FFT Output Spectrum")
plt.xlabel("Frequency Bin (0-7)")
plt.ylabel("Magnitude")
plt.xticks(range(8))
plt.grid(True, linestyle='--', alpha=0.6)

# Optional: Add data labels to the top of the stems for easy reading
for i, val in enumerate(magnitude):
    plt.text(i, val + (max(magnitude)*0.02), f"{val:.0f}", ha='center', va='bottom', fontsize=9)

plt.tight_layout()
plt.show()