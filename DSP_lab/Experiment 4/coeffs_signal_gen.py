import numpy as np
import scipy.signal as signal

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
coeffs = np.clip(coeffs, lower_limit, upper_limit)

file_ptr_ip = open("FilterCoeffs_IP.txt", "w")
for coeff in coeffs:
    file_ptr_ip.write(f"{coeff}\n")
file_ptr_ip.close()

coeffs = np.where(coeffs < 0, coeffs + wrap_value, coeffs)

file_ptr = open("FilterCoeffs.mem", "w")
for coeff in coeffs:
    file_ptr.write(f"{(coeff & 0x1FFFF):05x}\n")
file_ptr.close()

t = np.arange(num_samples) / sampling_freq
sin_950  = np.sin(2 * np.pi * 950 * t) 
sin_1100 = np.sin(2 * np.pi * 1100 * t) 
sin_2000 = np.sin(2 * np.pi * 2000 * t) 

sin_950  = np.round(sin_950  * (2**fraction_bits)).astype(int)
sin_1100 = np.round(sin_1100 * (2**fraction_bits)).astype(int)
sin_2000 = np.round(sin_2000 * (2**fraction_bits)).astype(int)

sin_950  = np.clip(sin_950,  lower_limit, upper_limit)
sin_1100 = np.clip(sin_1100, lower_limit, upper_limit)
sin_2000 = np.clip(sin_2000, lower_limit, upper_limit)

sin_950  = np.where(sin_950  < 0, sin_950  + wrap_value, sin_950)
sin_1100 = np.where(sin_1100 < 0, sin_1100 + wrap_value, sin_1100)
sin_2000 = np.where(sin_2000 < 0, sin_2000 + wrap_value, sin_2000)

f950  = open("sig_950.dat" , "w")
f1100 = open("sig_1100.dat", "w")
f2000 = open("sig_2000.dat", "w")

for i in range(t.shape[0]):
    f950.write(f"{(sin_950[i] & 0x1FFFF):05x}\n")
    f1100.write(f"{(sin_1100[i] & 0x1FFFF):05x}\n")
    f2000.write(f"{(sin_2000[i] & 0x1FFFF):05x}\n")

f950.close()
f1100.close()
f2000.close()