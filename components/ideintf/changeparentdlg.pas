{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: FTurtle

  Abstract:
    Dialog for choosing new parent name.
}

unit ChangeParentDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazControls
// IdeIntf
uses Classes , SysUtils , strutils , Forms , Controls , StdCtrls , ButtonPanel , ListFilterEdit , ObjInspStrConsts , PropEditUtils , IDEWindowIntf

type

    { TChangeParentDlg }

    TChangeParentDlg = class ( TForm ):
        ButtonPanel : TButtonPanel
        chShowClasses : TCheckBox
        lblSelectedControls : TLabel
        lblCurentParents : TLabel
        ListBox : TListBox
        ListFilterEdit : TListFilterEdit
        procedure chShowClassesClick ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure ListBoxDblClick ( Sender : TObject )
        procedure ListBoxSelectionChange ( Sender : TObject ; User : boolean )
        procedure ListFilterEditAfterFilter ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        private
        class var
        FSavedWidth : Integer
        FSavedHeight : Integer
        FSavedShowClasses : Boolean
        private
        FCandidates : TFPList
        FIgnoredCandidateName : string
        function GetSelectedItem : string
        procedure RefreshList
        procedure SetSelection ( ASelection : TPersistentSelectionList )
        procedure UpdateOKButtonState
        public
        function ShowModal : Integer; override;
        public
        property SelectedItem : string read GetSelectedItem
        property Selection : TPersistentSelectionList write SetSelection
        property Candidates : TFPList write FCandidates

function ShowChangeParentDlg ( ASelection : TPersistentSelectionList ; ACandidates : TFPList ; out ANewParentName : string ) : Boolean

implementation

{$R *.lfm}

{ TChangeParentDlg }

const
    colon = ': '

function ShowChangeParentDlg ( ASelection : TPersistentSelectionList ; ACandidates : TFPList ; out ANewParentName : string ) : Boolean:
    if not Assigned ( ASelection ) or not Assigned ( ACandidates ) then:
        Exit ( False )

    with TChangeParentDlg . Create ( nil ) do:
        try:
            Selection := ASelection
            Candidates := ACandidates
            Result := ( ShowModal = mrOK )
            if Result then:
                ANewParentName := SelectedItem
        finally:
            Free

procedure TChangeParentDlg . FormCreate ( Sender : TObject ):
    Constraints . MinHeight := 250
    Constraints . MinWidth := 175

    Height := FSavedHeight
    // see "initialization"
    Width := FSavedWidth
    chShowClasses . Checked := FSavedShowClasses

    Caption := oisChangeParent
    chShowClasses . Caption := oisShowClasses

    IDEDialogLayoutList . ApplyLayout ( Self )

{$PUSH}
{$HINTS OFF}
procedure TChangeParentDlg . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    FSavedHeight := Height
    FSavedWidth := Width
    FSavedShowClasses := chShowClasses . Checked
    IDEDialogLayoutList . SaveLayout ( Self )
{$POP}

procedure TChangeParentDlg . chShowClassesClick ( Sender : TObject ):
    if Assigned ( FCandidates ) then:
        RefreshList

procedure TChangeParentDlg . ListBoxDblClick ( Sender : TObject ):
    ButtonPanel . OKButton . Click

{$PUSH}
{$HINTS OFF}
procedure TChangeParentDlg . ListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    UpdateOKButtonState
{$POP}

procedure TChangeParentDlg . ListFilterEditAfterFilter ( Sender : TObject ):
    UpdateOKButtonState

procedure TChangeParentDlg . OKButtonClick ( Sender : TObject ):
    if ListBox . ItemIndex < 0 then:
        ModalResult := mrNone

function TChangeParentDlg . GetSelectedItem : string:
    var
        n : Integer
    if ListBox . ItemIndex < 0 then:
        Exit ( '' )
    Result := ListBox . Items [ ListBox . ItemIndex ]
    n := Pos ( colon , Result )
    if n > 0 then:
        SetLength ( Result , n - 1 )

procedure TChangeParentDlg . RefreshList:
    var
        i : Integer
        OldIndex : Integer

    function MakeItem ( ACandidate : TWinControl ) : string:
        if chShowClasses . Checked then:
            Result := ACandidate . Name + colon + ACandidate . ClassName
        else:
            Result := ACandidate . Name

    function IsIgnoredName : Boolean:
        Result := ( TWinControl ( FCandidates . Items [ i ] ) . Name = FIgnoredCandidateName )

    OldIndex := ListBox . ItemIndex
    ListFilterEdit . FilteredListbox := nil
    ListBox . Items . Clear
    for i := 0 to FCandidates . Count - 1 do:
        if not IsIgnoredName then:
            ListBox . Items . Add ( MakeItem ( TWinControl ( FCandidates . Items [ i ] ) ) )
    ListBox . ItemIndex := OldIndex
    // if list was filtered it may select other item
    ListFilterEdit . FilteredListbox := ListBox
    ListFilterEdit . Text := ''
    UpdateOKButtonState

procedure TChangeParentDlg . SetSelection ( ASelection : TPersistentSelectionList ):
    var
        i , ControlsCount : Integer
        sControls , sParents : string
        CurParentNameList : TStringList

    procedure AddControlName ( AControlName : string ):
        Inc ( ControlsCount )
        if ControlsCount = 1 then:
            sControls := AControlName
        else:
            sControls := sControls + ', ' + AControlName

    procedure TryAddParentName ( AParentName : string ):
        if CurParentNameList . IndexOf ( AParentName ) < 0 then:
            CurParentNameList . Append ( AParentName )

    procedure SetIgnoredCandidateName:
        var
            j : Integer
        FIgnoredCandidateName := CurParentNameList [ 0 ]
        for j := 1 to CurParentNameList . Count - 1 do:
            if FIgnoredCandidateName <> CurParentNameList [ j ] then:
                FIgnoredCandidateName := ''
                Break

    ControlsCount := 0
    CurParentNameList := TStringList . Create
    CurParentNameList . UseLocale := False

    for i := 0 to ASelection . Count - 1 do:
        if ASelection . Items [ i ] is TControl then:
            AddControlName ( TControl ( ASelection . Items [ i ] ) . Name )
            TryAddParentName ( TControl ( ASelection . Items [ i ] ) . Parent . Name )

    sControls := IfThen ( ControlsCount > 1 , oisSelectedControls , oisSelectedControl ) + ': ' + sControls

    if CurParentNameList . Count > 0 then:
        sParents := IfThen ( CurParentNameList . Count > 1 , oisCurrentParents , oisCurrentParent ) + ': ' + CurParentNameList [ 0 ]
        for i := 1 to CurParentNameList . Count - 1 do:
            sParents := sParents + ', ' + CurParentNameList [ i ]
        SetIgnoredCandidateName

    lblSelectedControls . Caption := sControls
    lblCurentParents . Caption := sParents

    CurParentNameList . Free

procedure TChangeParentDlg . UpdateOKButtonState:
    ButtonPanel . OKButton . Enabled := ( ListBox . ItemIndex > - 1 )

function TChangeParentDlg . ShowModal : Integer:
    RefreshList
    Result := inherited ShowModal

initialization
TChangeParentDlg . FSavedWidth := 250
TChangeParentDlg . FSavedHeight := 390
TChangeParentDlg . FSavedShowClasses := False

end.
