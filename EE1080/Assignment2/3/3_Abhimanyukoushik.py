import sys              # Provides access to command-line arguments and exit functions
import numpy as np     # NumPy: efficient array operations and numerical computations
import matplotlib.pyplot as plt  # Matplotlib: plotting library for creating visualizations


def read_csv(filename):
    """
    Load means and variances from a CSV file that includes a header row.
    Each subsequent row should contain two comma-separated values: mean, variance.

    Parameters:
    - filename: Path to the input CSV file.

    Returns:
    - means: Python list of mean values (floats).
    - variances: Python list of variance values (floats).
    """
    # Use NumPy to read numeric data, skipping the first header row
    data = np.loadtxt(filename, delimiter=',', skiprows=1)

    # Extract first column as means, second column as variances
    means = data[:, 0].tolist()
    variances = data[:, 1].tolist()

    return means, variances


def scatterplot(estimates):
    """
    Create a scatter plot showing the progression of MMSE estimates
    as more observations (including the prior) are incorporated.

    Parameters:
    - estimates: Sequence (e.g., list/array) of MMSE estimates at each step.
    """
    # Start a new figure for the plot
    plt.figure()

    # Plot each estimate vs. its index (number of observations so far)
    plt.scatter(
        range(len(estimates)),  # x-axis: step index (0-based count)
        estimates               # y-axis: corresponding MMSE estimate
    )

    # Label axes and title for clarity
    plt.xlabel('Number of observations (including prior)')
    plt.ylabel('MMSE estimate')
    plt.title('Cumulative MMSE Estimates vs. Observations')

    # Add grid lines for readability
    plt.grid(True)

    # Display the plot window
    plt.show()


def main():
    # Ensure proper usage: exactly three arguments must be passed
    if len(sys.argv) != 4:
        print('Usage: python script_name.py mu_0 sigma_0^2 filename.csv')
        sys.exit(1)

    # Parse the prior mean and variance from command-line arguments
    mu_0 = float(sys.argv[1])         # Prior mean (mu_0)
    sigma0_sq = float(sys.argv[2])    # Prior variance (sigma0^2)
    filename = sys.argv[3]            # Data CSV file path

    # Read the empirical means and variances from the CSV
    means, variances = read_csv(filename)

    # Prepend the prior values to the observation arrays:
    #   means_arr[0] = mu_0, variances_arr[0] = sigma0_sq
    means_arr = np.array([mu_0] + means)
    variances_arr = np.array([sigma0_sq] + variances)

    # For Bayesian MMSE, each observation i contributes a term:
    #   weight numerator = mean_i / var_i
    #   weight denominator = 1 / var_i
    num_elems = means_arr / variances_arr
    den_elems = 1.0 / variances_arr

    # Compute cumulative MMSE estimate after each new observation:
    #   xhat[n] = sum_{i=0..n}(num_elems[i]) / sum_{i=0..n}(den_elems[i])
    total_obs = len(means_arr)  # total number of steps (including prior)
    estimates = np.array([
        np.sum(num_elems[:i+1]) / np.sum(den_elems[:i+1])
        for i in range(total_obs)
    ])

    # Visualize how the estimate converges as data accumulates
    scatterplot(estimates)

# Execute main() when running the script
main()
