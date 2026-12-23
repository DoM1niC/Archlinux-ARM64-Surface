# Änderungen

[English](CHANGELOG.md)

Die wichtigsten Änderungen je ISO-Stand, neueste zuerst. Alle Einzelheiten
stehen im Git-Verlauf.

## 2026.12.23 – Kernel 7.3.10-2.4

- **Kernel 7.3.10:** Der eigene Kernel baut jetzt auf linux-surface 7.3.10-2
  auf. Dessen neuer `spi-hid`-Treiber (Surface Pro X) bleibt daneben erhalten,
  der für den Laptop 7 heißt `spi-hid-qspi`. Auf dem 13,8" meldet der
  GPU-Treiber beim Start „Mx Level 432 not found in the RPMh list“; die GPU
  erreicht trotzdem ihren vollen Takt.
- **Schnellerer Start (Surface Laptop 7):** Der Touch-Treiber wartete beim
  Laden für Touchpad und Touchscreen je gut 2 s, und das Initramfs wartete mit.
  Das Hochfahren der beiden Geräte läuft jetzt im Hintergrund; auf dem 13,8"
  dauert der Start noch 15,6 s statt 22,0 s. Außerdem: Längen
  in Eingabeberichten werden geprüft, und beim Entladen laufen keine Befehle
  mehr gegen das ausgeschaltete Gerät ins Leere.
- **Datenwege liefen dauerhaft auf höchster Stufe (Surface Laptop 7):** Die
  Krypto-Einheit, für die es keinen Treiber gibt, verhinderte, dass der Kernel
  Speicher und interne Datenwege herunterregelt. Sie ist jetzt im Devicetree
  abgeschaltet.
- **Weniger Verbrauch im Standby (Surface Laptop 7):** Auf dem 13,8" verliert
  der Akku noch etwa 0,6 % pro Stunde statt etwa 1 % (gemessen über
  19,6 Stunden mit Kernel 7.3.10-2.3).
- **Tiefster Schlafzustand im Standby (Surface Laptop 7 13,8"):** Ab Kernel
  7.3.10-2.4 schaltet der Chip im Standby auch Hauptversorgung und Haupttakt ab.
  Dafür sorgen zwei Patches (PCIe-PHY, USB-C-Retimer), zwei Kernelparameter und
  ein Schlaf-Skript. Bei geschlossenem Deckel wecken USB-Tastatur und -Maus das
  Gerät dadurch nicht mehr; ist es bei offenem Deckel eingeschlafen, weckt es die
  Ein/Aus-Taste, nicht der Deckel.
- **Feste WLAN-Adresse:** Das WLAN bekam bei jedem Start eine neue
  MAC-Adresse aus einem Platzhalterbereich. `surface-wifi-addr` setzt jetzt die
  echte Hardware-Adresse aus dem UEFI, dieselbe wie unter Windows.
- **WLAN-Land wirkt jetzt:** `surface-wifi-country` blieb bisher wirkungslos,
  weil dem Kernel eine Option fehlte und der Treiber die Angabe ohne Meldung
  verwarf.
- **Weiteres im Kernel:** Das Display des 13,8" ist eingetragen (keine Warnung
  beim Start mehr), acht Temperatursensoren bekommen ihren ADC-Treiber, MGLRU
  und große Speicherseiten (madvise) sind an, `DEBUG_PREEMPT` ist aus.
- **Installiertes System:** `rtkit` gibt PipeWire und dem Desktop
  Echtzeit-Priorität, das Gerät fährt schon bei 5 % statt 2 % Akku herunter,
  und das Menü von systemd-boot wartet 1 s statt 3 s.
- **Fehlender CPU-Kern wurde nicht immer erkannt:** Auf Geräten mit 10 Kernen
  konnte `surface-install` die Meldung im Kernel-Log übersehen.
- **`surface-firmware-xz`** löschte beim zweiten Lauf Firmware, die nur als
  `.xz` vorlag.
- **Kernel-Update baut das Initramfs nur noch einmal**, und neue Installationen
  erzeugen kein zweites, identisches Fallback-Image mehr.
- **`surface-kmods`** verdeckt ab linux-surface 7.3.10 nicht mehr dessen neuen
  `spi-hid`-Treiber; das eigene Modul heißt dort `spi-hid-qspi`.
- **Surface Pro X:** Die nach Modellen aufgeteilten Devicetrees von
  linux-surface 7.3.10 werden erkannt (nicht auf dem Gerät getestet).

## 2026.12.06

- **Totes Touchpad nach leerem Akku (Surface Laptop 7):** Lief der Akku im
  Standby leer, blieb das Touchpad danach über Neustarts hinweg tot, auch im
  UEFI, bis Windows einmal gestartet wurde. Der Embedded Controller sperrt es
  nach einem Lagewechsel (Deckel zu → Laptop), bis ein Betriebssystem seine
  Lage-Ereignisse abonniert hat. Der neue Dienst `surface-pos-events` tut das
  bei jedem Start, wie Windows. Ursache gefunden von
  [ItsLucas](https://github.com/ItsLucas/surface-laptop-7-ubuntu-kernel/commit/004e91d1e125ebdc0547673a3414395b2cdb7e61)
  (15"); auf dem 13,8" am toten Touchpad bestätigt.
- **Ausschalten hing bis zu 90 s:** `iio-sensor-proxy` reagiert in den ersten
  Minuten nach dem Start nicht aufs Beenden; Ausschalten oder Neustarten in
  dieser Zeit wartete mit leuchtendem Bildschirm. Der Dienst wird jetzt nach
  3 s beendet.

## 2026.11.29 – Kernel 7.3.1-1.6

- **Lautsprecher-Aussetzer behoben (SoundWire):** Die beiden Verstärker des
  Surface Laptop 7 verloren manchmal den Bus, wenn er aus dem Clock-Stop
  aufwachte, und blieben dann bis zum Neustart stumm. Drei Patches für
  `soundwire-qcom` beheben das; der Clock-Stop bleibt erhalten. Der eigene
  Kernel enthält sie ab 7.3.1-1.6, für das unveränderte linux-surface baut
  `surface-kmods` das Modul (Satz `soundwire`).
  Ursachensuche, Patches und Test auf dem 15": [slaren](https://github.com/slaren)
  ([#3](https://github.com/DoM1niC/Archlinux-ARM64-Surface/pull/3)); der erste
  der drei Patches stammt von Oleg Keri (upstream). Auf dem 13,8" bestätigt:
  ohne Korrektur fehlte bei 24 von 100 Weckvorgängen ein Verstärker.
- **Externer Monitor nach dem Ruhezustand:** Ein Monitor an USB-C
  (DisplayPort) konnte nach dem Aufwachen dunkel bleiben, bis das Kabel neu
  eingesteckt wurde. Ein Patch für `drm/msm/dp` fährt das PHY vor dem
  Ruhezustand herunter. Analyse, Patch und Test auf dem 15":
  [slaren](https://github.com/slaren)
  ([#4](https://github.com/DoM1niC/Archlinux-ARM64-Surface/pull/4)).
  Auf dem 13,8" noch nicht mit Monitor getestet.

## 2026.11.27

- **Fn-Sperre:** Mit eingeschalteter Fn-Sperre meldet die Tastatur einen
  gehaltenen Knopf, wodurch Klicks im falschen Fenster landeten. Ein
  libinput-Quirk blendet ihn aus; `surface-install` richtet ihn ein.
  Fehlersuche und Quirk für das 15": [slaren](https://github.com/slaren)
  ([#2](https://github.com/DoM1niC/Archlinux-ARM64-Surface/pull/2));
  auf das 13,8" ausgeweitet.

## 2026.11.25 – Kernel 7.3.1-1.5

- **Ton über DisplayPort:** Monitore an USB-C erscheinen als Ausgabegerät.
  Die fehlenden DAI-Links stecken jetzt im Devicetree des eigenen Kernels.
  Idee, Overlay und Test auf dem 15": [slaren](https://github.com/slaren)
  ([#1](https://github.com/DoM1niC/Archlinux-ARM64-Surface/pull/1)); für beide
  Größen als Kernel-Patch übernommen.
- README: Spiele mit Box64 und Proton, Kontakt.

## 2026.11.22 – Kernel 7.3.1-1.4

- **Hardware-Videocodec (Iris)** auf dem Surface Laptop 7 eingeschaltet.
- Devicetree: `gpucc` bekommt die Schienen MX und CX, sonst fiel die GPU aus,
  sobald der Videotakt-Treiber geladen war.

## 2026.11.18 – Kernel 7.3.1-1.2

- **Userland:** Standard ist jetzt der aarch64-Port von Arch Linux; Arch
  Linux ARM bleibt wählbar.
- Der eigene Kernel lädt zstd-komprimierte Firmware; xz-Kopien gibt es nur
  noch für Kernel, die sie brauchen.
- WLAN-Land wird gesetzt, `fstrim.timer` eingeschaltet.

## Dank

- [slaren](https://github.com/slaren) für die Pull Requests #1 bis #4
  (DisplayPort-Ton, Fn-Sperre, Lautsprecher-Aussetzer, Monitor nach dem
  Ruhezustand) samt gründlicher Tests auf dem 15"-Modell.
- Oleg Keri für den SoundWire-Patch „disable the interrupt before gating the
  clock“.
- [linux-surface](https://github.com/linux-surface) (Maximilian Luz) für
  Kernel und Pakete, auf denen dieses Projekt aufbaut.
