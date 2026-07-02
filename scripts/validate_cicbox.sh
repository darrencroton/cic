#!/usr/bin/env bash
# Regression harness for cicbox. Run from the repo root:
#   ./scripts/validate_cicbox.sh
#
# Two layers of validation:
#  1. Exact regression: rebuild, run against known configs, diff byte-for-byte
#     against the reference snapshots captured in validation/reference/.
#  2. Scientific sanity: independent of exact reproducibility, check that the
#     Poisson-null catalogue's Xi2 (shot-noise-subtracted variance) is close
#     to 0, as it must be analytically for an unclustered point process. This
#     stays meaningful even if a future platform/compiler shift breaks exact
#     byte-for-byte reproduction of the reference snapshots.
#
# See PLAN.md for why exact reproduction of the original 2006 MR results
# isn't used as a validation target (likely input-data provenance drift, not
# a code issue - see CLAUDE.md).

set -u
cd "$(dirname "$0")/.."

fail=0

echo "=== building cicbox ==="
make clean >/dev/null 2>&1
if ! make cicbox 2>&1; then
	echo "BUILD FAILED"
	exit 1
fi

check_identical() {
	local desc="$1" got="$2" want="$3"
	if diff -q "$got" "$want" >/dev/null 2>&1; then
		echo "  OK    $desc"
	else
		echo "  FAIL  $desc (differs from validation/reference/)"
		fail=1
	fi
}

echo
echo "=== regression: real MR data (config/cicbox.in) ==="
./cicbox < config/cicbox.in > /tmp/cicbox_validate_MR.log 2>&1
for ext in 190.cor 200.cor 210.cor; do
	for suf in xiN SN vpf PN; do
		check_identical "$ext.$suf" "results/MR/galaxies.$ext.$suf" "validation/reference/MR/galaxies.$ext.$suf"
	done
done

echo
echo "=== regression: synthetic Poisson-null catalogues ==="
./cicbox < validation/config/poisson_modest.in > /tmp/cicbox_validate_modest.log 2>&1
./cicbox < validation/config/poisson_dense.in  > /tmp/cicbox_validate_dense.log  2>&1
for name in poisson_modest poisson_dense; do
	for suf in xiN SN vpf PN; do
		check_identical "$name.test.$suf" "results/validation/$name.test.$suf" "validation/reference/validation/$name.test.$suf"
	done
done

echo
echo "=== scientific sanity: Poisson-null Xi2 should be ~0 ==="
python3 - <<'EOF'
import sys
maxabs = 0.0
with open("results/validation/poisson_modest.test.xiN") as f:
    for line in f:
        parts = line.split()
        if len(parts) < 3:
            continue
        try:
            xi2 = float(parts[2])
        except ValueError:
            continue
        maxabs = max(maxabs, abs(xi2))
print(f"  max |Xi2| across all radius bins: {maxabs:.6f}")
if maxabs > 0.05:
    print("  FAIL  Xi2 deviates too far from 0 for a Poisson-null catalogue")
    sys.exit(1)
print("  OK    Xi2 stays close to 0, as expected for an unclustered field")
EOF
if [ $? -ne 0 ]; then fail=1; fi

echo
if [ "$fail" -eq 0 ]; then
	echo "ALL CHECKS PASSED"
	exit 0
else
	echo "SOME CHECKS FAILED - see above"
	exit 1
fi
