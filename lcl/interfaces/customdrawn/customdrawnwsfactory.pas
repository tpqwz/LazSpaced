unit CustomDrawnWSFactory

{$mode objfpc}
{$H+}

interface

uses Classes , Controls , ComCtrls , ImgList , Calendar , StdCtrls , Spin , Dialogs , ExtCtrls , Buttons , Forms , Menus , Grids , WSLCLClasses , WSDialogs , WSGrids

// imglist
function RegisterCustomImageListResolution : Boolean
// controls
function RegisterDragImageListResolution : Boolean
function RegisterLazAccessibleObject : Boolean
function RegisterControl : Boolean
function RegisterWinControl : Boolean
function RegisterGraphicControl : Boolean
function RegisterCustomControl : Boolean
// comctrls
function RegisterStatusBar : Boolean
function RegisterTabSheet : Boolean
function RegisterPageControl : Boolean
function RegisterCustomListView : Boolean
function RegisterCustomProgressBar : Boolean
function RegisterCustomUpDown : Boolean
function RegisterCustomToolButton : Boolean
function RegisterToolBar : Boolean
function RegisterCustomTrackBar : Boolean
function RegisterCustomTreeView : Boolean
// calendar
function RegisterCustomCalendar : Boolean
// dialogs
function RegisterCommonDialog : Boolean
function RegisterFileDialog : Boolean
function RegisterOpenDialog : Boolean
function RegisterSaveDialog : Boolean
function RegisterSelectDirectoryDialog : Boolean
function RegisterColorDialog : Boolean
function RegisterColorButton : Boolean
function RegisterFontDialog : Boolean
function RegisterTaskDialog : Boolean
// StdCtrls
function RegisterCustomScrollBar : Boolean
function RegisterCustomGroupBox : Boolean
function RegisterCustomComboBox : Boolean
function RegisterCustomListBox : Boolean
function RegisterCustomEdit : Boolean
function RegisterCustomMemo : Boolean
function RegisterButtonControl : Boolean
function RegisterCustomButton : Boolean
function RegisterCustomCheckBox : Boolean
function RegisterToggleBox : Boolean
function RegisterRadioButton : Boolean
function RegisterCustomStaticText : Boolean
function RegisterCustomLabel : Boolean
// extctrls
function RegisterCustomPage : Boolean
function RegisterCustomNotebook : Boolean
function RegisterCustomShape : Boolean
function RegisterCustomSplitter : Boolean
function RegisterPaintBox : Boolean
function RegisterCustomImage : Boolean
function RegisterBevel : Boolean
function RegisterCustomRadioGroup : Boolean
function RegisterCustomCheckGroup : Boolean
function RegisterCustomLabeledEdit : Boolean
function RegisterCustomPanel : Boolean
function RegisterCustomTrayIcon : Boolean
//ExtDlgs
function RegisterPreviewFileControl : Boolean
function RegisterPreviewFileDialog : Boolean
function RegisterOpenPictureDialog : Boolean
function RegisterSavePictureDialog : Boolean
function RegisterCalculatorDialog : Boolean
function RegisterCalculatorForm : Boolean
function RegisterCalendarDialog : Boolean
// Buttons
function RegisterCustomBitBtn : Boolean
function RegisterCustomSpeedButton : Boolean
// CheckLst
function RegisterCustomCheckListBox : Boolean
// Forms
function RegisterScrollingWinControl : Boolean
function RegisterScrollBox : Boolean
function RegisterCustomFrame : Boolean
function RegisterCustomForm : Boolean
function RegisterHintWindow : Boolean
function RegisterCustomGrid : Boolean
function RegisterMenuItem : Boolean
function RegisterMenu : Boolean
function RegisterMainMenu : Boolean
function RegisterPopupMenu : Boolean
function RegisterPairSplitterSide : Boolean
function RegisterCustomPairSplitter : Boolean
function RegisterCustomFloatSpinEdit : Boolean
function RegisterCustomRubberBand : Boolean
// ShellCtrls
function RegisterCustomShellTreeView : Boolean
function RegisterCustomShellListView : Boolean
// LazDeviceAPIs
function RegisterLazDeviceAPIs : Boolean

implementation
{ WinCEWSCalendar,}
{ WinCEWSDialogs,}
// WinCEWSImgList,
{,
 WinCEWSGrids}
uses CheckLst , CustomDrawnWSButtons , customdrawnwschecklst , CustomDrawnWSComCtrls , CustomDrawnWSControls , CustomDrawnWSExtCtrls , CustomDrawnWSForms , CustomDrawnWSMenus , CustomDrawnWSSpin , CustomDrawnWSStdCtrls , CustomDrawnWSLazDeviceAPIs

// imglist
function RegisterCustomImageListResolution : Boolean; alias : 'WSRegisterCustomImageListResolution':
    //  RegisterWSComponent(TCustomImageListResolution, TWinCEWSCustomImageListResolution);
    Result := False

// controls
function RegisterDragImageListResolution : Boolean; alias : 'WSRegisterDragImageListResolution':
    //  RegisterWSComponent(TDragImageListResolution, TWinCEWSDragImageListResolution);
    Result := False

function RegisterLazAccessibleObject : Boolean; alias : 'WSRegisterLazAccessibleObject':
    RegisterWSLazAccessibleObject ( TCDWSLazAccessibleObject )
    Result := True

function RegisterControl : Boolean; alias : 'WSRegisterControl':
    Result := False

function RegisterWinControl : Boolean; alias : 'WSRegisterWinControl':
    RegisterWSComponent ( TWinControl , TCDWSWinControl )
    Result := True

function RegisterGraphicControl : Boolean; alias : 'WSRegisterGraphicControl':
    Result := False

function RegisterCustomControl : Boolean; alias : 'WSRegisterCustomControl':
    Result := False

// comctrls
function RegisterStatusBar : Boolean; alias : 'WSRegisterStatusBar':
    RegisterWSComponent ( TStatusBar , TCDWSStatusBar )
    Result := True

function RegisterTabSheet : Boolean; alias : 'WSRegisterTabSheet':
    RegisterWSComponent ( TCustomPage , TCDWSCustomPage )
    Result := True

function RegisterPageControl : Boolean; alias : 'WSRegisterPageControl':
    RegisterWSComponent ( TCustomTabControl , TCDWSCustomTabControl )
    Result := True

function RegisterCustomListView : Boolean; alias : 'WSRegisterCustomListView':
    //  RegisterWSComponent(TCustomListView, TWinCEWSCustomListView);
    Result := False

function RegisterCustomProgressBar : Boolean; alias : 'WSRegisterCustomProgressBar':
    RegisterWSComponent ( TCustomProgressBar , TCDWSProgressBar )
    Result := True

function RegisterCustomUpDown : Boolean; alias : 'WSRegisterCustomUpDown':
    Result := False

function RegisterCustomToolButton : Boolean; alias : 'WSRegisterCustomToolButton':
    { TToolButton is a TGraphicControl in the LCL -- it paints itself on
    its parent's canvas via its own Paint method. There's no per-button
    handle to create, so the WS class is a no-op and we let the LCL
    default registration apply. }
    Result := False

function RegisterToolBar : Boolean; alias : 'WSRegisterToolBar':
    RegisterWSComponent ( TToolBar , TCDWSToolBar )
    Result := True

function RegisterCustomTrackBar : Boolean; alias : 'WSRegisterCustomTrackBar':
    RegisterWSComponent ( TCustomTrackBar , TCDWSTrackBar )
    Result := True

function RegisterCustomTreeView : Boolean; alias : 'WSRegisterCustomTreeView':
    Result := False

// calendar
function RegisterCustomCalendar : Boolean; alias : 'WSRegisterCustomCalendar':
    //  RegisterWSComponent(TCustomCalendar, TWinCEWSCustomCalendar);
    Result := False

// dialogs
function RegisterCommonDialog : Boolean; alias : 'WSRegisterCommonDialog':
    Result := False

function RegisterFileDialog : Boolean; alias : 'WSRegisterFileDialog':
    //  RegisterWSComponent(TFileDialog, TWinCEWSFileDialog);
    Result := False

function RegisterOpenDialog : Boolean; alias : 'WSRegisterOpenDialog':
    Result := False

function RegisterSaveDialog : Boolean; alias : 'WSRegisterSaveDialog':
    Result := False

function RegisterSelectDirectoryDialog : Boolean; alias : 'WSRegisterSelectDirectoryDialog':
    Result := False

function RegisterColorDialog : Boolean; alias : 'WSRegisterColorDialog':
    Result := False

function RegisterColorButton : Boolean; alias : 'WSRegisterColorButton':
    Result := False

function RegisterFontDialog : Boolean; alias : 'WSRegisterFontDialog':
    Result := False

function RegisterTaskDialog : Boolean; alias : 'WSRegisterTaskDialog':
    RegisterWSComponent ( TTaskDialog , TWSTaskDialog )
    Result := True

// StdCtrls
function RegisterCustomScrollBar : Boolean; alias : 'WSRegisterCustomScrollBar':
    RegisterWSComponent ( TCustomScrollBar , TCDWSScrollBar )
    Result := True

function RegisterCustomGroupBox : Boolean; alias : 'WSRegisterCustomGroupBox':
    RegisterWSComponent ( TCustomGroupBox , TCDWSCustomGroupBox )
    Result := True

function RegisterCustomComboBox : Boolean; alias : 'WSRegisterCustomComboBox':
    RegisterWSComponent ( TCustomComboBox , TCDWSCustomComboBox )
    Result := True

function RegisterCustomListBox : Boolean; alias : 'WSRegisterCustomListBox':
    RegisterWSComponent ( TCustomListBox , TCDWSCustomListBox )
    Result := True

function RegisterCustomEdit : Boolean; alias : 'WSRegisterCustomEdit':
    RegisterWSComponent ( TCustomEdit , TCDWSCustomEdit )
    Result := True

function RegisterCustomMemo : Boolean; alias : 'WSRegisterCustomMemo':
    RegisterWSComponent ( TCustomMemo , TCDWSCustomMemo )
    Result := True

function RegisterButtonControl : Boolean; alias : 'WSRegisterButtonControl':
    Result := False

function RegisterCustomButton : Boolean; alias : 'WSRegisterCustomButton':
    RegisterWSComponent ( TCustomButton , TCDWSButton )
    Result := True

function RegisterCustomCheckBox : Boolean; alias : 'WSRegisterCustomCheckBox':
    RegisterWSComponent ( TCustomCheckBox , TCDWSCustomCheckBox )
    Result := True

function RegisterToggleBox : Boolean; alias : 'WSRegisterToggleBox':
    RegisterWSComponent ( TToggleBox , TCDWSToggleBox )
    Result := True

function RegisterRadioButton : Boolean; alias : 'WSRegisterRadioButton':
    RegisterWSComponent ( TRadioButton , TCDWSRadioButton )
    Result := True

function RegisterCustomStaticText : Boolean; alias : 'WSRegisterCustomStaticText':
    RegisterWSComponent ( TCustomStaticText , TCDWSCustomStaticText )
    Result := True

function RegisterCustomLabel : Boolean; alias : 'WSRegisterCustomLabel':
    Result := False

// extctrls
// Already registered in function RegisterTabSheet: Boolean;
function RegisterCustomPage : Boolean; alias : 'WSRegisterCustomPage':
    //RegisterWSComponent(TCustomPage, TCDWSCustomPage);
    Result := False

// Already registered in function RegisterPageControl: Boolean;
function RegisterCustomNotebook : Boolean; alias : 'WSRegisterCustomNotebook':
    //  RegisterWSComponent(TCustomTabControl, TWinCEWSCustomNotebook);
    Result := False

function RegisterCustomShape : Boolean; alias : 'WSRegisterCustomShape':
    Result := False

function RegisterCustomSplitter : Boolean; alias : 'WSRegisterCustomSplitter':
    Result := False

function RegisterPaintBox : Boolean; alias : 'WSRegisterPaintBox':
    Result := False

function RegisterCustomImage : Boolean; alias : 'WSRegisterCustomImage':
    Result := False

function RegisterBevel : Boolean; alias : 'WSRegisterBevel':
    Result := False

function RegisterCustomRadioGroup : Boolean; alias : 'WSRegisterCustomRadioGroup':
    { TCustomRadioGroup is a pure-LCL composite: it inherits from
    TCustomGroupBox and auto-creates TRadioButton children from its
    Items list (extctrls/radiogroup.inc:178). All three of those --
    TGroupBox, TRadioButton, and the WS marker class -- are already
    registered in customdrawn, so this registration is the missing
    final hook-up. }
    RegisterWSComponent ( TCustomRadioGroup , TCDWSCustomRadioGroup )
    Result := True

function RegisterCustomCheckGroup : Boolean; alias : 'WSRegisterCustomCheckGroup':
    RegisterWSComponent ( TCustomCheckGroup , TCDWSCustomCheckGroup )
    Result := True

function RegisterCustomLabeledEdit : Boolean; alias : 'WSRegisterCustomLabeledEdit':
    Result := False

function RegisterCustomPanel : Boolean; alias : 'WSRegisterCustomPanel':
    RegisterWSComponent ( TCustomPanel , TCDWSCustomPanel )
    Result := True

function RegisterCustomTrayIcon : Boolean; alias : 'WSRegisterCustomTrayIcon':
    RegisterWSComponent ( TCustomTrayIcon , TCDWSCustomTrayIcon )
    Result := True

//ExtDlgs
function RegisterPreviewFileControl : Boolean; alias : 'WSRegisterPreviewFileControl':
    Result := False

function RegisterPreviewFileDialog : Boolean; alias : 'WSRegisterPreviewFileDialog':
    Result := False

function RegisterOpenPictureDialog : Boolean; alias : 'WSRegisterOpenPictureDialog':
    Result := False

function RegisterSavePictureDialog : Boolean; alias : 'WSRegisterSavePictureDialog':
    Result := False

function RegisterCalculatorDialog : Boolean; alias : 'WSRegisterCalculatorDialog':
    Result := False

function RegisterCalculatorForm : Boolean; alias : 'WSRegisterCalculatorForm':
    Result := False

(*function RegisterCalendarDialogForm: Boolean; alias : 'WSRegisterCalendarDialogForm';
begin
//  RegisterWSComponent(TCalendarDialogForm, TWinCEWSCalendarDialogForm);
  Result := False;
end;*)

function RegisterCalendarDialog : Boolean; alias : 'WSRegisterCalendarDialog':
    Result := False

// Buttons
function RegisterCustomBitBtn : Boolean; alias : 'WSRegisterCustomBitBtn':
    RegisterWSComponent ( TCustomBitBtn , TCDWSBitBtn )
    Result := True

function RegisterCustomSpeedButton : Boolean; alias : 'WSRegisterCustomSpeedButton':
    Result := False

// CheckLst
function RegisterCustomCheckListBox : Boolean; alias : 'WSRegisterCustomCheckListBox':
    RegisterWSComponent ( TCustomCheckListBox , TCDWSCustomCheckListBox )
    Result := True

// Forms
function RegisterScrollingWinControl : Boolean; alias : 'WSRegisterScrollingWinControl':
    //  RegisterWSComponent(TScrollingWinControl, TWinCEWSScrollingWinControl);
    Result := False

function RegisterScrollBox : Boolean; alias : 'WSRegisterScrollBox':
    //  RegisterWSComponent(TScrollBox, TWinCEWSScrollBox);
    Result := False

function RegisterCustomFrame : Boolean; alias : 'WSRegisterCustomFrame':
    Result := False

function RegisterCustomForm : Boolean; alias : 'WSRegisterCustomForm':
    RegisterWSComponent ( TCustomForm , TCDWSCustomForm )
    Result := True

function RegisterHintWindow : Boolean; alias : 'WSRegisterHintWindow':
    Result := False

// Grids
function RegisterCustomGrid : Boolean; alias : 'WSRegisterCustomGrid':
    { TCustomGrid paints itself (Paint -> DrawAllRows -> DrawCell, all in
    grids.pas) and only needs the base TWSCustomGrid for editor bounds
    + char dispatch. No customdrawn-specific subclass required. The
    scrollbar API (ShowScrollBar / ScrollWindowEx) is handled at the
    LCLIntf level. }
    RegisterWSComponent ( TCustomGrid , TWSCustomGrid )
    Result := True

// Menus
function RegisterMenuItem : Boolean; alias : 'WSRegisterMenuItem':
    RegisterWSComponent ( TMenuItem , TCDWSMenuItem )
    Result := True

function RegisterMenu : Boolean; alias : 'WSRegisterMenu':
    RegisterWSComponent ( TMenu , TCDWSMenu )
    Result := True

function RegisterMainMenu : Boolean; alias : 'WSRegisterMainMenu':
    RegisterWSComponent ( TMainMenu , TCDWSMainMenu )
    Result := True

function RegisterPopupMenu : Boolean; alias : 'WSRegisterPopupMenu':
    RegisterWSComponent ( TPopupMenu , TCDWSPopupMenu )
    Result := True

function RegisterPairSplitterSide : Boolean; alias : 'WSRegisterPairSplitterSide':
    Result := False

function RegisterCustomPairSplitter : Boolean; alias : 'WSRegisterCustomPairSplitter':
    Result := False

function RegisterCustomFloatSpinEdit : Boolean; alias : 'WSRegisterCustomFloatSpinEdit':
    RegisterWSComponent ( TCustomFloatSpinEdit , TCDWSCustomFloatSpinEdit )
    Result := True

function RegisterCustomRubberBand : Boolean; alias : 'WSRegisterCustomRubberBand':
    Result := False

// ShellCtrls
function RegisterCustomShellTreeView : Boolean; alias : 'WSRegisterCustomShellTreeView':
    Result := False

function RegisterCustomShellListView : Boolean; alias : 'WSRegisterCustomShellListView':
    Result := False

function RegisterLazDeviceAPIs : Boolean; alias : 'WSRegisterLazDeviceAPIs':
    RegisterWSLazDeviceAPIs ( TCDWSLazDeviceAPIs )
    Result := True

end.
