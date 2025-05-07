import numpy as np
import matplotlib.pyplot as plt
from matplotlib.widgets import Slider

def h_function(t, T, shift=0):
    """Rectangular function h(t) = 1 when -T < (t-shift) < T, otherwise 0"""
    return np.where(((t-shift) > 0) & ((t-shift) < T), 1, 0)

def f_function(t, exponents, coeffs):
    """
    Polynomial function f(t) = sum(a_i * t^n_i)
    Handles negative exponents properly
    """
    result = np.zeros_like(t, dtype=float)
    for n_i, a_i in zip(exponents, coeffs):
        if n_i < 0:
            with np.errstate(divide='ignore', invalid='ignore'):
                term = a_i * np.power(t, n_i)
                term[~np.isfinite(term)] = 0
            result += term
        else:
            result += a_i * np.power(t, n_i)
    return result

def y_function(t, T, exponents, coeffs, shift=0):
    """
    Correct implementation of y(t) as the integral of f(t) within the window h(t-shift)
    """
    result = np.zeros_like(t, dtype=float)
    t_shifted = t - shift
    
    # Find where the window is active
    mask = (t_shifted < T ) & (t_shifted > 0)
    
    # Calculate the integral for each polynomial term
    for n_i, a_i in zip(exponents, coeffs):
        if n_i == -1:
            # Special case for 1/x term
            with np.errstate(divide='ignore', invalid='ignore'):
                term = a_i * np.log(np.abs((t_shifted[mask] + T)/(t_shifted[mask] - T)))
                term[~np.isfinite(term)] = 0
            result[mask] += term
        else:
            # General polynomial term integration
            term = (a_i / (n_i + 1)) * (
                (t[mask])**(n_i + 1) - 
                (t[mask]- T)**(n_i + 1)
            )
            result[mask] += term
    
    return result

def main():
    # Get user inputs
    print("Enter parameters for the polynomial system:")
    num_terms = int(input("Enter number of terms in the polynomial: "))
    T = float(input("Enter value of T: "))
    
    exponents = []
    coeffs = []
    
    for i in range(num_terms):
        n_i = float(input(f"Enter exponent for term {i+1} (can be negative): "))
        a_i = float(input(f"Enter coefficient for term {i+1}: "))
        exponents.append(n_i)
        coeffs.append(a_i)
    
    # Create figure and subplots
    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(10, 8))
    plt.subplots_adjust(bottom=0.25, hspace=0.3)
    
    # Create t_values for plotting
    t_values = np.linspace(-5, 5, 1000)
    t_values = np.where(t_values == 0, 1e-10, t_values)  # Avoid division by zero
    
    # Initial shift value
    initial_shift = 0
    
    # Plot initial functions
    h_line, = ax1.plot(t_values, h_function(t_values, T, initial_shift), 'b', label='h(t)')
    f_line, = ax1.plot(t_values, f_function(t_values, exponents, coeffs), 'g', label='f(t)')
    ax1.set_title('Input Functions h(t) and f(t)')
    ax1.grid(True)
    ax1.autoscale_view()
    ax1.legend()
    
    # Set y-axis limits
    #f_vals = f_function(t_values, exponents, coeffs)
    #f_max = np.max(np.abs(f_vals[np.isfinite(f_vals)]))
    #ax1.set_ylim(-0.1, max(1.1, f_max * 1.1) if np.isfinite(f_max) else ax1.set_ylim(-5, 5))
    
    # Plot initial y(t)
    y_line, = ax2.plot(t_values, y_function(t_values, T, exponents, coeffs, initial_shift), 'r', label='y(t)')
    ax2.set_title('Output Function y(t)')
    ax2.grid(True)
    ax2.legend()
    ax2.relim()
    ax2.autoscale_view()
    
    # Add shift label and slider
    shift_label = fig.text(0.5, 0.15, f'Current shift: {initial_shift:.2f}', ha='center')
    ax_slider = plt.axes([0.2, 0.05, 0.65, 0.03])
    shift_slider = Slider(ax_slider, 'Shift', -4, 4, valinit=initial_shift)
    
    def update(val):
        shift_val = shift_slider.val
        h_line.set_ydata(h_function(t_values, T, shift_val))
        y_line.set_ydata(y_function(t_values, T, exponents, coeffs, shift_val))
        ax2.relim()
        ax2.autoscale_view()
        shift_label.set_text(f'Current shift: {shift_val:.2f}')
        fig.canvas.draw_idle()
    
    shift_slider.on_changed(update)
    
    # Parameters label
    param_text = f"Parameters: Terms with exponents={exponents}, coeffs={coeffs}, T={T}"
    fig.text(0.5, 0.01, param_text, ha='center', fontsize=9)
    
    plt.show()

if __name__ == "__main__":
    main()