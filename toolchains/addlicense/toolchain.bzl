"""Toolchain definitions for addlicense."""

AddlicenseToolchainInfo = provider(
    doc = "Information about the addlicense toolchain.",
    fields = {
        "tool": "The addlicense executable.",
        "version": "The version of the addlicense tool.",
    },
)

def _addlicense_toolchain_impl(ctx):
    """Implementation of the addlicense_toolchain rule."""
    return [
        platform_common.ToolchainInfo(
            addlicense_info = AddlicenseToolchainInfo(
                tool = ctx.attr.tool,
                version = ctx.attr.version,
            ),
        ),
    ]

addlicense_toolchain = rule(
    implementation = _addlicense_toolchain_impl,
    attrs = {
        "tool": attr.label(
            doc = "The addlicense executable.",
            mandatory = True,
            executable = True,
            cfg = "exec",
        ),
        "version": attr.string(
            doc = "The version of the addlicense tool.",
            mandatory = True,
        ),
    },
    doc = "Defines an addlicense toolchain.",
)