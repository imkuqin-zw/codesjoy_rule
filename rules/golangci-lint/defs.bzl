"""Public API for golangci-lint rules."""

load(":impl.bzl", _golangci_lint = "golangci_lint")

golangci_lint = _golangci_lint