import sys
import argparse
import numpy as np
import scipy.stats
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon
from scipy.spatial import ConvexHull
from pypoman import compute_polytope_vertices

parser = argparse.ArgumentParser(prog="PA1Q1")
parser.add_argument('--eps', type=float, required=True)
parser.add_argument('--delta', type=float, required=True)
parser.add_argument('--sens', type=float, required=True)
args = parser.parse_args()

if args.eps <= 0 or args.sens <= 0:
    parser.error("Parameters --eps and --sens must be strictly positive.")
if not (0 < args.delta < 1):
    parser.error("Parameter --delta must be in the range (0, 1).")

eps = args.eps
delta = args.delta
sens = args.sens

fig, ax = plt.subplots(figsize=(8, 8))

expeps = np.exp(eps)
A = np.array([
    [-1, -expeps],
    [expeps, 1],
    [1, expeps],
    [-expeps, -1],
    [-1, 0],
    [1, 0],
    [0, -1],
    [0, 1]
])
v = np.array([delta-1, delta+expeps, delta+expeps, delta-1, 0, 1, 0, 1]).T

vertices = np.array(compute_polytope_vertices(A, v))
hull = ConvexHull(vertices)
sorted_vertices = vertices[hull.vertices]
feasible_region = Polygon(
    sorted_vertices, closed=True, 
    facecolor='lightgrey', edgecolor='black', alpha=0.6, 
    label=r'$(\epsilon, \delta)$-DP Feasible Region'
)

print(r"The symmetry under ($\alpha$, $\beta$) $\leftrightarrow$ ($\beta$, $\alpha$) is mathematically expected because the ($\epsilon$, $\delta$)-DP guarantee is inherently symmetric with respect to adjacent datasets x and x'. Swapping the null and alternative hypotheses, which effectively swaps the region R with its complement R^c, simply interchanges the definitions of Type I and Type II errors, yielding an identical set of constraints.")
print()

t_vals_laplace = np.linspace(-eps + 1e-4, eps - 1e-4, 1000)
alpha_laplace = 0.5 * np.exp((-eps + t_vals_laplace) / 2)
beta_laplace = 0.5 * np.exp((-eps - t_vals_laplace) / 2)

print(r"The curve is independent of $\Delta$ because the mechanism scales the noise distribution strictly proportional to the sensitivity as $\lambda$ is proportional to $\Delta$ which basically takes the $\Delta$ factor common from noise and query while calculating Mechanism, and thus the Type I and Type II error probabilities remains completely constant for a given $\epsilon$.")
print()

sigma = (sens * np.sqrt(2 * np.log(2 / delta))) / eps
t_vals_gauss = np.linspace(-10, 10, 5000)

alpha_gauss = scipy.stats.norm.cdf((t_vals_gauss * sigma / sens) - (sens / (2 * sigma)))
beta_gauss = scipy.stats.norm.cdf(-(t_vals_gauss * sigma / sens) - (sens / (2 * sigma)))

ax.add_patch(feasible_region)
ax.plot(alpha_laplace, beta_laplace, label=rf'Laplace ($\epsilon$={eps})', color='blue', linewidth=2)
ax.plot(alpha_gauss, beta_gauss, label=rf'Gaussian ($\epsilon$={eps}, $\delta$={delta})', color='red', linestyle='--', linewidth=2)

ax.set_aspect('equal', adjustable='box')
ax.set_xlim(-0.05, 1.05)
ax.set_ylim(-0.05, 1.05)
ax.set_xlabel(r'Type I Error $\alpha$', fontsize=12)
ax.set_ylabel(r'Type II Error $\beta$', fontsize=12)
ax.set_title(r'Differential Privacy Hypothesis Testing Trade-off Curves', fontsize=14, pad=15)
ax.grid(True, linestyle=':', alpha=0.7)
ax.legend(loc='upper right', fontsize=10, framealpha=0.9)

plt.tight_layout()
plt.show()

print(r"The curve depends solely on the combined scalar \epsilon / \sqrt{2 \ln(2/\delta)}. It is independent of \Delta because the noise standard deviation scales directly with \Delta, perfectly canceling it out (similar to the Laplace mechanism). Furthermore, when \epsilon is very small, changes in \delta do not shift the curve much, but at larger \epsilon values, varying \delta produces an observable difference.")
print()