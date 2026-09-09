#define MyAppName "FRP客户端"
#ifndef MyAppVersion
#define MyAppVersion "1.2.0"
#endif
#define MyAppPublisher "FRP客户端团队"
#define MyAppExeName "frp_gui_client.exe"

[Setup]
AppId={{FRP-CLIENT-2026}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\FRP_Client
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputDir=release
OutputBaseFilename=FRP客户端_v{#MyAppVersion}_安装包
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\{#MyAppExeName}
SetupIconFile=windows\runner\resources\app_icon.ico

[Languages]
Name: "chinesesimplified"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
chinesesimplified.WelcomeLabel1=欢迎使用 [name] 安装向导
chinesesimplified.WelcomeLabel2=安装向导将在您的计算机上安装 [name/ver]。%n%n建议您在继续之前关闭所有其他应用程序。
chinesesimplified.ClickNext=单击"下一步"继续，或单击"取消"退出安装。
chinesesimplified.SelectDirLabel3=安装程序将把 [name] 安装到以下文件夹。
chinesesimplified.SelectDirBrowseLabel=要继续，请单击"下一步"。如果您想选择其他文件夹，请单击"浏览"。
chinesesimplified.DiskSpaceMBLabel=至少需要 [mb] MB 的可用磁盘空间。
chinesesimplified.CannotContinue=安装程序无法继续。请单击"取消"退出。
chinesesimplified.ReadyLabel1=安装程序现在准备开始在您的计算机上安装 [name]。
chinesesimplified.ReadyLabel2a=单击"安装"继续安装，如果您想要查看或更改设置，请单击"上一步"。
chinesesimplified.InstallingLabel=正在安装 [name]，请稍候...
chinesesimplified.FinishedLabel=安装程序已在您的计算机上安装了 [name]。
chinesesimplified.ClickFinish=单击"完成"退出安装程序。
chinesesimplified.CreateDesktopIcon=创建桌面快捷方式(&D)
chinesesimplified.AdditionalIcons=附加图标：
chinesesimplified.LaunchProgram=启动 %1
chinesesimplified.UninstallProgram=卸载 %1
chinesesimplified.ButtonNext=下一步(&N) >
chinesesimplified.ButtonInstall=安装(&I)
chinesesimplified.ButtonCancel=取消
chinesesimplified.ButtonFinish=完成(&F)
chinesesimplified.ButtonBrowse=浏览(&B)...
chinesesimplified.ButtonBack=< 上一步(&B)

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "assets\frpc\windows\frpc.exe"; DestDir: "{app}\data\flutter_assets\assets\frpc\windows"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\卸载{#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
