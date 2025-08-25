# Addlicense Rules for Bazel

这个项目提供了一个跨平台的 addlicense 工具链，用于在 Bazel 构建系统中管理源代码文件的许可证头。

## 项目结构

```
├── MODULE.bazel                 # Bazel 模块定义
├── BUILD.bazel                  # 根构建文件
├── rules/                       # 所有规则定义
│   └── addlicense/              # addlicense 规则专属目录
│       ├── BUILD.bazel          # 规则构建文件
│       ├── defs.bzl             # 对外暴露的宏/规则
│       └── impl.bzl             # 具体实现（避免污染外部命名空间）
├── tools/                       # 纯工具实现
│   └── addlicense/              # 工具链定义
│       ├── BUILD.bazel          # 工具构建文件
│       ├── defs.bzl             # 工具公共 API
│       ├── toolchain.bzl        # 工具链规则定义
│       ├── versions.bzl         # 版本管理
│       └── extensions.bzl       # Bazel 模块扩展
├── toolchains/                  # 平台相关工具链配置
│   └── addlicense/              # addlicense 工具链配置
│       ├── BUILD.bazel          # 工具链注册
│       ├── linux.BUILD          # Linux 平台构建配置
│       ├── darwin.BUILD         # Darwin 平台构建配置
│       └── versions.bzl         # 平台相关版本配置
└── example/                     # 使用示例
    ├── BUILD.bazel              # 示例构建文件
    ├── main.go                  # 示例 Go 文件
    └── hello.py                 # 示例 Python 文件
```

## 功能特性

- **跨平台支持**: 支持 Linux (amd64/arm64) 和 Darwin (amd64/arm64)
- **工具链集成**: 完整的 Bazel 工具链支持
- **版本管理**: 支持多版本 addlicense 工具
- **模块扩展**: 支持 Bazel 模块系统
- **灵活配置**: 支持忽略模式和自定义许可证文件

## 使用方法

### 1. 基本用法

在你的 BUILD.bazel 文件中:

```starlark
load("//rules/addlicense:defs.bzl", "addlicense_check", "addlicense_fix")

# 检查许可证头
addlicense_check(
    name = "check_license",
    srcs = glob(["*.go"]),
    license_file = "//:license_header.txt",
)

# 修复许可证头
addlicense_fix(
    name = "fix_license",
    srcs = glob(["*.go"]),
    license_file = "//:license_header.txt",
)
```

### 2. 高级配置

```starlark
addlicense_check(
    name = "check_go_license",
    srcs = glob(["**/*.go"]),
    license_file = "//:license_header.txt",
    ignore_patterns = [
        "*_test.go",
        "vendor/**",
        "third_party/**",
    ],
)
```

### 3. 运行命令

```bash
# 检查许可证头
bazel run //example:check_license

# 修复许可证头
bazel run //example:fix_license

# 检查所有文件
bazel run //example:check_all_licenses
```

## 工具链配置

工具链会自动根据当前平台选择合适的 addlicense 二进制文件。支持的平台:

- Linux AMD64
- Linux ARM64
- Darwin AMD64 (Intel Mac)
- Darwin ARM64 (Apple Silicon Mac)

## 版本管理

默认使用 addlicense v1.1.1。可以通过修改 `tools/addlicense/versions.bzl` 来支持其他版本。

## 许可证文件

确保在项目根目录有 `license_header.txt` 文件，包含你想要添加的许可证头内容。

## 示例

查看 `example/` 目录中的完整使用示例，包括:

- Go 源文件的许可证管理
- Python 源文件的许可证管理
- 批量处理多种文件类型
- 自定义忽略模式