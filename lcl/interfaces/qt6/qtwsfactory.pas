unit QtWSFactory

{$mode objfpc}
{$H+}

interface
uses Classes , Controls , ComCtrls , Calendar , StdCtrls , Spin , Grids , Dialogs , ExtCtrls , Buttons , CheckLst , Forms , Menus , RubberBand , PairSplitter , WSLCLClasses , WSDialogs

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
uses QtWSButtons , QtWSCalendar , QtWSCheckLst , QtWSComCtrls , QtWSControls , QtWSDialogs , QtWSExtCtrls , QtWSForms , QtWSMenus , QtWSPairSplitter , QtWSSpin , QtWSStdCtrls , QtWSGrids , QtWSDesigner

// imglist
function RegisterCustomImageListResolution : Boolean; alias : 'WSRegisterCustomImageListResolution':
    Result := False

// controls
function RegisterDragImageListResolution : Boolean; alias : 'WSRegisterDragImageListResolution':
    RegisterWSComponent ( TDragImageListResolution , TQtWSDragImageListResolution )
    Result := True

function RegisterLazAccessibleObject : Boolean; alias : 'WSRegisterLazAccessibleObject':
    {$IFDEF QTACCESSIBILITY}
    RegisterWSLazAccessibleObject ( TQtWSLazAccessibleObject )
    Result := True
    {$ELSE}
    Result := False
    {$ENDIF}

function RegisterControl : Boolean; alias : 'WSRegisterControl':
    RegisterWSComponent ( TControl , TQtWSControl )
    Result := True

function RegisterWinControl : Boolean; alias : 'WSRegisterWinControl':
    RegisterWSComponent ( TWinControl , TQtWSWinControl )
    Result := True

function RegisterGraphicControl : Boolean; alias : 'WSRegisterGraphicControl':
    Result := False

function RegisterCustomControl : Boolean; alias : 'WSRegisterCustomControl':
    RegisterWSComponent ( TCustomControl , TQtWSCustomControl )
    Result := True

// comctrls
function RegisterStatusBar : Boolean; alias : 'WSRegisterStatusBar':
    RegisterWSComponent ( TStatusBar , TQtWSStatusBar )
    Result := True

function RegisterTabSheet : Boolean; alias : 'WSRegisterTabSheet':
    Result := False

function RegisterPageControl : Boolean; alias : 'WSRegisterPageControl':
    Result := False

function RegisterCustomListView : Boolean; alias : 'WSRegisterCustomListView':
    RegisterWSComponent ( TCustomListView , TQtWSCustomListView )
    Result := True

function RegisterCustomProgressBar : Boolean; alias : 'WSRegisterCustomProgressBar':
    RegisterWSComponent ( TCustomProgressBar , TQtWSProgressBar )
    Result := True

function RegisterCustomUpDown : Boolean; alias : 'WSRegisterCustomUpDown':
    Result := False

function RegisterCustomToolButton : Boolean; alias : 'WSRegisterCustomToolButton':
    Result := False

function RegisterToolBar : Boolean; alias : 'WSRegisterToolBar':
    RegisterWSComponent ( TToolBar , TQtWSToolBar )
    Result := True

function RegisterCustomTrackBar : Boolean; alias : 'WSRegisterCustomTrackBar':
    RegisterWSComponent ( TCustomTrackBar , TQtWSTrackBar )
    Result := True

function RegisterCustomTreeView : Boolean; alias : 'WSRegisterCustomTreeView':
    Result := False

// calendar
function RegisterCustomCalendar : Boolean; alias : 'WSRegisterCustomCalendar':
    RegisterWSComponent ( TCustomCalendar , TQtWSCustomCalendar )
    Result := True

// dialogs
function RegisterCommonDialog : Boolean; alias : 'WSRegisterCommonDialog':
    RegisterWSComponent ( TCommonDialog , TQtWSCommonDialog )
    Result := True

function RegisterFileDialog : Boolean; alias : 'WSRegisterFileDialog':
    RegisterWSComponent ( TFileDialog , TQtWSFileDialog )
    Result := True

function RegisterOpenDialog : Boolean; alias : 'WSRegisterOpenDialog':
    RegisterWSComponent ( TOpenDialog , TQtWSOpenDialog )
    Result := True

function RegisterSaveDialog : Boolean; alias : 'WSRegisterSaveDialog':
    Result := False

function RegisterSelectDirectoryDialog : Boolean; alias : 'WSRegisterSelectDirectoryDialog':
    RegisterWSComponent ( TSelectDirectoryDialog , TQtWSSelectDirectoryDialog )
    Result := True

function RegisterColorDialog : Boolean; alias : 'WSRegisterColorDialog':
    RegisterWSComponent ( TColorDialog , TQtWSColorDialog )
    Result := True

function RegisterColorButton : Boolean; alias : 'WSRegisterColorButton':
    Result := False

function RegisterFontDialog : Boolean; alias : 'WSRegisterFontDialog':
    RegisterWSComponent ( TFontDialog , TQtWSFontDialog )
    Result := True

function RegisterTaskDialog : Boolean; alias : 'WSRegisterTaskDialog':
    RegisterWSComponent ( TTaskDialog , TWSTaskDialog )
    Result := True

// StdCtrls
function RegisterCustomScrollBar : Boolean; alias : 'WSRegisterCustomScrollBar':
    RegisterWSComponent ( TCustomScrollBar , TQtWSScrollBar )
    Result := True

function RegisterCustomGroupBox : Boolean; alias : 'WSRegisterCustomGroupBox':
    RegisterWSComponent ( TCustomGroupBox , TQtWSCustomGroupBox )
    Result := True

function RegisterCustomComboBox : Boolean; alias : 'WSRegisterCustomComboBox':
    RegisterWSComponent ( TCustomComboBox , TQtWSCustomComboBox )
    Result := True

function RegisterCustomListBox : Boolean; alias : 'WSRegisterCustomListBox':
    RegisterWSComponent ( TCustomListBox , TQtWSCustomListBox )
    Result := True

function RegisterCustomEdit : Boolean; alias : 'WSRegisterCustomEdit':
    RegisterWSComponent ( TCustomEdit , TQtWSCustomEdit )
    Result := True

function RegisterCustomMemo : Boolean; alias : 'WSRegisterCustomMemo':
    RegisterWSComponent ( TCustomMemo , TQtWSCustomMemo )
    Result := True

function RegisterButtonControl : Boolean; alias : 'WSRegisterButtonControl':
    Result := False

function RegisterCustomButton : Boolean; alias : 'WSRegisterCustomButton':
    RegisterWSComponent ( TCustomButton , TQtWSButton )
    Result := True

function RegisterCustomCheckBox : Boolean; alias : 'WSRegisterCustomCheckBox':
    RegisterWSComponent ( TCustomCheckBox , TQtWSCustomCheckBox )
    Result := True

function RegisterToggleBox : Boolean; alias : 'WSRegisterToggleBox':
    RegisterWSComponent ( TToggleBox , TQtWSToggleBox )
    Result := True

function RegisterRadioButton : Boolean; alias : 'WSRegisterRadioButton':
    RegisterWSComponent ( TRadioButton , TQtWSRadioButton )
    Result := True

function RegisterCustomStaticText : Boolean; alias : 'WSRegisterCustomStaticText':
    RegisterWSComponent ( TCustomStaticText , TQtWSCustomStaticText )
    Result := True

function RegisterCustomLabel : Boolean; alias : 'WSRegisterCustomLabel':
    Result := False

// extctrls
function RegisterCustomPage : Boolean; alias : 'WSRegisterCustomPage':
    RegisterWSComponent ( TCustomPage , TQtWSCustomPage )
    Result := True

function RegisterCustomNotebook : Boolean; alias : 'WSRegisterCustomNotebook':
    RegisterWSComponent ( TCustomTabControl , TQtWSCustomTabControl )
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
    RegisterWSComponent ( TCustomRadioGroup , TQtWSCustomRadioGroup )
    Result := True

function RegisterCustomCheckGroup : Boolean; alias : 'WSRegisterCustomCheckGroup':
    RegisterWSComponent ( TCustomCheckGroup , TQtWSCustomCheckGroup )
    Result := True

function RegisterCustomLabeledEdit : Boolean; alias : 'WSRegisterCustomLabeledEdit':
    Result := False

function RegisterCustomPanel : Boolean; alias : 'WSRegisterCustomPanel':
    RegisterWSComponent ( TCustomPanel , TQtWSCustomPanel )
    Result := True

function RegisterCustomTrayIcon : Boolean; alias : 'WSRegisterCustomTrayIcon':
    RegisterWSComponent ( TCustomTrayIcon , TQtWSCustomTrayIcon )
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
  Result := False;
end;*)

function RegisterCalendarDialog : Boolean; alias : 'WSRegisterCalendarDialog':
    Result := False

// Buttons
function RegisterCustomBitBtn : Boolean; alias : 'WSRegisterCustomBitBtn':
    RegisterWSComponent ( TCustomBitBtn , TQtWSBitBtn )
    Result := True

function RegisterCustomSpeedButton : Boolean; alias : 'WSRegisterCustomSpeedButton':
    Result := False

// CheckLst
function RegisterCustomCheckListBox : Boolean; alias : 'WSRegisterCustomCheckListBox':
    RegisterWSComponent ( TCustomCheckListBox , TQtWSCustomCheckListBox )
    Result := True

// Forms
function RegisterScrollingWinControl : Boolean; alias : 'WSRegisterScrollingWinControl':
    RegisterWSComponent ( TScrollingWinControl , TQtWSScrollingWinControl )
    Result := True

function RegisterScrollBox : Boolean; alias : 'WSRegisterScrollBox':
    RegisterWSComponent ( TScrollBox , TQtWSScrollBox )
    Result := True

function RegisterCustomFrame : Boolean; alias : 'WSRegisterCustomFrame':
    RegisterWSComponent ( TCustomFrame , TQtWSCustomFrame )
    Result := True

function RegisterCustomForm : Boolean; alias : 'WSRegisterCustomForm':
    RegisterWSComponent ( TCustomForm , TQtWSCustomForm )
    Result := True

function RegisterHintWindow : Boolean; alias : 'WSRegisterHintWindow':
    RegisterWSComponent ( THintWindow , TQtWSHintWindow )
    Result := True

function RegisterCustomGrid : Boolean; alias : 'WSRegisterCustomGrid':
    RegisterWSComponent ( TCustomGrid , TQtWSCustomGrid )
    Result := True

function RegisterMenuItem : Boolean; alias : 'WSRegisterMenuItem':
    RegisterWSComponent ( TMenuItem , TQtWSMenuItem )
    Result := True

function RegisterMenu : Boolean; alias : 'WSRegisterMenu':
    RegisterWSComponent ( TMenu , TQtWSMenu )
    Result := True

function RegisterMainMenu : Boolean; alias : 'WSRegisterMainMenu':
    Result := False

function RegisterPopupMenu : Boolean; alias : 'WSRegisterPopupMenu':
    RegisterWSComponent ( TPopupMenu , TQtWSPopupMenu )
    Result := True

function RegisterPairSplitterSide : Boolean; alias : 'WSRegisterPairSplitterSide':
    RegisterWSComponent ( TPairSplitterSide , TQtWSPairSplitterSide )
    Result := True

function RegisterCustomPairSplitter : Boolean; alias : 'WSRegisterCustomPairSplitter':
    Result := False

function RegisterCustomFloatSpinEdit : Boolean; alias : 'WSRegisterCustomFloatSpinEdit':
    RegisterWSComponent ( TCustomFloatSpinEdit , TQtWSCustomFloatSpinEdit )
    Result := True

function RegisterCustomRubberBand : Boolean; alias : 'WSRegisterCustomRubberBand':
    RegisterWSComponent ( TCustomRubberBand , TQtWSCustomRubberBand )
    Result := True

// ShellCtrls
function RegisterCustomShellTreeView : Boolean; alias : 'WSRegisterCustomShellTreeView':
    Result := False

function RegisterCustomShellListView : Boolean; alias : 'WSRegisterCustomShellListView':
    Result := False

function RegisterLazDeviceAPIs : Boolean; alias : 'WSRegisterLazDeviceAPIs':
    //RegisterWSLazDeviceAPIs(TCDWSLazDeviceAPIs);
    Result := False

procedure Init:
    // Keep a dummy Init to hide compiler messages "unit not used".
    // The unit is used by the "alias" functions.

initialization
Init

end.
