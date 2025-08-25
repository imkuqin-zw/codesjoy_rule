"""Implementation of addlicense rule."""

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
    exit /b $?
fi
"""

def _addlicense_fix_impl(ctx):
    """Implementation of the addlicense_fix rule."""

    # Get the addlicense tool from the toolchain
    toolchain = ctx.toolchains["//toolchains/addlicense:addlicense_toolchain_type"]
    addlicense_tool = toolchain.addlicense_info.tool.files.to_list()[0]

    # Prepare input files
    input_files = []
    for src in ctx.files.srcs:
        input_files.append(src)

    if ctx.file.license_file:
        input_files.append(ctx.file.license_file)

    args_list = []

    # Add license file if provided
    if ctx.file.license_file:
        args_list.append("-f")
        args_list.append('"' + ctx.file.license_file.path + '"')

    # Add license type
    if ctx.attr.license_type:
        args_list.append("-l")
        args_list.append(ctx.attr.license_type)

    # Add year
    if ctx.attr.year:
        args_list.append("-y")
        args_list.append(ctx.attr.year)

    # Add owner
    if ctx.attr.owner:
        args_list.append("-c")
        args_list.append('"' + ctx.attr.owner + '"')

    # Add ignore patterns
    for pattern in ctx.attr.ignore_patterns:
        args_list.append("-ignore")
        args_list.append('"' + pattern + '"')

    # Add source files
    for src in ctx.files.srcs:
        args_list.append('"' + src.path + '"')

    is_windows = ctx.target_platform_has_constraint(
        ctx.attr._windows_constraint[platform_common.ConstraintValueInfo],
    )
    if is_windows:
        executable = ctx.actions.declare_file(ctx.label.name + "_runner.bat")
        ctx.actions.write(
            output = executable,
            content = bat_content_tpl.format(
                tool = addlicense_tool.path.replace("/", "\\"),
                args = " ".join(args_list),
            ),
            is_executable = True,
        )
    else:
        executable = ctx.actions.declare_file(ctx.label.name + "_runner.sh")
        ctx.actions.write(
            output = executable,
            content = shell_content_tpl.format(
                tool = addlicense_tool.short_path,
                args = " ".join(args_list),
            ),
            is_executable = True,
        )
    return [DefaultInfo(executable = executable, runfiles = ctx.runfiles(files = [addlicense_tool] + ctx.files.srcs))]

_addlicense_fix = rule(
    implementation = _addlicense_fix_impl,
    executable = True,
    attrs = {
        "_windows_constraint": attr.label(default = "@platforms//os:windows"),
        "srcs": attr.label_list(
            allow_files = True,
            doc = "Source files to add license headers to.",
        ),
        "license_file": attr.label(
            allow_single_file = True,
            doc = "License header file to add to source files.",
        ),
        "ignore_patterns": attr.string_list(
            default = [],
            doc = "List of file patterns to ignore.",
        ),
        "license_type": attr.string(
            default = "apache",
            doc = "license type: apache, bsd, mit, mpl (default \"apache\")",
        ),
        "year": attr.string(
            default = "2025",
            doc = "copyright year (default \"2025\")",
        ),
        "owner": attr.string(
            default = "Google LLC",
            doc = "copyright owner (default \"Google LLC\")",
        ),
    },
    toolchains = ["//toolchains/addlicense:addlicense_toolchain_type"],
    doc = "Rule to add license headers to source files.",
)

def _addlicense_check_impl(ctx):
    """Implementation of the addlicense_check rule."""

    # Get the addlicense tool from the toolchain
    toolchain = ctx.toolchains["//toolchains/addlicense:addlicense_toolchain_type"]
    addlicense_tool = toolchain.addlicense_info.tool.files.to_list()[0]

    # Prepare input files
    input_files = []
    for src in ctx.files.srcs:
        input_files.append(src)

    if ctx.file.license_file:
        input_files.append(ctx.file.license_file)

    # Build command arguments
    args = ctx.actions.args()
    args.add("-check")

    # Add license file if provided
    if ctx.file.license_file:
        args.add("-f", ctx.file.license_file.path)

    # Add license type
    if ctx.attr.license_type:
        args.add("-l", ctx.attr.license_type)

    # Add year
    if ctx.attr.year:
        args.add("-y", ctx.attr.year)

    # Add owner
    if ctx.attr.owner:
        args.add("-c", ctx.attr.owner)

    # Add ignore patterns
    for pattern in ctx.attr.ignore_patterns:
        args.add("-ignore", pattern)

    # Add source files
    for src in ctx.files.srcs:
        args.add(src.path)

    # Create output directory
    output_dir = ctx.actions.declare_directory(ctx.label.name + "_output")

    # Create the action
    ctx.actions.run(
        inputs = input_files,
        outputs = [output_dir],
        executable = addlicense_tool,
        arguments = [args],
        mnemonic = "AddLicense",
        progress_message = "Adding license headers to %s" % ctx.label.name,
        use_default_shell_env = True,
    )

    return [DefaultInfo(files = depset([output_dir]))]


_addlicense_check = rule(
    implementation = _addlicense_check_impl,
    attrs = {
        "srcs": attr.label_list(
            allow_files = True,
            doc = "Source files to add license headers to.",
        ),
        "license_file": attr.label(
            allow_single_file = True,
            doc = "License header file to add to source files.",
        ),
        "ignore_patterns": attr.string_list(
            default = [],
            doc = "List of file patterns to ignore.",
        ),
        "license_type": attr.string(
            default = "apache",
            doc = "license type: apache, bsd, mit, mpl (default \"apache\")",
        ),
        "year": attr.string(
            default = "2025",
            doc = "copyright year (default \"2025\")",
        ),
        "owner": attr.string(
            default = "Google LLC",
            doc = "copyright owner (default \"Google LLC\")",
        ),
    },
    toolchains = ["//toolchains/addlicense:addlicense_toolchain_type"],
    doc = "Rule to add license headers to source files.",
)

def addlicense_check(name, srcs, license_file = None, license_type = "apache", year = "2025", owner = "Google LLC", ignore_patterns = [], **kwargs):
    """Macro to create a check-only addlicense target.

    Args:
        name: Name of the target.
        srcs: Source files to check.
        license_file: License header file. Defaults to //license_header.txt.
        ignore_patterns: File patterns to ignore.
        license_type: License type. Defaults to "apache".
        year: Copyright year. Defaults to "2025".
        owner: Copyright owner. Defaults to "Google LLC".
        **kwargs: Additional arguments passed to addlicense rule.
    """

    _addlicense_check(
        name = name,
        srcs = srcs,
        license_file = license_file,
        license_type = license_type,
        year = year,
        owner = owner,
        ignore_patterns = ignore_patterns,
        **kwargs
    )

def addlicense_fix(name, srcs, license_file = None, license_type = "apache", year = "2025", owner = "Google LLC", ignore_patterns = [], **kwargs):
    """Macro to create a fix addlicense target.

    Args:
        name: Name of the target.
        srcs: Source files to fix.
        license_file: License header file. Defaults to //license_header.txt.
        ignore_patterns: File patterns to ignore.
        license_type: License type. Defaults to "apache".
        year: Copyright year. Defaults to "2025".
        owner: Copyright owner. Defaults to "Google LLC".
        **kwargs: Additional arguments passed to addlicense rule.
    """

    _addlicense_fix(
        name = name,
        srcs = srcs,
        license_file = license_file,
        license_type = license_type,
        year = year,
        owner = owner,
        ignore_patterns = ignore_patterns,
        **kwargs
    )
