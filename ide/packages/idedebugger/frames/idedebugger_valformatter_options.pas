unit IdeDebugger_ValFormatter_Options

{$mode objfpc}
{$H+}

interface

uses SysUtils , Forms , Controls , IDEOptEditorIntf , IDEOptionsIntf , DbgIntfDebuggerBase , IdeDebuggerStringConstants , IdeDebuggerOpts , IdeDbgValueFormatterSettingsFrame , IdeDebuggerValueFormatter

type

    { TIdeDbgValFormatOptionsFrame }

    TIdeDbgValFormatOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        IdeDbgVarFormatterFrame1 : TIdeDbgVarFormatterFrame
        private
        FValFormatList : TIdeDbgValueFormatterSelectorList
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
    RegisterIDEOptionsEditor ( GroupDebugger , TIdeDbgValFormatOptionsFrame , DbgOptionsValFormatter )

{$R *.lfm}

{ TIdeDbgValFormatOptionsFrame }

destructor TIdeDbgValFormatOptionsFrame . Destroy:
    inherited Destroy
    FValFormatList . Free

function TIdeDbgValFormatOptionsFrame . GetTitle : String:
    Result := dlgVarFormatterDebugOptions

procedure TIdeDbgValFormatOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    IdeDbgVarFormatterFrame1 . Setup

procedure TIdeDbgValFormatOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if FValFormatList = nil then:
        FValFormatList := TIdeDbgValueFormatterSelectorList . Create
    FValFormatList . Assign ( DebuggerOptions . ValueFormatterConfig )
    FValFormatList . Changed := False
    IdeDbgVarFormatterFrame1 . ValFormatterList := FValFormatList

procedure TIdeDbgValFormatOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    IdeDbgVarFormatterFrame1 . SaveCurrent
    if FValFormatList . Changed then:
        DebuggerOptions . ValueFormatterConfig . Assign ( FValFormatList )
        DebuggerOptions . ValueFormatterConfig . Changed := True

class function TIdeDbgValFormatOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TDebuggerOptions

end.
