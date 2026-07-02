pro plotsky

printit = 0

restore, 'xyz_template.dat'
; !p.multi=[0,1,3]
device, direct_color = 24
loadct, 39
pi = 3.14159
col1=60 & col2=230


ra1=  -0.7;-0.5;-0.3; 
ra2= 1; 0.0, 0.1; 
dec1= -0.7; -0.65; -0.7;
dec2= 0.1;,-0.35

if printit eq 1 then begin
  set_plot, 'PS'
  device, color = 1, filename = 'skyplot.ps', xsize = 22, ysize = 18, yoffset = 25, xoffset = 1, landscape = 1
endif else window, xsize = 800, ysize = 1000

name = './hubble2/mock6_incomp.200'

plot, dist(10), /nodata, xtitle='RA (rad)', ytitle='DEC (rad)', $
; 		/isotropic, $
	        xrange=[ra1,ra2], yrange=[dec1,dec2], xstyle=1, ystyle=1,  $
		yminor=2, yticklen=0.01, xminor=2, xticklen=0.01;, xticklayout=0

A = read_ascii(name+'.xyz', template=xyz_template)
dist = sqrt(A.x*A.x+A.y*A.y+A.z*A.z)
raA = atan(A.y/A.x)
decA = asin(A.z/dist)

oplot, raA, decA, psym=6, symsize=0.01
oplot, raA-!PI, decA, psym=6, symsize=0.01


; B = read_ascii(name+'.mark', template=xyz_template)
; oplot, B.x, B.y, psym=6, symsize=0.3, color=col1
; oplot, B.x-!PI, B.y, psym=6, symsize=0.3, color=col1


; C = read_ascii(name+'.sphere2', template=xyz_template)

; ones = 0L
; i = 0L
; ones=where((C.x-C.z gt ra1) and (C.x+C.z lt ra2+!PI) $
;            and (C.y-C.z gt dec1) and (C.y+C.z lt dec2))

; ra_c=C.x[ones]
; dec_c=C.y[ones]
; rad_c=C.z[ones]

; print, n_elements(ra_c)

; while (i lt n_elements(ones)-1) do begin
;    if (randomu(seed) lt 1) then begin
;      plots, circle(ra_c[i], dec_c[i], rad_c[i]), /DATA, color = col2
;      plots, circle(ra_c[i]-!PI, dec_c[i], rad_c[i]), /DATA, color = col2
;    endif
;    i = i+1
; endwhile



if printit eq 1 then begin
	device, /close_file
	set_plot, 'X'
endif
!p.multi=0

end




FUNCTION CIRCLE, xcenter, ycenter, radius
points = (2 * !PI / 99.0) * FINDGEN(100)
x = xcenter + radius * COS(points )
y = ycenter + radius * SIN(points )
RETURN, TRANSPOSE([[x],[y]])
END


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
