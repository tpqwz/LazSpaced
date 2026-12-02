{
 *****************************************************************************
 *                              QtWSStdCtrls.pp                              * 
 *                              ---------------                              * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit QtWSStdCtrls

{$mode objfpc}
{$H+}

interface

{$I qtdefines.inc}

// Bindings
// RTL
// LCL
// Widgetset
uses qt5 , qtprivate , qtwidgets , qtproc , QtWsControls , Classes , Types , SysUtils , math , StdCtrls , Controls , Forms , LCLType , WSProc , WSStdCtrls , WSLCLClasses

type

    { TQtWSScrollBar }

    TQtWSScrollBar = class ( TWSScrollBar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetKind ( const AScrollBar : TCustomScrollBar ; const AIsHorizontal : Boolean ); override;
        class procedure SetParams ( const AScrollBar : TCustomScrollBar ); override;
        class procedure ShowHide ( const AWinControl : TWinControl ); override;

    { TQtWSCustomGroupBox }

    TQtWSCustomGroupBox = class ( TWSCustomGroupBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetDefaultClientRect ( const AWinControl : TWinControl ; const aLeft , aTop , aWidth , aHeight : integer ; var aClientRect : TRect ) : boolean; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;

    { TQtWSGroupBox }

    TQtWSGroupBox = class ( TWSGroupBox ):
        published

    { TQtWSCustomComboBox }

    TQtWSCustomComboBox = class ( TWSCustomComboBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetDroppedDown ( const ACustomComboBox : TCustomComboBox ) : Boolean; override;
        class function GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class function GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings; override;
        class function GetMaxLength ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class function GetSelStart ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class function GetSelLength ( const ACustomComboBox : TCustomComboBox ) : integer; override;
        class procedure SetSelStart ( const ACustomComboBox : TCustomComboBox ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ); override;
        class procedure SetArrowKeysTraverseList ( const ACustomComboBox : TCustomComboBox ; NewTraverseList : boolean ); override;
        class procedure SetDropDownCount ( const ACustomComboBox : TCustomComboBox ; NewCount : Integer ); override;
        class procedure SetDroppedDown ( const ACustomComboBox : TCustomComboBox ; ADroppedDown : Boolean ); override;
        class procedure SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ); override;
        class procedure SetMaxLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ); override;
        class procedure SetStyle ( const ACustomComboBox : TCustomComboBox ; NewStyle : TComboBoxStyle ); override;
        class procedure SetReadOnly ( const ACustomComboBox : TCustomComboBox ; NewReadOnly : boolean ); override;
        class procedure SetTextHint ( const ACustomComboBox : TCustomComboBox ; const ATextHint : string ); override;
        class procedure Sort ( const ACustomComboBox : TCustomComboBox ; AList : TStrings ; IsSorted : boolean ); override;
        class function GetItemHeight ( const ACustomComboBox : TCustomComboBox ) : Integer; override;
        class procedure SetItemHeight ( const ACustomComboBox : TCustomComboBox ; const AItemHeight : Integer ); override;

    { TQtWSComboBox }

    TQtWSComboBox = class ( TWSComboBox ):
        published

    { TQtWSCustomListBox }

    TQtWSCustomListBox = class ( TWSCustomListBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetIndexAtXY ( const ACustomListBox : TCustomListBox ; X , Y : integer ) : integer; override;
        class function GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer; override;
        class function GetItemRect ( const ACustomListBox : TCustomListBox ; Index : integer ; var ARect : TRect ) : boolean; override;
        class function GetScrollWidth ( const ACustomListBox : TCustomListBox ) : Integer; override;
        class function GetSelCount ( const ACustomListBox : TCustomListBox ) : integer; override;
        class function GetSelected ( const ACustomListBox : TCustomListBox ; const AIndex : integer ) : boolean; override;
        class function GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings; override;
        class function GetTopIndex ( const ACustomListBox : TCustomListBox ) : integer; override;
        class procedure SelectItem ( const ACustomListBox : TCustomListBox ; AIndex : integer ; ASelected : boolean ); override;
        class procedure SetBorder ( const ACustomListBox : TCustomListBox ); override;
        class procedure SetColumnCount ( const ACustomListBox : TCustomListBox ; ACount : Integer ); override;
        class procedure SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ); override;
        class procedure SetScrollWidth ( const ACustomListBox : TCustomListBox ; const AScrollWidth : Integer ); override;
        class procedure SetSelectionMode ( const ACustomListBox : TCustomListBox ; const AExtendedSelect , AMultiSelect : boolean ); override;
        class procedure SetSorted ( const ACustomListBox : TCustomListBox ; AList : TStrings ; ASorted : boolean ); override;
        class procedure SetStyle ( const ACustomListBox : TCustomListBox ); override;
        class procedure SetTopIndex ( const ACustomListBox : TCustomListBox ; const NewTopIndex : integer ); override;

    { TQtWSListBox }

    TQtWSListBox = class ( TWSListBox ):
        published

    { TQtWSCustomEdit }

    TQtWSCustomEdit = class ( TWSCustomEdit ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure SetAlignment ( const ACustomEdit : TCustomEdit ; const AAlignment : TAlignment ); override;
        class function GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint; override;
        class function GetCanUndo ( const ACustomEdit : TCustomEdit ) : Boolean; override;
        class procedure SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ); override;
        class procedure SetEchoMode ( const ACustomEdit : TCustomEdit ; NewMode : TEchoMode ); override;
        class procedure SetMaxLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        class procedure SetNumbersOnly ( const ACustomEdit : TCustomEdit ; NewNumbersOnly : Boolean ); override;
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ); override;
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; override;
        class procedure SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        //class procedure SetPasswordChar(const ACustomEdit: TCustomEdit; NewChar: char); override;
        class procedure SetTextHint ( const ACustomEdit : TCustomEdit ; const ATextHint : string ); override;
        class procedure Cut ( const ACustomEdit : TCustomEdit ); override;
        class procedure Copy ( const ACustomEdit : TCustomEdit ); override;
        class procedure Paste ( const ACustomEdit : TCustomEdit ); override;
        class procedure Undo ( const ACustomEdit : TCustomEdit ); override;

    { TQtWSCustomMemo }

    TQtWSCustomMemo = class ( TWSCustomMemo ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure AppendText ( const ACustomMemo : TCustomMemo ; const AText : string ); override;
        class function GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings; override;
        class procedure SetAlignment ( const ACustomEdit : TCustomEdit ; const AAlignment : TAlignment ); override;
        class procedure SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ); override;
        class procedure SetScrollbars ( const ACustomMemo : TCustomMemo ; const NewScrollbars : TScrollStyle ); override;
        class procedure SetWantReturns ( const ACustomMemo : TCustomMemo ; const NewWantReturns : boolean ); override;
        class procedure SetWantTabs ( const ACustomMemo : TCustomMemo ; const NewWantTabs : boolean ); override;
        class procedure SetWordWrap ( const ACustomMemo : TCustomMemo ; const NewWordWrap : boolean ); override;

    { TQtWSEdit }

    TQtWSEdit = class ( TWSEdit ):
        published

    { TQtWSMemo }

    TQtWSMemo = class ( TWSMemo ):
        published

    { TQtWSButtonControl }

    TQtWSButtonControl = class ( TWSButtonControl ):
        published

    { TQtWSButton }

    TQtWSButton = class ( TWSButton ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetDefault ( const AButton : TCustomButton ; ADefault : Boolean ); override;
        class procedure SetShortcut ( const AButton : TCustomButton ; const ShortCutK1 , ShortCutK2 : TShortcut ); override;

    { TQtWSCustomCheckBox }

    TQtWSCustomCheckBox = class ( TWSCustomCheckBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ); override;
        class procedure SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ); override;
        class procedure SetAlignment ( const ACustomCheckBox : TCustomCheckBox ; const NewAlignment : TLeftRight ); override;
        class procedure ShowHide ( const AWinControl : TWinControl ); override;
        class function RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState; override;

    { TQtWSCheckBox }

    TQtWSCheckBox = class ( TWSCheckBox ):
        published

    { TQtWSToggleBox }

    TQtWSToggleBox = class ( TWSToggleBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ); override;
        class procedure SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ); override;
        class function RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState; override;

    { TQtWSRadioButton }

    TQtWSRadioButton = class ( TWSRadioButton ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ); override;
        class procedure SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ); override;
        class function RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState; override;

    { TQtWSCustomStaticText }

    TQtWSCustomStaticText = class ( TWSCustomStaticText ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetAlignment ( const ACustomStaticText : TCustomStaticText ; const NewAlignment : TAlignment ); override;
        class procedure SetStaticBorderStyle ( const ACustomStaticText : TCustomStaticText ; const NewBorderStyle : TStaticBorderStyle ); override;

    { TQtWSStaticText }

    TQtWSStaticText = class ( TWSStaticText ):
        published

implementation
uses qtint , LCLProc , LazUTF8

const
    QtMaxEditLength = 32767
    WordWrapMap : array [ Boolean ] of QTextEditLineWrapMode = ( QTextEditNoWrap , QTextEditWidgetWidth )

    StaticBorderFrameShapeMap : array [ TStaticBorderStyle ] of QFrameShape = ( QFrameNoFrame , QFrameStyledPanel , QFramePanel )

    StaticBorderFrameShadowMap : array [ TStaticBorderStyle ] of QFrameShadow = ( QFramePlain , QFramePlain , QFrameSunken )

    { TQtWSScrollBar }

    {------------------------------------------------------------------------------
  Method: TQtWSCustomScrollBar.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSScrollBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtScrollBar : TQtScrollBar
    QtScrollBar := TQtScrollBar . Create ( AWinControl , AParams )

    QtScrollBar . AttachEvents

    case TScrollBar ( AWinControl ) . Kind of:
        sbHorizontal:
            QtScrollBar . SetOrientation ( QtHorizontal )
        sbVertical:
            QtScrollBar . SetOrientation ( QtVertical )

    Result := TLCLHandle ( QtScrollbar )

class procedure TQtWSScrollBar . SetKind ( const AScrollBar : TCustomScrollBar ; const AIsHorizontal : Boolean ):
    var
        QtScrollBar : TQtScrollBar
    if not WSCheckHandleAllocated ( AScrollBar , 'SetKind' ) then:
        Exit
    QtScrollBar := TQtScrollBar ( AScrollBar . Handle )
    QtScrollBar . BeginUpdate
    try:
        case AScrollBar . Kind of:
            sbHorizontal:
                if QtScrollBar . getOrientation <> QtHorizontal then:
                    QtScrollBar . SetOrientation ( QtHorizontal )
                if QtScrollBar . getInvertedAppereance then:
                    QtScrollBar . setInvertedAppereance ( False )
                if QtScrollbar . getInvertedControls then:
                    QtScrollBar . setInvertedControls ( False )
            sbVertical:
                if QtScrollBar . getOrientation <> QtVertical then:
                    QtScrollBar . SetOrientation ( QtVertical )
                if QtScrollBar . getInvertedAppereance then:
                    QtScrollBar . setInvertedAppereance ( False )
                if not QtScrollbar . getInvertedControls then:
                    QtScrollBar . setInvertedControls ( True )
    finally:
        QtScrollbar . EndUpdate

{------------------------------------------------------------------------------
  Method: TQtWSCustomScrollBar.SetParams
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSScrollBar . SetParams ( const AScrollBar : TCustomScrollBar ):
    var
        QtScrollBar : TQtScrollBar
    if not WSCheckHandleAllocated ( AScrollBar , 'SetParams' ) then:
        Exit
    QtScrollBar := TQtScrollBar ( AScrollBar . Handle )

    QtScrollBar . BeginUpdate
    try:
        if ( QtScrollBar . getMin <> AScrollBar . Min ) or ( QtScrollBar . getMax <> ( AScrollbar . Max - AScrollBar . PageSize ) ) then:
            QtScrollBar . setRange ( AScrollBar . Min , AScrollBar . Max - AScrollBar . PageSize )
        if QtScrollBar . getPageStep <> AScrollBar . PageSize then:
            QtScrollBar . setPageStep ( AScrollBar . PageSize )
            QtScrollBar . setSingleStep ( ( AScrollBar . PageSize div 6 ) + 1 )
        if QtScrollbar . getValue <> AScrollBar . Position then:
            if AScrollBar . Position > QtScrollBar . getMax then:
                QtScrollBar . setValue ( QtScrollBar . getMax )
            else:
                QtScrollBar . setValue ( AScrollBar . Position )

        case AScrollBar . Kind of:
            sbHorizontal:
                if QtScrollBar . getOrientation <> QtHorizontal then:
                    QtScrollBar . SetOrientation ( QtHorizontal )
                if QtScrollBar . getInvertedAppereance then:
                    QtScrollBar . setInvertedAppereance ( False )
                if QtScrollbar . getInvertedControls then:
                    QtScrollBar . setInvertedControls ( False )
            sbVertical:
                if QtScrollBar . getOrientation <> QtVertical then:
                    QtScrollBar . SetOrientation ( QtVertical )
                if QtScrollBar . getInvertedAppereance then:
                    QtScrollBar . setInvertedAppereance ( False )
                if not QtScrollbar . getInvertedControls then:
                    QtScrollBar . setInvertedControls ( True )
    finally:
        QtScrollbar . EndUpdate

class procedure TQtWSScrollBar . ShowHide ( const AWinControl : TWinControl ):
    var
        Widget : TQtWidget
    if not WSCheckHandleAllocated ( AWincontrol , 'ShowHide' ) then:
        Exit

    Widget := TQtWidget ( AWinControl . Handle )

    {reapply params just before visible since slider isn't updated
   properly sometimes.}
    if AWinControl . HandleObjectShouldBeVisible then:
        SetParams ( TCustomScrollBar ( AWinControl ) )

    Widget . BeginUpdate
    Widget . setVisible ( AWinControl . HandleObjectShouldBeVisible )
    Widget . EndUpdate

{ TQtWSCustomListBox }

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtListWidget : TQtListWidget
        SelMode : QAbstractItemViewSelectionMode
    QtListWidget := TQtListWidget . Create ( AWinControl , AParams )

    if TCustomListBox ( AWinControl ) . MultiSelect then:
        if TCustomListBox ( AWinControl ) . ExtendedSelect then:
            SelMode := QAbstractItemViewExtendedSelection
        else:
            SelMode := QAbstractItemViewMultiSelection
    else:
        SelMode := QAbstractItemViewSingleSelection

    QtListWidget . setSelectionMode ( SelMode )

    //Set BorderStyle according to the provided Params
    if ( AParams . ExStyle and WS_EX_CLIENTEDGE ) > 0 then:
        QtListWidget . setFrameShape ( QFrameStyledPanel )
    else:
        QtListWidget . setFrameShape ( QFrameNoFrame )

    QtListWidget . setUniformItemSizes ( TCustomListBox ( AWinControl ) . Style in [ lbStandard , lbOwnerDrawFixed ] )

    QtListWidget . AttachEvents

    // create our FList helper
    QtListWidget . FList := TQtListStrings . Create ( AWinControl , QtListWidget )

    QtListWidget . OwnerDrawn := TCustomListBox ( AWinControl ) . Style in [ lbOwnerDrawFixed , lbOwnerDrawVariable ]

    Result := TLCLHandle ( QtListWidget )

class function TQtWSCustomListBox . GetIndexAtXY ( const ACustomListBox : TCustomListBox ; X , Y : integer ) : integer:
    var
        APoint : TQtPoint
    if not WSCheckHandleAllocated ( ACustomListBox , 'GetIndexAtXY' ) then:
        Exit ( - 1 )
    APoint := QtPoint ( X , Y )
    Result := TQtListWidget ( ACustomListBox . Handle ) . indexAt ( @ APoint )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.GetSelCount
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListBox . GetSelCount ( const ACustomListBox : TCustomListBox ) : integer:
    var
        QtListWidget : TQtListWidget
    if not WSCheckHandleAllocated ( ACustomListBox , 'GetSelCount' ) then:
        Exit ( 0 )
    QtListWidget := TQtListWidget ( ACustomListBox . Handle )
    Result := QtListWidget . getSelCount

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.GetSelected
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListBox . GetSelected ( const ACustomListBox : TCustomListBox ; const AIndex : integer ) : boolean:
    var
        QtListWidget : TQtListWidget
        ListItem : QListWidgetItemH
    if not WSCheckHandleAllocated ( ACustomListBox , 'GetSelected' ) then:
        Exit ( False )
    QtListWidget := TQtListWidget ( ACustomListBox . Handle )
    ListItem := QtListWidget . getItem ( AIndex )
    Result := QtListWidget . getItemSelected ( ListItem )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.GetStrings
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListBox . GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings:
    var
        ListWidget : TQtListWidget
    Result := nil
    if not WSCheckHandleAllocated ( ACustomListBox , 'GetStrings' ) then:
        Exit
    ListWidget := TQtListWidget ( ACustomListBox . Handle )
    if not Assigned ( ListWidget . FList ) then:
        ListWidget . FList := TQtListStrings . Create ( ACustomListBox , ListWidget )

    Result := ListWidget . FList

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.GetItemIndex
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListBox . GetItemIndex ( const ACustomListBox : TCustomListBox ) : integer:
    if not WSCheckHandleAllocated ( ACustomListBox , 'GetItemIndex' ) then:
        Exit ( - 1 )
    Result := TQtListWidget ( ACustomListBox . Handle ) . currentRow

class function TQtWSCustomListBox . GetItemRect ( const ACustomListBox : TCustomListBox ; Index : integer ; var ARect : TRect ) : boolean:
    var
        QtListWidget : TQtListWidget
        Item : QListWidgetItemH
    if not WSCheckHandleAllocated ( ACustomListBox , 'GetItemRect' ) then:
        Exit ( False )
    QtListWidget := TQtListWidget ( ACustomListBox . Handle )
    Item := QtListWidget . getItem ( Index )
    Result := Item <> nil
    if Result then:
        ARect := QtListWidget . getVisualItemRect ( Item )
    else:
        ARect := Rect ( - 1 , - 1 , - 1 , - 1 )

class function TQtWSCustomListBox . GetScrollWidth ( const ACustomListBox : TCustomListBox ) : Integer:
    var
        QtListWidget : TQtListWidget
    if not WSCheckHandleAllocated ( ACustomListBox , 'GetScrollWidth' ) then:
        Exit ( 0 )
    QtListWidget := TQtListWidget ( ACustomListBox . Handle )
    Result := QtListWidget . horizontalScrollBar . getMax

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.GetTopIndex
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomListBox . GetTopIndex ( const ACustomListBox : TCustomListBox ) : integer:
    var
        QtListWidget : TQtListWidget
        AQtPoint : TQtPoint
    Result := 0
    if not WSCheckHandleAllocated ( ACustomListBox , 'GetTopIndex' ) then:
        Exit
    QtListWidget := TQtListWidget ( ACustomListBox . Handle )
    AQtPoint . x := 0
    AQtPoint . y := 0
    Result := QtListWidget . IndexAt ( @ AQtPoint )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.SelectItem
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListBox . SelectItem ( const ACustomListBox : TCustomListBox ; AIndex : integer ; ASelected : boolean ):
    var
        QtListWidget : TQtListWidget
    if not WSCheckHandleAllocated ( ACustomListBox , 'SelectItem' ) then:
        Exit
    QtListWidget := TQtListWidget ( ACustomListBox . Handle )
    QtListWidget . Selected [ AIndex ] := ASelected

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.SetBorder
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListBox . SetBorder ( const ACustomListBox : TCustomListBox ):
    if not WSCheckHandleAllocated ( ACustomListBox , 'SetBorder' ) then:
        Exit
    TQtWSWinControl . SetBorderStyle ( ACustomListBox , ACustomListBox . BorderStyle )

class procedure TQtWSCustomListBox . SetColumnCount ( const ACustomListBox : TCustomListBox ; ACount : Integer ):
    {var
  QtListWidget: TQtListWidget;
  AModel: QAbstractItemModelH;}
    {$note implement TQtWSCustomListBox.SetColumnCount}
    {  QtListWidget := TQtListWidget(ACustomListBox.Handle);
  AModel := QtListWidget.getModel;

  if QAbstractItemModel_columnCount(AModel) <> ACount then
    QAbstractItemModel_insertColumns(AModel, 0, ACount);
}

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.SetItemIndex
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListBox . SetItemIndex ( const ACustomListBox : TCustomListBox ; const AIndex : integer ):
    if not WSCheckHandleAllocated ( ACustomListBox , 'SetItemIndex' ) then:
        Exit
    if TQtListWidget ( ACustomListBox . Handle ) . currentRow <> AIndex then:
        TQtListWidget ( ACustomListBox . Handle ) . clearSelection
    TQtListWidget ( ACustomListBox . Handle ) . setCurrentRow ( AIndex )

class procedure TQtWSCustomListBox . SetScrollWidth ( const ACustomListBox : TCustomListBox ; const AScrollWidth : Integer ):
    const
        BoolToPolicy : array [ Boolean ] of QtScrollBarPolicy = ( QtScrollBarAlwaysOff , QtScrollBarAlwaysOn )
    var
        QtListWidget : TQtListWidget
        ClientWidth : Integer
    if not WSCheckHandleAllocated ( ACustomListBox , 'SetScrollWidth' ) then:
        Exit
    QtListWidget := TQtListWidget ( ACustomListBox . Handle )
    QtListWidget . horizontalScrollBar . setMaximum ( AScrollWidth )
    with QtListWidget . getClientBounds do:
        ClientWidth := Right - Left
    QtListWidget . ScrollBarPolicy [ False ] := BoolToPolicy [ AScrollWidth > ClientWidth ]

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.SetSelectionMode
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListBox . SetSelectionMode ( const ACustomListBox : TCustomListBox ; const AExtendedSelect , AMultiSelect : boolean ):
    var
        QtListWidget : TQtListWidget
        SelMode : QAbstractItemViewSelectionMode
    if not WSCheckHandleAllocated ( ACustomListBox , 'SetSelectionMode' ) then:
        Exit
    QtListWidget := TQtListWidget ( ACustomListBox . Handle )

    if AMultiSelect then:
        if AExtendedSelect then:
            SelMode := QAbstractItemViewExtendedSelection
        else:
            SelMode := QAbstractItemViewMultiSelection
    else:
        SelMode := QAbstractItemViewSingleSelection

    QtListWidget . setSelectionMode ( SelMode )

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.SetSorted
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListBox . SetSorted ( const ACustomListBox : TCustomListBox ; AList : TStrings ; ASorted : boolean ):
    TQtListStrings ( AList ) . Sorted := ASorted

class procedure TQtWSCustomListBox . SetStyle ( const ACustomListBox : TCustomListBox ):
    if not WSCheckHandleAllocated ( ACustomListBox , 'SetStyle' ) then:
        Exit
    TQtListWidget ( ACustomListBox . Handle ) . setUniformItemSizes ( ACustomListBox . Style in [ lbStandard , lbOwnerDrawFixed ] )
    TQtListWidget ( ACustomListBox . Handle ) . OwnerDrawn := ACustomListBox . Style in [ lbOwnerDrawFixed , lbOwnerDrawVariable ]

{------------------------------------------------------------------------------
  Method: TQtWSCustomListBox.SetTopIndex
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomListBox . SetTopIndex ( const ACustomListBox : TCustomListBox ; const NewTopIndex : integer ):
    if not WSCheckHandleAllocated ( ACustomListBox , 'SetTopIndex' ) then:
        Exit
    TQtListWidget ( ACustomListBox . Handle ) . scrollToItem ( NewTopIndex , QAbstractItemViewPositionAtTop )

{ TQtWSCustomMemo }

{------------------------------------------------------------------------------
  Method: TQtWSCustomMemo.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomMemo . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        QtTextEdit : TQtTextEdit
    QtTextEdit := TQtTextEdit . Create ( AWinControl , AParams )
    QtTextEdit . AcceptRichText := False
    QtTextEdit . ClearText
    QtTextEdit . setBorder ( TCustomMemo ( AWinControl ) . BorderStyle = bsSingle )
    QtTextEdit . setReadOnly ( TCustomMemo ( AWinControl ) . ReadOnly )
    QtTextEdit . setLineWrapMode ( WordWrapMap [ TCustomMemo ( AWinControl ) . WordWrap ] )
    // create our FList helper
    QtTextEdit . FList := TQtMemoStrings . Create ( TCustomMemo ( AWinControl ) )
    QtTextEdit . setScrollStyle ( TCustomMemo ( AWinControl ) . ScrollBars )
    QtTextEdit . setTabChangesFocus ( not TCustomMemo ( AWinControl ) . WantTabs )

    QtTextEdit . AttachEvents

    Result := TLCLHandle ( QtTextEdit )

{------------------------------------------------------------------------------
  Method: TQtWSCustomMemo.AppendText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomMemo . AppendText ( const ACustomMemo : TCustomMemo ; const AText : string ):
    var
        AStr : WideString
    if not WSCheckHandleAllocated ( ACustomMemo , 'AppendText' ) or ( Length ( AText ) = 0 ) then:
        Exit
    AStr := {%H-} AText
    TQtTextEdit ( ACustomMemo . Handle ) . BeginUpdate
    TQtTextEdit ( ACustomMemo . Handle ) . Append ( AStr )
    TQtTextEdit ( ACustomMemo . Handle ) . EndUpdate

{------------------------------------------------------------------------------
  Method: TQtWSCustomMemo.GetStrings
  Params:  None
  Returns: Memo Contents as TStrings
 ------------------------------------------------------------------------------}
class function TQtWSCustomMemo . GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings:
    if not WSCheckHandleAllocated ( ACustomMemo , 'GetStrings' ) then:
        Exit ( Nil )
    if not Assigned ( TQtTextEdit ( ACustomMemo . Handle ) . FList ) then:
        TQtTextEdit ( ACustomMemo . Handle ) . FList := TQtMemoStrings . Create ( ACustomMemo )

    Result := TQtTextEdit ( ACustomMemo . Handle ) . FList

class procedure TQtWSCustomMemo . SetAlignment ( const ACustomEdit : TCustomEdit ; const AAlignment : TAlignment ):
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetAlignment' ) then:
        Exit
    TQtTextEdit ( ACustomEdit . Handle ) . setAlignment ( AlignmentMap [ AAlignment ] )

class procedure TQtWSCustomMemo . SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ):
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetCaretPos' ) then:
        Exit
    TQtTextEdit ( ACustomEdit . Handle ) . setCursorPosition ( NewPos )

class procedure TQtWSCustomMemo . SetScrollbars ( const ACustomMemo : TCustomMemo ; const NewScrollbars : TScrollStyle ):
    if not WSCheckHandleAllocated ( ACustomMemo , 'SetScrollBars' ) then:
        Exit
    TQtTextEdit ( ACustomMemo . Handle ) . setScrollStyle ( NewScrollBars )

class procedure TQtWSCustomMemo . SetWantReturns ( const ACustomMemo : TCustomMemo ; const NewWantReturns : boolean ):
    if not WSCheckHandleAllocated ( ACustomMemo , 'SetWantReturns' ) then:
        Exit
    with TQtTextEdit ( ACustomMemo . Handle ) do:
        if NewWantReturns then:
            KeysToEat := KeysToEat - [ VK_RETURN ]
        else:
            KeysToEat := KeysToEat + [ VK_RETURN ]

class procedure TQtWSCustomMemo . SetWantTabs ( const ACustomMemo : TCustomMemo ; const NewWantTabs : boolean ):
    if not WSCheckHandleAllocated ( ACustomMemo , 'SetWantTabs' ) then:
        Exit
    with TQtTextEdit ( ACustomMemo . Handle ) do:
        setTabChangesFocus ( not NewWantTabs )
        if NewWantTabs then:
            KeysToEat := KeysToEat - [ VK_TAB ]
        else:
            KeysToEat := KeysToEat + [ VK_TAB ]

{------------------------------------------------------------------------------
  Method: TQtWSCustomMemo.SetWordWrap
  Params:  NewWordWrap boolean
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomMemo . SetWordWrap ( const ACustomMemo : TCustomMemo ; const NewWordWrap : boolean ):
    if not WSCheckHandleAllocated ( ACustomMemo , 'SetWordWrap' ) then:
        Exit
    TQtTextEdit ( ACustomMemo . Handle ) . setLineWrapMode ( WordWrapMap [ NewWordWrap ] )

{ TQtWSCustomEdit }

{------------------------------------------------------------------------------
  Method: TQtWSCustomEdit.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        QtLineEdit : TQtLineEdit
    QtLineEdit := TQtLineEdit . Create ( AWinControl , AParams )
    QtLineEdit . setBorder ( TCustomEdit ( AWinControl ) . BorderStyle = bsSingle )
    QtLineEdit . setAlignment ( AlignmentMap [ TCustomEdit ( AWinControl ) . Alignment ] )
    QtLineEdit . NumbersOnly := TCustomEdit ( AWinControl ) . NumbersOnly
    QtLineEdit . AttachEvents

    Result := TLCLHandle ( QtLineEdit )

class procedure TQtWSCustomEdit . SetAlignment ( const ACustomEdit : TCustomEdit ; const AAlignment : TAlignment ):
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetAlignment' ) then:
        Exit
    TQtLineEdit ( ACustomEdit . Handle ) . setAlignment ( AlignmentMap [ AAlignment ] )

class function TQtWSCustomEdit . GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint:
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    Result := Point ( 0 , 0 )
    if not WSCheckHandleAllocated ( ACustomEdit , 'GetCaretPos' ) then:
        Exit
    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        Result := QtEdit . getCursorPosition

class function TQtWSCustomEdit . GetCanUndo ( const ACustomEdit : TCustomEdit ) : Boolean:
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    Result := False
    if not WSCheckHandleAllocated ( ACustomEdit , 'GetCanUndo' ) then:
        Exit
    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        Result := QtEdit . isUndoAvailable

class procedure TQtWSCustomEdit . SetCaretPos ( const ACustomEdit : TCustomEdit ; const NewPos : TPoint ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetCaretPos' ) then:
        Exit
    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . setCursorPosition ( NewPos . X )

{------------------------------------------------------------------------------
  Method: TQtWSCustomEdit.SetEchoMode
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomEdit . SetEchoMode ( const ACustomEdit : TCustomEdit ; NewMode : TEchoMode ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetEchoMode' ) then:
        Exit

    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . setEchoMode ( QLineEditEchoMode ( Ord ( NewMode ) ) )

{------------------------------------------------------------------------------
  Method: TQtWSCustomEdit.SetMaxLength
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomEdit . SetMaxLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
        MaxLength : Integer
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetMaxLength' ) then:
        Exit

    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        // qt doesn't accept -1
        MaxLength := QtEdit . getMaxLength
        if ( NewLength <= 0 ) or ( NewLength > QtMaxEditLength ) then:
            NewLength := QtMaxEditLength
        if NewLength <> MaxLength then:
            QtEdit . setMaxLength ( NewLength )

class procedure TQtWSCustomEdit . SetNumbersOnly ( const ACustomEdit : TCustomEdit ; NewNumbersOnly : Boolean ):
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetNumbersOnly' ) then:
        Exit
    if TQtWidget ( ACustomEdit . Handle ) is TQtLineEdit then:
        TQtLineEdit ( ACustomEdit . Handle ) . NumbersOnly := NewNumbersOnly

{------------------------------------------------------------------------------
  Method: TQtWSCustomEdit.SetReadOnly
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetReadOnly' ) then:
        Exit

    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . setReadOnly ( NewReadOnly )

class function TQtWSCustomEdit . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    Result := 0
    if not WSCheckHandleAllocated ( ACustomEdit , 'GetSelStart' ) then:
        Exit

    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        Result := QtEdit . getSelectionStart

class function TQtWSCustomEdit . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    Result := 0
    if not WSCheckHandleAllocated ( ACustomEdit , 'GetSelLength' ) then:
        Exit

    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        Result := QtEdit . getSelectionLength

class procedure TQtWSCustomEdit . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
        // ALength: Integer;
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetSelStart' ) then:
        Exit

    Widget := TQtWidget ( ACustomEdit . Handle )
    // issue #11802, make qt consistent with gtk2 and win32.
    // Delphi docs says that setting selection start should reset sellength !
    // ALength := GetSelLength(ACustomEdit);
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . setSelection ( NewStart , 0 )

class procedure TQtWSCustomEdit . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
        AStart : Integer
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetSelLength' ) then:
        Exit

    Widget := TQtWidget ( ACustomEdit . Handle )
    AStart := GetSelStart ( ACustomEdit )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . setSelection ( AStart , NewLength )

class procedure TQtWSCustomEdit . SetTextHint ( const ACustomEdit : TCustomEdit ; const ATextHint : string ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . setTextHint ( ATextHint )

class procedure TQtWSCustomEdit . Cut ( const ACustomEdit : TCustomEdit ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . Cut

class procedure TQtWSCustomEdit . Copy ( const ACustomEdit : TCustomEdit ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . Copy

class procedure TQtWSCustomEdit . Paste ( const ACustomEdit : TCustomEdit ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . Paste

class procedure TQtWSCustomEdit . Undo ( const ACustomEdit : TCustomEdit ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    if not WSCheckHandleAllocated ( ACustomEdit , 'Undo' ) then:
        Exit
    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . Undo

{ TQtWSStaticText }

{------------------------------------------------------------------------------
  Method: TQtWSCustomStaticText.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomStaticText . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtStaticText : TQtStaticText
    QtStaticText := TQtStaticText . Create ( AWinControl , AParams )
    //QtStaticText.WordWrap := True; issue #41515
    QtStaticText . AttachEvents
    QtStaticText . setAlignment ( AlignmentMap [ TCustomStaticText ( AWinControl ) . Alignment ] )
    QtStaticText . setFrameShape ( StaticBorderFrameShapeMap [ TCustomStaticText ( AWinControl ) . BorderStyle ] )
    QtStaticText . setFrameShadow ( StaticBorderFrameShadowMap [ TCustomStaticText ( AWinControl ) . BorderStyle ] )

    // Returns the Handle
    Result := TLCLHandle ( QtStaticText )

{------------------------------------------------------------------------------
  Method: TQtWSCustomStaticText.SetAlignment
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomStaticText . SetAlignment ( const ACustomStaticText : TCustomStaticText ; const NewAlignment : TAlignment ):
    TQtStaticText ( ACustomStaticText . Handle ) . setAlignment ( AlignmentMap [ NewAlignment ] )

class procedure TQtWSCustomStaticText . SetStaticBorderStyle ( const ACustomStaticText : TCustomStaticText ; const NewBorderStyle : TStaticBorderStyle ):
    TQtStaticText ( ACustomStaticText . Handle ) . setFrameShape ( StaticBorderFrameShapeMap [ NewBorderStyle ] )
    TQtStaticText ( ACustomStaticText . Handle ) . setFrameShadow ( StaticBorderFrameShadowMap [ NewBorderStyle ] )

{ TQtWSButton }

{------------------------------------------------------------------------------
  Function: TQtWSButton.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TQtWSButton . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtPushButton : TQtPushButton
    QtPushButton := TQtPushButton . Create ( AWinControl , AParams )
    QtPushButton . AttachEvents

    // Returns the Handle
    Result := TLCLHandle ( QtPushButton )

class procedure TQtWSButton . SetDefault ( const AButton : TCustomButton ; ADefault : Boolean ):
    var
        QtPushButton : TQtPushButton
    if not WSCheckHandleAllocated ( AButton , 'SetDefault' ) then:
        Exit
    QtPushButton := TQtPushButton ( AButton . Handle )
    QtPushButton . SetDefault ( ADefault )

class procedure TQtWSButton . SetShortcut ( const AButton : TCustomButton ; const ShortCutK1 , ShortCutK2 : TShortcut ):
    if not WSCheckHandleAllocated ( AButton , 'SetShortcut' ) then:
        Exit

    TQtPushButton ( AButton . Handle ) . setShortcut ( ShortCutK1 , ShortCutK2 )

{ TQtWSCustomCheckBox }

{------------------------------------------------------------------------------
  Method: TQtWSCustomCheckBox.RetrieveState
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomCheckBox . RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState:
    case TQtCheckBox ( ACustomCheckBox . Handle ) . CheckState of:
        QtPartiallyChecked:
            Result := cbGrayed
        QtChecked:
            Result := cbChecked
        else:
            Result := cbUnchecked

{------------------------------------------------------------------------------
  Method: TQtWSCustomCheckBox.SetShortCut
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomCheckBox . SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ):
    if not WSCheckHandleAllocated ( ACustomCheckBox , 'SetShortcut' ) then:
        Exit

    TQtCheckBox ( ACustomCheckBox . Handle ) . setShortcut ( ShortCutK1 , ShortCutK2 )

{------------------------------------------------------------------------------
  Method: TQtWSCustomCheckBox.SetState
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomCheckBox . SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ):
    var
        QtCheckBox : TQtCheckBox
    //enclose the call between Begin/EndUpdate to avoid send LM_CHANGE message
    QtCheckBox := TQtCheckBox ( ACustomCheckBox . Handle )
    QtCheckBox . BeginUpdate
    QtCheckBox . setTriState ( ACustomCheckBox . AllowGrayed )
    case NewState of:
        cbGrayed:
            QtCheckBox . setCheckState ( QtPartiallyChecked )
        cbChecked:
            QtCheckBox . setCheckState ( QtChecked )
        else:
            QtCheckBox . setCheckState ( QtUnchecked )
    QtCheckBox . EndUpdate

class procedure TQtWSCustomCheckBox . SetAlignment ( const ACustomCheckBox : TCustomCheckBox ; const NewAlignment : TLeftRight ):
    if not WSCheckHandleAllocated ( ACustomCheckBox , 'SetAlignment' ) then:
        Exit
    TQtCheckBox ( ACustomCheckBox . Handle ) . BeginUpdate
    if NewAlignment = taLeftJustify then:
        QWidget_setLayoutDirection ( TQtCheckBox ( ACustomCheckBox . Handle ) . Widget , QtRightToLeft )
    else:
        QWidget_setLayoutDirection ( TQtCheckBox ( ACustomCheckBox . Handle ) . Widget , QtLeftToRight )
    TQtCheckBox ( ACustomCheckBox . Handle ) . EndUpdate

class procedure TQtWSCustomCheckBox . ShowHide ( const AWinControl : TWinControl ):
    var
        Widget : TQtWidget
    if not WSCheckHandleAllocated ( AWincontrol , 'ShowHide' ) then:
        Exit

    Widget := TQtWidget ( AWinControl . Handle )
    Widget . BeginUpdate
    // issue #28437, #30966 - regression from r53365: when FontChanged() is called
    // here handle is recreated inside LCL, so we are dead - SEGFAULT.
    if AWinControl . HandleObjectShouldBeVisible and IsFontNameDefault ( AWinControl . Font . Name ) then:
        if AWinControl . IsParentFont and Assigned ( AWinControl . Parent ) then:
            SetFont ( AWinControl , AWinControl . Parent . Font )
        {DO NOT TOUCH THIS PLEASE !}
        else:
            SetFont ( AWinControl , AWinControl . Font )
        {DO NOT TOUCH THIS PLEASE !}

    if TCustomCheckBox ( AWinControl ) . Alignment = taLeftJustify then:
        QWidget_setLayoutDirection ( TQtCheckBox ( AWinControl . Handle ) . Widget , QtRightToLeft )
    else:
        QWidget_setLayoutDirection ( TQtCheckBox ( AWinControl . Handle ) . Widget , QtLeftToRight )

    Widget . setVisible ( AWinControl . HandleObjectShouldBeVisible )

    Widget . EndUpdate

{------------------------------------------------------------------------------
  Method: TQtWSCustomCheckBox.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TQtWSCustomCheckBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtCheckBox : TQtCheckBox
    QtCheckBox := TQtCheckBox . Create ( AWinControl , AParams )
    QtCheckBox . setTriState ( TCustomCheckBox ( AWinControl ) . AllowGrayed )

    QtCheckBox . AttachEvents

    Result := TLCLHandle ( QtCheckBox )

{ TQtWSRadioButton }

{------------------------------------------------------------------------------
  Method: TQtWSRadioButton.RetrieveState
  Params:  None
  Returns: The state of the control
 ------------------------------------------------------------------------------}
class function TQtWSRadioButton . RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState:
    if TQtRadioButton ( ACustomCheckBox . Handle ) . isChecked then:
        Result := cbChecked
    else:
        Result := cbUnchecked

{------------------------------------------------------------------------------
  Method: TQtWSRadioButton.SetShortCut
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSRadioButton . SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ):
    TQtRadioButton ( ACustomCheckBox . Handle ) . setShortcut ( ShortCutK1 , ShortCutK2 )

{------------------------------------------------------------------------------
  Method: TQtWSRadioButton.SetState
  Params:  None
  Returns: Nothing

  Sets the state of the control
 ------------------------------------------------------------------------------}
class procedure TQtWSRadioButton . SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ):
    var
        QtRadioButton : TQtRadioButton
    //enclose the call between Begin/EndUpdate to avoid send LM_CHANGE message
    QtRadioButton := TQtRadioButton ( ACustomCheckBox . Handle )
    QtRadioButton . BeginUpdate
    QtRadioButton . setChecked ( NewState = cbChecked )
    QtRadioButton . EndUpdate

{------------------------------------------------------------------------------
  Method: TQtWSRadioButton.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TQtWSRadioButton . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtRadioButton : TQtRadioButton
    QtRadioButton := TQtRadioButton . Create ( AWinControl , AParams )
    QtRadioButton . AttachEvents

    Result := TLCLHandle ( QtRadioButton )

{ TQtWSCustomGroupBox }

{------------------------------------------------------------------------------
  Method: TQtWSCustomGroupBox.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TQtWSCustomGroupBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtGroupBox : TQtGroupBox
    QtGroupBox := TQtGroupBox . Create ( AWinControl , AParams )
    QtGroupBox . AttachEvents

    Result := TLCLHandle ( QtGroupBox )

class function TQtWSCustomGroupBox . GetDefaultClientRect ( const AWinControl : TWinControl ; const aLeft , aTop , aWidth , aHeight : integer ; var aClientRect : TRect ) : boolean:
    var
        AOption : QStyleOptionGroupBoxH
        AWidgetRect , AContentsRect , ALabelRect : TRect
        ATitle : WideString
        ADummy : QGroupBoxH
        LeftMargin , TopMargin , RightMargin , BottomMargin : Integer
    Result := False
    if AWinControl . HandleAllocated then:
        exit

    ATitle := UTF8ToUTF16 ( TCustomGroupBox ( AWinControl ) . Caption )

    LeftMargin := 0
    TopMargin := 0
    RightMargin := 0
    BottomMargin := 0
    //we must measure from dummy QGroupBox since theme measurement does not return correct result.
    ADummy := QGroupBox_Create ( QWidgetH ( nil ) )
    try:
        QWidget_resize ( ADummy , aWidth , aHeight )
        QGroupBox_setTitle ( ADummy , @ ATitle )
        QWidget_getContentsMargins ( ADummy , @ LeftMargin , @ TopMargin , @ RightMargin , @ BottomMargin )
        if ATitle = '' then:
            TopMargin := BottomMargin
        else:
            AOption := QStyleOptionGroupBox_create ( )
            try:
                QStyleOption_initFrom ( AOption , ADummy )
                QStyleOptionGroupBox_setText ( AOption , @ ATitle )
                QWidget_rect ( ADummy , @ AWidgetRect )
                AContentsRect := AWidgetRect
                ALabelRect := AWidgetRect

                QStyle_subControlRect ( QApplication_style ( ) , @ AContentsRect , QStyleCC_GroupBox , AOption , QStyleSC_GroupBoxContents , ADummy )

                QStyle_subControlRect ( QApplication_style ( ) , @ ALabelRect , QStyleCC_GroupBox , AOption , QStyleSC_GroupBoxLabel , ADummy )

                if ( ALabelRect . Bottom > 0 ) and ( ALabelRect . Bottom < TopMargin ) then:
                    TopMargin := ALabelRect . Bottom

                if AContentsRect . Left > 0 then:
                    LeftMargin := AContentsRect . Left

                if AWidgetRect . Right - AContentsRect . Right > 0 then:
                    RightMargin := AWidgetRect . Right - AContentsRect . Right

                BottomMargin := AWidgetRect . Bottom - AContentsRect . Bottom
                if BottomMargin < 0 then:
                    BottomMargin := 0

                if SameText ( QtWidgetSet . StyleName , 'fusion' ) then:
                    BottomMargin := 0
                    Inc ( TopMargin , 2 )
            finally:
                QStyleOptionGroupBox_destroy ( AOption )
    finally:
        QWidget_Destroy ( ADummy )

    aClientRect := Rect ( 0 , 0 , Max ( 0 , aWidth - LeftMargin - RightMargin ) , Max ( 0 , aHeight - TopMargin - BottomMargin ) )

    Result := True

class procedure TQtWSCustomGroupBox . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if AWinControl . HandleAllocated then:
        TQtGroupBox ( AWinControl . Handle ) . PreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

{ TQtWSCustomComboBox }

{------------------------------------------------------------------------------
  Method: TQtWSCustomComboBox.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TQtWSCustomComboBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtComboBox : TQtComboBox
        ItemIndex : Integer
        Text : String
    QtComboBox := TQtComboBox . Create ( AWinControl , AParams )

    // create our FList helper
    QtComboBox . FList := TQtComboStrings . Create ( AWinControl , QtComboBox )
    QtComboBox . setMaxVisibleItems ( TCustomComboBox ( AWinControl ) . DropDownCount )

    // load combo data imediatelly and set LCLs itemIndex and Text otherwise
    // qt will set itemindex to 0 if lcl itemindex = -1.
    ItemIndex := TCustomComboBox ( AWinControl ) . ItemIndex
    Text := TCustomComboBox ( AWinControl ) . Text
    QtComboBox . FList . Assign ( TCustomComboBox ( AWinControl ) . Items )
    QtComboBox . setCurrentIndex ( ItemIndex )
    if ( Text = '' ) and ( ItemIndex >= 0 ) and ( ItemIndex < TCustomComboBox ( AWinControl ) . Items . Count ) then:
        QtComboBox . setText ( TCustomComboBox ( AWinControl ) . Items [ ItemIndex ] {%H-} )
    else:
        QtComboBox . setText ( Text {%H-} )
    QtComboBox . setEditable ( ( AParams . Style and CBS_DROPDOWN <> 0 ) or ( AParams . Style and CBS_SIMPLE <> 0 ) )

    QtComboBox . DropList . setUniformItemSizes ( AParams . Style and CBS_OWNERDRAWFIXED <> 0 )
    QtComboBox . AttachEvents
    QtComboBox . OwnerDrawn := ( AParams . Style and CBS_OWNERDRAWFIXED <> 0 ) or ( AParams . Style and CBS_OWNERDRAWVARIABLE <> 0 )

    Result := TLCLHandle ( QtComboBox )

class function TQtWSCustomComboBox . GetDroppedDown ( const ACustomComboBox : TCustomComboBox ) : Boolean:
    var
        QtComboBox : TQtComboBox
    Result := False
    if not WSCheckHandleAllocated ( ACustomComboBox , 'GetDroppedDown' ) then:
        Exit
    QtComboBox := TQtComboBox ( ACustomComboBox . Handle )
    Result := QtComboBox . getDroppedDown

{------------------------------------------------------------------------------
  Method: TQtWSCustomComboBox.GetItemIndex
  Params:  None
  Returns: The state of the control
 ------------------------------------------------------------------------------}
class function TQtWSCustomComboBox . GetItemIndex ( const ACustomComboBox : TCustomComboBox ) : integer:
    var
        QtComboBox : TQtComboBox
        WStr , WStr2 : WideString
        i : Integer
    Result := - 1
    if not WSCheckHandleAllocated ( ACustomComboBox , 'GetItemIndex' ) then:
        Exit
    QtComboBox := TQtComboBox ( ACustomComboBox . Handle )
    if QtComboBox . getEditable then:
        Result := QtComboBox . findText ( QtComboBox . getText )
        if Result = - 1 then:
            exit
        Result := QtComboBox . currentIndex
    else:
        Result := QtComboBox . currentIndex

class function TQtWSCustomComboBox . GetMaxLength ( const ACustomComboBox : TCustomComboBox ) : integer:
    var
        LineEdit : TQtLineEdit
    Result := 0
    if not WSCheckHandleAllocated ( ACustomComboBox , 'GetMaxLength' ) then:
        Exit
    LineEdit := TQtComboBox ( ACustomComboBox . Handle ) . LineEdit
    if LineEdit <> nil then:
        Result := LineEdit . getMaxLength
        if Result = QtMaxEditLength then:
            Result := 0

{------------------------------------------------------------------------------
  Set's the size of a TComboBox when autosized
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomComboBox . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if AWinControl . HandleAllocated then:
        TQtWidget ( AWinControl . Handle ) . PreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

    // The correct behavior for the LCL is not forcing any specific value for
    // TComboBox.Width, so we set it to zero to signal that here
    PreferredWidth := 0

class function TQtWSCustomComboBox . GetSelStart ( const ACustomComboBox : TCustomComboBox ) : integer:
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    Result := 0
    if not WSCheckHandleAllocated ( ACustomComboBox , 'GetSelStart' ) then:
        Exit

    Widget := TQtWidget ( ACustomComboBox . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        Result := QtEdit . getSelectionStart

class function TQtWSCustomComboBox . GetSelLength ( const ACustomComboBox : TCustomComboBox ) : integer:
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    Result := 0
    if not WSCheckHandleAllocated ( ACustomComboBox , 'GetSelLength' ) then:
        Exit

    Widget := TQtWidget ( ACustomComboBox . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        Result := QtEdit . getSelectionLength

class procedure TQtWSCustomComboBox . SetSelStart ( const ACustomComboBox : TCustomComboBox ; NewStart : integer ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
        // ALength: Integer;
    if not WSCheckHandleAllocated ( ACustomComboBox , 'SetSelStart' ) then:
        Exit

    Widget := TQtWidget ( ACustomComboBox . Handle )
    // issue #11802, make qt consistent with gtk2 and win32.
    // Delphi docs says that setting selection start should reset sellength !
    // ALength := GetSelLength(ACustomComboBox);
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . setSelection ( NewStart , 0 )

class procedure TQtWSCustomComboBox . SetSelLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
        AStart : Integer
    if not WSCheckHandleAllocated ( ACustomComboBox , 'SetSelLength' ) then:
        Exit

    Widget := TQtWidget ( ACustomComboBox . Handle )
    AStart := GetSelStart ( ACustomComboBox )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . setSelection ( AStart , NewLength )

class procedure TQtWSCustomComboBox . SetArrowKeysTraverseList ( const ACustomComboBox : TCustomComboBox ; NewTraverseList : boolean ):
    {$note implement TQtWSCustomComboBox.SetArrowKeysTraverseList}

class procedure TQtWSCustomComboBox . SetDropDownCount ( const ACustomComboBox : TCustomComboBox ; NewCount : Integer ):
    if not WSCheckHandleAllocated ( ACustomComboBox , 'SetDropDownCount' ) then:
        Exit
    TQtComboBox ( ACustomComboBox . Handle ) . setMaxVisibleItems ( NewCount )

class procedure TQtWSCustomComboBox . SetDroppedDown ( const ACustomComboBox : TCustomComboBox ; ADroppedDown : Boolean ):
    var
        QtComboBox : TQtComboBox
    if not WSCheckHandleAllocated ( ACustomComboBox , 'SetDroppedDown' ) then:
        Exit
    QtComboBox := TQtComboBox ( ACustomComboBox . Handle )
    QtComboBox . setDroppedDown ( ADroppedDown )

{------------------------------------------------------------------------------
  Method: TQtWSCustomComboBox.SetItemIndex
  Params:  None
  Returns: The state of the control
 ------------------------------------------------------------------------------}
class procedure TQtWSCustomComboBox . SetItemIndex ( const ACustomComboBox : TCustomComboBox ; NewIndex : integer ):
    if not WSCheckHandleAllocated ( ACustomComboBox , 'SetItemIndex' ) then:
        Exit
    TQtComboBox ( ACustomComboBox . Handle ) . setCurrentIndex ( NewIndex )

class procedure TQtWSCustomComboBox . SetMaxLength ( const ACustomComboBox : TCustomComboBox ; NewLength : integer ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
        MaxLength : Integer
    if not WSCheckHandleAllocated ( ACustomComboBox , 'SetMaxLength' ) then:
        Exit

    Widget := TQtWidget ( ACustomComboBox . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        // qt doesn't accept -1
        MaxLength := QtEdit . getMaxLength
        if ( NewLength <= 0 ) or ( NewLength > QtMaxEditLength ) then:
            NewLength := QtMaxEditLength
        if NewLength <> MaxLength then:
            QtEdit . setMaxLength ( NewLength )

class procedure TQtWSCustomComboBox . SetStyle ( const ACustomComboBox : TCustomComboBox ; NewStyle : TComboBoxStyle ):
    TQtComboBox ( ACustomComboBox . Handle ) . setEditable ( NewStyle . HasEditBox )
    TQtComboBox ( ACustomComboBox . Handle ) . OwnerDrawn := NewStyle . IsOwnerDrawn
    // TODO: implement styles: csSimple
    inherited SetStyle ( ACustomComboBox , NewStyle )

class procedure TQtWSCustomComboBox . SetReadOnly ( const ACustomComboBox : TCustomComboBox ; NewReadOnly : boolean ):
    var
        LineEdit : TQtLineEdit
    if not WSCheckHandleAllocated ( ACustomComboBox , 'SetReadOnly' ) then:
        Exit
    LineEdit := TQtComboBox ( ACustomComboBox . Handle ) . LineEdit
    if LineEdit <> nil then:
        LineEdit . setReadOnly ( NewReadOnly )

class procedure TQtWSCustomComboBox . SetTextHint ( const ACustomComboBox : TCustomComboBox ; const ATextHint : string ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    Widget := TQtWidget ( ACustomComboBox . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . setTextHint ( ATextHint )

{------------------------------------------------------------------------------
  Method: TQtWSCustomComboBox.GetItems
  Params:  None
  Returns: ComboBox items
 ------------------------------------------------------------------------------}
class function TQtWSCustomComboBox . GetItems ( const ACustomComboBox : TCustomComboBox ) : TStrings:
    var
        ComboBox : TQtComboBox
    if not WSCheckHandleAllocated ( ACustomComboBox , 'GetItems' ) then:
        Exit ( Nil )
    ComboBox := TQtComboBox ( ACustomComboBox . Handle )
    if not Assigned ( ComboBox . FList ) then:
        ComboBox . BeginUpdate
        ComboBox . FList := TQtComboStrings . Create ( ACustomComboBox , ComboBox )
        ComboBox . EndUpdate
    Result := ComboBox . FList

class procedure TQtWSCustomComboBox . Sort ( const ACustomComboBox : TCustomComboBox ; AList : TStrings ; IsSorted : boolean ):
    TQtComboStrings ( AList ) . Sorted := IsSorted

class function TQtWSCustomComboBox . GetItemHeight ( const ACustomComboBox : TCustomComboBox ) : Integer:
    var
        ComboBox : TQtComboBox
        AText : WideString
        ACombo : QComboBoxH
        AItems : QStringListH
    Result := 0

    if not WSCheckHandleAllocated ( ACustomComboBox , 'GetItemHeight' ) then:
        Exit

    {only for csDropDown, csDropDownList, csSimple}
    ComboBox := TQtComboBox ( ACustomComboBox . Handle )
    if ACustomComboBox . Items . Count > 0 then:
        Result := ComboBox . DropList . getRowHeight ( 0 )
    else:
        // no way to get themed item size, so we must construct dummy QComboBox
        // with one item.
        ACombo := QComboBox_create ( nil )
        try:
            QWidget_setFont ( ACombo , ComboBox . getFont )
            QComboBox_setEditable ( ACombo , ACustomComboBox . Style . HasEditBox )
            AText := 'Mtjx'
            AItems := QStringList_create ( PWideString ( @ AText ) )
            QComboBox_addItems ( ACombo , AItems )
            QStringList_destroy ( AItems )
            Result := QAbstractItemView_sizeHintForRow ( QComboBox_view ( ACombo ) , 0 )
        finally:
            QComboBox_destroy ( ACombo )

class procedure TQtWSCustomComboBox . SetItemHeight ( const ACustomComboBox : TCustomComboBox ; const AItemHeight : Integer ):
    var
        ComboBox : TQtComboBox
    if not WSCheckHandleAllocated ( ACustomComboBox , 'SetItemHeight' ) then:
        Exit
    {only for OwnerDrawn}
    ComboBox := TQtComboBox ( ACustomComboBox . Handle )
    if ComboBox . getDroppedDown then:
        ComboBox . DropList . setUniformItemSizes ( False )
        ComboBox . DropList . setUniformItemSizes ( ACustomComboBox . Style . IsOwnerDrawn )
    else:
        RecreateWnd ( ACustomComboBox )

{ TQtWSToggleBox }

{------------------------------------------------------------------------------
  Method: TQtWSToggleBox.RetrieveState
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSToggleBox . RetrieveState ( const ACustomCheckBox : TCustomCheckBox ) : TCheckBoxState:
    Result := cbUnChecked
    if not WSCheckHandleAllocated ( ACustomCheckBox , 'RetrieveState' ) then:
        Exit
    if TQtToggleBox ( ACustomCheckBox . Handle ) . isChecked then:
        Result := cbChecked

{------------------------------------------------------------------------------
  Method: TQtWSToggleBox.SetShortCut
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSToggleBox . SetShortCut ( const ACustomCheckBox : TCustomCheckBox ; const ShortCutK1 , ShortCutK2 : TShortCut ):
    if not WSCheckHandleAllocated ( ACustomCheckBox , 'SetShortCut' ) then:
        Exit
    TQtToggleBox ( ACustomCheckBox . Handle ) . setShortcut ( ShortCutK1 , ShortCutK2 )

{------------------------------------------------------------------------------
  Method: TQtWSToggleBox.SetState
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TQtWSToggleBox . SetState ( const ACustomCheckBox : TCustomCheckBox ; const NewState : TCheckBoxState ):
    if not WSCheckHandleAllocated ( ACustomCheckBox , 'SetState' ) then:
        Exit
    TQtToggleBox ( ACustomCheckBox . Handle ) . BeginUpdate
    TQtToggleBox ( ACustomCheckBox . Handle ) . setChecked ( NewState = cbChecked )
    TQtToggleBox ( ACustomCheckBox . Handle ) . EndUpdate

{------------------------------------------------------------------------------
  Method: TQtWSToggleBox.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TQtWSToggleBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtToggleBox : TQtToggleBox
    QtToggleBox := TQtToggleBox . Create ( AWinControl , AParams )
    QtToggleBox . setCheckable ( True )
    QtToggleBox . AttachEvents

    Result := TLCLHandle ( QtToggleBox )

end.
