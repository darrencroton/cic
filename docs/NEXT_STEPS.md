# Next steps

Read this first when picking this project back up. It's a plain task list, roughly ordered by priority within each section, written so a new session (human or Claude) can pick any item and go. Background/reasoning for anything about `cicbox` is in `CLAUDE.md`; the full blow-by-blow of that work is archived at `archive/misc/PLAN-cicbox-2026-07-02.md` if you need it.

## Where things stand (2026-07-02)

- Directory reorganized into a conventional layout, git-initialized, pushed to GitHub (public).
- `cicbox` — fully bug-fixed, modernized, validated, and optimized (~35x faster, bit-exact vs brute force). This is the reference for what "done" looks like for the other two programs.
- `cic_sdss`, `cictype` — untouched beyond the directory reorg. Still have hardcoded absolute paths, unfixed builds, and unaudited bugs.
- `results/` is gitignored (large, regenerable) — see `CLAUDE.md` for what that means and where the small checked-in reference outputs actually live (`validation/reference/`).

## 1. Give `cic_sdss` and `cictype` the same treatment as `cicbox`

This is the main outstanding work. For each program, roughly the same sequence that worked for `cicbox`:

1. **Fix the build.** `cic_sdss`: drop `-arch i386` from the `Makefile` and see what breaks — it links against `my_query_mask_sdss.f`, which references `iounix.f`/`in_sdss_mask.f` that don't exist anywhere in this tree (see the `mask/` note below). `cictype` doesn't have a `Makefile` at all yet; write one (it links against `cicmain.f`).
2. **Fix hardcoded absolute paths** in `src/cic_sdss.c`/`src/cictype.c` (`ext_data`/`ext_result` constants, same pattern `cicbox.c` had) and in the batch scripts that reference them (`scripts/batch/*`).
3. **Read the source fully before touching it** — don't assume `cicbox`'s specific bugs (the `max=1000` undercount, the uninitialized `rsphere_volume`, the `mu9` typo) exist in these too; they're separate codebases that happen to share a lineage. Look for the same *categories* of issue (uninitialized variables, array bounds vs. actual data size, `%i`/`long` format mismatches, unchecked `fscanf`) but verify each one concretely rather than porting the fix blind. `cictype.c` additionally has its own radix-sort implementation (`radix`/`radix_sort`) that hasn't been looked at at all.
4. **Build a validation strategy per program.** `cicbox`'s Poisson-null approach (synthetic uniform-random catalogue, checking `Xi2`..`Xi10` ≈ 0) generalizes directly to `cic_sdss`/`cictype` for their core counting logic, but both have survey masks/geometry layered on top (angular selection, completeness) that a plain box test won't exercise — you'll likely want a second synthetic test with a known simple mask (e.g. a full-sky or simple rectangular patch) to check the mask-handling path specifically.
5. **Resolve the `mask/` question** (see `CLAUDE.md`): is `mask/query_mask.f` etc. the actual missing dependency for `cic_sdss`, a different/older implementation, or dead reference material? Check before assuming you need to write `in_sdss_mask_` from scratch.

## 2. Loose ends from the `cicbox` pass

- **Verify the `mu9` fix against a primary source.** `CIC_MU9_DEGREE_FIX` in `src/cicbox.c` is a best-effort correction based on internal dimensional-consistency checking (every term in a cumulant-order-N formula must have moment-degree exactly N; one term in the original `mu9` didn't). It has not been checked against Croton's own derivation, a paper, or a textbook. If you have access to the original derivation, verify and either confirm the fix or correct it — then update the comment in `src/cicbox.c` to say it's verified.
- **Consider Stage E (parallelization)** for `cicbox` if the spatial-grid speedup (~35x) ever isn't enough at whatever scale you're running at. The architecture for this without breaking bit-exact reproducibility is sketched in `archive/misc/PLAN-cicbox-2026-07-02.md`: draw all sphere centers for a radius bin serially first (preserves the RNG sequence), then parallelize the now-independent, RNG-free counting step. Not done because the algorithmic fix alone was sufficient — benchmark before adding this complexity.

## 3. Testing / CI

- **Add a GitHub Actions workflow** that runs `./scripts/validate_cicbox.sh` on push/PR. Cheap to add now that this is on GitHub, and it's the only thing standing between "silent regression" and "caught immediately" for `cicbox`. Template: checkout, `make`, run the script, fail the build on nonzero exit.
- Once `cic_sdss`/`cictype` have their own `scripts/validate_*.sh` (per section 1), add those to the same workflow.
- `cicbox`'s current tests are integration-level (run the whole program, check output). Consider unit-level tests too — e.g. `ran2()` against known reference values from Numerical Recipes, `spatial_grid.h`'s `grid_count_within` against a hand-computed small case — if you want faster/finer-grained failure signals than "the whole program's output changed."

## 4. Repo hygiene

- **No LICENSE file.** This is now a public GitHub repo with no stated license, which legally means "all rights reserved, no one may use this" by default — decide what you actually want (MIT/BSD-3 are the common choices for research code) and add one. This is a decision only you can make, not something to pick automatically.
- **`scripts/analysis/` (57 IDL `.pro` scripts) is unaudited.** These were pulled out of `results/` (which is now gitignored) purely to keep them under version control — nobody has checked whether they still work, whether IDL is even available to run them, or whether any are actually still useful vs. superseded. If nobody's touched these in ~20 years, worth a decision: keep as historical reference, or actively port anything still useful to Python and archive the rest.
- **`docs/paper/` is an incomplete LaTeX draft** — `fixfigure.tex` and a `makefile`, but no `paper.tex` (referenced by the makefile, not present anywhere in this tree). Either the source was lost, or this fragment was never the full paper. Worth a decision on whether it's worth reconstructing or should just be archived.
- **`archive/` currently holds ~40 files of legacy code variants** (`archive/old/`) plus assorted build artifacts and logs. Nothing depends on it and it's gitignored, so there's no urgency, but at some point it's worth a look to see if anything in there is actually still worth referencing vs. safe to drop from local disk entirely.
- **`catalogues/` has no real SDSS or 2dF data**, only the Millennium-Run test catalogue and the synthetic validation ones. If/when you work on `cic_sdss`/`cictype`, you'll need to source real catalogue data from wherever it currently lives (not in this repo).
