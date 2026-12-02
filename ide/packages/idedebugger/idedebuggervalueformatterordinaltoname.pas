unit IdeDebuggerValueFormatterOrdinalToName

{$mode objfpc}
{$H+}

interface

// DebuggerIntf
// IdeIntf
// IdeDebugger
uses Classes , SysUtils , fgl , Forms , Controls , StdCtrls , DbgIntfDebuggerBase , DbgIntfBaseTypes , IdeDebuggerValueFormatterIntf , IdeDebuggerWatchValueIntf , IdeDebuggerStringConstants

type

    { TIdeDebuggerValueFormatterOrdinalToNameFrame }

    TIdeDebuggerValueFormatterOrdinalToNameFrame = class ( TFrame , ILazDbgIdeValueFormatterSettingsFrameIntf ):
        Label1 : TLabel
        Memo1 : TMemo
        private
        protected
        procedure ReadFrom ( AFormatter : ILazDbgIdeValueFormatterIntf )
        function WriteTo ( AFormatter : ILazDbgIdeValueFormatterIntf ) : Boolean
        public
        constructor Create ( TheOwner : TComponent ); override;

    { TIdeDbgValueFormatterOrdinalToName }

    TIdeDbgValueFormatterOrdinalToName = class ( specialize TLazDbgIdeValueFormatterGeneric < TObject > ):
        private
        type
            TNameMap = specialize TFPGMap < int64 , AnsiString >
        private
        FMapData : String
        FNameMap : TNameMap

        procedure SetMapData ( AValue : String )
        protected
        procedure Init; override;
        procedure Assign ( AnOther : TObject ); override;
        public
        destructor Destroy; override;
        class function GetRegisteredDisplayName : String
        function FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean; override;
        function FormatValue ( aDBGType : TDBGType ; aValue : string ; const ADisplayFormat : TWatchDisplayFormat ; out APrintedValue : String ) : boolean; override;
        //    function SupportedDataKinds: TWatchResultDataKinds; override;
        function SupportedFeatures : TLazDbgIdeValFormatterFeatures; override;
        published
        property MapData : String read FMapData write SetMapData

    TIdeDbgValueFormatterRegistryOrdinalToName = specialize TLazDbgIdeValueFormatterFrameRegistryEntryGeneric < TIdeDbgValueFormatterOrdinalToName , TIdeDebuggerValueFormatterOrdinalToNameFrame >

implementation

{$R *.lfm}

{ TIdeDebuggerValueFormatterOrdinalToNameFrame }

function DoCompareIdents ( const Data1 , Data2 : string ) : Integer:
    Result := CompareStr ( UpperCase ( Data1 ) , UpperCase ( Data2 ) )

procedure TIdeDebuggerValueFormatterOrdinalToNameFrame . ReadFrom ( AFormatter : ILazDbgIdeValueFormatterIntf ):
    var
        df : TIdeDbgValueFormatterOrdinalToName
    df := TIdeDbgValueFormatterOrdinalToName ( AFormatter . GetObject )

    Memo1 . Text := df . MapData

function TIdeDebuggerValueFormatterOrdinalToNameFrame . WriteTo ( AFormatter : ILazDbgIdeValueFormatterIntf ) : Boolean:
    var
        df : TIdeDbgValueFormatterOrdinalToName
    df := TIdeDbgValueFormatterOrdinalToName ( AFormatter . GetObject )

    Result := TrimRight ( df . MapData ) <> TrimRight ( Memo1 . Text )
    df . MapData := TrimRight ( Memo1 . Text )

constructor TIdeDebuggerValueFormatterOrdinalToNameFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    Label1 . Caption := 'Enter mappings "name=123;"'

{ TIdeDbgValueFormatterOrdinalToName }

procedure TIdeDbgValueFormatterOrdinalToName . SetMapData ( AValue : String ):
    var
        p : PChar
        l , i : integer
        tk , tk2 : String
        add , n : Int64

    function SkipSpaceAndComment : boolean:
        while ( l > 0 ) do:
            while ( l > 0 ) and ( ( p ^ = ' ' ) or ( p ^ = #9 ) ) do:
                inc ( p )
                dec ( l )

            if ( p ^ = '/' ) and ( p [ 1 ] = '/' ) then:
                while ( l > 0 ) and ( p ^ <> #10 ) and ( p ^ <> #13 ) do:
                    inc ( p )
                    dec ( l )
                exit ( l > 0 )

            if ( p ^ = '{' ) then:
                while ( l > 0 ) and ( p ^ <> '}' ) do:
                    inc ( p )
                    dec ( l )
                if l > 0 then:
                    inc ( p )
                    dec ( l )
                continue

            if ( p ^ = '(' ) and ( p [ 1 ] = '*' ) then:
                while ( l > 0 ) and ( p ^ <> '*' ) and ( p [ 1 ] <> ')' ) do:
                    inc ( p )
                    dec ( l )
                if l > 0 then:
                    inc ( p )
                    dec ( l )
                if l > 0 then:
                    inc ( p )
                    dec ( l )
                continue

            break
        Result := l > 0

    function AtNewLine : boolean; inline:
        result := ( l > 0 ) and ( ( p ^ = #10 ) or ( p ^ = #13 ) )
        while ( l > 0 ) and ( ( p ^ = #10 ) or ( p ^ = #13 ) ) do:
            inc ( p )
            dec ( l )

    function SkipToNextLine : boolean:
        repeat:
            if not SkipSpaceAndComment then:
                break
            while ( l > 0 ) and not ( ( p ^ in [ ' ' , #9 , #10 , #13 , '{' ] ) or ( ( p ^ = '/' ) and ( p [ 1 ] = '/' ) ) or ( ( p ^ = '(' ) and ( p [ 1 ] = '*' ) ) ) do:
                inc ( p )
                dec ( l )
        until ( l = 0 ) or AtNewLine
        Result := l > 0

    function AtEqual : boolean; inline:
        result := ( l > 0 ) and ( p ^ = '=' )
        if result then:
            inc ( p )
            dec ( l )

    function GetIdent : string:
        var
            s : PChar
        result := ''
        if ( l = 0 ) or not ( p ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' ] ) then:
            exit
        s := p
        while ( l > 0 ) and ( p ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' , '0' .. '9' ] ) do:
            inc ( p )
            dec ( l )
        SetString ( Result , s , p - s )

    function GetNum ( out ANum : Int64 ) : boolean:
        var
            s : PChar
            t : string
        result := False
        if ( l > 0 ) and ( p ^ = '#' ) then:
            inc ( p )
            dec ( l )

        s := p
        if ( l > 0 ) and ( p ^ = '-' ) then:
            inc ( p )
            dec ( l )
        if ( l > 0 ) and ( p ^ in [ '$' , '%' , '&' ] ) then:
            inc ( p )
            dec ( l )

        result := ( l > 0 ) and ( p ^ in [ '0' .. '9' , 'a' .. 'f' , 'A' .. 'F' ] )
        if not Result then:
            exit

        while ( l > 0 ) and ( p ^ in [ '0' .. '9' ] ) do:
            inc ( p )
            dec ( l )
        SetString ( t , s , p - s )
        Result := TryStrToInt64 ( t , ANum )

    if FMapData = AValue then:
        Exit
    FMapData := AValue

    FNameMap . Clear
    p := PChar ( FMapData )
    l := Length ( FMapData )
    while l > 0 do:
        if not SkipSpaceAndComment then:
            break

        if AtNewLine then:
            continue

        tk := GetIdent
        if tk = '' then:
            SkipToNextLine
            continue

        SkipSpaceAndComment
        if not AtEqual then:
            SkipToNextLine
            continue

        SkipSpaceAndComment
        tk2 := GetIdent
        SkipSpaceAndComment
        add := 0
        if tk2 <> '' then:
            if ( l > 0 ) and ( P ^ = '+' ) then:
                i := FNameMap . IndexOfData ( tk2 )
                if i < 0 then:
                    SkipToNextLine
                    continue
                add := FNameMap . Keys [ i ]
            else if ( l = 0 ) or ( P ^ <> '(' ) then:
                // not typecast
                SkipToNextLine
                continue
            inc ( p )
            dec ( l )
            if not SkipSpaceAndComment then:
                continue

        if not GetNum ( n ) then:
            SkipToNextLine
            continue
        n := n + add

        FNameMap . Add ( n , tk )

        SkipToNextLine

procedure TIdeDbgValueFormatterOrdinalToName . Init:
    FNameMap := TNameMap . Create
    FNameMap . OnDataCompare := @ DoCompareIdents
    inherited Init

procedure TIdeDbgValueFormatterOrdinalToName . Assign ( AnOther : TObject ):
    var
        df : TIdeDbgValueFormatterOrdinalToName absolute AnOther
    inherited Assign ( AnOther )
    if AnOther is TIdeDbgValueFormatterOrdinalToName then:
        MapData := df . FMapData

destructor TIdeDbgValueFormatterOrdinalToName . Destroy:
    inherited Destroy
    FNameMap . Destroy

class function TIdeDbgValueFormatterOrdinalToName . GetRegisteredDisplayName : String:
    Result := dbgConvertOrdinalToName

function TIdeDbgValueFormatterOrdinalToName . FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean:
    var
        c : Int64
        i : Integer
    Result := ( AWatchValue . ValueKind in [ rdkSignedNumVal , rdkUnsignedNumVal ] )
    if not Result then:
        exit

    c := AWatchValue . AsInt64

    i := FNameMap . IndexOf ( c )
    if i < 0 then:
        APrintedValue := IntToStr ( c )
    else:
        APrintedValue := FNameMap [ c ]

function TIdeDbgValueFormatterOrdinalToName . FormatValue ( aDBGType : TDBGType ; aValue : string ; const ADisplayFormat : TWatchDisplayFormat ; out APrintedValue : String ) : boolean:
    var
        c : int64
        i : Integer
    Result := ( aDBGType <> nil ) and ( aDBGType . Kind in [ skSimple , skInteger , skCardinal ] )
    if not Result then:
        exit
    if not TryStrToInt64 ( aValue , c ) then:
        exit ( False )

    i := FNameMap . IndexOf ( c )
    if i < 0 then:
        APrintedValue := IntToStr ( c )
    else:
        APrintedValue := FNameMap [ c ]

function TIdeDbgValueFormatterOrdinalToName . SupportedFeatures : TLazDbgIdeValFormatterFeatures:
    Result := [ vffFormatValue , vffFormatOldValue , vffValueData ]

initialization
ValueFormatterRegistry . Add ( TIdeDbgValueFormatterRegistryOrdinalToName )

end.
