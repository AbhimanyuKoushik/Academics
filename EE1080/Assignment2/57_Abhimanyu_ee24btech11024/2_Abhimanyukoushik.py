import sys            # Provides access to command-line arguments and system functions
import random        # Used for random number generation with a defined seed
import numpy as np   # NumPy: efficient array operations and numerical computations
import matplotlib.pyplot as plt  # Matplotlib: plotting library for creating figures


def plot_histogram(data, bins=100, title='Histogram', xlabel='Value', ylabel='Density'):
    """
    Plots an empirical density histogram of the input data and overlays
    the theoretical Beta PDFs for the 4th and 5th order statistics
    from samples of size 6, then computes and returns MSEs of each fit.

    Parameters:
    - data: 1D array of sample values (e.g., order statistics).
    - bins: Number of equal-width bins (default 100) covering the interval [0,1].
    - title, xlabel, ylabel: Strings for plot labeling.

    Returns:
    - mse4: Mean squared error between empirical histogram and 4th-order PDF.
    - mse5: Mean squared error between empirical histogram and 5th-order PDF.
    """
    # 1) Define uniform bin edges from 0.0 to 1.0 in steps of 0.01
    bin_edges = np.linspace(0, 1, bins + 1)

    # 2) Compute normalized (density) histogram counts
    #    density=True scales area under bars to 1, matching PDF scale
    counts, bin_edges = np.histogram(data, bins=bin_edges, density=True)
    # 3) Compute each bin's center for plotting and error comparison
    bin_centers = (bin_edges[:-1] + bin_edges[1:]) / 2.0

    # 4) Plot the empirical density as a bar chart
    plt.figure()
    #    - x positions: bin_centers
    #    - heights: counts
    #    - width: constant 0.01
    plt.bar(
        bin_centers,
        counts,
        width=(bin_edges[1] - bin_edges[0]),
        alpha=0.6,           # semi-transparent bars
        edgecolor='black',   # black border for each bar
        label='Empirical density'
    )

    # 5) Define x-axis grid for smooth theoretical curves
    x = np.linspace(0, 1, 1000)
    # 6) Compute theoretical Beta PDFs for order statistics
    #    PDF formula: f_k(x) = C * x^k * (1-x)^(n-k-1)
    #    Here n = 6 samples per draw:
    #    - 4th order statistic: k=3 ⇒ C = 6!/(3!·2!) = 60  (Beta(4,3))
    #    - 5th order statistic: k=4 ⇒ C = 6!/(4!·1!) = 30  (Beta(5,2))
    f4_curve = 60 * (x**3) * (1 - x)**2
    f5_curve = 30 * (x**4) * (1 - x)

    # 7) Overlay the theoretical PDFs on the histogram
    plt.plot(x, f4_curve, 'r-', lw=2, label='Beta(4,3) PDF (4th stat)')
    plt.plot(x, f5_curve, 'k--', lw=2, label='Beta(5,2) PDF (5th stat)')

    # 8) Evaluate theoretical PDF at each bin center for error calculation
    f4_vals = 60 * (bin_centers**3) * (1 - bin_centers)**2
    f5_vals = 30 * (bin_centers**4) * (1 - bin_centers)

    # 9) Compute mean squared error between empirical counts and each PDF
    mse4 = np.mean((counts - f4_vals)**2)
    mse5 = np.mean((counts - f5_vals)**2)

    # 10) Finalize plot aesthetics: title, labels, grid, legend
    plt.title(title)
    plt.xlabel(xlabel)
    plt.ylabel(ylabel)
    plt.grid(True)
    plt.legend()
    plt.show()

    # 11) Return computed MSEs for external comparison
    return mse4, mse5


def main():
    # 1) Ensure exactly one command-line argument (the sample count N)
    if len(sys.argv) != 2:
        print("Usage: python script_name.py N")
        sys.exit(1)

    # 2) Parse N from arguments and seed RNG for reproducibility
    N = int(sys.argv[1])
    random.seed(42)

    # 3) Generate N samples of size 6 from Uniform(0,1)
    #    and sort each sample to access order statistics
    samples = np.array([
        [random.random() for _ in range(6)]
        for _ in range(N)
    ])
    samples.sort(axis=1)

    # 4) Extract the 4th and 5th order statistics (0-based indexing)
    fourth_stats = samples[:, 3]
    fifth_stats = samples[:, 4]

    # 5) Plot histogram for the 4th-order stats and compute MSEs
    mse4, mse5 = plot_histogram(
        fourth_stats,
        bins=100,
        title=f"4th Order Statistic (N={N})",
        xlabel="Value",
        ylabel="Density"
    )

    # 6) Compare MSEs: print 'a' if 4th-order fit is better, else 'b'
    if mse4 < mse5:
        print("a")  # Closer match to the 4th-order PDF
    else:
        print("b")  # Closer match to the 5th-order PDF

# Run main() when script is executed
main()
