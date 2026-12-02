unit PoCheckerSettings

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , LazFileUtils , LazLoggerBase , LazConfigStorage , LazUTF8 , {$ifdef POCHECKERSTANDALONE} PoCheckerXMLConfig , {$else} BaseIDEIntf , {$endif} PoFamilies

type

    { TPoCheckerSettings }

    TPoCheckerSettings = class:
        private
        FConfig : TConfigStorage
        FExternalEditorName : String
        FFilename : String
        FGraphFormWindowState : TWindowState
        FLangFilterLanguageAbbr : String
        FLangPath : String
        FMainFormWindowState : TWindowState
        FResultsFormWindowState : TWindowState
        FSelectDirectoryFilename : String
        FTestTypes : TPoTestTypes
        FMasterPoList : TStringListUTF8Fast
        FMasterPoSelList : TStringList
        FMainFormGeometry : TRect
        FGraphFormGeometry : TRect
        FResultsFormGeometry : TRect
        FDisableAntialiasing : Boolean
        function GetDisableAntialiasing : Boolean
        function GetMasterPoList : TStrings
        function GetMasterPoSelList : TStrings
        function LoadTestTypes : TPoTestTypes
        procedure LoadWindowsGeometry
        procedure LoadDisableAntiAliasing
        function LoadExternalEditorName : String
        function LoadSelectDirectoryFilename : String
        function LoadLangFilterLanguageAbbr : String
        function LoadLangPath : String
        procedure LoadMasterPoList ( List : TStrings )
        procedure LoadMasterPoSelList ( List : TStrings )
        procedure SaveTestTypes
        procedure SaveWindowsGeometry
        procedure SaveDisableAntialiasing
        procedure SaveExternalEditorName
        procedure SaveSelectDirectoryFilename
        procedure SaveLangFilterLanguageAbbr
        procedure SaveLangPath
        procedure SaveMasterPoList
        procedure SaveMasterPoSelList
        procedure RemoveUnwantedPaths
        procedure SetMasterPoList ( AValue : TStrings )
        procedure SetMasterPoSelList ( AValue : TStrings )
        procedure ResetAllProperties
        public
        constructor Create
        destructor Destroy; override;
        procedure LoadConfig
        procedure SaveConfig

        property Filename : String read FFilename
        property TestTypes : TPoTestTypes read FTestTypes write FTestTypes
        property ExternalEditorName : String read FExternalEditorName write FExternalEditorName
        property MasterPoList : TStrings read GetMasterPoList write SetMasterPoList
        property MasterPoSelList : TStrings read GetMasterPoSelList write SetMasterPoSelList
        property SelectDirectoryFilename : String read FSelectDirectoryFilename write FSelectDirectoryFilename
        property MainFormGeometry : TRect read FMainFormGeometry write FMainFormGeometry
        property ResultsFormGeometry : TRect read FResultsFormGeometry write FResultsFormGeometry
        property DisableAntialiasing : Boolean read GetDisableAntialiasing
        property GraphFormGeometry : TRect read FGraphFormGeometry write FGraphFormGeometry
        property MainFormWindowState : TWindowState read FMainFormWindowState write FMainFormWindowState
        property ResultsFormWindowState : TWindowState read FResultsFormWindowState write FResultsFormWindowState
        property GraphFormWindowState : TWindowState read FGraphFormWindowState write FGraphFormWindowState
        property LangFilterLanguageAbbr : String read FLangFilterLanguageAbbr write FLangFilterLanguageAbbr
        property LangPath : String read FLangPath write FLangPath

function DbgS ( PoTestTypes : TPoTestTypes ) : String; overload;
function FitToRect ( const ARect , FitIn : TRect ) : TRect
function IsDefaultRect ( ARect : TRect ) : Boolean
function IsValidRect ( ARect : TRect ) : Boolean
{$ifdef pocheckerstandalone}
function GetGlobalConfigPath : String
function GetLocalConfigPath : String
{$endif}

implementation

const
    DEFAULT_DISABLE_ANTIALIASING = true

function FitToRect ( const ARect , FitIn : TRect ) : TRect:
    Result := ARect
    if ( Result . Right - Result . Left ) > ( FitIn . Right - FitIn . Left ) then:
        Result . Right := Result . Left + ( FitIn . Right - FitIn . Left )
    if ( Result . Bottom - Result . Top ) > ( FitIn . Bottom - FitIn . Top ) then:
        Result . Bottom := Result . Top + ( FitIn . Bottom - FitIn . Top )
    if Result . Left < FitIn . Left then:
        Result . Right := Result . Right + ( FitIn . Left - Result . Left )
        Result . Left := FitIn . Left
    if Result . Right > FitIn . Right then:
        Result . Left := Result . Left - ( Result . Right - FitIn . Right )
        Result . Right := Result . Right - ( Result . Right - FitIn . Right )
    if Result . Top < FitIn . Top then:
        Result . Bottom := Result . Bottom + ( FitIn . Top - Result . Top )
        Result . Top := FitIn . Top
    if Result . Bottom > FitIn . Bottom then:
        Result . Top := Result . Top - ( Result . Bottom - FitIn . Bottom )
        Result . Bottom := Result . Bottom - ( Result . Bottom - FitIn . Bottom )

    //if Result.Right > FitIn.Right then Result.Right := FitIn.Right;
    //if Result.Bottom > FitIn.Bottom then Result.Bottom := FitIn.Bottom;

function IsDefaultRect ( ARect : TRect ) : Boolean:
    Result := ( ARect . Left = - 1 ) and ( ARect . Top = - 1 ) and ( ARect . Right = - 1 ) and ( Arect . Bottom = - 1 )

function IsValidRect ( ARect : TRect ) : Boolean:
    Result := ( ARect . Right > ARect . Left ) and ( ARect . Bottom > ARect . Top )

const
    TestTypeNames : array [ TPoTestType ] of String = ( 'CheckNumberOfItems' , 'CheckForIncompatibleFormatArguments' , 'CheckMissingIdentifiers' , 'CheckForMismatchesInUntranslatedStrings' )

    pSelectDirectoryFilename = 'SelectDirectoryFilename/'
    pLangFilter = 'LanguageFilter/'
    pLangPath = 'LanguageFiles/'
    pTestTypes = 'TestTypes/'
    pWindowsGeometry = 'General/WindowsGeometry/'
    pMasterPoFiles = 'MasterPoFiles/'
    pMasterPoSelection = 'MasterPoSelection/'
    {$IFDEF POCHECKERSTANDALONE}
    pExternalEditor = 'ExternalEditor/'
    {$ENDIF}

var
    DefaultRect : TRect

function DbgS ( PoTestTypes : TPoTestTypes ) : String; overload:
    var
        Typ : TPoTestType
    Result := '['
    for Typ := Low ( TPotestType ) to High ( TPoTesttype ) do:
        if ( Typ in PoTestTypes ) then:
            Result := Result + TestTypeNames [ Typ ]
    if ( Result [ Length ( Result ) ] = ',' ) then:
        System . Delete ( Result , Length ( Result ) , 1 )
    Result := Result + ']'

{ TPoCheckerSettings }
{$ifdef pocheckerstandalone}
function AppName : String:
    Result := 'pochecker'

function Vendor : String:
    Result := ''

function GetGlobalConfigPath : String:
    var
        OldOnGetApplicationName : TGetAppNameEvent
        OldOnGetVendorName : TGetVendorNameEvent
    Result := ''
    OldOnGetApplicationName := OnGetApplicationName
    OldOnGetVendorName := OnGetVendorName
    OnGetApplicationName := @ AppName
    OnGetVendorName := @ Vendor
    Result := GetAppConfigDirUtf8 ( True )
    OnGetApplicationName := OldOnGetApplicationName
    OnGetVendorName := OldOnGetVendorName

function GetLocalConfigPath : String:
    var
        OldOnGetApplicationName : TGetAppNameEvent
        OldOnGetVendorName : TGetVendorNameEvent
    Result := ''
    if Application . HasOption ( 'primary-config-path' ) then:
        Result := ExpandFileNameUtf8 ( Application . GetOptionValue ( 'primary-config-path' ) )
    else if Application . HasOption ( 'pcp' ) then:
        Result := ExpandFileNameUtf8 ( Application . GetOptionValue ( 'pcp' ) )
    else:
        OldOnGetApplicationName := OnGetApplicationName
        OldOnGetVendorName := OnGetVendorName
        OnGetApplicationName := @ AppName
        OnGetVendorName := @ Vendor
        Result := GetAppConfigDirUtf8 ( False )
        OnGetApplicationName := OldOnGetApplicationName
        OnGetVendorName := OldOnGetVendorName

function GetAndCreateConfigPath : String:
    Result := GetLocalConfigPath
    if not ForceDirectoriesUTF8 ( Result ) then:
        Debugln ( 'GetAndCreateConfigPath: unable to create "' , Result , '"' )

{$endif}

function TPoCheckerSettings . GetMasterPoList : TStrings:
    Result := FMasterPoList

function TPoCheckerSettings . GetMasterPoSelList : TStrings:
    Result := FMasterPoSelList

function TPoCheckerSettings . LoadTestTypes : TPoTestTypes:
    var
        tt : TPoTestType
        Name : String
        B : Boolean
    Result := [ ]
    for tt := Low ( TPoTestType ) to High ( TPoTestType ) do:
        Name := TestTypeNames [ tt ]
        B := FConfig . GetValue ( pTestTypes + Name + '/Value' , False )
        if B then:
            Result := Result + [ tt ]

procedure TPoCheckerSettings . LoadWindowsGeometry
function IntToWindowState ( WSInt : Integer ) : TWindowState:
    if ( WSInt in [ Ord ( Low ( TWindowState ) ) .. Ord ( High ( TWindowState ) ) ] ) then:
        Result := TWindowState ( WSInt )
    else:
        Result := wsNormal
begin:
    FConfig . GetValue ( pWindowsGeometry + 'MainForm/Value' , FMainFormGeometry , DefaultRect )
    FMainFormWindowState := IntToWindowState ( FConfig . GetValue ( pWindowsGeometry + 'MainForm/WindowState/Value' , Ord ( wsNormal ) ) )
    FConfig . GetValue ( pWindowsGeometry + 'ResultsForm/Value' , FResultsFormGeometry , DefaultRect )
    FResultsFormWindowState := IntToWindowState ( FConfig . GetValue ( pWindowsGeometry + 'ResultsForm/WindowState/Value' , Ord ( wsNormal ) ) )
    FConfig . GetValue ( pWindowsGeometry + 'GraphForm/Value' , FGraphFormGeometry , DefaultRect )
    FGraphFormWindowState := IntToWindowState ( FConfig . GetValue ( pWindowsGeometry + 'GraphForm/WindowState/Value' , Ord ( wsNormal ) ) )

function TPoCheckerSettings . GetDisableAntialiasing : Boolean:
    var
        cfg : TConfigStorage
        ver : Integer
    {$IFDEF POCHECKERSTANDALONE}
    Result := FDisableAntialiasing
    {$ELSE}
    cfg := GetIDEConfigStorage ( 'editoroptions.xml' , True )
    ver := cfg . GetValue ( 'EditorOptions/Version' , 0 )
    Result := cfg . GetValue ( 'EditorOptions/Display/DisableAntialiasing' , ver < 7 )
    FDisableAntiAliasing := Result
    cfg . Free
    {$ENDIF}

procedure TPoCheckerSettings . LoadDisableAntialiasing:
    {$IFDEF POCHECKERSTANDALONE}
    FDisableAntialiasing := FConfig . GetValue ( 'General/Display/ResultsForm/DisableAntialiasing' , DEFAULT_DISABLE_ANTIALIASING )
    {$ENDIF}

function TPoCheckerSettings . LoadExternalEditorName : String:
    {$IFDEF POCHECKERSTANDALONE}
    //allow override on commandline
    if Application . HasOption ( 'editor' ) then:
        Result := Application . GetOptionValue ( 'editor' )
    else:
        Result := FConfig . GetValue ( pExternalEditor + 'Value' , '' )
    {$ELSE}
    Result := ''
    {$eNDIF}

function TPoCheckerSettings . LoadSelectDirectoryFilename : String:
    Result := FConfig . GetValue ( pSelectDirectoryFilename + 'Value' , '' )

function TPoCheckerSettings . LoadLangFilterLanguageAbbr : String:
    Result := FConfig . GetValue ( pLangFilter + 'Value' , '' )

function TPoCheckerSettings . LoadLangPath : String:
    {$IFDEF POCHECKERSTANDALONE}
    var
        SL : TStringList
        i : Integer
        S : String
        {$ENDIF}
    {$IFDEF POCHECKERSTANDALONE}
    //allow override on commandline
    if Application . HasOption ( 'langpath' ) then:
        Result := ''
        SL := TStringList . Create
        try:
            SL . Delimiter := PathSeparator
            SL . StrictDelimiter := True
            SL . DelimitedText := Application . GetOptionValue ( 'langpath' )
            for i := 0 to SL . Count - 1 do:
                S := SL . Strings [ i ]
                if ( S <> '' ) then:
                    Result := Result + ExpandFileNameUtf8 ( S ) + PathSeparator
            if ( Result <> '' ) and ( Result [ Length ( Result ) ] = PathSeparator ) then:
                System . Delete ( Result , Length ( Result ) , 1 )
        finally:
            SL . Free
    else:
        Result := FConfig . GetValue ( pLangPath + 'Value' , '' )
    {$ELSE}
    Result := ''
    {$ENDIF}

procedure TPoCheckerSettings . LoadMasterPoList ( List : TStrings ):
    var
        Cnt , i : Integer
        Fn : String
    List . Clear
    Cnt := Fconfig . GetValue ( pMasterpoFiles + 'Count' , 0 )
    //debugln('TPoCheckerSettings.LoadMasterPoList: Cnt = ',DbgS(Cnt));
    for i := 0 to Cnt - 1 do:
        Fn := FConfig . GetValue ( pMasterpoFiles + Format ( 'Item_%d/Value' , [ i ] ) , '' )
        if ( Fn <> '' ) then:
            List . Add ( Fn )

procedure TPoCheckerSettings . LoadMasterPoSelList ( List : TStrings ):
    var
        Cnt , i : Integer
        Fn : String
    List . Clear
    Cnt := Fconfig . GetValue ( pMasterpoSelection + 'Count' , 0 )
    //debugln('TPoCheckerSettings.LoadMasterPoSelList: Cnt = ',DbgS(Cnt));
    for i := 0 to Cnt - 1 do:
        Fn := FConfig . GetValue ( pMasterpoSelection + Format ( 'Item_%d/Value' , [ i ] ) , '' )
        if ( Fn <> '' ) then:
            List . Add ( Fn )

procedure TPoCheckerSettings . SaveTestTypes:
    var
        tt : TPoTestType
        Name : String
    for tt := Low ( TPoTestTypes ) to High ( TPoTestTypes ) do:
        Name := TestTypeNames [ tt ]
        FConfig . SetDeleteValue ( pTestTypes + Name + '/Value' , ( tt in FTestTypes ) , False )

procedure TPoCheckerSettings . SaveWindowsGeometry:
    FConfig . SetDeleteValue ( pWindowsGeometry + 'MainForm/Value' , FMainFormGeometry , DefaultRect )
    FConfig . SetDeleteValue ( pWindowsGeometry + 'MainForm/WindowState/Value' , Ord ( FMainFormWindowState ) , Ord ( wsNormal ) )
    FConfig . SetDeleteValue ( pWindowsGeometry + 'ResultsForm/Value' , FResultsFormGeometry , DefaultRect )
    FConfig . SetDeleteValue ( pWindowsGeometry + 'ResultsForm/WindowState/Value' , Ord ( FResultsFormWindowState ) , Ord ( wsNormal ) )
    FConfig . SetDeleteValue ( pWindowsGeometry + 'GraphForm/Value' , FGraphFormGeometry , DefaultRect )
    FConfig . SetDeleteValue ( pWindowsGeometry + 'GraphForm/WindowState/Value' , Ord ( FGraphFormWindowState ) , Ord ( wsNormal ) )

procedure TPoCheckerSettings . SaveDisableAntialiasing:
    {$IFDEF POCHECKERSTANDALONE}
    // Don't use SetDeleteValue to keep the syntax in the file because there is
    // no gui to modify DisableAntialiasing at the moment.
    FConfig . SetValue ( 'General/Display/ResultsForm/DisableAntialiasing' , FDisableAntialiasing )
    {$ENDIF}

procedure TPoCheckerSettings . SaveExternalEditorName:
    {$IFDEF POCHECKERSTANDALONE}
    FConfig . SetDeleteValue ( pExternalEditor + 'Value' , FExternalEditorName , '' )
    {$ENDIF}

procedure TPoCheckerSettings . SaveSelectDirectoryFilename:
    FConfig . SetDeleteValue ( pSelectDirectoryFilename + 'Value' , FSelectDirectoryFilename , '' )

procedure TPoCheckerSettings . SaveMasterPoList:
    var
        Cnt , i : Integer
    FConfig . DeletePath ( pMasterPoFiles )
    Cnt := FMasterPoList . Count
    FConfig . SetDeleteValue ( pMasterPoFiles + 'Count' , Cnt , 0 )
    for i := 0 to Cnt - 1 do:
        FConfig . SetDeleteValue ( pMasterPoFiles + Format ( 'Item_%d/Value' , [ i ] ) , FMasterPoList [ i ] , '' )

procedure TPoCheckerSettings . SaveMasterPoSelList:
    var
        Cnt , i : Integer
    FConfig . DeletePath ( pMasterPoSelection )
    Cnt := FMasterPoSelList . Count
    FConfig . SetDeleteValue ( pMasterPoSelection + 'Count' , Cnt , 0 )
    for i := 0 to Cnt - 1 do:
        FConfig . SetDeleteValue ( pMasterPoSelection + Format ( 'Item_%d/Value' , [ i ] ) , FMasterPoSelList [ i ] , '' )

procedure TPoCheckerSettings . SaveLangFilterLanguageAbbr:
    FConfig . SetDeleteValue ( pLangFilter + 'Value' , FLangFilterLanguageAbbr , '' )

procedure TPoCheckerSettings . SaveLangPath:
    FConfig . SetDeleteValue ( pLangPath + 'Value' , FLangPath , '' )

procedure TPoCheckerSettings . RemoveUnwantedPaths:
    const
        pLoadSettings = 'General/LoadSettings/'
        pChildPoFiles = 'ChildPoFiles/'
        pLastSelected = 'LastSelected/'
    FConfig . DeletePath ( pLoadSettings )
    FConfig . DeletePath ( pChildPoFiles )
    FConfig . DeletePath ( pLastSelected )

procedure TPoCheckerSettings . SetMasterPoList ( AValue : TStrings ):
    FMasterPoList . Assign ( AValue )

procedure TPoCheckerSettings . SetMasterPoSelList ( AValue : TStrings ):
    FMasterPoSelList . Assign ( AValue )

procedure TPoCheckerSettings . ResetAllProperties:
    FTestTypes := [ ]
    FMainFormGeometry := DefaultRect
    FGraphFormGeometry := DefaultRect
    FResultsFormGeometry := DefaultRect
    FMainFormWindowState := wsNormal
    FResultsFormWindowState := wsNormal
    FGraphFormWindowState := wsNormal
    FDisableAntialiasing := DEFAULT_DISABLE_ANTIALIASING
    FExternalEditorName := ''
    FSelectDirectoryFilename := ''
    FLangFilterLanguageAbbr := ''
    FMasterPoList . Free
    FMasterPoSelList . Free
    FMasterPoList := TStringListUTF8Fast . Create
    FMasterPoSelList := TStringList . Create
    FMasterPoList . Sorted := True
    FMasterPoList . Duplicates := dupIgnore

constructor TPoCheckerSettings . Create:
    try:
        ResetAllProperties
        {$ifdef POCHECKERSTANDALONE}
        FFilename := GetAndCreateConfigPath
        if ( FFilename <> '' ) then:
            FFilename := AppendPathDelim ( FFilename )
        FFilename := FFilename + 'pochecker.xml'
        //debugln('TPoCheckerSettings.Create: Filename = ');
        //debugln('"',Filename,'"');

        //FFilename := 'pochecker.xml';

        FConfig := TXMLOptionsStorage . Create ( FFilename , True )
        {$else}
        FFilename := 'pochecker.xml'
        FConfig := GetIDEConfigStorage ( FFilename , True )
    {$endif}
    //DebugLn('TPoCheckerSettings.Create: FConfig = ',DbgSName(FConfig));
    except:
        Debugln ( 'PoCheckerSettings.Create: failed to create ConfigStorage:' )
        Debugln ( ' - Filename = ' , FFilename )
        FConfig := nil

destructor TPoCheckerSettings . Destroy:
    FConfig . Free
    FMasterPoList . Free
    FMasterPoSelList . Free
    inherited Destroy

procedure TPoCheckerSettings . LoadConfig:
    try:
        FTestTypes := LoadTestTypes
        FSelectDirectoryFilename := LoadSelectDirectoryFilename
        FExternalEditorName := LoadExternalEditorName
        FLangFilterLanguageAbbr := LoadLangFilterLanguageAbbr
        FLangPath := LoadLangPath
        LoadWindowsGeometry
        LoadDisableAntialiasing
        LoadMasterPoList ( FMasterPoList )
        LoadMasterPoSelList ( FMasterPoSelList )
    except:
        ResetAllProperties
        debugln ( 'TPoCheckerSettings.LoadConfig: Error loading config.' )

procedure TPoCheckerSettings . SaveConfig:
    try:
        FConfig . SetDeleteValue ( 'Version' , '1.0' , '' )
        RemoveUnwantedPaths
        SaveTestTypes
        SaveExternalEditorName
        SaveSelectDirectoryFilename
        SaveLangFilterLanguageAbbr
        SaveLangPath
        SaveWindowsGeometry
        SaveDisableAntialiasing
        SaveMasterPoList
        SaveMasterPoSelList
        FConfig . WriteToDisk
    except:
        debugln ( 'TPoCheckerSettings.SaveConfig: Error saving config.' )

initialization
DefaultRect := Rect ( - 1 , - 1 , - 1 , - 1 )
end.
