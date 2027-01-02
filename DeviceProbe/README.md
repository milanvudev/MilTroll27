# MilTroll27 Device Probe

A small, read-only iOS app for collecting basic device and OS build information.

## Data collected

- Device family reported by UIKit
- ProductType via `hw.machine`
- Hardware model via `hw.model`
- iOS version
- OS build via `kern.osversion`
- App bundle ID and app version

It does not collect serial numbers, UDIDs, Apple IDs, personal device names, certificates, or private keys. It does not request privileged entitlements, install components, modify system settings, or perform jailbreak/CoreTrust operations.

## Build

Run the GitHub Actions workflow **Build Device Probe IPA** manually, or push a change to this directory. Download the `MilTroll27-DeviceProbe` workflow artifact.

The IPA is packaged with an ad-hoc signature for CI verification. It is not an App Store-signed IPA. Import it using a standard sideloading tool such as AltStore or Sideloadly so it can be signed with your own Apple development identity.

The app targets iOS 16.0+ and arm64. It is intended to collect a baseline on the device, not to install TrollStore or test privileged signing behavior.
