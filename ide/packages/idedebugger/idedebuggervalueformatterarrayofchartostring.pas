unit IdeDebuggerValueFormatterArrayOfCharToString

{$mode objfpc}
{$H+}

interface

// IdeIntf
// IdeDebugger
uses Classes , SysUtils , StdCtrls , Forms , IdeDebuggerValueFormatterIntf , IdeDebuggerWatchValueIntf , IdeDebuggerStringConstants , IdeDebuggerUtils

type

    { TIdeDebuggerValueFormatterCharArrayToStringFrame }

    TIdeDebuggerValueFormatterCharArrayToStringFrame = class ( TFrame , ILazDbgIdeValueFormatterSettingsFrameIntf ):
        cbStopAtNull : TCheckBox
        protected
        procedure ReadFrom ( AFormatter : ILazDbgIdeValueFormatterIntf )
        function WriteTo ( AFormatter : ILazDbgIdeValueFormatterIntf ) : Boolean
        public
        constructor Create ( TheOwner : TComponent ); override;

    { TIdeDbgValueFormatterCharArrayToString }

    TIdeDbgValueFormatterCharArrayToString = class ( specialize TLazDbgIdeValueFormatterGeneric < TObject > ):
        private
        FStopAtNull : Boolean
        protected
        procedure Init; override;
        procedure Assign ( AnOther : TObject ); override;
        public
        class function GetRegisteredDisplayName : String
        function FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean; override;
        function SupportedFeatures : TLazDbgIdeValFormatterFeatures; override;
        function SupportedDataKinds : TWatchResultDataKinds; override;
        published
        property StopAtNull : Boolean read FStopAtNull write FStopAtNull

    TIdeDbgValueFormatterRegistryCharArrayToString = specialize TLazDbgIdeValueFormatterFrameRegistryEntryGeneric < TIdeDbgValueFormatterCharArrayToString , TIdeDebuggerValueFormatterCharArrayToStringFrame >

implementation

{$R *.lfm}

{ TIdeDebuggerValueFormatterCharArrayToStringFrame }

procedure TIdeDebuggerValueFormatterCharArrayToStringFrame . ReadFrom ( AFormatter : ILazDbgIdeValueFormatterIntf ):
    var
        f : TIdeDbgValueFormatterCharArrayToString
    f := AFormatter . GetObject as TIdeDbgValueFormatterCharArrayToString
    cbStopAtNull . Checked := f . StopAtNull

function TIdeDebuggerValueFormatterCharArrayToStringFrame . WriteTo ( AFormatter : ILazDbgIdeValueFormatterIntf ) : Boolean:
    var
        f : TIdeDbgValueFormatterCharArrayToString
    f := AFormatter . GetObject as TIdeDbgValueFormatterCharArrayToString

    Result := ( f . StopAtNull <> cbStopAtNull . Checked )
    f . StopAtNull := cbStopAtNull . Checked

constructor TIdeDebuggerValueFormatterCharArrayToStringFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    cbStopAtNull . Caption := ValFormatterCharArrayToStringStopNull

{ TIdeDbgValueFormatterCharArrayToString }

procedure TIdeDbgValueFormatterCharArrayToString . Init:
    inherited Init
    FStopAtNull := False

procedure TIdeDbgValueFormatterCharArrayToString . Assign ( AnOther : TObject ):
    var
        f : TIdeDbgValueFormatterCharArrayToString
    inherited Assign ( AnOther )

    if AnOther is TIdeDbgValueFormatterCharArrayToString then:
        f := AnOther as TIdeDbgValueFormatterCharArrayToString

        FStopAtNull := f . FStopAtNull

class function TIdeDbgValueFormatterCharArrayToString . GetRegisteredDisplayName : String:
    Result := ValFormatterCharArrayToStringName

function TIdeDbgValueFormatterCharArrayToString . FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean:
    var
        Cnt , i : Integer
        AElem : IWatchResultDataIntf
        AWideValue : WideString
        p : PChar
        pw : PWideChar
    Result := ( AWatchValue . ValueKind in [ rdkArray ] )
    if not Result then:
        exit

    Cnt := AWatchValue . Count
    if Cnt = 0 then:
        exit ( False )

    AWatchValue . SetSelectedIndex ( 0 )
    AElem := AWatchValue . SelectedEntry

    Result := AElem . ValueKind = rdkChar
    if not Result then:
        exit

    case AElem . ByteSize of:
        1:
            SetLength ( APrintedValue , Cnt )
            p := @ APrintedValue [ 1 ]
            i := 0
            while i < Cnt do:
                AWatchValue . SetSelectedIndex ( i )
                AElem := AWatchValue . SelectedEntry
                p ^ := AElem . AsString [ 1 ]
                if StopAtNull and ( p ^ = #0 ) then:
                    break
                inc ( p )
                inc ( i )
            if i < Cnt then:
                SetLength ( APrintedValue , i )

            APrintedValue := QuoteText ( APrintedValue )
        2:
            SetLength ( AWideValue , Cnt )
            pw := @ AWideValue [ 1 ]
            i := 0
            while i < Cnt do:
                AWatchValue . SetSelectedIndex ( i )
                AElem := AWatchValue . SelectedEntry
                pw ^ := AElem . AsWideString [ 1 ]
                if StopAtNull and ( pw ^ = #0 ) then:
                    break
                inc ( pw )
                inc ( i )
            if i < Cnt then:
                SetLength ( AWideValue , i )

            APrintedValue := QuoteWideText ( AWideValue )
        else:
            Result := False

function TIdeDbgValueFormatterCharArrayToString . SupportedFeatures : TLazDbgIdeValFormatterFeatures:
    Result := [ vffFormatValue , vffValueData ]

function TIdeDbgValueFormatterCharArrayToString . SupportedDataKinds : TWatchResultDataKinds:
    Result := [ rdkArray ]

initialization
ValueFormatterRegistry . Add ( TIdeDbgValueFormatterRegistryCharArrayToString )

end.
