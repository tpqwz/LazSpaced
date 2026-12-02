unit Project_ValConv_Options

{$mode objfpc}
{$H+}

interface

// LCL
// LazControls
// BuildIntf
// IdeIntf
// DebuggerIntf
// IdeDebugger
// IDE
uses SysUtils , Classes , Forms , ExtCtrls , StdCtrls , DividerBevel , IDEOptionsIntf , IDEOptEditorIntf , DbgIntfDebuggerBase , IdeDebuggerStringConstants , IdeDbgValueConverterSettingsFrame , IdeDebuggerOpts , IdeDebuggerBackendValueConv , ProjectDebugLink , Project , DebugManager , LazarusIDEStrConsts

type

    { TIdeProjectValConvOptionsFrame }

    TIdeProjectValConvOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        chkUseProjList : TCheckBox
        chkUseGlobalList : TCheckBox
        chkStoreInSession : TCheckBox
        DbgValConvFrame1 : TIdeDbgValConvFrame
        DividerBevel1 : TDividerBevel
        Panel1 : TPanel
        private
        FValConvList : TIdeDbgValueConvertSelectorList
        public
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TIdeProjectValConvOptionsFrame }

destructor TIdeProjectValConvOptionsFrame . Destroy:
    inherited Destroy
    FValConvList . Free

function TIdeProjectValConvOptionsFrame . GetTitle : String:
    Result := dlgBackConvOptDebugOptions

procedure TIdeProjectValConvOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    DbgValConvFrame1 . Setup
    chkStoreInSession . Caption := drsStoreConverterConfigInSes
    chkStoreInSession . Hint := drsThisOnlyAffectsTheListOfC
    chkUseGlobalList . Caption := drsUseTheIDEGlobalListOfConv
    chkUseProjList . Caption := drsUseTheProjectListOfConver

procedure TIdeProjectValConvOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if FValConvList = nil then:
        FValConvList := TIdeDbgValueConvertSelectorList . Create
    FValConvList . Assign ( DbgProjectLink . BackendConverterConfig )
    FValConvList . Changed := False
    DbgValConvFrame1 . ValConvList := FValConvList

    chkStoreInSession . Checked := DbgProjectLink . StoreBackendConverterConfigInSession
    chkUseGlobalList . Checked := DbgProjectLink . UseBackendConverterFromIDE
    chkUseProjList . Checked := DbgProjectLink . UseBackendConverterFromProject

procedure TIdeProjectValConvOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    DbgValConvFrame1 . SaveCurrent

    DbgProjectLink . StoreBackendConverterConfigInSession := chkStoreInSession . Checked
    DbgProjectLink . UseBackendConverterFromIDE := chkUseGlobalList . Checked
    DbgProjectLink . UseBackendConverterFromProject := chkUseProjList . Checked

    if FValConvList . Changed then:
        DbgProjectLink . BackendConverterConfig . Assign ( FValConvList )
        DbgProjectLink . BackendConverterConfig . Changed := True

class function TIdeProjectValConvOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TProjectIDEOptions

initialization
RegisterIDEOptionsEditor ( GroupProject , TIdeProjectValConvOptionsFrame , ProjectOptionsDbgValueConvert , ProjectOptionsDebug )

end.
