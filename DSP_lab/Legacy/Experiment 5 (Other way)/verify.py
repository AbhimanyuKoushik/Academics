import matplotlib.pyplot as plt
import os

os.makedirs('figures', exist_ok=True)

totalBits = 17
fractionalBits = 14
num_taps = 100
sampling_freq = 10000

def hex_to_signed(hex_str, bits):
    val = int(hex_str.strip(), 16)
    if val >= (1 << (bits - 1)):
        val -= (1 << bits)
    return val

def load_dat_file(filepath, bits):
    data = []
    try:
        with open(filepath, 'r') as f:
            for line in f:
                if line.strip():
                    data.append(hex_to_signed(line, bits))
        return data
    except FileNotFoundError:
        return None

coeffs_int = load_dat_file("FilterCoeffs.mem", totalBits)
if coeffs_int is None:
    exit()

upper_limit = (1 << (totalBits - 1)) - 1
lower_limit = -(1 << (totalBits - 1))

freqs = [950, 1100, 2000]

for approachIdx in range(1, 4):
    approachDir = f"approach_{approachIdx}"
    
    if not os.path.isdir(approachDir):
        continue

    for freq in freqs:
        x_int = load_dat_file(f"sig_{freq}.dat", totalBits)
        y_rtl_int = load_dat_file(f"{approachDir}/sig_{freq}_out.dat", totalBits)
        
        if not x_int or not y_rtl_int:
            continue
            
        N = len(x_int)
        M = len(coeffs_int)
        
        # 1. Manual Bit-True Convolution (O(N*M))
        y_golden_int = []
        for n in range(N):
            acc = 0
            for k in range(M):
                if n - k >= 0:
                    acc += x_int[n - k] * coeffs_int[k]
            
            shifted = acc >> fractionalBits
            
            if shifted > upper_limit:
                shifted = upper_limit
            elif shifted < lower_limit:
                shifted = lower_limit
                
            y_golden_int.append(shifted)

        # 2. Convert both arrays to float directly (NO ALIGNMENT)
        y_golden_float = [val / (2.0 ** fractionalBits) for val in y_golden_int]
        y_rtl_float_raw = [val / (2.0 ** fractionalBits) for val in y_rtl_int]
        
        t_golden = [i / sampling_freq for i in range(len(y_golden_float))]
        t_rtl = [i / sampling_freq for i in range(len(y_rtl_float_raw))]

        # 3. Plotting Raw Unshifted Hardware Output
        fig, ax = plt.subplots(figsize=(12, 6))
        
        ax.plot(t_golden, y_golden_float, 'b', label='Python Bit-True Baseline (t=0)', linewidth=2.000)
        ax.plot(t_rtl, y_rtl_float_raw, 'r--', label='Verilog RTL Output (Raw)', linewidth=1.500)
        
        ax.set_title(f'Hardware Verification: {freq}Hz Signal ({approachDir})')
        ax.set_xlabel('Time (s)')
        ax.set_ylabel('Amplitude')
        ax.legend()
        ax.grid(True)
        
        # Removed xlim restriction so you can see the entire waveform
        fig.tight_layout()
        savePath = f'figures/{approachDir}_sig_{freq}Hz.png'
        fig.savefig(savePath)
        plt.close(fig)
        
        print(f"[{approachDir}] {freq}Hz raw comparison generated: {savePath}")