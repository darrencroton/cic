c     Given ra and dec in radians (J2000), and data release type, 
c     it returns the completeness as stored in the masks (see 
c     get_maskname to set the mask locations on the file system)
c
c     N.B.:
c      - compl = -1.: position outside the pixelized SDSS boundary
c      - compl = -2.: position inside a pixelized drill hole 
c      - compl = -3.: position inside a gap pixel
c      - compl = -4.: position & mask read not correctly associated
c
c     Requirements: iounix.f & in_sdss_mask.f 
c
      program query_mask_sags
*************************************variables********************************
      implicit none

      integer isub
      real*8 decdble,radble
      real compl
      real*8 deg2ra,ra2deg
      external deg2ra,ra2deg

******************************************************************************

      call getdble(1,radble)    ! in degrees
      call getdble(2,decdble)   ! in degrees

      radble=deg2ra(radble)
      decdble=deg2ra(decdble)

      call in_sdss_mask_radec2(radble,decdble,compl,isub)

      if (compl.gt.0.0) then
         write(0,'(3(a,f11.7),1x,I7)') 
     &        'Position: ra = ',real(ra2deg(radble))
     &,       ' ; dec = ',real(ra2deg(decdble)),' ; Compl:',compl
         if (isub.gt.0) write(0,*) 'Belongs to sub-region ',isub
      else
         write(0,'(3(a,f11.7),1x,I7)') 
     &        'Position: ra = ',real(ra2deg(radble))
     &,       ' ; dec = ',real(ra2deg(decdble)),' ; outside mask:',compl
      endif

      end

c------------------------------------------------------------------------
c
c     For ra & dec coordinates, returns the actual completeness
c     If isub<0, ignores subregion mask altogether
c
      subroutine in_sdss_mask(radble,decdble,compl,isub)

      implicit none

      integer isub
      real*8 radble,decdble
      real compl

      integer NP_map,NP_trans
c     NP_trans: multiple of hundred required
      parameter (NP_trans=3000,NP_map=NP_trans*1.2)
      real rpix(NP_map,NP_map),rpix2(NP_map,NP_map)

      integer ifirst,ix,iy,np,sgn,sgn_mask
      real ra,dec,x,y,z,rx,ry
      character name_mask_last*180,name_mask*180
     &,         name_mask_last2*180,name_mask2*180
      data ifirst/1/
      save ifirst,np,sgn_mask,name_mask_last,name_mask_last2,rpix,rpix2


c     Determines which region the file is in
      call which_reg(radble,decdble,sgn)
      call get_namemask2(sgn,name_mask,name_mask2)

c     On the first call, the program reads the mask 
c     or if maskfile is not the same
      if (ifirst.eq.1 .or. name_mask_last.ne.name_mask) then
         ifirst=0
         name_mask_last=name_mask
         call read_sdss_mask(np_map,rpix,name_mask,sgn_mask)
         if (sgn.ne.sgn_mask) 
     &        stop 'Problem with region identification!'

c        Read subregion mask if needed (isub>=0) 
c        or if maskfile is not the same
         if (isub.ge.0 .or. name_mask_last2.ne.name_mask2) then
            name_mask_last2=name_mask2
            call read_sdss_mask(np_map,rpix2,name_mask2,sgn_mask)
            if (sgn.ne.sgn_mask)
     &           stop 'Problem with region identification!'
         endif
      endif

      compl=-4.0  !default value
      ra=real(radble)
      dec=real(decdble)
      call radec_xyz(ra,dec,x,y,z)
      call eq_sdssrx(np_trans,x,y,z,rx,ry,sgn)
      if (sgn.ne.sgn_mask) return
      call rx_ix_sdssmap(np_trans,np_map,sgn,rx,ry,ix,iy)
      
      if (ix.ge.1 .and. ix.le.np_map .and. iy.ge.1 .and. iy.le.np_map) then
         compl=rpix(ix,iy)
c        Returns isub only if wanted and if compl>=0
         if (isub.ge.0 .and. compl.ge.0) isub=nint(rpix2(ix,iy))
      endif

      return
      end

c------------------------------------------------------------------------------
      subroutine read_sdss_mask(np_map,rpix,name_mask,sgn)

      implicit none

      integer np_map,sgn
      real rpix(np_map,np_map)
      character name_mask*(*)

      integer i,j,np_x,np_y
      real comp_f,date,ng_min

      open(unit=14,file=name_mask,status='old',form='unformatted')
      read(14) np_x,np_y,comp_f,date,sgn,ng_min
      if ((np_x.ne.np_map).or.(np_y.ne.np_map)) 
     &     stop 'NP_X or NP_Y not equal to NP_map!'

      do i=1,np_map
         read(14) (rpix(i,j),j=1,np_map)
      enddo
      close(14)

      return
      end

c----------------------------------------------------------------------
      subroutine which_reg(ra,dec,sgn)

      implicit none

      integer sgn
      real*8 ra,dec

      real*8 ramin,ramax
      parameter (ramin=100.,ramax=280.)
      real*8 ra2deg
      external ra2deg

      
      if ((ra2deg(ra).gt.ramax).or.(ra2deg(ra).lt.ramin)) then
         sgn=+1
      else
         sgn=-1
      endif

      return
      end

c-----------------------------------------------------------------------------
      subroutine get_namemask2(sgn,namemask,namemask2)
      
      implicit none

      integer sgn
      character namemask*(*),namemask2*(*)
      

c     Put your file names here...
      if (sgn.eq.1) then
         namemask='data/dr7_sags/mask_comp.sgp.dat'
         namemask2='data/dr7_sags/mask_isub.sgp.100.dat'
      else
         namemask='data/dr7_sags/mask_comp.ngp.dat'
         namemask2='data/dr7_sags/mask_isub.ngp.100.dat'
      endif
      
      return
      end

