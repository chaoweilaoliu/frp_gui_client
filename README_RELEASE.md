# FRP GUI Client 发布说明

## 快速发布

在项目根目录运行：

```powershell
.\Build-Installer.ps1 -Version "1.1.0"
```

脚本自动完成：

1. `flutter build windows --release` 构建 Release
2. 把 `assets\frpc\windows\frpc.exe` 复制进构建目录（安装包内自带 frpc）
3. 调用 Inno Setup（`ISCC.exe`）编译 `installer.iss`，生成安装包
4. 生成 SHA256 校验文件

## 输出文件

`release/` 目录下：

- `FRP客户端_v<版本>_安装包.exe` — Inno Setup 安装包
- `FRP客户端_v<版本>_安装包.exe.sha256` — 校验文件

（`FRP客户端_v<版本>_安装包.zip` 为安装包 exe 的 zip 副本，按需生成。）

## 用户安装流程

1. 下载 `FRP客户端_v<版本>_安装包.exe`
2. 双击运行安装向导（不需要管理员权限）
3. 安装到 `%LOCALAPPDATA%\FRP_Client`，可选创建桌面快捷方式
4. 从桌面或开始菜单快捷方式启动

升级：直接运行新版本安装包覆盖安装，配置数据保留。

卸载：开始菜单 → FRP客户端 → 卸载FRP客户端（或控制面板）。卸载不删除用户数据，彻底清理见用户手册"数据存在哪里"。

## 版本管理

版本号遵循 Semantic Versioning，发布时需要同步修改三处：

| 位置 | 说明 |
|------|------|
| `pubspec.yaml` | `version: X.Y.Z+N`（应用内版本） |
| `installer.iss` | `#define MyAppVersion`（安装包默认值，脚本 `-Version` 参数会覆盖） |
| `CHANGELOG.md` | 新版本条目 |

`Build-Installer.ps1` 的 `-Version` 参数通过 `/DMyAppVersion` 传给 ISCC，优先于 iss 中的默认值。

## 发布检查清单

- [ ] `flutter analyze` 0 问题
- [ ] `flutter test` 全部通过
- [ ] CHANGELOG.md 已更新
- [ ] pubspec / installer.iss 版本号一致
- [ ] 安装包安装→启动→连接→断开→退出 全流程手工验证
- [ ] SHA256 校验文件已生成

## 技术细节

- 安装器：[Inno Setup 6](https://jrsoftware.org/isinfo.php)，脚本 `installer.iss`
- 安装到 `%LOCALAPPDATA%` 避免管理员权限要求
- LZMA2 最大压缩 + 固实压缩
- frpc.exe 打进 `data\flutter_assets\assets\frpc\windows\`，应用首次连接时解出到应用支持目录运行
