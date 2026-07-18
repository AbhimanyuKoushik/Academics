import yaml
import os
import math
import numpy as np
import matplotlib.pyplot as plt

def to_signed(val, bits):
    """Converts an unsigned integer to a signed two's complement integer."""
    if val & (1 << (bits - 1)):
        return val - (1 << bits)
    return val

def read_hex_file(filename, total_bits):
    """Parses packed hex file into real and imaginary integer arrays."""
    mask = (1 << total_bits) - 1
    r_list, i_list = [], []
    with open(filename, 'r') as f:
        for line in f:
            val = int(line.strip(), 16)
            r = to_signed(val & mask, total_bits)
            i = to_signed((val >> total_bits) & mask, total_bits)
            r_list.append(r)
            i_list.append(i)
    return r_list, i_list

def bit_reverse(data, n_bits):
    """Reorders data array using bit-reversed indices."""
    N = len(data)
    out = [0] * N
    for i in range(N):
        rev = int(f"{i:0{n_bits}b}"[::-1], 2)
        out[rev] = data[i]
    return out

def simulate_fixed_point_fft(x_real, x_imag, num_stages, total_bits, frac_bits):
    """Simulates Radix-2 DIF FFT using hardware integer math constraints."""
    N = 1 << num_stages
    scale = 2 ** frac_bits
    
    # Precompute Twiddle factors identical to python generator
    W_r, W_i = [], []
    for k in range(N // 2):
        W_r.append(int(round(math.cos(2 * math.pi * k / N) * scale)))
        W_i.append(int(round(-math.sin(2 * math.pi * k / N) * scale)))
        
    Xr = x_real.copy()
    Xi = x_imag.copy()
    
    # Radix-2 DIF Stages
    for stage in range(num_stages):
        L = N // (2 ** stage)
        half_L = L // 2
        stride = N // L
        
        for start in range(0, N, L):
            for k in range(half_L):
                idx1 = start + k
                idx2 = start + k + half_L
                
                a_r, a_i = Xr[idx1], Xi[idx1]
                b_r, b_i = Xr[idx2], Xi[idx2]
                
                # Butterfly
                add_r = a_r + b_r
                add_i = a_i + b_i
                diff_r = a_r - b_r
                diff_i = a_i - b_i
                
                wr = W_r[k * stride]
                wi = W_i[k * stride]
                
                # Multiplier matching complex_mul.v algorithm
                M1 = wr * (diff_r + diff_i)
                M2 = diff_r * (wi - wr)
                M3 = diff_i * (wr + wi)
                
                mul_r = (M1 - M3) >> frac_bits
                mul_i = (M1 + M2) >> frac_bits
                
                Xr[idx1], Xi[idx1] = add_r, add_i
                Xr[idx2], Xi[idx2] = mul_r, mul_i
                
    # Bit Reversal
    Xr = bit_reverse(Xr, num_stages)
    Xi = bit_reverse(Xi, num_stages)
    
    return Xr, Xi

def verify_fft():
    with open('configs/config.yaml', 'r') as f:
        config = yaml.safe_load(f)

    N = config['fft_size']
    int_bits = config['integer_bits']
    frac_bits = config['fraction_bits']
    total_bits = 1 + int_bits + frac_bits
    num_stages = int(math.log2(N))

    # Read Files
    sig_r, sig_i = read_hex_file('data/signal.dat', total_bits)
    hw_r, hw_i = read_hex_file('data/result.dat', total_bits)

    os.makedirs('figures', exist_ok=True)
    num_frames = len(sig_r) // N

    for frame in range(num_frames):
        start = frame * N
        end = start + N
        
        # Simulate in Python
        py_r, py_i = simulate_fixed_point_fft(sig_r[start:end], sig_i[start:end], num_stages, total_bits, frac_bits)
        
        # Extract HW output for this frame
        h_r, h_i = hw_r[start:end], hw_i[start:end]
        
        # Calculate Magnitudes and Phases (converting integers back to floats for plotting)
        py_mag = [math.sqrt((r/(2**frac_bits))**2 + (i/(2**frac_bits))**2) for r, i in zip(py_r, py_i)]
        hw_mag = [math.sqrt((r/(2**frac_bits))**2 + (i/(2**frac_bits))**2) for r, i in zip(h_r, h_i)]
        
        py_phase = [math.atan2(i, r) for r, i in zip(py_r, py_i)]
        hw_phase = [math.atan2(i, r) for r, i in zip(h_r, h_i)]
        
        bins = np.arange(N)
        
        # Plotting
        fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12, 5))
        
        ax1.stem(bins, py_mag, linefmt='b-', markerfmt='bo', basefmt='k-', label='Python Sim')
        ax1.stem(bins, hw_mag, linefmt='r--', markerfmt='rx', basefmt='k-', label='Hardware')
        ax1.set_title(f'Magnitude - Frame {frame}')
        ax1.set_xlabel('Frequency Bin')
        ax1.set_ylabel('Magnitude')
        ax1.legend()
        
        ax2.stem(bins, py_phase, linefmt='b-', markerfmt='bo', basefmt='k-', label='Python Sim')
        ax2.stem(bins, hw_phase, linefmt='r--', markerfmt='rx', basefmt='k-', label='Hardware')
        ax2.set_title(f'Phase - Frame {frame}')
        ax2.set_xlabel('Frequency Bin')
        ax2.set_ylabel('Phase (Radians)')
        ax2.legend()
        
        plt.tight_layout()
        plt.savefig(f'figures/frame_{frame}.png')
        plt.close()
        
        print(f"Generated verification plot for Frame {frame}: figures/frame_{frame}.png")

if __name__ == "__main__":
    verify_fft()