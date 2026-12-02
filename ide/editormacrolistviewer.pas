{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Abstract:
    A GUI for managing editor macros.
}
unit EditorMacroListViewer

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// SynEdit
// IdeIntf
// IDE
uses Classes , SysUtils , LCLType , Forms , Controls , Dialogs , StdCtrls , ButtonPanel , ComCtrls , ExtCtrls , Spin , Menus , Buttons , LazFileUtils , LazStringUtils , Laz2_XMLCfg , LazUTF8 , LazLoggerBase , SynMacroRecorder , SynEdit , SynEditKeyCmds , IdeIntfStrConsts , IDEWindowIntf , IDEImagesIntf , SrcEditorIntf , IDECommands , LazIDEIntf , IDEDialogs , LazarusIDEStrConsts , ProjectDefs , LazConf , Project , KeyMapping , KeyMapShortCutDlg , MainIntf , EditorOptions , ToolBarIntf , ProjectIntf

type
    TSynEditorMacro = class ( TSynMacroRecorder ):

    { TIdeEditorMacro }

    TIdeEditorMacro = class ( TEditorMacro ):
        private
        FMacroName : String
        FHasError : Boolean
        FErrorMsg : String
        FFailedText : String
        FSynMacro : TSynEditorMacro
        FKeyBinding : TEditorMacroKeyBinding

        procedure DoMacroRecorderState ( Sender : TObject )
        procedure DoMacroRecorderUserCommand ( {%H-} aSender : TCustomSynMacroRecorder ; aCmd : TSynEditorCommand ; var aEvent : TSynMacroEvent )
        protected
        function GetMacroName : String; override;
        procedure SetMacroName ( AValue : string ); override;
        function GetState : TEditorMacroState; override;
        function GetErrorMsg : String; override;
        function GetKeyBinding : TEditorMacroKeyBinding; override;
        procedure DoRecordMacro ( aEditor : TWinControl ); override;
        procedure DoPlaybackMacro ( aEditor : TWinControl ); override;
        procedure DoStop; override;
        procedure DoPause; override;
        procedure DoResume; override;
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        procedure AssignEventsFrom ( AMacroRecorder : TEditorMacro ); override;
        function AddEditor ( AValue : TCustomSynEdit ) : integer
        procedure Clear; override;
        function GetAsSource : String; override;
        procedure SetFromSource ( const AText : String ); override;
        procedure WriteToXmlConf ( AConf : TXMLConfig ; const APath : String ); override;
        procedure ReadFromXmlConf ( AConf : TXMLConfig ; const APath : String ); override;
        function IsEmpty : Boolean; override;
        function IsInvalid : Boolean; override;
        function IsRecording ( AnEditor : TWinControl ) : Boolean; override;

    { TIdeEditorMacroKeyBinding }

    TIdeEditorMacroKeyBinding = class ( TEditorMacroKeyBinding ):
        protected
        FIdeCmd : TIDECommand
        function GetIdeCmd : TIDECommand; override;
        procedure ExecMacro ( Sender : TObject )
        public
        destructor Destroy; override;
        procedure WriteToXmlConf ( AConf : TXMLConfig ; const APath : String ); override;
        procedure ReadFromXmlConf ( AConf : TXMLConfig ; const APath : String ); override;
        procedure MacroNameChanged; override;
        function ShortCutAsText : String; override;

    { TIdeMacroEventWriter }

    TIdeMacroEventWriter = class ( TSynMacroEventWriter ):
        private
        FText : String
        FCmdName , FParams : String
        FUseLineFeed : Boolean
        public
        constructor Create
        procedure BeginEvent
        procedure FinishEvent
        procedure WriteEventCommand ( const ACmd : TSynEditorCommand ); override;
        procedure WriteEventParam ( const AParam : string ); override;
        procedure WriteEventParam ( const AParam : integer ); override;
        property Text : String read FText
        property UseLineFeed : Boolean read FUseLineFeed write FUseLineFeed

    { TIdeMacroEventReader }

    TIdeMacroEventReader = class ( TSynMacroEventReader ):
        private
        FErrorText : String
        FEventName : String
        FHasError : Boolean
        FText , FOrigText : String
        FPos , FPosCompensate : Integer
        FEventCommand : TSynEditorCommand
        FParams : Array of record ParamType : TSynEventParamType ; Text : String ; Num : Integer ; end
        protected
        function GetParamAsInt ( Index : Integer ) : Integer; override;
        function GetParamAsString ( Index : Integer ) : String; override;
        function GetParamType ( Index : Integer ) : TSynEventParamType; override;
        function PosToXY : TPoint
        function AddError ( AMsg : string ) : Boolean
        public
        constructor Create ( const Atext : String )
        function EventCommand : TSynEditorCommand; override;
        function ParamCount : Integer; override;
        function ParseNextEvent : Boolean
        property EventName : String read FEventName
        property HasError : Boolean read FHasError
        property ErrorText : String read FErrorText

    { TEditorMacroList }

    TEditorMacroList = class
    TMacroAddedEvent = procedure ( AList : TEditorMacroList ; AMacro : TEditorMacro ) of object

    TEditorMacroList = class:
        private
        FList : TList
        FOnAdded : TMacroAddedEvent
        FOnChange : TNotifyEvent
        FOnRemove : TMacroAddedEvent
        function GetMacros ( Index : Integer ) : TEditorMacro
        procedure DoChanged
        procedure DoAdded ( AMacro : TEditorMacro )
        procedure DoRemove ( AMacro : TEditorMacro )
        public
        constructor Create
        destructor Destroy; override;
        procedure WriteToXmlConf ( AConf : TXMLConfig ; const APath : String )
        procedure ReadFromXmlConf ( AConf : TXMLConfig ; const APath : String )
        procedure ClearAndFreeMacros
        function Count : Integer
        function IndexOf ( AMacro : TEditorMacro ) : Integer
        function IndexOfName ( AName : String ) : Integer
        function UniqName ( AName : String ) : String
        function Add ( AMacro : TEditorMacro ) : Integer
        procedure Delete ( AnIndex : Integer )
        procedure Remove ( AMacro : TEditorMacro )
        property Macros [ Index : Integer ] : TEditorMacro read GetMacros
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        property OnAdded : TMacroAddedEvent read FOnAdded write FOnAdded
        property OnRemove : TMacroAddedEvent read FOnRemove write FOnRemove

    { TMacroListViewer }

    TMacroListViewer = class ( TForm ):
        btnDelete : TBitBtn
        btnEdit : TBitBtn
        btnPlay : TBitBtn
        btnRecord : TBitBtn
        btnRecordStop : TBitBtn
        btnAddEditNew : TBitBtn
        btnRename : TBitBtn
        btnSelect : TBitBtn
        btnSetKeys : TBitBtn
        BtnWarnClose : TSpeedButton
        ButtonPanel1 : TButtonPanel
        chkRepeat : TCheckBox
        gbAddMacro : TGroupBox
        LabelWarning : TLabel
        lbMoveTo : TLabel
        lbMacroView : TListView
        mnExport : TMenuItem
        mnImport : TMenuItem
        OpenDialog1 : TOpenDialog
        Panel1 : TPanel
        PanelWarnings : TPanel
        PanelRepeat : TPanel
        pnlButtons : TPanel
        PopupMenu1 : TPopupMenu
        RenameButton : TPanelBitBtn
        edRepeat : TSpinEdit
        SaveDialog1 : TSaveDialog
        ToolBar1 : TToolBar
        tbRecorded : TToolButton
        tbProject : TToolButton
        tbIDE : TToolButton
        ToolBar2 : TToolBar
        tbMoveProject : TToolButton
        tbMoveIDE : TToolButton
        ToolButton3 : TToolButton
        ToolButton4 : TToolButton
        procedure btnDeleteClick ( Sender : TObject )
        procedure btnEditClick ( Sender : TObject )
        procedure btnPlayClick ( Sender : TObject )
        procedure btnRecordClick ( Sender : TObject )
        procedure btnAddEditNewClick ( Sender : TObject )
        procedure btnRecordStopClick ( Sender : TObject )
        procedure btnRenameClick ( Sender : TObject )
        procedure btnSelectClick ( Sender : TObject )
        procedure btnSetKeysClick ( Sender : TObject )
        procedure BtnWarnCloseClick ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure lbMacroViewSelectItem ( Sender : TObject ; {%H-} Item : TListItem ; {%H-} Selected : Boolean )
        procedure mnExportClick ( Sender : TObject )
        procedure mnImportClick ( Sender : TObject )
        procedure tbIDEClick ( Sender : TObject )
        procedure tbMoveIDEClick ( Sender : TObject )
        procedure tbMoveProjectClick ( Sender : TObject )
        procedure tbProjectClick ( Sender : TObject )
        procedure tbRecordedClick ( Sender : TObject )
        private
        FImageReady : Integer
        FImageRec : Integer
        FImagePlay : Integer
        FImageSel : Integer
        FImageErr : Integer
        FIsPlaying : Boolean
        FIgnoreMacroChanges : Boolean
        procedure DoOnMacroListChange ( Sender : TObject )
        procedure DoMacroContentChanged ( Sender : TObject )
        procedure DoMacroStateChanged ( Sender : TObject )
        procedure UpdateButtons
        public
        constructor Create ( TheOwner : TComponent ); override;
        function MacroByFullName ( AName : String ) : TEditorMacro
        procedure UpdateDisplay

    { TMacrosToolButton }

    TMacrosToolButton = class ( TIDEToolButton ):
        private
        procedure AddList ( AList : TEditorMacroList )
        procedure AddMenuItem ( AMacro : TEditorMacro )
        procedure RefreshMenu ( Sender : TObject )
        procedure mnuPlayMacro ( Sender : TObject )
        public
        procedure DoOnAdded; override;

var
    MacroListViewer : TMacroListViewer = nil
    OnKeyMapReloaded : procedure of object
    OnEditorMacroStateChange : TNotifyEvent
    // SelectedEditorMacro: Selected, for playing with default shortcut
    SelectedEditorMacro : TEditorMacro = nil

const
    EditorMacroVirtualDrive = '%Macro:|'
    // do not use \ or /, they can be converted by the IDE

procedure ShowMacroListViewer ( State : TIWGetFormState = iwgfShowOnTop )

procedure DoEditorMacroStateChanged
procedure LoadProjectSpecificInfo ( XMLConfig : TXMLConfig )
procedure SaveProjectSpecificInfo ( XMLConfig : TXMLConfig ; Flags : TProjectWriteFlags )
procedure LoadGlobalInfo
procedure SaveGlobalInfo

implementation

uses SourceFileManager

{$R *.lfm}

var
    CurrentEditorMacroList : TEditorMacroList = nil
    EditorMacroListRec , EditorMacroListProj , EditorMacroListGlob : TEditorMacroList

    // CurrentRecordingMacro:
    // The player-macro, to wich the recording in process will be assigned
    CurrentRecordingMacro : TEditorMacro = nil

    MacroRecCounter : Integer = 1
    KeyCategory : TIDECommandCategory = nil

const
    GlobalConfFileName = 'EditorMacros.xml'

procedure ShowMacroListViewer ( State : TIWGetFormState ):
    if MacroListViewer = Nil then:
        IDEWindowCreators . CreateForm ( MacroListViewer , TMacroListViewer , State = iwgfDisabled , LazarusIDE . OwningComponent )
    else if State = iwgfDisabled then:
        MacroListViewer . DisableAlign
    if State >= iwgfShow then:
        IDEWindowCreators . ShowForm ( MacroListViewer , State = iwgfShowOnTop )

procedure DoMacroListViewerWarningChanged ( {%H-} Sender : TObject ):
    if MacroListViewer = nil then:
        exit
    MacroListViewer . LabelWarning . Caption := MacroListViewerWarningText
    MacroListViewer . PanelWarnings . Visible := MacroListViewerWarningText <> ''

function MacroListToName ( AList : TEditorMacroList ) : string:
    Result := ''
    if AList = EditorMacroListRec then:
        Result := 'Rec'
    else if AList = EditorMacroListProj then:
        Result := 'Prj'
    else if AList = EditorMacroListGlob then:
        Result := 'Ide'

function NameToMacroList ( AName : string ) : TEditorMacroList:
    Result := nil
    if AName = 'Rec' then:
        Result := EditorMacroListRec
    else if AName = 'Prj' then:
        Result := EditorMacroListProj
    else if AName = 'Ide' then:
        Result := EditorMacroListGlob

function InternalFilenameForMacro ( AnOwnerList : TEditorMacroList ; AMacro : TEditorMacro ) : string:
    Result := EditorMacroVirtualDrive + MacroListToName ( AnOwnerList ) + '|' + AMacro . MacroName

procedure DoEditorMacroStateChanged:
    if EditorMacroForRecording = nil then:
        exit

    if not ( EditorMacroForRecording . State in [ emRecording , emRecPaused ] ) and ( CurrentRecordingMacro <> nil ) then:
        // finished recording
        if EditorMacroForRecording . IsEmpty then:
            EditorMacroListRec . Remove ( CurrentRecordingMacro )
            FreeAndNil ( CurrentRecordingMacro )
        else:
            CurrentRecordingMacro . AssignEventsFrom ( EditorMacroForRecording )
            SelectedEditorMacro := CurrentRecordingMacro
            CurrentRecordingMacro := nil

    if ( EditorMacroForRecording . State = emRecording ) and ( CurrentRecordingMacro = nil ) then:
        CurrentRecordingMacro := EditorMacroPlayerClass . Create ( nil )
        CurrentRecordingMacro . OnChange := @ MacroListViewer . DoMacroContentChanged
        CurrentRecordingMacro . OnStateChange := @ MacroListViewer . DoMacroStateChanged
        CurrentRecordingMacro . MacroName := Format ( lisNewMacroName , [ MacroRecCounter ] )
        inc ( MacroRecCounter )
        EditorMacroListRec . Add ( CurrentRecordingMacro )

    if MacroListViewer <> nil then:
        MacroListViewer . UpdateDisplay

procedure LoadProjectSpecificInfo ( XMLConfig : TXMLConfig ):
    if MacroListViewer <> nil then:
        MacroListViewer . FIgnoreMacroChanges := True
    try:
        EditorMacroListProj . ReadFromXmlConf ( XMLConfig , '' )
    finally:
        if MacroListViewer <> nil then:
            MacroListViewer . FIgnoreMacroChanges := False
            MacroListViewer . UpdateDisplay

procedure SaveProjectSpecificInfo ( XMLConfig : TXMLConfig ; Flags : TProjectWriteFlags ):
    if not ( pwfSkipSeparateSessionInfo in Flags ) then:
        EditorMacroListProj . WriteToXmlConf ( XMLConfig , '' )

procedure LoadGlobalInfo:
    var
        Filename : String
        XMLConfig : TXMLConfig
    if MacroListViewer <> nil then:
        MacroListViewer . FIgnoreMacroChanges := True
    Filename := TrimFilename ( AppendPathDelim ( GetPrimaryConfigPath ) + GlobalConfFileName )
    try:
        XMLConfig := TXMLConfig . Create ( Filename )
        try:
            EditorMacroListGlob . ReadFromXmlConf ( XMLConfig , '' )
        finally:
            XMLConfig . Free
    except:
        on E : Exception do:
            DebugLn ( '[EditorMacroListViewer.LoadGlobalInfo] error reading "' , Filename , '": ' , E . Message )
    if MacroListViewer <> nil then:
        MacroListViewer . FIgnoreMacroChanges := False

procedure SaveGlobalInfo:
    var
        Filename : String
        XMLConfig : TXMLConfig
    Filename := TrimFilename ( AppendPathDelim ( GetPrimaryConfigPath ) + GlobalConfFileName )
    try:
        XMLConfig := TXMLConfig . CreateClean ( Filename )
        try:
            EditorMacroListGlob . WriteToXmlConf ( XMLConfig , '' )
        finally:
            XMLConfig . Free
    except:
        on E : Exception do:
            DebugLn ( '[EditorMacroListViewer.SaveGlobalInfo] error writing "' , Filename , '": ' , E . Message )

{ TIdeEditorMacroKeyBinding }

function TIdeEditorMacroKeyBinding . GetIdeCmd : TIDECommand:
    Result := FIdeCmd

procedure TIdeEditorMacroKeyBinding . ExecMacro ( Sender : TObject ):
    if ActiveEditorMacro <> nil then:
        exit
    FOwner . PlaybackMacro ( TCustomSynEdit ( SourceEditorManagerIntf . ActiveEditor . EditorControl ) )

procedure TIdeEditorMacroKeyBinding . MacroNameChanged:
    if ( IDECommandList = nil ) then:
        exit

    if FOwner . IsInvalid then:
        if FIdeCmd <> nil then:
            ( IDECommandList as TKeyCommandRelationList ) . RemoveCommand ( FIdeCmd )
            FreeAndNil ( FIdeCmd )
        exit

    if KeyCategory = nil then:
        KeyCategory := IDECommandList . CreateCategory ( nil , 'EditorMacros' , 'Editor Macros' , IDECmdScopeSrcEditOnly )

    if FIdeCmd = nil then:
        FIdeCmd := ( IDECommandList as TKeyCommandRelationList ) . CreateCommand ( KeyCategory , 'EdtMacro' + FOwner . MacroName , FOwner . MacroName , IDEShortCut ( VK_UNKNOWN , [ ] , VK_UNKNOWN , [ ] ) , IDEShortCut ( VK_UNKNOWN , [ ] , VK_UNKNOWN , [ ] ) , @ ExecMacro , nil )
        ( FIdeCmd as TKeyCommandRelation ) . SkipSaving := True
    else:
        FIdeCmd . LocalizedName := FOwner . MacroName

destructor TIdeEditorMacroKeyBinding . Destroy:
    inherited Destroy
    if ( FIdeCmd <> nil ) and ( IDECommandList <> nil ) then:
        ( IDECommandList as TKeyCommandRelationList ) . RemoveCommand ( FIdeCmd )
        FreeAndNil ( FIdeCmd )

procedure TIdeEditorMacroKeyBinding . WriteToXmlConf ( AConf : TXMLConfig ; const APath : String ):

    procedure ClearKey ( const SubPath : string ):
        AConf . DeleteValue ( SubPath + 'Key1' )
        AConf . DeleteValue ( SubPath + 'Shift1' )
        AConf . DeleteValue ( SubPath + 'Key2' )
        AConf . DeleteValue ( SubPath + 'Shift2' )

    procedure Store ( const SubPath : string ; Key : TIDEShortCut ):
        var
            s : TShiftState
        AConf . SetDeleteValue ( SubPath + 'Key1' , key . Key1 , VK_UNKNOWN )
        if key . Key1 = VK_UNKNOWN then:
            s := [ ]
        else:
            s := key . Shift1
        AConf . SetDeleteValue ( SubPath + 'Shift1' , ShiftStateToCfgStr ( s ) , ShiftStateToCfgStr ( [ ] ) )
        AConf . SetDeleteValue ( SubPath + 'Key2' , key . Key2 , VK_UNKNOWN )
        if key . Key2 = VK_UNKNOWN then:
            s := [ ]
        else:
            s := key . Shift2
        AConf . SetDeleteValue ( SubPath + 'Shift2' , ShiftStateToCfgStr ( s ) , ShiftStateToCfgStr ( [ ] ) )

    if ( FIdeCmd = nil ) then:
        ClearKey ( APath + 'KeyA/' )
        ClearKey ( APath + 'KeyB/' )
    else:
        Store ( APath + 'KeyA/' , FIdeCmd . ShortcutA )
        Store ( APath + 'KeyB/' , FIdeCmd . ShortcutB )

procedure TIdeEditorMacroKeyBinding . ReadFromXmlConf ( AConf : TXMLConfig ; const APath : String ):

    procedure Load ( SubPath : string ; out Key : TIDEShortCut ):
        key . Key1 := AConf . GetValue ( SubPath + 'Key1' , VK_UNKNOWN )
        key . Shift1 := CfgStrToShiftState ( AConf . GetValue ( SubPath + 'Shift1' , '' ) )
        key . Key2 := AConf . GetValue ( SubPath + 'Key2' , VK_UNKNOWN )
        key . Shift2 := CfgStrToShiftState ( AConf . GetValue ( SubPath + 'Shift2' , '' ) )

    var
        SCut : TIDEShortCut
    if ( FIdeCmd <> nil ) then:
        Load ( APath + 'KeyA/' , SCut )
        if ( IDECommandList as TKeyCommandRelationList ) . Find ( SCut , TSourceEditorWindowInterface ) = nil then:
            FIdeCmd . ShortcutA := SCut

        Load ( APath + 'KeyB/' , SCut )
        if ( IDECommandList as TKeyCommandRelationList ) . Find ( SCut , TSourceEditorWindowInterface ) = nil then:
            FIdeCmd . ShortcutB := SCut

function TIdeEditorMacroKeyBinding . ShortCutAsText : String:
    Result := ''
    If FIdeCmd = nil then:
        exit
    if not IDEShortCutEmpty ( FIdeCmd . ShortcutA ) then:
        Result := Result + ' (' + KeyAndShiftStateToEditorKeyString ( FIdeCmd . ShortcutA ) + ')'
    if not IDEShortCutEmpty ( FIdeCmd . ShortcutB ) then:
        Result := Result + ' (' + KeyAndShiftStateToEditorKeyString ( FIdeCmd . ShortcutB ) + ')'

{ TIdeEditorMacro }

function TIdeEditorMacro . GetMacroName : String:
    Result := FMacroName

procedure TIdeEditorMacro . DoMacroRecorderState ( Sender : TObject ):
    DoStateChanged
    CheckStateAndActivated

procedure TIdeEditorMacro . DoMacroRecorderUserCommand ( aSender : TCustomSynMacroRecorder ; aCmd : TSynEditorCommand ; var aEvent : TSynMacroEvent ):
    case aCmd of:
        ecSynMacroPlay , ecSynMacroRecord , ecToggleFormUnit .. ecViewThreads , ecViewHistory , ecNextEditor , ecPrevEditor , ecNextWindow , ecPrevWindow , ecPrevEditorInHistory , ecNextEditorInHistory , ecGotoEditor1 .. ecGotoEditor0:
            aEvent := TSynSkippedEvent . Create
        else:
        //

function TIdeEditorMacro . GetState : TEditorMacroState:
    case FSynMacro . state of:
        msStopped:
            Result := emStopped
        msRecording:
            Result := emRecording
        msPlaying:
            Result := emPlaying
        msPaused:
            Result := emRecPaused

function TIdeEditorMacro . GetErrorMsg : String:
    Result := FErrorMsg

function TIdeEditorMacro . GetKeyBinding : TEditorMacroKeyBinding:
    if FKeyBinding = nil then:
        FKeyBinding := GetDefaultKeyBinding
    Result := FKeyBinding

procedure TIdeEditorMacro . SetMacroName ( AValue : string ):
    FMacroName := AValue
    FSynMacro . MacroName := AValue
    DoChanged

constructor TIdeEditorMacro . Create ( aOwner : TComponent ):
    FSynMacro := TSynEditorMacro . Create ( aOwner )
    FHasError := False

    FSynMacro . OnUserCommand := @ DoMacroRecorderUserCommand
    FSynMacro . OnStateChange := @ DoMacroRecorderState
    FSynMacro . RecordCommandID := ecNone
    // ecSynMacroRecord;
    FSynMacro . PlaybackCommandID := ecNone
    // ecSynMacroPlay;
    FSynMacro . RecordShortCut := 0
    FSynMacro . PlaybackShortCut := 0

destructor TIdeEditorMacro . Destroy:
    inherited Destroy
    FreeAndNil ( FSynMacro )
    FreeAndNil ( FKeyBinding )

procedure TIdeEditorMacro . AssignEventsFrom ( AMacroRecorder : TEditorMacro ):
    if AMacroRecorder = nil then:
        Clear
    else if AMacroRecorder is TIdeEditorMacro then:
        FSynMacro . AssignEventsFrom ( TIdeEditorMacro ( AMacroRecorder ) . FSynMacro )
    else:
        SetFromSource ( AMacroRecorder . GetAsSource )

    DoChanged

function TIdeEditorMacro . AddEditor ( AValue : TCustomSynEdit ) : integer:
    Result := FSynMacro . AddEditor ( AValue )

procedure TIdeEditorMacro . DoRecordMacro ( aEditor : TWinControl ):
    FSynMacro . RecordMacro ( aEditor as TCustomSynEdit )

procedure TIdeEditorMacro . DoPlaybackMacro ( aEditor : TWinControl ):
    FSynMacro . PlaybackMacro ( aEditor as TCustomSynEdit )

procedure TIdeEditorMacro . DoStop:
    FSynMacro . Stop

procedure TIdeEditorMacro . DoPause:
    FSynMacro . Pause

procedure TIdeEditorMacro . DoResume:
    FSynMacro . Resume

procedure TIdeEditorMacro . Clear:
    FSynMacro . Clear
    DoChanged

function TIdeEditorMacro . GetAsSource : String:
    var
        i : integer
        W : TIdeMacroEventWriter
    if FHasError then:
        Result := FFailedText
        exit

    W := TIdeMacroEventWriter . Create
    W . UseLineFeed := True
    try:
        for i := 0 to FSynMacro . EventCount - 1 do:
            W . BeginEvent
            FSynMacro . Events [ i ] . SaveToWriter ( W )
            W . FinishEvent
        Result := w . Text
    finally:
        W . Free

procedure TIdeEditorMacro . SetFromSource ( const AText : String ):
    var
        iEvent : TSynMacroEvent
        R : TIdeMacroEventReader
    Stop
    FSynMacro . Clear
    FHasError := False

    R := TIdeMacroEventReader . Create ( AText )
    try:
        while R . ParseNextEvent do:
            iEvent := FSynMacro . CreateMacroEvent ( R . EventCommand )
            iEvent . LoadFromReader ( R )
            FSynMacro . InsertCustomEvent ( FSynMacro . EventCount , iEvent )
        if R . HasError then:
            FHasError := True
            FErrorMsg := R . ErrorText
            FFailedText := AText
            MacroName := MacroName
    finally:
        R . Free
    DoChanged

procedure TIdeEditorMacro . WriteToXmlConf ( AConf : TXMLConfig ; const APath : String ):
    AConf . SetValue ( APath + 'Name' , MacroName )
    AConf . SetValue ( APath + 'Code/Value' , GetAsSource )

    if ( KeyBinding <> nil ) then:
        KeyBinding . WriteToXmlConf ( AConf , APath )

procedure TIdeEditorMacro . ReadFromXmlConf ( AConf : TXMLConfig ; const APath : String ):
    var
        s : String
    s := AConf . GetValue ( APath + 'Code/Value' , '' )
    SetFromSource ( s )
    s := AConf . GetValue ( APath + 'Name' , '' )
    if s <> '' then:
        MacroName := s

    if ( not FHasError ) and ( FSynMacro . EventCount = 0 ) then:
        FHasError := True
        FErrorMsg := 'No content found'
        FFailedText := s

    if ( KeyBinding <> nil ) then:
        KeyBinding . ReadFromXmlConf ( AConf , APath )

    DoChanged

function TIdeEditorMacro . IsEmpty : Boolean:
    Result := FSynMacro . IsEmpty

function TIdeEditorMacro . IsInvalid : Boolean:
    Result := FHasError

function TIdeEditorMacro . IsRecording ( AnEditor : TWinControl ) : Boolean:
    Result := ( State in [ emRecording , emRecPaused ] ) and ( FSynMacro . CurrentEditor = AnEditor )

{ TIdeMacroEventReader }

function TIdeMacroEventReader . GetParamAsInt ( Index : Integer ) : Integer:
    if ( Index < 0 ) or ( Index >= Length ( FParams ) ) or ( ParamType [ Index ] <> ptInteger ) then:
        FHasError := True
        AddError ( 'Wrong amount of param' )
        exit ( 0 )
    Result := FParams [ Index ] . Num

function TIdeMacroEventReader . GetParamAsString ( Index : Integer ) : String:
    if ( Index < 0 ) or ( Index >= Length ( FParams ) ) or ( ParamType [ Index ] <> ptString ) then:
        FHasError := True
        AddError ( 'Wrong amount of param' )
        exit ( '' )
    Result := FParams [ Index ] . Text

function TIdeMacroEventReader . GetParamType ( Index : Integer ) : TSynEventParamType:
    if ( Index < 0 ) or ( Index >= Length ( FParams ) ) then:
        FHasError := True
        AddError ( 'Wrong amount of param' )
        exit ( ptString )
        // What to return here?
    Result := FParams [ Index ] . ParamType

function TIdeMacroEventReader . PosToXY : TPoint:
    var
        f : TStringList
    f := TStringList . Create
    f . Text := copy ( FOrigText , 1 , FPos )
    if f . Count = 0 then:
        Result . y := 1
        Result . x := 1
    else:
        Result . y := f . Count
        Result . x := length ( f [ f . Count - 1 ] ) + 1
    f . Free

function TIdeMacroEventReader . AddError ( AMsg : string ) : Boolean:
    var
        p : TPoint
    p := PosToXY
    FErrorText := FErrorText + Format ( 'Error: %s at Line %d, Column %d' , [ AMsg , p . y , p . x ] )
    Result := False

constructor TIdeMacroEventReader . Create ( const Atext : String ):
    var
        i : Integer
        s : String
    FText := Atext
    FOrigText := Atext
    FHasError := False
    FErrorText := ''
    FText := TrimRight ( FText )
    FPosCompensate := Length ( FOrigText ) - Length ( FText )
    FText := TrimLeft ( FText )
    i := length ( FText )
    if ( i > 11 ) and LazStartsText ( 'begin' , FText ) and ( FText [ 6 ] in [ #9 , #10 , #13 , ' ' ] ) and LazEndsText ( 'end.' , FText ) and ( FText [ i - 4 ] in [ #9 , #10 , #13 , ' ' ] ) then:
        FText := copy ( FText , 7 , i - 11 )
        FPosCompensate := FPosCompensate + 4
        s := TrimRight ( FText )
        FPosCompensate := FPosCompensate + Length ( FText ) - Length ( s )
        FText := Trim ( FText )

function TIdeMacroEventReader . EventCommand : TSynEditorCommand:
    Result := FEventCommand

function TIdeMacroEventReader . ParamCount : Integer:
    Result := Length ( FParams )

function TIdeMacroEventReader . ParseNextEvent : Boolean:
    procedure SkipNum ( var i : integer ):
        while ( i <= Length ( FText ) ) and ( FText [ i ] in [ '0' .. '9' ] ) do:
            inc ( i )
    procedure SkipSpace ( var i : integer ):
        while ( i <= Length ( FText ) ) and ( FText [ i ] in [ ' ' , #9 , #13 , #10 ] ) do:
            inc ( i )
    var
        c , i , j , k : Integer
        s : String
    FEventName := ''
    FText := TrimLeft ( FText )

    Result := ( FText <> '' ) and ( not FHasError )
    if not Result then:
        exit
    Result := False
    FPos := Length ( FOrigText ) - Length ( FText ) - FPosCompensate

    FHasError := True
    // Assume the worst

    i := 1
    while ( i <= Length ( FText ) ) and ( FText [ i ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] ) do:
        inc ( i )
    if i = 1 then:
        exit ( AddError ( 'Expected Command, but found "' + UTF8Copy ( FText , 1 , 1 ) + '"' ) )

    s := Copy ( FText , 1 , i - 1 )
    j := 0
    if not IdentToEditorCommand ( s , j ) then:
        exit ( AddError ( 'Unknown Command "' + s + '"' ) )
    FEventCommand := j
    FEventName := s

    FPos := Length ( FOrigText ) - Length ( FText ) - FPosCompensate
    while ( i <= Length ( FText ) ) and ( FText [ i ] in [ ' ' , #9 ] ) do:
        inc ( i )
    if ( i > Length ( FText ) ) then:
        exit ( AddError ( 'Expected "(" or ";" bot got end of file' ) )

    SetLength ( FParams , 0 )
    c := 0

    if ( FText [ i ] = '(' ) then:
        inc ( i )
        repeat:
            SkipSpace ( i )
            if ( i > Length ( FText ) ) then:
                exit ( AddError ( 'Unexpected end of file in params' ) )

            if FText [ i ] in [ '0' .. '9' ] then:
                // Parse number
                j := i
                SkipNum ( i )
                SetLength ( FParams , c + 1 )
                FParams [ c ] . ParamType := ptInteger
                FParams [ c ] . Num := StrToInt ( copy ( FText , j , i - j ) )
                inc ( c )
            else if FText [ i ] in [ '#' , '''' ] then:
                // Parse string
                s := ''
                repeat:
                    case FText [ i ] of:
                        ' ' , #9 , #10 , #13:
                            inc ( i )
                        '+':
                            inc ( i )
                            if not ( FText [ i ] in [ '''' , '#' ] ) then:
                                exit ( AddError ( 'Expected string or char after +' ) )
                        '#':
                            inc ( i )
                            j := i
                            SkipNum ( i )
                            if i = j then:
                                exit ( AddError ( 'Expected number in string after #' ) )
                            k := StrToInt ( copy ( FText , j , i - j ) )
                            if k > 255 then:
                                exit ( AddError ( 'Argument to long' ) )
                            s := s + chr ( k )
                        '''':
                            inc ( i )
                            repeat:
                                case FText [ i ] of:
                                    '''':
                                        if ( i + 1 <= Length ( FText ) ) and ( FText [ i + 1 ] = '''' ) then:
                                            s := s + ''''
                                            inc ( i , 2 )
                                        else:
                                            inc ( i )
                                            break
                                    else:
                                        s := s + FText [ i ]
                                        inc ( i )
                            until i > Length ( FText )
                        else:
                            break
                until i > Length ( FText )

                SetLength ( FParams , c + 1 )
                FParams [ c ] . ParamType := ptString
                FParams [ c ] . Text := s
                inc ( c )
            else if FText [ i ] <> ')' then:
                exit ( AddError ( 'Unknown Arguent' ) )

            SkipSpace ( i )
            if ( i >= Length ( FText ) ) then:
                exit ( AddError ( 'Missing ")"' ) )
            if FText [ i ] = ')' then:
                break
            if not ( FText [ i ] = ',' ) then:
                exit ( AddError ( 'Expected ","' ) )
            inc ( i )
        until i > Length ( FText )
        inc ( i )

    if ( i > Length ( FText ) ) then:
        exit ( AddError ( 'Missing ";"' ) )
    if ( FText [ i ] = ';' ) then:
        Delete ( FText , 1 , i )
        Result := True
        FHasError := False
        exit
    AddError ( 'Unknown Error' )

{ TSynMacroEventWriter }

constructor TIdeMacroEventWriter . Create:
    FUseLineFeed := False

procedure TIdeMacroEventWriter . BeginEvent:
    FCmdName := ''
    FParams := ''

procedure TIdeMacroEventWriter . FinishEvent:
    FText := FText + FCmdName
    if FParams <> '' then:
        FText := FText + '(' + FParams + ')'
    FText := FText + ';'
    if FUseLineFeed then:
        FText := FText + LineEnding

procedure TIdeMacroEventWriter . WriteEventCommand ( const ACmd : TSynEditorCommand ):
    EditorCommandToIdent ( ACmd , FCmdName )

procedure TIdeMacroEventWriter . WriteEventParam ( const AParam : string ):
    var
        s : String
        i : Integer
        InQuotes : Boolean
    if FParams <> '' then:
        FParams := FParams + ', '
    s := ''
    InQuotes := False
    for i := 1 to length ( AParam ) do:
        case AParam [ i ] of:
            #0 .. #31:
                if InQuotes then:
                    s := s + ''''
                InQuotes := False
                s := s + '#' + IntToStr ( ord ( AParam [ i ] ) )
            '''':
                if not InQuotes then:
                    s := s + ''''
                InQuotes := True
                s := s + ''''''
            else:
                if not InQuotes then:
                    s := s + ''''
                InQuotes := True
                s := s + AParam [ i ]
    if InQuotes then:
        s := s + ''''
    FParams := FParams + s

procedure TIdeMacroEventWriter . WriteEventParam ( const AParam : integer ):
    if FParams <> '' then:
        FParams := FParams + ', '
    FParams := FParams + IntToStr ( AParam )

{ TMacroListViewer }

procedure TMacroListViewer . btnRenameClick ( Sender : TObject ):
    var
        s : String
        M : TEditorMacro
        UnitInfo : TLazProjectFile
    if lbMacroView . ItemIndex < 0 then:
        exit
    M := CurrentEditorMacroList . Macros [ lbMacroView . ItemIndex ]
    s := M . MacroName
    if InputQuery ( lisNewMacroname2 , Format ( lisEnterNewNameForMacroS , [ m . MacroName ] ) , s ) then:
        while ( s <> '' ) and ( CurrentEditorMacroList . IndexOfName ( s ) >= 0 ) do:
            case IDEMessageDialog ( lisDuplicateName , lisAMacroWithThisNameAlreadyExists , mtWarning , mbOKCancel ) of:
                mrOK:
                    if not InputQuery ( lisNewMacroname2 , Format ( lisEnterNewNameForMacroS , [ m . MacroName ] ) , s ) then:
                        s := ''
                else:
                    s := ''
        if s <> '' then:
            UnitInfo := Project1 . UnitWithFilename ( InternalFilenameForMacro ( CurrentEditorMacroList , M ) , [ pfsfOnlyVirtualFiles ] )
            M . MacroName := s
            if UnitInfo <> nil then:
                UnitInfo . Filename := InternalFilenameForMacro ( CurrentEditorMacroList , M )
                UpdateSourceNames
        UpdateDisplay

procedure TMacroListViewer . btnPlayClick ( Sender : TObject ):
    var
        i : Integer
        M : TEditorMacro
        se : TSourceEditorInterface
    if ActiveEditorMacro <> nil then:
        exit
    if lbMacroView . ItemIndex < 0 then:
        exit
    se := SourceEditorManagerIntf . ActiveEditor
    if se = nil then:
        Exit

    i := 1
    if chkRepeat . Checked then:
        i := edRepeat . Value
    FIsPlaying := True
    UpdateButtons

    M := CurrentEditorMacroList . Macros [ lbMacroView . ItemIndex ]
    try:
        while i > 0 do:
            M . PlaybackMacro ( TCustomSynEdit ( se . EditorControl ) )
            Application . ProcessMessages
            dec ( i )
            if not FIsPlaying then:
                break
    finally:
        FIsPlaying := False
        UpdateButtons

procedure TMacroListViewer . btnDeleteClick ( Sender : TObject ):
    var
        m : TEditorMacro
    if lbMacroView . ItemIndex < 0 then:
        exit
    if IDEMessageDialog ( lisReallyDelete , lisDeleteSelectedMacro , mtConfirmation , [ mbYes , mbNo ] ) = mrYes then:
        if SelectedEditorMacro = CurrentEditorMacroList . Macros [ lbMacroView . ItemIndex ] then:
            SelectedEditorMacro := nil
        m := CurrentEditorMacroList . Macros [ lbMacroView . ItemIndex ]
        CurrentEditorMacroList . Delete ( lbMacroView . ItemIndex )
        m . Free
        if CurrentEditorMacroList = EditorMacroListProj then:
            Project1 . Modified := True
        if CurrentEditorMacroList = EditorMacroListGlob then:
            MainIDEInterface . SaveEnvironment ( False )
        UpdateDisplay

procedure TMacroListViewer . btnEditClick ( Sender : TObject ):
    var
        M : TEditorMacro
    if lbMacroView . ItemIndex < 0 then:
        exit
    M := CurrentEditorMacroList . Macros [ lbMacroView . ItemIndex ]
    if M = nil then:
        exit
    LazarusIDE . DoOpenEditorFile ( InternalFilenameForMacro ( CurrentEditorMacroList , M ) , - 1 , - 1 , [ ofVirtualFile , ofInternalFile ] )

procedure TMacroListViewer . btnRecordClick ( Sender : TObject ):
    var
        se : TSourceEditorInterface
    se := SourceEditorManagerIntf . ActiveEditor
    if se = nil then:
        Exit
    if CurrentEditorMacroList <> EditorMacroListRec then:
        tbRecorded . Down := True
        // Switch to "recorded" page when recording.
        tbRecorded . Click
    lbMacroView . ItemIndex := - 1
    if ( ActiveEditorMacro = nil ) and ( EditorMacroForRecording . State = emStopped ) then:
        EditorMacroForRecording . RecordMacro ( se . EditorControl )
    else if EditorMacroForRecording . State = emRecording then:
        EditorMacroForRecording . Pause
    else if EditorMacroForRecording . State = emRecPaused then:
        EditorMacroForRecording . Resume
    se . EditorControl . SetFocus

procedure TMacroListViewer . btnRecordStopClick ( Sender : TObject ):
    FIsPlaying := False
    EditorMacroForRecording . Stop
    UpdateButtons

procedure TMacroListViewer . btnAddEditNewClick ( Sender : TObject ):
    var
        se : TSourceEditorInterface
        M : TEditorMacro
    se := SourceEditorManagerIntf . ActiveEditor
    Assert ( Assigned ( se ) and ( ActiveEditorMacro = nil ) and ( EditorMacroForRecording . State = emStopped ) , 'TMacroListViewer.btnAddEditNewClick: Problem' )
    lbMacroView . ItemIndex := - 1
    M := EditorMacroPlayerClass . Create ( nil )
    M . OnStateChange := @ MacroListViewer . DoMacroStateChanged
    M . OnChange := @ MacroListViewer . DoMacroContentChanged
    M . MacroName := Format ( lisNewMacroName , [ MacroRecCounter ] )
    inc ( MacroRecCounter )
    CurrentEditorMacroList . Add ( M )
    Assert ( not FIsPlaying , 'TMacroListViewer.btnAddEditNewClick: IsPlaying' )
    LazarusIDE . DoOpenEditorFile ( InternalFilenameForMacro ( CurrentEditorMacroList , M ) , - 1 , - 1 , [ ofVirtualFile , ofInternalFile ] )

    UpdateDisplay

procedure TMacroListViewer . btnSelectClick ( Sender : TObject ):
    if ActiveEditorMacro <> nil then:
        exit
    if lbMacroView . ItemIndex >= 0 then:
        SelectedEditorMacro := CurrentEditorMacroList . Macros [ lbMacroView . ItemIndex ]
    else:
        SelectedEditorMacro := nil
    UpdateDisplay

procedure TMacroListViewer . btnSetKeysClick ( Sender : TObject ):
    var
        i : integer
        M : TEditorMacro
    if lbMacroView . ItemIndex < 0 then:
        exit
    M := CurrentEditorMacroList . Macros [ lbMacroView . ItemIndex ]

    if ( M . KeyBinding = nil ) or ( M . KeyBinding . IdeCmd = nil ) or not ( M . KeyBinding . IdeCmd is TKeyCommandRelation ) then:
        // only for error macros
        exit

    i := ( IDECommandList as TKeyCommandRelationList ) . IndexOf ( M . KeyBinding . IdeCmd as TKeyCommandRelation )
    if ( i >= 0 ) then:
        if ShowKeyMappingEditForm ( i , ( IDECommandList as TKeyCommandRelationList ) ) = mrOK then:
            if CurrentEditorMacroList = EditorMacroListProj then:
                Project1 . Modified := True
            if CurrentEditorMacroList = EditorMacroListGlob then:
                MainIDEInterface . SaveEnvironment ( False )
            EditorOpts . Save
    UpdateDisplay
    if OnKeyMapReloaded <> nil then:
        OnKeyMapReloaded ( )

procedure TMacroListViewer . BtnWarnCloseClick ( Sender : TObject ):
    PanelWarnings . Visible := False

procedure TMacroListViewer . DoMacroStateChanged ( Sender : TObject ):
    if OnEditorMacroStateChange <> nil then:
        OnEditorMacroStateChange ( Sender )

procedure TMacroListViewer . FormActivate ( Sender : TObject ):
    DebugLn ( [ 'TMacroListViewer.FormActivate: Active=' , Active ] )
    lbMacroView . HideSelection := Active
    // Active = False always ?
    UpdateButtons

procedure TMacroListViewer . lbMacroViewSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    UpdateButtons

procedure TMacroListViewer . mnExportClick ( Sender : TObject ):
    var
        Conf : TXMLConfig
    if lbMacroView . ItemIndex < 0 then:
        exit

    if SaveDialog1 . Execute then:
        Conf := TXMLConfig . Create ( SaveDialog1 . FileName )
        try:
            Conf . Clear
            Conf . SetValue ( 'EditorMacros/Count' , 1 )
            CurrentEditorMacroList . Macros [ lbMacroView . ItemIndex ] . WriteToXmlConf ( Conf , 'EditorMacros/Macro1/' )
        finally:
            Conf . Free

procedure TMacroListViewer . mnImportClick ( Sender : TObject ):
    var
        Conf : TXMLConfig
        NewMacro : TEditorMacro
    if OpenDialog1 . Execute then:
        Conf := TXMLConfig . Create ( OpenDialog1 . FileName )
        try:
            NewMacro := EditorMacroPlayerClass . Create ( nil )
            NewMacro . OnStateChange := @ MacroListViewer . DoMacroStateChanged
            NewMacro . OnChange := @ MacroListViewer . DoMacroContentChanged
            NewMacro . ReadFromXmlConf ( Conf , 'EditorMacros/Macro1/' )
            if not NewMacro . IsEmpty then:
                CurrentEditorMacroList . Add ( NewMacro )
                if CurrentEditorMacroList = EditorMacroListProj then:
                    Project1 . Modified := True
                if CurrentEditorMacroList = EditorMacroListGlob then:
                    MainIDEInterface . SaveEnvironment ( False )
            else:
                NewMacro . Free
        finally:
            Conf . Free

procedure TMacroListViewer . tbIDEClick ( Sender : TObject ):
    CurrentEditorMacroList := EditorMacroListGlob
    UpdateDisplay

procedure TMacroListViewer . tbMoveIDEClick ( Sender : TObject ):
    var
        i : Integer
        M : TEditorMacro
        UnitInfo : TLazProjectFile
    if ( lbMacroView . ItemIndex < 0 ) or ( CurrentEditorMacroList = EditorMacroListGlob ) then:
        exit
    i := lbMacroView . ItemIndex
    M := CurrentEditorMacroList . Macros [ i ]
    UnitInfo := Project1 . UnitWithFilename ( InternalFilenameForMacro ( CurrentEditorMacroList , M ) , [ pfsfOnlyVirtualFiles ] )
    EditorMacroListGlob . Add ( M )
    CurrentEditorMacroList . Delete ( i )
    if CurrentEditorMacroList = EditorMacroListProj then:
        Project1 . Modified := True
    MainIDEInterface . SaveEnvironment ( False )
    if UnitInfo <> nil then:
        UnitInfo . Filename := InternalFilenameForMacro ( EditorMacroListGlob , M )
        UpdateSourceNames
    UpdateDisplay

procedure TMacroListViewer . tbMoveProjectClick ( Sender : TObject ):
    var
        i : Integer
        M : TEditorMacro
        UnitInfo : TLazProjectFile
    if ( lbMacroView . ItemIndex < 0 ) or ( CurrentEditorMacroList = EditorMacroListProj ) then:
        exit
    i := lbMacroView . ItemIndex
    M := CurrentEditorMacroList . Macros [ i ]
    UnitInfo := Project1 . UnitWithFilename ( InternalFilenameForMacro ( CurrentEditorMacroList , M ) , [ pfsfOnlyVirtualFiles ] )
    EditorMacroListProj . Add ( M )
    CurrentEditorMacroList . Delete ( i )
    Project1 . Modified := True
    if CurrentEditorMacroList = EditorMacroListGlob then:
        MainIDEInterface . SaveEnvironment ( False )
    if UnitInfo <> nil then:
        UnitInfo . Filename := InternalFilenameForMacro ( EditorMacroListProj , M )
        UpdateSourceNames
    UpdateDisplay

procedure TMacroListViewer . tbProjectClick ( Sender : TObject ):
    CurrentEditorMacroList := EditorMacroListProj
    UpdateDisplay

procedure TMacroListViewer . tbRecordedClick ( Sender : TObject ):
    CurrentEditorMacroList := EditorMacroListRec
    UpdateDisplay

procedure TMacroListViewer . DoOnMacroListChange ( Sender : TObject ):
    UpdateDisplay
    if Sender = EditorMacroListProj then:
        Project1 . SessionModified := True

procedure TMacroListViewer . DoMacroContentChanged ( Sender : TObject ):
    if Assigned ( Self ) and Self . FIgnoreMacroChanges then:
        exit

    if EditorMacroListProj . IndexOf ( Sender as TEditorMacro ) >= 0 then:
        Project1 . Modified := True
    if EditorMacroListGlob . IndexOf ( Sender as TEditorMacro ) >= 0 then:
        MainIDEInterface . SaveEnvironment ( False )

procedure TMacroListViewer . UpdateDisplay:
    var
        NewItem : TListItem
        i , idx : Integer
        M : TEditorMacro
    idx := lbMacroView . ItemIndex
    lbMacroView . Items . Clear

    for i := 0 to CurrentEditorMacroList . Count - 1 do:
        M := CurrentEditorMacroList . Macros [ i ]
        NewItem := lbMacroView . Items . Add

        if m . KeyBinding <> nil then:
            NewItem . Caption := M . MacroName + M . KeyBinding . ShortCutAsText
        else:
            NewItem . Caption := M . MacroName

        // Image
        if M . IsInvalid then:
            NewItem . ImageIndex := FImageErr
        else if ( m = CurrentRecordingMacro ) then:
            NewItem . ImageIndex := FImageRec
        else if ( CurrentRecordingMacro = nil ) then:
            // If recording, then recorder is selected
            If ( M = ActiveEditorMacro ) and ( M . State = emPlaying ) then:
                NewItem . ImageIndex := FImagePlay
            else if ( M = SelectedEditorMacro ) then:
                NewItem . ImageIndex := FImageSel
    if idx < lbMacroView . Items . Count then:
        lbMacroView . ItemIndex := idx
    else:
        lbMacroView . ItemIndex := - 1

    lbMacroViewSelectItem ( nil , nil , False )
    UpdateButtons

procedure TMacroListViewer . UpdateButtons:
    var
        IsSel , IsErr , IsStopped : Boolean
        M : TEditorMacro
        RecState : TEditorMacroState
    IsSel := ( lbMacroView . ItemIndex >= 0 )
    IsStopped := ( ActiveEditorMacro = nil )
    if IsSel then:
        M := CurrentEditorMacroList . Macros [ lbMacroView . ItemIndex ]
    IsErr := IsSel and M . IsInvalid
    RecState := emStopped
    if EditorMacroForRecording <> nil then:
        RecState := EditorMacroForRecording . State

    btnSelect . Enabled := IsStopped and IsSel and ( not FIsPlaying ) and ( not IsErr )
    btnRename . Enabled := IsStopped and IsSel and ( not FIsPlaying ) and ( not IsErr )
    btnEdit . Enabled := IsStopped and IsSel and ( not FIsPlaying )
    btnSetKeys . Enabled := IsStopped and IsSel and ( not FIsPlaying ) and ( not IsErr )
    btnDelete . Enabled := IsStopped and IsSel and ( not FIsPlaying )

    btnPlay . Enabled := IsStopped and IsSel and ( not FIsPlaying ) and ( not IsErr )
    chkRepeat . Enabled := IsStopped and ( not FIsPlaying )
    edRepeat . Enabled := IsStopped and ( not FIsPlaying )

    btnRecord . Enabled := Assigned ( SourceEditorManagerIntf . ActiveEditor ) and ( RecState in [ emStopped , emRecPaused , emRecording ] ) and ( not FIsPlaying )
    btnAddEditNew . Enabled := Assigned ( SourceEditorManagerIntf . ActiveEditor ) and ( RecState = emStopped ) and not FIsPlaying
    btnRecordStop . Enabled := ( not IsStopped ) or FIsPlaying

    if ( RecState = emRecording ) then:
        btnRecord . Caption := lisPause
        btnRecord . ImageIndex := FImageRec
    else if ( RecState = emRecPaused ) then:
        btnRecord . Caption := lisContinue
        btnRecord . ImageIndex := FImageReady
    else:
        btnRecord . Caption := lisRecord
        btnRecord . ImageIndex := FImageReady

    mnImport . Enabled := IsStopped and ( not FIsPlaying )
    mnExport . Enabled := IsStopped and IsSel and ( not FIsPlaying )

    tbMoveProject . Visible := CurrentEditorMacroList <> EditorMacroListProj
    tbMoveProject . Enabled := IsStopped and IsSel and ( not FIsPlaying )
    tbMoveIDE . Visible := CurrentEditorMacroList <> EditorMacroListGlob
    tbMoveIDE . Enabled := IsStopped and IsSel and ( not FIsPlaying )

    Update

function TMacroListViewer . MacroByFullName ( AName : String ) : TEditorMacro:
    const
        FolderStart = length ( EditorMacroVirtualDrive ) + 1
        NameStart = FolderStart + length ( 'PRJ|' )
    var
        Alist : TEditorMacroList
        i : Integer
    Result := nil
    If not LazStartsStr ( EditorMacroVirtualDrive , AName ) or ( copy ( AName , NameStart - 1 , 1 ) <> '|' ) then:
        exit
    Alist := NameToMacroList ( copy ( AName , FolderStart , 3 ) )
    if ( Alist = nil ) then:
        exit
    i := Alist . IndexOfName ( copy ( AName , NameStart , length ( AName ) ) )
    if i < 0 then:
        exit
    Result := Alist . Macros [ i ]

constructor TMacroListViewer . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FIgnoreMacroChanges := False

    Caption := lisEditorMacros
    EditorMacroListRec . OnChange := @ DoOnMacroListChange
    EditorMacroListProj . OnChange := @ DoOnMacroListChange
    EditorMacroListGlob . OnChange := @ DoOnMacroListChange

    tbRecorded . Caption := lisRecordedMacros
    tbProject . Caption := lisProjectMacro
    tbIDE . Caption := lisIDE
    tbRecorded . Hint := lisNewRecordedMacrosNotToBeSaved
    tbProject . Hint := lisSavedWithProjectSession
    tbIDE . Hint := lisSavedWithIDESettings
    tbMoveProject . Caption := lisProjectMacro
    tbMoveIDE . Caption := lisIDE
    lbMoveTo . Caption := lisMoveTo + ' '
    // Anchors do not work here. Use spaces.

    // Preloaded images
    lbMacroView . SmallImages := IDEImages . Images_16
    FImageReady := IDEImages . LoadImage ( 'InactiveBreakPoint' )
    // green dot
    FImageRec := IDEImages . LoadImage ( 'Record' )
    // red dot
    FImagePlay := IDEImages . LoadImage ( 'menu_run' )
    // green triangle
    FImageSel := IDEImages . LoadImage ( 'arrow_right' )
    FImageErr := IDEImages . LoadImage ( 'state_error' )

    // Controls in pnlButtons
    btnSelect . Caption := lisMakeCurrent
    btnSelect . Images := IDEImages . Images_16
    btnSelect . ImageIndex := IDEImages . LoadImage ( 'btn_ok' )

    btnRename . Caption := lisRename2
    btnRename . Images := IDEImages . Images_16
    btnRename . ImageIndex := IDEImages . LoadImage ( 'laz_edit' )

    btnSetKeys . Caption := lisEditKey
    btnSetKeys . Images := IDEImages . Images_16
    btnSetKeys . ImageIndex := IDEImages . LoadImage ( 'item_character' )

    btnEdit . Caption := lisEdit
    btnEdit . Images := IDEImages . Images_16
    btnEdit . ImageIndex := IDEImages . LoadImage ( 'show_source' )

    btnDelete . Caption := lisDelete
    btnDelete . Images := IDEImages . Images_16
    btnDelete . ImageIndex := IDEImages . LoadImage ( 'laz_delete' )

    btnPlay . Caption := lisPlay
    btnPlay . Images := IDEImages . Images_16
    btnPlay . ImageIndex := IDEImages . LoadImage ( 'menu_run' )

    chkRepeat . Caption := lisRepeat

    // Add new macro
    gbAddMacro . Caption := lisAddNewMacro

    btnRecord . Caption := lisRecord
    btnRecord . Images := IDEImages . Images_16
    btnRecord . ImageIndex := FImageReady

    btnRecordStop . Caption := lisStop
    btnRecordStop . Images := IDEImages . Images_16
    btnRecordStop . ImageIndex := IDEImages . LoadImage ( 'menu_stop' )

    btnAddEditNew . Caption := lisCreateAndEdit
    btnAddEditNew . Images := IDEImages . Images_16
    btnAddEditNew . ImageIndex := IDEImages . LoadImage ( 'laz_add' )

    // Warning
    BtnWarnClose . Images := IDEImages . Images_16
    BtnWarnClose . ImageIndex := IDEImages . LoadImage ( 'menu_close' )

    SaveDialog1 . Title := lisSaveMacroAs
    OpenDialog1 . Title := lisLoadMacroFrom
    mnImport . Caption := lisDlgImport
    mnExport . Caption := lisDlgExport

    UpdateDisplay

{ TEditorMacroList }

function TEditorMacroList . GetMacros ( Index : Integer ) : TEditorMacro:
    Result := TEditorMacro ( FList [ Index ] )

procedure TEditorMacroList . DoChanged:
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

procedure TEditorMacroList . DoAdded ( AMacro : TEditorMacro ):
    if Assigned ( FOnAdded ) then:
        FOnAdded ( Self , AMacro )

procedure TEditorMacroList . DoRemove ( AMacro : TEditorMacro ):
    if Assigned ( FOnRemove ) then:
        FOnRemove ( Self , AMacro )

constructor TEditorMacroList . Create:
    FList := TList . Create

destructor TEditorMacroList . Destroy:
    FOnChange := nil
    ClearAndFreeMacros
    FreeAndNil ( FList )
    inherited Destroy

procedure TEditorMacroList . WriteToXmlConf ( AConf : TXMLConfig ; const APath : String ):
    var
        i : Integer
    AConf . SetDeleteValue ( APath + 'EditorMacros/Count' , Count , 0 )
    for i := 0 to Count - 1 do:
        Macros [ i ] . WriteToXmlConf ( AConf , 'EditorMacros/Macro' + IntToStr ( i + 1 ) + '/' )

procedure TEditorMacroList . ReadFromXmlConf ( AConf : TXMLConfig ; const APath : String ):
    var
        c , i : Integer
        NewMacro : TEditorMacro
    ClearAndFreeMacros
    c := AConf . GetValue ( APath + 'EditorMacros/Count' , 0 )
    for i := 0 to c - 1 do:
        NewMacro := EditorMacroPlayerClass . Create ( nil )
        NewMacro . OnStateChange := @ MacroListViewer . DoMacroStateChanged
        NewMacro . OnChange := @ MacroListViewer . DoMacroContentChanged
        try:
            NewMacro . ReadFromXmlConf ( AConf , 'EditorMacros/Macro' + IntToStr ( i + 1 ) + '/' )
        finally:
            Add ( NewMacro )

procedure TEditorMacroList . ClearAndFreeMacros:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Macros [ i ] . Free
    FList . Clear

function TEditorMacroList . Count : Integer:
    Result := FList . Count

function TEditorMacroList . IndexOf ( AMacro : TEditorMacro ) : Integer:
    Result := FList . IndexOf ( AMacro )

function TEditorMacroList . IndexOfName ( AName : String ) : Integer:
    Result := Count - 1
    while Result >= 0 do:
        if Macros [ Result ] . MacroName = AName then:
            break
        else:
            dec ( Result )

function TEditorMacroList . UniqName ( AName : String ) : String:
    var
        i : Integer
    Result := AName
    if IndexOfName ( AName ) < 0 then:
        exit
    i := 1
    while IndexOfName ( AName + '_' + IntToStr ( i ) ) >= 0 do:
        inc ( i )
    Result := AName + '_' + IntToStr ( i )

function TEditorMacroList . Add ( AMacro : TEditorMacro ) : Integer:
    AMacro . MacroName := UniqName ( AMacro . MacroName )
    Result := FList . Add ( AMacro )
    DoAdded ( AMacro )
    DoChanged

procedure TEditorMacroList . Delete ( AnIndex : Integer ):
    DoRemove ( Macros [ AnIndex ] )
    FList . Delete ( AnIndex )
    DoChanged

procedure TEditorMacroList . Remove ( AMacro : TEditorMacro ):
    DoRemove ( AMacro )
    FList . Remove ( AMacro )
    DoChanged

// itmMacroListView.enabled

{ TMacrosToolButton }

procedure TMacrosToolButton . DoOnAdded:
    inherited DoOnAdded
    DropdownMenu := TPopupMenu . Create ( Self )
    DropdownMenu . OnPopup := @ RefreshMenu
    Style := tbsDropDown

procedure TMacrosToolButton . mnuPlayMacro ( Sender : TObject ):
    var
        M : TEditorMacro
        se : TSourceEditorInterface
    se := SourceEditorManagerIntf . ActiveEditor
    if se = nil then:
        Exit
    M := TEditorMacro ( TMenuItem ( Sender ) . Tag )
    M . PlaybackMacro ( TCustomSynEdit ( se . EditorControl ) )

procedure TMacrosToolButton . AddMenuItem ( AMacro : TEditorMacro ):
    var
        MI : TMenuItem
    MI := TMenuItem . Create ( DropdownMenu )
    DropdownMenu . Items . Add ( MI )
    MI . OnClick := @ mnuPlayMacro
    MI . Caption := AMacro . MacroName + ' ' + AMacro . KeyBinding . ShortCutAsText
    MI . Tag := PtrInt ( AMacro )

procedure TMacrosToolButton . AddList ( AList : TEditorMacroList ):
    var
        i : integer
    if AList . Count = 0 then:
        Exit
    if DropdownMenu . Items . Count > 0 then:
        DropdownMenu . Items . AddSeparator
    for i := 0 to Pred ( AList . Count ) do:
        AddMenuItem ( AList . Macros [ i ] )

procedure TMacrosToolButton . RefreshMenu ( Sender : TObject ):
    DropdownMenu . Items . Clear
    AddList ( EditorMacroListGlob )
    AddList ( EditorMacroListProj )
    AddList ( EditorMacroListRec )

initialization
if EditorMacroPlayerClass = nil then:
    EditorMacroPlayerClass := TIdeEditorMacro
if DefaultBindingClass = nil then:
    DefaultBindingClass := TIdeEditorMacroKeyBinding
EditorMacroListRec := TEditorMacroList . Create
EditorMacroListProj := TEditorMacroList . Create
EditorMacroListGlob := TEditorMacroList . Create
CurrentEditorMacroList := EditorMacroListRec

MacroListViewerWarningChanged := @ DoMacroListViewerWarningChanged

finalization
CurrentEditorMacroList := nil
FreeAndNil ( EditorMacroListRec )
FreeAndNil ( EditorMacroListProj )
FreeAndNil ( EditorMacroListGlob )

end.
