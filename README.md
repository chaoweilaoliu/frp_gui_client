# FRP GUI Client

跨平台 FRP 客户端，使用 Flutter 开发。当前 **Windows 版功能完整可用**，Linux/Android 平台配置待完成。

## 开源声明

本项目基于 [Apache License 2.0](LICENSE) 完全开源，可自由使用、修改和再分发（包括商业用途）。再分发时须保留 [LICENSE](LICENSE) 与 [NOTICE](NOTICE) 中的版权声明——这是许可证的唯一强制要求。

**合法使用声明**：本项目仅供学习研究及合法的自建内网穿透用途。禁止用于任何未经授权的访问或其他违法行为。使用者需自行遵守当地法律法规，作者不对软件的滥用行为承担责任。

本项目打包分发 [frp](https://github.com/fatedier/frp)（frpc/frps 二进制，同为 Apache-2.0），及其依赖清单见 [NOTICE](NOTICE)。

## 功能特性

- **配置管理**：增删改查 FRP 连接配置（服务器地址、端口、token、代理规则），支持从 frpc 的 TOML 文件一键导入、导出为 TOML
- **连接控制**：一键启动/断开 frpc 连接，实时显示运行状态（未连接/启动中/运行中/停止中/错误）
- **实时日志**：完整收集 frpc 输出（含启动阶段），按级别过滤（INFO/WARN/ERROR）、关键词搜索、清空、导出
- **设置**：主题切换（浅色/深色/跟随系统）、开机自启动、关闭时最小化到系统托盘
- **系统托盘**：托盘图标常驻，右键菜单可显示主窗口或退出；开启"最小化到托盘"后关窗不退出
- **友好错误提示**：统一的异常体系，连接失败、配置错误等情况给出中文原因和操作建议，而不是内部异常串

## 截图预览

| 首页 | 配置详情 |
|:---:|:---:|
| ![首页](img/Snipaste_2026-02-06_10-06-02.jpg) | ![配置详情](img/Snipaste_2026-02-06_10-06-22.jpg) |

| 编辑配置 | 帮助 |
|:---:|:---:|
| ![编辑配置](img/Snipaste_2026-02-06_10-06-31.jpg) | ![帮助](img/Snipaste_2026-02-06_10-06-38.jpg) |

| 设置 |
|:---:|
| ![设置](img/Snipaste_2026-02-06_10-06-42.jpg) |

## 下载安装

普通用户直接下载 `release` 目录下的安装包（或从 GitHub Releases 获取），双击安装即可：

- 安装位置：`%LOCALAPPDATA%\FRP_Client`（无需管理员权限）
- 自带 frpc.exe，安装后开箱即用
- 升级：运行新版本安装包覆盖安装，配置数据保留

用户手册见 [docs/用户手册.md](docs/用户手册.md)。

## 项目状态

| 模块 | 状态 |
|------|------|
| 配置管理（含 TOML 导入/导出） | ✅ 完成 |
| frpc 进程管理与连接控制 | ✅ 完成 |
| 日志显示（过滤/搜索/导出） | ✅ 完成 |
| 设置（主题/自启/托盘） | ✅ 完成 |
| 统一错误处理 | ✅ 完成 |
| Linux / Android 平台 | 🚧 待配置 |

当前基线：analyze 0 问题，83 项测试全部通过。

## 项目结构

```
lib/
├── main.dart                    # 应用入口（初始化 Hive、预热日志仓储、窗口与托盘）
├── app.dart                     # MaterialApp 配置
├── core/                        # 核心工具
│   ├── constants/              # 常量定义
│   ├── errors/                 # 统一异常体系（AppException + errorMessage）
│   ├── lifecycle/              # 窗口/托盘生命周期管理
│   ├── theme/                  # 主题配置
│   └── utils/                  # TOML 转换、frpc 管理、日志等工具
├── presentation/               # UI 层
│   ├── screens/               # 页面（首页/配置/日志/设置）
│   ├── widgets/               # 组件
│   └── providers/             # Riverpod 状态管理
├── domain/                     # 业务逻辑层
│   ├── entities/              # 实体
│   ├── usecases/              # 用例
│   └── repositories/          # 仓储接口
└── data/                       # 数据层
    ├── models/                # 数据模型
    ├── repositories/          # 仓储实现
    └── datasources/           # 数据源（Hive、进程）
```

## 运行项目

### 前置要求

- Flutter SDK 3.38.3+
- Dart SDK 3.10.1+
- Windows 10+（Windows 构建还需 Visual Studio 2022 或 Build Tools + Windows 10 SDK）

### 常用命令

```bash
flutter pub get             # 安装依赖
flutter run -d windows      # 运行（Windows）
flutter analyze             # 静态分析
flutter test                # 全部测试
dart format lib test        # 代码格式化
```

### 构建与打包

```bash
flutter build windows --release          # 仅构建 Release
powershell -File Build-Installer.ps1 -Version 1.1.0   # 构建并生成安装包到 release/
```

打包细节（Inno Setup 脚本、校验文件、发布检查清单）见 [README_RELEASE.md](README_RELEASE.md)。

## 技术栈

- **框架**: Flutter 3.38.3 / Dart 3.10.1
- **状态管理**: flutter_riverpod（同时承担依赖注入职责）
- **路由**: go_router
- **本地存储**: Hive（配置与设置）
- **配置解析**: toml（frpc 配置导入/导出）
- **窗口/系统集成**: window_manager、tray_manager、launch_at_startup
- **其他**: file_picker、url_launcher、equatable

## 开发规范

- 遵循 Clean Architecture 原则（presentation → domain ← data）
- 使用 Effective Dart 编码规范，所有公共 API 必须有文档注释
- 业务代码抛错使用 `core/errors/app_exceptions.dart` 中的类型，不要抛裸 `Exception`
- 调试输出使用 `AppLogger`（core/utils/app_logger.dart），不要用 print
- 文件命名使用 snake_case，类名使用 PascalCase，私有成员使用下划线前缀
