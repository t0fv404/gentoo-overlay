# Copyright 2026 t0fv404
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit flag-o-matic git-r3 go-module pam systemd

DESCRIPTION="TTY display manager for Xorg and Wayland sessions"
HOMEPAGE="https://github.com/tvrzna/emptty"
EGIT_REPO_URI="https://github.com/tvrzna/emptty.git"
EGIT_BRANCH="master"
EGIT_MIN_CLONE_TYPE="single+tags"

LICENSE="MIT BSD BSD-2"
SLOT="0"
IUSE="X +openrc systemd"

DEPEND="sys-libs/pam:="
RDEPEND="
	${DEPEND}
	sys-apps/dbus
	sys-auth/pambase
	X? (
		sys-apps/util-linux
		x11-apps/xauth
		x11-base/xorg-server
	)
"

PATCHES=( "${FILESDIR}/emptty-test-tempdir.patch" "${FILESDIR}/emptty-test-no-terminal-output.patch" )

src_unpack() {
	git-r3_src_unpack
	export GOTOOLCHAIN=local
	if [[ -n ${EVCS_OFFLINE} ]]; then
		export GOPROXY=off GOSUMDB=off
	fi
	go-module_live_vendor
	export GOPROXY=off GOSUMDB=off
}

src_configure() {
	# Keep PAM via cgo; musl's UTMP/WTMP implementation is a stub.
	export CGO_ENABLED=1
	tags=()
	use elibc_musl && tags+=( -tags noutmp )
	filter-lto
	go-module_src_configure
}

src_compile() {
	local version
	version=$(git describe --tags --always) || die
	ego build -mod=vendor "${tags[@]}" \
		-ldflags "-X github.com/tvrzna/emptty/src.buildVersion=${version}" \
		-o "${T}/emptty" .
}

src_test() {
	ego test -mod=vendor "${tags[@]}" ./...
}

src_install() {
	dobin "${T}/emptty"
	doman res/emptty.1
	dodoc README.md SAMPLES.md
	newdoc vendor/github.com/msteinert/pam/v2/LICENSE LICENSE.go-pam

	# Use Gentoo's login stack without the upstream passwordless-group shortcut.
	cat > "${T}/emptty.pam" <<-EOF || die
		#%PAM-1.0
		auth     include system-local-login
		account  include system-local-login
		password include system-local-login
		session  include system-local-login
	EOF
	newpamd "${T}/emptty.pam" emptty

	insinto /etc/emptty
	doins res/conf
	insopts -m0744
	doins res/motd-gen.sh

	if use openrc; then
		newinitd res/openrc-service emptty
	fi
	if use systemd; then
		systemd_newunit res/systemd-service emptty.service
	fi
}

pkg_postinst() {
	elog "Check /etc/emptty/conf and make sure its TTY is unused."
	if use openrc; then
		elog "On OpenRC, test 'rc-service emptty start' before enabling it."
	fi
	if use systemd; then
		elog "On systemd, test 'systemctl start emptty.service' before enabling it."
	fi
}
