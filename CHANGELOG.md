# Changelog

[Deutsch](CHANGELOG.de.md)

The main changes per ISO release, newest first. The git history has all the
details.

## 2026.12.23 – Kernel 7.3.10-2.4

- **Kernel 7.3.10:** Our kernel is now based on linux-surface 7.3.10-2. Its new
  `spi-hid` driver (Surface Pro X) stays available next to ours for the
  Laptop 7, which is called `spi-hid-qspi`. On the 13.8" the GPU driver logs
  "Mx Level 432 not found in the RPMh list" at boot; the GPU still reaches its
  full clock.
- **Faster boot (Surface Laptop 7):** The touch driver waited a good 2 s each
  for the touchpad and the touchscreen while loading, and the initramfs waited
  with it. Both devices are now brought up in the background; booting the 13.8"
  takes 15.6 s instead of 22.0 s. Also: lengths in
  input reports are checked, and unloading no longer sends commands to a device
  that is already switched off.
- **Interconnects were stuck at their highest level (Surface Laptop 7):** the
  crypto engine, which has no driver, kept the kernel from scaling down memory
  and the internal data paths. It is now disabled in the devicetree.
- **Lower standby drain (Surface Laptop 7):** the 13.8" now loses about 0.6 % of
  its battery per hour instead of about 1 % (measured over 19.6 hours with
  kernel 7.3.10-2.3).
- **Deepest sleep state in standby (Surface Laptop 7 13.8"):** from kernel
  7.3.10-2.4 on, the SoC also switches off its main supply and main clock in
  standby. This takes two patches (PCIe PHY, USB-C retimers), two kernel
  parameters and a sleep script. With the lid closed a USB keyboard or mouse no
  longer wakes the device; if it fell asleep with the lid open, the power button
  wakes it, not the lid.
- **Stable Wi-Fi address:** Wi-Fi got a new MAC address from a placeholder
  range at every boot. `surface-wifi-addr` now sets the real hardware address
  from the UEFI, the same one Windows uses.
- **The Wi-Fi country now takes effect:** `surface-wifi-country` had no effect
  so far because a kernel option was missing and the driver dropped the request
  silently.
- **Also in the kernel:** the display of the 13.8" is listed (no more warning
  at boot), eight temperature sensors get their ADC driver, MGLRU and huge
  pages (madvise) are on, `DEBUG_PREEMPT` is off.
- **Installed system:** `rtkit` gives PipeWire and the desktop real-time
  priority, the device shuts down at 5 % battery instead of 2 %, and the
  systemd-boot menu waits 1 s instead of 3 s.
- **A missing CPU core was not always detected:** On devices with 10 cores
  `surface-install` could miss the message in the kernel log.
- **`surface-firmware-xz`** deleted firmware that only existed as `.xz` on its
  second run.
- **Kernel updates build the initramfs only once**, and new installations no
  longer create a second, identical fallback image.
- **`surface-kmods`** no longer hides the new `spi-hid` driver of linux-surface
  7.3.10 and later; our module is called `spi-hid-qspi` there.
- **Surface Pro X:** The per-model devicetrees of linux-surface 7.3.10 are
  recognised (not tested on the device).

## 2026.12.06

- **Dead touchpad after a flat battery (Surface Laptop 7):** when the battery
  ran flat in standby, the touchpad stayed dead across reboots, in the UEFI
  too, until Windows was booted once. The embedded controller keeps it off
  after a posture change (lid closed → laptop) until a host has subscribed to
  its posture events. The new `surface-pos-events` service does that at every
  boot, like Windows. Cause found by
  [ItsLucas](https://github.com/ItsLucas/surface-laptop-7-ubuntu-kernel/commit/004e91d1e125ebdc0547673a3414395b2cdb7e61)
  (15"); confirmed on the 13.8" with a dead touchpad.
- **Shutdown hung for up to 90 s:** `iio-sensor-proxy` does not react to
  being stopped in the first minutes after boot; a shutdown or reboot in that
  time waited with the screen lit. The service is now stopped after 3 s.

## 2026.11.29 – kernel 7.3.1-1.6

- **Speaker dropouts fixed (SoundWire):** the two amplifiers of the Surface
  Laptop 7 sometimes fell off the bus when it left clock stop and then stayed
  silent until the next reboot. Three patches for `soundwire-qcom` fix that;
  clock stop stays on. The project's kernel contains them from 7.3.1-1.6, and
  for the unmodified linux-surface kernel `surface-kmods` builds the module
  (set `soundwire`).
  Root cause, patches and testing on the 15": [slaren](https://github.com/slaren)
  ([#3](https://github.com/DoM1niC/Archlinux-ARM64-Surface/pull/3)); the first
  of the three patches is by Oleg Keri (upstream). Confirmed on the 13.8":
  without the fix an amplifier was missing after 24 of 100 wakes.
- **External monitor after suspend:** a monitor on USB-C DisplayPort could
  stay dark after a resume until the cable was replugged. A patch for
  `drm/msm/dp` exits the PHY before the suspend. Analysis, patch and testing
  on the 15": [slaren](https://github.com/slaren)
  ([#4](https://github.com/DoM1niC/Archlinux-ARM64-Surface/pull/4)).
  Not yet tested with a monitor on the 13.8".

## 2026.11.27

- **Fn lock:** with Fn lock on, the keyboard reports a held button, which
  made clicks land in the wrong window. A libinput quirk hides it;
  `surface-install` sets it up. Debugging and the quirk for the 15":
  [slaren](https://github.com/slaren)
  ([#2](https://github.com/DoM1niC/Archlinux-ARM64-Surface/pull/2));
  extended to the 13.8".

## 2026.11.25 – kernel 7.3.1-1.5

- **Audio over DisplayPort:** monitors on USB-C show up as an output device.
  The missing DAI links are now part of the devicetree in the project's
  kernel. Idea, overlay and testing on the 15": [slaren](https://github.com/slaren)
  ([#1](https://github.com/DoM1niC/Archlinux-ARM64-Surface/pull/1)); taken
  over as a kernel patch for both sizes.
- README: games with Box64 and Proton, contact.

## 2026.11.22 – kernel 7.3.1-1.4

- **Hardware video codec (Iris)** enabled on the Surface Laptop 7.
- Devicetree: `gpucc` gets the MX and CX rails; without them the GPU failed
  once the video clock driver was loaded.

## 2026.11.18 – kernel 7.3.1-1.2

- **Userland:** the aarch64 port of Arch Linux is now the default; Arch Linux
  ARM remains selectable.
- The project's kernel loads zstd-compressed firmware; xz copies are only
  kept for kernels that need them.
- Wi-Fi regulatory country is set, `fstrim.timer` enabled.

## Thanks

- [slaren](https://github.com/slaren) for pull requests #1 to #4 (DisplayPort
  audio, Fn lock, speaker dropouts, monitor after suspend), including
  thorough testing on the 15" model.
- Oleg Keri for the SoundWire patch "disable the interrupt before gating the
  clock".
- [linux-surface](https://github.com/linux-surface) (Maximilian Luz) for the
  kernel and packages this project builds on.
