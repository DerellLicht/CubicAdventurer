; Inno Setup script for CubicAdventurer.  Modeled on the dlGrep installer.
; Build it with "make installer" (which checks that CubicAdventurer.exe was built with the
; version from CHANGELOG.md and passes that version in), or compile it by hand:
;   D:\InnoSetup7\iscc.exe /DMyAppVersion=1.00 installer\CubicAdventurer.iss
; The 64-bit exe is built in the Delphi IDE (Shift-F9) and lands in 64\.
; Output: installer\output\CubicAdventurerV<version>.setup.exe

#define MyAppName "CubicAdventurer"
; Name shown in the Start Menu and on the desktop (file and folder names keep no space).
#define MyAppDisplayName "Cubic Adventurer"
#define MyAppPublisher "Derell Licht"
#define MyAppURL "https://github.com/DerellLicht/CubicAdventurer"
#define MyAppExeName "CubicAdventurer.exe"
; Claude: where Setup records the language files it has installed (see [Code])
#define LangRecord "{app}\LanguageFiles.ini"
; Claude: choices Setup does not remember by itself (see [Code])
#define SetupChoices "{app}\SetupChoices.ini"
#define DoubleAmp(Value) StringChange(Value, "&", "&&")
; the folder that holds the repo (this script lives in <RepoRoot>\installer)
#define RepoRoot AddBackslash(SourcePath) + ".."
; The version is set only in CHANGELOG.md; the Makefile passes it in as /DMyAppVersion=x.yy.
#ifndef MyAppVersion
#error MyAppVersion is not defined: build with "make installer", or pass /DMyAppVersion=x.yy (the newest version in CHANGELOG.md)
#endif

[Setup]
; NOTE: AppId uniquely identifies this program; never reuse it for another one.
AppId={{6D3B8624-167A-4CCE-8A31-A0CFF8A41FAE}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
; Per-user install: {autopf} becomes %LocalAppData%\Programs, so there is no UAC prompt.
; The folder page is shown, so another folder can be chosen.
PrivilegesRequired=lowest
DefaultDirName={autopf}\{#MyAppName}
DisableDirPage=no
DefaultGroupName={#MyAppDisplayName}
UninstallDisplayIcon={app}\{#MyAppExeName}
; Claude: the program is 64-bit, so Setup refuses to run on 32-bit Windows instead of
; replacing a working 32-bit copy with one that cannot start.
ArchitecturesAllowed=x64compatible
LicenseFile={#RepoRoot}\Documents\License.txt
OutputDir=output
OutputBaseFilename={#MyAppName}V{#MyAppVersion}.setup
SolidCompression=yes
WizardStyle=modern slate
; close a running CubicAdventurer before replacing its files, and restart nothing
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; The program, its helper library (7-zip, for archives), and the folders it reads at run time.
Source: "{#RepoRoot}\64\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RepoRoot}\Components\7zip\64\7z.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RepoRoot}\Skins\*"; DestDir: "{app}\Skins"; Flags: ignoreversion recursesubdirs createallsubdirs
; Claude: the master list of texts is always replaced.  A language file is installed only if the
; user has not changed or deleted it: see InstallLanguageFile in [Code].
Source: "{#RepoRoot}\Locale\default.pot"; DestDir: "{app}\Locale"; Flags: ignoreversion
Source: "{#RepoRoot}\Locale\*"; DestDir: "{app}\Locale"; Excludes: "default.pot"; Flags: ignoreversion recursesubdirs; Check: InstallLanguageFile; AfterInstall: RecordLanguageFile
; The default layout and settings are built into the exe (Source\Defaults), so no XML files
; are installed here: a new user gets them until the program writes its own copies.
; Where settings live: %APPDATA%\CubicAdventurer (see the comments in the file).  Delete this
; file from the install folder to keep settings next to the exe instead.
Source: "{#RepoRoot}\installer\settings.path"; DestDir: "{app}"; Flags: onlyifdoesntexist
; The licence stays in a Documents subfolder, matching the Licenses shortcut below.
Source: "{#RepoRoot}\Documents\License.txt"; DestDir: "{app}\Documents"; Flags: ignoreversion
Source: "{#RepoRoot}\README.md"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#RepoRoot}\Documents\CA.main.window.multi-tab.jpg"; DestDir: "{app}\Documents"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#RepoRoot}\CHANGELOG.md"; DestDir: "{app}"; Flags: ignoreversion
; CA-130: the list of default keys, for reading offline (the Start Menu link opens it on GitHub)
Source: "{#RepoRoot}\Documents\Keyboard.md"; DestDir: "{app}\Documents"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppDisplayName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{cm:UninstallProgram,{#MyAppDisplayName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppDisplayName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{group}\Licenses"; Filename: "{app}\Documents\License.txt"

; [InstallDelete] -- template, not active.  Upgrades only add and overwrite; files and
; shortcuts that a newer script no longer lists stay behind (uninstall still removes them).
; When a release retires or renames something, uncomment this section and list it, e.g.:
;[InstallDelete]
;Type: files; Name: "{app}\OldFile.txt"
;Type: files; Name: "{group}\Old Shortcut.lnk"

; Active: the Readme and Changelog shortcuts used to be .lnk files to local .md files.
[InstallDelete]
; Claude: theme renamed to Purple Rain in 1.19; drop the old copy on upgrade
Type: files; Name: "{app}\Skins\Paint_It_Black.skn"
Type: files; Name: "{app}\Skins\Paint_It_Black.png"
Type: files; Name: "{group}\Readme.lnk"
Type: files; Name: "{group}\Changelog.lnk"
Type: files; Name: "{group}\Bookmarks and Sessions Guide.url"
; Claude: the README picture used before 1.18
Type: files; Name: "{app}\Documents\CA.display.example.jpg"
; Older installers put default layout.xml, bookmarks.xml and sessions.xml in the program folder.
; They would shadow the defaults now built into the exe, so remove them on upgrade.
; (Per-user copies live in %APPDATA%\CubicAdventurer and are not touched.)
Type: files; Name: "{app}\layout.xml"
Type: files; Name: "{app}\bookmarks.xml"
Type: files; Name: "{app}\sessions.xml"

; Windows has no viewer for .md files (they open in Notepad), so the Readme, Changelog, Keyboard and
; Tips and Tricks shortcuts are web links that open the pages on GitHub, where Markdown is rendered.
; Shortcuts to web addresses are .url files, written with [INI] entries.  README.md and
; CHANGELOG.md are still installed above, for reading offline.
[INI]
Filename: "{group}\Readme.url"; Section: "InternetShortcut"; Key: "URL"; String: "{#MyAppURL}/blob/master/README.md"
Filename: "{group}\Tips and Tricks.url"; Section: "InternetShortcut"; Key: "URL"; String: "{#MyAppURL}/blob/master/Documents/Tips_and_Tricks.md"
Filename: "{group}\Changelog.url"; Section: "InternetShortcut"; Key: "URL"; String: "{#MyAppURL}/blob/master/CHANGELOG.md"
Filename: "{group}\Keyboard Shortcuts.url"; Section: "InternetShortcut"; Key: "URL"; String: "{#MyAppURL}/blob/master/Documents/Keyboard.md"

[UninstallDelete]
Type: files; Name: "{group}\*.url"
; Claude: without the record, reinstalling restores all the language files
Type: files; Name: "{#LangRecord}"
Type: files; Name: "{#SetupChoices}"

[UninstallRun]
; Remove the Default File Manager entry (Options > General) in case the user registered it.
; The program does this and exits without opening a window.
Filename: "{app}\{#MyAppExeName}"; Parameters: "/unregister"; RunOnceId: "UnregisterDefaultFileManager"; Flags: runhidden skipifdoesntexist

[Code]
// Claude: language files can be changed or deleted by the user (the Language Editor does both),
// so an update must not undo that.  LangRecord holds a fingerprint (SHA-256) of each language
// file as Setup last installed it:
//   file unchanged since then ............ replaced by the new version
//   file changed by the user ............. kept
//   file deleted by the user ............. left deleted
//   file not seen before ................. installed, unless the user already has one there
// If there is no record at all (first install, or an update from 1.06 or older) every
// language file is installed.  Files with other names are never touched.
var
  InstallStarted: Boolean;
  RecordExisted: Boolean;

function LangRecordName: String;
begin
  Result := ExpandConstant('{#LangRecord}');
end;

// Was there a record before this run?  The answer is frozen when copying starts, because
// installing the first file creates the record.  Setup can call Check functions earlier.
function HadLangRecord: Boolean;
begin
  if InstallStarted then
    Result := RecordExisted
  else
    Result := FileExists(LangRecordName);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
  begin
    RecordExisted := FileExists(LangRecordName);
    InstallStarted := True;
  end;
end;

// The record's name for a destination file: its path below the Locale folder.
function LangKey(const FileName: String): String;
begin
  Result := Copy(FileName, Length(ExpandConstant('{app}\Locale\')) + 1, Length(FileName));
end;

// Check function: True if Setup should install the current language file.
function InstallLanguageFile: Boolean;
var
  FileName, Recorded: String;
begin
  FileName := ExpandConstant(CurrentFileName);
  Recorded := GetIniString('Files', LangKey(FileName), '', LangRecordName);
  if not FileExists(FileName) then
    Result := Recorded = ''
  else if Recorded = '' then
    Result := not HadLangRecord
  else
    Result := CompareText(GetSHA256OfFile(FileName), Recorded) = 0;
end;

// AfterInstall: runs only for files that were installed, so a kept file keeps its old
// fingerprint and is still seen as changed at the next update.
procedure RecordLanguageFile;
var
  FileName: String;
begin
  FileName := ExpandConstant(CurrentFileName);
  SetIniString('Files', LangKey(FileName), GetSHA256OfFile(FileName), LangRecordName);
end;

// Claude: CA-141. Setup remembers the folder and the [Tasks] boxes, but not the "Launch"
// box on the last page, so that one is saved in SetupChoices.  The list is empty in a
// silent install or when a restart is needed; then nothing is read or written.
procedure CurPageChanged(CurPageID: Integer);
begin
  if (CurPageID = wpFinished) and (WizardForm.RunList.Items.Count > 0) then
    WizardForm.RunList.Checked[0] :=
      GetIniBool('Finish', 'Launch', True, ExpandConstant('{#SetupChoices}'));
end;

// Save the box as the user leaves it, when Finish is clicked.
function NextButtonClick(CurPageID: Integer): Boolean;
begin
  if (CurPageID = wpFinished) and (WizardForm.RunList.Items.Count > 0) then
    SetIniBool('Finish', 'Launch', WizardForm.RunList.Checked[0],
      ExpandConstant('{#SetupChoices}'));
  Result := True;
end;

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#DoubleAmp(MyAppName)}}"; Flags: nowait postinstall skipifsilent
