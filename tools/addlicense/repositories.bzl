"""Implementation of addlicense download."""

load(":versions.bzl", "get_platform_info")

def _addlicense_download_impl(repository_ctx):
    version = repository_ctx.attr.version
    os_name = repository_ctx.attr.os
    arch = repository_ctx.attr.arch
    base_url = repository_ctx.attr.base_url
    sha256 = repository_ctx.attr.sha256
    
    # 构建下载URL（如果需要自定义源）
    if base_url != "https://github.com/google/addlicense/releases/download":
        platform_info = {
            "url": "{}/{}/addlicense_{}_{}.tar.gz".format(base_url, version, os_name, arch),
            "sha256": sha256,  # 自定义源可能没有预定义的SHA256
        }
    else:
        platform_info = get_platform_info(version, os_name, arch)
    
    if not platform_info:
        fail("Unsupported platform: {}_{} for version {}".format(os_name, arch, version))
    
    executable_name = "addlicense" + (".exe" if os_name == "windows" else "")
    
    # 下载并解压tar.gz文件
    if platform_info["url"].endswith(".tar.gz"):
        repository_ctx.download_and_extract(
            url = platform_info["url"],
            sha256 = platform_info["sha256"],
            stripPrefix = "",
        )
    elif platform_info["url"].endswith(".zip"):
        repository_ctx.download_and_extract(
            url = platform_info["url"],
            sha256 = platform_info["sha256"],
            stripPrefix = "",
        )
    else:
        repository_ctx.download(
            url = platform_info["url"],
            sha256 = platform_info["sha256"],
            output = executable_name,
            executable = True,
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

addlicense_download = repository_rule(
    implementation = _addlicense_download_impl,
    attrs = {
        "version": attr.string(
            mandatory = True,
            doc = "Version of addlicense to download",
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
            default = "https://github.com/google/addlicense/releases/download",
            doc = "Base URL for downloading addlicense",
        ),
        "sha256": attr.string(
            default = "",
            doc = "SHA256 checksum for the download",
        ),
    },
    doc = "Downloads addlicense binary for a specific platform",
)




