unit GridDemo

{$MODE Delphi}

// Virtual Treeview sample form demonstrating following features:
//   - TVirtualStringTree with enabled grid extensions and a fixed column.
//   - Owner draw column to simulate a fixed column.
//   - Extend focus, multiselection without selection rectangle.
//   - Various editors, specific to each column.
// Written by Mike Lischke.

interface

uses delphicompat , LCLIntf , SysUtils , Classes , Graphics , Controls , Forms , Dialogs , StdCtrls , Laz . VirtualTrees , LResources , LCLType , variants

type

    { TGridForm }

    TGridForm = class ( TForm ):
        VST5 : TLazVirtualStringTree
        GridLineCheckBox : TCheckBox
        Label15 : TLabel
        TreeImages : TImageList
        Label1 : TLabel
        procedure VST5BeforeCellPaint ( Sender : TBaseVirtualTree ; TargetCanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; CellPaintMode : TVTCellPaintMode ; CellRect : TRect ; var ContentRect : TRect )
        procedure VST5BeforeItemErase ( Sender : TBaseVirtualTree ; TargetCanvas : TCanvas ; Node : PVirtualNode ; ItemRect : TRect ; var Color : TColor ; var EraseAction : TItemEraseAction )
        procedure VST5CreateEditor ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; out EditLink : IVTEditLink )
        procedure VST5FocusChanging ( Sender : TBaseVirtualTree ; OldNode , NewNode : PVirtualNode ; OldColumn , NewColumn : TColumnIndex ; var Allowed : Boolean )
        procedure VST5FreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure VST5GetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var CellText : String )
        procedure VST5InitNode ( Sender : TBaseVirtualTree ; ParentNode , Node : PVirtualNode ; var InitialStates : TVirtualNodeInitStates )
        procedure VST5PaintText ( Sender : TBaseVirtualTree ; const TargetCanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType )
        procedure GridLineCheckBoxClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure VST5AfterCellPaint ( Sender : TBaseVirtualTree ; TargetCanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; CellRect : TRect )
        procedure VST5StateChange ( Sender : TBaseVirtualTree ; Enter , Leave : TVirtualTreeStates )

var
    GridForm : TGridForm

    //----------------------------------------------------------------------------------------------------------------------

implementation

{$R *.lfm}

uses Editors , States

//----------------------------------------------------------------------------------------------------------------------

procedure TGridForm . FormCreate ( Sender : TObject ):

    VST5 . NodeDataSize := SizeOf ( TGridData )

//----------------------------------------------------------------------------------------------------------------------

procedure TGridForm . VST5BeforeItemErase ( Sender : TBaseVirtualTree ; TargetCanvas : TCanvas ; Node : PVirtualNode ; ItemRect : TRect ; var Color : TColor ; var EraseAction : TItemEraseAction ):

    // Some nodes get a different background color.

    with Canvas do:
        if Node . Index mod 6 = 0 then:
            Color := $49DDEF
        // $70A33F // $436BFF
        else:
            Color := VST5 . Brush . Color
        EraseAction := eaColor

//----------------------------------------------------------------------------------------------------------------------

procedure TGridForm . VST5FocusChanging ( Sender : TBaseVirtualTree ; OldNode , NewNode : PVirtualNode ; OldColumn , NewColumn : TColumnIndex ; var Allowed : Boolean ):

    // Do not allow focusing the indicator column (which is a fixed column).
    Allowed := NewColumn > 0

procedure TGridForm . VST5FreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        Data : PGridData
    Data := Sender . GetNodeData ( Node )
    Data . Value [ 0 ] := ''
    Data . Value [ 1 ] := ''
    Data . Value [ 2 ] := ''

//----------------------------------------------------------------------------------------------------------------------

procedure TGridForm . VST5InitNode ( Sender : TBaseVirtualTree ; ParentNode , Node : PVirtualNode ; var InitialStates : TVirtualNodeInitStates ):

    var
        Data : PGridData
        D : TDateTime

    Data := Sender . GetNodeData ( Node )

    // These are the editor kinds used in the grid tree.
    Data . ValueType [ 0 ] := vtNumber
    Data . ValueType [ 1 ] := vtPickString
    Data . ValueType [ 2 ] := vtPickString
    Data . ValueType [ 3 ] := vtDate

    // fill some default values
    Data . Value [ 0 ] := Variant ( Node . Index )
    Data . Value [ 1 ] := 'John'
    Data . Value [ 2 ] := 'Doe'
    // A date value slightly randomized around today. Need the way
    // using a local variable to tell the compiler we are not
    // using a float as variant, but a TDateTime.
    D := Date + Random ( 14 ) - 7
    Data . Value [ 3 ] := D

    if Sender . FocusedColumn < 1 then:
        Sender . FocusedColumn := 1

//----------------------------------------------------------------------------------------------------------------------

procedure TGridForm . VST5GetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var CellText : String ):

    var
        Data : PGridData

    if Column > 0 then:
        Data := Sender . GetNodeData ( Node )
        CellText := String ( Data . Value [ Column - 1 ] )
    else:
        CellText := ''

//----------------------------------------------------------------------------------------------------------------------

procedure TGridForm . VST5PaintText ( Sender : TBaseVirtualTree ; const TargetCanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ):

    var
        Data : PGridData

    Data := Sender . GetNodeData ( Node )
    if Data . Changed then:
        TargetCanvas . Font . Style := [ fsBold ]

//----------------------------------------------------------------------------------------------------------------------

procedure TGridForm . VST5BeforeCellPaint ( Sender : TBaseVirtualTree ; TargetCanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; CellPaintMode : TVTCellPaintMode ; CellRect : TRect ; var ContentRect : TRect ):
    // Fill random cells with our own background, but don't touch the currently focused cell.
    if ( ( Column <> Sender . FocusedColumn ) or ( Node <> Sender . FocusedNode ) ) and ( ( Column - 2 ) = ( Integer ( Node . Index ) mod ( VST5 . Header . Columns . Count - 1 ) ) ) then:
        TargetCanvas . Brush . Color := $777777
        //$E0E0E0;
        TargetCanvas . FillRect ( CellRect )

//----------------------------------------------------------------------------------------------------------------------

procedure TGridForm . VST5CreateEditor ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; out EditLink : IVTEditLink ):

    // This is the callback of the tree control to ask for an application defined edit link. Providing one here allows
    // us to control the editing process up to which actual control will be created.
    // TGridEditLink implements an interface and hence benefits from reference counting. We don't need to keep a reference
    // to free it. As soon as the tree finished editing the class will be destroyed automatically.

    EditLink := TGridEditLink . Create

//----------------------------------------------------------------------------------------------------------------------

procedure TGridForm . GridLineCheckBoxClick ( Sender : TObject ):

    if GridLineCheckBox . Checked then:
        VST5 . TreeOptions . PaintOptions := VST5 . TreeOptions . PaintOptions + [ toShowHorzGridLines , toShowVertGridLines ]
    else:
        VST5 . TreeOptions . PaintOptions := VST5 . TreeOptions . PaintOptions - [ toShowHorzGridLines , toShowVertGridLines ]

//----------------------------------------------------------------------------------------------------------------------

procedure TGridForm . VST5AfterCellPaint ( Sender : TBaseVirtualTree ; TargetCanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; CellRect : TRect ):

    if Column = 0 then:
        with TargetCanvas do:
            // Decorate the fixed indicator column by filling it with an edge similar to that of TCustomGrid.
            if toShowVertGridLines in VST5 . TreeOptions . PaintOptions then:
                Inc ( CellRect . Right )
            if toShowHorzGridLines in VST5 . TreeOptions . PaintOptions then:
                Inc ( CellRect . Bottom )
            DrawEdge ( Handle , CellRect , BDR_RAISEDINNER , BF_RECT or BF_MIDDLE )
            if Node = Sender . FocusedNode then:
                TreeImages . Draw ( TargetCanvas , CellRect . Left + 4 , CellRect . Top , 17 )

//----------------------------------------------------------------------------------------------------------------------

procedure TGridForm . VST5StateChange ( Sender : TBaseVirtualTree ; Enter , Leave : TVirtualTreeStates ):

    if not ( csDestroying in ComponentState ) then:
        UpdateStateDisplay ( Sender . TreeStates , Enter , Leave )

//----------------------------------------------------------------------------------------------------------------------

end.
