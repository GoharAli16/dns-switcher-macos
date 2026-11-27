# Security

Report vulnerabilities through GitHub's private vulnerability reporting for this repository. Do not post passwords, custom resolver endpoints, device-management settings or unredacted network logs publicly.

DNS Switcher invokes Apple's `networksetup` for the detected active network service. Validates IPv4/IPv6 values; administrative fallback separately escapes shell arguments and AppleScript literals. It does not install a privileged helper or store an administrator password. macOS displays an authorization prompt when needed.

The initial release is ad-hoc signed, not notarized. Review and build source if preferred. Changing DNS changes the resolver that receives system DNS queries. This app does not add DNS encryption or bypass VPN / management policies. Record existing custom DNS before using it; Automatic clears manual values rather than restoring an earlier custom list.
