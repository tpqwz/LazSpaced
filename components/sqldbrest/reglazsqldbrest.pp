unit reglazsqldbrest

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , PropEdits , ComponentEditors , PropEditUtils , ProjectIntf , ProjectResourcesIntf , sqldb , sqldbrestschema , sqldbrestcsv , sqldbrestxml , sqldbrestcds , sqldbrestado , sqldbrestio , sqldbrestauth , sqldbrestbridge , sqldbrestmodule

type

    { ---------------------------------------------------------------------
    Property editors
    ---------------------------------------------------------------------}

    { TSQLDBConnectionTypePropertyEditor }

    TSQLDBConnectionTypePropertyEditor = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure SetValue ( const NewValue : ansistring ); override;

    { TSQLDBRestDefaultConnectionPropertyEditor }

    TSQLDBRestDefaultConnectionPropertyEditor = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure SetValue ( const NewValue : ansistring ); override;

    { TSQLDBRestInOutFormatPropertyEditor }

    TSQLDBRestInOutFormatPropertyEditor = class ( TStringPropertyEditor ):
        public
        Class Function StreamType : TRestStreamerType; virtual; abstract;
        function GetAttributes : TPropertyAttributes; override;
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure SetValue ( const NewValue : ansistring ); override;

    { TSQLDBRestInputFormatPropertyEditor }

    TSQLDBRestInputFormatPropertyEditor = class ( TSQLDBRestInOutFormatPropertyEditor ):
        Class Function StreamType : TRestStreamerType; override;

    { TSQLDBRestOutputFormatPropertyEditor }

    TSQLDBRestOutputFormatPropertyEditor = class ( TSQLDBRestInOutFormatPropertyEditor ):
        Class Function StreamType : TRestStreamerType; override;

    { TSQLDBRestResourceNamePropertyEditor }

    TSQLDBRestResourceNamePropertyEditor = class ( TStringPropertyEditor ):
        protected
        function GetResourceList : TSQLDBRestResourceList; virtual;
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure GetValues ( Proc : TGetStrProc ); override;

    { ---------------------------------------------------------------------
    Component editors
    ---------------------------------------------------------------------}

    { TSQLDBRestSchemaComponentEditor }

    TSQLDBRestSchemaComponentEditor = class ( TComponentEditor ):
        private
        procedure DoLoadSchemaFromConnection ( S : TSQLDBRestSchema )
        procedure EditSchema ( S : TSQLDBRestSchema )
        procedure FillSchema ( S : TSQLDBRestSchema ; Conn : TSQLDBRestConnection ; Opts : TRestFieldOptions ; AllTables : Boolean )
        function GetSchemaConnections ( S : TSQLDBRestSchema ) : TSQLDBRestConnectionList
        function GetTableList ( aConn : TSQLConnection ; aList : TStrings ) : Boolean
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;

    { TSQLDBRestDispatcherComponentEditor }

    TSQLDBRestDispatcherComponentEditor = class ( TComponentEditor ):
        private
        procedure ExposeConnection ( D : TSQLDBRestDispatcher )
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;

    { ---------------------------------------------------------------------
    Rest Module
    ---------------------------------------------------------------------}

    TFileRestModule = class ( TFileDescPascalUnitWithResource ):
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string; override;

Procedure Register

implementation

// Lazarus
// FPC
// This package
uses LResources , codecache , Controls , Forms , Dialogs , SrcEditorIntf , lazideintf , FormEditingIntf , codetoolmanager , IDEOptionsIntf , IDEOptEditorIntf , sqldbrestini , frmsqldbrestselectconn , frmsqldbrestdispatchini , frmsqldbrestselecttables , dlgeditsqldbrestschema , schemaeditorconf , reslazsqldbrest , fraidesqldbrestsettings

var
    FileDescriptorRestModule : TFileRestModule
    SQLDBRestOptionsFrameID : Integer = 2100

Procedure Register:

    RegisterComponents ( 'fpWeb' , [ TSQLDBRESTDispatcher , TSQLDBRESTSchema , TRESTBasicAuthenticator , TSQLDBRestBusinessProcessor ] )
    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TSQLDBRestConnection , 'ConnectionType' , TSQLDBConnectionTypePropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TSQLDBRestDispatcher , 'OutputFormat' , TSQLDBRestOutputFormatPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TSQLDBRestDispatcher , 'InputFormat' , TSQLDBRestInPutFormatPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( UTF8String ) , TSQLDBRestDispatcher , 'DefaultConnection' , TSQLDBRestDefaultConnectionPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( UTF8String ) , TSQLDBRestBusinessProcessor , 'ResourceName' , TSQLDBRestResourceNamePropertyEditor )
    RegisterComponentEditor ( TSQLDBRESTSchema , TSQLDBRESTSchemaComponentEditor )
    RegisterComponentEditor ( TSQLDBRestDispatcher , TSQLDBRestDispatcherComponentEditor )
    SchemaSettings . LoadFromFile ( IncludeTrailingPathDelimiter ( LazarusIDE . GetPrimaryConfigPath ) + 'schemaeditor.ini' )
    FileDescriptorRestModule := TFileRestModule . Create
    RegisterProjectFileDescriptor ( FileDescriptorRestModule )
    FormEditingHook . RegisterDesignerBaseClass ( TSQLDBRestModule )
    // add IDE options frame
    SQLDBRestOptionsFrameID := RegisterIDEOptionsEditor ( GroupEnvironment , TSQLDBRestConfigFrame , SQLDBRestOptionsFrameID ) ^ . Index

{ TSQLDBRestSchemaComponentEditor }

Function GetFileName ( var aFileName : UTF8String ; aFilters : UTF8String ; ForSave : Boolean = False ) : Boolean:

    var
        Dlg : TFileDialog
        aDir : String

    aDir := ExtractFilePath ( LazarusIDE . ActiveProject . ProjectInfoFile )
    if forSave then:
        DLG := TSaveDialog . Create ( Application )
        With TSaveDialog ( DLG ) do:
            Options := Options + [ ofPathMustExist , ofOverwritePrompt ]
    else:
        DLG := TOpenDialog . Create ( Application )
        With TOpenDialog ( DLG ) do:
            Options := Options + [ ofFileMustExist ]
    try:
        DLG . InitialDir := aDir
        DLG . FileName := aFileName
        DLG . Filter := aFilters
        DLG . DefaultExt := ExtractFileExt ( aFileName )
        Result := Dlg . Execute
        if Result then:
            aFileName := DLG . FileName
    finally:
        Dlg . Free

{ TSQLDBRestResourceNamePropertyEditor }

function TSQLDBRestResourceNamePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paSortList , paValueList , paRevertable ]

function TSQLDBRestResourceNamePropertyEditor . GetResourceList : TSQLDBRestResourceList:

    var
        S : TSQLDBRestSchema
        C : TPersistent

    Result := Nil
    C := TPersistent ( GetComponent ( 0 ) )
    if not ( Assigned ( C ) and ( C is TSQLDBRestBusinessProcessor ) ) then:
        exit
    S := TSQLDBRestBusinessProcessor ( C ) . Schema
    if Assigned ( S ) then:
        Result := S . Resources

procedure TSQLDBRestResourceNamePropertyEditor . GetValues ( Proc : TGetStrProc ):

    var
        L : TSQLDBRestResourceList
        i : Integer

    L := GetResourceList
    if Not Assigned ( L ) then:
        exit
    For I := 0 to L . Count - 1 do:
        Proc ( L [ i ] . ResourceName )

{ TSQLDBRestDefaultConnectionPropertyEditor }

function TSQLDBRestDefaultConnectionPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paSortList , paValueList , paRevertable ]

procedure TSQLDBRestDefaultConnectionPropertyEditor . GetValues ( Proc : TGetStrProc ):

    var
        I : Integer
        D : TSQLDBRestDispatcher

    D := GetComponent ( 0 ) as TSQLDBRestDispatcher
    for I := 0 to D . Connections . Count - 1 do:
        Proc ( D . Connections [ i ] . Name )

procedure TSQLDBRestDefaultConnectionPropertyEditor . SetValue ( const NewValue : ansistring ):
    inherited SetValue ( NewValue )

{ TSQLDBRestOutputFormatPropertyEditor }

class function TSQLDBRestOutputFormatPropertyEditor . StreamType : TRestStreamerType:
    Result := rstOutput

{ TSQLDBRestInputFormatPropertyEditor }

class function TSQLDBRestInputFormatPropertyEditor . StreamType : TRestStreamerType:
    Result := rstInput

{ TSQLDBRestInOutFormatPropertyEditor }

function TSQLDBRestInOutFormatPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paSortList , paValueList , paRevertable ]

procedure TSQLDBRestInOutFormatPropertyEditor . GetValues ( Proc : TGetStrProc ):
    var
        L : TStringList
        I : Integer
    L := TStringList . Create
    try:
        TStreamerFactory . GetStreamerList ( L , StreamType )
        for I := 0 to L . Count - 1 do:
            Proc ( L [ i ] )
    finally:
        L . Free

procedure TSQLDBRestInOutFormatPropertyEditor . SetValue ( const NewValue : ansistring ):
    inherited SetValue ( NewValue )

{ TSQLDBRestDispatcherComponentEditor }

procedure TSQLDBRestDispatcherComponentEditor . ExposeConnection ( D : TSQLDBRestDispatcher ):

    var
        C : TSQLDBRestConnection
        aSchema : TSQLDBRestSchema
        aOptions : TRestFieldOptions
        allTables : Boolean

    C := SelectRestConnection ( D . Connections , aOptions , allTables )
    if C = Nil then:
        exit
    aSchema := D . ExposeConnection ( Designer . LookupRoot , C , Nil , aOptions )
    aSchema . Name := Designer . CreateUniqueComponentName ( aSchema . ClassName )
    Designer . Modified
    // Todo: add Aschema to form.

procedure TSQLDBRestDispatcherComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        FN : UTF8String
        D : TSQLDBRestDispatcher
        OI : TDispatcherIniOptions

    D := Component as TSQLDBRestDispatcher
    Case Index of:
        0:
            ExposeConnection ( D )
            Designer . Modified

        1 , 2:
            FN := Component . Name + '.ini'
            if GetDispatchLoadSaveOptions ( Index = 1 , OI ) then:
                if GetFileName ( FN , 'INI Files|*.ini|All files|' + allFilesMask , Index = 1 ) then:
                    if Index = 0 then:
                        D . SaveToFile ( FN , OI )
                    else:
                        D . LoadFromFile ( FN , OI )
                        Designer . Modified

function TSQLDBRestDispatcherComponentEditor . GetVerb ( Index : Integer ) : string:
    Case Index of:
        0:
            Result := SExposeAConnection
        1:
            Result := SSaveSettingsToIni
        2:
            Result := SLoadSettingsFromIni

function TSQLDBRestDispatcherComponentEditor . GetVerbCount : Integer:
    Result := 3

Function TSQLDBRestSchemaComponentEditor . GetTableList ( aConn : TSQLConnection ; aList : TStrings ) : Boolean:

    var
        L : TStringList
        F : TSQLDBRestSelectTablesForm
    Result := False
    F := Nil
    L := TStringList . Create
    try:
        L . Sorted := true
        aConn . GetTableNames ( L , False )
        if L . Count > 0 then:
            F := TSQLDBRestSelectTablesForm . Create ( Application )
            F . Tables := L
            Result := F . ShowModal = mrOK
            if Result then:
                F . GetSelectedTables ( aList )
    finally:
        L . Free
        F . Free

procedure TSQLDBRestSchemaComponentEditor . FillSchema ( S : TSQLDBRestSchema ; Conn : TSQLDBRestConnection ; Opts : TRestFieldOptions ; AllTables : Boolean ):

    var
        SQLC : TSQLConnection
        T : TSQLTransaction
        sTables : TStrings
        aCount : Integer

    T := Nil
    sTables := nil
    SQLC := Conn . SingleConnection
    if SQLC = Nil then:
        SQLC := TSQLConnector . Create ( Nil )
    try:
        if ( SQLC . Transaction = Nil ) then:
            T := TSQLTransaction . Create ( SQLC )
            SQLC . Transaction := T
            Conn . ConfigConnection ( SQLC )
        SQLC . Connected := true
        if not AllTables then:
            sTables := TStringList . Create
            if not GetTableList ( SQLC , sTables ) then:
                exit
        aCount := S . Resources . Count
        S . PopulateResources ( SQLC , sTables , Opts )
        ShowMessage ( Format ( SAddedNTables , [ S . Resources . Count - aCount ] ) )
        Designer . Modified
    finally:
        T . Free
        if SQLC <> Conn . SingleConnection then:
            SQLC . Free

procedure TSQLDBRestSchemaComponentEditor . DoLoadSchemaFromConnection ( S : TSQLDBRestSchema ):

    var
        L : TStringList
        O : TComponent
        D : TSQLDBRestDispatcher
        I , J : Integer
        Opts : TRestFieldOptions
        Conn : TSQLDBRestConnection
        AllTables : Boolean

    L := TStringList . Create
    try:
        O := S . Owner
        While O <> Nil do:
            for I := 0 to O . ComponentCount - 1 do:
                if O . Components [ i ] is TSQLDBRestDispatcher then:
                    D := O . Components [ i ] as TSQLDBRestDispatcher
                    For J := 0 To D . Connections . Count - 1 do:
                        L . AddObject ( D . Name + '.' + D . Connections [ J ] . Name , D . Connections [ J ] )
            O := O . Owner
        if L . Count = 0 then:
            ShowMessage ( SErrNoConnectionsFound )
        else:
            Conn := SelectRestConnection ( L , Opts , allTables )
            if Conn <> Nil then:
                FillSchema ( S , Conn , Opts , AllTables )
    finally:
        L . Free

Function TSQLDBRestSchemaComponentEditor . GetSchemaConnections ( S : TSQLDBRestSchema ) : TSQLDBRestConnectionList:

    var
        C : TComponent
        I : Integer
        D : TSQLDBRestDispatcher

    C := S . Owner
    Result := Nil
    While ( Result = Nil ) and ( C <> Nil ) do:
        I := 0
        While ( Result = Nil ) and ( I < C . ComponentCount - 1 ) do:
            if C . Components [ i ] is TSQLDBRestDispatcher then:
                D := C . Components [ i ] as TSQLDBRestDispatcher
                if D . Schemas . IndexOfSchema ( S . Name ) <> - 1 then:
                    Result := D . Connections
            Inc ( I )
        C := C . Owner

procedure TSQLDBRestSchemaComponentEditor . EditSchema ( S : TSQLDBRestSchema ):

    var
        Frm : TSQLDBRestSchemaEditorForm
        cList : TSQLDBRestConnectionList

    Frm := TSQLDBRestSchemaEditorForm . Create ( Application )
    try:
        Frm . Schema := S
        cList := GetSchemaConnections ( S )
        if Assigned ( cList ) then:
            Frm . Connections := cList
        if Frm . ShowModal = mrOK then:
            if Frm . SchemaModified then:
                S . Resources . Assign ( frm . Schema . Resources )
            if Frm . ConnectionsModified then:
                if MessageDlg ( Format ( SConnectionsChangedUpdateDispatcher , [ LineEnding ] ) , mtInformation , [ mbYes , mbNo ] , 0 ) = mrYes then:
                    cList . Assign ( frm . Connections )
            Designer . Modified
    finally:
        frm . Free

procedure TSQLDBRestSchemaComponentEditor . ExecuteVerb ( Index : Integer ):

    const
        idxSave = 1

    var
        FN : UTF8String
        S : TSQLDBRestSchema

    S := Component as TSQLDBRestSchema
    Case Index of:
        0:
            EditSchema ( S )
        1 , 2:
            FN := Component . Name + '.json'
            if GetFileName ( FN , Format ( SJSONFilesFilter , [ allFilesMask ] ) , Index = idxSave ) then:
                if idxSave = Index then:
                    S . SaveToFile ( FN )
                else:
                    S . LoadFromFile ( FN )
                    Designer . Modified
        3:
            DoLoadSchemaFromConnection ( S )
            Designer . Modified
        4:
            S . Resources . Clear
            Designer . Modified

function TSQLDBRestSchemaComponentEditor . GetVerb ( Index : Integer ) : string:
    Case Index of:
        0:
            Result := SEditSchema
        1:
            Result := SSaveSchemaToJSONFile
        2:
            Result := SLoadSchemaFromJSONFile
        3:
            Result := SLoadSchemaFromConnection
        4:
            Result := SClearSchema

function TSQLDBRestSchemaComponentEditor . GetVerbCount : Integer:
    Result := 5

function TSQLDBConnectionTypePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paSortList , paValueList , paRevertable ]

procedure TSQLDBConnectionTypePropertyEditor . GetValues ( Proc : TGetStrProc ):
    var
        L : TStringList
        I : Integer
    L := TStringList . Create
    try:
        GetConnectionList ( L )
        for I := 0 to L . Count - 1 do:
            Proc ( L [ i ] )
    finally:
        L . Free

procedure TSQLDBConnectionTypePropertyEditor . SetValue ( const NewValue : ansistring ):
    var
        Comp : TPersistent
        Code : TCodeBuffer
        ConnDef : TConnectionDef
        SrcEdit : TSourceEditorInterface
    if not LazarusIDE . BeginCodeTools then:
        Exit
    SrcEdit := SourceEditorManagerIntf . ActiveEditor
    if SrcEdit = nil then:
        Exit
    Code := TCodeBuffer ( SrcEdit . CodeToolsBuffer )
    if Code = nil then:
        Exit
    Comp := GetComponent ( 0 )
    if Comp is TSQLConnector then:
        ConnDef := GetConnectionDef ( NewValue )
        if Assigned ( ConnDef ) then:
            CodeToolBoss . AddUnitToMainUsesSection ( Code , GetSourceClassUnitName ( ConnDef . ClassType ) , '' )
    inherited

{ TFileDescHTMLModule }

constructor TFileRestModule . Create:
    inherited Create
    Name := 'SQLDB REST Bridge Module'
    ResourceClass := TSQLDBRestModule
    UseCreateFormStatements := true

function TFileRestModule . GetInterfaceUsesSection : string:
    Result := 'SysUtils, Classes '
    if ( GetResourceType = rtLRS ) then:
        Result := Result + ', LResources, '
    Result := Result + ',HTTPDefs, fpHTTP, sqldbrestmodule, sqldbrestbridge'

function TFileRestModule . GetLocalizedName : string:
    Result := SSQLDBRESTModule

function TFileRestModule . GetLocalizedDescription : string:
    Result := SSQLDBRESTModuleDesc

function TFileRestModule . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:

    Result := Inherited GetImplementationSource ( FileName , SourceName , ResourceName )
    if GetResourceType = rtRes then:
        Result := Result + 'initialization' + LineEnding
    Result := Result + ' T' + ResourceName + '.RegisterModule(''REST'');' + LineEnding

initialization
{$i lazsqldbrest_images.inc}
end.
