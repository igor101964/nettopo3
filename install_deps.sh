#!/usr/bin/env bash
# =============================================================================
# install_deps.sh — nettopo3 dependency installer
# Art2Dec SoftLab, 2026
#
# Supported platforms:
#   Ubuntu 20.04 / 22.04 / 24.04 (x86_64)
#   Debian 11 (Bullseye) / 12 (Bookworm) / 13 (Trixie) — including Raspberry Pi ARM64
# =============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()    { echo -e "${GREEN}[nettopo3]${NC} $*"; }
warning() { echo -e "${YELLOW}[nettopo3]${NC} $*"; }
error()   { echo -e "${RED}[nettopo3] ERROR:${NC} $*"; exit 1; }

# Detect platform
if [ ! -f /etc/os-release ]; then
    error "Cannot detect OS — /etc/os-release not found."
fi
. /etc/os-release

info "Platform detected: $PRETTY_NAME ($ID $VERSION_ID $VERSION_CODENAME)"
ARCH=$(uname -m)
info "Architecture: $ARCH"

# Check supported
case "$ID" in
    ubuntu)
        case "$VERSION_CODENAME" in
            focal|jammy|noble) ;;
            *) warning "Ubuntu $VERSION_CODENAME is not officially tested. Proceeding anyway." ;;
        esac
        ;;
    debian)
        case "$VERSION_CODENAME" in
            bullseye|bookworm|trixie) ;;
            *) warning "Debian $VERSION_CODENAME is not officially tested. Proceeding anyway." ;;
        esac
        ;;
    raspbian)
        info "Raspberry Pi OS detected."
        ;;
    *)
        error "Unsupported OS: $ID. Only Ubuntu and Debian are supported."
        ;;
esac

# Install packages
if [ "$ID" = "ubuntu" ]; then
    info "Updating package lists..."
    sudo apt-get update -qq
fi

info "Installing SDL2 runtime libraries (required for viewer)..."
sudo apt-get install -y \
    libsdl2-2.0-0 \
    libsdl2-ttf-2.0-0

info "Installing fonts (required for viewer)..."
sudo apt-get install -y \
    fonts-dejavu-core \
    fonts-liberation 2>/dev/null || sudo apt-get install -y fonts-dejavu-core

info "Installing network tools..."
sudo apt-get install -y \
    iputils-ping \
    iproute2 \
    traceroute \
    nmap

info "Installing optional tools (NetBIOS, SNMP, mDNS)..."
sudo apt-get install -y \
    samba-common-bin \
    snmp \
    avahi-utils 2>/dev/null || warning "Some optional tools could not be installed — NetBIOS/SNMP/mDNS features may be unavailable."

# Verify key binaries
info "Verifying installed tools..."
MISSING=()
for cmd in ping traceroute nmap ip; do
    if ! command -v "$cmd" &>/dev/null; then
        MISSING+=("$cmd")
    fi
done

if [ ${#MISSING[@]} -gt 0 ]; then
    warning "The following tools were not found after install: ${MISSING[*]}"
    warning "Some diagnostic features may not work."
else
    info "All required tools are available."
fi

# Platform-specific binary hint
echo ""
info "=== Platform Binary Selection ==="
case "$ARCH" in
    x86_64)
        info "For x86_64 — use default binaries:"
        info "  scanner  (= scanner_ubuntu-24_04-x86_64)"
        info "  viewer   (= viewer_ubuntu-24_04-x86_64)"
        ;;
    aarch64|arm64)
        info "For ARM64 (Raspberry Pi) — copy the correct binaries:"
        echo ""
        echo "  cp scanner_debian11or12_arm64 scanner"
        echo "  cp viewer_debian11or12_arm64  viewer"
        echo ""
        ;;
    *)
        warning "Unknown architecture: $ARCH — select binaries manually."
        ;;
esac

# WORKDIR reminder
echo ""
info "=== Important: Edit run.sh ==="
info "Set WORKDIR in run.sh to the directory where scanner and viewer are located:"
echo ""
echo "  nano run.sh"
echo ""
echo "  Change:  WORKDIR=\"/home/igor/nettopo3\""
echo "  To:      WORKDIR=\"$(pwd)\""
echo ""

info "=== Installation complete ==="
info "Launch with: ./run.sh 192.168.1.0/24 30"
