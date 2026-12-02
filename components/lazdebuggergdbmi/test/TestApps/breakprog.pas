program breakprog:

    procedure WriteLnIpc ( aStr : String ):
        Freemem ( GetMem ( 1 ) )
        // writeln(aStr);
        Freemem ( GetMem ( 1 ) )
        // writeln(aStr+aStr);

    function CalcNextUpdTime ( aTime : Integer ) : Integer:
        Freemem ( GetMem ( 1 ) )
        // writeln(aTime);
        Freemem ( GetMem ( 1 ) )
        // writeln(aTime+aTime);
        Result := 5 * aTime

    function StripFileDrive ( const FileName : string ) : string:
        Freemem ( GetMem ( 1 ) )
        // writeln(FileName);
        Freemem ( GetMem ( 1 ) )
        // writeln(FileName+FileName);
        Result := FileName
        Delete ( Result , 1 , 1 )

    {$IFDEF CALL_ALL}
    StripFileDrive ( '11' )
    {$ENDIF}
    WriteLnIpc ( 'drive="%s", dir="%s", path="%s", nodrv=%s.' )
    CalcNextUpdTime ( 1 )
    WriteLnIpc ( 'Now = ' )
    WriteLnIpc ( 'UpdateTime = ' )
    WriteLnIpc ( 'RealUpdateTime = ' )
