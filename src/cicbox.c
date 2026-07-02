// Counts in Cells - box
// Latest version: 23/12/02
// Darren Croton


#include <math.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <stdlib.h>
#include <assert.h>

#define IM1 2147483563
#define IM2 2147483399
#define AM (1.0/IM1)
#define IMM1 (IM1-1)
#define IA1 40014
#define IA2 40692
#define IQ1 53668
#define IQ2 52774
#define IR1 12211
#define IR2 3791
#define NTAB 32
#define NDIV (1+IMM1/NTAB)
#define EPS 1.2e-7
#define RNMX (1.0-EPS)

float ran2(long *idum);

const char ext_data[] = "/Users/darren/work/projects/cic/catalogues/";
const char ext_result[] = "/Users/darren/work/projects/cic/results/";
const char ext_all[] = ".all";
const char ext_xyz[] = ".xyz";
const char ext_xiN[] = ".xiN";
const char ext_SN[] = ".SN";
const char ext_PN[] = ".PN";
const char ext_vpf[] = ".vpf";
const char ext_log[] = ".log";

const int max = 1000;                                  // MAXIMUM PN
const int num_spheres_min = 1000;                      // MINIMUM NUMBER OF SPHERES TO USE - typical 1000
const double pi = 3.141592654;
const double light = 299790.0;		                   // IN km/s


main()

{
	int Ndata, num[16], bins, i, j, k, a, b, c, ok, yep, seed, count[16][max];
	int sphere, done, flag, klf, around, outahere;

	long num_spheres, num_spheres_max, rp, numgood, seed1, *seedp1;

	float rmin, rmax, density, mean_sep, radius[100], bin, keep[16], step, M1, M2, boxsize, mean_sepc;
	float radius_sq, dr_sq, volume, rsphere_volume, d, Mlim1[16], Mlim2[16], MM, pv, M1c, M2c;
	static float xr, yr, zr, match[16], col;
	static float x[16][500000], y[16][500000], z[16][500000];

	double PN[max], Pp, Nave, m2, m3, m4, m5, m6, m7, m8, m9, m10, chi, PG, Pratio;
	double mu2, mu3, mu4, mu5, mu6, mu7, mu8, mu9, mu10, k2, k3, k4, k5, k6, k7, k8, k9, k10;
	double Xi2, Xi3, Xi4, Xi5, Xi6, Xi7, Xi8, Xi9, Xi10, S3, S4, S5, S6, S7, S8, S9, S10;
		
	time_t t0, t1, t2, ta, tb;
	
	char outfile[16][50], DATA[50], dfile[100], directory[100], directory2[100], comment[500];

	FILE *fp_log[16], *fp_xyz, *fp_data, *fp_xiN[16], *fp_SN[16], *fp_PN[16], *fp_vpf[16];
	

	// READ INPUT PARAMETERS & DETERMINE VALUES

	fscanf(stdin, "%s %s", &DATA, &comment);                      // DATAFILES
	fscanf(stdin, "%s %s", &directory2, &comment);                // WHERE INPUT COMES FROM
	fscanf(stdin, "%s %s", &directory, &comment);                 // WHERE OUTPUT WILL GO
	fscanf(stdin, "%f %f %i %s", &rmin, &rmax, &bins, &comment);  // SMALLEST & LARGEST SPHERE RADII AND # OF BINS
   fscanf(stdin, "%f %s", &boxsize, &comment);                                // SIDE LENGTH OF BOX
	fscanf(stdin, "%i %s", &num_spheres_max, &comment);           // NUMBER OF RANDOM SPHERES
	fscanf(stdin, "%i %s", &seed, &comment);                      // RANDOM SEED
	seed1=seed; seedp1=&seed1;

	klf=0;
	for(;;) {

		fscanf(stdin, "%s", &comment);
		if ((strcmp(comment,"end")==0) || (klf>=16)) break;
			
		fscanf(stdin, "%s %s", &outfile[klf], &comment);                   // VPF OUTPUT FILE EXTENSION
		fscanf(stdin, "%f %f %s", &Mlim1[klf], &Mlim2[klf], &comment);     // ABS MAG LIMITS - FAINT/BRIGHT
		fscanf(stdin, "%f %s", &keep[klf], &comment);                      // PERCENTAGE OF GALAXIES TO KEEP - FOR DILUTIONS
		fscanf(stdin, "%f %s", &match[klf], &comment);                     // 2DF MEAN GALAXY SEPERATION TO MATCH, 0.0=NO MATCH

		klf++;
		
	}

	for (i=0;i<klf;i++) {
		strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[i]); strcat(dfile,ext_log);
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

		for (;;) {

			strcpy(dfile,ext_data); strcat(dfile,directory2); strcat(dfile,DATA); strcat(dfile,ext_all);
			if ((fp_data = fopen(dfile, "r")) == NULL) {
				fprintf(stderr, "Couldn't open data file 002\n\t%s\n", dfile);
				return(1);			}
		
			i=0;  
			for (;;) {
		
				fscanf(fp_data, "%f %f %f %f %f", &x[k][i], &y[k][i], &z[k][i], &MM, &col);
				if (feof(fp_data)) break;
				
				if ( (MM<M1) && (MM>M2) ) i++;
				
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
			

		// COMFERM PARAMETERS

		printf("\ndata file: %s%s\n", DATA, ext_all);
		printf("output file: %s%s%s\n", directory, DATA, outfile[k]);
	
		printf("\nrandom seed: %i\n", seed);
	
		printf("\nmaximum number of spheres: %i\n", num_spheres_max);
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

		fprintf(fp_log[k], "\nmaximum number of spheres: %i\n", num_spheres_max);
		fprintf(fp_log[k], "rmin, rmax, bins: %f  %f  %i\n", rmin, rmax, bins);
		fprintf(fp_log[k], "VLC absolute magnititude limits :\t%f %f\n", Mlim1[k], Mlim2[k]);
		if (match[k]>0.0)	fprintf(fp_log[k], "matched in magnitude range :\t\t%f %f\n", M1, M2);

		fprintf(fp_log[k], "\ntotal volume:  %f\n", volume);
		fprintf(fp_log[k], "number of galaxies in VLC: %i\n", num[k]);
		if (keep[k]<1.0) fprintf(fp_log[k], "catalogue diluted by %f\n", keep[k]);
		
		fprintf(fp_log[k], "average density and mean galaxy seperation:\t\t%f\t%f\n\n", density, mean_sep);

		fflush(fp_log[k]);
		
	}

	printf("*******************************************************************\n\n");

	
	// START TIMER	
	
	time(&t1); 
	printf("\ninitilization took %4.2f minutes\n", (t1-t0)/60.0);
	for (i=0;i<klf;i++) { fprintf(fp_log[i], "\ninitilization took %f minutes\n", (t1-t0)/60.0); fflush(fp_log[i]); }

	
	// OPEN UP FILES FOR WRITING	

	for (i=0;i<klf;i++) {
		
		strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[i]); strcat(dfile,ext_xiN);
		if ((fp_xiN[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open data file 005\n");
			return(1);
		}

		strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[i]); strcat(dfile,ext_SN);
		if ((fp_SN[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open data file 005\n");
			return(1);
		}

		strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[i]); strcat(dfile,ext_PN);
		if ((fp_PN[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open data file 006\n");
			return(1);
		}

		strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[i]); strcat(dfile,ext_vpf);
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
		
		for (k=0;k<klf;k++) for (i=0;i<max;i++) count[k][i]=0.0;
		radius_sq = radius[a]*radius[a];
/* 		radius_sq = radius[a]*radius[a]*pow(0.8,-2.0/3.0); */
		num_spheres = floor(10.0*volume/rsphere_volume);
		if (num_spheres < floor(1000000.0/radius[a])) num_spheres = floor(1000000.0/radius[a]);
		if (num_spheres > num_spheres_max) num_spheres = num_spheres_max; 
		if (num_spheres < num_spheres_min) num_spheres = num_spheres_min;
		if (radius[a]>boxsize/2.0) done=1;
		
		printf("bin %i: %i spheres r = %6.3f .. ", a, num_spheres, radius[a]); fflush(stdout);
		for (i=0;i<klf;i++) { fprintf(fp_log[i], "bin %i: %i spheres r=%f .. ", a, num_spheres, radius[a]); fflush(fp_log[i]); }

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

				sphere=0;
				for (i=0;i<num[k];i++) {                        // LOOP OVER ALL GALAXIES
					dr_sq = (x[k][i]-xr)*(x[k][i]-xr) + (y[k][i]-yr)*(y[k][i]-yr) + (z[k][i]-zr)*(z[k][i]-zr);
					if (dr_sq < radius_sq) sphere++;             // LOOKING FOR GALAXIES INSIDE
				}
				
				if (sphere<max) count[k][sphere]++;
			}
			
		}  // NEXT SPHERE

			
		// CALCULATE CIC STATISTIC

		for (k=0;k<klf;k++) {
			
			if (numgood>0) {
			
				// CALCULATE PN
				for (i=0;i<max;i++) PN[i]=(1.0*count[k][i])/(1.0*numgood);

				// CALCULATE Pp AND Nave
				Nave=0.0;
				for (i=0;i<max;i++) Nave = Nave + i*PN[i];
				Pp = exp(-Nave);

				// CALCULATE XiJ  (J=2-10)
				if (Nave>0.0) {
				
					m2=m3=m4=m5=m6=m7=m8=m9=m10=0.0;
					for (i=0;i<max;i++) {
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
					mu9 = m9 - 36.0*m7*m2 - 84.0*m6*m3 - 126.0*m5*m4 + 756.0*m5*m2*m2 + 2520.0*m4*m3*m2 + 560.0*m3*m3*m3 - 7560.0*m3*m3*m2*m2*m2;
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
				for (i=0;i<max;i++) PN[i]=0.0;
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
		
	}
	
	exit(0);
	
}




float ran2(long *idum)
{
	
	int j;
	long k;
	static long idum2=123456789;
	static long iy=0;
	static long iv[NTAB];
	float temp;

	if (*idum <= 0) {
		if (-(*idum) < 1) *idum=1;
		else *idum = -(*idum);
		idum2=(*idum);
		for (j=NTAB+7;j>=0;j--) {
			k=(*idum)/IQ1;
			*idum=IA1*(*idum-k*IQ1)-k*IR1;
			if (*idum < 0) *idum += IM1;
			if (j < NTAB) iv[j] = *idum;
		}
		iy=iv[0];
	}
	k=(*idum)/IQ1;
	*idum=IA1*(*idum-k*IQ1)-k*IR1;
	if (*idum < 0) *idum += IM1;
	k=idum2/IQ2;
	idum2=IA2*(idum2-k*IQ2)-k*IR2;
	if (idum2 < 0) idum2 += IM2;
	j=iy/NDIV;
	iy=iv[j]-idum2;
	iv[j] = *idum;
	if (iy < 1) iy += IMM1;
	if ((temp=AM*iy) > RNMX) return RNMX;
	else return temp;
	
}

#undef IM1
#undef IM2
#undef AM
#undef IMM1
#undef IA1
#undef IA2
#undef IQ1
#undef IQ2
#undef IR1
#undef IR2
#undef NTAB
#undef NDIV
#undef EPS
#undef RNMX





