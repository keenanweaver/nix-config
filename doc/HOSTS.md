# `nixos-desktop`

## Notes

- Do not use USB 2.0 port 1, as it extends boot time dramatically. (Manual reference: 1.4 I/O Panel, **3 USB 2.0 Ports (USB_12)**, page 9)

## Hardware

- [ASRock X870E Taichi](https://www.asrock.com/mb/AMD/X870E%20Taichi/index.asp)
- AMD Ryzen 9 7950X3D
- XFX Speedster MERC310 AMD Radeon RX 7900XTX
- CORSAIR VENGEANCE DDR5 RAM 64GB (2x32GB) 6400MHz
- NZXT Kraken Elite 360mm AIO CPU Cooler
- Corsair RM850e (2023) PSU
- Crucial T700 2TB Gen5 NVMe M.2 SSD
- Samsung 4TB 990 EVO Plus PCIe 5.0 x2 M.2 Internal SSD
- [GIGABYTE - AORUS FO27Q3 - 27" QD OLED Gaming Monitor](https://www.gigabyte.com/Monitor/AORUS-FO27Q3)
- Lenovo Legion Y27q-20 Gaming Monitor, 27”
- Fractal Design North XL ATX mATX Mid Tower PC Case

## Peripherals

### Input

- 8BitDo Retro Mechanical Keyboard N Edition
- Logitech G502X
- Elgato Stream Deck MK.2

### Audio

- Schiit Modi+ DAC
- Rolls MX51s Mini-Mix 2
- Edifier R1850DB Bookshelf Speakers
- Audiotechnica ATH-AD700X
- Beyerdynamic DT 880 Premium 600 OHM Headphones

### Game

- 8BitDo Arcade Controller
- 8BitDo Arcade Stick for Xbox
- GameSir Cyclone 2 Wireless Controller
- Junkfood Snack Box MICRO XL
- Logitech G920 Racing Wheel

### Other

- Anker Powered USB Hub for Laptop, 7 Ports USB 3.0 Data Hub (UPC: 848061071467)
- BenQ ScreenBar Halo 2 LED Monitor Light
- CyberPower CP1500AVRLCD3 Intelligent LCD UPS System
- FlexiSpot Kana Pro Bamboo Standing Desk

## BIOS settings

- OC Tweaker -> Gaming Mode: **Disabled** (Wrong cores are parked when enabled)
- OC Tweaker -> DRAM Profile Configuration: **XMP1-6400**
- Advanced/ACPI Configuration -> Deep Sleep: **Enabled in S4 & S5** (Disable USB ports when off)
- Advanced/AMD Overclocking/Accept -> Precision Boost Overdrive: **Enabled**
- Advanced/PCI Configuration -> Above 4G Decoding: **Enabled**
- Advanced/PCI Configuration -> Resizable BAR: **Enabled**
- Advanced/PCI Configuration -> SR-IOV Support: **Enabled**
- Advanced/Onboard Device Configuration -> RGB LED: **Off**
- Advanced/Onboard Device Configuration -> BT On/Off: **On**
- Advanced/AMD CBS/NBIO Common Options/GFX Configuration -> DGPU Only Mode: **Enabled**
- Advanced/AMD CBS/SMU Common Options -> CPPC Dynamic Preferred Cores: **Driver** ([AMD 3D VCache CCD cores](https://wiki.cachyos.org/configuration/general_system_tweaks/#amd-3d-v-cache-optimizer))
- Boot -> CSM: **Disabled**
- Boot -> Fast Boot: **Disabled**

# `nixos-htpc`

## Hardware

- [ASRock B550M PRO4](https://www.asrock.com/mb/AMD/B550M%20Pro4/index.asp)
- AMD Ryzen 7 5800X
- XFX Swift AMD Radeon RX 9070XT Triple Fan Gaming Edition
- ARCTIC Freezer 36 - Single-Tower CPU Cooler
- Lian Li A3-mATX-WD-26.3L Micro Form Factor Chassis

## Peripherals

### Input

- Keychron K1 Pro QMK/VIA Wireless Custom Mechanical Keyboard
- Rapoo VT9PRO 4K Wireless Gaming Mouse

### Game

- 8BitDo Ultimate 2 Wireless Controller
- 8BitDo Ultimate 2C
- 8BitDo Ultimate Wireless Controller
- EasySMX X05
- Sony Dualsense Controller

### VR

- Valve Steam Frame

## Notes

### Steam Frame

[`vr.nix`](../modules/hosts/nixos-htpc/vr.nix) sets up Steam Link streaming
through SteamVR over the wireless adapter.

1. Plug the adapter into a USB 3 port. Check that `iw reg get` shows
   `country US` and that `rfkill list` shows nothing blocked (`nmcli radio wifi on` otherwise).
1. Install SteamVR. Its beta branch is set from Nix and applies once it is
   installed.
1. On the Frame, pair the adapter in Settings → Remote Play. Then go to
   Streaming Status → this host → Advanced → **Stream VR Without Game**.
1. Start SteamVR on the HTPC before launching a VR game from the headset.
   Otherwise the launch hangs on "opening game" (SteamVR-for-Linux #962).
1. If pairing fails, run Valve's
   [`frame-dongle-troubleshoot.sh`][frame-dongle].

# `nixos-laptop`

## Notes

### Secure Boot reset

1. Power on, F2 for BIOS.
1. Security tab.
1. Secure Boot → set Secure Boot Enable to **On**.
1. Open Expert Key Management
1. Enable Custom Mode.
1. Choose Delete All Keys
1. F10 to save & exit.

[frame-dongle]: https://github.com/ValveSoftware/SteamVR-for-Linux/blob/master/frame-dongle-troubleshoot.sh
