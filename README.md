# 🌐 T6 Open NAT Script

![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?style=flat-square&logo=powershell&logoColor=white) ![Batch](https://img.shields.io/badge/Batch-launcher-4D4D4D?style=flat-square&logo=windowsterminal&logoColor=white) ![Windows](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D4?style=flat-square&logo=windows&logoColor=white) ![UPnP](https://img.shields.io/badge/UPnP-router%20mapping-00A98F?style=flat-square) ![Port](https://img.shields.io/badge/port-3074%20TCP%20%2B%20UDP-F5A623?style=flat-square) ![Call of Duty](https://img.shields.io/badge/Call%20of%20Duty-Black%20Ops%20II-1D1D1D?style=flat-square)

> **Strict NAT ruining your lobbies?** This opens port **3074** on both sides — the Windows Firewall *and* your router — in one run, so **Call of Duty: Black Ops II (T6)** can host and join games properly. 🎮

Port 3074 (TCP + UDP) is the one the Call of Duty matchmaking uses. If it is closed you get **Strict/Moderate NAT**: long searches, empty lobbies, dropped connections and no hosting. Doing it by hand means digging through the firewall *and* logging into the router. This script does both by itself. ⚡

---

## 🚀 Quick start

1. ⬇️ Download `RNX-PortForward-3074.ps1` and `RNX-PortForward-LAUNCH.bat` into the **same folder**.
2. 🖱️ Right-click `RNX-PortForward-LAUNCH.bat` → **Run as administrator**.
3. ✅ Read the summary at the end and launch the game.

> 💡 The `.bat` is only a launcher: it calls the script with `-ExecutionPolicy Bypass` so Windows does not block it. You can also run the `.ps1` directly from an elevated PowerShell.

---

## 🔍 What it actually does

| Step | Action |
|------|--------|
| 🧭 **Detects your LAN IP** | Picks the first real IPv4 address of the machine (ignores `127.*` and link-local ones) |
| 🛡️ **Windows Firewall** | Creates two inbound *Allow* rules, `RNX - Puerto 3074 TCP` and `RNX - Puerto 3074 UDP`, for every profile |
| 📡 **Router (UPnP)** | Adds the TCP and UDP port mappings pointing at your LAN IP, through the `HNetCfg.NATUPnP` interface |
| 📋 **Summary** | Prints port, protocols and the IP everything was pointed at |

**It never duplicates anything**: if a firewall rule or a router mapping already exists, it says so and moves on, so you can run it as many times as you like. 🔁

---

## 📦 Requirements

- 🪟 Windows 10 or 11 with PowerShell 5.1 (ships with Windows)
- 🔑 **Administrator rights** — the script declares `#Requires -RunAsAdministrator`, so it will refuse to run without them
- 📡 **UPnP enabled on your router**. If it is off, the script tells you and only the firewall half gets done

---

## 🧯 Troubleshooting

- **"El router no soporta UPnP o UPnP esta desactivado"** — turn UPnP on in your router's settings (usually under *Advanced* / *NAT forwarding*) and run it again. If your ISP router doesn't allow it, forward port 3074 TCP+UDP to your PC's IP by hand.
- **NAT still strict** — check your PC has a **fixed/reserved LAN IP**. If DHCP hands it a different address later, the router mapping points at the wrong machine; run the script again to refresh it.
- **Double NAT** (router behind another router or CG-NAT) — UPnP can only open the first one; the second one is up to your ISP.

---

## 🧹 Undoing it

Firewall rules:

```powershell
Remove-NetFirewallRule -DisplayName "RNX - Puerto 3074 TCP"
Remove-NetFirewallRule -DisplayName "RNX - Puerto 3074 UDP"
```

Router mappings: remove the `RNX Port 3074` entries from your router's UPnP / port-forwarding list.

---

> ⚠️ Opening a port exposes that port of your PC to the internet. 3074 is only used by the game while you are playing, but remove the rules if you no longer need them.
>
> 🛠️ **RNX Port Forwarder v1.0** by [Ren0X1](https://github.com/Ren0X1).
