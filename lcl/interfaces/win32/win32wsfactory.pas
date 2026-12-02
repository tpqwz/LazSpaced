unit Win32WSFactory

{$mode objfpc}
{$H+}

interface
uses Classes , Controls , ComCtrls , ImgList , Calendar , StdCtrls , Spin , Dialogs , ExtCtrls , ExtDlgs , Buttons , CheckLst , Forms , Grids , Menus , ShellCtrls , WSLCLClasses , WSDialogs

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
uses Win32WSButtons , Win32WSCalendar , Win32WSCheckLst , Win32WSComCtrls , Win32WSControls , Win32WSDialogs , Win32WSExtCtrls , Win32WSExtDlgs , Win32WSForms , Win32WSGrids , Win32WSImgList , Win32WSMenus , Win32WSShellCtrls , Win32WSSpin , Win32WSStdCtrls

// imglist
function RegisterCustomImageListResolution : Boolean; alias : 'WSRegisterCustomImageListResolution':
    RegisterWSComponent ( TCustomImageListResolution , TWin32WSCustomImageListResolution )
    Result := True

// controls
function RegisterDragImageListResolution : Boolean; alias : 'WSRegisterDragImageListResolution':
    RegisterWSComponent ( TDragImageListResolution , TWin32WSDragImageListResolution )
    Result := True

function RegisterLazAccessibleObject : Boolean; alias : 'WSRegisterLazAccessibleObject':
    //      RegisterWSLazAccessibleObject(TGtk2WSLazAccessibleObject);
    //      Result := True;
    Result := False

function RegisterControl : Boolean; alias : 'WSRegisterControl':
    RegisterWSComponent ( TControl , TWin32WSControl )
    Result := True

function RegisterWinControl : Boolean; alias : 'WSRegisterWinControl':
    RegisterWSComponent ( TWinControl , TWin32WSWinControl )
    Result := True

function RegisterGraphicControl : Boolean; alias : 'WSRegisterGraphicControl':
    Result := False

function RegisterCustomControl : Boolean; alias : 'WSRegisterCustomControl':
    Result := False

// comctrls
function RegisterStatusBar : Boolean; alias : 'WSRegisterStatusBar':
    RegisterWSComponent ( TStatusBar , TWin32WSStatusBar )
    Result := True

function RegisterTabSheet : Boolean; alias : 'WSRegisterTabSheet':
    Result := False

function RegisterPageControl : Boolean; alias : 'WSRegisterPageControl':
    Result := False

function RegisterCustomListView : Boolean; alias : 'WSRegisterCustomListView':
    RegisterWSComponent ( TCustomListView , TWin32WSCustomListView )
    Result := True

function RegisterCustomProgressBar : Boolean; alias : 'WSRegisterCustomProgressBar':
    RegisterWSComponent ( TCustomProgressBar , TWin32WSProgressBar )
    Result := True

function RegisterCustomUpDown : Boolean; alias : 'WSRegisterCustomUpDown':
    Result := False

function RegisterCustomToolButton : Boolean; alias : 'WSRegisterCustomToolButton':
    Result := False

function RegisterToolBar : Boolean; alias : 'WSRegisterToolBar':
    Result := False

function RegisterCustomTrackBar : Boolean; alias : 'WSRegisterCustomTrackBar':
    RegisterWSComponent ( TCustomTrackBar , TWin32WSTrackBar )
    Result := True

function RegisterCustomTreeView : Boolean; alias : 'WSRegisterCustomTreeView':
    //RegisterWSComponent(TCustomTreeView, TWin32WSCustomTreeView);
    Result := False

// calendar
function RegisterCustomCalendar : Boolean; alias : 'WSRegisterCustomCalendar':
    RegisterWSComponent ( TCustomCalendar , TWin32WSCustomCalendar )
    Result := True

// dialogs
function RegisterCommonDialog : Boolean; alias : 'WSRegisterCommonDialog':
    RegisterWSComponent ( TCommonDialog , TWin32WSCommonDialog )
    Result := True

function RegisterFileDialog : Boolean; alias : 'WSRegisterFileDialog':
    //  RegisterWSComponent(TFileDialog, TWin32WSFileDialog);
    Result := False

function RegisterOpenDialog : Boolean; alias : 'WSRegisterOpenDialog':
    RegisterWSComponent ( TOpenDialog , TWin32WSOpenDialog )
    Result := True

function RegisterSaveDialog : Boolean; alias : 'WSRegisterSaveDialog':
    RegisterWSComponent ( TSaveDialog , TWin32WSSaveDialog )
    Result := True

function RegisterSelectDirectoryDialog : Boolean; alias : 'WSRegisterSelectDirectoryDialog':
    RegisterWSComponent ( TSelectDirectoryDialog , TWin32WSSelectDirectoryDialog )
    Result := True

function RegisterColorDialog : Boolean; alias : 'WSRegisterColorDialog':
    RegisterWSComponent ( TColorDialog , TWin32WSColorDialog )
    Result := True

function RegisterColorButton : Boolean; alias : 'WSRegisterColorButton':
    //  RegisterWSComponent(TColorButton, TWin32WSColorButton);
    Result := False

function RegisterFontDialog : Boolean; alias : 'WSRegisterFontDialog':
    RegisterWSComponent ( TFontDialog , TWin32WSFontDialog )
    Result := True

function RegisterTaskDialog : Boolean; alias : 'WSRegisterTaskDialog':
    RegisterWSComponent ( TTaskDialog , TWin32WSTaskDialog )
    Result := True

// StdCtrls
function RegisterCustomScrollBar : Boolean; alias : 'WSRegisterCustomScrollBar':
    RegisterWSComponent ( TCustomScrollBar , TWin32WSScrollBar )
    Result := True

function RegisterCustomGroupBox : Boolean; alias : 'WSRegisterCustomGroupBox':
    RegisterWSComponent ( TCustomGroupBox , TWin32WSCustomGroupBox )
    Result := True

function RegisterCustomComboBox : Boolean; alias : 'WSRegisterCustomComboBox':
    RegisterWSComponent ( TCustomComboBox , TWin32WSCustomComboBox )
    Result := True

function RegisterCustomListBox : Boolean; alias : 'WSRegisterCustomListBox':
    RegisterWSComponent ( TCustomListBox , TWin32WSCustomListBox )
    Result := True

function RegisterCustomEdit : Boolean; alias : 'WSRegisterCustomEdit':
    RegisterWSComponent ( TCustomEdit , TWin32WSCustomEdit )
    Result := True

function RegisterCustomMemo : Boolean; alias : 'WSRegisterCustomMemo':
    RegisterWSComponent ( TCustomMemo , TWin32WSCustomMemo )
    Result := True

function RegisterButtonControl : Boolean; alias : 'WSRegisterButtonControl':
    RegisterWSComponent ( TButtonControl , TWin32WSButtonControl )
    Result := True

function RegisterCustomButton : Boolean; alias : 'WSRegisterCustomButton':
    RegisterWSComponent ( TCustomButton , TWin32WSButton )
    Result := True

function RegisterCustomCheckBox : Boolean; alias : 'WSRegisterCustomCheckBox':
    RegisterWSComponent ( TCustomCheckBox , TWin32WSCustomCheckBox )
    Result := True

function RegisterToggleBox : Boolean; alias : 'WSRegisterToggleBox':
    RegisterWSComponent ( TToggleBox , TWin32WSToggleBox )
    Result := True

function RegisterRadioButton : Boolean; alias : 'WSRegisterRadioButton':
    RegisterWSComponent ( TRadioButton , TWin32WSRadioButton )
    Result := True

function RegisterCustomStaticText : Boolean; alias : 'WSRegisterCustomStaticText':
    RegisterWSComponent ( TCustomStaticText , TWin32WSCustomStaticText )
    Result := True

function RegisterCustomLabel : Boolean; alias : 'WSRegisterCustomLabel':
    Result := False

// extctrls
function RegisterCustomPage : Boolean; alias : 'WSRegisterCustomPage':
    RegisterWSComponent ( TCustomPage , TWin32WSCustomPage )
    Result := True

function RegisterCustomNotebook : Boolean; alias : 'WSRegisterCustomNotebook':
    RegisterWSComponent ( TCustomTabControl , TWin32WSCustomTabControl )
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
    RegisterWSComponent ( TCustomPanel , TWin32WSCustomPanel )
    Result := True

function RegisterCustomTrayIcon : Boolean; alias : 'WSRegisterCustomTrayIcon':
    RegisterWSComponent ( TCustomTrayIcon , TWin32WSCustomTrayIcon )
    Result := True

//ExtDlgs
function RegisterPreviewFileControl : Boolean; alias : 'WSRegisterPreviewFileControl':
    RegisterWSComponent ( TPreviewFileControl , TWin32WSPreviewFileControl )
    Result := True

function RegisterPreviewFileDialog : Boolean; alias : 'WSRegisterPreviewFileDialog':
    Result := False

function RegisterOpenPictureDialog : Boolean; alias : 'WSRegisterOpenPictureDialog':
    RegisterWSComponent ( TOpenPictureDialog , TWin32WSOpenPictureDialog )
    Result := True

function RegisterSavePictureDialog : Boolean; alias : 'WSRegisterSavePictureDialog':
    RegisterWSComponent ( TSavePictureDialog , TWin32WSSavePictureDialog )
    Result := True

function RegisterCalculatorDialog : Boolean; alias : 'WSRegisterCalculatorDialog':
    Result := False

function RegisterCalculatorForm : Boolean; alias : 'WSRegisterCalculatorForm':
    Result := False

(*function RegisterCalendarDialogForm: Boolean; alias : 'WSRegisterCalendarDialogForm';
begin
//  RegisterWSComponent(TCalendarDialogForm, TWin32WSCalendarDialogForm);
  Result := False;
end;*)

function RegisterCalendarDialog : Boolean; alias : 'WSRegisterCalendarDialog':
    Result := False

// Buttons
function RegisterCustomBitBtn : Boolean; alias : 'WSRegisterCustomBitBtn':
    RegisterWSComponent ( TCustomBitBtn , TWin32WSBitBtn )
    Result := True

function RegisterCustomSpeedButton : Boolean; alias : 'WSRegisterCustomSpeedButton':
    Result := False

// CheckLst
function RegisterCustomCheckListBox : Boolean; alias : 'WSRegisterCustomCheckListBox':
    RegisterWSComponent ( TCustomCheckListBox , TWin32WSCustomCheckListBox )
    Result := True

// Forms
function RegisterScrollingWinControl : Boolean; alias : 'WSRegisterScrollingWinControl':
    RegisterWSComponent ( TScrollingWinControl , TWin32WSScrollingWinControl )
    Result := True

function RegisterScrollBox : Boolean; alias : 'WSRegisterScrollBox':
    RegisterWSComponent ( TScrollBox , TWin32WSScrollBox )
    Result := True

function RegisterCustomFrame : Boolean; alias : 'WSRegisterCustomFrame':
    Result := False

function RegisterCustomForm : Boolean; alias : 'WSRegisterCustomForm':
    RegisterWSComponent ( TCustomForm , TWin32WSCustomForm )
    Result := True

function RegisterHintWindow : Boolean; alias : 'WSRegisterHintWindow':
    RegisterWSComponent ( THintWindow , TWin32WSHintWindow )
    Result := True

function RegisterCustomGrid : Boolean; alias : 'WSRegisterCustomGrid':
    RegisterWSComponent ( TCustomGrid , TWin32WSCustomGrid )
    Result := True

function RegisterMenuItem : Boolean; alias : 'WSRegisterMenuItem':
    RegisterWSComponent ( TMenuItem , TWin32WSMenuItem )
    Result := True

function RegisterMenu : Boolean; alias : 'WSRegisterMenu':
    RegisterWSComponent ( TMenu , TWin32WSMenu )
    Result := True

function RegisterMainMenu : Boolean; alias : 'WSRegisterMainMenu':
    Result := False

function RegisterPopupMenu : Boolean; alias : 'WSRegisterPopupMenu':
    RegisterWSComponent ( TPopupMenu , TWin32WSPopupMenu )
    Result := True

function RegisterPairSplitterSide : Boolean; alias : 'WSRegisterPairSplitterSide':
    Result := False

function RegisterCustomPairSplitter : Boolean; alias : 'WSRegisterCustomPairSplitter':
    Result := False

function RegisterCustomFloatSpinEdit : Boolean; alias : 'WSRegisterCustomFloatSpinEdit':
    RegisterWSComponent ( TCustomFloatSpinEdit , TWin32WSCustomFloatSpinEdit )
    Result := True

function RegisterCustomRubberBand : Boolean; alias : 'WSRegisterCustomRubberBand':
    Result := False

// ShellCtrls
function RegisterCustomShellTreeView : Boolean; alias : 'WSRegisterCustomShellTreeView':
    RegisterWSComponent ( TCustomShellTreeView , TWin32WSCustomShellTreeView )
    Result := True

function RegisterCustomShellListView : Boolean; alias : 'WSRegisterCustomShellListView':
    RegisterWSComponent ( TCustomShellListView , TWin32WSCustomShellListView )
    Result := True

function RegisterLazDeviceAPIs : Boolean; alias : 'WSRegisterLazDeviceAPIs':
    //RegisterWSLazDeviceAPIs(TCDWSLazDeviceAPIs);
    Result := False

end.
