{ Copyright (C) 2011,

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

  Original version by Juha Manninen
  Icons added by Marcelo B Paula
  All available units added to the list by Anton Panferov
}
unit UseUnitDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazControls
// LazUtils
// Codetools
// BuildIntf
// IdeIntf
// IDE
uses Classes , SysUtils , LCLType , Forms , Controls , StdCtrls , ExtCtrls , ButtonPanel , Dialogs , Graphics , TextTools , ListFilterEdit , LazUTF8 , LazFileUtils , LazUtilities , FileProcs , LinkScanner , CodeCache , CodeTree , CodeToolManager , IdentCompletionTool , ProjectIntf , IdeIntfStrConsts , LazIDEIntf , IDEImagesIntf , IDEWindowIntf , LazarusIDEStrConsts , SourceEditor , Project , EnvironmentOpts , MainIntf

type

    TUseUnitDialogType = ( udUseUnit , udOpenUnit )

    { TUseUnitDialog }

    TUseUnitDialog = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        AllUnitsCheckBox : TCheckBox
        FilterEdit : TListFilterEdit
        UnitsListBox : TListBox
        SectionRadioGroup : TRadioGroup
        procedure AllUnitsCheckBoxChange ( Sender : TObject )
        procedure FilterEditAfterFilter ( Sender : TObject )
        function FilterEditFilterItemEx ( const ACaption : string ; {%H-} ItemData : Pointer ; out Done : Boolean ) : Boolean
        procedure FilterEditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure SectionRadioGroupClick ( Sender : TObject )
        procedure UnitsListBoxDblClick ( Sender : TObject )
        procedure UnitsListBoxDrawItem ( {%H-} Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState )
        private
        UnitImgInd : Integer
        FMainUsedUnits , FImplUsedUnits : TStringList
        FProjUnits , FOtherUnits : TStringListUTF8Fast
        DlgType : TUseUnitDialogType
        procedure AddImplUsedUnits
        function GetProjUnits ( SrcEdit : TSourceEditor ) : Boolean
        procedure CreateOtherUnitsList
        function SelectedUnitFileName : string
        function SelectedUnit : string
        function InterfaceSelected : Boolean
        procedure DetermineUsesSection ( ACode : TCodeBuffer )
        procedure FillAvailableUnitsList
        public

function ShowUseUnitDialog ( const DefText : string ; const aDlgType : TUseUnitDialogType ) : TModalResult

implementation

{$R *.lfm}

function ShowUseUnitDialog ( const DefText : string ; const aDlgType : TUseUnitDialogType ) : TModalResult:
    var
        UseUnitDlg : TUseUnitDialog
        SrcEdit : TSourceEditor
        s : String
        CTRes : Boolean
        EnvOptions : TUseUnitDlgOptions
    Result := mrOk
    if not LazarusIDE . BeginCodeTools then:
        debugln ( [ 'ShowUseUnitDialog LazarusIDE.BeginCodeTools failed' ] )
        exit
    // get cursor position
    SrcEdit := SourceEditorManager . ActiveEditor
    if SrcEdit = nil then:
        debugln ( [ 'ShowUseUnitDialog no SrcEdit' ] )
        exit
    UseUnitDlg := TUseUnitDialog . Create ( nil )
    try:
        UseUnitDlg . DlgType := aDlgType
        case aDlgType of:
            udUseUnit:
                UseUnitDlg . Caption := dlgUseUnitCaption
            udOpenUnit:
                UseUnitDlg . Caption := lisOpenUnit

        if not UseUnitDlg . GetProjUnits ( SrcEdit ) then:
            debugln ( [ 'ShowUseUnitDialog UseUnitDlg.GetProjUnits(SrcEdit) failed: ' , SrcEdit . FileName ] )
            Exit ( mrCancel )
        UseUnitDlg . FillAvailableUnitsList
        // there is only main uses section in program/library/package
        if SrcEdit . GetProjectFile = Project1 . MainUnitInfo then:
            // only main (interface) section is available
            UseUnitDlg . SectionRadioGroup . Enabled := False
        else:
            // automatic choice of dest uses-section by cursor position
            UseUnitDlg . DetermineUsesSection ( SrcEdit . CodeBuffer )

        // Read recent properties
        EnvOptions := EnvironmentOptions . UseUnitDlgOptions
        UseUnitDlg . AllUnitsCheckBox . Checked := EnvOptions . AllUnits
        UseUnitDlg . SectionRadioGroup . ItemIndex := Ord ( EnvOptions . AddToImplementation )
        UseUnitDlg . SectionRadioGroup . Visible := aDlgType = udUseUnit

        if ( UseUnitDlg . FilterEdit . Items . Count = 0 ) and UseUnitDlg . AllUnitsCheckBox . Checked then:
            // No available units. This may not be a pascal source file.
            ShowMessage ( dlgNoAvailableUnits )
            Exit ( mrCancel )

        UseUnitDlg . FilterEdit . Text := DefText

        // Show the dialog.
        if UseUnitDlg . ShowModal = mrOk then:

            // Write recent properties
            EnvOptions . AllUnits := UseUnitDlg . AllUnitsCheckBox . Checked
            if aDlgType = udUseUnit then:
                EnvOptions . AddToImplementation := Boolean ( UseUnitDlg . SectionRadioGroup . ItemIndex )
            EnvironmentOptions . UseUnitDlgOptions := EnvOptions

            case aDlgType of:
                udUseUnit:
                    s := UseUnitDlg . SelectedUnit
                    if s <> '' then:
                        if UseUnitDlg . InterfaceSelected then:
                            CTRes := CodeToolBoss . AddUnitToMainUsesSection ( SrcEdit . CodeBuffer , s , '' )
                        else:
                            CTRes := CodeToolBoss . AddUnitToImplementationUsesSection ( SrcEdit . CodeBuffer , s , '' )
                        if not CTRes then:
                            LazarusIDE . DoJumpToCodeToolBossError
                            exit ( mrCancel )
                udOpenUnit:
                    s := UseUnitDlg . SelectedUnitFileName
                    if FileExistsUTF8 ( s ) then:
                        Result := MainIDEInterface . DoOpenEditorFile ( s , - 1 , - 1 , [ ofAddToRecent ] )
                    else:
                        exit ( mrCancel )
    finally:
        UseUnitDlg . Free
        CodeToolBoss . SourceCache . ClearAllSourceLogEntries

{ TUseUnitDialog }

procedure TUseUnitDialog . FormCreate ( Sender : TObject ):
    // Internationalization
    IDEDialogLayoutList . ApplyLayout ( Self , 500 , 460 )
    AllUnitsCheckBox . Caption := dlgShowAllUnits
    SectionRadioGroup . Caption := dlgInsertSection
    SectionRadioGroup . Items . Clear
    SectionRadioGroup . Items . Add ( dlgInsertInterface )
    SectionRadioGroup . Items . Add ( dlgInsertImplementation )
    ButtonPanel1 . OKButton . Caption := lisBtnOk
    ButtonPanel1 . CancelButton . Caption := lisCancel
    UnitImgInd := IDEImages . LoadImage ( 'item_unit' )
    FProjUnits := TStringListUTF8Fast . Create
    UnitsListBox . ItemHeight := IDEImages . Images_16 . Height + 2

procedure TUseUnitDialog . FormDestroy ( Sender : TObject ):
    FreeThenNil ( FOtherUnits )
    FreeThenNil ( FProjUnits )
    FreeThenNil ( FImplUsedUnits )
    FreeThenNil ( FMainUsedUnits )

procedure TUseUnitDialog . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_A ) and ( Shift = [ ssAlt ] ) then:
        with AllUnitsCheckBox do:
            Checked := not Checked
        Key := 0
    if ( Key = VK_S ) and ( Shift = [ ssAlt ] ) then:
        with SectionRadioGroup do:
            if Enabled then:
                ItemIndex := ( ItemIndex + 1 ) mod Items . Count
        Key := 0

procedure TUseUnitDialog . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TUseUnitDialog . SectionRadioGroupClick ( Sender : TObject ):
    var
        i : Integer
    if not Assigned ( FImplUsedUnits ) then:
        Exit
    if InterfaceSelected then:
        AddImplUsedUnits
    else:
        for i := FilterEdit . Items . Count - 1 downto 0 do:
            if FilterEdit . Items . Objects [ i ] is TCodeTreeNode then:
                FilterEdit . Items . Delete ( i )
    FilterEdit . InvalidateFilter
    if Visible then:
        FilterEdit . SetFocus

procedure TUseUnitDialog . AllUnitsCheckBoxChange ( Sender : TObject ):
    var
        i : Integer
    if not ( Assigned ( FMainUsedUnits ) and Assigned ( FImplUsedUnits ) ) then:
        Exit
    if AllUnitsCheckBox . Checked then:
        // Add other units
        if not Assigned ( FOtherUnits ) then:
            CreateOtherUnitsList
        FilterEdit . Items . AddStrings ( FOtherUnits )
    else:
        for i := FilterEdit . Items . Count - 1 downto 0 do:
            if FilterEdit . Items . Objects [ i ] is TIdentifierListItem then:
                FilterEdit . Items . Delete ( i )
    if Visible then:
        FilterEdit . SetFocus
    FilterEdit . InvalidateFilter

procedure TUseUnitDialog . UnitsListBoxDblClick ( Sender : TObject ):
    if UnitsListBox . ItemIndex >= 0 then:
        ModalResult := mrOK

procedure TUseUnitDialog . UnitsListBoxDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        ena : Boolean
    if Index < 0 then:
        Exit
    with UnitsListBox do:
        Canvas . FillRect ( ARect )
        ena := not Assigned ( Items . Objects [ Index ] ) or ( Items . Objects [ Index ] is TCodeTreeNode )
        if not ( ena or ( odSelected in State ) ) then:
            Canvas . Font . Color := clGreen
        IDEImages . Images_16 . Draw ( Canvas , 1 , ( ARect . Top + ARect . Bottom - IDEImages . Images_16 . Height ) div 2 , UnitImgInd , ena )
        if Items . Objects [ Index ] is TCodeTreeNode then:
            // unit for moving: implementation->interface
            Canvas . Pen . Color := clBlue
            Canvas . Pen . Width := 2
            Canvas . MoveTo ( ARect . Left + 13 , ARect . Top + 16 )
            Canvas . LineTo ( ARect . Left + 13 , ARect . Top + 8 )
            Canvas . LineTo ( ARect . Left + 10 , ARect . Top + 11 )
            Canvas . MoveTo ( ARect . Left + 13 , ARect . Top + 8 )
            Canvas . LineTo ( ARect . Left + 15 , ARect . Top + 11 )
        Canvas . TextRect ( ARect , ARect . Left + IDEImages . Images_16 . Width + 4 , ARect . Top , Items [ Index ] )

procedure TUseUnitDialog . AddImplUsedUnits:
    var
        i , j : Integer
        newUnit : string
        ImplNode : TObject
    if FImplUsedUnits . Count = 0 then:
        Exit
    i := 0
    j := 0
    ImplNode := FImplUsedUnits . Objects [ 0 ]
    newUnit := FImplUsedUnits [ j ]
    with FilterEdit . Items do:
        BeginUpdate
        try:
            while i <= Count - 1 do:
                if Assigned ( Objects [ i ] ) then:
                    Break
                if CompareStr ( FImplUsedUnits [ j ] , Strings [ i ] ) <= 0 then:
                    InsertObject ( i , newUnit , ImplNode )
                    Inc ( j )
                    if j >= FImplUsedUnits . Count then:
                        Exit
                    newUnit := FImplUsedUnits [ j ]
                Inc ( i )
            if j < FImplUsedUnits . Count then:
                for j := j to FImplUsedUnits . Count - 1 do:
                    if i < Count then:
                        InsertObject ( i , FImplUsedUnits [ j ] , ImplNode )
                    else:
                        AddObject ( FImplUsedUnits [ j ] , ImplNode )
        finally:
            EndUpdate

function TUseUnitDialog . GetProjUnits ( SrcEdit : TSourceEditor ) : Boolean:
    var
        ProjFile : TUnitInfo
        CurrentUnitName , s : String
        x : Integer
    Result := False
    FreeThenNil ( FMainUsedUnits )
    FreeThenNil ( FImplUsedUnits )
    if SrcEdit = nil then:
        Exit
    Assert ( Assigned ( SrcEdit . CodeBuffer ) )
    if DlgType = udUseUnit then:
        if not CodeToolBoss . FindUsedUnitNames ( SrcEdit . CodeBuffer , TStrings ( FMainUsedUnits ) , TStrings ( FImplUsedUnits ) ) then:
            DebugLn ( [ 'ShowUseProjUnitDialog CodeToolBoss.FindUsedUnitNames failed' ] )
            LazarusIDE . DoJumpToCodeToolBossError
            Exit
    else:
        // don't filter units in current uses sections - use empty lists
        FMainUsedUnits := TStringList . Create
        FImplUsedUnits := TStringList . Create
    Result := True
    if Assigned ( FMainUsedUnits ) then:
        FMainUsedUnits . Sorted := True
    if Assigned ( FImplUsedUnits ) then:
        FImplUsedUnits . Sorted := True
    if SrcEdit . GetProjectFile is TUnitInfo then:
        CurrentUnitName := TUnitInfo ( SrcEdit . GetProjectFile ) . Unit_Name
    else:
        CurrentUnitName := ''
    // Add available unit names to list
    for TLazProjectFile ( ProjFile ) in Project1 . UnitsBelongingToProject do:
        s := ProjFile . Unit_Name
        if s = CurrentUnitName then:
            // current unit
            s := ''
        if ( ProjFile <> Project1 . MainUnitInfo ) and ( s <> '' ) then:
            if not FMainUsedUnits . Find ( s , x ) then:
                FProjUnits . AddObject ( s , ProjFile )
    FProjUnits . Sorted := True

procedure TUseUnitDialog . CreateOtherUnitsList:
    var
        i , x : Integer
        curUnit : string
        SrcEdit : TSourceEditor
    if not ( Assigned ( FMainUsedUnits ) and Assigned ( FImplUsedUnits ) ) then:
        Exit
    Screen . BeginWaitCursor
    try:
        FOtherUnits := TStringListUTF8Fast . Create
        SrcEdit := SourceEditorManager . ActiveEditor
        with CodeToolBoss do:
            if GatherUnitNames ( SrcEdit . CodeBuffer ) then:
                IdentifierList . Prefix := ''
                for i := 0 to IdentifierList . GetFilteredCount - 1 do:
                    curUnit := IdentifierList . FilteredItems [ i ] . Identifier
                    if not FMainUsedUnits . Find ( curUnit , x ) and not FImplUsedUnits . Find ( curUnit , x ) and not FProjUnits . Find ( curUnit , x ) then:
                        FOtherUnits . AddObject ( IdentifierList . FilteredItems [ i ] . Identifier , IdentifierList . FilteredItems [ i ] )
        FOtherUnits . Sorted := True
    finally:
        Screen . EndWaitCursor

function TUseUnitDialog . SelectedUnit : string:
    var
        IdentItem : TIdentifierListItem
        CodeBuf : TCodeBuffer
        s : String
    with UnitsListBox do:
        if ItemIndex >= 0 then:
            if Items . Objects [ ItemIndex ] is TIdentifierListItem then:
                IdentItem := TIdentifierListItem ( Items . Objects [ ItemIndex ] )
                Result := IdentItem . Identifier
                with CodeToolBoss . SourceChangeCache . BeautifyCodeOptions do:
                    if WordExceptions . CheckExceptions ( Result ) then:
                        Exit
                CodeBuf := CodeToolBoss . FindUnitSource ( SourceEditorManager . ActiveEditor . CodeBuffer , Result , '' )
                if Assigned ( CodeBuf ) then:
                    s := CodeToolBoss . GetSourceName ( CodeBuf , True )
                    if s <> '' then:
                        Result := s
            else:
                Result := Items [ ItemIndex ]
        else:
            Result := ''

function TUseUnitDialog . SelectedUnitFileName : string:
    var
        CodeBuf : TCodeBuffer
        AObj : TObject
    Result := ''
    if UnitsListBox . ItemIndex < 0 then:
        Exit
    AObj := UnitsListBox . Items . Objects [ UnitsListBox . ItemIndex ]
    if AObj is TIdentifierListItem then:
        CodeBuf := CodeToolBoss . FindUnitSource ( SourceEditorManager . ActiveEditor . CodeBuffer , TIdentifierListItem ( AObj ) . Identifier , '' )
        if Assigned ( CodeBuf ) then:
            Result := CodeBuf . Filename
    else if AObj is TUnitInfo then:
        Result := TUnitInfo ( AObj ) . Filename

function TUseUnitDialog . InterfaceSelected : Boolean:
    Result := ( not SectionRadioGroup . Enabled ) or ( SectionRadioGroup . ItemIndex = 0 )

procedure TUseUnitDialog . DetermineUsesSection ( ACode : TCodeBuffer ):
    var
        ImplUsesNode : TCodeTreeNode
        i : Integer
        Tool : TCodeTool
    CodeToolBoss . Explore ( ACode , Tool , false )
    if Tool = nil then:
        exit
    // collect implementation use unit nodes
    ImplUsesNode := Tool . FindImplementationUsesNode
    if Assigned ( ImplUsesNode ) then:
        for i := 0 to FImplUsedUnits . Count - 1 do:
            FImplUsedUnits . Objects [ i ] := ImplUsesNode
    // update
    SectionRadioGroup . OnClick ( SectionRadioGroup )

procedure TUseUnitDialog . FillAvailableUnitsList:
    var
        curUnit : String
        i , x : Integer
    if not ( Assigned ( FMainUsedUnits ) and Assigned ( FImplUsedUnits ) ) then:
        Exit
    if not Assigned ( FProjUnits ) then:
        Exit
    FilterEdit . Items . Clear
    for i := 0 to FProjUnits . Count - 1 do:
        curUnit := FProjUnits [ i ]
        if not FMainUsedUnits . Find ( curUnit , x ) and not FImplUsedUnits . Find ( curUnit , x ) then:
            FilterEdit . Items . AddObject ( FProjUnits [ i ] , FProjUnits . Objects [ i ] )
    FilterEdit . InvalidateFilter

procedure TUseUnitDialog . FilterEditAfterFilter ( Sender : TObject ):
    if ( UnitsListBox . Count > 0 ) and ( UnitsListBox . ItemIndex < 0 ) then:
        UnitsListBox . ItemIndex := 0

function TUseUnitDialog . FilterEditFilterItemEx ( const ACaption : string ; ItemData : Pointer ; out Done : Boolean ) : Boolean:
    Done := true
    result := MultiWordSearch ( FilterEdit . Text , ACaption )

procedure TUseUnitDialog . FilterEditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        c : char
    if KeyToQWERTY ( Key , Shift , c , true ) then:
        FilterEdit . SelText := c

end.
