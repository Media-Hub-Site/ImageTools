; Script de Inno Setup para Image Tools (Media Hub)
#define MyAppName "Image Tools"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "Media Hub (Alan Dave)"
#define MyAppURL "https://github.com/Media-Hub-Site/ImageTools"
#define MyAppExeName "MediaHub-ImageTools.exe"

[Setup]
AppId={{A1B2C3D4-4A10-4E08-9F11-000000000008}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}/releases
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableDirPage=no
UsePreviousAppDir=yes
AppendDefaultDirName=yes
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=Output
OutputBaseFilename=MediaHub-ImageTools-Setup
SetupIconFile=assets\hub\Media-Hub.ico
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\{#MyAppExeName}

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "dist\MediaHub-ImageTools\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "Instalando Microsoft Visual C++ Redistributable (x64)..."; Flags: waituntilterminated; Check: ShouldInstallVCRedist
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent runasoriginaluser

[Code]
var
  DownloadPage: TDownloadWizardPage;
  NeedsVCRedist: Boolean;

function IsVCRedistInstalled(): Boolean;
var
  Installed: Cardinal;
begin
  Result := False;
  if RegQueryDWordValue(HKLM, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Installed', Installed) then
  begin
    if Installed = 1 then
    begin
      Result := True;
      Exit;
    end;
  end;
  if RegQueryDWordValue(HKLM, 'SOFTWARE\WOW6432Node\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Installed', Installed) then
  begin
    if Installed = 1 then
      Result := True;
  end;
end;

function ShouldInstallVCRedist(): Boolean;
begin
  Result := NeedsVCRedist and FileExists(ExpandConstant('{tmp}\vc_redist.x64.exe'));
end;

procedure InitializeWizard;
begin
  NeedsVCRedist := False;
  DownloadPage := CreateDownloadPage(SetupMessage(msgWizardPreparing), SetupMessage(msgPreparingDesc), nil);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = wpReady then
  begin
    NeedsVCRedist := not IsVCRedistInstalled();
    if NeedsVCRedist then
    begin
      DownloadPage.Clear;
      DownloadPage.Add('https://aka.ms/vs/17/release/vc_redist.x64.exe', 'vc_redist.x64.exe', '');
      DownloadPage.Show;
      try
        try
          DownloadPage.Download;
        except
          if DownloadPage.AbortedByUser then
          begin
            Log('Descarga cancelada por el usuario.');
            Result := False;
          end
          else
          begin
            SuppressibleMsgBox(
              'No se pudo descargar Microsoft Visual C++ Redistributable x64:' + #13#10 +
              GetExceptionMessage + #13#10#13#10 +
              'La instalación continuará, pero si la aplicación no inicia, instala VC++ Redistributable x64 manualmente.',
              mbError, MB_OK, IDOK);
            NeedsVCRedist := False;
          end;
        end;
      finally
        DownloadPage.Hide;
      end;
    end;
  end;
end;
