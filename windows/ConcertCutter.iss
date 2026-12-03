; The release executable is copied unchanged. There are no network actions.
#ifndef BuildVersion
  #error Pass /DBuildVersion=<version>; see build-installer.ps1.
#endif

[Setup]
AppId={{1f41e07e-270c-4c5a-8f31-bd99bd1f623c}
AppName=ConcertCutter
AppVersion={#BuildVersion}
VersionInfoVersion={#BuildVersion}
AppPublisher=ConcertCutter
AppPublisherURL=https://lmontalbano.github.io/ConcertCutterWebSite/
AppUpdatesURL=https://github.com/LMontalbano/ConcertCutter/releases
AppSupportURL=https://github.com/LMontalbano/ConcertCutter/issues
DefaultDirName={localappdata}\Programs\ConcertCutter
DefaultGroupName=ConcertCutter
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64os
MinVersion=10.0
UninstallDisplayIcon={app}\ConcertCutter.exe
SetupIconFile=..\concertcutter\assets\icon.ico
CloseApplications=yes
RestartApplications=no
OutputDir=..\dist
OutputBaseFilename=ConcertCutter-Setup
WizardStyle=modern
Compression=lzma2

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[Files]
Source: "..\dist\ConcertCutter.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "installer-channel.txt"; DestDir: "{app}"; DestName: ".concertcutter-installed"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\ConcertCutter"; Filename: "{app}\ConcertCutter.exe"; WorkingDir: "{app}"
