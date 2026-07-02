// Uniform spatial grid (cell list) for accelerating the "how many galaxies
// fall within radius r of this point" query that dominates cicbox's
// runtime. Brute force is O(N_spheres * N_galaxies) per radius bin; this
// makes it O(N_spheres * <galaxies in a ~3x3x3 cell neighborhood>), which
// scales with local density instead of total catalogue size.
//
// Correctness: grid_count_within() checks the exact same condition
// (dx*dx+dy*dy+dz*dz < radius_sq) against the exact same galaxies a brute
// force scan would - it only skips galaxies whose cell is provably outside
// the query sphere's bounding box. For a fixed sphere center and radius,
// this returns bit-identical counts to brute force, by construction. See
// PLAN.md for how this was validated (diffed against brute-force output).

#ifndef CIC_SPATIAL_GRID_H
#define CIC_SPATIAL_GRID_H

#include <stdlib.h>

typedef struct {
	long dim;              // grid is dim x dim x dim cells covering [0,boxsize]^3
	float cell_size;
	long *cell_start;      // length dim^3+1: prefix-sum offsets into `order`
	long *order;           // length n: galaxy indices grouped by cell
} SpatialGrid;

static long grid_cell_coord(const SpatialGrid *g, float v)
{
	long c = (long)(v / g->cell_size);
	if (c < 0) c = 0;
	if (c >= g->dim) c = g->dim - 1;
	return c;
}

// Build a grid over n galaxies (x[0..n-1], y[...], z[...]) covering a cube
// of side `boxsize`, with the given cell size (typically ~ the query radius
// this grid will be used for - rebuild per radius bin).
static void grid_build(SpatialGrid *g, const float *x, const float *y, const float *z,
                        long n, float boxsize, float cell_size)
{
	g->cell_size = (cell_size > 0.0f) ? cell_size : 1.0f;
	g->dim = (long)(boxsize / g->cell_size) + 1;
	if (g->dim < 1) g->dim = 1;

	long ncells = g->dim * g->dim * g->dim;
	g->cell_start = malloc((ncells + 1) * sizeof(long));
	g->order = malloc((n > 0 ? n : 1) * sizeof(long));

	long *cell_of = malloc((n > 0 ? n : 1) * sizeof(long));
	long *count = calloc(ncells, sizeof(long));

	for (long i = 0; i < n; i++) {
		long cx = grid_cell_coord(g, x[i]);
		long cy = grid_cell_coord(g, y[i]);
		long cz = grid_cell_coord(g, z[i]);
		long c = (cx * g->dim + cy) * g->dim + cz;
		cell_of[i] = c;
		count[c]++;
	}

	g->cell_start[0] = 0;
	for (long c = 0; c < ncells; c++) g->cell_start[c + 1] = g->cell_start[c] + count[c];

	long *cursor = malloc(ncells * sizeof(long));
	for (long c = 0; c < ncells; c++) cursor[c] = g->cell_start[c];
	for (long i = 0; i < n; i++) {
		long c = cell_of[i];
		g->order[cursor[c]++] = i;
	}

	free(cell_of);
	free(count);
	free(cursor);
}

static void grid_free(SpatialGrid *g)
{
	free(g->cell_start);
	free(g->order);
	g->cell_start = NULL;
	g->order = NULL;
}

// Count galaxies within `radius` (radius_sq = radius*radius) of (xr,yr,zr).
// Identical result to a brute-force scan of all n galaxies with the same
// "dx*dx+dy*dy+dz*dz < radius_sq" test.
static int grid_count_within(const SpatialGrid *g, const float *x, const float *y, const float *z,
                              float xr, float yr, float zr, float radius, float radius_sq)
{
	long cx0 = grid_cell_coord(g, xr - radius), cx1 = grid_cell_coord(g, xr + radius);
	long cy0 = grid_cell_coord(g, yr - radius), cy1 = grid_cell_coord(g, yr + radius);
	long cz0 = grid_cell_coord(g, zr - radius), cz1 = grid_cell_coord(g, zr + radius);

	int cnt = 0;
	for (long cx = cx0; cx <= cx1; cx++) {
		for (long cy = cy0; cy <= cy1; cy++) {
			for (long cz = cz0; cz <= cz1; cz++) {
				long c = (cx * g->dim + cy) * g->dim + cz;
				for (long idx = g->cell_start[c]; idx < g->cell_start[c + 1]; idx++) {
					long i = g->order[idx];
					float dx = x[i] - xr, dy = y[i] - yr, dz = z[i] - zr;
					float dsq = dx * dx + dy * dy + dz * dz;
					if (dsq < radius_sq) cnt++;
				}
			}
		}
	}
	return cnt;
}

#endif // CIC_SPATIAL_GRID_H
