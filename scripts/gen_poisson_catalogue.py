#!/usr/bin/env python3
"""Generate a spatially-uniform-random (Poisson) point catalogue for
validating cicbox's counts-in-cells statistics against a known analytic
answer: a true Poisson process has Var(N) = E[N] and all higher cumulants
of the count distribution equal the mean, so cicbox's shot-noise-subtracted
Xi2..Xi10 should be ~0 (within Monte Carlo sampling noise) and P(0) should
match exp(-mean) exactly. See PLAN.md / CLAUDE.md for why.

Output format matches catalogues/*/galaxies.all: x y z mag col (five
columns, space-separated), one row per point. mag is fixed well inside
any sane magnitude cut so every point is always selected; col is unused
by cicbox and set to a constant.
"""
import argparse
import random


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--n", type=int, required=True, help="number of points")
    p.add_argument("--box", type=float, required=True, help="box side length")
    p.add_argument("--seed", type=int, default=42)
    p.add_argument("--mag", type=float, default=-20.0)
    p.add_argument("--out", required=True)
    args = p.parse_args()

    rng = random.Random(args.seed)
    with open(args.out, "w") as f:
        for _ in range(args.n):
            x = rng.uniform(0.0, args.box)
            y = rng.uniform(0.0, args.box)
            z = rng.uniform(0.0, args.box)
            f.write(f"{x:15.7f}{y:15.7f}{z:15.7f}{args.mag:15.7f}{0.5:15.7f}\n")

    density = args.n / args.box**3
    print(f"wrote {args.n} points in a {args.box}^3 box to {args.out}")
    print(f"density = {density:.6f}")


if __name__ == "__main__":
    main()
