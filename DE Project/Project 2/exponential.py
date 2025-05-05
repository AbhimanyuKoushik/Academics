import numpy as np
import matplotlib.pyplot as plt
from matplotlib.widgets import Slider

# Initial parameters
a_init = 1.0
T = 2.0
tau0_init = 3.0

# Time axis
t = np.linspace(-5, 10, 1000)

# Create figure and axis
fig, ax = plt.subplots()
plt.subplots_adjust(left=0.1, bottom=0.3)
line_sym, = ax.plot([], [], label="Symmetric [-T, T]", color='blue')
line_causal, = ax.plot([], [], label="Causal [0, T]", color='green')
line_shifted, = ax.plot([], [], label="Shifted [τ₀−T, τ₀+T]", color='red', linestyle='--')

ax.set_title("Convolution of $f(t) = e^{a t}$ with Rectangular Kernels")
ax.set_xlabel("Time t")
ax.set_ylabel("Convolution Output")
ax.legend()
ax.grid(True)

# convolution functions
def update_plot(a, tau0):
    f = np.exp(a * t)

    # Symmetric kernel [-T, T]
    scale_sym = (1/a) * (np.exp(a*T) - np.exp(-a*T))
    y_sym = f * scale_sym

    # Causal kernel [0, T]
    scale_causal = (1/a) * (1 - np.exp(-a*T))
    y_causal = f * scale_causal
    y_causal[t < 0] = 0

    # Shifted kernel [tau0 - T, tau0 + T]
    scale_shifted = (1/a) * (np.exp(-a*(tau0 - T)) - np.exp(-a*(tau0 + T)))
    y_shifted = f * scale_shifted

    line_sym.set_data(t, y_sym)
    line_causal.set_data(t, y_causal)
    line_shifted.set_data(t, y_shifted)
    ax.set_xlim(t[0], t[-1])
    max_y = max(np.max(y_sym), np.max(y_causal), np.max(y_shifted)) * 1.1
    ax.set_ylim(0, max_y)
    fig.canvas.draw_idle()

# Initial plot
update_plot(a_init, tau0_init)

# Slider axes
ax_a = plt.axes([0.15, 0.15, 0.7, 0.03])
ax_tau0 = plt.axes([0.15, 0.08, 0.7, 0.03])

# Create sliders
slider_a = Slider(ax_a, 'a', 0.1, 2.0, valinit=a_init, valstep=0.05)
slider_tau0 = Slider(ax_tau0, 'τ₀', 0.0, 6.0, valinit=tau0_init, valstep=0.1)

# Slider update callback
def on_slider_change(val):
    a = slider_a.val
    tau0 = slider_tau0.val
    update_plot(a, tau0)

# Connect sliders to callback
slider_a.on_changed(on_slider_change)
slider_tau0.on_changed(on_slider_change)

plt.show()

