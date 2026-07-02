pro calculateHVerror

  restore, 'SN_template.dat'
  restore, 'xiN_template.dat'
  dumF = 0.0

  datadir = './2dfnewmags2/'
  which = '210'
  extra = ''
  sigmaerror = 3

  close, 1

;;; ERRORS FOR .SN

  A = read_ascii(datadir+'2df.'+which+extra+'.SN', template = SN_template)
  maxE = n_elements(A.S3)-1 & if maxE gt 23 then maxE = 23

;;; read and calculate HV errors
  B01 = read_ascii('./hubble/mock1_incomp.'+which+'.SN', template = SN_template)
  B02 = read_ascii('./hubble/mock2_incomp.'+which+'.SN', template = SN_template)
  B03 = read_ascii('./hubble/mock3_incomp.'+which+'.SN', template = SN_template)
  B04 = read_ascii('./hubble/mock4_incomp.'+which+'.SN', template = SN_template)
  B05 = read_ascii('./hubble/mock5_incomp.'+which+'.SN', template = SN_template)
  B06 = read_ascii('./hubble/mock6_incomp.'+which+'.SN', template = SN_template)
  B07 = read_ascii('./hubble/mock6_incomp.'+which+'.SN', template = SN_template)
  B08 = read_ascii('./hubble/mock8_incomp.'+which+'.SN', template = SN_template)
  B09 = read_ascii('./hubble/mock9_incomp.'+which+'.SN', template = SN_template)
  B10 = read_ascii('./hubble/mock10_incomp.'+which+'.SN', template = SN_template)
  B11 = read_ascii('./hubble/mock11_incomp.'+which+'.SN', template = SN_template)
  B12 = read_ascii('./hubble/mock12_incomp.'+which+'.SN', template = SN_template)
  B13 = read_ascii('./hubble/mock13_incomp.'+which+'.SN', template = SN_template)
  B14 = read_ascii('./hubble/mock14_incomp.'+which+'.SN', template = SN_template)
  B15 = read_ascii('./hubble/mock15_incomp.'+which+'.SN', template = SN_template)
  B16 = read_ascii('./hubble/mock16_incomp.'+which+'.SN', template = SN_template)
  B17 = read_ascii('./hubble/mock17_incomp.'+which+'.SN', template = SN_template)
  B18 = read_ascii('./hubble/mock18_incomp.'+which+'.SN', template = SN_template)
  B19 = read_ascii('./hubble/mock19_incomp.'+which+'.SN', template = SN_template)
  B20 = read_ascii('./hubble/mock20_incomp.'+which+'.SN', template = SN_template)
  B21 = read_ascii('./hubble/mock21_incomp.'+which+'.SN', template = SN_template)
  B22 = read_ascii('./hubble/mock22_incomp.'+which+'.SN', template = SN_template)

  er = findgen(24, 22)
  for i = 0, 23 do begin
    er[i, 0] = B01.S3[i]
    er[i, 1] = B02.S3[i]
    er[i, 2] = B03.S3[i]
    er[i, 3] = B04.S3[i]
    er[i, 4] = B05.S3[i]
    er[i, 5] = B06.S3[i]
    er[i, 6] = B07.S3[i]
    er[i, 7] = B08.S3[i]
    er[i, 8] = B09.S3[i]
    er[i, 9] = B10.S3[i]
    er[i, 10] = B11.S3[i]
    er[i, 11] = B12.S3[i]
    er[i, 12] = B13.S3[i]
    er[i, 13] = B14.S3[i]
    er[i, 14] = B15.S3[i]
    er[i, 15] = B16.S3[i]
    er[i, 16] = B17.S3[i]
    er[i, 17] = B18.S3[i]
    er[i, 18] = B19.S3[i]
    er[i, 19] = B20.S3[i]
    er[i, 20] = B21.S3[i]
    er[i, 21] = B22.S3[i]
  endfor

  BerrS3 = findgen(24)
  for i = 0, maxE do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, sigmaerror, mean, meansig, num
    BerrS3[i] = A.S3[i]*( 1. - (mean - meansig*sqrt(22-num-1))/mean )
  endfor

  er = findgen(24, 22)
  for i = 0, 23 do begin
    er[i, 0] = B01.S4[i]
    er[i, 1] = B02.S4[i]
    er[i, 2] = B03.S4[i]
    er[i, 3] = B04.S4[i]
    er[i, 4] = B05.S4[i]
    er[i, 5] = B06.S4[i]
    er[i, 6] = B07.S4[i]
    er[i, 7] = B08.S4[i]
    er[i, 8] = B09.S4[i]
    er[i, 9] = B10.S4[i]
    er[i, 10] = B11.S4[i]
    er[i, 11] = B12.S4[i]
    er[i, 12] = B13.S4[i]
    er[i, 13] = B14.S4[i]
    er[i, 14] = B15.S4[i]
    er[i, 15] = B16.S4[i]
    er[i, 16] = B17.S4[i]
    er[i, 17] = B18.S4[i]
    er[i, 18] = B19.S4[i]
    er[i, 19] = B10.S4[i]
    er[i, 20] = B21.S4[i]
    er[i, 21] = B22.S4[i]
  endfor

  BerrS4 = findgen(24)
  for i = 0, maxE do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, sigmaerror, mean, meansig, num
    BerrS4[i] = A.S4[i]*( 1. - (mean - meansig*sqrt(22-num-1))/mean )
  endfor

  er = findgen(24, 22)
  for i = 0, 23 do begin
    er[i, 0] = B01.S5[i]
    er[i, 1] = B02.S5[i]
    er[i, 2] = B03.S5[i]
    er[i, 3] = B04.S5[i]
    er[i, 4] = B05.S5[i]
    er[i, 5] = B06.S5[i]
    er[i, 6] = B07.S5[i]
    er[i, 7] = B08.S5[i]
    er[i, 8] = B09.S5[i]
    er[i, 9] = B10.S5[i]
    er[i, 10] = B11.S5[i]
    er[i, 11] = B12.S5[i]
    er[i, 12] = B13.S5[i]
    er[i, 13] = B14.S5[i]
    er[i, 14] = B15.S5[i]
    er[i, 15] = B16.S5[i]
    er[i, 16] = B17.S5[i]
    er[i, 17] = B18.S5[i]
    er[i, 18] = B19.S5[i]
    er[i, 19] = B10.S5[i]
    er[i, 20] = B21.S5[i]
    er[i, 21] = B22.S5[i]
  endfor

  BerrS5 = findgen(24)
  for i = 0, maxE do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, sigmaerror, mean, meansig, num
    BerrS5[i] = A.S5[i]*( 1. - (mean - meansig*sqrt(22-num-1))/mean )
  endfor


  openw, 1, datadir+'2df.'+which+extra+'.SN.errHV'

  for i = 0, maxE do begin
    printf, 1, format = '(I2,F,F,F,F,F,F,F,F,F)', i, A.r[i], BerrS3[i], BerrS4[i], BerrS5[i], dumF, dumF, dumF, dumF, dumF
  endfor

  close, 1



;;; ERRORS FOR .xiN

  A = read_ascii(datadir+'2df.'+which+extra+'.xiN', template = xiN_template)
  maxE = n_elements(A.xi2)-1 & if maxE gt 23 then maxE = 23

;;; read and calculate HV errors
  B01 = read_ascii('./hubble/mock1_incomp.'+which+'.xiN', template = xiN_template)
  B02 = read_ascii('./hubble/mock2_incomp.'+which+'.xiN', template = xiN_template)
  B03 = read_ascii('./hubble/mock3_incomp.'+which+'.xiN', template = xiN_template)
  B04 = read_ascii('./hubble/mock4_incomp.'+which+'.xiN', template = xiN_template)
  B05 = read_ascii('./hubble/mock5_incomp.'+which+'.xiN', template = xiN_template)
  B06 = read_ascii('./hubble/mock6_incomp.'+which+'.xiN', template = xiN_template)
  B07 = read_ascii('./hubble/mock6_incomp.'+which+'.xiN', template = xiN_template)
  B08 = read_ascii('./hubble/mock8_incomp.'+which+'.xiN', template = xiN_template)
  B09 = read_ascii('./hubble/mock9_incomp.'+which+'.xiN', template = xiN_template)
  B10 = read_ascii('./hubble/mock10_incomp.'+which+'.xiN', template = xiN_template)
  B11 = read_ascii('./hubble/mock11_incomp.'+which+'.xiN', template = xiN_template)
  B12 = read_ascii('./hubble/mock12_incomp.'+which+'.xiN', template = xiN_template)
  B13 = read_ascii('./hubble/mock13_incomp.'+which+'.xiN', template = xiN_template)
  B14 = read_ascii('./hubble/mock14_incomp.'+which+'.xiN', template = xiN_template)
  B15 = read_ascii('./hubble/mock15_incomp.'+which+'.xiN', template = xiN_template)
  B16 = read_ascii('./hubble/mock16_incomp.'+which+'.xiN', template = xiN_template)
  B17 = read_ascii('./hubble/mock17_incomp.'+which+'.xiN', template = xiN_template)
  B18 = read_ascii('./hubble/mock18_incomp.'+which+'.xiN', template = xiN_template)
  B19 = read_ascii('./hubble/mock19_incomp.'+which+'.xiN', template = xiN_template)
  B20 = read_ascii('./hubble/mock20_incomp.'+which+'.xiN', template = xiN_template)
  B21 = read_ascii('./hubble/mock21_incomp.'+which+'.xiN', template = xiN_template)
  B22 = read_ascii('./hubble/mock22_incomp.'+which+'.xiN', template = xiN_template)

  er = findgen(24, 22)
  for i = 0, 23 do begin
    er[i, 0] = B01.xi2[i]
    er[i, 1] = B02.xi2[i]
    er[i, 2] = B03.xi2[i]
    er[i, 3] = B04.xi2[i]
    er[i, 4] = B05.xi2[i]
    er[i, 5] = B06.xi2[i]
    er[i, 6] = B07.xi2[i]
    er[i, 7] = B08.xi2[i]
    er[i, 8] = B09.xi2[i]
    er[i, 9] = B10.xi2[i]
    er[i, 10] = B11.xi2[i]
    er[i, 11] = B12.xi2[i]
    er[i, 12] = B13.xi2[i]
    er[i, 13] = B14.xi2[i]
    er[i, 14] = B15.xi2[i]
    er[i, 15] = B16.xi2[i]
    er[i, 16] = B17.xi2[i]
    er[i, 17] = B18.xi2[i]
    er[i, 18] = B19.xi2[i]
    er[i, 19] = B20.xi2[i]
    er[i, 20] = B21.xi2[i]
    er[i, 21] = B22.xi2[i]
  endfor

  Berrxi2 = findgen(24)
  for i = 0, maxE do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, sigmaerror, mean, meansig, num
    Berrxi2[i] = A.xi2[i]*( 1. - (mean - meansig*sqrt(22-num-1))/mean )
  endfor

  er = findgen(24, 22)
  for i = 0, 23 do begin
    er[i, 0] = B01.xi3[i]
    er[i, 1] = B02.xi3[i]
    er[i, 2] = B03.xi3[i]
    er[i, 3] = B04.xi3[i]
    er[i, 4] = B05.xi3[i]
    er[i, 5] = B06.xi3[i]
    er[i, 6] = B07.xi3[i]
    er[i, 7] = B08.xi3[i]
    er[i, 8] = B09.xi3[i]
    er[i, 9] = B10.xi3[i]
    er[i, 10] = B11.xi3[i]
    er[i, 11] = B12.xi3[i]
    er[i, 12] = B13.xi3[i]
    er[i, 13] = B14.xi3[i]
    er[i, 14] = B15.xi3[i]
    er[i, 15] = B16.xi3[i]
    er[i, 16] = B17.xi3[i]
    er[i, 17] = B18.xi3[i]
    er[i, 18] = B19.xi3[i]
    er[i, 19] = B20.xi3[i]
    er[i, 20] = B21.xi3[i]
    er[i, 21] = B22.xi3[i]
  endfor

  Berrxi3 = findgen(24)
  for i = 0, maxE do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, sigmaerror, mean, meansig, num
    Berrxi3[i] = A.xi3[i]*( 1. - (mean - meansig*sqrt(22-num-1))/mean )
  endfor

  er = findgen(24, 22)
  for i = 0, 23 do begin
    er[i, 0] = B01.xi4[i]
    er[i, 1] = B02.xi4[i]
    er[i, 2] = B03.xi4[i]
    er[i, 3] = B04.xi4[i]
    er[i, 4] = B05.xi4[i]
    er[i, 5] = B06.xi4[i]
    er[i, 6] = B07.xi4[i]
    er[i, 7] = B08.xi4[i]
    er[i, 8] = B09.xi4[i]
    er[i, 9] = B10.xi4[i]
    er[i, 10] = B11.xi4[i]
    er[i, 11] = B12.xi4[i]
    er[i, 12] = B13.xi4[i]
    er[i, 13] = B14.xi4[i]
    er[i, 14] = B15.xi4[i]
    er[i, 15] = B16.xi4[i]
    er[i, 16] = B17.xi4[i]
    er[i, 17] = B18.xi4[i]
    er[i, 18] = B19.xi4[i]
    er[i, 19] = B20.xi4[i]
    er[i, 20] = B21.xi4[i]
    er[i, 21] = B22.xi4[i]
  endfor

  Berrxi4 = findgen(24)
  for i = 0, maxE do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, sigmaerror, mean, meansig, num
    Berrxi4[i] = A.xi4[i]*( 1. - (mean - meansig*sqrt(22-num-1))/mean )
  endfor

  er = findgen(24, 22)
  for i = 0, 23 do begin
    er[i, 0] = B01.xi5[i]
    er[i, 1] = B02.xi5[i]
    er[i, 2] = B03.xi5[i]
    er[i, 3] = B04.xi5[i]
    er[i, 4] = B05.xi5[i]
    er[i, 5] = B06.xi5[i]
    er[i, 6] = B07.xi5[i]
    er[i, 7] = B08.xi5[i]
    er[i, 8] = B09.xi5[i]
    er[i, 9] = B10.xi5[i]
    er[i, 10] = B11.xi5[i]
    er[i, 11] = B12.xi5[i]
    er[i, 12] = B13.xi5[i]
    er[i, 13] = B14.xi5[i]
    er[i, 14] = B15.xi5[i]
    er[i, 15] = B16.xi5[i]
    er[i, 16] = B17.xi5[i]
    er[i, 17] = B18.xi5[i]
    er[i, 18] = B19.xi5[i]
    er[i, 19] = B20.xi5[i]
    er[i, 20] = B21.xi5[i]
    er[i, 21] = B22.xi5[i]
  endfor

  Berrxi5 = findgen(24)
  for i = 0, maxE do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, sigmaerror, mean, meansig, num
    Berrxi5[i] = A.xi5[i]*( 1. - (mean - meansig*sqrt(22-num-1))/mean )
  endfor


  openw, 1, datadir+'2df.'+which+extra+'.xiN.errHV'

  for i = 0, maxE do begin
    printf, 1, format = '(I2,F,F,F,F,F,F,F,F,F,F)', i, A.r[i], Berrxi2[i], Berrxi3[i], Berrxi4[i], Berrxi5[i], dumF, dumF, dumF, dumF, dumF
  endfor

  close, 1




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

