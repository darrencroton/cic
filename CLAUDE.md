# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a research codebase implementing **Counts-in-Cells (CIC)** and **Void Probability Function (VPF)** analysis of galaxy clustering, written by Darren Croton, mostly between 2002 and 2010 (with a stray 2020 file). It is not a software product — it's an astrophysics PhD/postdoc working directory: research C/Fortran programs, one-off run configurations, raw/intermediate data, IDL plotting scripts, and a LaTeX paper draft. As of 2026-07-02 the directory has been reorganized into a more conventional layout (see Layout below) and put under git; before that it was a flat pile of ~150 files at the top level with no version control, no README, and no test suite.

The core method used throughout: throw a large number of random spheres into a galaxy survey or simulation box, count galaxies enclosed in each, and build up the probability distribution P(N) of cell counts (and derived statistics — mean density, higher moments, the void probability P(0)) as a clustering diagnostic. Each `cic*` program is a variant of this method for a different dataset or feature set.

**`cicbox` is bug-fixed, modernized, validated, and optimized (2026-07-02) — see below.** `cic_sdss` and `cictype` have NOT been through this pass yet; their absolute paths and build are still broken (see Known follow-up tasks).

**Paths are stale in `cic_sdss.c`/`cictype.c`.** They hardcode absolute paths from machines that no longer exist, e.g. `/afs/mpa/home/darren/workspace/cic/working/` (MPA institute AFS cluster) and `/Users/dcroton/Science/data/`. (`cicbox.c`'s paths were already fixed to be repo-relative.) These also appear inside `scripts/batch/*` job scripts.

**The top-level build of `cic_sdss` is still broken**: `CC1 = gcc -arch i386` uses a 32-bit flag no current toolchain supports. `cicbox` builds and runs cleanly (see Build below).

## `cicbox`: status, bugs found, and how to validate changes

`cicbox` (`src/cicbox.c`) went through a full bug-fix/modernize/validate/optimize pass on 2026-07-02. Full detail and reasoning is archived at `archive/misc/PLAN-cicbox-2026-07-02.md` (not needed for day-to-day work, kept as historical record); summary:

**Real bugs found and fixed** (each verified against a golden-reference regression *and* an independent check — not just "diff changed as expected"):
1. **Silent Monte Carlo undercount at high sphere-occupancy** — `count[k][sphere]++` only fired if `sphere < max` (a fixed `1000`), but the `numgood` denominator incremented regardless, silently biasing every derived statistic low whenever a radius bin's mean occupancy approached/exceeded 1000. Confirmed on real data: `.190.cor`'s largest radius bin had `Nave` corrupted from ~1129 (true) down to ~151 (87% too low). Fixed by sizing the occupancy arrays (`count`/`PN`) dynamically from the densest VLC's expected peak occupancy with a large safety margin, with a defensive runtime check that would warn (never observed to fire) if still exceeded.
2. **Uninitialized `rsphere_volume`** used in a sphere-count sizing heuristic — not just theoretical UB: Clang at `-O2` on arm64 traps on it outright (confirmed via `lldb` backtrace). The buggy term was already always dominated by the surrounding clamp logic, so it was removed rather than initialized.
3. **`mu9` (9th cumulant) formula had a dimensionally-inconsistent term** — `7560.0*m3*m3*m2*m2*m2` has moment-degree 12, inconsistent with every other term across all of `mu2`..`mu10` (all ~40 other terms have degree exactly matching their own order). Fixed to the degree-consistent `m3*m2*m2*m2` (degree 9), gated behind `#define CIC_MU9_DEGREE_FIX` (default on) so the original behavior is still reachable for comparison. This is a best-effort correction, **not verified against a primary source** — affects `Xi9`/`S9` output only.
4. Unbounded `fscanf(..., "%s", ...)` reads into fixed buffers, unchecked `strcpy`/`strcat` path building, and a hard silent 500,000-galaxy-per-VLC ceiling with no bounds check — all hardened (bounded field widths, `snprintf`, dynamic per-VLC growable buffers).
5. `%i`-vs-`long` format-string mismatches (`fscanf`/`printf` reading/writing a `long` via `%i`) — silently harmless when this was compiled 32-bit in 2006 (`int`==`long`), but real data corruption risk on a 64-bit build. Fixed to `%li`.

**Optimization**: brute-force O(N_spheres × N_galaxies) neighbor search replaced with a uniform spatial grid (`src/spatial_grid.h`), rebuilt once per radius bin. This is *exact*, not approximate — same distance test, just skips galaxies whose cell can't be in range — verified bit-identical to brute force on both real data and a 200,000-galaxy synthetic benchmark, with a measured **35.5x speedup** (12.57s → 0.35s) that widens further at larger N. That benchmark catalogue (14MB, `validation/config/poisson_bench.in`) isn't checked in — regenerate with `python3 scripts/gen_poisson_catalogue.py --n 200000 --box 100.0 --seed 77 --out catalogues/validation/poisson_bench.all` before re-running it.

**Validation strategy**: exact reproduction of the original 2006 MR results turned out not to be achievable — count-level statistics (`Ndata`, `num[k]`, density, `num_spheres` per bin) match the 2006 log files exactly, but position-dependent statistics (`xiN`/`SN`/`vpf`/`PN`) diverge substantially. This was root-caused to *not* be a code bug: retained-galaxy count is a deterministic function of (N draws, threshold) independent of row order, so exact count matches are expected even if the catalogue's row order drifted since 2006 (unverifiable now, no historical checksum exists) — which is the most likely explanation. Given that, validation now uses:
- **Synthetic Poisson-null catalogues** (`validation/catalogues/poisson_*.all`, generated by `scripts/gen_poisson_catalogue.py`): for a true unclustered point process, every shot-noise-subtracted cumulant `Xi2`..`Xi10` should be ~0 analytically. This directly exercises the moment/cumulant formulas against a known answer.
- **Independent cross-implementation check**: a from-scratch Python brute-force re-implementation of the sphere-counting logic, used to confirm `cicbox`'s counts agree independent of any shared-bug risk (agreed to ~0.01% on the dense test case).
- **`scripts/validate_cicbox.sh`**: the standing regression harness — rebuilds, runs against both the real MR config and the synthetic catalogues, diffs byte-for-byte against `validation/reference/`, and checks the Poisson-null `Xi2 ≈ 0` property independent of exact reproducibility. Run this after any future change to `src/cicbox.c`.

## Layout

- **`src/`** — the "current" generation of each program's source:
  - `cic_sdss.c` — CIC/VPF for the SDSS galaxy survey. Links against `my_query_mask_sdss.f` (survey mask lookup). Not yet bug-fixed/validated; build currently broken (see above).
  - `cicbox.c` — CIC/VPF for a simulated galaxy box (e.g. the Millennium Run, "MR"). Self-contained (no Fortran linking). **Bug-fixed, modernized, validated, optimized** — see above. Uses `ran2.h` (shared RNG) and `spatial_grid.h` (neighbor-search acceleration).
  - `cictype.c` — CIC with spectral-type/colour splitting (2dF survey). Driven by `cicmain.f`, which also contains 2dF survey-mask subroutines (`which_reg`, etc.). Not yet bug-fixed/validated.
  - `ran2.h` — the Numerical Recipes L'Ecuyer RNG, shared (was duplicated verbatim in every `cic*.c`; `cicbox.c` now includes this instead). Verified platform-portable (identical output whether `long` is 32 or 64 bits).
  - `spatial_grid.h` — uniform cell-list spatial grid used by `cicbox.c` to accelerate its neighbor search; see above.
  - `Makefile` (top level) builds `cicbox` (default `make` target) and optionally `cic_sdss` (`make cic_sdss`, not validated, may not link — see above). There is no makefile for `cictype` yet.
- **`mask/`** (was `sdss_files/`) — Fortran SDSS survey-mask routines (`query_mask.f`, `query_mask_sags.f`, `in_sdss_mask_sgle.f`). Not referenced by the current top-level `Makefile` — the mask routine actually linked into `cic_sdss` is `src/my_query_mask_sdss.f`, which itself contains a commented-out `query_mask_sags` program and a comment claiming a dependency on `iounix.f` / `in_sdss_mask.f`, neither of which exists anywhere in this tree. Kept live (not archived) because it's an unresolved dependency question, not obviously dead code — check here first if `cic_sdss` fails to link on `in_sdss_mask_`.
- **`config/`** — the `.in` parameter files each program reads from stdin (see below), e.g. `cic_sdss.in`, `cicbox.in`, and the historical per-dataset run configs (`cic_2df.in`, `cic_mock1.in`, `cictype0.in`...).
- **`scripts/batch/`** — batch job scripts and run wrappers: `batch0`–`batch5` are Sun Grid Engine (`#$ -e/-o`) submission scripts pointing at the old AFS cluster; `run0`–`run5` are their corresponding wrapper scripts; `runall` shows the historical invocation pattern (see below); `peder/` holds the same kind of batch scripts for a collaborator's runs.
- **`scripts/analysis/`** — IDL (`.pro`) post-processing scripts that turn raw `cic*` output into errors/plots (e.g. `calculateHVerror*.pro`, `check_cic_errors*.pro`, `allresults.pro`), plus the template/reference data files they load (`*_template.dat`, `carltons_*.all`, `volume_effects*.txt`, `bias_numbers.txt`). Moved out of `results/` on 2026-07-02 so this source material stays under version control now that `results/` itself is gitignored (see below). Untouched/unmaintained otherwise — their `datadir` variables assume being run with a dataset directory under `results/` as the working context, same as before the move.
- **`scripts/validate_cicbox.sh`** — the `cicbox` regression harness (build + run against real and synthetic data + diff against `validation/reference/` + Poisson-null sanity check). Run this after any change to `src/cicbox.c`.
- **`scripts/gen_poisson_catalogue.py`** — generates the synthetic Poisson-null test catalogues used by the above.
- **`catalogues/`** — input galaxy catalogue data read by the programs. `catalogues/MR/galaxies.all` is the real Millennium-Run test data; `catalogues/validation/` holds synthetic Poisson-null test catalogues (see above), generated by `scripts/gen_poisson_catalogue.py`.
- **`validation/`** — `cicbox`'s validation assets: `config/` (the `.in` files for the synthetic tests), `reference/` (checked-in known-good output snapshots that `scripts/validate_cicbox.sh` diffs against).
- **`results/`** — **gitignored** (added 2026-07-02 — large, ~140 MB, and regenerable by re-running the programs; the small set of output snapshots actually needed for regression testing live in `validation/reference/` instead, not here). Still present on disk and still where the programs write their output: `.SN`/`.PN`/`.xiN`/`.vpf`/`.log` text files and PostScript/EPS/PDF figures, organized by dataset/run name (`MR/`, `sdss/`, `2dfcolour2/`, etc.), plus `validation/` (this directory's own test output). If you need the pre-2026-07-02 historical output that isn't reproducible any other way, check `git show 5a5171c:results/...` (the commit before this became gitignored) or ask — it wasn't deleted, just untracked.
- **`docs/`** — `NEXT_STEPS.md` (what's left to do — read this first in a new session), `paper/` (the LaTeX paper fragment moved out of `results/` alongside the `.pro` scripts: `fixfigure.tex`, `makefile` — incomplete, missing `paper.tex`, which isn't present anywhere in this tree).
- **`archive/`** — gitignored, holds everything judged redundant but kept on disk for recovery rather than deleted (per house rule: never delete, archive instead). Nothing in here is wired into the current build or referenced by `config/`/`scripts/`:
  - `archive/old/` — the entire former `old/` directory: earlier/parallel iterations of the same idea (`cic.c`, `cicdensity.c`, `cicdisk.c`, `cicG.c`, `cicsphere.c`, `cictype2.c`/`cictype3.c`/`cictype_box.c`/`cictype_bu.c`/`cictype_bu2.c`, VLC (volume-limited catalogue) builders `cic_buildVLC.c`/`checkVLC.c`, mock-catalogue readers `readmock.c`/`readmock2.c`/`mockread.f`), i.e. an informal version history kept as files rather than commits. `archive/old/Makefile` built `cictype` from `cictype.c` + `cicmain.f`; `archive/old/makefile.box` built `cicbox` from `cicbox.c` + `cicmainbox.f` using `f95f` (a compiler that doesn't exist on a modern machine). `archive/old/run_catalogues` is a `csh` script that built volume-limited catalogues via `cic_buildVLC`.
  - `archive/build-artifacts/` — prebuilt `.o` files and executables (`cic_sdss`, `cicbox`, `cictype`) that predate the reorg; all regenerable from `src/` once the build is fixed, not meaningful to keep tracked.
  - `archive/runfiles-logs/` — stale run logs/stdout/stderr from old batch jobs (`out0`–`out5`, `*_err`, `cic0.out`, `*.nca6`).
  - `archive/misc/` — `cic.tmproj` (an old TextMate project file), `2dfcolour.tar.gz` (a tarball duplicate of the already-extracted `results/2dfcolour2/`), stray `.DS_Store` caches, `makefile.box` (superseded — folded into the top-level `Makefile`), and `PLAN-cicbox-2026-07-02.md` (the implementation plan for the `cicbox` pass above — full reasoning, kept as historical record; `docs/NEXT_STEPS.md` is the up-to-date one to read).

## How the programs are invoked

Each `cic*` binary reads a positional-parameter text file from stdin (not command-line flags), e.g.:

```
./cic_sdss < config/cic_sdss.in
./cicbox < config/cicbox.in
```

`.in` files are plain text with one (or a few space-separated) value(s) per line and an inline comment describing the field, e.g. `config/cic_sdss.in`:

```
sdss_gal.5.ngp        filename
sdss/                 get-data-from
sdss/                 put-result-to
0.5 101.6 24          rmin-rmax-bins
...
```

`cicbox.in` chains multiple magnitude-range/dilution blocks separated by `----` lines, terminated by `end`. Historical invocations (see `scripts/batch/runall`, `archive/old/run_catalogues`) also used `-Wl,-T` and redirected the `.in` file: `./cic -Wl,-T < ./runfiles/AA_mock_corr.in` (paths in those scripts still reflect the pre-reorg layout and the old AFS cluster — not yet updated).

## Build

```
make                    # builds ./cicbox (default target) - clean, -Wall -Wextra, no warnings
make cic_sdss           # builds cic_sdss - NOT validated, may not link (see Overview)
make clean
```

Run `cicbox` from the repo root (its data/result paths are relative):

```
./cicbox < config/cicbox.in                        # real MR data
./cicbox < validation/config/poisson_modest.in      # synthetic Poisson-null test
./scripts/validate_cicbox.sh                        # full regression + sanity harness
```

There is no build system beyond the hand-written `Makefile` (no autotools/CMake). `cicbox` has a real regression/validation suite (see above); `cic_sdss`/`cictype` do not yet.

## Cross-language linking convention

The C programs call into Fortran subroutines using the gfortran name-mangling convention (lowercase name + trailing underscore), declared via `extern` at the top of each `.c` file, e.g. in `src/cic_sdss.c`:

```c
extern void in_sdss_mask_(double*,double*,float*,int*);
extern void locate_it_(float*,int*,float*,int*);
extern void read_sel_(char*,float*,float*,float*,int*);
```

These are implemented in the corresponding `.f` file compiled into the same binary (e.g. `src/my_query_mask_sdss.f` for `cic_sdss`). When tracing behavior across languages, grep for the trailing-underscore name in both the `.c` driver and the `.f` file to find the implementation.

## Notable repeated patterns

- `cic_sdss.c`/`cictype.c` still have their own inline copy of `ran2` (the Numerical Recipes L'Ecuyer-with-Bays–Durham-shuffle RNG) and its `IM1`/`IM2`/... constants, historically duplicated verbatim in every `cic*.c`; `cicbox.c` now uses the shared `src/ran2.h` instead (see above) — worth doing the same for the others when they get their turn.
- Survey/cosmology constants (`H0`, `omegaM`/`omega0`, `omegaL`/`lambda0`, speed of light, magnitude limits) are hardcoded `const` values near the top of each driver, not read from the `.in` files — check there first when a run's cosmology looks wrong.
- Output file extensions are meaningful and consistent across programs: `.xyz` (positions), `.xiN`, `.SN`, `.PN` (count statistics), `.vpf` (void probability function), `.err` (jackknife/error estimates).

## Known follow-up tasks (not yet done)

1. Apply the same bug-fix/modernize/validate/optimize pass to `cic_sdss` and `cictype` that `cicbox` already went through (see above). `docs/NEXT_STEPS.md` has the fuller task list.
2. Fix `cic_sdss`'s build: drop `-arch i386`.
3. Replace hardcoded absolute paths (AFS/old Mac paths) in `src/cic_sdss.c`/`src/cictype.c` and `scripts/batch/*` with paths relative to this repo, or read from the `.in` config instead of compiled in.
4. Resolve whether `mask/` is a live dependency of `src/cic_sdss.c` (see the `iounix.f`/`in_sdss_mask.f` comment in `src/my_query_mask_sdss.f`) or safe to retire.
5. Independently verify the `mu9` cumulant correction (`CIC_MU9_DEGREE_FIX` in `src/cicbox.c`) against a primary source — it's currently a best-effort fix based on internal dimensional-consistency analysis, not a checked derivation.
