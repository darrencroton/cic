pro plotxyz

printit = 1

; loadct, 39
!p.multi = [0,1,3]
close, 1

if printit eq 1 then begin
  set_plot, 'PS'
  device, color = 1, filename = 'xyzplot.ps', xsize = 13, ysize = 25,  yoffset = 1.0,  xoffset = 0.7, /portrait
endif else window, 0, xsize = 800, ysize = 1000

; restore, 'xyz_template.dat'
; name = './2dfnewmags/2df.180'
; A = read_ascii(name+'.xyz', template=xyz_template)

OpenR, 1, '/scratch/darren/CiCcat/2df/190.xyz'
array = fltarr(6, 44713)
readF, 1, array
reg = array(0, *)
x   = array(1, *)
y   = array(2, *)
z   = array(3, *)
ra  = array(4, *)
dec = array(5, *)
close, 1


xx = 430
yy = 300
zz = 260


plot, x, y, xtitle='x (h!U-1!NMpc)', ytitle='y (h!U-1!NMpc)', psym=4, symsize=0.0001, $
         xrange = [-430, 390], yrange = [-300, 300], xstyle = 1, ystyle = 1


plot, x, z, xtitle='x (h!U-1!NMpc)', ytitle='z (h!U-1!NMpc)', psym=4, symsize=0.0001, $
         xrange = [-430, 390], yrange = [-260, 50], xstyle = 1, ystyle = 1


plot, findgen(10), /nodata, xtitle='ra (rad)', ytitle='dec (rad)', $
         xrange = [-0.65, 1], yrange = [-0.7, 0.1], xstyle = 1, ystyle = 1

w = where(reg eq 0)
oplot, ra(w), dec(w), psym=4, symsize=0.0001

w = where(reg eq 1)
oplot, ra(w)-!pi, dec(w), psym=4, symsize=0.0001


; surface, dist(10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle = 'z (Mpc)', $
;          xrange = [-xx, xx], yrange = [-yy, yy], zrange = [-zz, zz/5.0], $		
;          az = 0, ax = 90, xstyle = 1, ystyle = 1, zstyle = 1

; ; plots, A.x, A.y, A.z, psym=4, symsize=0.001, /t3d
; plots, x, y, z, psym=4, symsize=0.0001, /t3d


; surface, dist(10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle='z (Mpc)', $
;          xrange = [-xx, xx], yrange = [-yy, yy], zrange = [-zz, zz/5.0], $
;          az = 0, ax = 0, xstyle = 1, ystyle = 1, zstyle = 1

; ; plots, A.x, A.y, A.z, psym=4, symsize=0.001, /t3d
; plots, x, y, z, psym=4, symsize=0.0001, /t3d


; surface, dist(10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle='z (Mpc)', $
;          xrange = [-xx, xx], yrange = [-yy, yy], zrange = [-zz, zz/5.0], $
;          az = 90, ax = 0, xstyle = 1, ystyle = 1, zstyle = 1

; ; plots, A.x, A.y, A.z, psym=4, symsize=0.001, /t3d
; plots, x, y, z, psym=4, symsize=0.0001, /t3d



!p.multi=0
if printit eq 1 then begin
  device, /close_file
  set_plot, 'X'
endif

end

