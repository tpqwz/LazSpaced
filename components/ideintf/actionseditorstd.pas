{ Copyright (C) 2005

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************


  part of the ActionList Editor

  author:
     Pawel Piwowar, alfapawel@tlen.pl
     
  version:
    0.1 - 10.03.2005 - added to ActionList Editor
    0.2 - 14.03.2005 - headline, hint and shortcut descriptions
    
  ToDo: - multiselect for actions
        - standard icon
}
unit ActionsEditorStd

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , SysUtils , Forms , Controls , StdCtrls , ComCtrls , StdActns , DBActns , ButtonPanel , ActionsEditor , ObjInspStrConsts , IDEWindowIntf

type

    { TFormActStandard }

    TFormActStandard = class ( TForm ):
        LabelHeadLine : TLabel
        tvActStdList : TTreeView
        BtnPanel : TButtonPanel
        procedure FormActStandardClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure btnOKClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure tvActStdListDblClick ( Sender : TObject )
        private
        FResultActionProc : TResultActProc
        FActStdProperty : TActStdProp
        procedure EnumAct
        procedure ResultActionProc
        procedure AddStdActProperties
        public
        constructor Create ( AOwner : TComponent ); override;
        constructor CreateEx ( AOwner : TComponent ; ResultActProc : TResultActProc )
        destructor Destroy; override;

implementation

{$R *.lfm}

{ TFormActStandard }

procedure TFormActStandard . FormCreate ( Sender : TObject ):
    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TFormActStandard . FormActStandardClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )
    CloseAction := caFree

procedure TFormActStandard . btnOKClick ( Sender : TObject ):
    if Assigned ( FResultActionProc ) and not tvActStdList . Selected . HasChildren then:
        ResultActionProc

procedure TFormActStandard . tvActStdListDblClick ( Sender : TObject ):
    var
        node : TTreeNode
        MyHitTest : THitTests
        mousePoint : TPoint
    mousePoint := TTreeView ( Sender ) . ScreenToClient ( Mouse . CursorPos )
    node := TTreeView ( Sender ) . Selected
    if Assigned ( node ) then:
        MyHitTest := TTreeView ( Sender ) . GetHitTestInfoAt ( mousePoint . X , mousePoint . Y )
        if ( htOnItem in MyHitTest ) or ( htOnLabel in MyHitTest ) then:
            if ( not node . HasChildren ) and ( node . Parent is TTreeNode ) then:
                BtnPanel . OKButton . Click
            {      else begin
        if node.Expanded
        then node.Collapse(False)
        else node.Expand(False);
      end;  }

procedure TFormActStandard . EnumAct:
    var
        outer , inner : Integer
        NodeCategory : TTreeNode
    tvActStdList . BeginUpdate
    for outer := 0 to RegisteredActions . Count - 1 do:
        with tvActStdList . Items do:
            NodeCategory := Add ( nil , RegisteredActions . Items [ outer ] . Name )
            for inner := 0 to RegisteredActions . Items [ outer ] . Count - 1 do:
                AddChild ( NodeCategory , RegisteredActions . Items [ outer ] . Items [ inner ] . ActionClass . ClassName )
        // with
    // for outer
    tvActStdList . EndUpdate

    tvActStdList . Selected := tvActStdList . Items [ 0 ] . Items [ 0 ]

procedure TFormActStandard . ResultActionProc:
    var
        Category : String
        lastItem : Boolean
        // for multiselect, but now the multiselect property is not implemented in the TTreeView
        fClass : TBasicActionClass
    Category := tvActStdList . Selected . Parent . Text
    lastItem := True
    fClass := RegisteredActions . Items [ RegisteredActions . IndexOfCategory ( Category ) ] . Items [ tvActStdList . Selected . Index ] . ActionClass
    FResultActionProc ( Category , fClass , FActStdProperty . IndexOfClass ( fClass . ClassName ) , lastItem )

procedure TFormActStandard . AddStdActProperties:
    //ActStdResource.Add(TEditCutResource);
    FActStdProperty . Add ( TEditCut , oiStdActEditCutHeadLine , oiStdActEditCutShortCut , oiStdActEditCutShortHint )
    FActStdProperty . Add ( TEditCopy , oiStdActEditCopyHeadLine , oiStdActEditCopyShortCut , oiStdActEditCopyShortHint )
    FActStdProperty . Add ( TEditPaste , oiStdActEditPasteHeadLine , oiStdActEditPasteShortCut , oiStdActEditPasteShortHint )
    FActStdProperty . Add ( TEditSelectAll , oiStdActEditSelectAllHeadLine , oiStdActEditSelectAllShortCut , oiStdActEditSelectAllShortHint )
    FActStdProperty . Add ( TEditUndo , oiStdActEditUndoHeadLine , oiStdActEditUndoShortCut , oiStdActEditUndoShortHint )
    FActStdProperty . Add ( TEditDelete , oiStdActEditDeleteHeadLine , oiStdActEditDeleteShortCut , oiStdActEditDeleteShortHint )

    FActStdProperty . Add ( TSearchFind , oiStdActSearchFindHeadLine , oiStdActSearchFindShortCut , '' )
    FActStdProperty . Add ( TSearchFindFirst , oiStdActSearchFindFirstHeadLine , '' , '' )
    FActStdProperty . Add ( TSearchFindNext , oiStdActSearchFindNextHeadLine , oiStdActSearchFindNextShortCut , '' )
    FActStdProperty . Add ( TSearchReplace , oiStdActSearchReplaceHeadLine , '' , '' )

    FActStdProperty . Add ( THelpContents , oiStdActHelpContentsHeadLine , '' , oiStdActHelpContentsHint )
    FActStdProperty . Add ( THelpTopicSearch , oiStdActHelpTopicSearchHeadLine , '' , oiStdActHelpTopicSearchHint )
    FActStdProperty . Add ( THelpOnHelp , oiStdActHelpHelpHelpHeadLine , '' , oiStdActHelpHelpHelpHint )

    FActStdProperty . Add ( TFileOpen , oiStdActFileOpenHeadLine , oiStdActFileOpenShortCut , oiStdActFileOpenHint )
    FActStdProperty . Add ( TFileOpenWith , oiStdActFileOpenWithHeadLine , '' , oiStdActFileOpenHint )
    FActStdProperty . Add ( TFileSaveAs , oiStdActFileSaveAsHeadLine , '' , oiStdActFileSaveAsHint )
    FActStdProperty . Add ( TFileExit , oiStdActFileExitHeadLine , '' , oiStdActFileExitHint )

    FActStdProperty . Add ( TColorSelect , oiStdActColorSelect1HeadLine , '' , oiStdActColorSelectHint )
    FActStdProperty . Add ( TFontEdit , oiStdActFontEditHeadLine , '' , oiStdActFontEditHint )

    FActStdProperty . Add ( TDataSetFirst , oiStdActDataSetFirstHeadLine , '' , oiStdActDataSetFirstHint )
    FActStdProperty . Add ( TDataSetPrior , oiStdActDataSetPriorHeadLine , '' , oiStdActDataSetPriorHint )
    FActStdProperty . Add ( TDataSetNext , oiStdActDataSetNextHeadLine , '' , oiStdActDataSetNextHint )
    FActStdProperty . Add ( TDataSetLast , oiStdActDataSetLastHeadLine , '' , oiStdActDataSetLastHint )
    FActStdProperty . Add ( TDataSetInsert , oiStdActDataSetInsertHeadLine , '' , oiStdActDataSetInsertHint )
    FActStdProperty . Add ( TDataSetDelete , oiStdActDataSetDeleteHeadLine , '' , oiStdActDataSetDeleteHint )
    FActStdProperty . Add ( TDataSetEdit , oiStdActDataSetEditHeadLine , '' , oiStdActDataSetEditHint )
    FActStdProperty . Add ( TDataSetPost , oiStdActDataSetPostHeadLine , '' , oiStdActDataSetPostHint )
    FActStdProperty . Add ( TDataSetCancel , oiStdActDataSetCancelHeadLine , '' , oiStdActDataSetCancel1Hint )
    FActStdProperty . Add ( TDataSetRefresh , oiStdActDataSetRefreshHeadLine , '' , oiStdActDataSetRefreshHint )

constructor TFormActStandard . Create ( AOwner : TComponent ):
    CreateEx ( AOwner , nil )

constructor TFormActStandard . CreateEx ( AOwner : TComponent ; ResultActProc : TResultActProc ):
    inherited Create ( AOwner )
    FResultActionProc := ResultActProc
    Caption := OisStdActionListEditor
    LabelHeadLine . Caption := oisStdActionListEditorClass
    BtnPanel . OKButton . OnClick := @ btnOKClick
    EnumAct
    FActStdProperty := TActStdProp . Create
    AddStdActProperties

destructor TFormActStandard . Destroy:
    FActStdProperty . Free
    inherited Destroy

procedure CreateFormActStandard ( AOwner : TComponent ; ResultActProc : TResultActProc ; out Form : TForm ):
    Form := TFormActStandard . CreateEx ( AOwner , ResultActProc )

initialization
CreateDlgStdActions := @ CreateFormActStandard

end.
