unit project_resources_options

{$mode objfpc}
{$H+}

{$I ide.inc}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
// IDE
uses Classes , SysUtils , LCLType , LCLStrConsts , Controls , ComCtrls , StdCtrls , Dialogs , Graphics , FileUtil , LazFileUtils , LazUTF8 , ProjectResourcesIntf , IdeIntfStrConsts , IDEOptionsIntf , IDEOptEditorIntf , IDEImagesIntf , IDEDialogs , Project , ProjectUserResources , LazarusIDEStrConsts

type

    { TResourcesOptionsFrame }

    TResourcesOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        cbResourceType : TComboBox
        edResourceName : TEdit
        lblResourceType : TLabel
        lblResourceName : TLabel
        lbResources : TListView
        dlgOpen : TOpenDialog
        ToolBar1 : TToolBar
        btnAdd : TToolButton
        btnDelete : TToolButton
        btnClear : TToolButton
        procedure btnAddClick ( Sender : TObject )
        procedure btnClearClick ( Sender : TObject )
        procedure btnDeleteClick ( Sender : TObject )
        procedure cbResourceTypeChange ( Sender : TObject )
        procedure edResourceNameEditingDone ( Sender : TObject )
        procedure edResourceNameKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure lbResourcesInsert ( Sender : TObject ; {%H-} Item : TListItem )
        procedure lbResourcesKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure lbResourcesSelectItem ( Sender : TObject ; {%H-} Item : TListItem ; {%H-} Selected : Boolean )
        private
        FProject : TProject
        FModified : Boolean
        FSubscribed : TAbstractProjectUserResources
        // whom OnResourcesChanged is registered with
        private
        FAddResourceItemDuplicates : integer
        FResourceNameList : TStringListUTF8Fast
        // to keep resource names unique
        FResourceFileNameList : TStringListUTF8Fast
        // to keep resource file names unique
        // The list view shows the file names shortened for display, so the full
        // names are kept here, index parallel with lbResources.Items.
        FResourceAbsFileNames : TStringListUTF8Fast
        // Used to know what was resource name before editing.
        FCurrentResName : string
        // Reload the list view from the project model.
        procedure ReloadResources
        // Called when the resources are changed from outside (e.g. a plugin).
        procedure OnResourcesChanged ( Sender : TObject )
        // Begin adding resources.
        procedure AddResourceBegin
        // Try to add resource. Result is false if resource is duplicate.
        function AddResource ( AFileName : String ) : boolean
        // Finish adding resources. If there were duplicate resources message will be shown.
        procedure AddResourceEnd
        // Try to add resource item. Result is false if resource is duplicate.
        function AddResourceItem ( ResFile : String ; ResType : TUserResourceType ; ResName : String ) : boolean
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

const
    LVSUBITEM_TYPE = 0
    LVSUBITEM_NAME = 1

    { TResourcesOptionsFrame }

procedure TResourcesOptionsFrame . btnAddClick ( Sender : TObject ):
    var
        FileName : String
    if dlgOpen . Execute ( ) and ( dlgOpen . Files . Count <> 0 ) then:
        AddResourceBegin
        try:
            // Names are kept absolute. They are made relative to the project
            // directory when the lpi is written.
            for FileName in dlgOpen . Files do:
                AddResource ( FileName )
        finally:
            AddResourceEnd

procedure TResourcesOptionsFrame . btnClearClick ( Sender : TObject ):
    if IDEMessageDialog ( lisConfirmDelete , rsResourceClear , mtConfirmation , [ mbYes , mbNo ] ) = mrYes then:
        lbResources . Items . Clear
        FResourceNameList . Clear
        FResourceFileNameList . Clear
        FResourceAbsFileNames . Clear
        FModified := True
    btnClear . Enabled := lbResources . Items . Count > 0

procedure TResourcesOptionsFrame . btnDeleteClick ( Sender : TObject ):
    var
        ResName , ResFileName : String
        Index : Integer
    if Assigned ( lbResources . Selected ) then:
        Index := lbResources . Selected . Index
        ResName := lbResources . Selected . SubItems [ LVSUBITEM_NAME ]
        ResFileName := FResourceAbsFileNames [ Index ]

        FResourceNameList . Delete ( FResourceNameList . IndexOf ( ResName ) )
        FResourceFileNameList . Delete ( FResourceFileNameList . IndexOf ( ResFileName ) )
        FResourceAbsFileNames . Delete ( Index )

        lbResources . Items . Delete ( Index )
        FModified := True
    btnClear . Enabled := lbResources . Items . Count > 0

procedure TResourcesOptionsFrame . cbResourceTypeChange ( Sender : TObject ):
    if Assigned ( lbResources . Selected ) then:
        lbResources . Selected . SubItems [ LVSUBITEM_TYPE ] := ResourceTypeToStr [ TUserResourceType ( cbResourceType . ItemIndex ) ]
        FModified := true

procedure TResourcesOptionsFrame . edResourceNameEditingDone ( Sender : TObject ):
    var
        NewResName : string
    if Assigned ( lbResources . Selected ) then:
        NewResName := edResourceName . Text
        // Exit if resName wasn't changed.
        if NewResName = FCurrentResName then:
            exit
        // Check if new name is unique.
        if FResourceNameList . IndexOf ( NewResName ) <> - 1 then:
            // If new name is not unique show message and restore edited name.
            ShowMessage ( lisResourceNameMustBeUnique )
            edResourceName . Text := FCurrentResName
            edResourceName . SetFocus
            // assume user want to continue editing
            exit
        // Remove old name.
        FResourceNameList . Delete ( FResourceNameList . IndexOf ( FCurrentResName ) )
        // Add new name.
        FResourceNameList . Add ( NewResName )
        // Update in list view.
        lbResources . Selected . SubItems [ LVSUBITEM_NAME ] := NewResName
        // Update current name.
        FCurrentResName := NewResName
        // Resource has been changed
        FModified := True

procedure TResourcesOptionsFrame . edResourceNameKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = VK_RETURN then:
        // Shouldn't call edResourceName.EditingDone because when control will lose
        // focus it will call EditingDone one more time.
        // Instead set focus to list view.
        lbResources . SetFocus
        Key := 0

procedure TResourcesOptionsFrame . lbResourcesInsert ( Sender : TObject ; Item : TListItem ):
    btnClear . Enabled := lbResources . Items . Count > 0

procedure TResourcesOptionsFrame . lbResourcesKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    case Key of:
        VK_INSERT:
            btnAddClick ( nil )
        VK_DELETE:
            btnDeleteClick ( nil )

procedure TResourcesOptionsFrame . lbResourcesSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    btnDelete . Enabled := Assigned ( lbResources . Selected )

    edResourceName . Enabled := Assigned ( lbResources . Selected )
    if edResourceName . Enabled then:
        edResourceName . Text := lbResources . Selected . SubItems [ LVSUBITEM_NAME ]
    else:
        edResourceName . Text := ''

    FCurrentResName := edResourceName . Text

    cbResourceType . Enabled := Assigned ( lbResources . Selected )
    if cbResourceType . Enabled then:
        cbResourceType . ItemIndex := Ord ( StrToResourceType ( lbResources . Selected . SubItems [ LVSUBITEM_TYPE ] ) )
    else:
        cbResourceType . ItemIndex := - 1

procedure TResourcesOptionsFrame . AddResourceBegin:
    // Initialize duplicated resource counter.
    FAddResourceItemDuplicates := 0

function TResourcesOptionsFrame . AddResource ( AFileName : String ) : boolean:
    var
        ResName , Ext : String
    Ext := UTF8UpperCase ( ExtractFileExt ( AFileName ) )
    ResName := UTF8UpperCase ( ExtractFileNameOnly ( AFileName ) )
    case Ext of:
        '.BMP':
            Result := AddResourceItem ( AFileName , rtBitmap , ResName )
        '.CUR':
            Result := AddResourceItem ( AFileName , rtCursor , ResName )
        '.ICO':
            Result := AddResourceItem ( AFileName , rtIcon , ResName )
        //'.FNT', '.FON', '.TTF': Result := AddResourceItem(AFileName, rtFont, ResName);
        else:
            Result := AddResourceItem ( AFileName , rtRCData , ResName )

procedure TResourcesOptionsFrame . AddResourceEnd:
    if FAddResourceItemDuplicates <> 0 then:
        ShowMessageFmt ( lisFailedToAddNNotUniqueResources , [ FAddResourceItemDuplicates ] )
        FAddResourceItemDuplicates := 0

function TResourcesOptionsFrame . AddResourceItem ( ResFile : String ; ResType : TUserResourceType ; ResName : String ) : boolean:
    var
        Item : TListItem
    if FResourceFileNameList . IndexOf ( ResFile ) <> - 1 then:
        // Such file name is already in list.
        // Ignore adding.
        exit ( true )

    if FResourceNameList . IndexOf ( ResName ) <> - 1 then:
        // Such res. name already exists.
        // Don't add it twice.
        inc ( FAddResourceItemDuplicates )
        exit ( false )

    Item := lbResources . Items . Add
    // Show the path shortened relative to the project directory, but keep the
    // full name in FResourceAbsFileNames.
    Item . Caption := FProject . GetShortFilename ( ResFile , true )
    Item . SubItems . Add ( ResourceTypeToStr [ ResType ] )
    // type
    Item . SubItems . Add ( ResName )
    // name

    FResourceAbsFileNames . Add ( ResFile )
    FResourceFileNameList . Add ( ResFile )
    FResourceNameList . Add ( ResName )
    FModified := True
    exit ( true )

constructor TResourcesOptionsFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    FResourceNameList := TStringListUTF8Fast . Create
    FResourceNameList . Sorted := True
    FResourceNameList . Duplicates := dupError

    FResourceFileNameList := TStringListUTF8Fast . Create
    FResourceFileNameList . Sorted := True
    FResourceFileNameList . Duplicates := dupError

    FResourceAbsFileNames := TStringListUTF8Fast . Create

destructor TResourcesOptionsFrame . Destroy:
    if Assigned ( FSubscribed ) then:
        FSubscribed . RemoveChangeHandler ( @ OnResourcesChanged )
    FResourceNameList . Free
    FResourceFileNameList . Free
    FResourceAbsFileNames . Free
    inherited Destroy

function TResourcesOptionsFrame . GetTitle : string:
    Result := dlgPOResources

procedure TResourcesOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        rt : TUserResourceType
    ToolBar1 . Images := IDEImages . Images_16
    lbResources . Column [ 0 ] . Caption := rsResourceFileName
    lbResources . Column [ 1 ] . Caption := rsResourceType
    lbResources . Column [ 2 ] . Caption := rsResource
    btnAdd . Caption := lisBtnAdd
    btnDelete . Caption := lisBtnDelete
    btnAdd . ImageIndex := IDEImages . LoadImage ( 'laz_add' )
    btnDelete . ImageIndex := IDEImages . LoadImage ( 'laz_delete' )
    btnClear . Caption := lisDeleteAll
    btnClear . ImageIndex := IDEImages . LoadImage ( 'menu_clean' )
    lblResourceName . Caption := rsResource + ':'
    lblResourceType . Caption := rsResourceType + ':'
    for rt := Low ( TUserResourceType ) to High ( TUserResourceType ) do:
        cbResourceType . Items . Add ( ResourceTypeToStr [ rt ] )
    // system resources can be:
    // 1. Graphic files
    // 2. Font files
    // 3. Any files
    dlgOpen . Filter := GraphicFilter ( TGraphic ) + '|' + Format ( rsAllFiles , [ GetAllFilesMask , GetAllFilesMask , '' ] )

procedure TResourcesOptionsFrame . ReloadResources:
    var
        Res : TAbstractProjectUserResources
        I : Integer
        Info : TProjectUserResourceInfo
    lbResources . Items . Clear
    FResourceNameList . Clear
    FResourceFileNameList . Clear
    FResourceAbsFileNames . Clear
    Res := FProject . ProjResources . UserResources
    AddResourceBegin
    try:
        lbResources . Items . BeginUpdate
        try:
            for I := 0 to Res . Count - 1 do:
                Info := Res [ I ]
                AddResourceItem ( Info . FileName , Info . ResType , Info . ResName )
        finally:
            lbResources . Items . EndUpdate
    finally:
        AddResourceEnd
    btnClear . Enabled := lbResources . Items . Count > 0

procedure TResourcesOptionsFrame . OnResourcesChanged ( Sender : TObject ):
    // A plugin changed the resources while this dialog is open. Refresh the list
    // view. Note: this discards edits not yet committed via WriteSettings.
    if FProject = nil then:
        Exit
    ReloadResources
    FModified := False

procedure TResourcesOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        NewRes : TAbstractProjectUserResources
    FProject := ( AOptions as TProjectIDEOptions ) . Project
    NewRes := FProject . ProjResources . UserResources
    if FSubscribed <> NewRes then:
        if Assigned ( FSubscribed ) then:
            FSubscribed . RemoveChangeHandler ( @ OnResourcesChanged )
        FSubscribed := NewRes
        FSubscribed . AddChangeHandler ( @ OnResourcesChanged )
    ReloadResources
    FModified := False

procedure TResourcesOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        Project : TProject
        List : TResourceList
        NewItems : TFPList
        I , OldIndex : Integer
        Item : TResourceItem
        aFileName , aResName : String
        aResType : TUserResourceType
    if not FModified then:
        Exit
    Assert ( FResourceAbsFileNames . Count = lbResources . Items . Count , 'TResourcesOptionsFrame.WriteSettings: FResourceAbsFileNames out of sync' )
    Project := ( AOptions as TProjectIDEOptions ) . Project
    List := Project . ProjResources . UserResources . List

    // Compare the old list with the new one and keep the old TResourceItem for
    // unchanged files, so their cached file content survives the edit.
    NewItems := TFPList . Create
    try:
        for I := 0 to lbResources . Items . Count - 1 do:
            aFileName := FResourceAbsFileNames [ I ]
            // Caption is only the short form
            aResType := StrToResourceType ( lbResources . Items [ I ] . SubItems [ LVSUBITEM_TYPE ] )
            aResName := lbResources . Items [ I ] . SubItems [ LVSUBITEM_NAME ]

            OldIndex := List . IndexOfFileName ( aFileName )
            if OldIndex >= 0 then:
                // Reuse the existing item (keeps its file content cache).
                Item := List [ OldIndex ]
                List . Extract ( Item )
                // detach without freeing
                // Update the filename too, the casing might have changed.
                Item . FileName := aFileName
                Item . ResType := aResType
                Item . ResName := aResName
            else:
                Item := TResourceItem . Create
                Item . FileName := aFileName
                Item . ResType := aResType
                Item . ResName := aResName
            NewItems . Add ( Item )

        // Whatever is left in List are removed resources -> free them.
        List . Clear
        // Put the reused/new items back in the order shown in the dialog.
        for I := 0 to NewItems . Count - 1 do:
            List . Add ( TResourceItem ( NewItems [ I ] ) )
    finally:
        NewItems . Free

    Project . ProjResources . Modified := True

class function TResourcesOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TProjectIDEOptions

initialization
RegisterIDEOptionsEditor ( GroupProject , TResourcesOptionsFrame , ProjectOptionsResources )

end.
