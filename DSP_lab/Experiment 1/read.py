import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

files_to_process = [
    ("data_Q2_14.csv", "Q(2,14)", "plot_Q2_14.png"),
    ("data_Q4_12.csv", "Q(4,12)", "plot_Q4_12.png"),
    ("data_Q8_4.csv",  "Q(8,4)",  "plot_Q8_4.png")
]

samples_to_plot = 240

for filename, title, out_image in files_to_process:
    df = pd.read_csv(filename)
        
    signal_power = np.mean(df['Original']**2)
    noise_power = np.mean(df['Error']**2)
    
    sqnr = (signal_power / noise_power)

    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(10, 8), sharex=True)
    
    df_zoom = df.head(samples_to_plot)

    ax1.plot(df_zoom['Time'], df_zoom['Original'], 'k', linewidth=2, alpha=0.6, label='Original')
    ax1.step(df_zoom['Time'], df_zoom['Quantized'], 'r', where='post', linewidth=1.5, label='Quantized')
    ax1.set_title(f"{title}")
    ax1.set_ylabel("Amplitude")
    ax1.legend(loc='upper right')
    ax1.grid(True)

    ax2.plot(df_zoom['Time'], df_zoom['Error'], 'b', linewidth=1, label='Quantization Error')
    ax2.set_title("Quantization Error (Original - Quantized)")
    ax2.set_xlabel("Time (s)")
    ax2.set_ylabel("Error Amplitude")
    ax2.grid(True)
    ax2.legend(loc='upper right')

    plt.tight_layout()
    plt.savefig(out_image)
    print(f"Processed {filename} -> Saved {out_image} (SQNR: {sqnr:.2f})")
    plt.close(fig)