import numpy as np
import os

# --- Specifications ---
num_points = 8
num_frames = 4
total_samples = num_points * num_frames # 32 samples to match existing ROM depth

integer_bits = 6
fraction_bits = 4
total_bits = integer_bits + fraction_bits + 1  # 11 bits
wrap_value = 2**total_bits
A = 0.1 * (2**fraction_bits) # Amplitude 160

# --- Base 8-point sequences ---
dc_base = np.array([A, A, A, A, A, A, A, A])
nyquist_base = np.array([A, -A, A, -A, A, -A, A, -A])

n = np.arange(num_points)
sine_base = A * np.cos(2 * np.pi * 1 * n / num_points) # 1 cycle per 8 samples

# Repeat sequences 4 times to fill the 32-word ROM
signals = {
    "dc.mif": np.tile(dc_base, num_frames),
    "sine.mif": np.tile(sine_base, num_frames),
    "nyquist.mif": np.tile(nyquist_base, num_frames)
}

os.makedirs("data", exist_ok=True)

for filename, data in signals.items():
    data_q = np.round(data).astype(int)
    data_hex = np.where(data_q < 0, data_q + wrap_value, data_q)
    
    filepath = os.path.join("data", filename)
    with open(filepath, "w") as f:
        f.write(f"WIDTH={total_bits};\nDEPTH={total_samples};\nADDRESS_RADIX=UNS;\nDATA_RADIX=HEX;\nCONTENT BEGIN\n")
        for i in range(total_samples):
            f.write(f"\t{i} : {(data_hex[i] & 0x7FF):03x};\n")
        f.write("END;\n")
    print(f"Generated {filepath}")