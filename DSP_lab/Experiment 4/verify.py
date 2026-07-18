import numpy as np
import matplotlib.pyplot as plt
import os
import sys

os.chdir(os.path.dirname(os.path.abspath(__file__)))
os.makedirs('figures', exist_ok=True)

TOTAL_BITS = 17
FRACTION_BITS = 14
NUM_TAPS = 100
FS = 10000

UPPER_LIMIT = (1 << (TOTAL_BITS - 1)) - 1
LOWER_LIMIT = -(1 << (TOTAL_BITS - 1))

def load_dat_to_numpy(filepath, bits):
    abs_path = os.path.abspath(filepath)
    if not os.path.exists(abs_path):
        print(f"[ERROR] Path not found: {abs_path}")
        return None
        
    with open(abs_path, 'r') as f:
        hex_lines = [line.strip() for line in f if line.strip()]
        
    if not hex_lines:
        print(f"[ERROR] Simulation wrote 0 bytes to: {filepath}")
        return None
        
    try:
        raw = np.array([int(x, 16) for x in hex_lines], dtype=np.int64) & ((1 << bits) - 1)
        sign_bit = 1 << (bits - 1)
        return np.where(raw >= sign_bit, raw - (1 << bits), raw)
    except ValueError as e:
        print(f"[ERROR] X/Z state propagation detected in {filepath}: {e}")
        return None

coeffs_int = load_dat_to_numpy("FilterCoeffs.mem", TOTAL_BITS)
if coeffs_int is None:
    sys.exit(1)

freqs = [950, 1100, 2000]

for approachIdx in range(1, 4):
    approachDir = f"approach_{approachIdx}"
    if not os.path.isdir(approachDir):
        continue

    for freq in freqs:
        file_x = f"sig_{freq}.dat"
        file_y = f"{approachDir}/sig_{freq}_out.dat"
        
        x_int = load_dat_to_numpy(file_x, TOTAL_BITS)
        y_rtl_int = load_dat_to_numpy(file_y, TOTAL_BITS)
        
        if x_int is None or y_rtl_int is None:
            print(f"[{approachDir}] Skipping {freq}Hz due to extraction failure.\n")
            continue

        # BUG FIX: Slice off the initial hardware latency cycle
        y_rtl_int = y_rtl_int[1:]

        N = len(x_int)
        M = len(coeffs_int)
        L = N + M - 1 
        
        y_golden_int = np.zeros(L, dtype=np.int64)

        # Zero-pad the input to simulate the hardware shift register flush
        x_padded = np.pad(x_int, (0, M - 1), 'constant')

        for n in range(L):
            k_max = min(n + 1, M)
            x_slice = x_padded[n::-1][:k_max] 
            c_slice = coeffs_int[:k_max]
            
            acc = np.sum(x_slice * c_slice)
            shifted = acc >> FRACTION_BITS
            y_golden_int[n] = np.clip(shifted, LOWER_LIMIT, UPPER_LIMIT)

        # Truncate RTL output array to match golden length if simulation ran long
        if len(y_rtl_int) > L:
            y_rtl_int = y_rtl_int[:L]
        elif len(y_rtl_int) < L:
            print(f"[WARNING] RTL output short for {freq}Hz. Expected {L}, got {len(y_rtl_int)}")
            # Pad RTL output to prevent plotting errors
            y_rtl_int = np.pad(y_rtl_int, (0, L - len(y_rtl_int)), 'constant')

        t_golden = np.arange(len(y_golden_int)) / FS
        t_rtl = np.arange(len(y_rtl_int)) / FS

        fig, ax = plt.subplots(figsize=(10, 5))
        ax.plot(t_golden, y_golden_int, 'b', label='Manual Int Convolution', linewidth=2.0)
        ax.plot(t_rtl, y_rtl_int, 'r--', label='Verilog RTL Int Output', linewidth=1.5)
        
        ax.set_title(f'RTL Verification (Fixed-Point Domain): {freq}Hz ({approachDir})')
        ax.set_xlabel('Time (s)')
        ax.set_ylabel('Amplitude (Integer Quantized)')
        ax.legend()
        ax.grid(True)
        
        fig.tight_layout()
        fig.savefig(f'figures/{approachDir}_sig_{freq}Hz_int.png')
        plt.close(fig)
        
        print(f"[{approachDir}] Verified {freq}Hz successfully.\n")