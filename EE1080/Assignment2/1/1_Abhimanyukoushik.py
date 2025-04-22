import sys
import random
import numpy as np
import matplotlib.pyplot as plt
import math


def plot_histogram(data, bins=10, title='Histogram', xlabel='Value', ylabel='Density', mode=0, n=200, param=None):
    """
    Plots a histogram of the input data array showing probability density.
    For Mode 0 (Bernoulli), overlays a Normal approximation.
    """
    plt.figure()
    
    # Plot histogram as a density to match PDF scale

    # 2) Theoretical Normal approximation
    if mode == 0:
        # Bernoulli(p) average
        p = param
        mu = p
        var = p * (1 - p) / n

    elif mode == 1:
        # Uniform[0,1) average
        mu = 0.5
        var = (1/12) / n

    elif mode == 2:
        # Exponential(λ) average
        lam = param
        mu = 1 / lam
        var = (1 / lam**2) / n

    else:
        raise ValueError("Mode must be 0, 1, or 2")

    sigma = math.sqrt(var)
    x = np.linspace(data.min(), data.max(), 500)
    pdf = (1 / (math.sqrt(2 * math.pi) * sigma)
           * np.exp(- (x - mu)**2 / (2 * var)))

    hist_values, bin_edges = np.histogram(data, bins = bins)
    plt.bar(x=bin_edges[:-1], height=(hist_values / hist_values.max()) * pdf.max(), width=np.diff(bin_edges), align='edge')
    plt.plot(x, pdf, label = "Normal Approximation", color = "red")

    plt.title(title)
    plt.xlabel(xlabel)
    plt.ylabel(ylabel)
    plt.grid(True)
    plt.legend()
    plt.show()


def main():
    # Parse command-line arguments
    if len(sys.argv) not in (4, 5):
        print("Usage: python script_name.py Mode n N parameter(if required)")
        sys.exit(1)

    Mode = int(sys.argv[1])
    n = int(sys.argv[2])
    N = int(sys.argv[3])
    parameter = None
    if Mode in (0, 2):
        if len(sys.argv) != 5:
            print("Mode 0 and 2 require a 'parameter'.")
            sys.exit(1)
        parameter = float(sys.argv[4])
    elif Mode == 1 and len(sys.argv) != 4:
        print("Mode 1 does not take a 'parameter'.")
        sys.exit(1)

    # Set seed for reproducibility using Python's random
    random.seed(50)

    # Sampling using random.random()
    if Mode == 0:
        # Bernoulli trials: success (1) if random.random() >= p
        data = np.array([
            [1.0 if random.random() >= parameter else 0.0 for _ in range(n)]
            for _ in range(N)
        ])
        Ysum = data.mean(axis=1)

    elif Mode == 1:
        # Uniform[0,1) average using random.random()
        data = np.array([
            [random.random() for _ in range(n)]
            for _ in range(N)
        ], dtype=float)
        Ysum = data.mean(axis=1)

    elif Mode == 2:
        # Sum of exponential(lambda=parameter) via inverse transform
        data = np.array([
            [-(math.log(1 - random.random()) / parameter) for _ in range(n)]
            for _ in range(N)
        ], dtype=float)
        Ysum = data.mean(axis=1)

    else:
        print("Invalid Mode. Use 0, 1, or 2.")
        sys.exit(1)

    # Titles
    titles = {
        0: f"Mode 0: Average of Bernoulli(p={parameter}) over {n} trials x {N} samples",
        1: f"Mode 1: Average of {n} Uniform[0,1) draws over {N} samples",
        2: f"Mode 2: Sum of {n} Exponential(λ={parameter}) samples over {N} samples"
    }

    # Plot
    plot_histogram(Ysum, bins=300, title=titles[Mode], xlabel="Value", ylabel="Density", mode=Mode, n=n, param=parameter)


if __name__ == '__main__':
    main()
