// Counts in Cells - box
// Latest version: 23/12/02
// Darren Croton


#include <math.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <stdlib.h>
#include <assert.h>

#include "ran2.h"
#include "spatial_grid.h"

// KNOWN ISSUE, best-effort fix (unverified against a primary source): the
// mu9 (9th cumulant) formula's last term, as originally written, was
// "7560.0*m3*m3*m2*m2*m2" - moment-degree 12 (subscripts 3+3+2+2+2), which
// is inconsistent with every other term in mu2..mu10 (every one of the
// other ~40 terms has degree exactly matching its own cumulant order; mu9's
// terms must all be degree 9). The degree-consistent correction below drops
// one m3 factor ("m3*m2*m2*m2", degree 3+2+2+2=9), matching the analogous
// position/pattern in the internally-consistent mu10 formula. This changes
// Xi9/S9 output only. Set to 0 to reproduce the original (buggy) behavior
// for comparison. See PLAN.md / CLAUDE.md for the full derivation.
#define CIC_MU9_DEGREE_FIX 1

const char ext_data[] = "catalogues/";      // relative to repo root — run cicbox from there
const char ext_result[] = "results/";       // relative to repo root — run cicbox from there
const char ext_all[] = ".all";
const char ext_xyz[] = ".xyz";
const char ext_xiN[] = ".xiN";
const char ext_SN[] = ".SN";
const char ext_PN[] = ".PN";
const char ext_vpf[] = ".vpf";
const char ext_log[] = ".log";

const int num_spheres_min = 1000;                      // MINIMUM NUMBER OF SPHERES TO USE - typical 1000
const double pi = 3.141592654;
const double light = 299790.0;		                   // IN km/s


int main(void)

{
	int Ndata, num[16], bins, i, k, a, ok, seed;
	int *count[16];                       // count[k] is malloc'd once max_bound is known (see below)
	SpatialGrid grid[16];                 // rebuilt once per radius bin, per VLC (see below)
	int sphere, done, flag, klf, around, outahere;

	long num_spheres, num_spheres_max, numgood, seed1, *seedp1;
	long max_bound;                       // runtime bound on sphere occupancy — see comment where it's computed

	float rmin, rmax, density, mean_sep, radius[100], keep[16], step, M1, M2, boxsize, mean_sepc;
	float radius_sq, volume, Mlim1[16], Mlim2[16], MM, M1c, M2c;
	float max_density, xtmp, ytmp, ztmp;
	static float xr, yr, zr, match[16], col;
	float *x[16], *y[16], *z[16];         // grown with realloc as each VLC's data file is read (see below)
	long xyz_cap[16];                     // current allocated capacity per VLC

	double *PN, Pp, Nave, m2, m3, m4, m5, m6, m7, m8, m9, m10, chi, PG, Pratio;
	double mu2, mu3, mu4, mu5, mu6, mu7, mu8, mu9, mu10;
	double Xi2, Xi3, Xi4, Xi5, Xi6, Xi7, Xi8, Xi9, Xi10, S3, S4, S5, S6, S7, S8, S9, S10;

	time_t t0, t1, t2, ta, tb;

	char outfile[16][50], DATA[50], dfile[300], directory[100], directory2[100], comment[500];

	FILE *fp_log[16], *fp_data, *fp_xiN[16], *fp_SN[16], *fp_PN[16], *fp_vpf[16];
	

	// READ INPUT PARAMETERS & DETERMINE VALUES

	fscanf(stdin, "%49s %499s", DATA, comment);                      // DATAFILES
	fscanf(stdin, "%99s %499s", directory2, comment);                // WHERE INPUT COMES FROM
	fscanf(stdin, "%99s %499s", directory, comment);                 // WHERE OUTPUT WILL GO
	fscanf(stdin, "%f %f %i %499s", &rmin, &rmax, &bins, comment);   // SMALLEST & LARGEST SPHERE RADII AND # OF BINS
   fscanf(stdin, "%f %499s", &boxsize, comment);                                // SIDE LENGTH OF BOX
	fscanf(stdin, "%li %499s", &num_spheres_max, comment);           // NUMBER OF RANDOM SPHERES
	fscanf(stdin, "%i %499s", &seed, comment);                      // RANDOM SEED
	seed1=seed; seedp1=&seed1;

	klf=0;
	for(;;) {

		fscanf(stdin, "%499s", comment);
		if ((strcmp(comment,"end")==0) || (klf>=16)) break;

		fscanf(stdin, "%49s %499s", outfile[klf], comment);                   // VPF OUTPUT FILE EXTENSION
		fscanf(stdin, "%f %f %499s", &Mlim1[klf], &Mlim2[klf], comment);     // ABS MAG LIMITS - FAINT/BRIGHT
		fscanf(stdin, "%f %499s", &keep[klf], comment);                      // PERCENTAGE OF GALAXIES TO KEEP - FOR DILUTIONS
		fscanf(stdin, "%f %499s", &match[klf], comment);                     // 2DF MEAN GALAXY SEPERATION TO MATCH, 0.0=NO MATCH

		klf++;

	}

	for (i=0;i<klf;i++) {
		snprintf(dfile, sizeof(dfile), "%s%s%s%s%s", ext_result, directory, DATA, outfile[i], ext_log);
		if ((fp_log[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open log file %i \n", i);
			return(1);
		}
	}
	
	printf("\n*******************************************************************\n");
	
	printf("\n\nCounts in Cells - %i VLCs total\n", klf);
	for (i=0;i<klf;i++) { fprintf(fp_log[i], "\nCounts in Cells %i\n\n", i); fflush(fp_log[i]); }
	time(&t0);
	

	// LOOP OVER ALL RUNS AND INITILIZE VLC's

	max_density = 0.0;
	printf("\n\n");
	for (k=0;k<klf;k++) {
	
		printf("*******************************************************************\n");

		// READ MOCK DATA POINTS
		
		if (match[k]==0.0) {
					
			printf("\nreading data points\n"); fflush(stdout);
			fprintf(fp_log[k], "\nreading data points\n");fflush(fp_log[k]);
		}
				
		else {
					
			printf("\nreading mock and matching to 2df mean galaxy seperation %f\n", match[k]);
			fprintf(fp_log[k], "\nreading mock and matching to 2df mean galaxy seperation %f\n", match[k]); fflush(fp_log[k]);
		}
				
		around=0; outahere=0; mean_sepc=0.0; step=0.1; flag=0; M1=Mlim1[k]; M2=Mlim2[k];

		// initial guess at capacity; grown with realloc below if the file has more
		// qualifying rows than this - removes the old hard 500,000-galaxy ceiling
		xyz_cap[k] = 65536;
		x[k] = malloc(xyz_cap[k] * sizeof(float));
		y[k] = malloc(xyz_cap[k] * sizeof(float));
		z[k] = malloc(xyz_cap[k] * sizeof(float));
		if (x[k] == NULL || y[k] == NULL || z[k] == NULL) {
			fprintf(stderr, "Couldn't allocate initial x/y/z[%i] buffers\n", k);
			return(1);
		}

		for (;;) {

			snprintf(dfile, sizeof(dfile), "%s%s%s%s", ext_data, directory2, DATA, ext_all);
			if ((fp_data = fopen(dfile, "r")) == NULL) {
				fprintf(stderr, "Couldn't open data file 002\n\t%s\n", dfile);
				return(1);			}

			i=0;
			for (;;) {

				int nread = fscanf(fp_data, "%f %f %f %f %f", &xtmp, &ytmp, &ztmp, &MM, &col);
				if (nread == EOF) break;
				if (nread != 5) {
					fprintf(stderr, "WARNING: malformed row in %s (expected 5 fields, got %i) - stopping read early\n", dfile, nread);
					break;
				}

				if ( (MM<M1) && (MM>M2) ) {
					if (i >= xyz_cap[k]) {
						xyz_cap[k] *= 2;
						x[k] = realloc(x[k], xyz_cap[k] * sizeof(float));
						y[k] = realloc(y[k], xyz_cap[k] * sizeof(float));
						z[k] = realloc(z[k], xyz_cap[k] * sizeof(float));
						if (x[k] == NULL || y[k] == NULL || z[k] == NULL) {
							fprintf(stderr, "Couldn't grow x/y/z[%i] buffers to %li\n", k, xyz_cap[k]);
							return(1);
						}
					}
					x[k][i] = xtmp; y[k][i] = ytmp; z[k][i] = ztmp;
					i++;
				}

			}

			fclose(fp_data);


			// WORK OUT MEAN SEPERATON AND STUFF
			Ndata = i;
			volume = pow(boxsize,3.0);
			density = 1.0*Ndata/volume;
			mean_sep = pow(density,-1.0/3.0);
			
			// LEAVE LOOP IF GOT IT
			printf("%f\t%f\t%f\n", M1, M2, mean_sep); fprintf(fp_log[k], "%f\t%f\t%f\n", M1, M2, mean_sep); fflush(fp_log[k]);

			if (fabs(mean_sep-match[k])<fabs(mean_sepc-match[k])) { M1c=M1; M2c=M2; mean_sepc=mean_sep; }
			if ((fabs(mean_sep-match[k])<(mean_sep*mean_sep/25000.0)) || (outahere==1) || (match[k]==0.0)) break;
				
			// OTHERWISE MOVE MAG RANGES TO MATCH
			if (mean_sep<match[k]) {
				if (flag==2) step=0.5*step;
				flag=1;
				M1=M1-step; M2=M2-step;
			}
			else {
				if (flag==1) step=0.5*step;
				flag=2;
				M1=M1+step; M2=M2+step;
			}
				
			if (around>25) {
				M1=M1c; M2=M2c; outahere=1;
				printf("abort! using "); fprintf(fp_log[k], "abort! using "); fflush(fp_log[k]);
			}
			else around++;
				
		}

		// NOW RANDOMLY DILUTE IF REQUIRED
		a=0;   
		for (i=0;i<Ndata;i++) {
			x[k][a] = x[k][i];
			y[k][a] = y[k][i];
			z[k][a] = z[k][i];
				
			if (ran2(seedp1)<keep[k]) a++;

		}
		
		num[k]=a;
		
	
		// WRITE VLC CATALOGUE TO FILE FOR FUTURE USE
	
/*  		strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[k]); strcat(dfile,ext_xyz); */
/*  		if ((fp_xyz = fopen(dfile, "w")) == NULL) { */
/*  			fprintf(stderr, "Couldn't open data file 004\n"); */
/*  			return(1); */
/*  		} */

/*  		fprintf(fp_xyz, "%i\n", num[k]);  */
/*  		for (a=0;a<num[k];a++) { */

/*  			fprintf(fp_xyz, "%f\t%f\t%f\t1.0\t0.0\n", x[k][a], y[k][a], z[k][a]); */

/*  		} */
/*  		fflush(fp_xyz); fclose(fp_xyz); */
  	
	
		// DETERMINE RADIUS BINS AND OTHER MISC STUFF
	
		for (i=0;i<bins;i++) radius[i]=rmin*pow(10,log10(rmax/rmin)*i/(bins-1));
		
		volume = pow(boxsize,3.0);
		density = 1.0*num[k]/volume;
		mean_sep = pow(density,-1.0/3.0);
		if (density > max_density) max_density = density;


		// COMFERM PARAMETERS

		printf("\ndata file: %s%s\n", DATA, ext_all);
		printf("output file: %s%s%s\n", directory, DATA, outfile[k]);
	
		printf("\nrandom seed: %i\n", seed);
	
		printf("\nmaximum number of spheres: %li\n", num_spheres_max);
		printf("rmin, rmax, bins: %f  %f  %i\n", rmin, rmax, bins);
		printf("VLC absolute magnititude limits :\t%f %f\n", Mlim1[k], Mlim2[k]);
		if (match[k]>0.0)	printf("matched in magnitude range :\t\t%f %f\n", M1, M2);
	
		printf("\ntotal volume:  %10.2f\n", volume);
		printf("number of galaxies in VLC: %i\n", num[k]);
		if (keep[k]<1.0) printf("catalogue diluted by %f\n", keep[k]);
		
		printf("average density and mean galaxy seperation:\t\t%f\t%f\n\n", density, mean_sep);	

		fprintf(fp_log[k], "\ndata file: %s%s\n", DATA, ext_all);
		fprintf(fp_log[k], "output file: %s%s%s\n", directory, DATA, outfile[k]);
	
		fprintf(fp_log[k], "\nrandom seed: %i\n", seed);

		fprintf(fp_log[k], "\nmaximum number of spheres: %li\n", num_spheres_max);
		fprintf(fp_log[k], "rmin, rmax, bins: %f  %f  %i\n", rmin, rmax, bins);
		fprintf(fp_log[k], "VLC absolute magnititude limits :\t%f %f\n", Mlim1[k], Mlim2[k]);
		if (match[k]>0.0)	fprintf(fp_log[k], "matched in magnitude range :\t\t%f %f\n", M1, M2);

		fprintf(fp_log[k], "\ntotal volume:  %f\n", volume);
		fprintf(fp_log[k], "number of galaxies in VLC: %i\n", num[k]);
		if (keep[k]<1.0) fprintf(fp_log[k], "catalogue diluted by %f\n", keep[k]);
		
		fprintf(fp_log[k], "average density and mean galaxy seperation:\t\t%f\t%f\n\n", density, mean_sep);

		fflush(fp_log[k]);
		
	}

	// SIZE THE PER-SPHERE OCCUPANCY ARRAYS (count[k][], PN[]) FROM THE ACTUAL DATA
	//
	// BUG FIX (was: fixed "const int max = 1000"): a sphere whose galaxy count
	// reached this bound was silently dropped from count[]/PN[] while still
	// counting toward the numgood denominator, biasing every derived statistic
	// low for any radius bin where the mean occupancy approached/exceeded 1000
	// (confirmed to actually happen with real inputs — see PLAN.md). Size the
	// bound instead from the densest VLC's expected peak occupancy at rmax,
	// with a large safety margin, so overflow cannot occur for any physically
	// reasonable input. A defensive check further down still guards against it.
	max_bound = (long)(max_density * (4.0/3.0)*pi*pow(rmax,3.0) * 3.0) + 1000;
	if (max_bound < 200) max_bound = 200;                 // .PN file always writes the first 200 entries
	for (k=0;k<klf;k++) {
		count[k] = malloc(max_bound * sizeof(int));
		if (count[k] == NULL) {
			fprintf(stderr, "Couldn't allocate count[%i] (max_bound=%li)\n", k, max_bound);
			return(1);
		}
	}
	PN = malloc(max_bound * sizeof(double));
	if (PN == NULL) {
		fprintf(stderr, "Couldn't allocate PN (max_bound=%li)\n", max_bound);
		return(1);
	}

	printf("*******************************************************************\n\n");


	// START TIMER
	
	time(&t1); 
	printf("\ninitilization took %4.2f minutes\n", (t1-t0)/60.0);
	for (i=0;i<klf;i++) { fprintf(fp_log[i], "\ninitilization took %f minutes\n", (t1-t0)/60.0); fflush(fp_log[i]); }

	
	// OPEN UP FILES FOR WRITING	

	for (i=0;i<klf;i++) {
		
		snprintf(dfile, sizeof(dfile), "%s%s%s%s%s", ext_result, directory, DATA, outfile[i], ext_xiN);
		if ((fp_xiN[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open data file 005\n");
			return(1);
		}

		snprintf(dfile, sizeof(dfile), "%s%s%s%s%s", ext_result, directory, DATA, outfile[i], ext_SN);
		if ((fp_SN[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open data file 005\n");
			return(1);
		}

		snprintf(dfile, sizeof(dfile), "%s%s%s%s%s", ext_result, directory, DATA, outfile[i], ext_PN);
		if ((fp_PN[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open data file 006\n");
			return(1);
		}

		snprintf(dfile, sizeof(dfile), "%s%s%s%s%s", ext_result, directory, DATA, outfile[i], ext_vpf);
		if ((fp_vpf[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open data file 005\n");
			return(1);
		}

	}

	
	// CALCULATE COUNTS
	
	printf("\nDetermining counts\n\n");
	for (i=0;i<klf;i++) { fprintf(fp_log[i], "Determining counts\n\n"); fflush(fp_log[i]); }	
	
	done=0;			
	for (a=0;a<bins;a++) {    					// LOOP OVER ALL RADII
  
		time(&ta);
		
		for (k=0;k<klf;k++) for (i=0;i<max_bound;i++) count[k][i]=0.0;
		radius_sq = radius[a]*radius[a];
/* 		radius_sq = radius[a]*radius[a]*pow(0.8,-2.0/3.0); */
		num_spheres = floor(1000000.0/radius[a]);
		if (num_spheres > num_spheres_max) num_spheres = num_spheres_max;
		if (num_spheres < num_spheres_min) num_spheres = num_spheres_min;
		if (radius[a]>boxsize/2.0) done=1;
		
		printf("bin %i: %li spheres r = %6.3f .. ", a, num_spheres, radius[a]); fflush(stdout);
		for (i=0;i<klf;i++) { fprintf(fp_log[i], "bin %i: %li spheres r=%f .. ", a, num_spheres, radius[a]); fflush(fp_log[i]); }

		// build one spatial grid per VLC for this radius bin (cell size ~ radius[a]) so the
		// per-sphere galaxy count below doesn't have to brute-force scan every galaxy -
		// see src/spatial_grid.h for why this is exact, not approximate
		for (k=0;k<klf;k++) grid_build(&grid[k], x[k], y[k], z[k], num[k], boxsize, radius[a]);

		for (numgood=0;numgood<num_spheres;numgood++) {                     // LOOP OVER ALL SPHERES
			
			if (done==1) break;
				
			do {                                              // GET RANDOM SPHERE
	
				ok=1;
				xr = ran2(seedp1)*boxsize;
				yr = ran2(seedp1)*boxsize;
				zr = ran2(seedp1)*boxsize;
	
				if ((xr-radius[a]<0.0) || (xr+radius[a]>boxsize) || (yr-radius[a]<0.0) || (yr+radius[a]>boxsize) || (zr-radius[a]<0.0) || (zr+radius[a]>boxsize)) {
/* 				if ((xr-radius[a]*pow(0.8,-1.0/3.0)<0.0) || (xr+radius[a]*pow(0.8,-1.0/3.0)>boxsize) || */
/* 					(yr-radius[a]*pow(0.8,-1.0/3.0)<0.0) || (yr+radius[a]*pow(0.8,-1.0/3.0)>boxsize) || */
/* 					(zr-radius[a]*pow(0.8,-1.0/3.0)<0.0) || (zr+radius[a]*pow(0.8,-1.0/3.0)>boxsize)) { */
					ok=0;
				}	
									
			} while (ok==0);    // IF STILL OK THEN CONTINUE
			
			// NOW COUNT GALAXIES INSIDE SPHERE
			
			for (k=0;k<klf;k++) {                              // LOOP OVER ALL VLC'S

				sphere = grid_count_within(&grid[k], x[k], y[k], z[k], xr, yr, zr, radius[a], radius_sq);

				if (sphere<max_bound) count[k][sphere]++;
				else fprintf(stderr, "WARNING: sphere occupancy %i exceeded safety bound %li (bin %i, VLC %i) - sample dropped, statistics for this bin are biased. Increase the safety margin in max_bound's computation.\n", sphere, max_bound, a, k);
			}

		}  // NEXT SPHERE

		for (k=0;k<klf;k++) grid_free(&grid[k]);

			
		// CALCULATE CIC STATISTIC

		for (k=0;k<klf;k++) {
			
			if (numgood>0) {
			
				// CALCULATE PN
				for (i=0;i<max_bound;i++) PN[i]=(1.0*count[k][i])/(1.0*numgood);

				// CALCULATE Pp AND Nave
				Nave=0.0;
				for (i=0;i<max_bound;i++) Nave = Nave + i*PN[i];
				Pp = exp(-Nave);

				// CALCULATE XiJ  (J=2-10)
				if (Nave>0.0) {
				
					m2=m3=m4=m5=m6=m7=m8=m9=m10=0.0;
					for (i=0;i<max_bound;i++) {
						m2 = m2 + PN[i]*pow(i/Nave-1.0,2.0);
						m3 = m3 + PN[i]*pow(i/Nave-1.0,3.0);
						m4 = m4 + PN[i]*pow(i/Nave-1.0,4.0);
						m5 = m5 + PN[i]*pow(i/Nave-1.0,5.0);
						m6 = m6 + PN[i]*pow(i/Nave-1.0,6.0);
						m7 = m7 + PN[i]*pow(i/Nave-1.0,7.0);
						m8 = m8 + PN[i]*pow(i/Nave-1.0,8.0);
						m9 = m9 + PN[i]*pow(i/Nave-1.0,9.0);
						m10 = m10 + PN[i]*pow(i/Nave-1.0,10.0);
					}
			
					mu2 = m2;
					mu3 = m3;
					mu4 = m4 - 3.0*m2*m2;
					mu5 = m5 - 10.0*m3*m2;
					mu6 = m6 - 15.0*m4*m2 - 10.0*m3*m3 + 30.0*m2*m2*m2;
					mu7 = m7 - 21.0*m5*m2 - 35.0*m4*m3 + 210.0*m3*m2*m2;
					mu8 = m8 - 28.0*m6*m2 - 56.0*m5*m3 - 35.0*m4*m4 + 420.0*m4*m2*m2 + 560.0*m3*m3*m2 - 630.0*m2*m2*m2*m2;
#if CIC_MU9_DEGREE_FIX
					mu9 = m9 - 36.0*m7*m2 - 84.0*m6*m3 - 126.0*m5*m4 + 756.0*m5*m2*m2 + 2520.0*m4*m3*m2 + 560.0*m3*m3*m3 - 7560.0*m3*m2*m2*m2;
#else
					mu9 = m9 - 36.0*m7*m2 - 84.0*m6*m3 - 126.0*m5*m4 + 756.0*m5*m2*m2 + 2520.0*m4*m3*m2 + 560.0*m3*m3*m3 - 7560.0*m3*m3*m2*m2*m2;
#endif
					mu10 = m10 - 45.0*m8*m2 - 120.0*m7*m3 - 210.0*m6*m4 + 1260.0*m6*m2*m2 - 126.0*m5*m5 + 5040.0*m5*m3*m2 + 3150.0*m4*m4*m2 + 4200.0*m4*m3*m3 - 18900.0*m4*m2*m2*m2 - 37800.0*m3*m3*m2*m2 + 22680.0*m2*m2*m2*m2*m2;
					
					Xi2 = mu2 - pow(Nave,-1.0);
					Xi3 = mu3 - 3.0*Xi2*pow(Nave,-1.0) - pow(Nave,-2.0);
					Xi4 = mu4 - 7.0*Xi2*pow(Nave,-2.0) - 6.0*Xi3*pow(Nave,-1.0) - pow(Nave,-3.0);
					Xi5 = mu5 - 15.0*Xi2*pow(Nave,-3.0) - 25.0*Xi3*pow(Nave,-2.0) - 10.0*Xi4*pow(Nave,-1.0) - pow(Nave,-4.0);
					Xi6 = mu6 - 31.0*Xi2*pow(Nave,-4.0) - 90.0*Xi3*pow(Nave,-3.0) - 65.0*Xi4*pow(Nave,-2.0) - 15.0*Xi5*pow(Nave,-1.0) - pow(Nave,-5.0);
					Xi7 = mu7 - 63.0*Xi2*pow(Nave,-5.0) - 301.0*Xi3*pow(Nave,-4.0) - 350.0*Xi4*pow(Nave,-3.0) - 140.0*Xi5*pow(Nave,-2.0) - 21.0*Xi6*pow(Nave,-1.0) - pow(Nave,-6.0);
					Xi8 = mu8 - 127.0*Xi2*pow(Nave,-6.0) - 966.0*Xi3*pow(Nave,-5.0) - 1701.0*Xi4*pow(Nave,-4.0) - 1050.0*Xi5*pow(Nave,-3.0) - 266.0*Xi6*pow(Nave,-2.0) - 28.0*Xi7*pow(Nave,-1.0) - pow(Nave,-7.0);
					Xi9 = mu9 - 255.0*Xi2*pow(Nave,-7.0) - 3025.0*Xi3*pow(Nave,-6.0) - 7770.0*Xi4*pow(Nave,-5.0) - 6951.0*Xi5*pow(Nave,-4.0) - 2646.0*Xi6*pow(Nave,-3.0) - 462.0*Xi7*pow(Nave,-2.0) - 36.0*Xi8*pow(Nave,-1.0) - pow(Nave,-8.0);
					Xi10 = mu10 - 511.0*Xi2*pow(Nave,-8.0) - 9330.0*Xi3*pow(Nave,-7.0) - 34105.0*Xi4*pow(Nave,-6.0) - 42525.0*Xi5*pow(Nave,-5.0) - 22827.0*Xi6*pow(Nave,-4.0) - 5880.0*Xi7*pow(Nave,-3.0) - 750.0*Xi8*pow(Nave,-2.0) - 45.0*Xi9*pow(Nave,-1.0) - pow(Nave,-9.0);

					S3 = Xi3/pow(Xi2,2.0);
					S4 = Xi4/pow(Xi2,3.0);
					S5 = Xi5/pow(Xi2,4.0);
					S6 = Xi6/pow(Xi2,5.0);
					S7 = Xi7/pow(Xi2,6.0);
					S8 = Xi8/pow(Xi2,7.0);
					S9 = Xi9/pow(Xi2,8.0);
					S10 = Xi10/pow(Xi2,9.0);

					// CALCULATE GAUSSIAN, HIGHER ORDER AND REDUCED VPF STATISTICS
			
					PG = exp(-1.0*Nave + 0.5*Nave*Nave*Xi2);
					Pratio=PN[0]*Pp/(PG*PG);
					if (PN[0]>0.0) chi=-1.0*log(PN[0])/Nave; else chi=0.0;

				}
			
				else Xi2=Xi3=Xi4=Xi5=Xi6=Xi7=Xi8=Xi9=Xi10=S3=S4=S5=S6=S7=S8=S9=S10=PG=Pratio=chi=0.0;
			}

			else {
				for (i=0;i<max_bound;i++) PN[i]=0.0;
				Pp=PG=Pratio=chi=Nave=0.0;
				Xi2=Xi3=Xi4=Xi5=Xi6=Xi7=Xi8=Xi9=Xi10=S3=S4=S5=S6=S7=S8=S9=S10=0.0;
			}

			// WRITE TO FILE
		
			fprintf(fp_xiN[k], "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", a, radius[a], Xi2, Xi3, Xi4, Xi5, Xi6, Xi7, Xi8, Xi9, Xi10); fflush(fp_xiN[k]);
			fprintf(fp_SN[k], "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", a, radius[a], S3, S4, S5, S6, S7, S8, S9, S10); fflush(fp_SN[k]);
			fprintf(fp_vpf[k], "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", a, radius[a], PN[0], Pp, Nave, Xi2, Pratio, chi); fflush(fp_vpf[k]);
			fprintf(fp_PN[k], "%i\t%f\t", a, radius[a]); for (i=0;i<200;i++) fprintf(fp_PN[k], "%f\t",PN[i]); fprintf(fp_PN[k], "\n"); fflush(fp_PN[k]);

		}
		
		
		// MISC OUTPUT
		
		time(&tb);
		
		printf("time: %6.2f min\n", (tb-ta)/60.0);
		
		for (k=0;k<klf;k++) { fprintf(fp_log[k], "time: %f min\n", (tb-ta)/60.0); fflush(fp_log[k]); }
		
	}           // NEXT RADIUS

	
	time(&t2);  // CONTINUE TIMER

	
	// OUTPUT RUN INFORMATION
	
	printf("\nCiCs took %5.3f hours\n", (t2-t1)/3600.0); fflush(stdout);	
	
	for (k=0;k<klf;k++) {

		fprintf(fp_log[k], "\nCiCs took %f hours\n", (t2-t1)/3600.0); fflush(fp_log[k]);
	
		fprintf(fp_xiN[k], "\nbin\tradius\t\tXi2\t\tXi3\t\tXi4\t\tXi5\t\tXi6\t\tXi7\t\tXi8\t\tXi9\t\tXi10\n");
		fprintf(fp_SN[k], "\nbin\tradius\t\tS3\t\tS4\t\tS5\t\tS6\t\tS7\t\tS8\t\tS9\t\tS10\n");
		fprintf(fp_vpf[k], "\nbin\tradius\t\tP0\t\tPp\t\tNave\t\tXi2\t\tPratio\t\treduced VPF\n");
		
		fprintf(fp_log[k], "\ninit runtime :\t%f minutes\n", (t1-t0)/60.0);
		fprintf(fp_log[k], "P0 runtime :\t%f hours\n", (t2-t1)/3600.0);
		fprintf(fp_log[k], "\nOutput to file .... %s%s%s\n\n", directory, DATA, outfile[k]); fflush(fp_log[k]);

		fclose(fp_log[k]); fclose(fp_xiN[k]); fclose(fp_SN[k]); fclose(fp_PN[k]); fclose(fp_vpf[k]);
		free(count[k]);
		free(x[k]); free(y[k]); free(z[k]);

	}
	free(PN);

	exit(0);
	
}





