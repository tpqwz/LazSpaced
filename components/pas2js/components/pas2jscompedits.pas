unit pas2jscompedits

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , ProjectIntf , PropEdits , ComponentEditors , dbpropedits , db , stub . htmlactions , stub . data . htmlactions , stub . restdataset , stub . webwidget , stub . bootstrapwidgets , stub . bootstraptablewidget , stub . bulmawidgets , stub . templateloader , stub . dbhtmlwidgets , stub . fprpcclient

type

    { THTMLElementActionListComponentEditor }

    THTMLElementActionListComponentEditor = class ( TComponentEditor ):
        private
        FActionList : THTMLElementActionList
        FCompDesigner : TComponentEditorDesigner
        protected
        public
        constructor Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ); override;
        destructor Destroy; override;
        procedure Edit; override;
        procedure CreateMissing
        procedure RemoveNonID
        property ActionList : THTMLElementActionList read FActionList write FActionList
        function GetVerbCount : Integer; override;
        function GetVerb ( {%H-} Index : Integer ) : string; override;
        procedure ExecuteVerb ( {%H-} Index : Integer ); override;

    { TBootstrapModalComponentEditor }

    TBootstrapModalComponentEditor = class ( TComponentEditor ):
        private
        FModal : TBootstrapModal
        protected
        public
        constructor Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ); override;
        destructor Destroy; override;
        procedure Edit; override;
        Procedure EditTemplate
        property Modal : TBootstrapModal read FModal write FModal
        function GetVerbCount : Integer; override;
        function GetVerb ( {%H-} Index : Integer ) : string; override;
        procedure ExecuteVerb ( {%H-} Index : Integer ); override;

    { TBootstrapTableWidgetComponentEditor }

    TBootstrapTableWidgetComponentEditor = class ( TComponentEditor ):
        private
        FTable : TDBBootstrapTableWidget
        public
        Procedure CreateMissingColumns
        constructor Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ); override;
        destructor Destroy; override;
        property Table : TDBBootstrapTableWidget read FTable write FTable
        function GetVerbCount : Integer; override;
        function GetVerb ( {%H-} Index : Integer ) : string; override;
        procedure ExecuteVerb ( {%H-} Index : Integer ); override;

    { TPas2JSRPCClientComponentEditor }

    TPas2JSRPCClientComponentEditor = class ( TComponentEditor ):
        private
        FClient : TPas2JSRPCClient
        protected
        Procedure CreateServiceClient
        public
        property Client : TPas2JSRPCClient read FClient write FClient
        function GetVerbCount : Integer; override;
        function GetVerb ( {%H-} Index : Integer ) : string; override;
        procedure ExecuteVerb ( {%H-} Index : Integer ); override;

    { TElementIDPropertyEditor }
    // Get element ID list from HTML file associated with component
    TElementIDPropertyEditor = class ( TStringPropertyEditor ):
        public
        Function GetHTMLFileName : String
        function GetAttributes : TPropertyAttributes; override;
        Function ProcessID ( S : String ) : String; virtual;
        Procedure GetValues ( Proc : TGetStrProc ); override;

    { TElementIDSelectorPropertyEditor }

    TElementIDSelectorPropertyEditor = class ( TElementIDPropertyEditor ):
        public
        Function ProcessID ( S : String ) : String; override;

    // Get element ID list from HTML file associated with project

    { TProjectElementIDPropertyEditor }

    TProjectElementIDPropertyEditor = class ( TElementIDPropertyEditor ):
        Function GetHTMLFileName : String

    { THTMLFileNamePropertyEditor }

    THTMLFileNamePropertyEditor = class ( TStringPropertyEditor ):
        public
        Procedure Edit; override;
        Function GetAttributes : TPropertyAttributes; override;

    { TSQLDBRestResourceNamePropertyEditor }

    TSQLDBRestResourceNamePropertyEditor = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        Procedure GetValues ( Proc : TGetStrProc ); override;

    { TSQLDBRestDatabaseConnectionPropertyEditor }

    TSQLDBRestDatabaseConnectionPropertyEditor = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        Procedure GetValues ( Proc : TGetStrProc ); override;

    { TTemplatePropertyEditor }

    THTMLFragmentPropertyEditor = Class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        Procedure Edit; override;

    // Edit a HTML fragment
    TTemplatePropertyEditor = THTMLFragmentPropertyEditor

    { TTemplateNamePropertyEditor }

    TTemplateNamePropertyEditor = Class ( TStringPropertyEditor ):
        private
        protected
        function GetTemplateLoader : TCustomTemplateLoader; virtual;
        public
        function GetAttributes : TPropertyAttributes; override;
        Procedure GetValues ( Proc : TGetStrProc ); override;

    { TBootStrapModalTemplateNamePropertyEditor }

    TBootStrapModalTemplateNamePropertyEditor = Class ( TTemplateNamePropertyEditor ):
        protected
        function GetTemplateLoader : TCustomTemplateLoader; override;

    { TWidthUnitsProperty }

    TWidthUnitsProperty = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure GetValues ( Proc : TGetStrProc ); override;

    { TDBHTMLElementActionFieldProperty }

    TDBHTMLElementActionFieldProperty = Class ( TFieldProperty ):
        procedure FillValues ( const Values : TStringList ); override;

    { TBSColumnFieldProperty }

    TBSColumnFieldProperty = Class ( TFieldProperty ):
        procedure FillValues ( const Values : TStringList ); override;

    { TTargetProperty }

    TTargetProperty = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure GetValues ( Proc : TGetStrProc ); override;

    { TSelectFieldProperty }

    TDBSelectFieldProperty = Class ( TFieldProperty ):
        procedure FillValues ( const Values : TStringList ); override;

implementation

// LCL/Lazarus
uses Types , IDEWindowIntf , controls , forms , dialogs , formeditingintf , lazideintf , IDEExternToolIntf , Menuintf , idehtmltools , frmHTMLActionsEditor , strpas2jscomponents , pas2jsrestutils , pas2jsrestcmd , frmpas2jsedithtml , p2jselementactions , frmcreaterpcserviceclient , frmaddmissingtablecolumns

{ TDBHTMLElementActionFieldProperty }

procedure TDBHTMLElementActionFieldProperty . FillValues ( const Values : TStringList ):
    var
        Act : TDBHTMLInputElementAction

    Act := TDBHTMLInputElementAction ( GetComponent ( 0 ) )
    if Assigned ( Act ) and Assigned ( Act . DataSource ) then:
        ListDataSourceFields ( Act . DataSource , Values )

{ TPas2JSRPCClientComponentEditor }

procedure TPas2JSRPCClientComponentEditor . CreateServiceClient:

    var
        aFile , aSvcFile : TLazProjectFile
        aFileName : string
        frm : TCreateRPCClientServiceForm

    aFileName := ''
    aFile := LazarusIDE . GetProjectFileWithRootComponent ( Client . Owner )
    if Assigned ( aFile ) then:
        aFileName := aFile . CustomData [ Client . Name + '_filename' ]
    if aFileName <> '' then:
        aSvcFile := LazarusIDE . ActiveProject . FindFile ( aFileName , [ pfsfOnlyProjectFiles ] )
        // look harder - not sure if the IDE does not do this by itself.
        if aSvcFile = Nil then:
            aSvcFile := LazarusIDE . ActiveProject . FindFile ( ExtractFileName ( aFileName ) , [ pfsfOnlyProjectFiles ] )
    frm := TCreateRPCClientServiceForm . Create ( Application )
    try:
        frm . Client := Self . Client
        frm . ProjectDir := ExtractFilePath ( LazarusIDE . ActiveProject . ProjectInfoFile )
        if ( aFileName <> '' ) then:
            frm . UnitFileName := aFileName
            frm . ServiceUnitName := ChangeFileExt ( ExtractFileName ( aFileName ) , '' )
            frm . AllowAddUnitToProject := ( aSvcFile = Nil )
        if ( frm . ShowModal = mrOK ) and ( frm . UnitFileName <> '' ) and FileExists ( frm . UnitFileName ) then:
            if Assigned ( aFile ) then:
                aFile . CustomData [ Client . Name + '_filename' ] := frm . UnitFileName
            Modified
            if frm . AddUnitToProject then:
                LazarusIDE . DoOpenEditorFile ( frm . UnitFileName , 0 , 0 , [ ofAddToProject ] )
    finally:
        frm . Free

function TPas2JSRPCClientComponentEditor . GetVerbCount : Integer:
    Result := 1

function TPas2JSRPCClientComponentEditor . GetVerb ( Index : Integer ) : string:
    Case Index of:
        0:
            Result := rsCreateServiceClient
        else:
            Result := inherited GetVerb ( Index )

procedure TPas2JSRPCClientComponentEditor . ExecuteVerb ( Index : Integer ):
    FClient := GetComponent as TPas2jsRPCClient
    case Index of:
        0:
            CreateServiceClient
        else:
            inherited ExecuteVerb ( Index )

{ TSelectFieldProperty }

procedure TDBSelectFieldProperty . FillValues ( const Values : TStringList ):

    var
        L : TDBSelectWidget
        DataSource : TDataSource

    L := TDBSelectWidget ( GetComponent ( 0 ) )
    DataSource := L . Datasource
    ListDataSourceFields ( DataSource , Values )
    ShowMessage ( 'Fields: ' + Values . Text )

{ TTargetProperty }

function TTargetProperty . GetAttributes : TPropertyAttributes:
    Result := [ paValueList , paSortList , paMultiSelect ]

procedure TTargetProperty . GetValues ( Proc : TGetStrProc ):

    const
        targets : array [ 0 .. 3 ] of string = ( '_self' , '_blank' , '_parent' , '_top' )

    var
        S : String

    for S in Targets do:
        Proc ( S )

{ TBSColumnFieldProperty }

procedure TBSColumnFieldProperty . FillValues ( const Values : TStringList ):

    var
        BS : TBSTableColumn
        BSTW : TDBBootstrapTableWidget

    BS := TBSTableColumn ( GetComponent ( 0 ) )
    BSTW := ( BS . Collection as TBSTableColumns ) . Owner as TDBBootstrapTableWidget
    if Assigned ( BSTW ) and Assigned ( BSTW . Datasource ) then:
        ListDataSourceFields ( BSTW . Datasource , Values )

{ TWidthUnitsProperty }

function TWidthUnitsProperty . GetAttributes : TPropertyAttributes:
    Result := [ paValueList , paSortList , paMultiSelect ]

procedure TWidthUnitsProperty . GetValues ( Proc : TGetStrProc ):

    const
        Units : array [ 0 .. 7 ] of string = ( 'px' , 'ch' , 'em' , 'ic' , 'lg' , 'rem' , 'vw' , '%' )

    var
        S : String

    for S in Units do:
        Proc ( S )

{ TElementIDSelectorPropertyEditor }

function TElementIDSelectorPropertyEditor . ProcessID ( S : String ) : String:
    Result := '#' + S

{ TBootstrapModalComponentEditor }

constructor TBootstrapModalComponentEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AComponent , ADesigner )
    FModal := aComponent as TBootstrapModal

destructor TBootstrapModalComponentEditor . Destroy:
    FModal := Nil
    inherited Destroy

procedure TBootstrapModalComponentEditor . Edit:
    EditTemplate

procedure TBootstrapModalComponentEditor . EditTemplate:

    var
        HTML : String

    HTML := Modal . Template
    if EditHTML ( Modal . Name + '.Template' , HTML ) then:
        Modal . Template := HTML
        Designer . Modified

function TBootstrapModalComponentEditor . GetVerbCount : Integer:
    Result := 1

function TBootstrapModalComponentEditor . GetVerb ( Index : Integer ) : string:
    case Index of:
        0:
            Result := rsEditTemplate
        else:
            Result := inherited GetVerb ( Index )

procedure TBootstrapModalComponentEditor . ExecuteVerb ( Index : Integer ):
    Case Index of:
        0:
            EditTemplate
        else:
            inherited ExecuteVerb ( Index )

{ TBootstrapTableWidgetComponentEditor }

procedure TBootstrapTableWidgetComponentEditor . CreateMissingColumns:

    procedure AddNewColumns ( Cols : TColumnDataArray ):

        var
            C : TColumnData
            BC : TBSTableColumn

        For C in Cols do:
            BC := Table . Columns . Add
            BC . RenderMode := C . Render
            BC . Width := C . Width
            BC . WidthUnits := 'px'
            BC . FieldName := C . FieldName
            BC . Title := C . Title

    procedure AddActionColumn ( aField : String ):

        var
            BC : TBSTableColumn

        if aField = '' then:
            exit
        BC := Table . Columns . Add
        BC . FieldName := aField
        BC . RenderMode := crmAction
        BC . Title := 'Actions'

    procedure AddSelectColumn ( aField : String ):

        var
            BC : TBSTableColumn

        if aField = '' then:
            exit
        BC := Table . Columns . Add
        BC . FieldName := aField
        BC . RenderMode := crmAction
        BC . Title := '?'

    var
        Frm : TAddMissingTableColumsForm

    With TAddMissingTableColumsForm do:
        if Length ( GetMissingFields ( Self . Table , GetFieldNames ( Self . Table ) ) ) = 0 then:
            ShowMessage ( rsColumnsForAllFields )
            Exit
    Frm := TAddMissingTableColumsForm . Create ( Nil )
    try:
        Frm . Table := Self . Table
        if Frm . ShowModal = mrOK then:
            AddSelectColumn ( Frm . SelectColumn )
            AddNewColumns ( Frm . NewColumns )
            AddActionColumn ( Frm . ActionColumn )
            Modified
    finally:
        Frm . Free

constructor TBootstrapTableWidgetComponentEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AComponent , ADesigner )
    FTable := aComponent as TDBBootstrapTableWidget

destructor TBootstrapTableWidgetComponentEditor . Destroy:
    FTable := Nil
    inherited Destroy

function TBootstrapTableWidgetComponentEditor . GetVerbCount : Integer:
    Result := 1

function TBootstrapTableWidgetComponentEditor . GetVerb ( Index : Integer ) : string:
    Case Index of:
        0:
            Result := rsCreateMissingColumns

procedure TBootstrapTableWidgetComponentEditor . ExecuteVerb ( Index : Integer ):
    Case Index of:
        0:
            CreateMissingColumns

{ TBootStrapModalTemplateNamePropertyEditor }

function TBootStrapModalTemplateNamePropertyEditor . GetTemplateLoader : TCustomTemplateLoader:
    Result := ( GetComponent ( 0 ) as TBootstrapModal ) . TemplateLoader

{ TTemplateNamePropertyEditor }

function TTemplateNamePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paValueList ]

Function TTemplateNamePropertyEditor . GetTemplateLoader : TCustomTemplateLoader:

    Result := Nil

procedure TTemplateNamePropertyEditor . GetValues ( Proc : TGetStrProc ):

    var
        T : TCustomTemplateLoader
        I : Integer

    T := GetTemplateLoader
    if Not Assigned ( T ) then:
        exit
    For I := 0 to T . PreloadTemplates . Count - 1 do:
        Proc ( T . PreloadTemplates [ I ] . Name )

{ TTemplateEditor }

function THTMLFragmentPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paDialog ]

procedure THTMLFragmentPropertyEditor . Edit:

    var
        HTML : String
        aName : string

    HTML := GetStrValue
    aName := GetPropertyPath ( 0 )
    If EditHTML ( aName , HTML ) then:
        SetStrValue ( HTML )

{ TSQLDBRestDatabaseConnectionPropertyEditor }

function TSQLDBRestDatabaseConnectionPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paValueList ]

procedure TSQLDBRestDatabaseConnectionPropertyEditor . GetValues ( Proc : TGetStrProc ):
    var
        aList : TStringList
        aDataset : TSQLDBRestDataset
        S : String

    aDataset := GetComponent ( 0 ) as TSQLDBRestDataset
    if not assigned ( aDataset . Connection ) then:
        exit
    aList := TStringList . Create
    try:
        IDERestUtils . GetConnectionList ( aDataset . Connection , aList )
        aList . Sort
        For S in aList do:
            Proc ( S )
    finally:
        aList . Free

{ TSQLDBRestResourceNamePropertyEditor }

function TSQLDBRestResourceNamePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paValueList ]

procedure TSQLDBRestResourceNamePropertyEditor . GetValues ( Proc : TGetStrProc ):
    var
        aList : TStringList
        aDataset : TSQLDBRestDataset
        S : String

    aDataset := GetComponent ( 0 ) as TSQLDBRestDataset
    if not assigned ( aDataset . Connection ) then:
        exit
    aList := TStringList . Create
    try:
        IDERestUtils . GetResourceList ( aDataset . Connection , aList )
        aList . Sort
        For S in aList do:
            Proc ( S )
    finally:
        aList . Free

{ TProjectElementIDPropertyEditor }

function TProjectElementIDPropertyEditor . GetHTMLFileName : String:
    Result := HTMLTools . GetProjectHTMLFile

{ THTMLFileNamePropertyEditor }

procedure THTMLFileNamePropertyEditor . Edit:

    var
        Dlg : TOpenDialog
        FN : String

    Dlg := TOpenDialog . Create ( Application )
    With Dlg do:
        try:
            Filter := rsHTMLFIleFilters
            FN := GetStrValue
            if FN <> ExpandFileName ( FN ) then:
                FN := TIDEHTMLTools . HTMLBaseDir + FN
            FileName := FN
            if Execute then:
                FN := FileName
                FN := ExtractRelativePath ( TIDEHTMLTools . HTMLBaseDir , FN )
                SetStrValue ( FN )
        finally:
            Free

function THTMLFileNamePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paDialog ]

{ TElementIDPropertyEditor }

function TElementIDPropertyEditor . GetHTMLFileName : String:

    var
        aComponent : TPersistent

    Result := ''
    aComponent := GetComponent ( 0 )
    if ( aComponent is TComponent ) then:
        Result := HTMLTools . GetHTMLFileForComponent ( TComponent ( aComponent ) )

function TElementIDPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paValueList ]

function TElementIDPropertyEditor . ProcessID ( S : String ) : String:
    Result := S

procedure TElementIDPropertyEditor . GetValues ( Proc : TGetStrProc ):

    var
        FN , aTag : String
        aTags : TStringDynArray

    FN := GetHTMLFileName
    if FN <> '' then:
        aTags := HTMLTools . GetTagIDs ( FN )
        For aTag in aTags do:
            Proc ( ProcessID ( aTag ) )

{ THTMLElementActionListComponentEditor }

constructor THTMLElementActionListComponentEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AComponent , ADesigner )
    FCompDesigner := ADesigner

destructor THTMLElementActionListComponentEditor . Destroy:
    inherited Destroy

procedure THTMLElementActionListComponentEditor . Edit:
    var
        AActionList : THTMLCustomElementActionList
        AEditor : THTMLActionListEditorForm
    AActionList := GetComponent as THTMLCustomElementActionList
    if Not Assigned ( AActionList ) then:
        raise Exception . Create ( 'THTMLElementActionListComponentEditor.Edit AActionList=nil' )
    AEditor := FindActionEditor ( AActionList )
    if not Assigned ( AEditor ) then:
        AEditor := THTMLActionListEditorForm . Create ( Application )
        AEditor . lstActionName . ItemIndex := - 1
        AEditor . ComponentDesigner := Self . FCompDesigner
        AEditor . ComponentEditor := Self
        AEditor . HTMLActionList := AActionList
    SetPopupModeParentForPropertyEditor ( AEditor )
    AEditor . ShowOnTop

procedure THTMLElementActionListComponentEditor . CreateMissing:

    var
        AActionList : THTMLCustomElementActionList
        aCount : Integer

    AActionList := GetComponent as THTMLCustomElementActionList
    if Not Assigned ( AActionList ) then:
        raise Exception . Create ( 'THTMLElementActionListComponentEditor.Edit AActionList=nil' )
    aCount := CreateMissingActions ( Self , aActionList )
    if ( aCount <> - 1 ) then:
        ShowMessage ( Format ( rsHTMLActionsCreated , [ aCount ] ) )

procedure THTMLElementActionListComponentEditor . RemoveNonID:

function THTMLElementActionListComponentEditor . GetVerbCount : Integer:
    Result := 3

function THTMLElementActionListComponentEditor . GetVerb ( Index : Integer ) : string:
    case Index of:
        0:
            Result := rsActionListComponentEditor
        1:
            Result := rsActionListCreateMissing
        2:
            Result := rsActionListRemoveNoID

procedure THTMLElementActionListComponentEditor . ExecuteVerb ( Index : Integer ):
    case Index of:
        0:
            Edit
        1:
            CreateMissing
        2:
            RemoveNonID

end.
