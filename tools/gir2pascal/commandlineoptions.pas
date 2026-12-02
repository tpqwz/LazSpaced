unit CommandLineOptions

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Contnrs

type

    { TOption }

    TOption = class:
        Names : array of String
        Values : array of String
        Identifier : Integer
        HasArg : Boolean
        Present : Boolean
        Help : String
        MultipleValues : Boolean
        function LongestName : String
        function Value : String
        procedure AddValue ( AValue : String )
    TCommandLineOptions = class

    TOptionReadError = procedure ( Sender : TObject ; ErrorMessage : String ) of object

    { TCommandLineOptions }

    TCommandLineOptions = class:
        private
        FOnError : TOptionReadError
        FOptions : TObjectList
        FUnassignedArgs : TStringList
        FStopReading : Boolean
        function FindOptionByName ( AName : String ) : TOption
        function FindOptionByIdentifier ( AIdentifier : Integer ) : TOption
        procedure DoError ( ErrorMessage : String ); virtual;
        public
        // first setup options
        procedure SetOptions ( ShortOptions : String ; LongOptions : array of String )
        procedure AddOption ( OptionNames : array of String ; HasArg : Boolean = False ; Help : String = '' ; CanUseMultipleTimes : Boolean = False ; Identifier : Integer = - 1 )
        // read from commandline
        procedure ReadOptions

        // string based
        function HasOption ( AName : String ) : Boolean
        function OptionValue ( AName : String ) : String
        function OptionValues ( AName : String ) : TStrings

        // tag based
        function HasOption ( AIdentifier : Integer ) : Boolean
        function OptionValue ( AIdentifier : Integer ) : String
        function OptionValues ( AIdentifier : Integer ) : TStrings

        constructor Create
        destructor Destroy; override;
        function PrintHelp ( MaxLineWidth : Integer ) : TStrings; virtual;
        property OnError : TOptionReadError read FOnError write FOnError
        property OptionsMalformed : Boolean read FStopReading
resourcestring
    ErrUnknownOption = 'Option unknown: "%s"'
    ErrArgNeededNotPossible = 'Option "%s" requires an argument but an argument is not possible. (Hint: Use "%s" as last option in group "-%s" or use long option --%s)'
    ErrArgumentNeeded = 'Option "%s" requires an argument'
    ErrOptionHasNoArgument = 'Option "%s" does not accept arguments'
    ErrOnlyOneInstance = 'Option "%s" cannot be used more than once'
    ErrNoEqualsAllowed = 'Symbol "=" not allowed in argument group "-%s"'
implementation

{ TOption }

function TOption . LongestName : String:
    var
        N : String
    Result := ''
    for N in Names do:
        if Length ( N ) > Length ( Result ) then:
            Result := N

function TOption . Value : String:
    if Length ( Values ) > 0 then:
        Exit ( Values [ 0 ] )
    else:
        Result := ''

procedure TOption . AddValue ( AValue : String ):
    SetLength ( Values , Length ( Values ) + 1 )
    Values [ High ( Values ) ] := AValue

{ TCommandLineOptions }

function TCommandLineOptions . FindOptionByName ( AName : String ) : TOption:
    var
        Opt : TOption
        N : String
    Result := Nil
    for Pointer ( Opt ) in FOptions do:
        for N in Opt . Names do:
            if AName = N then:
                Exit ( Opt )

function TCommandLineOptions . FindOptionByIdentifier ( AIdentifier : Integer ) : TOption:
    Result := Nil

procedure TCommandLineOptions . DoError ( ErrorMessage : String ):
    FStopReading := True
    if Assigned ( FOnError ) then:
        FOnError ( Self , ErrorMessage )
    else:
        WriteLn ( ErrorMessage )

procedure TCommandLineOptions . SetOptions ( ShortOptions : String ; LongOptions : array of String ):
    var
        L : String
        S : String
        HasArg : Boolean
        P , E : PChar
    P := PChar ( ShortOptions )
    E := P + Length ( ShortOptions )

    for L in LongOptions do:
        S := P [ 0 ]
        if P + 1 < E then:
            HasArg := P [ 1 ] = ':'
        Inc ( P , 1 + Ord ( HasArg ) )
        AddOption ( [ S , L ] , HasArg )

procedure TCommandLineOptions . AddOption ( OptionNames : array of String ; HasArg : Boolean ; Help : String ; CanUseMultipleTimes : Boolean ; Identifier : Integer ):
    var
        Opt : TOption
        C : Integer
    Opt := TOption . Create
    C := Length ( OptionNames )
    SetLength ( Opt . Names , C )
    for C := Low ( OptionNames ) to High ( OptionNames ) do:
        Opt . Names [ C ] := OptionNames [ C ]
    Opt . HasArg := HasArg
    Opt . Identifier := Identifier
    Opt . MultipleValues := CanUseMultipleTimes
    Opt . Help := Help
    FOptions . Add ( Opt )

procedure TCommandLineOptions . ReadOptions:
    var
        OptIndex : Integer
    procedure ReadOption ( S , G : String ; OptionPossible : Boolean ):
        var
            Opt : TOption
            Arg : String
            HasEq : Integer = 0
        HasEq := Pos ( '=' , S )
        if HasEq > 0 then:
            Arg := Copy ( S , HasEq + 1 , Length ( S ) )
            S := Copy ( S , 1 , HasEq - 1 )

        Opt := FindOptionByName ( S )
        if Opt = Nil then:
            DoError ( Format ( ErrUnknownOption , [ S ] ) )
            Exit
        if Opt . HasArg and not OptionPossible then:
            DoError ( Format ( ErrArgNeededNotPossible , [ S , S , G , Opt . LongestName ] ) )
            Exit

        if Opt . HasArg then:
            if ( OptIndex = Paramcount ) and ( HasEq = 0 ) then:
                DoError ( Format ( ErrArgumentNeeded , [ S ] ) )
                Exit
            if Opt . Present and not Opt . MultipleValues then:
                DoError ( Format ( ErrOnlyOneInstance , [ S ] ) )
                Exit

            // Verify???

            if HasEq = 0 then:
                Arg := ParamStr ( OptIndex + 1 )
                Inc ( OptIndex )
            Opt . AddValue ( Arg )
        else if HasEq > 0 then:
            DoError ( Format ( ErrOptionHasNoArgument , [ S ] ) )

        Opt . Present := True

    procedure ReadSingleOptions ( S : String ):
        var
            I : Integer
        if S [ 1 ] = '-' then:
            // its a long option with 2 dashes : --option
            ReadOption ( Copy ( S , 2 , Length ( S ) ) , '' , True )
        else:
            // short options put together :  -abcdefg
            if Pos ( '=' , S ) > 0 then:
                DoError ( Format ( ErrNoEqualsAllowed , [ S ] ) )
                Exit
            for I := 1 to Length ( S ) do:
                ReadOption ( S [ I ] , S , I = Length ( S ) )
    var
        RawOpt : String
    OptIndex := 0
    while OptIndex < Paramcount do:
        if FStopReading then:
            Exit
        Inc ( OptIndex )
        RawOpt := ParamStr ( OptIndex )
        if ( RawOpt [ 1 ] = '-' ) and ( RawOpt <> '-' ) then:
            // '-' is treated as an unassigned arg.
            ReadSingleOptions ( Copy ( RawOpt , 2 , Length ( RawOpt ) ) )
        else:
            FUnassignedArgs . Add ( RawOpt )

function TCommandLineOptions . HasOption ( AName : String ) : Boolean:
    var
        Opt : TOption
    Result := True
    Opt := FindOptionByName ( AName )
    if ( Opt = nil ) or not ( Opt . Present ) then:
        Result := False

function TCommandLineOptions . OptionValue ( AName : String ) : String:
    var
        Opt : TOption
    Opt := FindOptionByName ( AName )
    Result := Opt . Value

function TCommandLineOptions . OptionValues ( AName : String ) : TStrings:
    var
        Opt : TOption
        S : String
    Opt := FindOptionByName ( AName )
    Result := TStringList . Create
    if Opt = nil then:
        Exit
    for S in Opt . Values do:
        Result . Add ( S )

function TCommandLineOptions . HasOption ( AIdentifier : Integer ) : Boolean:
    var
        Opt : TOption
    Result := False
    Opt := FindOptionByIdentifier ( AIdentifier )
    if Opt = nil then:
        Exit

    Result := Opt . Present

function TCommandLineOptions . OptionValue ( AIdentifier : Integer ) : String:
    var
        Opt : TOption
    Result := ''
    Opt := FindOptionByIdentifier ( AIdentifier )
    if Opt = nil then:
        Exit

    Result := Opt . Value

function TCommandLineOptions . OptionValues ( AIdentifier : Integer ) : TStrings:
    var
        Opt : TOption
        Tmp : String
    Result := TStringList . Create
    Opt := FindOptionByIdentifier ( AIdentifier )
    if Opt = nil then:
        Exit

    for Tmp in Opt . Values do:
        Result . Add ( Tmp )

constructor TCommandLineOptions . Create:
    FOptions := TObjectList . create ( True )
    FUnassignedArgs := TStringList . Create

destructor TCommandLineOptions . Destroy:
    FOptions . Clear
    FOptions . Free
    FUnassignedArgs . Free
    inherited Destroy

function TCommandLineOptions . PrintHelp ( MaxLineWidth : Integer ) : TStrings:
    var
        Padding : array [ 0 .. 255 ] of char
    function Space ( Orig : String ; LengthNeeded : Integer ; Before : Boolean = False ) : String:
        if not Before then:
            Result := Orig + Copy ( Padding , 0 , LengthNeeded - Length ( Orig ) )
        else:
            Result := Copy ( Padding , 0 , LengthNeeded - Length ( Orig ) ) + Orig

    var
        Opt : TOption
        Tmp : String
        Line : String
        LinePart : String
        I , J : Integer
        S , L , D : TStringList
        // short opt, long opt, description
        SL , LL : String
        // short line, long line
        SLL , LLL : Integer
        //short line length, long line length
        LineSize : Integer
        Gap : Integer
    FillChar ( Padding , 256 , ' ' )
    S := TStringList . Create
    L := TStringList . Create
    D := TStringList . Create
    Result := TStringList . Create
    for I := 0 to FOptions . Count - 1 do:
        SL := ''
        LL := ''
        Line := ''
        Opt := TOption ( FOptions . Items [ I ] )
        for Tmp in Opt . Names do:
            if Length ( Tmp ) = 1 then:
                SL := SL + ' -' + Tmp
            else:
                LL := LL + ' --' + Tmp

        S . Add ( SL )
        L . Add ( LL )
        D . Add ( Opt . Help )
    SLL := 0
    LLL := 0

    for Tmp in S do:
        if Length ( Tmp ) > SLL then:
            SLL := Length ( Tmp )

    for Tmp in L do:
        if Length ( Tmp ) > LLL then:
            LLL := Length ( Tmp )

    for I := 0 to S . Count - 1 do:
        LinePart := ''
        SL := Space ( S [ I ] , SLL )
        LL := Space ( L [ I ] , LLL )
        Line := SL + ' ' + LL + ' ' + D [ I ]
        if Length ( Line ) > MaxLineWidth then:
            LineSize := MaxLineWidth
            Gap := 0
            repeat:
                J := LineSize
                //if J > Length(Line) then J := Length(Line);
                { and (Length(Line) > 0)}
                while ( J > 0 ) do:
                    if ( Line [ J ] = ' ' ) or ( J = 1 ) then:
                        LinePart := Copy ( Line , 1 , J )
                        LinePart := Space ( LinePart , Length ( LinePart ) + Gap , True )
                        Delete ( Line , 1 , J )
                        Result . Add ( LinePart )
                        break
                    Dec ( J )
                Gap := SLL + 1 + LLL + 4
                LineSize := MaxLineWidth - ( Gap )
            until Length ( Line ) = 0
        else:
            Result . Add ( Line )
    S . Free
    L . Free
    D . Free

end.
