"""Implementation of golangci-lint rule."""

bat_content_tpl = """@echo off
:: 切换到项目根目录（Bazel设置的WORKSPACE目录）
cd /D "%BUILD_WORKSPACE_DIRECTORY%"

:: 获取脚本所在目录（用于定位runfiles）
set SCRIPT_DIR=%~dp0

:: 执行工具（使用runfiles路径）
"%SCRIPT_DIR%\\{tool}" {args} %*
if %errorlevel% neq 0 (
    exit /b %errorlevel%
)
"""

shell_content_tpl = """#!/bin/bash
# 切换到项目根目录（Bazel设置的WORKSPACE目录）
cd "$BUILD_WORKSPACE_DIRECTORY"

# 执行工具（使用runfiles路径）
"$0.runfiles/_main/{tool}" {args} "$@"
if [ $? -ne 0 ]; then
    exit $?
fi
"""

def _golangci_lint_impl(ctx):
    """Implementation of the golangci_lint rule."""

    # Get the golangci-lint tool from the toolchain
    toolchain = ctx.toolchains["//toolchains/golangci-lint:golangci_lint_toolchain_type"]
    golangci_lint_tool = toolchain.golangci_lint_info.tool.files.to_list()[0]

    # Prepare input files
    input_files = []
    for src in ctx.files.srcs:
        input_files.append(src)

    if ctx.file.config:
        input_files.append(ctx.file.config)

    args_list = []

    # Add config file if provided
    if ctx.file.config:
        args_list.append("-c")
        args_list.append('"' + ctx.file.config.path + '"')

    # Add command (run is default)
    args_list.append("run")

    # Add timeout
    if ctx.attr.timeout:
        args_list.append("--timeout")
        args_list.append(ctx.attr.timeout)

    # Add verbose flag
    if ctx.attr.verbose:
        args_list.append("-v")

    # Add fix flag
    if ctx.attr.fix:
        args_list.append("--fix")

    # Add enable/disable linters
    if ctx.attr.enable:
        for linter in ctx.attr.enable:
            args_list.append("-E")
            args_list.append(linter)

    if ctx.attr.disable:
        for linter in ctx.attr.disable:
            args_list.append("-D")
            args_list.append(linter)

    # Add source paths
    if ctx.attr.paths:
        args_list.extend(ctx.attr.paths)
    else:
        args_list.append("./...")

    args_str = " ".join(args_list)

    # Create shell script for Unix-like systems
    shell_script = ctx.actions.declare_file(ctx.label.name + ".sh")
    shell_content = shell_content_tpl.format(
        tool = golangci_lint_tool.short_path,
        args = args_str,
    )
    ctx.actions.write(
        output = shell_script,
        content = shell_content,
        is_executable = True,
    )

    # Create batch script for Windows
    bat_script = ctx.actions.declare_file(ctx.label.name + ".bat")
    bat_content = bat_content_tpl.format(
        tool = golangci_lint_tool.short_path.replace("/", "\\"),
        args = args_str,
    )
    ctx.actions.write(
        output = bat_script,
        content = bat_content,
        is_executable = True,
    )

    # Return runfiles and executable info
    runfiles = ctx.runfiles(
        files = input_files + [golangci_lint_tool],
    )

    return [
        DefaultInfo(
            executable = shell_script,
            runfiles = runfiles,
        ),
    ]

golangci_lint = rule(
    implementation = _golangci_lint_impl,
    attrs = {
        "srcs": attr.label_list(
            doc = "Go source files to lint",
            allow_files = [".go"],
        ),
        "config": attr.label(
            doc = "golangci-lint configuration file",
            allow_single_file = [".yml", ".yaml", ".toml", ".json"],
        ),
        "timeout": attr.string(
            doc = "Timeout for linting (e.g., '5m')",
            default = "5m",
        ),
        "verbose": attr.bool(
            doc = "Enable verbose output",
            default = False,
        ),
        "fix": attr.bool(
            doc = "Fix found issues (if supported by linters)",
            default = False,
        ),
        "enable": attr.string_list(
            doc = "Enable specific linters",
            default = [],
        ),
        "disable": attr.string_list(
            doc = "Disable specific linters",
            default = [],
        ),
        "paths": attr.string_list(
            doc = "Paths to lint (default: ./...)",
            default = [],
        ),
    },
    executable = True,
    toolchains = ["//toolchains/golangci-lint:golangci_lint_toolchain_type"],
    doc = "Run golangci-lint on Go source files",
)