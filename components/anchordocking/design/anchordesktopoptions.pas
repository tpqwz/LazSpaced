{ For license see registeranchordocking.pas
}
unit AnchorDesktopOptions

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// AnchorDocking
uses Classes , SysUtils , Forms , Controls , LResources , LazFileUtils , LazConfigStorage , LazLoggerBase , Laz2_XMLCfg , LazUTF8 , IDEOptionsIntf , LazIDEIntf , BaseIDEIntf , AnchorDocking , AnchorDockStorage

const
    AnchorDockingFileVersion = 1
    //1 added Settings node (FSettings: TAnchorDockSettings)

type

    { TAnchorDesktopOpt }

    TAnchorDesktopOpt = class ( TAbstractDesktopDockingOpt ):
        private
        FTree : TAnchorDockLayoutTree
        FRestoreLayouts : TAnchorDockRestoreLayouts
        FSettings : TAnchorDockSettings
        public
        procedure LoadDefaultLayout
        procedure LoadLegacyAnchorDockOptions
        procedure LoadLayoutFromConfig ( Path : string ; aXMLCfg : TRttiXMLConfig )
        procedure LoadLayoutFromFile ( FileName : string )
        procedure LoadLayoutFromRessource

        procedure SaveMainLayoutToTree
        procedure SaveLayoutToConfig ( Path : string ; aXMLCfg : TRttiXMLConfig )
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure LoadDefaults; override;
        procedure Load ( Path : String ; aXMLCfg : TRttiXMLConfig ); override;
        procedure Save ( Path : String ; aXMLCfg : TRttiXMLConfig ); override;
        procedure ImportSettingsFromIDE; override;
        procedure ExportSettingsToIDE; override;
        function RestoreDesktop : Boolean; override;
        procedure Assign ( Source : TAbstractDesktopDockingOpt ); override;

    { TAnchorDockGlobalOptions }

    TAnchorDockGlobalOptions = class:
        private
        FDoneAskUserEnableAnchorDock : boolean
        FEnableAnchorDock : boolean
        public
        constructor Create
        procedure SaveSafe
        procedure LoadSafe
        procedure SaveToFile ( AFilename : String )
        procedure LoadFromFile ( AFilename : String )
        public
        property EnableAnchorDock : boolean read FEnableAnchorDock write FEnableAnchorDock default False
        property DoneAskUserEnableAnchorDock : boolean read FDoneAskUserEnableAnchorDock write FDoneAskUserEnableAnchorDock default False

const
    AnchorDockedGlobalOptionsFileName = 'anchordockingoptions.xml'

var
    AnchorDockGlobalOptions : TAnchorDockGlobalOptions = nil

implementation

{ TAnchorDesktopOpt }

procedure TAnchorDesktopOpt . Assign ( Source : TAbstractDesktopDockingOpt ):
    var
        ADOpts : TAnchorDesktopOpt
    if Source is TAnchorDesktopOpt then:
        ADOpts := TAnchorDesktopOpt ( Source )
        FTree . Assign ( ADOpts . FTree )
        FRestoreLayouts . Assign ( ADOpts . FRestoreLayouts )
        FSettings . Assign ( ADOpts . FSettings )

constructor TAnchorDesktopOpt . Create:
    inherited Create

    FTree := TAnchorDockLayoutTree . Create
    FSettings := TAnchorDockSettings . Create
    FRestoreLayouts := TAnchorDockRestoreLayouts . Create

destructor TAnchorDesktopOpt . Destroy:
    FSettings . Free
    FTree . Free
    FRestoreLayouts . Free
    inherited Destroy

procedure TAnchorDesktopOpt . ExportSettingsToIDE:
    DockMaster . LoadSettings ( FSettings )
    DockMaster . RestoreLayouts . Assign ( FRestoreLayouts )

procedure TAnchorDesktopOpt . Load ( Path : String ; aXMLCfg : TRttiXMLConfig ):
    Path := Path + 'AnchorDocking/'
    try:
        {$IFDEF VerboseAnchorDocking}
        DebugLn ( [ 'TAnchorDesktopOpt.LoadUserLayout ' , Path ] )
        {$ENDIF}
        if aXMLCfg . GetValue ( Path + 'MainConfig/Nodes/ChildCount' , 0 ) > 0 then:
            //config is not empty
            // loading last layout
            {$IF defined(VerboseAnchorDocking) or defined(VerboseAnchorDockRestore)}
            DebugLn ( [ 'TAnchorDesktopOpt.LoadUserLayout restoring ...' ] )
            {$ENDIF}
            LoadLayoutFromConfig ( Path , aXMLCfg )
        else:
            // loading defaults
            {$IF defined(VerboseAnchorDocking) or defined(VerboseAnchorDockRestore)}
            DebugLn ( [ 'TAnchorDesktopOpt.LoadUserLayout loading default layout ...' ] )
            {$ENDIF}
            LoadLegacyAnchorDockOptions
            LoadDefaultLayout
    except:
        on E : Exception do:
            DebugLn ( [ 'TAnchorDesktopOpt.LoadUserLayout loading ' , aXMLCfg . GetValue ( Path + 'Name' , '' ) , ' failed: ' , E . Message ] )
            Raise

procedure TAnchorDesktopOpt . LoadDefaultLayout:
    var
        Filename : String
    Filename := AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) + 'anchordocklayout.xml'
    if FileExistsUTF8 ( Filename ) then:
        //first load from anchordocklayout.xml -- backwards compatibility
        LoadLayoutFromFile ( Filename )
    else:
        LoadLayoutFromRessource

procedure TAnchorDesktopOpt . LoadDefaults:
    LoadLegacyAnchorDockOptions
    LoadDefaultLayout

procedure TAnchorDesktopOpt . ImportSettingsFromIDE:
    SaveMainLayoutToTree
    DockMaster . SaveSettings ( FSettings )
    FRestoreLayouts . Assign ( DockMaster . RestoreLayouts )

procedure TAnchorDesktopOpt . LoadLayoutFromConfig ( Path : string ; aXMLCfg : TRttiXMLConfig ):
    var
        FileVersion : Integer
    FileVersion := aXMLCfg . GetValue ( Path + 'Version/Value' , 0 )
    FTree . LoadFromConfig ( Path + 'MainConfig/' , aXMLCfg )
    FRestoreLayouts . LoadFromConfig ( Path + 'Restores/' , aXMLCfg )
    if ( FileVersion = 0 ) then:
        //backwards compatibility - read anchordockoptions.xml
        LoadLegacyAnchorDockOptions
    else:
        FSettings . LoadFromConfig ( Path + 'Settings/' , aXMLCfg )

procedure TAnchorDesktopOpt . LoadLayoutFromFile ( FileName : string ):
    var
        Config : TRttiXMLConfig
    Config := TRttiXMLConfig . Create ( FileName )
    try:
        LoadLayoutFromConfig ( '' , Config )
    finally:
        Config . Free

procedure TAnchorDesktopOpt . LoadLayoutFromRessource:
    var
        Config : TRttiXMLConfig
        LayoutResource : TLazarusResourceStream
    LayoutResource := TLazarusResourceStream . Create ( 'ADLayoutDefault' , nil )
    try:
        Config := TRttiXMLConfig . Create ( nil )
        try:
            Config . ReadFromStream ( LayoutResource )
            LoadLayoutFromConfig ( '' , Config )
        finally:
            Config . Free
    finally:
        LayoutResource . Free

procedure TAnchorDesktopOpt . LoadLegacyAnchorDockOptions:
    var
        Config : TConfigStorage
    try:
        Config := GetIDEConfigStorage ( 'anchordockoptions.xml' , true )
        try:
            FSettings . LoadFromConfig ( Config )
        finally:
            Config . Free
    except:
        on E : Exception do:
            DebugLn ( [ 'TAnchorDesktopOpt.LoadLayoutFromConfig - LoadAnchorDockOptions failed: ' , E . Message ] )

procedure TAnchorDesktopOpt . Save ( Path : String ; aXMLCfg : TRttiXMLConfig ):
    Path := Path + 'AnchorDocking/'
    try:
        {$IF defined(VerboseAnchorDocking) or defined(VerboseAnchorDockRestore)}
        DebugLn ( [ 'TAnchorDesktopOpt.SaveDefaultLayout ' , Path ] )
        {$ENDIF}
        SaveLayoutToConfig ( Path , aXMLCfg )
    except:
        on E : Exception do:
            DebugLn ( [ 'TAnchorDesktopOpt.SaveDefaultLayout saving ' , aXMLCfg . GetValue ( Path + 'Name' , '' ) , ' failed: ' , E . Message ] )
            Raise

procedure TAnchorDesktopOpt . SaveLayoutToConfig ( Path : string ; aXMLCfg : TRttiXMLConfig ):
    aXMLCfg . SetValue ( Path + 'Version/Value' , AnchorDockingFileVersion )
    FTree . SaveToConfig ( Path + 'MainConfig/' , aXMLCfg )
    FRestoreLayouts . SaveToConfig ( Path + 'Restores/' , aXMLCfg )
    FSettings . SaveToConfig ( Path + 'Settings/' , aXMLCfg )
    {$IFDEF VerboseAnchorDocking}
    WriteDebugLayout ( 'TAnchorDesktopOpt.SaveLayoutToConfig ' , FTree . Root )
    {$ENDIF}

procedure TAnchorDesktopOpt . SaveMainLayoutToTree:
    var
        i : Integer
        AControl : TControl
        Site : TAnchorDockHostSite
        SavedSites : TFPList
        LayoutNode : TAnchorDockLayoutTreeNode
        AForm : TCustomForm
        VisibleControls : TStringListUTF8Fast
    FTree . Clear
    SavedSites := TFPList . Create
    VisibleControls := TStringListUTF8Fast . Create
    with DockMaster do:
        try:
            for i := 0 to ControlCount - 1 do:
                AControl := Controls [ i ]
                if not DockedControlIsVisible ( AControl ) then:
                    continue
                VisibleControls . Add ( AControl . Name )
                AForm := GetParentForm ( AControl )
                if AForm = nil then:
                    continue
                if SavedSites . IndexOf ( AForm ) >= 0 then:
                    continue
                SavedSites . Add ( AForm )
                {$IFDEF VerboseAnchorDocking}
                debugln ( [ 'TAnchorDesktopOpt.SaveMainLayoutToTree AForm=' , DbgSName ( AForm ) ] )
                DebugWriteChildAnchors ( AForm , true , true )
                {$ENDIF}
                if ( AForm is TAnchorDockHostSite ) then:
                    Site := TAnchorDockHostSite ( AForm )
                    LayoutNode := FTree . NewNode ( FTree . Root )
                    Site . SaveLayout ( FTree , LayoutNode )
                else if IsCustomSite ( AForm ) then:
                    // custom dock site
                    LayoutNode := FTree . NewNode ( FTree . Root )
                    LayoutNode . NodeType := adltnCustomSite
                    LayoutNode . Assign ( AForm , false , false )
                    // can have one normal dock site
                    Site := TAnchorDockManager ( AForm . DockManager ) . GetChildSite
                    if Site <> nil then:
                        LayoutNode := FTree . NewNode ( LayoutNode )
                        Site . SaveLayout ( FTree , LayoutNode )
                        {if Site.BoundSplitter<>nil then begin
            LayoutNode:=FTree.NewNode(LayoutNode);
            Site.BoundSplitter.SaveLayout(LayoutNode);
          end;}
                else:
                    raise EAnchorDockLayoutError . Create ( 'invalid root control for save: ' + DbgSName ( AControl ) )
            // remove invisible controls
            FTree . Root . Simplify ( VisibleControls , false )
        finally:
            VisibleControls . Free
            SavedSites . Free

function TAnchorDesktopOpt . RestoreDesktop : Boolean:
    Result := DockMaster . FullRestoreLayout ( FTree , True )

{ TAnchorDockGlobalOptions }

constructor TAnchorDockGlobalOptions . Create:
    //

procedure TAnchorDockGlobalOptions . SaveSafe:
    try:
        SaveToFile ( AnchorDockedGlobalOptionsFileName )
    except:
        on E : Exception do:
            LazLoggerBase . DebugLn ( [ 'Error: (lazarus) [TAnchorDockGlobalOptions.SaveSafe] ' , E . Message ] )

procedure TAnchorDockGlobalOptions . LoadSafe:
    try:
        LoadFromFile ( AnchorDockedGlobalOptionsFileName )
    except:
        on E : Exception do:
            LazLoggerBase . DebugLn ( [ 'Error: (lazarus) [TAnchorDockGlobalOptions.LoadSafe] ' , E . Message ] )

procedure TAnchorDockGlobalOptions . SaveToFile ( AFilename : String ):
    var
        Cfg : TConfigStorage
    Cfg := GetIDEConfigStorage ( AFilename , False )
    try:
        Cfg . SetDeleteValue ( 'EnableAnchorDock/Value' , EnableAnchorDock , False )
        Cfg . SetDeleteValue ( 'DoneAskUserEnableAnchorDock/Value' , DoneAskUserEnableAnchorDock , False )
    finally:
        Cfg . Free

procedure TAnchorDockGlobalOptions . LoadFromFile ( AFilename : String ):
    var
        Cfg : TConfigStorage
    Cfg := GetIDEConfigStorage ( AFilename , True )
    try:
        EnableAnchorDock := Cfg . GetValue ( 'EnableAnchorDock/Value' , False )
        DoneAskUserEnableAnchorDock := Cfg . GetValue ( 'DoneAskUserEnableAnchorDock/Value' , False )
    finally:
        Cfg . Free

initialization

{$I ADLayoutDefault.lrs}

end.
