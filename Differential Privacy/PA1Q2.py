import argparse
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

parser = argparse.ArgumentParser(prog="PA1Q2")
parser.add_argument('--data', type=str, required=True)
parser.add_argument('--eps', type=float, required=True)
parser.add_argument('--T', type=int, required=True)
parser.add_argument('--K', type=int, required=True)
parser.add_argument('--seed', type=int, required=True)
args = parser.parse_args()

eps = args.eps
points = pd.read_csv(args.data, comment='#', header=None).to_numpy()
T = args.T
K = args.K
np.random.seed(args.seed)
n = len(points)

if args.eps <= 0:
  parser.error("Parameter --eps must be strictly positive.")
if args.T < 4:
  parser.error("Parameter --T must be greater than 4.")
if not (2 <= args.K <= points.size):
  parser.error("Parameter --K should be less than number of data points and greater than 2")

t_vals = [int(np.ceil(T/4)), int(np.ceil(T/2)), int(np.ceil(3*T/4)), T]
us = np.random.uniform(-1, 1, K)
vs = np.random.uniform(-1, 1, K)
mu_init = np.array([(us+vs)/2, (us-vs)/2]).T

history_lloyd = []
history_dplloyd = []

mu = mu_init.copy()
for iter in range(1, T+1):
  distances = np.array([np.linalg.norm(mu[i] - points, axis=1) for i in range(K)])
  cluster = distances.argmin(axis=0)
  
  counts = np.bincount(cluster, minlength=K)
  new_mu = np.zeros((K, 2))
  
  for k in range(K):
    if counts[k] == 0:
      new_mu[k] = [0.0, 0.0]
    else:
      new_mu[k] = np.mean(points[cluster == k], axis=0)
      
  mu = new_mu
  
  if iter in t_vals:
    history_lloyd.append({'mu': mu.copy(), 'cluster': cluster.copy()})

mu = mu_init.copy()
eps_iter = eps / T
eps_count = eps_iter / 2
eps_sum = eps_iter / 2

sens_count = 2.0
sens_sum = 2.0
b1 = sens_count / eps_count
b2 = sens_sum / eps_sum

for iter in range(1, T+1):
  distances = np.array([np.linalg.norm(mu[i] - points, axis=1) for i in range(K)])
  cluster = distances.argmin(axis=0)
  
  counts = np.bincount(cluster, minlength=K)
  noisy_counts = counts + np.random.laplace(scale=b1, size=K)
  noisy_counts = np.maximum(noisy_counts, 1.0)
  
  exact_sums = np.zeros((K, 2))
  for k in range(K):
    if counts[k] > 0:
      exact_sums[k] = np.sum(points[cluster == k], axis=0)
      
  noisy_sums = exact_sums + np.random.laplace(scale=b2, size=exact_sums.shape)
  mu = noisy_sums / noisy_counts[:, np.newaxis]
  
  l1_norms = np.linalg.norm(mu, ord=1, axis=1)
  outside_box = l1_norms > 1.0
  mu[outside_box] = mu[outside_box] / l1_norms[outside_box, np.newaxis]
  
  if iter in t_vals:
    history_dplloyd.append({'mu': mu.copy(), 'cluster': cluster.copy()})

print(f"({eps_iter:.4f}, {b1:.4f}, {b2:.4f})")
print("Final K Centres (Standard Lloyd):")
for k, m in enumerate(history_lloyd[-1]['mu']):
  print(f"Cluster {k}: ({m[0]:.4f}, {m[1]:.4f})")
print("\nFinal K Centres (DP-Lloyd):")
for k, m in enumerate(history_dplloyd[-1]['mu']):
  print(f"Cluster {k}: ({m[0]:.4f}, {m[1]:.4f})")

fig, axes = plt.subplots(2, 4, figsize=(16, 8))
fig.suptitle(f"n={n}, K={K}, T={T}, ε={eps}, seed={args.seed}", fontsize=14)
cmap = plt.get_cmap('tab10')
colors = [cmap(j % 10) for j in range(K)]

for i, t in enumerate(t_vals):
  for row, algo_name, history in zip([0, 1], ['Lloyd', 'DP-Lloyd'], [history_lloyd, history_dplloyd]):
    ax = axes[row, i]
    curr_mu = history[i]['mu']
    curr_cluster = history[i]['cluster']
    
    for k in range(K):
      mask = curr_cluster == k
      ax.scatter(points[mask, 0], points[mask, 1], color=colors[k], alpha=0.3, s=15, edgecolors='none')
    
    for k in range(K):
      ax.scatter(curr_mu[k, 0], curr_mu[k, 1], color=colors[k], marker='*', s=180, edgecolors='black', linewidths=1.5, zorder=10, label=f'Cluster {k}' if (row == 0 and i == 0) else "")
        
    ax.set_title(f"{algo_name}, t = {t}", fontsize=11)
    ax.set_xlim(-1.1, 1.1)
    ax.set_ylim(-1.1, 1.1)
    ax.set_aspect('equal', adjustable='box')
    ax.grid(True, linestyle=':', alpha=0.4)
    
    if row == 1:
      ax.text(-1.0, -1.0, rf"$\epsilon'$={eps_iter:.3f}" "\n" rf"$b_1$={b1:.2f}" "\n" rf"$b_2$={b2:.2f}", fontsize=8, bbox=dict(facecolor='white', alpha=0.8, edgecolor='gray'))

handles, labels = axes[0, 0].get_legend_handles_labels()
center_handle = plt.Line2D([0], [0], marker='*', color='w', markeredgecolor='black', markerfacecolor='gray', markersize=14, linewidth=1.5, label='Cluster Centre')
handles.append(center_handle)
labels.append('Cluster Centre')
fig.legend(handles, labels, loc='lower center', ncol=K+1, bbox_to_anchor=(0.5, 0.02))

plt.tight_layout()
plt.subplots_adjust(bottom=0.15)
plt.show()