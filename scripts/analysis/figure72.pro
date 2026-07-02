pro figure72

;%%BoundingBox: 5 235 580 780

  printit = 1
  errors = 1
  restrain = 1
  thr1 = 0.8 & thr2 = 0.75
  plotfit = 1

  loadct, 39
; device, true_color = 24 

  restore, 'SN_template.dat'
  restore, 'xiN_template.dat'
  restore, 'vpf_template.dat'
  restore, 'cic_template.dat'
  restore, 'cf2df_template.dat'

  LL = findgen(10000)/10
  coeff = (4.0/3.0)*!PI

  xmax = 30 & ymin = 0.5001 & ymax = 2.1
  siz = 0.8 & space = 0.9
  siz2 = 1.0 & csiz = 2.5
  hat = 0
  tck = 1 & tck2 = 2
  ls1 = 0 & ls3 = 5 &  ls5 = 2 &  ls7 = 4
  ls2 = 0 & ls4 = 5 &  ls6 = 4 &  ls8 = 2

  !p.multi = [0, 2, 4]

  small = 1000000000.0
  if errors eq 1 then begin 
    small = 100000000000.0 & hat = 5
  endif
  if (printit eq 1) then hat = 100

  if printit eq 1 then begin
    set_plot, 'PS'
;     device, color = 1, filename = 'figure7_error_fit.ps', xsize = 26, ysize = 18,  yoffset = 27,  xoffset = 2, LANDSCAPE = 1
    device, color = 1, filename = 'figure7_error_fit.ps', xsize = 20, ysize = 17,  yoffset = 10.0,  xoffset = 1, /portrait
  endif

  if printit ne 1 then window, 0, xsize =700, ysize = 1000 

  name1 = '' & name2 = '' & name3 = '' & name4 = ''
  name5 = '' & name6 = '' & name7 = '' & name8 = '' & name9 = ''

  name1 = '2dfnewmags2/2df.170'
  name3 = '2dfnewmags2/2df.180' 
  name5 = '2dfnewmags2/2df.190'
  name7 = '2dfnewmags2/2df.200' 
  name9 = '2dfnewmags2/2df.210'

  name2 = '2dfnewmags3/2df.170.C'
  name4 = '2dfnewmags3/2df.180.C' 
  name6 = '2dfnewmags3/2df.190.C'
  name8 = '2dfnewmags3/2df.200.C' 

;   name1 = '2df2/2df.170'
;   name3 = '2df2/2df.180' 
;   name5 = '2df2/2df.190'
;   name7 = '2df2/2df.200' 

;   name2 = '2df2/2df.170.C'
;   name4 = '2df2/2df.180.C'
;   name6 = '2df2/2df.190.C'
;   name8 = '2df2/2df.200.C'

  extra = 'HV'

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
  if name4 ne '' then  begin
    A4 = read_ascii(name4+'.SN', template = SN_template)
    A4e = read_ascii(name4+'.SN.err'+extra, template = SN_template)
  endif
  if name5 ne '' then  begin
    A5 = read_ascii(name5+'.SN', template = SN_template)
    A5e = read_ascii(name5+'.SN.err'+extra, template = SN_template)
  endif
  if name6 ne '' then  begin
    A6 = read_ascii(name6+'.SN', template = SN_template)
    A6e = read_ascii(name6+'.SN.err'+extra, template = SN_template)
  endif
  if name7 ne '' then  begin
    A7 = read_ascii(name7+'.SN', template = SN_template)
    A7e = read_ascii(name7+'.SN.err'+extra, template = SN_template)
  endif
  if name8 ne '' then  begin
    A8 = read_ascii(name8+'.SN', template = SN_template)
    A8e = read_ascii(name8+'.SN.err'+extra, template = SN_template)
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
  if name4 ne '' then  begin
    B4 = read_ascii(name4+'.xiN', template = xiN_template)
    B4e = read_ascii(name4+'.xiN.err'+extra, template = xiN_template)
  endif
  if name5 ne '' then  begin
    B5 = read_ascii(name5+'.xiN', template = xiN_template)
    B5e = read_ascii(name5+'.xiN.err'+extra, template = xiN_template)
  endif
  if name6 ne '' then  begin
    B6 = read_ascii(name6+'.xiN', template = xiN_template)
    B6e = read_ascii(name6+'.xiN.err'+extra, template = xiN_template)
  endif
  if name7 ne '' then  begin
    B7 = read_ascii(name7+'.xiN', template = xiN_template)
    B7e = read_ascii(name7+'.xiN.err'+extra, template = xiN_template)
  endif
  if name8 ne '' then  begin
    B8 = read_ascii(name8+'.xiN', template = xiN_template)
    B8e = read_ascii(name8+'.xiN.err'+extra, template = xiN_template)
  endif
  if name9 ne '' then  begin
    B9 = read_ascii(name9+'.xiN', template = xiN_template)
    B9e = read_ascii(name9+'.xiN.err'+extra, template = xiN_template)
  endif

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

    plot, findgen(10), /NODATA, ytitle = 'bias', xmargin = [10, 0], ymargin = [0, 0], xcharsize = 0.000001, ycharsize = csiz, $ 
          xrange = [0.4, xmax], yrange = [ymin, ymax], xstyle = 1, /xlog, ystyle = 1;, /ylog

    legend, ['b!Dr!N = (!4n!3!D2!N/!4n!3!D2*!N)!U1/2!N', 'b!Dr!N = (!4n!3!D3!N/!4n!3!D3*!N)!U1/3!N', 'b!Dr!N = (!4n!3!D4!N/!4n!3!D4*!N)!U1/4!N', 'b!Dr!N = (!4n!3!D5!N/!4n!3!D5*!N)!U1/5!N'], $
            linestyle = [ls1, ls3, ls5, ls7], box = 0, charsize = siz, spacing = space, /top_legend, /left_legend;, /right


    relbias2 = (B1.xi2/B5.xi2)^(1./2.)
    errbias2 = (1./2.)*relbias2*sqrt( (B1e.xi2/B1.xi2)^2 + (B5e.xi2/B5.xi2)^2 )
    relbias3 = (B1.xi3/B5.xi3)^(1./3.)
    errbias3 = (1./3.)*relbias3*sqrt( (B1e.xi3/B1.xi3)^2 + (B5e.xi3/B5.xi3)^2 )
    relbias4 = (B1.xi4/B5.xi4)^(1./4.)
    errbias4 = (1./4.)*relbias4*sqrt( (B1e.xi4/B1.xi4)^2 + (B5e.xi4/B5.xi4)^2 )
    relbias5 = (B1.xi5/B5.xi5)^(1./5.)
    errbias5 = (1./5.)*relbias5*sqrt( (B1e.xi5/B1.xi5)^2 + (B5e.xi5/B5.xi5)^2 )

    AA = where((B1.r ge 0.5) and (B1.r le 12.0))
    Sfit, relbias2[AA], errbias2[AA], val, sigma, chisq, QQ
    print, "bias fit1:", val, sigma, chisq, QQ
    YY = val*findgen(1000)/findgen(1000)
    if plotfit eq 1 then oplot, LL, YY, linestyle = 0, color = 230

    errorbars = errbias2[AA]
    meanerrorbars = 0.0
    for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
    print, meanerrorbars

    w = where(B1.r ge 0 and B1.r le 20)
    oploterror, B1.r(AA), relbias2(AA), errbias2(AA), hatlength = hat, thick = tck2, linestyle = ls1
;     w = where(B1.r gt 0 and B1.r lt 20)
;     oploterror, B1.r(w), relbias3(w), errbias3(w)*0, hatlength = hat*0, thick = tck, linestyle = ls3
;     w = where(B1.r gt 12) & errbias4(w) = 0.
;     w = where(B2.r gt 0 and B2.r lt 12)
;     oploterror, B1.r(w)*1.02, relbias4(w), errbias4(w), hatlength = hat, thick = tck, linestyle = ls5
;     w = where(B1.r gt 10) & errbias5(w) = 0.
;     oploterror, B1.r, relbias5, errbias5*0, hatlength = hat*0, thick = tck, linestyle = ls7
  




    plot, findgen(10), /NODATA, xmargin = [0, 10], ymargin = [0, 0], xcharsize = 0.000001, ycharsize = 0.000001, $ 
          xrange = [0.4, xmax], yrange = [ymin, ymax], xstyle = 1, /xlog, ystyle = 1;, /ylog

    legend, '!6-17.0 > M!DbJ!N-5log!8h!6 > -18.0!3', box = 0, charsize = siz2, /right


    relbias2 = (B2.xi2/B6.xi2)^(1./2.)
    errbias2 = (1./2.)*relbias2*sqrt( (B2e.xi2/B2.xi2)^2 + (B6e.xi2/B6.xi2)^2 )
    relbias3 = (B2.xi3/B6.xi3)^(1./3.)
    errbias3 = (1./3.)*relbias3*sqrt( (B2e.xi3/B2.xi3)^2 + (B6e.xi3/B6.xi3)^2 )
    relbias4 = (B2.xi4/B6.xi4)^(1./4.)
    errbias4 = (1./4.)*relbias4*sqrt( (B2e.xi4/B2.xi4)^2 + (B6e.xi4/B6.xi4)^2 )
    relbias5 = (B2.xi5/B6.xi5)^(1./5.)
    errbias5 = (1./5.)*relbias5*sqrt( (B2e.xi5/B2.xi5)^2 + (B6e.xi5/B6.xi5)^2 )

;     AA = where((B2.r ge 0.5) and (B2.r le 10.0))
;     Sfit, relbias2[AA], errbias2[AA], val, sigma, chisq, QQ
;     print, "bias fit2:", val, sigma, chisq, QQ
;     YY = val*findgen(1000)/findgen(1000)
    if plotfit eq 1 then oplot, LL, YY, linestyle = 0, color = 230

    w = where(B2.r ge 0 and B2.r le 20)
    oploterror, B2.r(w), relbias2(w), errbias2(w), hatlength = hat, thick = tck2, linestyle = ls1
;     w = where(B2.r gt 0 and B2.r lt 20)
;     oploterror, B2.r(w), relbias3(w), errbias3(w)*0, hatlength = hat*0, thick = tck, linestyle = ls3
;     w = where(B2.r gt 0 and B2.r lt 12)
;     oploterror, B2.r(w)*1.02, relbias4(w), errbias4(w), hatlength = hat, thick = tck, linestyle = ls5
;     w = where(B2.r gt 0 and B2.r lt 100)
;     oploterror, B2.r(w), relbias5(w), errbias5(w)*0, hatlength = hat*0, thick = tck, linestyle = ls7
  


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


    plot, findgen(10), /NODATA, ytitle = 'bias', xmargin = [10, 0], ymargin = [0, 0], xcharsize = 0.000001, ycharsize = csiz, $ 
          xrange = [0.4, xmax], yrange = [ymin, ymax], xstyle = 1, /xlog, ystyle = 1;, /ylog



    relbias2 = (B3.xi2/B5.xi2)^(1./2.)
    errbias2 = (1./2.)*relbias2*sqrt( (B3e.xi2/B3.xi2)^2 + (B5e.xi2/B5.xi2)^2 )
    relbias3 = (B3.xi3/B5.xi3)^(1./3.)
    errbias3 = (1./3.)*relbias3*sqrt( (B3e.xi3/B3.xi3)^2 + (B5e.xi3/B5.xi3)^2 )
    relbias4 = (B3.xi4/B5.xi4)^(1./4.)
    errbias4 = (1./4.)*relbias4*sqrt( (B3e.xi4/B3.xi4)^2 + (B5e.xi4/B5.xi4)^2 )
    relbias5 = (B3.xi5/B5.xi5)^(1./5.)
    errbias5 = (1./5.)*relbias5*sqrt( (B3e.xi5/B3.xi5)^2 + (B5e.xi5/B5.xi5)^2 )

    AA = where((B3.r ge 0.5) and (B3.r le 12.0))
    Sfit, relbias2[AA], errbias2[AA], val, sigma, chisq, QQ
    print, "bias fit1:", val, sigma, chisq, QQ
    YY = val*findgen(1000)/findgen(1000)
    if plotfit eq 1 then oplot, LL, YY, linestyle = 0, color = 230

    errorbars = errbias2[AA]
    meanerrorbars = 0.0
    for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
    print, meanerrorbars


    w = where(B3.r ge 0 and B3.r le 22)
    oploterror, B3.r(AA), relbias2(AA), errbias2(AA), hatlength = hat, thick = tck2, linestyle = ls1
;     w = where(B3.r gt 0 and B3.r lt 100)
;     oploterror, B3.r(w), relbias3(w), errbias3(w)*0, hatlength = hat*0, thick = tck, linestyle = ls3
;     oploterror, B3.r*1.02, relbias4, errbias4, hatlength = hat, thick = tck, linestyle = ls5
;     w = where(B1.r gt 15) & errbias5(w) = 0.
;     w = where(B3.r gt 0.7 and B3.r lt 12)
;     oploterror, B3.r(w), relbias5(w), errbias5(w)*0, hatlength = hat*0, thick = tck, linestyle = ls7
  



    plot, findgen(10), /NODATA, xmargin = [0, 10], ymargin = [0, 0], xcharsize = 0.000001, ycharsize = 0.000001, $ 
          xrange = [0.4, xmax], yrange = [ymin, ymax], xstyle = 1, /xlog, ystyle = 1;, /ylog

    legend, '!6-18.0 > M!DbJ!N-5log!8h!6 > -19.0!3', box = 0, charsize = siz2, /right


    relbias2 = (B4.xi2/B6.xi2)^(1./2.)
    errbias2 = (1./2.)*relbias2*sqrt( (B4e.xi2/B4.xi2)^2 + (B6e.xi2/B6.xi2)^2 )
    relbias3 = (B4.xi3/B6.xi3)^(1./3.)
    errbias3 = (1./3.)*relbias3*sqrt( (B4e.xi3/B4.xi3)^2 + (B6e.xi3/B6.xi3)^2 )
    relbias4 = (B4.xi4/B6.xi4)^(1./4.)
    errbias4 = (1./4.)*relbias4*sqrt( (B4e.xi4/B4.xi4)^2 + (B6e.xi4/B6.xi4)^2 )
    relbias5 = (B4.xi5/B6.xi5)^(1./5.)
    errbias5 = (1./5.)*relbias5*sqrt( (B4e.xi5/B4.xi5)^2 + (B6e.xi5/B6.xi5)^2 )


;     AA = where((B4.r ge 0.5) and (B4.r le 10.0))
;     Sfit, relbias2[AA], errbias2[AA], val, sigma, chisq, QQ
;     print, "bias fit2:", val, sigma, chisq, QQ
;     YY = val*findgen(1000)/findgen(1000)
    if plotfit eq 1 then oplot, LL, YY, linestyle = 0, color = 230


    w = where(B4.r ge 0 and B4.r le 22)
    oploterror, B4.r(w), relbias2(w), errbias2(w), hatlength = hat, thick = tck2, linestyle = ls1
;     w = where(B4.r gt 0 and B4.r lt 22)
;     oploterror, B4.r(w), relbias3(w), errbias3(w)*0, hatlength = hat*0, thick = tck, linestyle = ls3
;     oploterror, B4.r*1.02, relbias4, errbias4, hatlength = hat, thick = tck, linestyle = ls5
;     w = where(B4.r gt 0.7 and B4.r lt 22)
;     oploterror, B4.r(w), relbias5(w), errbias5(w)*0, hatlength = hat*0, thick = tck, linestyle = ls7
  


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

    relbias2 = (B5.xi2/B5.xi2)^(1./2.)
    errbias2 = (1./2.)*relbias2*sqrt( (B5e.xi2/B5.xi2)^2 + (B5e.xi2/B5.xi2)^2 )
    AA = where((B5.r ge 0.5) and (B5.r le 10.0))
    Sfit, relbias2[AA], errbias2[AA], val, sigma, chisq, QQ
    print, "bias fit:", val, sigma, chisq, QQ
    YY = val*findgen(1000)/findgen(1000)

    errorbars = errbias2[AA]
    meanerrorbars = 0.0
    for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
    print, meanerrorbars

;     relbias2 = (B6.xi2/B6.xi2)^(1./2.)
;     errbias2 = (1./2.)*relbias2*sqrt( (B6e.xi2/B6.xi2)^2 + (B6e.xi2/B6.xi2)^2 )
;     AA = where((B6.r ge 0.5) and (B6.r le 10.0))
;     Sfit, relbias2[AA], errbias2[AA], val, sigma, chisq, QQ
;     print, "bias fit:", val, sigma, chisq, QQ
;     YY = val*findgen(1000)/findgen(1000)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


    plot, findgen(10), /NODATA, xtitle = 'radius', ytitle = 'bias', xmargin = [10, 0], ymargin = [0, 0], ycharsize = csiz, xcharsize =  0.000001, $ 
          xrange = [0.4, xmax], yrange = [ymin, ymax], xstyle = 1, /xlog, ystyle = 1;, /ylog


    relbias2 = (B7.xi2/B5.xi2)^(1./2.)
    errbias2 = (1./2.)*relbias2*sqrt( (B7e.xi2/B7.xi2)^2 + (B5e.xi2/B5.xi2)^2 )
    relbias3 = (B7.xi3/B5.xi3)^(1./3.)
    errbias3 = (1./3.)*relbias3*sqrt( (B7e.xi3/B7.xi3)^2 + (B5e.xi3/B5.xi3)^2 )
    relbias4 = (B7.xi4/B5.xi4)^(1./4.)
    errbias4 = (1./4.)*relbias4*sqrt( (B7e.xi4/B7.xi4)^2 + (B5e.xi4/B5.xi4)^2 )
    relbias5 = (B7.xi5/B5.xi5)^(1./5.)
    errbias5 = (1./5.)*relbias5*sqrt( (B7e.xi5/B7.xi5)^2 + (B5e.xi5/B5.xi5)^2 )

    AA = where((B7.r ge 0.6) and (B7.r le 12.0))
    Sfit, relbias2[AA], errbias2[AA], val, sigma, chisq, QQ
    print, "bias fit1:", val, sigma, chisq, QQ
    YY = val*findgen(1000)/findgen(1000)
    if plotfit eq 1 then oplot, LL, YY, linestyle = 0, color = 230

    errorbars = errbias2[AA]
    meanerrorbars = 0.0
    for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
    print, meanerrorbars


    w = where(B7.r ge 0 and B7.r le 30)
    oploterror, B7.r(AA), relbias2(AA), errbias2(AA), hatlength = hat, thick = tck2, linestyle = ls1
;     w = where(B7.r gt 0.5 and B7.r lt 30)
;     oploterror, B7.r(w), relbias3(w), errbias3(w)*0, hatlength = hat*0, thick = tck, linestyle = ls3
;     w = where(B7.r gt 0.7 and B7.r lt 25)
;     oploterror, B7.r(w)*1.02, relbias4(w), errbias4(w), hatlength = hat, thick = tck, linestyle = ls5
;     w = where(B7.r gt 1.2 and B7.r lt 12)
;     oploterror, B7.r(w), relbias5(w), errbias5(w)*0, hatlength = hat*0, thick = tck, linestyle = ls7
  



    plot, findgen(10), /NODATA, xtitle = 'radius', xmargin = [0, 10], ymargin = [0, 0], ycharsize = 0.000001, xcharsize = 0.000001, $ 
          xrange = [0.4, xmax], yrange = [ymin, ymax], xstyle = 1, /xlog, ystyle = 1;, /ylog

    legend, '!6-20.0 > M!DbJ!N-5log!8h!6 > -21.0!3', box = 0, charsize = siz2, /right


    relbias2 = (B8.xi2/B6.xi2)^(1./2.)
    errbias2 = (1./2.)*relbias2*sqrt( (B8e.xi2/B8.xi2)^2 + (B6e.xi2/B6.xi2)^2 )
    relbias3 = (B8.xi3/B6.xi3)^(1./3.)
    errbias3 = (1./3.)*relbias3*sqrt( (B8e.xi3/B8.xi3)^2 + (B6e.xi3/B6.xi3)^2 )
    relbias4 = (B8.xi4/B6.xi4)^(1./4.)
    errbias4 = (1./4.)*relbias4*sqrt( (B8e.xi4/B8.xi4)^2 + (B6e.xi4/B6.xi4)^2 )
    relbias5 = (B8.xi5/B6.xi5)^(1./5.)
    errbias5 = (1./5.)*relbias5*sqrt( (B8e.xi5/B8.xi5)^2 + (B6e.xi5/B6.xi5)^2 )

;     AA = where((B8.r ge 0.5) and (B8.r le 10.0))
;     Sfit, relbias2[AA], errbias2[AA], val, sigma, chisq, QQ
;     print, "bias fit2:", val, sigma, chisq, QQ
;     YY = val*findgen(1000)/findgen(1000)
    if plotfit eq 1 then oplot, LL, YY, linestyle = 0, color = 230

    w = where(B8.r ge 0 and B8.r le 30)
    oploterror, B8.r(w), relbias2(w), errbias2(w), hatlength = hat, thick = tck2, linestyle = ls1
;     w = where(B8.r ge 0.5 and B8.r lt 30)
;     oploterror, B8.r(w), relbias3(w), errbias3(w)*0, hatlengeh = hat*0, thick = tck, linestyle = ls3
;     w = where(B8.r ge 0.8 and B8.r lt 25)
;     oploterror, B8.r(w)*1.02, relbias4(w), errbias4(w), hatlengeh = hat, thick = tck, linestyle = ls5
;     w = where(B8.r ge 1.2 and B8.r lt 15)
;     oploterror, B8.r(w), relbias5(w), errbias5(w)*0, hatlengeh = hat*0, thick = tck, linestyle = ls7
  

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

    ymax = 2.3

    plot, findgen(10), /NODATA, xtitle = 'radius', ytitle = 'bias', xmargin = [10, 0], ymargin = [0, 0], ycharsize = csiz, xcharsize = csiz, $ 
          xrange = [0.4, xmax], yrange = [ymin, ymax], xstyle = 1, /xlog, ystyle = 1;, /ylog

    legend, 'full catalogue', box = 0, charsize = siz2*1.2, /bottom

    relbias2 = (B9.xi2/B5.xi2)^(1./2.)
    errbias2 = (1./2.)*relbias2*sqrt( (B9e.xi2/B9.xi2)^2 + (B5e.xi2/B5.xi2)^2 )
    relbias3 = (B9.xi3/B5.xi3)^(1./3.)
    errbias3 = (1./3.)*relbias3*sqrt( (B9e.xi3/B9.xi3)^2 + (B5e.xi3/B5.xi3)^2 )
    relbias4 = (B9.xi4/B5.xi4)^(1./4.)
    errbias4 = (1./4.)*relbias4*sqrt( (B9e.xi4/B9.xi4)^2 + (B5e.xi4/B5.xi4)^2 )
    relbias5 = (B9.xi5/B5.xi5)^(1./5.)
    errbias5 = (1./5.)*relbias5*sqrt( (B9e.xi5/B9.xi5)^2 + (B5e.xi5/B5.xi5)^2 )

    AA = where((B9.r ge 0.8) and (B9.r le 8.0))
    Sfit, relbias2[AA], errbias2[AA], val, sigma, chisq, QQ
    print, "bias fit1:", val, sigma, chisq, QQ
    YY = val*findgen(1000)/findgen(1000)
    if plotfit eq 1 then oplot, LL, YY, linestyle = 0, color = 230

    errorbars = errbias2[AA]
    meanerrorbars = 0.0
    for i = 0, n_elements(errorbars)-1 do meanerrorbars = meanerrorbars+errorbars[i]/n_elements(errorbars)
    print, meanerrorbars


    w = where(B9.r ge 0.7 and B9.r le 30)
    oploterror, B9.r(AA), relbias2(AA), errbias2(AA), hatlength = hat, thick = tck2, linestyle = ls1
;     w = where(B9.r gt 2 and B9.r lt 30)
;     oploterror, B9.r(w)*1.02, relbias3(w), errbias3(w), hatlength = hat, thick = tck, linestyle = ls3
;     w = where(B9.r gt 0.7 and B9.r lt 25)
;     oploterror, B9.r(w)*1.02, relbias4(w), errbias4(w), hatlength = hat, thick = tck, linestyle = ls5
;     w = where(B9.r gt 1.2 and B9.r lt 12)
;     oploterror, B9.r(w), relbias5(w), errbias5(w)*0, hatlength = hat*0, thick = tck, linestyle = ls7
  



    plot, findgen(10), /NODATA, xtitle = 'radius', xmargin = [0, 10], ymargin = [0, 0], ycharsize = 0.000001, xcharsize = csiz, $ 
          xrange = [0.4, xmax], yrange = [ymin, ymax], xstyle = 1, /xlog, ystyle = 1;, /ylog

    legend, '!6-21.0 > M!DbJ!N-5log!8h!6 > -22.0!3', box = 0, charsize = siz2, /right

    legend, 'superclusters removed', box = 0, charsize = siz2*1.2, /bottom;/top_legend, /left_legend

    relbias2 = (B9.xi2/B6.xi2)^(1./2.)
    errbias2 = (1./2.)*relbias2*sqrt( (B9e.xi2/B9.xi2)^2 + (B6e.xi2/B6.xi2)^2 )
    relbias3 = (B9.xi3/B6.xi3)^(1./3.)
    errbias3 = (1./3.)*relbias3*sqrt( (B9e.xi3/B9.xi3)^2 + (B6e.xi3/B6.xi3)^2 )
    relbias4 = (B9.xi4/B6.xi4)^(1./4.)
    errbias4 = (1./4.)*relbias4*sqrt( (B9e.xi4/B9.xi4)^2 + (B6e.xi4/B6.xi4)^2 )
    relbias5 = (B9.xi5/B6.xi5)^(1./5.)
    errbias5 = (1./5.)*relbias5*sqrt( (B9e.xi5/B9.xi5)^2 + (B6e.xi5/B6.xi5)^2 )

;     AA = where((B9.r ge 0.5) and (B9.r le 10.0))
;     Sfit, relbias2[AA], errbias2[AA], val, sigma, chisq, QQ
;     print, "bias fit2:", val, sigma, chisq, QQ
;     YY = val*findgen(1000)/findgen(1000)
    if plotfit eq 1 then oplot, LL, YY, linestyle = 0, color = 230


    w = where(B9.r ge 0.7 and B9.r le 30)
    oploterror, B9.r(w), relbias2(w), errbias2(w), hatlength = hat, thick = tck2, linestyle = ls1
;     w = where(B9.r gt 2 and B9.r lt 30)
;     oploterror, B9.r(w), relbias3(w), errbias3(w), hatlength = hat, thick = tck, linestyle = ls3
;     w = where(B9.r gt 0.8 and B9.r lt 25)
;     oploterror, B9.r(w)*1.02, relbias4(w), errbias4(w), hatlength = hat, thick = tck, linestyle = ls5
;     w = where(B9.r gt 1.2 and B9.r lt 15)
;     oploterror, B9.r(w), relbias5(w), errbias5(w)*0, hatlength = hat*0, thick = tck, linestyle = ls7
  


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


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
