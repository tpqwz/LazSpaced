unit IdeDebuggerValueFormatterDisplayFormat

{$mode objfpc}
{$H+}

interface

// IdeIntf
// LazUtils
// IdeDebugger
uses Classes , SysUtils , Forms , Controls , ActnList , ExtCtrls , StdCtrls , DisplayFormatConfigFrame , IdeDebuggerDisplayFormats , IdeDebuggerValueFormatterIntf , IdeDebuggerWatchValueIntf , Laz2_XMLCfg , IdeDebuggerStringConstants

type

    { TIdeDebuggerValueFormatterDisplayFormatFrame }

    TIdeDebuggerValueFormatterDisplayFormatFrame = class ( TFrame , ILazDbgIdeValueFormatterSettingsFrameIntf ):
        cbOverrideWatch : TCheckBox
        DisplayFormatFrame1 : TDisplayFormatFrame
        Panel1 : TPanel
        protected
        procedure ReadFrom ( AFormatter : ILazDbgIdeValueFormatterIntf )
        function WriteTo ( AFormatter : ILazDbgIdeValueFormatterIntf ) : Boolean
        public
        constructor Create ( TheOwner : TComponent ); override;

    { TIdeDbgValueFormatterDisplayFormat }

    TIdeDbgValueFormatterDisplayFormat = class ( specialize TLazDbgIdeValueFormatterGeneric < TObject > , ILazDbgIdeValueFormatterConfigStorageIntf ):
        private
        FDisplayFormat : TWatchDisplayFormat
        FOverrideWatch : boolean
        protected
        procedure Init; override;
        procedure Assign ( AnOther : TObject ); override;
        public
        class function GetRegisteredDisplayName : String
        function FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean; override;
        experimental

        //    function SupportedDataKinds: TWatchResultDataKinds; override;
        function SupportedFeatures : TLazDbgIdeValFormatterFeatures; override;
        procedure LoadDataFromXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )
        published
        property OverrideWatch : boolean read FOverrideWatch write FOverrideWatch

    TIdeDbgValueFormatterRegistryDisplayFormat = specialize TLazDbgIdeValueFormatterFrameRegistryEntryGeneric < TIdeDbgValueFormatterDisplayFormat , TIdeDebuggerValueFormatterDisplayFormatFrame >

implementation

{$R *.lfm}

{ TIdeDebuggerValueFormatterDisplayFormatFrame }

procedure TIdeDebuggerValueFormatterDisplayFormatFrame . ReadFrom ( AFormatter : ILazDbgIdeValueFormatterIntf ):
    var
        vf : TIdeDbgValueFormatterDisplayFormat
    vf := TIdeDbgValueFormatterDisplayFormat ( AFormatter . GetObject )
    cbOverrideWatch . Checked := vf . OverrideWatch
    DisplayFormatFrame1 . DisplayFormat := vf . FDisplayFormat
    DisplayFormatFrame1 . SelectDefaultButton

function TIdeDebuggerValueFormatterDisplayFormatFrame . WriteTo ( AFormatter : ILazDbgIdeValueFormatterIntf ) : Boolean:
    var
        vf : TIdeDbgValueFormatterDisplayFormat
        df : TWatchDisplayFormat
    vf := TIdeDbgValueFormatterDisplayFormat ( AFormatter . GetObject )
    df := DisplayFormatFrame1 . DisplayFormat
    Result := ( vf . FDisplayFormat <> df ) or ( vf . OverrideWatch <> cbOverrideWatch . Checked )

    vf . OverrideWatch := cbOverrideWatch . Checked
    vf . FDisplayFormat := df

constructor TIdeDebuggerValueFormatterDisplayFormatFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    DisplayFormatFrame1 . Setup
    DisplayFormatFrame1 . ShowCurrent := False
    DisplayFormatFrame1 . ShowAll := True
    DisplayFormatFrame1 . AllowMultiTabs := True
    DisplayFormatFrame1 . ShowExtraSettings := False
    DisplayFormatFrame1 . ShowArrayNavBarOpts := True
    DisplayFormatFrame1 . ShowMemDump := False
    DisplayFormatFrame1 . ShowOverrideChecks := True

    cbOverrideWatch . Caption := 'Override watch settings'

{ TIdeDbgValueFormatterDisplayFormat }

procedure TIdeDbgValueFormatterDisplayFormat . Init:
    FDisplayFormat := DefaultWatchDisplayFormat
    FOverrideWatch := False

procedure TIdeDbgValueFormatterDisplayFormat . Assign ( AnOther : TObject ):
    var
        f : TIdeDbgValueFormatterDisplayFormat
    inherited Assign ( AnOther )
    if AnOther is TIdeDbgValueFormatterDisplayFormat then:
        f := AnOther as TIdeDbgValueFormatterDisplayFormat

        FDisplayFormat := f . FDisplayFormat
        FOverrideWatch := f . FOverrideWatch

class function TIdeDbgValueFormatterDisplayFormat . GetRegisteredDisplayName : String:
    Result := optDispGutterCustomDisplayformat

function TIdeDbgValueFormatterDisplayFormat . FormatValue ( AWatchValue : IWatchResultDataIntf ; const ADisplayFormat : TWatchDisplayFormat ; AWatchResultPrinter : IWatchResultPrinter ; out APrintedValue : String ) : Boolean:
    var
        d : TWatchDisplayFormat
    Result := True
    if FOverrideWatch then:
        d := FDisplayFormat
        d . CopyInheritedFrom ( ADisplayFormat )
    else:
        d := ADisplayFormat
        d . CopyInheritedFrom ( FDisplayFormat )
    APrintedValue := AWatchResultPrinter . PrintWatchValue ( AWatchValue , d , [ wpfUseCurrentValueFormatterList ] )

function TIdeDbgValueFormatterDisplayFormat . SupportedFeatures : TLazDbgIdeValFormatterFeatures:
    Result := [ vffFormatValue , vffValueData , vffSkipOnRecursion , vffPreventOrigValue ]

procedure TIdeDbgValueFormatterDisplayFormat . LoadDataFromXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string ):
    LoadDisplayFormatFromXMLConfig ( AConfig , APath + 'DispFormat/' , FDisplayFormat )

procedure TIdeDbgValueFormatterDisplayFormat . SaveDataToXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string ):
    SaveDisplayFormatToXMLConfig ( AConfig , APath + 'DispFormat/' , FDisplayFormat )

initialization
ValueFormatterRegistry . Add ( TIdeDbgValueFormatterRegistryDisplayFormat )

end.
