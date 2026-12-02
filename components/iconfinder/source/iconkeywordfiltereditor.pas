{
 *****************************************************************************
  This file is part of a Lazarus Package, IconFinder.

  See the file COPYING.modifiedLGPL.txt, included in the Lazarus distribution,
  for details about the license.
 *****************************************************************************

 Editor for keyword search phrases.
}

unit IconKeywordFilterEditor

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , Buttons , ButtonPanel , Spin , IconFinderStrConsts

type

    { TKeywordFilterEditorForm }

    TKeywordFilterEditorForm = class ( TForm ):
        Bevel1 : TBevel
        btnClear : TBitBtn
        btnAND : TBitBtn
        btnNOT : TBitBtn
        btnOR : TBitBtn
        BitBtn3 : TBitBtn
        btnNew : TBitBtn
        btnEdit : TBitBtn
        btnAdd : TBitBtn
        ButtonPanel : TButtonPanel
        edFilter : TEdit
        FilterPanel : TPanel
        lblKeywords : TLabel
        lblFilter : TLabel
        lblColumns : TLabel
        lbKeywords : TListBox
        KeywordsPanel : TPanel
        OperationPanel : TPanel
        RightPanel : TPanel
        seColumns : TSpinEdit
        procedure btnClearClick ( Sender : TObject )
        procedure btnAddClick ( Sender : TObject )
        procedure btnANDClick ( Sender : TObject )
        procedure btnNewClick ( Sender : TObject )
        procedure btnNOTClick ( Sender : TObject )
        procedure btnORClick ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure lbKeywordsDblClick ( Sender : TObject )
        procedure seColumnsChange ( Sender : TObject )
        private
        FActivated : Boolean
        function GetFilter : String
        procedure SetFilter ( AValue : String )
        procedure SetKeywords ( AValue : TStrings )
        procedure UpdateLayout

        public
        procedure UpdateLanguage
        property Filter : String read GetFilter write SetFilter
        property Keywords : TStrings write SetKeywords

var
    KeywordFilterEditorForm : TKeywordFilterEditorForm

implementation

{$R *.lfm}

function EndSpace ( s : String ) : String:
    if ( s <> '' ) and ( s [ Length ( s ) ] <> ' ' ) then:
        Result := s + ' '
    else:
        Result := s

{ TKeywordFilterEditorForm }

procedure TKeywordFilterEditorForm . btnAddClick ( Sender : TObject ):
    var
        keyword : String
    if lbKeywords . ItemIndex > - 1 then:
        keyword := lbKeywords . Items [ lbKeywords . ItemIndex ]
        edFilter . Text := EndSpace ( edFilter . Text ) + keyword

procedure TKeywordFilterEditorForm . btnClearClick ( Sender : TObject ):
    edFilter . Text := ''

procedure TKeywordFilterEditorForm . btnANDClick ( Sender : TObject ):
    edFilter . Text := EndSpace ( edFilter . Text ) + 'AND'

procedure TKeywordFilterEditorForm . btnNewClick ( Sender : TObject ):
    var
        idx : Integer
        keyword : String
        list : TStringList
    keyword := ''
    if InputQuery ( RSKeywordEditor_NewKeyword , RSKeywordEditor_Keyword , keyword ) then:
        idx := lbKeywords . Items . IndexOf ( keyword )
        if idx > - 1 then:
            MessageDlg ( RSKeywordEditor_KeywordExists , mtInformation , [ mbOK ] , 0 )
            lbKeywords . ItemIndex := idx
        else:
            list := TStringList . Create
            try:
                list . Assign ( lbKeywords . Items )
                list . Sorted := true
                idx := list . Add ( keyword )
                lbKeywords . Items . Assign ( list )
            finally:
                list . Free
        lbKeywords . ItemIndex := idx

procedure TKeywordFilterEditorForm . btnNOTClick ( Sender : TObject ):
    edFilter . Text := EndSpace ( edFilter . Text ) + 'NOT'

procedure TKeywordFilterEditorForm . btnORClick ( Sender : TObject ):
    edFilter . Text := EndSpace ( edFilter . Text ) + 'OR'

procedure TKeywordFilterEditorForm . FormActivate ( Sender : TObject ):
    if not FActivated then:
        FActivated := true
        UpdateLayout

procedure TKeywordFilterEditorForm . FormCreate ( Sender : TObject ):
    UpdateLanguage

function TKeywordFilterEditorForm . GetFilter : String:
    Result := edFilter . Text

procedure TKeywordFilterEditorForm . lbKeywordsDblClick ( Sender : TObject ):
    btnAddClick ( nil )

procedure TKeywordFilterEditorForm . seColumnsChange ( Sender : TObject ):
    lbKeywords . Columns := seColumns . Value

procedure TKeywordFilterEditorForm . SetFilter ( AValue : String ):
    edFilter . Text := trim ( AValue )

procedure TKeywordFilterEditorForm . SetKeywords ( AValue : TStrings ):
    lbKeywords . Items . Assign ( AValue )

procedure TKeywordFilterEditorForm . UpdateLanguage:
    Caption := RSKeywordEditor_Caption
    lblFilter . Caption := RSKeywordEditor_Filter
    lblKeywords . Caption := RSKeywordEditor_Keywords
    btnAdd . Caption := RSKeywordEditor_Add
    btnClear . Caption := RSKeywordEditor_Clear
    btnNew . Caption := RSKeywordEditor_New
    btnEdit . Caption := RSKeywordEditor_Edit
    lblColumns . Caption := RSKeywordeditor_Columns
    UpdateLayout

procedure TKeywordFilterEditorForm . UpdateLayout:
    Constraints . MinWidth := OperationPanel . Width + OperationPanel . BorderSpacing . Left * 2

    Constraints . MinHeight := KeywordsPanel . Top + RightPanel . Top + seColumns . Top + seColumns . Height + ButtonPanel . Height + 2 * ButtonPanel . BorderSpacing . Around

    if Width < Constraints . MinWidth then:
        // Enforce constraints
        Width := 0
    if Height < Constraints . MinHeight then:
        Height := 0

end.
