---
layout: default
title: DNS Switcher for macOS — Menu Bar DNS Profiles
---
# Change DNS on Mac from the menu bar

**DNS Switcher** is a free, open-source macOS app for switching between saved DNS profiles. Choose Cloudflare, Google, AdGuard, Control D, custom IPv4/IPv6 servers, or Automatic network DNS.

[Download for macOS](https://github.com/GoharAli16/dns-switcher-macos/releases/latest) · [Source on GitHub](https://github.com/GoharAli16/dns-switcher-macos)

## Saved DNS profiles, a native Mac menu

Use the menu bar for quick profile selection. Open the profile editor to add your own resolver addresses, rename or reorder profiles, or reset the saved list. The app uses Apple's built-in `networksetup` tool and has no third-party Swift dependencies.

**Open at Login** is optional. Starting the app does not apply a profile; DNS changes happen when you select a profile or click Use Now.

## How to change your Mac’s DNS servers

1. Record any existing custom DNS settings before changing them.
2. Open DNS Switcher and check the network-service name in the menu.
3. Select a preset or create a profile with IPv4/IPv6 resolver addresses.
4. Approve the macOS administrator prompt if required.
5. Refresh to inspect the configured DNS profile.

[Read the full setup guide](setup.html)

## Return to Automatic DNS

Select Automatic to clear manual DNS servers for the chosen service and use network-supplied DNS. It does not restore a previous custom list. Save that list as a profile before switching if you need it again.

## Is this an encrypted DNS client or a VPN?

No. DNS Switcher changes ordinary system DNS server addresses. It does not provide DNS over HTTPS, DNS over TLS, a proxy or a VPN. Choosing a resolver does not by itself establish encrypted DNS.

## Privacy and requirements

No account, analytics or profile uploads. Saved profiles stay in local UserDefaults. Your selected DNS provider can receive your Mac's DNS queries under its policies.

Requires **macOS 14 Sonoma or newer**. The download is a universal Apple silicon / Intel build. The first public release is **ad-hoc signed and not Apple notarized**. Intel runtime use and privileged DNS writes remain unverified for this public build. Review or build the MIT-licensed source if preferred.

## DNS changes not taking effect?

VPNs, browser secure DNS and managed-network policies can use other resolvers. The app's profile checkmark matches configured server addresses; it is not a leak, reachability or encryption test.

[Read troubleshooting](troubleshooting.html) · [Report an issue](https://github.com/GoharAli16/dns-switcher-macos/issues) · [MIT license](https://github.com/GoharAli16/dns-switcher-macos/blob/main/LICENSE)

Independent project by Gohar Ali. Not affiliated with Apple, Cloudflare, Google, AdGuard or Control D.

<script type="application/ld+json">
{"@context":"https://schema.org","@type":"SoftwareApplication","name":"DNS Switcher for macOS","url":"https://goharali16.github.io/dns-switcher-macos/","description":"Open-source Mac menu bar utility for custom IPv4 and IPv6 DNS profiles, public resolver presets and Automatic DNS.","operatingSystem":"macOS 14 or newer","applicationCategory":"UtilitiesApplication","softwareVersion":"0.1.0","license":"https://github.com/GoharAli16/dns-switcher-macos/blob/main/LICENSE","downloadUrl":"https://github.com/GoharAli16/dns-switcher-macos/releases/latest","offers":{"@type":"Offer","price":"0","priceCurrency":"USD"},"author":{"@type":"Person","name":"Gohar Ali","url":"https://github.com/GoharAli16"}}
</script>
