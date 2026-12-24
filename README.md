# rkdeveloptool

A CLI for reading from and writing to Rockchip USB devices in Maskrom or Loader mode.

Supported SoCs: RK3036 / RK3128 / RK3229 / RK3288 / RK3328 / RK3368 / RK3399 / RK3566 / RK3568.

This fork ([`z80020100/rkdeveloptool`](https://github.com/z80020100/rkdeveloptool)) adds:

- The [`rockchip-tool`](https://github.com/z80020100/rockchip-tool) submodule, with `afptool` and `img_unpack` built in-tree alongside `rkdeveloptool` from a single autotools build.
- Helper scripts: `init.sh`, `build.sh`, `flash.sh`.
- VLA compile fix for Clang `-Werror`.

## Prerequisites

- C++ toolchain with autotools (`autoconf`, `automake`)
- `pkg-config`
- `libusb-1.0` development headers
- `libcrypto` (OpenSSL) development headers — used by `img_unpack`

Debian / Ubuntu:

```bash
sudo apt-get install libudev-dev libusb-1.0-0-dev dh-autoreconf build-essential git libssl-dev pkg-config
```

Additional packages for a static build on Debian / Ubuntu:

```bash
sudo apt-get install zlib1g-dev libzstd-dev
sudo apt-get install libjitterentropy3-dev    # also needed on Ubuntu 26.04
```

macOS (Homebrew):

```bash
brew install autoconf automake pkg-config libusb openssl
```

## Build

One-shot:

```bash
git clone https://github.com/z80020100/rkdeveloptool.git
cd rkdeveloptool
./build.sh
```

`build.sh` runs `./init.sh` → `./autogen.sh` → `./configure` → `make` and produces three binaries:

- `rkdeveloptool` — main CLI
- `afptool` — pack / unpack Rockchip firmware archives
- `img_unpack` — unwrap `update.img` into `loader.bin` + `rkfw.img`

Step-by-step equivalent:

```bash
./init.sh        # git submodule update --init
./autogen.sh     # autoreconf --force --install
./configure
make
```

The default build links `libusb-1.0` and `libcrypto` dynamically. This command links them statically:

```bash
./build.sh --enable-static
```

On macOS the static binaries run without Homebrew.

`-v` prints the version of each binary with the commit of this repo and the build date:

```
rkdeveloptool ver 1.32-e3c06a9-20261224
afptool version: 6-Jan-2016-e3c06a9-20261224
img_unpack version: e3c06a9-20261224
```

`-dirty` after the commit means that the build includes uncommitted changes. A `make dist` tarball keeps the commit that it was made from.

## Usage

Run `./rkdeveloptool -h` for the full command list.

### One-shot flash

`flash.sh <path>` accepts either a directory of partition images or a Rockchip `update.img` and flashes the device end-to-end (Maskrom switch → loader → GPT → partitions → reboot):

```bash
sudo ./flash.sh path/to/Image/        # directory with parameter.txt + MiniLoaderAll.bin + *.img
sudo ./flash.sh path/to/update.img    # update.img (auto-unpacked via img_unpack + afptool)
```

The source must contain `parameter.txt` and `MiniLoaderAll.bin`. Partition names are read from `parameter.txt`'s `mtdparts=` CMDLINE and every matching `<name>.img` is flashed via `wlx`.

### Low-level examples

```bash
sudo ./rkdeveloptool ld                       # list connected Rockchip devices
sudo ./rkdeveloptool db RKXXLoader.bin        # download usbplug (loader) to device RAM
sudo ./rkdeveloptool wl 0x8000 kernel.img     # write kernel.img at sector 0x8000
sudo ./rkdeveloptool wlx boot boot.img        # write boot.img to partition named "boot"
sudo ./rkdeveloptool gpt parameter.txt        # write GPT partition table
sudo ./rkdeveloptool rd                       # reset device
```

## udev Rules (Linux)

To allow non-root access, install `99-rk-rockusb.rules`:

```bash
sudo cp 99-rk-rockusb.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
```

## Troubleshooting

If `./autogen.sh` fails with:

```
error: The pkg-config macros are missing. Install pkg-config. Then run ./autogen.sh again.
```

install `pkg-config` and then run `./autogen.sh` again:

```bash
sudo apt-get install pkg-config
./autogen.sh
```

## License

See [`license.txt`](license.txt). `rkdeveloptool` is GPL-2.0+ (Fuzhou Rockchip Electronics).
