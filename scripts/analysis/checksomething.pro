pro checksomething

  restore, 'vpf_template.dat'
  dumF = 0.0


  which2 = '200'
  close, 1

;;; read and calculate HV errors
  B01 = read_ascii('./hubble/mock1_incomp.'+which2+'.vpf', template = vpf_template)
  B02 = read_ascii('./hubble/mock2_incomp.'+which2+'.vpf', template = vpf_template)
  B03 = read_ascii('./hubble/mock3_incomp.'+which2+'.vpf', template = vpf_template)
  B04 = read_ascii('./hubble/mock4_incomp.'+which2+'.vpf', template = vpf_template)
  B05 = read_ascii('./hubble/mock5_incomp.'+which2+'.vpf', template = vpf_template)
  B06 = read_ascii('./hubble/mock6_incomp.'+which2+'.vpf', template = vpf_template)
  B07 = read_ascii('./hubble/mock6_incomp.'+which2+'.vpf', template = vpf_template)
  B08 = read_ascii('./hubble/mock8_incomp.'+which2+'.vpf', template = vpf_template)
  B09 = read_ascii('./hubble/mock9_incomp.'+which2+'.vpf', template = vpf_template)
  B10 = read_ascii('./hubble/mock10_incomp.'+which2+'.vpf', template = vpf_template)
  B11 = read_ascii('./hubble/mock11_incomp.'+which2+'.vpf', template = vpf_template)
  B12 = read_ascii('./hubble/mock12_incomp.'+which2+'.vpf', template = vpf_template)
  B13 = read_ascii('./hubble/mock13_incomp.'+which2+'.vpf', template = vpf_template)
  B14 = read_ascii('./hubble/mock14_incomp.'+which2+'.vpf', template = vpf_template)
  B15 = read_ascii('./hubble/mock15_incomp.'+which2+'.vpf', template = vpf_template)
  B16 = read_ascii('./hubble/mock16_incomp.'+which2+'.vpf', template = vpf_template)
  B17 = read_ascii('./hubble/mock17_incomp.'+which2+'.vpf', template = vpf_template)
  B18 = read_ascii('./hubble/mock18_incomp.'+which2+'.vpf', template = vpf_template)
  B19 = read_ascii('./hubble/mock19_incomp.'+which2+'.vpf', template = vpf_template)
  B20 = read_ascii('./hubble/mock20_incomp.'+which2+'.vpf', template = vpf_template)
  B21 = read_ascii('./hubble/mock21_incomp.'+which2+'.vpf', template = vpf_template)
  B22 = read_ascii('./hubble/mock22_incomp.'+which2+'.vpf', template = vpf_template)


  plot, findgen(10), /NODATA, xtitle = 'N!4n!3', ytitle = '!4v!3 = -ln(P!D0!N)/N', xcharsize = 0.000001, $
        xrange = [0.005, 100], yrange = [0, 1.05], xstyle = 1, /xlog,  ystyle = 1, ymargin = [0, 4], charsize = csiz

 x = findgen(200000)/1000.0
  kkk = x/x
  oplot, x, (1-exp(-x))/x, linestyle = 0
  oplot, x, alog(1+x)/x, linestyle = 0
  oplot, x, (sqrt(1+2*x)-1)/x, linestyle = 0
  oplot, x, 1.0-0.5*x, linestyle = 0

  oplot, B01.Nave*B01.Xi2, B01.chi, linestyle = 1
  oplot, B02.Nave*B02.Xi2, B02.chi, linestyle = 1
  oplot, B03.Nave*B03.Xi2, B03.chi, linestyle = 1
  oplot, B04.Nave*B04.Xi2, B04.chi, linestyle = 1
  oplot, B05.Nave*B05.Xi2, B05.chi, linestyle = 1
  oplot, B06.Nave*B06.Xi2, B06.chi, linestyle = 1
  oplot, B07.Nave*B07.Xi2, B07.chi, linestyle = 1
  oplot, B08.Nave*B08.Xi2, B08.chi, linestyle = 1
  oplot, B09.Nave*B09.Xi2, B09.chi, linestyle = 1
  oplot, B10.Nave*B10.Xi2, B10.chi, linestyle = 1
  oplot, B11.Nave*B11.Xi2, B11.chi, linestyle = 1
  oplot, B12.Nave*B12.Xi2, B12.chi, linestyle = 1
  oplot, B13.Nave*B13.Xi2, B13.chi, linestyle = 1
  oplot, B14.Nave*B14.Xi2, B14.chi, linestyle = 1
  oplot, B15.Nave*B15.Xi2, B15.chi, linestyle = 1
  oplot, B16.Nave*B16.Xi2, B16.chi, linestyle = 1
  oplot, B17.Nave*B17.Xi2, B17.chi, linestyle = 1
  oplot, B18.Nave*B18.Xi2, B18.chi, linestyle = 1
  oplot, B19.Nave*B19.Xi2, B19.chi, linestyle = 1
  oplot, B20.Nave*B20.Xi2, B20.chi, linestyle = 1
  oplot, B21.Nave*B21.Xi2, B21.chi, linestyle = 1
  oplot, B22.Nave*B22.Xi2, B22.chi, linestyle = 1
 



end




FUNCTION AVG,ARRAY,DIMENSION, NAN = NAN, DOUBLE = DOUBLE
;+
; NAME:
;       AVG
; PURPOSE:
;       Return the average value of an array, or 1 dimension of an array
; EXPLANATION:
;       Calculate the average value of an array (in which case AVG is identical
;       to the RSI procedure mean.pro), or calculate the average
;       value over one dimension of an array as a function of all the other
;       dimensions.
;
; CALLING SEQUENCE:
;       RESULT = AVG( ARRAY, [ DIMENSION, /NAN, /DOUBLE ] )
;
; INPUTS:
;       ARRAY = Input array.  May be any type except string.
;
; OPTIONAL INPUT PARAMETERS:
;       DIMENSION = Optional dimension to do average over, integer scalar
;
; OPTIONAL KEYWORD INPUT:
;      /NAN - Set this keyword to cause the routine to check for occurrences of
;            the IEEE floating-point value NaN in the input data.  Elements with
;            the value NaN are treated as missing data.
;      /DOUBLE - By default, if the input Array is double-precision, complex, 
;                or double complex, the result is of the same type;  64 bit
;                integers are also returned as double.   Otherwise the result
;                the  result is floating-point.   Use of the /DOUBLE keyword 
;                forces a double precision output.   Note that internal 
;                computations are always done in double precision.
; OUTPUTS:
;       The average value of the array when called with one parameter.
;
;       If DIMENSION is passed, then the result is an array with all the
;       dimensions of the input array except for the dimension specified,
;       each element of which is the average of the corresponding vector
;       in the input array.
;
;       For example, if A is an array with dimensions of (3,4,5), then the
;       command B = AVG(A,1) is equivalent to
;
;                       B = FLTARR(3,5)
;                       FOR J = 0,4 DO BEGIN
;                               FOR I = 0,2 DO BEGIN
;                                       B[I,J] = TOTAL( A[I,*,J] ) / 4.
;                               ENDFOR
;                       ENDFOR
;
; RESTRICTIONS:
;       Dimension specified must be valid for the array passed; otherwise the
;       input array is returned as the output array.
; PROCEDURE:
;       AVG(ARRAY) = TOTAL(ARRAY, /DOUBLE)/N_ELEMENTS(ARRAY) when called with 
;       one parameter.
; MODIFICATION HISTORY:
;       William Thompson        Applied Research Corporation
;       July, 1986              8201 Corporate Drive
;                               Landover, MD  20785
;       Converted to Version 2      July, 1990
;       Replace SUM call with TOTAL    W. Landsman    May, 1992
;       Converted to IDL V5.0   W. Landsman   September 1997
;       Added /NAN keyword   W. Landsman      July 2000
;       Accept a scalar input value    W. Landsman/jimm@berkeley   November 2000
;       Internal calculations always in double precision W. Landsman March 2002
;       Return NAN if all values in array are NAN  W. Landsman April 2002
;-
 ON_ERROR,2
 S = SIZE(ARRAY,/STR)
 IF S.N_ELEMENTS EQ 1 THEN RETURN, array[0]
 IF S.N_ELEMENTS EQ 0 THEN $
        MESSAGE,'Variable must be an array, name= ARRAY'
;
    IF N_PARAMS() EQ 1 THEN BEGIN
        IF KEYWORD_SET(NAN) THEN NPTS = TOTAL(FINITE(ARRAY) ) $
                            ELSE NPTS = N_ELEMENTS(ARRAY)
        IF NPTS EQ 0 THEN AVERAGE = !VALUES.F_NAN ELSE $
                          AVERAGE = TOTAL(ARRAY, NAN=NAN,/DOUBLE) / NPTS
    ENDIF ELSE BEGIN
        IF ((DIMENSION GE 0) AND (DIMENSION LT S.N_DIMENSIONS)) THEN BEGIN
                AVERAGE = TOTAL(ARRAY,DIMENSION+1,NAN=NAN,/DOUBLE) 
; Install a bug workaround since TOTAL(A,/NAN) returns 0 rather than NAN if
; all A values are NAN. 
                IF KEYWORD_SET(NAN) THEN BEGIN
                     NPTS = TOTAL(FINITE(ARRAY),DIMENSION+1 ) 
                     BAD = WHERE(NPTS EQ 0, NBAD)
                     AVERAGE = AVERAGE/(NPTS>1)
                     IF NBAD GT 0 THEN AVERAGE(NBAD) = !VALUES.D_NAN
                 ENDIF ELSE AVERAGE = AVERAGE/S.DIMENSIONS[DIMENSION]

        END ELSE $
                MESSAGE,'*** Dimension out of range, name= ARRAY'
    ENDELSE

; Convert to floating point unless of type double, complex, or L64, or
; if /DOUBLE is set.

 IF NOT KEYWORD_SET(DOUBLE) THEN BEGIN
    CASE S.TYPE OF
     5: RETURN, AVERAGE
     6: RETURN, COMPLEXARR( FLOAT(AVERAGE), FLOAT(IMAGINARY(AVERAGE)) )
     9: RETURN, AVERAGE
    14: RETURN, AVERAGE
    15: RETURN, AVERAGE
    ELSE: RETURN, FLOAT(AVERAGE)
  ENDCASE
  ENDIF ELSE RETURN, AVERAGE
 END



PRO RESISTANT_Mean,Y,CUT,Mean,Sigma,Num_Rej 
;+
; NAME:
;    RESISTANT_Mean  
;
; PURPOSE:
;    Outlier-resistant determination of the mean and standard deviation. 
; 
; EXPLANATION:
;    RESISTANT_Mean trims away outliers using the median and the median 
;    absolute deviation.    An approximation formula is used to correct for
;    the trunction caused by trimming away outliers
;
; CALLING SEQUENCE:
;    RESISTANT_Mean, VECTOR, Sigma_CUT, Mean, Sigma_Mean, Num_RejECTED
;
; INPUT ARGUMENT:
;       VECTOR    = Vector to average
;       Sigma_CUT = Data more than this number of standard deviations from the
;               median is ignored. Suggested values: 2.0 and up.
;
; OUTPUT ARGUMENT:
;       Mean  = the mean of the input vector, numeric scalar
; OPTIONAL OUTPUTS:
;       Sigma_Mean = the standard deviation of the mean, this is the Sigma of
;               the distribution divided by sqrt(N-1), where N is the number of
;               unrejected points, numeric scalar
;       Num_RejECTED = the number of points trimmed, integer scalar
;
; EXAMPLE:
;       IDL> a = randomn(seed, 10000)    ;Normal distribution with 10000 pts
;       IDL> RESISTANT_Mean,a, 3, mean, meansig, num    ;3 Sigma clipping    
;       IDL> print, mean, meansig,num
; 
;       The mean should be near 0, and meansig should be near 0.01 ( =
;        1/sqrt(10000) ).     
; PROCEDURES USED:
;       AVG() - compute simple mean
; REVISION HISTORY:
;       Written, H. Freudenreich, STX, 1989; Second iteration added 5/91.
;       Use MEDIAN(/EVEN)    W. Landsman   April 2002
;       Correct conditional test, higher order truncation correction formula
;                R. Arendt/W. Landsman   June 2002
;-

 On_Error,2
 if N_params() LT 3 then begin
     print,'Syntax - Resistant_Mean, Vector, Sigma_cut, Mean, [ Sigma_mean, ' 
     print,'                                  Num_Rejected ]'
     return
 endif

 Npts    = N_Elements(Y)
 YMed    = MEDIAN(Y,/EVEN)
 AbsDev  = ABS(Y-YMed)
 MedAbsDev = MEDIAN(AbsDev,/EVEN)/0.6745
 IF MedAbsDev LT 1.0E-24 THEN MedAbsDev = AVG(AbsDev)/.8

 Cutoff    = Cut*MedAbsDev

 GoodPts = Y[ WHERE( AbsDev LE Cutoff, Num_Good ) ]
 Mean    = AVG( GoodPts )
 Sigma   = SQRT( TOTAL((GoodPts-Mean)^2)/Num_Good )
 Num_Rej = Npts - Num_Good

; Compenate Sigma for truncation (formula by HF):
 SC = Cut > 1.0
 IF SC LE 3.50 THEN $
    SIGMA=SIGMA/(-0.15405+0.90723*SC-0.23584*SC^2+0.020142*SC^3)

 Cutoff = Cut*Sigma 

 GoodPts = Y[ WHERE( AbsDev LE Cutoff, Num_Good ) ]
 mean    = AVG( GoodPts )
 Sigma   = SQRT( TOTAL((GoodPts-mean)^2)/Num_Good )
 Num_Rej = Npts - Num_Good

; Fixed bug (should check for SC not Sigma) & add higher order correction
 SC = Cut > 1.0
 IF SC LE 3.50 THEN $
    SIGMA=SIGMA/(-0.15405+0.90723*SC-0.23584*SC^2+0.020142*SC^3)

; Now the standard deviation of the mean:
 Sigma = Sigma/SQRT(Npts-1.)

 RETURN
 END

