"""Bazel module extensions for addlicense."""

load("//tools/addlicense:repositories.bzl", "addlicense_download")
load("//tools/addlicense:versions.bzl", "DEFAULT_VERSION")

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
    build_content = '''load("@com_codsjoy_rules//toolchains/addlicense:toolchain.bzl", "addlicense_toolchain")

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
addlicense_toolchain(
    name = "{toolchain_impl_name}",
    tool = "@addlicense_{platform}//:tool",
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
    toolchain_type = "@com_codsjoy_rules//toolchains/addlicense:addlicense_toolchain_type",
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
            mandatory = True,
        ),
    },
)


def _addlicense_extension_impl(module_ctx):
    """Implementation of the addlicense module extension."""

    # Collect all requested versions and toolchain configurations
    versions = {}
    toolchain_configs = {}

    # 1. 处理显式的 install 标签
    for mod in module_ctx.modules:
        for install in mod.tags.install:
            version = install.version or DEFAULT_VERSION
            platforms = install.platforms or _DEFAULT_PLATFORMS

            if version not in versions:
                versions[version] = set()
            versions[version].update(platforms)

    # 2. 处理 toolchain 标签，自动添加安装需求
    for mod in module_ctx.modules:
        for toolchain in mod.tags.toolchain:
            config_name = toolchain.name
            version = toolchain.version or DEFAULT_VERSION
            platforms = toolchain.platforms or _DEFAULT_PLATFORMS

            # 自动添加到安装列表
            if version not in versions:
                versions[version] = set()
            versions[version].update(platforms)

            # 保存工具链配置
            if config_name in toolchain_configs:
                fail("Duplicate toolchain configuration name: '{}'".format(config_name))

            toolchain_configs[config_name] = {
                "version": version,
                "platforms": list(platforms),
            }

    # 3. 如果没有任何配置，创建默认配置
    if not versions and not toolchain_configs:
        versions[DEFAULT_VERSION] = set(_DEFAULT_PLATFORMS)
        toolchain_configs["default"] = {
            "version": DEFAULT_VERSION,
            "platforms": _DEFAULT_PLATFORMS,
        }

    # 4. 执行工具安装
    all_platforms = set()
    for version, platforms in versions.items():
        for platform in platforms:
            parts = platform.split("_", 1)
            if len(parts) != 2:
                fail("Invalid platform format '{}'. Expected format: 'os_arch'".format(platform))
            os_name, arch = parts
            all_platforms.add(platform)

            addlicense_download(
                name = "addlicense_{}".format(platform),
                version = version,
                os = os_name,
                arch = arch,
            )

    # 5. 创建自动工具链 repository
    toolchain_labels = []
    if toolchain_configs:
        _auto_toolchains_repo(
            name = "addlicense_toolchains",  # 固定名称，方便用户使用
            configs = {k: json.encode(v) for k, v in toolchain_configs.items()},
        )

        # 收集所有工具链标签用于自动注册
        for config_name, config in toolchain_configs.items():
            for platform in config["platforms"]:
                toolchain_name = "{}_{}_toolchain".format(config_name, platform)
                toolchain_labels.append("@addlicense_toolchains//:{}".format(toolchain_name))

    # 7. 返回 extension metadata，声明创建的 repositories
    direct_deps = []
    if toolchain_configs:
        direct_deps.append("addlicense_toolchains")
    direct_deps.extend(["addlicense_{}".format(p) for p in sorted(all_platforms)])
    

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
            doc = "Version of addlicense to use for this toolchain",
        ),
        "platforms": attr.string_list(
            doc = "Platforms to install addlicense for (default: all supported platforms)",
            default = [],
        ),
    },
)

_install_tag = tag_class(
    attrs = {
        "version": attr.string(
            doc = "Version of addlicense to install (default: {})".format(DEFAULT_VERSION),
        ),
        "platforms": attr.string_list(
            doc = "List of platforms to install (e.g., ['linux_amd64', 'darwin_arm64'])",
        ),
    },
)

addlicense = module_extension(
    implementation = _addlicense_extension_impl,
    tag_classes = {
        "install": _install_tag,
        "toolchain": _toolchain_tag,
    },
    doc = "Extension for installing and configuring addlicense toolchains with auto-registration",
)
