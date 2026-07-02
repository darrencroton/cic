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

float ran2(long *idum);

extern void in_sdss_mask_(double*,double*,float*,int*); //subroutine in_sdss_mask_radec2(radble,decdble,compl,isub)
extern void locate_it_(float*,int*,float*,int*);
extern void read_sel_(char*,float*,float*,float*,int*);

const double pi = 3.141592654;
const double light = 299790.0;		                   // IN km/s
const float H0 = 100.0;
const float omegaM = 0.3;
const float omegaL = 0.7;

const float grid_check = (8.0/60.0)*(3.141592654/180.0);  // FOR CHECK INSIDE GRID SPHERE POINTS - typical 8.0/60.0
const int num_spheres_min = 1000;                         // MINIMUM NUMBER OF SPHERES TO USE - typical 1000
const int badmax = 10;                                    // MAX NUMBER OF TRIES PER SPHERE - typical 50(x1.5)
const int max = 3000;                                     // MAXIMUM PN --- change below in static variables
const float bright = 15.0;                                // APPARENT MAGNITUDE BRIGHT LIMIT
const float faint = 17.65;                                // APPARENT MAGNITUDE FAINT LIMIT
const int patches = 25;                                   // NUMBER OF SURVEY PATCHES FOR JACKKNIFE

const char ext_data[] = "/Users/dcroton/Science/data/";
const char ext_result[] = "/Users/dcroton/Science/analysis/cic/results/";

const char ext_all[] = ".all";
const char ext_red[] = ".red";
const char ext_blu[] = ".blu";
const char ext_xyz[] = ".xyz";
const char ext_xiN[] = ".xiN";
const char ext_SN[] = ".SN";
const char ext_PN[] = ".PN";
const char ext_vpf[] = ".vpf";
const char ext_err[] = ".err";
const char ext_txt[] = ".txt";



int allthework_(void)
{

  int num[25], count[3000], errcount[25][3000];
  int Ndata, to, co, bins, i, j, k, a, b, c, I, ok, done, done_all, Nbad, colour, galcol;
  int patch, patchr, good_patch[25], attempts, sphere, outto, n_sel, writeGals; 
  
  static long numgood, numplaced, errnumgood[25];
  long num_spheres, num_spheres_max, numbad, Nused, spheres_used; 
  
  long seed=-1234, *seedp;
  seedp=&seed;

  static float x[25][25000], y[25][25000], z[20][25000], compl[25][25000];
  static float radius[100], Mlim_faint, Mlim_bright, decA, decB, raA, raB;

  float raF, decF, redshift, weight, mag_r, mag_R, dist, mag_u, mag_g, mag_i, mag_z;
  float rlimit_near, rlimit_far, zlimit_near, zlimit_far;
  float rmin, rmax, d, radius_sq, dr_sq, sky_point_sq, density, volume, rsphere_volume;
  float fraction, final_fraction, com, com_sum, mean_sep, Cmean_sep, CNdata, Cdensity;
  float xr, yr, zr, oangle, correction, complete, goodarea, badarea, outabounds;  
  float r_sel[2000], z_sel[2000], l_sel[2000], abs_zlimit=0.77;

  static double PN[3000], errPN[25][3000], AerrPN[3000], ERPN[3000];
  static double errNave[25], errchi[25], errPG[25], errPratio[25];
  static double errXi2[25], errXi3[25], errXi4[25], errXi5[25], errXi6[25], errXi7[25], errXi8[25], errXi9[25], errXi10[25];
  static double errS3[25], errS4[25], errS5[25], errS6[25], errS7[25], errS8[25], errS9[25], errS10[25], errPp[25];
  
  double ra, dec, ss, tt, patchesF, num_spheresFLOAT, rdashsq, extendedradius;
  double Pp, Nave, spheres_com_sum, m2, m3, m4, m5, m6, m7, m8, m9, m10;
  double chi, PG, Pratio, AerrNave, Aerrchi, AerrPG, AerrPratio;
  double mu2, mu3, mu4, mu5, mu6, mu7, mu8, mu9, mu10, k2, k3, k4, k5, k6, k7, k8, k9, k10;
  double Xi2, Xi3, Xi4, Xi5, Xi6, Xi7, Xi8, Xi9, Xi10, S3, S4, S5, S6, S7, S8, S9, S10, ttt3;
  double AerrXi2, AerrXi3, AerrXi4, AerrXi5, AerrXi6, AerrXi7, AerrXi8, AerrXi9, AerrXi10, AerrPp;
  double AerrS3, AerrS4, AerrS5, AerrS6, AerrS7, AerrS8, AerrS9, AerrS10;
  double ERXi2, ERXi3, ERXi4, ERXi5, ERXi6, ERXi7, ERXi8, ERXi9, ERXi10, ERNave, ERchi, ERPG, ERPratio;
  double ERS3, ERS4, ERS5, ERS6, ERS7, ERS8, ERS9, ERS10, ERPp;
  
  static char dfile[100], data_file[50], out_dir[100], in_dir[100], file_extn[50], comment[500], colext[50];
  static FILE *fp_xiN, *fp_SN, *fp_PN, *fp_vpf, *fp_errxiN, *fp_errSN, *fp_errPN, *fp_errvpf;
  
  FILE *fp_xyz, *fp_data;

  time_t t0, t1, t2, ta, tb;
  
  
  printf("\n*******************************************************************\n");
	printf("\nCounts-in-Cells - SDSS\n\n");
  time(&t0);

	
	
	// READ SELECTION FILE
	
	strcpy(dfile,ext_data); strcat(dfile,"sdss/2df_sgp.sel");
	read_sel_(&dfile, &abs_zlimit, &z_sel, &r_sel, &n_sel);
	for (i=0;i<n_sel;i++) 
    l_sel[i] = r_sel[i]*(1.0+z_sel[i]);    // LUMINOSITY DISTANCE



  // READ INPUT PARAMETERS & DETERMINE VALUES

  fscanf(stdin, "%s %s", &data_file, &comment);                    // DATAFILES
  fscanf(stdin, "%s %s", &in_dir, &comment);                       // WHERE INPUT COMES FROM
  fscanf(stdin, "%s %s", &out_dir, &comment);                      // WHERE OUTPUT WILL GO
  fscanf(stdin, "%f %f %i %s", &rmin, &rmax, &bins, &comment);     // SMALLEST & LARGEST SPHERE RADII AND # OF BINS
  fscanf(stdin, "%f %f %f %s", &complete, &goodarea, &badarea, &comment); // MINIMUM GLOBAL COMPLETENESS, MINIMUM SPHERE COMPLETENESS, MAXIMUM OUT-OF-BOUNDS SPHERE AREA
  fscanf(stdin, "%i %s", &num_spheres_max, &comment);              // NUMBER OF RANDOM SPHERES

  fscanf(stdin, "%s %s", &file_extn, &comment);                    // OUTPUT FILE EXTENSION
  fscanf(stdin, "%f %f %s", &Mlim_faint, &Mlim_bright, &comment);  // ABS MAG LIMITS - FAINT/BRIGHT
  fscanf(stdin, "%i %s", &colour, &comment);                       // DESIRED COLOUR: 0=ALL, 1=BLUE, 2=RED
  fscanf(stdin, "%i %s", &writeGals, &comment);                    // WRITE GALAXY X,Y,Z TO FILE


  switch(colour)
  {
    case 1: strcpy(colext, ext_blu); break;
    case 2: strcpy(colext, ext_red); break;
    default: strcpy(colext, ext_all); break;
  }



  // DEFINE SURVEY GEOMETRY AND LIMITS

  raA = 105.0*pi/180.0; raB = 275.0*pi/180.0;
  decA = -7.5*pi/180.0; decB = 72.5*pi/180.0; 

  rlimit_near = pow(10.0, 0.2*(bright-Mlim_bright-25.0));
	locate_it_(&l_sel,&n_sel,&rlimit_near,&I); 
  zlimit_near = z_sel[I]; rlimit_near /= (1.0+zlimit_near);

  rlimit_far = pow(10.0, 0.2*(faint-Mlim_faint-25.0));
  locate_it_(&l_sel,&n_sel,&rlimit_far,&I); 
  zlimit_far = z_sel[I]; rlimit_far /= (1.0+zlimit_far);



  // CALCULATE GOOD VOLUME FRACTION AND VOLUME

  printf("calculating hole and incompleteness percentage ...\n");

  co=0; to=100000;
  for (i=0;i<to;i++)
  {
    ra = raA + (raB-raA)*ran2(seedp);
    dec = decA + (decB-decA)*ran2(seedp);    
    patch=0; in_sdss_mask_(&ra,&dec,&com,&patch);
    if (com>complete) co++;
  }
  correction = (1.0*co)/(1.0*to);

  volume = correction * (1.0/3.0)*(raB-raA)*(sin(decB)-sin(decA))*(pow(rlimit_far,3.0)-pow(rlimit_near,3.0));



  // READ DATA

  printf("reading data points ...\n"); fflush(stdout);

  strcpy(dfile,ext_data); strcat(dfile,in_dir); strcat(dfile,data_file); strcat(dfile,ext_txt);
  if ((fp_data = fopen(dfile, "r")) == NULL) {
    fprintf(stderr, "Couldn't open data file 001: %s\n", dfile);
    return(1);
  }

  for(i=0;i<patches;i++) num[i]=0;
  
  for (;;) 
  {

    // fscanf(fp_data, "%f %f %f %f %f %f %f", &raF, &decF, &redshift, &weight, &mag_r, &mag_R, &dist);
    fscanf(fp_data, "%f %f %f %f %f %f %f %f %f %f %f", &raF, &decF, &redshift, &weight, &mag_r, &mag_R, &dist, &mag_u, &mag_g, &mag_i, &mag_z);
    if (feof(fp_data)) break;
    
    if (colour == 0) 
      galcol = 0;
    else 
      { if( mag_u-mag_r < 2.06-0.244*tanh((mag_R+20.07)/1.09) ) galcol = 1; else galcol = 2; }
      // { if(mag_g-mag_r < 0.8-0.3*(mag_R+20.0)) galcol = 1; else galcol = 2; }

    if ( (mag_R<Mlim_faint) && (mag_R>Mlim_bright) && (redshift>zlimit_near) && (redshift<zlimit_far) && colour==galcol) 
    {

      // printf("%f\t%f\t%i\n", mag_R, redshift, galcol);

      ra  = raF*pi/180.0;
      dec = decF*pi/180.0;
      
      patch=0; in_sdss_mask_(&ra,&dec,&com,&patch);      
      if(patch>0)
      {
        locate_it_(&z_sel,&n_sel,&redshift,&I); 
        dist = r_sel[I];

        x[patch-1][num[patch-1]] = dist*cos(dec)*cos(ra);
        y[patch-1][num[patch-1]] = dist*cos(dec)*sin(ra);
        z[patch-1][num[patch-1]] = dist*sin(dec);
        compl[patch-1][num[patch-1]] = 1.0/weight;

        num[patch-1]++;
      }

    }

  }



  // WRITE VLC CATALOGUE TO FILE FOR FUTURE USE

  if (writeGals==1)
  {

    strcpy(dfile,ext_result); strcat(dfile,out_dir); strcat(dfile,data_file); strcat(dfile,colext); strcat(dfile,file_extn); strcat(dfile,ext_xyz);
    if ((fp_xyz = fopen(dfile, "w")) == NULL) {
      fprintf(stderr, "Couldn't open data file 002: %s\n", fp_xyz);
      return(1);
    }

    for (i=0;i<patches;i++) {
      for (j=0;j<num[i];j++) {
        if (compl[i][j]>complete) 
          fprintf(fp_xyz, "%f\t%f\t%f\t%f\n", x[i][j], y[i][j], z[i][j], 1.0/compl[i][j]);
      }
    }

    fflush(fp_xyz); fclose(fp_xyz);
  }




  // DETERMINE RADIUS BINS AND GALAXY NUMBERS, DENSITIES ETC

  for (i=0;i<bins;i++) 
    radius[i] = rmin*pow(10,log10(rmax/rmin)*i/(bins-1));

  Ndata=0; CNdata=0.0;
  for (i=0;i<patches;i++) 
  {
    for (j=0;j<num[i];j++) 
    {		
      if (compl[i][j]>complete) 
      {
        Ndata++;
        CNdata += 1.0/compl[i][j];
      }
    }
  }

  density = 1.0*Ndata/volume;
  Cdensity = CNdata/volume;
  mean_sep = pow(density,-1.0/3.0);
  Cmean_sep = pow(Cdensity,-1.0/3.0);



  // CONFIRM PARAMETERS

  printf("\ndata file:\t%s%s%s%s\n", ext_data, in_dir, data_file, ext_txt);
  printf("output file:\t%s%s%s%s\n", ext_result, out_dir, data_file, file_extn);	
  printf("\nH0, omegaM, omegaL: %4.1f  %2.1f  %2.1f\n", H0, omegaM, omegaL);
  printf("sphere completeness threshold: %3.2f\n", goodarea);
  printf("maximum sphere out-of-bounds fraction: %3.2f\n", badarea);
  printf("mask completeness threshold: %3.2f\n", complete);
  printf("number of jackknife error patches: %i\n", patches);	
  printf("\nmaximum number of spheres: %i\n", num_spheres_max);
  printf("rmin, rmax, bins: %5.2f  %5.2f  %i\n", rmin, rmax, bins);
  printf("VLC absolute magnititude limits :\t%5.2f %5.2f\n", Mlim_faint, Mlim_bright);
  printf("which colours?\t"); if(colour==0) printf("ALL\n"); else { if(colour==1) printf("BLUE\n"); else printf("RED\n"); }
  printf("\ntotal volume above mask completeness threshold in VLC region:  %e\n", volume);
  printf("faint and bright apparent magnititude limits: %5.2f %5.2f\n", faint, bright);	
  printf("\nredshift limits: %4.3f %4.3f\n", zlimit_near, zlimit_far);
  printf("comoving limits: %5.2f %5.2f\n", rlimit_near, rlimit_far);
  printf("\nnumber of galaxies in VLC region:\t\t%i\n", Ndata);
  printf("complete number of galaxies in VLC region:\t%7.1f\n", CNdata);		
  printf("\naverage density and mean galaxy seperation:\t\t%e\t%f\n", density, mean_sep);
  printf("complete average density and mean galaxy seperation:\t%e\t%f\n", Cdensity, Cmean_sep);

  printf("\nGALAXIES:\npatch\tnumber\n");
  for (i=0;i<patches;i++) printf("%i\t%i\n", i, num[i]);



  // OPEN UP FILES FOR WRITING	

  strcpy(dfile,ext_result); strcat(dfile,out_dir); strcat(dfile,data_file); strcat(dfile,colext); strcat(dfile,file_extn); strcat(dfile,ext_xiN);
  if ((fp_xiN = fopen(dfile, "w")) == NULL) 
  {
    fprintf(stderr, "Couldn't open data file 003\n");
    return(1);
  }

  strcpy(dfile,ext_result); strcat(dfile,out_dir); strcat(dfile,data_file); strcat(dfile,colext); strcat(dfile,file_extn); strcat(dfile,ext_SN);
  if ((fp_SN = fopen(dfile, "w")) == NULL) 
  {
    fprintf(stderr, "Couldn't open data file 004\n");
    return(1);
  }

  strcpy(dfile,ext_result); strcat(dfile,out_dir); strcat(dfile,data_file); strcat(dfile,colext); strcat(dfile,file_extn); strcat(dfile,ext_PN);
  if ((fp_PN = fopen(dfile, "w")) == NULL) 
  {
    fprintf(stderr, "Couldn't open data file 005\n");
    return(1);
  }

  strcpy(dfile,ext_result); strcat(dfile,out_dir); strcat(dfile,data_file); strcat(dfile,colext); strcat(dfile,file_extn); strcat(dfile,ext_vpf);
  if ((fp_vpf = fopen(dfile, "w")) == NULL) 
  {
    fprintf(stderr, "Couldn't open data file 006\n");
    return(1);
  }

  strcpy(dfile,ext_result); strcat(dfile,out_dir); strcat(dfile,data_file); strcat(dfile,colext); strcat(dfile,file_extn); strcat(dfile,ext_xiN); strcat(dfile,ext_err);
  if ((fp_errxiN = fopen(dfile, "w")) == NULL) 
  {
    fprintf(stderr, "Couldn't open data file 007\n");
    return(1);
  }

  strcpy(dfile,ext_result); strcat(dfile,out_dir); strcat(dfile,data_file); strcat(dfile,colext); strcat(dfile,file_extn); strcat(dfile,ext_SN); strcat(dfile,ext_err);
  if ((fp_errSN = fopen(dfile, "w")) == NULL) 
  {
    fprintf(stderr, "Couldn't open data file 008\n");
    return(1);
  }

  strcpy(dfile,ext_result); strcat(dfile,out_dir); strcat(dfile,data_file); strcat(dfile,colext); strcat(dfile,file_extn); strcat(dfile,ext_PN); strcat(dfile,ext_err);
  if ((fp_errPN = fopen(dfile, "w")) == NULL) 
  {
    fprintf(stderr, "Couldn't open data file 009\n");
    return(1);
  }

  strcpy(dfile,ext_result); strcat(dfile,out_dir); strcat(dfile,data_file); strcat(dfile,colext); strcat(dfile,file_extn); strcat(dfile,ext_vpf); strcat(dfile,ext_err);
  if ((fp_errvpf = fopen(dfile, "w")) == NULL) 
  {
    fprintf(stderr, "Couldn't open data file 010\n");
    return(1);
  }



  // START TIMER	

  time(&t1); 
  printf("\ninitilization took %4.2f minutes\n", (t1-t0)/60.0);
  printf("\n*******************************************************************\n");

  // delete when done testing
  // strcpy(dfile,ext_result); strcat(dfile,out_dir); strcat(dfile,data_file); strcat(dfile,file_extn); strcat(dfile,".sphere");
  // if ((fp_xyz = fopen(dfile, "w")) == NULL) { fprintf(stderr, "Couldn't open data file 002.5: %s\n", fp_xyz); return(1); }



  // CALCULATE COUNTS

  printf("\nDetermining counts ...\n\n");

  done_all=0;

  for (a=0;a<bins;a++)     					// LOOP OVER ALL RADII
  {

    time(&ta);

    for (i=0;i<max;i++) count[i]=0.0;
    numgood=numplaced=0;
    for (j=0;j<patches;j++) 
    {
      errnumgood[j]=0;
      for (i=0;i<max;i++) errcount[j][i]=0;
    }

    spheres_com_sum=0.0; spheres_used=0;
    rsphere_volume = (4.0/3.0)*pi*pow(radius[a],3.0); 
    radius_sq = radius[a]*radius[a];

    num_spheresFLOAT = 100.0*volume/rsphere_volume;
    if (num_spheresFLOAT < 1000000.0/radius[a]) num_spheresFLOAT = 1000000.0/radius[a];
    if (num_spheresFLOAT > 1.0*num_spheres_max) num_spheresFLOAT = 1.0*num_spheres_max; 
    if (num_spheresFLOAT < 1.0*num_spheres_min) num_spheresFLOAT = 1.0*num_spheres_min;
    num_spheres = floor(num_spheresFLOAT);

    printf("bin %2i:  radius %5.2f ... %8i total spheres ... ", a, radius[a], num_spheres); fflush(stdout);

    done=0; numbad=0;
    extendedradius=radius[a]*pow(goodarea,-1.0/3.0);


    for (;;) 		                  // LOOP OVER ALL SPHERES
    {

      if ((done>0) || (done_all==1)) break;

      ok=0; attempts=0;
      while (ok==0 && done==0)                   	// GET ACCEPTABLE RANDOM SPHERE
      {

        // ***FIX SPHERE PLACEMENT*** - THE BELOW DOES NOT PLACE SPHERES EVENLY ACROSS THE WEDGE
        ra = raA + (raB-raA)*ran2(seedp);
        dec = decA + (decB-decA)*ran2(seedp);    
        d = (rlimit_near+radius[a]) + (rlimit_far-rlimit_near-2.0*radius[a])*ran2(seedp);

        xr = d*cos(dec)*cos(ra);
        yr = d*cos(dec)*sin(ra);
        zr = d*sin(dec);
        
        // delete when done testing
        // if(a==3) fprintf(fp_xyz, "%f\t%f\t%f\n", xr, yr, zr); 

        patchr=0; in_sdss_mask_(&ra,&dec,&com,&patchr);
        if (com>complete)              // MAKE SURE SPHERE CENTRE IS IN GOOD REGION
        {

          for(j=0;j<patches;j++) good_patch[j]=0;

          oangle = atan(radius[a]/d);             // ESTIMATE BAD FRACTION WITHIN SPHERE
          outto=ceil(oangle/grid_check);

          Nused=Nbad=0; com_sum=0.0;
          for (i=-outto-1;i<outto+1;i++) 
          {
            ss = ra + i*grid_check;
            for (j=-outto-1;j<outto+1;j++) 
            {
              tt = dec + j*grid_check;

              sky_point_sq = (ss-ra)*(ss-ra)+(tt-dec)*(tt-dec);
              if (sky_point_sq < 1.2*oangle*oangle)
              {     
                patch=0; in_sdss_mask_(&ss,&tt,&com,&patch);
                if(patch>0) good_patch[patch-1]=1;

                if (sky_point_sq<oangle*oangle) 
                {
                  if (com>complete) com_sum += com;
                  if (com<0.0) Nbad++;
                  Nused++;
                }
              }

            }	
          }

          fraction = com_sum/(1.0*Nused);
          outabounds = (1.0*Nbad)/(1.0*Nused);
          if (fraction>goodarea && outabounds<badarea) ok=1;

          if (ok==0)             // ESCAPE IF THERE IS NO PLACE FOR A SPHERE
          {
            attempts++;
            if (attempts>badmax) done=2; 
          }

        }			
      }     // IF STILL OK THEN CONTINUE


      if (ok==1 && done==0)         // NOW COUNT GALAXIES INSIDE SPHERE AND BIN ACCORDINGLY
      {

        spheres_used++;
        spheres_com_sum += fraction; 
        rdashsq = radius_sq*pow(fraction,-2.0/3.0);    // RESCALE RADIUS TO MATCH COMPLETE VOLUME

        sphere=0;
        for (i=0;i<patches;i++) 
        {
          if (good_patch[i]==1)
          {
            for (j=0;j<num[i];j++) 
            {
              dr_sq = 
                (x[i][j]-xr)*(x[i][j]-xr) + 
                (y[i][j]-yr)*(y[i][j]-yr) + 
                (z[i][j]-zr)*(z[i][j]-zr);

              if (dr_sq < rdashsq) sphere++;                          // LOOKING FOR GALAXIES INSIDE
            }
          }
        }

        if (sphere<max)                       // BIN COUNTS AND FOR JACKKNIFE ERRORS
        { 
          count[sphere]++;
          for (i=0;i<patches;i++) 
            if (i!=patchr-1) errcount[i][sphere]++;
        }

        numgood++;
        for (i=0;i<patches;i++) 
          if (i!=patchr-1) errnumgood[i]++; 

      }

      if (spheres_used>num_spheres) done=1;

    }  // NEXT SPHERE

    

    // CALCULATE CIC STATISTIC

    if (numgood>0) 
    {
    
      // CALCULATE PN
      for (i=0;i<max;i++) PN[i]=(1.0*count[i])/(1.0*numgood);
    
      // CALCULATE Pp AND Nave
      Nave=0.0;
      for (i=0;i<max;i++) Nave = Nave + i*PN[i];
      Pp = exp(-Nave);
    
      // CALCULATE XiJ  (J=2-10)
      if (Nave>0.0) 
      {
    
        m2=m3=m4=m5=m6=m7=m8=m9=m10=0.0;
        for (i=0;i<max;i++) 
        {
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
        mu8 = m8 - 28.0*m6*m2 - 56.0*m5*m3 - 35.0*m4*m4 + 420.0*m4*m2*m2 + 560.0*m3*m3*m2 - 
          630.0*m2*m2*m2*m2;
        mu9 = m9 - 36.0*m7*m2 - 84.0*m6*m3 - 126.0*m5*m4 + 756.0*m5*m2*m2 + 2520.0*m4*m3*m2 + 
          560.0*m3*m3*m3 - 7560.0*m3*m3*m2*m2*m2;
        mu10 = m10 - 45.0*m8*m2 - 120.0*m7*m3 - 210.0*m6*m4 + 1260.0*m6*m2*m2 - 126.0*m5*m5 + 
          5040.0*m5*m3*m2 + 3150.0*m4*m4*m2 + 4200.0*m4*m3*m3 - 18900.0*m4*m2*m2*m2 - 
          37800.0*m3*m3*m2*m2 + 22680.0*m2*m2*m2*m2*m2;
  
        Xi2 = mu2 - pow(Nave,-1.0);
        Xi3 = mu3 - 3.0*Xi2*pow(Nave,-1.0) - pow(Nave,-2.0);
        Xi4 = mu4 - 7.0*Xi2*pow(Nave,-2.0) - 6.0*Xi3*pow(Nave,-1.0) - pow(Nave,-3.0);
        Xi5 = mu5 - 15.0*Xi2*pow(Nave,-3.0) - 25.0*Xi3*pow(Nave,-2.0) - 10.0*Xi4*pow(Nave,-1.0) - 
          pow(Nave,-4.0);
        Xi6 = mu6 - 31.0*Xi2*pow(Nave,-4.0) - 90.0*Xi3*pow(Nave,-3.0) - 65.0*Xi4*pow(Nave,-2.0) - 
          15.0*Xi5*pow(Nave,-1.0) - pow(Nave,-5.0);
        Xi7 = mu7 - 63.0*Xi2*pow(Nave,-5.0) - 301.0*Xi3*pow(Nave,-4.0) - 350.0*Xi4*pow(Nave,-3.0) - 
          140.0*Xi5*pow(Nave,-2.0) - 21.0*Xi6*pow(Nave,-1.0) - pow(Nave,-6.0);
        Xi8 = mu8 - 127.0*Xi2*pow(Nave,-6.0) - 966.0*Xi3*pow(Nave,-5.0) - 1701.0*Xi4*pow(Nave,-4.0) - 
          1050.0*Xi5*pow(Nave,-3.0) - 266.0*Xi6*pow(Nave,-2.0) - 28.0*Xi7*pow(Nave,-1.0) - pow(Nave,-7.0);
        Xi9 = mu9 - 255.0*Xi2*pow(Nave,-7.0) - 3025.0*Xi3*pow(Nave,-6.0) - 7770.0*Xi4*pow(Nave,-5.0) - 
          6951.0*Xi5*pow(Nave,-4.0) - 2646.0*Xi6*pow(Nave,-3.0) - 462.0*Xi7*pow(Nave,-2.0) - 
          36.0*Xi8*pow(Nave,-1.0) - pow(Nave,-8.0);
        Xi10 = mu10 - 511.0*Xi2*pow(Nave,-8.0) - 9330.0*Xi3*pow(Nave,-7.0) - 34105.0*Xi4*pow(Nave,-6.0) -
          42525.0*Xi5*pow(Nave,-5.0) - 22827.0*Xi6*pow(Nave,-4.0) - 5880.0*Xi7*pow(Nave,-3.0) - 
          750.0*Xi8*pow(Nave,-2.0) - 45.0*Xi9*pow(Nave,-1.0) - pow(Nave,-9.0);
    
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
      else 
        Xi2=Xi3=Xi4=Xi5=Xi6=Xi7=Xi8=Xi9=Xi10=S3=S4=S5=S6=S7=S8=S9=S10=PG=Pratio=chi=0.0;
    
    }
    else
    {
      for (i=0;i<max;i++) PN[i]=0.0;
      Pp=PG=Pratio=chi=Nave=0.0;
      Xi2=Xi3=Xi4=Xi5=Xi6=Xi7=Xi8=Xi9=Xi10=S3=S4=S5=S6=S7=S8=S9=S10=0.0;
    }
    
    // WRITE TO FILE
    
    fprintf(fp_xiN, "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", 
      a, radius[a], Xi2, Xi3, Xi4, Xi5, Xi6, Xi7, Xi8, Xi9, Xi10); fflush(fp_xiN);
    
    fprintf(fp_SN, "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", 
      a, radius[a], S3, S4, S5, S6, S7, S8, S9, S10); fflush(fp_SN);
    
    fprintf(fp_vpf, "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", 
      a, radius[a], PN[0], Pp, Nave, Xi2, Pratio, chi); fflush(fp_vpf);
    
    fprintf(fp_PN, "%i\t%f\t", a, radius[a]); 
    // for (i=0;i<max;i++)  fprintf(fp_PN, "%e\t",PN[i]); 
    for (i=0;i<2500;i++) fprintf(fp_PN, "%e\t",PN[i]); 
    fprintf(fp_PN, "\n"); fflush(fp_PN);
    
    
    
    // CALCULATE ERRORS WITH JACKKNIFE METHOD
    
    for (j=0;j<patches;j++) 
    {
    
      if (errnumgood[j]>0) 
      {
    
        // CALCULATE PN
        for (i=0;i<max;i++) PN[i]=(1.0*errcount[j][i])/(1.0*errnumgood[j]);
    
        // CALCULATE Pp AND Nave
        Nave=0.0;
        for (i=0;i<max;i++) Nave = Nave + i*PN[i];
        Pp = exp(-Nave);
    
        // CALCULATE XiJ  (J=2-10)
        if (Nave>0.0) 
        {
    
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
          mu8 = m8 - 28.0*m6*m2 - 56.0*m5*m3 - 35.0*m4*m4 + 420.0*m4*m2*m2 + 560.0*m3*m3*m2 - 
            630.0*m2*m2*m2*m2;
          mu9 = m9 - 36.0*m7*m2 - 84.0*m6*m3 - 126.0*m5*m4 + 756.0*m5*m2*m2 + 2520.0*m4*m3*m2 + 
            560.0*m3*m3*m3 - 7560.0*m3*m3*m2*m2*m2;
          mu10 = m10 - 45.0*m8*m2 - 120.0*m7*m3 - 210.0*m6*m4 + 1260.0*m6*m2*m2 - 126.0*m5*m5 + 
            5040.0*m5*m3*m2 + 3150.0*m4*m4*m2 + 4200.0*m4*m3*m3 - 18900.0*m4*m2*m2*m2 - 
            37800.0*m3*m3*m2*m2 + 22680.0*m2*m2*m2*m2*m2;
    
          Xi2 = mu2 - pow(Nave,-1.0);
          Xi3 = mu3 - 3.0*Xi2*pow(Nave,-1.0) - pow(Nave,-2.0);
          Xi4 = mu4 - 7.0*Xi2*pow(Nave,-2.0) - 6.0*Xi3*pow(Nave,-1.0) - pow(Nave,-3.0);
          Xi5 = mu5 - 15.0*Xi2*pow(Nave,-3.0) - 25.0*Xi3*pow(Nave,-2.0) - 10.0*Xi4*pow(Nave,-1.0) - 
            pow(Nave,-4.0);
          Xi6 = mu6 - 31.0*Xi2*pow(Nave,-4.0) - 90.0*Xi3*pow(Nave,-3.0) - 65.0*Xi4*pow(Nave,-2.0) - 
            15.0*Xi5*pow(Nave,-1.0) - pow(Nave,-5.0);
          Xi7 = mu7 - 63.0*Xi2*pow(Nave,-5.0) - 301.0*Xi3*pow(Nave,-4.0) - 350.0*Xi4*pow(Nave,-3.0) - 
            140.0*Xi5*pow(Nave,-2.0) - 21.0*Xi6*pow(Nave,-1.0) - pow(Nave,-6.0);
          Xi8 = mu8 - 127.0*Xi2*pow(Nave,-6.0) - 966.0*Xi3*pow(Nave,-5.0) - 1701.0*Xi4*pow(Nave,-4.0) - 
            1050.0*Xi5*pow(Nave,-3.0) - 266.0*Xi6*pow(Nave,-2.0) - 28.0*Xi7*pow(Nave,-1.0) - pow(Nave,-7.0);
          Xi9 = mu9 - 255.0*Xi2*pow(Nave,-7.0) - 3025.0*Xi3*pow(Nave,-6.0) - 7770.0*Xi4*pow(Nave,-5.0) - 
            6951.0*Xi5*pow(Nave,-4.0) - 2646.0*Xi6*pow(Nave,-3.0) - 462.0*Xi7*pow(Nave,-2.0) - 
            36.0*Xi8*pow(Nave,-1.0) - pow(Nave,-8.0);
          Xi10 = mu10 - 511.0*Xi2*pow(Nave,-8.0) - 9330.0*Xi3*pow(Nave,-7.0) - 34105.0*Xi4*pow(Nave,-6.0) -
            42525.0*Xi5*pow(Nave,-5.0) - 22827.0*Xi6*pow(Nave,-4.0) - 5880.0*Xi7*pow(Nave,-3.0) - 
            750.0*Xi8*pow(Nave,-2.0) - 45.0*Xi9*pow(Nave,-1.0) - pow(Nave,-9.0);
    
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
        else 
          Xi2=Xi3=Xi4=Xi5=Xi6=Xi7=Xi8=Xi9=Xi10=S3=S4=S5=S6=S7=S8=S9=S10=PG=Pratio=chi=0.0;
    
      }
      else 
      {
        for (i=0;i<max;i++) PN[i]=0.0;
        Pp=PG=Pratio=chi=Nave=0.0;
        Xi2=Xi3=Xi4=Xi5=Xi6=Xi7=Xi8=Xi9=Xi10=S3=S4=S5=S6=S7=S8=S9=S10=0.0;
      }
    
      errXi2[j]=Xi2; errXi3[j]=Xi3; errXi4[j]=Xi4; errXi5[j]=Xi5; 
      errXi6[j]=Xi6; errXi7[j]=Xi7; errXi8[j]=Xi8; errXi9[j]=Xi9; errXi10[j]=Xi10; 
      errS3[j]=S3; errS4[j]=S4; errS5[j]=S5; errS6[j]=S6; 
      errS7[j]=S7; errS8[j]=S8; errS9[j]=S9; errS10[j]=S10;
      errPp[j]=Pp; errPG[j]=PG; errNave[j]=Nave; errPratio[j]=Pratio; errchi[j]=chi;
      for (i=0;i<200;i++) errPN[j][i]=PN[i];
    
    }
    
    // CALCULATE MEAN VALUES
    
    AerrPp=AerrPG=AerrNave=AerrPratio=Aerrchi=0.0;
    AerrXi2=AerrXi3=AerrXi4=AerrXi5=AerrXi6=AerrXi7=AerrXi8=AerrXi9=AerrXi10=0.0;
    AerrS3=AerrS4=AerrS5=AerrS6=AerrS7=AerrS8=AerrS9=AerrS10=0.0;
    for (i=0;i<200;i++) AerrPN[i]=0.0;
    
    for (j=0;j<patches;j++) 
    {
      
      AerrPp=AerrPp+errPp[j]; AerrPG=AerrPG+errPG[j];  AerrNave=AerrNave+errNave[j];
      AerrPratio=AerrPratio+errPratio[j]; Aerrchi=Aerrchi+errchi[j]; 
    
      AerrXi2=AerrXi2+errXi2[j]; AerrXi3=AerrXi3+errXi3[j]; AerrXi4=AerrXi4+errXi4[j]; AerrXi5=AerrXi5+errXi5[j]; 
      AerrXi6=AerrXi6+errXi6[j]; AerrXi7=AerrXi7+errXi7[j]; AerrXi8=AerrXi8+errXi8[j]; AerrXi9=AerrXi9+errXi9[j]; 
      AerrXi10=AerrXi10+errXi10[j]; 
    
      AerrS3=AerrS3+errS3[j]; AerrS4=AerrS4+errS4[j]; AerrS5=AerrS5+errS5[j]; AerrS6=AerrS6+errS6[j];
      AerrS7=AerrS7+errS7[j]; AerrS8=AerrS8+errS8[j]; AerrS9=AerrS9+errS9[j]; AerrS10=AerrS10+errS10[j]; 
    
      for(i=0;i<200;i++) AerrPN[i]=AerrPN[i]+errPN[j][i];
    
    }
    
    patchesF = 1.0*patches;
    
    AerrPp=AerrPp/patchesF; AerrPG=AerrPG/patchesF; AerrNave=AerrNave/patchesF; AerrPratio=AerrPratio/patchesF; Aerrchi=Aerrchi/patchesF;
    AerrXi2=AerrXi2/patchesF; AerrXi3=AerrXi3/patchesF; AerrXi4=AerrXi4/patchesF; AerrXi5=AerrXi5/patchesF; AerrXi6=AerrXi6/patchesF;
    AerrXi7=AerrXi7/patchesF; AerrXi8=AerrXi8/patchesF; AerrXi9=AerrXi9/patchesF; AerrXi10=AerrXi10/patchesF;
    AerrS3=AerrS3/patchesF; AerrS4=AerrS4/patchesF; AerrS5=AerrS5/patchesF; AerrS6=AerrS6/patchesF;
    AerrS7=AerrS7/patchesF; AerrS8=AerrS8/patchesF; AerrS9=AerrS9/patchesF; AerrS10=AerrS10/patchesF;
    for (i=0;i<200;i++) AerrPN[i]=AerrPN[i]/patchesF;
    
    // CALCULATE SIGMA FOR EACH
    
    ERPp=ERPG=ERNave=ERPratio=ERchi=0.0;
    ERXi2=ERXi3=ERXi4=ERXi5=ERXi6=ERXi7=ERXi8=ERXi9=ERXi10=0.0;
    ERS3=ERS4=ERS5=ERS6=ERS7=ERS8=ERS9=ERS10=0.0;
    for (i=0;i<200;i++) ERPN[i]=0.0;
    
    for (j=0;j<patches;j++) 
    {
    
      ERPp=ERPp+(errPp[j]-AerrPp)*(errPp[j]-AerrPp);
      ERPG=ERPG+(errPG[j]-AerrPG)*(errPG[j]-AerrPG);
      ERNave=ERNave+(errNave[j]-AerrNave)*(errNave[j]-AerrNave);
      ERPratio=ERPratio+(errPratio[j]-AerrPratio)*(errPratio[j]-AerrPratio);
      ERchi=ERchi+(errchi[j]-Aerrchi)*(errchi[j]-Aerrchi);
    
      ERXi2=ERXi2+(errXi2[j]-AerrXi2)*(errXi2[j]-AerrXi2);
      ERXi3=ERXi3+(errXi3[j]-AerrXi3)*(errXi3[j]-AerrXi3);
      ERXi4=ERXi4+(errXi4[j]-AerrXi4)*(errXi4[j]-AerrXi4);
      ERXi5=ERXi5+(errXi5[j]-AerrXi5)*(errXi5[j]-AerrXi5);
      ERXi6=ERXi6+(errXi6[j]-AerrXi6)*(errXi6[j]-AerrXi6);
      ERXi7=ERXi7+(errXi7[j]-AerrXi7)*(errXi7[j]-AerrXi7);
      ERXi8=ERXi8+(errXi8[j]-AerrXi8)*(errXi8[j]-AerrXi8);
      ERXi9=ERXi9+(errXi9[j]-AerrXi9)*(errXi9[j]-AerrXi9);
      ERXi10=ERXi10+(errXi10[j]-AerrXi10)*(errXi10[j]-AerrXi10);
    
      ERS3=ERS3+(errS3[j]-AerrS3)*(errS3[j]-AerrS3);
      ERS4=ERS4+(errS4[j]-AerrS4)*(errS4[j]-AerrS4);
      ERS5=ERS5+(errS5[j]-AerrS5)*(errS5[j]-AerrS5);
      ERS6=ERS6+(errS6[j]-AerrS6)*(errS6[j]-AerrS6);
      ERS7=ERS7+(errS7[j]-AerrS7)*(errS7[j]-AerrS7);
      ERS8=ERS8+(errS8[j]-AerrS8)*(errS8[j]-AerrS8);
      ERS9=ERS9+(errS9[j]-AerrS9)*(errS9[j]-AerrS9);
      ERS10=ERS10+(errS10[j]-AerrS10)*(errS10[j]-AerrS10);
    
      for (i=0;i<200;i++) ERPN[i]=ERPN[i]+(errPN[j][i]-AerrPN[i])*(errPN[j][i]-AerrPN[i]);
    
    }
    
    patchesF = 1.0*(patches-1) / (1.0*patches);
    
    ERPp=sqrt(ERPp*patchesF); ERPG=sqrt(ERPG*patchesF); ERNave=sqrt(ERNave*patchesF);
    ERPratio=sqrt(ERPratio*patchesF); ERchi=sqrt(ERchi*patchesF);
    ERXi2=sqrt(ERXi2*patchesF); ERXi3=sqrt(ERXi3*patchesF); ERXi4=sqrt(ERXi4*patchesF);
    ERXi5=sqrt(ERXi5*patchesF); ERXi6=sqrt(ERXi6*patchesF); ERXi7=sqrt(ERXi7*patchesF);
    ERXi8=sqrt(ERXi8*patchesF); ERXi9=sqrt(ERXi9*patchesF); ERXi10=sqrt(ERXi10*patchesF);
    ERS3=sqrt(ERS3*patchesF); ERS4=sqrt(ERS4*patchesF); ERS5=sqrt(ERS5*patchesF);
    ERS6=sqrt(ERS6*patchesF); ERS7=sqrt(ERS7*patchesF); ERS8=sqrt(ERS8*patchesF);
    ERS9=sqrt(ERS9*patchesF); ERS10=sqrt(ERS10*patchesF);
    for (i=0;i<200;i++) ERPN[i]=sqrt(ERPN[i]*patchesF);
    
    // WRITE TO FILE
    
    fprintf(fp_errxiN, "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", 
      a, radius[a], ERXi2, ERXi3, ERXi4, ERXi5, ERXi6, ERXi7, ERXi8, ERXi9, ERXi10); fflush(fp_errxiN);
    
    fprintf(fp_errSN, "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", 
      a, radius[a], ERS3, ERS4, ERS5, ERS6, ERS7, ERS8, ERS9, ERS10); fflush(fp_errSN);
    
    fprintf(fp_errvpf, "%i\t%f\t%f\t%f\t%f\t%f\t%f\t%f\n", 
      a, radius[a], ERPN[0], ERPp, ERNave, ERXi2, ERPratio, ERchi); fflush(fp_errvpf);
    
    fprintf(fp_errPN, "%i\t%f\t", a, radius[a]); 
    // for (i=0;i<max;i++)  fprintf(fp_errPN, "%e\t", ERPN[i]);
    for (i=0;i<2500;i++) fprintf(fp_errPN, "%e\t", ERPN[i]); 
    fprintf(fp_errPN, "\n"); fflush(fp_errPN);



    // MISC OUTPUT

    time(&tb);

    if (numgood==0) done_all = 1;

    if (spheres_used>0) 
      final_fraction = spheres_com_sum/(1.0*spheres_used);
    else 
      final_fraction = 0.0;
      
    printf("frac %3.2f ... time: %4.1f min", final_fraction, (tb-ta)/60.0);
    if (done==2 || done_all==1) printf(" X - %i good spheres\n", spheres_used); else printf("\n"); 

    // delete when done testing
    // if(a==3) fclose(fp_xyz); 


  }           // NEXT RADIUS



  // OUTPUT FINAL RUN INFORMATION

  time(&t2);
  printf("\nCiCs took %5.3f hours\n", (t2-t1)/3600.0); fflush(stdout);	
  fclose(fp_xiN); fclose(fp_SN); fclose(fp_PN); fclose(fp_vpf);
  fclose(fp_errxiN); fclose(fp_errSN); fclose(fp_errPN); fclose(fp_errvpf);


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







