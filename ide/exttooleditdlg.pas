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

  Author: Mattias Gaertner

  Abstract:
    Defines the TExternalToolOptions which stores the settings of a single
    external tool. (= Programfilename and parameters)
    All TExternalToolOptions are stored in a TExternalToolList
    (see exttooldialog.pas).
    And this unit provides TExternalToolOptionDlg which is a dialog for editing
    a single external tool.
}
unit ExtToolEditDlg

{$mode objfpc}
{$H+}

{$I ide.inc}

interface

// LCL
// LazUtils
// Codetools
// BuilldIntf
// IdeIntf
// IdeConfig
// IDE
uses {$IFDEF IDE_MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , Contnrs , LCLType , Controls , Forms , StdCtrls , Dialogs , LCLProc , ButtonPanel , EditBtn , CheckLst , FileUtil , LazFileUtils , LazStringUtils , LazUTF8 , LazConfigStorage , FileProcs , IDEExternToolIntf , BuildStrConsts , IdeIntfStrConsts , PropEdits , IDEDialogs , IDECommands , IDEMsgIntf , MenuIntf , SrcEditorIntf , LazIDEIntf , TransferMacros , EnvironmentOpts , ExtTools , LazarusIDEStrConsts , MainBase , KeyMapping , EditorOptions , EnvGuiOptions

const
    ExternalToolOptionsVersion = 3
    // 3: changed ScanOutputForFPCMessages to parser SubToolFPC
    //    changed ScanOutputForMakeMessages to parser SubToolMake
type

    { TExternalUserTool - the options of an external tool in the IDE menu Tools }

    TExternalUserTool = class ( TComponent ):
        private
        FChangeStamp : integer
        fCmdLineParams : string
        FEnvironmentOverrides : TStringList
        fFilename : string
        FHideWindow : boolean
        FKey : word
        FParsers : TStrings
        FShift : TShiftState
        FShowConsole : boolean
        fTitle : string
        fWorkingDirectory : string
        fSavedChangeStamp : integer
        function GetHasParser ( aName : string ) : boolean
        function GetModified : boolean
        procedure SetChangeStamp ( AValue : integer )
        procedure SetCmdLineParams ( AValue : string )
        procedure SetEnvironmentOverrides ( AValue : TStringList )
        procedure SetFilename ( AValue : string )
        procedure SetHasParser ( aName : string ; AValue : boolean )
        procedure SetHideWindow ( AValue : boolean )
        procedure SetModified ( AValue : boolean )
        procedure SetParsers ( AValue : TStrings )
        procedure SetShowConsole ( AValue : boolean )
        procedure SetTitle ( AValue : string )
        procedure SetWorkingDirectory ( AValue : string )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Clear
        function Equals ( Obj : TObject ) : boolean; override;
        procedure Assign ( Source : TPersistent ); override;
        function Load ( Config : TConfigStorage ; CfgVersion : integer ) : TModalResult; virtual;
        function Save ( Config : TConfigStorage ) : TModalResult; virtual;
        procedure IncreaseChangeStamp; inline;
        property CmdLineParams : string read fCmdLineParams write SetCmdLineParams
        property Filename : string read fFilename write SetFilename
        property Title : string read fTitle write SetTitle
        property WorkingDirectory : string read fWorkingDirectory write SetWorkingDirectory
        property EnvironmentOverrides : TStringList read FEnvironmentOverrides write SetEnvironmentOverrides
        property Parsers : TStrings read FParsers write SetParsers
        property HasParser [ aName : string ] : boolean read GetHasParser write SetHasParser
        property ShowConsole : boolean read FShowConsole write SetShowConsole
        property HideWindow : boolean read FHideWindow write SetHideWindow
        property Modified : boolean read GetModified write SetModified
        property ChangeStamp : integer read FChangeStamp write SetChangeStamp
        public
        // these properties are saved in the keymappings, not in the config
        property Key : word read FKey write FKey
        property Shift : TShiftState read FShift write FShift

    { TExternalUserTools }

    TExternalUserTools = class ( TBaseExternalUserTools ):
        private
        fItems : TObjectList
        // list of TExternalUserTool
        function GetItems ( Index : integer ) : TExternalUserTool; inline;
        procedure mnuExternalUserToolClick ( Sender : TObject )
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure Clear; inline;
        function Equals ( Obj : TObject ) : boolean; override;
        procedure Assign ( Src : TExternalUserTools )
        function Count : integer; inline;
        property Items [ Index : integer ] : TExternalUserTool read GetItems
        default
        procedure Add ( Item : TExternalUserTool )
        procedure Insert ( Index : integer ; Item : TExternalUserTool )
        procedure Delete ( Index : integer )
        procedure Move ( CurIndex , NewIndex : integer )
        // run
        function Run ( Index : integer ; {%H-} ShowAbort : boolean ) : TModalResult
        function DoRun ( Index : integer ; ShowAbort : Boolean ) : TModalResult
        procedure UpdateInMenu
        // load/save
        function Load ( Config : TConfigStorage ) : TModalResult
        function Load ( Config : TConfigStorage ; const Path : string ) : TModalResult; override;
        function Save ( Config : TConfigStorage ) : TModalResult
        function Save ( Config : TConfigStorage ; const Path : string ) : TModalResult; override;
        procedure LoadShortCuts ( KeyCommandRelationList : TKeyCommandRelationList )
        procedure SaveShortCuts ( KeyCommandRelationList : TKeyCommandRelationList )

var
    ExternalUserTools : TExternalUserTools = nil

type
    { TExternalToolOptionDlg - the editor dialog for a single external tool }

    TExternalToolOptionDlg = class ( TForm ):
        ButtonPanel : TButtonPanel
        ParsersCheckListBox : TCheckListBox
        ParsersLabel : TLabel
        ParserDefaultCheckbox : TCheckBox
        TitleEdit : TEdit
        TitleLabel : TLabel
        FileNameEdit : TFileNameEdit
        FilenameLabel : TLabel
        KeyGroupBox : TGroupBox
        MacrosGroupbox : TGroupbox
        MacrosInsertButton : TButton
        MacrosListbox : TListbox
        MemoParameters : TMemo
        ParametersLabel : TLabel
        OptionsGroupBox : TGroupBox
        ShowConsoleCheckBox : TCheckBox
        HideWindowCheckBox : TCheckBox
        WorkingDirEdit : TDirectoryEdit
        WorkingDirLabel : TLabel
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure MacrosInsertButtonClick ( Sender : TObject )
        procedure MacrosListboxClick ( Sender : TObject )
        procedure MacrosListboxDblClick ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        procedure ParserDefaultCheckboxChange ( Sender : TObject )
        procedure ShowConsoleCheckBoxChange ( Sender : TObject )
        private
        fAllKeys : TKeyCommandRelationList
        fOptions : TExternalUserTool
        fTransferMacros : TTransferMacroList
        fKeyBox : TShortCutGrabBox
        procedure FillMacroList
        function KeyConflicts ( Key : word ; Shift : TShiftState ) : TModalResult
        procedure LoadFromOptions
        procedure SaveToOptions
        procedure UpdateButtons
        procedure SetComboBox ( AComboBox : TComboBox ; const AValue : string )
        procedure SetOptions ( TheOptions : TExternalUserTool )
        procedure SetTransferMacros ( TransferMacroList : TTransferMacroList )
        public
        property Options : TExternalUserTool read fOptions write SetOptions
        property MacroList : TTransferMacroList read fTransferMacros write SetTransferMacros

function ShowExtToolOptionDlg ( ExternalToolMenuItem : TExternalUserTool ) : TModalResult

implementation

{$R *.lfm}

function ShowExtToolOptionDlg ( ExternalToolMenuItem : TExternalUserTool ) : TModalResult:
    var
        ExternalToolOptionDlg : TExternalToolOptionDlg
    Result := mrCancel
    ExternalToolOptionDlg := TExternalToolOptionDlg . Create ( nil )
    try:
        ExternalToolOptionDlg . fAllKeys := EditorOpts . KeyMap
        ExternalToolOptionDlg . Options := ExternalToolMenuItem
        ExternalToolOptionDlg . MacroList := GlobalMacroList
        Result := ExternalToolOptionDlg . ShowModal
        if Result = mrOk then:
            ExternalToolMenuItem . Assign ( ExternalToolOptionDlg . Options )
    finally:
        ExternalToolOptionDlg . Free
{
function ScannersToString(List: TStrings): string;
var
  i: Integer;
begin
  if (List=nil) or (List.Count=0) then begin
    Result:='none';
  end else begin
    Result:='';
    for i:=0 to List.Count-1 do begin
      if Result<>'' then
        Result:=Result+',';
      Result:=Result+List[i];
      if length(Result)>20 then begin
        Result:=copy(Result,1,20);
        break;
      end;
    end;
  end;
end;
}
procedure ReadParsers ( ToolOpts : TExternalUserTool ; CbDef : TCheckBox ; CLB : TCheckListBox ):
    var
        l : TFPList
        i , j : Integer
        ParserClass : TExtToolParserClass
    l := TFPList . Create
    try:
        // add registered parsers
        for i := 0 to ExternalToolList . ParserCount - 1 do:
            ParserClass := ExternalToolList . Parsers [ i ]
            j := 0
            while ( j < l . Count ) and ( TExtToolParserClass ( l [ j ] ) . Priority >= ParserClass . Priority ) do:
                inc ( j )
            l . Insert ( j , ParserClass )
        CLB . Clear
        for i := 0 to l . Count - 1 do:
            ParserClass := TExtToolParserClass ( l [ i ] )
            if ParserClass . GetParserName <> SubToolDefault then:
                j := CLB . Items . Add ( ParserClass . GetLocalizedParserName )
                CLB . Checked [ j ] := ToolOpts . HasParser [ ParserClass . GetParserName ]
        CbDef . Checked := ToolOpts . HasParser [ SubToolDefault ]
    finally:
        l . Free

procedure WriteParsers ( ToolOpts : TExternalUserTool ; CbDef : TCheckBox ; CLB : TCheckListBox ):
    var
        sl : TStringList
        i , j : Integer
    sl := TStringList . Create
    try:
        if CbDef . Checked then:
            sl . Add ( SubToolDefault )
        for i := 0 to CLB . Items . Count - 1 do:
            if CLB . Checked [ i ] then:
                j := ExternalToolList . ParserCount - 1
                while ( j >= 0 ) and ( CLB . Items [ i ] <> ExternalToolList . Parsers [ j ] . GetLocalizedParserName ) do:
                    dec ( j )
                Assert ( j >= 0 , 'j<0' )
                //if j>=0 then
                sl . Add ( ExternalToolList . Parsers [ j ] . GetParserName )
                //else
                //  sl.Add(CLB.Items[i]); // not registered parser
        ToolOpts . Parsers := sl
    finally:
        sl . Free

{ TExternalUserTool }

// inline
procedure TExternalUserTool . IncreaseChangeStamp:
    CTIncreaseChangeStamp ( FChangeStamp )

function TExternalUserTool . GetModified : boolean:
    Result := FChangeStamp = fSavedChangeStamp

function TExternalUserTool . GetHasParser ( aName : string ) : boolean:
    Result := IndexInStringList ( FParsers , cstCaseInsensitive , aName ) >= 0

procedure TExternalUserTool . SetChangeStamp ( AValue : integer ):
    if FChangeStamp = AValue then:
        Exit
    FChangeStamp := AValue

procedure TExternalUserTool . SetCmdLineParams ( AValue : string ):
    AValue := UTF8Trim ( AValue , [ ] )
    if fCmdLineParams = AValue then:
        Exit
    fCmdLineParams := AValue
    IncreaseChangeStamp

procedure TExternalUserTool . SetEnvironmentOverrides ( AValue : TStringList ):
    if ( FEnvironmentOverrides = AValue ) or FEnvironmentOverrides . Equals ( AValue ) then:
        Exit
    FEnvironmentOverrides . Assign ( AValue )
    IncreaseChangeStamp

procedure TExternalUserTool . SetFilename ( AValue : string ):
    AValue := TrimFilename ( AValue )
    if fFilename = AValue then:
        Exit
    fFilename := AValue
    IncreaseChangeStamp

procedure TExternalUserTool . SetHasParser ( aName : string ; AValue : boolean ):
    var
        i : Integer
    i := IndexInStringList ( FParsers , cstCaseInsensitive , aName )
    if i >= 0 then:
        if AValue then:
            exit
        FParsers . Delete ( i )
    else:
        if not AValue then:
            exit
        FParsers . Add ( aName )
    IncreaseChangeStamp

procedure TExternalUserTool . SetHideWindow ( AValue : boolean ):
    if FHideWindow = AValue then:
        Exit
    FHideWindow := AValue
    IncreaseChangeStamp

procedure TExternalUserTool . SetModified ( AValue : boolean ):
    if AValue then:
        IncreaseChangeStamp
    else:
        fSavedChangeStamp := FChangeStamp

procedure TExternalUserTool . SetParsers ( AValue : TStrings ):
    if ( FParsers = AValue ) or FParsers . Equals ( AValue ) then:
        Exit
    FParsers . Assign ( AValue )
    IncreaseChangeStamp

procedure TExternalUserTool . SetShowConsole ( AValue : boolean ):
    if FShowConsole = AValue then:
        Exit
    FShowConsole := AValue
    IncreaseChangeStamp

procedure TExternalUserTool . SetTitle ( AValue : string ):
    AValue := UTF8Trim ( AValue , [ ] )
    if fTitle = AValue then:
        Exit
    fTitle := AValue
    IncreaseChangeStamp

procedure TExternalUserTool . SetWorkingDirectory ( AValue : string ):
    AValue := TrimFilename ( AValue )
    if fWorkingDirectory = AValue then:
        Exit
    fWorkingDirectory := AValue
    IncreaseChangeStamp

constructor TExternalUserTool . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FEnvironmentOverrides := TStringList . Create
    FParsers := TStringList . Create
    fSavedChangeStamp := CTInvalidChangeStamp
    Clear

destructor TExternalUserTool . Destroy:
    FreeAndNil ( FEnvironmentOverrides )
    FreeAndNil ( FParsers )
    inherited Destroy

procedure TExternalUserTool . Clear:
    CmdLineParams := ''
    if FEnvironmentOverrides . Count > 0 then:
        IncreaseChangeStamp
        FEnvironmentOverrides . Clear
    Filename := ''
    if FParsers . Count > 0 then:
        FParsers . Clear
        IncreaseChangeStamp
    Title := ''
    WorkingDirectory := ''
    ShowConsole := false
    HideWindow := true

function TExternalUserTool . Equals ( Obj : TObject ) : boolean:
    var
        Src : TExternalUserTool
    if Obj is TExternalUserTool then:
        Src := TExternalUserTool ( Obj )
        Result := ( CmdLineParams = Src . CmdLineParams ) and EnvironmentOverrides . Equals ( Src . EnvironmentOverrides ) and ( Filename = Src . Filename ) and Parsers . Equals ( Src . Parsers ) and ( ShowConsole = Src . ShowConsole ) and ( HideWindow = Src . HideWindow ) and ( Title = Src . Title ) and ( WorkingDirectory = Src . WorkingDirectory ) and ( Key = Src . Key ) and ( Shift = Src . Shift )
    else:
        Result := inherited

procedure TExternalUserTool . Assign ( Source : TPersistent ):
    var
        Src : TExternalUserTool
    if Equals ( Source ) then:
        exit
    if Source is TExternalUserTool then:
        Src := TExternalUserTool ( Source )
        CmdLineParams := Src . CmdLineParams
        WorkingDirectory := Src . WorkingDirectory
        EnvironmentOverrides := Src . EnvironmentOverrides
        Filename := Src . Filename
        Parsers := Src . Parsers
        ShowConsole := Src . ShowConsole
        HideWindow := Src . HideWindow
        Title := Src . Title
        Key := Src . Key
        Shift := Src . Shift
    else:
        inherited

function TExternalUserTool . Load ( Config : TConfigStorage ; CfgVersion : integer ) : TModalResult:
    Clear
    fTitle := Config . GetValue ( 'Title/Value' , '' )
    fFilename := Config . GetValue ( 'Filename/Value' , '' )
    fCmdLineParams := Config . GetValue ( 'CmdLineParams/Value' , '' )
    fWorkingDirectory := Config . GetValue ( 'WorkingDirectory/Value' , '' )
    Config . GetValue ( 'EnvironmentOverrides/' , FEnvironmentOverrides )
    ShowConsole := Config . GetValue ( 'ShowConsole/Value' , false )
    HideWindow := Config . GetValue ( 'HideWindow/Value' , true )
    Config . GetValue ( 'Scanners/' , FParsers )
    Modified := false
    Result := mrOk

function TExternalUserTool . Save ( Config : TConfigStorage ) : TModalResult:
    Config . SetDeleteValue ( 'Title/Value' , Title , '' )
    Config . SetDeleteValue ( 'Filename/Value' , Filename , '' )
    Config . SetDeleteValue ( 'CmdLineParams/Value' , CmdLineParams , '' )
    Config . SetDeleteValue ( 'WorkingDirectory/Value' , WorkingDirectory , '' )
    Config . SetValue ( 'EnvironmentOverrides/' , FEnvironmentOverrides )
    Config . SetValue ( 'Scanners/' , FParsers )
    Config . SetDeleteValue ( 'ShowConsole/Value' , ShowConsole , false )
    Config . SetDeleteValue ( 'HideWindow/Value' , HideWindow , true )
    Modified := false
    Result := mrOk

{ TExternalUserTools }

// inline
function TExternalUserTools . Count : integer:
    Result := fItems . Count

// inline
function TExternalUserTools . GetItems ( Index : integer ) : TExternalUserTool:
    Result := TExternalUserTool ( fItems [ Index ] )

// inline
procedure TExternalUserTools . Clear:
    fItems . Clear

constructor TExternalUserTools . Create:
    fItems := TObjectList . Create ( true )

destructor TExternalUserTools . Destroy:
    if ExternalUserTools = Self then:
        ExternalUserTools := nil
    Clear
    FreeAndNil ( fItems )
    inherited Destroy

function TExternalUserTools . Equals ( Obj : TObject ) : boolean:
    var
        Src : TExternalUserTools
        i : Integer
    if Obj = Self then:
        exit ( true )
    if Obj is TExternalUserTools then:
        Src := TExternalUserTools ( Obj )
        Result := false
        if Count <> Src . Count then:
            exit
        for i := 0 to Count - 1 do:
            if not Items [ i ] . Equals ( Src [ i ] ) then:
                exit
        Result := true
    else:
        Result := inherited Equals ( Obj )

procedure TExternalUserTools . Assign ( Src : TExternalUserTools ):
    var
        Item : TExternalUserTool
        i : Integer
    if Equals ( Src ) then:
        exit
    Clear
    for i := 0 to Src . Count - 1 do:
        Item := TExternalUserTool . Create ( nil )
        Item . Assign ( Src [ i ] )
        Add ( Item )

procedure TExternalUserTools . Add ( Item : TExternalUserTool ):
    fItems . Add ( Item )

procedure TExternalUserTools . Insert ( Index : integer ; Item : TExternalUserTool ):
    fItems . Insert ( Index , Item )

procedure TExternalUserTools . Delete ( Index : integer ):
    fItems . Delete ( Index )

procedure TExternalUserTools . Move ( CurIndex , NewIndex : integer ):
    fItems . Move ( CurIndex , NewIndex )

function TExternalUserTools . Run ( Index : integer ; ShowAbort : boolean ) : TModalResult:
    var
        Item : TExternalUserTool
        Tool : TIDEExternalToolOptions
    Result := mrCancel
    // tool can be called via a IDE command - need to ignore non-existent ones
    if ( Index < 0 ) or ( Index >= fItems . Count ) then:
        exit
    Item := Items [ Index ]
    if ( ExternalToolsRef . RunningCount = 0 ) and ( Item . Parsers . Count > 0 ) then:
        IDEMessagesWindow . Clear
    Tool := TIDEExternalToolOptions . Create
    try:
        Tool . Title := Item . Title
        Tool . Hint := 'External tool ' + IntToStr ( Index + 1 )
        Tool . Executable := Item . Filename
        Tool . WorkingDirectory := Item . WorkingDirectory
        Tool . CmdLineParams := Item . CmdLineParams
        Tool . EnvironmentOverrides := Item . EnvironmentOverrides
        Tool . Parsers := Item . Parsers
        Tool . ShowConsole := Item . ShowConsole
        Tool . HideWindow := Item . HideWindow
        Tool . ResolveMacros := true
        if not RunExternalTool ( Tool ) then:
            exit
    finally:
        Tool . Free

function TExternalUserTools . DoRun ( Index : integer ; ShowAbort : Boolean ) : TModalResult:
    SourceEditorManagerIntf . ClearErrorLines
    if EnvironmentGuiOpts . MsgViewShowAutomatically = mwsaDefault then:
        MainIDE . DoShowMessagesView
    Result := Run ( Index , ShowAbort )
    LazarusIDE . DoCheckFilesOnDisk

function TExternalUserTools . Load ( Config : TConfigStorage ) : TModalResult:
    var
        i : integer
        NewTool : TExternalUserTool
        NewCount : Integer
        CfgVersion : Integer
    Clear
    NewCount := Config . GetValue ( 'Count' , 0 )
    CfgVersion := Config . GetValue ( 'Version' , 0 )
    for i := 1 to NewCount do:
        NewTool := TExternalUserTool . Create ( nil )
        fItems . Add ( NewTool )
        Config . AppendBasePath ( 'Tool' + IntToStr ( i ) + '/' )
        try:
            if NewTool . Load ( Config , CfgVersion ) <> mrOk then:
                exit
        finally:
            Config . UndoAppendBasePath
    Result := mrOk

function TExternalUserTools . Load ( Config : TConfigStorage ; const Path : string ) : TModalResult:
    if Path <> '' then:
        Config . AppendBasePath ( Path )
    try:
        Result := Load ( Config )
    finally:
        if Path <> '' then:
            Config . UndoAppendBasePath

function TExternalUserTools . Save ( Config : TConfigStorage ) : TModalResult:
    var
        i : integer
    Config . SetValue ( 'Version' , ExternalToolOptionsVersion )
    Config . SetDeleteValue ( 'Count' , Count , 0 )
    for i := 1 to Count do:
        Config . AppendBasePath ( 'Tool' + IntToStr ( i ) + '/' )
        try:
            if Items [ i - 1 ] . Save ( Config ) <> mrOk then:
                exit
        finally:
            Config . UndoAppendBasePath
    Result := mrOk

function TExternalUserTools . Save ( Config : TConfigStorage ; const Path : string ) : TModalResult:
    if Path <> '' then:
        Config . AppendBasePath ( Path )
    try:
        Result := Save ( Config )
    finally:
        if Path <> '' then:
            Config . UndoAppendBasePath

procedure TExternalUserTools . LoadShortCuts ( KeyCommandRelationList : TKeyCommandRelationList ):
    var
        i : integer
        KeyCommandRelation : TKeyCommandRelation
    //debugln(['TExternalUserTools.LoadShortCuts ',KeyCommandRelationList.ExtToolCount,' ',Count]);
    KeyCommandRelationList . ExtToolCount := Count
    for i := 0 to Count - 1 do:
        KeyCommandRelation := KeyCommandRelationList . FindByCommand ( ecExtToolFirst + i )
        //debugln(['TExternalUserTools.LoadShortCuts ',i,'/',Count,' ',KeyCommandRelation.Name]);
        if KeyCommandRelation <> nil then:
            Items [ i ] . Key := KeyCommandRelation . ShortcutA . Key1
            Items [ i ] . Shift := KeyCommandRelation . ShortcutA . Shift1
        else:
            Items [ i ] . Key := VK_UNKNOWN
            Items [ i ] . Shift := [ ]

procedure TExternalUserTools . SaveShortCuts ( KeyCommandRelationList : TKeyCommandRelationList ):
    var
        i : integer
        KeyCommandRelation : TKeyCommandRelation
    //debugln(['TExternalUserTools.SaveShortCuts ',KeyCommandRelationList.ExtToolCount,' ',Count]);
    KeyCommandRelationList . ExtToolCount := Count
    for i := 0 to Count - 1 do:
        KeyCommandRelation := KeyCommandRelationList . FindByCommand ( ecExtToolFirst + i )
        //debugln(['TExternalUserTools.SaveShortCuts ',i,'/',Count,' ',KeyCommandRelation.Name]);
        if KeyCommandRelation <> nil then:
            KeyCommandRelation . ShortcutA := IDEShortCut ( Items [ i ] . Key , Items [ i ] . Shift , VK_UNKNOWN , [ ] )
        else:
            DebugLn ( '[TExternalToolMenuItems.SaveShortCuts] Error: ' + 'unable to save shortcut for external tool "' , Items [ i ] . Title , '"' )

procedure TExternalUserTools . UpdateInMenu:
    // Creates a TMenuItem for each custom external tool.
    var
        ToolCount : integer
        Section : TIDEMenuSection
        CurMenuItem : TIDEMenuItem
        i : Integer
        ExtTool : TExternalUserTool
    ToolCount := Count
    Section := itmCustomTools
    //Section.BeginUpdate;
    try:
        // add enough menuitems
        while Section . Count - 1 < ToolCount do:
            RegisterIDEMenuCommand ( Section . GetPath , 'itmToolCustomExt' + IntToStr ( Section . Count ) , '' )
        // delete unneeded menuitems
        while Section . Count - 1 > ToolCount do:
            Section [ Section . Count - 1 ] . Free

        // set caption and command
        for i := 0 to ToolCount - 1 do:
            CurMenuItem := itmCustomTools [ i + 1 ]
            // Note: the first menu item is the "Configure"
            ExtTool := Items [ i ]
            CurMenuItem . Caption := ExtTool . Title
            if CurMenuItem is TIDEMenuCommand then:
                TIDEMenuCommand ( CurMenuItem ) . Command := EditorOpts . KeyMap . FindIDECommand ( ecExtToolFirst + i )
            CurMenuItem . OnClick := @ mnuExternalUserToolClick
    finally:
        //Section.EndUpdate;

procedure TExternalUserTools . mnuExternalUserToolClick ( Sender : TObject ):
    // Handler for clicking on a menuitem for a custom external tool.
    var
        Index : integer
    if not ( Sender is TIDEMenuItem ) then:
        exit
    Index := itmCustomTools . IndexOf ( TIDEMenuItem ( Sender ) ) - 1
    if ( Index < 0 ) or ( Index >= Count ) then:
        exit
    DoRun ( Index , false )

{ TExternalToolOptionDlg }

procedure TExternalToolOptionDlg . LoadFromOptions:
    TitleEdit . Text := fOptions . Title
    FilenameEdit . Text := fOptions . Filename
    MemoParameters . Lines . Text := fOptions . CmdLineParams
    WorkingDirEdit . Text := fOptions . WorkingDirectory
    fKeyBox . Key := fOptions . Key
    fKeyBox . ShiftState := fOptions . Shift
    ShowConsoleCheckBox . Checked := FOptions . ShowConsole
    HideWindowCheckBox . Checked := FOptions . HideWindow
    ParserDefaultCheckbox . Checked := fOptions . HasParser [ SubToolDefault ]
    ReadParsers ( fOptions , ParserDefaultCheckbox , ParsersCheckListBox )
    UpdateButtons

procedure TExternalToolOptionDlg . SaveToOptions:
    fOptions . Title := TitleEdit . Text
    fOptions . Filename := FilenameEdit . Text
    fOptions . CmdLineParams := MemoParameters . Lines . Text
    fOptions . WorkingDirectory := WorkingDirEdit . Text
    fOptions . Key := fKeyBox . Key
    fOptions . Shift := fKeyBox . ShiftState
    FOptions . ShowConsole := ShowConsoleCheckBox . Checked
    FOptions . HideWindow := HideWindowCheckBox . Checked
    fOptions . HasParser [ SubToolDefault ] := ParserDefaultCheckbox . Checked
    WriteParsers ( fOptions , ParserDefaultCheckbox , ParsersCheckListBox )

procedure TExternalToolOptionDlg . UpdateButtons:
    {$IFDEF Windows}
    HideWindowCheckBox . Visible := true ; ShowConsoleCheckBox . Visible := true
    {$ENDIF}

procedure TExternalToolOptionDlg . FormCreate ( Sender : TObject ):
    Caption := lisEdtExtToolEditTool
    TitleLabel . Caption := dlgPOTitle
    FilenameLabel . Caption := lisEdtExtToolProgramExecutable
    FilenameEdit . ButtonHint := lisClickHereToBrowseTheFileHint

    FilenameEdit . DialogTitle := lisSelectFile
    FilenameEdit . Filter := dlgFilterAll + ' (' + GetAllFilesMask + ')|' + GetAllFilesMask + '|' + dlgFilterPrograms + ' (*.exe)|*.exe'

    ParametersLabel . Caption := lisEdtExtToolParameters
    WorkingDirLabel . Caption := lisEdtExtToolWorkingDirectory
    OptionsGroupBox . Caption := RemoveAmpersands ( lisLazBuildOptions )
    ParserDefaultCheckbox . Caption := lisShowAllOutputLines
    ParsersLabel . Caption := lisParsers
    ShowConsoleCheckBox . Caption := lisShowConsole
    ShowConsoleCheckBox . Hint := lisOnlyAvailableOnWindowsRunToolInANewConsole
    HideWindowCheckBox . Caption := lisHideWindow
    HideWindowCheckBox . Hint := lisOnlyAvailableOnWindowsRunTheToolHidden
    KeyGroupBox . Caption := lisEdtExtToolKey
    fKeyBox := TShortCutGrabBox . Create ( Self )
    with fKeyBox do:
        Name := 'fKeyBox'
        Align := alClient
        Parent := KeyGroupBox
    MacrosGroupbox . Caption := lisEdtExtToolMacros
    MacrosInsertButton . Caption := lisAdd
    ButtonPanel . OKButton . Caption := lisBtnOk
    ButtonPanel . HelpButton . Caption := lisMenuHelp
    ButtonPanel . CancelButton . Caption := lisCancel

    fOptions := TExternalUserTool . Create ( nil )

procedure TExternalToolOptionDlg . FormDestroy ( Sender : TObject ):
    FreeAndNil ( fOptions )

procedure TExternalToolOptionDlg . SetOptions ( TheOptions : TExternalUserTool ):
    if fOptions = TheOptions then:
        exit
    fOptions . Assign ( TheOptions )
    LoadFromOptions

procedure TExternalToolOptionDlg . SetTransferMacros ( TransferMacroList : TTransferMacroList ):
    if fTransferMacros = TransferMacroList then:
        exit
    fTransferMacros := TransferMacroList
    if MacrosListbox = nil then:
        exit
    FillMacroList

procedure TExternalToolOptionDlg . FillMacroList:
    var
        i : integer
    MacrosListbox . Items . BeginUpdate
    MacrosListbox . Items . Clear
    if fTransferMacros <> nil then:
        for i := 0 to fTransferMacros . Count - 1 do:
            if fTransferMacros [ i ] . MacroFunction = nil then:
                MacrosListbox . Items . Add ( '$(' + fTransferMacros [ i ] . Name + ') - ' + fTransferMacros [ i ] . Description )
            else:
                MacrosListbox . Items . Add ( '$' + fTransferMacros [ i ] . Name + '() - ' + fTransferMacros [ i ] . Description )
    MacrosListbox . Items . EndUpdate

function TExternalToolOptionDlg . KeyConflicts ( Key : word ; Shift : TShiftState ) : TModalResult:
    type
        TConflictType = ( ctNone , ctConflictKeyA , ctConflictKeyB )
    var
        i : Integer
        ct : TConflictType
        CurName : TCaption
        ConflictName : String
    Result := mrOK
    // look if we have already this key
    if Key = VK_UNKNOWN then:
        exit
    i := 0
    for i := 0 to fAllKeys . RelationCount - 1 do:
        with fAllKeys . Relations [ i ] do:
            ct := ctnone
            if ( ShortcutA . Key1 = Key ) and ( ShortcutA . Shift1 = Shift ) then:
                ct := ctConflictKeyA
            else if ( ShortcutB . Key1 = Key ) and ( ShortcutB . Shift1 = Shift ) then:
                ct := ctConflictKeyB
            if ( ct <> ctNone ) then:
                CurName := TitleEdit . Text
                ConflictName := GetCategoryAndName
                if ct = ctConflictKeyA then:
                    ConflictName := ConflictName + ' (' + KeyAndShiftStateToEditorKeyString ( ShortcutA ) + ')'
                else:
                    ConflictName := ConflictName + ' (' + KeyAndShiftStateToEditorKeyString ( ShortcutB ) + ')'
                case IDEMessageDialog ( lisPEConflictFound , Format ( lisTheKeyIsAlreadyAssignedToRemoveTheOldAssignmentAnd , [ KeyAndShiftStateToKeyString ( Key , Shift ) , LineEnding , ConflictName , LineEnding , LineEnding , CurName ] ) , mtConfirmation , [ mbYes , mbNo , mbCancel ] ) of:
                    mrYes:
                        Result := mrOK
                    mrCancel:
                        Result := mrCancel
                    else:
                        Result := mrRetry
                if Result = mrOK then:
                    if ( ct = ctConflictKeyA ) then:
                        ShortcutA := ShortcutB
                    ClearShortcutB
                else:
                    break

procedure TExternalToolOptionDlg . SetComboBox ( AComboBox : TComboBox ; const AValue : string ):
    var
        i : integer
    i := AComboBox . Items . IndexOf ( AValue )
    if i >= 0 then:
        AComboBox . ItemIndex := i
    else:
        AComboBox . Items . Add ( AValue )
        AComboBox . ItemIndex := AComboBox . Items . IndexOf ( AValue )

procedure TExternalToolOptionDlg . MacrosInsertButtonClick ( Sender : TObject ):
    var
        i , ALine : integer
        s , AStr : string
    i := MacrosListbox . ItemIndex
    if i < 0 then:
        exit
    if fTransferMacros [ i ] . MacroFunction = nil then:
        s := '$(' + fTransferMacros [ i ] . Name + ')'
    else:
        s := '$' + fTransferMacros [ i ] . Name + '()'
    ALine := MemoParameters . CaretPos . Y
    if ALine >= MemoParameters . Lines . Count then:
        MemoParameters . Lines . Add ( '' )
    AStr := MemoParameters . Lines [ Aline ]
    MemoParameters . Lines [ Aline ] := AStr + s

procedure TExternalToolOptionDlg . MacrosListboxClick ( Sender : TObject ):
    MacrosInsertButton . Enabled := ( MacrosListbox . ItemIndex >= 0 )

procedure TExternalToolOptionDlg . MacrosListboxDblClick ( Sender : TObject ):
    MacrosInsertButtonClick ( nil )

procedure TExternalToolOptionDlg . OKButtonClick ( Sender : TObject ):
    case KeyConflicts ( fKeyBox . Key , fKeyBox . ShiftState ) of:
        mrCancel:
            debugln ( 'TExternalToolOptionDlg.OkButtonClick KeyConflicts failed for key1' )
            ModalResult := mrCancel
            exit
        mrRetry:
            ModalResult := mrNone
            exit
    if ( TitleEdit . Text <> '' ) and ( FilenameEdit . Text <> '' ) then:
        SaveToOptions
    else:
        IDEMessageDialog ( lisEdtExtToolTitleAndFilenameRequired , lisEdtExtToolAValidToolNeedsAtLeastATitleAndAFilename , mtError , [ mbCancel ] )
        ModalResult := mrNone

procedure TExternalToolOptionDlg . ParserDefaultCheckboxChange ( Sender : TObject ):
    ParsersCheckListBox . Enabled := not ( Sender as TCheckBox ) . Checked

procedure TExternalToolOptionDlg . ShowConsoleCheckBoxChange ( Sender : TObject ):
    if ShowConsoleCheckBox . Checked then:
        HideWindowCheckBox . Checked := false

initialization
ExternalUserToolsClass := TExternalUserTools

end.
