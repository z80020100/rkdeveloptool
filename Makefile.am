## Copyright (C) 2017  Trevor Woerner <twoerner@gmail.com>

SUBDIRS =
DIST_SUBDIRS = cfg

AM_CPPFLAGS = -Wall -Werror -Wextra -Wreturn-type -fno-strict-aliasing -D_FILE_OFFSET_BITS=64 -D_LARGE_FILE -DBUILD_DATE='"'`date +%Y%m%d`'"' $(LIBUSB1_CFLAGS)

bin_PROGRAMS = rkdeveloptool afptool img_unpack

rkdeveloptool_SOURCES = main.cpp \
	crc.cpp DefineHeader.h Endian.h DefineHeader.h Property.hpp \
	RKBoot.cpp RKBoot.h \
	RKComm.cpp RKComm.h \
	RKDevice.cpp RKDevice.h \
	RKImage.cpp RKImage.h \
	RKLog.cpp RKLog.h \
	RKScan.cpp RKScan.h \
	gpt.h boot_merger.h
rkdeveloptool_LDADD = $(LIBUSB1_LIBS)

# main.cpp holds the build date and must compile after each other object.
main.$(OBJEXT): $(rkdeveloptool_OBJECTS:main.$(OBJEXT)=)

afptool_SOURCES  = rockchip-tool/afptool.cpp \
	rockchip-tool/rkafp.h rockchip-tool/rkcrc.h rockchip-tool/rkrom.h
afptool_CPPFLAGS = $(AM_CPPFLAGS) -include cfg/build_version.h -Wno-error -Wno-unused-result -I$(top_srcdir)/rockchip-tool
afptool_CXXFLAGS = -std=gnu++11

img_unpack_SOURCES  = rockchip-tool/img_unpack.cpp \
	rockchip-tool/md5.h rockchip-tool/rkrom.h
img_unpack_CPPFLAGS = $(AM_CPPFLAGS) -include cfg/build_version.h -Wno-error -Wno-unused-result -DUSE_OPENSSL $(OPENSSL_CRYPTO_CFLAGS) -I$(top_srcdir)/rockchip-tool
img_unpack_CXXFLAGS = -std=gnu++11
img_unpack_LDADD    = $(OPENSSL_CRYPTO_LIBS)

EXTRA_DIST = build-version.sh
CLEANFILES = cfg/build_version.h

main.$(OBJEXT) $(afptool_OBJECTS) $(img_unpack_OBJECTS): cfg/build_version.h

# FORCE checks the commit in each make. The script keeps an unchanged header.
cfg/build_version.h: FORCE
	@$(srcdir)/build-version.sh $@
FORCE:

# A tarball has no .git and must carry the commit.
dist-hook:
	$(srcdir)/build-version.sh $(distdir)/tarball_version.h

# A run with sudo leaves log/ owned by root.
clean-local::
	-rm -fr log
