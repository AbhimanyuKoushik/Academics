import numpy as np
import scipy.signal as signal
import os

num_taps = 100 
cutoff_freq = 1000
sampling_freq = 10000
num_samples = 1000

fraction_bits = 14
integer_bits = 2
total_bits = fraction_bits + integer_bits + 1

upper_limit = (1 << (total_bits - 1)) - 1
lower_limit = -(1 << (total_bits - 1))
wrap_value = 2**total_bits

coeffs = np.array(signal.firwin(numtaps=num_taps, cutoff=cutoff_freq, fs=sampling_freq))
coeffs = np.round(coeffs * (2**fraction_bits)).astype(int)
coeffs_signed = np.clip(coeffs, lower_limit, upper_limit)

file_ptr_ip = open("FilterCoeffs_IP.txt", "w")
for coeff in coeffs_signed:
    file_ptr_ip.write(f"{coeff}, ")

coeffs_hex = np.where(coeffs_signed < 0, coeffs_signed + wrap_value, coeffs_signed)
file_ptr = open("FilterCoeffs.mem", "w")
for coeff in coeffs_hex:
    file_ptr.write(f"{(coeff & 0x1FFFF):05x}\n")

t = np.arange(num_samples) / sampling_freq
sin_950  = np.sin(2 * np.pi * 950 * t) 
sin_1100 = np.sin(2 * np.pi * 1100 * t) 
sin_2000 = np.sin(2 * np.pi * 2000 * t) 

sin_950_signed  = np.clip(np.round(sin_950  * (2**fraction_bits)).astype(int), lower_limit, upper_limit)
sin_1100_signed = np.clip(np.round(sin_1100 * (2**fraction_bits)).astype(int), lower_limit, upper_limit)
sin_2000_signed = np.clip(np.round(sin_2000 * (2**fraction_bits)).astype(int), lower_limit, upper_limit)

os.makedirs("approach_4/fir_ip_core_sim", exist_ok=True)

f950_txt  = open("approach_4/fir_ip_core_sim/signal_950.txt", "w")
f1100_txt = open("approach_4/fir_ip_core_sim/signal_1100.txt", "w")
f2000_txt = open("approach_4/fir_ip_core_sim/signal_2000.txt", "w") 

for i in range(num_samples):
    f950_txt.write(f"{sin_950_signed[i]}\n")
    f1100_txt.write(f"{sin_1100_signed[i]}\n")
    f2000_txt.write(f"{sin_2000_signed[i]}\n")

sin_950_hex  = np.where(sin_950_signed  < 0, sin_950_signed  + wrap_value, sin_950_signed)
sin_1100_hex = np.where(sin_1100_signed < 0, sin_1100_signed + wrap_value, sin_1100_signed)
sin_2000_hex = np.where(sin_2000_signed < 0, sin_2000_signed + wrap_value, sin_2000_signed)

f950  = open("sig_950.dat" , "w")
f1100 = open("sig_1100.dat", "w")
f2000 = open("sig_2000.dat", "w")
for i in range(num_samples):
    f950.write(f"{(sin_950_hex[i] & 0x1FFFF):05x}\n")
    f1100.write(f"{(sin_1100_hex[i] & 0x1FFFF):05x}\n")
    f2000.write(f"{(sin_2000_hex[i] & 0x1FFFF):05x}\n")
