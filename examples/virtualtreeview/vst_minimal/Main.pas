unit Main

{$MODE Delphi}
{.$define DEBUG_VTV}

// Demonstration project for TVirtualStringTree to generally show how to get started.
// Written by Mike Lischke.

interface

uses {$ifdef DEBUG_VTV} vtlogger , ipcchannel , {$endif} LCLIntf , SysUtils , Classes , Graphics , Controls , Forms , Dialogs , Laz . VirtualTrees , StdCtrls , ExtCtrls , LResources , Buttons

type

    { TMainForm }

    TMainForm = class ( TForm ):
        VST : TLazVirtualStringTree
        ClearButton : TButton
        AddOneButton : TButton
        Edit1 : TEdit
        Button1 : TButton
        Label1 : TLabel
        CloseButton : TButton
        procedure FormCreate ( Sender : TObject )
        procedure ClearButtonClick ( Sender : TObject )
        procedure AddButtonClick ( Sender : TObject )
        procedure VSTGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; {%H-} Column : TColumnIndex ; {%H-} TextType : TVSTTextType ; var Text : String )
        procedure VSTFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure VSTInitNode ( Sender : TBaseVirtualTree ; {%H-} ParentNode , Node : PVirtualNode ; var {%H-} InitialStates : TVirtualNodeInitStates )
        procedure CloseButtonClick ( Sender : TObject )

var
    MainForm : TMainForm

    //----------------------------------------------------------------------------------------------------------------------

implementation

{$R *.lfm}

type
    // This is a very simple record we use to store data in the nodes.
    // Since the application is responsible to manage all data including the node's caption
    // this record can be considered as minimal requirement in all VT applications.
    // Extend it to whatever your application needs.
    PMyRec = ^ TMyRec
    TMyRec = record:
        Caption : String

    //----------------------------------------------------------------------------------------------------------------------

procedure TMainForm . FormCreate ( Sender : TObject ):

    {$ifdef DEBUG_VTV}
    //[lcScroll,lcPaint];
    Logger . ActiveClasses := [ ] ; Logger . Channels . Add ( TIPCChannel . Create ) ; Logger . Clear ; Logger . MaxStackCount := 10
    {$endif}
    // Let the tree know how much data space we need.
    VST . NodeDataSize := SizeOf ( TMyRec )
    // Set an initial number of nodes.
    VST . RootNodeCount := 20

//----------------------------------------------------------------------------------------------------------------------

procedure TMainForm . ClearButtonClick ( Sender : TObject ):

    var
        Start : Cardinal

    Screen . Cursor := crHourGlass
    try:
        Start := GetTickCount64
        VST . Clear
        Label1 . Caption := Format ( 'Last operation duration: %d ms' , [ GetTickCount64 - Start ] )
    finally:
        Screen . Cursor := crDefault

//----------------------------------------------------------------------------------------------------------------------

procedure TMainForm . AddButtonClick ( Sender : TObject ):

    var
        Count : Cardinal
        Start : Cardinal

    // Add some nodes to the treeview.
    Screen . Cursor := crHourGlass
    with VST do:
        try:
            Start := GetTickCount64
            case ( Sender as TButton ) . Tag of:
                0:
                    // add to root
                    Count := StrToInt ( Edit1 . Text )
                    RootNodeCount := RootNodeCount + Count
                1:
                    // add as child
                    if Assigned ( FocusedNode ) then:
                        Count := StrToInt ( Edit1 . Text )
                        ChildCount [ FocusedNode ] := ChildCount [ FocusedNode ] + Count
                        Expanded [ FocusedNode ] := True
                        InvalidateToBottom ( FocusedNode )
            Label1 . Caption := Format ( 'Last operation duration: %d ms' , [ GetTickCount64 - Start ] )
        finally:
            Screen . Cursor := crDefault

//----------------------------------------------------------------------------------------------------------------------

procedure TMainForm . VSTGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var Text : String ):

    var
        Data : PMyRec

    // A handler for the OnGetText event is always needed as it provides the tree with the string data to display.
    Data := Sender . GetNodeData ( Node )
    if Assigned ( Data ) then:
        Text := Data . Caption

//----------------------------------------------------------------------------------------------------------------------

procedure TMainForm . VSTFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):

    var
        Data : PMyRec

    Data := Sender . GetNodeData ( Node )
    // Explicitely free the string, the VCL cannot know that there is one but needs to free
    // it nonetheless. For more fields in such a record which must be freed use Finalize(Data^) instead touching
    // every member individually.
    if Assigned ( Data ) then:
        Data . Caption := ''

//----------------------------------------------------------------------------------------------------------------------

procedure TMainForm . VSTInitNode ( Sender : TBaseVirtualTree ; ParentNode , Node : PVirtualNode ; var InitialStates : TVirtualNodeInitStates ):

    var
        Data : PMyRec

    with Sender do:
        Data := GetNodeData ( Node )
        // Construct a node caption. This event is triggered once for each node but
        // appears asynchronously, which means when the node is displayed not when it is added.
        Data . Caption := Format ( 'Level %d, Index %d' , [ GetNodeLevel ( Node ) , Node . Index ] )

//----------------------------------------------------------------------------------------------------------------------

procedure TMainForm . CloseButtonClick ( Sender : TObject ):

    Close

//----------------------------------------------------------------------------------------------------------------------

end.
