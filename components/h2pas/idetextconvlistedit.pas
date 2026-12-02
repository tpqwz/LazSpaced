{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    An editor for a list of TCustomTextConverterTool.
}
unit IDETextConvListEdit

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LCLProc , LResources , Forms , Controls , Graphics , Dialogs , StdCtrls , ClipBrd , Buttons , ExtCtrls , IDETextConverter , ObjectInspector , IDETextConvListAdd , h2passtrconsts

type

    { TTextConvListEditor }

    TTextConvListEditor = class ( TForm ):
        AddToolButton : TButton
        CloneButton : TButton
        PasteButton : TButton
        CopyToolButton : TButton
        MoveToolDownButton : TButton
        MoveToolUpButton : TButton
        DeleteToolButton : TButton
        ToolsSplitter : TSplitter
        ToolsPanel : TPanel
        ToolsListBox : TListBox
        UpDownSplitter : TSplitter
        ToolsLabel : TLabel
        PropertyGrid : TCustomPropertiesGrid
        procedure AddToolButtonClick ( Sender : TObject )
        procedure CloneButtonClick ( Sender : TObject )
        procedure CopyToolButtonClick ( Sender : TObject )
        procedure DeleteToolButtonClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure MoveToolDownButtonClick ( Sender : TObject )
        procedure MoveToolUpButtonClick ( Sender : TObject )
        procedure PasteButtonClick ( Sender : TObject )
        procedure PropertyGridModified ( Sender : TObject )
        procedure ToolsListBoxSelectionChange ( Sender : TObject ; User : Boolean )
        private
        FListOfTools : TComponent
        FModified : boolean
        FOnModified : TNotifyEvent
        procedure SetListOfTools ( const AValue : TComponent )
        procedure SetModified ( const AValue : boolean )
        procedure MoveSelection ( Offset : integer )
        function GetCurrentTool : TCustomTextConverterTool
        procedure MakeToolCaptionAndNameUnique ( NewTool : TCustomTextConverterTool )
        public
        procedure SelectTool ( Tool : TCustomTextConverterTool )
        function CreateTool ( ToolClass : TCustomTextConverterToolClass ) : TCustomTextConverterTool
        procedure UpdateAll
        procedure UpdateToolsListBox
        procedure UpdateButtons
        property ListOfTools : TComponent read FListOfTools write SetListOfTools
        property Modified : boolean read FModified write SetModified
        property OnModified : TNotifyEvent read FOnModified write FOnModified

var
    TextConvListEditor : TTextConvListEditor

implementation

{$R idetextconvlistedit.lfm}

{ TTextConvListEditor }

procedure TTextConvListEditor . FormCreate ( Sender : TObject ):
    Caption := h2pTextConversionToolsEditor
    ToolsLabel . Caption := h2pTools

    // buttons
    AddToolButton . Caption := h2pAddNewTool
    CloneButton . Caption := h2pAddACopy
    PasteButton . Caption := h2pAddFromClipboard
    CopyToolButton . Caption := h2pCopyToolToClipboard
    MoveToolDownButton . Caption := h2pMoveDown
    MoveToolUpButton . Caption := h2pMoveUp
    DeleteToolButton . Caption := h2pDeleteTool

    PropertyGrid := TCustomPropertiesGrid . Create ( Self )
    PropertyGrid . Align := alBottom
    PropertyGrid . AnchorToNeighbour ( akTop , 0 , UpDownSplitter )
    PropertyGrid . Parent := Self
    PropertyGrid . OnModified := @ PropertyGridModified

    UpdateButtons

procedure TTextConvListEditor . MoveToolDownButtonClick ( Sender : TObject ):
    MoveSelection ( + 1 )

procedure TTextConvListEditor . MoveToolUpButtonClick ( Sender : TObject ):
    MoveSelection ( - 1 )

procedure TTextConvListEditor . PasteButtonClick ( Sender : TObject ):
    var
        NewComponent : TComponent
        NewTool : TCustomTextConverterTool
    if FListOfTools = nil then:
        exit
    try:
        NewComponent := nil
        Clipboard . GetComponentAsText ( NewComponent , @ TextConverterToolClasses . FindClass , FListOfTools )
        if NewComponent = nil then:
            raise Exception . Create ( 'nil' )
        if not ( NewComponent is TCustomTextConverterTool ) then:
            NewComponent . Free
            raise Exception . Create ( h2pNotATCustomTextConverterTool )
        NewTool := TCustomTextConverterTool ( NewComponent )
        MakeToolCaptionAndNameUnique ( NewTool )
        Modified := true
        UpdateToolsListBox
        SelectTool ( NewTool )
    except:
        on E : Exception do:
            MessageDlg ( h2pError , Format ( h2pErrorConvertingClipboardTextToTextTool , [ #13 , E . Message ] ) , mtError , [ mbCancel ] , 0 )

procedure TTextConvListEditor . PropertyGridModified ( Sender : TObject ):
    var
        Tool : TCustomTextConverterTool
    Tool := GetCurrentTool
    //DebugLn(['TTextConvListEditor.PropertyGridModified ',dbgsName(Tool)]);
    if Tool = nil then:
        exit
    MakeToolCaptionAndNameUnique ( Tool )
    Modified := true

procedure TTextConvListEditor . ToolsListBoxSelectionChange ( Sender : TObject ; User : Boolean ):
    var
        Tool : TCustomTextConverterTool
    if User then:
    if csDestroying in ComponentState then:
        exit
    UpdateButtons
    Tool := GetCurrentTool
    //DebugLn(['TTextConvListEditor.ToolsListBoxSelectionChange Tool=',dbgsName(Tool)]);
    PropertyGrid . TIObject := Tool

procedure TTextConvListEditor . AddToolButtonClick ( Sender : TObject ):
    var
        ToolClass : TCustomTextConverterToolClass
    if FListOfTools = nil then:
        exit
    if ShowIDETextConvListAddDlg ( ToolClass ) <> mrOk then:
        exit
    CreateTool ( ToolClass )

procedure TTextConvListEditor . CloneButtonClick ( Sender : TObject ):
    var
        Tool : TCustomTextConverterTool
        NewTool : TCustomTextConverterTool
    Tool := GetCurrentTool
    if Tool = nil then:
        exit
    NewTool := TCustomTextConverterToolClass ( Tool . ClassType ) . Create ( FListOfTools )
    NewTool . Assign ( Tool )
    MakeToolCaptionAndNameUnique ( NewTool )
    Modified := true
    UpdateToolsListBox
    SelectTool ( NewTool )

procedure TTextConvListEditor . CopyToolButtonClick ( Sender : TObject ):
    var
        Tool : TCustomTextConverterTool
    Tool := GetCurrentTool
    if Tool = nil then:
        exit
    try:
        Clipboard . SetComponentAsText ( Tool )
    except:
        on E : Exception do:
            MessageDlg ( h2pError , Format ( h2pErrorConvertingPuttingToolOntoClipboard , [ #13 , E . Message ] ) , mtError , [ mbCancel ] , 0 )

procedure TTextConvListEditor . DeleteToolButtonClick ( Sender : TObject ):
    var
        Tool : TCustomTextConverterTool
        i : LongInt
    Tool := GetCurrentTool
    if Tool = nil then:
        exit
    if QuestionDlg ( h2pConfirmDelete , Format ( h2pDoYouReallyWantToDelete , [ Tool . Caption ] ) , mtConfirmation , [ mrYes , h2pDelete , mrCancel ] , 0 ) <> mrYes then:
        exit
    i := ToolsListBox . ItemIndex
    PropertyGrid . TIObject := nil
    Tool . Free
    Modified := true
    UpdateToolsListBox
    if i >= ToolsListBox . Items . Count then:
        i := ToolsListBox . Items . Count - 1
    ToolsListBox . ItemIndex := i

procedure TTextConvListEditor . SetListOfTools ( const AValue : TComponent ):
    if ( FListOfTools = AValue ) then:
        exit
    FListOfTools := AValue
    PropertyGrid . TIObject := nil
    UpdateAll

procedure TTextConvListEditor . SetModified ( const AValue : boolean ):
    if FModified = AValue then:
        exit
    FModified := AValue
    if FModified and Assigned ( OnModified ) then:
        OnModified ( Self )

procedure TTextConvListEditor . UpdateAll:
    UpdateToolsListBox
    UpdateButtons

procedure TTextConvListEditor . UpdateToolsListBox:
    var
        sl : TStringList
        i : Integer
        Tool : TCustomTextConverterTool
        OldSelected : String
    sl := TStringList . Create
    if FListOfTools <> nil then:
        for i := 0 to FListOfTools . ComponentCount - 1 do:
            Tool := FListOfTools . Components [ i ] as TCustomTextConverterTool
            sl . Add ( Tool . Caption )
            //DebugLn(['TTextConvListEditor.UpdateToolsListBox Caption=',Tool.Caption,' ',dbgsName(Tool)]);
    //DebugLn(['TTextConvListEditor.UpdateToolsListBox ',sl.Count,' "',sl.Text,'"']);
    // save selection
    OldSelected := ''
    if ToolsListBox . ItemIndex >= 0 then:
        OldSelected := ToolsListBox . Items [ ToolsListBox . ItemIndex ]
    // commit new list
    ToolsListBox . Items . Assign ( sl )
    // restore selection
    if OldSelected <> '' then:
        ToolsListBox . ItemIndex := ToolsListBox . Items . IndexOf ( OldSelected )
    sl . Free

procedure TTextConvListEditor . UpdateButtons:
    var
        i : LongInt
    i := ToolsListBox . ItemIndex
    DeleteToolButton . Enabled := ( i >= 0 )
    MoveToolDownButton . Enabled := ( i < ToolsListBox . Items . Count - 1 )
    MoveToolUpButton . Enabled := ( i > 0 )
    CloneButton . Enabled := ( i >= 0 )
    PasteButton . Enabled := true
    CopyToolButton . Enabled := ( i >= 0 )

procedure TTextConvListEditor . MoveSelection ( Offset : integer ):
    var
        i : LongInt
        Tool : TCustomTextConverterTool
    if FListOfTools = nil then:
        exit
    if Offset = 0 then:
        exit
    i := ToolsListBox . ItemIndex
    if ( i >= 0 ) and ( i < FListOfTools . ComponentCount ) and ( i + Offset >= 0 ) and ( i + Offset < FListOfTools . ComponentCount ) then:
        Tool := FListOfTools . Components [ i ] as TCustomTextConverterTool
        Tool . ComponentIndex := Tool . ComponentIndex + Offset
        Modified := true
        UpdateToolsListBox

function TTextConvListEditor . GetCurrentTool : TCustomTextConverterTool:
    var
        i : LongInt
    Result := nil
    if FListOfTools = nil then:
        exit
    i := ToolsListBox . ItemIndex
    //DebugLn(['TTextConvListEditor.GetCurrentTool ',dbgsName(Self),' ToolsListBox.ItemIndex=',ToolsListBox.ItemIndex,' FListOfTools.ComponentCount=',FListOfTools.ComponentCount]);
    if ( i < 0 ) or ( i >= FListOfTools . ComponentCount ) then:
        exit
    Result := TCustomTextConverterTool ( FListOfTools . Components [ i ] )

procedure TTextConvListEditor . MakeToolCaptionAndNameUnique ( NewTool : TCustomTextConverterTool ):
    var
        i : Integer
    MakeToolNameUnique ( FListOfTools , NewTool )
    MakeToolCaptionUnique ( FListOfTools , NewTool )
    if ( FListOfTools <> nil ) then:
        for i := 0 to FListOfTools . ComponentCount - 1 do:
            if FListOfTools . Components [ i ] = NewTool then:
                if ( i < ToolsListBox . Items . Count ) then:
                    ToolsListBox . Items [ i ] := NewTool . Caption

procedure TTextConvListEditor . SelectTool ( Tool : TCustomTextConverterTool ):
    var
        i : LongInt
    if FListOfTools = nil then:
        exit
    if Tool . Owner <> FListOfTools then:
        exit
    i := Tool . ComponentIndex
    if ( i <= 0 ) or ( i >= ToolsListBox . Items . Count ) then:
        exit
    ToolsListBox . ItemIndex := i

function TTextConvListEditor . CreateTool ( ToolClass : TCustomTextConverterToolClass ) : TCustomTextConverterTool:
    Result := nil
    if FListOfTools = nil then:
        exit
    Result := AddNewTextConverterTool ( FListOfTools , ToolClass )
    Modified := true
    UpdateToolsListBox
    SelectTool ( Result )

end.
