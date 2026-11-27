import numpy as np
import matplotlib.pyplot as plt
from scipy import integrate, stats


# ---------- closed forms ----------

def renyi_gaussian(alpha, delta, sigma):
    alpha = np.asarray(alpha, dtype=float)
    return alpha * delta**2 / (2 * sigma**2)


def renyi_laplace(alpha, delta, lam):
    alpha = np.asarray(alpha, dtype=float)
    r = delta / lam
    out = np.empty_like(alpha)

    at_one = np.isclose(alpha, 1.0)
    out[at_one] = r + np.exp(-r) - 1  # KL divergence

    a = alpha[~at_one]
    # log of the bracket, computed with logaddexp to avoid overflow for large alpha
    log_bracket = np.logaddexp(
        np.log(a / (2 * a - 1)) + (a - 1) * r,
        np.log((a - 1) / (2 * a - 1)) - a * r,
    )
    out[~at_one] = log_bracket / (a - 1)
    return out


# ---------- numerical check: integrate P^alpha Q^(1-alpha) directly ----------

def renyi_numeric(logpdf_p, logpdf_q, alpha, lo=-60, hi=60):
    integrand = lambda x: np.exp(alpha * logpdf_p(x) + (1 - alpha) * logpdf_q(x))
    val, _ = integrate.quad(integrand, lo, hi, limit=400, points=[0.0])
    return np.log(val) / (alpha - 1)


def sanity_check():
    delta, sigma, lam = 1.0, 1.0, 1.0
    g_p = stats.norm(0, sigma).logpdf
    g_q = stats.norm(delta, sigma).logpdf
    l_p = stats.laplace(0, lam).logpdf
    l_q = stats.laplace(delta, lam).logpdf

    print(f"{'alpha':>6} | {'Gauss closed':>12} {'Gauss numeric':>13} | "
          f"{'Lap closed':>10} {'Lap numeric':>11}")
    for a in [1.5, 2.0, 5.0, 10.0]:
        print(f"{a:6.1f} | {renyi_gaussian(a, delta, sigma):12.5f} "
              f"{renyi_numeric(g_p, g_q, a):13.5f} | "
              f"{renyi_laplace(np.array([a]), delta, lam)[0]:10.5f} "
              f"{renyi_numeric(l_p, l_q, a):11.5f}")


# ---------- plots ----------

def main():
    sanity_check()

    alphas = np.linspace(1.0, 30.0, 600)
    fig, axes = plt.subplots(1, 2, figsize=(12, 4.8))

    # Gaussian: vary sigma, fixed delta = 1
    ax = axes[0]
    delta = 1.0
    for sigma in [1.0, 2.0, 4.0]:
        ax.plot(alphas, renyi_gaussian(alphas, delta, sigma),
                label=rf"$\sigma={sigma:g}$  (slope $\rho=\Delta^2/2\sigma^2={delta**2/(2*sigma**2):.3g}$)")
    ax.set_title(r"Gaussian: $D_\alpha(\mathcal{N}(0,\sigma^2)\,\|\,\mathcal{N}(\Delta,\sigma^2))$, $\Delta=1$")
    ax.set_xlabel(r"$\alpha$")
    ax.set_ylabel(r"$D_\alpha$")
    ax.grid(alpha=0.3)
    ax.legend(fontsize=9)

    # Laplace: vary lambda, fixed delta = 1
    ax = axes[1]
    for lam, color in zip([0.5, 1.0, 2.0], ["C0", "C1", "C2"]):
        ax.plot(alphas, renyi_laplace(alphas, delta, lam), color=color,
                label=rf"$\lambda={lam:g}$")
        ax.axhline(delta / lam, color=color, ls="--", lw=0.9,
                   label=rf"$D_\infty=\Delta/\lambda={delta/lam:g}$")
    ax.set_title(r"Laplace: $D_\alpha(\mathrm{Lap}(0,\lambda)\,\|\,\mathrm{Lap}(\Delta,\lambda))$, $\Delta=1$")
    ax.set_xlabel(r"$\alpha$")
    ax.set_ylabel(r"$D_\alpha$")
    ax.grid(alpha=0.3)
    ax.legend(fontsize=8, ncol=2)

    fig.tight_layout()
    fig.savefig("renyi_divergence_plots.png", dpi=150)
    plt.show()


if __name__ == "__main__":
    main()