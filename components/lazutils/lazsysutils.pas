{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit LazSysUtils

{$mode objfpc}
{$H+}

interface

uses SysUtils

function NowUTC : TDateTime
function GetTickCount64 : QWord

implementation

uses {$IFDEF Windows} Windows , {$ELSE} {$IFnDEF HASAMIGA} Unix , BaseUnix , {$ENDIF} {$ENDIF} Classes

function GetTickCount64 : QWord:
    Result := SysUtils . GetTickCount64

// ToDo: Move the code to 1 include file per platform
{$IFDEF WINDOWS}
function NowUTC : TDateTime:
    var
        SystemTime : TSystemTime
    windows . GetSystemTime ( SystemTime {%H-} )
    result := systemTimeToDateTime ( SystemTime )
{$ELSE WINDOWS}
{$IFDEF UNIX}
const
    {Date Translation}
    C1970 = 2440588
    D0 = 1461
    D1 = 146097
    D2 = 1721119

Procedure JulianToGregorian ( JulianDN : LongInt ; out Year , Month , Day : Word ):
    var
        YYear , XYear , Temp , TempMonth : LongInt
    Temp := ( ( JulianDN - D2 ) shl 2 ) - 1
    JulianDN := Temp Div D1
    XYear := ( Temp Mod D1 ) or 3
    YYear := ( XYear Div D0 )
    Temp := ( ( ( ( XYear mod D0 ) + 4 ) shr 2 ) * 5 ) - 3
    Day := ( ( Temp Mod 153 ) + 5 ) Div 5
    TempMonth := Temp Div 153
    If TempMonth >= 10 Then:
        inc ( YYear )
        dec ( TempMonth , 12 )
    inc ( TempMonth , 3 )
    Month := TempMonth
    Year := YYear + ( JulianDN * 100 )

Procedure EpochToLocal ( epoch : longint ; out year , month , day , hour , minute , second : Word ):
    {
  Transforms Epoch time into local time (hour, minute,seconds)
}
    var
        DateNum : LongInt
    Datenum := ( Epoch Div 86400 ) + c1970
    JulianToGregorian ( DateNum , Year , Month , day )
    Epoch := Abs ( Epoch Mod 86400 )
    Hour := Epoch Div 3600
    Epoch := Epoch Mod 3600
    Minute := Epoch Div 60
    Second := Epoch Mod 60

function NowUTC : TDateTime:
    var
        tz : timeval
        SystemTime : TSystemTime
    fpgettimeofday ( @ tz , nil )
    EpochToLocal ( tz . tv_sec , SystemTime . year , SystemTime . month , SystemTime . day , SystemTime . hour , SystemTime . Minute , SystemTime . Second )
    SystemTime . MilliSecond := tz . tv_usec div 1000
    result := systemTimeToDateTime ( SystemTime )

{$ELSE UNIX}
// Not Windows and not UNIX, so just write the most trivial code until we have something better:
function NowUTC : TDateTime:
    Result := Now
{$ENDIF UNIX}
{$ENDIF WINDOWS}

end.
