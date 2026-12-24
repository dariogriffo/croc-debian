![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/croc-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/croc-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/croc-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/croc-debian)

<h1>
   <p align="center">
     <a href="https://github.com/schollz/croc"><img src="https://github.com/dariogriffo/croc-debian/blob/main/croc-logo.png" alt="croc Logo" width="128"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/croc-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104"></a>
     <br>croc for Debian
   </p>
</h1>
<p align="center">
 Easily and securely send things from one computer to another.
</p>

# croc for Debian

This repository contains build scripts to produce the _unofficial_ Debian and
Ubuntu packages (.deb) for [croc](https://github.com/schollz/croc/) hosted at
[deb.griffo.io](https://deb.griffo.io)

**The package and the command are both `croc`**, the same name as upstream's
own `.deb`. Neither Debian nor Ubuntu ships croc (they package several of its
Go libraries, but not the tool), and no archive package uses `/usr/bin/croc`.

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures (every Linux `.deb` upstream publishes):
- amd64 (x86_64), arm64 (aarch64), armhf (32-bit ARM, hard float)
- armel (32-bit ARM, soft float), i386 (32-bit x86), riscv64

Every architecture is a static Go binary with no library dependencies, so
all of them run on every suite. Which architectures each suite actually
carries is up to the distribution (e.g. Ubuntu has no armel packages).

One package per architecture is built and shared by every suite
(`croc_<version>-<build>~griffo_<arch>.deb`). It repackages upstream's own
`.deb`, checked against the SHA-256 in upstream's `croc_v<version>_checksums.txt`:
the binary, the man page, the bash, zsh and fish completions and the
third-party licence notices are shipped unchanged, with our own control data
(`Depends: ca-certificates`, as upstream's). The zsh completion moves from
upstream's `/usr/share/zsh/site-functions`, which isn't on Debian's or
Ubuntu's zsh `fpath`, to `/usr/share/zsh/vendor-completions`.

### The public relay

Both sides of a transfer meet on a relay. **By default croc uses the public
relays run by upstream** (`croc.schollz.com:9009`, picked from the
`relays.getcroc.com` DNS record with `1.getcroc.com` to `4.getcroc.com` as
fallbacks). The relay only forwards end-to-end encrypted data. With the public
relays croc also fetches a short startup banner from upstream.

To keep transfers off upstream's servers, run your own relay on a host both
sides can reach (TCP 9009-9013 by default):

```sh
croc relay                      # or: croc relay --ports 9009,9010 --host <addr>
```

and point both sides at it with `--relay` (or `CROC_RELAY`), plus `--pass`
(or `CROC_PASS`) if you set one on the relay (the default is `pass123`):

```sh
croc --relay myrelay.example.com:9009 send file.txt
CROC_SECRET=<code-phrase> croc --relay myrelay.example.com:9009
```

`--local` keeps a transfer on the local network. Upstream's repository has a
sample systemd unit for a relay (`croc.service`); this package doesn't
install or start one.

### Updates

`croc update` refuses to modify a package-managed `/usr/bin/croc` and says
to use the package manager: updates come through apt
(`sudo apt update && sudo apt upgrade`). On send and receive croc checks
GitHub for a newer release; `--no-update-check` or `CROC_NO_UPDATE_CHECK=1`
turns that off.

If you installed upstream's own `croc_<version>-1_<arch>.deb` before, apt
replaces it with this package at the next croc release (`<version>-1~griffo`
sorts just below upstream's `<version>-1` of the same version).

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the croc source code, see
[croc](https://github.com/schollz/croc/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-croc-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-croc-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/croc-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y croc
```

Then send something:

```sh
croc send file.txt
```

and on the other computer run `croc` and enter the code it printed.

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/croc-debian/releases) page.
2. Install it with apt, so the dependencies are pulled in.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <croc_version> <build_version> <architecture>
# Example: ./build.sh 11.7.5 1 arm64
```

### Build for all architectures
```sh
./build.sh <croc_version> <build_version> all
# Example: ./build.sh 11.7.5 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, armel, armhf, i386, riscv64)

## Disclaimer

- This repo is not open for issues related to croc. This repo is only for _unofficial_ Debian packaging.
