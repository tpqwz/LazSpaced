{
 /***************************************************************************
                                StdActns.pas
                                ------------


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}
unit StdActns

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , ActnList , Forms , Dialogs , StdCtrls , Clipbrd

type

    { Hint actions }

    THintAction = class ( TCustomHintAction ):

    { Edit actions }

    TEditAction = class ( TAction ):
        private
        FControl : TCustomEdit
        procedure SetControl ( const AValue : TCustomEdit )
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        destructor Destroy; override;
        // limits target to the specific control
        function HandlesTarget ( Target : TObject ) : Boolean; override;
        property Control : TCustomEdit read FControl write SetControl

    { TEditCut }

    TEditCut = class ( TEditAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;

    { TEditCopy }

    TEditCopy = class ( TEditAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;

    TEditPaste = class ( TEditAction ):
        public
        procedure UpdateTarget ( Target : TObject ); override;
        procedure ExecuteTarget ( Target : TObject ); override;

    TEditSelectAll = class ( TEditAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;

    TEditUndo = class ( TEditAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;

    TEditDelete = class ( TEditAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;

    { Help actions }

    THelpAction = class ( TAction ):
        public
        constructor Create ( TheOwner : TComponent ); override;
        function HandlesTarget ( Target : TObject ) : Boolean; override;
        procedure UpdateTarget ( Target : TObject ); override;

    THelpContents = class ( THelpAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;

    THelpTopicSearch = class ( THelpAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;

    THelpOnHelp = class ( THelpAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;

    THelpContextAction = class ( THelpAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;

    { TCommonDialogAction }

    TCommonDialogClass = class of TCommonDialog

    TCommonDialogAction = class ( TCustomAction ):
        private
        FBeforeExecute : TNotifyEvent
        FExecuteResult : Boolean
        FOnAccept : TNotifyEvent
        FOnCancel : TNotifyEvent
        protected
        FDialog : TCommonDialog
        procedure DoAccept
        procedure DoBeforeExecute
        procedure DoCancel
        function GetDialogClass : TCommonDialogClass; virtual;
        procedure CreateDialog; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        function Handlestarget ( Target : TObject ) : Boolean; override;
        procedure ExecuteTarget ( Target : TObject ); override;
        property ExecuteResult : Boolean read FExecuteResult
        property BeforeExecute : TNotifyEvent read FBeforeExecute write FBeforeExecute
        property OnAccept : TNotifyEvent read FOnAccept write FOnAccept
        property OnCancel : TNotifyEvent read FOnCancel write FOnCancel
        published
        property OnUpdate

    { File Actions }

    TFileAction = class ( TCommonDialogAction ):
        private
        function GetFileName : TFileName
        procedure SetFileName ( const AValue : TFileName )
        protected
        function GetDialog : TOpenDialog
        property FileName : TFileName read GetFileName write SetFileName

    TFileOpen = class ( TFileAction ):
        private
        FUseDefaultApp : Boolean
        function GetDialog : TOpenDialog
        protected
        function GetDialogClass : TCommonDialogClass; override;
        published
        property Caption
        property Dialog : TOpenDialog read GetDialog
        property Enabled
        property HelpContext
        property HelpKeyword
        property HelpType
        property Hint
        property ImageIndex
        property ShortCut
        property SecondaryShortCuts
        property UseDefaultApp : Boolean read FUseDefaultApp write FUseDefaultApp default False
        property Visible
        property BeforeExecute
        property OnAccept
        property OnCancel
        property OnHint

    TFileOpenWith = class ( TFileOpen ):
        private
        FAfterOpen : TNotifyEvent
        FFileName : TFileName
        published
        property FileName : TFileName read FFileName write FFileName
        property AfterOpen : TNotifyEvent read FAfterOpen write FAfterOpen

    TFileSaveAs = class ( TFileAction ):
        private
        function GetSaveDialog : TSaveDialog
        protected
        function GetDialogClass : TCommonDialogClass; override;
        published
        property Caption
        property Dialog : TSaveDialog read GetSaveDialog
        property Enabled
        property HelpContext
        property Hint
        property ImageIndex
        property ShortCut
        property SecondaryShortCuts
        property Visible
        property BeforeExecute
        property OnAccept
        property OnCancel
        property OnHint

    {TFilePrintSetup = class(TCommonDialogAction)
  private
    function GetDialog: TPrinterSetupDialog;
  protected
    function GetDialogClass: TCommonDialogClass; override;
  published
    property Caption;
    property Dialog: TPrinterSetupDialog read GetDialog;
    property Enabled;
    property HelpContext;
    property HelpKeyword;
    property HelpType;
    property Hint;
    property ImageIndex;
    property ShortCut;
    property SecondaryShortCuts;
    property Visible;
    property BeforeExecute;
    property OnAccept;
    property OnCancel;
    property OnHint;
  end;

  TFilePageSetup = class(TCommonDialogAction)
  private
    function GetDialog: TPageSetupDialog;
  protected
    function GetDialogClass: TCommonDialogClass; override;
  published
    property Caption;
    property Dialog: TPageSetupDialog read GetDialog;
    property Enabled;
    property HelpContext;
    property HelpKeyword;
    property HelpType;
    property Hint;
    property ImageIndex;
    property ShortCut;
    property SecondaryShortCuts;
    property Visible;
    property BeforeExecute;
    property OnAccept;
    property OnCancel;
    property OnHint;
  end;}

    TFileExit = class ( TCustomAction ):
        public
        function HandlesTarget ( Target : TObject ) : Boolean; override;
        procedure ExecuteTarget ( Target : TObject ); override;
        published
        property Caption
        property Enabled
        property HelpContext
        property HelpKeyword
        property HelpType
        property Hint
        property ImageIndex
        property ShortCut
        property SecondaryShortCuts
        property Visible
        property OnHint

    { Search Actions }

    { TSearchAction }

    TSearchAction = class ( TCommonDialogAction ):
        protected
        FControl : TCustomEdit
        procedure CreateDialog; override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure UpdateControl ( NewControl : TCustomEdit )
        function PerformSearch : Boolean
        procedure ShowNotFound; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function HandlesTarget ( Target : TObject ) : Boolean; override;
        procedure Search ( Sender : TObject ); virtual;
        procedure UpdateTarget ( Target : TObject ); override;
        procedure ExecuteTarget ( Target : TObject ); override;

    { TSearchFind }

    TSearchFind = class ( TSearchAction ):
        private
        function GetFindDialog : TFindDialog
        protected
        function GetDialogClass : TCommonDialogClass; override;
        published
        property Caption
        property Dialog : TFindDialog read GetFindDialog
        property Enabled
        property HelpContext
        property HelpKeyword
        property HelpType
        property Hint
        property ImageIndex
        property ShortCut
        property SecondaryShortCuts
        property Visible
        property BeforeExecute
        property OnAccept
        property OnCancel
        property OnHint

    { TSearchReplace }

    TSearchReplace = class ( TSearchAction ):
        private
        function GetReplaceDialog : TReplaceDialog
        protected
        function GetDialogClass : TCommonDialogClass; override;
        procedure CreateDialog; override;
        public
        procedure Replace ( Sender : TObject ); virtual;
        published
        property Caption
        property Dialog : TReplaceDialog read GetReplaceDialog
        property Enabled
        property HelpContext
        property HelpKeyword
        property HelpType
        property Hint
        property ImageIndex
        property ShortCut
        property SecondaryShortCuts
        property Visible
        property BeforeExecute
        property OnAccept
        property OnCancel
        property OnHint

    { TSearchFindFirst }

    TSearchFindFirst = class ( TSearchFind ):

    { TSearchFindNext }

    TSearchFindNext = class ( TCustomAction ):
        private
        FSearchFind : TSearchFind
        procedure SetSearchFind ( const AValue : TSearchFind )
        public
        constructor Create ( TheOwner : TComponent ); override;
        function HandlesTarget ( Target : TObject ) : Boolean; override;
        procedure UpdateTarget ( Target : TObject ); override;
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        published
        property Caption
        property Enabled
        property HelpContext
        property HelpKeyword
        property HelpType
        property Hint
        property ImageIndex
        property SearchFind : TSearchFind read FSearchFind write SetSearchFind
        property ShortCut
        property SecondaryShortCuts
        property Visible
        property OnHint

    { TFontEdit }

    TFontEdit = class ( TCommonDialogAction ):
        private
        function GetDialog : TFontDialog
        protected
        function GetDialogClass : TCommonDialogClass; override;
        published
        property Caption
        property Dialog : TFontDialog read GetDialog
        property Enabled
        property HelpContext
        property HelpKeyword
        property HelpType
        property Hint
        property ImageIndex
        property ShortCut
        property SecondaryShortCuts
        property Visible
        property BeforeExecute
        property OnAccept
        property OnCancel
        property OnHint

    { TColorSelect }

    TColorSelect = class ( TCommonDialogAction ):
        private
        function GetDialog : TColorDialog
        protected
        function GetDialogClass : TCommonDialogClass; override;
        published
        property Caption
        property Dialog : TColorDialog read GetDialog
        property Enabled
        property HelpContext
        property HelpKeyword
        property HelpType
        property Hint
        property ImageIndex
        property ShortCut
        property SecondaryShortCuts
        property Visible
        property BeforeExecute
        property OnAccept
        property OnCancel
        property OnHint

    { TPrintDlg }

    {TPrintDlg = class(TCommonDialogAction)
  private
    function GetDialog: TPrintDialog;
  protected
    function GetDialogClass: TCommonDialogClass; override;
  published
    property Caption;
    property Dialog: TPrintDialog read GetDialog;
    property Enabled;
    property HelpContext;
    property HelpKeyword;
    property HelpType;
    property Hint;
    property ImageIndex;
    property ShortCut;
    property SecondaryShortCuts;
    property Visible;
    property BeforeExecute;
    property OnAccept;
    property OnCancel;
    property OnHint;
  end;}

procedure Register

implementation

procedure Register:
    // register edit actions
    RegisterNoIcon ( [ TEditCut , TEditCopy , TEditPaste , TEditSelectAll , TEditUndo , TEditDelete ] )
    // register search actions
    RegisterNoIcon ( [ TSearchFind , TSearchReplace , TSearchFindFirst , TSearchFindNext ] )
    // register help actions
    RegisterNoIcon ( [ THelpAction , THelpContents , THelpTopicSearch , THelpOnHelp , THelpContextAction ] )
    // register dialog actions
    RegisterNoIcon ( [ TFontEdit , TColorSelect ] )
    // register file actions
    RegisterNoIcon ( [ TFileOpen , TFileOpenWith , TFileSaveAs , TFileExit ] )

{ TEditAction }

procedure TEditAction . SetControl ( const AValue : TCustomEdit ):
    if FControl = AValue then:
        Exit
    if FControl <> nil then:
        FControl . RemoveFreeNotification ( Self )
    FControl := AValue
    if FControl <> nil then:
        FControl . FreeNotification ( Self )

procedure TEditAction . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FControl ) then:
        FControl := nil

destructor TEditAction . Destroy:
    inherited Destroy

function TEditAction . HandlesTarget ( Target : TObject ) : Boolean:
    Result := Target <> nil
    if Result then:
        Result := ( Control = Target ) or ( ( Control = nil ) and ( Target is TCustomEdit ) )

{ TEditCut }

procedure TEditCut . ExecuteTarget ( Target : TObject ):
    ( Target as TCustomEdit ) . CutToClipboard

procedure TEditCut . UpdateTarget ( Target : TObject ):
    Enabled := ( Target as TCustomEdit ) . SelLength <> 0

{ TEditCopy }

procedure TEditCopy . ExecuteTarget ( Target : TObject ):
    ( Target as TCustomEdit ) . CopyToClipboard

procedure TEditCopy . UpdateTarget ( Target : TObject ):
    Enabled := ( Target as TCustomEdit ) . SelLength <> 0

{ TEditPaste }

procedure TEditPaste . UpdateTarget ( Target : TObject ):
    Enabled := Clipboard . HasFormat ( CF_TEXT )

procedure TEditPaste . ExecuteTarget ( Target : TObject ):
    ( Target as TCustomEdit ) . PasteFromClipboard

{ TEditSelectAll }

procedure TEditSelectAll . ExecuteTarget ( Target : TObject ):
    ( Target as TCustomEdit ) . SelectAll

procedure TEditSelectAll . UpdateTarget ( Target : TObject ):
    Enabled := ( Target as TCustomEdit ) . Text <> ''

{ TEditUndo }

procedure TEditUndo . ExecuteTarget ( Target : TObject ):
    ( Target as TCustomEdit ) . Undo

procedure TEditUndo . UpdateTarget ( Target : TObject ):
    Enabled := ( Target as TCustomEdit ) . CanUndo

{ TEditDelete }

procedure TEditDelete . ExecuteTarget ( Target : TObject ):
    ( Target as TCustomEdit ) . ClearSelection

procedure TEditDelete . UpdateTarget ( Target : TObject ):
    Enabled := ( Target as TCustomEdit ) . SelLength <> 0

{ THelpAction }

constructor THelpAction . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

function THelpAction . HandlesTarget ( Target : TObject ) : Boolean:
    Result := inherited HandlesTarget ( Target )

procedure THelpAction . UpdateTarget ( Target : TObject ):
    inherited UpdateTarget ( Target )

{ THelpContents }

procedure THelpContents . ExecuteTarget ( Target : TObject ):
    inherited ExecuteTarget ( Target )

{ THelpTopicSearch }

procedure THelpTopicSearch . ExecuteTarget ( Target : TObject ):
    inherited ExecuteTarget ( Target )

{ THelpOnHelp }

procedure THelpOnHelp . ExecuteTarget ( Target : TObject ):
    inherited ExecuteTarget ( Target )

{ THelpContextAction }

procedure THelpContextAction . ExecuteTarget ( Target : TObject ):
    inherited ExecuteTarget ( Target )

procedure THelpContextAction . UpdateTarget ( Target : TObject ):
    inherited UpdateTarget ( Target )

{ TCommonDialogAction }

procedure TCommonDialogAction . DoAccept:
    if Assigned ( FOnAccept ) then:
        OnAccept ( Self )

procedure TCommonDialogAction . DoBeforeExecute:
    if Assigned ( FBeforeExecute ) then:
        BeforeExecute ( Self )

procedure TCommonDialogAction . DoCancel:
    if Assigned ( FOnCancel ) then:
        OnCancel ( Self )

function TCommonDialogAction . GetDialogClass : TCommonDialogClass:
    Result := nil

procedure TCommonDialogAction . CreateDialog:
    var
        DlgClass : TCommonDialogClass
    DlgClass := GetDialogClass
    if Assigned ( DlgClass ) then:
        FDialog := DlgClass . Create ( Self )
        FDialog . Name := DlgClass . ClassName
        FDialog . SetSubComponent ( True )

constructor TCommonDialogAction . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    CreateDialog

    DisableIfNoHandler := False
    Enabled := True

function TCommonDialogAction . Handlestarget ( Target : TObject ) : Boolean:
    // no target
    Result := FDialog <> nil

procedure TCommonDialogAction . ExecuteTarget ( Target : TObject ):
    DoBeforeExecute
    FExecuteResult := FDialog . Execute
    if FExecuteResult then:
        DoAccept
    else:
        DoCancel

{ TFileAction }

function TFileAction . GetFileName : TFileName:
    Result := GetDialog . FileName

procedure TFileAction . SetFileName ( const AValue : TFileName ):
    GetDialog . FileName := AValue

function TFileAction . GetDialog : TOpenDialog:
    Result := TOpenDialog ( FDialog )

{ TFileOpen }

function TFileOpen . GetDialog : TOpenDialog:
    Result := TOpenDialog ( FDialog )

function TFileOpen . GetDialogClass : TCommonDialogClass:
    Result := TOpenDialog

{ TFileSaveAs }

function TFileSaveAs . GetSaveDialog : TSaveDialog:
    Result := TSaveDialog ( FDialog )

function TFileSaveAs . GetDialogClass : TCommonDialogClass:
    Result := TSaveDialog

{ TFileExit }

function TFileExit . HandlesTarget ( Target : TObject ) : Boolean:
    Result := True

procedure TFileExit . ExecuteTarget ( Target : TObject ):
    if Assigned ( Application ) then:
        if Assigned ( Application . MainForm ) then:
            Application . MainForm . Close
        else:
            Application . Terminate
    else:
        halt ( 0 )

{ TSearchAction }

procedure TSearchAction . CreateDialog:
    inherited CreateDialog
    TFindDialog ( FDialog ) . OnFind := @ Search

procedure TSearchAction . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FControl ) then:
        FControl := nil

procedure TSearchAction . UpdateControl ( NewControl : TCustomEdit ):
    if FControl <> nil then:
        FControl . RemoveFreeNotification ( Self )
    FControl := NewControl
    if FControl <> nil then:
        FControl . FreeNotification ( Self )

function TSearchAction . PerformSearch : Boolean:
    var
        StartPos , Position , Increment , CharsToMatch : Integer
        SearchTxt , Text : String
        Down : Boolean
        P : PChar

    procedure RestoreSearch; inline:
        CharsToMatch := Length ( SearchTxt )
        if not Down then:
            P := PChar ( SearchTxt ) + CharsToMatch - 1
        else:
            P := PChar ( SearchTxt )

    SearchTxt := Utf8ToAnsi ( TFindDialog ( FDialog ) . FindText )
    Text := Utf8ToAnsi ( FControl . Text )

    Result := ( SearchTxt <> '' ) and ( Text <> '' )
    if not Result then:
        Exit

    if not ( frMatchCase in TFindDialog ( FDialog ) . Options ) then:
        Text := LowerCase ( Text )
        SearchTxt := LowerCase ( SearchTxt )

    Down := frDown in TFindDialog ( FDialog ) . Options
    if not Down then:
        Increment := - 1
        if InheritsFrom ( TSearchFindFirst ) then:
            StartPos := Length ( Text )
        else:
            StartPos := FControl . SelStart - 1
    else:
        Increment := 1
        if InheritsFrom ( TSearchFindFirst ) then:
            StartPos := 1
        else:
            StartPos := FControl . SelStart + FControl . SelLength + 1

    Result := False
    RestoreSearch
    Position := StartPos
    while ( Position > 0 ) and ( Position <= Length ( Text ) ) and ( CharsToMatch > 0 ) do:
        if Text [ Position ] = P ^ then:
            Dec ( CharsToMatch )
            P := P + Increment
        else:
            RestoreSearch
        if CharsToMatch = 0 then:
            break
        Position := Position + Increment
    Result := CharsToMatch = 0

    if Result then:
        if Down then:
            FControl . SelStart := Position - Length ( SearchTxt )
        else:
            FControl . SelStart := Position - 1
        FControl . SelLength := Length ( SearchTxt )

procedure TSearchAction . ShowNotFound:
    MessageDlg ( Format ( 'Text "%s" is not found' , [ TFindDialog ( FDialog ) . FindText ] ) , mtWarning , [ mbOk ] , 0 )

constructor TSearchAction . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FControl := nil

destructor TSearchAction . Destroy:
    if FControl <> nil then:
        FControl . RemoveFreeNotification ( Self )
    inherited Destroy

function TSearchAction . HandlesTarget ( Target : TObject ) : Boolean:
    Result := Target is TCustomEdit

procedure TSearchAction . Search ( Sender : TObject ):
    if not PerformSearch then:
        ShowNotFound

procedure TSearchAction . UpdateTarget ( Target : TObject ):
    Enabled := ( Target as TCustomEdit ) . Text <> ''

procedure TSearchAction . ExecuteTarget ( Target : TObject ):
    UpdateControl ( Target as TCustomEdit )
    inherited ExecuteTarget ( Target )

{ TFontEdit }

function TFontEdit . GetDialog : TFontDialog:
    Result := TFontDialog ( FDialog )

function TFontEdit . GetDialogClass : TCommonDialogClass:
    Result := TFontDialog

{ TColorSelect }

function TColorSelect . GetDialog : TColorDialog:
    Result := TColorDialog ( FDialog )

function TColorSelect . GetDialogClass : TCommonDialogClass:
    Result := TColorDialog

{ TSearchFind }

function TSearchFind . GetFindDialog : TFindDialog:
    Result := TFindDialog ( FDialog )

function TSearchFind . GetDialogClass : TCommonDialogClass:
    Result := TFindDialog

{ TSearchReplace }

function TSearchReplace . GetReplaceDialog : TReplaceDialog:
    Result := TReplaceDialog ( FDialog )

function TSearchReplace . GetDialogClass : TCommonDialogClass:
    Result := TReplaceDialog

procedure TSearchReplace . CreateDialog:
    inherited CreateDialog
    TReplaceDialog ( FDialog ) . OnReplace := @ Replace

procedure TSearchReplace . Replace ( Sender : TObject ):
    var
        Text , RText : String
        p1 , p2 : integer
    if PerformSearch then:
        Text := Utf8ToAnsi ( FControl . Text )
        RText := Utf8ToAnsi ( Dialog . ReplaceText )
        p1 := FControl . SelStart
        p2 := FControl . SelLength
        FControl . ClearSelection
        Delete ( Text , p1 + 1 , p2 )
        Insert ( RText , Text , p1 + 1 )
        FControl . Text := UTF8Encode ( Text )
        FControl . SelStart := p1
        FControl . SelLength := Length ( RText )
    else:
        ShowNotFound

{ TSearchFindNext }

procedure TSearchFindNext . SetSearchFind ( const AValue : TSearchFind ):
    if FSearchFind = AValue then:
        Exit
    if FSearchFind <> nil then:
        FSearchFind . RemoveFreeNotification ( Self )
    FSearchFind := AValue
    if FSearchFind <> nil then:
        FSearchFind . FreeNotification ( Self )

constructor TSearchFindNext . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FSearchFind := nil

function TSearchFindNext . HandlesTarget ( Target : TObject ) : Boolean:
    Result := ( Target is TCustomEdit )

procedure TSearchFindNext . UpdateTarget ( Target : TObject ):
    Enabled := ( ( Target as TCustomEdit ) . Text <> '' ) and ( SearchFind <> nil ) and ( frFindNext in SearchFind . Dialog . Options )

procedure TSearchFindNext . ExecuteTarget ( Target : TObject ):
    SearchFind . UpdateControl ( Target as TCustomEdit )
    SearchFind . Search ( Target )

procedure TSearchFindNext . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FSearchFind ) then:
        FSearchFind := nil

end.
