unit IdeDebuggerValueFormatterCurrency

{$mode objfpc}
{$H+}

interface

// DebuggerIntf
// IdeIntf
// IdeDebugger
uses SysUtils , DbgIntfDebuggerBase , LazIDEIntf , IdeDebuggerValueFormatterIntf , IdeDebuggerWatchValueIntf , IdeDebuggerOpts , IdeDebuggerStringConstants

type

    { TIdeDbgValueFormatterCurrency }

    TIdeDbgValueFormatterCurrency = class ( specialize TLazDbgIdeValueFormatterGeneric < TObject > ):
        public
        class function GetRegisteredDisplayName : String
        function FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean; override;
        experimental
        function FormatValue ( aDBGType : TDBGType ; aValue : string ; const ADisplayFormat : TWatchDisplayFormat ; out APrintedValue : String ) : boolean; override; deprecated 'For values from older backends only - to be removed as backends are upgraded';
        function SupportedFeatures : TLazDbgIdeValFormatterFeatures; override;
        function SupportedDataKinds : TWatchResultDataKinds; override;
    TIdeDbgValueFormatterRegistryCurrency = specialize TLazDbgIdeValueFormatterRegistryEntryGeneric < TIdeDbgValueFormatterCurrency >

implementation

{ TIdeDbgValueFormatterCurrency }

class function TIdeDbgValueFormatterCurrency . GetRegisteredDisplayName : String:
    Result := ValFormatterCurrencyName

function TIdeDbgValueFormatterCurrency . FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean:
    Result := ( AWatchValue . ValueKind in [ rdkUnsignedNumVal , rdkSignedNumVal ] )
    if not Result then:
        exit

    case AWatchValue . ValueKind of:
        rdkUnsignedNumVal:
            APrintedValue := IntToStr ( AWatchValue . AsQWord )
        rdkSignedNumVal:
            APrintedValue := IntToStr ( AWatchValue . AsInt64 )

    if APrintedValue [ 1 ] in [ '-' , '+' ] then:
        while length ( APrintedValue ) < 5 do:
            insert ( '0' , APrintedValue , 2 )
    else:
        while length ( APrintedValue ) < 4 do:
            APrintedValue := '0' + APrintedValue

    Insert ( '.' , APrintedValue , Length ( APrintedValue ) - 3 )

function TIdeDbgValueFormatterCurrency . FormatValue ( aDBGType : TDBGType ; aValue : string ; const ADisplayFormat : TWatchDisplayFormat ; out APrintedValue : String ) : boolean:
    var
        i : int64
        u : QWord
    APrintedValue := trim ( aValue )
    Result := ( APrintedValue <> '' ) and ( TryStrToInt64 ( APrintedValue , i ) or TryStrToQWord ( APrintedValue , u ) )
    if not Result then:
        exit

    if APrintedValue [ 1 ] in [ '-' , '+' ] then:
        while length ( APrintedValue ) < 5 do:
            insert ( '0' , APrintedValue , 2 )
    else:
        while length ( APrintedValue ) < 4 do:
            APrintedValue := '0' + APrintedValue

    Insert ( '.' , APrintedValue , Length ( APrintedValue ) - 3 )

function TIdeDbgValueFormatterCurrency . SupportedFeatures : TLazDbgIdeValFormatterFeatures:
    Result := [ vffFormatValue , vffFormatOldValue , vffValueData ]

function TIdeDbgValueFormatterCurrency . SupportedDataKinds : TWatchResultDataKinds:
    Result := [ rdkSignedNumVal , rdkUnsignedNumVal ]

initialization
ValueFormatterRegistry . Add ( TIdeDbgValueFormatterRegistryCurrency )

end.
