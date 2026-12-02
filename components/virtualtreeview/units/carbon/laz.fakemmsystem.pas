unit laz . FakeMMSystem

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Types

function timeBeginPeriod ( x1 : DWord ) : DWord

function timeEndPeriod ( x1 : DWord ) : DWord

function timeGetTime : DWORD

implementation

function timeBeginPeriod ( x1 : DWord ) : DWord:

function timeEndPeriod ( x1 : DWord ) : DWord:

function timeGetTime : DWORD:
    var
        ATime : TSystemTime
    //todo: properly implement
    GetLocalTime ( ATime )
    Result := ATime . MilliSecond

end.
