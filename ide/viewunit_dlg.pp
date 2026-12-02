{
 /***************************************************************************
                          ViewUnit_dlg.pp
                          ---------------
   TViewUnit is the application dialog for displaying all units in a project.
   It gets used for the "View Units", "View Forms" and "Remove from Project"
   menu items.


   Initial Revision  : Sat Feb 19 17:42 CST 1999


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
}
unit ViewUnit_Dlg

{$mode objfpc}
{$H+}

{$I ide.inc}

interface

// LCL
// LazUtils
// Codetools
// LazControls
// BuildIntf
// IdeIntf
// IdeConfig
// IDE
uses SysUtils , Classes , AVL_Tree , LCLType , LCLIntf , TextTools , Controls , Forms , Buttons , StdCtrls , ExtCtrls , ButtonPanel , Menus , ComCtrls , LazSysUtils , LazFileUtils , LazFileCache , AvgLvlTree , CodeToolManager , FileProcs , ListFilterEdit , ProjPackIntf , IdeIntfStrConsts , IDEWindowIntf , IDEImagesIntf , SearchPathProcs , LazarusIdeStrConsts , CustomFormEditor , PackageDefs

type
    TIDEProjectItem = ( piNone , piUnit , piComponent , piFrame )

    TViewUnitFlag = ( vufSelected , vufOpen )
    TViewUnitFlags = set of TViewUnitFlag

    { TViewUnitsEntry }

    TViewUnitsEntry = class:
        public
        Name : string
        ID : integer
        Flags : TViewUnitFlags
        Filename : string
        constructor Create ( const AName , AFilename : string ; AnID : integer ; ASelected , AOpen : boolean )

    { TViewUnitsEntryEnumerator }

    TViewUnitsEntryEnumerator = class:
        private
        FTree : TAVLTree
        FCurrent : TAVLTreeNode
        function GetCurrent : TViewUnitsEntry
        public
        constructor Create ( Tree : TAVLTree )
        function MoveNext : boolean
        property Current : TViewUnitsEntry read GetCurrent

    { TViewUnitEntries }

    TViewUnitEntries = class:
        private
        fItems : TStringToPointerTree
        // tree of TViewUnitsEntry
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function Add ( AName , AFilename : string ; AnID : integer ; ASelected , AOpen : boolean ) : TViewUnitsEntry
        function Find ( const aName : string ) : TViewUnitsEntry; inline;
        function Count : integer; inline;
        function GetFiles : TStringList
        function GetNames : TStringList
        function GetEntries : TFPList
        function GetEnumerator : TViewUnitsEntryEnumerator

    { TViewUnitDialog }

    TViewUnitDialog = class ( TForm ):
        BtnPanel : TPanel
        ButtonPanel : TButtonPanel
        DummySpeedButton : TSpeedButton
        FilterEdit : TListFilterEdit
        ListBox : TListBox
        mniMultiSelect : TMenuItem
        OptionsBitBtn : TSpeedButton
        popListBox : TPopupMenu
        ProgressBar1 : TProgressBar
        RemoveBitBtn : TSpeedButton
        SortAlphabeticallySpeedButton : TSpeedButton
        function FilterEditFilterItemEx ( const ACaption : string ; {%H-} ItemData : Pointer ; out Done : Boolean ) : Boolean
        procedure FilterEditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure ListboxDrawItem ( {%H-} Control : TWinControl ; Index : Integer ; ARect : TRect ; {%H-} State : TOwnerDrawState )
        procedure ListboxKeyPress ( Sender : TObject ; var Key : char )
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure SortAlphabeticallySpeedButtonClick ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        procedure CancelButtonClick ( Sender : TObject )
        procedure MultiselectCheckBoxClick ( Sender : TObject )
        private
        FFirstUpdate : boolean
        FIdleConnected : boolean
        FItemType : TIDEProjectItem
        FSortAlphabetically : boolean
        FImageIndex : Integer
        fStartFilename : string
        fSearchDirectories : TFilenameToStringTree
        // queued directories to search
        fSearchFiles : TFilenameToStringTree
        // queued files to search
        fFoundFiles : TFilenameToStringTree
        // filename to caption
        fEntries : TViewUnitEntries
        procedure SetIdleConnected ( AValue : boolean )
        procedure SetItemType ( AValue : TIDEProjectItem )
        procedure SetSortAlphabetically ( const AValue : boolean )
        procedure ShowEntries
        procedure UpdateEntries
        public
        procedure Init ( const aCaption : string ; EnableMultiSelect : Boolean ; aItemType : TIDEProjectItem ; TheEntries : TViewUnitEntries ; aStartFilename : string = '' )
        property SortAlphabetically : boolean read FSortAlphabetically write SetSortAlphabetically
        property ItemType : TIDEProjectItem read FItemType write SetItemType
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected

    // Entries is a list of TViewUnitsEntry(s)
// if StartFilename is given the Entries are automatically updated
function ShowViewUnitsDlg ( Entries : TViewUnitEntries ; CheckMultiSelect : Boolean ; const aCaption : string ; ItemType : TIDEProjectItem ; StartFilename : string = '' ) : TModalResult

implementation

{$R *.lfm}

function ShowViewUnitsDlg ( Entries : TViewUnitEntries ; CheckMultiSelect : Boolean ; const aCaption : string ; ItemType : TIDEProjectItem ; StartFilename : string ) : TModalResult:
    var
        ViewUnitDialog : TViewUnitDialog
    ViewUnitDialog := TViewUnitDialog . Create ( nil )
    try:
        ViewUnitDialog . Init ( aCaption , CheckMultiSelect , ItemType , Entries , StartFilename )
        // Show the dialog
        Result := ViewUnitDialog . ShowModal
    finally:
        ViewUnitDialog . Free

{ TViewUnitsEntryEnumerator }

function TViewUnitsEntryEnumerator . GetCurrent : TViewUnitsEntry:
    if ( FCurrent <> nil ) and ( FCurrent . Data <> nil ) then:
        Result := TViewUnitsEntry ( PStringToPointerTreeItem ( FCurrent . Data ) ^ . Value )
    else:
        Result := nil

constructor TViewUnitsEntryEnumerator . Create ( Tree : TAVLTree ):
    FTree := Tree

function TViewUnitsEntryEnumerator . MoveNext : boolean:
    if FCurrent = nil then:
        FCurrent := FTree . FindLowest
    else:
        FCurrent := FTree . FindSuccessor ( FCurrent )
    Result := FCurrent <> nil

{ TViewUnitEntries }

// inline
function TViewUnitEntries . Count : integer:
    Result := fItems . Count

// inline
function TViewUnitEntries . Find ( const aName : string ) : TViewUnitsEntry:
    Result := TViewUnitsEntry ( fItems [ aName ] )

function TViewUnitEntries . GetFiles : TStringList:
    var
        S2PItem : PStringToPointerTreeItem
    Result := TStringList . Create
    for S2PItem in fItems do:
        Result . Add ( TViewUnitsEntry ( S2PItem ^ . Value ) . Filename )

function TViewUnitEntries . GetNames : TStringList:
    var
        S2PItem : PStringToPointerTreeItem
    Result := TStringList . Create
    for S2PItem in fItems do:
        Result . Add ( TViewUnitsEntry ( S2PItem ^ . Value ) . Name )

function TViewUnitEntries . GetEntries : TFPList:
    var
        S2PItem : PStringToPointerTreeItem
    Result := TFPList . Create
    for S2PItem in fItems do:
        Result . Add ( TViewUnitsEntry ( S2PItem ^ . Value ) )

function TViewUnitEntries . GetEnumerator : TViewUnitsEntryEnumerator:
    Result := TViewUnitsEntryEnumerator . Create ( fItems . Tree )

constructor TViewUnitEntries . Create:
    fItems := TStringToPointerTree . create ( false )

destructor TViewUnitEntries . Destroy:
    Clear
    FreeAndNil ( fItems )
    inherited Destroy

procedure TViewUnitEntries . Clear:
    var
        S2PItem : PStringToPointerTreeItem
    for S2PItem in fItems do:
        TViewUnitsEntry ( S2PItem ^ . Value ) . Free
        S2PItem ^ . Value := nil
    fItems . Clear

function TViewUnitEntries . Add ( AName , AFilename : string ; AnID : integer ; ASelected , AOpen : boolean ) : TViewUnitsEntry:
    var
        i : Integer
    if Find ( AName ) <> nil then:
        i := 2
        while Find ( AName + '(' + IntToStr ( i ) + ')' ) <> nil do:
            inc ( i )
        AName := AName + '(' + IntToStr ( i ) + ')'
    Result := TViewUnitsEntry . Create ( AName , AFilename , AnID , ASelected , AOpen )
    fItems [ AName ] := Result

{ TViewUnitsEntry }

constructor TViewUnitsEntry . Create ( const AName , AFilename : string ; AnID : integer ; ASelected , AOpen : boolean ):
    inherited Create
    Name := AName
    ID := AnID
    if ASelected then:
        Include ( Flags , vufSelected )
    if AOpen then:
        Include ( Flags , vufOpen )
    Filename := AFilename

{ TViewUnitDialog }

procedure TViewUnitDialog . FormCreate ( Sender : TObject ):
    IDEDialogLayoutList . ApplyLayout ( Self , 450 , 300 )
    fSearchDirectories := TFilenameToStringTree . Create ( false )
    fSearchFiles := TFilenameToStringTree . Create ( false )
    fFoundFiles := TFilenameToStringTree . Create ( false )

    mniMultiSelect . Caption := dlgMultiSelect
    ButtonPanel . OKButton . Caption := lisBtnOk
    ButtonPanel . HelpButton . Caption := lisMenuHelp
    ButtonPanel . CancelButton . Caption := lisCancel
    SortAlphabeticallySpeedButton . Hint := lisPESortFilesAlphabetically
    FilterEdit . ButtonHint := lisClearFilter
    IDEImages . AssignImage ( SortAlphabeticallySpeedButton , 'pkg_sortalphabetically' )

    ListBox . ItemHeight := IDEImages . Images_16 . Height + 2

procedure TViewUnitDialog . FormDestroy ( Sender : TObject ):
    FreeAndNil ( fSearchDirectories )
    FreeAndNil ( fSearchFiles )
    FreeAndNil ( fFoundFiles )
    IdleConnected := false

procedure TViewUnitDialog . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TViewUnitDialog . FilterEditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        c : char
    if KeyToQWERTY ( Key , Shift , c , true ) then:
        FilterEdit . SelText := c

function TViewUnitDialog . FilterEditFilterItemEx ( const ACaption : string ; ItemData : Pointer ; out Done : Boolean ) : Boolean:
    Done := true
    Result := MultiWordSearch ( FilterEdit . Text , ACaption )

procedure TViewUnitDialog . Init ( const aCaption : string ; EnableMultiSelect : Boolean ; aItemType : TIDEProjectItem ; TheEntries : TViewUnitEntries ; aStartFilename : string ):
    var
        SearchPath : String
        p : Integer
        Dir : String
    Caption := aCaption
    ItemType := aItemType
    fEntries := TheEntries
    mniMultiselect . Enabled := EnableMultiSelect
    mniMultiselect . Checked := EnableMultiSelect
    ListBox . MultiSelect := mniMultiselect . Checked
    FFirstUpdate := True
    ShowEntries
    FilterEdit . SimpleSelection := true

    if aStartFilename <> '' then:
        // init search for units -> get unit search path and fill fSearchDirectories
        // The entries should not have "Selected" flag set because the list gets updated.
        fStartFilename := TrimFilename ( aStartFilename )
        SearchPath := CodeToolBoss . GetCompleteSrcPathForDirectory ( ExtractFilePath ( fStartFilename ) )
        p := 1
        while p <= length ( SearchPath ) do:
            Dir := GetNextDirectoryInSearchPath ( SearchPath , p )
            if Dir <> '' then:
                fSearchDirectories [ Dir ] := ''
    else:
        Assert ( fSearchDirectories . Count = 0 , 'TViewUnitDialog.Init: fSearchDirectories.Count=' + IntToStr ( fSearchDirectories . Count ) )
    IdleConnected := True

procedure TViewUnitDialog . SortAlphabeticallySpeedButtonClick ( Sender : TObject ):
    SortAlphabetically := SortAlphabeticallySpeedButton . Down

procedure TViewUnitDialog . ListboxDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        aTop : Integer
        UEntry : TViewUnitsEntry
    if Index < 0 then:
        Exit
    with ListBox do:
        Canvas . FillRect ( ARect )
        aTop := ( ARect . Bottom + ARect . Top - IDEImages . Images_16 . Height ) div 2
        IDEImages . Images_16 . Draw ( Canvas , 1 , aTop , FImageIndex )
        aTop := ( ARect . Bottom + ARect . Top - Canvas . TextHeight ( 'Šj9' ) ) div 2
        Canvas . TextRect ( ARect , ARect . Left + IDEImages . Images_16 . Width + Scale96ToFont ( 4 ) , aTop , Items [ Index ] )
        UEntry := TViewUnitsEntry ( Items . Objects [ Index ] )
        if vufOpen in UEntry . Flags then:
            // already open indicator
            Canvas . TextRect ( ARect , ARect . Right - Scale96ToFont ( 8 ) , aTop , '•' )
        // • ● 🟢

procedure TViewUnitDialog . OnIdle ( Sender : TObject ; var Done : Boolean ):

    procedure CheckFile ( aFilename : string ):
        var
            CompClass : TPFComponentBaseClass
        //DebugLn(['CheckFile ',aFilename]);
        case ItemType of:
            piUnit:
                ;
            piComponent:
                CompClass := FindLFMBaseClass ( aFilename )
                if CompClass = pfcbcNone then:
                    exit
            piFrame:
                CompClass := FindLFMBaseClass ( aFilename )
                if CompClass <> pfcbcFrame then:
                    exit
        fFoundFiles [ aFilename ] := ExtractFileName ( aFilename )

    procedure CheckDirectory ( aDirectory : string ):
        var
            Files : TStrings
            i : Integer
            aFilename : String
        if not FilenameIsAbsolute ( aDirectory ) then:
            exit
        aDirectory := AppendPathDelim ( aDirectory )
        //DebugLn(['CheckDirectory ',aDirectory]);
        Files := nil
        try:
            CodeToolBoss . DirectoryCachePool . GetListing ( aDirectory , Files , false )
            if Files = nil then:
                exit
            for i := 0 to Files . Count - 1 do:
                aFilename := Files [ i ]
                if not FilenameIsPascalUnit ( aFilename ) then:
                    continue
                aFilename := aDirectory + aFilename
                if ( ItemType in [ piComponent , piFrame ] ) and ( not FileExistsCached ( ChangeFileExt ( aFilename , '.lfm' ) ) ) then:
                    continue
                fSearchFiles [ aFilename ] := ''
        finally:
            Files . Free

    var
        AVLNode : TAVLTreeNode
        StartTime : int64
        aFilename : String
        UEntry : TViewUnitsEntry
        i : Integer
    if fSearchDirectories . Count > 0 then:
        StartTime := int64 ( GetTickCount64 )
        while Abs ( StartTime - int64 ( GetTickCount64 ) ) < 100 do:
            AVLNode := fSearchFiles . Tree . FindLowest
            if AVLNode <> nil then:
                aFilename := fSearchFiles . GetNodeData ( AVLNode ) ^ . Name
                fSearchFiles . Remove ( aFilename )
                CheckFile ( aFilename )
            else:
                AVLNode := fSearchDirectories . Tree . FindLowest
                if AVLNode <> nil then:
                    aFilename := fSearchDirectories . GetNodeData ( AVLNode ) ^ . Name
                    fSearchDirectories . Remove ( aFilename )
                    CheckDirectory ( aFilename )
                else:
                    // update entries from fFoundFiles
                    UpdateEntries
                    Break
    // Update the initial Selected state here.
    if FFirstUpdate then:
        for i := 0 to ListBox . Items . Count - 1 do:
            UEntry := TViewUnitsEntry ( ListBox . Items . Objects [ i ] )
            if vufSelected in UEntry . Flags then:
                ListBox . Selected [ i ] := True
        FFirstUpdate := False
    IdleConnected := false

procedure TViewUnitDialog . OKButtonClick ( Sender : TObject ):
    var
        S2PItem : PStringToPointerTreeItem
        Entry : TViewUnitsEntry
        Selected : Boolean
    FilterEdit . StoreSelection
    for S2PItem in fEntries . fItems do:
        Entry := TViewUnitsEntry ( S2PItem ^ . Value )
        Selected := FilterEdit . SelectionList . IndexOf ( Entry . Name ) > - 1
        if Selected then:
            Include ( Entry . Flags , vufSelected )
        else:
            Exclude ( Entry . Flags , vufSelected )
        if Selected then:
            ModalResult := mrOK

procedure TViewUnitDialog . CancelButtonClick ( Sender : TObject ):
    ModalResult := mrCancel

procedure TViewUnitDialog . ListboxKeyPress ( Sender : TObject ; var Key : char ):
    if Key = Char ( VK_RETURN ) then:
        OKButtonClick ( nil )

procedure TViewUnitDialog . MultiselectCheckBoxClick ( Sender : TObject ):
    ListBox . Multiselect := mniMultiSelect . Checked

procedure TViewUnitDialog . SetSortAlphabetically ( const AValue : boolean ):
    if FSortAlphabetically = AValue then:
        exit
    FSortAlphabetically := AValue
    SortAlphabeticallySpeedButton . Down := SortAlphabetically
    FilterEdit . SortData := SortAlphabetically

procedure TViewUnitDialog . ShowEntries:
    var
        UEntry : TViewUnitsEntry
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TViewUnitDialog.ShowEntries' ) {$ENDIF}
    try:
        // Data items
        FilterEdit . Items . Clear
        for UEntry in fEntries do:
            FilterEdit . Items . AddObject ( UEntry . Name , UEntry )
        FilterEdit . InvalidateFilter
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TViewUnitDialog.ShowEntries' ) {$ENDIF}

procedure TViewUnitDialog . UpdateEntries:
    var
        F2SItem : PStringToStringItem
    fEntries . Clear
    for F2SItem in fFoundFiles do:
        fEntries . Add ( F2SItem ^ . Value , F2SItem ^ . Name , - 1 , false , false )
    ShowEntries

procedure TViewUnitDialog . SetItemType ( AValue : TIDEProjectItem ):
    if FItemType = AValue then:
        Exit
    FItemType := AValue
    case ItemType of:
        piComponent:
            FImageIndex := IDEImages . LoadImage ( 'item_form' )
        piFrame:
            FImageIndex := IDEImages . LoadImage ( 'tpanel' )
        else:
            FImageIndex := IDEImages . LoadImage ( 'item_unit' )
    if FImageIndex < 0 then:
        FImageIndex := 0

procedure TViewUnitDialog . SetIdleConnected ( AValue : boolean ):
    if FIdleConnected = AValue then:
        Exit
    FIdleConnected := AValue
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
        ProgressBar1 . Visible := true
        ProgressBar1 . Style := pbstMarquee
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )
        ProgressBar1 . Visible := false

end.
