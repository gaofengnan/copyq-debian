![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/gaofengnan/copyq-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/gaofengnan/copyq-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/gaofengnan/copyq-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/gaofengnan/copyq-debian)

<h1>
   <p align="center">
     <a href="https://hluk.github.io/CopyQ/"><img src="https://github.com/gaofengnan/copyq-debian/blob/main/copyq-logo.svg" alt="CopyQ Logo" width="128" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/gaofengnan/copyq-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>CopyQ for Debian
   </p>
</h1>
<p align="center">
 Clipboard manager with advanced features.
</p>

# CopyQ for Debian

> Fork of [dariogriffo/copyq-debian](https://github.com/dariogriffo/copyq-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

This repository contains build scripts to produce the _unofficial_ Debian and
Ubuntu packages (.deb) for [CopyQ](https://github.com/hluk/CopyQ)
hosted at [deb.gaofn.xyz](https://deb.gaofn.xyz)

CopyQ is a clipboard manager: it keeps a searchable history of everything you
copy (text, HTML, images), organised in tabs, with notes, tags, pinned items,
a Vim-like editor, global shortcuts and a scriptable command line.

**The packages are the same three Debian and Ubuntu ship, with the same names
and files, so `apt upgrade` simply replaces the archive's older version:**

- `copyq`: the application, command `copyq` (Recommends `copyq-plugins`)
- `copyq-plugins`: item plugins (images, notes, tags, pinned items,
  encryption, FakeVim, sync to disk)
- `copyq-doc`: the HTML manual in `/usr/share/doc/copyq/html`

Launch "CopyQ" from the application menu; it lives in the system tray.
Starting it at login is an option in its preferences (it writes
`~/.config/autostart/copyq.desktop`). CopyQ has no update checker: updates
come through apt.

On Wayland, clipboard monitoring uses the data-control protocol (KDE Plasma,
Sway, Hyprland and other wlroots compositors). GNOME doesn't offer it: enable
the bundled "CopyQ Clipboard Monitor" GNOME Shell extension (installed by the
package) and log in again. The extension in CopyQ 17.0.0 declares GNOME Shell
45 to 50, so GNOME 51 (Debian Forky and Sid, Ubuntu 26.10) refuses it until
upstream adds 51. See upstream's
[known issues](https://copyq.readthedocs.io/en/latest/known-issues.html).

Currently supported distros are:
- Debian Trixie (v13), Forky (v14), Sid
- Ubuntu Questing (25.10), Resolute (26.04), Stonking (26.10)

Debian Bookworm (12), Ubuntu Jammy (22.04) and Noble (24.04) are not
supported: CopyQ needs Qt 6 and KDE Frameworks 6, and they ship Qt 6.2/6.4
without KDE Frameworks 6. Their own (older, Qt 5) `copyq` stays available
from the distribution.

Where a distribution already ships the same CopyQ version (Debian Forky and
Sid had 17.0.0 when this repo started), apt keeps the distribution's package:
versions here end in `~griffo`, which sorts below the distribution's own
build of the same version. A newer upstream release lands here first.

Supported architectures:
- amd64 (x86_64) - All supported distributions
- arm64 (aarch64) - All supported distributions

Upstream publishes no Linux packages (only an AppImage). Each release is
compiled here from the tag with Debian's own packaging recipe, natively on
amd64 and arm64 runners, in Debian 13 (the oldest suite with Qt >= 6.5 and
KDE Frameworks 6), and one set of packages per architecture is shared by
every suite (`copyq_<version>-<build>~griffo_<arch>.deb`).

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the CopyQ source code, see
[CopyQ](https://github.com/hluk/CopyQ).

## Install/Update

### The Debian way

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.gpg -o /etc/apt/keyrings/deb.gaofn.xyz.gpg
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.sources -o /etc/apt/sources.list.d/deb.gaofn.xyz.sources
# Debian 12 (bookworm): fetch deb.gaofn.xyz-bookworm.sources instead
sudo apt update
sudo apt install -y copyq
```

### Manual Installation

1. Download `copyq` and `copyq-plugins` for your architecture (and
   optionally `copyq-doc`) from the
   [Releases](https://github.com/gaofengnan/copyq-debian/releases) page.
2. Install them together with apt, so the dependencies are pulled in.

```sh
sudo apt install ./copyq_<version>_<arch>.deb ./copyq-plugins_<version>_<arch>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

The build compiles natively, so build each architecture on a host of that
architecture. It needs Docker.

### Build for single architecture
```sh
./build.sh <copyq_version> <build_version> <architecture>
# Example: ./build.sh 17.0.0 1 amd64
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64)

## Disclaimer

- This repo is not open for issues related to CopyQ. This repo is only for _unofficial_ Debian packaging.
