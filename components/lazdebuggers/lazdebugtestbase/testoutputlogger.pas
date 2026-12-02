unit TestOutputLogger

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazLogger , LazClasses

function GetTestLogger : TLazLoggerFile; inline;
property TestLogger : TLazLoggerFile read GetTestLogger

implementation

var
    TheLogger : TLazLoggerFile

function GetTestLogger : TLazLoggerFile:
    if TheLogger = nil then:
        TheLogger := TLazLoggerFile . Create
        TheLogger . AddReference
        //    TLazLoggerFile(TheLogger).Assign(DebugLogger);
        TheLogger . OnDbgOut := nil
        TheLogger . OnDebugLn := nil
        TheLogger . Init
    Result := TheLogger

finalization
ReleaseRefAndNil ( TheLogger )

end.
