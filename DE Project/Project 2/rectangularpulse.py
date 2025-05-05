import numpy as np
import matplotlib.pyplot as plt

# Generate data
x = np.linspace(-10, 10, 400)
T = 3  # Adjusted to be visible in plot
y = np.where((x > 0) & (x < T), 1.0, 0.0)  # One-sided rectangular pulse from 0 to T

# Plot setup
fig, ax = plt.subplots(figsize=(8, 3))
ax.plot(x, y,
        drawstyle='steps-mid',
        lw=1.5,
        color='C0',
        label='Pulse')

# Labels and title
ax.set_xlabel('Time $t$', fontsize=12)
ax.set_ylabel('Amplitude', fontsize=12)
ax.set_title('One-Sided Rectangular Pulse (Width$=3$)', fontsize=14, pad=8)

# Grid and spine styling
ax.grid(True, linestyle='--', alpha=0.5)
for spine in ['top', 'right']:
    ax.spines[spine].set_visible(False)

# Display
plt.tight_layout()
plt.show()
