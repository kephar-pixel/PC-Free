#!/usr/bin/env bash
# Preflight check for PC-Free's Windows container.
#
# The most common cause of a freezing/slow Windows PC is missing KVM.
# dockurr/windows needs /dev/kvm for near-native speed. Without it, QEMU
# falls back to software emulation (roughly 10x slower), and Windows 10 can
# boot but be unusable.
set -euo pipefail

cd "$(dirname "$0")"

RED=$'\033[31m'
YELLOW=$'\033[33m'
GREEN=$'\033[32m'
RESET=$'\033[0m'

info() { printf '%s\n' "$*"; }
warn() { printf '%s%s%s\n' "$YELLOW" "$*" "$RESET"; }
error() { printf '%sERROR:%s %s\n' "$RED" "$RESET" "$*" >&2; }

echo "Checking PC-Free Windows prerequisites..."

if ! command -v docker >/dev/null 2>&1; then
  error "Docker is not installed or not in PATH."
  exit 1
fi

if docker info >/dev/null 2>&1; then
  info "${GREEN}docker:${RESET} daemon is reachable"
else
  error "Docker is installed but the daemon is not running, or your user lacks permission."
  exit 1
fi

if [ ! -e /dev/kvm ]; then
  error "/dev/kvm was not found."
  cat >&2 <<'EOF'
This is the most common cause of a freezing/slow Windows PC.

dockurr/windows needs KVM for near-native speed. Without KVM it uses
software emulation and is roughly 10x slower; Windows 10 may boot but be
unusable.

Use a Linux host with VT-x/AMD-V enabled, or a VPS/cloud host that allows
nested virtualization. GitHub Codespaces usually does not expose /dev/kvm,
so do not expect good performance there.

Do not "fix" this by setting KVM=N for normal use.
EOF
  exit 1
fi

if ! grep -qE '(vmx|svm)' /proc/cpuinfo 2>/dev/null; then
  error "CPU virtualization (VT-x/AMD-V) is not enabled in BIOS/UEFI or nested virtualization is off."
  exit 1
fi

if command -v kvm-ok >/dev/null 2>&1; then
  if ! kvm-ok; then
    error "kvm-ok reports that KVM is not usable."
    exit 1
  fi
fi

if [ ! -w /dev/kvm ]; then
  warn "/dev/kvm exists but is not writable by this user; the Docker daemon may still access it."
fi

# Disk space: the virtual disk is sparse, but the image/ISO and growth need
# real free space. Check the directory where ./windows will live.
WINDOWS_DISK="${WINDOWS_DISK:-64G}"
case "$WINDOWS_DISK" in
  *G) DISK_KB=$((${WINDOWS_DISK%G} * 1024 * 1024)) ;;
  *M) DISK_KB=$((${WINDOWS_DISK%M} * 1024)) ;;
  *T) DISK_KB=$((${WINDOWS_DISK%T} * 1024 * 1024 * 1024)) ;;
  *) DISK_KB=$WINDOWS_DISK ;;
esac

mkdir -p windows
AVAIL_KB=$(df -Pk . | awk 'NR==2 {print $4}')
NEED_KB=$((DISK_KB + 8 * 1024 * 1024))  # image/ISO plus headroom
if [ "$AVAIL_KB" -lt "$NEED_KB" ]; then
  error "Not enough free space in $(pwd): need about $((NEED_KB / 1024 / 1024)) GB, have $(awk -v a="$AVAIL_KB" 'BEGIN {printf "%.1f", a/1024/1024}') GB."
  error "Reduce WINDOWS_DISK or use a host with more free disk. Do not put the VM disk on /tmp if /tmp is memory-backed."
  exit 1
fi

if command -v ss >/dev/null 2>&1 && ss -ltn 2>/dev/null | grep -q ':8006 '; then
  warn "Port 8006 already has a listener; stop the old container or change the host port."
fi

info "${GREEN}OK:${RESET} Docker, KVM, CPU virtualization, and disk space look good."
info "Start with: docker compose up -d"
info "Open: http://localhost:8006/"