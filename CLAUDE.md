# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a research codebase implementing **Counts-in-Cells (CIC)** and **Void Probability Function (VPF)** analysis of galaxy clustering, written by Darren Croton, mostly between 2002 and 2010 (with a stray 2020 file). It is not a software product — it's an astrophysics PhD/postdoc working directory: research C/Fortran programs, one-off run configurations, raw/intermediate data, IDL plotting scripts, and a LaTeX paper draft. As of 2026-07-02 the directory has been reorganized into a more conventional layout (see Layout below) and put under git; before that it was a flat pile of ~150 files at the top level with no version control, no README, and no test suite. There is still no test suite or CI.

The core method used throughout: throw a large number of random spheres into a galaxy survey or simulation box, count galaxies enclosed in each, and build up the probability distribution P(N) of cell counts (and derived statistics — mean density, higher moments, the void probability P(0)) as a clustering diagnostic. Each `cic*` program is a variant of this method for a different dataset or feature set.

**Paths are stale.** Source files hardcode absolute paths from machines that no longer exist, e.g. `/afs/mpa/home/darren/workspace/cic/working/` (MPA institute AFS cluster) and `/Users/dcroton/Science/data/` / `/Users/darren/work/projects/cic/...`. These appear both as C `const char[]` path constants near the top of each `.c` file and inside `scripts/batch/*` job scripts. Anything that reads/writes data will need these updated before it can run on this machine — this is tracked as a follow-up task, not yet done.

**The build is currently broken**, unrelated to the reorg: the top-level `Makefile`'s `CC1 = gcc -arch i386` uses a 32-bit flag no current toolchain supports, and `makefile.box` was already broken before the reorg (references an undefined `$(FILE1)`, and `all` has no rule that produces `$(PROG)`). Fixing these is a separate follow-up task.

## Layout

- **`src/`** — the "current" generation of each program's source:
  - `cic_sdss.c` — CIC/VPF for the SDSS galaxy survey. Links against `my_query_mask_sdss.f` (survey mask lookup).
  - `cicbox.c` — CIC/VPF for a simulated galaxy box (e.g. the Millennium Run, "MR"). Driven by `cicmainbox.f`.
  - `cictype.c` — CIC with spectral-type/colour splitting (2dF survey). Driven by `cicmain.f`, which also contains 2dF survey-mask subroutines (`which_reg`, etc.).
  - `Makefile` (top level) builds `cic_sdss` from `src/cic_sdss.c` + `src/my_query_mask_sdss.f`; `makefile.box` (top level) is meant to build `cicbox` from `src/cicbox.c` but is broken (see above). There is no makefile for `cictype` in the current generation despite an archived prebuilt binary existing.
- **`mask/`** (was `sdss_files/`) — Fortran SDSS survey-mask routines (`query_mask.f`, `query_mask_sags.f`, `in_sdss_mask_sgle.f`). Not referenced by the current top-level `Makefile` — the mask routine actually linked into `cic_sdss` is `src/my_query_mask_sdss.f`, which itself contains a commented-out `query_mask_sags` program and a comment claiming a dependency on `iounix.f` / `in_sdss_mask.f`, neither of which exists anywhere in this tree. Kept live (not archived) because it's an unresolved dependency question, not obviously dead code — check here first if `cic_sdss` fails to link on `in_sdss_mask_`.
- **`config/`** — the `.in` parameter files each program reads from stdin (see below), e.g. `cic_sdss.in`, `cicbox.in`, and the historical per-dataset run configs (`cic_2df.in`, `cic_mock1.in`, `cictype0.in`...).
- **`scripts/batch/`** — batch job scripts and run wrappers: `batch0`–`batch5` are Sun Grid Engine (`#$ -e/-o`) submission scripts pointing at the old AFS cluster; `run0`–`run5` are their corresponding wrapper scripts; `runall` shows the historical invocation pattern (see below); `peder/` holds the same kind of batch scripts for a collaborator's runs.
- **`catalogues/`** — input galaxy catalogue data read by the programs. Mostly empty now; only `catalogues/MR/galaxies.all` is present.
- **`results/`** — by far the largest directory (~150 MB): program output (`.SN`/`.PN`/`.xiN`/`.vpf`/`.err` text files) organized by dataset/run name, PostScript/EPS figures, IDL (`.pro`) scripts that post-process the raw output into errors and plots (e.g. `calculateHVerror*.pro`, `check_cic_errors*.pro`), and a LaTeX paper fragment (`results/makefile` runs `latex`/`bibtex`/`dvips` to produce `paper.ps`; needs `paper.tex`, which isn't present — only `results/fixfigure.tex` is). Left largely untouched by the reorg since the `.pro` scripts use paths relative to this directory.
- **`archive/`** — gitignored, holds everything judged redundant during the 2026-07-02 reorg but kept on disk for recovery rather than deleted (per house rule: never delete, archive instead). Nothing in here is wired into the current build or referenced by `config/`/`scripts/`:
  - `archive/old/` — the entire former `old/` directory: earlier/parallel iterations of the same idea (`cic.c`, `cicdensity.c`, `cicdisk.c`, `cicG.c`, `cicsphere.c`, `cictype2.c`/`cictype3.c`/`cictype_box.c`/`cictype_bu.c`/`cictype_bu2.c`, VLC (volume-limited catalogue) builders `cic_buildVLC.c`/`checkVLC.c`, mock-catalogue readers `readmock.c`/`readmock2.c`/`mockread.f`), i.e. an informal version history kept as files rather than commits. `archive/old/Makefile` built `cictype` from `cictype.c` + `cicmain.f`; `archive/old/makefile.box` built `cicbox` from `cicbox.c` + `cicmainbox.f` using `f95f` (a compiler that doesn't exist on a modern machine). `archive/old/run_catalogues` is a `csh` script that built volume-limited catalogues via `cic_buildVLC`.
  - `archive/build-artifacts/` — prebuilt `.o` files and executables (`cic_sdss`, `cicbox`, `cictype`) that predate the reorg; all regenerable from `src/` once the build is fixed, not meaningful to keep tracked.
  - `archive/runfiles-logs/` — stale run logs/stdout/stderr from old batch jobs (`out0`–`out5`, `*_err`, `cic0.out`, `*.nca6`).
  - `archive/misc/` — `cic.tmproj` (an old TextMate project file), `2dfcolour.tar.gz` (a tarball duplicate of the already-extracted `results/2dfcolour2/`), and stray `.DS_Store` caches swept up before `.gitignore` existed.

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
make                    # builds cic_sdss from src/ (gcc -arch i386 for the C side, gfortran for the Fortran side) — currently fails, see Overview
make -f makefile.box    # intended to build cicbox from src/ — currently broken, see Overview
make clean              # top-level Makefile only
```

There is no build system beyond these small hand-written Makefiles (no autotools/CMake), and no test suite of any kind.

## Cross-language linking convention

The C programs call into Fortran subroutines using the gfortran name-mangling convention (lowercase name + trailing underscore), declared via `extern` at the top of each `.c` file, e.g. in `src/cic_sdss.c`:

```c
extern void in_sdss_mask_(double*,double*,float*,int*);
extern void locate_it_(float*,int*,float*,int*);
extern void read_sel_(char*,float*,float*,float*,int*);
```

These are implemented in the corresponding `.f` file compiled into the same binary (e.g. `src/my_query_mask_sdss.f` for `cic_sdss`). When tracing behavior across languages, grep for the trailing-underscore name in both the `.c` driver and the `.f` file to find the implementation.

## Notable repeated patterns

- Every `cic*.c` file has its own copy of `ran2` (the Numerical Recipes L'Ecuyer-with-Bays–Durham-shuffle RNG) and its `IM1`/`IM2`/... constants — there's no shared header, each program is fully self-contained.
- Survey/cosmology constants (`H0`, `omegaM`/`omega0`, `omegaL`/`lambda0`, speed of light, magnitude limits) are hardcoded `const` values near the top of each driver, not read from the `.in` files — check there first when a run's cosmology looks wrong.
- Output file extensions are meaningful and consistent across programs: `.xyz` (positions), `.xiN`, `.SN`, `.PN` (count statistics), `.vpf` (void probability function), `.err` (jackknife/error estimates).

## Known follow-up tasks (not yet done)

1. Fix the build: drop `-arch i386`, fix `makefile.box`, add a makefile for `cictype`.
2. Replace hardcoded absolute paths (AFS/old Mac paths) in `src/*.c` and `scripts/batch/*` with paths relative to this repo, or read from the `.in` config instead of compiled in.
3. Resolve whether `mask/` is a live dependency of `src/cic_sdss.c` (see the `iounix.f`/`in_sdss_mask.f` comment in `src/my_query_mask_sdss.f`) or safe to retire.
