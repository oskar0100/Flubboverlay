# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

DESCRIPTION="Custom Discord client with improved linux support"
HOMEPAGE="https://vesktop.dev/"
SRC_URI="https://github.com/Vencord/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/Vesktop-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
RESTRICT="network-sandbox strip"

RDEPEND="
    app-accessibility/at-spi2-core:2
	dev-libs/expat
	dev-libs/glib:2
    dev-libs/nspr
    dev-libs/nss
    media-libs/alsa-lib
    media-libs/mesa
    net-print/cups
    sys-apps/dbus
    x11-libs/cairo
    x11-libs/gtk+:3
    x11-libs/libdrm
    x11-libs/libX11
    x11-libs/libXcomposite
    x11-libs/libXdamage
    x11-libs/libXext
    x11-libs/libXfixes
    x11-libs/libXrandr
    x11-libs/libxcb
    x11-libs/libxkbcommon
    x11-libs/pango
    "
DEPEND="dev-libs/glib:2"
BDEPEND="
    net-libs/nodejs
	net-misc/curl
	sys-apps/pnpm-bin
	virtual/pkgconfig
    "

src_compile() {
    pnpm install --frozen-lockfile || die
    pnpm buildLibVesktop || die
    pnpm build || die
    pnpm exec electron-builder --linux dir --$(usex arm64 arm64 x64) || die
}



QA_PREBUILT="opt/Vesktop/*"

src_install() {
	local dir="dist/linux-unpacked"
	use arm64 && dir="dist/linux-arm64-unpacked"

	dodir /opt/Vesktop
	cp -a "${dir}"/. "${ED}"/opt/Vesktop/ || die
	fperms 4755 /opt/Vesktop/chrome-sandbox

	dosym -r /opt/Vesktop/vesktop /usr/bin/vesktop
	newicon -s scalable build/icon.svg vesktop.svg
	make_desktop_entry vesktop Vesktop vesktop "Network;InstantMessaging;Chat"
}