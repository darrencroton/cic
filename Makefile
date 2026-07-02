# Build system for the cic programs.
#
# `cicbox` is the actively maintained and validated target: a single
# self-contained C file, no Fortran linking. This is the program covered by
# the bug-fix/modernize/validate/optimize pass described in PLAN.md.
#
# `cic_sdss` is included for convenience but is NOT validated here — its
# mask lookup (my_query_mask_sdss.f) references an iounix.f/in_sdss_mask.f
# dependency that doesn't exist anywhere in this tree (see CLAUDE.md). It
# may or may not link successfully; that's out of scope for now.

SRC = src
CC = gcc
CFLAGS = -O2 -Wall -Wextra
RM = rm -f

FC = gfortran
FFLAGS = -O3 -ffixed-line-length-none

.PHONY: all clean

all: cicbox

cicbox: $(SRC)/cicbox.c $(SRC)/ran2.h $(SRC)/spatial_grid.h
	$(CC) $(CFLAGS) $(SRC)/cicbox.c -o cicbox -lm

cic_sdss: cic_sdss.o my_query_mask_sdss.o
	$(FC) -O3 cic_sdss.o my_query_mask_sdss.o -o cic_sdss

cic_sdss.o: $(SRC)/cic_sdss.c
	$(CC) $(CFLAGS) -c $(SRC)/cic_sdss.c -o cic_sdss.o

my_query_mask_sdss.o: $(SRC)/my_query_mask_sdss.f
	$(FC) $(FFLAGS) -c $(SRC)/my_query_mask_sdss.f -o my_query_mask_sdss.o

clean:
	$(RM) cicbox cic_sdss *.o
