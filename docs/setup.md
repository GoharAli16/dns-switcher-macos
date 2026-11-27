---
layout: default
title: How to Change DNS on Mac with Saved Menu Bar Profiles
permalink: /setup.html
---
# Switch DNS profiles on macOS

[DNS Switcher](./) changes configured DNS servers through Apple's `networksetup`. Requires macOS 14+.

## Install the app

Download the universal ZIP from [GitHub Releases](https://github.com/GoharAli16/dns-switcher-macos/releases/latest), unzip and move DNS Switcher.app to Applications. Open it and look for its network icon in the menu bar. The first public release is ad-hoc signed and not notarized; macOS may require approval in Privacy & Security. Source builds are available.

## Record your starting configuration

Use System Settings → Network → the active network service → Details → DNS to record any custom resolvers. This matters on work, school and VPN networks. Automatic removes manual values; it is not a backup of your previous custom configuration.

## Choose or create a DNS profile

Check the Network line in the app's menu. Choose a built-in preset, or open Edit Profiles… and press +. Give the profile a name and enter valid IPv4 or IPv6 addresses separated by spaces, commas or lines. Leave the field empty for Automatic. DoH URLs and resolver hostnames are not valid inputs.

Use Now applies a custom profile. macOS may show an administrator authorization prompt. The app does not collect or save that password. If the active network service cannot be identified, the public build refuses a DNS change.

## Confirm the configuration

Refresh the app. The checkmark matches the configured DNS server set to a saved profile; it does not prove network reachability, ad blocking or encryption. You can also inspect DNS through Apple's System Settings.

## Automatic, reset and quit

Choose Automatic to clear manual DNS for the selected service. Restore a previous custom resolver list by reapplying a profile containing it. Reset to defaults changes saved profiles only. Quitting leaves the applied network configuration in place.

## Login startup

Enable Open at Login. macOS lists the app under General → Login Items & Extensions. Startup opens the menu bar utility without applying a DNS profile.

[DNS troubleshooting](troubleshooting.html) · [Apple's DNS settings guide](https://support.apple.com/guide/mac-help/change-dns-settings-on-mac-mh14127/mac)
