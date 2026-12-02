unit IdeDebugger_DisplayFormat_Options

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , IDEOptEditorIntf , IDEOptionsIntf , DbgIntfDebuggerBase , DisplayFormatConfigFrame , DisplayFormatDefaultsConfigFrame , IdeDebuggerDisplayFormats , IdeDebuggerStringConstants , IdeDebuggerOpts

type

    { TIdeDbgDisplayFormatOptionsFrame }

    TIdeDbgDisplayFormatOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        DisplayFormatDefaultsConfigFrame1 : TDisplayFormatDefaultsConfigFrame
        private
        FDisplayFormatConfig : TDisplayFormatConfig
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
    RegisterIDEOptionsEditor ( GroupDebugger , TIdeDbgDisplayFormatOptionsFrame , DbgOptionsDispFormat )

{$R *.lfm}

{ TIdeDbgDisplayFormatOptionsFrame }

destructor TIdeDbgDisplayFormatOptionsFrame . Destroy:
    inherited Destroy
    FDisplayFormatConfig . Free

function TIdeDbgDisplayFormatOptionsFrame . GetTitle : String:
    Result := dlgDisplayFormatDebugOptions

procedure TIdeDbgDisplayFormatOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    DisplayFormatDefaultsConfigFrame1 . ShowOverrideChecks := False
    DisplayFormatDefaultsConfigFrame1 . Setup

procedure TIdeDbgDisplayFormatOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if FDisplayFormatConfig = nil then:
        FDisplayFormatConfig := TDisplayFormatConfig . Create
    FDisplayFormatConfig . Assign ( DebuggerOptions . DisplayFormatConfigs )
    DisplayFormatDefaultsConfigFrame1 . DisplayFormatConfig := FDisplayFormatConfig

procedure TIdeDbgDisplayFormatOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    DisplayFormatDefaultsConfigFrame1 . SaveConfig
    DebuggerOptions . DisplayFormatConfigs . Changed := False
    DebuggerOptions . DisplayFormatConfigs . Assign ( FDisplayFormatConfig )
    // assign will trigger changed, if anything changed

    // trigger chnage notification
    DebuggerOptions . DisplayFormatConfigs . Changed := DebuggerOptions . DisplayFormatConfigs . Changed

class function TIdeDbgDisplayFormatOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TDebuggerOptions

end.
