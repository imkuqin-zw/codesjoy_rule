"""Toolchain definitions for golangci-lint."""

GolangciLintInfo = provider(
    doc = "Information about the golangci-lint toolchain.",
    fields = {
        "tool": "The golangci-lint executable.",
        "version": "The version of the golangci-lint tool.",
    },
)

def _golangci_lint_toolchain_impl(ctx):
    """Implementation of the golangci_lint_toolchain rule."""
    return [
        platform_common.ToolchainInfo(
            golangci_lint_info = GolangciLintInfo(
                tool = ctx.attr.tool,
                version = ctx.attr.version,
            ),
        ),
    ]

golangci_lint_toolchain = rule(
    implementation = _golangci_lint_toolchain_impl,
    attrs = {
        "tool": attr.label(
            doc = "The golangci-lint executable.",
            mandatory = True,
            executable = True,
            cfg = "exec",
        ),
        "version": attr.string(
            doc = "The version of the golangci-lint tool.",
            mandatory = True,
        ),
    },
    doc = "Defines a golangci-lint toolchain.",
)