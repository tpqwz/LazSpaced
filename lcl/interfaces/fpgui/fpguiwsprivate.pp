{ $Id: FPGUIwsprivate.pp 10697 2007-02-27 23:17:33Z marc $ }
{
                 ------------------------------------------
                 FPGUIwsprivate.pp  -  FPGUI internal classes
                 ------------------------------------------

 @created(Thu Feb 1st WET 2007)
 @lastmod($Date: 2007-02-27 18:17:33 -0500 (Tue, 27 Feb 2007) $)
 @author(Marc Weustink <marc@@lazarus.dommelstein.net>)

 This unit contains the private class hierarchy for the fpgui implemetation
 This hierarchy reflects (more or less) the  widget hierarchy

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit fpguiwsprivate
{.$DEFINE VerboseFPGUIPrivate}
{.$DEFINE FPGUIDEBUGFOCUS}

// Define base widget, possible values: BASEWIDGET_WIDGET, BASEWIDGET_SCROLLFRAME, BASEWIDGET_PANEL
{$DEFINE BASEWIDGET_WIDGET}
{$mode delphi}

interface

// LCL
// widgetset
// interface
uses LCLType , LMessages , LCLProc , Controls , Classes , SysUtils , Forms , LCLIntf , Menus , Dialogs , ExtCtrls , Graphics , StdCtrls , WSControls , WSLCLClasses , WSProc , fpg_main , fpg_widget , fpg_form , fpg_button , fpg_combobox , fpg_editcombo , fpg_dialogs , fpg_edit , fpg_checkbox , fpg_radiobutton , fpg_tab , fpg_memo , fpg_menu , fpg_label , fpg_listbox , fpg_panel , fpg_scrollbar , fpg_splitter , fpg_popupwindow , fpg_base , fpg_progressbar , fpguiproc , fpg_stylemanager , fpg_scrollframe

type

    IContainer = interface ( IInterface ):
        procedure AddChild ( AWidget : TfpgWidget )
        procedure RemoveChild ( AWidget : TfpgWidget )

    { TFPGUIPrivate }

    TFPGUIPrivate = class ( TInterfacedObject ):
        function _AddRef : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}
        function _Release : LongInt; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}

    { To access protected properties of TfpgWidget }

    { TFPGWidgetHack }

    TFPGWidgetHack = class ( TfpgWidget ):
        protected

    { TFPGUIPrivateWidget }
    { Private class for widgets }

    TFPGUIPrivateWidget = class ( TFPGUIPrivate ):
        private
        FWidget : TfpgWidget
        FLCLObject : TWinControl
        FDC : HDC
        FEntered : Boolean
        FDefaultCursor : TMouseCursor
        function GetEnabled : Boolean
        function GetFont : TFont; virtual;
        function GetVisible : Boolean
        function GetWidgetProtected : TFPGWidgetHack
        procedure SetDC ( const AValue : HDC )
        procedure SetEnabled ( const AValue : Boolean )
        procedure SetFont ( const AValue : TFont ); virtual;
        procedure SetVisible ( const AValue : Boolean )
        { Handlers for default properties common to all TfpgWidget descendants}
        procedure PaintHandler ( Sender : TObject ); virtual;
        procedure ClickHandler ( Sender : TObject )
        procedure EnterHandler ( Sender : TObject )
        procedure ExitHandler ( Sender : TObject )
        procedure ResizeHandler ( Sender : TObject )
        procedure KeyCharHandler ( Sender : TObject ; AChar : TfpgChar ; var Consumed : boolean )
        procedure KeyPressHandler ( Sender : TObject ; var KeyCode : word ; var ShiftState : TShiftState ; var Consumed : boolean )
        procedure MouseMoveHandler ( Sender : TObject ; AShift : TShiftState ; const AMousePos : TPoint )
        procedure MouseEnterHandler ( Sender : TObject )
        procedure MouseExitHandler ( Sender : TObject )
        procedure MouseDownHandler ( Sender : TObject ; AButton : TMouseButton ; AShift : TShiftState ; const AMousePos : TPoint )
        procedure MouseUpHandler ( Sender : TObject ; AButton : TMouseButton ; AShift : TShiftState ; const AMousePos : TPoint )

        procedure MsgDeactivate ( var fpgmsg : TfpgMessageRec ); message FPGM_DEACTIVATE;
        procedure MsgActivate ( var fpgmsg : TfpgMessageRec ); message FPGM_ACTIVATE;
        procedure MsgMove ( var fpgmsg : TfpgMessageRec ); message FPGM_MOVE;
        procedure MsgKeyRelease ( var fpgmsg : TfpgMessageRec ); message FPGM_KEYRELEASE;
        procedure MsgDoubleClick ( var fpgmsg : TfpgMessageRec ); message FPGM_DOUBLECLICK;
        procedure MsgMouseScroll ( var fpgmsg : TfpgMessageRec ); message FPGM_SCROLL;
        //    procedure   MsgMouseMove(var fpgmsg: TfpgMessageRec); message FPGM_MOUSEMOVE;
        //    procedure   MsgMouseDown(var fpgmsg: TfpgMessageRec); message FPGM_MOUSEDOWN;
        //    procedure   MsgMouseUp(var fpgmsg: TfpgMessageRec); message FPGM_MOUSEUP;
        //    procedure   MsgMouseEnter(var fpgmsg: TfpgMessageRec); message FPGM_MOUSEENTER;
        //    procedure   MsgMouseExit(var fpgmsg: TfpgMessageRec); message FPGM_MOUSEEXIT;
        //    procedure   MsgPaint(var fpgmsg: TfpgMessageRec); message FPGM_PAINT;
        //    procedure   MsgResize(var fpgmsg: TfpgMessageRec); message FPGM_RESIZE;
        //    procedure   MsgKeyChar(var fpgmsg: TfpgMessageRec); message FPGM_KEYCHAR;
        //    procedure   MsgKeyPress(var fpgmsg: TfpgMessageRec); message FPGM_KEYPRESS;
        procedure MsgUser ( var fpgmsg : TfpgMessageRec ); message FPGM_USER;
        protected
        { Helper methods for descendents }
        function GetParentContainerWidget : TfpgWidget
        function GetParentContainerPrivateWidgetFocusable : TFPGUIPrivateWidget
        procedure SetWidgetPosition ( AWidget : TfpgWidget ; AX , AY : Integer ); virtual;
        public
        { Constructors / Destructors }
        constructor Create ( ALCLObject : TWinControl ; const AParams : TCreateParams ); virtual;
        { Virtual methods }
        destructor Destroy; override;
        procedure CreateWidget ( const AParams : TCreateParams ); virtual;
        procedure SetEvents; virtual;
        procedure UnSetEvents; virtual;
        function HasStaticText : Boolean; virtual;
        procedure SetText ( const AText : String ); virtual;
        function GetText : String; virtual;
        procedure GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); virtual;
        procedure GetClientRect ( var ARect : TRect ); virtual;
        procedure GetDefaultClientRect ( var ARect : TRect ); virtual;
        procedure GetWindowRect ( var ARect : TRect ); virtual;
        procedure AdjustRectXY ( var AfpgRect : TfpgRect ); virtual;
        procedure AdjustRectXYToInterface ( var ARect : TRect ); virtual;
        procedure AdjustPointXY ( var APoint : TPoint ); virtual;
        procedure AdjustPointXYToInterface ( var APoint : TPoint ); virtual;
        { Non-Virtual }
        procedure SetCursor ( const aCursor : integer ); virtual;
        procedure SetSize ( AWidth , AHeight : LongInt )
        procedure SetPosition ( AX , AY : Integer )
        procedure SetFocus
        procedure Paint; virtual;
        procedure Clear; virtual;
        procedure Invalidate; virtual;
        public
        { Properties }
        property LCLObject : TWinControl read FLCLObject
        property Visible : Boolean read GetVisible write SetVisible
        property Widget : TfpgWidget read FWidget write FWidget
        property WidgetProtected : TFPGWidgetHack read GetWidgetProtected
        property Enabled : Boolean read GetEnabled write SetEnabled
        property Font : TFont read GetFont write SetFont
        property DC : HDC read FDC write SetDC

    { TFPGUIPrivateContainer }
    { Private class for containers }

    TFPGUIPrivateContainer = class ( TFPGUIPrivateWidget , IContainer ):
        private
        protected
        public
        // IContainer
        constructor Create ( ALCLObject : TWinControl ; const AParams : TCreateParams ); override;
        procedure AddChild ( AWidget : TfpgWidget )
        procedure RemoveChild ( AWidget : TfpgWidget )

    { TFPGUIPrivateBin }
    { Private class for bins }

    TFPGUIPrivateBin = class ( TFPGUIPrivateContainer ):
        private
        protected
        public

    { TFPGUIPrivateWindow }
    { Private class for windows }

    TFPGUIPrivateWindow = class ( TFPGUIPrivateBin ):
        private
        { Event Handlers }
        procedure CloseHandler ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure MsgResize ( var fpgmsg : TfpgMessageRec ); message FPGM_RESIZE;
        protected
        public
        { Constructors / Destructors }
        constructor Create ( ALCLObject : TWinControl ; const AParams : TCreateParams ); override;
        { Virtual methods }
        destructor Destroy; override;
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        procedure SetEvents; override;
        procedure UnSetEvents; override;
        function HasStaticText : Boolean; override;
        procedure SetWidgetPosition ( AWidget : TfpgWidget ; AX , AY : Integer ); override;
        procedure SetText ( const AText : String ); override;
        function GetText : String; override;
        procedure GetClientRect ( var ARect : TRect ); override;
        procedure GetDefaultClientRect ( var ARect : TRect ); override;
        procedure AdjustRectXY ( var AfpgRect : TfpgRect ); override;
        procedure AdjustRectXYToInterface ( var ARect : TRect ); override;
        procedure AdjustPointXY ( var APoint : TPoint ); override;
        procedure AdjustPointXYToInterface ( var APoint : TPoint ); override;
        public
        MenuBar : TfpgMenuBar
        { Other methods }
        function Form : TfpgForm
        procedure SetFormBorderStyle ( const AFormBorderStyle : TFormBorderStyle )

    { TFPGUIPrivateDialog }
    { Private class for dialogs }

    { TFPGUIPrivateCommonDialog }

    TFPGUIPrivateCommonDialog = class ( TFPGUIPrivate ):
        private
        FDialog : TfpgBaseDialog
        FLCLDialog : TCommonDialog
        protected
        procedure CreateDialog; virtual;
        function InternalShowDialog : Boolean; virtual;
        procedure UpdatePropsBefore; virtual;
        procedure UpdatePropsAfter; virtual;
        public
        constructor Create ( ALCLDialog : TCommonDialog ); virtual;
        destructor Destroy; override;
        function ShowDialog : Boolean

        property Dialog : TfpgBaseDialog read FDialog write FDialog
        property LCLDialog : TCommonDialog read FLCLDialog

    { TFPGUIPrivateFileDialog }

    { TFPGUIPrivateFontDialog }

    TFPGUIPrivateFontDialog = class ( TFPGUIPrivateCommonDialog ):
        protected
        procedure CreateDialog; override;
        function InternalShowDialog : Boolean; override;
        procedure UpdatePropsBefore; override;
        procedure UpdatePropsAfter; override;
        public
        function FontDialog : TfpgFontSelectDialog

    { TFPGUIPrivateColorDialog }

    TFPGUIPrivateColorDialog = class ( TFPGUIPrivateCommonDialog ):
        protected
        //    function  InternalShowDialog: Boolean; override;
        procedure CreateDialog; override;
        procedure UpdatePropsBefore; override;
        procedure UpdatePropsAfter; override;
        public
        function ColorDialog : TfpgColorSelectDialog

    { TFPGUIPrivateFileDialog }

    TFPGUIPrivateFileDialog = class ( TFPGUIPrivateCommonDialog ):
        private
        protected
        procedure UpdatePropsBefore; override;
        procedure UpdatePropsAfter; override;
        procedure CreateDialog; override;
        public
        function FileDialog : TfpgFileDialog
        function LCLFileDialog : TFileDialog

    { TFPGUIOpenDialog }
    { Private class for dialogs }

    { TFPGUIPrivateOpenDialog }

    TFPGUIPrivateOpenDialog = class ( TFPGUIPrivateFileDialog ):
        private
        protected
        function InternalShowDialog : Boolean; override;
        public

    { TFPGUIPrivateDialog }
    { Private class for dialogs }

    { TFPGUIPrivateSaveDialog }

    TFPGUIPrivateSaveDialog = class ( TFPGUIPrivateFileDialog ):
        private
        protected
        function InternalShowDialog : Boolean; override;
        public

    { TFPGUIPrivateButton }
    { Private class for buttons }

    TFPGUIPrivateButton = class ( TFPGUIPrivateWidget ):
        private
        procedure Clicked ( Sender : TObject )
        procedure SetFont ( const AValue : TFont ); override;
        protected
        procedure GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        public
        { Virtual methods }
        destructor Destroy; override;
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        function HasStaticText : Boolean; override;
        procedure SetText ( const AText : String ); override;
        function GetText : String; override;
        public
        function Button : TfpgButton

    { TFPGUIPrivateComboBox }

    TFPGUIPrivateComboBox = class ( TFPGUIPrivateWidget ):
        private
        procedure SetFont ( const AValue : TFont ); override;
        protected
        procedure HandleChange ( Sender : TObject )
        procedure HandleDropDown ( Sender : TObject )
        procedure HandleCloseUp ( Sender : TObject )
        public
        { Virtual methods }
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        procedure SetEvents; override;
        function HasStaticText : Boolean; override;
        procedure SetText ( const AText : String ); override;
        function GetText : String; override;
        public
        { Other methods }
        function ComboBox : TfpgEditCombo

    { TFPGUIPrivateEdit }

    TFPGUIPrivateEdit = class ( TFPGUIPrivateWidget ):
        private
        procedure SetFont ( const AValue : TFont ); override;
        protected
        public
        { Virtual methods }
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        function HasStaticText : Boolean; override;
        procedure SetText ( const AText : String ); override;
        function GetText : String; override;
        procedure GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        public
        { Other methods }
        function Edit : TfpgEdit

    { TFPGUIPrivateCheckBox }

    TFPGUIPrivateCheckBox = class ( TFPGUIPrivateWidget ):
        private
        procedure SetFont ( const AValue : TFont ); override;
        protected
        procedure HandleChange ( Sender : TObject )
        public
        { Virtual methods }
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        function HasStaticText : Boolean; override;
        procedure SetText ( const AText : String ); override;
        function GetText : String; override;
        procedure SetEvents; override;
        procedure GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        public
        { Other methods }
        function CheckBox : TfpgCheckBox

    { TFPGUIPrivateRadioButton }

    TFPGUIPrivateRadioButton = class ( TFPGUIPrivateWidget ):
        private
        procedure SetFont ( const AValue : TFont ); override;
        protected
        public
        { Virtual methods }
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        function HasStaticText : Boolean; override;
        procedure SetText ( const AText : String ); override;
        function GetText : String; override;
        procedure GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        public
        { Other methods }
        function RadioButton : TfpgRadioButton

    { TFPGUIPrivateListBox }

    TFPGUIPrivateListBox = class ( TFPGUIPrivateWidget ):
        private
        function GetItemIndex : integer
        procedure SetItemIndex ( const AValue : integer )
        procedure SetFont ( const AValue : TFont ); override;
        protected
        procedure SelectionChangeHandler ( Sender : TObject )
        procedure DoubleClickHandler ( Sender : TObject ; AButton : fpg_main . TMouseButton ; AShift : TShiftState ; const AMousePos : TPoint )
        public
        { Virtual methods }
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        function HasStaticText : Boolean; override;
        procedure SetEvents; override;
        public
        { Other methods }
        function ListBox : TfpgListBox
        property ItemIndex : integer read GetItemIndex write SetItemIndex

    { TFPGUIPrivateGroupBox }

    TFPGUIPrivateGroupBox = class ( TFPGUIPrivateContainer ):
        private
        procedure SetFont ( const AValue : TFont ); override;
        protected
        public
        { Virtual methods }
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        function HasStaticText : Boolean; override;
        procedure SetWidgetPosition ( AWidget : TfpgWidget ; AX , AY : Integer ); override;
        procedure SetText ( const AText : String ); override;
        function GetText : String; override;
        procedure AdjustPointXYToInterface ( var APoint : TPoint ); override;
        public
        { Other methods }
        function GroupBox : TfpgGroupBox

    { TFPGUIPrivateCustomPanel }

    TFPGUIPrivateCustomPanel = class ( TFPGUIPrivateContainer ):
        private
        procedure SetFont ( const AValue : TFont ); override;
        protected
        procedure PaintHandler ( Sender : TObject ); override;
        public
        { Virtual methods }
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        function HasStaticText : Boolean; override;
        procedure SetWidgetPosition ( AWidget : TfpgWidget ; AX , AY : Integer ); override;
        procedure AdjustRectXY ( var AfpgRect : TfpgRect ); override;
        procedure AdjustPointXY ( var APoint : TPoint ); override;
        procedure AdjustRectXYToInterface ( var ARect : TRect ); override;
        procedure AdjustPointXYToInterface ( var APoint : TPoint ); override;
        public
        { Other methods }
        procedure SetText ( const AText : String ); override;
        function Panel : TfpgPanel

    { TFPGUIPrivatePageControl }

    TFPGUIPrivatePageControl = class ( TFPGUIPrivateWidget ):
        private
        protected
        public
        { Virtual methods }
        procedure CreateWidget ( const AParams : TCreateParams ); override;

    { TFPGUIPrivateMemo }

    TFPGUIPrivateMemo = class ( TFPGUIPrivateWidget ):
        private
        procedure SetFont ( const AValue : TFont ); override;
        protected
        public
        { Virtual methods }
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        function HasStaticText : Boolean; override;
        procedure SetText ( const AText : String ); override;
        function GetText : String; override;
        procedure GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        public
        { Other methods }
        function Memo : TfpgMemo
        function GetStrings : TStrings

    { TFPGUIPrivatePopUpMenu }

    TFPGUIPrivatePopUpMenu = class ( TFPGUIPrivateWidget ):
        private
        FLCLMenu : TPopUpMenu
        FItems : TMenuItem
        protected
        public
        { Constructors / Destructors }
        constructor Create ( ALCLObject : TPopUpMenu ; AItems : TMenuItem ); reintroduce;
        { Virtual methods }
        destructor Destroy; override;
        public
        { Other methods }
        function PopUpMenu : TfpgPopUpMenu
        procedure PopUp ( X , Y : Integer )

    { TFPGUIPrivateScrollBar }

    TFPGUIPrivateScrollBar = class ( TFPGUIPrivateWidget ):
        private
        function GetHorizontal : Boolean
        function GetMax : integer
        function GetMin : integer
        function GetPosition : integer
        procedure ScrollHandler ( Sender : TObject ; position : integer )
        procedure SetHorizontal ( AValue : Boolean )
        procedure SetMax ( AValue : integer )
        procedure SetMin ( AValue : integer )
        procedure SetPosition ( AValue : integer )
        protected
        function DeliverMessage ( var Msg ) : LRESULT
        public
        { Virtual methods }
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        public
        function ScrollBar : TfpgScrollBar
        property Min : integer read GetMin write SetMin
        property Max : integer read GetMax write SetMax
        property Position : integer read GetPosition write SetPosition
        property Horizontal : Boolean read GetHorizontal write SetHorizontal

    TFPGUIPrivateProgressBar = class ( TFPGUIPrivateWidget ):
        public
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        public
        function ProgressBar : TfpgProgressBar

    { TFPGUIPrivateSplitter }

    TFPGUIPrivateSplitter = class ( TFPGUIPrivateWidget ):
        public
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        public
        function Splitter : TfpgSplitter

    { TFPGUIPrivateStaticText }

    TFPGUIPrivateStaticText = class ( TFPGUIPrivateWidget ):
        private
        procedure SetFont ( const AValue : TFont ); override;
        public
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        function HasStaticText : Boolean; override;
        procedure SetText ( const AText : String ); override;
        function GetText : String; override;
        public
        function StaticText : TfpgLabel

    { TFPGUIPrivateScrollingWinControl }

    TFPGUIPrivateScrollingWinControl = class ( TFPGUIPrivateContainer ):
        public
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        public
        function ScrollFrame : TfpgScrollFrame
        procedure Invalidate; override;

var
    GlobalMouseCursorPos : TPoint
    GlobalMouseCursorPosPrivateWidget : TFPGUIPrivateWidget
    GlobalMouseCapturedPrivateWidget : TFPGUIPrivateWidget
    GlobalFocusedPrivateWidget : TFPGUIPrivateWidget

implementation

uses LCLMessageGlue

{ TFPGUIPrivateScrollingWinControl }

procedure TFPGUIPrivateScrollingWinControl . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgScrollFrame . Create ( GetParentContainerWidget ( ) )

function TFPGUIPrivateScrollingWinControl . ScrollFrame : TfpgScrollFrame:
    Result := TfpgScrollFrame ( Widget )

procedure TFPGUIPrivateScrollingWinControl . Invalidate:
    inherited Invalidate
    ScrollFrame . ContentFrame . Invalidate

{ TFPGUIPrivateStaticText }

procedure TFPGUIPrivateStaticText . SetFont ( const AValue : TFont ):
    StaticText . FontDesc := TFontToTfpgFontDesc ( AValue )

procedure TFPGUIPrivateStaticText . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgLabel . Create ( GetParentContainerWidget ( ) )

function TFPGUIPrivateStaticText . HasStaticText : Boolean:
    Result := true

procedure TFPGUIPrivateStaticText . SetText ( const AText : String ):
    StaticText . Text := AText

function TFPGUIPrivateStaticText . GetText : String:
    Result := StaticText . Text

function TFPGUIPrivateStaticText . StaticText : TfpgLabel:
    Result := TfpgLabel ( Widget )

{ TFPGUIPrivateSplitter }

procedure TFPGUIPrivateSplitter . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgSplitter . Create ( GetParentContainerWidget ( ) )
    Splitter . AutoSnap := false
    (*
  case FLCLObject.Align of
    controls.TAlign.alNone:   Splitter.Align:=alNone;
    controls.TAlign.alTop:    Splitter.Align:=alTop;
    controls.TAlign.alBottom: Splitter.Align:=alBottom;
    controls.TAlign.alLeft:   Splitter.Align:=alLeft;
    controls.TAlign.alRight:  Splitter.Align:=alRight;
    controls.TAlign.alClient: Splitter.Align:=alClient;
    controls.TAlign.alCustom: Splitter.Align:=alNone;
  end;
  *)

function TFPGUIPrivateSplitter . Splitter : TfpgSplitter:
    Result := TfpgSplitter ( Widget )

{ TFPGUIPrivateScrollBar }

function TFPGUIPrivateScrollBar . GetHorizontal : Boolean:
    if ScrollBar . Orientation = orHorizontal then:
        Result := true
    else:
        Result := false

function TFPGUIPrivateScrollBar . GetMax : integer:
    Result := ScrollBar . Max

function TFPGUIPrivateScrollBar . GetMin : integer:
    Result := ScrollBar . Min

function TFPGUIPrivateScrollBar . GetPosition : integer:
    Result := ScrollBar . Position

procedure TFPGUIPrivateScrollBar . ScrollHandler ( Sender : TObject ; position : integer ):
    var
        Msg : TLMScroll
    FillChar ( Msg {%H-} , SizeOf ( Msg ) , #0 )
    if ScrollBar . Orientation = orHorizontal then:
        Msg . Msg := LM_HSCROLL
    else:
        Msg . Msg := LM_VSCROLL
    Msg . Pos := ScrollBar . Position
    Msg . ScrollBar := HWND ( LCLObject )
    Msg . ScrollCode := 4
    //scPosition
    DeliverMessage ( Msg )

procedure TFPGUIPrivateScrollBar . SetHorizontal ( AValue : Boolean ):
    if AValue then:
        ScrollBar . Orientation := orHorizontal
    else:
        ScrollBar . Orientation := orVertical

procedure TFPGUIPrivateScrollBar . SetMax ( AValue : integer ):
    ScrollBar . Max := AValue

procedure TFPGUIPrivateScrollBar . SetMin ( AValue : integer ):
    ScrollBar . Min := AValue

procedure TFPGUIPrivateScrollBar . SetPosition ( AValue : integer ):
    ScrollBar . Position := AValue

function TFPGUIPrivateScrollBar . DeliverMessage ( var Msg ) : LRESULT:
    LCLObject . WindowProc ( TLMessage ( Msg ) )
    Result := TLMessage ( Msg ) . Result

procedure TFPGUIPrivateScrollBar . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgScrollBar . Create ( GetParentContainerWidget ( ) )
    ScrollBar . OnScroll := ScrollHandler

function TFPGUIPrivateScrollBar . ScrollBar : TfpgScrollBar:
    Result := TfpgScrollBar ( Widget )

{ TFPGUIPrivateColorDialog }

procedure TFPGUIPrivateColorDialog . CreateDialog:
    Dialog := TfpgColorSelectDialog . Create ( nil )

procedure TFPGUIPrivateColorDialog . UpdatePropsBefore:
    inherited UpdatePropsBefore
    TfpgColorSelectDialog ( Dialog ) . SelectedColor := TColorToTfpgColor ( TColorDialog ( LCLDialog ) . Color )

procedure TFPGUIPrivateColorDialog . UpdatePropsAfter:
    inherited UpdatePropsAfter
    TColorDialog ( LCLDialog ) . Color := TTfpgColorToTColor ( TfpgColorSelectDialog ( Dialog ) . SelectedColor )

function TFPGUIPrivateColorDialog . ColorDialog : TfpgColorSelectDialog:
    Result := TfpgColorSelectDialog ( Dialog )

{ TFPGUIPrivateProgressBar }

procedure TFPGUIPrivateProgressBar . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgProgressBar . Create ( GetParentContainerWidget ( ) )

function TFPGUIPrivateProgressBar . ProgressBar : TfpgProgressBar:
    Result := TfpgProgressBar ( Widget )

{ TFPGUIPrivate }

function TFPGUIPrivate . _AddRef : longint; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

function TFPGUIPrivate . _Release : longint; {$IFDEF WINDOWS} stdcall {$ELSE} cdecl; {$ENDIF}:
    Result := - 1

{ TFPGUIPrivateWidget }

procedure TFPGUIPrivateWidget . SetVisible ( const AValue : Boolean ):
    Widget . Visible := AValue
    if ( AValue = false ) and ( GlobalFocusedPrivateWidget = Self ) then:
        ExitHandler ( Self )

{; const ARect: TfpgRect}
procedure TFPGUIPrivateWidget . PaintHandler ( Sender : TObject ):
    var
        AStruct : PaintStruct
        lDC : HDC
    if not Assigned ( LCLObject ) or not Assigned ( FWidget ) then:
        exit
    {$ifdef VerboseFPGUIPrivate}
    WriteLn ( 'TFPGUIPrivateWindow.PaintHandler for ' , LCLObject . Name )
    {$endif}
    lDC := Self . DC
    FillChar ( AStruct , sizeof ( AStruct ) , 0 )
    AStruct . hdc := lDC
    AStruct . fRestore := true
    Self . GetClientRect ( AStruct . rcPaint )
    LCLSendPaintMsg ( LCLObject , lDC , @ AStruct )

procedure TFPGUIPrivateWidget . ClickHandler ( Sender : TObject ):
    LCLSendClickedMsg ( LCLObject )

procedure TFPGUIPrivateWidget . EnterHandler ( Sender : TObject ):
    if not FEntered then:
        if not Assigned ( FWidget ) then:
            GlobalFocusedPrivateWidget := nil
            exit
        (*
  if not FWidget.Focusable then begin
    writeln(TimeToStr(now),' ',FLCLObject.Name,' Not focusable ',self.Widget.Width,',',self.Widget.Height);
    exit;
  end;
  *)
        GlobalFocusedPrivateWidget := Self
        FEntered := true
        LCLSendSetFocusMsg ( FLCLObject )
        {$IFDEF FPGUIDEBUGFOCUS}
        writeln ( TimeToStr ( now ) , ' ' , 'Enter ' , FLCLObject . Name , ' ' , self . Widget . Width , ',' , self . Widget . Height )
        {$ENDIF}

procedure TFPGUIPrivateWidget . ExitHandler ( Sender : TObject ):
    var
        PrivateWidget : TFPGUIPrivateWidget
    (*
  if not Widget.Focusable then begin
    {$IFDEF FPGUIDEBUGFOCUS}
    writeln(TimeToStr(now),' ','Non UNFOCUSABLE ',FLCLObject.Name);
    {$ENDIF}
    FEntered:=false;
    exit;
  end;
  *)
    if FEntered then:
        GlobalFocusedPrivateWidget := nil
        FEntered := false
        LCLSendKillFocusMsg ( FLCLObject )
        {$IFDEF FPGUIDEBUGFOCUS}
        writeln ( TimeToStr ( now ) , ' ' , 'Exit Handler ' , FLCLObject . Name , ' ' , FWidget . Focusable )
        {$ENDIF}

procedure TFPGUIPrivateWidget . ResizeHandler ( Sender : TObject ):
    if Assigned ( FLCLObject ) then:
        LCLSendSizeMsg ( FLCLObject , Widget . Width , Widget . Height , SIZE_RESTORED , true )

procedure TFPGUIPrivateWidget . MouseMoveHandler ( Sender : TObject ; AShift : TShiftState ; const AMousePos : TPoint ):
    var
        lAdjustedMousePos : TPoint
    lAdjustedMousePos := AMousePos
    AdjustPointXYToInterface ( lAdjustedMousePos )
    GlobalMouseCursorPos := lAdjustedMousePos
    GlobalMouseCursorPosPrivateWidget := Self

    LCLSendMouseMoveMsg ( FLCLObject , lAdjustedMousePos . x , lAdjustedMousePos . y , AShift )
    NotifyApplicationUserInput ( FLCLObject , LM_MOUSEMOVE )

procedure TFPGUIPrivateWidget . MsgDeactivate ( var fpgmsg : TfpgMessageRec ):
    //Empty stub. To be implemented.
    // No LCLMessage for deactivate

procedure TFPGUIPrivateWidget . MsgActivate ( var fpgmsg : TfpgMessageRec ):
    LCLSendActivateMsg ( LCLObject , 1 , false , HWND ( Self ) )

(*
procedure TFPGUIPrivateWidget.MsgPaint(var fpgmsg: TfpgMessageRec);
begin
  {$ifdef VerboseFPGUIPrivate}
    WriteLn('TFPGUIPrivateWindow.PaintHandler for ',LCLObject.Name);
  {$endif}
  exit;
  {
  if (LCLObject is TWinControl) then
  begin
    FillChar(Msg, SizeOf(Msg), #0);

    Msg.Msg := LM_PAINT;
    New(AStruct);
    FillChar(AStruct^, SizeOf(TPaintStruct), 0);
    Msg.PaintStruct := AStruct;
    Msg.DC := BeginPaint(THandle(Self), AStruct^);

    Self.GetClientRect(Msg.PaintStruct^.rcPaint);
    //Msg.PaintStruct^.rcPaint := fpgRectToRect(fpgmsg.Params.rect);
    Msg.PaintStruct^.hdc := Msg.DC;


    // send paint message
    try
      // Saving clip rect and clip region
      try
        LCLObject.WindowProc(TLMessage(Msg));
      finally
        EndPaint(THandle(Self), AStruct^);
        Dispose(AStruct);
      end;
    except
      Application.HandleException(nil);
    end;
  end;
  }
end;
*)

(*
procedure TFPGUIPrivateWidget.MsgResize(var fpgmsg: TfpgMessageRec);
begin
  LCLSendSizeMsg(LCLObject, fpgmsg.Params.rect.Width,fpgmsg.Params.rect.Height, SIZE_RESTORED, false);
end;
*)

procedure TFPGUIPrivateWidget . MsgMove ( var fpgmsg : TfpgMessageRec ):
    var
        P : TPoint
    if Assigned ( LCLObject ) and Assigned ( FWidget ) then:
        P := Point ( fpgmsg . Params . rect . Left , fpgmsg . Params . rect . Top )
        if Assigned ( FLCLObject . Parent ) then:
            TFPGUIPrivateWidget ( FLCLObject . Parent . Handle ) . AdjustPointXYToInterface ( P )
        LCLSendMoveMsg ( LCLObject , P . x , P . y , Move_Default , true )

(*
procedure TFPGUIPrivateWidget.MsgKeyChar(var fpgmsg: TfpgMessageRec);
var
  lKey: string;
  lW: Word;
begin
  exit;
  lKey:=UTF8ToAnsi(fpgmsg.Params.keyboard.keychar);
  if Length(lKey)>0 then begin
    lW:=Byte(lKey[1]);
    LCLSendCharEvent(LCLObject,lW,0,true,false,true);
    // Changing keychar and keycode does nothing in target widget.
  end;
end;
*)

(*
procedure TFPGUIPrivateWidget.MsgKeyPress(var fpgmsg: TfpgMessageRec);
var
  lKey: Word;
begin
  lKey:=KeycodeToWindowsVirtKey(fpgmsg.Params.keyboard.keycode);
  LCLSendKeyDownEvent(LCLObject, lKey, fpgmsg.Params.keyboard.keycode, true, true);
end;
*)

procedure TFPGUIPrivateWidget . MsgKeyRelease ( var fpgmsg : TfpgMessageRec ):
    var
        lKey : Word
    lKey := KeycodeToWindowsVirtKey ( fpgmsg . Params . keyboard . keycode )
    LCLSendKeyUpEvent ( LCLObject , lKey , fpgmsg . Params . keyboard . keycode , True , True )

function fpgMouseButtonToTButton ( AButton : Word ) : Controls . TMouseButton; overload:
    case AButton of:
        MOUSE_LEFT:
            Result := Controls . mbLeft
        MOUSE_MIDDLE:
            Result := Controls . mbMiddle
        MOUSE_RIGHT:
            Result := Controls . mbRight
        else:
            Result := Controls . mbExtra1

function fpgMouseButtonToTButton ( AButton : TMouseButton ) : Controls . TMouseButton; overload:
    case AButton of:
        mbLeft:
            Result := Controls . mbLeft
        mbRight:
            Result := Controls . mbRight
        mbMiddle:
            Result := Controls . mbMiddle
        otherwise:
            Result := Controls . mbExtra1

(*
procedure TFPGUIPrivateWidget.MsgMouseDown(var fpgmsg: TfpgMessageRec);
var
  TmpRect: TRect;
begin
  TmpRect.TopLeft:=Point(fpgmsg.Params.mouse.x,fpgmsg.Params.mouse.y);
  AdjustRectXYToInterface(TmpRect);
  LCLSendMouseDownMsg(LCLObject, TmpRect.Left, TmpRect.Top,fpgMouseButtonToTButton(fpgmsg.Params.mouse.Buttons), fpgmsg.Params.mouse.shiftstate);
end;
*)

(*
procedure TFPGUIPrivateWidget.MsgMouseUp(var fpgmsg: TfpgMessageRec);
var
  p: TPoint;
  ss: TShiftState;
  TmpRect: TRect;
begin
  TmpRect.TopLeft:=Point(fpgmsg.Params.mouse.x,fpgmsg.Params.mouse.y);
  AdjustRectXYToInterface(TmpRect);
  LCLSendMouseUpMsg(LCLObject, TmpRect.Left, TmpRect.Top,fpgMouseButtonToTButton(fpgmsg.Params.mouse.Buttons), fpgmsg.Params.mouse.shiftstate);
  ss:=fpgmsg.Params.mouse.shiftstate;
  if not (ssShift in ss) then
    if not (ssAlt in ss) then
      if not (ssCtrl in ss) then
        if (fpgmsg.Params.mouse.Buttons=MOUSE_RIGHT) then begin
          if Assigned(LCLObject.PopupMenu) then begin
            p.x:=fpgmsg.Params.mouse.x;
            p.y:=fpgmsg.Params.mouse.y;
            ClientToScreen(HWND(Self),p);
            LCLObject.PopupMenu.PopUp(p.x,p.y);
          end;
  end;
end;
*)

(*
procedure TFPGUIPrivateWidget.MsgMouseMove(var fpgmsg: TfpgMessageRec);
var
  lTmpPoint: TPoint;
begin
  lTmpPoint:=Point(fpgmsg.Params.mouse.x,fpgmsg.Params.mouse.y);
  AdjustPointXY(lTmpPoint);
  lTmpPoint:=Self.FWidget.WindowToScreen(Self.FWidget,lTmpPoint);
  GlobalMouseCursorPos:=lTmpPoint;
  GlobalMouseCursorPosPrivateWidget:=Self;
end;
*)

procedure TFPGUIPrivateWidget . MsgDoubleClick ( var fpgmsg : TfpgMessageRec ):
    LCLSendMouseMultiClickMsg ( LCLObject , fpgmsg . Params . mouse . x , fpgmsg . Params . mouse . y , fpgMouseButtonToTButton ( fpgmsg . Params . mouse . Buttons ) , 2 , fpgmsg . Params . mouse . shiftstate )

(*
procedure TFPGUIPrivateWidget.MsgMouseEnter(var fpgmsg: TfpgMessageRec);
begin
  if Assigned(LCLObject) then begin
    LCLSendMouseEnterMsg(LCLObject);
  end;
end;
*)

(*
procedure TFPGUIPrivateWidget.MsgMouseExit(var fpgmsg: TfpgMessageRec);
begin
  if Assigned(LCLObject) then begin
    LCLSendMouseLeaveMsg(LCLObject);
  end;
end;
*)

procedure TFPGUIPrivateWidget . MsgMouseScroll ( var fpgmsg : TfpgMessageRec ):
    if Assigned ( LCLObject ) then:
        LCLSendMouseWheelMsg ( LCLObject , fpgmsg . Params . mouse . x , fpgmsg . Params . mouse . y , fpgmsg . Params . mouse . delta , fpgmsg . Params . mouse . shiftstate )

procedure TFPGUIPrivateWidget . MsgUser ( var fpgmsg : TfpgMessageRec ):
    var
        lNewMessage : LMessages . TLMessage
    // User message. User message is in Param1, and wParam and lParam in Param 2/3
    lNewMessage . msg := LM_USER + fpgmsg . Params . user . Param1
    lNewMessage . wParam := fpgmsg . Params . user . Param2
    lNewMessage . lParam := fpgmsg . Params . user . Param3
    LCLObject . WindowProc ( lNewMessage )

function TFPGUIPrivateWidget . GetParentContainerWidget : TfpgWidget:
    // Note, if the Handle of the parent doesn't exist, it's automatically
    // created
    if Assigned ( LCLObject ) and Assigned ( LCLObject . Parent ) then:
        Result := TFPGUIPrivateContainer ( LCLObject . Parent . Handle ) . Widget
        if Result is TfpgScrollFrame then:
            Result := TfpgScrollFrame ( Result ) . ContentFrame
    else:
        Result := nil

function TFPGUIPrivateWidget . GetParentContainerPrivateWidgetFocusable : TFPGUIPrivateWidget:
    if Assigned ( LCLObject ) and Assigned ( LCLObject . Parent ) then:
        Result := TFPGUIPrivateContainer ( LCLObject . Parent . Handle )
        if not Result . Widget . Focusable then:
            Result := nil
    else:
        Result := nil

function TFPGUIPrivateWidget . GetVisible : Boolean:
    Result := Widget . Visible

function TFPGUIPrivateWidget . GetEnabled : Boolean:
    Result := FWidget . Enabled

function TFPGUIPrivateWidget . GetFont : TFont:
    Result := nil

function TFPGUIPrivateWidget . GetWidgetProtected : TFPGWidgetHack:
    Result := TFPGWidgetHack ( FWidget )

procedure TFPGUIPrivateWidget . MouseDownHandler ( Sender : TObject ; AButton : TMouseButton ; AShift : TShiftState ; const AMousePos : TPoint ):
    var
        TmpPoint : TPoint
    TmpPoint := AMousePos
    AdjustPointXYToInterface ( TmpPoint )
    LCLSendMouseDownMsg ( LCLObject , TmpPoint . x , TmpPoint . y , fpgMouseButtonToTButton ( AButton ) , AShift )
    // A mouse move message must be sent or click visual effect is not working in LCL
    LCLSendMouseMoveMsg ( LCLObject , TmpPoint . x , TmpPoint . y , AShift )

procedure TFPGUIPrivateWidget . MouseUpHandler ( Sender : TObject ; AButton : TMouseButton ; AShift : TShiftState ; const AMousePos : TPoint ):
    var
        lPopupPoint : TPoint
        lTmpPoint : TPoint
    lTmpPoint := AMousePos
    AdjustPointXYToInterface ( lTmpPoint )
    LCLSendMouseUpMsg ( LCLObject , lTmpPoint . x , lTmpPoint . y , fpgMouseButtonToTButton ( AButton ) , AShift )
    if not ( ssShift in AShift ) then:
        if not ( ssAlt in AShift ) then:
            if not ( ssCtrl in AShift ) then:
                if ( AButton = mbRight ) then:
                    if Assigned ( LCLObject . PopupMenu ) then:
                        lPopupPoint := lTmpPoint
                        ClientToScreen ( HWND ( Self ) , lPopupPoint )
                        LCLObject . PopupMenu . PopUp ( lPopupPoint . x , lPopupPoint . y )

procedure TFPGUIPrivateWidget . MouseExitHandler ( Sender : TObject ):
    if Assigned ( LCLObject ) then:
        LCLSendMouseLeaveMsg ( LCLObject )

procedure TFPGUIPrivateWidget . MouseEnterHandler ( Sender : TObject ):
    if Assigned ( LCLObject ) then:
        LCLSendMouseEnterMsg ( LCLObject )

procedure TFPGUIPrivateWidget . KeyPressHandler ( Sender : TObject ; var KeyCode : word ; var ShiftState : TShiftState ; var Consumed : boolean ):
    var
        lKey : Word
    lKey := KeycodeToWindowsVirtKey ( KeyCode )
    LCLSendKeyDownEvent ( LCLObject , lKey , lKey , true , true )

procedure TFPGUIPrivateWidget . KeyCharHandler ( Sender : TObject ; AChar : TfpgChar ; var Consumed : boolean ):
    var
        lKey : string
        lW : Word
    lKey := UTF8ToAnsi ( AChar )
    if Length ( lKey ) > 0 then:
        lW := Byte ( lKey [ 1 ] )
        LCLSendCharEvent ( LCLObject , lW , 0 , true , false , true )
        // Changing keychar and keycode does nothing in target widget.
        if lW = 0 then:
            Consumed := true

procedure TFPGUIPrivateWidget . SetDC ( const AValue : HDC ):
    FDC := AValue

procedure TFPGUIPrivateWidget . SetEnabled ( const AValue : Boolean ):
    Widget . Enabled := AValue

procedure TFPGUIPrivateWidget . SetFont ( const AValue : TFont ):
    //Widget does not have a default font for all widgets, one
    //by one must be implemented.

constructor TFPGUIPrivateWidget . Create ( ALCLObject : TWinControl ; const AParams : TCreateParams ):
    FLCLObject := ALCLObject

    CreateWidget ( AParams )

    if ( AParams . Style and WS_VISIBLE ) = 0 then:
        Self . Widget . Visible := false
    if ( AParams . Style and WS_DISABLED ) = WS_DISABLED then:
        Self . Widget . Enabled := false

    Self . Widget . Width := AParams . Width
    Self . Widget . Height := AParams . Height

    SetEvents

destructor TFPGUIPrivateWidget . Destroy:
    if ( FWidget <> nil ) then:
        UnSetEvents
        //Be sure that if the object is the active object in parent
        //unset the activewidget. Anothe possibility is to forward
        //active widget to next in parent
        if FWidget . Parent <> nil then:
            if FWidget . Parent . ActiveWidget = FWidget then:
                FWidget . Parent . ActiveWidget := nil
        FreeAndNil ( FWidget )
    if GlobalMouseCursorPosPrivateWidget = Self then:
        GlobalMouseCursorPosPrivateWidget := nil
    if GlobalMouseCapturedPrivateWidget = Self then:
        GlobalMouseCapturedPrivateWidget := nil
    if Assigned ( FLCLObject ) and Assigned ( FWidget ) then:
        if Assigned ( FLCLObject . Parent ) then:
            TFPGUIPrivateWidget ( FLCLObject . Parent . Handle ) . Invalidate
    inherited Destroy

procedure TFPGUIPrivateWidget . CreateWidget ( const AParams : TCreateParams ):
    {$IFDEF BASEWIDGET_WIDGET}
    Widget := TfpgWidget . Create ( GetParentContainerWidget ( ) )
    {$ELSE}
    {$IFDEF BASEWIDGET_SCROLLFRAME}
    Widget := TfpgScrollFrame . Create ( GetParentContainerWidget ( ) )
    {$ELSE}
    {$IFDEF BASEWIDGET_PANEL}
    Widget := TfpgPanel . Create ( GetParentContainerWidget ( ) )
    TfpgPanel ( Widget ) . Style := bsFlat
    TfpgPanel ( Widget ) . Text := ''
    TfpgPanel ( Widget ) . ParentBackgroundColor := false
    {$ELSE}
    Syntax error , choose WIDGET , SCROLLFRAME or PANEL for BASEWIDGET
    {$ENDIF}
    {$ENDIF}
    {$ENDIF}

procedure TFPGUIPrivateWidget . SetEvents:
    WidgetProtected . OnPaint := PaintHandler
    WidgetProtected . OnClick := ClickHandler
    WidgetProtected . OnResize := ResizeHandler
    WidgetProtected . OnEnter := EnterHandler
    WidgetProtected . OnExit := ExitHandler
    WidgetProtected . OnKeyPress := KeyPressHandler
    WidgetProtected . OnKeyChar := KeyCharHandler
    WidgetProtected . OnMouseEnter := MouseEnterHandler
    WidgetProtected . OnMouseExit := MouseExitHandler
    WidgetProtected . OnMouseMove := MouseMoveHandler
    WidgetProtected . OnMouseDown := MouseDownHandler
    WidgetProtected . OnMouseUp := MouseUpHandler

    // Messages which can not be handled as Widget events.
    fpgApplication . SetMessageHook ( Widget , FPGM_MOVE , Self )
    fpgApplication . SetMessageHook ( Widget , FPGM_KEYRELEASE , Self )
    fpgApplication . SetMessageHook ( Widget , FPGM_ACTIVATE , Self )
    fpgApplication . SetMessageHook ( Widget , FPGM_DEACTIVATE , Self )
    fpgApplication . SetMessageHook ( Widget , FPGM_DOUBLECLICK , Self )
    fpgApplication . SetMessageHook ( Widget , FPGM_CLOSE , Self )
    fpgApplication . SetMessageHook ( Widget , FPGM_SCROLL , Self )
    fpgApplication . SetMessageHook ( Widget , FPGM_POPUPCLOSE , Self )
    fpgApplication . SetMessageHook ( Widget , FPGM_HINTTIMER , Self )
    // fpgApplication.SetMessageHook(Widget, FPGM_KEYCHAR, Self);
    // fpgApplication.SetMessageHook(Widget, FPGM_MOUSEENTER, Self);
    // fpgApplication.SetMessageHook(Widget, FPGM_MOUSEEXIT, Self);
    // fpgApplication.SetMessageHook(Widget, FPGM_RESIZE, Self);
    // fpgApplication.SetMessageHook(Widget, FPGM_KEYPRESS, Self);
    // fpgApplication.SetMessageHook(Widget, FPGM_PAINT, Self);
    // fpgApplication.SetMessageHook(Widget, FPGM_MOUSEMOVE, Self);
    // fpgApplication.SetMessageHook(Widget, FPGM_MOUSEDOWN, Self);
    // fpgApplication.SetMessageHook(Widget, FPGM_MOUSEUP, Self);

procedure TFPGUIPrivateWidget . UnSetEvents:
    fpgApplication . UnSetMessageHook ( Widget , FPGM_MOVE , Self )
    fpgApplication . UnSetMessageHook ( Widget , FPGM_KEYRELEASE , Self )
    fpgApplication . UnSetMessageHook ( Widget , FPGM_ACTIVATE , Self )
    fpgApplication . UnSetMessageHook ( Widget , FPGM_DEACTIVATE , Self )
    fpgApplication . UnSetMessageHook ( Widget , FPGM_DOUBLECLICK , Self )
    fpgApplication . UnSetMessageHook ( Widget , FPGM_CLOSE , Self )
    fpgApplication . UnSetMessageHook ( Widget , FPGM_SCROLL , Self )
    fpgApplication . UnSetMessageHook ( Widget , FPGM_POPUPCLOSE , Self )
    fpgApplication . UnSetMessageHook ( Widget , FPGM_HINTTIMER , Self )

procedure TFPGUIPrivateWidget . SetSize ( AWidth , AHeight : LongInt ):
    FWidget . SetPosition ( FWidget . Left , FWidget . Top , AWidth , AHeight )
    FLCLObject . InvalidateClientRectCache ( true )
    LCLSendSizeMsg ( FLCLObject , AWidth , AHeight , SIZE_RESTORED , false )

procedure TFPGUIPrivateWidget . SetPosition ( AX , AY : Integer ):
    if ( FWidget . Parent <> nil ) then:
        //Request parent object to put the widget coordinates. This is needed for
        //widgets like TForm which reduces its clientrect when a menubar is visible.
        TFPGUIPrivateWidget ( FLCLObject . Parent . Handle ) . SetWidgetPosition ( FWidget , AX , AY )
    else:
        SetWidgetPosition ( FWidget , AX , AY )
    LCLSendMoveMsg ( FLCLObject , AX , AY , Move_Default , false )

procedure TFPGUIPrivateWidget . SetWidgetPosition ( AWidget : TfpgWidget ; AX , AY : Integer ):
    if AWidget = nil then:
        exit
    AWidget . SetPosition ( AX , AY , AWidget . Width , AWidget . Height )

function TFPGUIPrivateWidget . HasStaticText : Boolean:
    Result := False

procedure TFPGUIPrivateWidget . SetText ( const AText : String ):
    //Do nothing, empty stub

function TFPGUIPrivateWidget . GetText : String:
    Result := ''

procedure TFPGUIPrivateWidget . GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredWidth := 0
    PreferredHeight := 0

procedure TFPGUIPrivateWidget . GetClientRect ( var ARect : TRect ):
    var
        CLRect : TfpgRect
    //ClientRect must have Left and Top = (0,0)
    CLRect := FWidget . GetClientRect
    ARect . Left := 0
    ARect . Top := 0
    ARect . Right := CLRect . Width
    ARect . Bottom := CLRect . Height

procedure TFPGUIPrivateWidget . GetDefaultClientRect ( var ARect : TRect ):
    var
        CLRect : TfpgRect
    //ClientRect must have Left and Top = (0,0)
    CLRect := FWidget . GetClientRect
    ARect . Left := 0
    ARect . Top := 0
    ARect . Right := CLRect . Width
    ARect . Bottom := CLRect . Height

procedure TFPGUIPrivateWidget . GetWindowRect ( var ARect : TRect ):
    ARect := fpgRectToRect ( FWidget . GetBoundsRect )

procedure TFPGUIPrivateWidget . AdjustRectXY ( var AfpgRect : TfpgRect ):
    //By default widgets do not need adjust, except form with menu, groupbox,...

procedure TFPGUIPrivateWidget . AdjustRectXYToInterface ( var ARect : TRect ):
    //By default widgets do not need adjust, except form with menu, groupbox,...

procedure TFPGUIPrivateWidget . AdjustPointXY ( var APoint : TPoint ):
    //By default widgets do not need adjust, except form with menu, groupbox,...

procedure TFPGUIPrivateWidget . AdjustPointXYToInterface ( var APoint : TPoint ):
    //By default widgets do not need adjust, except form with menu, groupbox,...

procedure TFPGUIPrivateWidget . SetCursor ( const aCursor : integer ):
    var
        c : integer
    c := integer ( High ( TMouseCursor ) )
    if ( aCursor <= c ) and ( aCursor >= 0 ) then:
        if TMouseCursor ( aCursor ) = mcDefault then:
            FWidget . MouseCursor := FDefaultCursor
        else:
            FWidget . MouseCursor := TMouseCursor ( aCursor )
    else:
        FWidget . MouseCursor := mcDefault

procedure TFPGUIPrivateWidget . SetFocus:
    if Widget . Focusable then:
        {$IFDEF FPGUIDEBUGFOCUS}
        writeln ( FLCLObject . Name , ' FOCUS / Focused: ' , Widget . Focused , ' Focusable: ' , Widget . Focusable )
        {$ENDIF}
        Widget . SetFocus
    else:
        {$IFDEF FPGUIDEBUGFOCUS}
        writeln ( FLCLObject . Name , ' FOCUS FAIL / Focused: ' , Widget . Focused , ' Focusable: ' , Widget . Focusable )
        {$ENDIF}

procedure TFPGUIPrivateWidget . Paint:
    procedure RecursviveInvalidate ( const aComponent : TComponent ):
        var
            j : integer
            c : TComponent
        for j := 0 to Pred ( aComponent . ComponentCount ) do:
            c := aComponent . Components [ j ]
            if c is TfpgWidget then:
                RecursviveInvalidate ( c )
                TfpgWidget ( c ) . Invalidate
    if Assigned ( FWidget ) then:
        RecursviveInvalidate ( FWidget )
        FWidget . Invalidate

procedure TFPGUIPrivateWidget . Clear:
    //Do nothing by now, introduces flickering
    (*
  Widget.Canvas.BeginDraw(false);
  Widget.Canvas.FillRectangle(Widget.GetClientRect);
  Widget.Canvas.EndDraw;
  *)

procedure TFPGUIPrivateWidget . Invalidate:
    Widget . Invalidate

{ TFPGUIPrivateContainer }

constructor TFPGUIPrivateContainer . Create ( ALCLObject : TWinControl ; const AParams : TCreateParams ):
    inherited Create ( ALCLObject , AParams )

procedure TFPGUIPrivateContainer . AddChild ( AWidget : TfpgWidget ):
    //  fFixed.AddWidget(AWidget, 0, 0);

procedure TFPGUIPrivateContainer . RemoveChild ( AWidget : TfpgWidget ):
    //  fFixed.RemoveChild(AWidget);

{ TFPGUIPrivateWindow }

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateWindow.Form
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TFPGUIPrivateWindow . Form : TfpgForm:
    Result := TfpgForm ( Widget )

function TFPGUIPrivateWindow . HasStaticText : Boolean:
    Result := True

procedure TFPGUIPrivateWindow . SetWidgetPosition ( AWidget : TfpgWidget ; AX , AY : Integer ):
    if MenuBar . Visible then:
        AWidget . SetPosition ( AX , AY + MenuBar . Height , AWidget . Width , AWidget . Height )
    else:
        AWidget . SetPosition ( AX , AY , AWidget . Width , AWidget . Height )

procedure TFPGUIPrivateWindow . CloseHandler ( Sender : TObject ; var CloseAction : TCloseAction ):
    ClosePopups
    CloseAction := caFree
    if LCLSendCloseQueryMsg ( LCLObject ) = 0 then:
        CloseAction := caNone

procedure TFPGUIPrivateWindow . MsgResize ( var fpgmsg : TfpgMessageRec ):
    if ( fpgmsg . Sender is TfpgMenuBar ) then:
        //Invalidate clientRectCache to force LCL to recalibrate
        //the available space in the form after a menubar visibility change.
        //Children are needed to invalidate for TLabel and others custom draw.
        FLCLObject . InvalidateClientRectCache ( true )
    {$IFDEF VerboseFPGUIPrivate}
    WriteLn ( '[TFPGUIPrivateWindow.MsgResize]' , DebugMessage ( fpgmsg ) )
    {$ENDIF}
    LCLSendSizeMsg ( FLCLObject , fpgmsg . Params . rect . Width , fpgmsg . Params . rect . Height , SIZE_RESTORED , true )

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateWindow.Create
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
constructor TFPGUIPrivateWindow . Create ( ALCLObject : TWinControl ; const AParams : TCreateParams ):
    var
        FormWidget : TfpgForm
    inherited Create ( ALCLObject , AParams )
    FormWidget := Form
    FormWidget . WindowPosition := wpUser
    //User controled by LCL
    FormWidget . SetPosition ( AParams . X , AParams . Y , AParams . Width , AParams . Height )
    //  Form.InsertChild(fFixed);

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateWindow.CreateWidget
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TFPGUIPrivateWindow . CreateWidget ( const AParams : TCreateParams ):
    {$IFDEF VerboseFPGUIPrivate}
    WriteLn ( '[TFPGUIPrivateWindow.CreateWidget]' )
    {$ENDIF}

    Widget := TfpgForm . Create ( nil )

    MenuBar := TfpgMenuBar . Create ( Widget )
    MenuBar . Visible := false
    MenuBar . Focusable := false

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateWindow.SetEvents
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TFPGUIPrivateWindow . SetEvents:
    inherited SetEvents
    fpgApplication . SetMessageHook ( Widget , FPGM_RESIZE , Self )
    Form . OnClose := CloseHandler

procedure TFPGUIPrivateWindow . UnSetEvents:
    fpgApplication . UnsetMessageHook ( Widget , FPGM_RESIZE , Self )
    inherited UnSetEvents

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateWindow.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TFPGUIPrivateWindow . Destroy:
    {$IFDEF VerboseFPGUIPrivate}
    WriteLn ( '[TFPGUIPrivateWindow.Destroy]' )
    {$ENDIF}

    // Call unsetevents because setting Widget:=nil prevent the call
    // to UnSetEvents in base class Destroy
    //  UnSetEvents;
    // Instead of destroying the form immediately, we call Close
    // which will do a delayed close
    Form . OnClose := nil
    //Disconnect the handler
    Form . Close
    //  Form.Free;

    // By setting the Widget to nil we prevent it's future
    // destruction
    //  Widget:=nil;
    inherited Destroy

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateWindow.SetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TFPGUIPrivateWindow . SetText ( const AText : String ):
    Form . WindowTitle := AText

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateWindow.GetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TFPGUIPrivateWindow . GetText : String:
    Result := Form . WindowTitle

procedure TFPGUIPrivateWindow . GetClientRect ( var ARect : TRect ):
    if MenuBar . Visible then:
        ARect := Rect ( 0 , 0 , FWidget . Width , FWidget . Height - MenuBar . Height )
    else:
        ARect := Rect ( 0 , 0 , FWidget . Width , FWidget . Height )

procedure TFPGUIPrivateWindow . GetDefaultClientRect ( var ARect : TRect ):
    inherited GetDefaultClientRect ( ARect )
    if MenuBar . Visible then:
        ARect . Bottom := ARect . Bottom - MenuBar . Height

procedure TFPGUIPrivateWindow . AdjustRectXY ( var AfpgRect : TfpgRect ):
    if MenuBar . Visible then:
        AfpgRect . Top := AfpgRect . Top + MenuBar . Height

procedure TFPGUIPrivateWindow . AdjustRectXYToInterface ( var ARect : TRect ):
    if MenuBar . Visible then:
        ARect . Top := ARect . Top - MenuBar . Height

procedure TFPGUIPrivateWindow . AdjustPointXY ( var APoint : TPoint ):
    if MenuBar . Visible then:
        APoint . y := APoint . y + MenuBar . Height

procedure TFPGUIPrivateWindow . AdjustPointXYToInterface ( var APoint : TPoint ):
    if MenuBar . Visible then:
        APoint . y := APoint . y - MenuBar . Height

(*
procedure TFPGUIPrivateWindow.PaintHandler(Sender: TObject);
var
  AStruct: TPaintStruct;
  DC: HDC;
begin
  DC:=GetDC(THandle(Self));
  FillByte(AStruct,sizeof(AStruct),0);
  AStruct.fErase:=true;
  AStruct.hdc:=DC;
  GetClientRect(AStruct.rcPaint);
  LCLSendPaintMsg(Self.LCLObject,DC,@AStruct);
  ReleaseDC(THandle(Self),DC);
end;
*)

procedure TFPGUIPrivateWindow . SetFormBorderStyle ( const AFormBorderStyle : TFormBorderStyle ):
    case AFormBorderStyle of:
        controls . bsNone:
            Widget . WindowAttributes := Widget . WindowAttributes + [ waBorderless ]
        controls . bsSingle:
            Widget . WindowAttributes := Widget . WindowAttributes - [ waBorderless , waSizeable ]
        controls . bsSizeable:
            Widget . WindowAttributes := Widget . WindowAttributes + [ waSizeable ]
        controls . bsDialog:
            Widget . WindowAttributes := Widget . WindowAttributes - [ waSizeable , waBorderless ]
        controls . bsToolWindow:
            Widget . WindowAttributes := Widget . WindowAttributes - [ waSizeable , waBorderless ]
        controls . bsSizeToolWin:
            Widget . WindowAttributes := Widget . WindowAttributes - [ waBorderless ]
    if not ( waSizeable in Widget . WindowAttributes ) then:
        Form . Sizeable := false
    else:
        Form . Sizeable := true

{ TFPGUIPrivateButton }

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateButton.Clicked
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TFPGUIPrivateButton . Clicked ( Sender : TObject ):
    LCLSendClickedMsg ( LCLObject )

procedure TFPGUIPrivateButton . SetFont ( const AValue : TFont ):
    Button . FontDesc := TFontToTfpgFontDesc ( AValue )
    if AValue . Color = clDefault then:
        Button . TextColor := clText1
    else:
        Button . TextColor := TColorToTfpgColor ( AValue . Color )

procedure TFPGUIPrivateButton . GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredWidth := Button . Font . TextWidth ( Button . Text ) + 15 + 15
    PreferredHeight := Button . Font . Height + 5 + 5

destructor TFPGUIPrivateButton . Destroy:
    if Button . ImageName <> '' then:
        fpgImages . DeleteImage ( Button . ImageName , true )
    inherited Destroy

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateButton.Button
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TFPGUIPrivateButton . Button : TfpgButton:
    Result := TfpgButton ( Widget )

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateButton.CreateWidget
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TFPGUIPrivateButton . CreateWidget ( const AParams : TCreateParams ):
    {$IFDEF VerboseFPGUIPrivate}
    WriteLn ( '[TFPGUIPrivateButton.CreateWidget]' )
    {$ENDIF}
    Widget := TfpgButton . Create ( GetParentContainerWidget ( ) )

function TFPGUIPrivateButton . HasStaticText : Boolean:
    Result := True

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateButton.SetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TFPGUIPrivateButton . SetText ( const AText : String ):
    Button . Text := AText

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateButton.GetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TFPGUIPrivateButton . GetText : String:
    Result := Button . Text

{ TFPGUIPrivateComboBox }

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateComboBox.ComboBox
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TFPGUIPrivateComboBox . ComboBox : TfpgEditCombo:
    Result := TfpgEditCombo ( Widget )

procedure TFPGUIPrivateComboBox . SetFont ( const AValue : TFont ):
    ComboBox . FontDesc := TFontToTfpgFontDesc ( AValue )

procedure TFPGUIPrivateComboBox . HandleChange ( Sender : TObject ):
    LCLSendSelectionChangedMsg ( LCLObject )

procedure TFPGUIPrivateComboBox . HandleDropDown ( Sender : TObject ):
    LCLSendDropDownMsg ( LCLObject )

procedure TFPGUIPrivateComboBox . HandleCloseUp ( Sender : TObject ):
    LCLSendCloseUpMsg ( LCLObject )

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateComboBox.CreateWidget
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TFPGUIPrivateComboBox . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgEditCombo . Create ( GetParentContainerWidget ( ) )
    ComboBox . AutoCompletion := true
    ComboBox . AllowNew := TAllowNew . anNo

procedure TFPGUIPrivateComboBox . SetEvents:
    inherited SetEvents
    ComboBox . OnChange := HandleChange
    ComboBox . OnDropDown := HandleDropDown
    ComboBox . OnCloseUp := HandleCloseUp

function TFPGUIPrivateComboBox . HasStaticText : Boolean:
    Result := true

procedure TFPGUIPrivateComboBox . SetText ( const AText : String ):
    ComboBox . Text := AText

function TFPGUIPrivateComboBox . GetText : String:
    Result := ComboBox . Text

{ TFPGUIPrivateEdit }

procedure TFPGUIPrivateEdit . SetFont ( const AValue : TFont ):
    Edit . FontDesc := TFontToTfpgFontDesc ( AValue )

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateEdit.CreateWidget
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TFPGUIPrivateEdit . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgEdit . Create ( GetParentContainerWidget ( ) )
    TfpgEdit ( Widget ) . IgnoreMouseCursor := true
    FDefaultCursor := mcIBeam

function TFPGUIPrivateEdit . HasStaticText : Boolean:
    Result := True

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateEdit.Edit
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TFPGUIPrivateEdit . Edit : TfpgEdit:
    Result := TfpgEdit ( Widget )

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateEdit.SetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TFPGUIPrivateEdit . SetText ( const AText : String ):
    Edit . Text := AText

{------------------------------------------------------------------------------
  Method: TFPGUIPrivateEdit.GetText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TFPGUIPrivateEdit . GetText : String:
    Result := Edit . Text

procedure TFPGUIPrivateEdit . GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredWidth := 0
    PreferredHeight := 0

{ TFPGUIPrivateCheckBox }

function TFPGUIPrivateCheckBox . CheckBox : TfpgCheckBox:
    Result := TfpgCheckBox ( Widget )

procedure TFPGUIPrivateCheckBox . SetFont ( const AValue : TFont ):
    CheckBox . FontDesc := TFontToTfpgFontDesc ( AValue )

procedure TFPGUIPrivateCheckBox . HandleChange ( Sender : TObject ):
    LCLSendChangedMsg ( LCLObject )

procedure TFPGUIPrivateCheckBox . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgCheckBox . Create ( GetParentContainerWidget ( ) )

function TFPGUIPrivateCheckBox . HasStaticText : Boolean:
    Result := True

procedure TFPGUIPrivateCheckBox . SetText ( const AText : String ):
    CheckBox . Text := AText

function TFPGUIPrivateCheckBox . GetText : String:
    Result := CheckBox . Text

procedure TFPGUIPrivateCheckBox . SetEvents:
    inherited SetEvents
    CheckBox . OnChange := HandleChange

procedure TFPGUIPrivateCheckBox . GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredWidth := CheckBox . Font . TextWidth ( CheckBox . Text ) + 24
    //This is hardcoded in fpgui for image
    PreferredHeight := CheckBox . Font . Height + 2

{ TFPGUIPrivateRadioButton }

function TFPGUIPrivateRadioButton . RadioButton : TfpgRadioButton:
    Result := TfpgRadioButton ( Widget )

procedure TFPGUIPrivateRadioButton . SetFont ( const AValue : TFont ):
    RadioButton . FontDesc := TFontToTfpgFontDesc ( AValue )

procedure TFPGUIPrivateRadioButton . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgRadioButton . Create ( GetParentContainerWidget ( ) )

function TFPGUIPrivateRadioButton . HasStaticText : Boolean:
    Result := True

procedure TFPGUIPrivateRadioButton . SetText ( const AText : String ):
    RadioButton . Text := AText

function TFPGUIPrivateRadioButton . GetText : String:
    Result := RadioButton . Text

procedure TFPGUIPrivateRadioButton . GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        lDimensions : TPoint
    lDimensions . x := RadioButton . Width
    lDimensions . y := RadioButton . Height
    //Autosize=true forces the control to calculate its preferred size.
    RadioButton . AutoSize := true
    if PreferredHeight < RadioButton . Font . Height then:
        PreferredHeight := RadioButton . Font . Height + 2
    RadioButton . AutoSize := false
    RadioButton . Width := lDimensions . x
    RadioButton . Height := lDimensions . y

{ TFPGUIPrivateNotebook }

procedure TFPGUIPrivatePageControl . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgPageControl . Create ( GetParentContainerWidget ( ) )

{ TFPGUIPrivateMemo }

procedure TFPGUIPrivateMemo . SetFont ( const AValue : TFont ):
    Memo . FontDesc := TFontToTfpgFontDesc ( AValue )

procedure TFPGUIPrivateMemo . CreateWidget ( const AParams : TCreateParams ):
    var
        lMemo : TfpgMemo
    lMemo := TfpgMemo . Create ( GetParentContainerWidget ( ) )
    Widget := lMemo
    //  Not supported by memo ??
    //  lMemo.IgnoreMouseCursor:=true;
    FDefaultCursor := mcIBeam

function TFPGUIPrivateMemo . HasStaticText : Boolean:
    Result := True

function TFPGUIPrivateMemo . Memo : TfpgMemo:
    Result := TfpgMemo ( Widget )

procedure TFPGUIPrivateMemo . SetText ( const AText : String ):
    Memo . Text := AText

function TFPGUIPrivateMemo . GetText : String:
    Result := Memo . Text

procedure TFPGUIPrivateMemo . GetPreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredHeight := 0
    PreferredWidth := 0

function TFPGUIPrivateMemo . GetStrings : TStrings:
    Result := Memo . Lines

{ TFPGUIPrivatePopUpMenu }

constructor TFPGUIPrivatePopUpMenu . Create ( ALCLObject : TPopUpMenu ; AItems : TMenuItem ):
    FLCLMenu := ALCLObject
    FItems := AItems

    // CreateWidget

    Widget := TfpgPopUpMenu . Create ( nil )

destructor TFPGUIPrivatePopUpMenu . Destroy:
    PopUpMenu . Close
    Inherited

function TFPGUIPrivatePopUpMenu . PopUpMenu : TfpgPopUpMenu:
    Result := TfpgPopUpMenu ( Widget )

procedure TFPGUIPrivatePopUpMenu . PopUp ( X , Y : Integer ):
    PopUpMenu . ShowAt ( X , Y )

{ TFPGUIPrivateCommonDialog }

constructor TFPGUIPrivateCommonDialog . Create ( ALCLDialog : TCommonDialog ):
    FLCLDialog := ALCLDialog
    CreateDialog

destructor TFPGUIPrivateCommonDialog . Destroy:
    Dialog . Free
    inherited Destroy

procedure TFPGUIPrivateCommonDialog . CreateDialog:
    Dialog := TfpgBaseDialog . Create ( nil )

function TFPGUIPrivateCommonDialog . InternalShowDialog : Boolean:
    var
        ResultCode : TfpgModalResult
    ResultCode := Dialog . ShowModal
    case ResultCode of:
        mrNone:
            Result := false
        (*    mrOK: ;
    mrCancel: ;
    mrYes: ;
    mrNo: ;
    mrAbort: ;
    mrRetry: ;
    mrIgnore: ;
    mrAll: ;
    mrNoToAll: ;
    mrYesToAll: ;*)
        else:
            Result := true

procedure TFPGUIPrivateCommonDialog . UpdatePropsBefore:
    Dialog . WindowTitle := LCLDialog . Title

procedure TFPGUIPrivateCommonDialog . UpdatePropsAfter:

function TFPGUIPrivateCommonDialog . ShowDialog : Boolean:
    UpdatePropsBefore
    Result := InternalShowDialog
    { TODO : Map fpguimodalresult to LCL expected modal result }
    case Dialog . ModalResult of:
        mrNone:
            LCLDialog . UserChoice := controls . mrClose
        mrOK:
            LCLDialog . UserChoice := controls . mrOK
        mrCancel:
            LCLDialog . UserChoice := controls . mrCancel
        mrYes:
            LCLDialog . UserChoice := controls . mrYes
        mrNo:
            LCLDialog . UserChoice := controls . mrNo
        mrAbort:
            LCLDialog . UserChoice := controls . mrAbort
        mrRetry:
            LCLDialog . UserChoice := controls . mrRetry
        mrIgnore:
            LCLDialog . UserChoice := controls . mrIgnore
        mrAll:
            LCLDialog . UserChoice := controls . mrAll
        mrNoToAll:
            LCLDialog . UserChoice := controls . mrNoToAll
        mrYesToAll:
            LCLDialog . UserChoice := controls . mrYesToAll
        mrHelp:
            LCLDialog . UserChoice := controls . mrClose
        otherwise:
            LCLDialog . UserChoice := controls . mrClose
    UpdatePropsAfter

{ TFPGUIPrivateFileDialog }

procedure TFPGUIPrivateFileDialog . UpdatePropsBefore:
    inherited UpdatePropsBefore
    FileDialog . Filter := LCLFileDialog . Filter
    if Length ( LCLFileDialog . FileName ) <> 0 then:
        FileDialog . FileName := LCLFileDialog . FileName
    else:
        FileDialog . FileName := LCLFileDialog . InitialDir

procedure TFPGUIPrivateFileDialog . UpdatePropsAfter:
    inherited UpdatePropsAfter
    LCLFileDialog . FileName := FileDialog . FileName
    //LCLFileDialog.Files.Assign(FileDialog.);

procedure TFPGUIPrivateFileDialog . CreateDialog:
    Dialog := TfpgFileDialog . Create ( nil )

function TFPGUIPrivateFileDialog . FileDialog : TfpgFileDialog:
    Result := TfpgFileDialog ( Dialog )

function TFPGUIPrivateFileDialog . LCLFileDialog : TFileDialog:
    Result := TFileDialog ( LCLDialog )

{ TFPGUIPrivateOpenDialog }

function TFPGUIPrivateOpenDialog . InternalShowDialog : Boolean:
    Result := FileDialog . RunOpenFile

{ TFPGUIPrivateSaveDialog }

function TFPGUIPrivateSaveDialog . InternalShowDialog : Boolean:
    Result := FileDialog . RunSaveFile

{ TFPGUIPrivateFontDialog }

procedure TFPGUIPrivateFontDialog . CreateDialog:
    Dialog := TfpgFontSelectDialog . Create ( nil )

function TFPGUIPrivateFontDialog . InternalShowDialog : Boolean:
    Result := Boolean ( FontDialog . ShowModal )

procedure TFPGUIPrivateFontDialog . UpdatePropsBefore:
    inherited

procedure TFPGUIPrivateFontDialog . UpdatePropsAfter:
    inherited

function TFPGUIPrivateFontDialog . FontDialog : TfpgFontSelectDialog:
    Result := TfpgFontSelectDialog ( Dialog )

{ TFPGUIPrivateListBox }

function TFPGUIPrivateListBox . GetItemIndex : integer:
    Result := ListBox . FocusItem

procedure TFPGUIPrivateListBox . SetItemIndex ( const AValue : integer ):
    ListBox . FocusItem := AValue

procedure TFPGUIPrivateListBox . SetFont ( const AValue : TFont ):
    ListBox . FontDesc := TFontToTfpgFontDesc ( AValue )

procedure TFPGUIPrivateListBox . SelectionChangeHandler ( Sender : TObject ):
    LCLSendSelectionChangedMsg ( FLCLObject )

procedure TFPGUIPrivateListBox . DoubleClickHandler ( Sender : TObject ; AButton : fpg_main . TMouseButton ; AShift : TShiftState ; const AMousePos : TPoint ):
    LCLSendMouseMultiClickMsg ( FLCLObject , AMousePos . x , AMousePos . y , controls . TMouseButton ( AButton ) , 2 , AShift )

procedure TFPGUIPrivateListBox . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgListBox . Create ( GetParentContainerWidget ( ) )
    if ( AParams . ExStyle and WS_EX_CLIENTEDGE ) = WS_EX_CLIENTEDGE then:
        ListBox . PopupFrame := false
    else:
        ListBox . PopupFrame := true

function TFPGUIPrivateListBox . HasStaticText : Boolean:
    Result := false

procedure TFPGUIPrivateListBox . SetEvents:
    inherited SetEvents
    ListBox . OnChange := SelectionChangeHandler
    ListBox . OnDoubleClick := DoubleClickHandler

function TFPGUIPrivateListBox . ListBox : TfpgListBox:
    Result := TfpgListBox ( FWidget )

{ TFPGUIPrivateGroupBox }

procedure TFPGUIPrivateGroupBox . SetFont ( const AValue : TFont ):
    GroupBox . FontDesc := TFontToTfpgFontDesc ( AValue )

procedure TFPGUIPrivateGroupBox . CreateWidget ( const AParams : TCreateParams ):
    Widget := TfpgGroupBox . Create ( GetParentContainerWidget ( ) )

function TFPGUIPrivateGroupBox . HasStaticText : Boolean:
    Result := true

procedure TFPGUIPrivateGroupBox . SetWidgetPosition ( AWidget : TfpgWidget ; AX , AY : Integer ):
    var
        CLRect : TfpgRect
    CLRect := FWidget . GetClientRect
    AWidget . SetPosition ( AX + CLRect . Left , AY + CLRect . Top , AWidget . Width , AWidget . Height )

procedure TFPGUIPrivateGroupBox . SetText ( const AText : String ):
    GroupBox . Text := AText

function TFPGUIPrivateGroupBox . GetText : String:
    Result := GroupBox . Text

procedure TFPGUIPrivateGroupBox . AdjustPointXYToInterface ( var APoint : TPoint ):
    var
        CLRect : TfpgRect
    CLRect := FWidget . GetClientRect
    APoint . x := APoint . x - CLRect . Left
    APoint . y := APoint . y - CLRect . Top

function TFPGUIPrivateGroupBox . GroupBox : TfpgGroupBox:
    Result := TfpgGroupBox ( FWidget )

{ TFPGUIPrivateCustomPanel }

procedure TFPGUIPrivateCustomPanel . SetFont ( const AValue : TFont ):
    Panel . FontDesc := TFontToTfpgFontDesc ( AValue )

procedure TFPGUIPrivateCustomPanel . PaintHandler ( Sender : TObject ):
    var
        lRect : TfpgRect
        lCustomPanel : TPanel
        j : integer
    lRect := FWidget . GetClientRect
    lCustomPanel := TPanel ( FLCLObject )
    if ( lCustomPanel . BorderStyle <> TBorderStyle . bsNone ) and ( lCustomPanel . BorderWidth > 0 ) then:
        for j := 0 to Pred ( lCustomPanel . BorderWidth ) do:
            FWidget . Canvas . DrawRectangle ( lRect )
            InflateRect ( lRect , - 1 , - 1 )
    if lCustomPanel . BevelOuter <> TPanelBevel . bvNone then:
        for j := 0 to Pred ( lCustomPanel . BevelWidth ) do:
            if lCustomPanel . BevelOuter = TPanelBevel . bvLowered then:
                FWidget . Canvas . DrawBevel ( lRect , false )
            else if lCustomPanel . BevelOuter = TPanelBevel . bvRaised then:
                FWidget . Canvas . DrawBevel ( lRect , true )
            InflateRect ( lRect , - 1 , - 1 )
    if lCustomPanel . BevelInner <> TPanelBevel . bvNone then:
        for j := 0 to Pred ( lCustomPanel . BevelWidth ) do:
            if lCustomPanel . BevelInner = TPanelBevel . bvLowered then:
                FWidget . Canvas . DrawBevel ( lRect , false )
            else if lCustomPanel . BevelInner = TPanelBevel . bvRaised then:
                FWidget . Canvas . DrawBevel ( lRect , true )
            InflateRect ( lRect , - 1 , - 1 )
    inherited

procedure TFPGUIPrivateCustomPanel . CreateWidget ( const AParams : TCreateParams ):
    FWidget := TfpgPanel . Create ( GetParentContainerWidget ( ) )
    Panel . Text := ''
    Panel . Style := bsFlat
    Panel . ParentBackgroundColor := false

function TFPGUIPrivateCustomPanel . HasStaticText : Boolean:
    Result := true

procedure TFPGUIPrivateCustomPanel . SetWidgetPosition ( AWidget : TfpgWidget ; AX , AY : Integer ):
    var
        CLRect : TfpgRect
    CLRect := FWidget . GetClientRect
    AWidget . SetPosition ( AX + CLRect . Left , AY + CLRect . Top , AWidget . Width , AWidget . Height )

procedure TFPGUIPrivateCustomPanel . AdjustRectXY ( var AfpgRect : TfpgRect ):
    var
        CLRect : TfpgRect
    CLRect := FWidget . GetClientRect
    AfpgRect . Top := AfpgRect . Top + CLRect . Top
    AfpgRect . Left := AfpgRect . Left + CLRect . Left

procedure TFPGUIPrivateCustomPanel . AdjustPointXY ( var APoint : TPoint ):
    var
        CLRect : TfpgRect
    CLRect := FWidget . GetClientRect
    APoint . x := APoint . x + CLRect . Left
    APoint . y := APoint . y + CLRect . Top

procedure TFPGUIPrivateCustomPanel . AdjustRectXYToInterface ( var ARect : TRect ):
    var
        CLRect : TfpgRect
    CLRect := FWidget . GetClientRect
    ARect . Top := ARect . Top - CLRect . Top
    ARect . Left := ARect . Left - CLRect . Left

procedure TFPGUIPrivateCustomPanel . AdjustPointXYToInterface ( var APoint : TPoint ):
    var
        CLRect : TfpgRect
    CLRect := FWidget . GetClientRect
    APoint . x := APoint . x - CLRect . Left
    APoint . y := APoint . y - CLRect . Top

procedure TFPGUIPrivateCustomPanel . SetText ( const AText : String ):
    Panel . Text := AText

function TFPGUIPrivateCustomPanel . Panel : TfpgPanel:
    Result := TfpgPanel ( FWidget )

end.
