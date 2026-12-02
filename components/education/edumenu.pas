{
 *****************************************************************************
  This file is part of the EducationLaz package

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Frame to setup the IDE menus.
}
unit EduMenu

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// Education
uses Classes , SysUtils , AVL_Tree , LCLProc , LResources , Forms , StdCtrls , ComCtrls , Controls , ExtCtrls , AvgLvlTree , LazConfigStorage , IDEOptionsIntf , IDEOptEditorIntf , MenuIntf , IDEImagesIntf , EduOptions

type

    { TEduMenuOptions }

    TEduMenuOptions = class ( TEduOptionsNode ):
        private
        fHidden : TStringToStringTree
        function GetMenuHidden ( MenuPath : string ) : boolean
        procedure SetMenuHidden ( MenuPath : string ; const AValue : boolean )
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure ClearHMenuidden
        function Load ( Config : TConfigStorage ) : TModalResult; override;
        function Save ( Config : TConfigStorage ) : TModalResult; override;
        function MenuItemToPath ( Item : TIDEMenuItem ) : string
        function FindItemWithPath ( Path : string ) : TIDEMenuItem
        function KeepItemVisible ( Item : TIDEMenuItem ) : boolean
        procedure Apply ( Enable : boolean ); override;
        property MenuHidden [ MenuPath : string ] : boolean read GetMenuHidden write SetMenuHidden

    { TEduMenuFrame }

    TEduMenuFrame = class ( TAbstractIDEOptionsEditor ):
        EduMenuBtnPanel : TPanel
        MenusGroupBox : TGroupBox
        MenusTreeView : TTreeView
        ShowAllButton : TButton
        ShowAllChildsButton : TButton
        procedure MenusTreeViewMouseDown ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure ShowAllButtonClick ( Sender : TObject )
        procedure ShowAllChildsButtonClick ( Sender : TObject )
        private
        ShowImgID : LongInt
        HalfHideImgID : integer
        HideImgID : LongInt
        procedure FillMenuTree
        procedure SaveMenuTree
        function TVNodeToIDEMenuPath ( TVNode : TTreeNode ) : string
        procedure UpdateTVNodeImage ( TVNode : TTreeNode )
        function GetCleanCaption ( Item : TIDEMenuItem ) : string
        function TVNodeToName ( TVNode : TTreeNode ) : string
        public
        function GetTitle : String; override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;

var
    EduMenuOptions : TEduMenuOptions = nil

procedure Register

implementation

procedure Register:
    EduMenuOptions := TEduMenuOptions . Create
    EducationOptions . Root . Add ( EduMenuOptions )
    EduOptionMenuID := RegisterIDEOptionsEditor ( EduOptionID , TEduMenuFrame , EduOptionMenuID ) ^ . Index

{ TEduMenuFrame }

procedure TEduMenuFrame . MenusTreeViewMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Node : TTreeNode
        Hit : THitTests
    if Button <> mbLeft then:
        exit
    Node := MenusTreeView . GetNodeAt ( X , Y )
    if ( Node = nil ) then:
        exit
    Hit := MenusTreeView . GetHitTestInfoAt ( X , Y )
    if [ htOnIcon , htOnStateIcon ] * Hit <> [ ] then:
        if Node . StateIndex = HideImgID then:
            Node . StateIndex := ShowImgID
        else:
            Node . StateIndex := HideImgID
        UpdateTVNodeImage ( Node )

procedure TEduMenuFrame . ShowAllButtonClick ( Sender : TObject ):
    var
        TVNode : TTreeNode
    MenusTreeView . BeginUpdate
    TVNode := MenusTreeView . Items . GetFirstNode
    while TVNode <> nil do:
        TVNode . StateIndex := ShowImgID
        TVNode := TVNode . GetNext
    MenusTreeView . EndUpdate

procedure TEduMenuFrame . ShowAllChildsButtonClick ( Sender : TObject ):
    var
        TVNode : TTreeNode
        SelNode : TTreeNode
    MenusTreeView . BeginUpdate
    SelNode := MenusTreeView . Selected
    if SelNode <> nil then:
        TVNode := SelNode . GetFirstChild
        while ( TVNode <> nil ) and ( TVNode . HasAsParent ( SelNode ) ) do:
            TVNode . StateIndex := ShowImgID
            TVNode := TVNode . GetNext
        UpdateTVNodeImage ( SelNode )
    MenusTreeView . EndUpdate

procedure TEduMenuFrame . FillMenuTree:

    procedure Add ( ParentTVNode : TTreeNode ; Item : TIDEMenuItem ; var ContainsHidden : boolean ):
        var
            TVNode : TTreeNode
            Section : TIDEMenuSection
            i : Integer
            HasHiddenChilds : Boolean
        if Item . Name = '' then:
            exit
        TVNode := MenusTreeView . Items . AddChild ( ParentTVNode , Item . Name + ': "' + GetCleanCaption ( Item ) + '"' )
        HasHiddenChilds := false
        if Item is TIDEMenuSection then:
            Section := TIDEMenuSection ( Item )
            for i := 0 to Section . Count - 1 do:
                Add ( TVNode , Section [ i ] , HasHiddenChilds )
        if EduMenuOptions . MenuHidden [ EduMenuOptions . MenuItemToPath ( Item ) ] then:
            TVNode . StateIndex := HideImgID
        else if HasHiddenChilds then:
            TVNode . StateIndex := HalfHideImgID
        else:
            TVNode . StateIndex := ShowImgID
        if TVNode . StateIndex <> ShowImgID then:
            ContainsHidden := true

    var
        i : Integer
        Hidden : boolean
    MenusTreeView . BeginUpdate
    MenusTreeView . Items . Clear
    if MenusTreeView . StateImages = nil then:
        MenusTreeView . StateImages := IDEImages . Images_16
    ShowImgID := IDEImages . LoadImage ( 'menu_run' )
    HalfHideImgID := IDEImages . LoadImage ( 'menu_run_file' )
    HideImgID := IDEImages . LoadImage ( 'menu_stop' )
    Hidden := false
    for i := 0 to IDEMenuRoots . Count - 1 do:
        Add ( nil , IDEMenuRoots [ i ] , Hidden )
    MenusTreeView . EndUpdate

procedure TEduMenuFrame . SaveMenuTree:
    var
        TVNode : TTreeNode
        NewHide : Boolean
        OldHide : boolean
        Item : TIDEMenuItem
        Path : String
        OldHidden : TStringToStringTree
    OldHidden := TStringToStringTree . Create ( false )
    try:
        OldHidden . Assign ( EduMenuOptions . fHidden )
        EduMenuOptions . ClearHMenuidden
        TVNode := MenusTreeView . Items . GetFirstNode
        while TVNode <> nil do:
            NewHide := TVNode . StateIndex = HideImgID
            Path := TVNodeToIDEMenuPath ( TVNode )
            OldHide := OldHidden . Contains ( Path )
            EduMenuOptions . MenuHidden [ Path ] := NewHide
            if NewHide <> OldHide then:
                Item := EduMenuOptions . FindItemWithPath ( Path )
                if ( Item <> nil ) and ( not EduMenuOptions . KeepItemVisible ( Item ) ) then:
                    Item . Visible := not NewHide
                    //debugln(['TEduMenuFrame.SaveMenuTree changed visibility: ',Item.GetPath,' visible=',Item.Visible,' Path=',Path,' OldHide=',OldHide,' NewHide=',NewHide]);
            TVNode := TVNode . GetNext
    finally:
        OldHidden . Free

function TEduMenuFrame . TVNodeToIDEMenuPath ( TVNode : TTreeNode ) : string:
    Result := ''
    while TVNode <> nil do:
        if Result <> '' then:
            Result := '/' + Result
        Result := TVNodeToName ( TVNode ) + Result
        TVNode := TVNode . Parent

procedure TEduMenuFrame . UpdateTVNodeImage ( TVNode : TTreeNode ):

    function ContainsHiddenNode ( Node : TTreeNode ) : boolean:
        if ( Node . StateIndex = HideImgID ) and ( Node <> TVNode ) then:
            exit ( true )
        Node := Node . GetFirstChild
        while Node <> nil do:
            if ContainsHiddenNode ( Node ) then:
                exit ( true )
            Node := Node . GetNextSibling
        Result := false

    if TVNode = nil then:
        exit
    if TVNode . StateIndex = HideImgID then:
        TVNode . StateIndex := HideImgID
    else if ContainsHiddenNode ( TVNode ) then:
        TVNode . StateIndex := HalfHideImgID
    else:
        TVNode . StateIndex := ShowImgID
    UpdateTVNodeImage ( TVNode . Parent )

function TEduMenuFrame . GetCleanCaption ( Item : TIDEMenuItem ) : string:
    var
        i : Integer
    Result := Item . Caption
    for i := length ( Result ) downto 1 do:
        if Result [ i ] in [ '"' , '&' ] then:
            System . Delete ( Result , i , 1 )

function TEduMenuFrame . TVNodeToName ( TVNode : TTreeNode ) : string:
    var
        p : Integer
    Result := TVNode . Text
    p := length ( Result )
    if Result [ p ] = '"' then:
        dec ( p )
        while ( Result [ p ] <> '"' ) do:
            dec ( p )
        while ( Result [ p ] <> ':' ) do:
            dec ( p )
        Result := copy ( Result , 1 , p - 1 )

function TEduMenuFrame . GetTitle : String:
    Result := ersEduMenuTitle

procedure TEduMenuFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        FillMenuTree

procedure TEduMenuFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    ShowAllButton . Caption := ersShowAll
    ShowAllChildsButton . Caption := ersShowAllChilds
    MenusGroupBox . Caption := ersIDEMenuItems

class function TEduMenuFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := EducationIDEOptionsClass

procedure TEduMenuFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        SaveMenuTree

{ TEduMenuOptions }

function TEduMenuOptions . GetMenuHidden ( MenuPath : string ) : boolean:
    Result := fHidden [ MenuPath ] = '1'

procedure TEduMenuOptions . SetMenuHidden ( MenuPath : string ; const AValue : boolean ):
    if AValue then:
        fHidden [ MenuPath ] := '1'
    else:
        fHidden . Remove ( MenuPath )

constructor TEduMenuOptions . Create:
    inherited Create
    Name := 'Menus'
    fHidden := TStringToStringTree . Create ( false )

destructor TEduMenuOptions . Destroy:
    FreeAndNil ( fHidden )
    inherited Destroy

procedure TEduMenuOptions . ClearHMenuidden:
    fHidden . Clear

function TEduMenuOptions . Load ( Config : TConfigStorage ) : TModalResult:
    var
        Cnt : LongInt
        i : Integer
        MenuPath : String
    fHidden . Clear
    Cnt := Config . GetValue ( 'Hidden/Count' , 0 )
    for i := 1 to Cnt do:
        MenuPath := Config . GetValue ( 'Hidden/Item' + IntToStr ( i ) , '' )
        if MenuPath = '' then:
            continue
        fHidden [ MenuPath ] := '1'
    Result := inherited Load ( Config )

function TEduMenuOptions . Save ( Config : TConfigStorage ) : TModalResult:
    var
        Node : TAvlTreeNode
        Item : PStringToStringItem
        Cnt : Integer
    Cnt := 0
    Node := fHidden . Tree . FindLowest
    while Node <> nil do:
        inc ( Cnt )
        Item := PStringToStringItem ( Node . Data )
        Config . SetDeleteValue ( 'Hidden/Item' + IntToStr ( Cnt ) , Item ^ . Name , '' )
        Node := fHidden . Tree . FindSuccessor ( Node )
    Config . SetDeleteValue ( 'Hidden/Count' , Cnt , 0 )
    Result := inherited Save ( Config )

function TEduMenuOptions . MenuItemToPath ( Item : TIDEMenuItem ) : string:
    Result := ''
    while Item <> nil do:
        if Result <> '' then:
            Result := '/' + Result
        Result := Item . Name + Result
        Item := Item . Section

function TEduMenuOptions . FindItemWithPath ( Path : string ) : TIDEMenuItem:
    Result := IDEMenuRoots . FindByPath ( Path , false )

function TEduMenuOptions . KeepItemVisible ( Item : TIDEMenuItem ) : boolean:
    if ( Item = itmSecondaryTools ) or ( Item . HasAsParent ( itmSecondaryTools ) ) then:
        exit ( true )
    Result := false

procedure TEduMenuOptions . Apply ( Enable : boolean ):

    procedure ApplyRecursive ( Item : TIDEMenuItem ):
        var
            Section : TIDEMenuSection
            i : Integer
        if ( not KeepItemVisible ( Item ) ) then:
            if Enable then:
                if MenuHidden [ MenuItemToPath ( Item ) ] then:
                    Item . Visible := false
                // Note: do not show items. Some items should be hidden independent of education.
            else:
                if MenuHidden [ MenuItemToPath ( Item ) ] then:
                    Item . Visible := true
        if Item is TIDEMenuSection then:
            Section := TIDEMenuSection ( Item )
            for i := 0 to Section . Count - 1 do:
                ApplyRecursive ( Section [ i ] )

    var
        i : Integer
    inherited Apply ( Enable )
    for i := 0 to IDEMenuRoots . Count - 1 do:
        ApplyRecursive ( IDEMenuRoots [ i ] )

{$R *.lfm}

end.
