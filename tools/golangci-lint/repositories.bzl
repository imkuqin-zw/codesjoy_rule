"""Implementation of golangci-lint download."""

load(":versions.bzl", "get_platform_info")

def _golangci_lint_download_impl(repository_ctx):
    version = repository_ctx.attr.version
    os_name = repository_ctx.attr.os
    arch = repository_ctx.attr.arch
    base_url = repository_ctx.attr.base_url
    sha256 = repository_ctx.attr.sha256
    
    # 构建下载URL（如果需要自定义源）
    if base_url != "https://github.com/golangci/golangci-lint/releases/download":
        platform_info = {
            "url": "{}/{}/golangci-lint-{}-{}-{}.tar.gz".format(base_url, version, version.lstrip("v"), os_name, arch),
            "sha256": sha256,  # 自定义源可能没有预定义的SHA256
        }
    else:
        platform_info = get_platform_info(version, os_name, arch)
    
    if not platform_info:
        fail("Unsupported platform: {}_{} for version {}".format(os_name, arch, version))
    
    # 确定可执行文件名
    executable_name = "golangci-lint"
    if os_name == "windows":
        executable_name += ".exe"
    
    # 下载并解压
    if os_name == "windows":
        # Windows 使用 zip 格式
        repository_ctx.download_and_extract(
            url = platform_info["url"],
            sha256 = platform_info["sha256"],
            stripPrefix = "golangci-lint-{}-{}-{}".format(version.lstrip("v"), os_name, arch),
        )
    else:
        # Linux 和 macOS 使用 tar.gz 格式
        repository_ctx.download_and_extract(
            url = platform_info["url"],
            sha256 = platform_info["sha256"],
            stripPrefix = "golangci-lint-{}-{}-{}".format(version.lstrip("v"), os_name, arch),
        )
    
    # 生成版本信息文件
    version_info = {
        "version": version,
        "os": os_name,
        "arch": arch,
        "url": platform_info["url"],
        "sha256": platform_info["sha256"],
    }
    repository_ctx.file("VERSION.json", json.encode(version_info))
    
    # 简化的BUILD文件
    build_content = '''
exports_files(["{executable}"])

filegroup(
    name = "tool",
    srcs = ["{executable}"],
    visibility = ["//visibility:public"],
)'''.format(executable = executable_name)
    
    repository_ctx.file("BUILD.bazel", build_content)

golangci_lint_download = repository_rule(
    implementation = _golangci_lint_download_impl,
    attrs = {
        "version": attr.string(
            mandatory = True,
            doc = "Version of golangci-lint to download",
        ),
        "os": attr.string(
            mandatory = True,
            values = ["linux", "darwin", "windows"],
            doc = "Target operating system",
        ),
        "arch": attr.string(
            mandatory = True,
            values = ["amd64", "arm64"],
            doc = "Target architecture",
        ),
        "base_url": attr.string(
            default = "https://github.com/golangci/golangci-lint/releases/download",
            doc = "Base URL for downloading golangci-lint",
        ),
        "sha256": attr.string(
            doc = "SHA256 checksum of the archive (optional, will use predefined if not provided)",
        ),
    },
    doc = "Downloads golangci-lint for the specified platform",
)