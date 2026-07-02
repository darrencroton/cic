pro figure1_2

printit = 0
loadct, 39
close, 1
!p.multi=[0,4,2]

if printit eq 1 then begin
  set_plot, 'PS'
;   device, color = 1, filename = 'figure1_2.ps', xsize = 27.5, ysize = 15, yoffset = 28, xoffset = 4, landscape = 1
  device, color = 1, filename = 'figure1.ps', xsize = 21, ysize = 18,  yoffset = 10.0,  xoffset = 0, /portrait
endif else window, xsize = 1200, ysize = 800

sss = 0.01

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


name = './2dfnewmags2/cut_ngp2.all'
len = 0.0
OpenR, 1, name
readF, 1, len
array = fltarr(5, len) 
readF, 1, array 
ra = array(0,*) 
dec = array(1,*) 
rs = array(2,*) 
mag = array(3,*) 
dist = array(4,*) 
close, 1

x1 = dist*cos(dec)*cos(ra)
y1 = dist*cos(dec)*sin(ra)
z1 = dist*sin(dec)

name = './2dfnewmags2/cut_sgp2.all'
; name = './2df2/cut_sgp.all'
len = 0.0
OpenR, 1, name
readF, 1, len
array = fltarr(5, len) 
readF, 1, array 
ra = array(0,*) 
dec = array(1,*) 
rs = array(2,*) 
mag = array(3,*) 
dist = array(4,*) 
close, 1

x2 = dist*cos(dec)*cos(ra)
y2 = dist*cos(dec)*sin(ra)
z2 = dist*sin(dec)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

name = './2dfnewmags2/cut_ngp.all'
len = 0.0
OpenR, 1, name
readF, 1, len
array = fltarr(5, len) 
readF, 1, array 
ra = array(0,*) 
dec = array(1,*) 
rs = array(2,*) 
mag = array(3,*) 
dist = array(4,*) 
close, 1

x3 = dist*cos(dec)*cos(ra)
y3 = dist*cos(dec)*sin(ra)
z3 = dist*sin(dec)

name = './2dfnewmags2/cut_sgp.all'
; name = './2df2/cut_sgp.all'
len = 0.0
OpenR, 1, name
readF, 1, len
array = fltarr(5, len) 
readF, 1, array 
ra = array(0,*) 
dec = array(1,*) 
rs = array(2,*) 
mag = array(3,*) 
dist = array(4,*) 
close, 1

x4 = dist*cos(dec)*cos(ra)
y4 = dist*cos(dec)*sin(ra)
z4 = dist*sin(dec)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

xx1 = -300 & xx2 = -180
yy1 = 0 & yy2 = -150
zz1 = -35 & zz2 = 20

surface, dist(10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle = 'z (Mpc)', $
         xrange = [xx1, xx2], yrange = [yy1, yy2], zrange = [zz1, zz2], $		
         az = 0, ax =110, xstyle = 5, ystyle = 5, zstyle = 5, ymargin = [2, 2], xmargin = [2, 2]

plots, x1, y1, z1, psym=4, symsize=sss, /t3d

surface, dist(10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle = 'z (Mpc)', $
         xrange = [xx1, xx2], yrange = [yy1, yy2], zrange = [zz1, zz2], $		
         az = 0, ax =110, xstyle = 5, ystyle = 5, zstyle = 5, ymargin = [2, 2], xmargin = [2, 2]

plots, x3, y3, z3, psym=4, symsize=sss, /t3d

xx1 = 220 & xx2 = 340
yy1 = 100 & yy2 = -50
zz1 = -250 & zz2 = -50

surface, dist(10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle = 'z (Mpc)', $
         xrange = [xx1, xx2], yrange = [yy1, yy2], zrange = [zz1, zz2], $		
         az = 0, ax =110, xstyle = 5, ystyle = 5, zstyle = 5, ymargin = [2, 2], xmargin = [2, 2]

plots, x4, y4, z4, psym=4, symsize=sss, /t3d


surface, dist(10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle='z (Mpc)', $
         xrange = [xx1, xx2], yrange = [yy1, yy2], zrange = [zz1, zz2], $		
;          az = 0, ax = 80 or 110, xstyle = 5, ystyle = 5, zstyle = 5, ymargin = [2, 2], xmargin = [2, 2]
         az = 0, ax = 110, xstyle = 5, ystyle = 5, zstyle = 5, ymargin = [2, 2], xmargin = [2, 2]

plots, x2, y2, z2, psym=4, symsize=sss, /t3d


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

name = './density/2df17'
lenS = 520 & lenN = 444

OpenR, 1, name+'_ngp.rho'
array = fltarr(3, lenN) 
readF, 1, array 
ra1 = array(0,*) 
z1 = array(1,*) 
rho1 = array(2,*) 
close, 1

OpenR, 1, name+'_sgp.rho'
array = fltarr(3, lenS) 
readF, 1, array 
ra2 = -array(0,*) 
z2 = array(1,*) 
rho2 = array(2,*) 
close, 1

ra = transpose( [transpose(ra1), transpose(ra2)] )
z = transpose( [transpose(z1), transpose(z2)] )
rho = transpose( [transpose(rho1), transpose(rho2)] )

ang1 = 90 & ang2 = 270

dens = POLAR_SURFACE(rho, z, ra, missing = -1.0)
shade_surf, dens, ax = ang1, az = ang2, zaxis = -1, SHADES=BYTSCL(dens, TOP = !D.TABLE_SIZE), ymargin = [2, 2], xmargin = [2, 2], $
            xstyle = 5, ystyle = 5, zstyle = 5;, subtitle = '-17.0>M!DbJ!N>-18.0', charsize = 3.0

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

name = './density/2df18'
lenS = 780 & lenN = 666

OpenR, 1, name+'_ngp.rho'
array = fltarr(3, lenN) 
readF, 1, array 
ra1 = array(0,*) 
z1 = array(1,*) 
rho1 = array(2,*) 
close, 1

OpenR, 1, name+'_sgp.rho'
array = fltarr(3, lenS) 
readF, 1, array 
ra2 = -array(0,*) 
z2 = array(1,*) 
rho2 = array(2,*) 
close, 1

ra = transpose( [transpose(ra1), transpose(ra2)] )
z = transpose( [transpose(z1), transpose(z2)] )
rho = transpose( [transpose(rho1), transpose(rho2)] )


ang1 = 90 & ang2 = 270

dens = POLAR_SURFACE(rho, z, ra, missing = -1.0)
shade_surf, dens, ax = ang1, az = ang2, zaxis = -1, SHADES=BYTSCL(dens, TOP = !D.TABLE_SIZE), ymargin = [2, 2], xmargin = [2, 2], $
            xstyle = 5, ystyle = 5, zstyle = 5

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

name = './density/2df19'
lenS = 1170 & lenN = 999        ;

OpenR, 1, name+'_ngp.rho'
array = fltarr(3, lenN) 
readF, 1, array 
ra1 = array(0,*) 
z1 = array(1,*) 
rho1 = array(2,*) 
close, 1

OpenR, 1, name+'_sgp.rho'
array = fltarr(3, lenS) 
readF, 1, array 
ra2 = -array(0,*) 
z2 = array(1,*) 
rho2 = array(2,*) 
close, 1

ra = transpose( [transpose(ra1), transpose(ra2)] )
z = transpose( [transpose(z1), transpose(z2)] )
rho = transpose( [transpose(rho1), transpose(rho2)] )


ang1 = 90 & ang2 = 270

dens = POLAR_SURFACE(rho, z, ra, missing = -1.0)
shade_surf, dens, ax = ang1, az = ang2, zaxis = -1, SHADES=BYTSCL(dens, TOP = !D.TABLE_SIZE), ymargin = [2, 2], xmargin = [2, 2], $
            xstyle = 5, ystyle = 5, zstyle = 5

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

name = './density/2df20'
lenS = 1690 & lenN = 1443        ;

OpenR, 1, name+'_ngp.rho'
array = fltarr(3, lenN) 
readF, 1, array 
ra1 = array(0,*) 
z1 = array(1,*) 
rho1 = array(2,*) 
close, 1

OpenR, 1, name+'_sgp.rho'
array = fltarr(3, lenS) 
readF, 1, array 
ra2 = -array(0,*) 
z2 = array(1,*) 
rho2 = array(2,*) 
close, 1

ra = transpose( [transpose(ra1), transpose(ra2)] )
z = transpose( [transpose(z1), transpose(z2)] )
rho = transpose( [transpose(rho1), transpose(rho2)] )


ang1 = 90 & ang2 = 270

dens = POLAR_SURFACE(rho, z, ra, missing = -1.0)
shade_surf, dens, ax = ang1, az = ang2, zaxis = -1, SHADES=BYTSCL(dens, TOP = !D.TABLE_SIZE), ymargin = [2, 2], xmargin = [2, 2], $
            xstyle = 5, ystyle = 5, zstyle = 5

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



; TEK_COLOR
; polar_contour, rho, ra, z, /FILL, c_color=[2, 3, 4, 5]

; x = fltarr(n_elements(z)) 
; y = fltarr(n_elements(z)) 

; for i = 0L, n_elements(z)-1 do begin
;   x[i] = z[i]*sin(ra[i])
;   y[i] = z[i]*cos(ra[i])
; endfor

; E = [1.0, 0.0]
; dens = krig2d(rho, x, y, EXPON = E)

; print, "plotting......"

; ang1 = 90
; ang2 = 0

; window, xsize = 800, ysize = 800
; ; surface, dens, ax = ang1, az = ang2, zaxis = -1, SHADES=BYTSCL(dens, TOP = !D.TABLE_SIZE);, /lego
; shade_surf, dens, ax = ang1, az = ang2, zaxis = -1, SHADES=BYTSCL(dens, TOP = !D.TABLE_SIZE);, min_value = -0.99
; ; SURFACE, dens, XST = 4, YST = 4, ZST = 4, ax = ang1, az = ang2, zaxis = -1, /NOERASE, min_value = -0.99


!p.multi=0
if printit eq 1 then begin
  device, /close_file
  set_plot, 'X'
endif

end

