// Counts in Cells w. spectral types
// Latest version: 16/8/05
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
#define ByteOf(x) (((x) >> bitsOffset) & 0xff)

typedef unsigned long ulong;

float ran2(long *idum);
float distanceMAX(float mmlim, float Mlimit, int type);
float distanceMIN(float mmlim, float Mlimit, int type);
float calculatevolume(float bright, float magmin, float Mlim1, float Mlim2, int type, int i);

static void radix (short bitsOffset, ulong N, ulong *source, ulong *dest);
static void radix_sort (ulong *source, ulong N);
	  
extern void in_2df_mask_(float*,float*,float*,float*,float*);
extern void which_reg2_(float*,float*,int*);
extern void locate_it_(float*,int*,float*,int*);
extern void read_sel2_(char*,float*,float*,float*,int*);

const double pi = 3.141592654;
const double light = 299790.0;		                   // IN km/s
const float H0 = 100.0;
const float omega0 = 0.3;
const float lambda0 = 0.7;

const float res =  (12.0/60.0)*(3.141592654/180.0);     // FOR MARKER SEPERATION - typical 12.0/60.0
const float res2 = (8.0/60.0)*(3.141592654/180.0);      // FOR CHECK INSIDE GRID SPHERE POINTS - typical 8.0/60.0
const float res3 = (15.0/3600.0)*(3.141592654/180.0);   // FOR CHECKING SPHERE BOUNDARY - typical 15.0/...
const int num_spheres_min = 1000;                       // MINIMUM NUMBER OF SPHERES TO USE - typical 1000
const int badmax = 25;                                  // MAX NUMBER OF TRIES PER SPHERE - typical 50(x1.5)
const int max = 3000;                                   // MAXIMUM PN --- change below in static variables
const float bright = 14.0;                              // APPARENT MAGNITUDE BRIGHT LIMIT

/* const char ext_data[] = "/afs/mpa/data/darren/catalogues/"; */
/* const char ext_result[] = "/afs/mpa/home/darren/workspace/cic/working/results/"; */
/* const char ext_data[] = "/scratch/darren/catalogues/"; */
/* const char ext_result[] = "/scratch/darren/results/"; */
const char ext_data[] = "/Users/darren/work/data/";
const char ext_result[] = "/Users/darren/work/projects/cic/results/";

const char ext_all[] = ".all";
const char ext_sgp[] = "_sgp";
const char ext_ngp[] = "_ngp";
const char ext_xyz[] = ".xyz";
const char ext_cf[] = ".ran";
const char ext_xiN[] = ".xiN";
const char ext_SN[] = ".SN";
const char ext_PN[] = ".PN";
const char ext_vpf[] = ".vpf";
const char ext_log[] = ".log";
const char ext_err[] = ".err";

/* const int totVLCs = 16;                                 // NUMBER OF INDEPENDENT VLC'S TO CONSIDER - CHANGE BELOW ALSO! */
float totvol[16], sgpvol[16], ngpvol[16], rlimit1[16], rlimit2[16], zlimit1[16], zlimit2[16];  // NUMBER OF INDEPENDENT VLC'S TO CONSIDER
float r_sel[2000], z_sel[2000], l_sel[2000];
int   n_sel, cutredshift_on;


int allthework_(void)
/* main() */
{
	static int num[16][2][20], count[16][3000], errcount[16][20][3000], id[16][2][20][5000], Tnum[2], writeGals[16];
	static int nhol[2][20], t_nhol[2], xcmax[2], ycmax[2], zcmax[2], VLCdone[16], exclude[16], go[16], considerregion[16], considertype[16];
	static int VLCfinished[16], SSS[16], consider[16], numREG[2], numSGP[16];
	int Ndata, bins, i, j, k, a, b, c, ok, yep, last, seed, SN, region, to, dum2, overs, coN, coS, done2;
	int I, Nran, Ncf, attempts, nomore, m_count, Nholepoints, sphere, done, markers, completemock, badperc;
	int co, co2, howmany, under, flag, klf, around, outto, com_count, same_comp, bound, projnum, to_frac;
	int a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, SNold;
	int stack, stack1, stack2, bins2, bin2, xc, yc, zc, stacks, ID, qual, outahere, cutregion_on, getout, SS;

	static long numgood[16], numplaced[16], errnumgood[16][20];
	long num_spheres, num_spheres_max, rp, numbad, Nused, SNused, seed1, *seedp1;

	static float x[16][2][20][5000], y[16][2][20][5000], z[16][2][20][5000], compl[16][2][20][5000], regvol[2];
	static float t_rahol[2][20000], t_dechol[2][20000], dechol[2][20][1500], rahol[2][20][1500], racheck[1000000];
	static float radius[100], keep[16], incompMlim1[16], incompMlim2[16], Mlim1[16], Mlim2[16], decA[2], decB[2], raA[2], raB[2];
	static float match[16], TCnum[2], temp[16], xxlim[16][2], yylim[16][2], zzlim[16][2];
	float rmin, rmax, density, mean_sep, s_dec, t_ra, Mbit, bin, step, M1, M2;
	float radius_sq, dr_sq, volume, rsphere_volume, mm, fraction, com_sum, com_ave, absdist, rac, Cdensity, M1c, M2c, mean_sepc;
	float d, MM, DD, Dlum, absmag, rmin2, rmax2, rdash, limit, Cmean_sep, largestvolume, ETApar, CNdata;
	float hres, comp, DMAX, DMIN, zMAX, zMIN, zlim, dist, magnitude, dum, mmm, sph_density;
	float s, aa, eta1, eta2, tmp, dtmp, xr, yr, zr, oangle, ss, tt, correction, correctionS, correctionN, zhmax, com, complete;
	float ra, dec, times, ang, ang_int, DAVE, SNcut, MMtypeC, MMtypeE, bj, bjlim, Bmag, Rmag;
	float mu, zdist, magmin, ke1, ke2, mgal1, mgal2, mgal, xx, yy, zz, zh, scale, mlim, sphere2;
	float ra0, ra1, ra2, ra3, ra4, ra5, ra6, ra7, ra8, ra9, ra10, ra11, ra12, ra13, ra14, ra15, ra16, ra17, ra18, ra19, redshift;
	float goodarea, ETAmin, ETAmax, weight, COLmax, COLmin, mlimDUM;

	static double PN[3000], errPN[20][3000], AerrPN[3000], ERPN[3000], errNave[20], errchi[20], errPG[20], errPratio[20];
	static double errXi2[20], errXi3[20], errXi4[20], errXi5[20], errXi6[20], errXi7[20], errXi8[20], errXi9[20], errXi10[20];
	static double errS3[20], errS4[20], errS5[20], errS6[20], errS7[20], errS8[20], errS9[20], errS10[20], errPp[20];
	double Pp, Nave, Scom_sum, m2, m3, m4, m5, m6, m7, m8, m9, m10, chi, PG, Pratio, AerrNave, Aerrchi, AerrPG, AerrPratio;
	double mu2, mu3, mu4, mu5, mu6, mu7, mu8, mu9, mu10, k2, k3, k4, k5, k6, k7, k8, k9, k10;
	double Xi2, Xi3, Xi4, Xi5, Xi6, Xi7, Xi8, Xi9, Xi10, S3, S4, S5, S6, S7, S8, S9, S10, ttt3;
	double AerrXi2, AerrXi3, AerrXi4, AerrXi5, AerrXi6, AerrXi7, AerrXi8, AerrXi9, AerrXi10, AerrPp;
	double AerrS3, AerrS4, AerrS5, AerrS6, AerrS7, AerrS8, AerrS9, AerrS10, stacks2, num_spheresFLOAT;
	double ERXi2, ERXi3, ERXi4, ERXi5, ERXi6, ERXi7, ERXi8, ERXi9, ERXi10, ERNave, ERchi, ERPG, ERPratio;
	double ERS3, ERS4, ERS5, ERS6, ERS7, ERS8, ERS9, ERS10, ERPp, rdashsq, extendedradius;
		
	time_t t0, t1, t2, t3, ta, tb;
	
	static char outfile[16][50], DATA[50], dfile[100], directory[100], directory2[100], comment[500], dirn[2][2];

	static FILE *fp_log[16], *fp_xiN[16], *fp_SN[16], *fp_PN[16], *fp_vpf[16], *fp_errxiN[16], *fp_errSN[16], *fp_errPN[16], *fp_errvpf[16];
	FILE *fp_ran, *fp_xyz, *fp_data, *fp_t1, *fp_t2, *fp_t3;
	


	
	// READ INPUT PARAMETERS & DETERMINE VALUES

	fscanf(stdin, "%s %s", &DATA, &comment);                      // DATAFILES
	fscanf(stdin, "%s %s", &directory2, &comment);                // WHERE INPUT COMES FROM
	fscanf(stdin, "%s %s", &directory, &comment);                 // WHERE OUTPUT WILL GO
	fscanf(stdin, "%f %f %i %s", &rmin, &rmax, &bins, &comment);  // SMALLEST & LARGEST SPHERE RADII AND # OF BINS
	fscanf(stdin, "%f %f %s", &complete, &goodarea, &comment);    // MINIMUM GLOBAL COMPLETENESS & MINIMUM GOOD AREA FOR SPHERES
	fscanf(stdin, "%i %s", &num_spheres_max, &comment);           // NUMBER OF RANDOM SPHERES
	fscanf(stdin, "%i %s", &completemock, &comment);              // COMPLETE MOCK? 1=YES
	fscanf(stdin, "%i %s", &cutregion_on, &comment);              // CONSIDER CiC WITH 2 SUPERCLUSTERS REMOVED: 0=NO
	fscanf(stdin, "%i %s", &cutredshift_on, &comment);            // CUT CATALOGUE AT z=0.15 FOR TYPE DEPENDENT RESULTS
	fscanf(stdin, "%i %s", &stacks, &comment);                    // NUMBER OF SLICES TO USE FOR JACKKNIFE ERRORS
	fscanf(stdin, "%i %s", &seed, &comment);                      // RANDOM SEED
	seed1=seed; seedp1=&seed1;
	if (cutregion_on==1) badperc=floor(badmax*1.5); else badperc=badmax;
	
	klf=0;
	for(;;) {

		fscanf(stdin, "%s", &comment);
		if ((strcmp(comment,"end")==0) || (klf>=16)) break;
			
		fscanf(stdin, "%s %s", &outfile[klf], &comment);                   // VPF OUTPUT FILE EXTENSION
		fscanf(stdin, "%f %f %s", &Mlim1[klf], &Mlim2[klf], &comment);     // ABS MAG LIMITS - FAINT/BRIGHT
		fscanf(stdin, "%i %s", &considerregion[klf], &comment);            // REGION TO CONSIDER - 0=BOTH, 1=SGP, 2=NGP
		fscanf(stdin, "%i %s", &considertype[klf], &comment);              // SPECTRAL TYPE TO CONSIDER - 0=ALL,1=EARLY(ETA),2=LATE(ETA),3=EARLY(COL),4=LATE(COL)
		fscanf(stdin, "%f %s", &keep[klf], &comment);                      // PERCENTAGE OF GALAXIES TO KEEP - FOR DILUTIONS
		fscanf(stdin, "%f %s", &match[klf], &comment);                     // 2DF MEAN GALAXY SEPERATION TO MATCH, 0.0=NO MATCH
		fscanf(stdin, "%f %f %s", &incompMlim1[klf], &incompMlim2[klf], &comment);  // MAG LIMITS TO MATCH WITHIN VLC BOUNDARIES
		fscanf(stdin, "%i %s", &writeGals[klf], &comment);                 // WRITE GALAXY X,Y,Z TO FILE
		
		klf++;
		
	}

	for (i=0;i<klf;i++) {
		strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[i]); strcat(dfile,ext_log);
		if ((fp_log[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open log file %s \n", dfile);
			return(1);
		}
	}
	
	printf("\n*******************************************************************\n");
	
	printf("\n\nCounts in Cells - %i VLCs total\n", klf);
	for (i=0;i<klf;i++) { fprintf(fp_log[i], "\nCounts in Cells %i\n\n", i); fflush(fp_log[i]); }
	time(&t0);
	


	
	// DEFINE ANGULAR BOUNDARIES TO NGP & SGP REGIONS

	decA[0] = -22.5*pi/180.0; decB[0] = -37.5*pi/180.0;; raA[0] = 21.658333*pi/12.0-2.0*pi;; raB[0] = 3.725*pi/12.0;
	decA[1] = 2.5*pi/180.0; decB[1] = -7.5*pi/180.0; raA[1] = 9.833333*pi/12.0; raB[1] = 14.833333*pi/12.0;
		


	
	// READ SELECTION FILE
	
	strcpy(dfile,ext_data); strcat(dfile,"2df/2df_sgp.sel");
	zlimit1[0]=0.77;
	read_sel2_(&dfile,&zlimit1[0],&z_sel,r_sel,&n_sel);
	for (i=0;i<n_sel;i++) l_sel[i] = r_sel[i]*(1.0+z_sel[i]);    // LUMINOSITY DISTANCE


	

	// CALCULATE VOLUME FRACTION

	printf("\ncalculating hole and incompleteness percentage\n");
	for (i=0;i<klf;i++) { fprintf(fp_log[i], "\ncalculating hole and incompleteness percentage\n"); fflush(fp_log[i]); }
	
	co=coS=coN=co2=0; magmin=0.0; to=100000;
	for (i=0;i<to;i++) {

		if (1.0*i<0.6*to) SN=0;                 // PUT IN SGP REGION
		else SN=1;                              // PUT IN NGP REGION
		
		yep=0;      				
		while (yep==0) {

			ra = raA[SN] + (raB[SN] - raA[SN])*ran2(seedp1);
			dec = decA[SN] + (decB[SN] - decA[SN])*ran2(seedp1);
			which_reg2_(&ra,&dec,&region);
			if (region==SN+1) yep=1;
			
		}
			
		in_2df_mask_(&ra,&dec,&com,&mlim,&mu);                   // ACCOUNT FOR COMPLETENESS
		if (com>complete) {
			co++;
			if (SN==0) coS++; else coN++;
			if (com>0.0) {
				co2++;
				magmin=magmin+mlim;
			}
		}
		
	}
	
	correctionS = (1.0*coS)/(0.6*to);           // CALCULATE CORRECTION SGP
	correctionN = (1.0*coN)/(0.4*to);           // CALCULATE CORRECTION NGP
		
	correction = (1.0*co)/(1.0*to);             // CALCULATE CORRECTION
	magmin = magmin/(1.0*co2);                   // AVE FAINT APP MAG LIMIT



	
	// CALCULATE VOLUME AND DEFINE XYZ BOUNDARIES TO NGP & SGP REGIONS, AND ORDER LARGEST TO SMALLEST

	for (i=0;i<klf;i++) {
		calculatevolume(bright, magmin, Mlim1[i], Mlim2[i], considertype[i], i);
	}

	DMAX=rlimit2[0]; DMIN=rlimit1[0];
	for (i=1;i<klf;i++)
	  {
		  if (rlimit1[i]<DMIN)
			 {
				 DMIN = rlimit1[i];
				 zMIN = zlimit1[i];
			 }
		  if (rlimit2[i]>DMAX)
			 {
				 DMAX=rlimit2[i];
				 zMAX = zlimit2[i];
			 }
	  }	
	
	DAVE=(DMAX-DMIN)/2.0;

	for (k=0;k<klf;k++) consider[k]=0;
	for (k=0;k<klf;k++) {
		for (i=0;i<klf;i++) if (consider[i]==0) { SSS[k]=i; break; }
		for (i=0;i<klf;i++) {
			if ((rlimit2[i]>rlimit2[SSS[k]]) && (consider[i]==0)) SSS[k]=i;
		}
		consider[SSS[k]]=1;
	}
	
	for (k=0;k<klf;k++) {

		xxlim[k][0] = rlimit2[k]; yylim[k][0] = rlimit2[k]; zzlim[k][0] = -rlimit2[k];
		xxlim[k][1] = -rlimit2[k]-(0.1*rlimit2[k]); yylim[k][1] = rlimit2[k]; zzlim[k][1] = rlimit2[k]*sin(0.15);

	}


	
	
	// DETERMINE SLICE BOUNDARIES

	printf("finding the 20 slice boundaries .. "); fflush(stdout);
	for (i=0;i<klf;i++) { fprintf(fp_log[i], "finding the 20 slice boundaries .. "); fflush(fp_log[i]); }
	
	to=1000000;
	for (i=0;i<to;i++) {

		if (1.0*i<(sgpvol[0]/totvol[0])*to) SN=0;     // PUT IN SGP REGION
		else SN=1;                                    // PUT IN NGP REGION
			
		ok=0;
		while (ok==0) {					                // GET RANDOM GALAXY

			yep=0;
			while (yep==0) {

				xr = ran2(seedp1)*xxlim[SSS[0]][SN];
				yr = (ran2(seedp1)-0.5)*2.0*yylim[SSS[0]][SN];
				if (SN==0) zr = ran2(seedp1)*zzlim[SSS[0]][SN];
				else       zr = (ran2(seedp1)-0.5)*2.0*zzlim[SSS[0]][SN];

				d = sqrt( pow(xr,2.0) + pow(yr,2.0) + pow(zr,2.0) );
				ra = atan(yr/xr); if (SN==1) ra=ra+pi; dec = asin(zr/d);
					
				which_reg2_(&ra,&dec,&region);
				if (region==SN+1) yep=1;

			}

			in_2df_mask_(&ra,&dec,&com,&mlim,&mu);                   // ACCOUNT FOR COMPLETENESS
			if ((complete<0.0) && (com<0.0)) mlim=magmin;
			dist = distanceMAX(mlim, Mlim1[SSS[0]], 0);              // COMOVING MAX DISTANCE
			if ((com>complete) && (d<dist) && (d>DMIN)) ok = 1;

		}
			
		if (SN==0) racheck[i]=ra; else racheck[i]=ra-pi;			
		
	}

	for (i=0;i<to;i++) racheck[i]=racheck[i]+100.0;
	radix_sort (racheck, to);
	for (i=0;i<to;i++) racheck[i]=racheck[i]-100.0;
	to_frac=floor(1.0*to/20.0);
		
	ra0=racheck[to_frac];ra1=racheck[to_frac*2];ra2=racheck[to_frac*3];ra3=racheck[to_frac*4];ra4=racheck[to_frac*5]; 
	ra5=racheck[to_frac*6];ra6=racheck[to_frac*7];ra7=racheck[to_frac*8];ra8=racheck[to_frac*9];ra9=racheck[to_frac*10]; 
	ra10=racheck[to_frac*11];ra11=racheck[to_frac*12];ra12=racheck[to_frac*13];ra13=racheck[to_frac*14];ra14=racheck[to_frac*15]; 
	ra15=racheck[to_frac*16];ra16=racheck[to_frac*17];ra17=racheck[to_frac*18];ra18=racheck[to_frac*19];ra19=3.725*pi/12.0;; 

	printf("done\n\n%f %f %f %f %f %f %f %f %f %f\n", ra0, ra1, ra2, ra3, ra4, ra5, ra6, ra7, ra8, ra9);
	printf("%f %f %f %f %f %f %f %f %f %f\n\n", ra10, ra11, ra12, ra13, ra14, ra15, ra16, ra17, ra18, ra19);
	
	for (i=0;i<klf;i++) {
		fprintf(fp_log[i], "done\n\n%f %f %f %f %f %f %f %f %f %f\n", ra0, ra1, ra2, ra3, ra4, ra5, ra6, ra7, ra8, ra9);
		fprintf(fp_log[i], "%f %f %f %f %f %f %f %f %f %f\n\n", ra10, ra11, ra12, ra13, ra14, ra15, ra16, ra17, ra18, ra19);
	}


	
	
	// MARK HOLES AND INCOMPLETE REGIONS
	
	for (SN=0;SN<2;SN++) {

		if (SN==0) {
			printf("marking holes and incomplete regions in the sgp ..... ");
			for (i=0;i<klf;i++) { fprintf(fp_log[i], "marking holes and incomplete regions in the sgp ..... "); fflush(fp_log[i]); }
		}
		else {
			printf("marking holes and incomplete regions in the ngp ..... ");
			for (i=0;i<klf;i++) { fprintf(fp_log[i], "marking holes and incomplete regions in the ngp ..... "); fflush(fp_log[i]); }
		}
		fflush(stdout);

		
		// FIND POINTS IN INCOMPLETE REGIONS
			
		overs=0; c=0;
		for (;;) {
		
			yep=0;
			while (yep==0) {
			
				ra = raA[SN] + (raB[SN] - raA[SN])*ran2(seedp1);
				dec = decA[SN] + (decB[SN] - decA[SN])*ran2(seedp1);
				which_reg2_(&ra,&dec,&region);
				if (region==SN+1) yep=1;
			
			}			
			
			in_2df_mask_(&ra,&dec,&comp,&mlim,&mu);   // ACCOUNT FOR COMPLETENESS				
			if (comp<complete) {

				ok=0; ang=0.0;
				while ((ang<6.283) && (ok==0)) {      // CHECK COMPLETENESS AROUND NEIGHBOURHOOD CIRCLE

					ss = ra + 0.005*cos(ang); tt = dec + 0.005*sin(ang);	
					in_2df_mask_(&ss,&tt,&com,&mlim,&mu);
					if (com>complete) ok=1;
					ang = ang + 0.05;

				}
				
				a=0;
				while ((a<c) && (ok==1)) {            // KEEP ONLY POINTS > res DEGREES APART
					if (sqrt( (t_rahol[SN][a]-ra)*(t_rahol[SN][a]-ra) + (t_dechol[SN][a]-dec)*(t_dechol[SN][a]-dec) ) < res) ok=0;
					a++;
				}
			
				if (ok==1) {
					t_rahol[SN][c]=ra; t_dechol[SN][c]=dec;
					c++; overs=0;
				}
				else overs++;

			}
			if ((overs>5000) || (complete<-2.0)) break;        // KEEP GOING TILL THERE ARE NO MORE POINTS TO BE FOUND

		}
	
		t_nhol[SN]=c;
		printf("%i used\n",t_nhol[SN]);
		for (k=0;k<klf;k++) { fprintf(fp_log[k], "%i used\n",t_nhol[SN]); fflush(fp_log[k]); }

	}	
	
	for (SN=0;SN<2;SN++) {                                   // NOW SEPERATE STANDARD MARKERS INTO 20 SLICES

		a0=a1=a2=a3=a4=a5=a6=a7=a8=a9=a10=a11=a12=a13=a14=a15=a16=a17=a18=a19=0;  
		for (i=0;i<t_nhol[SN];i++) {

			ra=t_rahol[SN][i]; dec=t_dechol[SN][i];
			if (SN==1) rac=ra-pi; else rac=ra;

			if (rac<ra0) { stack=0; a=a0; } else if (rac<ra1) { stack=1; a=a1; } else if (rac<ra2) { stack=2; a=a2; }
			else if (rac<ra3) { stack=3; a=a3; } else if (rac<ra4) { stack=4; a=a4; } else if (rac<ra5) { stack=5; a=a5; }
			else if (rac<ra6) { stack=6; a=a6; } else if (rac<ra7) { stack=7; a=a7; } else if (rac<ra8) { stack=8; a=a8; }
			else if (rac<ra9) { stack=9; a=a9; } else if (rac<ra10) { stack=10; a=a10; } else if (rac<ra11) { stack=11; a=a11; }
			else if (rac<ra12) { stack=12; a=a12; } else if (rac<ra13) { stack=13; a=a13; } else if (rac<ra14) { stack=14; a=a14; }
			else if (rac<ra15) { stack=15; a=a15; } else if (rac<ra16) { stack=16; a=a16; } else if (rac<ra17) { stack=17; a=a17; }
			else if (rac<ra18) { stack=18; a=a18; }
			else { stack=19; a=a19; }

			rahol[SN][stack][a]=ra; dechol[SN][stack][a]=dec;

			if (rac<ra0) a0++; else if (rac<ra1) a1++; else if (rac<ra2) a2++; else if (rac<ra3) a3++; else if (rac<ra4) a4++;
			else if (rac<ra5) a5++; else if (rac<ra6) a6++; else if (rac<ra7) a7++; else if (rac<ra8) a8++; else if (rac<ra9) a9++;
			else if (rac<ra10) a10++; else if (rac<ra11) a11++; else if (rac<ra12) a12++; else if (rac<ra13) a13++;
			else if (rac<ra14) a14++; else if (rac<ra15) a15++; else if (rac<ra16) a16++; else if (rac<ra17) a17++;
			else if (rac<ra18) a18++; else a19++;

		}
		
		nhol[SN][0]=a0; nhol[SN][1]=a1; nhol[SN][2]=a2; nhol[SN][3]=a3; nhol[SN][4]=a4; nhol[SN][5]=a5; nhol[SN][6]=a6;
		nhol[SN][7]=a7; nhol[SN][8]=a8; nhol[SN][9]=a9; nhol[SN][10]=a10; nhol[SN][11]=a11; nhol[SN][12]=a12; nhol[SN][13]=a13;
		nhol[SN][14]=a14; nhol[SN][15]=a15; nhol[SN][16]=a16; nhol[SN][17]=a17; nhol[SN][18]=a18; nhol[SN][19]=a19;
		
	}

	

	
	// LOOP OVER ALL RUNS AND INITILIZE VLC's
	
	printf("\n\n"); largestvolume=0.0;
	for (k=0;k<klf;k++) {
	
		printf("*******************************************************************\n");

		
		// READ 2dF OR MOCK DATA POINTS

		printf("\nreading data points\n"); fflush(stdout);
		
		if (match[k]==0.0) {  
			
			if (incompMlim1[k]<0.0) { M1=incompMlim1[k]; M2=incompMlim2[k]; } else { M1=Mlim1[k]; M2=Mlim2[k]; }
			
			ETAmin=-1000.0; ETAmax=1000.0; COLmin=-1000.0; COLmax=1000.0;
			if      (considertype[k]==1) { ETAmin=-99.9; ETAmax=-1.4; }   /*  early by eta */
			else if (considertype[k]==2) { ETAmin=-1.4;  ETAmax=99.9; }   /*  late by eta */
			else if (considertype[k]==3) { COLmin= 1.07; COLmax=99.9; }   /*  early by colour */
			else if (considertype[k]==4) { COLmin=-99.9; COLmax=1.07; }   /*  late by colour */

			
			for (SN=0;SN<2;SN++) {

				if (SN==0) {
					fprintf(fp_log[k], "\nreading sgp data points\n");fflush(fp_log[k]);
					strcpy(dfile,ext_data); strcat(dfile,directory2); strcat(dfile,DATA); strcat(dfile,ext_sgp); strcat(dfile,ext_all);
					if ((fp_data = fopen(dfile, "r")) == NULL) {
						fprintf(stderr, "Couldn't open data file 002\n");
						return(1);
					}
				}

				else {
					fprintf(fp_log[k], "reading ngp data points\n");fflush(fp_log[k]);
					strcpy(dfile,ext_data); strcat(dfile,directory2); strcat(dfile,DATA); strcat(dfile,ext_ngp); strcat(dfile,ext_all);
					if ((fp_data = fopen(dfile, "r")) == NULL) {
						fprintf(stderr, "Couldn't open data file 003\n");
						return(1);
					}
				}

				
				a0=a1=a2=a3=a4=a5=a6=a7=a8=a9=a10=a11=a12=a13=a14=a15=a16=a17=a18=a19=0;  
				for (;;) {
		
					fscanf(fp_data, "%i %f %f %f %f %f %f %f %f %f %f %f %f %f %f %f %i %f",
						&ID, &ra, &dec, &xx, &yy, &zz, &DD, &redshift, &MM, &MMtypeC, &MMtypeE, &bj, &bjlim, &Bmag, &Rmag, &ETApar, &qual, &weight);
					if (feof(fp_data)) break;

					if      (considertype[k]==1 || considertype[k]==2) magnitude = MMtypeE;
					else if (considertype[k]==3 || considertype[k]==4) magnitude = MMtypeC;
/*  					else                                               magnitude = MMtypeC; */
					else                                               magnitude = MM;

					in_2df_mask_(&ra,&dec,&com,&mlim,&mu);       // ACCOUNT FOR COMPLETENESS & BUILD VLC
					if ((complete<0.0) && (com<0.0)) mlim=magmin;
					dist = distanceMAX(mlim, Mlim1[k], considertype[k]);
					locate_it_(&r_sel,&n_sel,&dist,&I); zlim = z_sel[I];          // LIMITING REDSHIFT
					if ( (considertype[k]==1 || considertype[k]==2) && (zlim>0.15) ) zlim=0.15;

					if ( (magnitude<M1) && (magnitude>M2) && (redshift>zlimit1[k]) && (redshift<zlim) && (ran2(seedp1)<keep[k]) )
					{
						if ( (ETApar>ETAmin) && (ETApar<ETAmax) && (Bmag-Rmag>COLmin) && (Bmag-Rmag<COLmax) )
						{
					
							if (SN==1) rac=ra-pi; else rac=ra;
							
							if (rac<ra0) { stack=0; a=a0; } else if (rac<ra1) { stack=1; a=a1; } else if (rac<ra2) { stack=2; a=a2; }
							else if (rac<ra3) { stack=3; a=a3; } else if (rac<ra4) { stack=4; a=a4; } else if (rac<ra5) { stack=5; a=a5; }
							else if (rac<ra6) { stack=6; a=a6; } else if (rac<ra7) { stack=7; a=a7; } else if (rac<ra8) { stack=8; a=a8; }
							else if (rac<ra9) { stack=9; a=a9; } else if (rac<ra10) { stack=10; a=a10; } else if (rac<ra11) { stack=11; a=a11; }
							else if (rac<ra12) { stack=12; a=a12; } else if (rac<ra13) { stack=13; a=a13; } else if (rac<ra14) { stack=14; a=a14; }
							else if (rac<ra15) { stack=15; a=a15; } else if (rac<ra16) { stack=16; a=a16; } else if (rac<ra17) { stack=17; a=a17; }
							else if (rac<ra18) { stack=18; a=a18; }
							else { stack=19; a=a19; }

							x[k][SN][stack][a] = xx;
							y[k][SN][stack][a] = yy;
							z[k][SN][stack][a] = zz;
							compl[k][SN][stack][a] = weight;
							id[k][SN][stack][a] = ID;
														
							if (rac<ra0) a0++; else if (rac<ra1) a1++; else if (rac<ra2) a2++; else if (rac<ra3) a3++; else if (rac<ra4) a4++;
							else if (rac<ra5) a5++; else if (rac<ra6) a6++; else if (rac<ra7) a7++; else if (rac<ra8) a8++; else if (rac<ra9) a9++;
							else if (rac<ra10) a10++; else if (rac<ra11) a11++; else if (rac<ra12) a12++; else if (rac<ra13) a13++;
							else if (rac<ra14) a14++; else if (rac<ra15) a15++; else if (rac<ra16) a16++; else if (rac<ra17) a17++;
							else if (rac<ra18) a18++; else a19++;				

						}
					}
					
				}

				num[k][SN][0]=a0; num[k][SN][1]=a1; num[k][SN][2]=a2; num[k][SN][3]=a3; num[k][SN][4]=a4; num[k][SN][5]=a5; num[k][SN][6]=a6;
				num[k][SN][7]=a7; num[k][SN][8]=a8; num[k][SN][9]=a9; num[k][SN][10]=a10; num[k][SN][11]=a11; num[k][SN][12]=a12; num[k][SN][13]=a13;
				num[k][SN][14]=a14; num[k][SN][15]=a15; num[k][SN][16]=a16; num[k][SN][17]=a17; num[k][SN][18]=a18; num[k][SN][19]=a19;
		
				fclose(fp_data);

			}
		}
		
		// ELSE READ MOCK DATA POINTS AND MATCH 2dF MEAN GALAXY SEPERATION
		
		else {		

			if (match[k]>0.0) {  
				printf("\nreading mock and matching to 2df mean galaxy seperation %f\n", match[k]);
				fprintf(fp_log[k], "\nreading mock and matching to 2df mean galaxy seperation %f\n", match[k]); fflush(fp_log[k]);
			}
			else {
				printf("\nreading mock\n");
				fprintf(fp_log[k], "\nreading mock\n"); fflush(fp_log[k]);
			}
		
			around=0; outahere=0; mean_sepc=0.0; step=0.1; flag=0; M1=Mlim1[k]; M2=Mlim2[k];

			for (;;) {

				for (SN=0;SN<2;SN++) {

					if (SN==0) {
						strcpy(dfile,ext_data); strcat(dfile,directory2); strcat(dfile,DATA); strcat(dfile,ext_sgp); strcat(dfile,ext_all);
						if ((fp_data = fopen(dfile, "r")) == NULL) {
							fprintf(stderr, "Couldn't open data file 002\n");
							return(1);
						}
					}

					else {
						strcpy(dfile,ext_data); strcat(dfile,directory2); strcat(dfile,DATA); strcat(dfile,ext_ngp); strcat(dfile,ext_all);
						if ((fp_data = fopen(dfile, "r")) == NULL) {
							fprintf(stderr, "Couldn't open data file 003\n");
							return(1);
						}
					}
					
					a0=a1=a2=a3=a4=a5=a6=a7=a8=a9=a10=a11=a12=a13=a14=a15=a16=a17=a18=a19=0;  
					for (;;) {
		
						fscanf(fp_data, "%f %f %f %f %f", &ra, &dec, &zz, &MM, &DD);
						if (feof(fp_data)) break;
			
						in_2df_mask_(&ra,&dec,&com,&mlim,&mu);       // ACCOUNT FOR COMPLETENESS & BUILD VLC
						if ((complete<0.0) && (com<0.0)) mlim=magmin;
						dist = distanceMAX(mlim, Mlim1[k], considertype[k]);
						locate_it_(&r_sel,&n_sel,&dist,&I); zlim = z_sel[I];          // REDSHIFT
						if ( (considertype[k]==1 || considertype[k]==2) && (zlim>0.15) ) zlim=0.15;

						if ( (MM<M1) && (MM>M2) && (zz>zlimit1[k]) && (zz<zlim)) 	{
					
							if (SN==1) rac=ra-pi; else rac=ra;
					
							if (rac<ra0) { stack=0; a=a0; } else if (rac<ra1) { stack=1; a=a1; } else if (rac<ra2) { stack=2; a=a2; }
							else if (rac<ra3) { stack=3; a=a3; } else if (rac<ra4) { stack=4; a=a4; } else if (rac<ra5) { stack=5; a=a5; }
							else if (rac<ra6) { stack=6; a=a6; } else if (rac<ra7) { stack=7; a=a7; } else if (rac<ra8) { stack=8; a=a8; }
							else if (rac<ra9) { stack=9; a=a9; } else if (rac<ra10) { stack=10; a=a10; } else if (rac<ra11) { stack=11; a=a11; }
							else if (rac<ra12) { stack=12; a=a12; } else if (rac<ra13) { stack=13; a=a13; } else if (rac<ra14) { stack=14; a=a14; }
							else if (rac<ra15) { stack=15; a=a15; } else if (rac<ra16) { stack=16; a=a16; } else if (rac<ra17) { stack=17; a=a17; }
							else if (rac<ra18) { stack=18; a=a18; } else { stack=19; a=a19; }

							x[k][SN][stack][a] = DD*cos(dec)*cos(ra);
							y[k][SN][stack][a] = DD*cos(dec)*sin(ra);
							z[k][SN][stack][a] = DD*sin(dec);
							compl[k][SN][stack][a] = 1.0/com;
							id[k][SN][stack][a] = 0;
							
							if (rac<ra0) a0++; else if (rac<ra1) a1++; else if (rac<ra2) a2++; else if (rac<ra3) a3++; else if (rac<ra4) a4++;
							else if (rac<ra5) a5++; else if (rac<ra6) a6++; else if (rac<ra7) a7++; else if (rac<ra8) a8++; else if (rac<ra9) a9++;
							else if (rac<ra10) a10++; else if (rac<ra11) a11++; else if (rac<ra12) a12++; else if (rac<ra13) a13++;
							else if (rac<ra14) a14++; else if (rac<ra15) a15++; else if (rac<ra16) a16++; else if (rac<ra17) a17++;
							else if (rac<ra18) a18++; else a19++;				

						}				
					}

					num[k][SN][0]=a0; num[k][SN][1]=a1; num[k][SN][2]=a2; num[k][SN][3]=a3; num[k][SN][4]=a4; num[k][SN][5]=a5; num[k][SN][6]=a6;
					num[k][SN][7]=a7; num[k][SN][8]=a8; num[k][SN][9]=a9; num[k][SN][10]=a10; num[k][SN][11]=a11; num[k][SN][12]=a12; num[k][SN][13]=a13;
					num[k][SN][14]=a14; num[k][SN][15]=a15; num[k][SN][16]=a16; num[k][SN][17]=a17; num[k][SN][18]=a18; num[k][SN][19]=a19;
		
					fclose(fp_data);

				}

				// ADD UP ALL GALAXIES IN EACH REGION
				for (SN=0;SN<2;SN++) { 
					Tnum[SN]=0; TCnum[SN]=0.0;
					for (i=0;i<20;i++) {
						for (j=0;j<num[k][SN][i];j++) {
							
							if (1.0/compl[k][SN][i][j]>complete) {
								Tnum[SN] = Tnum[SN]++;
								if (completemock==0) TCnum[SN] = TCnum[SN] + compl[k][SN][i][j];
								else TCnum[SN] = TCnum[SN] + 1.0;
							}
						}
					}
					
				}

				// WORK OUT MEAN SEPERATON AND STUFF
				if (considerregion[k] == 1) {
					Ndata = Tnum[0];
					volume = sgpvol[k]*correctionS;
				}
				else if (considerregion[k] == 2) {
					Ndata = Tnum[1];
					volume = ngpvol[k]*correctionN;
				}
				else {
					Ndata = Tnum[0] + Tnum[1];
/*  					volume = totvol[k]*correction; */
					volume = sgpvol[k]*correctionS + ngpvol[k]*correctionN;
				}
				
				density = 1.0*Ndata/volume;
				mean_sep = pow(density,-1.0/3.0);
			
				// LEAVE LOOP IF GOT IT
				if (match[k]>0.0) {
					printf("%f\t%f\t%f\n", M1, M2, mean_sep); fprintf(fp_log[k], "%f\t%f\t%f\n", M1, M2, mean_sep); fflush(fp_log[k]);
					if (fabs(mean_sep-match[k])<fabs(mean_sepc-match[k])) { M1c=M1; M2c=M2; mean_sepc=mean_sep; }
				}
				else {
					outahere = 1;
				}

				outahere = 1;  /* REMOVE THIS LINE!!!!!! */
				if ((fabs(mean_sep-match[k])<(mean_sep*mean_sep/25000.0)) || (outahere==1)) break;
				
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
			for (SN=0;SN<2;SN++) {
				for (j=0;j<20;j++) {
					
					a=0;
					for (i=0;i<num[k][SN][j];i++) {
						x[k][SN][j][a] = x[k][SN][j][i];
						y[k][SN][j][a] = y[k][SN][j][i];
						z[k][SN][j][a] = z[k][SN][j][i];
						compl[k][SN][stack][a] = compl[k][SN][stack][i];
						id[k][SN][stack][a] = id[k][SN][stack][i];
						if (ran2(seedp1)<keep[k]) a++;
					}
					
					num[k][SN][j]=a;
				}
			}
			
		}

		// ADD UP ALL GALAXIES IN EACH REGION
		for (SN=0;SN<2;SN++) { 
			Tnum[SN]=0; TCnum[SN]=0.0;
			for (i=0;i<20;i++) {
				for (j=0;j<num[k][SN][i];j++) {
							
					if (1.0/compl[k][SN][i][j]>complete) {
						Tnum[SN] = Tnum[SN]++;
						if (completemock==0) TCnum[SN] = TCnum[SN] + compl[k][SN][i][j];
						else TCnum[SN] = TCnum[SN] + 1.0;
					}
				}
			}
					
		}
				
	
		// WRITE VLC CATALOGUE TO FILE FOR FUTURE USE

		if (writeGals[k]==1)
		{
			
			strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[k]); strcat(dfile,ext_xyz);
			if ((fp_xyz = fopen(dfile, "w")) == NULL) {
				fprintf(stderr, "Couldn't open data file 004\n");
				return(1);
			}

/*			fprintf(fp_xyz, "%i\n", Tnum[0]+Tnum[1]-1); */
			for (SN=0;SN<2;SN++) {
				for (i=0;i<20;i++) {
					for (a=0;a<num[k][SN][i];a++) {
						if (1.0/compl[k][SN][i][a]>complete) {
							
							if (completemock==0) fprintf(fp_xyz, "%i\t%f\t%f\t%f\t%f\t%f\n", id[k][SN][i][a], x[k][SN][i][a], y[k][SN][i][a], z[k][SN][i][a], compl[k][SN][i][a], 1.0*SN);
							else fprintf(fp_xyz, "%i\t%f\t%f\t%f\t1.0\t%f\n", id[k][SN][i][a], x[k][SN][i][a], y[k][SN][i][a], z[k][SN][i][a], 1.0*SN);
							
						}
					}
				}
			}
			fflush(fp_xyz); fclose(fp_xyz);

		}
  	
	
		// DETERMINE RADIUS BINS AND OTHER MISC STUFF
	
		for (i=0;i<bins;i++) radius[i]=rmin*pow(10,log10(rmax/rmin)*i/(bins-1));

		if (considerregion[k] == 1) {
			Ndata = Tnum[0];
			CNdata = TCnum[0];
			volume = sgpvol[k]*correctionS; if (volume>largestvolume) largestvolume=volume;
		}
		else if (considerregion[k] == 2) {
			Ndata = Tnum[1];
			CNdata = TCnum[1];
			volume = ngpvol[k]*correctionN; if (volume>largestvolume) largestvolume=volume;
		}
		else {
			Ndata = Tnum[0] + Tnum[1];
			CNdata = TCnum[0] + TCnum[1];
/*  			volume = totvol[k]*correction; if (volume>largestvolume) largestvolume=volume; */
			volume = sgpvol[k]*correctionS + ngpvol[k]*correctionN; if (volume>largestvolume) largestvolume=volume;
		}
		
		density = 1.0*Ndata/volume;
		Cdensity = CNdata/volume;
		mean_sep = pow(density,-1.0/3.0);
		Cmean_sep = pow(Cdensity,-1.0/3.0);
		SNcut = sgpvol[0]/totvol[0];

		if (considerregion[k]==1) exclude[k]=1;            // FOR LOOKING AT NGP OR SGP REGIONS INDIVIDUALLY
		else if (considerregion[k]==2) exclude[k]=0;
		else exclude[k]=3;
	

		// COMFERM PARAMETERS

		printf("\ndata file: %s%s\n", DATA, ext_all);
		printf("output file: %s%s%s\n", directory, DATA, outfile[k]);
		if (completemock==1) printf("complete mock used\n");
		if (exclude[k]==1) printf("SGP region only!\n");
		else if (exclude[k]==0) printf("NGP region only!\n");
	
		printf("\nH0, omega0, lambda0: %4.1f  %2.1f  %2.1f\n", H0, omega0, lambda0);
		printf("random seed: %i\n", seed);
		printf("sphere completeness threshold: %3.2f\n", goodarea);
		printf("mask completeness threshold: %3.2f\n", complete);
		printf("number of jackknife error slices: %i\n", stacks);
		if (cutregion_on==1) printf("two largest superclusters removed!\n");
	
		printf("\nmaximum number of spheres: %i\n", num_spheres_max);
		printf("rmin, rmax, bins: %f  %f  %i\n", rmin, rmax, bins);
		printf("2df VLC absolute magnititude limits :\t%f %f\n", Mlim1[k], Mlim2[k]);

		if ((incompMlim1[k]<0.0) || (match[k]>0.0))	printf("matched in magnitude range :\t\t%f %f\n", M1, M2);

		if      (considertype[k]==1) printf("eta type:\tEARLY\n");
		else if (considertype[k]==2) printf("eta type:\tLATE\n");
		else if (considertype[k]==3) printf("colour type:\tEARLY\n");
		else if (considertype[k]==4) printf("colour type:\tLATE\n");
		else                         printf("galaxy type:\tALL\n");
	
		printf("\ntotal volume above mask completeness threshold in VLC region:  %e\n", volume);
		printf("average limiting apparent magnititude across S+NGP: %f\n", magmin);
	
		printf("\nredshift limits: %f %f\n", zlimit1[k], zlimit2[k]);
		if ( (considertype[k]==1 || considertype[k]==2) && (zlimit2[k]>0.149) ) printf("catalogue cut at z=0.15\n");
		printf("comoving limits: %f %f\n", rlimit1[k], rlimit2[k]);

		if (considerregion[k] == 0) {
			printf("\nnumber of galaxies in VLC (sgp,ngp,tot):\t\t%i\t\t%i\t\t%i\n", Tnum[0], Tnum[1], Ndata);
			printf("complete number of galaxies in VLC (sgp,ngp,tot):\t%7.1f\t\t%7.1f\t\t%7.1f\n", TCnum[0], TCnum[1], CNdata);
		}
		else {
			printf("\nnumber of galaxies in VLC region:\t\t%i\n", Ndata);
			printf("complete number of galaxies in VLC region:\t%7.1f\n", CNdata);
		}
		if (keep[k]<1.0) printf("catalogue diluted by %f\n", keep[k]);
		
		printf("\naverage density and mean galaxy seperation:\t\t%e\t%f\n", density, mean_sep);
		printf("complete average density and mean galaxy seperation:\t%e\t%f\n", Cdensity, Cmean_sep);
	
		printf("\nGALAXIES:\nslice\tsgp\tngp\n");
		for (i=0;i<20;i++) printf("%i\t%i\t%i\n", i, num[k][0][i], num[k][1][i]);   // DISPLAY SLICE NUMBERS
		printf("\n\n");
	
		fprintf(fp_log[k], "\nGALAXIES:\nslice\tsgp\tngp\n");
		for (i=0;i<20;i++) fprintf(fp_log[k], "%i\t%i\t%i\n", i, num[k][0][i], num[k][1][i]);   // DISPLAY SLICE NUMBERS
		fprintf(fp_log[k], "\n"); fflush(fp_log[k]);
	
		fprintf(fp_log[k], "\ndata file: %s%s\n", DATA, ext_all);
		fprintf(fp_log[k], "output file: %s%s%s\n", directory, DATA, outfile[k]);
		if (completemock==1) fprintf(fp_log[k], "complete mock used\n");
		if (exclude[k]==1) fprintf(fp_log[k], "SGP region only!\n");
		else if (exclude[k]==0) fprintf(fp_log[k], "NGP region only!\n");
		
		fprintf(fp_log[k], "\nH0, omega0, lambda0: %f  %f  %f\n", H0, omega0, lambda0);
		fprintf(fp_log[k], "random seed: %i\n", seed);
		fprintf(fp_log[k], "sphere completeness threshold: %f\n", goodarea);
		fprintf(fp_log[k], "mask completeness threshold: %f\n", complete);
		fprintf(fp_log[k], "number of jackknife error slices: %i\n", stacks);
		if (cutregion_on==1) fprintf(fp_log[k], "two largest superclusters removed!\n");
	
		fprintf(fp_log[k], "\nmaximum number of spheres: %i\n", num_spheres_max);
		fprintf(fp_log[k], "rmin, rmax, bins: %f  %f  %i\n", rmin, rmax, bins);
		fprintf(fp_log[k], "2df VLC absolute magnititude limits :\t%f %f\n", Mlim1[k], Mlim2[k]);
		
		if ((incompMlim1[k]<0.0) || (match[k]>0.0))	fprintf(fp_log[k], "matched in magnitude range :\t\t%f %f\n", M1, M2);

		if      (considertype[k]==1) fprintf(fp_log[k], "eta type:\tEARLY\n");
		else if (considertype[k]==2) fprintf(fp_log[k], "eta type:\tLATE\n");
		else if (considertype[k]==3) fprintf(fp_log[k], "colour type:\tEARLY\n");
		else if (considertype[k]==4) fprintf(fp_log[k], "colour type:\tLATE\n");
		else                         fprintf(fp_log[k], "galaxy type:\tALL\n");

		fprintf(fp_log[k], "\ntotal volume above mask completeness threshold in VLC region:  %e\n", volume);
		fprintf(fp_log[k], "average limiting apparent magnititude across S+NGP %f\n", magmin);
	
		fprintf(fp_log[k], "\nredshift limits: %f %f\n", zlimit1[k], zlimit2[k]);
		if ( (considertype[k]==1 || considertype[k]==2) && (zlimit2[k]>0.149) ) fprintf(fp_log[k], "catalogue cut at z=0.15\n");
		fprintf(fp_log[k], "comoving limits: %f %f\n", rlimit1[k], rlimit2[k]);

		if (considerregion[k] == 0) {
			fprintf(fp_log[k], "\nnumber of galaxies in VLC (sgp,ngp,tot):\t\t%i\t\t%i\t\t%i\n", Tnum[0], Tnum[1], Ndata);
			fprintf(fp_log[k], "complete number of galaxies in VLC (sgp,ngp,tot):\t%7.1f\t\t%7.1f\t\t%7.1f\n", TCnum[0], TCnum[1], CNdata);
		}
		else {
			fprintf(fp_log[k], "\nnumber of galaxies in VLC region:\t\t%i\n", Ndata);
			fprintf(fp_log[k], "complete number of galaxies in VLC region:\t%7.1f\n", CNdata);
		}
		if (keep[k]<1.0) fprintf(fp_log[k], "catalogue diluted by %f\n", keep[k]);
		
		fprintf(fp_log[k], "\naverage density and mean galaxy seperation:\t\t%e\t%f\n", density, mean_sep);
		fprintf(fp_log[k], "complete average density and mean galaxy seperation:\t%e\t%f\n\n", Cdensity, Cmean_sep);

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

		strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[i]); strcat(dfile,ext_xiN); strcat(dfile,ext_err);
		if ((fp_errxiN[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open data file 005\n");
			return(1);
		}

		strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[i]); strcat(dfile,ext_SN); strcat(dfile,ext_err);
		if ((fp_errSN[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open data file 005\n");
			return(1);
		}

		strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[i]); strcat(dfile,ext_PN); strcat(dfile,ext_err);
		if ((fp_errPN[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open data file 006\n");
			return(1);
		}

		strcpy(dfile,ext_result); strcat(dfile,directory); strcat(dfile,DATA); strcat(dfile,outfile[i]); strcat(dfile,ext_vpf); strcat(dfile,ext_err);
		if ((fp_errvpf[i] = fopen(dfile, "w")) == NULL) {
			fprintf(stderr, "Couldn't open data file 005\n");
			return(1);
		}

	}


	
	
	// CALCULATE COUNTS
	
	printf("\nDetermining counts\n\n");
	for (i=0;i<klf;i++) { fprintf(fp_log[i], "Determining counts\n\n"); fflush(fp_log[i]); }
	
	done2=0;	strcpy(dirn[0],"S"); strcpy(dirn[1],"N");
	for (k=0;k<klf;k++) VLCfinished[k]=0;
	
	for (a=0;a<bins;a++) {    					// LOOP OVER ALL RADII
  
		time(&ta);
		
		for (k=0;k<klf;k++) {
			for (i=0;i<max;i++) count[k][i]=0.0;
			numgood[k]=numplaced[k]=numSGP[k]=0;
			for (stack=0;stack<20;stack++) {
				errnumgood[k][stack]=0;
				for (i=0;i<max;i++) errcount[k][stack][i]=0;
			}
		}

		Scom_sum=0.0; SNused=0;
		rsphere_volume = (4.0/3.0)*pi*pow(radius[a],3.0); radius_sq = radius[a]*radius[a];

		num_spheresFLOAT = 100.0*largestvolume/rsphere_volume;
		if (num_spheresFLOAT < 1000000.0/radius[a]) num_spheresFLOAT = 1000000.0/radius[a];
		if (num_spheresFLOAT > 1.0*num_spheres_max) num_spheresFLOAT = 1.0*num_spheres_max; 
		if (num_spheresFLOAT < 1.0*num_spheres_min) num_spheresFLOAT = 1.0*num_spheres_min;
		num_spheres = floor(num_spheresFLOAT);
		
		numREG[0]=floor(num_spheres*SNcut); numREG[1]=floor(num_spheres*(1.0-SNcut))-1;
		
		printf("bin %i: %i total spheres r=%6.3f .. ", a, num_spheres, radius[a]); fflush(stdout);
		for (i=0;i<klf;i++) { fprintf(fp_log[i], "bin %i: spheres r=%f .. ", a, radius[a]); fflush(fp_log[i]); }

		for (SN=0;SN<2;SN++) {

			SS=0; done=0; numbad=0;
			for (k=0;k<klf;k++) VLCdone[k]=VLCfinished[k];
			for (k=0;k<klf;k++) if (exclude[k]==SN) VLCdone[k]=1;
			limit=goodarea; extendedradius=radius[a]*pow(limit,-1.0/3.0);
			markers=floor(300.0*pow(radius[a],1.5)/rlimit2[SSS[SS]]);

			if (done2!=1) printf("%i%s ", SSS[SS], &dirn[SN]); fflush(stdout);
			
			for (;;) {		                  // LOOP OVER ALL SPHERES

				for (k=0;k<klf;k++) {
					if (VLCdone[SSS[SS]]==1) {
						
						SS++; if (SS<klf) {
							if (VLCfinished[SSS[SS]]!=1) printf("%i%s ", SSS[SS], &dirn[SN]); fflush(stdout);
							markers=floor(300.0*pow(radius[a],1.5)/rlimit2[SSS[SS]]);
						}
					}
				}
				
				if (SS>=klf) done=1;
				if ((done==1) || (done2==1)) break;

				
				ok=0; attempts=0;
				while (ok==0) {                  	// GET RANDOM SPHERE

					yep=0;
					while (yep==0) {

						xr = ran2(seedp1)*xxlim[SSS[SS]][SN];
						yr = (ran2(seedp1)-0.5)*2.0*yylim[SSS[SS]][SN];
						if (SN==0) zr = ran2(seedp1)*zzlim[SSS[SS]][SN];
						else       zr = (ran2(seedp1)-0.5)*2.0*zzlim[SSS[SS]][SN];

						d = sqrt( xr*xr + yr*yr + zr*zr );
						ra = atan(yr/xr); if (SN==1) ra=ra+pi; dec = asin(zr/d);
					
						which_reg2_(&ra,&dec,&region);
						if ((region==SN+1) && (d>(DMIN+radius[a]))) yep=1;

					}
				
					in_2df_mask_(&ra,&dec,&com,&mlim,&mu);                             // ACCOUNT FOR COMPLETENESS
					if ((complete<0.0) && (com<0.0)) mlim=magmin;
					dist = distanceMAX(mlim, Mlim1[SSS[SS]], considertype[SSS[SS]]);   // COMOVING DISTANCE
				
					if ((com>complete) && (d<(dist-radius[a]))) {

						oangle = atan(extendedradius/d);
						if (SN==1) rac=ra-pi-oangle; else rac=ra-oangle;

						if (rac<ra0) stack1=0; else if (rac<ra1) stack1=1; else if (rac<ra2) stack1=2;
						else if (rac<ra3) stack1=3; else if (rac<ra4) stack1=4; else if (rac<ra5) stack1=5;
						else if (rac<ra6) stack1=6; else if (rac<ra7) stack1=7; else if (rac<ra8) stack1=8;
						else if (rac<ra9) stack1=9; else if (rac<ra10) stack1=10; else if (rac<ra11) stack1=11;
						else if (rac<ra12) stack1=12; else if (rac<ra13) stack1=13; else if (rac<ra14) stack1=14;
						else if (rac<ra15) stack1=15; else if (rac<ra16) stack1=16; else if (rac<ra17) stack1=17;
						else if (rac<ra18) stack1=18; else stack1=19;

						if (SN==1) rac=ra-pi+oangle; else rac=ra+oangle;

						if (rac<ra0) stack2=0; else if (rac<ra1) stack2=1; else if (rac<ra2) stack2=2;
						else if (rac<ra3) stack2=3; else if (rac<ra4) stack2=4; else if (rac<ra5) stack2=5;
						else if (rac<ra6) stack2=6; else if (rac<ra7) stack2=7; else if (rac<ra8) stack2=8;
						else if (rac<ra9) stack2=9; else if (rac<ra10) stack2=10; else if (rac<ra11) stack2=11;
						else if (rac<ra12) stack2=12; else if (rac<ra13) stack2=13; else if (rac<ra14) stack2=14;
						else if (rac<ra15) stack2=15; else if (rac<ra16) stack2=16; else if (rac<ra17) stack2=17;
						else if (rac<ra18) stack2=18; else stack2=19;
					
						ok=1; stack=stack1;

						if (cutregion_on==1) {                                   // CUT OUT CENTRAL REGION REGION
							if ((SN==0) && (d>310.0) && (d<340.0) && (stack2>8) && (stack1<12)) ok=0;
							else if ( (SN==1) && (d>235.0) && (d<265.0) && (stack2>10) && (stack1<14)) ok=0;
						}
						
						while ((stack<=stack2) && (ok==1)) {

							i=0; m_count=0;                                       // CHECK HOLES and INCOMPLETE REGIONS
							while((i<nhol[SN][stack]) && (ok==1)) {
								if ( (rahol[SN][stack][i]-ra)*(rahol[SN][stack][i]-ra) + (dechol[SN][stack][i]-dec)*(dechol[SN][stack][i]-dec) < oangle*oangle ) m_count++;
								if (m_count>markers) ok=0;
								i++;
							}

							stack++;
						}

						if (ok==1) {                               // ESTIMATE BAD FRACTION OF SPHERE
										
							oangle = atan(radius[a]/d);
							outto=ceil(oangle/res2);

							Nused=0; com_sum=0.0;
							for (i=-outto;i<outto;i++) {
						
								ss = ra + i*res2;
								for (j=-outto;j<outto;j++) {
							
									tt = dec + j*res2;
								
									if ( (ss-ra)*(ss-ra)+(tt-dec)*(tt-dec) < oangle*oangle ) {
								
										if (completemock!=1) {       // INCOMPLETE CATALOGUE
											in_2df_mask_(&ss,&tt,&com,&mlimDUM,&mu);
											if (com>complete) com_sum = com_sum+com;
										}
													
										else if (complete>-2.0) {    // COMPLETE CATALOGUE WITH INCOMPLETE BOUNDARIES
											in_2df_mask_(&ss,&tt,&com,&mlimDUM,&mu);
											if (com>complete) com_sum = com_sum+1.0;
										}

										else {                       // COMPLETE CATALOGUE FULL WEDGE
											which_reg2_(&ss,&tt,&region);
											if (region==SN+1) com_sum = com_sum+1.0;
										}

										Nused++;
									}
								}
						
							}

							fraction = com_sum/(1.0*Nused);
							if (fraction<limit) ok=0;

						}
				
						if (ok==0) {            // ESCAPE IF THERE IS NO PLACE FOR A SPHERE
							attempts++;
							if (attempts>badperc) { ok=2; done=1; printf("X "); }
						}

						
						for (k=0;k<klf;k++) {   // WHICH VLC's CAN THIS SPHERE SAMPLE?
							if (VLCdone[k]==0) {
								dist = distanceMAX(mlim, Mlim1[k], considertype[k]);
								if ((d<dist-radius[a]) && (d>rlimit1[k]+radius[a])) go[k]=1; else go[k]=0;
							}
							else go[k]=0;
						}

						for (k=0;k<klf;k++) {   // MARK SPHERE IN VLC
							if (go[k]==1) numplaced[k]++;
						}

					}
	
								
				}     // IF STILL OK THEN CONTINUE
	
				if (ok==1) {
					
					rdashsq = radius_sq*pow(fraction,-2.0/3.0);    // RESCALE RADIUS TO MATCH COMPLETE VOLUME
						
					// NOW COUNT GALAXIES INSIDE SPHERE

					Scom_sum=Scom_sum+fraction; SNused++;

					for (k=0;k<klf;k++) {                                               // LOOP OVER ALL VLC'S
						if (go[k]==1) {

							sphere=0;
							for(stack=stack1;stack<=stack2;stack++) {
								for (i=0;i<num[k][SN][stack];i++) {                        // LOOP OVER ALL GALAXIES
									dr_sq = (x[k][SN][stack][i]-xr)*(x[k][SN][stack][i]-xr) + (y[k][SN][stack][i]-yr)*(y[k][SN][stack][i]-yr) + (z[k][SN][stack][i]-zr)*(z[k][SN][stack][i]-zr);
									if (dr_sq < rdashsq) sphere++;                          // LOOKING FOR GALAXIES INSIDE
								}						
							}
				
							if (sphere<max) count[k][sphere]++;
							numgood[k]++;
				
							// FOR JACKKNIFE ERROR ESTIMATE

							if (SN==1) rac=ra-pi; else rac=ra;      // IN WHICH REGION IS SPHERE CENTRE?

							if (rac<ra0) stack=0; else if (rac<ra1) stack=1; else if (rac<ra2) stack=2;
							else if (rac<ra3) stack=3; else if (rac<ra4) stack=4; else if (rac<ra5) stack=5;
							else if (rac<ra6) stack=6; else if (rac<ra7) stack=7; else if (rac<ra8) stack=8;
							else if (rac<ra9) stack=9; else if (rac<ra10) stack=10; else if (rac<ra11) stack=11;
							else if (rac<ra12) stack=12; else if (rac<ra13) stack=13; else if (rac<ra14) stack=14;
							else if (rac<ra15) stack=15; else if (rac<ra16) stack=16; else if (rac<ra17) stack=17;
							else if (rac<ra18) stack=18; else stack=19;

							stack = floor(stacks*stack/20.0);

							if (sphere<max) {                       // ERROR COUNTS
								for (i=0;i<stacks;i++) {
									if (i!=stack) { errcount[k][i][sphere]++; errnumgood[k][i]++; }
								}
							}
							else {
								for (i=0;i<stacks;i++) {
									if (i!=stack) errnumgood[k][i]++;
								}
							}

						}
					}
				
				}

/*  				for (k=0;k<klf;k++) if (numgood[k]-numSGP[k]>numREG[SN]) { */
/*  					VLCdone[k]=1; */
/*  					if (SN==0) numSGP[k]=numgood[k]; */
/*  				} */

				for (k=0;k<klf;k++) if (numplaced[k]-numSGP[k]>numREG[SN]) {
					VLCdone[k]=1;
					if (SN==0) numSGP[k]=numplaced[k];
				}
			
				getout=1;
				for (k=0;k<klf;k++) if (VLCdone[k]==0) getout=0;
				if (getout==1) done=1;

			}  // NEXT SPHERE
			
		}  // NEXT REGION

			
		// CALCULATE CIC STATISTIC

		for (k=0;k<klf;k++) {
			
			if (numgood[k]>0) {
			
				// CALCULATE PN
				for (i=0;i<max;i++) PN[i]=(1.0*count[k][i])/(1.0*numgood[k]);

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
			fprintf(fp_PN[k], "%i\t%f\t", a, radius[a]); for (i=0;i<2500;i++) fprintf(fp_PN[k], "%e\t",PN[i]); fprintf(fp_PN[k], "\n"); fflush(fp_PN[k]);
/*  			fprintf(fp_PN[k], "%i\t%f\t", a, radius[a]); for (i=0;i<max;i++)  fprintf(fp_PN[k], "%e\t",PN[i]); fprintf(fp_PN[k], "\n"); fflush(fp_PN[k]); */

		}

		// CALCULATE ERRORS WITH JACKKNIFE METHOD

		for (k=0;k<klf;k++) {
			
			for (stack=0;stack<stacks;stack++) {
			
				if (errnumgood[k][stack]>0) {
			
					// CALCULATE PN
					for (i=0;i<max;i++) PN[i]=(1.0*errcount[k][stack][i])/(1.0*errnumgood[k][stack]);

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

				errXi2[stack]=Xi2; errXi3[stack]=Xi3; errXi4[stack]=Xi4; errXi5[stack]=Xi5; errXi6[stack]=Xi6; errXi7[stack]=Xi7; errXi8[stack]=Xi8; errXi9[stack]=Xi9; errXi10[stack]=Xi10; 
				errS3[stack]=S3; errS4[stack]=S4; errS5[stack]=S5; errS6[stack]=S6; errS7[stack]=S7; errS8[stack]=S8; errS9[stack]=S9; errS10[stack]=S10;
				errPp[stack]=Pp; errPG[stack]=PG; errNave[stack]=Nave; errPratio[stack]=Pratio; errchi[stack]=chi;
				for (i=0;i<200;i++) errPN[stack][i]=PN[i];
			
			}

			// CALCULATE MEAN VALUES

			AerrPp=AerrPG=AerrNave=AerrPratio=Aerrchi=0.0;
			AerrXi2=AerrXi3=AerrXi4=AerrXi5=AerrXi6=AerrXi7=AerrXi8=AerrXi9=AerrXi10=0.0;
			AerrS3=AerrS4=AerrS5=AerrS6=AerrS7=AerrS8=AerrS9=AerrS10=0.0;
			for (i=0;i<200;i++) AerrPN[i]=0.0;

			for (stack=0;stack<stacks;stack++) {
			
				AerrPp=AerrPp+errPp[stack]; AerrPG=AerrPG+errPG[stack];  AerrNave=AerrNave+errNave[stack];
				AerrPratio=AerrPratio+errPratio[stack]; Aerrchi=Aerrchi+errchi[stack]; 

				AerrXi2=AerrXi2+errXi2[stack]; AerrXi3=AerrXi3+errXi3[stack]; AerrXi4=AerrXi4+errXi4[stack]; AerrXi5=AerrXi5+errXi5[stack]; 
				AerrXi6=AerrXi6+errXi6[stack]; AerrXi7=AerrXi7+errXi7[stack]; AerrXi8=AerrXi8+errXi8[stack]; AerrXi9=AerrXi9+errXi9[stack]; 
				AerrXi10=AerrXi10+errXi10[stack]; 

				AerrS3=AerrS3+errS3[stack]; AerrS4=AerrS4+errS4[stack]; AerrS5=AerrS5+errS5[stack]; AerrS6=AerrS6+errS6[stack];
				AerrS7=AerrS7+errS7[stack]; AerrS8=AerrS8+errS8[stack]; AerrS9=AerrS9+errS9[stack]; AerrS10=AerrS10+errS10[stack]; 

				for(i=0;i<200;i++) AerrPN[i]=AerrPN[i]+errPN[stack][i];

			}

			stacks2 = 1.0*stacks;

			AerrPp=AerrPp/stacks2; AerrPG=AerrPG/stacks2; AerrNave=AerrNave/stacks2; AerrPratio=AerrPratio/stacks2; Aerrchi=Aerrchi/stacks2;
			AerrXi2=AerrXi2/stacks2; AerrXi3=AerrXi3/stacks2; AerrXi4=AerrXi4/stacks2; AerrXi5=AerrXi5/stacks2; AerrXi6=AerrXi6/stacks2;
			AerrXi7=AerrXi7/stacks2; AerrXi8=AerrXi8/stacks2; AerrXi9=AerrXi9/stacks2; AerrXi10=AerrXi10/stacks2;
			AerrS3=AerrS3/stacks2; AerrS4=AerrS4/stacks2; AerrS5=AerrS5/stacks2; AerrS6=AerrS6/stacks2;
			AerrS7=AerrS7/stacks2; AerrS8=AerrS8/stacks2; AerrS9=AerrS9/stacks2; AerrS10=AerrS10/stacks2;
			for (i=0;i<200;i++) AerrPN[i]=AerrPN[i]/stacks2;

			// CALCULATE SIGMA FOR EACH
		
			ERPp=ERPG=ERNave=ERPratio=ERchi=0.0;
			ERXi2=ERXi3=ERXi4=ERXi5=ERXi6=ERXi7=ERXi8=ERXi9=ERXi10=0.0;
			ERS3=ERS4=ERS5=ERS6=ERS7=ERS8=ERS9=ERS10=0.0;
			for (i=0;i<200;i++) ERPN[i]=0.0;
			
			for (stack=0;stack<stacks;stack++) {

				ERPp=ERPp+(errPp[stack]-AerrPp)*(errPp[stack]-AerrPp);
				ERPG=ERPG+(errPG[stack]-AerrPG)*(errPG[stack]-AerrPG);
				ERNave=ERNave+(errNave[stack]-AerrNave)*(errNave[stack]-AerrNave);
				ERPratio=ERPratio+(errPratio[stack]-AerrPratio)*(errPratio[stack]-AerrPratio);
				ERchi=ERchi+(errchi[stack]-Aerrchi)*(errchi[stack]-Aerrchi);

				ERXi2=ERXi2+(errXi2[stack]-AerrXi2)*(errXi2[stack]-AerrXi2);
				ERXi3=ERXi3+(errXi3[stack]-AerrXi3)*(errXi3[stack]-AerrXi3);
				ERXi4=ERXi4+(errXi4[stack]-AerrXi4)*(errXi4[stack]-AerrXi4);
				ERXi5=ERXi5+(errXi5[stack]-AerrXi5)*(errXi5[stack]-AerrXi5);
				ERXi6=ERXi6+(errXi6[stack]-AerrXi6)*(errXi6[stack]-AerrXi6);
				ERXi7=ERXi7+(errXi7[stack]-AerrXi7)*(errXi7[stack]-AerrXi7);
				ERXi8=ERXi8+(errXi8[stack]-AerrXi8)*(errXi8[stack]-AerrXi8);
				ERXi9=ERXi9+(errXi9[stack]-AerrXi9)*(errXi9[stack]-AerrXi9);
				ERXi10=ERXi10+(errXi10[stack]-AerrXi10)*(errXi10[stack]-AerrXi10);

				ERS3=ERS3+(errS3[stack]-AerrS3)*(errS3[stack]-AerrS3);
				ERS4=ERS4+(errS4[stack]-AerrS4)*(errS4[stack]-AerrS4);
				ERS5=ERS5+(errS5[stack]-AerrS5)*(errS5[stack]-AerrS5);
				ERS6=ERS6+(errS6[stack]-AerrS6)*(errS6[stack]-AerrS6);
				ERS7=ERS7+(errS7[stack]-AerrS7)*(errS7[stack]-AerrS7);
				ERS8=ERS8+(errS8[stack]-AerrS8)*(errS8[stack]-AerrS8);
				ERS9=ERS9+(errS9[stack]-AerrS9)*(errS9[stack]-AerrS9);
				ERS10=ERS10+(errS10[stack]-AerrS10)*(errS10[stack]-AerrS10);

				for (i=0;i<200;i++) ERPN[i]=ERPN[i]+(errPN[stack][i]-AerrPN[i])*(errPN[stack][i]-AerrPN[i]);

			}

			stacks2 = 1.0*(stacks-1) / (1.0*stacks);
			
			ERPp=sqrt(ERPp*stacks2); ERPG=sqrt(ERPG*stacks2); ERNave=sqrt(ERNave*stacks2);
			ERPratio=sqrt(ERPratio*stacks2); ERchi=sqrt(ERchi*stacks2);
			ERXi2=sqrt(ERXi2*stacks2); ERXi3=sqrt(ERXi3*stacks2); ERXi4=sqrt(ERXi4*stacks2);
			ERXi5=sqrt(ERXi5*stacks2); ERXi6=sqrt(ERXi6*stacks2); ERXi7=sqrt(ERXi7*stacks2);
			ERXi8=sqrt(ERXi8*stacks2); ERXi9=sqrt(ERXi9*stacks2); ERXi10=sqrt(ERXi10*stacks2);
			ERS3=sqrt(ERS3*stacks2); ERS4=sqrt(ERS4*stacks2); ERS5=sqrt(ERS5*stacks2);
			ERS6=sqrt(ERS6*stacks2); ERS7=sqrt(ERS7*stacks2); ERS8=sqrt(ERS8*stacks2);
			ERS9=sqrt(ERS9*stacks2); ERS10=sqrt(ERS10*stacks2);
			for (i=0;i<200;i++) ERPN[i]=sqrt(ERPN[i]*stacks2);

		
			// WRITE TO FILE
		
			fprintf(fp_errxiN[k], "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", a, radius[a], ERXi2, ERXi3, ERXi4, ERXi5, ERXi6, ERXi7, ERXi8, ERXi9, ERXi10); fflush(fp_errxiN[k]);
			fprintf(fp_errSN[k], "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", a, radius[a], ERS3, ERS4, ERS5, ERS6, ERS7, ERS8, ERS9, ERS10); fflush(fp_errSN[k]);
			fprintf(fp_errvpf[k], "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", a, radius[a], ERPN[0], ERPp, ERNave, ERXi2, ERPratio, ERchi); fflush(fp_errvpf[k]);
			fprintf(fp_errPN[k], "%i\t%f\t", a, radius[a]); for (i=0;i<2500;i++) fprintf(fp_errPN[k], "%e\t", ERPN[i]); fprintf(fp_errPN[k], "\n"); fflush(fp_errPN[k]);
/*  			fprintf(fp_errPN[k], "%i\t%f\t", a, radius[a]); for (i=0;i<max;i++)  fprintf(fp_errPN[k], "%e\t", ERPN[i]); fprintf(fp_errPN[k], "\n"); fflush(fp_errPN[k]); */

		}

		
		// MISC OUTPUT
		
		time(&tb);
		
		for (k=0;k<klf;k++) if (numgood[k]==0) VLCfinished[k]=1;
		printf(".. "); for (k=0;k<klf;k++) printf("%i ", VLCfinished[SSS[k]]);

		done2=1;
		for (k=0;k<klf;k++) if (VLCfinished[k]==0) done2=0;
	
		if (SNused>0) ttt3=Scom_sum/(1.0*SNused);
		else ttt3=0.0;
		printf(".. frac %4.3f .. time: %6.2f min\n", ttt3, (tb-ta)/60.0);
		
		for (k=0;k<klf;k++) {
			
			fprintf(fp_log[k], "fraction %f .. ", ttt3);
			fprintf(fp_log[k], "%i spheres placed, %i spheres used, time: %f min\n", numplaced[k], numgood[k], (tb-ta)/60.0); fflush(fp_log[k]);
		
		}
		
	}           // NEXT RADIUS

	
	time(&t2);  // CONTINUE TIMER

	
	// OUTPUT RUN INFORMATION
	
	printf("\nCiCs took %5.3f hours\n", (t2-t1)/3600.0); fflush(stdout);	
	
	for (k=0;k<klf;k++) {

		fprintf(fp_log[k], "\nCiCs took %f hours\n", (t2-t1)/3600.0); fflush(fp_log[k]); 
	
	
		fprintf(fp_xiN[k], "\nbin\tradius\t\tXi2\t\tXi3\t\tXi4\t\tXi5\t\tXi6\t\tXi7\t\tXi8\t\tXi9\t\tXi10\n");
		fprintf(fp_errxiN[k], "\nbin\tradius\t\tXi2\t\tXi3\t\tXi4\t\tXi5\t\tXi6\t\tXi7\t\tXi8\t\tXi9\t\tXi10\n");
		fprintf(fp_SN[k], "\nbin\tradius\t\tS3\t\tS4\t\tS5\t\tS6\t\tS7\t\tS8\t\tS9\t\tS10\n");
		fprintf(fp_errSN[k], "\nbin\tradius\t\tS3\t\tS4\t\tS5\t\tS6\t\tS7\t\tS8\t\tS9\t\tS10\n");
		fprintf(fp_vpf[k], "\nbin\tradius\t\tP0\t\tPp\t\tNave\t\tXi2\t\tPratio\t\treduced VPF\n");
		fprintf(fp_errvpf[k], "\nbin\tradius\t\tP0\t\tPp\t\tNave\t\tXi2\t\tPratio\t\treduced VPF\n");

		fprintf(fp_log[k], "\ninit runtime :\t%f minutes\n", (t1-t0)/60.0);
		fprintf(fp_log[k], "P0 runtime :\t%f hours\n", (t2-t1)/3600.0);
	
		fprintf(fp_log[k], "\nOutput to file .... %s%s%s\n\n", directory, DATA, outfile[k]); fflush(fp_log[k]);


		fclose(fp_log[k]); fclose(fp_xiN[k]); fclose(fp_SN[k]); fclose(fp_PN[k]); fclose(fp_vpf[k]);
		fclose(fp_errxiN[k]); fclose(fp_errSN[k]); fclose(fp_errPN[k]); fclose(fp_errvpf[k]);
		
	}		

	
	exit(0);
	
}




float calculatevolume(float bright, float magmin, float Mlim1, float Mlim2, int type, int ii)
{
	
	int I;
	float dist, ramax1, ramin1, ramax2, ramin2, ramax3, ramin3, dec1, dec2, dec3, dec4;
	
	dist = distanceMIN(bright, Mlim2, type);                    // CLOSEST BOUNDARY
	locate_it_(&r_sel,&n_sel,&dist,&I); 	
	rlimit1[ii] = dist; zlimit1[ii] = z_sel[I];
	
	dist = distanceMAX(magmin, Mlim1, type);                       // FURTHEST BOUNDARY
	locate_it_(&r_sel,&n_sel,&dist,&I);  
	rlimit2[ii] = dist; zlimit2[ii] = z_sel[I];
		
	// sgp
	dec1 = -22.5*pi/180.0; dec2 = -27.5*pi/180.0; dec3 = -32.5*pi/180.0; dec4 = -37.5*pi/180.0;
	ramin1 = 21.8*pi/12.0-2.0*pi; ramin2 = 21.658333*pi/12.0-2.0*pi; ramin3 = 21.818887*pi/12.0-2.0*pi; 
	ramax1 = 3.4*pi/12.0; ramax2 = 3.725*pi/12.0; ramax3 = 3.48333*pi/12.0;
	
	sgpvol[ii] = (1.0/3.0)*(ramax1-ramin1)*(sin(dec1)-sin(dec2))*(pow(rlimit2[ii],3.0)-pow(rlimit1[ii],3.0));
	sgpvol[ii] = sgpvol[ii] + (1.0/3.0)*(ramax2-ramin2)*(sin(dec2)-sin(dec3))*(pow(rlimit2[ii],3.0)-pow(rlimit1[ii],3.0));
	sgpvol[ii] = sgpvol[ii] + (1.0/3.0)*(ramax3-ramin3)*(sin(dec3)-sin(dec4))*(pow(rlimit2[ii],3.0)-pow(rlimit1[ii],3.0));

	// ngp
	dec2 = 2.5*pi/180.0; dec3 = -7.5*pi/180.0;
	ramin1 = 9.833333*pi/12.0; ramax1 = 14.833333*pi/12.0;
	
	ngpvol[ii] = (1.0/3.0)*(ramax1-ramin1)*(sin(dec2)-sin(dec3))*(pow(rlimit2[ii],3.0)-pow(rlimit1[ii],3.0));

	// total
	totvol[ii] = sgpvol[ii] + ngpvol[ii];
	
}




float distanceMAX(float mmlim, float Mlimit, int type)
{
	
	int I;
	float ke, dist, distB, distR, redshift;


	/*  mean k+e correction - cole et al. 2005 */
	if (type != 3 && type != 4)
/*  	if (type == 1 || type == 2) */
	  {
		  dist = pow(10.0, 0.2*(mmlim-Mlimit-25.0));                 // ZOOM IN ON DISTANCE, REDSHIFT AND k+e CORRECTION
		  locate_it_(&l_sel,&n_sel,&dist,&I); redshift = z_sel[I];
		  ke = (0.327*redshift + 6.18*redshift*redshift) / (1.0 + 10.3*redshift*redshift*redshift);
		  dist = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));
		  locate_it_(&l_sel,&n_sel,&dist,&I); redshift = z_sel[I];
		  ke = (0.327*redshift + 6.18*redshift*redshift) / (1.0 + 10.3*redshift*redshift*redshift);
		  dist = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));              // LUMINOSITY DISTANCE IN THIS DIRECTION

		  dist = dist/(1.0+redshift);                                // COMOVING DISTANCE
	  }
	else	
	  {
		  /*  blue k+e correction - cole et al. 2005 */
		  distB = pow(10.0, 0.2*(mmlim-Mlimit-25.0));                 // ZOOM IN ON DISTANCE, REDSHIFT AND k+e CORRECTION
		  locate_it_(&l_sel,&n_sel,&distB,&I); redshift = z_sel[I];
		  ke = (0.282*redshift + 5.67*redshift*redshift) / (1.0 + 31.1*redshift*redshift*redshift);
		  distB = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));
		  locate_it_(&l_sel,&n_sel,&distB,&I); redshift = z_sel[I];
		  ke = (0.282*redshift + 5.67*redshift*redshift) / (1.0 + 31.1*redshift*redshift*redshift);
		  distB = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));              // LUMINOSITY DISTANCE IN THIS DIRECTION

		  /*  red k+e correction - cole et al. 2005 */
		  distR = pow(10.0, 0.2*(mmlim-Mlimit-25.0));                 // ZOOM IN ON DISTANCE, REDSHIFT AND k+e CORRECTION
		  locate_it_(&l_sel,&n_sel,&distR,&I); redshift = z_sel[I];
		  ke = (1.541*redshift + 6.78*redshift*redshift) / (1.0 + 7.95*redshift*redshift*redshift);
		  distR = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));
		  locate_it_(&l_sel,&n_sel,&distR,&I); redshift = z_sel[I];
		  ke = (1.541*redshift + 6.78*redshift*redshift) / (1.0 + 7.95*redshift*redshift*redshift);
		  distR = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));              // LUMINOSITY DISTANCE IN THIS DIRECTION

		  if (distB < distR)                 /*  take minimum distance! */
			  dist = distB/(1.0+redshift);
		  else
			  dist = distR/(1.0+redshift);  
	  }
	
	
	if (type == 1 || type == 2)                                    // CUT AT z=0.15 IF ETA TYPE
	{
		locate_it_(&r_sel,&n_sel,&dist,&I);	redshift = z_sel[I];
		if (redshift>0.15)
		{
			redshift=0.15;
			locate_it_(&z_sel,&n_sel,&redshift,&I);
			dist = r_sel[I];
		}
	}

	return dist;
	
}




float distanceMIN(float mmlim, float Mlimit, int type)
{
	
	int I;
	float ke, dist, distB, distR, redshift;


	/*  mean k+e correction - cole et al. 2005 */
	if (type != 3 && type != 4)
/*  	if (type == 1 || type == 2) */
	  {
		  dist = pow(10.0, 0.2*(mmlim-Mlimit-25.0));                 // ZOOM IN ON DISTANCE, REDSHIFT AND k+e CORRECTION
		  locate_it_(&l_sel,&n_sel,&dist,&I); redshift = z_sel[I];
		  ke = (0.327*redshift + 6.18*redshift*redshift) / (1.0 + 10.3*redshift*redshift*redshift);		  
		  dist = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));
		  locate_it_(&l_sel,&n_sel,&dist,&I); redshift = z_sel[I];
		  ke = (0.327*redshift + 6.18*redshift*redshift) / (1.0 + 10.3*redshift*redshift*redshift);
		  dist = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));              // LUMINOSITY DISTANCE IN THIS DIRECTION

		  dist = dist/(1.0+redshift);                                // COMOVING DISTANCE
	  }
	else
	  {
		  /*  blue k+e correction - cole et al. 2005 */
		  distB = pow(10.0, 0.2*(mmlim-Mlimit-25.0));                 // ZOOM IN ON DISTANCE, REDSHIFT AND k+e CORRECTION
		  locate_it_(&l_sel,&n_sel,&distB,&I); redshift = z_sel[I];
		  ke = (0.282*redshift + 5.67*redshift*redshift) / (1.0 + 31.1*redshift*redshift*redshift);
		  distB = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));
		  locate_it_(&l_sel,&n_sel,&distB,&I); redshift = z_sel[I];
		  ke = (0.282*redshift + 5.67*redshift*redshift) / (1.0 + 31.1*redshift*redshift*redshift);
		  distB = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));              // LUMINOSITY DISTANCE IN THIS DIRECTION

		  /*  red k+e correction - cole et al. 2005 */
		  distR = pow(10.0, 0.2*(mmlim-Mlimit-25.0));                 // ZOOM IN ON DISTANCE, REDSHIFT AND k+e CORRECTION
		  locate_it_(&l_sel,&n_sel,&distR,&I); redshift = z_sel[I];
		  ke = (1.541*redshift + 6.78*redshift*redshift) / (1.0 + 7.95*redshift*redshift*redshift);
		  distR = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));
		  locate_it_(&l_sel,&n_sel,&distR,&I); redshift = z_sel[I];
		  ke = (1.541*redshift + 6.78*redshift*redshift) / (1.0 + 7.95*redshift*redshift*redshift);
		  distR = pow(10.0, 0.2*(mmlim-Mlimit-25.0-ke));              // LUMINOSITY DISTANCE IN THIS DIRECTION

		  if (distB > distR)                 /*  take maximum distance! */
			  dist = distB/(1.0+redshift);
		  else
			  dist = distR/(1.0+redshift);
	  }
	
	
	if (type == 1 || type == 2)                                    // CUT AT z=0.15 IF ETA TYPE
	{
		locate_it_(&r_sel,&n_sel,&dist,&I);	redshift = z_sel[I];
		if (redshift>0.15)
		{
			redshift=0.15;
			locate_it_(&z_sel,&n_sel,&redshift,&I);
			dist = r_sel[I];
		}
	}

	return dist;
	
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




static void radix (short bitsOffset, ulong N, ulong *source, ulong *dest)
{
        ulong count[256];
        ulong *cp, *sp, s, c, i;

        cp = count;
        for (i = 256; i > 0; --i, ++cp)
                *cp = 0;

        sp = source;
        for (i = N; i > 0; --i, ++sp) {
                cp = count + ByteOf (*sp);
                ++(*cp);
        }

        s = 0;
        cp = count;
        for (i = 256; i > 0; --i, ++cp) {
                c = *cp;
                *cp = s;
                s += c;
        }

        sp = source;
        for (i = N; i > 0; --i, ++sp) {
                s = *sp;
                cp = count + ByteOf (s);
                dest[*cp] = s;
                ++(*cp);
        }
}




static void radix_sort (ulong *source, ulong N)
{
        ulong *temp = malloc (N * sizeof (ulong));
        assert (temp != NULL);

        radix (0, N, source, temp);
        radix (8, N, temp, source);
        radix (16, N, source, temp);
        radix (24, N, temp, source);

        free (temp);
}





