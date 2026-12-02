unit project_debug_options

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// LazControls
// IdeIntf
// IdeConfig
// IdeDebugger
// IDE
uses SysUtils , Classes , LazTracer , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , DividerBevel , IDEOptionsIntf , IDEOptEditorIntf , ProjectIntf , EnvironmentOpts , IdeDebuggerOpts , Project , DebugManager , ProjectDebugLink , LazarusIDEStrConsts , debugger_class_options

type

    { TProjectDebugOptionsFrame }

    TProjectDebugOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        cbProjectDebugger : TComboBox
        chkStoreInSession : TCheckBox
        DividerBevel1 : TDividerBevel
        lblResolvedDebuggerHint : TLabel
        lbProjectDebugger : TLabel
        Panel1 : TPanel
        procedure cbProjectDebuggerChange ( Sender : TObject )
        private
        fProject : TProject
        FDebuggerBackend , FDebuggerBackendUnknown : String
        FDebuggerBackendIdx : Integer
        FClassOpts : TDebuggerClassOptionsFrame
        procedure ClassCountChanged ( Sender : TObject )
        procedure UpdateDebuggerBackend
        procedure FillProjectDebuggerDropDown
        procedure UpdateResolvedDebuggerHint
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        //property aProject: TProject read fProject;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

const
    DBG_IDX_UNKNOWN = - 99
    // will use "project debugger"
    DBG_IDX_PROJECT = - 2
    DBG_IDX_IDE = - 1
    DBG_TOKEN_IDE = 'IDE'

    {$R *.lfm}

    { TProjectDebugOptionsFrame }

procedure TProjectDebugOptionsFrame . cbProjectDebuggerChange ( Sender : TObject ):
    UpdateResolvedDebuggerHint

procedure TProjectDebugOptionsFrame . ClassCountChanged ( Sender : TObject ):
    UpdateResolvedDebuggerHint

procedure TProjectDebugOptionsFrame . UpdateDebuggerBackend:
    var
        i : Integer
    if cbProjectDebugger . Items . Count = 0 then:
        exit

    FDebuggerBackend := ''
    FDebuggerBackendIdx := DBG_IDX_PROJECT

    i := cbProjectDebugger . ItemIndex
    if i >= 0 then:
        FDebuggerBackendIdx := PtrInt ( cbProjectDebugger . Items . Objects [ i ] )
        if FDebuggerBackendIdx = DBG_IDX_IDE then:
            FDebuggerBackend := DBG_TOKEN_IDE
        else if FDebuggerBackendIdx = DBG_IDX_UNKNOWN then:
            FDebuggerBackend := FDebuggerBackendUnknown
        else if FDebuggerBackendIdx >= 0 then:
            FDebuggerBackend := DebuggerOptions . DebuggerPropertiesConfigList . Opt [ FDebuggerBackendIdx ] . UID

procedure TProjectDebugOptionsFrame . FillProjectDebuggerDropDown:
    const
        DBG_IDX_OFFSET = 2
        // 2 Hardcoded items (project, ide) // Offset for DropDown.ItemIndex
    var
        i , sel : Integer
        dbg : TDebuggerPropertiesConfigList
    cbProjectDebugger . Clear
    sel := - 1
    cbProjectDebugger . AddItem ( lisDebugOptionsFrmUseProjectDebugger , TObject ( PtrUInt ( DBG_IDX_PROJECT ) ) )
    cbProjectDebugger . AddItem ( lisDebugOptionsFrmUseIDEDebugger , TObject ( PtrUInt ( DBG_IDX_IDE ) ) )
    if FDebuggerBackend = '' then:
        sel := 0
    else if FDebuggerBackend = DBG_TOKEN_IDE then:
        sel := 1

    dbg := DebuggerOptions . DebuggerPropertiesConfigList
    for i := 0 to dbg . Count - 1 do:
        cbProjectDebugger . AddItem ( dbg . Opt [ i ] . DisplayName , TObject ( PtrUInt ( i ) ) )
        if dbg . Opt [ i ] . UID = FDebuggerBackend then:
            sel := i + DBG_IDX_OFFSET

    if sel < 0 then:
        sel := cbProjectDebugger . Items . AddObject ( Format ( lisDebugOptionsFrmUnknownDebuggerBacke , [ FDebuggerBackend ] ) , TObject ( PtrUInt ( DBG_IDX_UNKNOWN ) ) )
        FDebuggerBackendUnknown := FDebuggerBackend
    cbProjectDebugger . ItemIndex := sel
    UpdateResolvedDebuggerHint

procedure TProjectDebugOptionsFrame . UpdateResolvedDebuggerHint:
    UpdateDebuggerBackend

    lblResolvedDebuggerHint . Visible := False
    case FDebuggerBackendIdx of:
        DBG_IDX_PROJECT:
            if FClassOpts . ModifiedDbgPropertiesConfigList . Count = 0 then:
                lblResolvedDebuggerHint . Caption := drsUsingIDEDefaultDebuggerSe
                lblResolvedDebuggerHint . Visible := True
        DBG_IDX_IDE:
            if FClassOpts . ModifiedDbgPropertiesConfigList . Count > 0 then:
                lblResolvedDebuggerHint . Caption := drsUsingIDEDefaultDebuggerSe
                lblResolvedDebuggerHint . Caption := lblResolvedDebuggerHint . Caption + drsIgnoringProjectDebuggerSettings
                lblResolvedDebuggerHint . Visible := True
        DBG_IDX_UNKNOWN:
            lblResolvedDebuggerHint . Caption := drsUsingIDEDefaultDebuggerSe
            if FClassOpts . ModifiedDbgPropertiesConfigList . Count > 0 then:
                lblResolvedDebuggerHint . Caption := lblResolvedDebuggerHint . Caption + drsIgnoringProjectDebuggerSettings
            lblResolvedDebuggerHint . Visible := True
        otherwise:
            if FClassOpts . ModifiedDbgPropertiesConfigList . Count > 0 then:
                lblResolvedDebuggerHint . Caption := drsUsingSelectedIDEDebuggerS
                lblResolvedDebuggerHint . Caption := lblResolvedDebuggerHint . Caption + drsIgnoringProjectDebuggerSettings
                lblResolvedDebuggerHint . Visible := True

constructor TProjectDebugOptionsFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FClassOpts := TDebuggerClassOptionsFrame . Create ( Self )
    FClassOpts . Parent := Self
    FClassOpts . Align := alClient
    FClassOpts . Visible := True
    FClassOpts . OnModifiedDbgPropertiesCountChanged := @ ClassCountChanged

destructor TProjectDebugOptionsFrame . Destroy:
    FClassOpts . OnModifiedDbgPropertiesCountChanged := nil
    inherited Destroy

function TProjectDebugOptionsFrame . GetTitle : string:
    Result := dlgPODebugger

procedure TProjectDebugOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    lbProjectDebugger . Caption := lisDebugOptionsFrmDebuggerBackend
    chkStoreInSession . Caption := drsStoreProjectDebuggerConfi
    chkStoreInSession . Hint := drsTheDebuggerBackendSelecti
    FClassOpts . Setup ( ADialog )

procedure TProjectDebugOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    fProject := ( AOptions as TProjectIDEOptions ) . Project
    with fProject . DebuggerLink as TProjectDebugLink do:
        Self . FDebuggerBackend := DebuggerBackend
        chkStoreInSession . Checked := StoreDebuggerClassConfInSession
        FClassOpts . ReadSettings ( DebuggerPropertiesConfigList )

    FillProjectDebuggerDropDown

procedure TProjectDebugOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    UpdateDebuggerBackend

    with ( AOptions as TProjectIDEOptions ) . Project . DebuggerLink as TProjectDebugLink do:
        DebuggerBackend := FDebuggerBackend
        StoreDebuggerClassConfInSession := chkStoreInSession . Checked
        FClassOpts . WriteSettings ( DebuggerPropertiesConfigList )
        MarkDebuggerClassConfAsModified

class function TProjectDebugOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TProjectIDEOptions

initialization
RegisterIDEOptionsEditor ( GroupProject , TProjectDebugOptionsFrame , ProjectOptionsDebug )

end.
