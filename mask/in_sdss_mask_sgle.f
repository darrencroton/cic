c-----------------------------------------------------------------------------
c Convert an equatorial cartesian coordinate to the rx,ry pixel
c coordinate used for the sdss mask. This subroutine is valid for both 
c sgp and ngp elements.
c
c This has been checked to verify that it is the inverse of the mapping 
c given in inv_eq_sdssrx
c
      subroutine  eq_sdssrx(NP,x,y,z,rx,ry,sgn)
*************************************variables********************************
      implicit none
      integer NP,sgn
      real x,y,z,rx,ry
      
      real EPS
      parameter (EPS=3.e-13)
      integer ifirst,ix_min,iy_min
      real*8 racen,sc,deccen,r,PI
      double precision costheta
      real*8 xc,yc,zc,phi,dec_gc,ra_gc,xgc,ygc,zgc,sintheta_2
     & ,xgp,ygp,zgp,xx,yy,zz,phi0
      save ifirst,sc,xc,yc,zc,xgc,ygc,zgc,xgp,ygp,zgp,PI,phi0!,ix_min,iy_min
      data ifirst/1/
******************************************************************************

c On the first call define the values which define the
c centre, orientation and scale of the transformation
      if (ifirst.eq.1) then
         ifirst=0
         PI= atan(1.)*4.
c        This is the direction of the Galactic Centre as adopted
c        by Steve Maddox
         racen  = 12.3*PI/180.0  
         deccen = -27.5*PI/180.0  
         sc = 120.0*PI/180.0
c        This is a direction perpendicular to above but otherwise
c        arbitrary provided that the phi0 has then been correctly
c        set to be the offset between this arbitrary direction and
c        that used for the projection of the APM SGP region 
         ra_gc   = -94.40593*PI/180.0 
         dec_gc  = -28.90771*PI/180.0 
         phi0=236.97694*PI/180.0

         xc=cos(deccen)*cos(racen)
         yc=cos(deccen)*sin(racen)
         zc=sin(deccen)
         xgc=cos(dec_gc)*cos(ra_gc)
         ygc=cos(dec_gc)*sin(ra_gc)
         zgc=sin(dec_gc)
c        Generate the mutually perpendicular unit vector via
c        the cross product
         xgp = yc*zgc-zc*ygc
         ygp = zc*xgc-xc*zgc
         zgp = xc*ygc-yc*xgc
c$$$         write(0,*) 'SMs direction of the galactic centre'
c$$$         write(0,*) 'xc,yc,zc:',real(xc),real(yc),real(zc)
c$$$         write(0,*) 'xg,yg,zg:',real(xgc),real(ygc),real(zgc)
c$$$         write(0,*) 'xp,yp,zp:',real(xgp),real(ygp),real(zgp)
      end if
c     
c  Section utilized on each call
c     Find components in the new 3D Cartesian system      
      r=sqrt(x**2+y**2+z**2)
      zz=(x*xc+y*yc+z*zc)
      xx=(x*xgc+y*ygc+z*zgc)
      yy=(x*xgp+y*ygp+z*zgp)
c     Compute corresponding spherical polar angles
      costheta= abs(zz/r)
      sgn=int(sign(dble(1.),zz/r)) ! tells if x,y,z is in the ngp or sgp region
      phi=phi0-atan2(yy,xx)
      if (phi.gt.2.0*PI) phi=phi-2.0*PI
c     Apply the Zenithal Equal Area Projection
      if (sngl(dble(1.0)-costheta).ge.EPS) then
         sintheta_2=sngl(dsqrt(dble(0.5)*(dble(1.0)-costheta)))
      else
         sintheta_2=0.
      endif
      r=2.*sintheta_2 !If sc changes, change this like:r=sintheta_2/sin(sc/4.)
c     convert to x,y coordinate
      xx=-r*sin(phi)*real(NP)*0.5
      yy= r*cos(phi)*real(NP)*0.5

cc     Full sky normally
c      rx=xx+0.5*real(NP)
c      ry=-yy+0.5*real(NP)

      call bound_map_sdss(NP,sgn,ix_min,iy_min)
      rx=xx+0.5*real(NP)-real(ix_min) 
      ry=-yy+0.5*real(NP)-real(iy_min)

      return
      end

c-----------------------------------------------------------------------------
c Convert the pixel postion rx,ry to ra and dec.
c This subroutine is the inverse of eq_sdssrx. Works for both ngp and sgp,
c as long as the sgn is given (respectively by -1 and 1).
      subroutine inv_eq_sdssrx(NP,rx,ry,sgn,x,y,z)
************************************variables*********************************
      implicit none
      integer NP,sgn
      real rx,ry,x,y,z

      real*8 EPS
      parameter (EPS=3.e-13)
      integer ifirst,iy_min,ix_min
      real*8 r,PI,EPS2,a(3,3),PI_hf,PI_3hf
      real*8 racen,sc,deccen,costheta,delta_phi
     & ,xc,yc,zc,phi,dec_gc,ra_gc,xgc,ygc,zgc,sintheta_2
     & ,xgp,ygp,zgp,xx,yy,zz,phi0,rnp,rnp_inv
      save ifirst,sc,PI,EPS2,a,PI_hf,PI_3hf,xc,yc,zc,phi0!,ix_min,iy_min
      data ifirst/1/
******************************************************************************

c On the first call define the values which define the
c centre, orientation and scale of the transformation
      if (ifirst.eq.1) then
         ifirst=0
         EPS2=sqrt(0.5*EPS)
         PI= atan(1.)*4.
         PI_hf=PI/2.
         PI_3hf=3.*PI/2.
c        This is the direction of the Galactic Centre as adopted
c        by Steve Maddox
         racen  = 12.3*PI/180.0  
         deccen = -27.5*PI/180.0  
         sc = 120.0*PI/180.0
c        This is a direction perpendicular to above but otherwise
c        arbitrary provided that the phi0 has then been correctly
c        set to be the offset between this arbitrary direction and
c        that used for the projection of the APM SGP region 
         ra_gc   = -94.40593*PI/180.0 
         dec_gc  = -28.90771*PI/180.0 
         phi0=236.97694*PI/180.0

         xc=cos(deccen)*cos(racen)
         yc=cos(deccen)*sin(racen)
         zc=sin(deccen)
         xgc=cos(dec_gc)*cos(ra_gc)
         ygc=cos(dec_gc)*sin(ra_gc)
         zgc=sin(dec_gc)
c        Generate the mutually perpendicular unit vector via
c        the cross product
         xgp = yc*zgc-zc*ygc
         ygp = zc*xgc-xc*zgc
         zgp = xc*ygc-yc*xgc
c        Define Matrix a which is the inverse (transpose) of the base matrix
         a(1,1)=xc
         a(1,2)=xgc
         a(1,3)=xgp
         a(2,1)=yc
         a(2,2)=ygc
         a(2,3)=ygp
         a(3,1)=zc
         a(3,2)=zgc
         a(3,3)=zgp
c$$$         write(0,*) 'SMs direction of the galactic centre'
c$$$         write(0,*) 'xc,yc,zc:',real(xc),real(yc),real(zc)
c$$$         write(0,*) 'xg,yg,zg:',real(xgc),real(ygc),real(zgc)
c$$$         write(0,*) 'xp,yp,zp:',real(xgp),real(ygp),real(zgp)
      end if
c     
c     Section utilized on each call
      rnp=0.5*dble(NP)
      rnp_inv=1./rnp

cc     Full sky normally
c      xx=rx-rnp
c      yy=-ry+rnp
      call bound_map_sdss(NP,sgn,ix_min,iy_min)

      xx=rx+dble(ix_min)-rnp    
      yy=-(ry+dble(iy_min))+rnp 

      if ((xx.eq.0.).and.(yy.eq.0.)) then
         x=real(xc*dble(sgn))
         y=real(yc*dble(sgn))
         z=real(zc*dble(sgn))
         return
      endif
      phi=atan2(-xx,yy)+2.*PI
      if (xx.eq.0.) then
         r=rnp_inv*yy/cos(phi)  !/(dble(NP)*0.5)
      else if (yy.eq.0.) then
         r=-rnp_inv*xx/sin(phi) !/(dble(NP)*0.5)
      else if (    ((sgn.eq. 1).and.(abs(xx).gt.50.))
     &         .or.((sgn.eq.-1).and.(abs(yy).lt.50.))) then
         r=-rnp_inv*xx/sin(phi) !/(dble(NP)*0.5)
      else
         r=rnp_inv*yy/cos(phi)  !/(dble(NP)*0.5)
      endif

      sintheta_2=r*0.5          !If sc changes, change like this:
                                !   sintheta_2=r*sin(sc/4.)
      if (sintheta_2.gt.EPS2) then
         costheta=(dble(1.)-dble(2.*sintheta_2**2))*dble(sgn)
      else
         costheta=dble(sgn)
      endif

      zz=costheta
      if (zz.gt.1.) zz=1.
      if (zz.lt.-1.) zz=-1.
      delta_phi=phi0-phi
      if (delta_phi.lt.0.) delta_phi=delta_phi+2.*PI
      if ((delta_phi.le.PI_hf).or.(delta_phi.ge.PI_3hf)) then ! xx is positive
         xx=sqrt((1.-zz**2)/(1.+tan(delta_phi)**2))
         yy=xx*tan(delta_phi)
      else                                                    ! xx is negative
         xx=-sqrt((1.-zz**2)/(1.+tan(delta_phi)**2))
         yy=xx*tan(delta_phi)
      endif
      x=real(a(1,1)*zz+a(1,2)*xx+a(1,3)*yy)
      y=real(a(2,1)*zz+a(2,2)*xx+a(2,3)*yy)
      z=real(a(3,1)*zz+a(3,2)*xx+a(3,3)*yy)
      
      return
      end

c-----------------------------------------------------------------------------
c This subroutine converts real pixel coordinates rx,ry to integer ix,iy pixel
c coordinates. NP and sgn might be intresting for a further extension of 
c this subroutine.
      subroutine rx_ix_sdssmap(NP_trans,NP_map,sgn,rx,ry,ix,iy)

      implicit none
      
      integer NP_trans,NP_map,sgn,ix,iy
      real rx,ry

      if (sgn.eq.-1) then
         ix=int(rx+0.5)+NP_trans*0.15 
      else if (sgn.eq.1) then
         ix=int(rx+0.5)+NP_trans*0.08
      endif
      iy=int(ry+0.5)+NP_trans*0.15

      return
      end

c-----------------------------------------------------------------------------
c This subroutine converts integer pixel coordinates ix,iy to real rx,ry pixel
c coordinates which corresponds to the center of the pixel. NP and sgn might 
c be intresting for a further extension of this subroutine.
      subroutine ix_rx_sdssmap(NP_trans,NP_map,sgn,ix,iy,rx,ry)

      implicit none
      
      integer NP_trans,NP_map,sgn,ix,iy
      real rx,ry

      if (sgn.eq.-1) then
         rx=real(ix)-NP_trans*0.15 
      else if (sgn.eq.1) then
         rx=real(ix)-NP_trans*0.08
      endif
      ry=real(iy)-NP_trans*0.15

      return
      end

c----------------------------------------------------------------------------
c This subroutine contains the boundaries of the sgp and ngp pixel map. It
c returns the ix_min and iy_min which are the offsets of the two maps.
      subroutine bound_map_sdss(NP,sgn,ix_min,iy_min)

      implicit none

      integer NP,sgn,ix_min,iy_min
      
      if (sgn.eq.1) then        ! use the sgp map
c        Dependig on the value of NP, we must redefine the offset in the x and y
c        directions. For the sdss_sgp region, we have these limits:
         ix_min=0
         iy_min=0
      else if (sgn.eq.-1) then  ! use the ngp map
c        Dependig on the value of NP, we must redefine the offset in the x and y
c        directions. For the sdss_ngp region, we have these limits:
         ix_min=0
         iy_min=0
      endif

      return
      end
      
c-----------------------------------------------------------------------------
c This subroutine transforms ra & dec into x,y & z cartesian coordinates.
      subroutine radec_xyz(ra,dec,x,y,z)

      implicit none

      real x,y,z,ra,dec
      

      x=cos(dec)*cos(ra)
      y=cos(dec)*sin(ra)
      z=sin(dec)
      
      return
      end

c------------------------------------------------------------------------
      function ra2deg(x)

      implicit none

      real*8 ra2deg,x
      
      real*8 PI
      parameter (PI=3.141592653589793238462643383279502884197169399D+00)


      ra2deg=x*180.0D+00/PI

      return
      end

c------------------------------------------------------------------------
      function deg2ra(x)

      implicit none

      real*8 deg2ra,x
      
      real*8 PI
      parameter (PI=3.141592653589793238462643383279502884197169399D+00)


      deg2ra=x*PI/180.0D+00

      return
      end
