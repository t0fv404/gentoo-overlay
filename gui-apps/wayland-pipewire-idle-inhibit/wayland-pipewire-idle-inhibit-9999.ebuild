# Copyright 2026 t0fv404
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {20..23} )
RUST_MIN_VER="1.88.0"

inherit cargo git-r3 llvm-r2 systemd

DESCRIPTION="Inhibit idle when media plays through PipeWire"
HOMEPAGE="https://github.com/rafaelrc7/wayland-pipewire-idle-inhibit"
EGIT_REPO_URI="https://github.com/rafaelrc7/wayland-pipewire-idle-inhibit.git"
EGIT_BRANCH="master"

LICENSE="GPL-3"
# Licenses of bundled Rust dependencies.
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD ISC MIT MPL-2.0
	Unicode-3.0 ZLIB
"
SLOT="0"

DEPEND="media-video/pipewire:="
RDEPEND="${DEPEND}"
BDEPEND="
	virtual/pkgconfig
	$(llvm_gen_dep '
		llvm-core/clang:${LLVM_SLOT}
		llvm-core/llvm:${LLVM_SLOT}
	')
"

pkg_setup() {
	llvm-r2_pkg_setup
	rust_pkg_setup
}

src_unpack() {
	git-r3_src_unpack
	cd "${S}" || die
	cargo_live_src_unpack
}

src_configure() {
	# pipewire-sys and libspa-sys use bindgen at build time.
	local llvm_config="$(get_llvm_prefix -b)/bin/llvm-config"
	LIBCLANG_PATH=$("${llvm_config}" --libdir) || die
	export LIBCLANG_PATH
	cargo_src_configure --frozen
}

src_install() {
	dobin "$(cargo_target_dir)/${PN}"
	systemd_douserunit "${PN}.service"
	dodoc README.md
}
