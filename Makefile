TARGET    := my_plugin.prx
TOOLCHAIN := $(OO_PS4_TOOLCHAIN)
GH_SDK    := $(GOLDHEN_SDK)

CC  := clang
CXX := clang++
LD  := ld.lld

ODIR := build
SDIR := src

LIBS := -lSceLibcInternal -lGoldHEN_Hook -lkernel -lSceSysmodule -lSceSystemService

CFLAGS   := -D__FINAL__=1 -D__USE_PRINTF__ --target=x86_64-pc-freebsd12-elf -fPIC -funwind-tables -c -O2 \
            -isysroot $(TOOLCHAIN) -isystem $(TOOLCHAIN)/include -I$(GH_SDK)/include
CXXFLAGS := $(CFLAGS) -isystem $(TOOLCHAIN)/include/c++/v1 -std=c++17
LDFLAGS  := -m elf_x86_64 -pie --script $(TOOLCHAIN)/link.x -e _init --eh-frame-hdr \
            -L$(TOOLCHAIN)/lib -L$(GH_SDK) $(LIBS)

CFILES   := $(wildcard $(SDIR)/*.c)
CPPFILES := $(wildcard $(SDIR)/*.cpp)
OBJS     := $(patsubst $(SDIR)/%.c,$(ODIR)/%.o,$(CFILES)) $(patsubst $(SDIR)/%.cpp,$(ODIR)/%.o,$(CPPFILES))

CREATE_FSELF := $(TOOLCHAIN)/bin/linux/create-fself

all: $(TARGET)

$(ODIR):
	mkdir -p $(ODIR)

$(ODIR)/%.o: $(SDIR)/%.c | $(ODIR)
	$(CC) $(CFLAGS) -o $@ $<

$(ODIR)/%.o: $(SDIR)/%.cpp | $(ODIR)
	$(CXX) $(CXXFLAGS) -o $@ $<

$(ODIR)/plugin.elf: $(OBJS)
	$(LD) $(GH_SDK)/build/crtprx.o $(OBJS) -o $@ $(LDFLAGS)

$(TARGET): $(ODIR)/plugin.elf
	$(CREATE_FSELF) -in=$< -out=$(ODIR)/plugin.oelf --lib=$@ --paid 0x3800000000000011

clean:
	rm -rf $(ODIR) *.prx

.PHONY: all clean
