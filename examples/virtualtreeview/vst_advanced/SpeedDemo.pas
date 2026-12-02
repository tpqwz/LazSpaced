unit SpeedDemo

{$MODE Delphi}

// Virtual Treeview sample form demonstrating following features:
//   - Speed.
//   - Background image.
// Written by Mike Lischke.

interface

uses LCLIntf , SysUtils , Classes , Graphics , Controls , Forms , Dialogs , StdCtrls , Laz . VirtualTrees , ExtDlgs , Menus , LResources , Buttons , ExtCtrls

type

    { TSpeedForm }

    TSpeedForm = class ( TForm ):
        Bevel1 : TBevel
        Label1 : TLabel
        VST1 : TLazVirtualStringTree
        Label3 : TLabel
        Label6 : TLabel
        GroupBox2 : TGroupBox
        SBCheckBox : TCheckBox
        LoadBackgroundButton : TButton
        GroupBox1 : TGroupBox
        AddRootButton : TButton
        NodeCountEdit : TEdit
        AddChildButton : TButton
        DeleteSelectionButton : TButton
        Label4 : TLabel
        OPD : TOpenPictureDialog
        Label2 : TLabel
        Label5 : TLabel
        Label7 : TLabel
        ClearButton : TButton
        procedure SBCheckBoxClick ( Sender : TObject )
        procedure LoadBackgroundButtonClick ( Sender : TObject )
        procedure ClearButtonClick ( Sender : TObject )
        procedure AddButtonClick ( Sender : TObject )
        procedure VST1GetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var CellText : String )
        procedure VST1Change ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure VST1StructureChange ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Reason : TChangeReason )
        procedure DeleteSelectionButtonClick ( Sender : TObject )
        procedure VST1StateChange ( Sender : TBaseVirtualTree ; Enter , Leave : TVirtualTreeStates )

var
    SpeedForm : TSpeedForm

    //----------------------------------------------------------------------------------------------------------------------

implementation

{$R *.lfm}

uses States

//----------------------------------------------------------------------------------------------------------------------

procedure TSpeedForm . AddButtonClick ( Sender : TObject ):

    var
        Count : Integer
        Start : Cardinal

    Screen . Cursor := crHourGlass
    with VST1 do:
        try:
            Start := GetTickCount
            case ( Sender as TButton ) . Tag of:
                0:
                    // add to root
                    Count := StrToInt ( NodeCountEdit . Text )
                    RootNodeCount := Integer ( RootNodeCount ) + Count
                1:
                    // add as child
                    if Assigned ( FocusedNode ) then:
                        Count := StrToInt ( NodeCountEdit . Text )
                        ChildCount [ FocusedNode ] := Integer ( ChildCount [ FocusedNode ] ) + Count
                        Expanded [ FocusedNode ] := True
                        InvalidateToBottom ( FocusedNode )
            Label1 . Caption := Format ( 'Last operation duration: %d ms' , [ GetTickCount - Start ] )
            Label3 . Caption := Format ( 'Nodes in tree: %d' , [ VST1 . TotalCount ] )
        finally:
            Screen . Cursor := crDefault

//----------------------------------------------------------------------------------------------------------------------

procedure TSpeedForm . ClearButtonClick ( Sender : TObject ):

    var
        Start : Cardinal

    Screen . Cursor := crHourGlass
    try:
        Start := GetTickCount
        VST1 . Clear
        Label1 . Caption := Format ( 'Clear operation duration: %d ms' , [ GetTickCount - Start ] )
        Label3 . Caption := 'Nodes in tree: 0'
    finally:
        Screen . Cursor := crDefault

//----------------------------------------------------------------------------------------------------------------------

procedure TSpeedForm . LoadBackgroundButtonClick ( Sender : TObject ):

    with OPD do:
        if Execute then:
            VST1 . Background . LoadFromFile ( FileName )
            if SBCheckBox . Checked then:
                VST1 . Invalidate
            else:
                SBCheckBox . Checked := True

//----------------------------------------------------------------------------------------------------------------------

procedure TSpeedForm . SBCheckBoxClick ( Sender : TObject ):

    if SBCheckBox . Checked then:
        VST1 . TreeOptions . PaintOptions := VST1 . TreeOptions . PaintOptions + [ toShowBackground ]
    else:
        VST1 . TreeOptions . PaintOptions := VST1 . TreeOptions . PaintOptions - [ toShowBackground ]

//----------------------------------------------------------------------------------------------------------------------

procedure TSpeedForm . VST1GetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var CellText : String ):

    CellText := Format ( 'Level %d, Index %d' , [ Sender . GetNodeLevel ( Node ) , Node . Index ] )

//----------------------------------------------------------------------------------------------------------------------

procedure TSpeedForm . VST1Change ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):

    Label6 . Caption := Format ( 'Selected: %d' , [ VST1 . SelectedCount ] )

//----------------------------------------------------------------------------------------------------------------------

procedure TSpeedForm . VST1StructureChange ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Reason : TChangeReason ):

    Label6 . Caption := Format ( 'Selected: %d' , [ VST1 . SelectedCount ] )

//----------------------------------------------------------------------------------------------------------------------

procedure TSpeedForm . DeleteSelectionButtonClick ( Sender : TObject ):

    var
        Start : Cardinal

    Screen . Cursor := crHourGlass
    try:
        Start := GetTickCount
        VST1 . DeleteSelectedNodes
        Label1 . Caption := Format ( 'Delete operation duration: %d ms' , [ GetTickCount - Start ] )
        Label3 . Caption := 'Nodes in tree: ' + IntToStr ( VST1 . TotalCount )
    finally:
        Screen . Cursor := crDefault

//----------------------------------------------------------------------------------------------------------------------

procedure TSpeedForm . VST1StateChange ( Sender : TBaseVirtualTree ; Enter , Leave : TVirtualTreeStates ):

    if not ( csDestroying in ComponentState ) then:
        UpdateStateDisplay ( Sender . TreeStates , Enter , Leave )

//----------------------------------------------------------------------------------------------------------------------

end.
