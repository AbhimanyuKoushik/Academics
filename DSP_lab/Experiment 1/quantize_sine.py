import numpy as np 
import matplotlib.pyplot as plt

pi = np.pi
f = 1000
fs = 48000
integer_bits = 1
fraction_bits = 1

sampling_period = 1/fs
start_time = 0
end_time = 1

time = np.arange(start_time, end_time, sampling_period)
sampled_values = 2 * np.sin(2*pi*f*time)

def plot_quantized(integer_bits, fraction_bits, image_name):
    max_val = (2**(integer_bits - 1)) - (2**(-fraction_bits))
    min_val = - (2**(integer_bits - 1))

    quantized_samples = np.round(sampled_values * (2**fraction_bits))/2**fraction_bits
    quantized_samples = np.clip(quantized_samples, min_val, max_val)
    error = sampled_values - quantized_samples

    mean_value = np.mean(sampled_values**2)
    mean_error = np.mean(error**2)
    sqnr = mean_value/mean_error

    print(f"SQNR: {sqnr}")

    samples_to_plot = int(5 * (fs / f))
    t_plot = time[:samples_to_plot]
    orig_plot = sampled_values[:samples_to_plot]
    quant_plot = quantized_samples[:samples_to_plot]
    err_plot = error[:samples_to_plot]

    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(10, 8), sharex=True)
    ax1.set_title(f"Q({integer_bits},{fraction_bits}) Quantization", fontsize=12, fontweight='bold')
    ax1.plot(t_plot, orig_plot, color='black', alpha=0.5, linewidth=1.5, label='Original Signal')
    ax1.step(t_plot, quant_plot, where='post', color='#d62728', linewidth=1.5, label='Quantized Signal')
    ax1.set_ylabel("Amplitude", fontsize=10)
    ax1.grid(True, linestyle='--', alpha=0.7)
    ax1.legend(loc='upper right', frameon=True, fancybox=True, framealpha=0.9)

    ax2.set_title("Quantization Error", fontsize=12, fontweight='bold')
    ax2.plot(t_plot, err_plot, color='#1f77b4', linewidth=1.5)
    ax2.axhline(0, color='black', linewidth=0.8, linestyle='-')
    ax2.set_xlabel("Time (s)", fontsize=10)
    ax2.set_ylabel("Error Amplitude", fontsize=10)
    ax2.grid(True, linestyle='--', alpha=0.7)

    plt.tight_layout()
    plt.savefig(image_name, dpi=300)
    plt.show() 

plot_quantized(2, 14, "Q2_14")
plot_quantized(4, 12, "Q4_12")
plot_quantized(8, 4, "Q8_4")
