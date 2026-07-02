pro plotPN2

  printit = 0
  whatpower = 0.0;1.0;4.0/3.0
  print, whatpower

  if printit eq 1 then begin
    set_plot, 'PS'
    device, color = 1, filename = 'figure3??.ps', xsize = 20, ysize = 18,  yoffset = 6.0,  xoffset = 0.7, /portrait
;     device, color = 1, filename = 'all_HV.ps', xsize = 26, ysize = 20,  yoffset = 27.0,  xoffset = 1.0, LANDSCAPE = 1
  endif
  if printit ne 1 then window, 0, xsize = 900, ysize = 900 

  loadct, 0
  restore, 'SN_template.dat'
  restore, 'vpf_template.dat'
  close, 1

  tck = 3
  siz = 1.8
  if printit eq 1 then hat = 120 else hat = 2
  col1 = 230 & col2 = 60 & col3 = 190 & col4 = 0 & col5 = 255
  if printit eq 1 then col0 = col4 else col0 = col5

  N = findgen(200)

  variance2dfFULL = 0.699897
  variance2dfCUT = 0.532276

  meandensity = 0.007115
  sphereradius = 10.079723
  spherevolume = (4.0/3.0)*!PI*(sphereradius^3)
  meaninside = meandensity*spherevolume

  delta = (N-meaninside)/meaninside


  which = '190'
  A = './2dfnewmags2/2df.'+which+'.PN'
  B = './2dfnewmags3/2df.'+which+'.C.PN'

  bin =  13

  OpenR, 1, A
  arr = fltarr(202, 24) 
  readF, 1, arr 
  PNA = arr(2:201, bin)
  close, 1

  OpenR, 1, A+'.err'
  arr = fltarr(202, 24) 
  readF, 1, arr 
  PNAe = arr(2:201, bin)
  close, 1

  OpenR, 1, B
  arr = fltarr(202, 20) 
  readF, 1, arr 
  PNB = arr(2:201, bin)
  close, 1

  OpenR, 1, B+'.err'
  arr = fltarr(202, 20) 
  readF, 1, arr 
  PNBe = arr(2:201, bin)
  close, 1

  
 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; read and calculate HV variance mean
  varianceHV = fltarr(22)
  B = read_ascii('./hubble/mock1_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[0] = B.xi2[13]
  B = read_ascii('./hubble/mock2_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[1] = B.xi2[13]
  B = read_ascii('./hubble/mock3_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[2] = B.xi2[13]
  B = read_ascii('./hubble/mock4_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[3] = B.xi2[13]
  B = read_ascii('./hubble/mock5_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[4] = B.xi2[13]
  B = read_ascii('./hubble/mock6_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[5] = B.xi2[13]
  B = read_ascii('./hubble/mock6_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[6] = B.xi2[13]
  B = read_ascii('./hubble/mock8_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[7] = B.xi2[13]
  B = read_ascii('./hubble/mock9_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[8] = B.xi2[13]
  B = read_ascii('./hubble/mock10_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[9] = B.xi2[13]
  B = read_ascii('./hubble/mock11_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[10] = B.xi2[13]
  B = read_ascii('./hubble/mock12_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[11] = B.xi2[13]
  B = read_ascii('./hubble/mock13_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[12] = B.xi2[13]
  B = read_ascii('./hubble/mock14_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[13] = B.xi2[13]
  B = read_ascii('./hubble/mock15_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[14] = B.xi2[13]
  B = read_ascii('./hubble/mock16_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[15] = B.xi2[13]
  B = read_ascii('./hubble/mock17_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[16] = B.xi2[13]
  B = read_ascii('./hubble/mock18_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[17] = B.xi2[13]
  B = read_ascii('./hubble/mock19_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[18] = B.xi2[13]
  B = read_ascii('./hubble/mock20_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[19] = B.xi2[13]
  B = read_ascii('./hubble/mock21_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[20] = B.xi2[13]
  B = read_ascii('./hubble/mock22_incomp.'+which+'.vpf', template = vpf_template) & varianceHV[21] = B.xi2[13]

  resistant_mean, varianceHV, 999, varianceHVmean, meansig, num


;;; read and calculate HV errors

  PNhub = fltarr(22, 200)

  A = './hubble/mock1_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[0, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock2_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[1, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock3_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[2, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock4_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[3, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock5_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[4, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock6_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[5, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock7_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[6, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock8_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[7, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock9_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[8, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock10_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[9, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock11_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[10, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock12_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[11, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock13_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[12, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock14_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[13, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock15_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[14, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock16_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[15, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock17_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[16, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock18_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[17, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock19_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[18, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock20_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[19, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock21_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[20, *] = arr(2:201, bin)
  close, 1

  A = './hubble/mock22_incomp.'+which+'.PN'
  OpenR, 1, A
  arr = fltarr(202, 24) & readF, 1, arr 
  PNhub[21, *] = arr(2:201, bin)
  close, 1



  HV = findgen(200)
  HVerr = findgen(200)
  for i = 0, 199 do begin
    er = findgen(22)
    for j = 0, 21 do begin
      er[j] = PNhub[j, i]
    endfor
    resistant_mean, er, 999, mean, meansig, num

    HVerr[i] = mean*( 1. - (mean - meansig*sqrt(22-num-1))/mean )
    HV[i] = mean*( (delta[i]/(varianceHVmean^(whatpower)) )^3)
    HVerr[i] = HVerr[i]*( (delta[i]/(varianceHVmean^(whatpower)) )^3)


;     HVerr[i] = PNA[i]*( 1. - (mean - meansig*sqrt(22-num-1))/mean )
;     HV[i] = PNA[i]*(delta[i]^3)
;     HVerr[i] = HVerr[i]*(delta[i]^3)

;     print, delta[i], HV[i], HVerr[i]

  endfor

  print, varianceHVmean

  XX1 = delta/(varianceHVmean^(whatpower))
  XX2 = delta/(varianceHVmean^(whatpower))

  YY1 = fltarr(n_elements(PNA))
  YY2 = fltarr(n_elements(PNA))

  for i = 0L, 199 do begin
    aveUP = 0.0
    aveDOWN = 0.0
    counter = 0
    for j = i-floor(i/30), i+floor(i/30) do begin
      if j ge 0 and j le 199 then begin
        aveUP = aveUP + (HV[j]+HVerr[j])
        aveDOWN = aveDOWN + (HV[j]-HVerr[j])
        counter = counter+1
      endif
    endfor

    YY1[i] = aveUP/counter
    YY2[i] = aveDOWN/counter

;     print, YY1[i], YY2[i]

  endfor

  w = where(delta lt 0.0)
  dummy = YY1(w)
  YY1[w] = YY2[w]
  YY2[w] = dummy
 

 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


  XX = findgen(2000)/100-3
  YY = findgen(16000)/100000-0.08
  ZZ = fltarr(n_elements(XX), n_elements(YY))*10/0.0

  for i = 0L, n_elements(XX1)-2 do begin
    for k = 0L, n_elements(XX)-1 do begin
      
      if ((XX[k] ge XX1[i]) and (XX[k] le XX1[i+1])) then begin

        for j = 0L, n_elements(YY)-1 do begin
          if YY[j] le YY1[i] then begin
            ZZ[k, j] = 1.0
          endif
        endfor

      endif

    endfor
  endfor
  
  
  for i = 0L, n_elements(XX2)-2 do begin
    for k = 0L, n_elements(XX)-1 do begin
      
      if ((XX[k] ge XX2[i]) and (XX[k] le XX2[i+1])) then begin

        for j = 0L, n_elements(YY)-1 do begin
          if YY[j] lt YY2[i] then begin
            ZZ[k, j] = 10/0.0
          endif
        endfor

      endif

    endfor
  endfor


 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


  w1 = where(XX lt 8 and XX gt -2)
  w2 = where(YY lt 0.06 and YY gt -0.09)
  ZZ2 = ZZ(*, w2) & YYY = YY(w2)
  shade_surf, ZZ2(w1, *), XX(w1), YYY, $
              xrange = [-1.5, 6.2], yrange = [-0.015, 0.02], charsize = siz, xstyle = 1, ystyle = 1, $
;               xrange = [-2, 8], yrange = [-0.09, 0.06], charsize = siz, xstyle = 1, ystyle = 1, $
;               xrange = [-3, 11], yrange = [-0.15, 0.12], charsize = siz, xstyle = 1, ystyle = 1, $
              xthick = 2, ythick = 2, charthick = 2, $
              ax = 90, az = 0, color = col5;, /nodata

;   oplot, XX1, YY1, thick = 3, color = 120
;   oplot, XX2, YY2, thick = 3, color = 120
  oplot, delta/(varianceHVmean^(whatpower)), HV, thick = 6, color = 110


  plot, findgen(10), /NODATA, xtitle = 's = !4d!3', ytitle = 'P(s) x s!U3!N', title = '', $ 
        xrange = [-1.5, 6.2], yrange = [-0.015, 0.02], charsize = siz, xstyle = 1, ystyle = 1, $
;   plot, findgen(10), /NODATA, xtitle = 's = !4d!3/!4n!3!D2!N', ytitle = 'P(s) x s!U3!N', title = '', $ 
;         xrange = [-2, 8], yrange = [-0.09, 0.06], charsize = siz, xstyle = 1, ystyle = 1, $
;   plot, findgen(10), /NODATA, xtitle = 's = !4d!3/!4n!3!D2!U4/3!N', ytitle = 'P(s) x s!U3!N', title = '', $ 
;         xrange = [-3, 11], yrange = [-0.15, 0.12], charsize = siz, xstyle = 1, ystyle = 1, $
        xthick = 2, ythick = 2, charthick = 2, /noerase

  legend, ['full catalogue', 'superclusters removed', '22 Hubble Volume mocks'], linestyle = [0, 2, 0], box = 0, charsize = siz*0.8, $
          charthick = 2, /bottom, /right, thick = [tck, tck, 30], color = [col0, col0, 120]



  oplot, delta/(variance2dfFULL^(whatpower)), PNA*( (delta/(variance2dfFULL^(whatpower))) ^3 ), linestyle = 0, thick = tck ;, color = col1
  oplot, delta/(variance2dfCUT^(whatpower)),  PNB*( (delta/(variance2dfCUT^(whatpower))) ^3 ), linestyle = 2, thick = tck ;, color = col2


  D1 = findgen(30)-10 & D2 = fltarr(30)
  oplot, D1, D2, thick = 1


  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  if printit eq 1 then begin
    device, /close_file
    set_plot, 'X'
  endif

  !p.multi = 0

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

