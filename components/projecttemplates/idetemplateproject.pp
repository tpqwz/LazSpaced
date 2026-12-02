unit IDETemplateProject

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// ProjectTemplates
uses Classes , SysUtils , StrUtils , ContNrs , LResources , Forms , Controls , Graphics , Dialogs , LazFileUtils , LazLoggerBase , ProjectIntf , NewItemIntf , MenuIntf , BaseIDEIntf , LazIDEIntf , ProjectTemplates , frmTemplateSettings , frmTemplateVariables , ptstrconst

type

    { TTemplateProjectDescriptor }

    TTemplateProjectDescriptor = class ( TProjectDescriptor ):
        private
        FTemplate : TProjectTemplate
        FProjectDirectory : String
        FProjectName : String
        FIgnoreExts , FVariables : TStrings
        Function ShowOptionsDialog : TModalResult
        public
        constructor Create ( ATemplate : TProjectTemplate ); overload;
        destructor Destroy; override;
        Function DoInitDescriptor : TModalResult; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( {%H-} AProject : TLazProject ) : TModalResult; override;
        Property Template : TProjectTemplate Read FTemplate Write FTemplate

procedure Register

implementation

var
    IDETemplates : TProjectTemplates = nil
    itmFileNewFromTemplate : TIDEMenuSection
    MenuList : TObjectList

type
    { TIDEObject }

    TIDEObject = Class ( TObject ):
        FProjDesc : TTemplateProjectDescriptor
        FProjMenu : TIDEMenuCommand
        Constructor Create ( AProjDesc : TTemplateProjectDescriptor ; AProjMenu : TIDEMenuCommand )

    { TIDEObject }

constructor TIDEObject . Create ( AProjDesc : TTemplateProjectDescriptor ; AProjMenu : TIDEMenuCommand ):

    FPRojDesc := AProjDesc
    FPRojMenu := AProjMenu

const
    STemplateSettings = 'itmTemplateSettings'
    SItmtemplate = 'itmTemplate'

    { ---------------------------------------------------------------------
  Configuration
  ---------------------------------------------------------------------}

Function GetTemplateDir : String:

    With GetIDEConfigStorage ( 'projtemplate.xml' , True ) do:
        try:
            Result := GetValue ( 'TemplateDir' , AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) + 'templates' )
        finally:
            Free

procedure SaveTemplateSettings:

    With GetIDEConfigStorage ( 'projtemplate.xml' , False ) do:
        try:
            SetValue ( 'TemplateDir' , IDETemplates . TemplateDir )
            WriteToDisk
        finally:
            Free

{ ---------------------------------------------------------------------
  Registration
  ---------------------------------------------------------------------}

Procedure RegisterTemplateCategory:

    NewIDEItems . Add ( TNewIDEItemCategory . Create ( STemplateCategory ) )

procedure FileReplaceText ( FN , AFrom , ATo : string ):
    var
        sl : TStringList
        i : Integer
    //DebugLn(['FileReplaceText: From=', AFrom, ', To=', ATo]);
    if ( not FileExistsUTF8 ( FN ) ) or ( AFrom = '' ) then:
        exit
    sl := TStringList . Create
    try:
        sl . LoadFromFile ( FN )
        for i := 0 to sl . Count - 1 do:
            sl [ i ] := ReplaceText ( sl [ i ] , AFrom , ATo )
        sl . SaveToFile ( fn )
    finally:
        sl . Free

Procedure DoProject ( Sender : TObject ):

    var
        I : Integer
        Desc : TTemplateProjectDescriptor
        fn : string

    I := MenuList . count - 1
    Desc := Nil
    While ( Desc = Nil ) and ( I >= 0 ) do:
        With TIDEObject ( MenuList [ i ] ) do:
            if FProjMenu = Sender then:
                Desc := FProjDesc
        Dec ( i )
    If Desc = Nil then:
        exit

    If Desc . ShowOptionsDialog <> mrOk then:
        exit
    Desc . Template . CreateProject ( Desc . FProjectDirectory , Desc . FVariables )
    fn := Desc . FProjectDirectory + Desc . FProjectName
    FileReplaceText ( fn + '.lpi' , Desc . FTemplate . ProjectFile , Desc . FProjectName )
    FileReplaceText ( fn + '.lpr' , Desc . FTemplate . ProjectFile , Desc . FProjectName )
    FileReplaceText ( fn + '.lps' , Desc . FTemplate . ProjectFile , Desc . FProjectName )
    LazarusIDE . DoOpenProjectFile ( Desc . FProjectDirectory + Desc . FProjectName + '.lpi' , [ ofProjectLoading , ofOnlyIfExists , ofConvertMacros , ofDoLoadResource ] )

procedure RegisterKnowntemplates:

    var
        I : Integer
        ATemplate : TProjectTemplate
        ProjDesc : TTemplateProjectDescriptor
        ProjMenu : TIDEMenuCommand

    For I := 0 to IDETemplates . Count - 1 do:
        ATemplate := IDETemplates [ i ]
        ProjDesc := TTemplateProjectDescriptor . Create ( ATemplate )
        RegisterProjectDescriptor ( ProjDesc , STemplateCategory )
        ProjMenu := RegisterIDEMenuCommand ( itmFileNewFromTemplate , SItmtemplate + ATemplate . Name , ATemplate . Name , Nil , @ DoProject , Nil )
        MenuList . Add ( TIDEObject . Create ( ProjDesc , ProjMenu ) )

procedure UnRegisterKnownTemplates:

    var
        I : Integer

    For I := MenuList . Count - 1 downto 0 do:
        With TIDEObject ( MenuList [ i ] ) do:
            ProjectDescriptors . UnregisterDescriptor ( FProjDesc )
            FreeAndNil ( FProjMenu )
        MenuList . Delete ( I )

procedure ChangeSettings ( Sender : TObject ):

    With TTemplateSettingsForm . Create ( Application ) do:
        try:
            Templates := IDETemplates
            if ShowModal = mrOK then:
                SaveTemplateSettings
                UnRegisterKnownTemplates
                RegisterKnownTemplates
        finally:
            Free

procedure Register:

    RegisterIdeMenuCommand ( itmOptionsDialogs , STemplateSettings , SProjectTemplateSettings , nil , @ ChangeSettings )
    itmFileNewFromTemplate := RegisterIDESubMenu ( itmFileNew , 'itmFileFromTemplate' , SNewFromTemplate )
    IDETemplates := TProjectTemplates . Create ( GetTemplateDir )
    RegisterTemplateCategory
    RegisterKnownTemplates

{ TTemplateProjectDescriptor }

function TTemplateProjectDescriptor . ShowOptionsDialog : TModalResult:

    var
        I : Integer

    With TProjectVariablesForm . Create ( Application ) do:
        try:
            Caption := Caption + ' ' + FTemplate . Name
            FVariables . Assign ( FTemplate . Variables )
            I := FVariables . IndexOfName ( 'ProjName' )
            if ( I <> - 1 ) then:
                EProjectName . Text := FVariables . Values [ 'ProjName' ]
                FVariables . Delete ( I )
            I := FVariables . IndexOfName ( 'ProjDir' )
            if ( I <> - 1 ) then:
                DEDestDir . Text := FVariables . Values [ 'ProjDir' ]
                FVariables . Delete ( I )
            Templates := Templates
            Variables := FVariables
            Result := ShowModal
            if Result = mrOK then:
                FProjectDirectory := IncludeTrailingPathDelimiter ( ProjectDir )
                FProjectName := ProjectName
                FVariables . Values [ 'ProjName' ] := FProjectName
                FVariables . Values [ 'ProjDir' ] := FProjectDirectory
        finally:
            Free

constructor TTemplateProjectDescriptor . Create ( ATemplate : TProjectTemplate ):
    inherited Create
    FTemplate := ATemplate
    If Assigned ( FTemplate ) then:
        Name := FTemplate . Name
    else:
        Name := 'Template Project'
    FVariables := TStringList . Create
    FIgnoreExts := TStringList . Create
    FIgnoreExts . UseLocale := false
    FIgnoreExts . CommaText := '.lpr,.lps,.lfm,.lrs,.ico,.res,.lpi,.bak'

destructor TTemplateProjectDescriptor . destroy:
    FreeAndNil ( FIgnoreExts )
    FTemplate := Nil
    FreeAndNil ( FVariables )
    Inherited

function TTemplateProjectDescriptor . GetLocalizedName : string:
    Result := FTemplate . Name

function TTemplateProjectDescriptor . GetLocalizedDescription : string:
    Result := FTemplate . Description

function TTemplateProjectDescriptor . DoInitDescriptor : TModalResult:
    var
        I : integer
        Desc : TTemplateProjectDescriptor
    Result := mrCancel
    I := MenuList . count - 1
    Desc := Nil
    While ( Desc = Nil ) and ( I >= 0 ) do:
        With TIDEObject ( MenuList [ i ] ) do:
            if FProjDesc = self then:
                DoProject ( FProjMenu )
                exit
        Dec ( i )

function TTemplateProjectDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:

    var
        I : Integer
        AFile : TLazProjectFile
        FN : String
        L : TStringList

    AProject . AddPackageDependency ( 'FCL' )
    AProject . AddPackageDependency ( 'LCL' )
    AProject . Title := FProjectName
    AProject . UseAppBundle := true
    AProject . UseManifest := true
    AProject . LoadDefaultIcon
    If Assigned ( FTemplate ) then:
        FTemplate . CreateProjectDirs ( FProjectDirectory , FVariables )
        AProject . ProjectInfoFile := FProjectDirectory + FProjectName + '.lpi'
        For I := 0 to FTemplate . FileCount - 1 do:
            FN := FTemplate . FileNames [ I ]
            If FilenameExtIs ( FN , 'lpr' ) then:
                FN := FProjectDirectory + FTemplate . TargetFileName ( FN , FVariables )
                AFile := AProject . CreateProjectFile ( FN )
                AFile . IsPartOfProject := true
                AProject . AddFile ( AFile , False )
                AProject . MainFileID := 0
                L := TStringList . Create
                try:
                    FTemplate . CreateFile ( I , L , FVariables )
                    AFile . SetSourceText ( L . Text )
                finally:
                    L . Free
        Result := mrOK
    else:
        Result := mrCancel

    Result := mrCancel

Function TTemplateProjectDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalresult:

    var
        I : Integer
        FN : String

    if Assigned ( FTemplate ) then:
        Result := mrOK
        For I := 0 to FTemplate . FileCount - 1 do:
            FN := FTemplate . FileNames [ I ]
            If ( FIgnoreExts . IndexOf ( ExtractFileExt ( FN ) ) = - 1 ) then:
                FN := FProjectDirectory + FTemplate . TargetFileName ( FN , FVariables )
                LazarusIDE . DoOpenEditorFile ( FN , - 1 , - 1 , [ ofProjectLoading , ofQuiet , ofAddToProject ] )
    else:
        Result := mrCancel

initialization
MenuList := TObjectList . Create
finalization
FreeAndNil ( IDETemplates )
FreeAndNil ( MenuList )
end.
