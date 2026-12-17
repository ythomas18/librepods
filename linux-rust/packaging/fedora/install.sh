#!/usr/bin/env bash
# LibrePods (Rust version) installer for Fedora.
# Compiles with cargo, packages an RPM and installs it with dnf.
#
#   ./install.sh              build + install (or upgrade)
#   ./install.sh --build-only build the RPM into dist/ without installing
#   ./install.sh --uninstall  remove LibrePods
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUST_DIR="$(cd "$HERE/../.." && pwd)"
REPO_DIR="$(cd "$RUST_DIR/.." && pwd)"
SPEC="$HERE/librepods.spec"
DIST="$REPO_DIR/dist"

c_blue=$'\e[1;34m'; c_green=$'\e[1;32m'; c_red=$'\e[1;31m'; c_off=$'\e[0m'
step() { echo "${c_blue}==>${c_off} $*"; }
ok()   { echo "${c_green}✔${c_off} $*"; }
die()  { echo "${c_red}✘ $*${c_off}" >&2; exit 1; }

[[ -f /etc/fedora-release ]] || die "Ce script est prévu pour Fedora."
[[ $EUID -ne 0 ]] || die "Lance-le en utilisateur normal (sudo sera demandé si besoin)."

MODE="install"
case "${1:-}" in
    --uninstall)  MODE="uninstall" ;;
    --build-only) MODE="build" ;;
    "" ) ;;
    *) die "Option inconnue : $1" ;;
esac

if [[ $MODE == uninstall ]]; then
    step "Arrêt de LibrePods"
    pkill -x librepods 2>/dev/null || true
    step "Désinstallation"
    sudo dnf remove -y librepods
    ok "LibrePods a été désinstallé (réglages conservés dans ~/.config/librepods)."
    exit 0
fi

VERSION="$(sed -n 's/^Version:[[:space:]]*//p' "$SPEC")"
SNAPSHOT="$(date +%Y%m%d%H%M)"

step "Installation des dépendances de compilation"
sudo dnf install -y rpm-build cargo rust gcc pkgconf-pkg-config \
    dbus-devel pulseaudio-libs-devel

# Prefer a rustup toolchain if the user has one (often newer than Fedora's)
if [[ -x "$HOME/.cargo/bin/cargo" ]]; then
    export PATH="$HOME/.cargo/bin:$PATH"
fi
step "Compilation avec $(cargo --version) (la première fois prend plusieurs minutes)"
(cd "$RUST_DIR" && cargo build --release --locked) || die \
"La compilation a échoué. Si l'erreur parle de la version de Rust, installe une version récente :
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
puis relance ce script."

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}

step "Création du paquet RPM ($VERSION-$SNAPSHOT)"
rpmbuild -bb "$SPEC" \
    --define "_topdir $WORK" \
    --define "snapshot $SNAPSHOT" \
    --define "srcdir $RUST_DIR"

mkdir -p "$DIST"
RPM="$(find "$WORK/RPMS" -name "librepods-$VERSION-*.rpm" | head -n1)"
[[ -n $RPM ]] || die "RPM introuvable après la compilation."
cp "$RPM" "$DIST/"
RPM="$DIST/$(basename "$RPM")"
ok "Paquet créé : $RPM"

[[ $MODE == build ]] && exit 0

step "Installation du paquet"
pkill -x librepods 2>/dev/null || true
sudo dnf install -y "$RPM"

ok "LibrePods (Rust) est installé. Lance-le depuis le menu des applications ou avec : librepods"
echo "   Raccourcis : librepods-ctl help"
echo "   Pour désinstaller : $0 --uninstall"
