import numpy as np

# --- Signal Parameters ---
f_sample = 10000     # 10 kHz sampling frequency
f_pass   = 900       # 900 Hz carrier
f_stop   = 2000      # 2000 Hz noise
num_samples = 1000   # Depth of the ROM

# --- Fixed-Point Parameters ---
fraction_bits = 14
total_bits = 17

# --- Generate Time Vector ---
t = np.arange(num_samples) / f_sample

# --- Generate Mixed Signal ---
# Scaling by 0.5 prevents the sum from exceeding an amplitude of 1.0
signal_pass = 0.5 * np.sin(2 * np.pi * f_pass * t)
signal_stop = 0.5 * np.sin(2 * np.pi * f_stop * t)
mixed_signal = signal_pass + signal_stop

# --- Quantize to Q2.14 Fixed-Point ---
quantized_signal = np.round(mixed_signal * (2**fraction_bits)).astype(int)

# --- Generate .mif File ---
output_file = "data/signal_mixed.mif"

with open(output_file, "w") as f:
    f.write(f"DEPTH = {num_samples};\n")
    f.write(f"WIDTH = {total_bits};\n")
    f.write("ADDRESS_RADIX = DEC;\n")
    f.write("DATA_RADIX = HEX;\n\n")
    f.write("CONTENT BEGIN\n")
    
    for i, val in enumerate(quantized_signal):
        # Handle 17-bit two's complement for negative numbers
        if val < 0:
            val = (1 << total_bits) + val
            
        hex_val = f"{(val & 0x1FFFF):05X}"
        f.write(f"    {i} : {hex_val};\n")
        
    f.write("END;\n")

print(f"Successfully generated {output_file}")