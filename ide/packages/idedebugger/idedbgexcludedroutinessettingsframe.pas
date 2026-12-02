unit IdeDbgExcludedRoutinesSettingsFrame

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , ExtCtrls , StdCtrls , Dialogs , IDEOptEditorIntf , IDEOptionsIntf , xregexpr , IdeDebuggerStringConstants , LazDebuggerIntfExcludedRoutines , IdeDbgConfigItemCheckListBoxFrame , IdeDebuggerExcludedRoutines , IdeDebuggerOpts , ProjectDebugLink , Project

type

    { TIdeDbgExcludedRoutineConfFrame }

    TIdeDbgExcludedRoutineConfFrame = class ( TFrame ):
        chkStoreInSession : TCheckBox
        chkUseGlobalList : TCheckBox
        chkUseProjList : TCheckBox
        dropPath : TComboBox
        dropFunc : TComboBox
        EdName : TEdit
        EdPath : TEdit
        IdeDbgConfigItemCheckListFrame1 : TIdeDbgConfigItemCheckListFrame
        lbWarn1 : TLabel
        lbWarn2 : TLabel
        lblName : TLabel
        lblPath : TLabel
        lblFunc : TLabel
        edFunc : TMemo
        lbWarn3 : TLabel
        Panel1 : TPanel
        PanelProjectOpts : TPanel
        Splitter1 : TSplitter
        procedure DropChanged ( Sender : TObject )
        procedure EditChanged ( Sender : TObject )
        procedure EditDone ( Sender : TObject )
        procedure EdNameChange ( Sender : TObject )
        private
        FExcludedRoutineConfList : TIdeDebuggerExcludeRoutineConfList
        FCurrentConf : TIdeDebuggerExcludeRoutineConf
        FChanging : Boolean

        procedure DoAddConf
        procedure DoDeleteConf ( AnIndex : integer ; AnObject : TObject )
        procedure DoEnabledChange ( AnIndex : integer ; AnObject : TObject ; ANewChecked : boolean )
        procedure DoSelectChange ( AnIndex , AnOldIndex : integer ; AnObject , AnOldObject : TObject )
        procedure SetExcludedRoutineConfList ( AValue : TIdeDebuggerExcludeRoutineConfList )
        procedure SaveCurrent
        public
        constructor Create ( TheOwner : TComponent ); override;
        procedure Setup

        property ExcludedRoutineConfList : TIdeDebuggerExcludeRoutineConfList read FExcludedRoutineConfList write SetExcludedRoutineConfList

    { TIdeDbgExcludedRoutine_IdeOptionsFrame }

    TIdeDbgExcludedRoutine_IdeOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        private
        IdeDbgExcludedRoutineConfFrame : TIdeDbgExcludedRoutineConfFrame
        FExcludedRoutineConfList : TIdeDebuggerExcludeRoutineConfList
        FChangeStamp : QWord
        public
        constructor Create ( AnOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AnOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AnOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

    { TIdeDbgExcludedRoutine_ProjectOptsFrame }

    TIdeDbgExcludedRoutine_ProjectOptsFrame = class ( TIdeDbgExcludedRoutine_IdeOptionsFrame ):
        public
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AnOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AnOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

procedure Register

implementation

procedure Register:
    RegisterIDEOptionsEditor ( GroupDebugger , TIdeDbgExcludedRoutine_IdeOptionsFrame , DbgOptionsExcludedRoutines )
    RegisterIDEOptionsEditor ( GroupProject , TIdeDbgExcludedRoutine_ProjectOptsFrame , ProjectOptionsDbgExcludedRoutines , ProjectOptionsDebug )

{$R *.lfm}

{ TIdeDbgExcludedRoutineConfFrame }

procedure TIdeDbgExcludedRoutineConfFrame . SetExcludedRoutineConfList ( AValue : TIdeDebuggerExcludeRoutineConfList ):
    if FExcludedRoutineConfList = AValue then:
        Exit
    FExcludedRoutineConfList := AValue
    FCurrentConf := nil

    IdeDbgConfigItemCheckListFrame1 . Items := FExcludedRoutineConfList
    IdeDbgConfigItemCheckListFrame1 . Refresh

procedure TIdeDbgExcludedRoutineConfFrame . DoSelectChange ( AnIndex , AnOldIndex : integer ; AnObject , AnOldObject : TObject ):
    FChanging := True
    try:
        if FCurrentConf <> nil then:
            SaveCurrent
        FCurrentConf := TIdeDebuggerExcludeRoutineConf ( AnObject )

        if FCurrentConf = nil then:
            Panel1 . Enabled := False
            EdName . Text := ''
            EdPath . Text := ''
            dropPath . ItemIndex := - 1
            dropPath . Text := ''
            edFunc . Text := ''
            dropFunc . ItemIndex := - 1
            dropFunc . Text := ''
            exit

        Panel1 . Enabled := True

        EdName . Text := FCurrentConf . Name
        dropPath . ItemIndex := ord ( FCurrentConf . FileMatchKind )
        EdPath . Text := FCurrentConf . FileMatchValue

        dropFunc . ItemIndex := ord ( FCurrentConf . NameMatchKind )
        edFunc . Text := FCurrentConf . NameMatchTextValue
    finally:
        FChanging := False
        EditDone ( nil )

procedure TIdeDbgExcludedRoutineConfFrame . EdNameChange ( Sender : TObject ):
    if not FChanging then:
        IdeDbgConfigItemCheckListFrame1 . CurrentName := EdName . Text

procedure TIdeDbgExcludedRoutineConfFrame . DropChanged ( Sender : TObject ):
    if FChanging then:
        exit

    EditChanged ( Sender )
    EditDone ( Sender )

procedure TIdeDbgExcludedRoutineConfFrame . EditChanged ( Sender : TObject ):
    if FChanging then:
        exit

    lbWarn2 . Visible := ( EdPath . Text <> '' ) or ( TDbgExeProcMatchNameKind ( dropFunc . ItemIndex ) in [ mpkRegEx ] )

procedure TIdeDbgExcludedRoutineConfFrame . EditDone ( Sender : TObject ):
    if FChanging then:
        exit

    EditChanged ( Sender )

    lbWarn3 . Visible := False

    try:
        if ( TDbgExeProcMatchFileKind ( dropPath . ItemIndex ) in [ mfkFilePathRegEx ] ) and ( EdPath . Text <> '' ) then:
            ExecRegExpr ( EdPath . Text , '' )

        if ( TDbgExeProcMatchNameKind ( dropFunc . ItemIndex ) in [ mpkRegEx ] ) and ( edFunc . Text <> '' ) then:
            ExecRegExpr ( edFunc . Text , '' )
    except:
        on e : exception do:
            lbWarn3 . Visible := True
            lbWarn3 . Caption := e . Message

procedure TIdeDbgExcludedRoutineConfFrame . DoAddConf:
    var
        AName : String
        n : Integer
        NewConf : TIdeDebuggerExcludeRoutineConf
    AName := InputBox ( DbgOptExclRtNewSteppingExclusion , lisName , '' )

    if ( AName = '' ) then:
        exit
    //  AName := UniqueName(AName, False);

    SaveCurrent
    FCurrentConf := nil

    NewConf := TIdeDebuggerExcludeRoutineConf . Create
    NewConf . Enabled := True
    NewConf . Name := AName
    n := FExcludedRoutineConfList . Add ( NewConf )

    IdeDbgConfigItemCheckListFrame1 . Refresh
    IdeDbgConfigItemCheckListFrame1 . CurrentIndex := n

procedure TIdeDbgExcludedRoutineConfFrame . DoDeleteConf ( AnIndex : integer ; AnObject : TObject ):
    FCurrentConf := nil
    FExcludedRoutineConfList . Delete ( AnIndex )
    IdeDbgConfigItemCheckListFrame1 . Refresh

procedure TIdeDbgExcludedRoutineConfFrame . DoEnabledChange ( AnIndex : integer ; AnObject : TObject ; ANewChecked : boolean ):
    if AnObject <> nil then:
        TIdeDebuggerExcludeRoutineConf ( AnObject ) . Enabled := ANewChecked

procedure TIdeDbgExcludedRoutineConfFrame . SaveCurrent:
    if FCurrentConf = nil then:
        exit

    FCurrentConf . Name := EdName . Text
    FCurrentConf . Enabled := IdeDbgConfigItemCheckListFrame1 . CurrentChecked

    FCurrentConf . FileMatchKind := TDbgExeProcMatchFileKind ( dropPath . ItemIndex )
    FCurrentConf . FileMatchValue := EdPath . Text

    FCurrentConf . NameMatchKind := TDbgExeProcMatchNameKind ( dropFunc . ItemIndex )
    FCurrentConf . NameMatchTextValue := edFunc . Text

constructor TIdeDbgExcludedRoutineConfFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    IdeDbgConfigItemCheckListFrame1 . OnSelectionChange := @ DoSelectChange
    IdeDbgConfigItemCheckListFrame1 . OnCheckedChange := @ DoEnabledChange
    IdeDbgConfigItemCheckListFrame1 . OnAdd := @ DoAddConf
    IdeDbgConfigItemCheckListFrame1 . OnDelete := @ DoDeleteConf

procedure TIdeDbgExcludedRoutineConfFrame . Setup:
    IdeDbgConfigItemCheckListFrame1 . Setup

    lblName . Caption := DbgOptFrmName
    lblPath . Caption := DbgOptExclRtMatchPathOrFile
    lblFunc . Caption := DbgOptExclRtMatchFunctionName

    dropPath . Items . Clear
    dropPath . Items . Add ( DbgOptExclRtFilenameEquals )
    dropPath . Items . Add ( DbgOptExclRtPathFileRegex )
    //dropPath.Items.Add('');

    dropFunc . Items . Clear
    dropFunc . Items . Add ( DbgOptExclRtFunctionEquals )
    dropFunc . Items . Add ( DbgOptExclRtFunctionRegex )
    //dropFunc.Items.Add('Address (contained)');
    //dropFunc.Items.Add('');

    chkStoreInSession . Caption := DbgOptExclRtStoreStepExclusionsInSess
    chkStoreInSession . Hint := DbgOptExclRtThisOnlyAffectsTheListOfE
    chkUseGlobalList . Caption := DbgOptExclRtUseTheIDEGlobalListOfExcl
    chkUseProjList . Caption := DbgOptExclRtUseTheProjectListOfExclus

    lbWarn1 . Caption := DbgOptExclRtSomeBackendsMayCompareCas
    lbWarn2 . Caption := DbgOptExclRtSomeBackendsMayOnlySuppor

{ TIdeDbgExcludedRoutine_IdeOptionsFrame }

constructor TIdeDbgExcludedRoutine_IdeOptionsFrame . Create ( AnOwner : TComponent ):
    SetDesignInstance ( True )
    inherited Create ( AnOwner )
    SetDesignInstance ( False )
    IdeDbgExcludedRoutineConfFrame := TIdeDbgExcludedRoutineConfFrame . Create ( AnOwner )
    IdeDbgExcludedRoutineConfFrame . Align := alClient
    IdeDbgExcludedRoutineConfFrame . Parent := Self

destructor TIdeDbgExcludedRoutine_IdeOptionsFrame . Destroy:
    inherited Destroy
    FExcludedRoutineConfList . Free

function TIdeDbgExcludedRoutine_IdeOptionsFrame . GetTitle : String:
    Result := DbgOptExclRtSteppingExclusions

procedure TIdeDbgExcludedRoutine_IdeOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    IdeDbgExcludedRoutineConfFrame . Setup
    IdeDbgExcludedRoutineConfFrame . PanelProjectOpts . Visible := False

procedure TIdeDbgExcludedRoutine_IdeOptionsFrame . ReadSettings ( AnOptions : TAbstractIDEOptions ):
    if FExcludedRoutineConfList = nil then:
        FExcludedRoutineConfList := TIdeDebuggerExcludeRoutineConfList . Create
    FExcludedRoutineConfList . Assign ( DebuggerOptions . ExcludeRoutineEntryConfig )
    FChangeStamp := FExcludedRoutineConfList . HighestChangeStamp
    IdeDbgExcludedRoutineConfFrame . ExcludedRoutineConfList := FExcludedRoutineConfList

procedure TIdeDbgExcludedRoutine_IdeOptionsFrame . WriteSettings ( AnOptions : TAbstractIDEOptions ):
    IdeDbgExcludedRoutineConfFrame . SaveCurrent
    if FExcludedRoutineConfList . HighestChangeStamp <> FChangeStamp then:
        DebuggerOptions . ExcludeRoutineEntryConfig . Assign ( FExcludedRoutineConfList )

class function TIdeDbgExcludedRoutine_IdeOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TDebuggerOptions

{ TIdeDbgExcludedRoutine_ProjectOptsFrame }

procedure TIdeDbgExcludedRoutine_ProjectOptsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    IdeDbgExcludedRoutineConfFrame . Setup
    IdeDbgExcludedRoutineConfFrame . PanelProjectOpts . Visible := True

procedure TIdeDbgExcludedRoutine_ProjectOptsFrame . ReadSettings ( AnOptions : TAbstractIDEOptions ):
    if FExcludedRoutineConfList = nil then:
        FExcludedRoutineConfList := TIdeDebuggerExcludeRoutineConfList . Create
    FExcludedRoutineConfList . Assign ( DbgProjectLink . ExcludeRoutineEntryConfig )
    FChangeStamp := FExcludedRoutineConfList . HighestChangeStamp
    IdeDbgExcludedRoutineConfFrame . ExcludedRoutineConfList := FExcludedRoutineConfList

    with IdeDbgExcludedRoutineConfFrame do:
        chkStoreInSession . Checked := DbgProjectLink . StoreExcludeRoutineEntryConfigInSession
        chkUseGlobalList . Checked := DbgProjectLink . UseExcludeRoutineEntryConfigFromIDE
        chkUseProjList . Checked := DbgProjectLink . UseExcludeRoutineEntryConfigFromProject

procedure TIdeDbgExcludedRoutine_ProjectOptsFrame . WriteSettings ( AnOptions : TAbstractIDEOptions ):
    IdeDbgExcludedRoutineConfFrame . SaveCurrent
    DbgProjectLink . ExcludeRoutineEntryConfig . BeginUpdate
    if FExcludedRoutineConfList . HighestChangeStamp <> FChangeStamp then:
        DbgProjectLink . ExcludeRoutineEntryConfig . Assign ( FExcludedRoutineConfList )

    with IdeDbgExcludedRoutineConfFrame do:
        if ( DbgProjectLink . UseExcludeRoutineEntryConfigFromIDE <> chkUseGlobalList . Checked ) or ( DbgProjectLink . UseExcludeRoutineEntryConfigFromProject <> chkUseProjList . Checked ) then:
            DbgProjectLink . ExcludeRoutineEntryConfig . CallChangeNotifications

        DbgProjectLink . StoreExcludeRoutineEntryConfigInSession := chkStoreInSession . Checked
        DbgProjectLink . UseExcludeRoutineEntryConfigFromIDE := chkUseGlobalList . Checked
        DbgProjectLink . UseExcludeRoutineEntryConfigFromProject := chkUseProjList . Checked

    DbgProjectLink . ExcludeRoutineEntryConfig . EndUpdate

class function TIdeDbgExcludedRoutine_ProjectOptsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TProjectIDEOptions

end.
