# NOTE: CC1's "-arch i386" is a leftover 32-bit flag that will not compile on
# any current toolchain (arm64/x86_64-only). Left as-is for now — build fixes
# are a separate follow-up task, this Makefile was only updated to point at
# the new src/ layout.
SRC = src
FILE1 = cic_sdss
FILE2 = my_query_mask_sdss

# CC1 = gcc
CC1 = gcc -arch i386
# CC2 = f95f
CC2 = gfortran
CFLAGS1 =
CFLAGS2 = -O3
RM = rm -f

OBJS = $(FILE1).o $(FILE2).o
PROG = $(FILE1)

all: $(PROG)

$(PROG): $(OBJS)
	$(CC2) $(CFLAGS2) $(OBJS) -o $(PROG)

$(FILE1).o: $(SRC)/$(FILE1).c
	$(CC1) $(CFLAGS1) -c $(SRC)/$(FILE1).c

$(FILE2).o: $(SRC)/$(FILE2).f
	$(CC2) $(CFLAGS1) -ffixed-line-length-none -c $(SRC)/$(FILE2).f

clean:
	$(RM) $(PROG) $(OBJS)
