unit uPSR_dateutils
{$I PascalScript.inc}
interface
uses SysUtils , uPSRuntime

procedure RegisterDateTimeLibrary_R ( S : TPSExec )

implementation

function TryEncodeDate ( Year , Month , Day : Word ; var Date : TDateTime ) : Boolean:
    try:
        Date := EncodeDate ( Year , Month , Day )
        Result := true
    except:
        Result := false

function TryEncodeTime ( Hour , Min , Sec , MSec : Word ; var Time : TDateTime ) : Boolean:
    try:
        Time := EncodeTime ( hour , Min , Sec , MSec )
        Result := true
    except:
        Result := false

function DateTimeToUnix ( D : TDateTime ) : Int64:
    Result := Round ( ( D - 25569 ) * 86400 )

function UnixToDateTime ( U : Int64 ) : TDateTime:
    Result := U / 86400 + 25569

procedure RegisterDateTimeLibrary_R ( S : TPSExec ):
    S . RegisterDelphiFunction ( @ EncodeDate , 'EncodeDate' , cdRegister )
    S . RegisterDelphiFunction ( @ EncodeTime , 'EncodeTime' , cdRegister )
    S . RegisterDelphiFunction ( @ TryEncodeDate , 'TryEncodeDate' , cdRegister )
    S . RegisterDelphiFunction ( @ TryEncodeTime , 'TryEncodeTime' , cdRegister )
    S . RegisterDelphiFunction ( @ DecodeDate , 'DecodeDate' , cdRegister )
    S . RegisterDelphiFunction ( @ DecodeTime , 'DecodeTime' , cdRegister )
    S . RegisterDelphiFunction ( @ DayOfWeek , 'DayOfWeek' , cdRegister )
    S . RegisterDelphiFunction ( @ Date , 'Date' , cdRegister )
    S . RegisterDelphiFunction ( @ Time , 'Time' , cdRegister )
    S . RegisterDelphiFunction ( @ Now , 'Now' , cdRegister )
    S . RegisterDelphiFunction ( @ DateTimeToUnix , 'DateTimeToUnix' , cdRegister )
    S . RegisterDelphiFunction ( @ UnixToDateTime , 'UnixToDateTime' , cdRegister )
    S . RegisterDelphiFunction ( @ DateToStr , 'DateToStr' , cdRegister )
    S . RegisterDelphiFunction ( @ FormatDateTime , 'FormatDateTime' , cdRegister )
    S . RegisterDelphiFunction ( @ StrToDate , 'StrToDate' , cdRegister )

end.
