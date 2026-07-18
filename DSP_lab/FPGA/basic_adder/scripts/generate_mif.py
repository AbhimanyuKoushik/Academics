import os
import numpy as np

# Hardware Parameters
WIDTH = 17
DEPTH = 256
FRACTION_BITS = 14

# Output path relative to the scripts directory
OUTPUT_FILE = "../data/test_data.mif"

def float_to_q3_14(value):
    """
    Converts a floating-point number to a 17-bit two's complement 
    fixed-point hexadecimal string (Q3.14 format).
    """
    # 1. Scale the float by 2^14
    scaled = int(np.round(value * (1 << FRACTION_BITS)))
    
    # 2. Apply 17-bit mask to handle negative numbers (Two's Complement)
    # 17 bits = 0x1FFFF
    masked = scaled & 0x1FFFF
    
    # 3. Format as a 5-digit uppercase Hexadecimal string
    return f"{masked:05X}"

def main():
    # Ensure the data directory exists
    os.makedirs(os.path.dirname(OUTPUT_FILE), exist_ok=True)

    # Generate 256 points of a single sine wave cycle
    # Amplitude is 3.0. In Q3.14, the max representable value is approx +/- 3.99
    t = np.linspace(0, 2 * np.pi, DEPTH, endpoint=False)
    test_vectors = 3.0 * np.sin(t)

    with open(OUTPUT_FILE, 'w') as f:
        # Write standard .mif header
        f.write(f"WIDTH={WIDTH};\n")
        f.write(f"DEPTH={DEPTH};\n")
        f.write("ADDRESS_RADIX=UNS;\n")  # Unsigned decimal for addresses
        f.write("DATA_RADIX=HEX;\n")     # Hexadecimal for data
        f.write("CONTENT BEGIN\n")

        # Write the fixed-point data
        for address, value in enumerate(test_vectors):
            hex_str = float_to_q3_14(value)
            f.write(f"\t{address} : {hex_str};\n")

        f.write("END;\n")

    print(f"Successfully generated {DEPTH} test vectors in {OUTPUT_FILE}")

if __name__ == "__main__":
    main()