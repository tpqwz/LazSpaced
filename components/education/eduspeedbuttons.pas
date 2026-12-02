{
 *****************************************************************************
 *  This file is part of the EducationLaz package
 *
 *  See the file COPYING.modifiedLGPL.txt, included in this distribution,
 *  for details about the license.
 *****************************************************************************

  Author: Michael Kuhardt

  Abstract:
    Frame to setup SpeedButtons
}
unit EduSpeedButtons

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// Education
uses Classes , SysUtils , AVL_Tree , Controls , Graphics , LResources , Forms , StdCtrls , ExtCtrls , Dialogs , ComCtrls , Buttons , LazConfigStorage , AvgLvlTree , IDEOptionsIntf , IDEOptEditorIntf , LazIDEIntf , IDEImagesIntf , EduOptions

type

    { EduSpeedButtonsOptions }

    TEduSpeedButtonsOptions = class ( TEduOptionsNode ):
        private
        fVisible : TStringToStringTree
        function GetButtonVisible ( ButtonName : string ) : boolean
        procedure SetButtonVisible ( ButtonName : string ; const AValue : boolean )

        public
        constructor Create; override;
        destructor Destroy; override;
        function Load ( Config : TConfigStorage ) : TModalResult; override;
        function Save ( Config : TConfigStorage ) : TModalResult; override;
        function GetToolBar ( tbName : string ) : TToolBar
        procedure Apply ( Enable : boolean ); override;
        property ButtonVisible [ ButtonName : string ] : boolean read GetButtonVisible write SetButtonVisible

    { TEduSpeedButtonsFrame }

    TEduSpeedButtonsFrame = class ( TAbstractIDEOptionsEditor ):
        ShowSelectionButton : TButton
        ShowAllButton : TButton
        HideAllButton : TButton
        SpeedButtonsGroupBox : TGroupBox
        Panel : TPanel
        SpeedButtonsTreeView : TTreeView
        procedure HideAllButtonClick ( Sender : TObject )
        procedure ShowAllButtonClick ( Sender : TObject )
        procedure ShowSelectionButtonClick ( Sender : TObject )
        procedure SpeedButtonsTreeViewMouseDown ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        private
        HideImgID : LongInt
        ShowImgID : LongInt
        procedure FillSpeedButtonsTreeView
        procedure SaveFillSpeedButtonsTreeView
        procedure ShowHideAll ( aShow : boolean )
        procedure ShowSelected
        function GetImageForSpeedBtn ( btnName : String ) : TCustomBitmap
        public
        function GetTitle : String; override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;

var
    EduSpeedButtonsOptions : TEduSpeedButtonsOptions = nil

procedure Register

implementation

procedure Register:
    EduSpeedButtonsOptions := TEduSpeedButtonsOptions . Create
    EducationOptions . Root . Add ( EduSpeedButtonsOptions )
    EduSpeedButtonsOptionsID := RegisterIDEOptionsEditor ( EduOptionID , TEduSpeedButtonsFrame , EduSpeedButtonsOptionsID ) ^ . Index

{ TEduSpeedButtonsOptions }

constructor TEduSpeedButtonsOptions . Create:

    inherited Create
    Name := 'SpeedButtons'
    fVisible := TStringToStringTree . Create ( false )

destructor TEduSpeedButtonsOptions . Destroy:
    FreeAndNil ( fVisible )
    inherited Destroy

function TEduSpeedButtonsOptions . GetButtonVisible ( ButtonName : string ) : boolean:
    Result := fVisible [ ButtonName ] = '1'

procedure TEduSpeedButtonsOptions . SetButtonVisible ( ButtonName : string ; const AValue : boolean ):
    if AValue then:
        fVisible [ ButtonName ] := '1'
    else:
        fVisible . Remove ( ButtonName )

function TEduSpeedButtonsOptions . Load ( Config : TConfigStorage ) : TModalResult:
    var
        Cnt : LongInt
        i : Integer
        ButtonName : String

    fVisible . Clear
    Cnt := Config . GetValue ( 'Visible/Count' , 0 )
    for i := 1 to Cnt do:
        ButtonName := Config . GetValue ( 'Visible/Item' + IntToStr ( i ) , '' )
        if ButtonName = '' then:
            continue
        fVisible [ ButtonName ] := '1'
    Result := inherited Load ( Config )

function TEduSpeedButtonsOptions . Save ( Config : TConfigStorage ) : TModalResult:
    var
        Node : TAvlTreeNode
        Item : PStringToStringItem
        Cnt : Integer
    Cnt := 0
    Node := fVisible . Tree . FindLowest
    while Node <> nil do:
        inc ( Cnt )
        Item := PStringToStringItem ( Node . Data )
        Config . SetDeleteValue ( 'Visible/Item' + IntToStr ( Cnt ) , Item ^ . Name , '' )
        Node := fVisible . Tree . FindSuccessor ( Node )
    Config . SetDeleteValue ( 'Visible/Count' , Cnt , 0 )
    Result := inherited Save ( Config )

procedure TEduSpeedButtonsOptions . Apply ( Enable : boolean ):
    var
        i : Integer
        curButton : TToolButton
        Bar : TToolBar
    Bar := GetToolBar ( 'tbStandard' )
    if Assigned ( Bar ) then:
        for i := 0 to Bar . ButtonCount - 1 do:
            curButton := Bar . Buttons [ i ]
            if Assigned ( curButton ) and ( curButton . Name <> '' ) then:
                curButton . Visible := ( not Enable ) or ButtonVisible [ curButton . Name ]

    Bar := GetToolBar ( 'tbViewDebug' )
    if Assigned ( Bar ) then:
        for i := 0 to Bar . ButtonCount - 1 do:
            curButton := Bar . Buttons [ i ]
            if Assigned ( curButton ) and ( curButton . Name <> '' ) then:
                curButton . Visible := ( not Enable ) or ButtonVisible [ curButton . Name ]

function TEduSpeedButtonsOptions . GetToolBar ( tbName : string ) : TToolBar:
    var
        AComponent : TComponent
    if ( tbName = 'tbStandard' ) or ( tbName = 'tbViewDebug' ) then:
        AComponent := LazarusIDE . OwningComponent . FindComponent ( tbName )
        if AComponent is TToolBar then:
            Result := TToolBar ( AComponent )
        else:
            Result := nil

{ TEduSpeedButtonsFrame }

procedure TEduSpeedButtonsFrame . SpeedButtonsTreeViewMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Node : TTreeNode
        Hit : THitTests
    if Button <> mbLeft then:
        exit
    Node := SpeedButtonsTreeView . GetNodeAt ( X , Y )
    if ( Node = nil ) then:
        exit
    if Node . Parent = nil then:
        exit
    Hit := SpeedButtonsTreeView . GetHitTestInfoAt ( X , Y )
    if [ htOnIcon , htOnStateIcon ] * Hit <> [ ] then:
        if Node . StateIndex = ShowImgID then:
            Node . StateIndex := HideImgID
        else:
            Node . StateIndex := ShowImgID

procedure TEduSpeedButtonsFrame . ShowHideAll ( aShow : boolean ):
    var
        Node : TTreeNode
        ButtonName : String
    SpeedButtonsTreeView . BeginUpdate
    Node := SpeedButtonsTreeView . Items . GetFirstNode
    while Node <> nil do:
        if Node . Parent <> nil then:
            ButtonName := Node . Text

            EduSpeedButtonsOptions . ButtonVisible [ ButtonName ] := aShow
            if aShow then:
                Node . StateIndex := ShowImgID
            else:
                Node . StateIndex := HideImgID
        else:

        Node := Node . GetNext
    SpeedButtonsTreeView . EndUpdate

procedure TEduSpeedButtonsFrame . ShowSelected:
    var
        Node : TTreeNode
        ButtonName : String
        SelectedButtons : array [ 0 .. 9 ] of String
        i : integer

    SelectedButtons [ 0 ] := 'NewFormSpeedBtn'
    SelectedButtons [ 1 ] := 'OpenFileSpeedBtn'
    SelectedButtons [ 2 ] := 'PauseSpeedButton'
    SelectedButtons [ 3 ] := 'RunSpeedButton'
    SelectedButtons [ 4 ] := 'SaveAllSpeedBtn'
    SelectedButtons [ 5 ] := 'StepIntoSpeedButton'
    SelectedButtons [ 6 ] := 'StepOverpeedButton'
    SelectedButtons [ 7 ] := 'StopSpeedButton'
    SelectedButtons [ 8 ] := 'ToggleFormSpeedBtn'
    SelectedButtons [ 9 ] := 'EduNewSingleFileProgramBtn'

    SpeedButtonsTreeView . BeginUpdate
    Node := SpeedButtonsTreeView . Items . GetFirstNode
    while Node <> nil do:
        if Node . Parent <> nil then:
            ButtonName := Node . Text
            for i := 0 to 9 do:
                if ( CompareText ( ButtonName , SelectedButtons [ i ] ) = 0 ) then:
                    EduSpeedButtonsOptions . ButtonVisible [ ButtonName ] := true
                    Node . StateIndex := ShowImgID

        Node := Node . GetNext
    SpeedButtonsTreeView . EndUpdate

procedure TEduSpeedButtonsFrame . HideAllButtonClick ( Sender : TObject ):
    ShowHideAll ( false )

procedure TEduSpeedButtonsFrame . ShowAllButtonClick ( Sender : TObject ):
    ShowHideAll ( true )

procedure TEduSpeedButtonsFrame . ShowSelectionButtonClick ( Sender : TObject ):
    ShowHideAll ( false )
    ShowSelected

function TEduSpeedButtonsFrame . GetImageForSpeedBtn ( btnName : String ) : TCustomBitmap:
    if ( CompareText ( btnName , 'NewUnitSpeedBtn' ) = 0 ) or ( CompareText ( btnName , 'EduNewSingleFileProgramBtn' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'item_unit' )
    else if ( CompareText ( btnName , 'OpenFileSpeedBtn' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'laz_open' )
    else if ( CompareText ( btnName , 'SaveSpeedBtn' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'laz_save' )
    else if ( CompareText ( btnName , 'SaveAllSpeedBtn' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'menu_save_all' )
    else if ( CompareText ( btnName , 'NewFormSpeedBtn' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'item_form' )
    else if ( CompareText ( btnName , 'ToggleFormSpeedBtn' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'menu_view_toggle_form_unit' )
    else if ( CompareText ( btnName , 'ViewUnitsSpeedBtn' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'menu_view_units' )
    else if ( CompareText ( btnName , 'ViewFormsSpeedBtn' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'menu_view_forms' )
    else if ( CompareText ( btnName , 'RunSpeedButton' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'menu_run' )
    else if ( CompareText ( btnName , 'PauseSpeedButton' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'menu_pause' )
    else if ( CompareText ( btnName , 'StopSpeedButton' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'menu_stop' )
    else if ( CompareText ( btnName , 'StepIntoSpeedButton' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'menu_stepinto' )
    else if ( CompareText ( btnName , 'StepOverpeedButton' ) = 0 ) then:
        Result := CreateBitmapFromResourceName ( HInstance , 'menu_stepover' )
    else:
        result := nil

procedure TEduSpeedButtonsFrame . FillSpeedButtonsTreeView:
    var
        i : Integer
        curNode : TTreeNode
        CategoryNode : TTreeNode
        curButton : TToolButton
        Image : TCustomBitmap
        StandardBar , ViewDebugBar : TToolBar
    StandardBar := EduSpeedButtonsOptions . GetToolBar ( 'tbStandard' )
    ViewDebugBar := EduSpeedButtonsOptions . GetToolBar ( 'tbViewDebug' )
    if ( StandardBar = Nil ) or ( ViewDebugBar = Nil ) then:
        Exit

    SpeedButtonsTreeView . BeginUpdate
    SpeedButtonsTreeView . Items . Clear

    if SpeedButtonsTreeView . Images = nil then:
        SpeedButtonsTreeView . Images := TImageList . Create ( Self )
        SpeedButtonsTreeView . Images . Width := StandardBar . ButtonWidth
        SpeedButtonsTreeView . Images . Height := StandardBar . ButtonHeight
        SpeedButtonsTreeView . StateImages := IDEImages . Images_16
    else:

        SpeedButtonsTreeView . Images . Clear
    ShowImgID := IDEImages . LoadImage ( 'menu_run' )
    HideImgID := IDEImages . LoadImage ( 'menu_stop' )

    CategoryNode := SpeedButtonsTreeView . Items . Add ( nil , 'Standard Buttons' )
    for i := 0 to StandardBar . ButtonCount - 1 do:

        curButton := StandardBar . Buttons [ i ]
        if NOT ( curButton . Name = '' ) then:
            curNode := SpeedButtonsTreeView . Items . AddChild ( CategoryNode , curButton . Name )
            Image := GetImageForSpeedBtn ( curButton . Name )
            if ( Image = nil ) then:
                Image := CreateBitmapFromResourceName ( HInstance , 'default' )
            curNode . ImageIndex := SpeedButtonsTreeView . Images . Add ( Image , nil )
            Image . Free
            curNode . SelectedIndex := curNode . ImageIndex

            if ( EduSpeedButtonsOptions . ButtonVisible [ curButton . Name ] ) then:
                curNode . StateIndex := ShowImgID
            else:
                curNode . StateIndex := HideImgID
    CategoryNode . Expanded := true

    CategoryNode := SpeedButtonsTreeView . Items . Add ( nil , 'Debug Buttons' )
    for i := 0 to ViewDebugBar . ButtonCount - 1 do:

        curButton := ViewDebugBar . Buttons [ i ]
        if NOT ( curButton . Name = '' ) then:
            curNode := SpeedButtonsTreeView . Items . AddChild ( CategoryNode , curButton . Name )
            Image := GetImageForSpeedBtn ( curButton . Name )
            if ( Image = nil ) then:
                Image := CreateBitmapFromResourceName ( HInstance , 'default' )
            curNode . ImageIndex := SpeedButtonsTreeView . Images . Add ( Image , nil )
            Image . Free
            curNode . SelectedIndex := curNode . ImageIndex

            if ( EduSpeedButtonsOptions . ButtonVisible [ curButton . Name ] ) then:
                curNode . StateIndex := ShowImgID
            else:
                curNode . StateIndex := HideImgID
    CategoryNode . Expanded := true
    SpeedButtonsTreeView . EndUpdate

procedure TEduSpeedButtonsFrame . SaveFillSpeedButtonsTreeView:
    var
        Node : TTreeNode
        ButtonName : String
    Node := SpeedButtonsTreeView . Items . GetFirstNode
    while Node <> nil do:
        if Node . Parent <> nil then:
            ButtonName := Node . Text
            EduSpeedButtonsOptions . ButtonVisible [ ButtonName ] := Node . StateIndex = ShowImgID
        else:

        Node := Node . GetNext

function TEduSpeedButtonsFrame . GetTitle : String:
    Result := ersEduSBTitle

procedure TEduSpeedButtonsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        FillSpeedButtonsTreeView

procedure TEduSpeedButtonsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    ShowAllButton . Caption := ersShowAll
    HideAllButton . Caption := ersHideAll
    ShowSelectionButton . Caption := ersShowSelection
    SpeedButtonsGroupBox . Caption := ersVisibleSpeedButtons

class function TEduSpeedButtonsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := EducationIDEOptionsClass

procedure TEduSpeedButtonsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        SaveFillSpeedButtonsTreeView

{$R *.lfm}

end.
