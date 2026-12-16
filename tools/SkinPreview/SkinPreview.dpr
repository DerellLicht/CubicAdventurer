{*------------------------------------------------------------------------------
  SkinPreview - makes the preview pictures for the CubicAdventurer skins.

  Claude: With no parameter it works in the folder SkinPreview.exe is in
  (CA-124). First every 3D Color Changer scheme there (.3dc file, or each scheme
  of a .3dl library) that has no .skn yet is converted into one (unit
  Skin3dcConvert, a port of tools\3dc2skn.py); then every .skn without a .png
  gets its picture. So: drop the .3dc/.3dl files next to SkinPreview.exe, run
  it, and the .skn and .png files appear beside them. Existing .skn and .png
  files are never replaced (without /force). Notes from the conversion (hard to
  read color pairs, unreadable files) go to SkinPreview.log in that folder.

  For every <name>.skn in a folder it applies the skin to a small sample window
  (title bar, menu bar, toolbar, tabs, buttons, editors, list, trackbar, progress
  bar, status bar) and saves a picture of that window as <name>.png next to the
  skin. The Options > Display page shows that picture when the skin is selected.

  An existing .png is NOT overwritten (some skin authors supply their own
  preview); pass /force as a second parameter to replace them.

  Claude: /stale replaces only the pictures that are older than their .skn file
  (by more than 2 seconds), plus the missing ones. Use it after editing skins:
  the pictures of the skins you did not touch stay as they are. It also replaces
  a picture a skin author supplied, if the skin file is newer. /force wins if
  both are given.

  -h, /h, -? or /? shows a short help in a message box.

  /export first writes a .skn file for each skin that is built into the
  libraries (Aluminum, Athen, Dream, Eos, Human, Leopard, Xito, the Office
  skins and CubicAdventurer's Chrome) when the folder has none, so they can get
  pictures too. The program keeps using its built-in copy of those skins; the
  file is what the picture is named after. The Default skin is left out: it
  follows the Windows theme, so its look differs from machine to machine.

  Build:  Claude: open SkinPreview.dproj in the Delphi IDE, then Project > Build.
          It takes SpTBXLib and Toolbar2000 from the repository's Components
          folder (the project's own search path), so nothing goes in the IDE
          Library path. Toolbar2000 must have been fetched once: BUILDING.md,
          step 2.
  Run:    Run > Parameters: the full path of the repository's Skins folder, e.g.
          C:\repos\CubicAdventurer\Skins   (optionally followed by  /force ),
          or no parameter for the folder SkinPreview.exe is in (see above)
          The picture is taken from the screen, so leave the mouse and other
          windows alone while it runs (a few seconds) and use 100% display
          scaling for pictures of the usual size.

  The sample window and the picture code are in Source\CE_SkinPreview.pas, which
  CubicAdventurer also uses (Options > Display makes missing pictures by itself).
  This program is for making all of them at once, e.g. before a release.
  It is not part of the CubicAdventurer build.
-------------------------------------------------------------------------------}
program SkinPreview;

{$APPTYPE GUI}

uses
  Windows, SysUtils, Classes, Forms,
  SpTBXSkins,
  // these two register the skins that are built in, not loaded from a file
  SpTBXDefaultSkins,
  SpTBXChromeSkin in '..\..\Source\Components\SpSkins\SpTBXChromeSkin.pas',
  // the sample window and the picture code, shared with CubicAdventurer
  CE_SkinPreview in '..\..\Source\CE_SkinPreview.pas',
  // Claude: 3D Color Changer schemes (.3dc, .3dl) to .skn files
  Skin3dcConvert in 'Skin3dcConvert.pas';

{*------------------------------------------------------------------------------
  Write a .skn file into AFolder for every skin that is built into the libraries
  (it has a skin class, not a file) and has no file there yet. The skin is made
  current and saved with the skin manager, so the file holds exactly the colors
  the program uses. Returns how many files were written.
-------------------------------------------------------------------------------}
function ExportBuiltInSkins(const AFolder: string): Integer;
var
  pair: TSpTBXSkinsDictionaryPair;
  names: TStringList;
  i: Integer;
  fileName: string;
begin
  Result:= 0;
  names:= TStringList.Create;
  try
    for pair in SkinManager.SkinsList do
    begin
      if pair.Value.SkinClass <> nil then
      begin
        names.Add(pair.Key);
      end;
    end;
    names.Sort;
    for i:= 0 to names.Count - 1 do
    begin
      fileName:= AFolder + names[i] + '.skn';
      if not FileExists(fileName) then
      begin
        SkinManager.SetSkin(names[i]);
        SkinManager.SaveToFile(fileName);
        Inc(Result);
      end;
    end;
  finally
    names.Free;
  end;
end;

{*------------------------------------------------------------------------------
  Claude: True when the skin file was changed after its picture was made, so the
  picture no longer shows the skin. Used by /stale. The two file times must differ
  by more than 2 seconds, so a skin and a picture that were written together (a
  git checkout, a copy) are not taken for stale. If either time cannot be read
  the picture is NOT called stale.
-------------------------------------------------------------------------------}
function PictureIsStale(const ASkinFile, APngFile: string): Boolean;
var
  skinAge, pngAge: TDateTime;
begin
  Result:= false;
  if FileAge(ASkinFile, skinAge) and FileAge(APngFile, pngAge) then
  begin
    Result:= (skinAge - pngAge) > (2 / SecsPerDay);
  end;
end;

{*------------------------------------------------------------------------------
  Make the pictures: one per skin file in AFolder. Returns a summary text.
  AForce replaces every existing picture. AStale (Claude, /stale) replaces only
  the pictures that are older than their skin file, so after editing skins just
  those get a new picture; pictures that are missing are made in both cases.
-------------------------------------------------------------------------------}
function MakePreviews(AForm: TForm; const AFolder: string; AForce, AStale: Boolean): string;
var
  sr: TSearchRec;
  files: TStringList;
  i, made, skipped, failed, replaced: Integer;
  skinFile, pngFile, skinName: string;
  stale: Boolean;
begin
  made:= 0;
  skipped:= 0;
  failed:= 0;
  replaced:= 0;
  files:= TStringList.Create;
  try
    if FindFirst(AFolder + '*.skn', faAnyFile, sr) = 0 then
    begin
      try
        repeat
          files.Add(AFolder + sr.Name);
        until FindNext(sr) <> 0;
      finally
        FindClose(sr);
      end;
    end;
    files.Sort;
    for i:= 0 to files.Count - 1 do
    begin
      skinFile:= files[i];
      pngFile:= ChangeFileExt(skinFile, '.png');
      stale:= false;
      if FileExists(pngFile) and not AForce then
      begin
        // Claude: /stale: an older picture is made again, any other one is kept
        stale:= AStale and PictureIsStale(skinFile, pngFile);
        if not stale then
        begin
          Inc(skipped);
          Continue;
        end;
      end;
      skinName:= SkinManager.AddSkinFromFile(skinFile);
      if skinName = '' then
      begin
        Inc(failed);
        Continue;
      end;
      if MakeSkinPicture(AForm, skinName, pngFile) then
      begin
        Inc(made);
        if stale then
        begin
          Inc(replaced);
        end;
      end
      else begin
        Inc(failed);
      end;
    end;
  finally
    files.Free;
  end;
  Result:= Format('Pictures made: %d'#13#10, [made]);
  if AStale then
  begin
    // Claude: made includes these; they had a picture that was older than the skin
    Result:= Result + Format('  (of those, replaced because the skin is newer: %d)'#13#10,
        [replaced]);
  end;
  Result:= Result + Format('Skipped (already have one): %d'#13#10'Failed: %d',
      [skipped, failed]);
end;

{*------------------------------------------------------------------------------
  Claude: True when the first parameter asks for help: -h, /h, -?, /?, --help or
  /help (any case).
-------------------------------------------------------------------------------}
function WantsHelp: Boolean;
var
  p: string;
begin
  p:= LowerCase(ParamStr(1));
  Result:= (p = '-h') or (p = '/h') or (p = '-?') or (p = '/?') or
      (p = '--help') or (p = '/help') or (p = '-help');
end;

{*------------------------------------------------------------------------------
  Claude: SkinPreview has no console, so the help is shown in a message box.
-------------------------------------------------------------------------------}
procedure ShowHelp;
begin
  MessageBox(0,
      'SkinPreview [Skins folder] [/stale] [/force] [/export]'#13#10#13#10 +
      'Makes the preview picture (.png) of every skin (.skn) in the folder.'#13#10 +
      'Without a folder it uses the folder SkinPreview.exe is in.'#13#10#13#10 +
      'First, any .3dc/.3dl color schemes in the folder that have no .skn are'#13#10 +
      'converted into skins (notes go to SkinPreview.log).'#13#10#13#10 +
      '(no switch)  make only the missing pictures'#13#10 +
      '/stale  also remake pictures older than their .skn (use after editing skins)'#13#10 +
      '/force  remake every picture'#13#10 +
      '/export  first write .skn files for the skins built into the libraries'#13#10#13#10 +
      'The picture is taken from the screen: leave the mouse and other windows'#13#10 +
      'alone while it runs, use 100% display scaling, and a stock Windows theme'#13#10 +
      '(no WindowBlinds skin).'#13#10#13#10 +
      '-h, /h, /?  show this help',
      'SkinPreview', MB_OK or MB_ICONINFORMATION);
end;

var
  form: TCESkinSampleForm;
  folder, report: string;
  force, doExport, doStale: Boolean;
  written: Integer;
  // Claude: for the .3dc/.3dl conversion
  converted: TConvertResult;
  notes: TStringList;
begin
  Application.Initialize;
  // Claude: -h, /h, -?, /? ... show the help and stop
  if WantsHelp then
  begin
    ShowHelp;
    Exit;
  end;
  // Claude: no folder parameter (switches like /force don't count) means the
  // folder SkinPreview.exe is in
  folder:= ParamStr(1);
  if (folder = '') or (folder[1] = '/') then
  begin
    folder:= ExtractFilePath(ParamStr(0));
  end;
  if not DirectoryExists(folder) then
  begin
    MessageBox(0, 'Give the full path of the Skins folder as the first parameter (-h shows help).',
        'SkinPreview', MB_OK or MB_ICONINFORMATION);
    Exit;
  end;
  folder:= IncludeTrailingPathDelimiter(folder);

  // Claude: convert the schemes first, so the new skins get pictures below.
  // No window is needed for this part.
  notes:= TStringList.Create;
  try
    converted:= ConvertSchemesInFolder(folder, notes);
    report:= '';
    if converted.Written + converted.Skipped + converted.Duplicates + converted.Failed > 0 then
    begin
      report:= Format('Skins made from .3dc/.3dl schemes: %d'#13#10 +
          'Skipped (.skn already there): %d'#13#10 +
          'Skipped (duplicate scheme): %d'#13#10 +
          'Scheme files that could not be read: %d'#13#10#13#10,
          [converted.Written, converted.Skipped, converted.Duplicates, converted.Failed]);
    end;
    if notes.Count = 0 then
    begin
      // Claude: don't leave the notes of an earlier run lying around
      DeleteFile(folder + 'SkinPreview.log');
    end
    else begin
      try
        notes.SaveToFile(folder + 'SkinPreview.log');
        report:= report + Format('%d notes written to SkinPreview.log'#13#10#13#10,
            [notes.Count]);
      except
        on E: Exception do
        begin
          report:= report + 'Could not write SkinPreview.log: ' + E.Message + #13#10#13#10;
        end;
      end;
    end;
  finally
    notes.Free;
  end;

  force:= FindCmdLineSwitch('force', ['/'], true);
  doExport:= FindCmdLineSwitch('export', ['/'], true);
  // Claude: /stale: also make again the pictures older than their skin file
  doStale:= FindCmdLineSwitch('stale', ['/'], true);
  form:= TCESkinSampleForm.CreateNew(Application);
  try
    // Claude: the picture is copied from the screen, so keep the sample above
    // every other window (as CA does). Without this another window (the Delphi
    // IDE, in Derell's first run) can come up in front of it, and the next
    // skins all get a picture of that window instead.
    form.FormStyle:= fsStayOnTop;
    form.Show;
    form.BringToFront;
    SetCursorPos(0, 0);
    Application.ProcessMessages;
    // Claude: report already holds the conversion summary (if any)
    if doExport then
    begin
      written:= ExportBuiltInSkins(folder);
      report:= report + Format('Skin files written: %d'#13#10, [written]);  // Claude: keep the summary
    end;
    report:= report + MakePreviews(form, folder, force, doStale);
    // Claude: put the sample window away first; it stays on top, so it would
    // otherwise cover the summary box
    form.Hide;
    Application.ProcessMessages;
    MessageBox(0, PChar(report), 'SkinPreview', MB_OK or MB_ICONINFORMATION);
  finally
    form.Free;
  end;
end.
