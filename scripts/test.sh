#!/bin/zsh
set -eu
cd "${0:A:h}/.."
TEST_DIR=$(mktemp -d)
trap 'rm -rf "$TEST_DIR"' EXIT
# Compile the real model/system helpers without starting the app or creating DNSStore.
sed '/^@main/,$d' Sources/DNSSwitcher.swift > "$TEST_DIR/main.swift"
cat Tests/checks.swift >> "$TEST_DIR/main.swift"
swiftc -swift-version 5 "$TEST_DIR/main.swift" -o "$TEST_DIR/checks"
"$TEST_DIR/checks"
