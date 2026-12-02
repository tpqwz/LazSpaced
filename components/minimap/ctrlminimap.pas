{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Abstract:
    Mini map controller
}
unit CtrlMiniMap

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , IDEOptEditorIntf , SrcEditorIntf , LazConfigStorage , LazLogger , pnlMiniMap

const
    DefaultEnabled = True
    DefaultAlignLeft = False

type

    { TMinimapController }

    TMinimapController = Class ( TComponent ):
        private
        FAlignLeft : Boolean
        FConfigFrame : TAbstractIDEOptionsEditorClass
        FList : TFPList
        FEnabled : Boolean
        FNeedSave : Boolean
        FInitialViewFontSize : Integer
        FMapWidth : Integer
        FViewWindowColor : TColor
        FViewWindowTextColor : TColor
        procedure EditorReconfigured ( Sender : TObject )
        function FindMiniMapForEditor ( aEditor : TSourceEditorInterface ) : TMiniMapControl
        function GetMiniMap ( aIndex : Integer ) : TMiniMapControl
        function GetMiniMapCount : Integer
        procedure SetAlignLeft ( AValue : Boolean )
        procedure SetEnabled ( AValue : Boolean )
        procedure SetInitialViewFontSize ( AValue : Integer )
        procedure SetMapWidth ( AValue : Integer )
        procedure SetViewWindowColor ( AValue : TColor )
        procedure SetViewWindowTextColor ( AValue : TColor )
        protected
        procedure NewEditorCreated ( Sender : TObject )
        procedure EditorDestroyed ( Sender : TObject )
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure ConfigPanel ( aPanel : TMiniMapControl ; aFull : Boolean = False )
        Property MiniMaps [ aIndex : Integer ] : TMiniMapControl Read GetMiniMap
        Property MiniMapCount : Integer read GetMiniMapCount
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        Procedure LoadConfig
        procedure SaveConfig
        function ShowConfig : Boolean
        Procedure ReconfigurePanels

        Property Enabled : Boolean Read FEnabled Write SetEnabled
        Property MapWidth : Integer Read FMapWidth Write SetMapWidth
        Property AlignLeft : Boolean Read FAlignLeft Write SetAlignLeft
        Property InitialViewFontSize : Integer Read FInitialViewFontSize Write SetInitialViewFontSize
        Property ViewWindowColor : TColor Read FViewWindowColor Write SetViewWindowColor
        Property ViewWindowTextColor : TColor Read FViewWindowTextColor Write SetViewWindowTextColor
        Property ConfigFrame : TAbstractIDEOptionsEditorClass Read FConfigFrame Write FConfigFrame

var
    MinimapController : TMinimapController

implementation

uses Controls , ExtCtrls , Forms , LazIDEIntf , BaseIDEIntf , strMiniMap

{ TMinimapController }

procedure TMinimapController . SetEnabled ( AValue : Boolean ):
    if FEnabled = AValue then:
        Exit
    FEnabled := AValue
    FNeedSave := True
    if SourceEditorManagerIntf <> nil then:
        if AValue then:
            SourceEditorManagerIntf . RegisterChangeEvent ( semEditorCreate , @ NewEditorCreated )
            SourceEditorManagerIntf . RegisterChangeEvent ( semEditorMoved , @ NewEditorCreated )
            SourceEditorManagerIntf . RegisterChangeEvent ( semEditorCloned , @ NewEditorCreated )
            SourceEditorManagerIntf . RegisterChangeEvent ( semEditorReConfigured , @ EditorReconfigured )
            SourceEditorManagerIntf . RegisterChangeEvent ( semEditorDestroy , @ EditorDestroyed )
        else:
            SourceEditorManagerIntf . UnRegisterChangeEvent ( semEditorCreate , @ NewEditorCreated )
            SourceEditorManagerIntf . UnRegisterChangeEvent ( semEditorMoved , @ NewEditorCreated )
            SourceEditorManagerIntf . UnRegisterChangeEvent ( semEditorCloned , @ NewEditorCreated )
            SourceEditorManagerIntf . UnRegisterChangeEvent ( semEditorReConfigured , @ EditorReconfigured )
            SourceEditorManagerIntf . UnRegisterChangeEvent ( semEditorDestroy , @ EditorDestroyed )

procedure TMinimapController . SetAlignLeft ( AValue : Boolean ):
    if FAlignLeft = AValue then:
        Exit
    FAlignLeft := AValue
    FNeedSave := True

function TMinimapController . FindMiniMapForEditor ( aEditor : TSourceEditorInterface ) : TMiniMapControl:

    var
        Idx : integer

    Result := Nil
    Idx := MiniMapCount - 1
    While ( Result = Nil ) and ( Idx >= 0 ) do:
        Result := MiniMaps [ Idx ]
        if Result . SourceEditor <> aEditor then:
            Result := Nil
        Dec ( Idx )

procedure TMinimapController . EditorReconfigured ( Sender : TObject ):

    var
        Idx : integer
        MiniMap : TMiniMapControl

    For Idx := 0 to MiniMapCount - 1 do:
        MiniMap := MiniMaps [ Idx ]
        if MiniMap . SourceEditor = Sender then:
            MiniMap . Reconfigure

function TMinimapController . GetMiniMap ( aIndex : Integer ) : TMiniMapControl:
    Result := TMiniMapControl ( FList [ aIndex ] )

function TMinimapController . GetMiniMapCount : Integer:
    Result := FList . Count

procedure TMinimapController . SetInitialViewFontSize ( AValue : Integer ):
    if FInitialViewFontSize = AValue then:
        Exit
    FInitialViewFontSize := AValue
    FNeedSave := True

procedure TMinimapController . SetMapWidth ( AValue : Integer ):
    if FMapWidth = AValue then:
        Exit
    FMapWidth := AValue
    FNeedSave := True

procedure TMinimapController . SetViewWindowColor ( AValue : TColor ):
    if FViewWindowColor = AValue then:
        Exit
    FViewWindowColor := AValue
    FNeedSave := True

procedure TMinimapController . SetViewWindowTextColor ( AValue : TColor ):
    if FViewWindowTextColor = AValue then:
        Exit
    FViewWindowTextColor := AValue
    FNeedSave := True

procedure TMinimapController . NewEditorCreated ( Sender : TObject ):

    var
        Aligns : Array [ Boolean ] of TAlign = ( alRight , alLeft )

    var
        Editor : TSourceEditorInterface absolute Sender
        EditorWindow : TSourceEditorWindowInterface
        Panel : TMiniMapControl

    if FindMiniMapForEditor ( Editor ) <> Nil then:
        exit
    EditorWindow := SourceEditorManagerIntf . SourceWindowWithEditor ( Editor )
    Panel := TMiniMapControl . Create ( EditorWindow )
    FList . Add ( Panel )
    Panel . FreeNotification ( Self )
    Panel . SourceEditor := Editor
    ConfigPanel ( Panel , True )
    EditorWindow . AddControlToEditor ( Editor , Panel , Aligns [ AlignLeft ] )

procedure TMinimapController . EditorDestroyed ( Sender : TObject ):
    var
        Editor : TSourceEditorInterface
        Map : TMiniMapControl
    Editor := TSourceEditorInterface ( Sender )
    Map := FindMiniMapForEditor ( Editor )
    if Assigned ( Map ) then:
        Map . UnHook
        Map . Hide
        Application . ReleaseComponent ( Map )

procedure TMinimapController . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( aComponent is TMiniMapControl ) then:
        FList . Remove ( AComponent )

procedure TMinimapController . ConfigPanel ( aPanel : TMiniMapControl ; aFull : Boolean ):

    aPanel . Width := MapWidth
    aPanel . ViewWindowColor := ViewWindowColor
    aPanel . ViewWindowTextColor := ViewWindowTextColor
    if aFull then:
        aPanel . ViewFontSize := InitialViewFontSize

constructor TMinimapController . Create ( aOwner : TComponent ):
    Inherited
    FList := TFPList . Create
    FMapWidth := DefaultMapWidth
    FInitialViewFontSize := DefaultViewFontSize
    FViewWindowColor := DefaultViewWindowColor
    FViewWindowTextColor := DefaultViewWindowTextColor
    FAlignLeft := DefaultAlignLeft
    Enabled := True

destructor TMinimapController . Destroy:
    if FNeedSave then:
        SaveConfig
    FreeAndNil ( FList )
    inherited Destroy

procedure TMinimapController . LoadConfig:

    var
        Storage : TConfigStorage
    Storage := GetIDEConfigStorage ( SConfigFile , True )
    with Storage do:
        try:
            Enabled := GetValue ( KeyEnabled , DefaultEnabled )
            AlignLeft := GetValue ( KeyAlignLeft , DefaultAlignLeft )
            MapWidth := GetValue ( KeyWidth , DefaultMapWidth )
            ViewWindowColor := GetValue ( KeyViewWindowColor , DefaultViewWindowColor )
            ViewWindowTextColor := GetValue ( KeyViewWindowTextColor , DefaultViewWindowTextColor )
            InitialViewFontSize := GetValue ( KeyInitialFontSize , DefaultViewFontSize )
            FNeedSave := False
        finally:
            Free

procedure TMinimapController . SaveConfig:
    var
        Storage : TConfigStorage
    Storage := GetIDEConfigStorage ( SConfigFile , True )
    with Storage do:
        try:
            SetDeleteValue ( KeyEnabled , Enabled , DefaultEnabled )
            SetDeleteValue ( KeyAlignLeft , AlignLeft , DefaultAlignLeft )
            SetDeleteValue ( KeyWidth , MapWidth , DefaultMapWidth )
            SetDeleteValue ( KeyViewWindowColor , ViewWindowColor , DefaultViewWindowColor )
            SetDeleteValue ( KeyViewWindowTextColor , ViewWindowTextColor , DefaultViewWindowTextColor )
            SetDeleteValue ( KeyInitialFontSize , InitialViewFontSize , DefaultViewFontSize )
            FNeedSave := False
        finally:
            Free

function TMinimapController . ShowConfig : Boolean:
    Result := LazarusIDE . DoOpenIDEOptions ( ConfigFrame )
    if Result then:
        ReconfigurePanels

procedure TMinimapController . ReconfigurePanels:

    var
        I : Integer

    For I := 0 to FList . Count - 1 do:
        ConfigPanel ( TMiniMapControl ( Flist [ i ] ) , False )

end.
