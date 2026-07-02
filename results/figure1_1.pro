pro figure1_1

printit = 0
loadct, 39
!p.multi=[0,4,1]
close, 1

if printit eq 1 then begin
  set_plot, 'PS'
;   device, color = 1, filename = 'figure1_1.ps', xsize = 27.5, ysize = 15, yoffset = 28, xoffset = 4, landscape = 1
  device, color = 1, filename = 'figure1_1.ps', xsize = 21, ysize = 10,  yoffset = 12.0,  xoffset = 0, /portrait
endif else window, xsize = 1200, ysize = 600

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

name = './density/2df190newmags'
lenS = 1690 & lenN = 999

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
shade_surf, dens, ax = ang1, az = ang2, zaxis = -1, SHADES=BYTSCL(dens, TOP = !D.TABLE_SIZE), $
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
shade_surf, dens, ax = ang1, az = ang2, zaxis = -1, SHADES=BYTSCL(dens, TOP = !D.TABLE_SIZE), $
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
shade_surf, dens, ax = ang1, az = ang2, zaxis = -1, SHADES=BYTSCL(dens, TOP = !D.TABLE_SIZE), $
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
shade_surf, dens, ax = ang1, az = ang2, zaxis = -1, SHADES=BYTSCL(dens, TOP = !D.TABLE_SIZE), $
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

