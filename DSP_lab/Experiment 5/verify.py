import numpy as np
import matplotlib.pyplot as plt
import os

output_figures_dir = 'figures'
os.makedirs(output_figures_dir, exist_ok=True)

SAMPLING_FREQUENCY = 10000
FRACTION_BITS = 14
INTEGER_BITS = 2
TOTAL_BITS_RTL = 17 

MAX_VAL = (1 << (TOTAL_BITS_RTL - 1)) - 1
MIN_VAL = -(1 << (TOTAL_BITS_RTL - 1))


def load_hex_to_numpy(filepath, num_bits):
    bit_mask = (1 << num_bits) - 1
    sign_bit = 1 << (num_bits - 1)
    
    f = open(filepath, 'r')
    hex_strings = [line.strip() for line in f if line.strip()]
    
    raw = np.array([int(val, 16) for val in hex_strings], dtype=np.int64) & bit_mask
    return np.where(raw >= sign_bit, raw - (1 << num_bits), raw)

def load_decimal_to_numpy(filepath):
    return np.loadtxt(filepath, dtype=np.int64)

filter_coefficients = load_hex_to_numpy("FilterCoeffs.mem", TOTAL_BITS_RTL)
test_frequencies = [950, 1100, 2000]

for approach_idx in range(1, 5):
    approach_dir = f"approach_{approach_idx}"
    print(f"\n--- Verifying {approach_dir} ---")

    for freq in test_frequencies:
        if approach_idx == 4:
            input_file = f"sig_{freq}.dat"
            output_file = f"approach_4/fir_ip_core_sim/fir_output_{freq}.txt"
            
            input_signal = load_hex_to_numpy(input_file, TOTAL_BITS_RTL)
            hw_output = load_decimal_to_numpy(output_file)
        else:
            input_file = f"sig_{freq}.dat"
            output_file = f"{approach_dir}/sig_{freq}_out.dat"
            
            input_signal = load_hex_to_numpy(input_file, TOTAL_BITS_RTL)
            hw_output = load_hex_to_numpy(output_file, TOTAL_BITS_RTL)

        num_input = len(input_signal)
        num_taps = len(filter_coefficients)
        
        conv_length = num_input + num_taps - 1
        ref_conv = np.zeros(conv_length, dtype=np.int64)
        
        for i in range(num_input):
            for j in range(num_taps):
                ref_conv[i + j] += input_signal[i] * filter_coefficients[j]
        
        expected_output = np.clip(ref_conv >> FRACTION_BITS, MIN_VAL, MAX_VAL)

        t_ref = np.arange(len(expected_output)) / SAMPLING_FREQUENCY
        t_hw  = np.arange(len(hw_output)) / SAMPLING_FREQUENCY

        fig, ax = plt.subplots(figsize=(10, 4))
        ax.plot(t_ref, expected_output, 'b', label='Python Golden Model', alpha=0.7)
        ax.plot(t_hw, hw_output, 'r--', label='Hardware RTL/IP Output', alpha=0.8)
        
        ax.set_title(f"Frequency: {freq}Hz | {approach_dir}")
        ax.set_xlabel("Time (s)")
        ax.set_ylabel("Amplitude (Quantized)")
        ax.legend(loc='upper right')
        ax.grid(True, linestyle=':', alpha=0.6)
        
        save_path = os.path.join(output_figures_dir, f"{approach_dir}_{freq}Hz_verify.png")
        plt.tight_layout()
        plt.savefig(save_path)
        plt.close(fig)
        
        print(f"  [Success] {freq}Hz: Figure saved to {save_path}")

print("\nVerification Complete. Check the 'figures' directory for results.")
