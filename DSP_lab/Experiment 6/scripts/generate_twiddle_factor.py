import yaml
import math

def generate_twiddle_mem(yaml_file, output_file):
    # 1. Load configuration
    f = open(yaml_file, 'r')
    config = yaml.safe_load(f)
        
    N = config['fft_size']
    int_bits = config['integer_bits']
    frac_bits = config['fraction_bits']
    
    # Calculate total bit width (1 sign bit + integer bits + fraction bits)
    total_bits = 1 + int_bits + frac_bits
    scale_factor = 2 ** frac_bits
    bit_mask = (1 << total_bits) - 1
    
    # Calculate how many hex characters are needed for the combined 2-word string
    hex_chars = math.ceil((2 * total_bits) / 4)

    with open(output_file, 'w') as f:
        f.write(f"// Twiddle Factors for N={N}, Format: Q{int_bits}.{frac_bits}\n")
        f.write(f"// Layout: {{Imaginary[{total_bits-1}:0], Real[{total_bits-1}:0]}}\n\n")
        
        # 2. Compute W_N^k for k = 0 to (N/2 - 1)
        for k in range(N // 2):
            # Mathematical definition: e^(-j * 2*pi*k / N) = cos() - j*sin()
            real_val = math.cos(2 * math.pi * k / N)
            imag_val = -math.sin(2 * math.pi * k / N)
            
            # 3. Convert to fixed-point integer representation
            real_fixed = int(round(real_val * scale_factor))
            imag_fixed = int(round(imag_val * scale_factor))
            
            # 4. Apply Two's Complement for negative numbers using bitwise AND
            real_bin = real_fixed & bit_mask
            imag_bin = imag_fixed & bit_mask
            
            # 5. Pack data: Imaginary in the upper bits, Real in the lower bits
            packed_data = (imag_bin << total_bits) | real_bin
            
            # 6. Write as zero-padded Hexadecimal
            f.write(f"{packed_data:0{hex_chars}X}\n")

    print(f"Successfully generated {output_file} with {N//2} entries.")

generate_twiddle_mem('configs/config.yaml', 'data/twiddle_factors.mem')