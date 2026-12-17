#!/usr/bin/env bash
# LibrePods installer for Fedora.
# Builds an RPM from this repository and installs it with dnf.
#
#   ./install.sh              build + install (or upgrade)
#   ./install.sh --build-only build the RPM into dist/ without installing
#   ./install.sh --uninstall  remove LibrePods
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LINUX_DIR="$(cd "$HERE/../.." && pwd)"
REPO_DIR="$(cd "$LINUX_DIR/.." && pwd)"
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
    rm -f "$HOME/.config/autostart/librepods.desktop"
    ok "LibrePods a été désinstallé (réglages conservés dans ~/.config)."
    exit 0
fi

VERSION="$(sed -n 's/^Version:[[:space:]]*//p' "$SPEC")"
SNAPSHOT="$(date +%Y%m%d%H%M)"

step "Installation des dépendances de compilation"
sudo dnf install -y rpm-build cmake gcc-c++ desktop-file-utils \
    qt6-qtbase-devel qt6-qtdeclarative-devel qt6-qtconnectivity-devel \
    qt6-qttools-devel openssl-devel pulseaudio-libs-devel redhat-rpm-config

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK"/{BUILD,RPMS,SOURCES,SPECS,SRPMS} "$WORK/src/librepods-$VERSION"

step "Préparation des sources ($VERSION-$SNAPSHOT)"
# Copy the linux/ sources (without local build folders) + the license
tar -C "$LINUX_DIR" --exclude='./build*' --exclude='./packaging' -cf - . \
    | tar -C "$WORK/src/librepods-$VERSION" -xf -
cp "$REPO_DIR/LICENSE" "$WORK/src/librepods-$VERSION/"
tar -C "$WORK/src" -czf "$WORK/SOURCES/librepods-$VERSION.tar.gz" "librepods-$VERSION"

step "Compilation du paquet RPM (quelques minutes)"
rpmbuild -bb "$SPEC" \
    --define "_topdir $WORK" \
    --define "snapshot $SNAPSHOT"

mkdir -p "$DIST"
RPM="$(find "$WORK/RPMS" -name "librepods-$VERSION-*.rpm" ! -name '*debug*' | head -n1)"
[[ -n $RPM ]] || die "RPM introuvable après la compilation."
cp "$RPM" "$DIST/"
RPM="$DIST/$(basename "$RPM")"
ok "Paquet créé : $RPM"

[[ $MODE == build ]] && exit 0

step "Installation du paquet"
pkill -x librepods 2>/dev/null || true
sudo dnf install -y "$RPM"

ok "LibrePods est installé. Lance-le depuis le menu des applications ou avec : librepods"
echo "   Pour désinstaller : $0 --uninstall"
