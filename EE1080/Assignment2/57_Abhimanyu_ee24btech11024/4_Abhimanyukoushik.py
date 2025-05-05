import sys              # Provides access to system-specific parameters and functions (e.g., argv)
import numpy as np     # NumPy for efficient numerical operations on arrays
import matplotlib.pyplot as plt  # Matplotlib for creating plots and figures
from scipy.stats import multivariate_normal  # SciPy's function for multivariate normal PDF and sampling


def parse_args(args):
    """
    Parse and validate command-line arguments.
    Expects exactly 7 parameters: mu1, mu2, cov00, cov01, cov10, cov11, N.
    Returns:
      - mean: 1D NumPy array [mu1, mu2]
      - cov : 2x2 NumPy covariance matrix
      - N   : Integer number of samples to generate
    """
    # Ensure correct number of arguments
    if len(args) != 8:
        print('Usage: python script.py mu1 mu2 cov00 cov01 cov10 cov11 N')
        sys.exit(1)

    try:
        # Parse means and covariance entries as floats
        mu1, mu2 = float(args[1]), float(args[2])
        cov00, cov01 = float(args[3]), float(args[4])
        cov10, cov11 = float(args[5]), float(args[6])
        # Parse sample count as integer
        N = int(args[7])
    except ValueError:
        print('Error: mu_i and cov_ij must be floats; N must be an integer.')
        sys.exit(1)

    # Construct mean vector and covariance matrix
    mean = np.array([mu1, mu2])
    cov = np.array([[cov00, cov01], [cov10, cov11]])
    return mean, cov, N


def validate_covariance(cov):
    """
    Check that 'cov' is a valid covariance matrix:
      - Symmetric
      - Positive semi-definite (no negative eigenvalues)
    Raises ValueError on failure.
    """
    # Symmetry check: cov must equal its transpose
    if not np.allclose(cov, cov.T):
        raise ValueError('Covariance matrix must be symmetric.')
    # Eigenvalues of symmetric matrix determine PSD property
    eigvals = np.linalg.eigvalsh(cov)
    # Allow small negative due to numerical error
    if np.any(eigvals < -1e-8):
        raise ValueError('Covariance matrix must be positive semi-definite.')


def sample_scipy(mean, cov, N):
    """
    Generate N samples from N(mean, cov) using SciPy's multivariate_normal.
    Returns an array of shape (N, 2).
    """
    return multivariate_normal.rvs(mean=mean, cov=cov, size=N)


def sample_manual(mean, cov, N):
    """
    Generate N samples manually using spectral decomposition:
      1. Compute eigenvalues and eigenvectors of 'cov'.
      2. Form A = U * sqrt(D), where D is diag(eigvals).
      3. Draw standard normals Z ~ N(0,I) of shape (2, N).
      4. Compute samples = (A @ Z).T + mean.
    Returns:
      - samples: array shape (N,2)
      - U      : 2x2 array of eigenvectors (columns)
    """
    # Decompose covariance
    eigvals, eigvecs = np.linalg.eigh(cov)
    # Build transformation matrix A = U * sqrt(D)
    A = eigvecs @ np.diag(np.sqrt(eigvals))
    # Draw N independent standard normal vectors
    Z = np.random.randn(2, N)
    # Transform and add mean
    samples = (A @ Z).T + mean
    return samples, eigvecs


def prepare_pdf_grid(mean, cov, num_points=200, scale=3):
    """
    Prepare a grid and corresponding multivariate normal PDF values for contour plots:
      - Grid spans mean ± scale * std along each axis.
      - num_points controls resolution.
    Returns X, Y meshgrid and Z array of PDF values.
    """
    # Compute standard deviations from covariance diagonal
    stds = np.sqrt(np.diag(cov))
    # Define plotting bounds: mean ± scale * std
    xmin, xmax = mean[0] - scale * stds[0], mean[0] + scale * stds[0]
    ymin, ymax = mean[1] - scale * stds[1], mean[1] + scale * stds[1]
    # Create linearly spaced grid
    x = np.linspace(xmin, xmax, num_points)
    y = np.linspace(ymin, ymax, num_points)
    X, Y = np.meshgrid(x, y)
    # Stack coordinates for PDF evaluation
    pos = np.stack([X, Y], axis=-1)
    # Compute PDF at each grid point
    Z = multivariate_normal.pdf(pos, mean=mean, cov=cov)
    return X, Y, Z


def plot_samples(ax, samples, X, Y, Z, title, color):
    """
    On axis 'ax', plot:
      - Scatter of 'samples' points in 2D
      - Contour lines of the PDF defined by grid X, Y, Z
      - Add labels, title, equal aspect, and grid
    """
    # Scatter sample points with transparency
    ax.scatter(samples[:, 0], samples[:, 1], s=10, alpha=0.4, color=color)
    # Overlay PDF contours
    ax.contour(X, Y, Z, levels=10, cmap='viridis')
    ax.set_title(title)
    ax.set_xlabel('X1')
    ax.set_ylabel('X2')
    ax.axis('equal')  # Equal scaling for x and y axes
    ax.grid(True)


def plot_eigen_directions(ax, mean, U, length=1.0, **kwargs):
    """
    Draw lines through 'mean' along eigenvector directions U[:,0] and U[:,1].
    Parameters:
      - ax    : Matplotlib Axes object
      - mean  : 1D array (2,) center point
      - U     : 2x2 array, columns are eigenvectors
      - length: scalar, half-length of each line
      - kwargs: styling props passed to ax.plot
    """
    m1, m2 = mean
    # Loop over each eigenvector column
    for i in range(U.shape[1]):
        u = U[:, i]
        # Compute endpoints for line: mean ± length * u
        x_vals = [m1 - length * u[0], m1 + length * u[0]]
        y_vals = [m2 - length * u[1], m2 + length * u[1]]
        ax.plot(x_vals, y_vals, **kwargs)


def main():
    # Parse arguments and validate covariance
    mean, cov, N = parse_args(sys.argv)
    try:
        validate_covariance(cov)
    except ValueError as e:
        print(f'Error: {e}')
        sys.exit(1)

    random.seed(42)

    # Generate samples via two methods
    samples_scipy = sample_scipy(mean, cov, N)
    samples_manual, U = sample_manual(mean, cov, N)

    # Prepare PDF grid for contour plotting
    X, Y, Z = prepare_pdf_grid(mean, cov)

    # Create side-by-side subplots
    fig, axes = plt.subplots(1, 2, figsize=(5, 5))
    # Left: SciPy built-in sampling
    plot_samples(axes[0], samples_scipy, X, Y, Z, 'SciPy Multivariate Gaussian', color='lightcoral')
    # Right: Manual spectral decomposition sampling
    plot_samples(axes[1], samples_manual, X, Y, Z, 'Manual Spectral Sampling', color='mediumturquoise')

    # Draw eigenvector lines and mean marker on both plots
    # Set line length to twice the largest std deviation for visibility
    max_std = np.sqrt(np.max(np.linalg.eigvals(cov)))
    for ax in axes:
        # Dashed black lines for eigen directions
        plot_eigen_directions(ax, mean, U, length=2 * max_std,
                              color='black', lw=2, linestyle='--', label='Eigen direction')
        # Mark the mean with an 'x'
        ax.scatter(mean[0], mean[1], marker='x', color='black', s=50, label='Mean')
        ax.legend()

    # Overall figure title and layout adjustments
    fig.suptitle('Gaussian Sampling Comparison with Eigenvector Directions')
    plt.tight_layout(rect=[0, 0.03, 1, 0.95])
    plt.show()

main()
