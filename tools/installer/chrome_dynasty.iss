; T-532: instalador do jogo para Windows (Inno Setup 6). Chamado por tools/build_windows_installer.sh, que passa
;   /DGameExe=<exe exportado pelo Godot>  /DOutDir=<pasta de saida>  /DAppVersion=<versao do project.godot>
; Instala so para o usuario atual (nao pede senha de administrador). Os dados salvos do jogador ficam em
; %APPDATA%\Godot\app_userdata e NAO sao apagados na desinstalacao.

#ifndef GameExe
  #error Falta /DGameExe=caminho_do_exe
#endif
#ifndef OutDir
  #define OutDir "..\..\builds"
#endif
#ifndef AppVersion
  #define AppVersion "0.1.0"
#endif

#define AppName "Chrome Dynasty - Truck Dekotora"
#define AppExe "ChromeDynasty.exe"

[Setup]
; AppId identifica o jogo para o Windows: NUNCA mude (senao cada versao vira um programa separado).
AppId={{7C2B6E0A-5E4D-4B8B-9C1F-2D9A6F3E8B51}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=GameDev.M
DefaultDirName={autopf}\Chrome Dynasty
DefaultGroupName=Chrome Dynasty
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir={#OutDir}
; Nome fixo: o link do site usa releases/latest/download/ChromeDynasty-Setup.exe
OutputBaseFilename=ChromeDynasty-Setup
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#GameExe}"; DestDir: "{app}"; DestName: "{#AppExe}"; Flags: ignoreversion
; T-535: licencas de terceiros (gerado por tools/build_legal_pages.py)
Source: "THIRD_PARTY_NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\Chrome Dynasty"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\Chrome Dynasty"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,Chrome Dynasty}"; Flags: nowait postinstall skipifsilent
