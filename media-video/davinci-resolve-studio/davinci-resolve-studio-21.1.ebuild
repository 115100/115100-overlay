# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop udev xdg-utils

DESCRIPTION="A comprehensive solution for editing, color, effects, audio and more"
HOMEPAGE="https://www.blackmagicdesign.com/products/davinciresolve"

SRC_URI="
	https://sw.blackmagicdesign.com/DaVinciResolve/v${PV}/DaVinci_Resolve_Studio_${PV}_Linux.zip -> ${P}.zip
"

LICENSE="bmd-davinci-resolve"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="strip"

RDEPEND="
	dev-cpp/tbb
	dev-db/sqlite:3
	dev-libs/glib:2
	dev-libs/openssl:0/3
	dev-qt/qtwebengine:6
	llvm-runtimes/libcxx
	media-libs/libwebp
	net-misc/curl
	virtual/libcrypt:=
	virtual/libudev
"

BDEPEND="
	app-arch/unzip
	dev-db/sqlite:3
"

DESTDIR="/opt/resolve"

# Adapted from makeresolvdev: process_21, process_braw
src_unpack() {
	default_src_unpack
	./DaVinci_Resolve_Studio_${PV}_Linux.run --appimage-extract
	rm DaVinci_Resolve_Studio_${PV}_Linux.run Linux_Installation_Instructions.html
	mv squashfs-root "${S}" || die
	cd "${S}/share/panels" || die
	unpack "${S}/share/panels/dvpanel-framework-linux-x86_64.tgz"
}

src_prepare() {
	find "${S}" -name libQt6WebEngineCore.so.6 -delete
	rm "${S}/bin/ResolvePython"
	rm "${S}/bin/sqlite3"
	rm "${S}/libs/libc++"*
	rm "${S}/libs/libcrypto"*
	rm "${S}/libs/libcurl"*
	rm "${S}/libs/libgio"*
	rm "${S}/libs/libglib"*
	rm "${S}/libs/libgmodule"*
	rm "${S}/libs/libgobject"*
	rm "${S}/libs/libsharpyuv"*
	rm "${S}/libs/libssl"*
	rm "${S}/libs/libtbbmalloc"*
	rm "${S}/libs/libwebp"*
	default
}

src_install() {
	insinto ${DESTDIR}

	diropts -m0777
	keepdir "/var/BlackmagicDesign/DaVinci Resolve"
	keepdir ${DESTDIR}/.license
	keepdir ${DESTDIR}/Extras
	keepdir ${DESTDIR}/Fairlight
	keepdir ${DESTDIR}/Immersive
	keepdir ${DESTDIR}/easyDCP
	diropts -m0755

	doins -r "Apple Immersive"
	doins -r Control
	doins -r Certificates

	doins -r "DaVinci Control Panels Setup"
	fperms +x "${DESTDIR}/DaVinci Control Panels Setup/DaVinci Control Panels Setup"
	fperms +x "${DESTDIR}/DaVinci Control Panels Setup/QtWebEngineProcess"

	doins -r Developer
	fperms +x "${DESTDIR}/Developer/OGraf HTML Templates/Scripts/prepare-drfx.py"
	fperms +x "${DESTDIR}/Developer/OGraf HTML Templates/Scripts/build-dotograf.sh"
	fperms +x "${DESTDIR}/Developer/Scripting/Examples/"
	for f in Developer/Scripting/Examples/*.py; do
		fperms +x "${DESTDIR}/${f}"
	done

	doins -r docs

	doins -r "Fairlight Studio Utility"
	fperms +x "${DESTDIR}/Fairlight Studio Utility/Fairlight Studio Utility"

	doins -r Fusion
	doins -r graphics

	doins -r libs
	fperms +x "${DESTDIR}/libs/Fusion/fuscript"

	doins -r LUT

	# Linked against qt5 which is deader than dead
	# doins -r Onboarding
	# fperms +x "${DESTDIR}/Onboarding/DaVinci_Resolve_Welcome"

	doins -r plugins
	doins -r "Technical Documentation"
	doins -r UI_Resource

	insinto ${DESTDIR}/scripts
	insopts -m0755
	doins scripts/script.checkfirmware
	doins scripts/script.getlogs.v4
	doins scripts/script.start
	insopts -m0644

	insinto ${DESTDIR}/share
	doins share/default-config.dat
	doins share/default_cm_config.bin
	doins share/log-conf.xml
	doins share/remote-monitor-log-conf.xml

	insinto ${DESTDIR}/libs
	doins share/panels/*.so

	insinto ${DESTDIR}
	doins -r BlackmagicRAWPlayer
	fperms +x ${DESTDIR}/BlackmagicRAWPlayer/BlackmagicRAWPlayer
	doins -r BlackmagicRAWSpeedTest
	fperms +x ${DESTDIR}/BlackmagicRAWSpeedTest/BlackmagicRAWSpeedTest

	shopt -s globstar

	insopts -m0755
	exeinto ${DESTDIR}/bin
	doins -r bin
	for f in bin/**/*.conf; do
		fperms 0644 "${DESTDIR}/${f}"
	done
	dosym -r "$(equery files --filter=cmd dev-db/sqlite:3)" "${DESTDIR}/bin/sqlite3"
	insopts -m0644

	for f in "${D}"/**/*.plugin "${D}"/**/*.so*; do
		fperms +x "${f#${D}}"
	done

	shopt -u globstar

	newicon -s 128 -c mimetypes graphics/DV_ResolveBin.png application-x-resolvebin.png
	newicon -s 128 -c mimetypes graphics/DV_ResolveProj.png application-x-resolveproj.png
	newicon -s 128 -c mimetypes graphics/DV_TemplateBundle.png application-x-resolvetemplatebundle.png
	newicon -s 128 -c mimetypes graphics/DV_ServerAccess.png application-x-resolvedbkey.png
	newicon -s 128 graphics/DV_Resolve.png dv-resolve.png
	newicon -s 128 graphics/DV_Panels.png dv-panels.png
	newicon -s 128 graphics/Remote_Monitoring.png bm-remote-monitoring.png
	make_desktop_entry --eapi9 \
		"${DESTDIR}/bin/resolve" \
		-a '%u' \
		-n "DaVinci Resolve" \
		-d com.blackmagicdesign.resolve \
		-c AudioVideo \
		-C 'Revolutionary new tools for editing, visual effects, color correction and professional audio post production, all in a single application!' \
		-i dv-resolve \
		-e Path=${DESTDIR} \
		-e Terminal=false \
		-e 'MimeType=application/x-resolveproj;' \
		-e StartupNotify=true
	make_desktop_entry --eapi9 \
		"${DESTDIR}/DaVinci Control Panels Setup/DaVinci Control Panels Setup" \
		-n "DaVinci Control Panels Setup" \
		-d com.blackmagicdesign.resolve-Panels \
		-c AudioVideo \
		-C 'Connect, update and manage hardware control surfaces' \
		-i dv-panels \
		-e Path=${DESTDIR} \
		-e Terminal=false \
		-e StartupNotify=true
	make_desktop_entry --eapi9 \
		"${DESTDIR}/bin/Blackmagic Remote Monitor" \
		-n 'Live stream from supported Blackmagic products to multiple computers' \
		-d com.blackmagicdesign.resolve-DaVinciRemoteMonitoring \
		-c AudioVideo \
		-C "" \
		-i bm-remote-monitoring \
		-e Path=${DESTDIR} \
		-e Terminal=false \
		-e StartupNotify=true
	insinto /usr/share/mime/packages
	doins share/resolve.xml

	newicon -s 256 graphics/blackmagicraw-player_256x256_apps.png blackmagicraw-player.png
	newicon -s 256 graphics/blackmagicraw-speedtest_256x256_apps.png blackmagicraw-speedtest.png
	newicon -s 256 -c mimetypes graphics/application-x-braw-clip_256x256_mimetypes.png application-x-braw-clip.png
	newicon -s 256 -c mimetypes graphics/application-x-braw-sidecar_256x256_mimetypes.png application-x-braw-sidecar.png
	newicon -s 48 -c mimetypes graphics/application-x-braw-clip_48x48_mimetypes.png application-x-braw-clip.png
	newicon -s 48 -c mimetypes graphics/application-x-braw-sidecar_48x48_mimetypes.png application-x-braw-sidecar.png
	make_desktop_entry --eapi9 \
		"${DESTDIR}/BlackmagicRAWPlayer/BlackmagicRAWPlayer" \
		-a '%f' \
		-n "Blackmagic RAW Player" \
		-d com.blackmagicdesign.rawplayer \
		-c AudioVideo \
		-C "Decode and play back Blackmagic RAW video files" \
		-i blackmagicraw-player \
		-e Terminal=false \
		-e 'MimeType=application/x-braw-clip;application/x-braw-sidecar' \
		-e StartupNotify=true
	make_desktop_entry --eapi9 \
		"${DESTDIR}/BlackmagicRAWSpeedTest/BlackmagicRAWSpeedTest" \
		-n "Blackmagic RAW Speed Test" \
		-d com.blackmagicdesign.rawspeedtest \
		-c AudioVideo \
		-C "CPU and GPU benchmarking tool to test decoding speed of Blackmagic RAW frames" \
		-i blackmagicraw-speedtest \
		-e Terminal=false \
		-e StartupNotify=true
	insinto /usr/share/mime/packages
	doins share/blackmagicraw.xml

	udev_dorules "${FILESDIR}/75-sdx.rules"
	udev_dorules "share/etc/udev/rules.d/99-BlackmagicDevices.rules"
	udev_dorules "share/etc/udev/rules.d/99-ResolveKeyboardHID.rules"

	fperms a+rw "${DESTDIR}/Apple Immersive"
	fperms a+rw "${DESTDIR}/LUT"
	for f in "${D}"${DESTDIR}/LUT/*/; do
		fperms a+rw "${f#${D}}"
	done
}

pkg_postrm() {
	udev_reload
	xdg_desktop_database_update
	xdg_mimeinfo_database_update
}

pkg_postinst() {
	udev_reload
	xdg_desktop_database_update
	xdg_mimeinfo_database_update
}
