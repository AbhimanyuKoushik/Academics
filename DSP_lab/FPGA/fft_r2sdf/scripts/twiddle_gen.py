import numpy as np
import os

# --- FFT Parameters ---
num_points = 8
max_stages = int(np.log2(num_points)) # 3 stages for 8-point

# --- Fixed-Point Parameters ---
integer_bits = 6
fraction_bits = 4
total_bits = integer_bits + fraction_bits + 1 # 11 bits per component
combined_bits = 2 * total_bits # 22 bits total

num_twiddles = num_points // 2

# --- Twiddle Factor Calculation ---
output_path = "src/rtl/twiddle_rom.v"
os.makedirs(os.path.dirname(output_path), exist_ok=True)

with open(output_path, "w") as f:
    f.write(f"// Auto-generated Twiddle Factors ROM for {num_points}-point FFT\n")
    f.write(f"// Format: Q{integer_bits}.{fraction_bits} ({total_bits} bits per component)\n\n")
    
    # Address width is MAX_STAGES - 1
    addr_width = max_stages - 1
    
    f.write("module twiddle_rom (\n")
    f.write(f"    input  wire [{addr_width-1}:0] addr,\n")
    f.write(f"    output reg signed [{combined_bits-1}:0] twiddle_out\n")
    f.write(");\n\n")
    f.write("    always @(*) begin\n")
    f.write("        case(addr)\n")
    
    for k in range(num_twiddles):
        # Calculate W_N^k = e^(-j * 2pi * k / N)
        theta = -2.0 * np.pi * k / num_points
        real_val = np.cos(theta)
        imag_val = np.sin(theta)
        
        # Quantize to fixed point
        real_q = int(np.round(real_val * (2**fraction_bits)))
        imag_q = int(np.round(imag_val * (2**fraction_bits)))
        
        # Mask to specified bit width (Two's complement handling)
        real_hex = real_q & ((1 << total_bits) - 1)
        imag_hex = imag_q & ((1 << total_bits) - 1)
        
        # Concatenate {imag, real}
        combined_hex = (imag_hex << total_bits) | real_hex
        
        # Calculate required hex string length
        hex_chars = (combined_bits + 3) // 4
        
        f.write(f"            {addr_width}'d{k}: twiddle_out = {combined_bits}'h{combined_hex:0{hex_chars}x};\n")
        
    f.write(f"            default: twiddle_out = {combined_bits}'h0;\n")
    f.write("        endcase\n")
    f.write("    end\n")
    f.write("endmodule\n")

print(f"Successfully generated {output_path} with {num_twiddles} twiddle factors.")