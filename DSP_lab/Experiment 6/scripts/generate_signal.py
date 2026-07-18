import yaml
import math
import os

def generate_signal():
    with open('configs/config.yaml', 'r') as f:
        config = yaml.safe_load(f)

    N = config['fft_size']
    int_bits = config['integer_bits']
    frac_bits = config['fraction_bits']
    
    total_bits = 1 + int_bits + frac_bits
    scale_factor = 2 ** frac_bits
    bit_mask = (1 << total_bits) - 1
    
    hex_chars = math.ceil((2 * total_bits) / 4)
    os.makedirs('data', exist_ok=True)
    num_frames = 3

    with open('data/signal.dat', 'w') as f:
        for frame in range(num_frames):
            for n in range(N):
                real_val = 0.0
                imag_val = 0.0 
                
                # Frame 0: Pure Sine Wave (Spike at Bin 2)
                if frame == 0:
                    real_val = 0.5 * math.cos(2 * math.pi * 2 * (n / N))
                
                # Frame 1: DC Signal (Spike at Bin 0)
                elif frame == 1:
                    real_val = 0.5
                
                # Frame 2: Impulse (Flat line across all Bins)
                elif frame == 2:
                    if n == 0:
                        real_val = 0.5
                    else:
                        real_val = 0.0
                
                # Convert to fixed-point integer
                r_fixed = int(round(real_val * scale_factor)) & bit_mask
                i_fixed = int(round(imag_val * scale_factor)) & bit_mask
                
                # Pack {Imaginary, Real}
                packed = (i_fixed << total_bits) | r_fixed
                f.write(f"{packed:0{hex_chars}X}\n")
                
    print(f"Generated {N * num_frames} continuous samples in data/signal.dat")

if __name__ == "__main__":
    generate_signal()