# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="An open-source AI agent that lives in your terminal."
HOMEPAGE="https://github.com/QwenLM/qwen-code"

SRC_URI="
	amd64? ( https://github.com/QwenLM/qwen-code/releases/download/v${PV}/qwen-code-linux-x64.tar.gz -> ${P}.amd64.tar.gz )
	arm64? ( https://github.com/QwenLM/qwen-code/releases/download/v${PV}/qwen-code-linux-arm64.tar.gz -> ${P}.arm64.tar.gz )
"
S=${WORKDIR}/qwen-code

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="
	net-libs/nodejs
	sys-apps/ripgrep
"

src_compile() {
	:
}

src_install() {
	insinto /usr/$(get_libdir)/node_modules/@${PN}/${PN}/vendor
	doins -r lib/vendor/tree-sitter
	insinto /usr/$(get_libdir)/node_modules/@${PN}/${PN}
	doins -r lib/{chunks,locales,vendor/tree-sitter}
	insopts -m0755
	doins lib/cli.js

	dodoc README.md

	dosym "../$(get_libdir)/node_modules/@${PN}/${PN}/cli.js" "${EPREFIX}/usr/bin/qwen"
}
