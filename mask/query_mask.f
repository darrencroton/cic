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
      program query_mask
*************************************variables********************************
      implicit none

      integer NP_map,NP_trans
c     NP_trans: multiple of hundred required
      parameter (NP_trans=3000,NP_map=NP_trans*1.2)
      real rpix(NP_map,NP_map)

      integer sgn
      real*8 decdble,radble
      real compl
      real*8 deg2ra,ra2deg
      external deg2ra,ra2deg

      character namemask*180,drX*3

c$$$c     Local variables for test
c$$$      integer*8 ibol2
c$$$      integer ixc,iyc,ix,iy,istat,sgnsave,in,i
c$$$      real*8 rxc,ryc,rzc,rx,ry      
c$$$
c$$$      character name_scan*180,name_holes*180,name_field*180
c$$$      common /file_names/ name_scan,name_holes,name_field,drX

******************************************************************************

      call getarg(1,drX)        ! eg. dr2,dr3,dr4,dr5,dr6
      call getdble(2,radble)    ! in degrees
      call getdble(3,decdble)   ! in degrees

      write(0,*) 'SDSS ',drX
      radble=deg2ra(radble)
      decdble=deg2ra(decdble)

      call which_reg(radble,decdble,sgn)
      call get_namemask(sgn,namemask,drX)

      call in_sdss_mask_radec(NP_trans,NP_map,namemask,rpix
     &,                       radble,decdble,compl)

      if (compl.gt.0.0) then
         write(0,'(3(a,f11.7),1x,I7)') 
     &        'Position: ra = ',real(ra2deg(radble))
     &,       ' ; dec = ',real(ra2deg(decdble)),' ; Compl:',compl,sgn
      else
         write(0,'(3(a,f11.7),1x,I7)') 
     &        'Position: ra = ',real(ra2deg(radble))
     &,       ' ; dec = ',real(ra2deg(decdble)),' ; outside mask:',compl
      endif

c$$$c     Test query_mask: query_mask.test.exe
c$$$
c$$$      name_field='data/'//drX//'/field_stats_iprn.sort.txt'
c$$$      name_scan='data/'//drX//'/tsChunk.'//drX//'.best.sort.txt'
c$$$      name_holes='data/'//drX//'/holes_sdss.'//drX//'.best.sort.txt'
c$$$
c$$$      open(10,file='data/rmft_data/'//drX//'_sdss_rmft.txt'
c$$$     &,    status='old',form='formatted')
c$$$      read(10,*) 
c$$$      
c$$$      i=0
c$$$      istat=0
c$$$      do while (istat.eq.0)
c$$$         i=i+1
c$$$         read(10,*,iostat=istat) ibol2,ibol2,radble,decdble
c$$$
c$$$         radble=deg2ra(radble)
c$$$         decdble=deg2ra(decdble)
c$$$
c$$$         call which_reg(radble,decdble,sgnsave)
c$$$         call get_namemask(sgnsave,namemask,drX)
c$$$
c$$$         if (istat.eq.0) then
c$$$            call in_boundary_sdss(sgnsave,radble,decdble,in)
c$$$
c$$$            if (in.eq.1) then
c$$$               call radec_xyz_dble(radble,decdble,rxc,ryc,rzc)
c$$$               call eq_sdssrx_dble(NP_trans,rxc,ryc,rzc,rx,ry,sgn)
c$$$               call rx_ix_sdssmap_dble(NP_trans,NP_map,sgn,rx,ry,ixc,iyc)
c$$$
c$$$               if (sgn.eq.sgnsave) then
c$$$
c$$$                  call in_sdss_mask_radec(NP_trans,NP_map,namemask,rpix
c$$$     &,                                   radble,decdble,compl)
c$$$                  write(70,'(3(a,f11.7),1x,I7)') 
c$$$     &                 'Position: ra = ',real(ra2deg(radble))
c$$$     &,                ' ; dec = ',real(ra2deg(decdble))
c$$$     &,                ' ; Compl:',compl,i
c$$$
c$$$               else
c$$$
c$$$                  write(71,*) 'wrong region...',sgn,sgnsave,i
c$$$     &,                      real(ra2deg(radble)),real(ra2deg(decdble))
c$$$
c$$$               endif
c$$$            else
c$$$
c$$$               write(72,*) 'outside SDSS...',sgn,sgnsave,i
c$$$     &,                    real(ra2deg(radble)),real(ra2deg(decdble))
c$$$
c$$$            endif
c$$$         endif
c$$$
c$$$c         if (i.gt.10) stop 'test'
c$$$
c$$$      enddo
c$$$      close(10)
c$$$
c$$$c     End test query mask
     
      stop
      end

c------------------------------------------------------------------------
c
c     For ra & dec coordinates, returns the actual completeness
      subroutine in_sdss_mask_radec(NP_trans,NP_map,name_mask,rpix
     &,                             radble,decdble,compl)

      implicit none

      integer np_map,np_trans
      real rpix(np_map,np_map)
      real*8 radble,decdble
      real compl
      character name_mask*(*)

      integer ifirst,ix,iy,np,sgn,sgn_mask
      real ra,dec,x,y,z,rx,ry
      character name_mask_last*180
      data ifirst/1/
      save ifirst,np,sgn_mask,name_mask_last


c     On the first call, the program reads the mask 
c     or if maskfile is not the same
      if (ifirst.eq.1 .or. name_mask_last.ne.name_mask) then
         name_mask_last=name_mask
         call read_sdss_mask(np_map,rpix,name_mask,sgn_mask)
         ifirst=0
      endif

      compl=-4.0  !default value
      ra=real(radble)
      dec=real(decdble)
      call radec_xyz(ra,dec,x,y,z)
      call eq_sdssrx(np_trans,x,y,z,rx,ry,sgn)
      if (sgn.ne.sgn_mask) return
      call rx_ix_sdssmap(np_trans,np_map,sgn,rx,ry,ix,iy)
      
      if (ix.ge.1 .and. ix.le.np_map .and. iy.ge.1 .and. iy.le.np_map)
     &    compl=rpix(ix,iy)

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
      subroutine get_namemask(sgn,namemask,drX)
      
      implicit none

      integer sgn
      character namemask*(*),drX*(*)
      

      if (sgn.eq.1) then
         namemask='data/'//drX//'_rmft/mask_comp.sgp.dat'
         namemask='data/'//drX//'_hrp/mask_comp.sgp.dat'
         namemask='data/'//drX//'_smc/mask_comp.sgp.dat'
      else
         namemask='data/'//drX//'_rmft/mask_comp.ngp.dat'
         namemask='data/'//drX//'_hrp/mask_comp.ngp.dat'
         namemask='data/'//drX//'_smc/mask_comp.ngp.dat'
      endif
      
      return
      end

c------------------------------------------------------------------------
