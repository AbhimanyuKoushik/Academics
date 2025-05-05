import numpy as np
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D

# Parameters
H = 1.0
T = 100.0
omega = 1.0
dt = 0.005
t = np.arange(-10, 10, dt)

# Compute signals
x = np.exp(1j * omega * t)
h = np.where(np.abs(t) <= T, H, 0.0)
y = np.convolve(x, h, mode='same') * dt

# Prepare 3D plot data
x_vals = y.real
y_vals = y.imag
z_vals = np.abs(y)

# Plot
fig = plt.figure(figsize=(8, 6))
ax = fig.add_subplot(projection='3d')
ax.plot(x_vals, y_vals, z_vals, label='Parametric (Re, Im, |y|)')
ax.set_xlabel('Re(y)')
ax.set_ylabel('Im(y)')
ax.set_zlabel('|y|')
ax.set_title('3D Plot of Convolution Output: Re vs Im vs Magnitude')
ax.legend()
plt.show()
