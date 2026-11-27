---
layout: default
title: Mac DNS Switching Troubleshooting — Automatic, VPNs and Permissions
permalink: /troubleshooting.html
---
# DNS Switcher troubleshooting on Mac

[DNS Switcher](./) controls configured resolver addresses for a detected network service. It does not manage every resolver macOS, a browser, VPN or managed configuration may use.

## No supported active network service

The public build follows the default route and maps its interface to a macOS network service. If there is no usable match, it disables profile changes. Connect to a supported network and refresh. A VPN interface may not map to a service that `networksetup` can configure.

## Administrator authorization failed or cancelled

macOS may require an administrator to apply DNS. Cancelling that prompt stops the elevated operation. The app displays the error and does not store your password. Managed machines may restrict changes; follow your administrator's policies.

## DNS still looks unchanged in a browser

The selected profile describes configured service DNS only. Browser secure DNS, VPN split DNS, management profiles or another utility may supply different resolvers. Use System Settings and the relevant tool's settings to understand the active configuration. This app does not claim a DNS leak test.

## Internet access stopped after selecting a profile

Return to Automatic or restore your recorded previous resolver profile. Some networks block outside resolvers or need internal DNS. Do not assume a public provider is appropriate for every network.

## Automatic did not restore my custom DNS

Automatic clears manual DNS values so the network can supply them. It is not an undo history. Restore your saved custom profile if you need specific previous addresses. Quitting the app does not reverse a change.

## Reset to defaults did not change DNS

Reset to defaults resets the profile list. Apply a profile to change the network's current DNS.

## Does AdGuard or Control D block every ad?

No guarantee. Provider-based DNS filtering is different from filtering page elements or all app traffic. Results depend on the provider's filters, the network and how the application resolves names.

## Are DNS requests encrypted?

This app does not implement DoH or DoT. Entering public resolver IP addresses in ordinary system DNS settings is not an encrypted-DNS setup. Use a suitable separate encrypted DNS configuration if that is required.

[Setup guide](setup.html) · [Report a redacted bug](https://github.com/GoharAli16/dns-switcher-macos/issues)
