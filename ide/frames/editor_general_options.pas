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
}
unit editor_general_options

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// LazControls
// SynEdit
// IdeIntf
// IDE
uses Classes , SysUtils , math , LCLType , StdCtrls , Controls , Graphics , ImgList , LazStringUtils , DividerBevel , SynEdit , SynHighlighterPas , SynPluginMultiCaret , SynEditTypes , IDEOptionsIntf , IDEOptEditorIntf , IDEIntfUtils , SrcEditorIntf , EditorOptions , LazarusIDEStrConsts , SourceMarks

type
    TPreviewEditor = TSynEdit
    { TEditorGeneralOptionsFrame }

    TEditorGeneralOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        CaretScrollGroupDivider : TDividerBevel
        CaretMoveClearsSelectionCheckBox : TCheckBox
        rbExtraHScrollNone : TRadioButton
        rbExtraHScrollPage : TRadioButton
        rbExtraHScrollFixed : TRadioButton
        SelectAllNoScrollCheckBox : TCheckBox
        PersistentCursorNoBlinkCheckBox : TCheckBox
        chkMultiCaretColumnMode : TCheckBox
        chkMultiCaretMode : TCheckBox
        chkMultiCaretDelSkipCr : TCheckBox
        MultiCaretGroupDivider : TDividerBevel
        MultiCaretOnColumnSelection : TCheckBox
        CursorSkipsTabCheckBox : TCheckBox
        CaretGroupDivider : TDividerBevel
        BlockGroupDivider : TDividerBevel
        ScrollGroupDivider : TDividerBevel
        UndoGroupDivider : TDividerBevel
        EndKeyJumpsToNearestStartCheckBox : TCheckBox
        KeepCursorXCheckBox : TCheckBox
        CenterLabel : TLabel
        OverwriteBlockCheckBox : TCheckBox
        PersistentCursorCheckBox : TCheckBox
        AlwaysVisibleCursorCheckBox : TCheckBox
        CursorSkipsSelectionCheckBox : TCheckBox
        HomeKeyJumpsToNearestStartCheckBox : TCheckBox
        PersistentBlockCheckBox : TCheckBox
        HalfPageScrollCheckBox : TCheckBox
        ScrollPastEndFileCheckBox : TCheckBox
        CaretPastEndLineCheckBox : TCheckBox
        ScrollByOneLessCheckBox : TCheckBox
        UndoAfterSaveCheckBox : TCheckBox
        GroupUndoCheckBox : TCheckBox
        UndoLimitComboBox : TComboBox
        UndoLimitLabel : TLabel
        chkScrollHint : TCheckBox
        procedure AlwaysVisibleCursorCheckBoxChange ( Sender : TObject )
        procedure CaretMoveClearsSelectionCheckBoxChange ( Sender : TObject )
        procedure CursorSkipsSelectionCheckBoxChange ( Sender : TObject )
        procedure CursorSkipsTabCheckBoxChange ( Sender : TObject )
        procedure EndKeyJumpsToNearestStartCheckBoxChange ( Sender : TObject )
        procedure GroupUndoCheckBoxChange ( Sender : TObject )
        procedure HalfPageScrollCheckBoxChange ( Sender : TObject )
        procedure HomeKeyJumpsToNearestStartCheckBoxChange ( Sender : TObject )
        procedure KeepCursorXCheckBoxChange ( Sender : TObject )
        procedure OverwriteBlockCheckBoxChange ( Sender : TObject )
        procedure PersistentBlockCheckBoxChange ( Sender : TObject )
        procedure PersistentCursorCheckBoxChange ( Sender : TObject )
        procedure PersistentCursorNoBlinkCheckBoxChange ( Sender : TObject )
        procedure ScrollByOneLessCheckBoxChange ( Sender : TObject )
        procedure ScrollPastEndFileCheckBoxChange ( Sender : TObject )
        procedure CaretPastEndLineCheckBoxChange ( Sender : TObject )
        private
        FDialog : TAbstractOptionsEditorDialog
        FPasExtendedKeywordsMode : Boolean
        FPasStringKeywordMode : TSynPasStringMode
        function DefaultBookmarkImages : TCustomImageList
        procedure SetExtendedKeywordsMode ( const AValue : Boolean )
        procedure SetStringKeywordMode ( const AValue : TSynPasStringMode )
        protected
        procedure CreateHandle; override;
        public
        PreviewEdits : array of TPreviewEditor
        procedure AddPreviewEdit ( AEditor : TPreviewEditor )
        procedure SetPreviewOption ( AValue : Boolean ; AnOption : TSynEditorOption ); overload;
        procedure SetPreviewOption ( AValue : Boolean ; AnOption : TSynEditorOption2 ); overload;
        procedure UpdatePreviewEdits

        constructor Create ( AOwner : TComponent ); override;
        function GetTitle : String; override;
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        // current previewmode
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        property PasExtendedKeywordsMode : Boolean read FPasExtendedKeywordsMode write SetExtendedKeywordsMode default False
        property PasStringKeywordMode : TSynPasStringMode read FPasStringKeywordMode write SetStringKeywordMode default spsmDefault

implementation
uses editor_markup_options , editor_pascal_options , editor_sql_options

{$R *.lfm}

{ TEditorGeneralOptionsFrame }

function TEditorGeneralOptionsFrame . GetTitle : String:
    Result := lisGeneral

procedure TEditorGeneralOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    FDialog := ADialog

    // undo
    UndoGroupDivider . Caption := dlgUndoGroupOptions
    UndoAfterSaveCheckBox . Caption := dlgUndoAfterSave
    GroupUndoCheckBox . Caption := dlgGroupUndo
    UndoLimitLabel . Caption := dlgUndoLimit

    // scroll
    ScrollGroupDivider . Caption := dlgScrollGroupOptions
    HalfPageScrollCheckBox . Caption := dlgHalfPageScroll
    ScrollByOneLessCheckBox . Caption := dlgScrollByOneLess
    ScrollPastEndFileCheckBox . Caption := dlgScrollPastEndFile
    chkScrollHint . Caption := dlgScrollHint

    // caret past eol
    CaretScrollGroupDivider . Caption := dlgCaretScrollGroupOptions
    CaretPastEndLineCheckBox . Caption := dlgScrollPastEndLine
    rbExtraHScrollNone . Caption := dlgScrollBarPastEOLNone
    rbExtraHScrollPage . Caption := dlgScrollBarPastEOLPage
    rbExtraHScrollFixed . Caption := dlgScrollBarPastEOLFixed

    // caret + key navigation
    CaretGroupDivider . Caption := dlgCaretGroupOptions
    KeepCursorXCheckBox . Caption := dlgKeepCursorX
    PersistentCursorCheckBox . Caption := dlgPersistentCursor
    PersistentCursorNoBlinkCheckBox . Caption := dlgPersistentCursorNoBlink
    AlwaysVisibleCursorCheckBox . Caption := dlgAlwaysVisibleCursor
    CursorSkipsSelectionCheckBox . Caption := dlgCursorSkipsSelection
    CaretMoveClearsSelectionCheckBox . Caption := dlgCursorMoveClearsSelection
    //dlgCursorMoveClearsSelection
    CursorSkipsTabCheckBox . Caption := dlgCursorSkipsTab
    HomeKeyJumpsToNearestStartCheckBox . Caption := dlgHomeKeyJumpsToNearestStart
    EndKeyJumpsToNearestStartCheckBox . Caption := dlgEndKeyJumpsToNearestStart
    SelectAllNoScrollCheckBox . Caption := dlgSelectAllNoScroll

    // multi caret
    MultiCaretGroupDivider . Caption := dlgMultiCaretGroupOptions
    MultiCaretOnColumnSelection . Caption := dlgMultiCaretOnColumnSelection
    chkMultiCaretColumnMode . Caption := dlgMultiCaretColumnMode
    chkMultiCaretMode . Caption := dlgMultiCaretMode
    chkMultiCaretDelSkipCr . Caption := dlgMultiCaretDelSkipCr

    // Block
    BlockGroupDivider . Caption := dlgBlockGroupOptions
    PersistentBlockCheckBox . Caption := dlgPersistentBlock
    OverwriteBlockCheckBox . Caption := dlgOverwriteBlock

procedure TEditorGeneralOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        i : integer
    with AOptions as TEditorOptions do:
        // undo
        UndoAfterSaveCheckBox . Checked := UndoAfterSave
        GroupUndoCheckBox . Checked := eoGroupUndo in SynEditOptions
        SetComboBoxText ( UndoLimitComboBox , IntToStr ( UndoLimit ) , cstCaseInsensitive )

        // scroll
        HalfPageScrollCheckBox . Checked := eoHalfPageScroll in SynEditOptions
        ScrollByOneLessCheckBox . Checked := eoScrollByOneLess in SynEditOptions
        ScrollPastEndFileCheckBox . Checked := eoScrollPastEoF in SynEditOptions
        chkScrollHint . Checked := eoShowScrollHint in SynEditOptions

        // caret past eol
        CaretPastEndLineCheckBox . Checked := eoScrollPastEoL in SynEditOptions
        rbExtraHScrollNone . Enabled := CaretPastEndLineCheckBox . Checked
        rbExtraHScrollPage . Enabled := CaretPastEndLineCheckBox . Checked
        rbExtraHScrollFixed . Enabled := CaretPastEndLineCheckBox . Checked
        rbExtraHScrollNone . Checked := ScrollPastEolMode = optScrollNone
        rbExtraHScrollPage . Checked := ScrollPastEolMode = optScrollPage
        rbExtraHScrollFixed . Checked := ScrollPastEolMode = optScrollFixed

        // cursor
        KeepCursorXCheckBox . Checked := eoKeepCaretX in SynEditOptions
        PersistentCursorCheckBox . Checked := eoPersistentCaret in SynEditOptions
        PersistentCursorNoBlinkCheckBox . Checked := eoPersistentCaretStopBlink in SynEditOptions2
        AlwaysVisibleCursorCheckBox . Checked := eoAlwaysVisibleCaret in SynEditOptions2
        CursorSkipsSelectionCheckBox . Checked := eoCaretSkipsSelection in SynEditOptions2
        CaretMoveClearsSelectionCheckBox . Checked := eoCaretMoveEndsSelection in SynEditOptions2
        CursorSkipsTabCheckBox . Checked := eoCaretSkipTab in SynEditOptions2
        HomeKeyJumpsToNearestStartCheckBox . Checked := eoEnhanceHomeKey in SynEditOptions
        EndKeyJumpsToNearestStartCheckBox . Checked := eoEnhanceEndKey in SynEditOptions2
        MultiCaretOnColumnSelection . Checked := MultiCaretOnColumnSelect
        chkMultiCaretColumnMode . Checked := MultiCaretDefaultColumnSelectMode = mcmMoveAllCarets
        chkMultiCaretMode . Checked := MultiCaretDefaultMode = mcmMoveAllCarets
        chkMultiCaretDelSkipCr . Checked := MultiCaretDeleteSkipLineBreak
        SelectAllNoScrollCheckBox . Checked := eoNoScrollOnSelectRange in SynEditOptions2

        // block
        PersistentBlockCheckBox . Checked := eoPersistentBlock in SynEditOptions2
        OverwriteBlockCheckBox . Checked := eoOverwriteBlock in SynEditOptions2

        for i := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
            if PreviewEdits [ i ] <> nil then:
                GetSynEditPreviewSettings ( PreviewEdits [ i ] )

procedure TEditorGeneralOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):

    procedure UpdateOptionFromBool ( AValue : Boolean ; AnOption : TSynEditorOption ); overload:
        if AValue then:
            TEditorOptions ( AOptions ) . SynEditOptions := TEditorOptions ( AOptions ) . SynEditOptions + [ AnOption ]
        else:
            TEditorOptions ( AOptions ) . SynEditOptions := TEditorOptions ( AOptions ) . SynEditOptions - [ AnOption ]

    procedure UpdateOptionFromBool ( AValue : Boolean ; AnOption : TSynEditorOption2 ); overload:
        if AValue then:
            TEditorOptions ( AOptions ) . SynEditOptions2 := TEditorOptions ( AOptions ) . SynEditOptions2 + [ AnOption ]
        else:
            TEditorOptions ( AOptions ) . SynEditOptions2 := TEditorOptions ( AOptions ) . SynEditOptions2 - [ AnOption ]

    var
        i : integer
    with AOptions as TEditorOptions do:
        // undo
        UndoAfterSave := UndoAfterSaveCheckBox . Checked
        UpdateOptionFromBool ( GroupUndoCheckBox . Checked , eoGroupUndo )
        i := StrToIntDef ( UndoLimitComboBox . Text , 32767 )
        if i < 1 then:
            i := 1
        if i > 32767 then:
            i := 32767
        UndoLimit := i

        // scroll
        UpdateOptionFromBool ( HalfPageScrollCheckBox . Checked , eoHalfPageScroll )
        UpdateOptionFromBool ( ScrollByOneLessCheckBox . Checked , eoScrollByOneLess )
        UpdateOptionFromBool ( ScrollPastEndFileCheckBox . Checked , eoScrollPastEoF )
        UpdateOptionFromBool ( chkScrollHint . Checked , eoShowScrollHint )

        // caret past eol
        UpdateOptionFromBool ( CaretPastEndLineCheckBox . Checked , eoScrollPastEoL )
        if rbExtraHScrollNone . Checked then:
            ScrollPastEolMode := optScrollNone
        if rbExtraHScrollPage . Checked then:
            ScrollPastEolMode := optScrollPage
        if rbExtraHScrollFixed . Checked then:
            ScrollPastEolMode := optScrollFixed

        // cursor
        UpdateOptionFromBool ( KeepCursorXCheckBox . Checked , eoKeepCaretX )
        UpdateOptionFromBool ( PersistentCursorCheckBox . Checked , eoPersistentCaret )
        UpdateOptionFromBool ( PersistentCursorNoBlinkCheckBox . Checked , eoPersistentCaretStopBlink )
        UpdateOptionFromBool ( AlwaysVisibleCursorCheckBox . Checked , eoAlwaysVisibleCaret )
        UpdateOptionFromBool ( CursorSkipsSelectionCheckBox . Checked , eoCaretSkipsSelection )
        UpdateOptionFromBool ( CaretMoveClearsSelectionCheckBox . Checked , eoCaretMoveEndsSelection )
        UpdateOptionFromBool ( CursorSkipsTabCheckBox . Checked , eoCaretSkipTab )
        UpdateOptionFromBool ( HomeKeyJumpsToNearestStartCheckBox . Checked , eoEnhanceHomeKey )
        UpdateOptionFromBool ( EndKeyJumpsToNearestStartCheckBox . Checked , eoEnhanceEndKey )
        MultiCaretOnColumnSelect := MultiCaretOnColumnSelection . Checked
        if chkMultiCaretColumnMode . Checked then:
            MultiCaretDefaultColumnSelectMode := mcmMoveAllCarets
        else:
            MultiCaretDefaultColumnSelectMode := mcmCancelOnCaretMove
        if chkMultiCaretMode . Checked then:
            MultiCaretDefaultMode := mcmMoveAllCarets
        else:
            MultiCaretDefaultMode := mcmCancelOnCaretMove
        MultiCaretDeleteSkipLineBreak := chkMultiCaretDelSkipCr . Checked
        UpdateOptionFromBool ( SelectAllNoScrollCheckBox . Checked , eoNoScrollOnSelectRange )

        // block
        UpdateOptionFromBool ( PersistentBlockCheckBox . Checked , eoPersistentBlock )
        UpdateOptionFromBool ( OverwriteBlockCheckBox . Checked , eoOverwriteBlock )

class function TEditorGeneralOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEditorOptions

procedure TEditorGeneralOptionsFrame . SetPreviewOption ( AValue : Boolean ; AnOption : TSynEditorOption ):
    var
        a : Integer
    for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
        if PreviewEdits [ a ] <> nil then:
            if AValue then:
                PreviewEdits [ a ] . Options := PreviewEdits [ a ] . Options + [ AnOption ]
            else:
                PreviewEdits [ a ] . Options := PreviewEdits [ a ] . Options - [ AnOption ]

procedure TEditorGeneralOptionsFrame . SetPreviewOption ( AValue : Boolean ; AnOption : TSynEditorOption2 ):
    var
        a : Integer
    for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
        if PreviewEdits [ a ] <> nil then:
            if AValue then:
                PreviewEdits [ a ] . Options2 := PreviewEdits [ a ] . Options2 + [ AnOption ]
            else:
                PreviewEdits [ a ] . Options2 := PreviewEdits [ a ] . Options2 - [ AnOption ]

procedure TEditorGeneralOptionsFrame . UpdatePreviewEdits:
    var
        a : Integer
        MrkUpFrm : TEditorMarkupOptionsFrame
        PasOptFrm : TEditorPascalOptionsFrame
        SqlOptFrm : TEditorSqlOptionsFrame
    for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
        if PreviewEdits [ a ] . Highlighter is TSynPasSyn then:
            TSynPasSyn ( PreviewEdits [ a ] . Highlighter ) . ExtendedKeywordsMode := PasExtendedKeywordsMode
            TSynPasSyn ( PreviewEdits [ a ] . Highlighter ) . StringKeywordMode := PasStringKeywordMode

    MrkUpFrm := TEditorMarkupOptionsFrame ( FDialog . FindEditor ( TEditorMarkupOptionsFrame ) )
    if MrkUpFrm <> nil then:
        MrkUpFrm . UpdatePreviews
    PasOptFrm := TEditorPascalOptionsFrame ( FDialog . FindEditor ( TEditorPascalOptionsFrame ) )
    if PasOptFrm <> nil then:
        PasOptFrm . UpdatePreviews
    SqlOptFrm := TEditorSqlOptionsFrame ( FDialog . FindEditor ( TEditorSqlOptionsFrame ) )
    if SqlOptFrm <> nil then:
        SqlOptFrm . UpdatePreviews

procedure TEditorGeneralOptionsFrame . AlwaysVisibleCursorCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( AlwaysVisibleCursorCheckBox . Checked , eoAlwaysVisibleCaret )

procedure TEditorGeneralOptionsFrame . CaretMoveClearsSelectionCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( CaretMoveClearsSelectionCheckBox . Checked , eoCaretMoveEndsSelection )

procedure TEditorGeneralOptionsFrame . CursorSkipsSelectionCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( CursorSkipsSelectionCheckBox . Checked , eoCaretSkipsSelection )

procedure TEditorGeneralOptionsFrame . CursorSkipsTabCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( CursorSkipsTabCheckBox . Checked , eoCaretSkipTab )

procedure TEditorGeneralOptionsFrame . EndKeyJumpsToNearestStartCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( EndKeyJumpsToNearestStartCheckBox . Checked , eoEnhanceEndKey )

procedure TEditorGeneralOptionsFrame . GroupUndoCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( GroupUndoCheckBox . Checked , eoGroupUndo )

procedure TEditorGeneralOptionsFrame . HalfPageScrollCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( HalfPageScrollCheckBox . Checked , eoHalfPageScroll )

procedure TEditorGeneralOptionsFrame . HomeKeyJumpsToNearestStartCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( HomeKeyJumpsToNearestStartCheckBox . Checked , eoEnhanceHomeKey )

procedure TEditorGeneralOptionsFrame . KeepCursorXCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( KeepCursorXCheckBox . Checked , eoKeepCaretX )

procedure TEditorGeneralOptionsFrame . OverwriteBlockCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( KeepCursorXCheckBox . Checked , eoOverwriteBlock )

procedure TEditorGeneralOptionsFrame . PersistentBlockCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( PersistentBlockCheckBox . Checked , eoPersistentBlock )

procedure TEditorGeneralOptionsFrame . PersistentCursorCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( PersistentCursorCheckBox . Checked , eoPersistentCaret )

procedure TEditorGeneralOptionsFrame . PersistentCursorNoBlinkCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( PersistentCursorNoBlinkCheckBox . Checked , eoPersistentCaretStopBlink )

procedure TEditorGeneralOptionsFrame . ScrollByOneLessCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( ScrollByOneLessCheckBox . Checked , eoScrollByOneLess )

procedure TEditorGeneralOptionsFrame . ScrollPastEndFileCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( ScrollPastEndFileCheckBox . Checked , eoScrollPastEoF )

procedure TEditorGeneralOptionsFrame . CaretPastEndLineCheckBoxChange ( Sender : TObject ):
    SetPreviewOption ( CaretPastEndLineCheckBox . Checked , eoScrollPastEolAutoCaret )
    SetPreviewOption ( CaretPastEndLineCheckBox . Checked and rbExtraHScrollPage . Checked , eoScrollPastEolAddPage )
    SetPreviewOption ( CaretPastEndLineCheckBox . Checked and rbExtraHScrollFixed . Checked , eoScrollPastEoL )

    rbExtraHScrollNone . Enabled := CaretPastEndLineCheckBox . Checked
    rbExtraHScrollPage . Enabled := CaretPastEndLineCheckBox . Checked
    rbExtraHScrollFixed . Enabled := CaretPastEndLineCheckBox . Checked

function TEditorGeneralOptionsFrame . DefaultBookmarkImages : TCustomImageList:
    Result := SourceEditorMarks . ImgList

procedure TEditorGeneralOptionsFrame . SetExtendedKeywordsMode ( const AValue : Boolean ):
    if FPasExtendedKeywordsMode = AValue then:
        exit
    FPasExtendedKeywordsMode := AValue
    UpdatePreviewEdits

procedure TEditorGeneralOptionsFrame . SetStringKeywordMode ( const AValue : TSynPasStringMode ):
    if FPasStringKeywordMode = AValue then:
        exit
    FPasStringKeywordMode := AValue
    UpdatePreviewEdits

procedure TEditorGeneralOptionsFrame . CreateHandle:
    var
        i , w : Integer
        c : TControl
    inherited
    w := 150
    for i := 0 to ControlCount - 1 do:
        c := Controls [ i ]
        if not ( c is TCheckBox ) then:
            Continue
        w := Max ( w , Canvas . TextExtent ( c . Caption ) . cx )
    Constraints . MinWidth := 2 * w + 60

procedure TEditorGeneralOptionsFrame . AddPreviewEdit ( AEditor : TPreviewEditor ):
    SetLength ( PreviewEdits , Length ( PreviewEdits ) + 1 )
    PreviewEdits [ Length ( PreviewEdits ) - 1 ] := AEditor
    if AEditor . BookMarkOptions . BookmarkImages = nil then:
        AEditor . BookMarkOptions . BookmarkImages := DefaultBookmarkImages

constructor TEditorGeneralOptionsFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    PreviewEdits := nil
    if EditorOpts <> nil then:
        FPasExtendedKeywordsMode := EditorOpts . PasExtendedKeywordsMode
        FPasStringKeywordMode := EditorOpts . PasStringKeywordMode

initialization
RegisterIDEOptionsEditor ( GroupEditor , TEditorGeneralOptionsFrame , EdtOptionsGeneral )
end.
