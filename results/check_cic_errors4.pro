pro check_cic_errors4

  printit = 1

  if printit eq 1 then begin
    set_plot, 'PS'
    device, color = 1, filename = 'volume_effects2.ps', xsize = 20, ysize = 18,  yoffset = 5,  xoffset = 1, /portrait
;     device, color = 1, filename = 'check_cic_errors.ps', xsize = 26, ysize = 20,  yoffset = 27.0,  xoffset = 1.0, LANDSCAPE = 1
  endif

  loadct, 39
  restore, 'SN_template.dat'
; device, true_color = 24 

  tck = 1
  siz = 1
  csiz = 1.5
  if printit eq 1 then hat = 120 else hat = 2
  col3 = 60 & col2 = 60 & col1 = 230 & col0 = 0
  shape =  plotsym(/circle, scale = siz*0.8, /fill)

  if printit ne 1 then begin
    window, 0, xsize = 900, ysize = 900 
    col0 = 255
  endif

  errordir = './2dfnewmags2/'
  datadir = './2dfnewmags2/'
  HVerr = ''
  extra = ''


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  which = '190'
  Atmp = read_ascii(datadir+'2df.'+which+extra+'.SN', template = SN_template)
  Ajktmp = read_ascii(errordir+'2df.'+which+extra+'.SN.err', template = SN_template)


;;; read and calculate complete HV errors
  B1 = read_ascii('./hubble_comp/mock1_comp.'+which+'.SN', template = SN_template)
  B2 = read_ascii('./hubble_comp/mock2_comp.'+which+'.SN', template = SN_template)
  B3 = read_ascii('./hubble_comp/mock3_comp.'+which+'.SN', template = SN_template)
  B4 = read_ascii('./hubble_comp/mock4_comp.'+which+'.SN', template = SN_template)
  B5 = read_ascii('./hubble_comp/mock5_comp.'+which+'.SN', template = SN_template)
  B6 = read_ascii('./hubble_comp/mock6_comp.'+which+'.SN', template = SN_template)
  B7 = read_ascii('./hubble_comp/mock7_comp.'+which+'.SN', template = SN_template)
  B8 = read_ascii('./hubble_comp/mock8_comp.'+which+'.SN', template = SN_template)
  B9 = read_ascii('./hubble_comp/mock9_comp.'+which+'.SN', template = SN_template)
  B10 = read_ascii('./hubble_comp/mock10_comp.'+which+'.SN', template = SN_template)
  B11 = read_ascii('./hubble_comp/mock11_comp.'+which+'.SN', template = SN_template)
  B12 = read_ascii('./hubble_comp/mock12_comp.'+which+'.SN', template = SN_template)
  B13 = read_ascii('./hubble_comp/mock13_comp.'+which+'.SN', template = SN_template)
  B14 = read_ascii('./hubble_comp/mock14_comp.'+which+'.SN', template = SN_template)
  B15 = read_ascii('./hubble_comp/mock15_comp.'+which+'.SN', template = SN_template)
  B16 = read_ascii('./hubble_comp/mock16_comp.'+which+'.SN', template = SN_template)
  B17 = read_ascii('./hubble_comp/mock17_comp.'+which+'.SN', template = SN_template)
  B18 = read_ascii('./hubble_comp/mock18_comp.'+which+'.SN', template = SN_template)
  B19 = read_ascii('./hubble_comp/mock19_comp.'+which+'.SN', template = SN_template)
  B20 = read_ascii('./hubble_comp/mock20_comp.'+which+'.SN', template = SN_template)
  B21 = read_ascii('./hubble_comp/mock21_comp.'+which+'.SN', template = SN_template)
  B22 = read_ascii('./hubble_comp/mock22_comp.'+which+'.SN', template = SN_template)

  A1S3 = findgen(14) & A1S4 = findgen(14) & A1S5 = findgen(14)
  radius = B1.r

  er = findgen(14, 22)
  for i = 0, 13 do begin
    er[i, 0] = B1.S3[i]
    er[i, 1] = B2.S3[i]
    er[i, 2] = B3.S3[i]
    er[i, 3] = B4.S3[i]
    er[i, 4] = B5.S3[i]
    er[i, 5] = B6.S3[i]
    er[i, 6] = B7.S3[i]
    er[i, 7] = B8.S3[i]
    er[i, 8] = B9.S3[i]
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

  A1errS3 = findgen(14)
  for i = 0, 13 do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, 99999, mean, meansig, num
    A1S3[i] = mean
    A1errS3[i] = A1S3[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;     A1errS3[i] = AS3[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
  endfor


  er = findgen(14, 22)
  for i = 0, 13 do begin
    er[i, 0] = B1.S4[i]
    er[i, 1] = B2.S4[i]
    er[i, 2] = B3.S4[i]
    er[i, 3] = B4.S4[i]
    er[i, 4] = B5.S4[i]
    er[i, 5] = B6.S4[i]
    er[i, 6] = B7.S4[i]
    er[i, 7] = B8.S4[i]
    er[i, 8] = B9.S4[i]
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
    er[i, 19] = B20.S4[i]
    er[i, 20] = B21.S4[i]
    er[i, 21] = B22.S4[i]
  endfor

  A1errS4 = findgen(14)
  for i = 0, 13 do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, 99999, mean, meansig, num
    A1S4[i] = mean
    A1errS4[i] = A1S4[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;     A1errS4[i] = AS4[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
  endfor


  er = findgen(14, 22)
  for i = 0, 13 do begin
    er[i, 0] = B1.S5[i]
    er[i, 1] = B2.S5[i]
    er[i, 2] = B3.S5[i]
    er[i, 3] = B4.S5[i]
    er[i, 4] = B5.S5[i]
    er[i, 5] = B6.S5[i]
    er[i, 6] = B7.S5[i]
    er[i, 7] = B8.S5[i]
    er[i, 8] = B9.S5[i]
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
    er[i, 19] = B20.S5[i]
    er[i, 20] = B21.S5[i]
    er[i, 21] = B22.S5[i]
  endfor

  A1errS5 = findgen(14)
  for i = 0, 13 do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, 99999, mean, meansig, num
    A1S5[i] = mean
    A1errS5[i] = A1S5[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;     A1errS5[i] = AS5[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
  endfor


; ;;; read and calculate incomplete HV errors
;   B1tmp = read_ascii('./hubble/mock1_incomp.'+which+'.SN', template = SN_template)
;   B2tmp = read_ascii('./hubble/mock2_incomp.'+which+'.SN', template = SN_template)
;   B3tmp = read_ascii('./hubble/mock3_incomp.'+which+'.SN', template = SN_template)
;   B4tmp = read_ascii('./hubble/mock4_incomp.'+which+'.SN', template = SN_template)
;   B5tmp = read_ascii('./hubble/mock5_incomp.'+which+'.SN', template = SN_template)
;   B6tmp = read_ascii('./hubble/mock6_incomp.'+which+'.SN', template = SN_template)
;   B7tmp = read_ascii('./hubble/mock7_incomp.'+which+'.SN', template = SN_template)
;   B8tmp = read_ascii('./hubble/mock8_incomp.'+which+'.SN', template = SN_template)
;   B9tmp = read_ascii('./hubble/mock9_incomp.'+which+'.SN', template = SN_template)
;   B10tmp = read_ascii('./hubble/mock10_incomp.'+which+'.SN', template = SN_template)
;   B11tmp = read_ascii('./hubble/mock11_incomp.'+which+'.SN', template = SN_template)
;   B12tmp = read_ascii('./hubble/mock12_incomp.'+which+'.SN', template = SN_template)
;   B13tmp = read_ascii('./hubble/mock13_incomp.'+which+'.SN', template = SN_template)
;   B14tmp = read_ascii('./hubble/mock14_incomp.'+which+'.SN', template = SN_template)
;   B15tmp = read_ascii('./hubble/mock15_incomp.'+which+'.SN', template = SN_template)
;   B16tmp = read_ascii('./hubble/mock16_incomp.'+which+'.SN', template = SN_template)
;   B17tmp = read_ascii('./hubble/mock17_incomp.'+which+'.SN', template = SN_template)
;   B18tmp = read_ascii('./hubble/mock18_incomp.'+which+'.SN', template = SN_template)
;   B19tmp = read_ascii('./hubble/mock19_incomp.'+which+'.SN', template = SN_template)
;   B20tmp = read_ascii('./hubble/mock20_incomp.'+which+'.SN', template = SN_template)
;   B21tmp = read_ascii('./hubble/mock21_incomp.'+which+'.SN', template = SN_template)
;   B22tmp = read_ascii('./hubble/mock22_incomp.'+which+'.SN', template = SN_template)

;   AS3 = findgen(14) & AS4 = findgen(14) & AS5 = findgen(14)
;   AjkS3 = findgen(14) & AjkS4 = findgen(14) & AjkS5 = findgen(14)
;   A2S3 = findgen(14) & A2S4 = findgen(14) & A2S5 = findgen(14)
;   B1S3 = findgen(14) & B1S4 = findgen(14) & B1S5 = findgen(14)
;   B2S3 = findgen(14) & B2S4 = findgen(14) & B2S5 = findgen(14)
;   B3S3 = findgen(14) & B3S4 = findgen(14) & B3S5 = findgen(14)
;   B4S3 = findgen(14) & B4S4 = findgen(14) & B4S5 = findgen(14)
;   B5S3 = findgen(14) & B5S4 = findgen(14) & B5S5 = findgen(14)
;   B6S3 = findgen(14) & B6S4 = findgen(14) & B6S5 = findgen(14)
;   B7S3 = findgen(14) & B7S4 = findgen(14) & B7S5 = findgen(14)
;   B8S3 = findgen(14) & B8S4 = findgen(14) & B8S5 = findgen(14)
;   B9S3 = findgen(14) & B9S4 = findgen(14) & B9S5 = findgen(14)
;   B10S3 = findgen(14) & B10S4 = findgen(14) & B10S5 = findgen(14)
;   B11S3 = findgen(14) & B11S4 = findgen(14) & B11S5 = findgen(14)
;   B12S3 = findgen(14) & B12S4 = findgen(14) & B12S5 = findgen(14)
;   B13S3 = findgen(14) & B13S4 = findgen(14) & B13S5 = findgen(14)
;   B14S3 = findgen(14) & B14S4 = findgen(14) & B14S5 = findgen(14)
;   B15S3 = findgen(14) & B15S4 = findgen(14) & B15S5 = findgen(14)
;   B16S3 = findgen(14) & B16S4 = findgen(14) & B16S5 = findgen(14)
;   B17S3 = findgen(14) & B17S4 = findgen(14) & B17S5 = findgen(14)
;   B18S3 = findgen(14) & B18S4 = findgen(14) & B18S5 = findgen(14)
;   B19S3 = findgen(14) & B19S4 = findgen(14) & B19S5 = findgen(14)
;   B20S3 = findgen(14) & B20S4 = findgen(14) & B20S5 = findgen(14)
;   B21S3 = findgen(14) & B21S4 = findgen(14) & B21S5 = findgen(14)
;   B22S3 = findgen(14) & B22S4 = findgen(14) & B22S5 = findgen(14)

;   for i = 0L, 13 do begin
;     AS3[i] = Atmp.S3[i+3] & AS4[i] = Atmp.S4[i+3] & AS5[i] = Atmp.S5[i+3]
;     AjkS3[i] = Ajktmp.S3[i+3] & AjkS4[i] = Ajktmp.S4[i+3] & AjkS5[i] = Ajktmp.S5[i+3]
;     B1S3[i] = B1tmp.S3[i+3] & B1S4[i] = B1tmp.S4[i+3] & B1S5[i] = B1tmp.S5[i+3]
;     B2S3[i] = B2tmp.S3[i+3] & B2S4[i] = B2tmp.S4[i+3] & B2S5[i] = B2tmp.S5[i+3]
;     B3S3[i] = B3tmp.S3[i+3] & B3S4[i] = B3tmp.S4[i+3] & B3S5[i] = B3tmp.S5[i+3]
;     B4S3[i] = B4tmp.S3[i+3] & B4S4[i] = B4tmp.S4[i+3] & B4S5[i] = B4tmp.S5[i+3]
;     B5S3[i] = B5tmp.S3[i+3] & B5S4[i] = B5tmp.S4[i+3] & B5S5[i] = B5tmp.S5[i+3]
;     B6S3[i] = B6tmp.S3[i+3] & B6S4[i] = B6tmp.S4[i+3] & B6S5[i] = B6tmp.S5[i+3]
;     B7S3[i] = B7tmp.S3[i+3] & B7S4[i] = B7tmp.S4[i+3] & B7S5[i] = B7tmp.S5[i+3]
;     B8S3[i] = B8tmp.S3[i+3] & B8S4[i] = B8tmp.S4[i+3] & B8S5[i] = B8tmp.S5[i+3]
;     B9S3[i] = B9tmp.S3[i+3] & B9S4[i] = B9tmp.S4[i+3] & B9S5[i] = B9tmp.S5[i+3]
;     B10S3[i] = B10tmp.S3[i+3] & B10S4[i] = B10tmp.S4[i+3] & B10S5[i] = B10tmp.S5[i+3]
;     B11S3[i] = B11tmp.S3[i+3] & B11S4[i] = B11tmp.S4[i+3] & B11S5[i] = B11tmp.S5[i+3]
;     B12S3[i] = B12tmp.S3[i+3] & B12S4[i] = B12tmp.S4[i+3] & B12S5[i] = B12tmp.S5[i+3]
;     B13S3[i] = B13tmp.S3[i+3] & B13S4[i] = B13tmp.S4[i+3] & B13S5[i] = B13tmp.S5[i+3]
;     B14S3[i] = B14tmp.S3[i+3] & B14S4[i] = B14tmp.S4[i+3] & B14S5[i] = B14tmp.S5[i+3]
;     B15S3[i] = B15tmp.S3[i+3] & B15S4[i] = B15tmp.S4[i+3] & B15S5[i] = B15tmp.S5[i+3]
;     B16S3[i] = B16tmp.S3[i+3] & B16S4[i] = B16tmp.S4[i+3] & B16S5[i] = B16tmp.S5[i+3]
;     B17S3[i] = B17tmp.S3[i+3] & B17S4[i] = B17tmp.S4[i+3] & B17S5[i] = B17tmp.S5[i+3]
;     B18S3[i] = B18tmp.S3[i+3] & B18S4[i] = B18tmp.S4[i+3] & B18S5[i] = B18tmp.S5[i+3]
;     B19S3[i] = B19tmp.S3[i+3] & B19S4[i] = B19tmp.S4[i+3] & B19S5[i] = B19tmp.S5[i+3]
;     B20S3[i] = B20tmp.S3[i+3] & B20S4[i] = B20tmp.S4[i+3] & B20S5[i] = B20tmp.S5[i+3]
;     B21S3[i] = B21tmp.S3[i+3] & B21S4[i] = B21tmp.S4[i+3] & B21S5[i] = B21tmp.S5[i+3]
;     B22S3[i] = B22tmp.S3[i+3] & B22S4[i] = B22tmp.S4[i+3] & B22S5[i] = B22tmp.S5[i+3]
;   endfor


;   er = findgen(14, 22)
;   for i = 0, 13 do begin
;     er[i, 0] = B1S3[i]
;     er[i, 1] = B2S3[i]
;     er[i, 2] = B3S3[i]
;     er[i, 3] = B4S3[i]
;     er[i, 4] = B5S3[i]
;     er[i, 5] = B6S3[i]
;     er[i, 6] = B7S3[i]
;     er[i, 7] = B8S3[i]
;     er[i, 8] = B9S3[i]
;     er[i, 9] = B10S3[i]
;     er[i, 10] = B11S3[i]
;     er[i, 11] = B12S3[i]
;     er[i, 12] = B13S3[i]
;     er[i, 13] = B14S3[i]
;     er[i, 14] = B15S3[i]
;     er[i, 15] = B16S3[i]
;     er[i, 16] = B17S3[i]
;     er[i, 17] = B18S3[i]
;     er[i, 18] = B19S3[i]
;     er[i, 19] = B20S3[i]
;     er[i, 20] = B21S3[i]
;     er[i, 21] = B22S3[i]
;   endfor

;   A2errS3 = findgen(14)
;   for i = 0, 13 do begin
;     er2 = findgen(22)
;     for j = 0, 21 do begin
;       er2[j] = er[i, j]
;     endfor
;     resistant_mean, er2, 99999, mean, meansig, num
;     A2S3[i] = mean
;     A2errS3[i] = A2S3[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
; ;     A2errS3[i] = AS3[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;   endfor



;   er = findgen(14, 22)
;   for i = 0, 13 do begin
;     er[i, 0] = B1S4[i]
;     er[i, 1] = B2S4[i]
;     er[i, 2] = B3S4[i]
;     er[i, 3] = B4S4[i]
;     er[i, 4] = B5S4[i]
;     er[i, 5] = B6S4[i]
;     er[i, 6] = B7S4[i]
;     er[i, 7] = B8S4[i]
;     er[i, 8] = B9S4[i]
;     er[i, 9] = B10S4[i]
;     er[i, 10] = B11S4[i]
;     er[i, 11] = B12S4[i]
;     er[i, 12] = B13S4[i]
;     er[i, 13] = B14S4[i]
;     er[i, 14] = B15S4[i]
;     er[i, 15] = B16S4[i]
;     er[i, 16] = B17S4[i]
;     er[i, 17] = B18S4[i]
;     er[i, 18] = B19S4[i]
;     er[i, 19] = B20S4[i]
;     er[i, 20] = B21S4[i]
;     er[i, 21] = B22S4[i]
;   endfor

;   A2errS4 = findgen(14)
;   for i = 0, 13 do begin
;     er2 = findgen(22)
;     for j = 0, 21 do begin
;       er2[j] = er[i, j]
;     endfor
;     resistant_mean, er2, 99999, mean, meansig, num
;     A2S4[i] = mean
;     A2errS4[i] = A2S4[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
; ;     A2errS4[i] = AS4[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;   endfor



;   er = findgen(14, 22)
;   for i = 0, 13 do begin
;     er[i, 0] = B1S5[i]
;     er[i, 1] = B2S5[i]
;     er[i, 2] = B3S5[i]
;     er[i, 3] = B4S5[i]
;     er[i, 4] = B5S5[i]
;     er[i, 5] = B6S5[i]
;     er[i, 6] = B7S5[i]
;     er[i, 7] = B8S5[i]
;     er[i, 8] = B9S5[i]
;     er[i, 9] = B10S5[i]
;     er[i, 10] = B11S5[i]
;     er[i, 11] = B12S5[i]
;     er[i, 12] = B13S5[i]
;     er[i, 13] = B14S5[i]
;     er[i, 14] = B15S5[i]
;     er[i, 15] = B16S5[i]
;     er[i, 16] = B17S5[i]
;     er[i, 17] = B18S5[i]
;     er[i, 18] = B19S5[i]
;     er[i, 19] = B20S5[i]
;     er[i, 20] = B21S5[i]
;     er[i, 21] = B22S5[i]
;   endfor

;   A2errS5 = findgen(14)
;   for i = 0, 13 do begin
;     er2 = findgen(22)
;     for j = 0, 21 do begin
;       er2[j] = er[i, j]
;     endfor
;     resistant_mean, er2, 99999, mean, meansig, num
;     A2S5[i] = mean
;     A2errS5[i] = A2S5[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
; ;     A2errS5[i] = AS5[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;   endfor


;; read and calculate incomplete HV errors
  B1 = read_ascii('./hubble_incomp/mock1_incomp.'+which+'.SN', template = SN_template)
  B2 = read_ascii('./hubble_incomp/mock2_incomp.'+which+'.SN', template = SN_template)
  B3 = read_ascii('./hubble_incomp/mock3_incomp.'+which+'.SN', template = SN_template)
  B4 = read_ascii('./hubble_incomp/mock4_incomp.'+which+'.SN', template = SN_template)
  B5 = read_ascii('./hubble_incomp/mock5_incomp.'+which+'.SN', template = SN_template)
  B6 = read_ascii('./hubble_incomp/mock6_incomp.'+which+'.SN', template = SN_template)
  B7 = read_ascii('./hubble_incomp/mock7_incomp.'+which+'.SN', template = SN_template)
  B8 = read_ascii('./hubble_incomp/mock8_incomp.'+which+'.SN', template = SN_template)
  B9 = read_ascii('./hubble_incomp/mock9_incomp.'+which+'.SN', template = SN_template)
  B10 = read_ascii('./hubble_incomp/mock10_incomp.'+which+'.SN', template = SN_template)
  B11 = read_ascii('./hubble_incomp/mock11_incomp.'+which+'.SN', template = SN_template)
  B12 = read_ascii('./hubble_incomp/mock12_incomp.'+which+'.SN', template = SN_template)
  B13 = read_ascii('./hubble_incomp/mock13_incomp.'+which+'.SN', template = SN_template)
  B14 = read_ascii('./hubble_incomp/mock14_incomp.'+which+'.SN', template = SN_template)
  B15 = read_ascii('./hubble_incomp/mock15_incomp.'+which+'.SN', template = SN_template)
  B16 = read_ascii('./hubble_incomp/mock16_incomp.'+which+'.SN', template = SN_template)
  B17 = read_ascii('./hubble_incomp/mock17_incomp.'+which+'.SN', template = SN_template)
  B18 = read_ascii('./hubble_incomp/mock18_incomp.'+which+'.SN', template = SN_template)
  B19 = read_ascii('./hubble_incomp/mock19_incomp.'+which+'.SN', template = SN_template)
  B20 = read_ascii('./hubble_incomp/mock20_incomp.'+which+'.SN', template = SN_template)
  B21 = read_ascii('./hubble_incomp/mock21_incomp.'+which+'.SN', template = SN_template)
  B22 = read_ascii('./hubble_incomp/mock22_incomp.'+which+'.SN', template = SN_template)

  A2S3 = findgen(14) & A2S4 = findgen(14) & A2S5 = findgen(14)

  er = findgen(14, 22)
  for i = 0, 13 do begin
    er[i, 0] = B1.S3[i]
    er[i, 1] = B2.S3[i]
    er[i, 2] = B3.S3[i]
    er[i, 3] = B4.S3[i]
    er[i, 4] = B5.S3[i]
    er[i, 5] = B6.S3[i]
    er[i, 6] = B7.S3[i]
    er[i, 7] = B8.S3[i]
    er[i, 8] = B9.S3[i]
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

  A2errS3 = findgen(14)
  for i = 0, 13 do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, 99999, mean, meansig, num
    A2S3[i] = mean
    A2errS3[i] = A2S3[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;     A2errS3[i] = AS3[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
  endfor


  er = findgen(14, 22)
  for i = 0, 13 do begin
    er[i, 0] = B1.S4[i]
    er[i, 1] = B2.S4[i]
    er[i, 2] = B3.S4[i]
    er[i, 3] = B4.S4[i]
    er[i, 4] = B5.S4[i]
    er[i, 5] = B6.S4[i]
    er[i, 6] = B7.S4[i]
    er[i, 7] = B8.S4[i]
    er[i, 8] = B9.S4[i]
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
    er[i, 19] = B20.S4[i]
    er[i, 20] = B21.S4[i]
    er[i, 21] = B22.S4[i]
  endfor

  A2errS4 = findgen(14)
  for i = 0, 13 do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, 99999, mean, meansig, num
    A2S4[i] = mean
    A2errS4[i] = A2S4[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;     A2errS4[i] = AS4[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
  endfor


  er = findgen(14, 22)
  for i = 0, 13 do begin
    er[i, 0] = B1.S5[i]
    er[i, 1] = B2.S5[i]
    er[i, 2] = B3.S5[i]
    er[i, 3] = B4.S5[i]
    er[i, 4] = B5.S5[i]
    er[i, 5] = B6.S5[i]
    er[i, 6] = B7.S5[i]
    er[i, 7] = B8.S5[i]
    er[i, 8] = B9.S5[i]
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
    er[i, 19] = B20.S5[i]
    er[i, 20] = B21.S5[i]
    er[i, 21] = B22.S5[i]
  endfor

  A2errS5 = findgen(14)
  for i = 0, 13 do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, 99999, mean, meansig, num
    A2S5[i] = mean
    A2errS5[i] = A2S5[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;     A2errS5[i] = AS5[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
  endfor


;;; read and calculate uncorrected incomplete HV errors
  B1 = read_ascii('./hubble_uncorr/mock1_incomp.'+which+'_NC.SN', template = SN_template)
  B2 = read_ascii('./hubble_uncorr/mock2_incomp.'+which+'_NC.SN', template = SN_template)
  B3 = read_ascii('./hubble_uncorr/mock3_incomp.'+which+'_NC.SN', template = SN_template)
  B4 = read_ascii('./hubble_uncorr/mock4_incomp.'+which+'_NC.SN', template = SN_template)
  B5 = read_ascii('./hubble_uncorr/mock5_incomp.'+which+'_NC.SN', template = SN_template)
  B6 = read_ascii('./hubble_uncorr/mock6_incomp.'+which+'_NC.SN', template = SN_template)
  B7 = read_ascii('./hubble_uncorr/mock7_incomp.'+which+'_NC.SN', template = SN_template)
  B8 = read_ascii('./hubble_uncorr/mock8_incomp.'+which+'_NC.SN', template = SN_template)
  B9 = read_ascii('./hubble_uncorr/mock9_incomp.'+which+'_NC.SN', template = SN_template)
  B10 = read_ascii('./hubble_uncorr/mock10_incomp.'+which+'_NC.SN', template = SN_template)
  B11 = read_ascii('./hubble_uncorr/mock11_incomp.'+which+'_NC.SN', template = SN_template)
  B12 = read_ascii('./hubble_uncorr/mock12_incomp.'+which+'_NC.SN', template = SN_template)
  B13 = read_ascii('./hubble_uncorr/mock13_incomp.'+which+'_NC.SN', template = SN_template)
  B14 = read_ascii('./hubble_uncorr/mock14_incomp.'+which+'_NC.SN', template = SN_template)
  B15 = read_ascii('./hubble_uncorr/mock15_incomp.'+which+'_NC.SN', template = SN_template)
  B16 = read_ascii('./hubble_uncorr/mock16_incomp.'+which+'_NC.SN', template = SN_template)
  B17 = read_ascii('./hubble_uncorr/mock17_incomp.'+which+'_NC.SN', template = SN_template)
  B18 = read_ascii('./hubble_uncorr/mock18_incomp.'+which+'_NC.SN', template = SN_template)
  B19 = read_ascii('./hubble_uncorr/mock19_incomp.'+which+'_NC.SN', template = SN_template)
  B20 = read_ascii('./hubble_uncorr/mock20_incomp.'+which+'_NC.SN', template = SN_template)
  B21 = read_ascii('./hubble_uncorr/mock21_incomp.'+which+'_NC.SN', template = SN_template)
  B22 = read_ascii('./hubble_uncorr/mock22_incomp.'+which+'_NC.SN', template = SN_template)

  A3S3 = findgen(14) & A3S4 = findgen(14) & A3S5 = findgen(14)

  er = findgen(14, 22)
  for i = 0, 13 do begin
    er[i, 0] = B1.S3[i]
    er[i, 1] = B2.S3[i]
    er[i, 2] = B3.S3[i]
    er[i, 3] = B4.S3[i]
    er[i, 4] = B5.S3[i]
    er[i, 5] = B6.S3[i]
    er[i, 6] = B7.S3[i]
    er[i, 7] = B8.S3[i]
    er[i, 8] = B9.S3[i]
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

  A3errS3 = findgen(14)
  for i = 0, 13 do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, 99999, mean, meansig, num
    A3S3[i] = mean
    A3errS3[i] = A3S3[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;     A3errS3[i] = AS3[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
  endfor


  er = findgen(14, 22)
  for i = 0, 13 do begin
    er[i, 0] = B1.S4[i]
    er[i, 1] = B2.S4[i]
    er[i, 2] = B3.S4[i]
    er[i, 3] = B4.S4[i]
    er[i, 4] = B5.S4[i]
    er[i, 5] = B6.S4[i]
    er[i, 6] = B7.S4[i]
    er[i, 7] = B8.S4[i]
    er[i, 8] = B9.S4[i]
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
    er[i, 19] = B20.S4[i]
    er[i, 20] = B21.S4[i]
    er[i, 21] = B22.S4[i]
  endfor

  A3errS4 = findgen(14)
  for i = 0, 13 do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, 99999, mean, meansig, num
    A3S4[i] = mean
    A3errS4[i] = A3S4[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;     A3errS4[i] = AS4[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
  endfor


  er = findgen(14, 22)
  for i = 0, 13 do begin
    er[i, 0] = B1.S5[i]
    er[i, 1] = B2.S5[i]
    er[i, 2] = B3.S5[i]
    er[i, 3] = B4.S5[i]
    er[i, 4] = B5.S5[i]
    er[i, 5] = B6.S5[i]
    er[i, 6] = B7.S5[i]
    er[i, 7] = B8.S5[i]
    er[i, 8] = B9.S5[i]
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
    er[i, 19] = B20.S5[i]
    er[i, 20] = B21.S5[i]
    er[i, 21] = B22.S5[i]
  endfor

  A3errS5 = findgen(14)
  for i = 0, 13 do begin
    er2 = findgen(22)
    for j = 0, 21 do begin
      er2[j] = er[i, j]
    endfor
    resistant_mean, er2, 99999, mean, meansig, num
    A3S5[i] = mean
    A3errS5[i] = A3S5[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
;     A3errS5[i] = AS5[i]*( 1. - (mean - meansig*sqrt(11-num-1))/mean )
  endfor


;;; now plot

  plot, findgen(10), /NODATA, xtitle = 'r (h!U-1!NMpc)', ytitle = 'S!D3!N, S!D4!N, S!D5!N', charsize = csiz, $
        xrange = [0.8, 25], yrange = [1, 200], xstyle = 1, /xlog, ystyle = 1, /ylog

  legend, ['complete', 'corrected incomplete', 'uncorrected incomplete'], box = 0, charsize = csiz, $
          textcolors = [col0, col1, col2], /top
  legend, ['-19>M!DbJ!N>-20'], box = 0, charsize = csiz*1.2, /right


  w = where(A1errS3/A1S3 lt 0.5 and A1errS3 gt 0.0 and A1S3 gt 0.0)
  oploterror, radius(w)*1.010, A3S3(w), A3errS3(w), psym = shape, symsize = siz, hatlength = hat, color = col2, errcolor = col2
  oploterror, radius(w)*1.005, A2S3(w), A2errS3(w), psym = shape, symsize = siz, hatlength = hat, color = col1, errcolor = col1
  oploterror, radius(w)*1.000, A1S3(w), A1errS3(w), psym = shape, symsize = siz, hatlength = hat, color = col0, errcolor = col0

  w = where(A1errS4/A1S4 lt 0.5 and A1errS4 gt 0.0 and A1S4 gt 0.0)
  oploterror, radius(w)*1.030, A3S4(w), A3errS4(w), psym = shape, symsize = siz, hatlength = hat, color = col2, errcolor = col2
  oploterror, radius(w)*1.025, A2S4(w), A2errS4(w), psym = shape, symsize = siz, hatlength = hat, color = col1, errcolor = col1
  oploterror, radius(w)*1.020, A1S4(w), A1errS4(w), psym = shape, symsize = siz, hatlength = hat, color = col0, errcolor = col0

  w = where(A1errS5/A1S5 lt 0.5 and A1errS5 gt 0.0 and A1S5 gt 0.0)
  oploterror, radius(w)*1.050, A3S5(w), A3errS5(w), psym = shape, symsize = siz, hatlength = hat, color = col2, errcolor = col2
  oploterror, radius(w)*1.045, A2S5(w), A2errS5(w), psym = shape, symsize = siz, hatlength = hat, color = col1, errcolor = col1
  oploterror, radius(w)*1.040, A1S5(w), A1errS5(w), psym = shape, symsize = siz, hatlength = hat, color = col0, errcolor = col0


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  print, '22 hubble volume complete mocks:'
  for i = 0L, n_elements(A1S3)-1 do begin
    print, FORMAT = '(F,F,F,F,F,F,F)', $
           radius[i], A1S3[i], A1errS3[i], A1S4[i], A1errS4[i], A1S5[i], A1errS5[i]
  endfor

  print
  print, '22 hubble volume incomplete corrected mocks:'
  for i = 0L, n_elements(A2S3)-1 do begin
    print, FORMAT = '(F,F,F,F,F,F,F)', $
           radius[i], A2S3[i], A2errS3[i], A2S4[i], A2errS4[i], A2S5[i], A2errS5[i]
  endfor

  print
  print, '22 hubble volume incomplete uncorrected mocks:'
  for i = 0L, n_elements(A3S3)-1 do begin
    print, FORMAT = '(F,F,F,F,F,F,F)', $
           radius[i], A3S3[i], A3errS3[i], A3S4[i], A3errS4[i], A3S5[i], A3errS5[i]
  endfor


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  !p.multi = 0
  if printit eq 1 then begin
    device, /close_file
    set_plot, 'X'
  endif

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


PRO  oploterror, x, y, xerr, yerr, NOHAT=hat, HATLENGTH=hln, ERRTHICK=eth, $
      ERRSTYLE=est, THICK = thick, NOCLIP=noclip, ERRCOLOR = ecol, Nsum = nsum,$
      NSKIP=nskip, LOBAR=lobar, HIBAR=hibar, _EXTRA = pkey, ANONYMOUS_ = Dummy_
;+
; NAME:
;      OPLOTERROR
; PURPOSE:
;      Over-plot data points with accompanying X or Y error bars.
; EXPLANATION:
;      For use instead of PLOTERROR when the plotting system has already been
;      defined. 
;
; CALLING SEQUENCE:
;      oploterror, [ x,]  y, [xerr], yerr,   
;            [ /NOHAT, HATLENGTH= , ERRTHICK =, ERRSTYLE=, ERRCOLOR =, 
;              /LOBAR, /HIBAR, NSKIP = , NSUM = , ... OPLOT keywords ]
; INPUTS:
;      X = array of abcissae, any datatype except string
;      Y = array of Y values, any datatype except string
;      XERR = array of error bar values (along X)
;      YERR = array of error bar values (along Y)
;
; OPTIONAL INPUT KEYWORD PARAMETERS:
;      /NOHAT     = if specified and non-zero, the error bars are drawn
;                  without hats.
;      HATLENGTH = the length of the hat lines used to cap the error bars.
;                  Defaults to !D.X_VSIZE / 100).
;      ERRTHICK  = the thickness of the error bar lines.  Defaults to the
;                  THICK plotting keyword.
;      ERRSTYLE  = the line style to use when drawing the error bars.  Uses
;                  the same codes as LINESTYLE.
;      ERRCOLOR =  scalar integer (0 - !D.N_TABLE) specifying the color to
;                  use for the error bars
;      NSKIP = Positive Integer specifying the error bars to be plotted.   
;            For example, if NSKIP = 2 then every other error bar is 
;            plotted; if NSKIP=3 then every third error bar is plotted.   
;            Default is to plot every error bar (NSKIP = 1)
;      NSUM =  Number of points to average over before plotting, default = 
;             !P.NSUM  The errors are also averaged, and then divided by 
;             sqrt(NSUM).   This approximation is meaningful only when the 
;             neighboring error bars have similar sizes.
; 
;      /LOBAR = if specified and non-zero, will draw only the -ERR error bars.
;      /HIBAR = if specified and non-zero, will draw only the +ERR error bars.
;                  If neither LOBAR or HIBAR are set _or_ if both are set,
;                  you will get both error bars.  Just specify one if you
;                  only want one set.
;     Any valid keywords to the OPLOT command (e.g. PSYM, YRANGE) are also 
;     accepted by OPLOTERROR via the _EXTRA facility.
;
; NOTES:
;     If only two parameters are input, they are taken as Y and YERR.  If only
;     three parameters are input, they will be taken as X, Y and YERR, 
;     respectively.
;
; EXAMPLE:
;      Suppose one has X and Y vectors with associated errors XERR and YERR
;      and that a plotting system has already been defined:
;
;       (1) Overplot Y vs. X with both X and Y errors and no lines connecting
;           the points
;                  IDL> oploterror, x, y, xerr, yerr, psym=3
;
;       (2) Like (1) but overplot only the Y errors bars and omits "hats"
;                  IDL> oploterror, x, y, yerr, psym=3, /NOHAT
;
;       (3) Like (2) but suppose one has a positive error vector YERR1, and 
;               a negative error vector YERR2 (asymmetric error bars)
;                  IDL> oploterror, x, y, yerr1, psym=3, /NOHAT,/HIBAR
;                  IDL> oploterror, x, y, yerr2, psym=3, /NOHAT,/LOBAR
;
; PROCEDURE:
;      A plot of X versus Y with error bars drawn from Y - YERR to Y + YERR
;      and optionally from X - XERR to X + XERR is written to the output device
;
; WARNING:
;      This an enhanced version of the procedure OPLOTERR in the standard RSI
;      library.    It was renamed to OPLOTERROR in June 1998 in the IDL 
;      Astronomy library.
;
; MODIFICATION HISTORY:
;      Adapted from the most recent version of PLOTERR.  M. R. Greason,
;            Hughes STX, 11 August 1992.
;      Added COLOR keyword option to error bars W. Landsman   November 1993
;      Add ERRCOLOR, use _EXTRA keyword,           W. Landsman, July 1995
;      Remove spurious call to PLOT_KEYWORDS     W. Landsman, August 1995
;      OPLOT more than 32767 error bars          W. Landsman, Feb 1996
;      Added NSKIP keyword                       W. Landsman, Dec 1996
;      Added HIBAR and LOBAR keywords, M. Buie, Lowell Obs., Feb 1998
;      Rename to OPLOTERROR    W. Landsman    June 1998
;      Converted to IDL V5.0   W. Landsman    June 1998
;      Ignore !P.PSYM when drawing error bars   W. Landsman   Jan 1999
;      Handle NSUM keyword correctly           W. Landsman    Aug 1999
;      Check limits for logarithmic axes       W. Landsman    Nov. 1999
;      Work in the presence of  NAN values     W. Landsman    Dec 2000
;      Improve logic when NSUM or !P.NSUM is set  W. Landsman      Jan 2001
;      Remove NSUM keyword from PLOTS call    W. Landsman      March 2001
;      Only draw error bars with in XRANGE (for speed)  W. Landsman Jan 2002
;      Fix Jan 2002 update to work with log plots  W. Landsman Jun 2002
;-
;                  Check the parameters.
;
 On_error, 2
 np = N_params()
 IF (np LT 2) THEN BEGIN
      print, "OPLOTERR must be called with at least two parameters."
      print, "Syntax: oploterr, [x,] y, [xerr], yerr, [..oplot keywords... "
      print,'     /NOHAT, HATLENGTH = , ERRTHICK=, ERRSTLYE=, ERRCOLOR='
      print,'     /LOBAR, /HIBAR, NSKIP= ]'
      RETURN
 ENDIF

; Error bar keywords (except for HATLENGTH; this one will be taken care of 
; later, when it is time to deal with the error bar hats).

 IF (keyword_set(hat)) THEN hat = 0 ELSE hat = 1
 if not keyword_set(THICK) then thick = !P.THICK
 IF (n_elements(eth) EQ 0) THEN eth = thick
 IF (n_elements(est) EQ 0) THEN est = 0
 IF (n_elements(ecol) EQ 0) THEN ecol = !P.COLOR
 if N_elements( NOCLIP ) EQ 0 THEN noclip = 0
 if not keyword_set(NSKIP) then nskip = 1
 if N_elements(nsum) EQ 0 then nsum = !P.NSUM
 if not keyword_set(lobar) and not keyword_set(hibar) then begin
      lobar=1
      hibar=1
 endif else if keyword_set(lobar) and keyword_set(hibar) then begin
      lobar=1
      hibar=1
 endif else if keyword_set(lobar) then begin
      lobar=1
      hibar=0
 endif else begin
      lobar=0
      hibar=1
 endelse
;
; If no X array has been supplied, create one.  Make sure the rest of the 
; procedure can know which parameter is which.
;
 IF np EQ 2 THEN BEGIN                  ; Only Y and YERR passed.
      yerr = y
      yy = x
      xx = indgen(n_elements(yy))
      xerr = make_array(size=size(xx))

 ENDIF ELSE IF np EQ 3 THEN BEGIN       ; X, Y, and YERR passed.
        yerr = xerr
        yy = y
        xx = x

 ENDIF ELSE BEGIN                        ; X, Y, XERR and YERR passed.
      yy = y
      g = where(finite(xerr))
      xerr[g] = abs(xerr[g])
      xx = x
 ENDELSE

 g = where(finite(yerr))
 yerr[g] = abs(yerr[g])

;
;                  Determine the number of points being plotted.  This
;                  is the size of the smallest of the three arrays
;                  passed to the procedure.  Truncate any overlong arrays.
;

 n = N_elements(xx) < N_elements(yy)

 IF np GT 2 then n = n < N_elements(yerr)   
 IF np EQ 4 then n = n < N_elements(xerr)

 xx = xx[0:n-1]
 yy = yy[0:n-1]
 yerr = yerr[0:n-1]
 IF np EQ 4 then xerr = xerr[0:n-1]

; If NSUM is greater than one, then we need to smooth ourselves (using FREBIN)

 if NSum GT 1 then begin
      n1 = float(n) / nsum
      n  = long(n1)
      xx = frebin(xx, n1)
      yy = frebin(yy, n1)
      yerror = frebin(yerr,n1)/sqrt(nsum)
      if NP EQ 4 then xerror = frebin(xerr,n1)/sqrt(nsum)
  endif else begin
      yerror = yerr
      if NP EQ 4 then xerror = xerr
  endelse

 ylo = yy - yerror*lobar
 yhi = yy + yerror*hibar

 if Np EQ 4 then begin
     xlo = xx - xerror*lobar
     xhi = xx + xerror*hibar
 endif
;
;                  Plot the positions.
;
 if n NE 1 then begin
     oplot, xx, yy, NOCLIP=noclip,THICK = thick,_EXTRA = pkey 
 endif else begin 
     plots, xx, yy, NOCLIP=noclip,THICK = thick,_EXTRA = pkey
 endelse
;
; Plot the error bars.   Compute the hat length in device coordinates
; so that it remains fixed even when doing logarithmic plots.
;
 data_low = convert_coord(xx,ylo,/TO_DEVICE)
 data_hi = convert_coord(xx,yhi,/TO_DEVICE)
 if NP EQ 4 then begin
    x_low = convert_coord(xlo,yy,/TO_DEVICE)
    x_hi = convert_coord(xhi,yy,/TO_DEVICE)
 endif
 ycrange = !Y.CRANGE   &  xcrange = !X.CRANGE
    if !Y.type EQ 1 then ylo = ylo > 10^ycrange[0]
    if (!X.type EQ 1) and (np EQ 4) then xlo = xlo > 10^xcrange[0]
 sv_psym = !P.PSYM & !P.PSYM = 0     ;Turn off !P.PSYM for error bars
; Only draw error bars for X values within XCRANGE
    if !X.TYPE EQ 1 then xcrange = 10^xcrange
    g = where((xx GT xcrange[0]) and (xx LE xcrange[1]), Ng)
    if (Ng GT 0) and (Ng NE n) then begin  
          istart = min(g, max = iend)  
    endif else begin
          istart = 0L & iend = n-1
    endelse
    
 FOR i = istart, iend, Nskip DO BEGIN

    plots, [xx[i],xx[i]], [ylo[i],yhi[i]], LINESTYLE=est,THICK=eth,  $
           NOCLIP = noclip, COLOR = ecol

    ; Plot X-error bars 
    ;
    if np EQ 4 then $
       plots, [xlo[i],xhi[i]],[yy[i],yy[i]],LINESTYLE=est, $
              THICK=eth, COLOR = ecol, NOCLIP = noclip

    IF (hat NE 0) THEN BEGIN
       IF (N_elements(hln) EQ 0) THEN hln = !D.X_VSIZE/100. 
       exx1 = data_low[0,i] - hln/2.
       exx2 = exx1 + hln
       if lobar then $
          plots, [exx1,exx2], [data_low[1,i],data_low[1,i]],COLOR=ecol, $
                 LINESTYLE=est,THICK=eth,/DEVICE, noclip = noclip
       if hibar then $
          plots, [exx1,exx2], [data_hi[1,i],data_hi[1,i]], COLOR = ecol,$
                 LINESTYLE=est,THICK=eth,/DEVICE, noclip = noclip
;                                          
       IF np EQ 4 THEN BEGIN
          IF (N_elements(hln) EQ 0) THEN hln = !D.Y_VSIZE/100.
             eyy1 = x_low[1,i] - hln/2.
             eyy2 = eyy1 + hln
             if lobar then $
                plots, [x_low[0,i],x_low[0,i]], [eyy1,eyy2],COLOR = ecol, $
                       LINESTYLE=est,THICK=eth,/DEVICE, NOCLIP = noclip
             if hibar then $
                plots, [x_hi[0,i],x_hi[0,i]], [eyy1,eyy2],COLOR = ecol, $
                       LINESTYLE=est,THICK=eth,/DEVICE, NOCLIP = noclip
          ENDIF
       ENDIF
    NOPLOT:
ENDFOR
 !P.PSYM = sv_psym 
;
RETURN
END



;+
; NAME:
;       LEGEND
; PURPOSE:
;       Create an annotation legend for a plot.
; EXPLANATION:
;       This procedure makes a legend for a plot.  The legend can contain
;       a mixture of symbols, linestyles, Hershey characters (vectorfont),
;       and filled polygons (usersym).  A test procedure, legendtest.pro,
;       shows legend's capabilities.  Placement of the legend is controlled
;       with keywords like /right, /top, and /center or by using a position
;       keyword for exact placement (position=[x,y]) or via mouse (/position).
; CALLING SEQUENCE:
;       LEGEND [,items][,keyword options]
; EXAMPLES:
;       The call:
;               legend,['Plus sign','Asterisk','Period'],psym=[1,2,3]
;         produces:
;               -----------------
;               |               |
;               |  + Plus sign  |
;               |  * Asterisk   |
;               |  . Period     |
;               |               |
;               -----------------
;         Each symbol is drawn with a plots command, so they look OK.
;         Other examples are given in optional output keywords.
;
;       lines = indgen(6)                       ; for line styles
;       items = 'linestyle '+strtrim(lines,2)   ; annotations
;       legend,items,linestyle=lines            ; vertical legend---upper left
;       items = ['Plus sign','Asterisk','Period']
;       sym = [1,2,3]
;       legend,items,psym=sym                   ; ditto except using symbols
;       legend,items,psym=sym,/horizontal       ; horizontal format
;       legend,items,psym=sym,box=0             ; sans border
;       legend,items,psym=sym,delimiter='='     ; embed '=' betw psym & text
;       legend,items,psym=sym,margin=2          ; 2-character margin
;       legend,items,psym=sym,position=[x,y]    ; upper left in data coords
;       legend,items,psym=sym,pos=[x,y],/norm   ; upper left in normal coords
;       legend,items,psym=sym,pos=[x,y],/device ; upper left in device coords
;       legend,items,psym=sym,/position         ; interactive position
;       legend,items,psym=sym,/right            ; at upper right
;       legend,items,psym=sym,/bottom           ; at lower left
;       legend,items,psym=sym,/center           ; approximately near center
;       legend,items,psym=sym,number=2          ; plot two symbols, not one
;       legend,items,/fill,psym=[8,8,8],colors=[10,20,30]; 3 filled squares
; INPUTS:
;       items = text for the items in the legend, a string array.
;               For example, items = ['diamond','asterisk','square'].
;               You can omit items if you don't want any text labels.
; OPTIONAL INPUT KEYWORDS:
;
;       linestyle = array of linestyle numbers  If linestyle[i] < 0, then omit
;               ith symbol or line to allow a multi-line entry.     If 
;               linestyle = -99 then text will be left-justified.  
;       psym = array of plot symbol numbers.  If psym[i] is negative, then a
;               line connects pts for ith item.  If psym[i] = 8, then the
;               procedure usersym is called with vertices define in the
;               keyword usersym.   If psym[i] = 88, then use the previously
;               defined user symbol
;       vectorfont = vector-drawn characters for the sym/line column, e.g.,
;               ['!9B!3','!9C!3','!9D!3'] produces an open square, a checkmark,
;               and a partial derivative, which might have accompanying items
;               ['BOX','CHECK','PARTIAL DERIVATIVE'].
;               There is no check that !p.font is set properly, e.g., -1 for
;               X and 0 for PostScript.  This can produce an error, e.g., use
;               !20 with PostScript and !p.font=0, but allows use of Hershey
;               *AND* PostScript fonts together.
;       N. B.: Choose any of linestyle, psym, and/or vectorfont.  If none is
;               present, only the text is output.  If more than one
;               is present, all need the same number of elements, and normal
;               plot behaviour occurs.
;               By default, if psym is positive, you get one point so there is
;               no connecting line.  If vectorfont[i] = '',
;               then plots is called to make a symbol or a line, but if
;               vectorfont[i] is a non-null string, then xyouts is called.
;       /help = flag to print header
;       /horizontal = flag to make the legend horizontal
;       /vertical = flag to make the legend vertical (D=vertical)
;       box = flag to include/omit box around the legend (D=include)
;       clear = flag to clear the box area before drawing the legend
;       delimiter = embedded character(s) between symbol and text (D=none)
;       colors = array of colors for plot symbols/lines (D=!P.color)
;       textcolors = array of colors for text (D=!P.color)
;       margin = margin around text measured in characters and lines
;       spacing = line spacing (D=bit more than character height)
;       pspacing = psym spacing (D=3 characters)
;       charsize = just like !p.charsize for plot labels
;       charthick = just like !p.charthick for plot labels
;       thick = array of line thickness numbers (D = !P.thick), if used, then 
;               linestyle must also be specified
;       position = data coordinates of the /top (D) /left (D) of the legend
;       normal = use normal coordinates for position, not data
;       device = use device coordinates for position, not data
;       number = number of plot symbols to plot or length of line (D=1)
;       usersym = 2-D array of vertices, cf. usersym in IDL manual. 
;             (/USERSYM =square, default is to use existing USERSYM definition)
;       /fill = flag to fill the usersym
;       /left_legend = flag to place legend snug against left side of plot
;                 window (D)
;       /right_legend = flag to place legend snug against right side of plot
;               window.    If /right,pos=[x,y], then x is position of RHS and
;               text runs right-to-left.
;       /top_legend = flag to place legend snug against top of plot window (D)
;       /bottom = flag to place legend snug against bottom of plot window
;               /top,pos=[x,y] and /bottom,pos=[x,y] produce same positions.
;
;       If LINESTYLE, PSYM, VECTORFONT, THICK, COLORS, or TEXTCOLORS are
;       supplied as scalars, then the scalar value is set for every line or
;       symbol in the legend.
; Outputs:
;       legend to current plot device
; OPTIONAL OUTPUT KEYWORDS:
;       corners = 4-element array, like !p.position, of the normalized
;         coords for the box (even if box=0): [llx,lly,urx,ury].
;         Useful for multi-column or multi-line legends, for example,
;         to make a 2-column legend, you might do the following:
;           c1_items = ['diamond','asterisk','square']
;           c1_psym = [4,2,6]
;           c2_items = ['solid','dashed','dotted']
;           c2_line = [0,2,1]
;           legend,c1_items,psym=c1_psym,corners=c1,box=0
;           legend,c2_items,line=c2_line,corners=c2,box=0,pos=[c1[2],c1[3]]
;           c = [c1[0]<c2[0],c1[1]<c2[1],c1[2]>c2[2],c1[3]>c2[3]]
;           plots,[c[0],c[0],c[2],c[2],c[0]],[c[1],c[3],c[3],c[1],c[1]],/norm
;         Useful also to place the legend.  Here's an automatic way to place
;         the legend in the lower right corner.  The difficulty is that the
;         legend's width is unknown until it is plotted.  In this example,
;         the legend is plotted twice: the first time in the upper left, the
;         second time in the lower right.
;           legend,['1','22','333','4444'],linestyle=indgen(4),corners=corners
;                       ; BOGUS LEGEND---FIRST TIME TO REPORT CORNERS
;           xydims = [corners[2]-corners[0],corners[3]-corners[1]]
;                       ; SAVE WIDTH AND HEIGHT
;           chdim=[!d.x_ch_size/float(!d.x_size),!d.y_ch_size/float(!d.y_size)]
;                       ; DIMENSIONS OF ONE CHARACTER IN NORMALIZED COORDS
;           pos = [!x.window[1]-chdim[0]-xydims[0] $
;                       ,!y.window[0]+chdim[1]+xydims[1]]
;                       ; CALCULATE POSITION FOR LOWER RIGHT
;           plot,findgen(10)    ; SIMPLE PLOT; YOU DO WHATEVER YOU WANT HERE.
;           legend,['1','22','333','4444'],linestyle=indgen(4),pos=pos
;                       ; REDO THE LEGEND IN LOWER RIGHT CORNER
;         You can modify the pos calculation to place the legend where you
;         want.  For example to place it in the upper right:
;           pos = [!x.window[1]-chdim[0]-xydims[0],!y.window[1]-xydims[1]]
; Common blocks:
;       none
; Procedure:
;       If keyword help is set, call doc_library to print header.
;       See notes in the code.  Much of the code deals with placement of the
;       legend.  The main problem with placement is not being
;       able to sense the length of a string before it is output.  Some crude
;       approximations are used for centering.
; Restrictions:
;       Here are some things that aren't implemented.
;       - An orientation keyword would allow lines at angles in the legend.
;       - An array of usersyms would be nice---simple change.
;       - An order option to interchange symbols and text might be nice.
;       - Somebody might like double boxes, e.g., with box = 2.
;       - Another feature might be a continuous bar with ticks and text.
;       - There are no guards to avoid writing outside the plot area.
;       - There is no provision for multi-line text, e.g., '1st line!c2nd line'
;         Sensing !c would be easy, but !c isn't implemented for PostScript.
;         A better way might be to simply output the 2nd line as another item
;         but without any accompanying symbol or linestyle.  A flag to omit
;         the symbol and linestyle is linestyle[i] = -1.
;       - There is no ability to make a title line containing any of titles
;         for the legend, for the symbols, or for the text.
; Side Effects:
; Modification history:
;       write, 24-25 Aug 92, F K Knight (knight@ll.mit.edu)
;       allow omission of items or omission of both psym and linestyle, add
;         corners keyword to facilitate multi-column legends, improve place-
;         ment of symbols and text, add guards for unequal size, 26 Aug 92, FKK
;       add linestyle(i)=-1 to suppress a single symbol/line, 27 Aug 92, FKK
;       add keyword vectorfont to allow characters in the sym/line column,
;         28 Aug 92, FKK
;       add /top, /bottom, /left, /right keywords for automatic placement at
;         the four corners of the plot window.  The /right keyword forces
;         right-to-left printing of menu. 18 Jun 93, FKK
;       change default position to data coords and add normal, data, and
;         device keywords, 17 Jan 94, FKK
;       add /center keyword for positioning, but it is not precise because
;         text string lengths cannot be known in advance, 17 Jan 94, FKK
;       add interactive positioning with /position keyword, 17 Jan 94, FKK
;       allow a legend with just text, no plotting symbols.  This helps in
;         simply describing a plot or writing assumptions done, 4 Feb 94, FKK
;       added thick, symsize, and clear keyword Feb 96, W. Landsman HSTX
;               David Seed, HR Wallingford, d.seed@hrwallingford.co.uk
;       allow scalar specification of keywords, Mar 96, W. Landsman HSTX
;       added charthick keyword, June 96, W. Landsman HSTX
;       Made keyword names  left,right,top,bottom,center longer,
;                                 Aug 16, 2000, Kim Tolbert
;       Added ability to have regular text lines in addition to plot legend lines in legend.
;            If linestyle is -99 that item is left-justified .Previously, only option for no sym/line
;            was linestyle=-1, but then text was lined up after sym/line column.
;            10 Oct 2000, Kim Tolbert
;       Make default value of thick = !P.thick  W. Landsman  Jan. 2001
;       Don't overwrite existing USERSYM definition  W. Landsman Mar. 2002
;-
pro legend,help=help,items,linestyle=linestyle,psym=psym,vectorfont=vectorfont $
  ,horizontal=horizontal,vertical=vertical,box=box,margin=margin $
  ,delimiter=delimiter,spacing=spacing,charsize=charsize,pspacing=pspacing $
  ,position=position,number=number,colors=colors,textcolors=textcolors $
  ,fill=fill,usersym=usersym,corners=corners,charthick = charthick $
  ,left_legend=left,right_legend=right,top_legend=top,bottom_legend=bottom,center_legend=center $
  ,data=data,normal=normal,device=device $
   ,symsize=symsize,thick=thick,clear=clear
;
;       =====>> HELP
;
on_error,2
if keyword_set(help) then begin & doc_library,'legend' & return & endif
;
;       =====>> SET DEFAULTS FOR SYMBOLS, LINESTYLES, AND ITEMS.
;
ni = n_elements(items)
np = n_elements(psym)
nl = n_elements(linestyle)
nth = n_elements(thick)
nv = n_elements(vectorfont)
nlpv = max([np,nl,nv])
n = max([ni,np,nl,nv])                                  ; NUMBER OF ENTRIES
strn = strtrim(n,2)                                     ; FOR ERROR MESSAGES
if n eq 0 then message,'No inputs!  For help, type legend,/help.'
if ni eq 0 then begin
  items = replicate('',n)                               ; DEFAULT BLANK ARRAY
endif else begin
  szt = size(items)
  if (szt[szt[0]+1] ne 7) then message,'First parameter must be a string array.  For help, type legend,/help.'
  if ni ne n then message,'Must have number of items equal to '+strn
endelse
symline = (np ne 0) or (nl ne 0)                        ; FLAG TO PLOT SYM/LINE
 if (np ne 0) and (np ne n) and (np NE 1) then message, $
        'Must have 0, 1 or '+strn+' elements in PSYM array.'
 if (nl ne 0) and (nl ne n) and (nl NE 1) then message, $
         'Must have 0, 1 or '+strn+' elements in LINESTYLE array.'
 if (nth ne 0) and (nth ne n) and (nth NE 1) then message, $
         'Must have 0, 1 or '+strn+' elements in THICK array.'

 if nl EQ 0 then linestyle = intarr(n) else $           D=SOLID
         if nl EQ 1 then linestyle = intarr(n)  + linestyle
 if nth EQ 0 then thick = intarr(n) + !p.thick else  $  ; D = !P.thick
         if nth EQ 1 then thick = intarr(n) + thick
 if np EQ 0 then psym = intarr(n) else $                ; D=SOLID
         if np EQ 1 then psym = intarr(n) + psym
 if nv EQ 0 then vectorfont = replicate('',n) else $
        if nv EQ 1 then vectorfont = replicate(vectorfont,n)
;
;       =====>> CHOOSE VERTICAL OR HORIZONTAL ORIENTATION.
;
if n_elements(horizontal) eq 0 then begin               ; D=VERTICAL
  if n_elements(vertical) eq 0 then vertical = 1
endif else begin
  if n_elements(vertical) eq 0 then vertical = not horizontal
endelse
;
;       =====>> SET DEFAULTS FOR OTHER OPTIONS.
;
if n_elements(box) eq 0 then box = 1
if n_elements(clear) eq 0 then clear = 0

if n_elements(margin) eq 0 then margin = 0.5
if n_elements(delimiter) eq 0 then delimiter = ''
if n_elements(charsize) eq 0 then charsize = !p.charsize
if n_elements(charthick) eq 0 then charthick = !p.charthick
if charsize eq 0 then charsize = 1
if (n_elements (symsize) eq 0) then symsize= charsize + intarr(n)
if n_elements(number) eq 0 then number = 1
if n_elements(colors) eq 0 then colors = replicate(!P.color,n) else $
        if N_elements(colors) EQ 1 then colors = replicate(colors,n)
if n_elements(textcolors) eq 0 then textcolors = replicate(!P.color,n) else $
        if N_elements(textcolors) EQ 1 then textcolors = textcolors + intarr(n)
fill = keyword_set(fill)
if n_elements(usersym) eq 1 then usersym = 2*[[0,0],[0,1],[1,1],[1,0],[0,0]]-1
;
;       =====>> INITIALIZE SPACING
;
if n_elements(spacing) eq 0 then spacing = 1.2
if n_elements(pspacing) eq 0 then pspacing = 3
xspacing = !d.x_ch_size/float(!d.x_size) * (spacing > charsize)
yspacing = !d.y_ch_size/float(!d.y_size) * (spacing > charsize)
ltor = 1                                        ; flag for left-to-right
if n_elements(left) eq 1 then ltor = left eq 1
if n_elements(right) eq 1 then ltor = right ne 1
ttob = 1                                        ; flag for top-to-bottom
if n_elements(top) eq 1 then ttob = top eq 1
if n_elements(bottom) eq 1 then ttob = bottom ne 1
xalign = ltor ne 1                              ; x alignment: 1 or 0
yalign = -0.5*ttob + 1                          ; y alignment: 0.5 or 1
xsign = 2*ltor - 1                              ; xspacing direction: 1 or -1
ysign = 2*ttob - 1                              ; yspacing direction: 1 or -1
if not ttob then yspacing = -yspacing
if not ltor then xspacing = -xspacing
;
;       =====>> INITIALIZE POSITIONS: FIRST CALCULATE X OFFSET FOR TEXT
;
xt = 0
if nlpv gt 0 then begin                         ; SKIP IF TEXT ITEMS ONLY.
if vertical then begin                          ; CALC OFFSET FOR TEXT START
  for i = 0,n-1 do begin
    if (psym[i] eq 0) and (vectorfont[i] eq '') then num = (number + 1) > 3 else num = number
    if psym[i] lt 0 then num = number > 2       ; TO SHOW CONNECTING LINE
    if psym[i] eq 0 then expand = 1 else expand = 2
    thisxt = (expand*pspacing*(num-1)*xspacing)
    if ltor then xt = thisxt > xt else xt = thisxt < xt
    endfor
endif   ; NOW xt IS AN X OFFSET TO ALIGN ALL TEXT ENTRIES.
endif
;
;       =====>> INITIALIZE POSITIONS: SECOND LOCATE BORDER
;
if !x.window[0] eq !x.window[1] then begin
  plot,/nodata,xstyle=4,ystyle=4,[0],/noerase
endif
;       next line takes care of weirdness with small windows
pos = [min(!x.window),min(!y.window),max(!x.window),max(!y.window)]
case n_elements(position) of
 0: begin
  if ltor then px = pos[0] else px = pos[2]
  if ttob then py = pos[3] else py = pos[1]
  if keyword_set(center) then begin
    if not keyword_set(right) and not keyword_set(left) then $
      px = (pos[0] + pos[2])/2. - xt
    if not keyword_set(top) and not keyword_set(bottom) then $
      py = (pos[1] + pos[3])/2. + n*yspacing
    endif
  position = [px,py] + [xspacing,-yspacing]
  end
 1: begin       ; interactive
  message,/inform,'Place mouse at upper left corner and click any mouse button.'
  cursor,x,y,/normal
  position = [x,y]
  end
 2: begin       ; convert upper left corner to normal coordinates
  if keyword_set(data) then $
    position = convert_coord(position,/to_norm) $
  else if keyword_set(device) then $
    position = convert_coord(position,/to_norm,/device) $
  else if not keyword_set(normal) then $
    position = convert_coord(position,/to_norm)
  end
 else: message,'Position keyword can have 0, 1, or 2 elements only. Try legend,/help.'
endcase

yoff = 0.25*yspacing*ysign                      ; VERT. OFFSET FOR SYM/LINE.

x0 = position[0] + (margin)*xspacing            ; INITIAL X & Y POSITIONS
y0 = position[1] - margin*yspacing + yalign*yspacing    ; WELL, THIS WORKS!
;
;       =====>> OUTPUT TEXT FOR LEGEND, ITEM BY ITEM.
;       =====>> FOR EACH ITEM, PLACE SYM/LINE, THEN DELIMITER,
;       =====>> THEN TEXT---UPDATING X & Y POSITIONS EACH TIME.
;       =====>> THERE ARE A NUMBER OF EXCEPTIONS DONE WITH IF STATEMENTS.
;
for iclr = 0,clear do begin
  y = y0                                                ; STARTING X & Y POSITIONS
  x = x0
  if ltor then xend = 0 else xend = 1           ; SAVED WIDTH FOR DRAWING BOX

 if ttob then ii = [0,n-1,1] else ii = [n-1,0,-1]
 for i = ii[0],ii[1],ii[2] do begin
  if vertical then x = x0 else y = y0           ; RESET EITHER X OR Y
  x = x + xspacing                              ; UPDATE X & Y POSITIONS
  y = y - yspacing
  if nlpv eq 0 then goto,TEXT_ONLY              ; FLAG FOR TEXT ONLY
  if (psym[i] eq 0) and (vectorfont[i] eq '') then num = (number + 1) > 3 else num = number
  if psym[i] lt 0 then num = number > 2         ; TO SHOW CONNECTING LINE
  if psym[i] eq 0 then expand = 1 else expand = 2
  xp = x + expand*pspacing*indgen(num)*xspacing
  if (psym[i] gt 0) and (num eq 1) and vertical then xp = x + xt/2.
  yp = y + intarr(num)
  if vectorfont[i] eq '' then yp = yp + yoff
  if psym[i] eq 0 then begin
    xp = [min(xp),max(xp)]                      ; TO EXPOSE LINESTYLES
    yp = [min(yp),max(yp)]                      ; DITTO
    endif
  if (psym[i] eq 8) and (N_elements(usersym) GT 1) then $
                usersym,usersym,fill=fill,color=colors[i]
;; extra by djseed .. psym=88 means use the already defined usersymbol
 if psym[i] eq 88 then psym[i] =8
  if vectorfont[i] ne '' then begin
;    if (num eq 1) and vertical then xp = x + xt/2      ; IF 1, CENTERED.
    xyouts,xp,yp,vectorfont[i],width=width,color=colors[i] $
      ,size=charsize,align=xalign,charthick = charthick,/norm
    xt = xt > width
    xp = xp + width/2.
  endif else begin
    if symline and (linestyle[i] ge 0) then plots,xp,yp,color=colors[i] $
      ,/normal,linestyle=linestyle[i],psym=psym[i],symsize=symsize[i], $
      thick=thick[i]
  endelse

  if vertical then x = x + xt else if ltor then x = max(xp) else x = min(xp)
  if symline then x = x + xspacing
  TEXT_ONLY:
  if vertical and (vectorfont[i] eq '') and symline and (linestyle[i] eq -99) then x=x0 + xspacing
  xyouts,x,y,delimiter,width=width,/norm,color=textcolors[i], $
         size=charsize,align=xalign,charthick = charthick
  x = x + width*xsign
  if width ne 0 then x = x + 0.5*xspacing
  xyouts,x,y,items[i],width=width,/norm,color=textcolors[i],size=charsize, $
             align=xalign,charthick=charthick
  x = x + width*xsign
  if not vertical and (i lt (n-1)) then x = x+2*xspacing; ADD INTER-ITEM SPACE
  xfinal = (x + xspacing*margin)
  if ltor then xend = xfinal > xend else xend = xfinal < xend   ; UPDATE END X
 endfor

 if (iclr lt clear ) then begin
;       =====>> CLEAR AREA
        x = position[0]
        y = position[1]
        if vertical then bottom = n else bottom = 1
        ywidth = - (2*margin+bottom-0.5)*yspacing
        corners = [x,y+ywidth,xend,y]
        polyfill,[x,xend,xend,x,x],y + [0,0,ywidth,ywidth,0],/norm,color=-1
;       plots,[x,xend,xend,x,x],y + [0,0,ywidth,ywidth,0],thick=2
 endif else begin

;
;       =====>> OUTPUT BORDER
;
        x = position[0]
        y = position[1]
        if vertical then bottom = n else bottom = 1
        ywidth = - (2*margin+bottom-0.5)*yspacing
        corners = [x,y+ywidth,xend,y]
        if box then plots,[x,xend,xend,x,x],y + [0,0,ywidth,ywidth,0],/norm
        return
 endelse
endfor

end


function plotsym, circle=circle, triangle=triangle, diamond=diamond, $
                  angle=angle, box=box, line=line, scale=scale, $
                  _extra=extra
;+
; NAME:
;  plotsym
; PURPOSE:
;  function to make plotting symbols much easier.
; Usage:
;   plot,x,y,psym=plotsym(/circle,scale=2,/fill)
;
; CATEGORY:
;   Graphics.
;
; Keywords:
;  circle =  circle symbol
;  triangle = triangle symbol
;  diamond = diamond symbold
;  box = box symbol
;  line = line symbol
;  scale = scales the symbol
;  angle = angle the symbol should be rotated
;  _extra = extra keywords for usersym.  These are thick, color and fill
;
; Written by:
; Ronn Kling
; Ronn Kling Consulting
; 7038 Westmoreland Dr.
; Warrenton, VA 20187
; klingrl@juno.com
; copyright 1999, all rights reserved
;-

if not keyword_set(scale) then scale=1.0
if not keyword_set(angle) then angle=0.0

if keyword_set(circle) then begin
  theta = findgen(30)/29.*360.
endif else if keyword_set(triangle) then begin
  theta = [-30.,90.,210., -30.]
endif else if keyword_set(diamond) then begin
  theta = [0.,90.,180.,270.,0.]
endif else if keyword_set(box) then begin
  theta = [315.,45.,135.,225.,315.]
endif else if keyword_set(line) then begin
  theta = [-180.,0.]
endif

theta = theta + angle
x = cos(theta * !dtor) * scale
y = sin(theta * !dtor) * scale

usersym, x,y, _extra=extra
return,8
end


pro plotsym2, psym, psize, FILL=fill,thick=thick,Color = color
   ;+
; NAME:
;     PLOTSYM
; PURPOSE:
;     Define useful plotting symbols not in the standard !PSYM definitions.
; EXPLANATION:
;     After a symbol has been defined with PLOTSYM, a plotting command should
;     follow with either PSYM = 8 or !P.PSYM = 8 (see USERSYM)
;
;     For additional rotationally symmetric plotting symbols, see VSYM.PRO
; CALLING SEQUENCE:
;     PLOTSYM, PSYM,[ PSIZE, /FILL, THICK=, COLOR=]
;
; INPUTS:
;     PSYM -  The following integer values of PSYM will create the
;             corresponding plot symbols
;     0 - circle
;     1 - downward arrow (upper limit), base of arrow begins at plot value             value
;     2 - upward arrow (lower limt)
;     3 - 5 pointed star
;     4 - triangle
;     5 - upside down triangle
;     6 - left pointing arrow
;     7 - right pointing arrow
;     8 - square
;
;     Arrows are defined such that their base begins at their origin.
;
; OPTIONAL INPUTS:
;     PSIZE - Size of the plotting symbol in multiples of the default size
;               (default PSIZE=1).  Does not need to be an integer
;
; OPTIONAL INPUT KEYWORD:
;     FILL -  Parameter indicating whether to fill the symbol (see USERSYM)
;             The default is 0, unfilled symbol.  Does not affect arrows
;             or character symbols.
;     THICK -  Thickness of unfilled symbols. Default is 1.
;     COLOR - Color of the symbols, Default is !P.color
; OUTPUTS:
;     None
;
; EXAMPLES:
;     Plot Y vs. X with filled stars as the symbol, twice the default size
;     IDL> PLOTSYM, 3 ,2, /FILL       ;Plotting symbol is a filled star,
;                                       ;twice default size
;     IDL> PLOT,X,Y,PSYM=8            ;Set PSYM = 8 to get star symbol
;
;     Now plot Y vs. X with an open circle as the symbol
;
;      IDL> PLOTSYM, 0               ;Plotting symbol is a circle
;      IDL> PLOT,X,Y,PSYM=8
;
; METHOD:
;     Appropriate X,Y vectors are used to define the symbol and passed to the
;     USERSYM command.
;
; REVISION HISTORY
;      Written       W. Landsman         June 1992
;      18-JAN-1996    Added a square symbol, HCW.
;      98Aug20         Added keyword thick parameter - RCB.
;      April 2001     Added COLOR keyword    WBL
;-
 On_error,2

 if N_elements(psym) LT 1 then begin
     print,'Syntax - PLOTSYM, psym, [ size, /FILL, THICK= ]'
     print,'  PSYM values 0 - circle, 1 - down arrow, 2 - up arrow, 3 - star'
     print,'       4 - triangle, 5 - upside down triangle, 6 - left arrow'
     print,'       7 - right arrow, 8 - square'
     return
 endif

 if ( N_elements(psize) LT 1 ) then psize = 1 else psize = psize > 0.1

 if not keyword_set(FILL) then fill = 0
 if not keyword_set(thick) then thick=1

  case psym of
  0:  begin          ;Circle
    ang = 2*!PI*findgen(49)/48.     ;Get position every 5 deg
    xarr = psize*cos(ang)  &  yarr = psize*sin(ang)
    end
1:  begin                                     ;Down arrow
    xarr = [0,0,.5,0,-.5]*psize
    yarr = [0,-2,-1.4,-2,-1.4]*psize
    fill = 0
    end
2:  begin                                     ;Up arrow
    xarr = [0,0,.5,0,-.5]*psize
    yarr = [0,2,1.4,2,1.4]*psize
    fill = 0
    end
3:  begin                                     ;Star
   ang = (360. / 10 * findgen(11) + 90) / !RADEG  ;star angles every 36 deg
   r = ang*0
   r[2*indgen(6)] = 1.
   cp5 = cos(!pi/5.)
   r1 = 2. * cp5 - 1. / cp5
   r[2*indgen(5)+1] = r1
   r = r * psize / sqrt(!pi/4.) * 2. / (1.+r1)
   xarr = r * cos(ang)   &   yarr = r * sin(ang)
   end
4:  begin                                     ;Triangle
    xarr = [-1,0,1,-1]*psize
    yarr = [-1,1,-1,-1]*psize
    end
5:  begin                                     ;Upside down triangle
    xarr = [-1, 0, 1, -1]*psize
    yarr = [ 1,-1, 1, 1]*psize
    end
6:  begin                                     ;Left pointing arrow
    yarr = [0, 0, 0.5, 0, -.5]*psize
    xarr = [0,-2,-1.4,-2,-1.4]*psize
    fill = 0
    end
7:  begin                                     ;Left pointing arrow
    yarr = [ 0, 0, 0.5, 0, -.5] * psize
    xarr = [ 0, 2, 1.4, 2, 1.4] * psize
    fill = 0
    end
8:  begin                                     ;Square
    xarr = [-1,-1,1, 1,-1] * psize
    yarr = [-1, 1,1,-1,-1] * psize
    end
 else: message,'Unknown plotting symbol value of '+strtrim(psym,2)
 endcase

 if N_elements(color) GT 0 then $
 usersym, xarr, yarr, FILL = fill,thick=thick, color = color else $
 usersym, xarr, yarr, FILL = fill,thick=thick
 return
 end
