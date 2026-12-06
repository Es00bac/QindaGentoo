# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v3 or later

EAPI=8

inherit cmake optfeature xdg

DESCRIPTION="QindaQt Office: documents, sheets, slides, notes, mail, books, databases, plans"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# -r1: the same QindaOffice commit as p20261121 (e9508ac, public in
# https://github.com/Es00bac/QindaOffice), built from public archives so anyone can
# install it. GitHub's commit archive does not contain the QXlsx submodule, so the
# QXlsx commit the tree pins (4e82d6c, https://github.com/QtExcel/QXlsx) is fetched
# separately and placed in third_party/QXlsx, exactly where tools/make-dist.sh vendored it.
# The unpacked result was compared file by file with the p20261121 archive: the only
# difference is that archive's .dist-commit marker, which nothing in the build reads.
# Nothing in the build reads Git metadata, and every file is fetched before the build,
# so FEATURES=network-sandbox still works. Application code and dependencies are unchanged.
QINDAOFFICE_COMMIT="e9508ac308458b357e48a5ce1e5d031205654319"
QXLSX_COMMIT="4e82d6c0726dcc39020cc5491d0de77f787c18ef"
SRC_URI="
	https://github.com/Es00bac/QindaOffice/archive/${QINDAOFFICE_COMMIT}.tar.gz -> ${PF}.gh.tar.gz
	https://github.com/QtExcel/QXlsx/archive/${QXLSX_COMMIT}.tar.gz -> qxlsx-${QXLSX_COMMIT}.tar.gz
"
S="${WORKDIR}/QindaOffice-${QINDAOFFICE_COMMIT}"

LICENSE="GPL-3+ Apache-2.0 MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+charts +libreoffice"

# gui-wm/qindaqt-desktop owns the QindaQt global-menu static archives, the
# design-token and theme libraries and their headers, which office_quick
# links (no CMake package configs are installed for them, hence the
# find_library use in CMakeLists.txt). dev-libs/qindatk is the toolkit the
# whole suite's UI is built from (M31, D-031) and dev-qt/qtdeclarative the
# QtQuick it needs.
#
# qtbase[cups] supplies the native print backend; the independent printing
# component supplies its scheduler, filters, discovery and installed drivers.
# qtbase[widgets] stays: nothing in the suite is a QWidget any more, but
# QtPrintSupport links QtWidgets and the suite prints through QPrinter.
#
# USE=charts drives QQO_WITH_CHARTS, QindaCalc's chart feature. The
# charts are drawn by the suite's own ChartItem (D-036), so the flag no
# longer pulls dev-qt/qtcharts. Qt Svg is required: the suite ships its
# icons as scalable SVG only.
#
# 0.1.0_p20260925 (M40-M51) adds QindaMail, QindaBooks, QindaBase, QindaDiagram
# and QindaPlan and moves every app to the QindaTK ribbon:
#   - dev-libs/qindatk-0.1.0-r7: Ribbon v2, the mail/calendar providers
#     (POP3, IMAP folders, CalDAV discovery, iCalendar feeds), the calendar
#     grid and the icons the new apps use;
#   - qtbase[sql,sqlite]: QindaBooks keeps its company file in SQLite
#     through QtSql; the QSQLITE driver is loaded at RUN time, so a Qt
#     without it builds, links and then fails on the first open;
#   - dev-db/sqlite: QindaBase talks to SQLite directly and needs the
#     session extension and column metadata; Gentoo's sqlite always builds
#     both (--enable-session, SQLITE_ENABLE_COLUMN_METADATA), and configure
#     fails with a clear message on a SQLite without them;
#   - qtbase[ssl]: mail, calendar, Mercury and Stripe talk TLS only (D-043,
#     D-048); dev-libs/qtkeychain holds every token and password (D-052),
#     through libsecret or KWallet;
#   - qtbase[concurrent]: QindaCalc loads workbooks on a worker thread.
# 0.1.0_p20260926 (QindaOffice d0a0b2c, D-053): recovered documents no
# longer re-journal under a fresh key (QindaWrite reopened every discarded
# untitled document, more each launch); QindaNote types dark ink on paper
# on dark themes and takes touch — one finger inks, two fingers zoom and
# pan — which needs dev-libs/qindatk-0.1.0-r8 (D-304).
# -r1 (QindaOffice ce86fcc): a restored window drops any journal key it
# took while being built, and clean documents never journal — QindaWrite
# still re-saved every recovered document under a second key, so Discard
# never made it stay gone.
# -r2 (QindaOffice bd25fca, D-054): the global menu export holds changes
# while its window is inactive — the panel closed every Office menu the
# instant it opened, because opening it flipped Paste/Undo and republished.
# -r3 (QindaOffice 0400b81): dock panel toggles no longer bounce between the
# View action and the dock (a QML binding loop in Note, Write, Calc, Show).
# -r4 (QindaOffice 0fbb89d, D-055): unsaved documents from an earlier run are
# offered in ONE Recovered Documents dialog (instead of one window each);
# discarding — or just closing the dialog — makes them stay gone.
# 0.1.0_p20260927 (QindaOffice 980d85d, M52, D-057): QindaNote live notes —
# speech from the microphone, the desktop's output or both becomes notes a
# model keeps revising on the page. New dependencies:
#   - dev-qt/qtwebsockets: ElevenLabs realtime speech-to-text (office_speech);
#   - media-video/pipewire: capture runs pw-record (the sink monitor for
#     desktop audio, which QtMultimedia cannot open);
#   - installs /usr/libexec/qindaoffice/qindaoffice-whisper, the local
#     Whisper helper; faster-whisper and its models are optional (below).
# -r1 (QindaOffice b72c0ec, M53, D-058): the assistant edits documents in
# Write, Calc, Show and Note itself (one undo step, Undo change), pasted
# replies in QindaNote render as markdown, and live notes get a Detail
# slider (condensed by default). No new dependencies.
# -r2 (QindaOffice 428a49d, M54, D-059): live notes open a session setup
# first — kind of session (lecture, meeting, interview, tutorial, talk),
# what to focus on and leave out, which sections to keep, and custom
# instructions. No new dependencies.
# -r3 (QindaOffice e938dc7, M55, D-060): "Who said what" — speaker-labelled
# live notes through ElevenLabs batch diarization; Laya's yes/no answers
# are read correctly. No new dependencies.
# -r4 (QindaOffice 14d3f3c, M56, D-061): live notes round two — the "this
# matters" flag, prep material and series memory, the kept recording with
# replay (dev-qt/qtmultimedia[qml]), the Session Review panel, action items
# handed to QindaMail as tasks, study pages, export, split by topic, silence
# handling, screen capture (kde-plasma/spectacle, optional), usage meter.
# 0.1.0_p20260929 (M58, D-064): live Calc agent state, native session grants,
# CLI/MCP edits, revision checks, receipts and named undo. QindaTK r13 owns
# the agent SDK and Python-standard-library qinda-agent client.
# -r1 (M57/M59, D-063/D-065): organised live notes, technical/planning/
# troubleshooting structures, source-bound reviewed follow-ups, transcript
# answers and the live Note CLI/MCP provider. No new dependencies.
# 2026-10-04: restore typed native imported Mail credentials (D-067),
# route Sign in through each window's account dialog, and show failures.
# Keep the native QtKeychain backend available in every installation.
# 2026-10-10-r2: integrated Office parity milestones M88-M98,
# native Word equations, graphics and references, and the shared r18
# toolkit controls. The long-document viewport keeps r17 focus reveal.
# -r2 keeps the r1 application code and corrects the Mail host test catalogue
# before exact-source test qualification.
# -r3 ships reviewed printing discovery, range handling and failure feedback.
# 0.1.0_p20261015 (QindaOffice 141dd45, D-111/D-112): Mail reads the native
# keyring's imported KWallet Passwords in KWallet 6's UTF-8 form as well as
# the older QDataStream form, so imported IMAP accounts sign in, sync and
# download message sources for HTML reading again. A Gmail account using an
# app password is mail only instead of asking to sign in for its Google
# calendar forever. No new dependencies.
#
# 0.1.0_p20261019 (QindaOffice c3b1765, D-113): dialogs that stay up after
# their own accept now reopen after T.Dialog's close. Before, Qt 6.11 emitted
# accepted() first, and the close undid the open(). Mail's Account settings
# kept vanishing on Test and save, so a Gmail app password could never be
# saved. 45 dialogs in Mail, Write, Plan, Base and Books lost save errors or
# their next step the same way. Built and tested against the installed
# dev-libs/qindatk-0.1.0-r18. No new dependencies.
#
# 0.1.0_p20261020 (QindaOffice 12f2328, D-114): one Google sign-in now covers
# mail, calendar, contacts, Google Tasks and Google Drive. QindaMail syncs Tasks
# both ways. Every document app gains File > Open from Google Drive and Save to
# Google Drive (new libs/office_cloud, Qt Core/Network only). Mail imports the
# owner's own Google OAuth client file, since the suite ships none (D-043).
# Built and tested on qinda against dev-libs/qindatk-0.1.0-r19 (subslot 0/18).
# No new dependencies.
#
# 0.1.0_p20261103 (QindaOffice 365639a, D-115 to D-125, D-131): QindaCalc's
# Excel-parity program, first build (docs/plans/excel-parity.md). Excel cell
# formatting kept and drawn (border styles, fills, alignment, rich text, tab
# colours); about 170 more worksheet functions (bonds, engineering, the
# statistics, LAMBDA and the 365 formula language); 3-D and external
# references with Edit Links; the Formulas tab; charts on one DrawingML model
# shared with Show and Write (new libs/office_chart); Paste Special, AutoFill,
# Insert/Delete Cells, Go To Special, Find and Replace, sheet grouping; Format
# Cells, cell and table styles, Format Painter; the Sort dialog, AutoFilter
# menus, Advanced Filter, Subtotal, Forecast Sheet, the Analysis ToolPak and
# refreshable text imports; VBA macros that run only with the owner's consent
# (new libs office_cfb, vba_project, vba_runtime, calc_vba; Qt Core only).
# Built and tested on qinda against dev-libs/qindatk-0.1.0-r19 (subslot
# 0/18). No new dependencies.
# 0.1.0_p20261105: finish the in-flight Excel-parity components: native
# drawings and rich text, shared object stacking, modern chart data and
# compatibility images, calculated PivotTable items and native slicers/timelines,
# editable Page Layout, workbook views/templates, Options and proofing.
# The broader Excel feature backlog remains open. Apache-2.0 covers the
# vendored DrawingML preset definitions; MIT covers QXlsx.
# 0.1.0_p20261111 (D-157): QindaBooks current-service agent control,
# accountant navigation/centers and credit/refund workflows. The typed
# semantic query SDK requires QindaTK r22 (D-362); ABI remains 0/18.
# Full Enterprise/Advanced feature parity remains in progress.
# 0.1.0_p20261121 (QindaOffice e9508ac, D-158): QindaMail native Google
# Calendar REST v3 sync (gcal protocol in libs/mail_google) with
# multi-calendar discovery, two-way recurrence/override writes, If-Match
# conflict handling and consent-gap isolation; Gmail localized \All archive,
# Google Tasks routing priority, AccountDialog Workspace/legacy-CalDAV
# handling and sign-in cancellation. Built and tested on qinda against
# dev-libs/qindatk-0.1.0-r26 (subslot 0/18). No new dependencies.
RDEPEND="
	>=gui-wm/qindaqt-desktop-0.1.0_pre20260907-r1:=
	>=dev-libs/qindatk-0.1.0-r22:0/18
	>=dev-qt/qtbase-6.11:6=[concurrent,cups,dbus,gui,network,sql,sqlite,ssl,widgets]
	>=dev-qt/qtdeclarative-6.11:6=
	>=dev-qt/qtsvg-6.11:6=
	>=dev-qt/qtwebsockets-6.11:6=
	>=dev-qt/qtmultimedia-6.11:6=[qml]
	media-video/pipewire
	>=kde-frameworks/karchive-6.0:6=
	>=kde-frameworks/sonnet-6.0:6=
	dev-libs/qtkeychain:=[keyring]
	>=dev-db/sqlite-3.50:3
	app-text/poppler[qt6]
	libreoffice? ( app-office/libreoffice )
"
DEPEND="${RDEPEND}"
# The scheduler, filters and drivers are needed by installed applications only.
RDEPEND+=" >=net-print/qindaqt-printing-1"
BDEPEND="
	virtual/pkgconfig
"

src_prepare() {
	# GitHub's archive holds an empty directory where the QXlsx submodule goes.
	if [[ -d third_party/QXlsx ]]; then
		rmdir third_party/QXlsx || die "third_party/QXlsx is not empty"
	fi
	mv "${WORKDIR}/QXlsx-${QXLSX_COMMIT}" third_party/QXlsx || die "QXlsx archive missing"
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=OFF
		-DQQO_WITH_CHARTS=$(usex charts ON OFF)
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install
	# QXlsx is linked privately; its upstream install rules are excluded.
	insinto /usr/share/licenses/QindaOffice/QXlsx
	doins third_party/QXlsx/LICENSE
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "Access .mdb/.accdb import in QindaBase" app-office/mdbtools
	optfeature "local Whisper speech-to-text for QindaNote live notes" \
		"dev-python/faster-whisper app-accessibility/faster-whisper-models"
	optfeature "reusing Gabbee's ElevenLabs key (Secret Service lookup)" app-crypt/libsecret
	optfeature "screen capture for live notes (slides to image-reading models)" kde-plasma/spectacle
}
