# Hardware inventory

This inventory describes the desktop targeted by this image. It combines the
existing README build information with devices visible to Linux at inspection
time. Connected peripherals, drivers, firmware and storage layouts can change;
absence from this list does not prove a component is not installed.

## Core components

| Component | Details |
| --- | --- |
| Motherboard | ASUS TUF GAMING X570-PLUS (WI-FI), board revision X.0x |
| Firmware | Version 2407, dated 2020-07-01 (reported by DMI) |
| CPU | AMD Ryzen 9 3900X, 1 socket, 12 cores / 24 threads, x86-64 |
| CPU cache | 384 KiB L1 data, 384 KiB L1 instruction, 6 MiB L2, 64 MiB L3 (aggregate) |
| CPU features | Boost enabled; AVX2, FMA, AES and AMD SVM reported by Linux |
| Memory | 64 GiB DDR4 installed, approximately 62.7 GiB usable by Linux, as recorded in the README |
| Graphics | XFX Radeon RX 580, 8 GiB VRAM; PCI ID `1002:67df`, subsystem `1682:c580`; `amdgpu` driver |

The GPU's PCI device ID covers several Ellesmere-based Radeon models; the XFX
subsystem identifies it as an RX 580. Linux reports 8,589,934,592 bytes of
VRAM. One HDMI connector was connected at inspection time; the monitor model
was not verified.

Memory module count, capacities, vendor, speed and slot configuration have not
been verified: reading the SMBIOS memory table requires elevated access on this
system. CPU cooler, power supply and case are also unknown.

## Storage

- **Samsung SSD 970 EVO 500GB:** NVMe SSD, approximately 465.8 GiB as
  reported by Linux; `nvme` driver.
- The observed layout has 600 MiB and 2 GiB partitions plus a 463.2 GiB
  partition containing an encrypted block device. This is a configuration
  snapshot, not an additional physical drive.
- An 8 GiB zram swap device was present; it is compressed RAM-backed swap,
  not a physical disk.
- Two AMD FCH SATA controllers were detected; no SATA disks were visible in
  the inspected block-device list.

## Networking and audio

| Device | Details |
| --- | --- |
| Wi-Fi | Intel Wireless-AC 9260, Wi-Fi 5 / 802.11ac, 160 MHz 2x2; `iwlwifi` driver |
| Bluetooth | Intel Wireless-AC 9260 Bluetooth adapter, USB ID `8087:0025` |
| Ethernet | Realtek RTL8111/8168/8211/8411 PCIe Gigabit Ethernet family; `r8169` driver |
| Motherboard audio | AMD Starship/Matisse HD Audio controller; `snd_hda_intel` driver |
| GPU audio | AMD Ellesmere HDMI audio; `snd_hda_intel` driver |

## USB devices observed

- Kinesis Adv360 keyboard (`29ea:0360`).
- Razer DeathAdder V2 mouse (`1532:0084`).
- Blue Microphones USB device (`046d:0ab7`); exact model not verified.
- Logitech C920 HD Pro webcam (`046d:0892`).
- Realtek RTS5411 USB hub and associated USB 3 hub interfaces.
- ASUS AURA LED controller (`0b05:18f3`).

These are connection-time observations, not necessarily permanent parts of the
build. Linux USB root hubs are omitted.

## Refreshing the inventory

Run the following on the desktop; device availability and driver assignments
may differ over time:

```sh
lscpu
free -h
lsblk -o NAME,SIZE,TYPE,MODEL,TRAN,ROTA
lspci -nnk
lsusb
```

For memory module details, if permitted, use `sudo dmidecode -t memory`. Avoid
publishing serial numbers, filesystem UUIDs or other identifiers when updating
this document. For current storage and GPU usage, run `just usage`.
