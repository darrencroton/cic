pro densitycheck

  printit = 0

  restore, 'xyz_template.dat'
  loadct, 39

  if printit eq 1 then begin
    set_plot, 'PS'
    device, color = 1, filename = 'density.ps', xsize = 24, ysize = 18,  yoffset = 27.0,  xoffset = 1.0, LANDSCAPE = 1
  endif
  if printit ne 1 then window, 0, xsize = 800, ysize = 800 

  A = read_ascii('./2dfnewmags2/2df.190.rho', template = xyz_template)


  plot, findgen(10), /NODATA, xtitle = 'r/h!U-1!NMpc', ytitle = 'mean density', $
        xrange = [0, 500], yrange = [0.0, 3.0], xstyle = 1, ystyle = 1


  oplot, A.x, A.y, color = 60
  oplot, A.x, A.z, color = 240


; device, /close_file
; set_plot, 'X'

  !p.multi = 0

end


