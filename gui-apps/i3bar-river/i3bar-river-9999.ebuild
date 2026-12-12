# Copyright 2026 t0fv404
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.87.0"

inherit cargo git-r3

DESCRIPTION="i3bar-compatible status bar for Wayland compositors"
HOMEPAGE="https://github.com/MaxVerevkin/i3bar-river"
EGIT_REPO_URI="https://github.com/MaxVerevkin/i3bar-river.git"
EGIT_BRANCH="master"

LICENSE="GPL-3"
# Licenses of bundled Rust dependencies.
LICENSE+=" Apache-2.0 Apache-2.0-with-LLVM-exceptions MIT Unicode-3.0"
SLOT="0"
IUSE="+hyprland +niri +river"

DEPEND="
	dev-libs/glib:2
	x11-libs/cairo[glib]
	x11-libs/pango
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

src_unpack() {
	git-r3_src_unpack
	cd "${S}" || die
	cargo_live_src_unpack
}

src_configure() {
	# Leave binary stripping to Portage instead of Cargo's release profile.
	export CARGO_PROFILE_RELEASE_STRIP=none
	local myfeatures=(
		$(usev hyprland)
		$(usev niri)
		$(usev river)
	)
	cargo_src_configure --frozen --no-default-features
}

src_install() {
	dobin "$(cargo_target_dir)/${PN}"
	dodoc README.md
}
