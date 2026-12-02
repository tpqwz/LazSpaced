unit WinCEWSFactory

{$mode objfpc}
{$H+}

interface
uses Classes , Controls , ComCtrls , ImgList , Calendar , StdCtrls , Spin , Dialogs , ExtCtrls , Buttons , CheckLst , Forms , Menus , Grids , WSLCLClasses , WSDialogs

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
uses WinCEWSButtons , WinCEWSCalendar , WinCEWSCheckLst , WinCEWSComCtrls , WinCEWSControls , WinCEWSDialogs , WinCEWSExtCtrls , WinCEWSForms , WinCEWSImgList , WinCEWSMenus , WinCEWSSpin , WinCEWSStdCtrls , WinCEWSGrids

// imglist
function RegisterCustomImageListResolution : Boolean; alias : 'WSRegisterCustomImageListResolution':
    RegisterWSComponent ( TCustomImageListResolution , TWinCEWSCustomImageListResolution )
    Result := True

// controls
function RegisterDragImageListResolution : Boolean; alias : 'WSRegisterDragImageListResolution':
    RegisterWSComponent ( TDragImageListResolution , TWinCEWSDragImageListResolution )
    Result := True

function RegisterLazAccessibleObject : Boolean; alias : 'WSRegisterLazAccessibleObject':
    //      RegisterWSLazAccessibleObject(TGtk2WSLazAccessibleObject);
    //      Result := True;
    Result := False

function RegisterControl : Boolean; alias : 'WSRegisterControl':
    Result := False

function RegisterWinControl : Boolean; alias : 'WSRegisterWinControl':
    RegisterWSComponent ( TWinControl , TWinCEWSWinControl )
    Result := True

function RegisterGraphicControl : Boolean; alias : 'WSRegisterGraphicControl':
    Result := False

function RegisterCustomControl : Boolean; alias : 'WSRegisterCustomControl':
    Result := False

// comctrls
function RegisterStatusBar : Boolean; alias : 'WSRegisterStatusBar':
    RegisterWSComponent ( TStatusBar , TWinCEWSStatusBar )
    Result := True

function RegisterTabSheet : Boolean; alias : 'WSRegisterTabSheet':
    Result := False

function RegisterPageControl : Boolean; alias : 'WSRegisterPageControl':
    Result := False

function RegisterCustomListView : Boolean; alias : 'WSRegisterCustomListView':
    RegisterWSComponent ( TCustomListView , TWinCEWSCustomListView )
    Result := True

function RegisterCustomProgressBar : Boolean; alias : 'WSRegisterCustomProgressBar':
    RegisterWSComponent ( TCustomProgressBar , TWinCEWSProgressBar )
    Result := True

function RegisterCustomUpDown : Boolean; alias : 'WSRegisterCustomUpDown':
    Result := False

function RegisterCustomToolButton : Boolean; alias : 'WSRegisterCustomToolButton':
    Result := False

function RegisterToolBar : Boolean; alias : 'WSRegisterToolBar':
    Result := False

function RegisterCustomTrackBar : Boolean; alias : 'WSRegisterCustomTrackBar':
    RegisterWSComponent ( TCustomTrackBar , TWinCEWSTrackBar )
    Result := True

function RegisterCustomTreeView : Boolean; alias : 'WSRegisterCustomTreeView':
    Result := False

// calendar
function RegisterCustomCalendar : Boolean; alias : 'WSRegisterCustomCalendar':
    RegisterWSComponent ( TCustomCalendar , TWinCEWSCustomCalendar )
    Result := True

// dialogs
function RegisterCommonDialog : Boolean; alias : 'WSRegisterCommonDialog':
    Result := False

function RegisterFileDialog : Boolean; alias : 'WSRegisterFileDialog':
    RegisterWSComponent ( TFileDialog , TWinCEWSFileDialog )
    Result := True

function RegisterOpenDialog : Boolean; alias : 'WSRegisterOpenDialog':
    Result := False

function RegisterSaveDialog : Boolean; alias : 'WSRegisterSaveDialog':
    Result := False

function RegisterSelectDirectoryDialog : Boolean; alias : 'WSRegisterSelectDirectoryDialog':
    RegisterWSComponent ( TSelectDirectoryDialog , TWinCEWSSelectDirectoryDialog )
    Result := True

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
    RegisterWSComponent ( TCustomScrollBar , TWinCEWSScrollBar )
    Result := True

function RegisterCustomGroupBox : Boolean; alias : 'WSRegisterCustomGroupBox':
    RegisterWSComponent ( TCustomGroupBox , TWinCEWSCustomGroupBox )
    Result := True

function RegisterCustomComboBox : Boolean; alias : 'WSRegisterCustomComboBox':
    RegisterWSComponent ( TCustomComboBox , TWinCEWSCustomComboBox )
    Result := True

function RegisterCustomListBox : Boolean; alias : 'WSRegisterCustomListBox':
    RegisterWSComponent ( TCustomListBox , TWinCEWSCustomListBox )
    Result := True

function RegisterCustomEdit : Boolean; alias : 'WSRegisterCustomEdit':
    RegisterWSComponent ( TCustomEdit , TWinCEWSCustomEdit )
    Result := True

function RegisterCustomMemo : Boolean; alias : 'WSRegisterCustomMemo':
    RegisterWSComponent ( TCustomMemo , TWinCEWSCustomMemo )
    Result := True

function RegisterButtonControl : Boolean; alias : 'WSRegisterButtonControl':
    Result := False

function RegisterCustomButton : Boolean; alias : 'WSRegisterCustomButton':
    RegisterWSComponent ( TCustomButton , TWinCEWSButton )
    Result := True

function RegisterCustomCheckBox : Boolean; alias : 'WSRegisterCustomCheckBox':
    RegisterWSComponent ( TCustomCheckBox , TWinCEWSCustomCheckBox )
    Result := True

function RegisterToggleBox : Boolean; alias : 'WSRegisterToggleBox':
    RegisterWSComponent ( TToggleBox , TWinCEWSToggleBox )
    Result := True

function RegisterRadioButton : Boolean; alias : 'WSRegisterRadioButton':
    RegisterWSComponent ( TRadioButton , TWinCEWSRadioButton )
    Result := True

function RegisterCustomStaticText : Boolean; alias : 'WSRegisterCustomStaticText':
    RegisterWSComponent ( TCustomStaticText , TWinCEWSCustomStaticText )
    Result := True

function RegisterCustomLabel : Boolean; alias : 'WSRegisterCustomLabel':
    Result := False

// extctrls
function RegisterCustomPage : Boolean; alias : 'WSRegisterCustomPage':
    RegisterWSComponent ( TCustomPage , TWinCEWSCustomPage )
    Result := True

function RegisterCustomNotebook : Boolean; alias : 'WSRegisterCustomNotebook':
    RegisterWSComponent ( TCustomTabControl , TWinCEWSCustomNotebook )
    Result := True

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
    Result := False

function RegisterCustomCheckGroup : Boolean; alias : 'WSRegisterCustomCheckGroup':
    Result := False

function RegisterCustomLabeledEdit : Boolean; alias : 'WSRegisterCustomLabeledEdit':
    Result := False

function RegisterCustomPanel : Boolean; alias : 'WSRegisterCustomPanel':
    RegisterWSComponent ( TCustomPanel , TWinCEWSCustomPanel )
    Result := True

function RegisterCustomTrayIcon : Boolean; alias : 'WSRegisterCustomTrayIcon':
    Result := False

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
    RegisterWSComponent ( TCustomBitBtn , TWinCEWSBitBtn )
    Result := True

function RegisterCustomSpeedButton : Boolean; alias : 'WSRegisterCustomSpeedButton':
    Result := False

// CheckLst
function RegisterCustomCheckListBox : Boolean; alias : 'WSRegisterCustomCheckListBox':
    RegisterWSComponent ( TCustomCheckListBox , TWinCEWSCustomCheckListBox )
    Result := True

// Forms
function RegisterScrollingWinControl : Boolean; alias : 'WSRegisterScrollingWinControl':
    RegisterWSComponent ( TScrollingWinControl , TWinCEWSScrollingWinControl )
    Result := True

function RegisterScrollBox : Boolean; alias : 'WSRegisterScrollBox':
    RegisterWSComponent ( TScrollBox , TWinCEWSScrollBox )
    Result := True

function RegisterCustomFrame : Boolean; alias : 'WSRegisterCustomFrame':
    Result := False

function RegisterCustomForm : Boolean; alias : 'WSRegisterCustomForm':
    RegisterWSComponent ( TCustomForm , TWinCEWSCustomForm )
    Result := True

function RegisterHintWindow : Boolean; alias : 'WSRegisterHintWindow':
    Result := False

// Grids
function RegisterCustomGrid : Boolean; alias : 'WSRegisterCustomGrid':
    RegisterWSComponent ( TCustomGrid , TWinCEWSCustomGrid )
    Result := True

// Menus
function RegisterMenuItem : Boolean; alias : 'WSRegisterMenuItem':
    RegisterWSComponent ( TMenuItem , TWinCEWSMenuItem )
    Result := True

function RegisterMenu : Boolean; alias : 'WSRegisterMenu':
    RegisterWSComponent ( TMenu , TWinCEWSMenu )
    Result := True

function RegisterMainMenu : Boolean; alias : 'WSRegisterMainMenu':
    Result := False

function RegisterPopupMenu : Boolean; alias : 'WSRegisterPopupMenu':
    RegisterWSComponent ( TPopupMenu , TWinCEWSPopupMenu )
    Result := True

function RegisterPairSplitterSide : Boolean; alias : 'WSRegisterPairSplitterSide':
    Result := False

function RegisterCustomPairSplitter : Boolean; alias : 'WSRegisterCustomPairSplitter':
    Result := False

function RegisterCustomFloatSpinEdit : Boolean; alias : 'WSRegisterCustomFloatSpinEdit':
    RegisterWSComponent ( TCustomFloatSpinEdit , TWinCEWSCustomFloatSpinEdit )
    Result := True

function RegisterCustomRubberBand : Boolean; alias : 'WSRegisterCustomRubberBand':
    Result := False

// ShellCtrls
function RegisterCustomShellTreeView : Boolean; alias : 'WSRegisterCustomShellTreeView':
    Result := False

function RegisterCustomShellListView : Boolean; alias : 'WSRegisterCustomShellListView':
    Result := False

function RegisterLazDeviceAPIs : Boolean; alias : 'WSRegisterLazDeviceAPIs':
    //RegisterWSLazDeviceAPIs(TCDWSLazDeviceAPIs);
    Result := False

end.
