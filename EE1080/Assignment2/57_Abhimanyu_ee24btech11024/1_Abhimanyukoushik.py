import sys            # Access command-line arguments and exit
import random         # Python's built-in random number generator
import numpy as np    # NumPy for efficient array and numeric operations
import matplotlib.pyplot as plt  # Matplotlib for plotting
import math           # Math module for mathematical functions


def plot_histogram(data, bins=10, title='Histogram', xlabel='Value', ylabel='Density', mode=0, n=200, param=None):
    """
    Plot a normalized histogram of sample averages or sums and overlay
    a Normal approximation based on the Central Limit Theorem (CLT).

    Parameters:
    - data: 1D array of N sample statistics (mean or sum of n draws).
    - bins: Number of histogram bins (default 10).
    - title, xlabel, ylabel: Plot labels.
    - mode: Determines distribution of individual draws:
        0 = Bernoulli(p)
        1 = Uniform[0,1)
        2 = Exponential(lambda)
    - n: Number of i.i.d. draws per sample (for variance scaling).
    - param: Distribution parameter (p for Bernoulli, lambda for Exponential).
    """
    # 1) Start a new figure
    plt.figure()
    
    # 2) Determine theoretical Normal mean (mu) and variance (var) per CLT:
    if mode == 0:
        # For Bernoulli(p): each draw has mean p and var p(1-p)
        p = param                     # Success probability
        mu = p                        # Mean of average of n Bernoulli draws
        var = p * (1 - p) / n        # Variance of the sample mean
    elif mode == 1:
        # For Uniform[0,1): each draw has mean 0.5, var 1/12
        mu = 0.5                     
        var = (1/12) / n             # Variance of the average
    elif mode == 2:
        # For Exponential(lambda): mean 1/lambda, var 1/lambda^2
        lam = param                  # Rate parameter
        mu = 1 / lam                 # Mean of each exponential draw
        var = (1 / lam**2) / n       # Variance of average of n draws
    else:
        # Invalid mode triggers an error
        raise ValueError("Mode must be 0, 1, or 2")

    # Standard deviation for Normal curve
    sigma = math.sqrt(var)
    # Generate a smooth x-axis over the data range
    x = np.linspace(data.min(), data.max(), 500)
    # Compute the Normal PDF with mean=mu and sd=sigma
    pdf = (
        1 / (sigma * math.sqrt(2 * math.pi))
        * np.exp(- (x - mu)**2 / (2 * var))
    )

    # 3) Plot the normalized histogram:
    #    - Compute raw counts
    hist_values, bin_edges = np.histogram(data, bins=bins)
    #    - Scale counts so that the histogram's peak matches the PDF's peak
    scaled_heights = (hist_values / hist_values.max()) * pdf.max()
    plt.bar(
        x=bin_edges[:-1],        # Left edge of each bar
        height=scaled_heights,    # Scaled heights for density comparison
        width=np.diff(bin_edges), # Bin widths
        align='edge',             # Align bars to their left edge
        alpha=0.6,                # Semi-transparency
        edgecolor='black',        # Bar borders
        label='Empirical histogram'
    )

    # 4) Overlay the Normal approximation curve in red
    plt.plot(x, pdf, color='red', lw=2, label='Normal Approximation')

    # 5) Final plot adjustments
    plt.title(title)
    plt.xlabel(xlabel)
    plt.ylabel(ylabel)
    plt.grid(True)
    plt.legend()
    plt.show()


def main():
    # 1) Validate command-line arguments:
    #    Modes 0 and 2 need a parameter; Mode 1 does not
    if len(sys.argv) not in (4, 5):
        print("Usage: python script_name.py Mode n N [parameter]")
        sys.exit(1)

    Mode = int(sys.argv[1])  # 0=Bernoulli, 1=Uniform, 2=Exponential
    n = int(sys.argv[2])     # Number of i.i.d. draws per sample
    N = int(sys.argv[3])     # Number of repeated samples
    parameter = None
    # Check if parameter is provided when required
    if Mode in (0, 2):
        if len(sys.argv) != 5:
            print("Mode 0 and 2 require a 'parameter'.")
            sys.exit(1)
        parameter = float(sys.argv[4])
    elif Mode == 1 and len(sys.argv) != 4:
        print("Mode 1 does not take a 'parameter'.")
        sys.exit(1)

    # 2) Fix random seed for reproducible results
    random.seed(42)

    # 3) Generate data matrix of shape (N, n) based on Mode
    if Mode == 0:
        # Bernoulli(p): use 1 if random() >= p else 0
        data = np.array([
            [1.0 if random.random() >= parameter else 0.0 for _ in range(n)]
            for _ in range(N)
        ])
        Ysum = data.mean(axis=1)   # Compute sample average per row
    elif Mode == 1:
        # Uniform[0,1): direct draws
        data = np.array([
            [random.random() for _ in range(n)]
            for _ in range(N)
        ])
        Ysum = data.mean(axis=1)
    elif Mode == 2:
        # Exponential(lambda): inverse transform sampling
        data = np.array([
            [ -math.log(1 - random.random()) / parameter for _ in range(n)]
            for _ in range(N)
        ])
        Ysum = data.mean(axis=1)
    else:
        # Invalid Mode input
        print("Invalid Mode. Use 0, 1, or 2.")
        sys.exit(1)

    # 4) Build titles for each mode's plot
    titles = {
        0: f"Mode 0: Average of Bernoulli(p={parameter}) over {n} trials (N={N} samples)",
        1: f"Mode 1: Average of {n} Uniform[0,1) draws (N={N} samples)",
        2: f"Mode 2: Average of {n} Exponential(λ={parameter}) draws (N={N} samples)"
    }

    # 5) Plot histogram and Normal approximation
    plot_histogram(
        Ysum,
        bins=int(100),
        title=titles[Mode],
        xlabel="Value",
        ylabel="Density",
        mode=Mode,
        n=n,
        param=parameter
    )

main()
