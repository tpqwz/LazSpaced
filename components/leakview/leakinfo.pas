unit leakinfo
(*
  Testdata at aend of file
*)
{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// CodeTools
// IDEIntf
// DebuggerIntf
// LazDebuggers
// FpDebug
// LeakView
uses Classes , SysUtils , RegExpr , FGL , FileUtil , LazFileUtils , LazStringUtils , LazClasses , LazLoggerBase , Dialogs , CodeToolManager , CodeCache , IDEDialogs , DbgIntfBaseTypes , LldbHelper , FpDbgLoader , FpDbgDwarf , FpDbgInfo , FpdMemoryTools {$IFDEF LEAK_RESOLVE_USE_FPC} , DbgInfoReader {$ENDIF}

type
    { TStackLine }

    TStackLine = class ( TRefCountedObject ):
        LineNum : Integer
        // -1 is line is unknown
        Column : Integer
        // 0 is unknown
        FileName : string
        // should be empty if file is unknown
        Addr : Int64
        // -1 if address is unknown
        RawLineData : string
        function Equals ( ALine : TStackLine ) : boolean; reintroduce;
        procedure Assign ( ALine : TStackLine )
        procedure AssignSourcePos ( ALine : TStackLine )

    { TStackLines }

    TStackLines = class ( TObject ):
        private
        FLines : TRefCntObjList
        function GetLine ( Index : Integer ) : TStackLine
        public
        constructor Create
        destructor Destroy; override;
        function Count : Integer
        procedure Clear
        function Add ( ALine : TStackLine ) : Integer
        function IndexOfAddr ( AnAddr : Int64 ) : Integer
        function FindAddr ( AnAddr : Int64 ) : TStackLine
        procedure CopyLineInfoByAddr ( AnOtherLines : TStackLines )
        property Lines [ Index : Integer ] : TStackLine read GetLine

    { TStackTrace }

    TStackTrace = class ( TStackLines ):
        public
        BlockSize : integer
        Addr : Int64
        LeakCount : Integer
        RawStackData : string
        constructor Create

    TLeakStatus = record:
        TotalMem : Int64
        // total mem used (-1) if unavailable
        LeakedMem : Int64
        // leaked mem size (0) if none
        LeakCount : Int64
        // number of unfreed pointers

    TStackTraceList = specialize TFPGObjectList < TStackTrace >

    // abstract class

    { TLeakInfo }

    // returns True, if information has been successfully received, False otherwise
    // Fills LeakData record
    // if Traces is not nil, fill the list with TStackTrace object. User is responsible for freeing them
    TLeakInfo = class ( TObject ):
        function GetLeakInfo ( out LeakData : TLeakStatus ; var Traces : TStackTraceList ) : Boolean; virtual; abstract;
        function ResolveLeakInfo ( AFileName : string ; Traces : TStackTraceList ) : Boolean; virtual; abstract;

    // this file can be (should be?) hidden in the other unit, or to the implementation section
    // but it's hear for debugging purposes yet.

    // heap trc class

    { THeapTrcInfo }

    THeapTraceInfo = record:
        ExeName : string
        AllocSize : Int64
        FreedSize : Int64
        UnfreedSize : Int64
        AllocBlocks : Int64
        FreedBlocks : Int64
        Unfreedblocks : Int64
        HeapSize : Int64
        HeapFreed : Int64
        HeapShouldbe : Int64
        StartupUsed : Int64

    THeapTrcInfo = class ( TLeakInfo ):
        private
        protected
        fTRCFile : string
        fTRCText : string
        Trc : TStringList
        TrcIndex : integer
        fSummary : string
        FKnownAddresses : TStackLines

        fParsed : Boolean

        function PosInTrc ( const SubStr : string ; CaseSensetive : Boolean = false ) : Boolean
        function IsTraceLine ( const Idx : Integer ; CheckOnlyLineStart : Boolean = False ) : Boolean
        function IsHeaderLine ( Idx : integer ; NoneStrict : Boolean = False ) : Boolean
        function TrcNumberAfter ( var Num : Int64 ; const AfterSub : string ) : Boolean
        function TrcNumberAfter ( var Num : Integer ; const AfterSub : string ) : Boolean
        function TrcNumFirstAndAfter ( var FirstNum , AfterNum : Int64 ; const AfterSub : string ) : Boolean

        procedure ParseTraceLine ( s : string ; var line : TStackLine )
        procedure ParseStackTrace ( trace : TStackTrace )
        procedure DoParseTrc ( traces : TStackTraceList )
        public
        TraceInfo : THeapTraceInfo
        constructor CreateFromFile ( const AFileName : string )
        constructor CreateFromText ( const AText : string )
        destructor Destroy; override;
        function GetLeakInfo ( out LeakData : TLeakStatus ; var Traces : TStackTraceList ) : Boolean; override;
        function ResolveLeakInfo ( AFileName : string ; Traces : TStackTraceList ) : Boolean; override;

function AllocHeapTraceInfoFromFile ( const TrcFile : string ) : TLeakInfo
function AllocHeapTraceInfoFromText ( const TrcText : string ) : TLeakInfo

const
    CallTracePrefix = 'Call trace for block '
    RawTracePrefix = 'Stack trace:'
    rsStackTrace = 'Stack trace'

implementation

var
    RegEx_In : TRegExpr
    RegEx_AtFrom : TRegExpr
    RegEx_At : TRegExpr

type

    { TValgrindParser }

    TValgrindParser = class:
        public
        type
            TValgrindLineType = ( vltNone , vltEmpty , vltThread , vltHeader , vltTrace )
        public
        class function StripValgrindPrefix ( var s : String ) : Boolean
        class function ValgrindLineType ( s : String ) : TValgrindLineType

function AllocHeapTraceInfoFromFile ( const TrcFile : string ) : TLeakInfo:
    Result := THeapTrcInfo . CreateFromFile ( TrcFile )

function AllocHeapTraceInfoFromText ( const TrcText : string ) : TLeakInfo:
    Result := THeapTrcInfo . CreateFromText ( TrcText )

// heap trace parsing implementation

procedure ClearTraceInfo ( var TraceInfo : THeapTraceInfo ):
    with TraceInfo do:
        ExeName := ''
        AllocSize := - 1
        FreedSize := - 1
        UnfreedSize := 0
        AllocBlocks := - 1
        FreedBlocks := - 1
        Unfreedblocks := 0
        HeapSize := - 1
        HeapFreed := - 1
        HeapShouldbe := - 1
        StartupUsed := - 1

function ExtractNumberStr ( const s : string ; Offset : Integer ) : string:
    var
        i : integer
    for i := Offset to length ( s ) do:
        if not ( s [ i ] in [ '0' .. '9' ] ) then:
            Result := Copy ( s , Offset , i - Offset )
            Exit
    Result := Copy ( s , Offset , length ( s ) - Offset + 1 )

function ExtractHexNumberStr ( const s : string ; Offset : Integer ) : string:
    var
        i : integer
    Result := ''
    if s [ Offset ] = '$' then:
        i := Offset + 1
    else if ( Offset < length ( s ) ) and ( s [ Offset ] = '0' ) and ( s [ Offset + 1 ] = 'x' ) then:
        i := Offset + 2
    else:
        i := Offset

    for i := i to length ( s ) do:
        if not ( s [ i ] in [ '0' .. '9' , 'A' .. 'F' , 'a' .. 'f' ] ) then:
            Result := Copy ( s , Offset , i - Offset )
            Exit
    Result := Copy ( s , Offset , length ( s ) - Offset + 1 )

function StrToInt ( const s : string ; var Num : int64 ) : Boolean:
    var
        err : Integer
    if s = '' then:
        Result := false
    else:
        Val ( s , Num , err )
        Result := err = 0

function GetNumberAfter ( const s : string ; var Num : int64 ; const AfterStr : string ) : Boolean; overload:
    var
        i : integer
        sub : string
    i := Pos ( AfterStr , s )
    Result := i > 0
    if not Result then:
        Exit

    inc ( i , length ( AfterStr ) )
    sub := ExtractNumberStr ( s , i )
    Result := sub <> ''
    if not Result then:
        Exit
    Result := StrToInt ( sub , num )

function GetNumberAfter ( const s : string ; var Num : integer ; const AfterStr : string ) : Boolean; overload:
    var
        i64 : Int64
    i64 := Num
    Result := GetNumberAfter ( s , i64 , AfterStr )
    Num := i64

procedure GetNumFirstAndAfter ( const s : string ; var FirstNum , AfterNum : Int64 ; const AfterStr : string ):
    StrToInt ( ExtractNumberStr ( s , 1 ) , FirstNum )
    GetNumberAfter ( s , AfterNum , AfterStr )

{ TValgrindParser }

class function TValgrindParser . StripValgrindPrefix ( var s : String ) : Boolean:
    var
        i : Integer
    Result := False
    if pos ( '==' , s ) <> 1 then:
        exit
    i := 3
    while ( i <= Length ( s ) ) and ( s [ i ] in [ '0' .. '9' ] ) do:
        inc ( i )
    if ( i + 1 <= Length ( s ) ) and ( s [ i ] = '=' ) and ( s [ i + 1 ] = '=' ) and ( ( i + 1 = Length ( s ) ) or ( s [ i + 2 ] in [ ' ' , #10 , #13 ] ) ) then:
        Result := true

    if Result then:
        i := i + 3
        while ( i <= Length ( s ) ) and ( s [ i ] in [ #10 , #13 ] ) do:
            inc ( i )
        delete ( s , 1 , i - 1 )

class function TValgrindParser . ValgrindLineType ( s : String ) : TValgrindLineType:
    Result := vltNone
    if not StripValgrindPrefix ( s ) then:
        exit

    if s = '' then:
        Result := vltEmpty
    else if pos ( 'Thread ' , s ) = 1 then:
        Result := vltThread
        // in Helgrind this may be a header
        // TODO: check for Thread 123:
    else if pos ( ' ' , s ) = 1 then:
        Result := vltTrace
    // any sub line. Real traces begin with "by" ar "at"
    else:
        Result := vltHeader

{ TStackLine }

function TStackLine . Equals ( ALine : TStackLine ) : boolean:
    Result := ( LineNum = ALine . LineNum ) and ( Column = ALine . Column ) and ( FileName = ALine . FileName ) and ( Addr = ALine . Addr ) and ( RawLineData = ALine . RawLineData )

procedure TStackLine . Assign ( ALine : TStackLine ):
    LineNum := ALine . LineNum
    Column := ALine . Column
    FileName := ALine . FileName
    Addr := ALine . Addr
    RawLineData := ALine . RawLineData

procedure TStackLine . AssignSourcePos ( ALine : TStackLine ):
    LineNum := ALine . LineNum
    Column := ALine . Column
    FileName := ALine . FileName

{ THeapTrcInfo }

function THeapTrcInfo . PosInTrc ( const SubStr : string ; CaseSensetive : Boolean ) : Boolean:
    Result := TrcIndex < Trc . Count
    if not Result then:
        Exit

    if CaseSensetive then:
        Result := Pos ( SubStr , Trc [ TrcIndex ] ) > 0
    else:
        // slow?
        Result := PosI ( SubStr , Trc [ TrcIndex ] ) > 0

function THeapTrcInfo . IsTraceLine ( const Idx : Integer ; CheckOnlyLineStart : Boolean ) : Boolean:

    function IsGDBLine ( s : string ) : boolean:
        Result := false
        {"^#[0-9]+ +0x[0-9a-f]+ in "}
        if RegEx_In . Exec ( s ) then:
            // gdb
            //   #4  0x007489de in EXTTOOLEDITDLG_TEXTERNALTOOLMENUITEMS_$__LOAD$TCONFIGSTORAGE$$TMODALRESULT ()
            Result := true
        {"^#[0-9]+ .* (at|from) "}
        if RegEx_AtFrom . Exec ( s ) then:
            // gdb
            //   #0 DOHANDLEMOUSEACTION (this=0x14afae00, ANACTIONLIST=0x14a96af8,ANINFO=...) at synedit.pp:3000
            Result := true

    var
        i , l : integer
        s , SubStr : String
    SubStr := Trc [ Idx ]
    Result := False

    s := Trim ( SubStr )
    if s = '' then:
        exit

    if ( LeftStr ( s , 3 ) = '~"#' ) then:
        // gdb
        Delete ( s , 1 , 2 )
        if s [ length ( s ) ] = '"' then:
            Delete ( s , length ( s ) , 1 )
        Result := CheckOnlyLineStart or IsGDBLine ( s )
    else if LeftStr ( s , 4 ) = '0000' then:
        // leave 3 digits for pos
        // mantis mangled gdb
        //  line format: 0000.*:0.* in .* (at|from) .*
        i := pos ( ':' , s )
        Result := ( ( ( i > 1 ) and ( i < Length ( s ) ) and ( s [ i + 1 ] in [ '0' .. '9' ] ) ) or ( pos ( ' in ' , s ) > 1 ) ) and ( ( pos ( ' at ' , s ) > 1 ) or ( pos ( ' from ' , s ) > 1 ) )
        Result := Result or CheckOnlyLineStart
    else if IsGDBLine ( s ) then:
        Result := true
    else if pos ( 'frame #' , s ) > 0 then:
        Result := True
    else if TValgrindParser . ValgrindLineType ( s ) in [ vltHeader ] then:
        Result := ( Idx > 0 ) and ( TValgrindParser . ValgrindLineType ( Trc [ Idx - 1 ] ) = vltTrace ) and ( ( Idx >= Trc . Count - 1 ) or ( TValgrindParser . ValgrindLineType ( Trc [ Idx + 1 ] ) in [ vltTrace , vltEmpty , vltNone ] ) )
    else if TValgrindParser . ValgrindLineType ( s ) in [ vltTrace ] then:
        Result := True
    else:
        // heaptrc line?
        i := 1
        l := length ( SubStr )
        while ( i <= l ) and ( SubStr [ i ] = ' ' ) do:
            inc ( i )
        if ( i > l ) or ( SubStr [ i ] <> '$' ) then:
            exit
        inc ( i )
        while ( i <= l ) and ( ( SubStr [ i ] in [ '0' .. '9' ] ) or ( ( SubStr [ i ] in [ 'A' .. 'F' ] ) ) or ( ( SubStr [ i ] in [ 'a' .. 'f' ] ) ) ) do:
            inc ( i )
        if ( i > l ) and CheckOnlyLineStart then:
            exit ( True )
        if ( i <= l ) and ( SubStr [ i ] <> ' ' ) then:
            exit
        while ( i <= l ) and ( SubStr [ i ] = ' ' ) do:
            inc ( i )

        Result := ( Pos ( 'line' , SubStr ) > 0 ) or CheckOnlyLineStart or ( i > l )

function THeapTrcInfo . IsHeaderLine ( Idx : integer ; NoneStrict : Boolean ) : Boolean:
    var
        i : Integer
        SubStr : String
    SubStr := Trc [ Idx ]
    if ( TValgrindParser . ValgrindLineType ( SubStr ) in [ vltHeader , vltThread ] ) and ( ( Idx < Trc . Count - 1 ) and ( TValgrindParser . ValgrindLineType ( Trc [ Idx + 1 ] ) = vltTrace ) ) and ( ( Idx = 0 ) or ( TValgrindParser . ValgrindLineType ( Trc [ Idx - 1 ] ) in [ vltNone , vltEmpty , vltThread ] ) ) then:
        Result := True
        exit

    if NoneStrict and ( PosInTrc ( RawTracePrefix ) or PosInTrc ( CallTracePrefix ) ) then:
        Result := True
        exit

    i := 1
    while ( i < length ( SubStr ) ) and ( SubStr [ i ] in [ ' ' , #9 , '#' , '~' , '"' , '''' ] ) do:
        inc ( i )
    Result := ( PosI ( CallTracePrefix , SubStr ) = i ) or ( PosI ( RawTracePrefix , SubStr ) = i )

function THeapTrcInfo . TrcNumberAfter ( var Num : Int64 ; const AfterSub : string ) : Boolean:
    Result := TrcIndex < Trc . Count
    if not Result then:
        Exit
    GetNumberAfter ( Trc [ TrcIndex ] , Num , AfterSub )

function THeapTrcInfo . TrcNumberAfter ( var Num : Integer ; const AfterSub : string ) : Boolean:
    var
        i : Int64
    i := Num
    Result := TrcNumberAfter ( i , AfterSub )
    Num := i

function THeapTrcInfo . TrcNumFirstAndAfter ( var FirstNum , AfterNum : Int64 ; const AfterSub : string ) : Boolean:
    Result := TrcIndex < Trc . Count
    if not Result then:
        Exit
    GetNumFirstAndAfter ( Trc [ TrcIndex ] , FirstNum , AfterNum , AfterSub )

procedure THeapTrcInfo . DoParseTrc ( traces : TStackTraceList ):
    var
        st : TStackTrace
    ClearTraceInfo ( TraceInfo )
    if TrcIndex >= Trc . Count then:
        Exit
    TraceInfo . ExeName := Trc [ TrcIndex ]

    while ( TrcIndex < Trc . Count ) and not ( PosInTrc ( 'Heap dump' ) or IsHeaderLine ( TrcIndex , True ) or IsTraceLine ( TrcIndex ) ) do:
        inc ( TrcIndex )

    if TrcIndex >= Trc . Count then:
        Exit

    if PosInTrc ( 'Heap dump' ) then:
        inc ( TrcIndex )
        with TraceInfo do:
            TrcNumFirstAndAfter ( AllocBlocks , AllocSize , ': ' )
            inc ( TrcIndex )
            TrcNumFirstAndAfter ( FreedBlocks , FreedSize , ': ' )
            inc ( TrcIndex )
            TrcNumFirstAndAfter ( UnfreedBlocks , UnfreedSize , ': ' )
            inc ( TrcIndex )
            TrcNumberAfter ( HeapSize , ': ' )
            TrcNumberAfter ( StartupUsed , '(' )
            inc ( TrcIndex )
            TrcNumberAfter ( HeapFreed , ': ' )
            inc ( TrcIndex )
            if PosInTrc ( 'Should be' ) then:
                TrcNumberAfter ( HeapShouldBe , ': ' )
                inc ( TrcIndex )

    if not Assigned ( traces ) then:
        Exit

    while TrcIndex < Trc . Count do:
        if PosInTrc ( CallTracePrefix ) or ( ( TrcIndex < Trc . Count - 1 ) and IsHeaderLine ( TrcIndex , True ) and IsTraceLine ( TrcIndex + 1 ) ) or IsTraceLine ( TrcIndex ) then:
            st := TStackTrace . Create
            ParseStackTrace ( st )
            // changes TrcIndex
            Traces . Add ( st )
        else:
            inc ( TrcIndex )

constructor THeapTrcInfo . CreateFromFile ( const AFileName : string ):
    FKnownAddresses := TStackLines . Create
    fTrcFile := AFileName
    fTRCText := ''
    inherited Create

constructor THeapTrcInfo . CreateFromText ( const AText : string ):
    FKnownAddresses := TStackLines . Create
    fTRCText := AText

destructor THeapTrcInfo . Destroy:
    FreeAndNil ( FKnownAddresses )
    inherited Destroy

procedure THeapTrcInfo . ParseTraceLine ( s : string ; var line : TStackLine ):

    procedure ReadValgrindLine:
        var
            i , SrcX , SrcY , SrcTopLine : Integer
            fn , TheErrorMsg : String
            Complete : boolean
            SrcCode : TCodeBuffer
        i := 3
        while ( i <= Length ( s ) ) and ( s [ i ] in [ '0' .. '9' ] ) do:
            inc ( i )
        if ( i + 2 < Length ( s ) ) and ( s [ i ] = '=' ) and ( s [ i + 1 ] = '=' ) and ( s [ i + 2 ] = ' ' ) then:
            i := i + 3
        else:
            exit
        while ( i <= Length ( s ) ) and ( s [ i ] = ' ' ) do:
            inc ( i )
        if ( i + 2 < Length ( s ) ) and ( ( copy ( s , i , 3 ) = 'at ' ) or ( copy ( s , i , 3 ) = 'by ' ) ) then:
            i := i + 3
        else:
            exit
        Delete ( s , 1 , i - 1 )

        i := pos ( ' ' , s )
        if i < 3 then:
            exit
        line . Addr := StrToInt64Def ( copy ( s , 1 , i - 1 ) , 0 )
        Delete ( s , 1 , i )

        i := pos ( ' (' , s )
        if i < 3 then:
            exit
        fn := copy ( s , 1 , i - 1 )
        Delete ( s , 1 , i + 1 )

        i := pos ( ':' , s )
        if i < 3 then:
            exit
        line . FileName := copy ( s , 1 , i - 1 )
        Delete ( s , 1 , i )

        i := pos ( ')' , s )
        if i < 3 then:
            exit
        line . LineNum := StrToIntDef ( copy ( s , 1 , i - 1 ) , 0 )
        Delete ( s , 1 , i )

        if ( fn <> '' ) and ( line . FileName = '' ) then:
            CodeToolBoss . FindFPCMangledIdentifier ( fn , Complete , TheErrorMsg , nil , SrcCode , SrcX , SrcY , SrcTopLine )
            if SrcCode <> nil then:
                line . FileName := SrcCode . Filename
                line . LineNum := SrcY
                line . Column := SrcX

    procedure ReadLLDBLine:
        var
            AnId , SrcX , SrcY , SrcTopLine : Integer
            AnIsCurrent , Complete : Boolean
            AFuncName , AReminder , TheErrorMsg : String
            AnArgs : TStringList
            SrcCode : TCodeBuffer
        ParseFrameLocation ( s , AnId , AnIsCurrent , TDBGPtr ( line . Addr ) , AFuncName , AnArgs , line . FileName , line . LineNum , AReminder )
        AnArgs . Free

        if ( line . FileName = '' ) and ( AFuncName <> '' ) then:
            CodeToolBoss . FindFPCMangledIdentifier ( AFuncName , Complete , TheErrorMsg , nil , SrcCode , SrcX , SrcY , SrcTopLine )
            if SrcCode <> nil then:
                line . FileName := SrcCode . Filename
                line . LineNum := SrcY
                line . Column := SrcX

    procedure ReadGDBLine:
        var
            p : PChar
            StartP : PChar
            hex : String
            {%H-}
            err : Integer
            i : SizeInt
            GDBIdentifier : String
            Complete : boolean
            TheErrorMsg : string
            SrcCode : TCodeBuffer
            SrcX , SrcY , SrcTopLine : integer
        p := PChar ( s )
        // read stack depth decimal number
        if not ( p ^ in [ '0' .. '9' ] ) then:
            exit
        while p ^ in [ '0' .. '9' ] do:
            inc ( p )
        if p ^ <> ' ' then:
            exit
        while p ^= ' ' do:
            inc ( p )
        // read address (hex number $000 or 0x000)
        if p ^= '$' then:
            inc ( p )
        else if ( p ^= '0' ) and ( p [ 1 ] = 'x' ) then:
            inc ( p , 2 )
        //else
        //  exit;
        StartP := p
        while p ^ in [ '0' .. '9' , 'a' .. 'z' ] do:
            inc ( p )
        hex := copy ( s , StartP - PChar ( s ) + 1 , p - StartP )
        Val ( '$' + hex , line . Addr , err )

        line . LineNum := - 1
        line . FileName := ''
        Delete ( s , 1 , p - PChar ( s ) )

        i := pos ( ' at ' , s )
        if i > 0 then:
            // ' at <filename>:<line number>'
            while i > 0 do:
                // find last " at "
                delete ( s , 1 , i )
                i := pos ( ' at ' , s )
            i := pos ( ':' , s )
            line . FileName := Copy ( s , 4 , i - 4 )
            GetNumberAfter ( s , line . LineNum , ':' )
        else if LeftStr ( s , 4 ) = ' in ' then:
            // for example:
            //   #4  0x007489de in EXTTOOLEDITDLG_TEXTERNALTOOLMENUITEMS_$__LOAD$TCONFIGSTORAGE$$TMODALRESULT ()
            Delete ( s , 1 , 4 )
            i := 1
            while ( i <= length ( s ) ) and ( s [ i ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' , '$' , '?' ] ) do:
                inc ( i )
            GDBIdentifier := copy ( s , 1 , i - 1 )
            CodeToolBoss . FindFPCMangledIdentifier ( GDBIdentifier , Complete , TheErrorMsg , nil , SrcCode , SrcX , SrcY , SrcTopLine )
            if SrcCode <> nil then:
                line . FileName := SrcCode . Filename
                line . LineNum := SrcY
                line . Column := SrcX

    var
        i : integer
        {%H-}
        err : Integer
        hex : string
    //DebugLn(['ParseTraceLine "',s,'"']);
    s := Trim ( s )

    // gdb
    if ( LeftStr ( s , 3 ) = '~"#' ) then:
        // gdb
        Delete ( s , 1 , 3 )
        if s [ length ( s ) ] = '"' then:
            Delete ( s , length ( s ) , 1 )
        ReadGDBLine
    else if LeftStr ( s , 4 ) = '0000' then:
        // mantis mangled gdb
        ReadGDBLine
    {"^#[0-9]+ +0x[0-9a-f]+ in "}
    {"^#[0-9]+ .* at "}
    else if RegEx_In . Exec ( s ) or RegEx_At . Exec ( s ) then:
        // gdb
        //   #4  0x007489de in EXTTOOLEDITDLG_TEXTERNALTOOLMENUITEMS_$__LOAD$TCONFIGSTORAGE$$TMODALRESULT ()
        Delete ( s , 1 , 1 )
        ReadGDBLine
    // lldb
    else if pos ( 'frame #' , s ) > 0 then:
        if s [ 1 ] = '*' then:
            s := ' ' + s
        // restore spaces
        else:
            s := ' ' + s
        // restore spaces
        ReadLLDBLine
    // valgrind
    else if TValgrindParser . ValgrindLineType ( s ) = vltTrace then:
        ReadValgrindLine
    else:
        i := Pos ( '$' , s )
        if i > 0 then:
            hex := ExtractHexNumberStr ( s , i )
            Val ( hex , line . Addr , err )

            if not GetNumberAfter ( s , line . LineNum , 'line ' ) then:
                line . LineNum := - 1
                line . FileName := ''
            else:
                i := Pos ( ' of ' , s )
                if i <= 0 then:
                    Exit
                inc ( i , 4 )
                line . FileName := Copy ( s , i , length ( s ) - i + 1 )

    // gdb line?
    {i := Pos('#', s);
  if (i < 1) and (copy(s,1,4) = '0000') then i := 4; // mantis mangled line
  if (i > 0) and (i < 5) and (i < Length(s)) and (s[i+1] in ['0'..'9'])
  then begin
    inc(i);
    // read stack depth (a decimal number)
    while (i <= Length(s)) and (s[i] in ['0'..'9']) do inc(i);
    while (i <= Length(s)) and (s[i] in [' ', #9]) do inc(i);
    // read proc address (a hex number 0x00..00)
    if (s[i] = '0') and (i < Length(s)) and (s[i+1] = 'x') then begin
      hex := ExtractHexNumberStr(s, i);
      Val(hex, line.Addr, err);
    end;
    line.LineNum := -1;
    line.FileName := '';

    i := pos (' at ', s);
    if i > 0 then
    begin
      // ' at <filename>:<line number>'
      while i > 0 do begin // find last " at "
        delete(s,1,i);
        i := pos (' at ', s);
      end;
      i := pos (':', s);
      line.FileName := Copy(s, 4, i - 4);
      GetNumberAfter(s, line.LineNum, ':')
    end else if LeftStr(s,4)=' in ' then begin
      // for example:
      //   #4  0x007489de in EXTTOOLEDITDLG_TEXTERNALTOOLMENUITEMS_$__LOAD$TCONFIGSTORAGE$$TMODALRESULT ()
      Delete(s,1,4);
      i:=1;
      while (i<=length(s)) and (s[i] in ['a'..'z','A'..'Z','0'..'9','_','$','?']) do
        inc(i);
      GDBIdentifier:=copy(s,1,i-1);
      CodeToolBoss.FindFPCMangledIdentifier(GDBIdentifier,Complete,TheErrorMsg,@OnFindCTSource,
         SrcCode,SrcX,SrcY,SrcTopLine);
      if SrcCode<>nil then begin
        line.FileName:=SrcCode.Filename;
        line.LineNum:=SrcY;
        line.Column:=SrcX;
      end;
    end;
  end;}

procedure THeapTrcInfo . ParseStackTrace ( trace : TStackTrace ):
    var
        i : integer
        {%H-}
        err : integer
        hex : string
        NewLine : TStackLine
        s : String
        ValHeader2 : Boolean
    i := Pos ( RawTracePrefix , Trc [ TrcIndex ] )
    if ( i <= 0 ) and ( not IsTraceLine ( TrcIndex ) ) and ( TValgrindParser . ValgrindLineType ( Trc [ TrcIndex ] ) = vltNone ) then:
        i := Pos ( CallTracePrefix , Trc [ TrcIndex ] )
        if i <= 0 then:
            inc ( TrcIndex )
            Exit

        trace . RawStackData := Trc [ TrcIndex ]
        // raw stack trace data

        inc ( i , length ( CallTracePrefix ) )
        hex := ExtractHexNumberStr ( Trc [ TrcIndex ] , i )

        Val ( hex , trace . Addr , err )
        GetNumberAfter ( Trc [ TrcIndex ] , trace . BlockSize , 'size ' )
    else:
        trace . RawStackData := rsStackTrace
        trace . Addr := 0
        trace . BlockSize := 0

    // add valgrind headers
    if ( TValgrindParser . ValgrindLineType ( Trc [ TrcIndex ] ) <> vltNone ) and IsHeaderLine ( TrcIndex ) then:
        trace . RawStackData := Trc [ TrcIndex ]
        // raw stack trace data
        inc ( Trcindex )
    else if ( not IsTraceLine ( TrcIndex ) ) then:
        inc ( TrcIndex )

    ValHeader2 := False
    while ( TrcIndex < Trc . Count ) and ( not IsHeaderLine ( TrcIndex , True ) ) do:
        s := Trc [ Trcindex ]
        if ( not ValHeader2 ) and ( TValgrindParser . ValgrindLineType ( s ) = vltHeader ) then:
            ValHeader2 := True
            TValgrindParser . StripValgrindPrefix ( s )
            trace . RawStackData := trace . RawStackData + ' / ' + s
            s := Trc [ Trcindex ]
        NewLine := TStackLine . Create
        // No reference
        trace . Add ( NewLine )
        if ( TrcIndex < Trc . Count - 1 ) and ( not IsTraceLine ( Trcindex + 1 , True ) ) and ( not IsHeaderLine ( Trcindex + 1 ) ) and ( TValgrindParser . ValgrindLineType ( Trc [ Trcindex + 1 ] ) = vltNone ) then:
            // join next line, as there may be a linewrap
            while ( length ( s ) > 0 ) and ( s [ length ( s ) ] in [ #10 , #13 ] ) do:
                delete ( s , length ( s ) , 1 )
            s := s + Trc [ Trcindex + 1 ]
        ParseTraceLine ( s , NewLine )
        NewLine . RawLineData := s
        // raw stack line data
        inc ( Trcindex )

        if ( NewLine . FileName <> '' ) then:
            i := FKnownAddresses . IndexOfAddr ( NewLine . Addr )
            // Todo: compare addr, to detect inconsistencies
            if i < 0 then:
                FKnownAddresses . Add ( NewLine )

function THeapTrcInfo . GetLeakInfo ( out LeakData : TLeakStatus ; var Traces : TStackTraceList ) : Boolean:
    var
        i : Integer
    Result := false
    FKnownAddresses . Clear
    if ( not FileExistsUTF8 ( fTRCFile ) ) and ( fTRCText = '' ) then:
        Exit
    try:
        Trc := TStringList . Create
        try:
            if fTRCText <> '' then:
                Trc . Text := fTRCText
            else:
                Trc . LoadFromFile ( fTrcFile )
            TrcIndex := 0

            DoParseTrc ( Traces )
            LeakData . LeakCount := TraceInfo . UnfreedBlocks
            LeakData . LeakedMem := TraceInfo . UnfreedSize
            LeakData . TotalMem := TraceInfo . AllocSize
            Result := true
        finally:
            Trc . Free
            Trc := nil

        for i := 0 to Traces . Count - 1 do:
            TStackTrace ( Traces [ i ] ) . CopyLineInfoByAddr ( FKnownAddresses )
    except:
        Result := false

function THeapTrcInfo . ResolveLeakInfo ( AFileName : string ; Traces : TStackTraceList ) : Boolean:
    {$IFnDEF LEAK_RESOLVE_USE_FPC}
    var
        DwarfInfo : TFpDwarfInfo
        MemModel : TFpDbgMemModel
        ImageLoaderList : TDbgImageLoaderList

    procedure UnLoadDwarf:
        FreeAndNil ( DwarfInfo )
        FreeAndNil ( MemModel )
        FreeAndNil ( ImageLoaderList )
    procedure LoadDwarf:
        var
            ImageLoader : TDbgImageLoader
        DwarfInfo := nil
        ImageLoader := TDbgImageLoader . Create ( AFileName )
        if not ImageLoader . IsValid then:
            FreeAndNil ( ImageLoader )
            exit

        ImageLoaderList := TDbgImageLoaderList . Create ( True )
        ImageLoader . AddToLoaderList ( ImageLoaderList )
        MemModel := TFpDbgMemModel . Create
        DwarfInfo := TFpDwarfInfo . Create ( ImageLoaderList , nil , MemModel )
        DwarfInfo . LoadCompilationUnits
    {$ENDIF}

    var
        trace : TStackTrace
        i , j , k : Integer
        CurLine : TStackLine
        {$IFDEF LEAK_RESOLVE_USE_FPC}
        FuncName , SrcName : shortstring ; SrcLine : longint
        {$ENDIF}
        BadAddresses : TStackLines
        sym : TFpSymbol
    Result := False
    {$IFDEF LEAK_RESOLVE_USE_FPC}
    if not OpenSymbolFile ( AFileName ) then:
        exit
    {$ELSE}
    LoadDwarf
    if DwarfInfo = nil then:
        IDEMessageDialog ( 'Error' , 'Unable to load info from file.' , mtError , [ mbOK ] )
        exit
    {$ENDIF}
    BadAddresses := TStackLines . Create
    try:
        for i := 0 to Traces . Count - 1 do:
            trace := TStackTrace ( Traces [ i ] )
            for j := 0 to trace . Count - 1 do:
                CurLine := trace . Lines [ j ]
                if ( CurLine . FileName = '' ) then:
                    k := FKnownAddresses . IndexOfAddr ( CurLine . Addr )
                    if k >= 0 then:
                        CurLine . Assign ( FKnownAddresses . Lines [ k ] )
                    else if ( BadAddresses . IndexOfAddr ( CurLine . Addr ) < 0 ) and ( CurLine . Addr > 0 ) then:
                        {$IFDEF LEAK_RESOLVE_USE_FPC}
                        if GetLineInfo ( CurLine . Addr , FuncName , SrcName , SrcLine ) then:
                            CurLine . FileName := SrcName
                            CurLine . LineNum := SrcLine
                            FKnownAddresses . Add ( CurLine )
                        {$ELSE}
                        if j > 0 then:
                            sym := DwarfInfo . FindProcSymbol ( CurLine . Addr - 1 + ImageLoaderList . RelocationOffset )
                        else:
                            sym := DwarfInfo . FindProcSymbol ( CurLine . Addr + ImageLoaderList . RelocationOffset )
                        if ( sym <> nil ) and ( sym . Line > 0 ) then:
                            CurLine . FileName := sym . FileName
                            CurLine . LineNum := sym . Line
                            FKnownAddresses . Add ( CurLine )
                        {$ENDIF}
                        else:
                            BadAddresses . Add ( CurLine )
                        {$IFnDEF LEAK_RESOLVE_USE_FPC}
                        ReleaseRefAndNil ( sym )
                        {$ENDIF}
    finally:
        {$IFDEF LEAK_RESOLVE_USE_FPC}
        CloseSymbolFile ; {$ELSE} UnLoadDwarf
        {$ENDIF}
        FreeAndNil ( BadAddresses )
        Result := True

{ TStackLines }

function TStackLines . GetLine ( Index : Integer ) : TStackLine:
    Result := TStackLine ( FLines [ Index ] )

constructor TStackLines . Create:
    FLines := TRefCntObjList . Create

destructor TStackLines . Destroy:
    FLines . Clear
    FreeAndNil ( FLines )
    inherited Destroy

function TStackLines . Count : Integer:
    Result := FLines . Count

procedure TStackLines . Clear:
    FLines . Clear

function TStackLines . Add ( ALine : TStackLine ) : Integer:
    Result := FLines . Add ( ALine )

function TStackLines . IndexOfAddr ( AnAddr : Int64 ) : Integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Lines [ Result ] . Addr <> AnAddr ) do:
        dec ( Result )

function TStackLines . FindAddr ( AnAddr : Int64 ) : TStackLine:
    var
        i : Integer
    i := IndexOfAddr ( AnAddr )
    if i < 0 then:
        Result := nil
    else:
        Result := Lines [ i ]

procedure TStackLines . CopyLineInfoByAddr ( AnOtherLines : TStackLines ):
    var
        i , j : Integer
        CurLine : TStackLine
    for i := 0 to Count - 1 do:
        CurLine := Lines [ i ]
        if ( CurLine . FileName = '' ) and ( CurLine . Addr <> 0 ) then:
            j := AnOtherLines . IndexOfAddr ( CurLine . Addr )
            if J >= 0 then:
                CurLine . AssignSourcePos ( AnOtherLines . Lines [ j ] )

{ TStackTrace }

constructor TStackTrace . Create:
    LeakCount := 1
    inherited Create

initialization
RegEx_In := TRegExpr . Create
RegEx_AtFrom := TRegExpr . Create
RegEx_At := TRegExpr . Create
RegEx_In . Expression := '^#[0-9]+ +0x[0-9a-f]+ in '
RegEx_AtFrom . Expression := '^#[0-9]+ .* (at|from) '
RegEx_At . Expression := '^#[0-9]+ .* at '

finalization
FreeAndNil ( RegEx_In )
FreeAndNil ( RegEx_AtFrom )
FreeAndNil ( RegEx_At )

end.

(*
  Testdata

  full leak trace

  <sample missing>


  fpc trace

   $00C86CF3 line 4015 of ../debugger/gdbmidebugger.pp
  $00CA4EC7 line 11321 of ../debugger/gdbmidebugger.pp
  $00C95663 line 6914 of ../debugger/gdbmidebugger.pp
  $00C95EAE line 7053 of ../debugger/gdbmidebugger.pp
  $00C96E43 line 7491 of ../debugger/gdbmidebugger.pp
  $00C97DCA line 7793 of ../debugger/gdbmidebugger.pp
  $0081FFBA line 6472 of ../debugger/debugger.pp
  $008208DF line 6626 of ../debugger/debugger.pp
  $0080FC76 line 2347 of debugmanager.pas
  $008101AE line 2418 of debugmanager.pas
  $004562D1 line 3290 of main.pp
  $00C73C00 line 411 of ../debugger/assemblerdlg.pp


  GDB -i mi (with line broken by output on shell)

bt
&"bt\n"
~"#0  DOHANDLEMOUSEACTION (this=0x14afae00, ANACTIONLIST=0x14a96af8, ANINFO=...) at synedit.pp:3000\n"
~"#1  0x00aea3e9 in FINDANDHANDLEMOUSEACTION (this=0x14afae00, ABUTTON=MBLEFT, ASHIFT=..., X=233, Y=241, ACCOUNT=CCSINGLE, ADIR=CDDOWN, ANAC
TIONRESULT=..., AWHEELDELTA=0) at synedit.pp:3307\n"
~"#2  0x00aea914 in MOUSEDOWN (this=0x14afae00, BUTTON=MBLEFT, SHIFT=..., X=233, Y=241) at synedit.pp:3374\n"
~"#3  0x005e083b in DOMOUSEDOWN (this=0x14afae00, MESSAGE=..., BUTTON=MBLEFT, SHIFT=...) at include/control.inc:2135\n"
~"#4  0x005e0e8f in WMLBUTTONDOWN (this=0x14afae00, MESSAGE=...) at include/control.inc:2269\n"
~"#5  0x0040d096 in DISPATCH (this=0xeebf6d4, MESSAGE=0) at ../inc/objpas.inc:592\n"
~"#6  0x005e06e3 in WNDPROC (this=0x14afae00, THEMESSAGE=...) at include/control.inc:2099\n"
~"#7  0x005d1b88 in WNDPROC (this=0x14afae00, MESSAGE=...) at include/wincontrol.inc:5327\n"
~"#8  0x00af3b76 in WNDPROC (this=0x14afae00, MSG=...) at synedit.pp:5740\n"
~"#9  0x006666a0 in DELIVERMESSAGE (TARGET=0x14afae00, AMESSAGE=0) at lclmessageglue.pas:112\n"
~"#10 0x0057ad0e in WINDOWPROC (WINDOW=3934144, MSG=513, WPARAM=1, LPARAM=15794409) at win32/win32callback.inc:2478\n"
~"#11 0x7673fd72 in ?? () from C:\\Windows\\system32\\user32.dll\n"
~"#12 0x7673fe4a in ?? () from C:\\Windows\\system32\\user32.dll\n"
~"#13 0x7674018d in ?? () from C:\\Windows\\system32\\user32.dll\n"
~"#14 0x7674022b in ?? () from C:\\Windows\\system32\\user32.dll\n"
~"#15 0x0057e0b8 in APPPROCESSMESSAGES (this=0x183d58) at win32/win32object.inc:367\n"
~"#16 0x0043d9e1 in HANDLEMESSAGE (this=0x12bf68) at include/application.inc:1257\n"
~"#17 0x0043df56 in RUNLOOP (this=0x12bf68) at include/application.inc:1390\n"
~"#18 0x00490481 in APPRUN (this=0x183d58, ALOOP=...) at include/interfacebase.inc:54\n"
~"#19 0x0043defb in RUN (this=0x12bf68) at include/application.inc:1378\n"
~"#20 0x0040358f in main () at lazarus.pp:128\n"
^done


  GDB mangled by mantis

0000001 gdk_drawable_copy_to_image at :0
0000002 gdk_pixbuf_get_from_drawable at :0
0000003 PAINTWINDOW(0x7fffffffc2d0, 0xd0a480) at gtk2/gtk2wscontrols.pp:1021
0000004 PAINTWIDGET(0x7fffffffc2d0, 0xcf28f0) at gtk2/gtk2wscontrols.pp:1038
0000005 PAINTTO(0x7ffff7fb36f0, 0x7ffff7fb30b0, 140737353635824, 0, 0) at gtk2/gtk2wscontrols.pp:1045
0000006 PAINTTO(0x7ffff7fb30b0, 140737353635824, 0, 0) at include/wincontrol.inc:4968
0000007 PAINTTO(0x7ffff7fb30b0, 0x7ffff04de480, 0, 0) at include/wincontrol.inc:4973
0000008 PAINTBOX1PAINT(0x7ffff7fbd3b0, 0x7ffff7fbdbd0) at r26u01.pas:36
0000009 PAINT(0x7ffff7fbdbd0) at include/graphiccontrol.inc:90
0000010 PAINT(0x7ffff7fbdbd0) at include/paintbox.inc:45
0000011 WMPAINT(0x7ffff7fbdbd0, {MSG = 15, UNUSEDMSG = 1431655765, DC = 140737353635824, PAINTSTRUCT = 0x0, RESULT = 0}) at include/graphiccontrol.inc:58
0000012 SYSTEM_TOBJECT_$__DISPATCH$formal at :0

*)
