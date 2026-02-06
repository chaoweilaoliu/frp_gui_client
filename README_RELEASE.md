# FRP GUI Client 发布说明

## 快速发布

在项目根目录运行：

```powershell
.\build_release.ps1
```

或指定版本号：

```powershell
.\build_release.ps1 -Version "1.0.1"
```

## 发布流程

脚本会自动完成以下步骤：

1. 清理旧构建文件
2. 构建 Flutter Release 版本
3. 复制所有必要文件（包括 frpc.exe）
4. 创建快捷方式安装脚本
5. 创建 7-Zip SFX 配置
6. 打包成自解压 exe
7. 生成 SHA256 校验文件

## 输出文件

发布完成后，在 `release` 目录下会生成：

- `FRP客户端_v1.0.0_Setup.exe` - 自解压安装包
- `FRP客户端_v1.0.0_Setup.exe.sha256` - SHA256 校验文件

## 用户安装流程

1. 下载 `FRP客户端_v1.0.0_Setup.exe`
2. 双击运行
3. 点击"确定"开始安装
4. 程序自动解压到 `%LOCALAPPDATA%\FRP客户端`
5. 自动创建桌面和开始菜单快捷方式
6. 双击快捷方式即可运行

## 安装位置

- 程序目录：`C:\Users\<用户名>\AppData\Local\FRP客户端`
- 配置数据：`C:\Users\<用户名>\AppData\Local\FRP客户端`（由 Hive 管理）
- 桌面快捷方式：`C:\Users\<用户名>\Desktop\FRP客户端.lnk`
- 开始菜单：`C:\Users\<用户名>\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\FRP客户端.lnk`

## 卸载方法

1. 删除程序目录：`%LOCALAPPDATA%\FRP客户端`
2. 删除桌面快捷方式
3. 删除开始菜单快捷方式

## 技术细节

### 自解压配置

- 使用 7-Zip SFX 模块（7z.sfx）
- 安装到 `%LOCALAPPDATA%` 避免需要管理员权限
- 解压后自动执行 PowerShell 脚本创建快捷方式

### 文件结构

```
FRP客户端/
├── frp_gui_client.exe          # 主程序
├── flutter_windows.dll         # Flutter 运行时
├── data/                       # 资源文件
│   └── flutter_assets/
│       └── assets/
│           └── frpc/
│               └── windows/
│                   └── frpc.exe
└── install.ps1                 # 快捷方式创建脚本
```

## 版本管理

版本号遵循 Semantic Versioning：

- 主版本号：重大架构变更
- 次版本号：新功能
- 修订号：Bug 修复

## 发布检查清单

发布前确认：

- [ ] 所有功能测试通过
- [ ] 更新版本号（build_release.ps1 参数）
- [ ] 更新 CHANGELOG.md
- [ ] 测试自解压安装包
- [ ] 验证快捷方式创建
- [ ] 验证 frpc.exe 路径正确
- [ ] 验证 SHA256 校验值

## 常见问题

### Q: 为什么不安装到 Program Files？
A: 避免需要管理员权限，提升用户体验。

### Q: 如何更新版本？
A: 用户下载新版本安装包，会覆盖旧版本。配置数据保留。

### Q: 支持静默安装吗？
A: 当前版本需要用户确认。后续可以添加 `/S` 参数支持。

### Q: 如何添加应用图标？
A: 需要在 `windows/runner/Runner.rc` 中配置图标资源。

## 后续优化

- [ ] 添加应用图标
- [ ] 支持静默安装参数
- [ ] 添加卸载程序
- [ ] 支持增量更新
- [ ] 代码签名（需要证书）
