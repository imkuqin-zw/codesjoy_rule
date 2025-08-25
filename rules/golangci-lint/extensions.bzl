"""Bazel module extensions for golangci-lint."""

load("//tools/golangci-lint:repositories.bzl", "golangci_lint_download")
load("//tools/golangci-lint:versions.bzl", "DEFAULT_VERSION")

# 支持的平台列表
_DEFAULT_PLATFORMS = [
    "linux_amd64",
    "linux_arm64",
    "darwin_amd64",
    "darwin_arm64",
    "windows_amd64",
]

def _get_os_constraint(os_name):
    """将操作系统名称映射到 Bazel 平台约束"""
    mapping = {
        "linux": "@platforms//os:linux",
        "darwin": "@platforms//os:osx",
        "windows": "@platforms//os:windows",
    }
    return mapping.get(os_name, "@platforms//os:linux")

def _get_cpu_constraint(arch):
    """将架构名称映射到 Bazel 平台约束"""
    mapping = {
        "amd64": "@platforms//cpu:x86_64",
        "arm64": "@platforms//cpu:aarch64",
        "386": "@platforms//cpu:x86_32",
    }
    return mapping.get(arch, "@platforms//cpu:x86_64")

def _auto_toolchains_repo_impl(repository_ctx):
    """创建包含所有自动生成工具链的 repository"""

    configs_json = repository_ctx.attr.configs
    configs = {k: json.decode(v) for k, v in configs_json.items()}

    # 生成 BUILD.bazel 文件
    build_content = '''load("@com_codsjoy_rules//toolchains/golangci-lint:toolchain.bzl", "golangci_lint_toolchain")

package(default_visibility = ["//visibility:public"])

'''

    all_toolchain_labels = []
    for config_name, config in configs.items():
        for platform in config["platforms"]:
            parts = platform.split("_", 1)
            if len(parts) != 2:
                continue
            os_name, arch = parts

            # 映射到 Bazel 平台约束
            os_constraint = _get_os_constraint(os_name)
            cpu_constraint = _get_cpu_constraint(arch)

            toolchain_impl_name = "{}_{}_toolchain_impl".format(config_name, platform)
            toolchain_name = "{}_{}_toolchain".format(config_name, platform)

            # 生成工具链实现
            build_content += '''
golangci_lint_toolchain(
    name = "{toolchain_impl_name}",
    tool = "@golangci_lint_{platform}//:tool",
    version = "{version}",
)

toolchain(
    name = "{toolchain_name}",
    exec_compatible_with = [
        "{os_constraint}",
        "{cpu_constraint}",
    ],
    target_compatible_with = [
        "{os_constraint}",
        "{cpu_constraint}",
    ],
    toolchain = ":{toolchain_impl_name}",
    toolchain_type = "@com_codsjoy_rules//toolchains/golangci-lint:golangci_lint_toolchain_type",
)


'''.format(
                toolchain_impl_name = toolchain_impl_name,
                toolchain_name = toolchain_name,
                platform = platform,
                version = config["version"],
                os_constraint = os_constraint,
                cpu_constraint = cpu_constraint,
            )

            all_toolchain_labels.append(":" + toolchain_name)

    repository_ctx.file("BUILD.bazel", build_content)

_auto_toolchains_repo = repository_rule(
    implementation = _auto_toolchains_repo_impl,
    attrs = {
        "configs": attr.string_dict(
            doc = "JSON-encoded toolchain configurations",
        ),
    },
)

def _golangci_lint_extension_impl(module_ctx):
    """Implementation of the golangci_lint module extension."""

    # 1. 收集所有 toolchain tags
    toolchain_configs = {}
    for mod in module_ctx.modules:
        for toolchain_tag in mod.tags.toolchain:
            config_name = toolchain_tag.name
            version = toolchain_tag.version or DEFAULT_VERSION
            platforms = toolchain_tag.platforms or _DEFAULT_PLATFORMS

            if config_name in toolchain_configs:
                fail("Duplicate toolchain configuration name: {}".format(config_name))

            toolchain_configs[config_name] = {
                "version": version,
                "platforms": list(platforms),
            }

    # 2. 如果没有任何配置，创建默认配置
    if not toolchain_configs:
        toolchain_configs["default"] = {
            "version": DEFAULT_VERSION,
            "platforms": _DEFAULT_PLATFORMS,
        }

    # 3. 执行工具安装
    all_platforms = set()
    versions = {}
    for config_name, config in toolchain_configs.items():
        version = config["version"]
        platforms = config["platforms"]
        
        if version not in versions:
            versions[version] = set()
        versions[version].update(platforms)

    for version, platforms in versions.items():
        for platform in platforms:
            parts = platform.split("_", 1)
            if len(parts) != 2:
                fail("Invalid platform format '{}'. Expected format: 'os_arch'".format(platform))
            os_name, arch = parts
            all_platforms.add(platform)

            golangci_lint_download(
                name = "golangci_lint_{}".format(platform),
                version = version,
                os = os_name,
                arch = arch,
            )

    # 4. 创建自动工具链 repository
    toolchain_labels = []
    if toolchain_configs:
        _auto_toolchains_repo(
            name = "golangci_lint_toolchains",  # 固定名称，方便用户使用
            configs = {k: json.encode(v) for k, v in toolchain_configs.items()},
        )

        # 收集所有工具链标签用于自动注册
        for config_name, config in toolchain_configs.items():
            for platform in config["platforms"]:
                toolchain_name = "{}_{}_toolchain".format(config_name, platform)
                toolchain_labels.append("@golangci_lint_toolchains//:{}".format(toolchain_name))

    # 5. 返回 extension metadata，声明创建的 repositories
    direct_deps = []
    if toolchain_configs:
        direct_deps.append("golangci_lint_toolchains")
    direct_deps.extend(["golangci_lint_{}".format(p) for p in sorted(all_platforms)])

    return module_ctx.extension_metadata(
        root_module_direct_deps = direct_deps,
        root_module_direct_dev_deps = [],
        reproducible = True,
    )

# Tag 类定义
_toolchain_tag = tag_class(
    attrs = {
        "name": attr.string(
            doc = "Name of the toolchain configuration",
            default = "default",
        ),
        "version": attr.string(
            doc = "Version of golangci-lint to use for this toolchain",
        ),
        "platforms": attr.string_list(
            doc = "Platforms to install golangci-lint for (default: all supported platforms)",
            default = [],
        ),
    },
)

golangci_lint = module_extension(
    implementation = _golangci_lint_extension_impl,
    tag_classes = {
        "toolchain": _toolchain_tag,
    },
    doc = "Extension for installing and configuring golangci-lint toolchains with auto-registration",
)