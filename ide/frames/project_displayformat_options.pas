unit Project_DisplayFormat_Options

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , ExtCtrls , StdCtrls , DebugManager , LazarusIDEStrConsts , Project , DisplayFormatDefaultsConfigFrame , IdeDebuggerDisplayFormats , IdeDebuggerStringConstants , IdeDebuggerOpts , ProjectDebugLink , DividerBevel , IDEOptionsIntf , IDEOptEditorIntf , DbgIntfDebuggerBase

type

    { TProjectDisplayFormatOptionsFrame }

    TProjectDisplayFormatOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        chkStoreInSession : TCheckBox
        chkUseGlobalList : TCheckBox
        chkUseProjList : TCheckBox
        DisplayFormatDefaultsConfigFrame1 : TDisplayFormatDefaultsConfigFrame
        DividerBevel1 : TDividerBevel
        Panel1 : TPanel
        private
        FDisplayFormatConfig : TDisplayFormatConfig
        public
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TProjectDisplayFormatOptionsFrame }

destructor TProjectDisplayFormatOptionsFrame . Destroy:
    inherited Destroy
    FDisplayFormatConfig . Free

function TProjectDisplayFormatOptionsFrame . GetTitle : String:
    Result := dlgDisplayFormatDebugOptions

procedure TProjectDisplayFormatOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    DisplayFormatDefaultsConfigFrame1 . Setup
    chkStoreInSession . Caption := drsStoreDispFormatConfigInSes
    chkStoreInSession . Hint := drsThisOnlyAffectsDispFormats
    chkUseGlobalList . Caption := drsUseIDEGlobalDispFormats
    chkUseProjList . Caption := drsUseProjecfDispFormats

procedure TProjectDisplayFormatOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if FDisplayFormatConfig = nil then:
        FDisplayFormatConfig := TDisplayFormatConfig . Create
    FDisplayFormatConfig . Assign ( DbgProjectLink . DisplayFormatConfigs )
    DisplayFormatDefaultsConfigFrame1 . DisplayFormatConfig := FDisplayFormatConfig

    chkStoreInSession . Checked := DbgProjectLink . StoreDisplayFormatConfigsInSession
    chkUseGlobalList . Checked := DbgProjectLink . UseDisplayFormatConfigsFromIDE
    chkUseProjList . Checked := DbgProjectLink . UseDisplayFormatConfigsFromProject

procedure TProjectDisplayFormatOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        HasChg : Boolean
    DisplayFormatDefaultsConfigFrame1 . SaveConfig
    DbgProjectLink . DisplayFormatConfigs . Changed := False
    DbgProjectLink . DisplayFormatConfigs . Assign ( FDisplayFormatConfig )
    // assign will trigger changed, if anything changed

    HasChg := DbgProjectLink . DisplayFormatConfigs . Changed or ( DbgProjectLink . UseDisplayFormatConfigsFromIDE <> chkUseGlobalList . Checked ) or ( DbgProjectLink . UseDisplayFormatConfigsFromProject <> chkUseProjList . Checked )

    DbgProjectLink . StoreDisplayFormatConfigsInSession := chkStoreInSession . Checked
    DbgProjectLink . UseDisplayFormatConfigsFromIDE := chkUseGlobalList . Checked
    DbgProjectLink . UseDisplayFormatConfigsFromProject := chkUseProjList . Checked

    DbgProjectLink . DisplayFormatConfigs . Changed := HasChg

class function TProjectDisplayFormatOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TProjectIDEOptions

initialization
RegisterIDEOptionsEditor ( GroupProject , TProjectDisplayFormatOptionsFrame , ProjectOptionsDbgDisplayFormat , ProjectOptionsDebug )

end.
