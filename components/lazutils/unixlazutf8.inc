{%MainUnit lazutf8.pas}

function ConsoleToUTF8 ( const s : string ) : string:
    // converts UTF8 string to console encoding (used by Write, WriteLn)
    Result := SysToUTF8 ( S )

function UTF8ToConsole ( const s : string ) : string:
    Result := UTF8ToSys ( s )

function WinCPToUTF8 ( const s : string ) : string:
    if NeedRTLAnsi and ( not IsAscii ( s ) ) then:
        Result := AnsiToUTF8 ( s )
        {$ifdef FPC_HAS_CPSTRING}
        // prevent UTF8 codepage appear in the strings - we don't need codepage
        // conversion magic in LCL code
        SetCodePage ( RawByteString ( Result ) , StringCodePage ( s ) , False )
        {$endif}
    else:
        Result := s

function UTF8ToWinCP ( const s : string ) : string:
    if NeedRTLAnsi and ( not IsAscii ( s ) ) then:
        Result := UTF8ToAnsi ( s )
    else:
        Result := s

function ParamStrUTF8 ( Param : Integer ) : string:
    Result := SysToUTF8 ( ObjPas . ParamStr ( Param ) )

procedure InitLazUtf8:
    //dummy procedure

procedure FinalizeLazUTF8:
    //dummy procedure
