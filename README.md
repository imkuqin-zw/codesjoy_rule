# codsjoy_rules

## 项目目录架构

```
├── docs/                       # 文档目录
│   └── addlicense.md           # addlicense 文档
├── rules/                       # 所有规则定义
│   └── addlicense/              # addlicense 规则专属目录
│       ├── BUILD.bazel          # 规则构建文件
│       ├── defs.bzl             # 对外暴露的宏/规则
│       ├── impl.bzl             # 具体实现（避免污染外部命名空间）
│       └── extensions.bzl       # Bazel 模块扩展
├── tools/                       # 纯工具实现
│   └── addlicense/              # addlicense 工具专属目录
│       ├── BUILD.bazel          # 工具构建文件
│       ├── repositories.bzl     # 工具下载
│       └── versions.bzl         # 版本管理
├── toolchains/                  # 平台相关工具链配置
│   └── addlicense/              # addlicense 工具链专属目录
│       ├── BUILD.bazel          # 工具链注册
│       └── toolchain.bzl        # 工具链规则定义
├── example/                     # 使用示例
│   └── addlicense/              # addlicense 示例专属目录
│       ├── BUILD.bazel          # 示例构建文件
│       ├── main.go              # 示例 Go 文件
│       └── hello.py             # 示例 Python 文件
├── BUILD.bazel                  # 根构建文件
├── MODULE.bazel                 # Bazel 模块定义
├── MODULE.bazel.lock            # Bazel 模块锁文件
└── README.md                    # 项目说明
```

## 工具列表

### [addlicense](./docs/addlicense.md)

addlicense 是一个 Bazel 工具，用于检查和修复源代码文件中的许可证头。它支持多种语言，包括 Go、Python、Java 等。
