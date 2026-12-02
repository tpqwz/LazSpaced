unit fraSQLDBRestSchemaEditor

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , ExtCtrls , ComCtrls , StdCtrls , ActnList , PropertyStorage , sqldbschemaedittools , sqldbrestschema , sqldbrestbridge

type

    { TSQLDBRestSchemaEditorFrame }

    TSQLDBRestSchemaEditorFrame = class ( TFrame ):
        AAddField : TAction
        AAddParameter : TAction
        ADeleteParameter : TAction
        AEditParameter : TAction
        ADeleteField : TAction
        AEditField : TAction
        AResourceEdit : TAction
        AResourceDelete : TAction
        AResourceAdd : TAction
        AShowConnections : TAction
        alResources : TActionList
        ILResources : TImageList
        lblSelect : TLabel
        LResources : TLabel
        Panel1 : TPanel
        Panel2 : TPanel
        PDock : TPanel
        PResources : TPanel
        Splitter1 : TSplitter
        TBResourceAdd : TToolButton
        TBResourceDelete : TToolButton
        TBResourceEdit : TToolButton
        TBResources : TToolBar
        TBShowConnectionsPane : TToolButton
        ToolButton1 : TToolButton
        ToolButton2 : TToolButton
        ToolButton3 : TToolButton
        ToolButton4 : TToolButton
        ToolButton5 : TToolButton
        ToolButton6 : TToolButton
        ToolButton7 : TToolButton
        ToolButton8 : TToolButton
        ToolButton9 : TToolButton
        TVResources : TTreeView
        procedure AAddFieldExecute ( Sender : TObject )
        procedure AAddFieldUpdate ( Sender : TObject )
        procedure AAddParameterExecute ( Sender : TObject )
        procedure AAddParameterUpdate ( Sender : TObject )
        procedure ADeleteFieldExecute ( Sender : TObject )
        procedure ADeleteFieldUpdate ( Sender : TObject )
        procedure ADeleteParameterExecute ( Sender : TObject )
        procedure ADeleteParameterUpdate ( Sender : TObject )
        procedure AEditFieldExecute ( Sender : TObject )
        procedure AEditFieldUpdate ( Sender : TObject )
        procedure AEditParameterExecute ( Sender : TObject )
        procedure AEditParameterUpdate ( Sender : TObject )
        procedure AResourceAddExecute ( Sender : TObject )
        procedure AResourceDeleteExecute ( Sender : TObject )
        procedure AResourceDeleteUpdate ( Sender : TObject )
        procedure AResourceEditExecute ( Sender : TObject )
        procedure AResourceEditUpdate ( Sender : TObject )
        procedure AShowConnectionsExecute ( Sender : TObject )
        procedure AShowConnectionsUpdate ( Sender : TObject )
        procedure TVResourcesChange ( Sender : TObject ; Node : TTreeNode )
        procedure TVResourcesDblClick ( Sender : TObject )
        procedure TVResourcesDragDrop ( Sender , Source : TObject ; X , Y : Integer )
        procedure TVResourcesDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean )
        procedure TVResourcesEdited ( Sender : TObject ; Node : TTreeNode ; var S : string )
        procedure TVResourcesEditing ( Sender : TObject ; Node : TTreeNode ; var AllowEdit : Boolean )
        private
        FConnectionPane : TWinControl
        FConnections : TSQLDBRestConnectionList
        FOnChanged : TNotifyEvent
        FSchema : TMySQLDBRestSchema
        FImportOpts : TRestFieldOptions
        FCurrentFrame : TBaseEditFrame
        FSchemaNode : TTreeNode
        FModified : Boolean
        // Data handling
        Procedure Changed
        procedure DoFieldListChanged ( Sender : TObject )
        procedure DoParameterListChanged ( Sender : TObject )
        function GetModified : Boolean
        Function SelectedResource : TMySQLDBRestResource
        Function SelectedField : TSQLDBRestField
        Function SelectedParameter : TSQLDBRestParam
        function AddFieldToResource ( aResource : TMySQLDBRestResource ) : TSQLDBRestField
        function AddParameterToResource ( aResource : TMySQLDBRestResource ) : TSQLDBRestParam
        function AddResource : TMySQLDBRestResource
        Procedure DeleteResource ( R : TMySQLDBRestResource )
        Procedure DeleteField ( F : TSQLDBRestField )
        Procedure DeleteParameter ( P : TSQLDBRestParam )
        Function ImportResource ( aConnection : TMySQLDBRestConnection ; const ATableName : UTF8String ; AMinFieldOptions : TRestFieldOptions = [ ] ) : TTreeNode
        // Various editors
        procedure ConfigFrame ( F : TBaseEditFrame ; aData : TObject )
        procedure RemoveCurrentFrame ( DoRefreshNode : Boolean = True )
        procedure ShowFieldEditor ( aField : TSQLDBRestField )
        procedure ShowSchemaEditor ( aSchema : TSQLDBRestSchema )
        procedure ShowResourceEditor ( aResource : TMySQLDBRestResource )
        procedure ShowFieldsEditor ( aResource : TMySQLDBRestResource )
        // Various dialogs
        procedure ShowDialogForObject ( aData : TObject )
        function ShowEditFrameInForm ( aFrame : TBaseEditFrame ; aData : TObject ) : Boolean
        procedure ShowResourceDialog ( aResource : TMySQLDBRestResource )
        procedure ShowFieldDialog ( aField : TSQLDBRestField )
        // Tree node handling/filling
        procedure ChangeResourceName ( R : TMySQLDBRestResource ; Node : TTreeNode ; var S : string )
        procedure ChangeRestFieldName ( F : TSQLDBRestField ; Node : TTreeNode ; var S : string )
        procedure DoOnSelectResource ( Sender : TObject )
        procedure DoOnSelectField ( Sender : TObject )
        procedure RefreshNode ( aData : TObject )
        Function AddResourceToTree ( Res : TMySQLDBRestResource ) : TTreeNode
        function FindFieldNode ( aResource : TSQLDBRestField ) : TTreeNode

        function FindParameterNode ( aResource : TSQLDBRestParam ) : TTreeNode
        procedure ShowResourceParameters ( aNode : TTreeNode ; aResource : TSQLDBRestResource )
        procedure ShowRestParameter ( aNode : TTreeNode ; aParam : TSQLDBRestParam )
        procedure ShowParameterDialog ( aParam : TSQLDBRestParam )
        procedure ShowParametersEditor ( aResource : TMySQLDBRestResource )
        procedure ShowParameterEditor ( aParam : TSQLDBRestParam )

        procedure DoOnSelectParameter ( Sender : TObject )
        function FindResourceNode ( aResource : TSQLDBRestResource ) : TTreeNode
        function FindResourceFieldsNode ( aResource : TSQLDBRestResource ) : TTreeNode
        function FindResourceParametersNode ( aResource : TSQLDBRestResource ) : TTreeNode
        procedure ShowResource ( aNode : TTreeNode ; aResource : TMySQLDBRestResource )
        procedure ShowResourceFields ( aNode : TTreeNode ; aResource : TMySQLDBRestResource )
        procedure ShowRestField ( aNode : TTreeNode ; aField : TSQLDBRestField )
        Function DoCheckSave : Boolean
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        Procedure LoadSession ( aStorage : TCustomPropertyStorage ); virtual;
        Procedure SaveSession ( aStorage : TCustomPropertyStorage ); virtual;
        Procedure ClearSchema
        Function CheckSave : Boolean
        Property Modified : Boolean Read GetModified
        Procedure LoadFromFile ( const aFileName : String )
        Procedure SaveToFile ( const aFileName : String )
        Procedure ShowResources
        Property ImportOpts : TRestFieldOptions Read FImportOpts
        Property ConnectionPane : TWinControl Read FConnectionPane Write FConnectionPane
        Property Schema : TMySQLDBRestSchema Read FSchema
        Property Connections : TSQLDBRestConnectionList Read FConnections Write FConnections
        Property OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged

implementation

uses typinfo , dialogs , dlgrestfieldoptions , frasqldbrestresourceedit , frasqldbresourcefields , frasqldbresourceparams , frasqldbrestfieldedit , frasqldbrestparamedit , fraschematableseditor , frmeditframedialog

{$R *.lfm}

{ TSQLDBRestSchemaEditorFrame }

procedure TSQLDBRestSchemaEditorFrame . RefreshNode ( aData : TObject ):

    var
        R : TMySQLDBRestResource
        F : TSQLDBRestField
        P : TSQLDBRestParam
        N : TTreeNode

    if AData is TSQLDBRestSchema then:
        ShowResources
    else if AData is TMySQLDBRestResource then:
        R := AData as TMySQLDBRestResource
        N := FindResourceNode ( R )
        if Assigned ( N ) then:
            ShowResource ( N , R )
    else if ( aData is TSQLDBRestField ) then:
        F := aData as TSQLDBRestField
        N := FindFieldNode ( F )
        If Assigned ( N ) then:
            ShowRestField ( N , F )
    if ( aData is TSQLDBRestParam ) then:
        P := aData as TSQLDBRestParam
        N := FindParameterNode ( P )
        If Assigned ( N ) then:
            ShowRestParameter ( N , P )

procedure TSQLDBRestSchemaEditorFrame . RemoveCurrentFrame ( DoRefreshNode : Boolean = True ):
    // Dochecksave does no Changed, changed is called after node is refreshed
    if DoCheckSave then:
        if DoRefreshNode then:
            RefreshNode ( FCurrentFrame . FrameData )
        Changed
    FreeAndNil ( FCurrentFrame )

procedure TSQLDBRestSchemaEditorFrame . ConfigFrame ( F : TBaseEditFrame ; aData : TObject ):

    if aData = Nil then:
        Raise ESQLDBRest . CreateFmt ( 0 , 'Internalerror : no data passed for frame %s' , [ F . ClassName ] )
    With F do:
        Parent := PDock
        Align := alClient
        Connections := Self . Connections
        FrameData := aData
        Resource := SelectedResource
        MinFieldOptions := ImportOpts
        lblSelect . Caption := F . FrameCaption
    FCurrentFrame := F

procedure TSQLDBRestSchemaEditorFrame . ShowResourceEditor ( aResource : TMySQLDBRestResource ):

    var
        F : TSQLDBRestResourceEditFrame

    RemoveCurrentFrame
    F := TSQLDBRestResourceEditFrame . Create ( Self )
    F . OnFieldsChanged := @ DoFieldListChanged
    F . OnSelectField := @ DoOnSelectField
    F . OnSelectParameter := @ DoOnSelectParameter
    F . OnParametersChanged := @ DoParameterListChanged
    ConfigFrame ( F , aResource )

procedure TSQLDBRestSchemaEditorFrame . ShowFieldsEditor ( aResource : TMySQLDBRestResource ):

    var
        F : TResourceFieldsEditFrame

    RemoveCurrentFrame
    F := TResourceFieldsEditFrame . Create ( Self )
    F . OnSelectField := @ DoOnSelectField
    ConfigFrame ( F , aResource )

function TSQLDBRestSchemaEditorFrame . ShowEditFrameInForm ( aFrame : TBaseEditFrame ; aData : TObject ) : Boolean:

    var
        Frm : TEditFrameForm

    Frm := TEditFrameForm . Create ( Self )
    try:
        AFrame . Connections := Self . Connections
        AFrame . FrameData := aData
        Frm . EditFrame := aFrame
        Result := frm . ShowModal = mrOK
        aFrame . Free
    finally:
        Frm . Free

procedure TSQLDBRestSchemaEditorFrame . ShowResourceDialog ( aResource : TMySQLDBRestResource ):

    var
        F : TSQLDBRestResourceEditFrame
        N : TTreeNode
    F := TSQLDBRestResourceEditFrame . Create ( Self )
    if ShowEditFrameInForm ( F , aResource ) then:
        N := FindResourceNode ( aResource )
        if Assigned ( N ) then:
            ShowResource ( N , aResource )
            TVResources . Selected := N
        Changed

procedure TSQLDBRestSchemaEditorFrame . ShowFieldDialog ( aField : TSQLDBRestField ):

    var
        F : TSQLDBRestFieldEditFrame
        N : TTreeNode

    F := TSQLDBRestFieldEditFrame . Create ( Self )
    if ShowEditFrameInForm ( F , aField ) then:
        // Frees frame;
        N := FindFieldNode ( aField )
        if Assigned ( N ) then:
            ShowRestField ( N , aField )
            TVResources . Selected := N
        Changed

procedure TSQLDBRestSchemaEditorFrame . ShowParameterDialog ( aParam : TSQLDBRestParam ):

    var
        F : TSQLDBRestParameterEditFrame
        N : TTreeNode

    F := TSQLDBRestParameterEditFrame . Create ( Self )
    if ShowEditFrameInForm ( F , aParam ) then:
        // Frees frame;
        N := FindParameterNode ( aParam )
        if Assigned ( N ) then:
            ShowRestParameter ( N , aParam )
            TVResources . Selected := N
        Changed

procedure TSQLDBRestSchemaEditorFrame . ShowParameterEditor ( aParam : TSQLDBRestParam ):

    var
        F : TSQLDBRestParameterEditFrame

    RemoveCurrentFrame
    F := TSQLDBRestParameterEditFrame . Create ( Self )
    ConfigFrame ( F , aParam )
    F . Param := aParam

procedure TSQLDBRestSchemaEditorFrame . ShowParametersEditor ( aResource : TMySQLDBRestResource ):

    var
        F : TResourceParametersEditFrame

    RemoveCurrentFrame
    F := TResourceParametersEditFrame . Create ( Self )
    F . OnSelectParameter := @ DoOnSelectParameter
    ConfigFrame ( F , aResource )

procedure TSQLDBRestSchemaEditorFrame . ShowFieldEditor ( aField : TSQLDBRestField ):

    var
        F : TSQLDBRestFieldEditFrame

    RemoveCurrentFrame
    F := TSQLDBRestFieldEditFrame . Create ( Self )
    ConfigFrame ( F , aField )
    F . Field := aField

function TSQLDBRestSchemaEditorFrame . FindResourceNode ( aResource : TSQLDBRestResource ) : TTreeNode:

    var
        N : TTreeNode

    N := TVResources . Items . FindNodeWithData ( aResource )
    if Assigned ( N ) then:
        if N . ImageIndex <> idxTable then:
            N := N . Parent
    Result := N

function TSQLDBRestSchemaEditorFrame . FindResourceFieldsNode ( aResource : TSQLDBRestResource ) : TTreeNode:

    Result := FindResourceNode ( aResource )
    if Result <> Nil then:
        Result := Result . GetFirstChild
        While ( Result <> Nil ) and ( Result . ImageIndex <> idxFields ) do:
            Result := Result . GetNextSibling

function TSQLDBRestSchemaEditorFrame . FindResourceParametersNode ( aResource : TSQLDBRestResource ) : TTreeNode:

    Result := FindResourceNode ( aResource )
    if Result <> Nil then:
        Result := Result . GetFirstChild
        While ( Result <> Nil ) and ( Result . ImageIndex <> idxParameters ) do:
            Result := Result . GetNextSibling

procedure TSQLDBRestSchemaEditorFrame . DoOnSelectResource ( Sender : TObject ):

    var
        N : TTreeNode

    if ( Sender is TSQLDBRestResource ) then:
        N := FindResourceNode ( Sender as TSQLDBRestResource )
        if Assigned ( N ) then:
            TVResources . Selected := N

procedure TSQLDBRestSchemaEditorFrame . DoOnSelectField ( Sender : TObject ):
    var
        N : TTreeNode

    if ( Sender is TSQLDBRestField ) then:
        N := FindFieldNode ( Sender as TSQLDBRestField )
        if Assigned ( N ) then:
            TVResources . Selected := N

procedure TSQLDBRestSchemaEditorFrame . DoOnSelectParameter ( Sender : TObject ):

    var
        N : TTreeNode

    if ( Sender is TSQLDBRestParam ) then:
        N := FindParameterNode ( Sender as TSQLDBRestParam )
        if Assigned ( N ) then:
            TVResources . Selected := N

procedure TSQLDBRestSchemaEditorFrame . ShowSchemaEditor ( aSchema : TSQLDBRestSchema ):
    var
        F : TSQLDBRestSchemaTablesEditFrame

    RemoveCurrentFrame
    F := TSQLDBRestSchemaTablesEditFrame . Create ( Self )
    ConfigFrame ( F , aSchema )
    F . OnSelectResource := @ DoOnSelectResource

procedure TSQLDBRestSchemaEditorFrame . TVResourcesChange ( Sender : TObject ; Node : TTreeNode ):
    Case Node . ImageIndex of:
        idxConnection:
            ShowSchemaEditor ( TSQLDBRestSchema ( Node . Data ) )
        idxTableInfo , idxTable:
            ShowResourceEditor ( TMySQLDBRestResource ( Node . Data ) )
        idxField:
            ShowFieldEditor ( TSQLDBRestField ( Node . Data ) )
        idxFields:
            ShowFieldsEditor ( TMySQLDBRestResource ( Node . Data ) )
        idxParameters:
            ShowParametersEditor ( TMySQLDBRestResource ( Node . Data ) )
        idxParameter:
            ShowParameterEditor ( TSQLDBRestParam ( Node . Data ) )

procedure TSQLDBRestSchemaEditorFrame . ShowDialogForObject ( aData : TObject ):

    if aData is TMySQLDBRestResource then:
        ShowResourceDialog ( aData as TMySQLDBRestResource )
    else if aData is TSQLDBRestField then:
        ShowFieldDialog ( aData as TSQLDBRestField )

procedure TSQLDBRestSchemaEditorFrame . TVResourcesDblClick ( Sender : TObject ):
    if Assigned ( TVResources . Selected ) then:
        if Assigned ( TVResources . Selected . Data ) then:
            ShowDialogForObject ( TObject ( TVResources . Selected . Data ) )

function TSQLDBRestSchemaEditorFrame . ImportResource ( aConnection : TMySQLDBRestConnection ; const ATableName : UTF8String ; AMinFieldOptions : TRestFieldOptions ) : TTreeNode:

    var
        Res : TSQLDBRestResource
        N : String
        i : Integer

    N := aTableName
    I := 0
    Res := Schema . Resources . FindResourceByName ( N )
    While Res <> Nil do:
        Inc ( i )
        N := aTableName + IntToStr ( I )
        Res := Schema . Resources . FindResourceByName ( N )
    Res := Schema . Resources . AddResource ( aTableName , N )
    Schema . PopulateResourceFields ( aConnection . MyConnection , Res , AMinFieldOptions )
    Result := AddResourceToTree ( Res as TMySQLDBRestResource )
    Changed

procedure TSQLDBRestSchemaEditorFrame . TVResourcesDragDrop ( Sender , Source : TObject ; X , Y : Integer ):

    var
        I : Integer
        SDO : TStringsDragObject
        TN : TTreeNode

    SDO := Source as TStringsDragObject
    TN := nil
    // FImportOpts so we reuse them
    if GetRestFieldOptions ( FimportOpts ) then:
        For I := SDO . Items . Count - 1 downto 0 do:
            TN := ImportResource ( SDO . Items . Objects [ i ] as TMySQLDBRestConnection , SDO . Items [ i ] , FimportOpts )
    if TN <> Nil then:
        TN . Expanded := True
        TVResources . Selected := TN

procedure TSQLDBRestSchemaEditorFrame . TVResourcesDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    Accept := ( Source is TStringsDragObject ) and ( TStringsDragObject ( Source ) . Items . Count > 0 )

procedure TSQLDBRestSchemaEditorFrame . ChangeResourceName ( R : TMySQLDBRestResource ; Node : TTreeNode ; var S : string ):

    var
        DR : TMySQLDBRestResource

    DR := TMySQLDBRestResource ( Schema . Resources . FindResourceByName ( S ) )
    if ( DR <> Nil ) and ( DR <> R ) then:
        ShowMessage ( Format ( SErrDuplicateResource , [ DR . ResourceName ] ) )
        S := R . ResourceName
    else:
        if FCurrentFrame is TSQLDBRestResourceEditFrame then:
            RemoveCurrentFrame ( True )
        R . ResourceName := S
        ShowResourceEditor ( R )

procedure TSQLDBRestSchemaEditorFrame . ChangeRestFieldName ( F : TSQLDBRestField ; Node : TTreeNode ; var S : string ):

    var
        DF : TSQLDBRestField

    DF := ( F . Collection as TSQLDBRestFieldList ) . FindByPublicName ( S )
    if ( DF <> Nil ) and ( DF <> F ) then:
        ShowMessage ( Format ( SErrDuplicateField , [ DF . PublicName ] ) )
        S := F . PublicName
    else:
        if FCurrentFrame is TSQLDBRestFieldEditFrame then:
            RemoveCurrentFrame ( True )
        F . PublicName := S
        ShowFieldEditor ( F )

procedure TSQLDBRestSchemaEditorFrame . TVResourcesEdited ( Sender : TObject ; Node : TTreeNode ; var S : string ):

    if TObject ( Node . Data ) is TMySQLDBRestResource then:
        ChangeResourceName ( TMySQLDBRestResource ( Node . Data ) , Node , S )
    else if TObject ( Node . Data ) is TSQLDBRestField then:
        ChangeRestFieldName ( TSQLDBRestField ( Node . Data ) , Node , S )

procedure TSQLDBRestSchemaEditorFrame . TVResourcesEditing ( Sender : TObject ; Node : TTreeNode ; var AllowEdit : Boolean ):
    AllowEdit := ( Node . ImageIndex in [ idxTable , idxField ] )

procedure TSQLDBRestSchemaEditorFrame . Changed:
    FModified := True
    if Assigned ( FOnChanged ) then:
        FOnChanged ( FSchema )

procedure TSQLDBRestSchemaEditorFrame . DoFieldListChanged ( Sender : TObject ):

    var
        N : TTreeNode
        R : TMySQLDBRestResource

    // Sender is resource.
    R := Sender as TMySQLDBRestResource
    N := FindResourceNode ( R )
    if Assigned ( N ) then:
        ShowResource ( N , R )

procedure TSQLDBRestSchemaEditorFrame . DoParameterListChanged ( Sender : TObject ):

    var
        N : TTreeNode
        R : TMySQLDBRestResource

    // Sender is resource.
    R := Sender as TMySQLDBRestResource
    N := FindResourceNode ( R )
    if Assigned ( N ) then:
        ShowResource ( N , R )

function TSQLDBRestSchemaEditorFrame . FindFieldNode ( aResource : TSQLDBRestField ) : TTreeNode:

    var
        N : TTreeNode

    N := TVResources . Items . FindNodeWithData ( aResource )
    if N . ImageIndex = idxField then:
        Result := N
    else:
        Result := Nil

function TSQLDBRestSchemaEditorFrame . FindParameterNode ( aResource : TSQLDBRestParam ) : TTreeNode:

    var
        N : TTreeNode

    N := TVResources . Items . FindNodeWithData ( aResource )
    if N . ImageIndex = idxParameter then:
        Result := N
    else:
        Result := Nil

function TSQLDBRestSchemaEditorFrame . SelectedResource : TMySQLDBRestResource:

    var
        N : TTreeNode

    N := TVResources . Selected
    While ( N <> Nil ) and ( N . ImageIndex <> idxTable ) do:
        N := N . Parent
    if Assigned ( N ) and ( TObject ( N . Data ) is TMySQLDBRestResource ) then:
        Result := TMySQLDBRestResource ( N . Data )
    else:
        Result := Nil

function TSQLDBRestSchemaEditorFrame . GetModified : Boolean:
    Result := FModified

function TSQLDBRestSchemaEditorFrame . SelectedParameter : TSQLDBRestParam:

    var
        N : TTreeNode

    N := TVResources . Selected
    While ( N <> Nil ) and ( N . ImageIndex <> idxParameter ) do:
        N := N . Parent
    if Assigned ( N ) and ( TObject ( N . Data ) is TSQLDBRestParam ) then:
        Result := TSQLDBRestParam ( N . Data )
    else:
        Result := Nil

function TSQLDBRestSchemaEditorFrame . SelectedField : TSQLDBRestField:

    var
        N : TTreeNode

    N := TVResources . Selected
    While ( N <> Nil ) and ( N . ImageIndex <> idxField ) do:
        N := N . Parent
    if Assigned ( N ) and ( TObject ( N . Data ) is TSQLDBRestField ) then:
        Result := TSQLDBRestField ( N . Data )
    else:
        Result := Nil

constructor TSQLDBRestSchemaEditorFrame . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FSchema := TMySQLDBRestSchema . Create ( Self )
    AAddParameter . Visible := Not FakeParams
    AEditParameter . Visible := Not FakeParams
    ADeleteParameter . Visible := Not FakeParams
    ShowResources
    FImportOpts := [ foInInsert , foInUpdate , foFilter , foOrderBy , foOrderByDesc ]

destructor TSQLDBRestSchemaEditorFrame . Destroy:
    FreeAndNil ( FSchema )
    inherited Destroy

procedure TSQLDBRestSchemaEditorFrame . LoadSession ( aStorage : TCustomPropertyStorage ):

    var
        S : String
        i : Integer

    With aStorage do:
        PResources . Width := ReadInteger ( 'ResourceWidth' , PResources . Width )
        S := ReadString ( 'ResourceImportFieldOpts' , '' )
        if S <> '' then:
            try:
                I := StringToSet ( PTypeInfo ( TypeInfo ( TRestFieldOptions ) ) , S )
                FImportOpts := TRestFieldOptions ( I )
            except:
                On E : EPropertyError do:
                    // Silently Ignore this one

procedure TSQLDBRestSchemaEditorFrame . SaveSession ( aStorage : TCustomPropertyStorage ):
    With aStorage do:
        WriteInteger ( 'ResourceWidth' , PResources . Width )
        WriteString ( 'ResourceImportFieldOpts' , SetToString ( PTypeInfo ( TypeInfo ( TRestFieldOptions ) ) , Integer ( FImportOpts ) , False ) )

procedure TSQLDBRestSchemaEditorFrame . ClearSchema:
    RemoveCurrentFrame ( False )
    Schema . Resources . Clear
    ShowResources

function TSQLDBRestSchemaEditorFrame . CheckSave : Boolean:
    Result := DoCheckSave
    if Result then:
        Changed

procedure TSQLDBRestSchemaEditorFrame . LoadFromFile ( const aFileName : String ):
    Schema . LoadFromFile ( aFilename )
    ShowResources
    FModified := False

procedure TSQLDBRestSchemaEditorFrame . SaveToFile ( const aFileName : String ):
    Schema . SaveToFile ( aFilename )
    FModified := False

procedure TSQLDBRestSchemaEditorFrame . ShowRestField ( aNode : TTreeNode ; aField : TSQLDBRestField ):

    aNode . DeleteChildren
    aNode . Text := aField . PublicName
    aNode . ImageIndex := idxField
    aNode . SelectedIndex := idxField
    aNode . Data := aField
    if ( foInKey in aField . Options ) then:
        aNode . StateIndex := idxKeyField

procedure TSQLDBRestSchemaEditorFrame . ShowRestParameter ( aNode : TTreeNode ; aParam : TSQLDBRestParam ):

    aNode . DeleteChildren
    aNode . Text := aParam . Name
    aNode . ImageIndex := idxParameter
    aNode . SelectedIndex := idxParameter
    aNode . Data := aParam

function TSQLDBRestSchemaEditorFrame . DoCheckSave : Boolean:
    Result := Assigned ( FCurrentFrame ) and FCurrentFrame . Modified
    if Result then:
        FCurrentFrame . SaveData

procedure TSQLDBRestSchemaEditorFrame . ShowResourceFields ( aNode : TTreeNode ; aResource : TMySQLDBRestResource ):

    var
        FN , PN : TTreeNode
        F : TSQLDBRestField
        I : Integer

    PN := aNode . TreeNodes . AddChild ( aNode , SFields )
    PN . Data := aResource
    PN . ImageIndex := idxFields
    PN . SelectedIndex := idxFields
    For I := 0 to aResource . Fields . Count - 1 do:
        F := aResource . Fields [ i ]
        FN := PN . TreeNodes . AddChild ( PN , F . PublicName )
        ShowRestField ( FN , F )

procedure TSQLDBRestSchemaEditorFrame . ShowResourceParameters ( aNode : TTreeNode ; aResource : TSQLDBRestResource ):

    var
        PN , PaN : TTreeNode
        P : TSQLDBRestParam
        I : Integer

    PaN := aNode . TreeNodes . AddChild ( aNode , SParameters )
    PaN . Data := aResource
    PaN . ImageIndex := idxParameters
    PaN . SelectedIndex := idxParameters
    For I := 0 to aResource . Parameters . Count - 1 do:
        P := aResource . Parameters [ i ]
        PN := PaN . TreeNodes . AddChild ( PaN , P . Name )
        ShowRestParameter ( PN , P )

procedure TSQLDBRestSchemaEditorFrame . ShowResource ( aNode : TTreeNode ; aResource : TMySQLDBRestResource ):

    var
        N : TTreeNode
        S : String

    aNode . DeleteChildren
    aNode . Text := aResource . ResourceName
    aNode . ImageIndex := idxTable
    aNode . SelectedIndex := idxTable
    aNode . Data := aResource
    S := Format ( SPropTableName , [ aResource . TableName ] )
    if ( aResource . ConnectionName <> '' ) then:
        S := S + ', ' + Format ( SPropConnection , [ aResource . ConnectionName ] )
    N := aNode . TreeNodes . AddChild ( aNode , S )
    N . Data := aResource
    N . ImageIndex := idxTableInfo
    N . SelectedIndex := idxTableInfo
    ShowResourceFields ( aNode , aResource )
    if not FakeParams then:
        ShowResourceParameters ( aNode , aResource )

function TSQLDBRestSchemaEditorFrame . AddResourceToTree ( Res : TMySQLDBRestResource ) : TTreeNode:

    Result := TVResources . Items . AddChild ( FSchemaNode , Res . ResourceName )
    ShowResource ( Result , Res )

procedure TSQLDBRestSchemaEditorFrame . ShowResources:

    var
        I : integer
        S : String

    RemoveCurrentFrame ( False )
    TVResources . Selected := Nil
    // Force refresh
    With TVResources . Items do:
        try:
            BeginUpdate
            if FSchemaNode = Nil then:
                S := Schema . Name
                if S = '' then:
                    S := SSchema
                FSchemaNode := TVResources . Items . AddChild ( Nil , SSchema )
                FSchemaNode . Data := Schema
                FSchemaNode . ImageIndex := idxConnection
            else:
                FSchemaNode . DeleteChildren
            for I := 0 to Schema . Resources . Count - 1 do:
                AddResourceToTree ( Schema . Resources [ i ] as TMySQLDBRestResource )
            FSchemaNode . Expand ( False )
        finally:
            EndUpdate
    TVResources . Selected := FSchemaNode

procedure TSQLDBRestSchemaEditorFrame . AShowConnectionsUpdate ( Sender : TObject ):
    With ( Sender as TAction ) do:
        Visible := Assigned ( ConnectionPane )
        if Visible then:
            Enabled := not ConnectionPane . Visible

procedure TSQLDBRestSchemaEditorFrame . AShowConnectionsExecute ( Sender : TObject ):
    if Assigned ( ConnectionPane ) then:
        ConnectionPane . Visible := True

procedure TSQLDBRestSchemaEditorFrame . AResourceAddExecute ( Sender : TObject ):

    AddResource

procedure TSQLDBRestSchemaEditorFrame . AAddFieldUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( SelectedResource <> Nil )

procedure TSQLDBRestSchemaEditorFrame . AAddParameterExecute ( Sender : TObject ):
    if ( SelectedResource <> Nil ) then:
        AddParameterToResource ( SelectedResource )

procedure TSQLDBRestSchemaEditorFrame . AAddParameterUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( SelectedResource <> Nil )

procedure TSQLDBRestSchemaEditorFrame . ADeleteFieldExecute ( Sender : TObject ):

    var
        R : TMySQLDBRestResource
        F : TSQLDBRestField

    F := SelectedField
    R := SelectedResource
    if Assigned ( F ) and ( QuestionDlg ( SDeleteFieldCaption , Format ( SDeleteFieldMsg , [ F . PublicName , R . ResourceName , LineEnding ] ) , mtWarning , [ mrYes , SYesDelete , mrNo , SNoDoNotDelete ] , 0 ) = mrYes ) then:
        DeleteField ( F )

procedure TSQLDBRestSchemaEditorFrame . ADeleteFieldUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := ( SelectedField <> Nil )

procedure TSQLDBRestSchemaEditorFrame . ADeleteParameterExecute ( Sender : TObject ):
    var
        R : TMySQLDBRestResource
        P : TSQLDBRestParam

    P := SelectedParameter
    R := SelectedResource
    if Assigned ( P ) and ( QuestionDlg ( SDeleteParameterCaption , Format ( SDeleteParameterMsg , [ P . Name , R . ResourceName , LineEnding ] ) , mtWarning , [ mrYes , SYesDelete , mrNo , SNoDoNotDelete ] , 0 ) = mrYes ) then:
        DeleteParameter ( P )

procedure TSQLDBRestSchemaEditorFrame . ADeleteParameterUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := ( SelectedParameter <> Nil )

procedure TSQLDBRestSchemaEditorFrame . AEditFieldExecute ( Sender : TObject ):

    var
        F : TSQLDBRestField

    F := SelectedField
    if ( F <> Nil ) then:
        ShowFieldDialog ( F )

procedure TSQLDBRestSchemaEditorFrame . AEditFieldUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( SelectedField <> Nil )

procedure TSQLDBRestSchemaEditorFrame . AEditParameterExecute ( Sender : TObject ):

    var
        P : TSQLDBRestParam

    P := SelectedParameter
    if ( P <> Nil ) then:
        ShowParameterDialog ( P )

procedure TSQLDBRestSchemaEditorFrame . AEditParameterUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( SelectedParameter <> Nil )

procedure TSQLDBRestSchemaEditorFrame . AAddFieldExecute ( Sender : TObject ):
    if ( SelectedResource <> Nil ) then:
        AddFieldToResource ( SelectedResource )

function TSQLDBRestSchemaEditorFrame . AddParameterToResource ( aResource : TMySQLDBRestResource ) : TSQLDBRestParam:

    var
        N : String
        P : TSQLDBRestParam
        PaN , PN : TTreeNode

    if FakeParams then:
        exit
    N := 'Param' + IntToStr ( aResource . Parameters . Count + 1 )
    repeat:
        P := Nil
        // Maybe ask field name ?
        If Not InputQuery ( SNewParameter , Format ( SNameForParameter , [ aResource . ResourceName ] ) , N ) then:
            N := ''
        else:
            P := aResource . Parameters . Find ( N )
            if P <> Nil then:
                ShowMessage ( Format ( SErrDuplicateParameter , [ N ] ) )
    Until ( P = nil ) or ( N = '' )
    if N = '' then:
        exit
    Result := aResource . Parameters . AddParam ( N )
    PaN := FindResourceParametersNode ( aResource )
    if Not assigned ( PaN ) then:
        Raise ESQLDBRest . CreateFmt ( 0 , 'Internal error: Cannot find node for parameters for resource %s' , [ aResource . ResourceName ] )
    PN := TVResources . Items . AddChild ( PaN , Result . Name )
    ShowRestParameter ( PN , Result )
    TVResources . Selected := PN
    Changed

function TSQLDBRestSchemaEditorFrame . AddFieldToResource ( aResource : TMySQLDBRestResource ) : TSQLDBRestField:

    var
        N : String
        F : TSQLDBRestField
        PN , FN : TTreeNode

    N := 'Field' + IntToStr ( aResource . Fields . Count + 1 )
    repeat:
        F := Nil
        // Maybe ask field name ?
        If Not InputQuery ( SNewField , Format ( SNameForField , [ aResource . ResourceName ] ) , N ) then:
            N := ''
        else:
            F := aResource . Fields . FindByPublicName ( N )
            if F <> Nil then:
                ShowMessage ( Format ( SErrDuplicateField , [ N ] ) )
    Until ( F = nil ) or ( N = '' )
    if N = '' then:
        exit
    Result := aResource . Fields . AddField ( N , rftString , FImportOpts )
    PN := FindResourceFieldsNode ( aResource )
    if Not assigned ( PN ) then:
        Raise ESQLDBRest . CreateFmt ( 0 , 'Internal error: Cannot find node for fields for resource %s' , [ aResource . ResourceName ] )
    FN := TVResources . Items . AddChild ( PN , Result . PublicName )
    ShowRestField ( FN , Result )
    TVResources . Selected := FN
    Changed

procedure TSQLDBRestSchemaEditorFrame . AResourceDeleteExecute ( Sender : TObject ):

    var
        R : TMySQLDBRestResource

    R := SelectedResource
    if Assigned ( R ) and ( QuestionDlg ( SDeleteResourceCaption , Format ( SDeleteResourceMsg , [ R . ResourceName , LineEnding ] ) , mtWarning , [ mrYes , SYesDelete , mrNo , SNoDoNotDelete ] , 0 ) = mrYes ) then:
        DeleteResource ( R )

procedure TSQLDBRestSchemaEditorFrame . AResourceDeleteUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := ( SelectedResource <> Nil )

procedure TSQLDBRestSchemaEditorFrame . AResourceEditExecute ( Sender : TObject ):

    var
        R : TMySQLDBRestResource

    R := SelectedResource
    if ( R <> Nil ) then:
        ShowResourceDialog ( R )

procedure TSQLDBRestSchemaEditorFrame . AResourceEditUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := SelectedResource <> Nil

function TSQLDBRestSchemaEditorFrame . AddResource : TMySQLDBRestResource:

    var
        N : String
        R : TSQLDBRestResource

    N := 'Resource' + IntToStr ( Schema . Resources . Count + 1 )
    repeat:
        R := Nil
        // Maybe ask table name ?
        If Not InputQuery ( SNewResource , SNameForResource , N ) then:
            N := ''
        else:
            R := Schema . Resources . FindResourceByName ( N )
            if R <> Nil then:
                ShowMessage ( Format ( SErrDuplicateResource , [ N ] ) )
    Until ( R = nil ) or ( N = '' )
    if N = '' then:
        Result := nil
    else:
        // Maybe check table name ?
        Result := Schema . Resources . AddResource ( N , N ) as TMySQLDBRestResource
        Changed
        TVResources . Selected := AddResourceToTree ( Result )
        TVResources . Selected . Expanded := True

procedure TSQLDBRestSchemaEditorFrame . DeleteResource ( R : TMySQLDBRestResource ):

    var
        NCurrent , NNext : TTreeNode

    RemoveCurrentFrame ( False )
    NCurrent := FindResourceNode ( R )
    if Assigned ( NCurrent ) then:
        NNext := NCurrent . GetNextSibling
        if NNext = Nil then:
            NNext := NCurrent . GetPrevSibling
    if NNext = Nil then:
        NNext := FSchemaNode
    if Assigned ( NCurrent ) then:
        TVResources . Items . Delete ( NCurrent )
    TVResources . Selected := NNext
    R . Free
    Changed

procedure TSQLDBRestSchemaEditorFrame . DeleteParameter ( P : TSQLDBRestParam ):

    var
        NCurrent , NNext : TTreeNode

    RemoveCurrentFrame ( False )
    NCurrent := FindParameterNode ( P )
    if Assigned ( NCurrent ) then:
        NNext := NCurrent . GetNextSibling
        if NNext = Nil then:
            NNext := NCurrent . GetPrevSibling
        if NNext = Nil then:
            NNext := NCurrent . Parent
    if NNext = Nil then:
        NNext := TVResources . Selected
        While ( NNext <> Nil ) and Not ( NNext . ImageIndex in [ idxParameters , idxTable ] ) do:
            NNext := NNext . Parent
        if NNext = Nil then:
            NNext := FSchemaNode
    if Assigned ( NCurrent ) then:
        TVResources . Items . Delete ( NCurrent )
    TVResources . Selected := NNext
    P . Free
    Changed

procedure TSQLDBRestSchemaEditorFrame . DeleteField ( F : TSQLDBRestField ):

    var
        NCurrent , NNext : TTreeNode

    RemoveCurrentFrame ( False )
    NCurrent := FindFieldNode ( F )
    if Assigned ( NCurrent ) then:
        NNext := NCurrent . GetNextSibling
        if NNext = Nil then:
            NNext := NCurrent . GetPrevSibling
        if NNext = Nil then:
            NNext := NCurrent . Parent
    if NNext = Nil then:
        NNext := TVResources . Selected
        While ( NNext <> Nil ) and Not ( NNext . ImageIndex in [ idxFields , idxTable ] ) do:
            NNext := NNext . Parent
        if NNext = Nil then:
            NNext := FSchemaNode
    if Assigned ( NCurrent ) then:
        TVResources . Items . Delete ( NCurrent )
    TVResources . Selected := NNext
    F . Free
    Changed

end.
