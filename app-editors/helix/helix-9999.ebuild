# Copyright 2024-2026 Gentoo Authors
# Copyright 2026 t0fv404
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.90"

inherit cargo desktop git-r3 shell-completion xdg

DESCRIPTION="A post-modern text editor (Erasin's fork)"
HOMEPAGE="https://helix-editor.com/ https://github.com/erasin/helix"
EGIT_REPO_URI="https://github.com/erasin/helix.git"
EGIT_BRANCH="local-dev"

# The installed AppStream metadata is CC0-1.0.
LICENSE="MPL-2.0 CC0-1.0"
# Licenses of bundled Rust dependencies.
LICENSE+=" Apache-2.0 BSD ISC MIT Unicode-DFS-2016 ZLIB"
SLOT="0"
# Upstream's full suite expects built grammars and Git history.
RESTRICT="test"

RDEPEND="dev-vcs/git"

src_unpack() {
	git-r3_src_unpack
	cd "${S}" || die
	cargo_live_src_unpack
}

src_prepare() {
	default
	# Drop forced static linking and the fork's musl cross-linker settings.
	# Keep the generic tokio_unstable config.
	sed -i '/^\[target\..*-unknown-linux-musl\]/,/^]/d' \
		.cargo/config.toml || die
}

src_configure() {
	export HELIX_DEFAULT_RUNTIME="${EPREFIX}/usr/share/${PN}/runtime"
	# Do not contact grammar repositories from the sandboxed build phase.
	export HELIX_DISABLE_AUTO_GRAMMAR_BUILD=1
	cargo_src_configure --frozen
}

src_install() {
	dobin "$(cargo_target_dir)/hx"

	rm -rf runtime/grammars || die
	insinto "/usr/share/${PN}"
	doins -r runtime

	doicon -s 256x256 contrib/helix.png
	domenu contrib/Helix.desktop
	insinto /usr/share/metainfo
	doins contrib/Helix.appdata.xml
	newbashcomp contrib/completion/hx.bash hx
	newzshcomp contrib/completion/hx.zsh _hx
	dofishcomp contrib/completion/hx.fish

	dodoc README.md CHANGELOG.md
}

pkg_postinst() {
	xdg_pkg_postinst
	einfo "Tree-sitter parsers are not bundled. With Git and a C/C++ toolchain,"
	einfo "run as your regular user: hx --grammar fetch && hx --grammar build"
}
