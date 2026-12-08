#!/bin/bash
#
# Mac Build Script for bk-emulator
# Automatically configures and builds the emulator on macOS
#

set -e  # Exit on error

echo "========================================"
echo "BK Emulator - Mac Build Script"
echo "========================================"
echo ""

# Check for Homebrew
if ! command -v brew &> /dev/null; then
    echo "Error: Homebrew is not installed."
    echo "Please install Homebrew from https://brew.sh/"
    exit 1
fi

# Check and install dependencies
echo "Checking dependencies..."

DEPS_INSTALLED=true

if ! brew list sdl2 &> /dev/null; then
    echo "Installing SDL2..."
    brew install sdl2
    DEPS_INSTALLED=false
else
    echo "✓ SDL2 is already installed"
fi

if ! brew list gettext &> /dev/null; then
    echo "Installing gettext..."
    brew install gettext
    DEPS_INSTALLED=false
else
    echo "✓ gettext is already installed"
fi

echo ""

# Find installation paths
SDL2_PATH=$(brew --prefix sdl2)
GETTEXT_PATH=$(brew --prefix gettext)

echo "Found SDL2 at: $SDL2_PATH"
echo "Found gettext at: $GETTEXT_PATH"
echo ""

# Create a temporary Makefile with Mac-specific settings
echo "Configuring build for macOS..."

# Backup original Makefile if not already backed up
if [ ! -f Makefile.original ]; then
    echo "Backing up original Makefile..."
    cp Makefile Makefile.original
fi

# Generate Mac-specific Makefile
cat > Makefile << EOF
#
# This file is part of 'pdp', a PDP-11 simulator.
#
# For information contact:
#
#   Computer Science House
#   Attn: Eric Edwards
#   Box 861
#   25 Andrews Memorial Drive
#   Rochester, NY 14623
#
# Email:  mag@potter.csh.rit.edu
# FTP:    ftp.csh.rit.edu:/pub/csh/mag/pdp.tar.Z
# 
# Copyright 1994, Eric A. Edwards
#
# Permission to use, copy, modify, and distribute this
# software and its documentation for any purpose and without
# fee is hereby granted, provided that the above copyright
# notice appear in all copies.  Eric A. Edwards makes no
# representations about the suitability of this software
# for any purpose.  It is provided "as is" without expressed
# or implied warranty.
#
# Makefile - Auto-configured for macOS
#
#

#
# Change as needed
#

CC = gcc -std=gnu89 -w -Wno-error=return-mismatch -I${SDL2_PATH}/include -I${GETTEXT_PATH}/include
LD = gcc
CFLAGS = -g -DSHIFTS_ALLOWED -DEIS_ALLOWED
# CFLAGS = -O4 -fomit-frame-pointer # -DSHIFTS_ALLOWED

#
# Targets
#

TARGET = bk
UTILS = maketape readtape

#
# Source and Object Files
#

SRCS =	access.c boot.c branch.c conf.c covox.c double.c ea.c itab.c \\
	main.c service.c ui.c scr.c timer.c tape.c disk.c mouse.c printer.c \\
	single.c weird.c tty.c io.c timing.c sound.c disas.c serial.c bkplip.c \\
	terakdisk.c synth.c emu2149.c
OBJS =	access.o boot.o branch.o conf.o covox.o double.o ea.o itab.o icon.o \\
	main.o service.o ui.o scr.o timer.o tape.o disk.o mouse.o printer.o \\
	single.o weird.o tty.o io.o timing.o sound.o disas.o serial.o bkplip.o \\
	terakdisk.o synth.o emu2149.o
INCS =	defines.h scr.h conf.h emu2149.h emutypes.h
USRCS = readtape.c maketape.c pngtorgba.c
TEXTS =	README.html configure.in icon.c
GETTEXT_LIB = ${GETTEXT_PATH}/lib/libintl.dylib

#
# Build Rules
#

everything:	\$(TARGET) \$(UTILS)
	touch everything

.c.o:
	\$(CC) -c \$(CFLAGS) \$<

icon.c: pngtorgba bk.png
	touch icon.c
	if [ ! -s icon.c ] ; then ./pngtorgba bk.png > icon.c ; fi

\$(TARGET):	\$(OBJS)
	\$(LD) \$(CFLAGS) -o \$(TARGET) \$(OBJS) \$(shell pkg-config --libs sdl2) \$(GETTEXT_LIB) -lpthread

readtape: readtape.c
	\$(CC) \$(CFLAGS) -o readtape \$(GETTEXT_LIB) readtape.c

maketape: maketape.c
	\$(CC) \$(CFLAGS) -o maketape \$(GETTEXT_LIB) maketape.c

#
# Cool Utilities
#

clean:
	rm -f \$(TARGET) \$(OBJS) \$(UTILS) everything

count:
	wc -l \$(SRCS) \$(USRCS)

dist:
	tar czvf bk-terak-emu.\`date +%Y.%m.%d\`.tar.gz \\
	--exclude CVS \$(SRCS) \$(INCS) \$(USRCS) po Rom \$(TEXTS) Makefile bk.png

depend:
	makedepend -Dlinux=1 -Y \$(SRCS) \$(USRCS) \$(INCS)

# DO NOT DELETE

access.o: defines.h
boot.o: defines.h
branch.o: defines.h
conf.o: conf.h defines.h scr.h
covox.o: defines.h
double.o: defines.h
ea.o: defines.h
itab.o: defines.h
main.o: defines.h scr.h
service.o: defines.h
ui.o: defines.h
scr.o: defines.h scr.h
timer.o: defines.h
tape.o: defines.h
disk.o: defines.h
mouse.o: defines.h
printer.o: defines.h
single.o: defines.h
weird.o: defines.h
tty.o: defines.h
io.o: defines.h
timing.o: defines.h
sound.o: defines.h
disas.o: defines.h
serial.o: defines.h
bkplip.o: defines.h
terakdisk.o: defines.h
synth.o: defines.h emu2149.h emutypes.h
emu2149.o: emu2149.h emutypes.h
conf.o: defines.h
emu2149.o: emutypes.h
EOF

echo "✓ Makefile configured for macOS"
echo ""

# Clean previous build artifacts
echo "Cleaning previous build..."
make clean 2>/dev/null || true
echo ""

# Build pngtorgba utility first if needed
if [ ! -f pngtorgba ]; then
    echo "Building pngtorgba utility..."
    gcc pngtorgba.c -o pngtorgba
fi

# Build
echo "Building emulator..."
make everything

echo ""
echo "========================================"
echo "Build completed successfully!"
echo "========================================"
echo ""
echo "Built binaries:"
echo "  - bk          (main emulator)"
echo "  - maketape    (tape creation utility)"
echo "  - readtape    (tape reading utility)"
echo ""
echo "To run the emulator:"
echo "  BK_PATH=Rom ./bk -1 -c"
echo ""
echo "Notes:"
echo "  - Original Makefile backed up as Makefile.original"
echo "  - To restore: mv Makefile.original Makefile"
echo ""
