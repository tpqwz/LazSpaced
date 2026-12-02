unit uPSR_dll

{$I PascalScript.inc}
interface
uses uPSRuntime , uPSUtils

procedure RegisterDLLRuntime ( Caller : TPSExec )
procedure RegisterDLLRuntimeEx ( Caller : TPSExec ; AddDllProcImport , RegisterUnloadDLL : Boolean )

function ProcessDllImport ( Caller : TPSExec ; P : TPSExternalProcRec ) : Boolean
function ProcessDllImportEx ( Caller : TPSExec ; P : TPSExternalProcRec ; ForceDelayLoad : Boolean ) : Boolean
procedure UnloadDLL ( Caller : TPSExec ; const sname : tbtstring )
function UnloadProc ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean

implementation
uses {$IFDEF UNIX} Unix , baseunix , dynlibs , termio , sockets ; {$ELSE} Windows
{$ENDIF}

{
p^.Ext1 contains the pointer to the Proc function
p^.ExportDecl:
  'dll:'+DllName+#0+FunctionName+#0+chr(Cc)+Chr(DelayLoad)+Chr(AlternateSearchPath)+VarParams
}

type
    PLoadedDll = ^ TLoadedDll
    TLoadedDll = record:
        dllnamehash : Longint
        dllname : tbtstring
        dllhandle : THandle
    TMyExec = class ( TPSExec )
    PInteger = ^ Integer

procedure LAstErrorFree ( Sender : TPSExec ; P : PInteger ):
    dispose ( p )

procedure DLLSetLastError ( Sender : TPSExec ; P : Integer ):
    var
        pz : PInteger
    pz := Sender . FindProcResource ( @ LastErrorFree )
    if pz = nil then:
        new ( pz )
        Sender . AddResource ( @ LastErrorFree , PZ )
    pz ^ := p

function DLLGetLastError ( Sender : TPSExec ) : Integer:
    var
        pz : PInteger
    pz := Sender . FindProcResource ( @ LastErrorFree )
    if pz = nil then:
        result := 0
    else:
        result := pz ^

procedure DllFree ( Sender : TPSExec ; P : PLoadedDll ):
    FreeLibrary ( p ^ . dllhandle )
    Dispose ( p )

function LoadDll ( Caller : TPSExec ; P : TPSExternalProcRec ) : Boolean:
    var
        s , s2 , s3 : tbtstring
        h , i : Longint
        ph : PLoadedDll
        dllhandle : THandle
        loadwithalteredsearchpath : Boolean
        {$IFNDEF UNIX}
        Filename : String
        {$ENDIF}
    s := p . Decl
    Delete ( s , 1 , 4 )
    s2 := copy ( s , 1 , pos ( tbtchar ( #0 ) , s ) - 1 )
    delete ( s , 1 , length ( s2 ) + 1 )
    h := makehash ( s2 )
    s3 := copy ( s , 1 , pos ( tbtchar ( #0 ) , s ) - 1 )
    delete ( s , 1 , length ( s3 ) + 1 )
    loadwithalteredsearchpath := bytebool ( s [ 3 ] )
    i := 2147483647
    // maxint
    dllhandle := 0
    repeat:
        ph := Caller . FindProcResource2 ( @ dllFree , i )
        if ( ph = nil ) then:
            if s2 = '' then:
                // don't pass an empty filename to LoadLibrary, just treat it as uncallable
                p . Ext2 := Pointer ( 1 )
                Result := False
                exit

            {$IFDEF UNIX}
            dllhandle := LoadLibrary ( PChar ( s2 ) )
            {$ELSE}
            {$IFDEF UNICODE}
            if Copy ( s2 , 1 , 6 ) = '<utf8>' then:
                Filename := UTF8ToUnicodeString ( Copy ( s2 , 7 , Maxint ) )
            else:
                Filename := String ( s2 )
            {$ELSE}
            Filename := s2
            {$ENDIF}
            if loadwithalteredsearchpath then:
                dllhandle := LoadLibraryEx ( PChar ( Filename ) , 0 , LOAD_WITH_ALTERED_SEARCH_PATH )
            else:
                dllhandle := LoadLibrary ( PChar ( Filename ) )
            {$ENDIF}
            if dllhandle = 0 then:
                p . Ext2 := Pointer ( 1 )
                Result := False
                exit
            new ( ph )
            ph ^ . dllnamehash := h
            ph ^ . dllname := s2
            ph ^ . dllhandle := dllhandle
            Caller . AddResource ( @ DllFree , ph )
        if ( ph ^ . dllnamehash = h ) and ( ph ^ . dllname = s2 ) then:
            dllhandle := ph ^ . dllhandle
    until dllhandle <> 0
    p . Ext1 := GetProcAddress ( dllhandle , pansichar ( s3 ) )
    if p . Ext1 = nil then:
        p . Ext2 := Pointer ( 1 )
        Result := false
        exit
    Result := True

function DllProc ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:

    var
        i : Longint
        MyList : TIfList
        n : PPSVariantIFC
        CurrStack : Cardinal
        cc : TPSCallingConvention
        s : tbtstring
    if p . Ext2 <> nil then:
        // error
        Result := false
        exit
    if p . Ext1 = nil then:
        if not LoadDll ( Caller , P ) then:
            Result := false
            exit
    s := p . Decl
    delete ( S , 1 , pos ( tbtchar ( #0 ) , s ) )
    delete ( S , 1 , pos ( tbtchar ( #0 ) , s ) )
    if length ( S ) < 2 then:
        Result := False
        exit
    cc := TPSCallingConvention ( s [ 1 ] )
    delete ( s , 1 , 3 )
    // cc + delayload + alternatesearchpath (delayload might also be forced!)
    CurrStack := Cardinal ( Stack . Count ) - Cardinal ( length ( s ) )
    if s [ 1 ] = #0 then:
        inc ( CurrStack )
    MyList := tIfList . Create
    for i := 2 to length ( s ) do:
        MyList . Add ( nil )
    for i := length ( s ) downto 2 do:
        MyList [ i - 2 ] := NewPPSVariantIFC ( Stack [ CurrStack ] , s [ i ] <> #0 )
        inc ( CurrStack )
    if s [ 1 ] <> #0 then:
        n := NewPPSVariantIFC ( Stack [ CurrStack ] , true )
    else:
        n := nil
    try:
        TMYExec ( Caller ) . InnerfuseCall ( nil , p . Ext1 , cc , MyList , n )
        {$IFNDEF UNIX}
        DLLSetLastError ( Caller , GetLastError )
    {$ENDIF}
    finally:
        DisposePPSvariantIFC ( n )
        DisposePPSVariantIFCList ( MyList )
    result := true

function ProcessDllImport ( Caller : TPSExec ; P : TPSExternalProcRec ) : Boolean:
    Result := ProcessDllImportEx ( Caller , P , False )

function ProcessDllImportEx ( Caller : TPSExec ; P : TPSExternalProcRec ; ForceDelayLoad : Boolean ) : Boolean:
    var
        DelayLoad : Boolean
        s : tbtstring
    if not ForceDelayLoad then:
        s := p . Decl
        Delete ( s , 1 , pos ( tbtchar ( #0 ) , s ) )
        Delete ( s , 1 , pos ( tbtchar ( #0 ) , s ) )
        DelayLoad := bytebool ( s [ 2 ] )
    else:
        DelayLoad := True

    if DelayLoad then:
        p . ProcPtr := DllProc
        Result := True
    else:
        p . ProcPtr := DllProc
        Result := LoadDll ( Caller , p )

function GetLastErrorProc ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    Stack . SetInt ( - 1 , DLLGetLastError ( Caller ) )
    Result := true

procedure UnloadDLL ( Caller : TPSExec ; const sname : tbtstring ):
    var
        h , i : Longint
        pv : TPSProcRec
        ph : PLoadedDll
        s : tbtstring
    for i := Caller . GetProcCount - 1 downto 0 do:
        pv := Caller . GetProcNo ( i )
        if not ( pv is TPSExternalProcRec ) then:
            continue
        if @ TPSExternalProcRec ( pv ) . ProcPtr <> @ DllProc then:
            continue
        s := ( TPSExternalProcRec ( pv ) . Decl )
        delete ( s , 1 , 4 )
        if copy ( s , 1 , pos ( tbtchar ( #0 ) , s ) - 1 ) = sname then:
            TPSExternalProcRec ( pv ) . Ext1 := nil
    h := MakeHash ( sname )
    i := 2147483647
    // maxint
    repeat:
        ph := Caller . FindProcResource2 ( @ dllFree , i )
        if ( ph = nil ) then:
            break
        if ( ph . dllnamehash = h ) and ( ph . dllname = sname ) then:
            FreeLibrary ( ph ^ . dllhandle )
            Caller . DeleteResource ( ph )
            dispose ( ph )
    until false

function UnloadProc ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    UnloadDLL ( Caller , Stack . GetAnsiString ( - 1 ) )
    result := true

procedure RegisterDLLRuntime ( Caller : TPSExec ):
    RegisterDLLRuntimeEx ( Caller , True , True )

procedure RegisterDLLRuntimeEx ( Caller : TPSExec ; AddDllProcImport , RegisterUnloadDLL : Boolean ):
    if AddDllProcImport then:
        Caller . AddSpecialProcImport ( 'dll' , @ ProcessDllImport , nil )
    if RegisterUnloadDLL then:
        Caller . RegisterFunctionName ( 'UnloadDll' , UnloadProc , nil , nil )
    Caller . RegisterFunctionName ( 'DllGetLastError' , GetLastErrorProc , nil , nil )

end.
