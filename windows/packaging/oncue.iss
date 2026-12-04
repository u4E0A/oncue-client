#ifndef MyAppVersion
  #define MyAppVersion "0.1.2"
#endif

[Setup]
AppId={{7E8E6F5A-9B3C-4D2E-8A1B-6C5D4E3F2A10}
AppName=OnCue
AppVersion={#MyAppVersion}
AppVerName=OnCue {#MyAppVersion}
AppPublisher=OnCue Contributors
AppPublisherURL=https://github.com/u4E0A/oncue-client
AppSupportURL=https://github.com/u4E0A/oncue-client/issues
AppUpdatesURL=https://github.com/u4E0A/oncue-client/releases
DefaultDirName={autopf}\OnCue
DefaultGroupName=OnCue
DisableProgramGroupPage=yes
LicenseFile=..\..\LICENSE
OutputDir=..\..\dist
OutputBaseFilename=OnCue-{#MyAppVersion}-windows-x64-setup
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\OnCue.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\OnCue"; Filename: "{app}\OnCue.exe"
Name: "{autodesktop}\OnCue"; Filename: "{app}\OnCue.exe"; Tasks: desktopicon

[Registry]
Root: HKA; Subkey: "Software\Classes\oncue"; ValueType: string; ValueName: ""; ValueData: "URL:OnCue Protocol"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\oncue"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\oncue\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\OnCue.exe,0"
Root: HKA; Subkey: "Software\Classes\oncue\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\OnCue.exe"" ""%1"""

[Run]
Filename: "{app}\OnCue.exe"; Description: "{cm:LaunchProgram,OnCue}"; Flags: nowait postinstall skipifsilent

[Code]
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  DataDir: string;
  ParentDir: string;
  HasDataDir: Boolean;
  HasRunKey: Boolean;
begin
  if (CurUninstallStep = usPostUninstall) and (not UninstallSilent) then
  begin
    DataDir := ExpandConstant('{userappdata}\OnCue Contributors\OnCue');
    ParentDir := ExpandConstant('{userappdata}\OnCue Contributors');
    HasDataDir := DirExists(DataDir);
    HasRunKey := RegValueExists(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'OnCue');
    if HasDataDir or HasRunKey then
    begin
      if MsgBox('Do you also want to remove OnCue local user data (server list, offline cache, and saved login tokens)?', mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
      begin
        if HasDataDir then
        begin
          DelTree(DataDir, True, True, True);
          RemoveDir(ParentDir);
        end;
        if HasRunKey then
          RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'OnCue');
      end;
    end;
  end;
end;
