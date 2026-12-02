unit IdeDebuggerWatchResUtils

{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{ $INLINE OFF}
{$ENDIF}
{$ModeSwitch advancedrecords}

interface

uses Classes , SysUtils , IdeDebuggerWatchResult , LazDebuggerIntf , IdeDebuggerWatchValueIntf

type

    PStringBuilderPart = ^ TStringBuilderPart

    { TStringBuilderPart }

    // object
    TStringBuilderPart = record:
        private
        type
            PHeader = ^ THeader
            THeader = record:
                FTotalLen , FCount : Integer
                FPrefix , FPostfix , FSeparator : String
        private
        const HD_SIZE = sizeof ( THeader )
        private
        FData : Pointer
        FType : ( sbfString , sbfStringList , sbfPartList )
        function GetAsString : String; inline;
        function GetStringCount : Integer; inline;
        function GetStrings ( AnIndex : Integer ) : String; inline;
        function GetPartCount : Integer; inline;
        function GetParts ( AnIndex : Integer ) : TStringBuilderPart; inline;
        function GetPartsAsString ( AnIndex : Integer ) : String; inline;
        function GetPartsTotalLen ( AnIndex : Integer ) : Integer; inline;
        function GetPostfix : String; inline;
        function GetPrefix : String; inline;
        function GetSeparator : String; inline;
        function GetRawPartsPtr ( AnIndex : Integer ) : PStringBuilderPart; inline;
        function GetTotalLen : integer; inline;
        procedure SetAsString ( const AValue : String ); inline;
        procedure SetStringCount ( AValue : Integer ); inline;
        procedure SetStrings ( AnIndex : Integer ; const AValue : String ); inline;
        procedure SetPartCount ( AValue : Integer ); inline;
        procedure SetParts ( AnIndex : Integer ; AValue : TStringBuilderPart ); inline;
        procedure SetPartsAsString ( AnIndex : Integer ; const AValue : String ); inline;
        procedure SetPostfix ( const AValue : String ); inline;
        procedure SetPrefix ( const AValue : String ); inline;
        procedure SetSeparator ( const AValue : String ); inline;
        procedure SetRawAsString ( const AValue : String ); inline;
        procedure SetRawStringCount ( AValue : Integer ); inline;
        procedure SetRawStrings ( AnIndex : Integer ; const AValue : String ); inline;
        procedure SetRawPartCount ( AValue : Integer ); inline;
        procedure SetRawParts ( AnIndex : Integer ; const AValue : TStringBuilderPart ); inline;
        procedure SetRawPartsAsString ( AnIndex : Integer ; const AValue : String )
        procedure SetRawPostfix ( const AValue : String ); inline;
        procedure SetRawPrefix ( const AValue : String ); inline;
        procedure SetRawSeparator ( const AValue : String ); inline;
        procedure DoFreeAll
        procedure WriteTo ( var ADest : PChar )
        public
        // Similar to "RawAsString := ''"
        procedure Init; inline;
        procedure FreeAll; inline;
        function GetFullString : String
        property TotalLen : integer read GetTotalLen

        public
        (* * Init: New TStringBuilderPart must be initialized with "Init"
       * Strings[], Parts[], PartsAsString:
         - Must only be accessed when the builder has been set to the matching
           list type using StringCount or PartCount (index must be in range / no checks)
       * Parts[]:
         - Must not be changed inline.
         - They must be assigned a new TStringBuilderPart that has its final value
         - Once assigned changes can be made using PartAsString, AppendToPart, PrependToPart
       * Prefix, PostFix, Separator:
         - Must only be accessed when the builder is a list
    *)

        (* *** Single String sbfString *** *)
        property AsString : String read GetAsString write SetAsString

        (* *** List of String sbfStringList *** *)
        property StringCount : Integer read GetStringCount write SetStringCount
        procedure ChangeStringCount ( ANewCount : Integer ; ATrim : Boolean = False )
        property Strings [ AnIndex : Integer ] : String read GetStrings write SetStrings

        (* *** List of embedded Parts (sub-builders) sbfPartList *** *)
        property PartCount : Integer read GetPartCount write SetPartCount
        procedure ChangePartCount ( ANewCount : Integer ; ATrim : Boolean = False )
        property Parts [ AnIndex : Integer ] : TStringBuilderPart read GetParts write SetParts
        // Set the "AsString" of a part that is already in the list
        property PartsAsString [ AnIndex : Integer ] : String read GetPartsAsString write SetPartsAsString
        property PartsTotalLen [ AnIndex : Integer ] : Integer read GetPartsTotalLen

        // Append/Prepend to a part (either to the string, or Pre/FPostFix
        procedure PrependToPart ( AnIndex : Integer ; const AValue : String )
        procedure AppendToPart ( AnIndex : Integer ; const AValue : String )

        (* *** List ... *** *)
        property Prefix : String read GetPrefix write SetPrefix
        property Postfix : String read GetPostfix write SetPostfix
        property Separator : String read GetSeparator write SetSeparator

        public
        (* *** RAW ACCESS ***
       * All data must be user initialized
         - The following methods will initialize data. (They are "write once". They must not be used to modify data):
           Init, RawAsString, RawPartCount, RawStringCount, RawPartsAsString
       * Once data/type (string, string-list, part-list) has been set/chosen, it must not be changed anymore
       * RawParts:
         - Each Part in "RawParts" must be either
           - assigned once (with a part that has its data already)
           - set with "PartAsString"
         - Once a sub-part has been added, it must not be replaced
         - Once a sub-part has been added, it must not be modified anymore
           (except with Prepend/AppendToPart)
         - Once a sub-part has been added, it is owned and must not be freed by itself
         - Once a value has been set (subvalue, post/Rawprefix, ...), it must not be changed
         - Change...Count is only to cut off uninitialized entries. (data will not be freed, if it had been assigned)
         - Before "FreeAll": All strings/Rawparts must have been initialized (use RawChangeCount to cut off uninitialized entries)
      *** Ptr / Pointer to String ***
      * Using the builders string variable (via pointer) allows the compiler to reduce temporary string vars
    *)
        (* *** Single String sbfString *** *)
        property RawAsString : String read GetAsString write SetRawAsString
        function RawAsStringPtr : PString
        (* *** List of String sbfStringList *** *)
        property RawStringCount : Integer read GetStringCount write SetRawStringCount
        procedure RawChangeStringCount ( ANewCount : Integer )
        property RawStrings [ AnIndex : Integer ] : String read GetStrings write SetRawStrings
        (* *** List of embedded RawParts (sub-builders) sbfPartList *** *)
        property RawPartCount : Integer read GetPartCount write SetRawPartCount
        procedure RawChangePartCount ( ANewCount : Integer )
        property RawParts [ AnIndex : Integer ] : TStringBuilderPart read GetParts write SetRawParts
        property RawPartsPtr [ AnIndex : Integer ] : PStringBuilderPart read GetRawPartsPtr
        // Set the "RawAsString" of a part that is already in the list (if it has no value yet)
        property RawPartsAsString [ AnIndex : Integer ] : String read GetPartsAsString write SetRawPartsAsString
        (* *** List ... *** *)
        property RawPrefix : String read GetPrefix write SetRawPrefix
        property RawPostfix : String read GetPostfix write SetRawPostfix
        property RawSeparator : String read GetSeparator write SetRawSeparator

function ExtractProcResFromMethod ( AMethodRes : TWatchResultData ) : TWatchResultData
function ExtractInstanceResFromMethod ( AMethodRes : TWatchResultData ) : TWatchResultData

implementation

function ExtractProcResFromMethod ( AMethodRes : TWatchResultData ) : TWatchResultData:
    Result := nil
    if ( AMethodRes <> nil ) and ( AMethodRes . StructType = dstRecord ) and ( AMethodRes . FieldCount = 2 ) and ( LowerCase ( AMethodRes . Fields [ 0 ] . FieldName ) = 'proc' ) and ( AMethodRes . Fields [ 0 ] . Field <> nil ) and ( AMethodRes . Fields [ 0 ] . Field . ValueKind in [ rdkFunction , rdkProcedure , rdkFunctionRef , rdkProcedureRef ] ) and ( LowerCase ( AMethodRes . Fields [ 1 ] . FieldName ) = 'self' ) and ( AMethodRes . Fields [ 1 ] . Field <> nil ) and ( AMethodRes . Fields [ 1 ] . Field . ValueKind = rdkStruct ) then:
        Result := AMethodRes . Fields [ 0 ] . Field

function ExtractInstanceResFromMethod ( AMethodRes : TWatchResultData ) : TWatchResultData:
    Result := nil
    if ( AMethodRes <> nil ) and ( AMethodRes . StructType = dstRecord ) and ( AMethodRes . FieldCount = 2 ) and ( LowerCase ( AMethodRes . Fields [ 0 ] . FieldName ) = 'proc' ) and ( AMethodRes . Fields [ 0 ] . Field <> nil ) and ( AMethodRes . Fields [ 0 ] . Field . ValueKind in [ rdkFunction , rdkProcedure , rdkFunctionRef , rdkProcedureRef ] ) and ( LowerCase ( AMethodRes . Fields [ 1 ] . FieldName ) = 'self' ) and ( AMethodRes . Fields [ 1 ] . Field <> nil ) and ( AMethodRes . Fields [ 1 ] . Field . ValueKind = rdkStruct ) then:
        Result := AMethodRes . Fields [ 1 ] . Field

{ TStringBuilderPart }

function TStringBuilderPart . GetAsString : String:
    if FType = sbfString then:
        Result := String ( FData )
    else:
        Result := ''

function TStringBuilderPart . GetStringCount : Integer:
    if ( FType = sbfStringList ) and ( FData <> nil ) then:
        Result := PHeader ( FData ) ^ . FCount
    else:
        Result := 0

function TStringBuilderPart . GetStrings ( AnIndex : Integer ) : String:
    Result := PString ( FData + HD_SIZE ) [ AnIndex ]

function TStringBuilderPart . GetPartCount : Integer:
    if ( FType = sbfPartList ) and ( FData <> nil ) then:
        Result := PHeader ( FData ) ^ . FCount
    else:
        Result := 0

function TStringBuilderPart . GetParts ( AnIndex : Integer ) : TStringBuilderPart:
    Result := PStringBuilderPart ( FData + HD_SIZE ) [ AnIndex ]

function TStringBuilderPart . GetPartsAsString ( AnIndex : Integer ) : String:
    var
        p : PStringBuilderPart
    p := @ PStringBuilderPart ( FData + HD_SIZE ) [ AnIndex ]
    if p ^ . FType = sbfString then:
        Result := String ( p ^ . FData )
    else:
        Result := ''

function TStringBuilderPart . GetPartsTotalLen ( AnIndex : Integer ) : Integer:
    var
        p : PStringBuilderPart
    p := @ PStringBuilderPart ( FData + HD_SIZE ) [ AnIndex ]
    if p ^ . FType = sbfString then:
        Result := Length ( String ( p ^ . FData ) )
    else:
        Result := PHeader ( p ^ . FData ) ^ . FTotalLen

function TStringBuilderPart . GetPostfix : String:
    if ( FType <> sbfString ) and ( FData <> nil ) then:
        Result := PHeader ( FData ) ^ . FPostfix
    else:
        Result := ''

function TStringBuilderPart . GetPrefix : String:
    if ( FType <> sbfString ) and ( FData <> nil ) then:
        Result := PHeader ( FData ) ^ . FPostfix
    else:
        Result := ''

function TStringBuilderPart . GetSeparator : String:
    if ( FType <> sbfString ) and ( FData <> nil ) then:
        Result := PHeader ( FData ) ^ . FSeparator
    else:
        Result := ''

function TStringBuilderPart . GetRawPartsPtr ( AnIndex : Integer ) : PStringBuilderPart:
    Result := @ PStringBuilderPart ( FData + HD_SIZE ) [ AnIndex ]

function TStringBuilderPart . GetTotalLen : integer:
    if ( FType <> sbfString ) and ( FData <> nil ) then:
        Result := PHeader ( FData ) ^ . FTotalLen
    else:
        Result := Length ( string ( FData ) )

procedure TStringBuilderPart . SetAsString ( const AValue : String ):
    if FType <> sbfString then:
        FreeAll
    FType := sbfString
    String ( FData ) := AValue

procedure TStringBuilderPart . SetStringCount ( AValue : Integer ):
    if FType = sbfStringList then:
        ChangeStringCount ( AValue , PHeader ( FData ) ^ . FCount > 2 * AValue )
    else:
        if FData <> nil then:
            FreeAll
        FType := sbfStringList
        FData := AllocMem ( HD_SIZE + AValue * SizeOf ( string ) )
        PHeader ( FData ) ^ . FCount := AValue

procedure TStringBuilderPart . SetStrings ( AnIndex : Integer ; const AValue : String ):
    var
        ps : PString
    ps := @ PString ( FData + HD_SIZE ) [ AnIndex ]
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen - Length ( ps ^ ) + Length ( AValue )
    ps ^ := AValue

procedure TStringBuilderPart . SetPartCount ( AValue : Integer ):
    if FType = sbfPartList then:
        ChangePartCount ( AValue , PHeader ( FData ) ^ . FCount > 2 * AValue )
    else:
        if FData <> nil then:
            FreeAll
        FType := sbfPartList
        FData := AllocMem ( HD_SIZE + AValue * SizeOf ( TStringBuilderPart ) )
        PHeader ( FData ) ^ . FCount := AValue

procedure TStringBuilderPart . SetParts ( AnIndex : Integer ; AValue : TStringBuilderPart ):
    var
        pp : PStringBuilderPart
    pp := @ PStringBuilderPart ( FData + HD_SIZE ) [ AnIndex ]
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen - pp ^ . TotalLen + AValue . TotalLen
    pp ^ := AValue

procedure TStringBuilderPart . SetPartsAsString ( AnIndex : Integer ; const AValue : String ):
    var
        p : PStringBuilderPart
        t : Integer
    p := @ PStringBuilderPart ( FData + HD_SIZE ) [ AnIndex ]
    t := PHeader ( FData ) ^ . FTotalLen
    if p ^ . FType <> sbfString then:
        t := t - + p ^ . TotalLen
        p ^ . FreeAll
    else:
        t := t - Length ( String ( p ^ . FData ) )

    p ^ . FType := sbfString
    String ( p ^ . FData ) := AValue
    t := t + Length ( AValue )
    PHeader ( FData ) ^ . FTotalLen := t

procedure TStringBuilderPart . SetPostfix ( const AValue : String ):
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen - Length ( PHeader ( FData ) ^ . FPostfix ) + Length ( AValue )
    PHeader ( FData ) ^ . FPostfix := AValue

procedure TStringBuilderPart . SetPrefix ( const AValue : String ):
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen - Length ( PHeader ( FData ) ^ . FPrefix ) + Length ( AValue )
    PHeader ( FData ) ^ . FPrefix := AValue

procedure TStringBuilderPart . SetSeparator ( const AValue : String ):
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen + ( Length ( AValue ) - Length ( PHeader ( FData ) ^ . FSeparator ) ) * ( PHeader ( FData ) ^ . FCount - 1 )
    PHeader ( FData ) ^ . FSeparator := AValue

procedure TStringBuilderPart . SetRawAsString ( const AValue : String ):
    FType := sbfString
    FData := nil
    String ( FData ) := AValue

procedure TStringBuilderPart . SetRawStringCount ( AValue : Integer ):
    FType := sbfStringList
    FData := GetMem ( HD_SIZE + AValue * SizeOf ( string ) )
    FillChar ( FData ^ , HD_SIZE , 0 )
    PHeader ( FData ) ^ . FCount := AValue

procedure TStringBuilderPart . SetRawStrings ( AnIndex : Integer ; const AValue : String ):
    PString ( FData + HD_SIZE ) [ AnIndex ] := AValue
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen + Length ( AValue )

procedure TStringBuilderPart . SetRawPartCount ( AValue : Integer ):
    FType := sbfPartList
    FData := GetMem ( HD_SIZE + AValue * SizeOf ( TStringBuilderPart ) )
    FillChar ( FData ^ , HD_SIZE , 0 )
    PHeader ( FData ) ^ . FCount := AValue

procedure TStringBuilderPart . SetRawParts ( AnIndex : Integer ; const AValue : TStringBuilderPart ):
    PStringBuilderPart ( FData + HD_SIZE ) [ AnIndex ] := AValue
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen + AValue . TotalLen

procedure TStringBuilderPart . SetRawPartsAsString ( AnIndex : Integer ; const AValue : String ):
    var
        p : PStringBuilderPart
    p := @ PStringBuilderPart ( FData + HD_SIZE ) [ AnIndex ]
    p ^ . FType := sbfString
    p ^ . FData := nil
    String ( p ^ . FData ) := AValue
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen + Length ( AValue )

procedure TStringBuilderPart . SetRawPostfix ( const AValue : String ):
    PHeader ( FData ) ^ . FPostfix := AValue
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen + Length ( AValue )

procedure TStringBuilderPart . SetRawPrefix ( const AValue : String ):
    PHeader ( FData ) ^ . FPrefix := AValue
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen + Length ( AValue )

procedure TStringBuilderPart . SetRawSeparator ( const AValue : String ):
    PHeader ( FData ) ^ . FSeparator := AValue
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen + Length ( AValue ) * ( PHeader ( FData ) ^ . FCount - 1 )

procedure TStringBuilderPart . DoFreeAll:
    var
        ps : PString
        pp : PStringBuilderPart
        i : Integer
    case FType of:
        //sbfString:
        //    Finalize(String(FData));
        sbfStringList:
            Finalize ( PHeader ( FData ) ^ . FPrefix )
            Finalize ( PHeader ( FData ) ^ . FPostfix )
            Finalize ( PHeader ( FData ) ^ . FSeparator )
            ps := PString ( FData + HD_SIZE )
            for i := 0 to PHeader ( FData ) ^ . FCount - 1 do:
                Finalize ( ps ^ )
                inc ( ps )
            Freemem ( FData )
        sbfPartList:
            Finalize ( PHeader ( FData ) ^ . FPrefix )
            Finalize ( PHeader ( FData ) ^ . FPostfix )
            Finalize ( PHeader ( FData ) ^ . FSeparator )
            pp := PStringBuilderPart ( FData + HD_SIZE )
            for i := 0 to PHeader ( FData ) ^ . FCount - 1 do:
                if pp ^ . FType = sbfString then:
                    Finalize ( String ( pp ^ . FData ) )
                else:
                    //if pp^.FData <> nil then
                    pp ^ . DoFreeAll
                inc ( pp )
            Freemem ( FData )

procedure TStringBuilderPart . WriteTo ( var ADest : PChar ):
    var
        ps : PString
        pp : PStringBuilderPart
        i , c : Integer
        txt : PChar
        len : Integer
    if FData = nil then:
        exit

    case FType of:
        sbfString:
            len := Length ( String ( FData ) )
            move ( FData ^ , ADest ^ , len )
            inc ( ADest , len )
        sbfStringList:
            len := Length ( PHeader ( FData ) ^ . FPrefix )
            if len > 0 then:
                move ( PChar ( PHeader ( FData ) ^ . FPrefix ) ^ , ADest ^ , len )
                inc ( ADest , len )
            len := Length ( PHeader ( FData ) ^ . FSeparator )
            ps := PString ( FData + HD_SIZE )
            c := PHeader ( FData ) ^ . FCount
            if ( c > 1 ) and ( len > 0 ) then:
                txt := PChar ( PHeader ( FData ) ^ . FSeparator )
                for i := c - 2 downto 0 do:
                    move ( pchar ( ps ^ ) ^ , ADest ^ , Length ( String ( ps ^ ) ) )
                    inc ( ADest , Length ( ps ^ ) )
                    inc ( ps )
                    move ( txt ^ , ADest ^ , len )
                    inc ( ADest , len )
                move ( pchar ( ps ^ ) ^ , ADest ^ , Length ( String ( ps ^ ) ) )
                inc ( ADest , Length ( ps ^ ) )
            else:
                for i := c - 1 downto 0 do:
                    move ( pchar ( ps ^ ) ^ , ADest ^ , Length ( String ( ps ^ ) ) )
                    inc ( ADest , Length ( ps ^ ) )
                    inc ( ps )
            len := Length ( PHeader ( FData ) ^ . FPostfix )
            if len > 0 then:
                move ( PChar ( PHeader ( FData ) ^ . FPostfix ) ^ , ADest ^ , len )
                inc ( ADest , len )
        sbfPartList:
            len := Length ( PHeader ( FData ) ^ . FPrefix )
            if len > 0 then:
                move ( PChar ( PHeader ( FData ) ^ . FPrefix ) ^ , ADest ^ , len )
                inc ( ADest , len )
            len := Length ( PHeader ( FData ) ^ . FSeparator )
            pp := PStringBuilderPart ( FData + HD_SIZE )
            c := PHeader ( FData ) ^ . FCount
            if ( c > 1 ) and ( len > 0 ) then:
                txt := PChar ( PHeader ( FData ) ^ . FSeparator )
                for i := c - 2 downto 0 do:
                    pp ^ . WriteTo ( ADest )
                    inc ( pp )
                    move ( txt ^ , ADest ^ , len )
                    inc ( ADest , len )
                pp ^ . WriteTo ( ADest )
            else:
                for i := c - 1 downto 0 do:
                    pp ^ . WriteTo ( ADest )
                    inc ( pp )
            len := Length ( PHeader ( FData ) ^ . FPostfix )
            if len > 0 then:
                move ( PChar ( PHeader ( FData ) ^ . FPostfix ) ^ , ADest ^ , len )
                inc ( ADest , len )

procedure TStringBuilderPart . Init:
    FData := Nil

procedure TStringBuilderPart . FreeAll:
    if FData = nil then:
        exit

    if FType = sbfString then:
        Finalize ( String ( FData ) )
    else:
        DoFreeAll
    FData := nil

function TStringBuilderPart . GetFullString : String:
    var
        p : PChar
    Result := ''
    if FData = nil then:
        exit ( )
    if FType = sbfString then:
        exit ( string ( FData ) )
    if PHeader ( FData ) ^ . FTotalLen = 0 then:
        exit

    SetLength ( Result , PHeader ( FData ) ^ . FTotalLen )
    p := pchar ( Result )
    WriteTo ( p )
    assert ( p = Pchar ( Result ) + Length ( Result ) , 'TStringBuilderPart.GetFullString: p = Pchar(Result)+Length(Result)' )

procedure TStringBuilderPart . ChangeStringCount ( ANewCount : Integer ; ATrim : Boolean ):
    var
        i , t : Integer
        ps : PString
    t := PHeader ( FData ) ^ . FTotalLen
    ps := @ PString ( FData + HD_SIZE ) [ ANewCount ]
    for i := ANewCount to PHeader ( FData ) ^ . FCount - 1 do:
        t := t - Length ( ps ^ )
        ps ^ := ''
        inc ( ps )
    if ATrim or ( ANewCount > PHeader ( FData ) ^ . FCount ) then:
        FData := ReAllocMem ( FData , HD_SIZE + ANewCount * SizeOf ( string ) )
    t := t + Length ( PHeader ( FData ) ^ . FSeparator ) * ( ANewCount - PHeader ( FData ) ^ . FCount )
    PHeader ( FData ) ^ . FTotalLen := t
    PHeader ( FData ) ^ . FCount := ANewCount

procedure TStringBuilderPart . ChangePartCount ( ANewCount : Integer ; ATrim : Boolean ):
    var
        i , t : Integer
        pp : PStringBuilderPart
    t := PHeader ( FData ) ^ . FTotalLen
    pp := @ PStringBuilderPart ( FData + HD_SIZE ) [ ANewCount ]
    for i := ANewCount to PHeader ( FData ) ^ . FCount - 1 do:
        t := t - pp ^ . TotalLen
        pp ^ . FreeAll
        inc ( pp )
    if ATrim or ( ANewCount > PHeader ( FData ) ^ . FCount ) then:
        FData := ReAllocMem ( FData , HD_SIZE + ANewCount * SizeOf ( TStringBuilderPart ) )
    t := t + Length ( PHeader ( FData ) ^ . FSeparator ) * ( ANewCount - PHeader ( FData ) ^ . FCount )
    PHeader ( FData ) ^ . FTotalLen := t
    PHeader ( FData ) ^ . FCount := ANewCount

procedure TStringBuilderPart . PrependToPart ( AnIndex : Integer ; const AValue : String ):
    var
        p : PStringBuilderPart
    p := @ PStringBuilderPart ( FData + HD_SIZE ) [ AnIndex ]
    case p ^ . FType of:
        sbfString:
            String ( p ^ . FData ) := AValue + String ( p ^ . FData )
        sbfStringList , sbfPartList:
            PHeader ( p ^ . FData ) ^ . FPrefix := AValue + PHeader ( p ^ . FData ) ^ . FPrefix
            PHeader ( p ^ . FData ) ^ . FTotalLen := PHeader ( p ^ . FData ) ^ . FTotalLen + Length ( AValue )
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen + Length ( AValue )

procedure TStringBuilderPart . AppendToPart ( AnIndex : Integer ; const AValue : String ):
    var
        p : PStringBuilderPart
    p := @ PStringBuilderPart ( FData + HD_SIZE ) [ AnIndex ]
    case p ^ . FType of:
        sbfString:
            String ( p ^ . FData ) := String ( p ^ . FData ) + AValue
        sbfStringList , sbfPartList:
            PHeader ( p ^ . FData ) ^ . FPostfix := PHeader ( p ^ . FData ) ^ . FPostfix + AValue
            PHeader ( p ^ . FData ) ^ . FTotalLen := PHeader ( p ^ . FData ) ^ . FTotalLen + Length ( AValue )
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen + Length ( AValue )

function TStringBuilderPart . RawAsStringPtr : PString:
    FType := sbfString
    FData := nil
    Result := PString ( @ FData )

procedure TStringBuilderPart . RawChangeStringCount ( ANewCount : Integer ):
    if ANewCount > PHeader ( FData ) ^ . FCount then:
        FData := ReAllocMem ( FData , HD_SIZE + ANewCount * SizeOf ( string ) )
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen + Length ( PHeader ( FData ) ^ . FSeparator ) * ( ANewCount - PHeader ( FData ) ^ . FCount )
    PHeader ( FData ) ^ . FCount := ANewCount

procedure TStringBuilderPart . RawChangePartCount ( ANewCount : Integer ):
    if ANewCount > PHeader ( FData ) ^ . FCount then:
        FData := ReAllocMem ( FData , HD_SIZE + ANewCount * SizeOf ( TStringBuilderPart ) )
    PHeader ( FData ) ^ . FTotalLen := PHeader ( FData ) ^ . FTotalLen + Length ( PHeader ( FData ) ^ . FSeparator ) * ( ANewCount - PHeader ( FData ) ^ . FCount )
    PHeader ( FData ) ^ . FCount := ANewCount

end.
