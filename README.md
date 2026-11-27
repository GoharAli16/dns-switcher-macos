# DNS Switcher for macOS — Menu Bar DNS Profiles

**Change your Mac’s DNS servers from the menu bar.** Switch between Cloudflare, Google, AdGuard, Control D, your own IPv4/IPv6 profiles, or Automatic network DNS.

[Download](https://github.com/GoharAli16/dns-switcher-macos/releases/latest) · [Website](https://goharali16.github.io/dns-switcher-macos/) · [Setup](https://goharali16.github.io/dns-switcher-macos/setup.html) · [Troubleshooting](https://goharali16.github.io/dns-switcher-macos/troubleshooting.html) · [MIT license](LICENSE)

DNS Switcher is a native SwiftUI macOS utility using Apple’s built-in `networksetup` tool. No account, analytics, DNS proxy, privileged background helper or third-party Swift dependencies. Resolver changes happen only when you choose a profile or click **Use Now**.

## Features

- Menu bar access to saved DNS profiles and the current configured profile.
- Presets for Automatic, Cloudflare, Google, AdGuard Ad-block and Control D Ad-block.
- Custom profiles with IPv4 and IPv6 address validation.
- Profile editor with add, delete, reorder and reset-to-defaults controls.
- Network-service selection based on the default route; refuses changes if no supported service can be identified.
- Optional **Open at Login**, managed through macOS ServiceManagement.
- Administrator authorization through the system prompt when required.

## Requirements and installation

Requires **macOS 14 Sonoma or newer**. Download the universal Apple silicon / Intel ZIP from [Releases](https://github.com/GoharAli16/dns-switcher-macos/releases/latest), extract it and move **DNS Switcher.app** to Applications. Open it and look for the network icon in the menu bar.

The first public release is **ad-hoc signed and not Apple notarized**. macOS may require approval in System Settings → Privacy & Security. You can review and build the MIT-licensed source instead. Intel compilation is checked; Intel runtime acceptance is not verified.

## Change DNS on Mac

1. Note your current DNS configuration in **System Settings → Network → your network service → Details → DNS** before making changes, especially if using work, school or VPN settings.
2. Open the menu bar menu and check **Network** to confirm the service being targeted.
3. Select a preset, or choose **Edit Profiles…** and create a custom profile.
4. Enter DNS server IP addresses separated by lines, commas or spaces. Hostnames and DoH URLs are not accepted.
5. Click **Use Now**, approving a macOS administrator prompt if required. The app does not ask you to save your administrator password.
6. Check the displayed profile after refresh. This reflects configured DNS servers, not a DNS leak, encryption, or reachability test.

## Return to Automatic DNS

Choose **Automatic**. This clears manually configured DNS servers for the selected service using `networksetup -setdnsservers <service> Empty`, so the network can supply DNS again.

Automatic does **not** restore a previous manually configured corporate/custom resolver list. Record that list first and save it as a profile if you need to restore it later. Quitting the app also does not undo applied DNS changes.

## Start at login

Enable **Open at Login** in the menu. Manage the registration in **System Settings → General → Login Items & Extensions**. Login startup opens the menu bar app; it does not automatically apply a DNS profile.

## DNS profiles and encryption

| Profile | Configured public resolver addresses |
| --- | --- |
| Automatic | Clears manual servers; uses network-supplied DNS |
| Cloudflare | `1.1.1.1`, `1.0.0.1` |
| Google | `8.8.8.8`, `8.8.4.4` |
| AdGuard Ad-block | `94.140.14.14`, `94.140.15.15`, `2a10:50c0::ad1:ff`, `2a10:50c0::ad2:ff` |
| Control D Ad-block | `76.76.2.2` |

These are public service endpoints, not personal credentials. The app does not implement DNS over HTTPS, DNS over TLS or a VPN. Provider filtering and availability depend on the resolver; choosing an “Ad-block” profile does not guarantee that every advertisement is blocked. No provider is claimed to be fastest for every connection.

Official references: [Cloudflare](https://developers.cloudflare.com/1.1.1.1/ip-addresses/) · [Google Public DNS](https://developers.google.com/speed/public-dns/docs/using) · [AdGuard DNS](https://adguard-dns.io/en/public-dns.html) · [Control D](https://docs.controld.com/docs/free-dns).

## Troubleshooting

- **No supported active service:** check your connection. VPN interfaces may not map to a configurable macOS network service; the app refuses a DNS change rather than choosing Wi-Fi blindly.
- **Administrator prompt cancelled:** no elevated change is made; read the displayed error and refresh.
- **Network stopped resolving:** return to Automatic or restore your recorded resolver profile. VPNs and device-management policies may override DNS.
- **Checkmark is not a privacy test:** it matches saved profiles against configured DNS servers. Split DNS, browser secure DNS and VPN resolvers can differ.
- **Reset to defaults:** resets the saved profile list only; it does not change the network’s current DNS.

[More troubleshooting](docs/troubleshooting.md) · [Apple DNS settings guide](https://support.apple.com/guide/mac-help/change-dns-settings-on-mac-mh14127/mac).

## Build and test from source

```sh
git clone https://github.com/GoharAli16/dns-switcher-macos.git
cd dns-switcher-macos
./scripts/test.sh
./scripts/build.sh
open 'dist/DNS Switcher.app'
```

Requires Xcode command-line tools. Build both architectures with:

```sh
ARCHS='arm64 x86_64' ./scripts/build.sh
```

The build creates an ad-hoc signed bundle without installing it or changing DNS. Tests check IP validation, fail-closed guards, shell argument round trips, AppleScript escaping and default profiles. They do not apply DNS settings or invoke an administrator prompt.

## Privacy and security

Profiles are stored locally in macOS UserDefaults for this app. The public bundle has its own identifier and does not import personal profiles from the original local build. No telemetry or profile uploads. DNS queries from your Mac go to the resolver you select, according to that provider’s policies. The app does not encrypt those queries itself.

No administrator password is collected or stored by the app. macOS handles elevated authorization if `networksetup` needs it. Do not share screenshots containing custom internal resolvers, network-service names or other private configuration. Public screenshots should be redacted before uploading.

Read [SECURITY.md](SECURITY.md). [Contributions](CONTRIBUTING.md) and focused bug reports are welcome.

## Provenance and validation

Recovered from a local Swift project and build script. The original Desktop app’s executable matched that project’s built executable byte-for-byte. The public source removes a personal default profile and hardens command quoting, input validation and unknown-interface handling. It is a separate public build, not a repackaged third-party download.

The initial public release is **v0.1.0**. Universal compilation and non-mutating checks are performed locally and in CI. DNS application, elevated authorization, VPN behavior, Intel runtime use and reboot-to-login acceptance are not yet verified for this public build. No screenshots or usage metrics are fabricated.

## License

MIT © 2026 Gohar Ali. Independent project; not affiliated with Apple or the listed DNS providers.
