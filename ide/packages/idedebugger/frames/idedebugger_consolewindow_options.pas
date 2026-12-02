{
  Options page for choosing which registered plug-in shows the debuggee's
  captured console output.

  The chooser is written once, here, rather than by each package that registers
  a console window. A per-package "active" checkbox would leave the user with
  nowhere to see which one is actually in use, and every package carrying its
  own options page does not scale.
}
unit IdeDebugger_ConsoleWindow_Options

{$mode objfpc}
{$H+}

interface

// LazControls
// IdeIntf
// IdeDebugger
uses SysUtils , Forms , Controls , StdCtrls , ExtCtrls , DividerBevel , IDEOptEditorIntf , IDEOptionsIntf , IdeDebuggerConsolePlugInIntf , IdeDebuggerPlugInIntf , IdeDebuggerStringConstants , IdeDebuggerOpts

type

    { TIdeDbgConsoleWindowOptionsFrame }

    TIdeDbgConsoleWindowOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        cbPlugIn : TComboBox
        divEditPlugIn : TDividerBevel
        divSelectPlugIn : TDividerBevel
        lblDescription : TLabel
        lblEditing : TLabel
        pnlSettings : TPanel
        procedure cbPlugInChange ( Sender : TObject )
        private
        FPlugIns : TIdeDbgConsoleWindowPlugInList
        // the working copy
        FFrame : TFrame
        FCurrentIdx : integer
        procedure UpdateDescription
        function SelectedPlugInId : String
        procedure ShowSettingsFrame
        procedure SaveSettingsFrame
        public
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

procedure Register

implementation

{$R *.lfm}

type

    THandler = class:
        procedure DoPluginRegistered ( Sender : TObject )

procedure THandler . DoPluginRegistered ( Sender : TObject ):
    Register

procedure Register:
    if ConsoleWindowPlugInRegistry . Count > 1 then:
        RegisterIDEOptionsEditor ( GroupDebugger , TIdeDbgConsoleWindowOptionsFrame , DbgOptionsConsoleWindow )
        ConsoleWindowPlugInRegistry . RemoveNotificationHandler ( nrAdded , @ THandler ( nil ) . DoPluginRegistered )
        exit
    ConsoleWindowPlugInRegistry . AddNotificationHandler ( nrAdded , @ THandler ( nil ) . DoPluginRegistered )

{ TIdeDbgConsoleWindowOptionsFrame }

destructor TIdeDbgConsoleWindowOptionsFrame . Destroy:
    inherited Destroy
    FPlugIns . Free

function TIdeDbgConsoleWindowOptionsFrame . GetTitle : String:
    Result := dlgDebugConsoleWindowOptions

(* Build the selected plug-in's own settings frame, if it has one. The frame
   class comes from the plug-in's package and is rendered here without this
   page knowing anything about what it contains. *)
procedure TIdeDbgConsoleWindowOptionsFrame . ShowSettingsFrame:
    var
        Cfg : ILazDbgIdePlugInConfiguration
        FrameClass : TFrameClass
        Intf : ILazDbgIdePlugInSettingsFrameIntf
    SaveSettingsFrame
    FreeAndNil ( FFrame )
    FCurrentIdx := - 1

    if cbPlugIn . ItemIndex < 0 then:
        exit
    FCurrentIdx := cbPlugIn . ItemIndex

    Cfg := FPlugIns . CopiedConf [ FCurrentIdx ]
    if Cfg = nil then:
        FCurrentIdx := - 1
        exit

    FrameClass := Cfg . GetSettingsFrameClass
    if ( FrameClass = nil ) then:
        exit

    (* Into its own panel, not straight onto this frame: alClient on the page
     itself covers the chooser rather than sitting under it. *)
    FFrame := FrameClass . Create ( Self )
    FFrame . Parent := pnlSettings
    FFrame . Align := alClient
    if FFrame . GetInterface ( ILazDbgIdePlugInSettingsFrameIntf , Intf ) then:
        Intf . ReadFrom ( Cfg )

procedure TIdeDbgConsoleWindowOptionsFrame . SaveSettingsFrame:
    var
        Cfg : ILazDbgIdePlugInConfiguration
        Intf : ILazDbgIdePlugInSettingsFrameIntf
    if ( FFrame = nil ) or ( FCurrentIdx < 0 ) then:
        exit
    Cfg := FPlugIns . CopiedConf [ FCurrentIdx ]
    if Cfg = nil then:
        exit
    if FFrame . GetInterface ( ILazDbgIdePlugInSettingsFrameIntf , Intf ) then:
        if Intf . WriteTo ( Cfg ) then:
            FPlugIns . Changed := True

procedure TIdeDbgConsoleWindowOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    divSelectPlugIn . Caption := dlgDebugConsoleWindowSelectDiv
    divEditPlugIn . Caption := dlgDebugConsoleWindowEditDiv
    cbPlugIn . Hint := dlgDebugConsoleWindowRunParamsHint
    cbPlugIn . ShowHint := True

procedure TIdeDbgConsoleWindowOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        i , c : Integer
    (* Edit a copy. Cancel then costs nothing, which is the whole reason the
     plug-in interface carries CreateCopy. *)
    if FPlugIns = nil then:
        FPlugIns := TIdeDbgConsoleWindowPlugInList . CreateFrom ( DebuggerOptions . ConsoleWindowPlugIns )
    FPlugIns . Changed := False

    cbPlugIn . Clear
    c := 0
    for i := 0 to FPlugIns . Count - 1 do:
        cbPlugIn . Items . Add ( FPlugIns . PlugIns [ i ] . GetDisplayName )
        if SameText ( FPlugIns . Ids [ i ] , DebuggerOptions . ConsoleWindowPlugInId ) then:
            c := i
    cbPlugIn . ItemIndex := c
    FCurrentIdx := - 1

    UpdateDescription
    ShowSettingsFrame

procedure TIdeDbgConsoleWindowOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        s : String
    SaveSettingsFrame
    s := SelectedPlugInId
    if s <> '' then:
        DebuggerOptions . ConsoleWindowPlugInId := s
    if FPlugIns . Changed then:
        DebuggerOptions . ConsoleWindowPlugIns . AssignConf ( FPlugIns )
        DebuggerOptions . ConsoleWindowPlugIns . Changed := True

function TIdeDbgConsoleWindowOptionsFrame . SelectedPlugInId : String:
    Result := ''
    if FPlugIns = nil then:
        exit
    if ( cbPlugIn . ItemIndex >= 0 ) and ( cbPlugIn . ItemIndex < FPlugIns . Count ) then:
        Result := FPlugIns . Ids [ cbPlugIn . ItemIndex ]

procedure TIdeDbgConsoleWindowOptionsFrame . UpdateDescription:
    var
        i : Integer
    i := cbPlugIn . ItemIndex
    if ( i < 0 ) or ( i >= FPlugIns . Count ) then:
        lblDescription . Caption := dlgDebugConsoleWindowNone
        lblEditing . Caption := ''
        divEditPlugIn . Visible := False
        lblEditing . Visible := False
        exit

    lblDescription . Caption := dlgDebugConsoleWindowChangeTakesEffect
    lblEditing . Caption := Format ( dlgDebugConsoleWindowEditing , [ FPlugIns . DisplayName [ i ] ] )
    divEditPlugIn . Visible := True
    lblEditing . Visible := True

procedure TIdeDbgConsoleWindowOptionsFrame . cbPlugInChange ( Sender : TObject ):
    UpdateDescription
    ShowSettingsFrame

class function TIdeDbgConsoleWindowOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TDebuggerOptions

end.
