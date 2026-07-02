pro plotxyz_2files

printit = 1

restore, 'xyz_template.dat'
loadct, 39
; !p.multi=[0,1,2]
;!P.FONT=0
close, 1

if printit eq 1 then begin
  set_plot, 'PS'
  device, color = 1, filename = 'xyzplot.ps', xsize = 22, ysize = 18
endif else window, xsize = 800, ysize = 1000

name1 = './2dfcolour2/2df.190.col.early'
name2 = './2dfcolour2/2df.190.col.late'


readcol, name1+'.xyz', format=('F,F,F,F,F'), id, x1, y1, z1, weight, NS
readcol, name2+'.xyz', format=('F,F,F,F,F'), id, x2, y2, z2, weight, NS
w1 = where(z1 lt 0.0 and x1 lt 0.0)
w2 = where(z2 lt 0.0 and x2 lt 0.0)

xx = max(x1)+0.2*max(x1)
yy = max(y1)+0.2*max(y1)
zz = max(z1)+0.2*max(z1)

surface, dist(10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle = 'z (Mpc)', $
         xrange = [-xx, xx], yrange = [-yy, yy], zrange = [-zz, zz/5.0], $		
         az = 90, ax = 90, xstyle = 1, ystyle = 1, zstyle = 1
plots, x1(w1), y1(w1), z1(w1), psym=3, symsize=0.001, /t3d, color = 230


surface, dist(10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle = 'z (Mpc)', $
         xrange = [-xx, xx], yrange = [-yy, yy], zrange = [-zz, zz/5.0], $		
         az = 90, ax = 90, xstyle = 1, ystyle = 1, zstyle = 1
plots, x2(w2), y2(w2), z2(w2), psym=3, symsize=0.001, /t3d, color = 60



surface, dist(10), /save, /nodata, xtitle='x (Mpc)', ytitle='y (Mpc)', ztitle = 'z (Mpc)', $
         xrange = [-xx, xx], yrange = [-yy, yy], zrange = [-zz, zz/5.0], $		
         az = 90, ax = 90, xstyle = 1, ystyle = 1, zstyle = 1
plots, x1(w1), y1(w1), z1(w1), psym=3, symsize=0.001, /t3d, color = 230
plots, x2(w2), y2(w2), z2(w2), psym=3, symsize=0.001, /t3d, color = 60





!p.multi=0
if printit eq 1 then begin
  device, /close_file
  set_plot, 'X'
endif

end

