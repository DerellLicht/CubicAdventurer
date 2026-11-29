// Claude: TEMPORARY startup timing (CA-111), to be removed when the measuring is done.
// Each mark goes to OutputDebugString (DbgView) as it happens. The full report is
// appended to %TEMP%\ca_startup.log once, after startup, so that file writing does
// not slow the stages being timed. Times are in milliseconds since Windows created
// the process.
// Keep this unit first in the .dpr uses list, and using only RTL units.
unit CE_StartupTimer;

interface

// Claude: record that a stage has just finished
procedure StartupMark(const AStage: string);
// Claude: write the report once the message queue has first gone quiet
procedure StartupReportWhenIdle;

implementation

uses
  Winapi.Windows, System.SysUtils, System.Classes;

var
  Names: array[0..999] of string;
  Times: array[0..999] of Int64;
  MarkCount: Integer = 0;
  CreateTime: Int64 = 0;
  IdleTimer: UINT_PTR = 0;
  Finished: Boolean = false; // the report is written; ignore later marks

// Claude: a FILETIME as one number, in 100 nanosecond units
function FileTimeValue(const AValue: TFileTime): Int64;
begin
  Result:= (Int64(AValue.dwHighDateTime) shl 32) or Int64(AValue.dwLowDateTime);
end;

// Claude: milliseconds since the process was created
function MsSinceProcessStart: Int64;
var
  current: TFileTime;
begin
  GetSystemTimeAsFileTime(current);
  Result:= (FileTimeValue(current) - CreateTime) div 10000;
end;

// Claude: one report line: time for this stage, time since process start, name
function FormatMark(AIndex: Integer; APrevious: Int64): string;
begin
  Result:= Format('%8d%8d  %s', [Times[AIndex] - APrevious, Times[AIndex], Names[AIndex]]);
end;

// Claude: store the mark, and send it to DbgView right away, so DbgView's own
// timestamps follow the stages and a stall shows the last stage completed
procedure StartupMark(const AStage: string);
var
  previous: Int64;
begin
  if Finished or (MarkCount > High(Names)) then
  begin
    Exit;
  end;
  Times[MarkCount]:= MsSinceProcessStart;
  Names[MarkCount]:= AStage;
  previous:= 0;
  if MarkCount > 0 then
  begin
    previous:= Times[MarkCount - 1];
  end;
  OutputDebugString(PChar('CA startup: ' + FormatMark(MarkCount, previous)));
  Inc(MarkCount);
end;

// Claude: append the report to the log file. "step" is the time since the
// previous mark, "total" the time since the process was created. Errors are
// ignored, as this must never stop the program.
procedure WriteReport;
var
  i: Integer;
  previous: Int64;
  report, logName: string;
  stream: TFileStream;
  bytes: TBytes;
begin
  previous:= 0;
  report:= '---- ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + '  ' + ParamStr(0) +
    sLineBreak + '    step   total  stage' + sLineBreak;
  for i:= 0 to MarkCount - 1 do
  begin
    report:= report + FormatMark(i, previous) + sLineBreak;
    previous:= Times[i];
  end;

  try
    logName:= IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) + 'ca_startup.log';
    if FileExists(logName) then
    begin
      stream:= TFileStream.Create(logName, fmOpenReadWrite or fmShareDenyWrite);
    end
    else
    begin
      stream:= TFileStream.Create(logName, fmCreate);
    end;
    try
      stream.Seek(0, soEnd);
      bytes:= TEncoding.UTF8.GetBytes(report + sLineBreak);
      stream.WriteBuffer(bytes[0], Length(bytes));
    finally
      stream.Free;
    end;
  except
    on E: Exception do
    begin
      OutputDebugString(PChar('CA startup: log not written: ' + E.Message));
    end;
  end;
end;

// Claude: one-shot. Windows delivers timer messages only when no other messages,
// including paint requests, are waiting.
procedure IdleTimerProc(AWnd: HWND; AMsg: UINT; AId: UINT_PTR; ATime: DWORD); stdcall;
begin
  KillTimer(0, IdleTimer);
  StartupMark('first idle: waiting messages and painting done');
  WriteReport;
  Finished:= true;
end;

procedure StartupReportWhenIdle;
begin
  IdleTimer:= SetTimer(0, 0, 10, @IdleTimerProc);
end;

// Claude: read the process creation time, the zero point for all marks
procedure Init;
var
  created, exited, kernel, user: TFileTime;
begin
  if GetProcessTimes(GetCurrentProcess, created, exited, kernel, user) then
  begin
    CreateTime:= FileTimeValue(created);
  end;
  StartupMark('Windows loaded the exe and DLLs');
end;

initialization
  Init;

end.
