import numpy as np
import matplotlib.pyplot as plt
from matplotlib.widgets import Slider

def gaussian_kernel(size: int, sigma: float) -> np.ndarray:
    """
    Create a 1D Gaussian kernel.
    """
    ax = np.linspace(-(size - 1) / 2, (size - 1) / 2, size)
    kernel = np.exp(-0.5 * (ax / sigma) ** 2)
    return kernel / np.sum(kernel)

def gaussian_convolve(x: np.ndarray,
                      y: np.ndarray,
                      kernel_size: int = 101,
                      sigma: float = 2.0) -> np.ndarray:
    """
    Convolve input y(x) with a Gaussian kernel.
    """
    kernel = gaussian_kernel(kernel_size, sigma)
    return np.convolve(y, kernel, mode='same')

def interactive_convolution():
    # Sample domain
    x = np.linspace(-25, 25, 1001)
    
    # Initial parameters
    init_T = 3.0
    init_shift = 0.0
    sigma = 25.0
    kernel_size = 201
    
    # Create figure
    fig, ax = plt.subplots(figsize=(10, 6))
    plt.subplots_adjust(bottom=0.25)

    # Function to create rectangular pulse
    def create_one_rect_pulse(x, T, shift):
        return np.where((x - shift > 0) & (x - shift < T), 1.0, 0.0)

    # Initial rectangular pulse and convolution
    y_rect = create_one_rect_pulse(x, init_T, init_shift)
    y_blur = gaussian_convolve(x, y_rect, kernel_size=kernel_size, sigma=sigma)
    
    # Plot the convolved signal
    line, = ax.plot(x, y_blur, 'b-', linewidth=2, label='Blurred')
    rect_line, = ax.plot(x, y_rect, 'r--', linewidth=1.5, label='Original Pulse')

    ax.set_xlabel('x')
    ax.set_ylabel('Amplitude')
    ax.set_title(f'Gaussian Convolution of One-Sided Rectangular Pulse (σ={sigma})')
    ax.grid(True)
    ax.legend()

    # Sliders
    ax_T = plt.axes([0.25, 0.15, 0.65, 0.03], facecolor='lightgoldenrodyellow')
    ax_shift = plt.axes([0.25, 0.1, 0.65, 0.03], facecolor='lightgoldenrodyellow')

    slider_T = Slider(ax_T, 'T (width)', 0.1, 25.0, valinit=init_T)
    slider_shift = Slider(ax_shift, 'Shift', -5.0, 5.0, valinit=init_shift)

    # Update function
    def update(val):
        T = slider_T.val
        shift = slider_shift.val
        y_rect = create_one_rect_pulse(x, T, shift)
        y_blur = gaussian_convolve(x, y_rect, kernel_size=kernel_size, sigma=sigma)

        rect_line.set_ydata(y_rect)
        line.set_ydata(y_blur)
        fig.canvas.draw_idle()

    slider_T.on_changed(update)
    slider_shift.on_changed(update)

    plt.show()

if __name__ == "__main__":
    interactive_convolution()
