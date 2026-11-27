# Contributing

Keep changes small and explain the concrete behavior being fixed. Run `./scripts/test.sh` and `ARCHS='arm64 x86_64' ./scripts/build.sh` before submitting.

Tests must not modify a contributor's network. Mock system commands or test pure parsing/quoting helpers. DNS-write and administrator-prompt acceptance tests require an explicitly chosen test service, recorded prior state and restoration afterward.

Never commit saved custom profiles, internal IPs, network-service names, logs, passwords, signing certificates or personal screenshots. Public resolver addresses and documentation-only addresses are acceptable. Add tests for input validation and privileged command construction when changing them.
