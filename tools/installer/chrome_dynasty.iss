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

#ifndef Demo
  #define Demo "0"
#endif

; T-557: a demo e outro programa para o Windows (outro AppId, outra pasta): nunca sobrescreve o jogo completo.
; AppId identifica o programa para o Windows: NUNCA mude (senao cada versao vira um programa separado).
#if Str(Demo) == "1"
  #define AppName "Chrome Dynasty Demo"
  #define ShortName "Chrome Dynasty Demo"
  #define AppExe "ChromeDynasty-Demo.exe"
  #define SetupName "ChromeDynasty-Demo-Setup"
  #define AppGuid "{{3F0C9B52-71AD-4E86-A2C7-5B8E14D90A63}"
#else
  #define AppName "Chrome Dynasty - Truck Dekotora"
  #define ShortName "Chrome Dynasty"
  #define AppExe "ChromeDynasty.exe"
  #define SetupName "ChromeDynasty-Setup"
  #define AppGuid "{{7C2B6E0A-5E4D-4B8B-9C1F-2D9A6F3E8B51}"
#endif

[Setup]
AppId={#AppGuid}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=GameDev.M
DefaultDirName={autopf}\{#ShortName}
DefaultGroupName={#ShortName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir={#OutDir}
; Nome fixo: o link do site usa releases/latest/download/<este nome>.exe
OutputBaseFilename={#SetupName}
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
Name: "{autoprograms}\{#ShortName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#ShortName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#ShortName}}"; Flags: nowait postinstall skipifsilent
