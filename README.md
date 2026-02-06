# FRP GUI Client

跨平台 FRP 客户端，使用 Flutter 开发，支持 Windows、Linux 和 Android 平台。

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

## 项目状态

当前处于框架搭建阶段，已完成：

### ✅ 已完成

1. **项目初始化**
   - Flutter 3.38.3 + Dart 3.10.1
   - 配置所有必需依赖（Riverpod, go_router, Hive, TOML 等）
   - 平台支持：Windows, Linux, Android

2. **Clean Architecture 目录结构**
   - presentation/ - UI 层
   - domain/ - 业务逻辑层
   - data/ - 数据层
   - core/ - 核心工具

3. **主题系统**
   - Material Design 3
   - 深浅色主题支持
   - Riverpod 状态管理

4. **路由和导航**
   - go_router 配置
   - 4 个主要页面路由
   - 错误处理

5. **UI 组件**
   - 侧边栏导航（桌面端）
   - 底部导航（移动端）
   - 通用脚手架组件
   - 页面骨架

6. **代码质量**
   - analysis_options.yaml 配置
   - 严格的 lint 规则
   - 代码格式化

7. **测试基础设施**
   - 单元测试
   - 属性测试
   - Widget 测试框架

8. **平台配置**
   - Windows 平台配置完成
     - Windows 10+ 支持
     - win32 依赖集成
     - 应用元数据配置
     - DPI 感知设置

### 🚧 进行中

- Linux 平台配置
- Android 平台配置
- 平台特定配置

### 📋 待完成

- Android 平台配置
- Windows/Linux 平台配置
- 集成测试
- 完整的测试覆盖

## 项目结构

```
lib/
├── main.dart                    # 应用入口
├── app.dart                     # MaterialApp 配置
├── core/                        # 核心工具
│   ├── constants/              # 常量定义
│   ├── theme/                  # 主题配置
│   ├── router/                 # 路由配置
│   └── di/                     # 依赖注入
├── presentation/               # UI 层
│   ├── screens/               # 页面
│   ├── widgets/               # 组件
│   └── providers/             # 状态管理
├── domain/                     # 业务逻辑层
│   ├── entities/              # 实体
│   ├── usecases/              # 用例
│   └── repositories/          # 仓储接口
└── data/                       # 数据层
    ├── models/                # 数据模型
    ├── repositories/          # 仓储实现
    └── datasources/           # 数据源
```

## 运行项目

### 前置要求

- Flutter SDK 3.38.3+
- Dart SDK 3.10.1+
- Windows 10+ / Linux / Android SDK

### Windows 平台要求

- Windows 10 (Build 10240) 或更高版本
- Visual Studio 2022 或 Visual Studio Build Tools
- Windows 10 SDK

### 安装依赖

```bash
flutter pub get
```

### 构建应用

```bash
# Windows (Debug)
flutter build windows --debug

# Windows (Release)
flutter build windows --release
```

### 运行应用

```bash
# Windows
flutter run -d windows

# Linux
flutter run -d linux

# Android
flutter run -d android
```

### 运行测试

```bash
# 所有测试
flutter test

# 单元测试
flutter test test/unit

# Widget 测试
flutter test test/widget

# 属性测试
flutter test --tags property-test
```

### 代码质量检查

```bash
# 静态分析
flutter analyze

# 代码格式化
dart format lib test

# 生成测试覆盖率
flutter test --coverage
```

## 技术栈

- **框架**: Flutter 3.38.3
- **语言**: Dart 3.10.1
- **状态管理**: Riverpod
- **路由**: go_router
- **本地存储**: Hive
- **配置解析**: TOML
- **进程管理**: process_run
- **安全存储**: flutter_secure_storage

## 开发规范

- 遵循 Clean Architecture 原则
- 使用 Effective Dart 编码规范
- 所有公共 API 必须有文档注释
- 文件命名使用 snake_case
- 类名使用 PascalCase
- 私有成员使用下划线前缀

## 测试策略

- 单元测试：验证具体示例和边界情况
- 属性测试：验证通用属性在所有输入下成立
- Widget 测试：验证 UI 组件行为
- 集成测试：验证端到端流程

