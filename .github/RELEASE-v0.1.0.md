# DNS Switcher v0.1.0 — Menu Bar DNS Profiles for macOS

First public MIT-licensed release of a locally built native SwiftUI DNS utility.

Switch ordinary system DNS settings between public presets, custom IPv4/IPv6 profiles and Automatic network DNS. Includes a profile editor and optional Open at Login. Uses Apple's built-in networksetup; macOS asks for administrator authorization when needed.

## Install

Download **DNS-Switcher-v0.1.0-universal.zip**, extract and move **DNS Switcher.app** to Applications. Requires macOS 14+. Universal Apple silicon / Intel build. **Ad-hoc signed, not Apple notarized.** macOS may require approval in Privacy & Security. Source builds are supported.

No personal profiles, internal network settings or passwords are included. Initial public build uses a separate bundle identifier from the original personal app.

## Scope and validation

- Local universal compilation, signature checks and non-mutating validation/command-quoting tests.
- Does not provide DoH, DoT, a VPN, DNS benchmarking or a guarantee of ad blocking.
- Automatic clears manual DNS for the targeted service; it does not restore a previous custom resolver list.
- Applying DNS, administrative authorization, VPN compatibility, Intel runtime execution and reboot-to-login acceptance remain unverified for this public build.

SHA256SUMS.txt checks download integrity; it is not Apple notarization.

[Setup](https://goharali16.github.io/dns-switcher-macos/setup.html) · [Source](https://github.com/GoharAli16/dns-switcher-macos)
