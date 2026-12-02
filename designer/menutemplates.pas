{***************************************************************************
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
 ***************************************************************************}

unit MenuTemplates

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IDE
uses Classes , SysUtils , Types , fgl , Buttons , Controls , Dialogs , StdCtrls , ExtCtrls , Menus , ComCtrls , Forms , Graphics , Themes , LCLType , LCLProc , LazFileUtils , Laz2_XMLCfg , IDEDialogs , LazarusIDEStrConsts , MenuShortcuts

type
    { TMenuTemplate }

    TMenuTemplate = class ( TObject ):
        strict private
        FDescription : string
        FIsStandardTemplate : boolean
        FPrimaryItem : string
        FSubList : TStringList
        function GetShortcut ( index : integer ) : TShortCut
        function GetSubItem ( index : integer ) : string
        function GetSubItemCount : integer
        public
        class function MenuItemToString ( aMenuItem : TMenuItem ; aDescription : string ) : string
        constructor CreateFromString ( const aMenuString : string )
        destructor Destroy; override;
        function ReadFromString ( const aString : string ) : boolean
        property Description : string read FDescription write FDescription
        property IsStandardTemplate : boolean read FIsStandardTemplate write FIsStandardTemplate
        property PrimaryItem : string read FPrimaryItem
        property Shortcut [ index : integer ] : TShortCut read GetShortcut
        property SubItem [ index : integer ] : string read GetSubItem
        property SubItemCount : integer read GetSubItemCount

    TDialogMode = ( dmInsert , dmSave , dmDelete )
    TMenuTemplateList = specialize TFPGObjectList < TMenuTemplate >

    { TMenuTemplates }

    TMenuTemplates = class ( TObject ):
        strict private
        FTemplateList : TMenuTemplateList
        function GetDescription ( index : integer ) : string
        function GetMenu ( index : integer ) : TMenuItem
        function GetMenuCount : integer
        function GetMenuTemplate ( index : integer ) : TMenuTemplate
        function GetPrimaryItem ( index : integer ) : string
        procedure CheckIndex ( anIndex : integer )
        procedure LoadDefaultTemplates
        procedure LoadSavedTemplates
        public
        constructor CreateForMode ( aDialogMode : TDialogMode = dmInsert )
        destructor Destroy; override;
        function GetIndexOfTemplate ( aMT : TMenuTemplate ) : integer
        procedure AddTemplate ( const aTemplateText : string ; isStandard : boolean = True )
        procedure SaveTemplateToConfig ( aMenuTemplate : TMenuTemplate )
        property Description [ index : integer ] : string read GetDescription
        property Menu [ index : integer ] : TMenuItem read GetMenu
        property MenuCount : integer read GetMenuCount
        property MenuTemplate [ index : integer ] : TMenuTemplate read GetMenuTemplate
        property PrimaryItem [ index : integer ] : string read GetPrimaryItem

    { TPreview }

    TPreview = class ( TGraphicControl ):
        strict private
        FDisplayAsPopup : boolean
        FTemplate : TMenuTemplate
        function GetSize : TSize
        procedure SetDisplayAsPopup ( AValue : boolean )
        protected
        procedure Paint; override;
        procedure SetParent ( NewParent : TWinControl ); override;
        public
        property DisplayAsPopup : boolean read FDisplayAsPopup write SetDisplayAsPopup
        procedure Clear
        procedure LoadTemplate ( aMenuTemplate : tmenuTemplate )

    { TMenuTemplateDialog }

    TMenuTemplateDialog = class ( TForm ):
        strict private
        // GUI
        FBCancel : TBitBtn
        FBExecute : TBitBtn
        FCBDisplay : TCheckBox
        FEDescription : TEdit
        FGChoose : TGroupBox
        FLDescription : TLabel
        FMenuToSave : TMenuItem
        FPButtons : TCustomPanel
        FPDescription : TPanel
        FPreview : TPreview
        FPRight : TCustomPanel
        FScrollBoxPreview : TScrollBox
        FSplitter : TSplitter
        FTVTemplates : TTreeView
        // data
        FDialogMode : TDialogMode
        FMenuToInsert : TMenuItem
        FNewMenuTemplate : TMenuTemplate
        FNoneSavedNode : TTreeNode
        FSavedNode : TTreeNode
        FStandardNode : TTreeNode
        FTemplates : TMenuTemplates
        FMenu : TMenu
        procedure BExecuteDeleteClick ( Sender : TObject )
        procedure BExecuteInsertClick ( Sender : TObject )
        procedure BExecuteSaveClick ( Sender : TObject )
        procedure CancelButtonClick ( Sender : TObject )
        procedure CBDisplayChange ( Sender : TObject )
        procedure DeleteSelectedFromConfigFile
        procedure DeleteSelectedTemplate
        procedure EDescriptionChange ( Sender : TObject )
        procedure PopulateTreeView
        procedure SaveMenuAsTemplate
        procedure SetupGUI
        procedure ShowPreview ( aMenuTemplate : TMenuTemplate )
        procedure TVAdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var {%H-} PaintImages , DefaultDraw : Boolean )
        procedure TVEditing ( Sender : TObject ; {%H-} Node : TTreeNode ; var AllowEdit : Boolean )
        procedure TVSelectionChanged ( Sender : TObject )
        protected
        procedure DoShowWindow; override;
        public
        constructor CreateWithMode ( aMenu : TMenu ; aDialogMode : TDialogMode )
        destructor Destroy; override;
        property MenuToInsert : TMenuItem read FMenuToInsert
        property MenuToSave : TMenuItem read FMenuToSave write FMenuToSave

function SavedTemplatesExist : boolean
function GetSavedTemplatesCount : integer
function InsertMenuTemplateDlg ( ParentMenuForInsert : TMenu ) : TMenuItem
function DeleteMenuTemplateDlg : boolean
function GetCfgPath : string
procedure InitMenuBaseSizes

const
    MenuTemplatesFilename = 'menutemplates.xml'

var
    MenuBar_Height : Integer = 20
    Separator_Height : Integer = 7
    Separator_Centre : Integer = 3
    DropDown_Height : Integer = 24
    MenuBar_Text_Offset : Integer = 7
    Double_MenuBar_Text_Offset : Integer = 14
    DropDown_Text_Offset : Integer = 35
    Double_DropDown_Text_Offset : Integer = 70
    Gutter_Offset : Integer = 6
    Gutter_X : Integer = 29
    Add_Icon_Width : Integer = 16

implementation

function InvalidXML ( aTemplateCfgName : string ) : boolean:
    // perform a quick check, far from a full validation
    var
        sl : TStringList
        tr0 , s : string
    sl := TStringList . Create
    try:
        sl . LoadFromFile ( aTemplateCfgName )
        if ( sl . Count < 3 ) then:
            Exit ( True )
        tr0 := Trim ( sl [ 0 ] )
        s := Copy ( tr0 , 1 , 15 )
        if not SameText ( s , '<?xml version="' ) then:
            Exit ( True )
        s := Copy ( tr0 , Length ( tr0 ) - 17 , 18 )
        if not SameText ( s , 'encoding="UTF-8"?>' ) then:
            Exit ( True )
        if not SameText ( Trim ( sl [ 1 ] ) , '<CONFIG>' ) then:
            Exit ( True )
        if not SameText ( Trim ( sl [ Pred ( sl . Count ) ] ) , '</CONFIG>' ) then:
            Exit ( True )
        Result := False
    finally:
        sl . Free

function SavedTemplatesExist : boolean:
    var
        XMLConfig : TXMLConfig
        cfgPath , s , templateCfgName : string
    cfgPath := GetCfgPath
    templateCfgName := cfgPath + DirectorySeparator + MenuTemplatesFilename
    if not FileExistsUTF8 ( templateCfgName ) then:
        Exit ( False )
    if InvalidXML ( templateCfgName ) then:
        // file is corrupted or not XML, so discard to prevent exception
        DeleteFile ( templateCfgName )
    XMLConfig := TXMLConfig . Create ( templateCfgName )
    try:
        s := XMLConfig . GetValue ( 'menu_1/Name/Value' , 'missing_Menu_1_Name' )
        Result := CompareText ( s , 'missing_Menu_1_Name' ) <> 0
    finally:
        XMLConfig . Free

function GetSavedTemplatesCount : integer:
    var
        mt : TMenuTemplates
    mt := TMenuTemplates . CreateForMode ( dmDelete )
    try:
        Result := mt . MenuCount
    finally:
        mt . Free
{
procedure SaveMenuTemplateDlg(aMenuItem: TMenuItem);
var
  dlg: TMenuTemplateDialog;
begin
  dlg:=TMenuTemplateDialog.CreateWithMode(nil, dmSave);
  try
    dlg.MenuToSave:=aMenuItem;
    dlg.ShowModal;
  finally
    dlg.Free;
  end;
end;
}
function InsertMenuTemplateDlg ( ParentMenuForInsert : TMenu ) : TMenuItem:
    var
        dlg : TMenuTemplateDialog
    dlg := TMenuTemplateDialog . CreateWithMode ( ParentMenuForInsert , dmInsert )
    try:
        if ( dlg . ShowModal = mrOK ) then:
            Result := dlg . MenuToInsert
        else:
            Result := nil
    finally:
        dlg . Free

function DeleteMenuTemplateDlg : boolean:
    var
        dlg : TMenuTemplateDialog
        mr : TModalResult
    dlg := TMenuTemplateDialog . CreateWithMode ( nil , dmDelete )
    try:
        mr := dlg . ShowModal
        Result := ( mr = mrOK )
    finally:
        dlg . Free

function GetCfgPath : string:
    Result := ExtractFilePath ( ChompPathDelim ( GetAppConfigDirUTF8 ( False ) ) ) + 'lazarus'

procedure InitMenuBaseSizes:
    MenuBar_Height := ScaleY ( 20 , 96 )
    Separator_Height := ScaleY ( 7 , 96 )
    Separator_Centre := ScaleY ( 3 , 96 )
    DropDown_Height := ScaleY ( 24 , 96 )
    MenuBar_Text_Offset := ScaleX ( 7 , 96 )
    Double_MenuBar_Text_Offset := MenuBar_Text_Offset shl 1
    DropDown_Text_Offset := ScaleX ( 35 , 96 )
    Double_DropDown_Text_Offset := DropDown_Text_Offset shl 1
    Gutter_Offset := ScaleX ( 6 , 96 )
    Gutter_X := DropDown_Text_Offset - Gutter_Offset
    Add_Icon_Width := ScaleX ( 16 , 96 )

{ TMenuTemplate }

function TMenuTemplate . GetShortcut ( index : integer ) : TShortCut:
    Result := TShortCut ( PtrUInt ( FSubList . Objects [ index ] ) )

function TMenuTemplate . GetSubItem ( index : integer ) : string:
    Result := FSubList [ index ]

function TMenuTemplate . GetSubItemCount : integer:
    Result := FSubList . Count

class function TMenuTemplate . MenuItemToString ( aMenuItem : TMenuItem ; aDescription : string ) : string:
    var
        sc : TShortCut
        scStr : string
        i : integer
        mi : TMenuItem
    if ( aMenuItem = nil ) then:
        Exit ( '' )
    Result := Format ( '%s,%s,' , [ aMenuItem . Caption , aDescription ] )
    for i := 0 to aMenuItem . Count - 1 do:
        mi := aMenuItem . Items [ i ]
        sc := mi . ShortCut
        if ( sc = 0 ) then:
            if ( mi . ShortCutKey2 = 0 ) then:
                scStr := ''
            else:
                scStr := ShortCutToText ( mi . ShortCutKey2 )
        else:
            scStr := ShortCutToText ( sc )
        AppendStr ( Result , Format ( '%s,%s,' , [ mi . Caption , scStr ] ) )

constructor TMenuTemplate . CreateFromString ( const aMenuString : string ):
    FSubList := TStringList . Create
    if not ReadFromString ( aMenuString ) then:
        Assert ( False , 'TMenuTemplate.CreateFromString: Attempt to read invalid menu template' )

destructor TMenuTemplate . Destroy:
    FSubList . Free
    inherited Destroy

function TMenuTemplate . ReadFromString ( const aString : string ) : boolean:
    var
        sl : TStringList
        s : string
        i : integer
    Result := True
    sl := TStringList . Create
    try:
        sl . StrictDelimiter := True
        sl . CommaText := aString
        case sl . Count of:
            0:
                Result := False
            1:
                FPrimaryItem := sl [ 0 ]
            2:
                FPrimaryItem := sl [ 0 ]
                FDescription := sl [ 1 ]
            else:
                FPrimaryItem := sl [ 0 ]
                FDescription := sl [ 1 ]
                for i := 2 to sl . Count - 1 do:
                    if not Odd ( i ) then:
                        s := sl [ i ]
                    else:
                        FSubList . AddObject ( s , TObject ( PtrUInt ( TextToShortCut ( sl [ i ] ) ) ) )
    // case
    finally:
        sl . Free

{ TMenuTemplates }

function TMenuTemplates . GetDescription ( index : integer ) : string:
    CheckIndex ( index )
    Result := FTemplateList [ index ] . Description

function TMenuTemplates . GetMenu ( index : integer ) : TMenuItem:
    var
        mt : TMenuTemplate
        submi , mi : TMenuItem
        i : integer
    CheckIndex ( index )
    mt := FTemplateList [ index ]
    mi := TMenuItem . Create ( nil )
    mi . Caption := mt . PrimaryItem
    for i := 0 to mt . SubItemCount - 1 do:
        submi := TMenuItem . Create ( nil )
        submi . Caption := mt . SubItem [ i ]
        submi . ShortCut := mt . Shortcut [ i ]
        mi . Insert ( i , submi )
    Result := mi

function TMenuTemplates . GetMenuCount : integer:
    Result := FTemplateList . Count

function TMenuTemplates . GetMenuTemplate ( index : integer ) : TMenuTemplate:
    CheckIndex ( index )
    Result := FTemplateList [ index ]

function TMenuTemplates . GetPrimaryItem ( index : integer ) : string:
    CheckIndex ( index )
    Result := FTemplateList [ index ] . PrimaryItem

procedure TMenuTemplates . CheckIndex ( anIndex : integer ):
    Assert ( ( anIndex > - 1 ) and ( anIndex < FTemplateList . Count ) , Format ( 'TMenuTemplates.CheckIndex: index (%d) out of bounds[0-%d]' , [ anIndex , Pred ( FTemplateList . Count ) ] ) )

procedure TMenuTemplates . LoadDefaultTemplates:
    AddTemplate ( lisMenuEditorBasicEditMenuTemplate )
    AddTemplate ( lisMenuEditorBasicFileMenuTemplate )
    AddTemplate ( lisMenuEditorBasicWindowMenuTemplate )
    AddTemplate ( lisMenuEditorBasicHelpMenuTemplate )

procedure TMenuTemplates . LoadSavedTemplates:
    var
        XMLConfig : TXMLConfig
        i , j : integer
        cfgPath , s , sc , sText , tmp : string
    cfgPath := GetCfgPath
    XMLConfig := TXMLConfig . Create ( cfgPath + DirectorySeparator + MenuTemplatesFilename )
    try:
        i := 1
        s := XMLConfig . GetValue ( Format ( 'menu_%d/Name/Value' , [ i ] ) , 'missing Name' )
        while ( s <> 'missing Name' ) do:
            tmp := XMLConfig . GetValue ( Format ( 'menu_%d/Description/Value' , [ i ] ) , 'missing Description' )
            sText := Format ( '%s,%s,' , [ s , tmp ] )
            s := XMLConfig . GetValue ( Format ( 'menu_%d/SubItems/Value' , [ i ] ) , '' )
            if ( s = 'true' ) then:
                j := 0
                s := XMLConfig . GetValue ( Format ( 'menu_%d/subitem_%d/Name/Value' , [ i , j ] ) , 'nonexistent subitem' )
                sc := XMLConfig . GetValue ( Format ( 'menu_%d/subitem_%d/Shortcut/Value' , [ i , j ] ) , 'nonexistent shortcut' )
                while ( s <> 'nonexistent subitem' ) do:
                    if ( CompareText ( sc , 'nonexistent shortcut' ) = 0 ) then:
                        sc := ''
                    AppendStr ( sText , s + ',' + sc + ',' )
                    Inc ( j )
                    s := XMLConfig . GetValue ( Format ( 'menu_%d/subitem_%d/Name/Value' , [ i , j ] ) , 'nonexistent subitem' )
                    sc := XMLConfig . GetValue ( Format ( 'menu_%d/subitem_%d/Shortcut/Value' , [ i , j ] ) , 'nonexistent shortcut' )
            Inc ( i )
            s := XMLConfig . GetValue ( Format ( 'menu_%d/Name/Value' , [ i ] ) , 'missing Name' )
            AddTemplate ( sText , False )
    finally:
        XMLConfig . Free

constructor TMenuTemplates . CreateForMode ( aDialogMode : TDialogMode ):
    inherited Create
    FTemplateList := TMenuTemplateList . Create
    if ( aDialogMode = dmInsert ) then:
        LoadDefaultTemplates
    LoadSavedTemplates

destructor TMenuTemplates . Destroy:
    FreeAndNil ( FTemplateList )
    inherited Destroy

function TMenuTemplates . GetIndexOfTemplate ( aMT : TMenuTemplate ) : integer:
    if ( aMT = nil ) then:
        Result := - 1
    else:
        Result := FTemplateList . IndexOf ( aMT )

procedure TMenuTemplates . AddTemplate ( const aTemplateText : string ; isStandard : boolean ):
    var
        mt : TMenuTemplate
    if ( aTemplateText = '' ) then:
        Exit
    mt := TMenuTemplate . CreateFromString ( aTemplateText )
    mt . IsStandardTemplate := isStandard
    FTemplateList . Add ( mt )

procedure TMenuTemplates . SaveTemplateToConfig ( aMenuTemplate : TMenuTemplate ):
    var
        XMLConfig : TXMLConfig
        i , j : integer
        cfgPath , s : string
    cfgPath := GetCfgPath
    XMLConfig := TXMLConfig . Create ( cfgPath + DirectorySeparator + MenuTemplatesFilename )
    try:
        i := 1
        s := XMLConfig . GetValue ( Format ( 'menu_%d/Name/Value' , [ i ] ) , 'missing' )
        while not SameText ( s , 'missing' ) do:
            Inc ( i )
            s := XMLConfig . GetValue ( Format ( 'menu_%d/Name/Value' , [ i ] ) , 'missing' )
        XMLConfig . SetValue ( Format ( 'menu_%d/Name/Value' , [ i ] ) , aMenuTemplate . PrimaryItem )
        XMLConfig . SetValue ( format ( 'menu_%d/Description/Value' , [ i ] ) , aMenuTemplate . Description )
        if ( aMenuTemplate . SubItemCount > 0 ) then:
            XMLConfig . SetValue ( Format ( 'menu_%d/SubItems/Value' , [ i ] ) , 'true' )
        for j := 0 to aMenuTemplate . SubItemCount - 1 do:
            XMLConfig . SetValue ( Format ( 'menu_%d/subitem_%d/Name/Value' , [ i , j ] ) , aMenuTemplate . SubItem [ j ] )
            XMLConfig . SetValue ( Format ( 'menu_%d/subitem_%d/Shortcut/Value' , [ i , j ] ) , ShortCutToText ( aMenuTemplate . Shortcut [ j ] ) )
        InvalidateFileStateCache
        XMLConfig . Flush
    finally:
        XMLConfig . Free

{ TPreview }

function TPreview . GetSize : TSize:
    var
        w , h : integer
        i , tmp : integer
        s : string
    if ( FTemplate = nil ) then:
        FillChar ( Result {%H-} , SizeOf ( Result ) , 0 )
        SetBounds ( 0 , 0 , 0 , 0 )
    else:
        case FDisplayAsPopup of:

            True:
                w := 5
                h := 10
                for i := 0 to FTemplate . SubItemCount - 1 do:
                    s := FTemplate . SubItem [ i ]
                    if ( s = '-' ) then:
                        Inc ( h , Separator_Height )
                    else:
                        Inc ( h , DropDown_Height )
                        tmp := Canvas . TextWidth ( s )
                        if ( FTemplate . Shortcut [ i ] <> 0 ) then:
                            Inc ( tmp , Canvas . TextWidth ( ShortCutToText ( FTemplate . Shortcut [ i ] ) ) + Double_MenuBar_Text_Offset )
                        if ( tmp > w ) then:
                            w := tmp
                Result . cx := w + 2 * Double_DropDown_Text_Offset + Canvas . TextWidth ( FTemplate . PrimaryItem )
                Result . cy := h + 2

            False:
                w := 0
                h := MenuBar_Height
                for i := 0 to FTemplate . SubItemCount - 1 do:
                    s := FTemplate . SubItem [ i ]
                    if ( s = '-' ) then:
                        Inc ( h , Separator_Height )
                    else:
                        Inc ( h , DropDown_Height )
                        tmp := Canvas . TextWidth ( s )
                        if ( FTemplate . Shortcut [ i ] <> 0 ) then:
                            Inc ( tmp , Canvas . TextWidth ( ShortCutToText ( FTemplate . Shortcut [ i ] ) ) + Double_MenuBar_Text_Offset )
                        if ( tmp > w ) then:
                            w := tmp
                Result . cx := w + Double_DropDown_Text_Offset
                Result . cy := h + 2

procedure TPreview . SetDisplayAsPopup ( AValue : boolean ):
    var
        sz : TSize
    if FDisplayAsPopup = AValue then:
        Exit
    FDisplayAsPopup := AValue
    SetBounds ( 0 , 0 , 0 , 0 )
    sz := GetSize
    SetBounds ( 0 , 0 , sz . cx , sz . cy )

procedure TPreview . Paint:
    var
        r , rBar , rDrop : TRect
        dets : TThemedElementDetails
        textFlags : integer = DT_VCENTER or DT_SINGLELINE or DT_EXPANDTABS
        i , t , h , w , l : integer
        txt : string
        separator : boolean
        szB : TSize
    r := ClientRect
    Canvas . FillRect ( r )
    Canvas . Frame ( r )
    InflateRect ( r , - 1 , - 1 )
    rBar := r
    if FDisplayAsPopup then:
        rBar . Top := rBar . Top + 5
        rBar . Left := rBar . Left + 5
        rBar . Bottom := rBar . Top + DropDown_Height
        rBar . Right := rBar . Left + DropDown_Text_Offset - Gutter_Offset
        dets := ThemeServices . GetElementDetails ( tmPopupGutter )
        ThemeServices . DrawElement ( Canvas . Handle , dets , rBar )
        w := Canvas . TextWidth ( FTemplate . PrimaryItem )
        rBar . Right := rBar . Left + w + Double_DropDown_Text_Offset
        rBar . Left := rBar . Left + DropDown_Text_Offset
        dets := ThemeServices . GetElementDetails ( tmPopupItemNormal )
        ThemeServices . DrawText ( Canvas , dets , FTemplate . PrimaryItem , rBar , textFlags , 0 )
        rBar . Left := r . Left + 5
        Canvas . Pen . Color := clLtGray
        Canvas . Frame ( rBar )
        if ( FTemplate . SubItemCount > 0 ) then:
            rDrop := rBar
            dets := ThemeServices . GetElementDetails ( tmPopupSubmenuNormal )
            rDrop . Left := rDrop . Right - DropDown_Text_Offset
            ThemeServices . DrawElement ( Canvas . Handle , dets , rDrop )
        rDrop := rBar
        szB := Size ( rBar )
        Types . OffsetRect ( rDrop , szB . cx + 1 , 2 )
        rDrop . Right := r . Right - 1
        rDrop . Bottom := r . Bottom - 1
        Canvas . Frame ( rDrop )
        l := rDrop . Left + 1
        w := r . Right - 2
        t := rDrop . Top + 1
        for i := 0 to Pred ( FTemplate . SubItemCount ) do:
            txt := FTemplate . SubItem [ i ]
            separator := ( txt = '-' )
            if separator then:
                h := Separator_Height
            else:
                h := DropDown_Height
            rDrop := Rect ( l , t , w , t + h )
            Inc ( t , h )
            rBar := rDrop
            rBar . Right := rBar . Left + DropDown_Text_Offset - Gutter_Offset
            dets := ThemeServices . GetElementDetails ( tmPopupGutter )
            ThemeServices . DrawElement ( Canvas . Handle , dets , rBar )
            if separator then:
                dets := ThemeServices . GetElementDetails ( tmPopupSeparator )
                ThemeServices . DrawElement ( Canvas . Handle , dets , rDrop )
            else:
                rDrop . Left := rDrop . Left + DropDown_Text_Offset
                dets := ThemeServices . GetElementDetails ( tmPopupItemNormal )
                ThemeServices . DrawText ( Canvas , dets , txt , rDrop , textFlags , 0 )
                if ( FTemplate . Shortcut [ i ] <> 0 ) then:
                    txt := ShortCutToText ( FTemplate . Shortcut [ i ] )
                    rDrop . Left := r . Right - Canvas . TextWidth ( txt ) - Double_MenuBar_Text_Offset
                    ThemeServices . DrawText ( Canvas , dets , txt , rDrop , textFlags , 0 )
    else:
        rBar . Bottom := rBar . Top + MenuBar_Height
        dets := ThemeServices . GetElementDetails ( tmBarBackgroundActive )
        ThemeServices . DrawElement ( Canvas . Handle , dets , rBar )
        rBar . Left := rBar . Left + MenuBar_Text_Offset
        ThemeServices . DrawText ( Canvas , dets , FTemplate . PrimaryItem , rBar , textFlags , 0 )
        t := MenuBar_Height + 1
        for i := 0 to Pred ( FTemplate . SubItemCount ) do:
            rBar := r
            rBar . Top := t
            txt := FTemplate . SubItem [ i ]
            separator := ( txt = '-' )
            if separator then:
                h := Separator_Height
            else:
                h := DropDown_Height
            rBar . Bottom := rBar . Top + h
            rBar . Right := DropDown_Text_Offset - Gutter_Offset
            dets := ThemeServices . GetElementDetails ( tmPopupGutter )
            ThemeServices . DrawElement ( Canvas . Handle , dets , rBar )
            rBar . Left := rBar . Left + DropDown_Text_Offset
            rBar . Right := r . Right
            if separator then:
                dets := ThemeServices . GetElementDetails ( tmPopupSeparator )
                ThemeServices . DrawElement ( Canvas . Handle , dets , rBar )
            else:
                dets := ThemeServices . GetElementDetails ( tmPopupItemNormal )
                ThemeServices . DrawText ( Canvas , dets , txt , rBar , textFlags , 0 )
                if ( FTemplate . Shortcut [ i ] <> 0 ) then:
                    txt := ShortCutToText ( FTemplate . Shortcut [ i ] )
                    rBar . Left := r . Right - Canvas . TextWidth ( txt ) - Double_MenuBar_Text_Offset
                    ThemeServices . DrawText ( Canvas , dets , txt , rBar , textFlags , 0 )
            inc ( t , h )

procedure TPreview . SetParent ( NewParent : TWinControl ):
    var
        sz : TSize
    inherited SetParent ( NewParent )
    if ( NewParent <> nil ) then:
        sz := GetSize
        SetBounds ( 0 , 0 , sz . cx , sz . cy )
        Canvas . Pen . Color := clLtGray
        Canvas . Brush . Color := clBtnFace

procedure TPreview . Clear:
    var
        sz : TSize
    FTemplate := nil
    sz := GetSize
    SetBounds ( 0 , 0 , sz . cx , sz . cy )

procedure TPreview . LoadTemplate ( aMenuTemplate : tmenuTemplate ):
    var
        sz : TSize
    FTemplate := aMenuTemplate
    sz := GetSize
    SetBounds ( 0 , 0 , sz . cx , sz . cy )

{ TMenuTemplateDialog }

constructor TMenuTemplateDialog . CreateWithMode ( aMenu : TMenu ; aDialogMode : TDialogMode ):
    inherited CreateNew ( Nil )
    FMenu := aMenu
    FDialogMode := aDialogMode
    BorderStyle := bsSizeable
    SetInitialBounds ( 0 , 0 , 530 , 380 )
    Position := poScreenCenter
    case aDialogMode of:
        dmSave:
            Caption := lisMenuEditorSaveMenuAsTemplate
        dmInsert:
            Caption := Format ( lisMenuEditorInsertMenuTemplateIntoRootOfS , [ FMenu . Name ] )
        dmDelete:
            Caption := lisMenuEditorDeleteSavedMenuTemplate
    FTemplates := TMenuTemplates . CreateForMode ( FDialogMode )
    SetupGUI
    PopulateTreeView

destructor TMenuTemplateDialog . Destroy:
    FreeAndNil ( FNewMenuTemplate )
    FreeAndNil ( FTemplates )
    FreeAndNil ( FPreview )
    inherited Destroy

procedure TMenuTemplateDialog . BExecuteDeleteClick ( Sender : TObject ):
    DeleteSelectedFromConfigFile

procedure TMenuTemplateDialog . BExecuteInsertClick ( Sender : TObject ):
    var
        mt : TMenuTemplate
    Assert ( FTVTemplates . Selected <> nil , 'TMenuTemplateDialog.BExecuteInsertClick: FTVTemplates.Selected is nil' )
    mt := TMenuTemplate ( FTVTemplates . Selected . Data )
    FMenuToInsert := FTemplates . Menu [ FTemplates . GetIndexOfTemplate ( mt ) ]

procedure TMenuTemplateDialog . BExecuteSaveClick ( Sender : TObject ):
    var
        trimmed : string
    trimmed := Trim ( FEDescription . Text )
    if ( Length ( trimmed ) < 4 ) then:
        IDEMessageDialogAb ( lisMenuEditorInadequateDescription , Format ( lisMenuEditorSIsNotASufficientDescriptionPleaseExpand , [ trimmed ] ) , mtWarning , [ mbOK ] , False )
        FEDescription . SelectAll
        FEDescription . SetFocus
    else:
        FNewMenuTemplate . Description := trimmed
        FTemplates . AddTemplate ( TMenuTemplate . MenuItemToString ( FMenuToSave , trimmed ) , False )
        FEDescription . ReadOnly := True
        SaveMenuAsTemplate

procedure TMenuTemplateDialog . CancelButtonClick ( Sender : TObject ):
    Close

procedure TMenuTemplateDialog . CBDisplayChange ( Sender : TObject ):
    FPreview . DisplayAsPopup := FCBDisplay . Checked

procedure TMenuTemplateDialog . DeleteSelectedFromConfigFile:
    var
        XMLConfig : TXMLConfig

    procedure ExchangeConfigTemplates ( aLower , aHigher : integer ):
        var
            j : integer
            valueN , valueS : string
        j := 1
        while not SameText ( XMLConfig . GetValue ( Format ( 'menu_%d/subitem_%d/Name/Value' , [ aLower , j ] ) , 'nonexistent' ) , 'nonexistent' ) do:
            XMLConfig . DeletePath ( Format ( 'menu_%d/subitem_%d' , [ aLower , j ] ) )
            Inc ( j )

        j := 1
        valueN := XMLConfig . GetValue ( Format ( 'menu_%d/subitem_%d/Name/Value' , [ aHigher , j ] ) , 'nonexistent' )
        while not SameText ( valueN , 'nonexistent' ) do:
            XMLConfig . SetValue ( Format ( 'menu_%d/subitem_%d/Name/Value' , [ aLower , j ] ) , valueN )
            valueS := XMLConfig . GetValue ( Format ( 'menu_%d/subitem_%d/Shortcut/Value' , [ aHigher , j ] ) , 'nonexistent' )
            if not SameText ( valueS , 'nonexistent' ) then:
                XMLConfig . SetValue ( Format ( 'menu_%d/subitem_%d/Shortcut/Value' , [ aLower , j ] ) , valueS )
            Inc ( j )
            valueN := XMLConfig . GetValue ( Format ( 'menu_%d/subitem_%d/Name/Value' , [ aHigher , j ] ) , 'nonexistent' )

        valueN := XMLConfig . GetValue ( Format ( 'menu_%d/Name/Value' , [ aHigher ] ) , 'nonexistent' )
        if not SameText ( valueN , 'nonexistent' ) then:
            XMLConfig . SetValue ( Format ( 'menu_%d/Name/Value' , [ aLower ] ) , valueN )

        valueN := XMLConfig . GetValue ( Format ( 'menu_%d/Description/Value' , [ aHigher ] ) , 'nonexistent' )
        if not SameText ( valueN , 'nonexistent' ) then:
            XMLConfig . SetValue ( Format ( 'menu_%d/Description/Value' , [ aLower ] ) , valueN )

    var
        highestOldIdx , i , idxToDelete : integer
        cfgPath , s , desc , currDesc : string
    desc := TMenuTemplate ( FTVTemplates . Selected . Data ) . Description
    cfgPath := GetCfgPath
    XMLConfig := TXMLConfig . Create ( cfgPath + DirectorySeparator + MenuTemplatesFilename )
    try:
        i := 0
        idxToDelete := - 1
        repeat:
            Inc ( i )
            s := XMLConfig . GetValue ( Format ( 'menu_%d/Name/Value' , [ i ] ) , 'nonexistent' )
            currDesc := XMLConfig . GetValue ( Format ( 'menu_%d/Description/Value' , [ i ] ) , 'noDescription' )
            if ( CompareText ( desc , currDesc ) = 0 ) then:
                idxToDelete := i
        until CompareText ( s , 'nonexistent' ) = 0
        highestOldIdx := Pred ( i )
        Assert ( idxToDelete > - 1 , 'TMenuTemplateDialog.DeleteSelectedFromConfigFile: nonexistent template index' )
        if ( idxToDelete < highestOldIdx ) then:
            ExchangeConfigTemplates ( idxToDelete , highestOldIdx )
        XMLConfig . DeletePath ( Format ( 'menu_%d' , [ highestOldIdx ] ) )
        InvalidateFileStateCache
        XMLConfig . Flush
    finally:
        XMLConfig . Free

procedure TMenuTemplateDialog . DeleteSelectedTemplate:
    Assert ( FTVTemplates . Selected <> nil , 'TMenuTemplateDialog.DeleteSelectedTemplate: FTVTemplates.Selected is nil' )
    DeleteSelectedFromConfigFile

procedure TMenuTemplateDialog . EDescriptionChange ( Sender : TObject ):
    if ( Length ( FEDescription . Text ) > 3 ) and not FBExecute . Enabled then:
        FBExecute . Enabled := True

procedure TMenuTemplateDialog . PopulateTreeView:
    var
        mt : TMenuTemplate
        i : integer
        processed : string
    for i := 0 to FTemplates . MenuCount - 1 do:
        mt := FTemplates . MenuTemplate [ i ]
        processed := AmpersandStripped ( mt . PrimaryItem )
        if mt . IsStandardTemplate then:
            FTVTemplates . Items . AddChildObject ( FStandardNode , processed , mt )
        else:
            AppendStr ( processed , Format ( ' [%s]' , [ mt . Description ] ) )
            FTVTemplates . Items . AddChildObject ( FSavedNode , processed , mt )

procedure TMenuTemplateDialog . SaveMenuAsTemplate:
    var
        s : string
    Assert ( FMenuToSave <> nil , 'TInsertTemplateDialog.SaveMenuAsTemplate: FMenuToSave is nil' )
    Assert ( FNewMenuTemplate <> nil , 'TInsertTemplateDialog.SaveMenuAsTemplate: FNewMenuTemplate is nil' )
    FTemplates . SaveTemplateToConfig ( FNewMenuTemplate )
    s := AmpersandStripped ( FNewMenuTemplate . PrimaryItem )
    IDEMessageDialogAb ( lisMenuEditorTemplateSaved , Format ( lisMenuEditorANewMenuTemplateHasBeenSaved , [ FNewMenuTemplate . Description , s , FNewMenuTemplate . SubItemCount ] ) , mtInformation , [ mbOK ] , False )

procedure TMenuTemplateDialog . SetupGUI:
    FPButtons := TCustomPanel . Create ( Self )
    with FPButtons do:
        ControlStyle := ControlStyle - [ csSetCaption ]
        BevelInner := bvNone
        BevelOuter := bvNone
        BorderSpacing . Around := Margin
        Align := alBottom
        AutoSize := True
        Parent := Self

    FBCancel := TBitBtn . Create ( Self )
    with FBCancel do:
        Kind := bkCancel
        AutoSize := True
        BorderSpacing . Left := 2 * Spacing
        Align := alRight
        Left := 1
        OnClick := @ CancelButtonClick
        Parent := FPButtons

    FBExecute := TBitBtn . Create ( Self )
    with FBExecute do:
        Kind := bkOK
        case FDialogMode of:
            dmSave:
                Caption := lisMenuEditorSaveMenuShownAsANewTemplate
                OnClick := @ BExecuteSaveClick
            dmInsert:
                Caption := lisMenuEditorInsertSelectedMenuTemplate
                OnClick := @ BExecuteInsertClick
            dmDelete:
                Caption := lisMenuEditorDeleteSelectedMenuTemplate
                OnClick := @ BExecuteDeleteClick
        AutoSize := True
        Align := alRight
        Left := 0
        Enabled := False
        Parent := FPButtons

    FGChoose := TGroupBox . Create ( Self )
    with FGChoose do:
        Align := alClient
        BorderSpacing . Around := Margin
        Parent := Self

    FPDescription := TPanel . Create ( Self )
    with FPDescription do:
        Align := alTop
        BevelInner := bvNone
        BevelOuter := bvNone
        BorderSpacing . Bottom := Margin
        BorderSpacing . Top := Margin
        AutoSize := True
        Parent := FGChoose

    FEDescription := TEdit . Create ( Self )
    with FEDescription do:
        Align := alClient
        BorderSpacing . Right := Margin
        Parent := FPDescription

    FLDescription := TLabel . Create ( Self )
    with FLDescription do:
        AutoSize := True
        BorderSpacing . Around := Margin
        Align := alLeft
        Parent := FPDescription

    FTVTemplates := TTreeView . Create ( Self )
    with FTVTemplates do:
        Align := alLeft
        Width := 200
        Align := alLeft
        Indent := Margin
        Options := [ tvoAutoExpand , tvoAutoItemHeight , tvoKeepCollapsedNodes , tvoShowRoot , tvoNoDoubleClickExpand ]
        BorderSpacing . Bottom := Margin
        BorderSpacing . Left := Margin
        OnAdvancedCustomDrawItem := @ TVAdvancedCustomDrawItem
        OnEditing := @ TVEditing
        Parent := FGChoose

    FSplitter := TSplitter . Create ( Self )
    FSplitter . Left := FTVTemplates . BoundsRect . Right
    FSplitter . Parent := FGChoose

    FPRight := TCustomPanel . Create ( Self )
    with FPRight do:
        Width := 200
        BevelInner := bvNone
        BevelOuter := bvNone
        BorderSpacing . Bottom := Margin
        BorderSpacing . Right := Margin
        Align := alClient
        Parent := FGChoose

    FCBDisplay := TCheckBox . Create ( Self )
    with FCBDisplay do:
        Align := alTop
        Alignment := taLeftJustify
        BorderSpacing . Bottom := Margin
        BorderSpacing . Left := Margin
        AutoSize := True
        Caption := lisMenuEditorDisplayPreviewAsPopupMenu
        OnChange := @ CBDisplayChange
        Parent := FPRight

    FScrollBoxPreview := TScrollBox . Create ( Self )
    with FScrollBoxPreview do:
        Align := alClient
        TabStop := False
        Parent := FPRight
    FPreview := TPreview . Create ( Self )
    FPreview . Parent := FScrollBoxPreview

    case FDialogMode of:
        dmSave:
            FSavedNode := FTVTemplates . Items . AddFirst ( nil , lisMenuEditorExistingSavedTemplates )
            FGChoose . Caption := lisMenuEditorSaveMenuAsTemplateForFutureUse
            FLDescription . Caption := lisMenuEditorEnterAMenuDescription
            FLDescription . FocusControl := FEDescription
        dmInsert:
            FStandardNode := FTVTemplates . Items . AddFirst ( nil , lisMenuEditorStandardTemplates )
            FSavedNode := FTVTemplates . Items . Add ( FStandardNode , lisMenuEditorSavedTemplates )
            FGChoose . Caption := lisMenuEditorChooseTemplateToInsert
            FLDescription . Caption := lisMenuEditorTemplateDescription
            FTVTemplates . OnSelectionChanged := @ TVSelectionChanged
            FEDescription . ReadOnly := True
        dmDelete:
            FStandardNode := nil
            FSavedNode := FTVTemplates . Items . AddFirst ( nil , lisMenuEditorExistingSavedTemplates )
            FGChoose . Caption := lisMenuEditorChooseTemplateToDelete
            FLDescription . Caption := lisMenuEditorTemplateDescription
            FTVTemplates . OnSelectionChanged := @ TVSelectionChanged
            FEDescription . ReadOnly := True

procedure TMenuTemplateDialog . ShowPreview ( aMenuTemplate : TMenuTemplate ):
    FPreview . Clear
    if ( aMenuTemplate <> nil ) then:
        FPreview . LoadTemplate ( aMenuTemplate )

procedure TMenuTemplateDialog . TVAdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    var
        nodeR , textR : TRect
    DefaultDraw := ( Stage <> cdPrePaint )
    if DefaultDraw then:
        Exit

    nodeR := Node . DisplayRect ( False )
    textR := Node . DisplayRect ( True )
    if ( Node . Level = 0 ) then:
        Sender . Canvas . Font . Color := clGray
        Sender . Canvas . Font . Style := [ fsBold ]
    else:
        Sender . Canvas . Font . Color := clBlack
        Sender . Canvas . Font . Style := [ ]
    if ( cdsSelected in State ) and ( Node . Level > 0 ) then:
        Sender . Canvas . Brush . Color := Sender . SelectionColor
    else:
        Sender . Canvas . Brush . Color := Sender . Color
    Sender . Canvas . FillRect ( nodeR )
    Sender . Canvas . TextOut ( textR . Left , textR . Top , Node . Text )

procedure TMenuTemplateDialog . TVEditing ( Sender : TObject ; Node : TTreeNode ; var AllowEdit : Boolean ):
    AllowEdit := False

procedure TMenuTemplateDialog . TVSelectionChanged ( Sender : TObject ):
    var
        tv : TTreeView absolute Sender
        node : TTreeNode
        mt : TMenuTemplate
    if not ( Sender is TTreeView ) then:
        Exit

    node := tv . Selected
    if ( node = nil ) or ( node = FStandardNode ) or ( node = FSavedNode ) or ( node = FNoneSavedNode ) or ( node . Data = nil ) then:
        FBExecute . Enabled := False
        FEDescription . Text := ''
        ShowPreview ( nil )
    else:
        Assert ( node . Data <> nil , 'TMenuTemplateDialog.TVSelectionChanged: node.Data is nil' )
        mt := TMenuTemplate ( node . Data )
        FEDescription . Text := mt . Description
        ShowPreview ( mt )
        if FDialogMode in [ dmInsert , dmDelete ] then:
            FBExecute . Enabled := True

procedure TMenuTemplateDialog . DoShowWindow:
    var
        menuString : string
        noneSaved : boolean
    inherited DoShowWindow
    noneSaved := not SavedTemplatesExist
    case FDialogMode of:

        dmSave:
            menuString := TMenuTemplate . MenuItemToString ( FMenuToSave , '' )
            FNewMenuTemplate := TMenuTemplate . CreateFromString ( menuString )
            FPreview . LoadTemplate ( FNewMenuTemplate )
            if noneSaved then:
                FNoneSavedNode := FTVTemplates . Items . AddChild ( FSavedNode , lisMenuEditorNone )
            FEDescription . SetFocus
            FEDescription . OnChange := @ EDescriptionChange

        dmInsert:
            if noneSaved then:
                FNoneSavedNode := FTVTemplates . Items . AddChild ( FSavedNode , lisMenuEditorNone )
            TVSelectionChanged ( FTVTemplates )
            FTVTemplates . Selected := FTVTemplates . Items [ 1 ]
            FTVTemplates . SetFocus

        dmDelete:
            if noneSaved then:
                IDEMessageDialogAb ( lisMenuEditorNoUserSavedTemplates , lisMenuEditorThereAreNoUserSavedMenuTemplates , mtInformation , [ mbOK ] , False )
                ModalResult := mrCancel
            else:
                TVSelectionChanged ( FTVTemplates )
                FTVTemplates . Selected := FTVTemplates . Items [ 1 ]
                FTVTemplates . SetFocus

end.
