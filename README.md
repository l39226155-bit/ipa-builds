# Drei iOS-Apps als unsignierte IPA

Dieses Repository baut drei Apps auf einem kostenlosen macOS-Runner bei GitHub
und legt jede als unsignierte `.ipa` ab. Du brauchst dafür keinen Mac, kein
Xcode und kein Apple-Developer-Konto.

## Was gebaut wird

| Ordner | App | Herkunft | Lizenz |
| --- | --- | --- | --- |
| `ScreenShield` | `ScreenShieldDemo` | `brianbeck/ScreenShield`, Beispiel-App | MIT |
| `CaptureGuard` | `OnScreenCaptureSample` (SwiftUI) | `kei-sidorov/CaptureGuard`, Beispiel-App | MIT |
| `FoodTruck` | `Food Truck` | `apple/sample-food-truck` | MIT |

`ScreenShield` und `CaptureGuard` sind Bibliotheken. Eine Bibliothek hat kein
App-Ziel, also kommt die IPA aus der jeweiligen Beispiel-App. Das dritte
Original-Repo (`e1abrador/ScreenMirror`) ist ein Jailbreak-Tweak (`.deb`) plus
eine macOS-App. Es hat kein iOS-App-Ziel, darum steht hier stattdessen Apples
Food-Truck-Beispiel.

## So bekommst du die IPAs

1. Repository auf GitHub pushen.
2. Tab *Actions* öffnen, links *Build 3 IPAs* wählen, *Run workflow* drücken.
3. Wenn der Lauf grün ist: unten im Lauf drei Artifacts laden:

   * `ScreenShield-unsigned-ipa` → `ScreenShield.ipa`
   * `CaptureGuard-unsigned-ipa` → `CaptureGuardSample.ipa`
   * `FoodTruck-unsigned-ipa` → `FoodTruck.ipa`

4. Entpacken. Jedes Artifact ist eine ZIP-Datei mit der `.ipa` darin.
5. Installieren: die IPA ist **unsigniert**. Signiere sie am PC mit
   [Sideloadly](https://sideloadly.io) oder AltStore und deiner Apple ID,
   während das iPhone per Kabel verbunden ist.

## Warum unsigniert

Signieren braucht dein Zertifikat und dein Profil. Beides gehört nicht in ein
Repository. Ein unsignierter Build lässt sich aber mit jedem Sideload-Tool
signieren, und das läuft auch auf Windows.

## Hinweise

* `CaptureGuard` warnt selbst: das UIKit-Beispiel nutzt private API. Darum wird
  hier nur das SwiftUI-Beispiel gebaut.
* `Food Truck` ist eine Beispiel-App von Apple. Sie zeigt eine Einkaufsliste für
  ein Food-Truck-Team. Das App-Gruppen-Entitlement wird beim unsignierten Build
  ignoriert.
* Der Workflow benutzt `macos-15` mit Xcode 16.
