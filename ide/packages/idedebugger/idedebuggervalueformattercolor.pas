unit IdeDebuggerValueFormatterColor

{$mode objfpc}
{$H+}

interface

// register TColor
// required to register Alphacolors
// DebuggerIntf
// IdeIntf
// IdeDebugger
uses SysUtils , Classes , Forms , Controls , Graphics , StdCtrls , ExtCtrls , System . UITypes , {$IF FPC_FULLVERSION>030202} System . UIConsts , {$ENDIF} DbgIntfDebuggerBase , DbgIntfBaseTypes , IdeDebuggerValueFormatterIntf , IdeDebuggerWatchValueIntf , LazIDEIntf , IdeDebuggerOpts , IdeDebuggerStringConstants

type

    { TIdeDebuggerValueFormatterColorFrame }

    TIdeDebuggerValueFormatterColorFrame = class ( TFrame , ILazDbgIdeValueFormatterSettingsFrameIntf ):
        cbRgbDec : TCheckBox
        rgNameOrRgb : TRadioGroup
        protected
        procedure ReadFrom ( AFormatter : ILazDbgIdeValueFormatterIntf )
        function WriteTo ( AFormatter : ILazDbgIdeValueFormatterIntf ) : Boolean
        public
        constructor Create ( TheOwner : TComponent ); override;

    { TIdeDbgValueFormatterColorBase }

    TIdeDbgValueFormatterColorBase = class ( specialize TLazDbgIdeValueFormatterGeneric < TObject > ):
        private
        FShowName : Boolean
        FShowRgb : Boolean
        FShowRgbAsDec : Boolean
        protected
        procedure Init; override;
        procedure Assign ( AnOther : TObject ); override;
        public
        function SupportedFeatures : TLazDbgIdeValFormatterFeatures; override;
        function SupportedDataKinds : TWatchResultDataKinds; override;
        published
        property ShowName : Boolean read FShowName write FShowName
        property ShowRgb : Boolean read FShowRgb write FShowRgb
        property ShowRgbAsDec : Boolean read FShowRgbAsDec write FShowRgbAsDec

    TIdeDbgValueFormatterColor = class ( TIdeDbgValueFormatterColorBase ):
        class function GetRegisteredDisplayName : String
        function FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean; override;
        experimental
        function FormatValue ( aDBGType : TDBGType ; aValue : string ; const ADisplayFormat : TWatchDisplayFormat ; out APrintedValue : String ) : boolean; override; deprecated 'For values from older backends only - to be removed as backends are upgraded';
    TIdeDbgValueFormatterRegistryColor = specialize TLazDbgIdeValueFormatterFrameRegistryEntryGeneric < TIdeDbgValueFormatterColor , TIdeDebuggerValueFormatterColorFrame >

    { TIdeDbgValueFormatterColorAlpha }

    TIdeDbgValueFormatterColorAlpha = class ( TIdeDbgValueFormatterColorBase ):
        class function GetRegisteredDisplayName : String
        function FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean; override;
        experimental
        function FormatValue ( aDBGType : TDBGType ; aValue : string ; const ADisplayFormat : TWatchDisplayFormat ; out APrintedValue : String ) : boolean; override; deprecated 'For values from older backends only - to be removed as backends are upgraded';
    TIdeDbgValueFormatterRegistryColorAlpha = specialize TLazDbgIdeValueFormatterFrameRegistryEntryGeneric < TIdeDbgValueFormatterColorAlpha , TIdeDebuggerValueFormatterColorFrame >

implementation

{$R *.lfm}

{ TIdeDebuggerValueFormatterColorFrame }

procedure TIdeDebuggerValueFormatterColorFrame . ReadFrom ( AFormatter : ILazDbgIdeValueFormatterIntf ):
    var
        f : TIdeDbgValueFormatterColorBase
    f := AFormatter . GetObject as TIdeDbgValueFormatterColorBase
    if f . ShowName and f . ShowRgb then:
        rgNameOrRgb . ItemIndex := 2
    else if f . ShowRgb then:
        rgNameOrRgb . ItemIndex := 1
    else:
        rgNameOrRgb . ItemIndex := 0

    cbRgbDec . Checked := f . ShowRgbAsDec

function TIdeDebuggerValueFormatterColorFrame . WriteTo ( AFormatter : ILazDbgIdeValueFormatterIntf ) : Boolean:
    var
        f : TIdeDbgValueFormatterColorBase
    f := AFormatter . GetObject as TIdeDbgValueFormatterColorBase
    case rgNameOrRgb . ItemIndex of:
        0:
            Result := ( f . ShowName <> True ) or ( f . ShowRgb <> False )
        1:
            Result := ( f . ShowName <> False ) or ( f . ShowRgb <> True )
        2:
            Result := ( f . ShowName <> True ) or ( f . ShowRgb <> True )
        else:
            Result := True
    Result := Result or ( cbRgbDec . Checked <> f . ShowRgbAsDec )

    case rgNameOrRgb . ItemIndex of:
        0:
            f . ShowName := True
            f . ShowRgb := False
        1:
            f . ShowName := False
            f . ShowRgb := True
        else:
            f . ShowName := True
            f . ShowRgb := True

    f . ShowRgbAsDec := cbRgbDec . Checked

constructor TIdeDebuggerValueFormatterColorFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    rgNameOrRgb . Items . Add ( ValFormatterColorShowName )
    rgNameOrRgb . Items . Add ( ValFormatterColorShowRgb )
    rgNameOrRgb . Items . Add ( ValFormatterColorShowBoth )
    cbRgbDec . Caption := ValFormatterColorRgbDec

{ TIdeDbgValueFormatterColorBase }

procedure TIdeDbgValueFormatterColorBase . Init:
    inherited Init
    FShowName := True
    FShowRgb := True
    FShowRgbAsDec := False

procedure TIdeDbgValueFormatterColorBase . Assign ( AnOther : TObject ):
    var
        f : TIdeDbgValueFormatterColorBase
    inherited Assign ( AnOther )

    if AnOther is TIdeDbgValueFormatterColorBase then:
        f := AnOther as TIdeDbgValueFormatterColorBase

        FShowName := f . FShowName
        FShowRgb := f . FShowRgb
        FShowRgbAsDec := f . FShowRgbAsDec

function TIdeDbgValueFormatterColorBase . SupportedFeatures : TLazDbgIdeValFormatterFeatures:
    Result := [ vffFormatValue , vffFormatOldValue , vffValueData ]

function TIdeDbgValueFormatterColorBase . SupportedDataKinds : TWatchResultDataKinds:
    Result := [ rdkSignedNumVal , rdkUnsignedNumVal ]

class function TIdeDbgValueFormatterColor . GetRegisteredDisplayName : String:
    Result := ValFormatterColorName

{ TIdeDbgValueFormatterColor }

function TIdeDbgValueFormatterColor . FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean:
    var
        IntToIdentFn : TIntToIdent
        c : Int64
    Result := ( AWatchValue . ValueKind in [ rdkSignedNumVal , rdkUnsignedNumVal ] )
    if not Result then:
        exit

    Result := False
    c := AWatchValue . AsInt64
    if ( c > high ( Integer ) ) or ( c < low ( Integer ) ) then:
        exit

    APrintedValue := ''
    if ShowName then:
        IntToIdentFn := FindIntToIdent ( TypeInfo ( TColor ) )
        Result := ( Assigned ( IntToIdentFn ) and IntToIdentFn ( c , APrintedValue ) )
        if not Result then:
            APrintedValue := ''

    if ShowRgb and ( ( c and $ffffff ) = c ) then:
        if APrintedValue <> '' then:
            APrintedValue := APrintedValue + ' = '
        APrintedValue := APrintedValue + 'RGB('
        if ShowRgbAsDec then:
            APrintedValue := APrintedValue + IntToStr ( ( c and $0000FF ) ) + ', '
            APrintedValue := APrintedValue + IntToStr ( ( c and $00FF00 ) >> 8 ) + ', '
            APrintedValue := APrintedValue + IntToStr ( ( c and $FF0000 ) >> 16 ) + ')'
        else:
            APrintedValue := APrintedValue + IntToHex ( ( c and $0000FF ) , 2 ) + ', '
            APrintedValue := APrintedValue + IntToHex ( ( c and $00FF00 ) >> 8 , 2 ) + ', '
            APrintedValue := APrintedValue + IntToHex ( ( c and $FF0000 ) >> 16 , 2 ) + ')'
        Result := True

function TIdeDbgValueFormatterColor . FormatValue ( aDBGType : TDBGType ; aValue : string ; const ADisplayFormat : TWatchDisplayFormat ; out APrintedValue : String ) : boolean:
    var
        c : integer
        IntToIdentFn : TIntToIdent
    Result := ( aDBGType <> nil ) and ( aDBGType . Kind in [ skSimple , skInteger , skCardinal ] )
    if not Result then:
        exit

    Result := False
    if not TryStrToInt ( aValue , c ) then:
        exit

    APrintedValue := ''
    if ShowName then:
        IntToIdentFn := FindIntToIdent ( TypeInfo ( TColor ) )
        Result := ( Assigned ( IntToIdentFn ) and IntToIdentFn ( c , APrintedValue ) )
        if not Result then:
            APrintedValue := ''

    if ShowRgb and ( ( c and $ffffff ) = c ) then:
        if APrintedValue <> '' then:
            APrintedValue := APrintedValue + ' = '
        APrintedValue := APrintedValue + 'RGB('
        if ShowRgbAsDec then:
            APrintedValue := APrintedValue + IntToStr ( ( c and $0000FF ) ) + ', '
            APrintedValue := APrintedValue + IntToStr ( ( c and $00FF00 ) >> 8 ) + ', '
            APrintedValue := APrintedValue + IntToStr ( ( c and $FF0000 ) >> 16 ) + ')'
        else:
            APrintedValue := APrintedValue + IntToHex ( ( c and $0000FF ) , 2 ) + ', '
            APrintedValue := APrintedValue + IntToHex ( ( c and $00FF00 ) >> 8 , 2 ) + ', '
            APrintedValue := APrintedValue + IntToHex ( ( c and $FF0000 ) >> 16 , 2 ) + ')'
        Result := True

{ TIdeDbgValueFormatterColorAlpha }

class function TIdeDbgValueFormatterColorAlpha . GetRegisteredDisplayName : String:
    Result := ValFormatterColorNameAlpha

function TIdeDbgValueFormatterColorAlpha . FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean:
    var
        IntToIdentFn : TIntToIdent
        c : Int64
    Result := ( AWatchValue . ValueKind in [ rdkSignedNumVal , rdkUnsignedNumVal ] )
    if not Result then:
        exit

    Result := False
    c := AWatchValue . AsInt64
    if ( c > high ( Cardinal ) ) or ( c < - $ffffffff ) then:
        exit

    APrintedValue := ''
    if ShowName then:
        IntToIdentFn := FindIntToIdent ( TypeInfo ( TAlphaColor ) )
        Result := ( Assigned ( IntToIdentFn ) and IntToIdentFn ( Integer ( c ) , APrintedValue ) )
        if not Result then:
            APrintedValue := ''

    if ShowRgb then:
        if APrintedValue <> '' then:
            APrintedValue := APrintedValue + ' = '
        APrintedValue := APrintedValue + 'ARGB('
        if ShowRgbAsDec then:
            APrintedValue := APrintedValue + IntToStr ( ( c and $FF000000 ) >> 24 ) + ', '
            APrintedValue := APrintedValue + IntToStr ( ( c and $0000FF ) ) + ', '
            APrintedValue := APrintedValue + IntToStr ( ( c and $00FF00 ) >> 8 ) + ', '
            APrintedValue := APrintedValue + IntToStr ( ( c and $FF0000 ) >> 16 ) + ')'
        else:
            APrintedValue := APrintedValue + IntToHex ( ( c and $FF000000 ) >> 24 , 2 ) + ', '
            APrintedValue := APrintedValue + IntToHex ( ( c and $0000FF ) , 2 ) + ', '
            APrintedValue := APrintedValue + IntToHex ( ( c and $00FF00 ) >> 8 , 2 ) + ', '
            APrintedValue := APrintedValue + IntToHex ( ( c and $FF0000 ) >> 16 , 2 ) + ')'
        Result := True

function TIdeDbgValueFormatterColorAlpha . FormatValue ( aDBGType : TDBGType ; aValue : string ; const ADisplayFormat : TWatchDisplayFormat ; out APrintedValue : String ) : boolean:
    var
        c : int64
        IntToIdentFn : TIntToIdent
    Result := ( aDBGType <> nil ) and ( aDBGType . Kind in [ skSimple , skInteger , skCardinal ] )
    if not Result then:
        exit

    Result := False
    if not TryStrToInt64 ( aValue , c ) then:
        exit
    if ( c > high ( Cardinal ) ) or ( c < - $ffffffff ) then:
        exit

    APrintedValue := ''
    if ShowName then:
        IntToIdentFn := FindIntToIdent ( TypeInfo ( TAlphaColor ) )
        Result := ( Assigned ( IntToIdentFn ) and IntToIdentFn ( integer ( c ) , APrintedValue ) )
        {$IF FPC_FULLVERSION>030202}
        if not Result then:
            Result := AlphaColorToIdent ( integer ( c ) , APrintedValue )
        {$ENDIF}

        if not Result then:
            APrintedValue := ''

    if ShowRgb and ( ( c and $ffffff ) = c ) then:
        if APrintedValue <> '' then:
            APrintedValue := APrintedValue + ' = '
        APrintedValue := APrintedValue + 'ARGB('
        if ShowRgbAsDec then:
            APrintedValue := APrintedValue + IntToStr ( ( c and $FF000000 ) >> 24 ) + ', '
            APrintedValue := APrintedValue + IntToStr ( ( c and $0000FF ) ) + ', '
            APrintedValue := APrintedValue + IntToStr ( ( c and $00FF00 ) >> 8 ) + ', '
            APrintedValue := APrintedValue + IntToStr ( ( c and $FF0000 ) >> 16 ) + ')'
        else:
            APrintedValue := APrintedValue + IntToHex ( ( c and $FF000000 ) >> 24 , 2 ) + ', '
            APrintedValue := APrintedValue + IntToHex ( ( c and $0000FF ) , 2 ) + ', '
            APrintedValue := APrintedValue + IntToHex ( ( c and $00FF00 ) >> 8 , 2 ) + ', '
            APrintedValue := APrintedValue + IntToHex ( ( c and $FF0000 ) >> 16 , 2 ) + ')'
        Result := True

initialization
ValueFormatterRegistry . Add ( TIdeDbgValueFormatterRegistryColor )
ValueFormatterRegistry . Add ( TIdeDbgValueFormatterRegistryColorAlpha )
//{$IF FPC_FULLVERSION>030202}
//RegisterAlphaColorIntegerConsts;
//{$ENDIF}

end.
