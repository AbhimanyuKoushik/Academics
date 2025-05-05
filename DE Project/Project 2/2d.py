import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import convolve2d        # 2D convolution :contentReference[oaicite:5]{index=5}

# Synthetic image parameters
N = 256                                    # Image size
fx, fy = 0.05, 0.08                        # Spatial frequencies (cycles/pixel)

# Create coordinate grids
x = np.arange(N)
y = np.arange(N)
X, Y = np.meshgrid(x, y, indexing='xy')

# Synthetic image: sum of two orthogonal sinusoids
I = np.sin(2 * np.pi * fx * X) + np.sin(2 * np.pi * fy * Y)  # uses numpy.sin :contentReference[oaicite:6]{index=6}

# Define a 7×7 box filter (normalized)
kernel = np.ones((7, 7), dtype=float) / 49

# Convolve in spatial domain (mode='same' to retain original size)
I_filtered = convolve2d(I, kernel, mode='same', boundary='fill', fillvalue=0)

# Plot original vs filtered
plt.figure(figsize=(12, 5))

plt.subplot(1, 2, 1)
plt.imshow(I, cmap='gray', extent=[0, N, 0, N])
plt.title('Original Synthetic Image')
plt.axis('off')

plt.subplot(1, 2, 2)
plt.imshow(I_filtered, cmap='gray', extent=[0, N, 0, N])
plt.title('After 7×7 Box Filter')
plt.axis('off')

plt.tight_layout()
plt.show()
