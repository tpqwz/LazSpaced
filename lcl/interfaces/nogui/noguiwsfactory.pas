unit NoGUIWSFactory

{$mode objfpc}
{$H+}

interface

uses Classes , WSLCLClasses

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

// imglist
function RegisterCustomImageListResolution : Boolean; alias : 'WSRegisterCustomImageListResolution':
    Result := False

// controls
function RegisterDragImageListResolution : Boolean; alias : 'WSRegisterDragImageListResolution':
    Result := False

function RegisterLazAccessibleObject : Boolean; alias : 'WSRegisterLazAccessibleObject':
    Result := False

function RegisterControl : Boolean; alias : 'WSRegisterControl':
    Result := False

function RegisterWinControl : Boolean; alias : 'WSRegisterWinControl':
    Result := False

function RegisterGraphicControl : Boolean; alias : 'WSRegisterGraphicControl':
    Result := False

function RegisterCustomControl : Boolean; alias : 'WSRegisterCustomControl':
    Result := False

// comctrls
function RegisterStatusBar : Boolean; alias : 'WSRegisterStatusBar':
    Result := False

function RegisterTabSheet : Boolean; alias : 'WSRegisterTabSheet':
    Result := False

function RegisterPageControl : Boolean; alias : 'WSRegisterPageControl':
    Result := False

function RegisterCustomListView : Boolean; alias : 'WSRegisterCustomListView':
    Result := False

function RegisterCustomProgressBar : Boolean; alias : 'WSRegisterCustomProgressBar':
    Result := False

function RegisterCustomUpDown : Boolean; alias : 'WSRegisterCustomUpDown':
    Result := False

function RegisterCustomToolButton : Boolean; alias : 'WSRegisterCustomToolButton':
    Result := False

function RegisterToolBar : Boolean; alias : 'WSRegisterToolBar':
    Result := False

function RegisterCustomTrackBar : Boolean; alias : 'WSRegisterCustomTrackBar':
    Result := False

function RegisterCustomTreeView : Boolean; alias : 'WSRegisterCustomTreeView':
    Result := False

// calendar
function RegisterCustomCalendar : Boolean; alias : 'WSRegisterCustomCalendar':
    Result := False

// dialogs
function RegisterCommonDialog : Boolean; alias : 'WSRegisterCommonDialog':
    Result := False

function RegisterFileDialog : Boolean; alias : 'WSRegisterFileDialog':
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
    Result := False

// StdCtrls
function RegisterCustomScrollBar : Boolean; alias : 'WSRegisterCustomScrollBar':
    Result := False

function RegisterCustomGroupBox : Boolean; alias : 'WSRegisterCustomGroupBox':
    Result := False

function RegisterCustomComboBox : Boolean; alias : 'WSRegisterCustomComboBox':
    Result := False

function RegisterCustomListBox : Boolean; alias : 'WSRegisterCustomListBox':
    Result := False

function RegisterCustomEdit : Boolean; alias : 'WSRegisterCustomEdit':
    Result := False

function RegisterCustomMemo : Boolean; alias : 'WSRegisterCustomMemo':
    Result := False

function RegisterButtonControl : Boolean; alias : 'WSRegisterButtonControl':
    Result := False

function RegisterCustomButton : Boolean; alias : 'WSRegisterCustomButton':
    Result := False

function RegisterCustomCheckBox : Boolean; alias : 'WSRegisterCustomCheckBox':
    Result := False

function RegisterToggleBox : Boolean; alias : 'WSRegisterToggleBox':
    Result := False

function RegisterRadioButton : Boolean; alias : 'WSRegisterRadioButton':
    Result := False

function RegisterCustomStaticText : Boolean; alias : 'WSRegisterCustomStaticText':
    Result := False

function RegisterCustomLabel : Boolean; alias : 'WSRegisterCustomLabel':
    Result := False

// extctrls
function RegisterCustomPage : Boolean; alias : 'WSRegisterCustomPage':
    Result := False

function RegisterCustomNotebook : Boolean; alias : 'WSRegisterCustomNotebook':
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
    Result := False

function RegisterCustomCheckGroup : Boolean; alias : 'WSRegisterCustomCheckGroup':
    Result := False

function RegisterCustomLabeledEdit : Boolean; alias : 'WSRegisterCustomLabeledEdit':
    Result := False

function RegisterCustomPanel : Boolean; alias : 'WSRegisterCustomPanel':
    Result := False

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

function RegisterCalendarDialog : Boolean; alias : 'WSRegisterCalendarDialog':
    Result := False

// Buttons
function RegisterCustomBitBtn : Boolean; alias : 'WSRegisterCustomBitBtn':
    Result := False

function RegisterCustomSpeedButton : Boolean; alias : 'WSRegisterCustomSpeedButton':
    Result := False

// CheckLst
function RegisterCustomCheckListBox : Boolean; alias : 'WSRegisterCustomCheckListBox':
    Result := False

// Forms
function RegisterScrollingWinControl : Boolean; alias : 'WSRegisterScrollingWinControl':
    Result := False

function RegisterScrollBox : Boolean; alias : 'WSRegisterScrollBox':
    Result := False

function RegisterCustomFrame : Boolean; alias : 'WSRegisterCustomFrame':
    Result := False

function RegisterCustomForm : Boolean; alias : 'WSRegisterCustomForm':
    Result := False

function RegisterHintWindow : Boolean; alias : 'WSRegisterHintWindow':
    Result := False

// Grids
function RegisterCustomGrid : Boolean; alias : 'WSRegisterCustomGrid':
    Result := False

// Menus
function RegisterMenuItem : Boolean; alias : 'WSRegisterMenuItem':
    Result := False

function RegisterMenu : Boolean; alias : 'WSRegisterMenu':
    Result := False

function RegisterMainMenu : Boolean; alias : 'WSRegisterMainMenu':
    Result := False

function RegisterPopupMenu : Boolean; alias : 'WSRegisterPopupMenu':
    Result := False

function RegisterPairSplitterSide : Boolean; alias : 'WSRegisterPairSplitterSide':
    Result := False

function RegisterCustomPairSplitter : Boolean; alias : 'WSRegisterCustomPairSplitter':
    Result := False

// Spin
function RegisterCustomFloatSpinEdit : Boolean; alias : 'WSRegisterCustomFloatSpinEdit':
    Result := False

// RubberBand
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
