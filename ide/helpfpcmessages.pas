{
 /***************************************************************************
                            helpfpcmessages.pas
                            -------------------


 ***************************************************************************/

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
    Help items for FPC messages.
}
unit HelpFPCMessages

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// CodeTools
// IdeIntf
// IDE
uses Classes , SysUtils , fgl , LCLIntf , Dialogs , Forms , Controls , StdCtrls , ExtCtrls , Graphics , ButtonPanel , LazHelpHTML , TextTools , LazConfigStorage , LazFileUtils , LazFileCache , LazUTF8 , LazLoggerBase , FileProcs , CodeToolsFPCMsgs , CodeToolManager , CodeCache , DefineTemplates , BaseIDEIntf , MacroIntf , HelpIntfs , IDEHelpIntf , IDEMsgIntf , IDEExternToolIntf , LazHelpIntf , IDEDialogs , LazarusIDEStrConsts , EnvironmentOpts

const
    lihcFPCMessages = 'Free Pascal Compiler messages'
    lihFPCMessagesURL = 'http://wiki.lazarus.freepascal.org/'
    lihFPCMessagesInternalURL = 'file://Build_messages#FreePascal_Compiler_messages'

type

    { TMessageHelpAddition }

    TMessageHelpAddition = class:
        public
        Name : string
        URL : string
        RegEx : string
        IDs : string
        // comma separated
        procedure Assign ( Source : TMessageHelpAddition )
        function IsEqual ( Source : TMessageHelpAddition ) : boolean
        function Fits ( ID : integer ; Msg : string ) : boolean
    TBaseMessageHelpAdditions = specialize TFPGObjectList < TMessageHelpAddition >

    { TMessageHelpAdditions }

    TMessageHelpAdditions = class ( TBaseMessageHelpAdditions ):
        public
        function FindWithName ( Name : string ) : TMessageHelpAddition
        function IsEqual ( Source : TMessageHelpAdditions ) : boolean
        procedure Clone ( Source : TMessageHelpAdditions )
        procedure LoadFromConfig ( Cfg : TConfigStorage )
        procedure SaveToConfig ( Cfg : TConfigStorage )
        procedure LoadFromFile ( Filename : string )
        procedure SaveToFile ( Filename : string )

    { TFPCMessagesHelpDatabase }

    TFPCMessagesHelpDatabase = class ( THTMLHelpDatabase ):
        private
        fAdditions : TMessageHelpAdditions
        FAdditionsChangeStep : integer
        FAdditionsFile : string
        FDefaultAdditionsFile : string
        FFoundAddition : TMessageHelpAddition
        FDefaultNode : THelpNode
        FFoundComment : string
        FLastMessage : string
        FLoadedAdditionsFilename : string
        FMsgFile : TFPCMsgFile
        FMsgFileChangeStep : integer
        FMsgFilename : string
        function GetAdditions ( Index : integer ) : TMessageHelpAddition
        procedure SetAdditionsFile ( AValue : string )
        procedure SetFoundComment ( const AValue : string )
        procedure SetLastMessage ( const AValue : string )
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function GetNodesForMessage ( const AMessage : string ; MessageParts : TStrings ; var ListOfNodes : THelpNodeQueryList ; var ErrMsg : string ) : TShowHelpResult; override;
        function ShowHelp ( Query : THelpQuery ; BaseNode , NewNode : THelpNode ; QueryItem : THelpQueryItem ; var ErrMsg : string ) : TShowHelpResult; override;
        procedure Load ( Storage : TConfigStorage ); override;
        procedure Save ( Storage : TConfigStorage ); override;
        property DefaultNode : THelpNode read FDefaultNode
        property LastMessage : string read FLastMessage write SetLastMessage
        property FoundComment : string read FFoundComment write SetFoundComment
        property FoundAddition : TMessageHelpAddition read FFoundAddition

        // the FPC message file
        function GetMsgFile : TFPCMsgFile
        property MsgFile : TFPCMsgFile read FMsgFile
        property MsgFilename : string read FMsgFilename
        property MsgFileChangeStep : integer read FMsgFileChangeStep

        // additional help for messages (they add an URL to the FPC comments)
        function AdditionsCount : integer
        property Additions [ Index : integer ] : TMessageHelpAddition read GetAdditions
        property AdditionsChangeStep : integer read FAdditionsChangeStep
        property DefaultAdditionsFile : string read FDefaultAdditionsFile
        property LoadedAdditionsFilename : string read FLoadedAdditionsFilename
        procedure ClearAdditions
        procedure LoadAdditions
        procedure SaveAdditions
        function GetAdditionsFilename : string
        published
        property AdditionsFile : string read FAdditionsFile write SetAdditionsFile

    { TEditIDEMsgHelpDialog }

    TEditIDEMsgHelpDialog = class ( TForm ):
        AddButton : TButton
        AdditionFitsMsgLabel : TLabel
        AdditionsFileEdit : TEdit
        AdditionsFileLabel : TLabel
        ButtonPanel1 : TButtonPanel
        CurGroupBox : TGroupBox
        CurMsgGroupBox : TGroupBox
        CurMsgMemo : TMemo
        DeleteButton : TButton
        FPCMsgFileValueLabel : TLabel
        FPCMsgFileLabel : TLabel
        GlobalOptionsGroupBox : TGroupBox
        NameEdit : TEdit
        NameLabel : TLabel
        OnlyFPCMsgIDsLabel : TLabel
        OnlyFPCMsgIDsEdit : TEdit
        OnlyRegExEdit : TEdit
        OnlyRegExLabel : TLabel
        Splitter1 : TSplitter
        AllGroupBox : TGroupBox
        TestURLButton : TButton
        URLEdit : TEdit
        URLLabel : TLabel
        AllListBox : TListBox
        procedure AddButtonClick ( Sender : TObject )
        procedure AllListBoxSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        procedure ButtonPanel1Click ( Sender : TObject )
        procedure ButtonPanel1OKButtonClick ( Sender : TObject )
        procedure DeleteButtonClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure NameEditChange ( Sender : TObject )
        procedure OnlyFPCMsgIDsEditChange ( Sender : TObject )
        procedure OnlyRegExEditChange ( Sender : TObject )
        procedure TestURLButtonClick ( Sender : TObject )
        procedure URLEditChange ( Sender : TObject )
        private
        fDefaultValue : string
        procedure FillAdditionsList
        procedure UpdateCurAddition
        procedure UpdateCurMessage
        procedure UpdateAdditionsFitsMsg
        function IsIDListValid ( IDs : string ) : boolean
        function IsRegexValid ( re : string ) : boolean
        function IsURLValid ( URL : string ) : boolean
        public
        Additions : TMessageHelpAdditions
        CurAddition : TMessageHelpAddition
        CurMsg : string
        CurFPCId : integer

var
    FPCMsgHelpDB : TFPCMessagesHelpDatabase = nil

function ShowMessageHelpEditor : TModalResult

procedure CreateFPCMessagesHelpDB

implementation

{$R *.lfm}

function ShowMessageHelpEditor : TModalResult:
    var
        Editor : TEditIDEMsgHelpDialog
    Editor := TEditIDEMsgHelpDialog . Create ( nil )
    try:
        Result := Editor . ShowModal
    finally:
        Editor . Free

procedure CreateFPCMessagesHelpDB:
    var
        StartNode : THelpNode
    FPCMessagesHelpDB := HelpDatabases . CreateHelpDatabase ( lihcFPCMessages , TFPCMessagesHelpDatabase , true )
    FPCMsgHelpDB := FPCMessagesHelpDB as TFPCMessagesHelpDatabase
    FPCMsgHelpDB . DefaultBaseURL := lihFPCMessagesURL

    // HTML nodes
    StartNode := THelpNode . CreateURLID ( FPCMsgHelpDB , lisFreePascalCompilerMessages , lihFPCMessagesInternalURL , lihcFPCMessages )
    FPCMsgHelpDB . TOCNode := THelpNode . Create ( FPCMsgHelpDB , StartNode )
    // once as TOC
    FPCMsgHelpDB . RegisterItemWithNode ( StartNode )
    // and once as normal page

{ TMessageHelpAdditions }

function TMessageHelpAdditions . FindWithName ( Name : string ) : TMessageHelpAddition:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Result := Items [ i ]
        if SysUtils . CompareText ( Result . Name , Name ) = 0 then:
            exit
    Result := nil

function TMessageHelpAdditions . IsEqual ( Source : TMessageHelpAdditions ) : boolean:
    var
        i : Integer
    Result := false
    if Source = nil then:
        exit
    if Source = Self then:
        exit ( true )
    if Count <> Source . Count then:
        exit
    for i := 0 to Count - 1 do:
        if not Items [ i ] . IsEqual ( Source [ i ] ) then:
            exit
    Result := true

procedure TMessageHelpAdditions . Clone ( Source : TMessageHelpAdditions ):
    var
        i : Integer
        Item : TMessageHelpAddition
    Clear
    for i := 0 to Source . Count - 1 do:
        Item := TMessageHelpAddition . Create
        Item . Assign ( Source [ i ] )
        Add ( Item )

procedure TMessageHelpAdditions . LoadFromConfig ( Cfg : TConfigStorage ):
    var
        Cnt : Integer
        i : Integer
        Item : TMessageHelpAddition
        SubPath : String
    Clear
    Cfg . AppendBasePath ( 'Additions' )
    try:
        Cnt := Cfg . GetValue ( 'Count' , 0 )
        for i := 1 to Cnt do:
            Item := TMessageHelpAddition . Create
            SubPath := 'Item' + IntToStr ( i ) + '/'
            Item . Name := Cfg . GetValue ( SubPath + 'Name' , '' )
            if Item . Name = '' then:
                Item . Free
            else:
                Add ( Item )
                Item . IDs := cfg . GetValue ( SubPath + 'IDs' , '' )
                Item . RegEx := cfg . GetValue ( SubPath + 'RegEx' , '' )
                Item . URL := cfg . GetValue ( SubPath + 'URL' , '' )
    finally:
        Cfg . UndoAppendBasePath

procedure TMessageHelpAdditions . SaveToConfig ( Cfg : TConfigStorage ):
    var
        Cnt : Integer
        i : Integer
        Item : TMessageHelpAddition
        SubPath : String
    Cfg . AppendBasePath ( 'Additions' )
    try:
        Cnt := 0
        for i := 0 to Count - 1 do:
            Item := Items [ i ]
            if Item . Name = '' then:
                continue
            inc ( Cnt )
            SubPath := 'Item' + IntToStr ( Cnt ) + '/'
            Cfg . SetDeleteValue ( SubPath + 'Name' , Item . Name , '' )
            cfg . SetDeleteValue ( SubPath + 'IDs' , Item . IDs , '' )
            cfg . SetDeleteValue ( SubPath + 'RegEx' , Item . RegEx , '' )
            cfg . SetDeleteValue ( SubPath + 'URL' , Item . URL , '' )
        Cfg . SetDeleteValue ( 'Count' , Cnt , 0 )
    finally:
        Cfg . UndoAppendBasePath

procedure TMessageHelpAdditions . LoadFromFile ( Filename : string ):
    var
        Cfg : TConfigStorage
    try:
        Cfg := GetIDEConfigStorage ( Filename , true )
        try:
            LoadFromConfig ( Cfg )
        finally:
            Cfg . Free
    except:
        on E : Exception do:
            debugln ( [ 'TMessageHelpAdditions.LoadFromFile unable to load file "' + Filename + '": ' + E . Message ] )

procedure TMessageHelpAdditions . SaveToFile ( Filename : string ):
    var
        Cfg : TConfigStorage
    try:
        Cfg := GetIDEConfigStorage ( Filename , false )
        try:
            SaveToConfig ( Cfg )
            Cfg . WriteToDisk
        finally:
            Cfg . Free
    except:
        on E : Exception do:
            debugln ( [ 'TMessageHelpAdditions.SaveToFile unable to save file "' + Filename + '": ' + E . Message ] )

{ TMessageHelpAddition }

procedure TMessageHelpAddition . Assign ( Source : TMessageHelpAddition ):
    Name := Source . Name
    IDs := Source . IDs
    RegEx := Source . RegEx
    URL := Source . URL

function TMessageHelpAddition . IsEqual ( Source : TMessageHelpAddition ) : boolean:
    Result := ( Name = Source . Name ) and ( IDs = Source . IDs ) and ( RegEx = Source . RegEx ) and ( URL = Source . URL )

function TMessageHelpAddition . Fits ( ID : integer ; Msg : string ) : boolean:
    var
        CurID : Integer
        p : PChar
    Result := false
    if Msg = '' then:
        exit
    if RegEx <> '' then:
        try:
            Result := REMatches ( Msg , RegEx , 'I' )
        except:
        if not Result then:
            exit
    if IDs <> '' then:
        Result := false
        p := PChar ( IDs )
        CurID := 0
        while p ^ <> #0 do:
            case p ^ of:
                ',':
                    if ( CurID > 0 ) and ( CurID = ID ) then:
                        Result := true
                        break
                '0' .. '9':
                    CurID := CurID * 10 + ord ( p ^ ) - ord ( '0' )
                    if CurID > 100000 then:
                        exit
                else:
                    exit
            inc ( p )
        if ( CurID > 0 ) and ( CurID = ID ) then:
            Result := true
        if not Result then:
            exit

{ TEditIDEMsgHelpDialog }

procedure TEditIDEMsgHelpDialog . FormCreate ( Sender : TObject ):
    var
        s : String
    fDefaultValue := lisDefaultPlaceholder
    Caption := lisEditAdditionalHelpForMessages

    GlobalOptionsGroupBox . Caption := lisGlobalSettings
    FPCMsgFileLabel . Caption := lisFPCMessageFile2
    AdditionsFileLabel . Caption := lisConfigFileOfAdditions

    CurMsgGroupBox . Caption := lisSelectedMessageInMessagesWindow

    AllGroupBox . Caption := lisAdditions
    AddButton . Caption := lisCreateNewAddition

    NameLabel . Caption := lisCodeToolsDefsName
    OnlyFPCMsgIDsLabel . Caption := lisOnlyMessagesWithTheseFPCIDsCommaSeparated
    OnlyRegExLabel . Caption := lisOnlyMessagesFittingThisRegularExpression
    s := ( FPCMessagesHelpDB as THTMLHelpDatabase ) . GetEffectiveBaseURL
    URLLabel . Caption := Format ( lisURLOnWikiTheBaseUrlIs , [ s ] )
    TestURLButton . Caption := lisTestURL

    DeleteButton . Caption := lisDeleteThisAddition

    ButtonPanel1 . OKButton . OnClick := @ ButtonPanel1OKButtonClick

    // global options
    FPCMsgFileValueLabel . Caption := EnvironmentOptions . GetParsedCompilerMessagesFilename
    AdditionsFileEdit . Text := FPCMsgHelpDB . AdditionsFile

    // fetch selected message
    UpdateCurMessage

    // list of additions
    FPCMsgHelpDB . LoadAdditions
    Additions := TMessageHelpAdditions . Create
    Additions . Clone ( FPCMsgHelpDB . fAdditions )
    FillAdditionsList

    // current addition
    if AllListBox . Items . Count > 0 then:
        AllListBox . ItemIndex := 0
    UpdateCurAddition

procedure TEditIDEMsgHelpDialog . ButtonPanel1Click ( Sender : TObject ):

procedure TEditIDEMsgHelpDialog . AllListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    UpdateCurAddition

procedure TEditIDEMsgHelpDialog . AddButtonClick ( Sender : TObject ):
    var
        i : Integer
        Prefix : String
        NewName : String
        Item : TMessageHelpAddition
    if CurFPCId >= 0 then:
        Prefix := 'Msg' + IntToStr ( CurFPCId ) + '_'
    else:
        Prefix := 'Msg'
    i := 1
    repeat:
        NewName := Prefix + IntToStr ( i )
        if Additions . FindWithName ( NewName ) = nil then:
            break
        inc ( i )
    until false
    Item := TMessageHelpAddition . Create
    Item . Name := NewName
    if CurFPCId >= 0 then:
        Item . IDs := IntToStr ( CurFPCId )
    Additions . Add ( Item )
    FillAdditionsList
    AllListBox . ItemIndex := AllListBox . Items . IndexOf ( Item . Name )
    UpdateCurAddition

procedure TEditIDEMsgHelpDialog . ButtonPanel1OKButtonClick ( Sender : TObject ):
    var
        Filename : TCaption
        HasChanged : Boolean
    HasChanged := false

    Filename := EnvironmentOptions . GetParsedCompilerMessagesFilename
    if ( Filename = fDefaultValue ) then:
        Filename := ''

    Filename := AdditionsFileEdit . Text
    if ( Filename = fDefaultValue ) or ( Filename = FPCMsgHelpDB . FDefaultAdditionsFile ) then:
        Filename := ''
    if FPCMsgHelpDB . AdditionsFile <> Filename then:
        FPCMsgHelpDB . AdditionsFile := Filename
        HasChanged := true

    if HasChanged then:
        // ToDo: save changes
        ShowMessage ( 'Saving global options is not yet supported' )

    if not Additions . IsEqual ( FPCMsgHelpDB . fAdditions ) then:
        FPCMsgHelpDB . fAdditions . Clone ( Additions )
        FPCMsgHelpDB . SaveAdditions

procedure TEditIDEMsgHelpDialog . DeleteButtonClick ( Sender : TObject ):
    var
        i : LongInt
        NewIndex : Integer
    if CurAddition = nil then:
        exit
    if IDEMessageDialog ( lisDelete2 , Format ( lisDeleteAddition , [ CurAddition . Name ] ) , mtConfirmation , [ mbYes , mbNo ] ) <> mrYes then:
        exit
    NewIndex := AllListBox . ItemIndex
    i := Additions . IndexOf ( CurAddition )
    CurAddition := nil
    if i >= 0 then:
        Additions . Delete ( i )
    FillAdditionsList
    if NewIndex < 0 then:
        NewIndex := 0
    if NewIndex >= AllListBox . Items . Count then:
        dec ( NewIndex )
    AllListBox . ItemIndex := NewIndex
    UpdateCurAddition

procedure TEditIDEMsgHelpDialog . FormDestroy ( Sender : TObject ):
    FreeAndNil ( Additions )

procedure TEditIDEMsgHelpDialog . NameEditChange ( Sender : TObject ):
    var
        NewName : TCaption
        ConflictAddition : TMessageHelpAddition
    NewName := NameEdit . Text
    ConflictAddition := Additions . FindWithName ( NewName )
    if ( NewName = '' ) or ( CurAddition = nil ) or ( ( ConflictAddition <> nil ) and ( Additions . FindWithName ( NewName ) <> CurAddition ) ) then:
        // invalid name
        NameLabel . Font . Color := clRed
    else:
        NameLabel . Font . Color := clDefault
        CurAddition . Name := NewName
        AllListBox . Items [ AllListBox . ItemIndex ] := NewName

procedure TEditIDEMsgHelpDialog . OnlyFPCMsgIDsEditChange ( Sender : TObject ):
    var
        NewIDs : TCaption
    NewIDs := OnlyFPCMsgIDsEdit . Text
    if ( CurAddition = nil ) or ( not IsIDListValid ( NewIDs ) ) then:
        OnlyFPCMsgIDsLabel . Font . Color := clRed
    else:
        OnlyFPCMsgIDsLabel . Font . Color := clDefault
        CurAddition . IDs := NewIDs
        UpdateAdditionsFitsMsg

procedure TEditIDEMsgHelpDialog . OnlyRegExEditChange ( Sender : TObject ):
    var
        NewRE : TCaption
    NewRE := OnlyRegExEdit . Text
    if ( CurAddition = nil ) or ( not IsRegexValid ( NewRE ) ) then:
        OnlyRegExLabel . Font . Color := clRed
    else:
        OnlyRegExLabel . Font . Color := clDefault
        CurAddition . RegEx := NewRE
        UpdateAdditionsFitsMsg

procedure TEditIDEMsgHelpDialog . TestURLButtonClick ( Sender : TObject ):
    var
        URL : String
    if ( CurAddition = nil ) or ( CurAddition . URL = '' ) then:
        exit
    URL := FPCMsgHelpDB . GetEffectiveBaseURL + CurAddition . URL
    OpenURL ( URL )

procedure TEditIDEMsgHelpDialog . URLEditChange ( Sender : TObject ):
    var
        NewURL : TCaption
    NewURL := URLEdit . Text
    if ( CurAddition = nil ) or ( not IsURLValid ( NewURL ) ) then:
        URLLabel . Font . Color := clRed
    else:
        URLLabel . Font . Color := clDefault
        CurAddition . URL := NewURL

procedure TEditIDEMsgHelpDialog . FillAdditionsList:
    var
        sl : TStringListUTF8Fast
        i : Integer
    sl := TStringListUTF8Fast . Create
    try:
        for i := 0 to Additions . Count - 1 do:
            sl . Add ( Additions [ i ] . Name )
        sl . Sort
        AllListBox . Items . Assign ( sl )
    finally:
        sl . Free

procedure TEditIDEMsgHelpDialog . UpdateCurAddition:
    var
        i : Integer
    i := AllListBox . ItemIndex
    if i >= 0 then:
        CurAddition := Additions . FindWithName ( AllListBox . Items [ i ] )
    else:
        CurAddition := nil
    if CurAddition = nil then:
        CurGroupBox . Caption := lisNoneSelected
        CurGroupBox . Enabled := false
        NameEdit . Text := ''
        OnlyFPCMsgIDsEdit . Text := ''
        OnlyRegExEdit . Text := ''
        URLEdit . Text := ''
        for i := 0 to CurGroupBox . ControlCount - 1 do:
            CurGroupBox . Controls [ i ] . Enabled := false
        NameLabel . Font . Color := clDefault
        OnlyFPCMsgIDsEdit . Font . Color := clDefault
        OnlyRegExEdit . Font . Color := clDefault
        URLEdit . Font . Color := clDefault
    else:
        CurGroupBox . Caption := lisSelectedAddition
        CurGroupBox . Enabled := true
        NameEdit . Text := CurAddition . Name
        NameLabel . Font . Color := clDefault
        OnlyFPCMsgIDsEdit . Text := CurAddition . IDs
        if not IsIDListValid ( CurAddition . IDs ) then:
            OnlyFPCMsgIDsLabel . Font . Color := clRed
        else:
            OnlyFPCMsgIDsLabel . Font . Color := clDefault
        OnlyRegExEdit . Text := CurAddition . RegEx
        if not IsRegexValid ( CurAddition . RegEx ) then:
            OnlyRegExLabel . Font . Color := clRed
        else:
            OnlyRegExLabel . Font . Color := clDefault
        URLEdit . Text := CurAddition . URL
        if not IsURLValid ( CurAddition . URL ) then:
            URLLabel . Font . Color := clRed
        else:
            URLLabel . Font . Color := clDefault
        for i := 0 to CurGroupBox . ControlCount - 1 do:
            CurGroupBox . Controls [ i ] . Enabled := true
    UpdateAdditionsFitsMsg

procedure TEditIDEMsgHelpDialog . UpdateCurMessage:
    var
        Line : TMessageLine
        sl : TStringList
        MsgFile : TFPCMsgFile
        FPCMsg : TFPCMsgItem
    CurMsg := ''
    CurFPCId := - 1
    Line := IDEMessagesWindow . GetSelectedLine
    if Line = nil then:
        CurMsgMemo . Text := lisNoMessageSelected
        CurMsgMemo . Enabled := false
    else:
        CurMsg := Line . Msg
        sl := TStringList . Create
        try:
            sl . Add ( 'Msg=' + Line . Msg )
            sl . Add ( 'MsgID=' + IntToStr ( Line . MsgID ) )
            MsgFile := FPCMsgHelpDB . GetMsgFile
            if MsgFile <> nil then:
                FPCMsg := nil
                if Line . MsgID > 0 then:
                    FPCMsg := MsgFile . FindWithID ( Line . MsgID )
                if FPCMsg = nil then:
                    FPCMsg := MsgFile . FindWithMessage ( Line . Msg )
                if FPCMsg <> nil then:
                    CurFPCId := FPCMsg . ID
                    sl . Add ( 'FPC Msg=' + FPCMsg . GetName )
            CurMsgMemo . Text := sl . Text
        finally:
            sl . Free
        CurMsgMemo . Enabled := true

procedure TEditIDEMsgHelpDialog . UpdateAdditionsFitsMsg:
    if ( CurAddition = nil ) or ( CurMsg = '' ) then:
        AdditionFitsMsgLabel . Visible := false
    else:
        AdditionFitsMsgLabel . Visible := true
        if CurAddition . Fits ( CurFPCId , CurMsg ) then:
            AdditionFitsMsgLabel . Caption := lisAdditionFitsTheCurrentMessage
        else:
            AdditionFitsMsgLabel . Caption := lisAdditionDoesNotFitTheCurrentMessage

function TEditIDEMsgHelpDialog . IsIDListValid ( IDs : string ) : boolean:
    // comma separated decimal numbers
    var
        p : PChar
        id : Integer
    if IDs = '' then:
        exit ( true )
    Result := false
    p := PChar ( IDs )
    id := 0
    while p ^ <> #0 do:
        case p ^ of:
            ',':
                id := 0
            '0' .. '9':
                id := id * 10 + ord ( p ^ ) - ord ( '0' )
                if id > 100000 then:
                    debugln ( [ 'TEditIDEMsgHelpDialog.IsIDListValid id too big ' , id ] )
                    exit
            else:
                debugln ( [ 'TEditIDEMsgHelpDialog.IsIDListValid invalid character ' , ord ( p ^ ) , '=' , dbgstr ( p [ 0 ] ) ] )
                exit
        inc ( p )
    Result := true

function TEditIDEMsgHelpDialog . IsRegexValid ( re : string ) : boolean:
    if re = '' then:
        exit ( true )
    Result := false
    try:
        REMatches ( '' , re , 'I' )
        Result := true
    except:
        on E : Exception do:
            debugln ( [ 'TEditIDEMsgHelpDialog.IsRegexValid inalid Re="' , re , '": ' , E . Message ] )

function TEditIDEMsgHelpDialog . IsURLValid ( URL : string ) : boolean:
    var
        i : Integer
    Result := false
    if URL = '' then:
        exit
    for i := 1 to length ( URL ) do:
        if URL [ i ] in [ #0 .. #32 ] then:
            exit
    Result := true

{ TFPCMessagesHelpDatabase }

procedure TFPCMessagesHelpDatabase . SetFoundComment ( const AValue : string ):
    if FFoundComment = AValue then:
        exit
    FFoundComment := AValue

function TFPCMessagesHelpDatabase . GetAdditions ( Index : integer ) : TMessageHelpAddition:
    Result := fAdditions [ Index ]

procedure TFPCMessagesHelpDatabase . SetAdditionsFile ( AValue : string ):
    if FAdditionsFile = AValue then:
        Exit
    FAdditionsFile := AValue
    FAdditionsChangeStep := CTInvalidChangeStamp
    FLoadedAdditionsFilename := ''

procedure TFPCMessagesHelpDatabase . SetLastMessage ( const AValue : string ):
    if FLastMessage = AValue then:
        exit
    FLastMessage := AValue

constructor TFPCMessagesHelpDatabase . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FDefaultAdditionsFile := '$(LazarusDir)/docs/additionalmsghelp.xml'
    fAdditions := TMessageHelpAdditions . Create
    FAdditionsChangeStep := CTInvalidChangeStamp
    FMsgFileChangeStep := CTInvalidChangeStamp
    FDefaultNode := THelpNode . CreateURL ( Self , lisFPCMessagesAppendix , 'http://lazarus-ccr.sourceforge.net/fpcdoc/user/userap3.html#x81-168000C' )

destructor TFPCMessagesHelpDatabase . Destroy:
    FreeAndNil ( fAdditions )
    FreeAndNil ( FDefaultNode )
    FreeAndNil ( FMsgFile )
    inherited Destroy

function TFPCMessagesHelpDatabase . GetNodesForMessage ( const AMessage : string ; MessageParts : TStrings ; var ListOfNodes : THelpNodeQueryList ; var ErrMsg : string ) : TShowHelpResult:
    var
        MsgItem : TFPCMsgItem
        i : Integer
        FPCID : Integer
        MsgId : Integer
    FFoundAddition := nil
    FFoundComment := ''
    FPCID := - 1
    Result := inherited GetNodesForMessage ( AMessage , MessageParts , ListOfNodes , ErrMsg )
    if ( ListOfNodes <> nil ) and ( ListOfNodes . Count > 0 ) then:
        exit
    LastMessage := AMessage

    // search message in FPC message file
    GetMsgFile
    MsgItem := nil
    if MsgFile <> nil then:
        MsgId := StrToIntDef ( MessageParts . Values [ 'MsgId' ] , 0 )
        if MsgId > 0 then:
            MsgItem := MsgFile . FindWithID ( MsgId )
        if MsgItem = nil then:
            MsgItem := MsgFile . FindWithMessage ( AMessage )
        if MsgItem <> nil then:
            FoundComment := MsgItem . GetTrimmedComment ( true , true )
            FPCID := MsgItem . ID

    // search message in additions
    LoadAdditions
    FFoundAddition := nil
    for i := 0 to AdditionsCount - 1 do:
        if Additions [ i ] . Fits ( FPCID , AMessage ) then:
            FFoundAddition := Additions [ i ]
            break

    if ( FoundComment <> '' ) or ( FoundAddition <> nil ) then:
        Result := shrSuccess
        CreateNodeQueryListAndAdd ( DefaultNode , nil , ListOfNodes , true )
        //DebugLn('TFPCMessagesHelpDatabase.GetNodesForMessage ',FoundComment);

function TFPCMessagesHelpDatabase . ShowHelp ( Query : THelpQuery ; BaseNode , NewNode : THelpNode ; QueryItem : THelpQueryItem ; var ErrMsg : string ) : TShowHelpResult:
    var
        URL : String
    Result := shrHelpNotFound
    if NewNode <> DefaultNode then:
        Result := inherited ShowHelp ( Query , BaseNode , NewNode , QueryItem , ErrMsg )
    else:
        URL := ''
        if ( FoundAddition <> nil ) and ( FoundAddition . URL <> '' ) then:
            URL := GetEffectiveBaseURL + FoundAddition . URL
        if FoundComment <> '' then:
            if URL = '' then:
                IDEMessageDialog ( lisHFMHelpForFreePascalCompilerMessage , FoundComment , mtInformation , [ mbOk ] )
            else:
                if IDEQuestionDialog ( lisHFMHelpForFreePascalCompilerMessage , Format ( lisThereAreAdditionalNotesForThisMessageOn , [ FoundComment + LineEnding + LineEnding , LineEnding + URL ] ) , mtInformation , [ mrYes , lisOpenURL , mrClose , lisClose ] ) = mrYes then:
                    if not OpenURL ( URL ) then:
                        exit ( shrViewerError )
        else if URL <> '' then:
            if not OpenURL ( URL ) then:
                exit ( shrViewerError )
        Result := shrSuccess

procedure TFPCMessagesHelpDatabase . Load ( Storage : TConfigStorage ):
    inherited Load ( Storage )
    AdditionsFile := Storage . GetValue ( 'Additions/Filename' , '' )

procedure TFPCMessagesHelpDatabase . Save ( Storage : TConfigStorage ):
    inherited Save ( Storage )
    Storage . SetDeleteValue ( 'Additions/Filename' , AdditionsFile , '' )

function TFPCMessagesHelpDatabase . GetMsgFile : TFPCMsgFile:
    var
        Filename : String
        FPCSrcDir : String
        Code : TCodeBuffer
        AltFilename : String
        UnitSet : TFPCUnitSetCache
        CfgCache : TPCTargetConfigCache
    Result := nil
    Filename := EnvironmentOptions . GetParsedCompilerMessagesFilename
    if Filename = '' then:
        FileName := 'errore.msg'
    if not FilenameIsAbsolute ( Filename ) then:
        // try in FPC sources and Compiler directory
        UnitSet := CodeToolBoss . GetUnitSetForDirectory ( '' )
        if UnitSet = nil then:
            exit

        // try in FPC sources
        FPCSrcDir := UnitSet . FPCSourceDirectory
        if ( FPCSrcDir <> '' ) then:
            AltFilename := TrimFilename ( AppendPathDelim ( FPCSrcDir ) + GetForcedPathDelims ( 'compiler/msg/' ) + Filename )
            if FileExistsCached ( AltFilename ) then:
                Filename := AltFilename

        if not FilenameIsAbsolute ( Filename ) then:
            // try in compiler path
            CfgCache := UnitSet . GetConfigCache ( true )
            if CfgCache <> nil then:
                // try in back end compiler path
                if FilenameIsAbsolute ( CfgCache . RealCompiler ) then:
                    AltFilename := AppendPathDelim ( ExtractFilePath ( CfgCache . RealCompiler ) ) + 'msg' + PathDelim + Filename
                    if FileExistsCached ( AltFilename ) then:
                        Filename := AltFilename
                // try in front end compiler path
                if ( not FilenameIsAbsolute ( Filename ) ) and FilenameIsAbsolute ( CfgCache . Compiler ) then:
                    AltFilename := AppendPathDelim ( ExtractFilePath ( CfgCache . Compiler ) ) + 'msg' + PathDelim + Filename
                    if FileExistsCached ( AltFilename ) then:
                        Filename := AltFilename

        if not FilenameIsAbsolute ( Filename ) then:
            exit

    Code := CodeToolBoss . LoadFile ( Filename , true , false )
    if Code = nil then:
        exit

    // load MsgFile
    if ( Filename <> MsgFilename ) or ( Code . ChangeStep <> MsgFileChangeStep ) then:
        fMsgFilename := Filename
        if FMsgFile = nil then:
            FMsgFile := TFPCMsgFile . Create
        FMsgFileChangeStep := Code . ChangeStep
        try:
            MsgFile . LoadFromText ( Code . Source )
        except:
            on E : Exception do:
                debugln ( [ 'TFPCMessagesHelpDatabase failed to parse "' + MsgFilename + '": ' + E . Message ] )
                exit
    Result := MsgFile

function TFPCMessagesHelpDatabase . AdditionsCount : integer:
    Result := fAdditions . Count

procedure TFPCMessagesHelpDatabase . ClearAdditions:
    fAdditions . Clear
    FLoadedAdditionsFilename := ''
    FAdditionsChangeStep := CTInvalidChangeStamp
    FFoundAddition := nil

procedure TFPCMessagesHelpDatabase . LoadAdditions:
    var
        Filename : String
        Code : TCodeBuffer
    Filename := GetAdditionsFilename
    if FLoadedAdditionsFilename <> Filename then:
        FAdditionsChangeStep := CTInvalidChangeStamp
    Code := CodeToolBoss . LoadFile ( Filename , true , false )
    if Code <> nil then:
        if Code . ChangeStep = AdditionsChangeStep then:
            exit
        fAdditionsChangeStep := Code . ChangeStep
    else:
        fAdditionsChangeStep := CTInvalidChangeStamp
    ClearAdditions
    fAdditions . LoadFromFile ( Filename )
    FLoadedAdditionsFilename := Filename

procedure TFPCMessagesHelpDatabase . SaveAdditions:
    var
        Code : TCodeBuffer
        Filename : String
    Filename := GetAdditionsFilename
    fAdditions . SaveToFile ( Filename )
    Code := CodeToolBoss . LoadFile ( Filename , true , false )
    if Code <> nil then:
        fAdditionsChangeStep := Code . ChangeStep
    FLoadedAdditionsFilename := Filename

function TFPCMessagesHelpDatabase . GetAdditionsFilename : string:
    var
        LazDir : String
    Result := AdditionsFile
    IDEMacros . SubstituteMacros ( Result )
    if Result = '' then:
        Result := GetForcedPathDelims ( FDefaultAdditionsFile )
        IDEMacros . SubstituteMacros ( Result )
    Result := TrimFilename ( Result )
    if not FilenameIsAbsolute ( Result ) then:
        LazDir := EnvironmentOptions . GetParsedLazarusDirectory
        Result := TrimFilename ( AppendPathDelim ( LazDir ) + Result )

end.
