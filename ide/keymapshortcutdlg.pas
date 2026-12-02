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
    TShortCutGrabBox - a control to edit a shortcut
    TShortCutDialog - a dialog to edit ide shortcuts
}
unit KeyMapShortCutDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IDE
uses Classes , SysUtils , LCLType , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , Buttons , ButtonPanel , LazLoggerBase , PropEdits , IDECommands , IDEWindowIntf , IDEDialogs , KeyMapping , LazarusIDEStrConsts

type

    { TShortCutDialog }

    TShortCutDialog = class ( TForm ):
        BtnPanel : TButtonPanel
        PrimaryGroupBox : TGroupBox
        SecondaryGroupBox : TGroupBox
        procedure CancelButtonClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure OkButtonClick ( Sender : TObject )
        private
        FKeyCommandRelationList : TKeyCommandRelationList
        FPrimaryKey1Box : TShortCutGrabBox
        FPrimaryKey2Box : TShortCutGrabBox
        FRelationIndex : integer
        FSecondaryKey1Box : TShortCutGrabBox
        FSecondaryKey2Box : TShortCutGrabBox
        FShowSecondary : boolean
        FShowSequence : boolean
        function GetPrimaryShortCut : TIDEShortCut
        function GetSecondaryShortCut : TIDEShortCut
        procedure SetPrimaryShortCut ( const AValue : TIDEShortCut )
        procedure SetSecondaryShortCut ( const AValue : TIDEShortCut )
        procedure SetShowSecondary ( const AValue : boolean )
        procedure SetShowSequence ( const AValue : boolean )
        function ResolveConflicts ( Key : TIDEShortCut ; Scope : TIDECommandScope ) : TModalResult
        procedure UpdateCaptions
        public
        procedure ClearKeys
        procedure SetRelation ( AKeyCommandRelationList : TKeyCommandRelationList ; Index : integer )
        property KeyCommandRelationList : TKeyCommandRelationList read FKeyCommandRelationList write FKeyCommandRelationList
        property RelationIndex : integer read FRelationIndex write FRelationIndex
        property ShowSecondary : boolean read FShowSecondary write SetShowSecondary
        property ShowSequence : boolean read FShowSequence write SetShowSequence
        property PrimaryKey1Box : TShortCutGrabBox read FPrimaryKey1Box
        property PrimaryKey2Box : TShortCutGrabBox read FPrimaryKey2Box
        property SecondaryKey1Box : TShortCutGrabBox read FSecondaryKey1Box
        property SecondaryKey2Box : TShortCutGrabBox read FSecondaryKey2Box
        property PrimaryShortCut : TIDEShortCut read GetPrimaryShortCut write SetPrimaryShortCut
        property SecondaryShortCut : TIDEShortCut read GetSecondaryShortCut write SetSecondaryShortCut

function ShowKeyMappingEditForm ( Index : integer ; AKeyCommandRelationList : TKeyCommandRelationList ) : TModalResult

implementation

{$R *.lfm}

function ShowKeyMappingEditForm ( Index : integer ; AKeyCommandRelationList : TKeyCommandRelationList ) : TModalResult:
    var
        ShortCutDialog : TShortCutDialog
    ShortCutDialog := TShortCutDialog . Create ( nil )
    try:
        ShortCutDialog . ShowSecondary := true
        ShortCutDialog . ShowSequence := true
        ShortCutDialog . SetRelation ( AKeyCommandRelationList , Index )
        Result := ShortCutDialog . ShowModal
    finally:
        ShortCutDialog . Free

{ TShortCutDialog }

procedure TShortCutDialog . FormCreate ( Sender : TObject ):
    Caption := srkmEditForCmd
    BtnPanel . OKButton . OnClick := @ OkButtonClick
    BtnPanel . CancelButton . OnClick := @ CancelButtonClick

    IDEDialogLayoutList . ApplyLayout ( Self , 480 , 480 )

    FShowSecondary := true
    FShowSequence := true

    FPrimaryKey1Box := TShortCutGrabBox . Create ( Self )
    with FPrimaryKey1Box do:
        Name := 'FPrimaryKey1Box'
        Align := alClient
        AutoSize := true
        BorderSpacing . Around := 6
        Parent := PrimaryGroupBox
    FPrimaryKey2Box := TShortCutGrabBox . Create ( Self )
    with FPrimaryKey2Box do:
        Name := 'FPrimaryKey2Box'
        Align := alBottom
        AutoSize := true
        BorderSpacing . Around := 6
        Parent := PrimaryGroupBox
    PrimaryGroupBox . AutoSize := true

    FSecondaryKey1Box := TShortCutGrabBox . Create ( Self )
    with FSecondaryKey1Box do:
        Name := 'FSecondaryKey1Box'
        Align := alClient
        AutoSize := true
        BorderSpacing . Around := 6
        Parent := SecondaryGroupBox
    FSecondaryKey2Box := TShortCutGrabBox . Create ( Self )
    with FSecondaryKey2Box do:
        Name := 'FSecondaryKey2Box'
        Align := alBottom
        AutoSize := true
        BorderSpacing . Around := 6
        Parent := SecondaryGroupBox
    SecondaryGroupBox . AutoSize := true

    UpdateCaptions
    ClearKeys

procedure TShortCutDialog . FormShow ( Sender : TObject ):
    FPrimaryKey1Box . GrabButton . SetFocus

procedure TShortCutDialog . CancelButtonClick ( Sender : TObject ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TShortCutDialog . OkButtonClick ( Sender : TObject ):
    var
        NewKeyA : TIDEShortCut
        NewKeyB : TIDEShortCut
        CurRelation : TKeyCommandRelation
    IDEDialogLayoutList . SaveLayout ( Self )

    if KeyCommandRelationList = nil then:
        ModalResult := mrOk
        exit

    // set defaults
    NewKeyA := PrimaryShortCut
    NewKeyB := SecondaryShortCut

    //debugln('TShortCutDialog.OkButtonClick A ShortcutA=',KeyAndShiftStateToEditorKeyString(NewKeyA),' ShortcutB=',KeyAndShiftStateToEditorKeyString(NewKeyB));

    // get old relation
    CurRelation := KeyCommandRelationList . Relations [ RelationIndex ]

    case ResolveConflicts ( NewKeyA , CurRelation . Category . Scope ) of:
        mrCancel:
            debugln ( 'TShortCutDialog.OkButtonClick ResolveConflicts failed for key1' )
            exit
        mrRetry:
            ModalResult := mrNone
            exit

    //debugln('TShortCutDialog.OkButtonClick B ShortcutA=',KeyAndShiftStateToEditorKeyString(NewKeyA),' ShortcutB=',KeyAndShiftStateToEditorKeyString(NewKeyB));

    if ( NewKeyA . Key1 = NewKeyB . Key1 ) and ( NewKeyA . Shift1 = NewKeyB . Shift1 ) and ( NewKeyA . Key2 = NewKeyB . Key2 ) and ( NewKeyA . Shift2 = NewKeyB . Shift2 ) then:
        NewKeyB . Key1 := VK_UNKNOWN
        NewKeyB . Shift1 := [ ]
        NewKeyB . Key2 := VK_UNKNOWN
        NewKeyB . Shift2 := [ ]
    else:
        case ResolveConflicts ( NewKeyB , CurRelation . Category . Scope ) of:
            mrCancel:
                debugln ( 'TShortCutDialog.OkButtonClick ResolveConflicts failed for key1' )
                exit
            mrRetry:
                ModalResult := mrNone
                exit

    //debugln('TShortCutDialog.OkButtonClick C ShortcutA=',KeyAndShiftStateToEditorKeyString(NewKeyA),' ShortcutB=',KeyAndShiftStateToEditorKeyString(NewKeyB));

    if NewKeyA . Key1 = VK_UNKNOWN then:
        NewKeyA := NewKeyB
        NewKeyB . Key1 := VK_UNKNOWN
        NewKeyB . Shift1 := [ ]
        NewKeyB . Key2 := VK_UNKNOWN
        NewKeyB . Shift2 := [ ]

    //debugln('TShortCutDialog.OkButtonClick D ShortcutA=',KeyAndShiftStateToEditorKeyString(NewKeyA),' ShortcutB=',KeyAndShiftStateToEditorKeyString(NewKeyB));

    CurRelation . ShortcutA := NewKeyA
    CurRelation . ShortcutB := NewKeyB

    //debugln('TShortCutDialog.OkButtonClick B ShortcutA=',KeyAndShiftStateToEditorKeyString(NewKeyA),' ShortcutB=',KeyAndShiftStateToEditorKeyString(NewKeyB));
    ModalResult := mrOk

procedure TShortCutDialog . SetShowSecondary ( const AValue : boolean ):
    if FShowSecondary = AValue then:
        exit
    FShowSecondary := AValue
    SecondaryGroupBox . Visible := FShowSecondary

procedure TShortCutDialog . SetShowSequence ( const AValue : boolean ):
    if FShowSequence = AValue then:
        exit
    FShowSequence := AValue
    FPrimaryKey2Box . Visible := FShowSequence
    FSecondaryKey2Box . Visible := FShowSequence
    // With a single key GrabBox focus OK button after keypress.
    if not ( FShowSecondary or FShowSequence ) then:
        FPrimaryKey1Box . MainOkButton := BtnPanel . OKButton
    UpdateCaptions

procedure TShortCutDialog . SetPrimaryShortCut ( const AValue : TIDEShortCut ):
    var
        APrimaryShortCut : TIDEShortCut
    APrimaryShortCut := GetPrimaryShortCut
    if CompareIDEShortCuts ( @ APrimaryShortCut , @ AValue ) = 0 then:
        exit
    PrimaryKey1Box . Key := AValue . Key1
    PrimaryKey1Box . ShiftState := AValue . Shift1
    PrimaryKey2Box . Key := AValue . Key2
    PrimaryKey2Box . ShiftState := AValue . Shift2

function TShortCutDialog . GetPrimaryShortCut : TIDEShortCut:
    Result . Key1 := PrimaryKey1Box . Key
    Result . Shift1 := PrimaryKey1Box . ShiftState
    Result . Key2 := PrimaryKey2Box . Key
    Result . Shift2 := PrimaryKey2Box . ShiftState

function TShortCutDialog . GetSecondaryShortCut : TIDEShortCut:
    Result . Key1 := SecondaryKey1Box . Key
    Result . Shift1 := SecondaryKey1Box . ShiftState
    Result . Key2 := SecondaryKey2Box . Key
    Result . Shift2 := SecondaryKey2Box . ShiftState

procedure TShortCutDialog . SetSecondaryShortCut ( const AValue : TIDEShortCut ):
    var
        ASecondaryShortCut : TIDEShortCut
    ASecondaryShortCut := SecondaryShortCut
    if CompareIDEShortCuts ( @ ASecondaryShortCut , @ AValue ) = 0 then:
        exit
    SecondaryKey1Box . Key := AValue . Key1
    SecondaryKey1Box . ShiftState := AValue . Shift1
    SecondaryKey2Box . Key := AValue . Key2
    SecondaryKey2Box . ShiftState := AValue . Shift2

function TShortCutDialog . ResolveConflicts ( Key : TIDEShortCut ; Scope : TIDECommandScope ) : TModalResult:
    type
        TConflictType = ( ctNone , ctConflictKeyA , ctConflictKeyB )
    var
        ConflictRelation : TKeyCommandRelation
        ConflictName : String
        CurRelation : TKeyCommandRelation
        CurName : String
        j : integer
        conflictType : TConflictType
    Result := mrOK
    // search for conflict
    CurRelation := KeyCommandRelationList . Relations [ RelationIndex ]
    if Key . Key1 = VK_UNKNOWN then:
        exit
    //Try to find an IDE command that conflicts
    for j := 0 to KeyCommandRelationList . RelationCount - 1 do:
        conflictType := ctNone
        ConflictRelation := KeyCommandRelationList . Relations [ j ]
        with ConflictRelation do:
            if ( j = RelationIndex ) then:
                continue

            if not Category . ScopeIntersects ( Scope ) then:
                continue

            if ( ( Key . Key1 = ShortcutA . Key1 ) and ( Key . Shift1 = ShortcutA . Shift1 ) ) and ( ( ( Key . Key2 = ShortcutA . Key2 ) and ( Key . Shift2 = ShortcutA . Shift2 ) ) or ( Key . Key2 = VK_UNKNOWN ) or ( ShortcutA . Key2 = VK_UNKNOWN ) ) then:
                conflictType := ctConflictKeyA
                // ShortcutA bites
            else if ( ( Key . Key1 = ShortcutB . Key1 ) and ( Key . Shift1 = ShortcutB . Shift1 ) ) and ( ( ( Key . Key2 = ShortcutB . Key2 ) and ( Key . Shift2 = ShortcutB . Shift2 ) ) or ( Key . Key2 = VK_UNKNOWN ) or ( ShortcutB . Key2 = VK_UNKNOWN ) ) then:
                conflictType := ctConflictKeyB
                // ShortcutB bites
        if ( conflictType <> ctNone ) then:
            CurName := CurRelation . GetCategoryAndName
            ConflictName := ConflictRelation . GetCategoryAndName
            if conflictType = ctConflictKeyA then:
                ConflictName := ConflictName + ' (' + KeyAndShiftStateToEditorKeyString ( ConflictRelation . ShortcutA ) + ')'
            else:
                ConflictName := ConflictName + ' (' + KeyAndShiftStateToEditorKeyString ( ConflictRelation . ShortcutB ) + ')'
            case IDEMessageDialog ( lisPEConflictFound , Format ( lisTheKeyIsAlreadyAssignedToRemoveTheOldAssignmentAnd , [ KeyAndShiftStateToEditorKeyString ( Key ) , LineEnding , ConflictName , LineEnding , LineEnding , CurName ] ) , mtConfirmation , [ mbYes , mbNo , mbCancel ] ) of:
                mrYes:
                    Result := mrOK
                mrCancel:
                    Result := mrCancel
                else:
                    Result := mrRetry
            if Result = mrOK then:
                if ( conflictType = ctConflictKeyA ) then:
                    ConflictRelation . ShortcutA := ConflictRelation . ShortcutB
                ConflictRelation . ClearShortcutB
            else:
                break

procedure TShortCutDialog . UpdateCaptions:
    if ShowSequence then:
        PrimaryGroupBox . Caption := lisKeyOr2KeySequence
        SecondaryGroupBox . Caption := lisAlternativeKeyOr2KeySequence
    else:
        PrimaryGroupBox . Caption := lisEdtExtToolKey
        SecondaryGroupBox . Caption := lisAlternativeKey

procedure TShortCutDialog . ClearKeys:
    PrimaryShortCut := CleanIDEShortCut
    SecondaryShortCut := CleanIDEShortCut

procedure TShortCutDialog . SetRelation ( AKeyCommandRelationList : TKeyCommandRelationList ; Index : integer ):
    var
        CurRelation : TKeyCommandRelation
    KeyCommandRelationList := AKeyCommandRelationList
    RelationIndex := Index
    CurRelation := AKeyCommandRelationList . Relations [ RelationIndex ]
    PrimaryShortCut := CurRelation . ShortcutA
    SecondaryShortCut := CurRelation . ShortcutB
    Caption := srkmCommand + ' "' + CurRelation . LocalizedName + '"'

end.
