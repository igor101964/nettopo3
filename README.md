# Network Topology Scanner — nettopo3

**Real-time network discovery and visualization for Linux**

[![License: BSL 1.1](https://img.shields.io/badge/License-BSL_1.1-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Linux%20x86__64%20%7C%20ARM64-lightgrey)]()
[![Languages](https://img.shields.io/badge/languages-Go%20%7C%20C%20%7C%20Bash-green)]()

![Network Topology Scanner — Ubuntu 24.04](screenshots/nettopo3-ubuntu24_04-x86_64.png)

Network Topology Scanner continuously scans one or more IP address ranges (CIDRs), discovers active hosts, and visualizes them as an interactive live graph. Every node represents a real device on your network. Edges connect hosts to the gateway and are color-coded by latency, giving an immediate visual indication of network health.

Built using the **mshell Workflow** platform — a multi-language pipeline environment — the application combines:
- **Go** — concurrent network scanner (fast loop + full-detail loop)
- **C / SDL2** — hardware-accelerated live graph viewer
- **Bash** — launcher script

---

## Tested Platforms

| Platform | Architecture | Binary |
|----------|-------------|--------|
| Ubuntu 24.04 LTS (Noble) | x86_64 | `scanner_ubuntu-24_04-x86_64`, `viewer_ubuntu-24_04-x86_64` |
| Ubuntu 22.04 LTS (Jammy) | x86_64 | use ubuntu-24_04 binaries |
| Debian 12 (Bookworm) | ARM64 (Raspberry Pi) | `scanner_debian11or12_arm64`, `viewer_debian11or12_arm64` |
| Debian 13 (Trixie) | ARM64 (Raspberry Pi) | `scanner_debian11or12_arm64`, `viewer_debian11or12_arm64` |

---

## Repository Structure

```
nettopo3/
├── run.sh                          # Launcher script
├── scanner                         # Default scanner binary (Ubuntu 24.04 x86_64)
├── viewer                          # Default viewer binary (Ubuntu 24.04 x86_64)
├── scanner_ubuntu-24_04-x86_64     # Scanner for Ubuntu 24.04 x86_64
├── viewer_ubuntu-24_04-x86_64      # Viewer for Ubuntu 24.04 x86_64
├── scanner_debian11or12_arm64      # Scanner for Debian 12/13 ARM64 (Raspberry Pi)
├── viewer_debian11or12_arm64       # Viewer for Debian 12/13 ARM64 (Raspberry Pi)
├── LICENSE
├── doc/
│   ├── nettopo3-user_guide.pdf     # Full User Guide
│   └── nettopo3-platforms_controls.txt
└── screenshots/
    ├── nettopo3-ubuntu24_04-x86_64.png
    └── nettopo3-debian12and13.png
```

---

## Quick Start

### Step 1 — Install dependencies

Run the provided script to install all required system packages and tools:

```bash
chmod +x install_deps.sh
sudo ./install_deps.sh
```

Or install manually — see [Dependencies](#dependencies) below.

### Step 2 — Copy binaries for your platform

The default `scanner` and `viewer` binaries are built for **Ubuntu 24.04 x86_64**.

For other platforms, copy the appropriate binaries:

**Raspberry Pi (Debian 12 Bookworm / Debian 13 Trixie, ARM64):**
```bash
cp scanner_debian11or12_arm64 scanner
cp viewer_debian11or12_arm64 viewer
```

**Ubuntu 24.04 x86_64 (default, no action needed):**
```bash
# scanner and viewer are already the correct binaries
```

### Step 3 — Edit run.sh

Open `run.sh` and set `WORKDIR` to the directory where your `scanner` and `viewer` binaries are located:

```bash
nano run.sh
```

Change this line:
```bash
WORKDIR="/home/igor/nettopo3"
```
to your actual path, for example:
```bash
WORKDIR="/home/pi/nettopo3"
```

### Step 4 — Launch

```bash
# Scan default subnet with 30-second refresh
./run.sh

# Specify subnet and refresh interval (seconds)
./run.sh 192.168.1.0/24 10

# Scan multiple subnets simultaneously
./run.sh 192.168.1.0/24,10.0.0.0/24 15
```

The terminal shows scan progress. The viewer window opens automatically once the first topology data is ready — typically within 10–15 seconds on a /24 subnet.

---

## Dependencies

### Runtime tools (required for full functionality)

| Tool | Purpose | Notes |
|------|---------|-------|
| `ping` | Fast host discovery | Usually pre-installed |
| `traceroute` | Route diagnostics (Trace tab) | **Not installed by default on Raspberry Pi** |
| `nmap` | Port scan (nmap tab) | Required for nmap diagnostic tab |
| `iproute2` | ARP/route info | Usually pre-installed |
| `nmblookup` | NetBIOS name resolution | Optional, part of samba-common-bin |
| `snmpget` | SNMP device info | Optional, part of snmp package |
| `avahi-utils` | mDNS name resolution | Optional |

### SDL2 libraries (required for viewer binary to run)

```bash
# Ubuntu / Debian
sudo apt install libsdl2-2.0-0 libsdl2-ttf-2.0-0

# These are runtime libraries — no -dev packages needed to run pre-built binaries
```

### Fonts (required for viewer)

The viewer uses DejaVu or Liberation monospace fonts. Install if missing:

```bash
sudo apt install fonts-dejavu-core
# or
sudo apt install fonts-liberation
```

---

## Automated Dependency Installation

Save and run `install_deps.sh` (included in repo):

```bash
#!/usr/bin/env bash
# install_deps.sh — install all nettopo3 dependencies
# Supports: Ubuntu 20.04/22.04/24.04, Debian 11/12/13 (including Raspberry Pi)

set -e

detect_platform() {
    . /etc/os-release
    echo "$ID $VERSION_ID $VERSION_CODENAME"
}

echo "[nettopo3] Detecting platform..."
. /etc/os-release
echo "[nettopo3] Platform: $PRETTY_NAME"

case "$ID" in
    ubuntu|debian)
        echo "[nettopo3] Installing packages via apt..."
        sudo apt-get update -qq
        sudo apt-get install -y \
            libsdl2-2.0-0 \
            libsdl2-ttf-2.0-0 \
            fonts-dejavu-core \
            traceroute \
            nmap \
            iproute2 \
            iputils-ping \
            samba-common-bin \
            snmp \
            avahi-utils
        echo "[nettopo3] Done."
        ;;
    *)
        echo "[nettopo3] Unsupported platform: $ID"
        echo "Please install manually: libsdl2, libsdl2-ttf, traceroute, nmap, samba-common-bin, snmp, avahi-utils"
        exit 1
        ;;
esac

echo ""
echo "[nettopo3] Dependency installation complete."
echo "Run: ./run.sh 192.168.1.0/24 30"
```

---

## User Interface

![Raspberry Pi — Debian 12/13](screenshots/nettopo3-debian12and13.png)

### Graph Layout

- **Red circle (GW)** — gateway, detected from system default route
- **Dark green nodes** — Linux hosts
- **Blue nodes** — Windows hosts
- **Orange-brown nodes** — Network devices (routers, switches)
- **Grey nodes** — macOS or unknown
- **Small grey dots** — dead/unreachable hosts
- **Orange square** on node — Wi-Fi detected (ping jitter > 2 ms)
- **Edge colors** — bright green < 5 ms · yellow-green 5–20 ms · orange 20–100 ms · red > 100 ms
- **Rings** — hosts arranged by latency; innermost = lowest latency

### Toolbar Buttons

| Button | Action |
|--------|--------|
| All / Lin / Win / Net | OS filter — dims non-matching nodes |
| Pause / Resume | Freeze/unfreeze data polling |
| Fast | Fast scan mode (default) |
| Full | Full detail mode — SSH banner, HTTP title, NetBIOS, SNMP |
| Trace | Open diagnostic window for last pinned host |
| WiFi ON/OFF | Toggle Wi-Fi indicators |
| About | Product information |

### Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `F` | Activate search box — search by IP or hostname |
| `Enter` / `Escape` | Exit search box |
| `Space` | Pause / Resume scanning |
| `M` | Toggle Fast / Full detail mode |
| `R` | Reset zoom and pan |
| `C` | Clear all pinned panels |
| `T` | Close all diagnostic windows |
| `Q` | Quit viewer |

### Mouse Controls

| Action | Result |
|--------|--------|
| Scroll wheel | Zoom in/out (0.2× – 5.0×) |
| Drag empty space | Pan the graph |
| Left-click node | Pin/unpin host panel (up to 8) |
| Right-click node | Open diagnostic window |

### Diagnostic Windows (Trace)

Click **Trace** in toolbar, right-click a node, or click **trace** in a pinned panel to open a diagnostic window. Up to 8 windows can be open simultaneously.

| Tab | Command |
|-----|---------|
| Route | `traceroute -n -m 20 -w 2 <ip>` |
| Ping | `ping -c 10 -i 0.2 <ip>` |
| nmap | `nmap -sV --open -T4 -p 22,23,80,443,445,3389,8080,8443 <ip>` |
| ARP | `ip neigh show <ip>` + `ip route get <ip>` |
| ifconf | `ip addr show` (local interfaces) |
| nestat | `netstat -rn` + `netstat -an` |

Press **T** to close all diagnostic windows. Press **X** on a window to close it individually.

---

## How It Works

The application consists of two processes communicating via the filesystem:

```
Go Scanner  →  /tmp/nettopo3/topology.json   (fast loop, every N seconds)
Go Scanner  →  /tmp/nettopo3/details.json    (full loop, every max(120, N×5) seconds)
C Viewer    →  polls mtime every 2s → parse JSON → render 60 fps
```

**Fast loop** — ping, ARP, DNS, port check on 50 concurrent goroutines. Completes a /24 scan in seconds.

**Full loop** — SSH banner, HTTP title, NetBIOS, SNMP, mDNS on hosts with open ports. Runs in background without interrupting the live view.

The launcher `run.sh` starts the scanner in the background, waits for the first topology JSON, then launches the viewer. When the viewer exits, the scanner is stopped automatically.

---

## Building from Source

> Source code is not included in this release (BSL 1.1 license).  
> Pre-built binaries are provided for supported platforms.  
> Source will be made available under MIT license on **2030-05-24**.

The application is built using the **mshell Workflow** platform:
- `nettopo_v3_scanner.md` — builds the Go scanner binary
- `nettopo_v3_viewer.md` — builds the C/SDL2 viewer binary

More about mshell: https://www.appservgrid.com/paw92/index.php/2026/02/26/mshell-ecosystem-tools-components-reference-that-relates-to-workflow-inside-it/

---

## Documentation

Full User Guide (PDF): [doc/nettopo3-user_guide.pdf](doc/nettopo3-user_guide.pdf)

---

## License

Business Source License 1.1 — see [LICENSE](LICENSE)

Free to use, copy, and distribute in binary form for any purpose.  
Source code becomes available under MIT on **2030-05-24**.

---

## Author

**Igor Lukyanov**  
Art2Dec SoftLab (Non-profitable SoftLab), 2026  
https://www.appservgrid.com
