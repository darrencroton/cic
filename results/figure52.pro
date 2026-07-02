pro figure52

;%%BoundingBox: 15 170 575 710

  printit = 1

  errors = 1
  restrain = 1
  thr1 = 0.6 & thr2 = 1.0
  thr3 = 1.0 & thr4 = 0.6

  if printit eq 1 then begin
    set_plot, 'PS'
    device, color = 1, filename = 'figure5_error_fit.ps', xsize = 22, ysize = 20,  yoffset = 6.0,  xoffset = 0, /portrait
;     device, color = 1, filename = 'cicfigure4.ps', xsize = 26, ysize = 20,  yoffset = 27.5,  xoffset = 0.5, LANDSCAPE = 1
  endif

  loadct, 39
  !p.multi = [0, 2, 3]
; device, true_color = 24 

  restore, 'SN_template.dat'
  restore, 'xiN_template.dat'
  restore, 'vpf_template.dat'
  restore, 'cic_template.dat'
  restore, 'cf2df_template.dat'

  LL = findgen(10000)/10-10
  coeff = (4.0/3.0)*!PI
  ln2log = alog10(exp(1))

  sss = FINDGEN(16) * (!PI*2/16.)
  USERSYM, COS(sss)*0.5, SIN(sss)*0.5, /fill  

  numsiz = 0.5 & numx = 44 & numy = 0.05
  siz = 1.5 & siz2 = 1.2 & labsize = 1.0
  hat = 0
  tck = 2
  ls1 = 0

  small = 100000000.0
  if errors eq 1 then begin 
    small = 1.0 & hat = 5
  endif
  if ((printit eq 1) and (small eq 1.0)) then hat = 100
  if printit ne 1 then window, 0, xsize = 700, ysize = 1000 


;   path1 = '2df2/' &  path2 = '2df2/' & path3 = '2df2/'
;   name1 = '' & name2 = '' & name3 = ''
;   nameext = '.C'

  path1 = '2dfnewmags2/' &  path2 = '2dfnewmags3/' & path3 = '2df2/'
  name1 = '' & name2 = '' & name3 = ''
  nameext = '.C'
  extra = 'HV'


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  name = '2df.170' & mainlabel = '-17.0 to -18.0'
  S3fitmin = 0.5 & S3fitmax = 10
  S4fitmin = 0.6 & S4fitmax = 6
  S5fitmin = 0.7 & S5fitmax = 6
  thr11 = S3fitmin &  thr21 = S4fitmin & thr31 = S5fitmin
  thr12 = S3fitmax & thr22 = S4fitmax & thr32 = S5fitmax
;   thr11 = 0.5 &  thr21 = 0.5 & thr31 = 0.6 
;   thr12 = 20.0 & thr22 = 10.0 & thr32 = 6.0 

  name3 = path1+name
  name1 = path2+name+nameext
  name2 = ''

  if name1 ne '' then  begin
    A1 = read_ascii(name1+'.SN', template = SN_template)
    A1e = read_ascii(name1+'.SN.err'+extra, template = SN_template)
  endif
  if name2 ne '' then  begin
    A2 = read_ascii(name2+'.SN', template = SN_template)
    A2e = read_ascii(name2+'.SN.err'+extra, template = SN_template)
  endif
  if name3 ne '' then  begin
    A3 = read_ascii(name3+'.SN', template = SN_template)
    A3e = read_ascii(name3+'.SN.err'+extra, template = SN_template)
  endif

  if name1 ne '' then  begin
    B1 = read_ascii(name1+'.xiN', template = xiN_template)
    B1e = read_ascii(name1+'.xiN.err'+extra, template = xiN_template)
  endif
  if name2 ne '' then  begin
    B2 = read_ascii(name2+'.xiN', template = xiN_template)
    B2e = read_ascii(name2+'.xiN.err'+extra, template = xiN_template)
  endif
  if name3 ne '' then  begin
    B3 = read_ascii(name3+'.xiN', template = xiN_template)
    B3e = read_ascii(name3+'.xiN.err'+extra, template = xiN_template)
  endif


  plot, findgen(10), /NODATA, ytitle = 'S3to5', title = '', xmargin = [10, 0], ymargin = [0, 4], xcharsize = 0.0000001, $ 
        xrange = [0.4, 60], yrange = [1, 200], xstyle = 1, /xlog, ystyle = 1, /ylog

  legend, '!6-17.0 > M!DbJ!N-5log!8h!6 > -18.0!3', box = 0, charsize = labsize, /top

  if name3 ne '' then w = where((A3.r gt 0) and (A3.r lt 110))

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr11) and (A3.r le thr12))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S3(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S3(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w), A3.S3(w), A3e.S3(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr21) and (A3.r le thr22))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S4(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S4(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w)*1.02, A3.S4(w), A3e.S4(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr31) and (A3.r le thr32))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S5(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S5(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w)*1.04, A3.S5(w), A3e.S5(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  AA = where((A3.r ge S3fitmin) and (A3.r le S3fitmax))
  Sfit, A3.S3[AA], A3e.S3[AA], val, sigma, chisq, QQ
  print, "S3 fit:", val, sigma, chisq, QQ
  S31 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S3 = "+Sval+" ("+Ssigma+")"
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S3[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars31 = meanerrorbars

  AA = where((A3.r ge S4fitmin) and (A3.r le S4fitmax))
  Sfit, A3.S4[AA], A3e.S4[AA], val, sigma, chisq, QQ
  print, "S4 fit:", val, sigma, chisq, QQ
  S41 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S4 = "+Sval+" ("+Ssigma+")"
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S4[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars41 = meanerrorbars

  AA = where((A3.r ge S5fitmin) and (A3.r le S5fitmax))
  Sfit, A3.S5[AA], A3e.S5[AA], val, sigma, chisq, QQ
  print, "S5 fit:", val, sigma, chisq, QQ
  S51 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S4 = "+Sval+" ("+Ssigma+")"
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S5[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars51 = meanerrorbars

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


  name = '2df.180' & mainlabel = "-18.0 to -19.0"
  S3fitmin = 0.5 & S3fitmax = 15
  S4fitmin = 0.5 & S4fitmax = 12
  S5fitmin = 0.7 & S5fitmax = 8
  thr11 = S3fitmin &  thr21 = S4fitmin & thr31 = S5fitmin
  thr12 = S3fitmax & thr22 = S4fitmax & thr32 = S5fitmax
;   thr11 = 0.5 &  thr21 = 0.6 & thr31 = 0.7
;   thr12 = 25.0 & thr22 = 16.0 & thr32 = 10.0 

  name3 = path1+name
  name1 = path2+name+nameext
  name2 = ''

  if name1 ne '' then  begin
    A1 = read_ascii(name1+'.SN', template = SN_template)
    A1e = read_ascii(name1+'.SN.err'+extra, template = SN_template)
  endif
  if name2 ne '' then  begin
    A2 = read_ascii(name2+'.SN', template = SN_template)
    A2e = read_ascii(name2+'.SN.err'+extra, template = SN_template)
  endif
  if name3 ne '' then  begin
    A3 = read_ascii(name3+'.SN', template = SN_template)
    A3e = read_ascii(name3+'.SN.err'+extra, template = SN_template)
  endif

  if name1 ne '' then  begin
    B1 = read_ascii(name1+'.xiN', template = xiN_template)
    B1e = read_ascii(name1+'.xiN.err'+extra, template = xiN_template)
  endif
  if name2 ne '' then  begin
    B2 = read_ascii(name2+'.xiN', template = xiN_template)
    B2e = read_ascii(name2+'.xiN.err'+extra, template = xiN_template)
  endif
  if name3 ne '' then  begin
    B3 = read_ascii(name3+'.xiN', template = xiN_template)
    B3e = read_ascii(name3+'.xiN.err'+extra, template = xiN_template)
  endif


  plot, findgen(10), /NODATA, xcharsize = 0.000001, ycharsize = 0.000001, xmargin = [0, 10], ymargin = [0, 4], $ 
        xrange = [0.4, 60], yrange = [1, 200], xstyle = 1, /xlog, ystyle = 1, /ylog

  legend, '!6-18.0 > M!DbJ!N-5log!8h!6 > -19.0!3', box = 0, charsize = labsize, /top

  if name3 ne '' then w = where((A3.r gt 0) and (A3.r lt 110))

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr11) and (A3.r le thr12))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S3(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S3(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w), A3.S3(w), A3e.S3(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr21) and (A3.r le thr22))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S4(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S4(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w)*1.02, A3.S4(w), A3e.S4(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr31) and (A3.r le thr32))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S5(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S5(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w)*1.04, A3.S5(w), A3e.S5(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  AA = where((A3.r ge S3fitmin) and (A3.r le S3fitmax))
  Sfit, A3.S3[AA], A3e.S3[AA], val, sigma, chisq, QQ
  print, "S3 fit:", val, sigma, chisq, QQ
  S32 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S3 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 32, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S3[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars32 = meanerrorbars

  AA = where((A3.r ge S4fitmin) and (A3.r le S4fitmax))
  Sfit, A3.S4[AA], A3e.S4[AA], val, sigma, chisq, QQ
  print, "S4 fit:", val, sigma, chisq, QQ
  S42 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S4 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 25, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S4[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars42 = meanerrorbars

  AA = where((A3.r ge S5fitmin) and (A3.r le S5fitmax))
  Sfit, A3.S5[AA], A3e.S5[AA], val, sigma, chisq, QQ
  print, "S5 fit:", val, sigma, chisq, QQ
  S52 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S4 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 25, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S5[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars52 = meanerrorbars

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  name = '2df.190' & mainlabel = "-19.0 to -20.0"
  S3fitmin = 0.5 & S3fitmax = 8
  S4fitmin = 0.6 & S4fitmax = 5
  S5fitmin = 0.7 & S5fitmax = 7
  thr11 = S3fitmin &  thr21 = S4fitmin & thr31 = S5fitmin
  thr12 = S3fitmax & thr22 = S4fitmax & thr32 = S5fitmax & thr322 = S5fitmax
;   thr11 = 0.5 &  thr21 = 0.6 & thr31 = 0.7
;   thr12 = 30.0 & thr22 = 20.0 & thr32 = 12.0 & thr322 = 15.0 

  name3 = path1+name
  name1 = path2+name+nameext
  name2 = ''

  if name1 ne '' then  begin
    A1 = read_ascii(name1+'.SN', template = SN_template)
    A1e = read_ascii(name1+'.SN.err'+extra, template = SN_template)
  endif
  if name2 ne '' then  begin
    A2 = read_ascii(name2+'.SN', template = SN_template)
    A2e = read_ascii(name2+'.SN.err'+extra, template = SN_template)
  endif
  if name3 ne '' then  begin
    A3 = read_ascii(name3+'.SN', template = SN_template)
    A3e = read_ascii(name3+'.SN.err'+extra, template = SN_template)
  endif

  if name1 ne '' then  begin
    B1 = read_ascii(name1+'.xiN', template = xiN_template)
    B1e = read_ascii(name1+'.xiN.err'+extra, template = xiN_template)
  endif
  if name2 ne '' then  begin
    B2 = read_ascii(name2+'.xiN', template = xiN_template)
    B2e = read_ascii(name2+'.xiN.err'+extra, template = xiN_template)
  endif
  if name3 ne '' then  begin
    B3 = read_ascii(name3+'.xiN', template = xiN_template)
    B3e = read_ascii(name3+'.xiN.err'+extra, template = xiN_template)
  endif


  plot, findgen(10), /NODATA, xtitle = 'radius', ytitle = 'S3to5', xmargin = [10, 0], ymargin = [4, 0], $ 
        xrange = [0.4, 60], yrange = [1, 200], xstyle = 1, /xlog, ystyle = 1, /ylog

  legend, '!6-19.0 > M!DbJ!N-5log!8h!6 > -20.0!3', box = 0, charsize = labsize, /top

  if name3 ne '' then w = where((A3.r gt 0) and (A3.r lt 110))

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr11) and (A3.r le thr12))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S3(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S3(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w), A3.S3(w), A3e.S3(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr21) and (A3.r le thr22))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S4(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S4(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w)*1.02, A3.S4(w), A3e.S4(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr31) and (A3.r le thr32))
    if name3 ne '' then w2 = where((A3.r ge thr31) and (A3.r le thr322))
  endif

  if name1 ne '' then oplot, A1.r(w2), A1.S5(w2), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w2), A2.S5(w2), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w)*1.04, A3.S5(w), A3e.S5(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  AA = where((A3.r ge S3fitmin) and (A3.r le S3fitmax))
  Sfit, A3.S3[AA], A3e.S3[AA], val, sigma, chisq, QQ
  S33 = val
  print, "S3 fit:", val, sigma, chisq, QQ
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S3 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 32, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S3[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars33 = meanerrorbars

  AA = where((A3.r ge S4fitmin) and (A3.r le S4fitmax))
  Sfit, A3.S4[AA], A3e.S4[AA], val, sigma, chisq, QQ
  print, "S4 fit:", val, sigma, chisq, QQ
  S43 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S4 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 25, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S4[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars43 = meanerrorbars

  AA = where((A3.r ge S5fitmin) and (A3.r le S5fitmax))
  Sfit, A3.S5[AA], A3e.S5[AA], val, sigma, chisq, QQ
  print, "S5 fit:", val, sigma, chisq, QQ
  S53 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S4 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 25, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S5[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars53 = meanerrorbars

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


  name = '2df.200' & mainlabel = "-20.0 to -21.0"
  S3fitmin = 0.7 & S3fitmax = 20
  S4fitmin = 1.2 & S4fitmax = 12
  S5fitmin = 1.2 & S5fitmax = 10
  thr11 = S3fitmin &  thr21 = S4fitmin & thr31 = S5fitmin
  thr12 = S3fitmax & thr22 = S4fitmax & thr32 = S5fitmax & thr322 = S5fitmax
;   thr11 = 0.6 &  thr21 = 0.9 & thr31 = 1.2
;   thr12 = 40.0 & thr22 = 20.0 & thr32 = 12.0 

  name3 = path1+name
  name1 = path2+name+nameext
  name2 = ''

  if name1 ne '' then  begin
    A1 = read_ascii(name1+'.SN', template = SN_template)
    A1e = read_ascii(name1+'.SN.err'+extra, template = SN_template)
  endif
  if name2 ne '' then  begin
    A2 = read_ascii(name2+'.SN', template = SN_template)
    A2e = read_ascii(name2+'.SN.err'+extra, template = SN_template)
  endif
  if name3 ne '' then  begin
    A3 = read_ascii(name3+'.SN', template = SN_template)
    A3e = read_ascii(name3+'.SN.err'+extra, template = SN_template)
  endif

  if name1 ne '' then  begin
    B1 = read_ascii(name1+'.xiN', template = xiN_template)
    B1e = read_ascii(name1+'.xiN.err'+extra, template = xiN_template)
  endif
  if name2 ne '' then  begin
    B2 = read_ascii(name2+'.xiN', template = xiN_template)
    B2e = read_ascii(name2+'.xiN.err'+extra, template = xiN_template)
  endif
  if name3 ne '' then  begin
    B3 = read_ascii(name3+'.xiN', template = xiN_template)
    B3e = read_ascii(name3+'.xiN.err'+extra, template = xiN_template)
  endif


  plot, findgen(10), /NODATA, xtitle = 'radius', ycharsize = 0.000001, xmargin = [0, 10], ymargin = [4, 0], $ 
        xrange = [0.4, 60], yrange = [1, 200], xstyle = 1, /xlog, ystyle = 1, /ylog

  legend, '!6-20.0 > M!DbJ!N-5log!8h!6 > -21.0!3', box = 0, charsize = labsize, /top

  if name3 ne '' then w = where((A3.r gt 0) and (A3.r lt 110))

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr11) and (A3.r le thr12))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S3(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S3(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w), A3.S3(w), A3e.S3(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr21) and (A3.r le thr22))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S4(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S4(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w)*1.02, A3.S4(w), A3e.S4(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr31) and (A3.r le thr32))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S5(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S5(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w)*1.04, A3.S5(w), A3e.S5(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  AA = where((A3.r ge S3fitmin) and (A3.r le S3fitmax))
  Sfit, A3.S3[AA], A3e.S3[AA], val, sigma, chisq, QQ
  print, "S3 fit:", val, sigma, chisq, QQ
  S34 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S3 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 32, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S3[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars34 = meanerrorbars

  AA = where((A3.r ge S4fitmin) and (A3.r le S4fitmax))
  Sfit, A3.S4[AA], A3e.S4[AA], val, sigma, chisq, QQ
  print, "S4 fit:", val, sigma, chisq, QQ
  S44 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S4 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 25, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S4[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars44 = meanerrorbars

  AA = where((A3.r ge S5fitmin) and (A3.r le S5fitmax))
  Sfit, A3.S5[AA], A3e.S5[AA], val, sigma, chisq, QQ
  print, "S5 fit:", val, sigma, chisq, QQ
  S54 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S4 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 25, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S5[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars54 = meanerrorbars


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


  name = '2df.210' & mainlabel = "-20.0 to -21.0"
  S3fitmin = 2.5 & S3fitmax = 30
  S4fitmin = 5 & S4fitmax = 20
  S5fitmin = 7 & S5fitmax = 30
  thr11 = S3fitmin &  thr21 = S4fitmin & thr31 = S5fitmin
  thr12 = S3fitmax & thr22 = S4fitmax & thr32 = S5fitmax & thr322 = S5fitmax
;   thr11 = 2 &  thr21 = 5 & thr31 = 7
;   thr12 = 40.0 & thr22 = 25.0 & thr32 = 30.0 

  name3 = path1+name
  name1 = name3;= path2+name+nameext
  name2 = ''

  if name1 ne '' then  begin
    A1 = read_ascii(name1+'.SN', template = SN_template)
    A1e = read_ascii(name1+'.SN.err'+extra, template = SN_template)
  endif
  if name2 ne '' then  begin
    A2 = read_ascii(name2+'.SN', template = SN_template)
    A2e = read_ascii(name2+'.SN.err'+extra, template = SN_template)
  endif
  if name3 ne '' then  begin
    A3 = read_ascii(name3+'.SN', template = SN_template)
    A3e = read_ascii(name3+'.SN.err'+extra, template = SN_template)
  endif

  if name1 ne '' then  begin
    B1 = read_ascii(name1+'.xiN', template = xiN_template)
    B1e = read_ascii(name1+'.xiN.err'+extra, template = xiN_template)
  endif
  if name2 ne '' then  begin
    B2 = read_ascii(name2+'.xiN', template = xiN_template)
    B2e = read_ascii(name2+'.xiN.err'+extra, template = xiN_template)
  endif
  if name3 ne '' then  begin
    B3 = read_ascii(name3+'.xiN', template = xiN_template)
    B3e = read_ascii(name3+'.xiN.err'+extra, template = xiN_template)
  endif


  plot, findgen(10), /NODATA, xtitle = 'radius', ycharsize = 0.000001, xmargin = [10, 0], ymargin = [4, 0], $ 
        xrange = [0.4, 60], yrange = [1, 200], xstyle = 1, /xlog, ystyle = 1, /ylog

  legend, '!6-21.0 > M!DbJ!N-5log!8h!6 > -22.0!3', box = 0, charsize = labsize, /top

  if name3 ne '' then w = where((A3.r gt 0) and (A3.r lt 110))

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr11) and (A3.r le thr12))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S3(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S3(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w), A3.S3(w), A3e.S3(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  if restrain eq 1 then begin
    if name3 ne '' then w = where((A3.r ge thr21) and (A3.r le thr22))
  endif

  if name1 ne '' then oplot, A1.r(w), A1.S4(w), symsize = siz, thick = tck, linestyle = ls1
  if name2 ne '' then oplot, A2.r(w), A2.S4(w), symsize = siz, thick = tck, linestyle = ls2
  if name3 ne '' then oploterror, A3.r(w)*1.02, A3.S4(w), A3e.S4(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

;   if restrain eq 1 then begin
;     if name3 ne '' then w = where((A3.r ge thr31) and (A3.r le thr32))
;   endif

;   if name1 ne '' then oplot, A1.r(w), A1.S5(w), symsize = siz, thick = tck, linestyle = ls1
;   if name2 ne '' then oplot, A2.r(w), A2.S5(w), symsize = siz, thick = tck, linestyle = ls2
;   if name3 ne '' then oploterror, A3.r(w)*1.04, A3.S5(w), A3e.S5(w)/small, psym = 8, symsize = siz, hatlength = hat, thick = tck

  AA = where((A3.r ge S3fitmin) and (A3.r le S3fitmax))
  Sfit, A3.S3[AA], A3e.S3[AA], val, sigma, chisq, QQ
  print, "S3 fit:", val, sigma, chisq, QQ
  S35 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S3 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 32, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S3[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars35 = meanerrorbars

  AA = where((A3.r ge S4fitmin) and (A3.r le S4fitmax))
  Sfit, A3.S4[AA], A3e.S4[AA], val, sigma, chisq, QQ
  print, "S4 fit:", val, sigma, chisq, QQ
  S45 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S4 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 25, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S4[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars45 = meanerrorbars

  AA = where((A3.r ge S5fitmin) and (A3.r le S5fitmax))
  Sfit, A3.S5[AA], A3e.S5[AA], val, sigma, chisq, QQ
  print, "S5 fit:", val, sigma, chisq, QQ
  S55 = val
  YY = val*findgen(1000)/findgen(1000)
  oplot, LL, YY, linestyle = 0, color = 230
  Sval = strcompress(string(val), /remove_all) & Sval = strmid(Sval, 0, strlen(Sval)-3)
  Ssigma = strcompress(string(sigma), /remove_all) & Ssigma = strmid(Ssigma, 0, 5)
;   outstring =  "S4 = "+Sval+" ("+Ssigma+")"
;   xyouts, 0.5, 25, outstring, charsize = 1.0
  xyouts, numx, Sval+numy*Sval, Sval, charsize = numsiz

  errorbars = A3e.S5[AA]
  meanerrorbars = 0.0
  for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
  meanerrorbars55 = meanerrorbars

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  print
  print, S31, S32, S33, S34, S35
  print, meanerrorbars31, meanerrorbars32, meanerrorbars33, meanerrorbars34, meanerrorbars35
  print
  print, S41, S42, S43, S44, S45
  print, meanerrorbars41, meanerrorbars42, meanerrorbars43, meanerrorbars44, meanerrorbars45
  print
  print, S51, S52, S53, S54, S55
  print, meanerrorbars51, meanerrorbars52, meanerrorbars53, meanerrorbars54, meanerrorbars55
  print


  !p.multi = 0
  if printit eq 1 then begin
    device, /close_file
    set_plot, 'X'
  endif

end


PRO Sfit, Y, Yerr, val, sigma, chisq, QQ

    S = 0.0 & Sy = 0.0              
    for i = 0, n_elements(Y)-1 do begin
      S = S + 1.0/(Yerr[i]^2.0)
      Sy = Sy + Y[i]/(Yerr[i]^2.0)
    endfor

    val = Sy/S
    sigma = sqrt(1.0/S)

    chisq = 0.0
    for i = 0, n_elements(Y)-1 do begin
      chisq = chisq + ((Y[i]-val)^2.0) / (Yerr[i]^2.0)
    endfor
    QQ = igamma((n_elements(Y)-1)/2.0, chisq/2.0)
    chisq = chisq/(n_elements(Y)-1)

END


PRO gfunct, X, A, F, pder
  F = A[0] * X^A[1]
  IF N_PARAMS() GE 4 THEN $    
    pder = [[X^A[1]], [alog(X)*F]]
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
;       FITEXY
; PURPOSE:
;       Best straight-line fit to data with errors in both coordinates
; EXPLANATION:
;       Linear Least-squares approximation in one-dimension (y = a + b*x),
;               when both x and y data have errors
;
; CALLING EXAMPLE:
;       FITEXY, x, y, A, B, X_SIG= , Y_SIG= , [sigma_A_B, chi_sq, q, TOL=]
;
; INPUTS:
;       x = array of values for independent variable.
;       y = array of data values assumed to be linearly dependent on x.
;
; REQUIRED INPUT KEYWORDS:
;       X_SIGMA = scalar or array specifying the standard deviation of x data.
;       Y_SIGMA = scalar or array specifying the standard deviation of y data.
;
; OPTIONAL INPUT KEYWORD:
;       TOLERANCE = desired accuracy of minimum & zero location, default=1.e-3.
;
; OUTPUTS:
;       A_intercept = constant parameter result of linear fit,
;       B_slope = slope parameter, so that:
;                       ( A_intercept + B_slope * x ) approximates the y data.
; OPTIONAL OUTPUT:
;       sigma_A_B = two element array giving standard deviation of 
;                A_intercept and B_slope parameters, respectively.
;                The standard deviations are not meaningful if (i) the
;                fit is poor (see parameter q), or (ii) b is so large that
;                the data are consistent with a vertical (infinite b) line.
;                If the data are consistent with *all* values of b, then
;                sigma_A_B = [1e33,e33]  
;       chi_sq = resulting minimum Chi-Square of Linear fit, scalar
;       q - chi-sq probability, scalar (0-1) giving the probability that
;              a correct model would give a value equal or larger than the
;              observed chi squared.   A small value of q indicates a poor
;              fit, perhaps because the errors are underestimated.
;
; COMMON:
;       common fitexy, communicates the data for computation of chi-square.
;
; PROCEDURE CALLS:
;       CHISQ_FITEXY()            ;Included in this file
;       MINF_BRACKET, MINF_PARABOLIC, ZBRENT    ;In IDL Astronomy Library 
;       MOMENT(), CHISQR_PDF()     ;In standard IDL distribution
;
; PROCEDURE:
;       From "Numerical Recipes" column by Press and Teukolsky: 
;       in "Computer in Physics",  May, 1992 Vol.6 No.3
;       Also see the 2nd edition of the book "Numerical Recipes" by Press et al.
; MODIFICATION HISTORY:
;       Written, Frank Varosi NASA/GSFC  September 1992.
;       Now returns q rather than 1-q   W. Landsman  December 1992
;       Converted to IDL V5.0   W. Landsman   September 1997
;       Use CHISQR_PDF, MOMENT instead of STDEV,CHI_SQR1 W. Landsman April 1998
;       Fixed typo for initial guess of slope, this error was nearly
;             always insignificant          W. Landsman   March 2000
;-
function chisq_fitexy, B_angle
;
; NAME:
;       chisq_fitexy
; PURPOSE:
;       Function minimized by fitexy  (computes chi-square of linear fit).
;       It is called by minimization procedures during execution of fitexy.
; CALLING SEQUENCE:
;               chisq = chisq_fitexy( B_angle )
; INPUTS:
;       B_angle = arc-tangent of B_slope of linear fit.
; OUTPUTS:
;       Result of function = chi_square - offs  (offs is in COMMON).
; COMMON:
;       common fitexy, communicates the data from pro fitexy.
; PROCEDURE:
;       From "Numerical Recipes" column: Computer in Physics Vol.6 No.3
; MODIFICATION HISTORY:
;       Written, Frank Varosi NASA/GSFC 1992.

  common fitexy, xx, yy, sigx, sigy, ww, Ai, offs

        B_slope = tan( B_angle )
        ww = 1/( ( (B_slope * sigx)^2 + sigy^2 ) > 1.e-30 )
        if N_elements( ww ) EQ 1 then sumw = ww * N_elements( xx ) $
                                 else sumw = total( ww )
        y_Bx = yy - B_slope * xx
        Ai = total( ww * y_Bx )/sumw

return, total( ww * (y_Bx - Ai)^2 ) - offs
end
;-------------------------------------------------------------------------------
pro fitexy, x, y, A_intercept, B_slope, sigma_A_B, chi_sq, q, TOLERANCE=Tol, $
                                        X_SIGMA=x_sigma, Y_SIGMA=y_sigma
  common fitexy, xx, yy, sigx, sigy, ww, Ai, offs

  if N_params() LT 4 then begin
     print,'Syntax -  fitexy, x, y, A, B, X_SIG=sigx, Y_SIG=sigy,' 
     print,'                  [sigma_A_B, chi_sq, q, TOLERANCE = ]'
     return
  endif
        dummy = moment(x,sdev=stdevx) & dummy = moment(y,sdev=stdevy)
        scale =  stdevx/stdevy       ;Updated 14-Mar-2000
        xx = x
        yy = y * scale
        sigx = x_sigma
        sigy = y_sigma * scale

;Compute first guess for B_slope using standard 1-D Linear Least-squares fit,
; where the non-linear term involving errors in x are ignored.
; (note that Tx is a transform to reduce roundoff errors)

        ww = sigx^2 + sigy^2
        if N_elements( ww ) EQ 1 then sumw = ww * N_elements( xx ) $
                                 else sumw = total( ww )
        Sx = total( xx * ww )
        Tx = x - Sx/sumw
        B = total( ww * yy * Tx ) / total( ww * Tx^2 )

;Find the minimum chi-sq while including the non-linear term (B * sigx)^2
; involving variance in x data (computed by function chisq_fitexy):
; using minf_bracket (=MNBRAK) and minf_parabolic (=BRENT)
        offs = 0
        ang = [ 0, atan( B ), 1.571 ]
        chi = fltarr( 3 )
        for j=0,2 do chi[j] = chisq_fitexy( ang[j] )    ;this is for later...

        if N_elements( Tol ) NE 1 then Tol=1.e-3
        a0 = ang[0]
        a1 = ang[1]
        minf_bracket, a0,a1,a2, c0,c1,c2, FUNC="chisq_fitexy"
        minf_parabolic, a0,a1,a2, Bang, chi_sq, FUNC="chisq_fitexy", TOL=Tol

        if N_params() EQ 7 then q = 1 - chisqr_pdf( chi_sq, N_elements(x) - 2 )
        A_intercept = Ai        ;computed in function chisq_fitexy
        ang = [a0,a1,a2,ang]
        chi = [c0,c1,c2,chi]

;Now compute the variances of estimated parameters,
; by finding roots of ( (chi_sq + 1) - chisq_fitexy ).
;Note: ww, Ai are computed in function chisq_fitexy.

        offs = chi_sq + 1
        wc = where( chi GT offs, nc )

        if (nc GT 0) then begin

                angw = [ang[wc]]
                d1 = abs( angw - Bang ) MOD !PI
                d2 = !PI - d1
                wa = where( angw LT Bang, na )

                if (na GT 0) then begin
                        d = d1[wa]
                        d1[wa] = d2[wa]
                        d2[wa] = d
                   endif

                Bmax = zbrent( Bang,Bang+max(d1),F="chisq_fitexy",T=Tol ) -Bang
                Amax = Ai - A_intercept
                Bmin = zbrent( Bang,Bang-min(d2),F="chisq_fitexy",T=Tol ) -Bang
                Amin = Ai - A_intercept

                if N_elements( ww ) EQ 1 then r2 = 2/( ww * N_elements( x ) ) $
                                         else r2 = 2/total( ww )

                sigma_A_B = [ Amin^2 + Amax^2 + r2 , Bmin^2 + Bmax^2 ]
                sigma_A_B = sqrt( sigma_A_B/2 ) / (scale*[1,cos(Bang)^2])

          endif else sigma_A_B = [1.e33,1.e33]

;Finally, transform parameters back to orignal units.

        A_intercept = A_intercept/scale
        B_slope = tan( Bang )/scale
return
end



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
