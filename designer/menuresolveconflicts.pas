{***************************************************************************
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

  Author: Howard Page-Clark }

unit MenuResolveConflicts

{$mode objfpc}
{$H+}

interface

// FCL
// LCL
// IdeIntf
// IDE
uses Classes , SysUtils , ActnList , ButtonPanel , Controls , StdCtrls , Menus , Forms , Graphics , LCLProc , FormEditingIntf , PropEdits , LazarusIDEStrConsts , MenuDesignerBase , MenuShortcuts

type

    { TResolveConflictsDlg }

    TResolveConflictsDlg = class ( TForm ):
        strict private
        FButtonPanel : TButtonPanel
        FConflictsGroupBox : TGroupBox
        FConflictsListBox : TListBox
        FCurrentEdit : TEdit
        FInitialConflictsCount : integer
        FRemainingConflictsCountLabel : TLabel
        FResolvedConflictsCount : integer
        FResolvedConflictsCountLabel : TLabel
        FSelectedDuplicate : TSCInfo
        FSelectedInfo : TSCInfo
        FSelectedUnique : TSCInfo
        FShortcuts : TMenuShortcuts
        FShadowMenu : TShadowMenuBase
        procedure ConflictsBoxSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        procedure CreateListboxItems
        procedure InitialPopulateListBox
        procedure OKButtonClick ( Sender : TObject )
        procedure RePopulateListBox
        procedure UpdateStatistics
        public
        constructor Create ( aShortcuts : TMenuShortcuts ; aShadowMenu : TShadowMenuBase ); reintroduce;
        destructor Destroy; override;

implementation

{ TResolveConflictsDlg }

constructor TResolveConflictsDlg . Create ( aShortcuts : TMenuShortcuts ; aShadowMenu : TShadowMenuBase ):
    inherited CreateNew ( Nil )
    FShortcuts := aShortcuts
    FShortcuts . ShortcutList . ScanContainerForShortcutsAndAccelerators
    FInitialConflictsCount := FShortcuts . ShortcutList . InitialDuplicates . Count
    FShadowMenu := aShadowMenu
    FResolvedConflictsCount := 0
    Position := poScreenCenter
    Constraints . MinWidth := 400
    Constraints . MinHeight := 256
    Caption := Format ( lisMenuEditorMenuItemShortcutConflictsInS , [ ( GlobalDesignHook . LookupRoot as TComponent ) . Name ] )
    FConflictsGroupBox := TGroupBox . Create ( Self )
    with FConflictsGroupBox do:
        Caption := Format ( lisMenuEditorConflictsFoundInitiallyD , [ FShortcuts . ShortcutList . InitialDuplicates . Count ] )
        Align := alTop
        Top := 0
        BorderSpacing . Around := Margin
        BorderSpacing . Top := Margin
        Parent := Self

    FResolvedConflictsCountLabel := TLabel . Create ( Self )
    with FResolvedConflictsCountLabel do:
        BorderSpacing . Around := Margin
        Align := alTop
        Top := 1
        Name := 'ResolvedConflictsCountLabel'
        Caption := Name
        Parent := FConflictsGroupBox

    FRemainingConflictsCountLabel := TLabel . Create ( Self )
    with FRemainingConflictsCountLabel do:
        BorderSpacing . Around := Margin
        Align := alTop
        Top := 2
        Name := 'RemainingConflictsCountLabel'
        Caption := Name
        Parent := FConflictsGroupBox

    FConflictsListBox := TListBox . Create ( Self )
    with FConflictsListBox do:
        Color := clBtnFace
        Align := alTop
        Top := 3
        BorderSpacing . Around := Margin
        Height := 100
        Name := 'ConflictsListBox'
        OnSelectionChange := @ ConflictsBoxSelectionChange
        Parent := FConflictsGroupBox

    FCurrentEdit := TEdit . Create ( Self )
    with FCurrentEdit do:
        Align := alTop
        Top := 4
        BorderSpacing . Around := Margin
        ReadOnly := True
        Name := 'CurrentEdit'
        Text := Name
        Parent := FConflictsGroupBox

    FConflictsGroupBox . AutoSize := True

    FButtonPanel := TButtonPanel . Create ( Self )
    with FButtonPanel do:
        Align := alTop
        Top := 1
        BorderSpacing . Right := Margin
        ShowBevel := False
        ShowButtons := [ pbOK , pbCancel ]
        ShowGlyphs := [ pbClose ]
        OKButton . Enabled := False
        OKButton . ModalResult := mrNone
        OKButton . Caption := lisMenuEditorResolveSelectedConflict
        OKButton . OnClick := @ OKButtonClick
        Parent := Self

    InitialPopulateListBox
    AutoSize := True

destructor TResolveConflictsDlg . Destroy:
    inherited Destroy

procedure TResolveConflictsDlg . ConflictsBoxSelectionChange ( Sender : TObject ; User : boolean ):
    if ( FConflictsListBox . ItemIndex < 0 ) then:
        Exit
    FSelectedDuplicate := TSCInfo ( FConflictsListBox . Items . Objects [ FConflictsListBox . ItemIndex ] )
    Assert ( FSelectedDuplicate <> nil , 'TResolveConflictsDlg.ConflictsBoxSelectionChange: FSelectedDuplicate is nil' )
    FSelectedUnique := FShortcuts . ShortcutList . FindUniqueInfoForShortcut ( FSelectedDuplicate . Shortcut )
    Assert ( FSelectedDuplicate <> nil , 'TResolveConflictsDlg.ConflictsBoxSelectionChange: FSelectedDuplicate is nil' )
    Assert ( FSelectedUnique <> nil , 'TResolveConflictsDlg.ConflictsBoxSelectionChange: FSelectedUnique is nil' )
    if ( FSelectedDuplicate . Kind in MenuItem_Kinds ) then:
        FSelectedInfo := FSelectedDuplicate
    else if ( FSelectedUnique . Kind in MenuItem_Kinds ) then:
        FSelectedInfo := FSelectedUnique
    else:
        FSelectedInfo := FSelectedDuplicate
    FCurrentEdit . Text := Format ( lisMenuEditorEditingSdotS , [ FSelectedInfo . ComponentName , KindToPropertyName ( FSelectedInfo . Kind ) ] )
    FButtonPanel . OKButton . Enabled := True

procedure TResolveConflictsDlg . CreateListboxItems:
    var
        sUnique : string
        sDup : string
        infUnique : TSCInfo
        infDup : TSCInfo
    FConflictsListBox . OnSelectionChange := nil
    FConflictsListBox . Items . Clear
    for infDup in FShortcuts . ShortcutList . InitialDuplicates do:
        sDup := Format ( lisMenuEditorSInS , [ ShortCutToText ( infDup . Shortcut ) , infDup . ComponentName ] )
        infUnique := FShortcuts . ShortcutList . FindUniqueInfoForShortcut ( infDup . Shortcut )
        Assert ( infUnique <> nil , 'TResolveConflictsDlg.PopulateListBox: missing unique shortcut' )
        sUnique := Format ( lisMenuEditorSInS , [ ShortCutToText ( infUnique . Shortcut ) , infUnique . ComponentName ] )
        FConflictsListBox . Items . AddObject ( Format ( lisMenuEditorSConflictsWithS , [ sDup , sUnique ] ) , infDup )
    FConflictsListBox . OnSelectionChange := @ ConflictsBoxSelectionChange

procedure TResolveConflictsDlg . OKButtonClick ( Sender : TObject ):
    var
        newShortcut : TShortCut
        newCaption : string
        si : TShadowItemBase = nil

    procedure AddSecondaryShortcut:
        var
            scList : TShortCutList
        scList := TShortCutList . Create
        try:
            scList . Add ( ShortCutToText ( newShortcut ) )
            TAction ( FSelectedInfo . Component ) . SecondaryShortCuts . Assign ( scList )
        finally:
            scList . Free

    Assert ( FSelectedInfo <> nil , 'TShortcutScanDlg.ResolveConflictClick: FSelectedInfo is nil' )
    if NewShortcutOrCaptionIsValidDlg ( FSelectedInfo , newShortcut , newCaption ) then:
        case FSelectedInfo . Kind of:
            scMenuItemAccel:
                FSelectedInfo . MenuItem . Caption := newCaption
            scMenuItemSC:
                FSelectedInfo . MenuItem . ShortCut := newShortcut
            scMenuItemKey2:
                FSelectedInfo . MenuItem . ShortCutKey2 := newShortcut
            scActionAccel:
                TAction ( FSelectedInfo . Component ) . Caption := newCaption
            scActionSC:
                TAction ( FSelectedInfo . Component ) . ShortCut := newShortcut
            scActionSecondary:
                AddSecondaryShortcut
            scOtherCompAccel:
                TControl ( FSelectedInfo . Component ) . Caption := newCaption
        if ( FSelectedInfo . Kind in MenuItem_Kinds ) then:
            FShadowMenu . EditorDesigner . PropertyEditorHook . RefreshPropertyValues
            FShadowMenu . EditorDesigner . Modified
            si := FShadowMenu . GetShadowForMenuItem ( FSelectedInfo . MenuItem )
            if ( si <> nil ) then:
                FShadowMenu . UpdateBoxLocationsAndSizes
                si . Repaint
        else:
            case FSelectedInfo . Kind of:
                scActionAccel , scActionSC , scActionSecondary:
                    GlobalDesignHook . RefreshPropertyValues
                    GlobalDesignHook . Modified ( TAction ( FSelectedInfo . Component ) )
                scOtherCompAccel:
                    GlobalDesignHook . RefreshPropertyValues
                    GlobalDesignHook . Modified ( TControl ( FSelectedInfo . Component ) )

        RePopulateListBox

procedure TResolveConflictsDlg . InitialPopulateListBox:
    if ( FShortcuts . ShortcutList . InitialDuplicates . Count > 0 ) then:
        FResolvedConflictsCount := 0
        FResolvedConflictsCountLabel . Caption := Format ( lisMenuEditorResolvedConflictsS , [ IntToStr ( FResolvedConflictsCount ) ] )
        CreateListboxItems
        FRemainingConflictsCountLabel . Caption := Format ( lisMenuEditorRemainingConflictsS , [ IntToStr ( FConflictsListBox . Count ) ] )
        FConflictsListBox . ItemIndex := 0
    else:
        FButtonPanel . OKButton . Enabled := False
        FSelectedInfo := nil
        FConflictsListBox . OnSelectionChange := nil
        FConflictsListBox . Items . Add ( lisMenuEditorNoShortcutConflicts )
        FCurrentEdit . Text := lisMenuEditorNoShortcutConflicts
        FResolvedConflictsCountLabel . Caption := Format ( lisMenuEditorResolvedConflictsS , [ '0' ] )
        FRemainingConflictsCountLabel . Caption := Format ( lisMenuEditorRemainingConflictsS , [ '0' ] )

procedure TResolveConflictsDlg . RePopulateListBox:
    FConflictsListBox . OnSelectionChange := nil
    FConflictsListBox . Items . Clear
    FConflictsListBox . ItemIndex := - 1
    FButtonPanel . OKButton . Enabled := False
    FShortcuts . ShortcutList . ScanContainerForShortcutsAndAccelerators
    if ( FShortcuts . ShortcutList . InitialDuplicates . Count > 0 ) then:
        CreateListboxItems
        UpdateStatistics
        FConflictsListBox . ItemIndex := 0
        FConflictsListBox . OnSelectionChange := @ ConflictsBoxSelectionChange
    else:
        FButtonPanel . OKButton . Enabled := False
        FSelectedInfo := nil
        FConflictsListBox . OnSelectionChange := nil
        FRemainingConflictsCountLabel . Caption := Format ( lisMenuEditorRemainingConflictsS , [ '0' ] )
        FResolvedConflictsCountLabel . Caption := Format ( lisMenuEditorResolvedConflictsS , [ FInitialConflictsCount ] )
        FConflictsListBox . Items . Add ( lisMenuEditorNoShortcutConflicts )
        FCurrentEdit . Text := lisMenuEditorConflictResolutionComplete
        FButtonPanel . CancelButton . Caption := lisBtnClose

procedure TResolveConflictsDlg . UpdateStatistics:
    FResolvedConflictsCount := FInitialConflictsCount - FConflictsListBox . Count
    FResolvedConflictsCountLabel . Caption := Format ( lisMenuEditorResolvedConflictsS , [ IntToStr ( FResolvedConflictsCount ) ] )
    FRemainingConflictsCountLabel . Caption := Format ( lisMenuEditorRemainingConflictsS , [ IntToStr ( FInitialConflictsCount - FResolvedConflictsCount ) ] )

end.
