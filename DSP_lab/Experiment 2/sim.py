import numpy as np 
import matplotlib.pyplot as plt
import pandas as pd

filename = "result.csv"
out_image_sum = "result_sum.png"
out_image_sub = "result_sub.png"
out_image_mul = "result_mul.png"

f = 1000
fs = 48000
samples_to_plot = 240

df = pd.read_csv(filename)

time = np.arange(len(df)) / fs
wave_1 = 2 * np.sin(2 * np.pi * f * time)
wave_2 = 2 * np.sin(2 * np.pi * f * time)

def quantize(integer_bits, fraction_bits, values):
    max_val = (2**(integer_bits - 1)) - (2**(-fraction_bits))
    min_val = - (2**(integer_bits - 1))
    
    quantized_samples = np.round(values * (2**fraction_bits)) / (2**fraction_bits)
    quantized_samples = np.clip(quantized_samples, min_val, max_val)
    return quantized_samples

wave_1_quantized_sim = quantize(2, 14, wave_1)
wave_2_quantized_sim = quantize(4, 12, wave_2)

quantized_sum_sim = wave_1_quantized_sim + wave_2_quantized_sim
quantized_sub_sim = wave_1_quantized_sim - wave_2_quantized_sim
quantized_mul_sim = wave_1_quantized_sim * wave_2_quantized_sim

quantized_sum_verilog = np.array(df['Sum_Real'])
quantized_sub_verilog = np.array(df['Sub_Real'])
quantized_mul_verilog = np.array(df['Mul_Real'])

sum_error = quantized_sum_sim - quantized_sum_verilog
sub_error = quantized_sub_sim - quantized_sub_verilog
mul_error = quantized_mul_sim - quantized_mul_verilog

t_zoom = time[:samples_to_plot] * 1000 

def plot_comparison(t_view, sim_data, verilog_data, error_data, title, filename):
    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(10, 8), sharex=True)
    ax1.step(t_view, sim_data[:samples_to_plot], 'b', where='post', linewidth=2, alpha=0.6, label='Python Sim')
    ax1.step(t_view, verilog_data[:samples_to_plot], 'r--', where='post', linewidth=1.5, label='Verilog Result')
    
    ax1.set_title(f"{title}: Python Sim vs Verilog")
    ax1.set_ylabel("Amplitude")
    ax1.legend(loc='upper right')
    ax1.grid(True, alpha=0.4)

    ax2.plot(t_view, error_data[:samples_to_plot], 'k', linewidth=1, label='Difference')
    ax2.fill_between(t_view, error_data[:samples_to_plot], 0, color='k', alpha=0.1)
    
    ax2.set_title(f"Difference (Python - Verilog)")
    ax2.set_xlabel("Time (ms)")
    ax2.set_ylabel("Error Amplitude")
    ax2.grid(True, alpha=0.4)
    ax2.legend(loc='upper right')

    plt.tight_layout()
    plt.savefig(filename, dpi=300)
    print(f"Saved {filename}")
    plt.show()
    plt.close(fig)

plot_comparison(t_zoom, quantized_sum_sim, quantized_sum_verilog, sum_error, 
                "Addition", out_image_sum)

plot_comparison(t_zoom, quantized_sub_sim, quantized_sub_verilog, sub_error, 
                "Subtraction", out_image_sub)

plot_comparison(t_zoom, quantized_mul_sim, quantized_mul_verilog, mul_error, 
                "Multiplication", out_image_mul)