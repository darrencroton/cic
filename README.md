# cic — Counts-in-Cells / Void Probability Function

Galaxy clustering analysis code (Counts-in-Cells and Void Probability Function statistics), written by Darren Croton, mostly 2002–2010. Originally an astrophysics PhD/postdoc working directory — research C/Fortran programs, one-off run configurations, IDL plotting scripts, and a LaTeX paper draft, all accumulated in one place rather than structured as a software project.

As of 2026-07-02 the directory has been reorganized, put under version control, and `cicbox` (the simulation-box variant) has been bug-fixed, modernized, validated, and optimized. The other two variants (`cic_sdss`, `cictype`) haven't had that pass yet.

## What this does

Throw a large number of random spheres into a galaxy survey or a simulated galaxy box, count how many galaxies fall inside each one, and build up the probability distribution P(N) of those counts. From that distribution: mean density, the void probability P(0), and shot-noise-subtracted higher moments (skewness, kurtosis, ...) — standard clustering diagnostics. There are three variants for different datasets:

- **`cicbox`** — a simulated box (e.g. the Millennium Run). Working, tested, the one to use as a reference for what "done" looks like here.
- **`cic_sdss`** — the SDSS galaxy survey. Not yet fixed up.
- **`cictype`** — the 2dF survey with spectral-type/colour splitting. Not yet fixed up.

## Quick start

```bash
make                            # builds ./cicbox
./cicbox < config/cicbox.in     # runs it against the real Millennium-Run test data
./scripts/validate_cicbox.sh    # full regression + scientific sanity check
```

Run `cicbox` from the repo root — its input/output paths (`catalogues/`, `results/`) are relative.

## Where things are

See `CLAUDE.md` for the full technical layout, build details, and the list of bugs found/fixed in `cicbox` (with evidence for each). See `docs/NEXT_STEPS.md` for what's left to do — start there if you're picking this back up.

## Status

- `cicbox`: builds clean, bug-fixed, validated against synthetic known-answer test catalogues, ~35x faster than the original brute-force approach at scale. See `CLAUDE.md`.
- `cic_sdss` / `cictype`: not yet touched — same treatment as `cicbox` is the main outstanding work (`docs/NEXT_STEPS.md`).
- No CI yet.
