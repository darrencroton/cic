pro figure1_3

printit = 0
loadct, 39
close, 1
!p.multi=[0,3,1]

if printit eq 1 then begin
  set_plot, 'PS'
  device, color = 1, filename = 'density_galaxies3.ps', xsize = 27.5, ysize = 15, yoffset = 28, xoffset = 4, landscape = 1
;   device, color = 1, filename = 'density_galaxies2.ps', xsize = 21, ysize = 18,  yoffset = 10.0,  xoffset = 0, /portrait
endif else window, xsize = 1200, ysize = 800

sss = 0.1

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


name = './2dfnewmags/galaxiesNGP2'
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

name = './2dfnewmags/galaxiesSGP3'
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

xx1 = -330 & xx2 = -150
yy1 = 30 & yy2 = -180
zz1 = -35 & zz2 = 20

surface, findgen(10, 10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle = 'z (Mpc)', $
         xrange = [xx1, xx2], yrange = [yy1, yy2], zrange = [zz1, zz2], $		
         az = 0, ax =110, xstyle = 5, ystyle = 5, zstyle = 5, ymargin = [2, 2], xmargin = [2, 2]

plots, x1, y1, z1, psym=4, symsize=sss, /t3d



surface, findgen(10, 10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle = 'z (Mpc)', $
         xrange = [xx1, xx2], yrange = [yy1, yy2], zrange = [zz1, zz2], $		
         az = 0, ax =110, xstyle = 5, ystyle = 5, zstyle = 5, ymargin = [2, 2], xmargin = [2, 2]


xx1 = 190 & xx2 = 370
yy1 = 100 & yy2 = -50
zz1 = -250 & zz2 = -50

surface, findgen(10, 10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle='z (Mpc)', $
         xrange = [xx1, xx2], yrange = [yy1, yy2], zrange = [zz1, zz2], $		
;          az = 0, ax = 80 or 110, xstyle = 5, ystyle = 5, zstyle = 5, ymargin = [2, 2], xmargin = [2, 2]
         az = 0, ax = 110, xstyle = 5, ystyle = 5, zstyle = 5, ymargin = [2, 2], xmargin = [2, 2]

plots, x2, y2, z2, psym=4, symsize=sss, /t3d



!p.multi=0
if printit eq 1 then begin
  device, /close_file
  set_plot, 'X'
endif

end

