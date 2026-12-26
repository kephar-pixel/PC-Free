# PC-Free - Windows 10 in GitHub Codespaces | Run Windows 10 Free in Browser

Run a complete Windows 10 environment in your browser using Docker and GitHub Codespaces. Free, fast, and no installation required.

[![GitHub stars](https://img.shields.io/github/stars/jephersonRD/pc-free?style=social)](https://github.com/jephersonRD/pc-free/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/jephersonRD/pc-free?style=social)](https://github.com/jephersonRD/pc-free/network/members)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Docker](https://img.shields.io/badge/docker-%230db7ed.svg?style=flat&logo=docker&logoColor=white)](https://www.docker.com/)
[![Windows 10](https://img.shields.io/badge/Windows-10-0078D6?style=flat&logo=windows&logoColor=white)](https://www.microsoft.com/windows)

**[🇪🇸 Español](#español)** • **[🚀 Quick Start](#quick-start-run-windows-10-in-5-minutes)** • **[📖 Documentation](#documentation)** • **[🐛 Report Bug](https://github.com/jephersonRD/pc-free/issues)**

![Windows 10 Desktop in Browser](./images/windows10-desktop.png)

---

## What is PC-Free?

PC-Free is an open-source project that lets you run Windows 10 directly in your web browser using GitHub Codespaces and Docker. No local installation, no powerful hardware required, completely free.

### Key Benefits

- ✅ **100% Free** - No hidden costs or subscriptions
- ✅ **Browser-Based** - Access Windows from any device
- ✅ **Quick Setup** - Deploy Windows 10 in minutes
- ✅ **No PC Required** - Run Windows without owning a Windows PC
- ✅ **Docker Container** - Isolated, secure, and portable
- ✅ **Persistent Data** - Your files and apps survive restarts
- ✅ **Open Source** - MIT licensed, community-driven

---

## Table of Contents

- [Features](#features)
- [Use Cases](#use-cases---when-to-use-pc-free)
- [Quick Start](#quick-start-run-windows-10-in-5-minutes)
- [System Requirements](#system-requirements)
- [Installation Guide](#guía-rápida)
- [Usage Instructions](#usage-instructions)
- [Configuration Options](#configuration-options)
- [FAQ](#frequently-asked-questions-faq)
- [Troubleshooting](#troubleshooting-common-issues)
- [Contributing](#contributing)
- [License](#license)

---



## Comparison: PC-Free vs Alternatives

Compare PC-Free with other Windows cloud solutions:

| Feature | PC-Free | Azure Virtual Desktop | AWS WorkSpaces | Local VM |
|---------|---------|----------------------|----------------|----------|
| **Monthly Cost** | ✅ $0 (Free) | ❌ $31-100+ | ❌ $25-75+ | ✅ $0 (Free) |
| **Setup Time** | ⚡ 5 minutes | ⏱️ 30+ minutes | ⏱️ 30+ minutes | ⏱️ 15-30 minutes |
| **Hardware Required** | ✅ None | ✅ None | ✅ None | ❌ Powerful PC needed |
| **Browser Access** | ✅ Yes | ✅ Yes | ✅ Yes | ⚠️ Limited |
| **Open Source** | ✅ Yes | ❌ No | ❌ No | ⚠️ Partial |
| **Data Persistence** | ✅ Yes | ✅ Yes | ✅ Yes | ✅ Yes |

---

## ⚠️ Performance warning: KVM is required

Windows 10 here runs in a Docker container via dockurr/windows. For usable speed, the host must expose `/dev/kvm` (Intel VT-x/AMD-V) and, if the host itself is a VM, nested virtualization.

Without KVM, dockurr/windows falls back to software emulation and is roughly 10x slower. Windows 10 may boot but be unusable or appear frozen. GitHub Codespaces usually does not provide `/dev/kvm`, so a Windows PC running in a Codespace will often be slow or freeze no matter how the compose file is tuned.

Run `./preflight.sh` before starting. If it fails on KVM, use a Linux host or a VPS/cloud host with nested virtualization — or a different cloud PC. Do not "fix" it by setting `KVM=N` for normal use.

This repo now includes an optimized `windows10.yml` and `preflight.sh`. The old advice to use 10 GB RAM/4 cores and `/tmp/docker-data` was oversized/unsafe and has been replaced: the VM disk lives in `./windows` on a real disk, and the default is 4 GB RAM / 2 cores / 64 GB disk.

---

## Quick Start: Run Windows 10

### Method 1: GitHub Codespaces (only if KVM is available)

A Codespace gives you a terminal and Docker, but it does not automatically start Windows. Also, Codespaces usually does not expose `/dev/kvm`, so Windows will be slow or unusable there. Use this method only if your Codespace/plan provides KVM or nested virtualization.

1. Create the Codespace.
2. Open a terminal and run `./preflight.sh`. If it fails, stop: this host is not suitable for the Windows PC.
3. Start it: `docker compose up -d` (or `docker-compose up -d`).
4. Forward port 8006 and open it in Chrome. In Codespaces, use the "Ports" tab to forward/make 8006 public.

### Method 2: Local Docker (recommended when KVM is available)

Use a Linux host with VT-x/AMD-V enabled and KVM exposed. Docker Engine is required; Docker Desktop on Linux/macOS/Windows 10 does not provide KVM access. See the dockurr/windows requirements for details.

Then run the same commands:

```bash
./preflight.sh
docker compose up -d
```

Open `http://localhost:8006/`.

---

## Guía Rápida Corregida

1. Ejecuta `./preflight.sh`. Si falla por KVM, esta máquina no sirve para la PC: usa un host Linux con VT-x/AMD-V o un VPS con virtualización anidada. GitHub Codespaces normalmente no expone KVM.
2. Arranca el contenedor: `docker compose up -d` (o `docker-compose up -d`).
3. Abre `http://localhost:8006/` (en Codespaces, abre el puerto 8006 reenviado).

No coloques el disco de la VM en `/tmp` ni en el data-root de Docker. El disco vive en `./windows`.

---

## 🧱 Windows 10 compose file

The repo includes `windows10.yml` and `preflight.sh`. Use those instead of a manual file.

The optimized file uses the official dockurr/windows storage path (`./windows:/storage`), defaults to 4 GB RAM / 2 cores / 64 GB disk, and does not put the VM disk on `/tmp` or the Docker data root. `restart: unless-stopped` avoids tight restart loops.

```yaml
services:
  windows:
    image: dockurr/windows
    container_name: windows
    environment:
      VERSION: "10"
      RAM_SIZE: "${WINDOWS_RAM:-4G}"
      CPU_CORES: "${WINDOWS_CORES:-2}"
      DISK_SIZE: "${WINDOWS_DISK:-64G}"
      USERNAME: "${WINDOWS_USERNAME:-Docker}"
      PASSWORD: "${WINDOWS_PASSWORD:-admin}"
    devices:
      - /dev/kvm:/dev/kvm
      - /dev/net/tun:/dev/net/tun
    cap_add:
      - NET_ADMIN
    ports:
      - "8006:8006"
    volumes:
      - ./windows:/storage
    restart: unless-stopped
    stop_grace_period: 2m
```

Override resources only when the host has spare capacity:

```bash
WINDOWS_RAM=6G WINDOWS_CORES=4 WINDOWS_DISK=64G docker compose up -d
```

If you override `WINDOWS_DISK`, pass the same value to `./preflight.sh` so its disk check matches.

Do not set `KVM=N` for normal use; without KVM, Windows runs in software emulation (~10x slower).

---

## 🗝️ Archivo `.env` (opcional)

Las credenciales son opcionales; el contenedor usa por defecto el usuario `Docker` y la contraseña `admin`. Si quieres credenciales personalizadas, crea `.env` junto a `windows10.yml`:

```ini
WINDOWS_USERNAME=YourUsername
WINDOWS_PASSWORD=YourPassword
```

Luego recarga el contenedor. Añade `.env` a `.gitignore`:

```bash
echo ".env" >> .gitignore
```

---

## ▶️ Inicia el contenedor

### Iniciar por primera vez

```bash
./preflight.sh
docker compose up -d
# Compose v1: docker-compose up -d
```

### 🔌 Apagar la PC

```bash
docker compose stop windows
```

### ⚠️ Datos

`docker compose stop`/down mantiene el disco en `./windows`. Para borrar los datos de Windows, haz copia de seguridad y elimina `./windows` manualmente.

---

## System Requirements

### For the Windows PC (recommended)

- Linux host with VT-x/AMD-V and KVM exposed (`/dev/kvm`); nested virtualization if the host is a VM
- Docker Engine 20.10+ (not Docker Desktop on Linux/macOS/Windows 10, which lacks KVM)
- 8 GB+ RAM (16 GB recommended), 4+ CPU cores for comfortable use
- 80 GB+ free disk for the 64 GB VM disk plus image/ISO headroom
- A modern browser (Chrome 90+, Firefox 88+, Edge 90+, Safari 14+)

### GitHub Codespaces

Codespaces can run Docker, but they usually do not expose `/dev/kvm`. Windows 10 will be software-emulated (~10x slower) and may freeze. Use Codespaces for the website/terminal, not for a fast Windows PC, unless your plan/region provides KVM or nested virtualization.

---

## Usage Instructions

### Start Windows Environment

Run the preflight check, then start the container:

```bash
./preflight.sh
docker compose up -d
# Compose v1: docker-compose up -d
```

### Stop Windows Environment

Stop the Windows container gracefully:

```bash
docker compose stop windows
```

### Restart Windows

Restart the container (useful after freezes):

```bash
docker compose restart windows
```

### View Container Logs

Monitor Windows container activity:

```bash
docker compose logs -f windows
```

Press Ctrl+C to exit log view.

### Complete Removal

Remove the container (the VM disk in `./windows` is kept):

```bash
docker compose down
```

**⚠️ Warning**: To erase the Windows data, back up `./windows` and then delete that folder manually. `docker compose down` alone does not delete the bind-mounted disk.

---

## Configuration Options

### Customize System Resources

The included `windows10.yml` defaults to 4 GB RAM / 2 cores / 64 GB disk (dockurr/windows' safe defaults). Override via environment variables:

```bash
WINDOWS_RAM=6G WINDOWS_CORES=4 WINDOWS_DISK=64G docker compose up -d
```

Only raise these if the host has spare CPU/RAM. On a 2-core/8 GB Codespace or laptop, 4G/2 is the practical maximum. Do not go below 4G/2 for Windows 10. If you override `WINDOWS_DISK`, pass the same value to `./preflight.sh` so its disk check matches.

### Switch to Windows 11

Change `VERSION` to `"11"` in `windows10.yml`. Windows 11 may need more RAM/CPU; check the host first.

### Enable RDP Access

The optimized file exposes only noVNC (8006). If you need native RDP, uncomment the 3389 lines in `windows10.yml` and connect to the host/container IP. noVNC is enough for browser use and exposes less of the VM.

### Adjust Performance Settings

Slowness is usually a KVM/host problem, not a RAM-count problem. In order:

1. Run `./preflight.sh`; confirm `/dev/kvm` and CPU virtualization.
2. Check `docker stats windows` and the host's free RAM/CPU.
3. Confirm `./windows` is on a real disk, not `/tmp` or a memory-backed filesystem.
4. Only then raise RAM/CPU if the host has headroom. Lowering them on an already underpowered host usually makes it worse.
5. Update the image/container and check `docker compose logs -f windows`.

---

## Screenshots

### Windows 10 Desktop Interface
![Windows 10 Desktop](./images/windows10-desktop.png)

### Windows 11 Alternative
![Windows 11 About](./images/windows11-about.png)

### Browser-Based Access
![Browser Interface](./images/browser-interface.png)

---

## Frequently Asked Questions (FAQ)

### How long does Windows take to boot?

- **With KVM**: initial installation ~5-15 minutes (downloading the Windows image); subsequent boots ~1-3 minutes.
- **Without KVM**: much slower and often unusable; do not judge the setup by a no-KVM boot.

### Can I install additional software?

Yes! You have full administrator access. Installed software persists in `./windows` across container restarts. Deleting or recreating the Codespace/environment can remove it, so back up important data.

### Does this work on GitHub free tier?

GitHub free Codespaces hours do not provide KVM. Windows 10 will be software-emulated (~10x slower) and may freeze. Use a KVM-capable Linux host or a VPS with nested virtualization for a usable PC.

### Can I use this for gaming?

Limited. KVM gives CPU virtualization, not a GPU. Codespaces/most cloud hosts don't pass through a GPU, so modern 3D games won't run well. Light, older games may work.

### Is this legal to use?

Yes, provided you have a valid Windows license. This uses official Windows installation methods. Check Microsoft's licensing terms for your use case.

### How secure is this setup?

Your Windows environment runs in an isolated Docker container on your host. Only you should have access to the host/port; do not expose port 8006 publicly unless you know how to secure it.

### Can I access my files from outside?

Yes, the VM disk is stored in `./windows` (the `/storage` bind mount). It persists across container restarts. Back it up; deleting it or deleting the Codespace/environment can remove it. You can also use cloud storage inside Windows.

### What internet speed do I need?

Minimum 2 Mbps for basic usage. 5+ Mbps recommended for smooth experience. Initial setup downloads a ~6 GB Windows image, plus the VM disk can grow to 64 GB.

---

## Troubleshooting Common Issues

### Windows Container Won't Start

Run `./preflight.sh` first. It checks Docker, `/dev/kvm`, CPU virtualization, and disk space.

Then check the logs:

```bash
docker compose logs --since 10m windows
```

Verify KVM access (Linux):

```bash
ls -l /dev/kvm
kvm-ok        # if cpu-checker is installed
```

If `/dev/kvm` is missing, the host does not expose KVM. Use a Linux host with VT-x/AMD-V or a VPS with nested virtualization. GitHub Codespaces usually does not provide KVM. Do not set `KVM=N` for normal use.

### Slow Performance Issues

1. Run `./preflight.sh`; confirm KVM is actually available.
2. Check `docker stats windows` and the host's free RAM/CPU.
3. Confirm `./windows` is on a real disk, not `/tmp` or a memory-backed filesystem.
4. Check the container logs for repeated restarts or errors: `docker compose logs -f windows`.
5. Only raise RAM/CPU if the host has headroom. Lowering them on an underpowered host usually makes it worse.
6. Update the image/container and retry; if the host is a VM, enable nested virtualization.

### Cannot Access Port 8006

1. Check the container is running: `docker compose ps`.
2. Codespaces: open the "Ports" tab, forward port 8006, and set its visibility as needed. Open the forwarded URL.
3. Local Docker: try `http://localhost:8006/`; check the host firewall/router if accessing remotely.
4. Check the container logs for port binding errors.

### Storage Full Error

Check the VM disk and Docker data separately:

```bash
df -h
du -sh windows
docker system df
```

The Windows disk is the `./windows` folder. Do not run `docker system prune -a` and assume it will fix a full `./windows`; it may not, and it can remove containers/images you need. Free space by removing unused Docker images/caches only after checking what is safe, or move/delete the VM disk after backing it up.

### Container Keeps Restarting

Check the logs and exit code:

```bash
docker compose ps
docker compose logs --tail 200 windows
```

Common causes: missing/inaccessible KVM, insufficient disk space, a failed boot, or the host stopping/restarting the container. `restart: unless-stopped` avoids tight loops, but it will still restart after a crash. Fix the underlying error rather than relying on restarts.

### Black Screen or No Desktop After Login

1. Wait for the initial installation/boot: with KVM, allow 5-15 minutes on first run; without KVM it can be much longer.
2. Check the container is running and the logs: `docker compose ps`, `docker compose logs -f windows`.
3. Refresh the browser and try the forwarded port URL again.
4. If the VM is stuck, restart the container: `docker compose restart windows`.
5. If it still does not reach a desktop, run `./preflight.sh` and check KVM/disk/CPU resources.

---

## Roadmap - Upcoming Features

- [x] Windows 10 support
- [x] Docker Compose setup
- [x] Web interface (noVNC)
- [x] Persistent storage volumes
- [x] Windows 11 support
- [ ] One-click installer script
- [ ] GPU passthrough (local Docker)
- [ ] Audio support improvement
- [ ] Clipboard synchronization
- [ ] Pre-configured Windows templates
- [ ] Multiple Windows instances
- [ ] Automated backup system
- [x] Performance optimization guide

[Vote for features →](https://github.com/jephersonRD/pc-free/discussions)

---

## Contributing

Contributions are welcome! Help improve PC-Free:

1. **Fork** the project repository
2. **Create** feature branch: `git checkout -b feature/AmazingFeature`
3. **Commit** changes: `git commit -m 'Add AmazingFeature'`
4. **Push** to branch: `git push origin feature/AmazingFeature`
5. **Open** a Pull Request

See [CONTRIBUTING.md](CONTRIBUTING.md) for detailed guidelines.

### Ways to Contribute

- 🐛 Report bugs and issues
- 💡 Suggest new features
- 📝 Improve documentation
- 🔧 Submit bug fixes
- ⭐ Star and share the project

---

## Community & Support

- 💬 [GitHub Discussions](https://github.com/jephersonRD/pc-free/discussions) - Ask questions
- 🐛 [Issue Tracker](https://github.com/jephersonRD/pc-free/issues) - Report bugs
- ⭐ [Star this repo](https://github.com/jephersonRD/pc-free) - Show support
- 👤 Follow [@jephersonRD](https://github.com/jephersonRD) for updates

---

## Documentation

- 📖 [Full Documentation](https://github.com/jephersonRD/pc-free/wiki)
- 🚀 [Advanced Setup Guide](https://github.com/jephersonRD/pc-free/wiki/Advanced-Setup)
- 🔧 [Troubleshooting Guide](https://github.com/jephersonRD/pc-free/wiki/Troubleshooting)
- 🎯 [Best Practices](https://github.com/jephersonRD/pc-free/wiki/Best-Practices)

---

## License

Distributed under the MIT License. See [LICENSE](LICENSE) file for more information.

---

## Acknowledgments

Special thanks to:

- [dockurr/windows](https://github.com/dockurr/windows) - Docker Windows image
- [GitHub Codespaces](https://github.com/features/codespaces) - Cloud development environment
- All our [amazing contributors](https://github.com/jephersonRD/pc-free/graphs/contributors)

---

## Support the Project

If PC-Free helped you, consider:

- ⭐ **Starring** this repository
- 🐦 **Sharing** on social media
- 📝 **Writing** a blog post about it
- 🤝 **Contributing** code or documentation

---

## 🇪🇸 Español

### Inicio Rápido en Español

1. Haz fork del repositorio
2. Abre en Codespace
3. Sigue la Guía Rápida arriba
4. Accede al puerto 8006

[Ver documentación completa →](https://github.com/jephersonRD/pc-free/wiki)

---

<div align="center">

**⭐ Star this repo if you found it helpful!**

Made with ❤️ for developers who need Windows without owning a PC

[⬆ Back to top](#pc-free---windows-10-in-github-codespaces--run-windows-10-free-in-browser)

</div>
