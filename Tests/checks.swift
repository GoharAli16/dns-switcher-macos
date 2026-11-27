for valid in ["1.1.1.1", "8.8.8.8", "2001:db8::1", "::1"] {
    precondition(NetworkSetup.isValidIP(valid))
}
for invalid in ["", "1.1.1.999", "1.1.1.1; echo test", "https://dns.example/dns-query", "not-an-ip"] {
    precondition(!NetworkSetup.isValidIP(invalid))
}
// Invalid input must fail before any DNS-changing or administrator command runs.
precondition(NetworkSetup.setServers(["bad"], service: "test") != nil)
precondition(NetworkSetup.setServers([], service: "") != nil)
for value in ["Wi-Fi", "Office's Ethernet", "quote\" and \\ slash", "$(printf unexpected); `printf unexpected`", "line\nbreak"] {
    let result = NetworkSetup.run("/bin/sh", ["-c", "printf '%s' " + NetworkSetup.shellQuote(value)])
    precondition(result.code == 0 && result.out == value, "Shell quoting failed")
}
precondition(NetworkSetup.appleScriptLiteral("a\"b\\c\nd") == "\"a\\\"b\\\\c\\nd\"")
precondition(DNSProfile.defaults.count == 5)
precondition(DNSProfile.defaults.first?.isAutomatic == true)
precondition(DNSProfile.defaults.allSatisfy { $0.servers.allSatisfy(NetworkSetup.isValidIP) })
print("PASS: IPv4/IPv6 validation, fail-closed input guards, shell round trips, AppleScript escaping and default profiles. No DNS changes performed.")
