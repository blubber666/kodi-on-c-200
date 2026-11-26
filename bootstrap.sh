
#!/usr/bin/env bash
set -euo pipefail

mkdir -p docs hardware toolchain kernel rootfs kodi scripts build

cat > README.md <<'EOF'
# Kodi on Popcorn Hour C-200

Standalone Linux + Kodi project for the Popcorn Hour C-200.

Target hardware:
- Sigma Designs SMP8643
- MIPS architecture
- 512 MB RAM (reported specification; verify against hardware)

Goal:
Boot directly into Kodi, without the original NMT user interface.

## Development status

This repository is experimental. No bootable image is available yet.

| Component | Status |
|---|---|
| Hardware identification | Initial |
| Original firmware analysis | Pending |
| Kernel source recovery | Pending |
| MIPS toolchain | Pending |
| Sigma media interfaces | Pending |
| Kodi port | Pending |
| Bootable image | Not built |

## Safety

Do not flash NAND or overwrite the bootloader during development.
Keep an untouched copy of the original firmware.

See [docs/PLAN.md](docs/PLAN.md).
EOF

cat > docs/HARDWARE.md <<'EOF'
# C-200 hardware notes

Target: Popcorn Hour C-200.

Known target identification:
- SoC: Sigma Designs SMP8643
- CPU family: MIPS
- UART: serial console is the intended initial access route

Reported specifications requiring primary-source verification:
- CPU clock: 667 MHz
- RAM: 512 MB
- NAND: 256 MB
- Original kernel: Linux 2.6.22.19

## Critical unknowns

1. Exact CPU endianness and ABI used by the stock firmware.
2. Bootloader identity and supported boot commands.
3. Kernel configuration and vendor patches.
4. Sigma video decoder API and binary libraries.
5. Audio output and HDMI interfaces.
6. Remote-control input interface.
7. Available RAM after boot.

Do not assume SMP8656 binaries or drivers are compatible with SMP8643.
EOF

cat > docs/PLAN.md <<'EOF'
# Development plan

## Stage 1 - Preserve and identify
- Obtain the latest official C-200 firmware.
- Record firmware filename, version and checksum.
- Extract contents without modifying the original.
- Identify kernel, modules, libraries and bootloader.
- Record UART boot log.

## Stage 2 - Reproducible toolchain
- Identify target ABI and endianness from firmware binaries.
- Select a matching MIPS cross compiler.
- Build a trivial test executable.
- Verify it on a safe Linux environment before device testing.

## Stage 3 - Linux
- Recover vendor kernel source and patches.
- Reproduce the original kernel configuration.
- Build a kernel without flashing it.
- Establish a safe boot test method.

## Stage 4 - Media hardware
- Identify Sigma decoder interfaces.
- Identify audio and display interfaces.
- Determine whether vendor libraries can be reused.
- Test each interface independently.

## Stage 5 - Kodi
- Select a Kodi/XBMC revision compatible with the available
  compiler, libc and graphics interfaces.
- Implement missing platform integration.
- Test UI and media playback separately.

## Stage 6 - Image
- Assemble root filesystem.
- Configure automatic Kodi startup.
- Create a recoverable boot image.
- Test before any permanent installation.

No stage is considered complete without a reproducible test.
EOF

cat > docs/BOOT.md <<'EOF'
# UART and boot investigation

UART is initially for observation and recovery, not blind flashing.

Record:
- Adapter voltage: verify 3.3 V TTL compatibility.
- TX, RX and GND pin mapping.
- Serial settings from verified device documentation.
- Complete bootloader output.
- Bootloader commands and environment variables.

Never connect an RS-232 voltage-level interface directly to TTL UART.
Never transmit boot or flash commands until the boot process is understood.
EOF

cat > toolchain/README.md <<'EOF'
# MIPS toolchain

Do not select a compiler based only on the SMP8643 model name.

First determine:
- ELF class and machine type
- Endianness
- ABI (o32/n32/n64)
- ISA level
- Floating-point ABI
- libc and dynamic linker

Record the results in docs/TOOLCHAIN.md before selecting a compiler.
EOF

cat > docs/TOOLCHAIN.md <<'EOF'
# Toolchain identification

Status: NOT YET VERIFIED.

Required evidence:
- `file` output for stock executables
- `readelf -h` output
- `readelf -A` output where available
- ELF interpreter from `readelf -l`
- libc identity and version

Compiler selection must follow this evidence.
EOF

cat > scripts/check-host.sh <<'EOF'
#!/usr/bin/env bash
set -eu

echo "Host: $(uname -a)"
echo
for tool in git make gcc file readelf sha256sum; do
    if command -v "$tool" >/dev/null 2>&1; then
        printf '%-12s %s\n' "$tool" "$(command -v "$tool")"
    else
        printf '%-12s MISSING\n' "$tool"
    fi
done
echo
echo "No device changes or firmware flashing performed."
EOF

chmod +x scripts/check-host.sh

cat > .gitignore <<'EOF'
*.o
*.a
*.so
*.elf
*.bin
*.img
*.iso
*.tar
*.tar.gz
*.xz
*.log
output/
staging/
dl/
build/tmp/
EOF

cat > STATUS.md <<'EOF'
# Project status

Initial repository scaffold created.

No kernel has been compiled.
No Kodi binary has been compiled.
No Sigma hardware driver has been verified.
No device has been modified.

Next required input: original firmware and UART boot log.
EOF

echo "C200-KODI project scaffold created."
echo "Next: run ./scripts/check-host.sh"
