# Raphael Nura Kernel

GitHub-Actions-CI fuer den Nura-Mainline-Kernel der Xiaomi Mi 9T Pro / Redmi K20 Pro
(xiaomi-raphael, SD855/sm8150).

## Workflow (`nura-raphael-kernel`, .github/workflows/build.yml)

- Klont den Nura-Kernel aus `https://github.com/GengWei1997/linux` (default Branch
  `raphael-v7.4.0`).
- Baut mit der deploy-bewaehrten Config (`kernel/config.full`, Basis 7.2.0) per
  Cross-Compile (gcc-12-aarch64-linux-gnu):
  - `Image` (vmlinuz), `sm8150-xiaomi-raphael.dtb`, Module
- Packt ein Debian-Paket `linux-image-<release>.deb` im Layout des UEFI-Install
  (boot/vmlinuz, boot/dtb, boot/config, boot/System.map, lib/modules).
- Laedt Artefakte hoch (`.deb`, `Image`, DTB).

## Ausloesen

`Actions` -> `nura-raphael-kernel` -> `Run workflow`. Parameter:

| Input | Default | Bedeutung |
|---|---|---|
| `kernel_ref` | `raphael-v7.4.0` | Tag/Branch in GengWei1997/linux |
| `localversion` | `-sm8150` | CONFIG_LOCALVERSION |
| `localversion_auto` | `n` | deterministisches Release; `y` haengt Git-Hash an |

## Install (Handy, UEFI+GRUB)

```sh
dpkg -i linux-image-<release>.deb
cp /boot/vmlinuz-<release> /boot/linux.efi
# /boot/dtb-<release> existiert bereits aus dem Paket
# grub.cfg: devicetree /boot/dtb-<release>
update-grub   # oder menueintrag anpassen + reboot
```

Rollback: altes Paket installieren (bzw. boot-Dateien aus raphael-uefi-install).