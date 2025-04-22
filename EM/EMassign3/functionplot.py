import numpy as np
import matplotlib.pyplot as plt

# Define the function correctly, with proper parentheses
def H_mag(x):
    return 1 /(np.pi * (np.sqrt(x**4 + 6*(x**2) + 25)))

# Vectorize over a fine grid
x = np.linspace(-4, 4, 4001)
y = H_mag(x)

# Find the maximum point
max_idx = np.argmax(y)
x_max, y_max = x[max_idx], y[max_idx]

# Apply a clean style and set up figure
plt.style.use('ggplot')
fig, ax = plt.subplots(figsize=(10, 6), dpi=120)

# Plot the magnitude curve
ax.plot(x, y, linewidth=2, label=r'$|H(x)|=\frac{1}{\pi\sqrt{x^4+6x^2+25}}$')

# Labels, title, legend, and layout
ax.set_xlabel('x', fontsize=12)
ax.set_ylabel(r'$|H(x)|$', fontsize=12)
ax.set_title('Magnitude Response of H(x)', fontsize=14, pad=12)
ax.legend(frameon=True)
fig.tight_layout()

plt.show()

