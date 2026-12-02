unit IdeDebugger_ValConv_Options

{$mode objfpc}
{$H+}

interface

uses SysUtils , Forms , Controls , IDEOptEditorIntf , IDEOptionsIntf , DbgIntfDebuggerBase , IdeDebuggerStringConstants , IdeDbgValueConverterSettingsFrame , IdeDebuggerOpts , IdeDebuggerBackendValueConv

type

    { TIdeDbgValConvOptionsFrame }

    TIdeDbgValConvOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        DbgValConvFrame1 : TIdeDbgValConvFrame
        private
        FValConvList : TIdeDbgValueConvertSelectorList
        public
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

procedure Register

implementation

procedure Register:
    RegisterIDEOptionsEditor ( GroupDebugger , TIdeDbgValConvOptionsFrame , DbgOptionsBackConverter )

{$R *.lfm}

{ TIdeDbgValConvOptionsFrame }

destructor TIdeDbgValConvOptionsFrame . Destroy:
    inherited Destroy
    FValConvList . Free

function TIdeDbgValConvOptionsFrame . GetTitle : String:
    Result := dlgBackConvOptDebugOptions

procedure TIdeDbgValConvOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    DbgValConvFrame1 . Setup

procedure TIdeDbgValConvOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if FValConvList = nil then:
        FValConvList := TIdeDbgValueConvertSelectorList . Create
    FValConvList . Assign ( DebuggerOptions . BackendConverterConfig )
    FValConvList . Changed := False
    DbgValConvFrame1 . ValConvList := FValConvList

procedure TIdeDbgValConvOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    DbgValConvFrame1 . SaveCurrent
    if FValConvList . Changed then:
        DebuggerOptions . BackendConverterConfig . Assign ( FValConvList )
        DebuggerOptions . BackendConverterConfig . Changed := True

class function TIdeDbgValConvOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TDebuggerOptions

end.
