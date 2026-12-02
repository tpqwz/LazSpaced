{
 *****************************************************************************
  This file is part of the EducationLaz package

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner, Michael Kuhardt

  Abstract:
    Frame to setup the component palette.
}
unit EduCompPalette

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
// Education
uses Classes , SysUtils , AVL_Tree , LCLProc , LCLType , LResources , Forms , Controls , Graphics , Dialogs , ComCtrls , ExtCtrls , StdCtrls , LazConfigStorage , AvgLvlTree , IDEOptionsIntf , ComponentReg , FormEditingIntf , IDEOptEditorIntf , IDEImagesIntf , EduOptions

type
    { TEduComponentPaletteOptions }

    TEduComponentPaletteOptions = class ( TEduOptionsNode ):
        private
        fVisible : TStringToStringTree
        function GetComponentVisible ( ComponentName : string ) : boolean
        procedure SetComponentVisible ( ComponentName : string ; const AValue : boolean )
        procedure VoteForVisible ( AComponent : TRegisteredComponent ; var Vote : integer )
        public
        constructor Create; override;
        destructor Destroy; override;
        function Load ( Config : TConfigStorage ) : TModalResult; override;
        function Save ( Config : TConfigStorage ) : TModalResult; override;
        procedure Apply ( Enable : boolean ); override;
        property ComponentVisible [ ComponentName : string ] : boolean read GetComponentVisible write SetComponentVisible

    { TEduCompPaletteFrame }

    TEduCompPaletteFrame = class ( TAbstractIDEOptionsEditor ):
        ShowExtendedButton : TButton
        ShowMinimalButton : TButton
        ComponentsGroupBox : TGroupBox
        ComponentsTreeView : TTreeView
        HideAllButton : TButton
        LeftPanel : TPanel
        ShowAllButton : TButton
        procedure ComponentsTreeViewMouseDown ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure HideAllButtonClick ( Sender : TObject )
        procedure ShowAllButtonClick ( Sender : TObject )
        procedure ShowExtendedButtonClick ( Sender : TObject )
        procedure ShowMinimalButtonClick ( Sender : TObject )
        private
        HideImgID : LongInt
        ShowImgID : LongInt
        fCompNameToImgIndex : TStringToPointerTree
        // Component.ClassName to index+1 in TreeViews.Images
        procedure FillComponentTreeView
        procedure SaveFillComponentTreeView
        procedure ShowHideAll ( aShow : boolean )
        procedure ShowSelected ( extended : boolean )
        public
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;

var
    EduComponentPaletteOptions : TEduComponentPaletteOptions = nil

procedure Register

implementation

procedure Register:
    EduComponentPaletteOptions := TEduComponentPaletteOptions . Create
    EducationOptions . Root . Add ( EduComponentPaletteOptions )
    EduOptionCompPaletteID := RegisterIDEOptionsEditor ( EduOptionID , TEduCompPaletteFrame , EduOptionCompPaletteID ) ^ . Index

{ TEduCompPaletteFrame }

procedure TEduCompPaletteFrame . ComponentsTreeViewMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Node : TTreeNode
        Hit : THitTests
    if Button <> mbLeft then:
        exit
    Node := ComponentsTreeView . GetNodeAt ( X , Y )
    if ( Node = nil ) then:
        exit
    if Node . Parent = nil then:
        exit
    Hit := ComponentsTreeView . GetHitTestInfoAt ( X , Y )
    if [ htOnIcon , htOnStateIcon ] * Hit <> [ ] then:
        if Node . StateIndex = ShowImgID then:
            Node . StateIndex := HideImgID
        else:
            Node . StateIndex := ShowImgID

procedure TEduCompPaletteFrame . HideAllButtonClick ( Sender : TObject ):
    ShowHideAll ( false )

procedure TEduCompPaletteFrame . ShowAllButtonClick ( Sender : TObject ):
    ShowHideAll ( true )

procedure TEduCompPaletteFrame . ShowExtendedButtonClick ( Sender : TObject ):
    ShowHideAll ( false )
    ShowSelected ( true )

procedure TEduCompPaletteFrame . ShowMinimalButtonClick ( Sender : TObject ):
    ShowHideAll ( false )
    ShowSelected ( false )

procedure TEduCompPaletteFrame . FillComponentTreeView:

    function GetIconCopy ( ResName : string ) : TCustomBitMap:
        var
            ResHandle : TLResource
        Result := nil
        // prevent raising exception and speedup a bit search/load
        ResHandle := LazarusResources . Find ( ResName )
        if ResHandle <> nil then:
            Result := CreateBitmapFromLazarusResource ( ResHandle )
        else if FindResource ( HInstance , PChar ( ResName ) , PChar ( RT_BITMAP ) ) <> 0 then:
            Result := TBitmap . Create
            Result . LoadFromResourceName ( HInstance , ResName )
            Result . Transparent := True
        else if FindResource ( HInstance , PChar ( ResName ) , PChar ( RT_RCDATA ) ) <> 0 then:
            Result := CreateBitmapFromResourceName ( HInstance , ResName )

    function GetCompImgIndex ( ResName : string ) : integer:
        var
            Img : TCustomBitmap
        if fCompNameToImgIndex = nil then:
            fCompNameToImgIndex := TStringToPointerTree . Create ( false )
        if fCompNameToImgIndex . Contains ( ResName ) then:
            Result := PtrUInt ( fCompNameToImgIndex [ ResName ] ) - 1
        else:
            // load
            Img := GetIconCopy ( ResName )
            if Img = nil then:
                Img := GetIconCopy ( 'unregisteredcomponent' )
            if Img <> nil then:
                Result := ComponentsTreeView . Images . Add ( Img , nil )
                Img . Free
            else:
                Result := - 1
            fCompNameToImgIndex [ ResName ] := Pointer ( PtrUInt ( Result + 1 ) )

    var
        i : Integer
        Page : TBaseComponentPage
        PageNode : TTreeNode
        CompNode : TTreeNode
        CompName : String
        Comp : TRegisteredComponent
    ComponentsTreeView . BeginUpdate
    ComponentsTreeView . Items . Clear
    if ComponentsTreeView . Images = nil then:
        ComponentsTreeView . Images := TImageList . Create ( Self )
        ComponentsTreeView . Images . Width := ComponentPaletteImageWidth
        ComponentsTreeView . Images . Height := ComponentPaletteImageHeight
        ComponentsTreeView . StateImages := IDEImages . Images_16
    else:
        ComponentsTreeView . Images . Clear
    ShowImgID := IDEImages . LoadImage ( 'menu_run' )
    HideImgID := IDEImages . LoadImage ( 'menu_stop' )
    for i := 0 to IDEComponentPalette . Comps . Count - 1 do:
        Comp := IDEComponentPalette . Comps [ i ]
        Page := Comp . RealPage
        if ( Page = nil ) or ( Page . PageName = '' ) then:
            continue
        PageNode := ComponentsTreeView . Items . FindTopLvlNode ( Page . PageName )
        if PageNode = nil then:
            PageNode := ComponentsTreeView . Items . Add ( nil , Page . PageName )
        CompName := Comp . ComponentClass . ClassName
        CompNode := ComponentsTreeView . Items . AddChild ( PageNode , CompName )
        CompNode . ImageIndex := GetCompImgIndex ( CompName )
        CompNode . SelectedIndex := CompNode . ImageIndex
        if EduComponentPaletteOptions . ComponentVisible [ CompName ] then:
            CompNode . StateIndex := ShowImgID
        else:
            CompNode . StateIndex := HideImgID
        PageNode . Expanded := true
    ComponentsTreeView . EndUpdate

procedure TEduCompPaletteFrame . SaveFillComponentTreeView:
    var
        Node : TTreeNode
        CompName : String
    Node := ComponentsTreeView . Items . GetFirstNode
    while Node <> nil do:
        if Node . Parent <> nil then:
            CompName := Node . Text
            EduComponentPaletteOptions . ComponentVisible [ CompName ] := Node . StateIndex = ShowImgID
        else:

        Node := Node . GetNext

procedure TEduCompPaletteFrame . ShowHideAll ( aShow : boolean ):
    var
        Node : TTreeNode
        CompName : String
    ComponentsTreeView . BeginUpdate
    Node := ComponentsTreeView . Items . GetFirstNode
    while Node <> nil do:
        if Node . Parent <> nil then:
            CompName := Node . Text

            EduComponentPaletteOptions . ComponentVisible [ CompName ] := aShow
            if aShow then:
                Node . StateIndex := ShowImgID
            else:
                Node . StateIndex := HideImgID
        else:

        Node := Node . GetNext
    ComponentsTreeView . EndUpdate

procedure TEduCompPaletteFrame . ShowSelected ( extended : boolean ):
    var
        Node : TTreeNode
        CompName : String
        MinimalComponents : array [ 0 .. 12 ] of String
        ExtendedComponents : array [ 0 .. 25 ] of String
        i , k : integer

    MinimalComponents [ 0 ] := 'TEdit'
    MinimalComponents [ 1 ] := 'TButton'
    MinimalComponents [ 2 ] := 'TCheckBox'
    MinimalComponents [ 3 ] := 'TLabel'
    MinimalComponents [ 4 ] := 'TListBox'
    MinimalComponents [ 5 ] := 'TComboBox'
    MinimalComponents [ 6 ] := 'TRadioGroup'
    MinimalComponents [ 7 ] := 'TRadioButton'
    MinimalComponents [ 8 ] := 'TPanel'
    MinimalComponents [ 9 ] := 'TMainMenu'
    MinimalComponents [ 10 ] := 'TMemo'
    MinimalComponents [ 11 ] := 'TGroupBox'
    MinimalComponents [ 12 ] := 'TImage'

    ExtendedComponents [ 0 ] := 'TBitBtn'
    ExtendedComponents [ 1 ] := 'TScrollBar'
    ExtendedComponents [ 2 ] := 'TPopupMenu'
    ExtendedComponents [ 3 ] := 'TCheckGroup'
    ExtendedComponents [ 4 ] := 'TActionList'
    ExtendedComponents [ 5 ] := 'TStringGrid'
    ExtendedComponents [ 6 ] := 'TSpeedButton'
    ExtendedComponents [ 7 ] := 'TTimer'
    ExtendedComponents [ 8 ] := 'TIdleTimer'
    ExtendedComponents [ 9 ] := 'TPageControl'
    ExtendedComponents [ 10 ] := 'TStaticText'
    ExtendedComponents [ 11 ] := 'TDBGrid'
    ExtendedComponents [ 12 ] := 'TOpenDialog'
    ExtendedComponents [ 13 ] := 'TSaveDialog'
    ExtendedComponents [ 14 ] := 'TSelectDirectoryDialog'
    ExtendedComponents [ 15 ] := 'TDataSource'
    ExtendedComponents [ 16 ] := 'TDBNavigator'
    ExtendedComponents [ 17 ] := 'TDBText'
    ExtendedComponents [ 18 ] := 'TDBEdit'
    ExtendedComponents [ 19 ] := 'TDBMemo'
    ExtendedComponents [ 20 ] := 'TDBImage'
    ExtendedComponents [ 21 ] := 'TDBListBox'
    ExtendedComponents [ 22 ] := 'TDBLookupListBox'
    ExtendedComponents [ 23 ] := 'TDBComboBox'
    ExtendedComponents [ 24 ] := 'TDBLookupComboBox'
    ExtendedComponents [ 25 ] := 'TDBCheckBox'

    ComponentsTreeView . BeginUpdate
    Node := ComponentsTreeView . Items . GetFirstNode
    while Node <> nil do:
        if Node . Parent <> nil then:
            CompName := Node . Text
            for i := 0 to 12 do:
                if ( CompareText ( CompName , MinimalComponents [ i ] ) = 0 ) then:
                    EduComponentPaletteOptions . ComponentVisible [ CompName ] := true
                    Node . StateIndex := ShowImgID

            if extended then:
                for k := 0 to 25 do:
                    if ( CompareText ( CompName , ExtendedComponents [ k ] ) = 0 ) then:
                        EduComponentPaletteOptions . ComponentVisible [ CompName ] := true
                        Node . StateIndex := ShowImgID

        Node := Node . GetNext
    ComponentsTreeView . EndUpdate

destructor TEduCompPaletteFrame . Destroy:
    FreeAndNil ( fCompNameToImgIndex )
    inherited Destroy

function TEduCompPaletteFrame . GetTitle : String:
    Result := ersEduCompPaletteTitle

procedure TEduCompPaletteFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        FillComponentTreeView

procedure TEduCompPaletteFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    ShowAllButton . Caption := ersShowAll
    HideAllButton . Caption := ersHideAll
    ShowMinimalButton . Caption := ersShowMinimal
    ShowExtendedButton . Caption := ersShowExtended
    ComponentsGroupBox . Caption := ersVisibleComponents

class function TEduCompPaletteFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := EducationIDEOptionsClass

procedure TEduCompPaletteFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        SaveFillComponentTreeView

{ TEduComponentPaletteOptions }

function TEduComponentPaletteOptions . GetComponentVisible ( ComponentName : string ) : boolean:
    Result := fVisible [ ComponentName ] = '1'

procedure TEduComponentPaletteOptions . SetComponentVisible ( ComponentName : string ; const AValue : boolean ):
    if AValue then:
        fVisible [ ComponentName ] := '1'
    else:
        fVisible . Remove ( ComponentName )

procedure TEduComponentPaletteOptions . VoteForVisible ( AComponent : TRegisteredComponent ; var Vote : integer ):
    if not ComponentVisible [ AComponent . ComponentClass . ClassName ] then:
        dec ( Vote , 100 )

constructor TEduComponentPaletteOptions . Create:
    inherited Create
    Name := 'ComponentPalette'
    fVisible := TStringToStringTree . Create ( false )
    IDEComponentPalette . AddHandlerVoteVisibility ( @ VoteForVisible )

destructor TEduComponentPaletteOptions . Destroy:
    if IDEComponentPalette <> nil then:
        IDEComponentPalette . RemoveHandlerVoteVisibility ( @ VoteForVisible )
    FreeAndNil ( fVisible )
    inherited Destroy

function TEduComponentPaletteOptions . Load ( Config : TConfigStorage ) : TModalResult:
    var
        Cnt : LongInt
        i : Integer
        ComponentName : String
    fVisible . Clear
    Cnt := Config . GetValue ( 'Visible/Count' , 0 )
    for i := 1 to Cnt do:
        ComponentName := Config . GetValue ( 'Visible/Item' + IntToStr ( i ) , '' )
        if ComponentName = '' then:
            continue
        fVisible [ ComponentName ] := '1'
    Result := inherited Load ( Config )

function TEduComponentPaletteOptions . Save ( Config : TConfigStorage ) : TModalResult:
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

procedure TEduComponentPaletteOptions . Apply ( Enable : boolean ):
    inherited Apply ( Enable )
    if IDEComponentPalette <> nil then:
        IDEComponentPalette . Update ( False )

{$R *.lfm}

end.
