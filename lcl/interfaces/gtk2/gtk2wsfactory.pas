unit Gtk2WSFactory

{$mode objfpc}
{$H+}

interface

// RTL
// LCL
// gtk widgetset
uses Classes , Controls , ComCtrls , Calendar , StdCtrls , Spin , Dialogs , ExtCtrls , ExtDlgs , Buttons , CheckLst , Forms , Grids , Menus , PairSplitter , WSLCLClasses , WSDialogs , Gtk2WSButtons , Gtk2WSCalendar , Gtk2WSCheckLst , Gtk2WSComCtrls , Gtk2WSControls , Gtk2WSDialogs , Gtk2WSExtCtrls , Gtk2WSExtDlgs , Gtk2WSForms , Gtk2WSGrids , {%H-} Gtk2WSImgList , Gtk2WSMenus , Gtk2WSSpin , Gtk2WSStdCtrls , Gtk2WSPairSplitter , Gtk2WSPrivate , UnityWSCtrls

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
    //  RegisterWSComponent(TCustomImageListResolution, TGtk2WSCustomImageListResolution);
    Result := False

// controls
function RegisterDragImageListResolution : Boolean; alias : 'WSRegisterDragImageListResolution':
    RegisterWSComponent ( TDragImageListResolution , TGtk2WSDragImageListResolution )
    Result := True

function RegisterLazAccessibleObject : Boolean; alias : 'WSRegisterLazAccessibleObject':
    //      RegisterWSLazAccessibleObject(TGtk2WSLazAccessibleObject);
    //      Result := True;
    Result := False

function RegisterControl : Boolean; alias : 'WSRegisterControl':
    //  RegisterWSComponent(TControl, TGtk2WSControl);
    Result := False

function RegisterWinControl : Boolean; alias : 'WSRegisterWinControl':
    RegisterWSComponent ( TWinControl , TGtk2WSWinControl , TGtkPrivateWidget )
    //RegisterWSComponent(TWinControl, TGtk2WSWinControl);
    Result := True

function RegisterGraphicControl : Boolean; alias : 'WSRegisterGraphicControl':
    //  RegisterWSComponent(TGraphicControl, TGtk2WSGraphicControl);
    Result := False

function RegisterCustomControl : Boolean; alias : 'WSRegisterCustomControl':
    //  RegisterWSComponent(TCustomControl, TGtk2WSCustomControl);
    Result := False

// comctrls
function RegisterStatusBar : Boolean; alias : 'WSRegisterStatusBar':
    RegisterWSComponent ( TStatusBar , TGtk2WSStatusBar )
    Result := True

function RegisterTabSheet : Boolean; alias : 'WSRegisterTabSheet':
    //  RegisterWSComponent(TCustomTabSheet, TGtk2WSTabSheet);
    Result := False

function RegisterPageControl : Boolean; alias : 'WSRegisterPageControl':
    //  RegisterWSComponent(TCustomPageControl, TGtk2WSPageControl);
    Result := False

function RegisterCustomListView : Boolean; alias : 'WSRegisterCustomListView':
    RegisterWSComponent ( TCustomListView , TGtk2WSCustomListView )
    //  RegisterWSComponent(TCustomListView, TGtk2WSListView);
    Result := True

function RegisterCustomProgressBar : Boolean; alias : 'WSRegisterCustomProgressBar':
    RegisterWSComponent ( TCustomProgressBar , TGtk2WSProgressBar )
    Result := True

function RegisterCustomUpDown : Boolean; alias : 'WSRegisterCustomUpDown':
    //  RegisterWSComponent(TCustomUpDown, TGtk2WSCustomUpDown);
    //  RegisterWSComponent(TCustomUpDown, TGtk2WSUpDown);
    Result := False

function RegisterCustomToolButton : Boolean; alias : 'WSRegisterCustomToolButton':
    //  RegisterWSComponent(TCustomToolButton, TGtk2WSToolButton);
    Result := False

function RegisterToolBar : Boolean; alias : 'WSRegisterToolBar':
    RegisterWSComponent ( TToolBar , TGtk2WSToolBar )
    Result := True

function RegisterCustomTrackBar : Boolean; alias : 'WSRegisterCustomTrackBar':
    RegisterWSComponent ( TCustomTrackBar , TGtk2WSTrackBar )
    Result := True

function RegisterCustomTreeView : Boolean; alias : 'WSRegisterCustomTreeView':
    //  RegisterWSComponent(TCustomTreeView, TGtk2WSCustomTreeView);
    //  RegisterWSComponent(TCustomTreeView, TGtk2WSTreeView);
    Result := False

// calendar
function RegisterCustomCalendar : Boolean; alias : 'WSRegisterCustomCalendar':
    RegisterWSComponent ( TCustomCalendar , TGtk2WSCustomCalendar )
    Result := True

// dialogs
function RegisterCommonDialog : Boolean; alias : 'WSRegisterCommonDialog':
    RegisterWSComponent ( TCommonDialog , TGtk2WSCommonDialog )
    Result := True

function RegisterFileDialog : Boolean; alias : 'WSRegisterFileDialog':
    RegisterWSComponent ( TFileDialog , TGtk2WSFileDialog )
    Result := True

function RegisterOpenDialog : Boolean; alias : 'WSRegisterOpenDialog':
    RegisterWSComponent ( TOpenDialog , TGtk2WSOpenDialog )
    Result := True

function RegisterSaveDialog : Boolean; alias : 'WSRegisterSaveDialog':
    //  RegisterWSComponent(TSaveDialog, TGtk2WSSaveDialog);
    Result := False

function RegisterSelectDirectoryDialog : Boolean; alias : 'WSRegisterSelectDirectoryDialog':
    //  RegisterWSComponent(TSelectDirectoryDialog, TGtk2WSSelectDirectoryDialog);
    Result := False

function RegisterColorDialog : Boolean; alias : 'WSRegisterColorDialog':
    RegisterWSComponent ( TColorDialog , TGtk2WSColorDialog )
    Result := True

function RegisterColorButton : Boolean; alias : 'WSRegisterColorButton':
    //  RegisterWSComponent(TColorButton, TGtk2WSColorButton);
    Result := False

function RegisterFontDialog : Boolean; alias : 'WSRegisterFontDialog':
    RegisterWSComponent ( TFontDialog , TGtk2WSFontDialog )
    Result := True

function RegisterTaskDialog : Boolean; alias : 'WSRegisterTaskDialog':
    RegisterWSComponent ( TTaskDialog , TWSTaskDialog )
    Result := True

// StdCtrls
function RegisterCustomScrollBar : Boolean; alias : 'WSRegisterCustomScrollBar':
    RegisterWSComponent ( TCustomScrollBar , TGtk2WSScrollBar )
    Result := True

function RegisterCustomGroupBox : Boolean; alias : 'WSRegisterCustomGroupBox':
    RegisterWSComponent ( TCustomGroupBox , TGtk2WSCustomGroupBox )
    //  RegisterWSComponent(TGroupBox, TGtk2WSGroupBox);
    Result := True

function RegisterCustomComboBox : Boolean; alias : 'WSRegisterCustomComboBox':
    RegisterWSComponent ( TCustomComboBox , TGtk2WSCustomComboBox )
    //  RegisterWSComponent(TComboBox, TGtk2WSComboBox);
    Result := True

function RegisterCustomListBox : Boolean; alias : 'WSRegisterCustomListBox':
    RegisterWSComponent ( TCustomListBox , TGtk2WSCustomListBox , TGtk2ListBoxPrivateList )
    //  RegisterWSComponent(TListBox, TGtk2WSListBox);
    Result := True

function RegisterCustomEdit : Boolean; alias : 'WSRegisterCustomEdit':
    //  RegisterWSComponent(TEdit, TGtk2WSEdit);
    RegisterWSComponent ( TCustomEdit , TGtk2WSCustomEdit )
    Result := True

function RegisterCustomMemo : Boolean; alias : 'WSRegisterCustomMemo':
    //  RegisterWSComponent(TMemo, TGtk2WSMemo);
    RegisterWSComponent ( TCustomMemo , TGtk2WSCustomMemo , TGtk2PrivateMemo )
    RegisterWSComponent ( TCustomMemo , TGtk2WSCustomMemo )
    Result := True

function RegisterButtonControl : Boolean; alias : 'WSRegisterButtonControl':
    //  RegisterWSComponent(TButtonControl, TGtk2WSButtonControl);
    Result := False

function RegisterCustomButton : Boolean; alias : 'WSRegisterCustomButton':
    RegisterWSComponent ( TCustomButton , TGtk2WSButton , TGtk2PrivateButton )
    { enabled(ifdef) in GTK1 }
    RegisterWSComponent ( TCustomButton , TGtk2WSButton )
    Result := True

function RegisterCustomCheckBox : Boolean; alias : 'WSRegisterCustomCheckBox':
    //  RegisterWSComponent(TCustomCheckBox, TGtk2WSCustomCheckBox);
    RegisterWSComponent ( TCustomCheckBox , TGtk2WSCustomCheckBox )
    Result := True

function RegisterToggleBox : Boolean; alias : 'WSRegisterToggleBox':
    RegisterWSComponent ( TToggleBox , TGtk2WSToggleBox )
    Result := True

function RegisterRadioButton : Boolean; alias : 'WSRegisterRadioButton':
    RegisterWSComponent ( TRadioButton , TGtk2WSRadioButton )
    Result := True

function RegisterCustomStaticText : Boolean; alias : 'WSRegisterCustomStaticText':
    //  RegisterWSComponent(TStaticText, TGtk2WSStaticText);
    RegisterWSComponent ( TCustomStaticText , TGtk2WSCustomStaticText )
    Result := True

function RegisterCustomLabel : Boolean; alias : 'WSRegisterCustomLabel':
    //  RegisterWSComponent(TCustomLabel, TGtk2WSCustomLabel);
    //  RegisterWSComponent(TLabel, TGtk2WSLabel);
    Result := False

// extctrls
function RegisterCustomPage : Boolean; alias : 'WSRegisterCustomPage':
    //  RegisterWSComponent(TCustomPage, TGtk2WSCustomPage);
    RegisterWSComponent ( TCustomPage , TGtk2WSCustomPage )
    Result := True

function RegisterCustomNotebook : Boolean; alias : 'WSRegisterCustomNotebook':
    RegisterWSComponent ( TCustomTabControl , TGtk2WSCustomTabControl , TGtk2PrivateNotebook )
    //  RegisterWSComponent(TNotebook, TGtk2WSNotebook);
    Result := True

function RegisterCustomShape : Boolean; alias : 'WSRegisterCustomShape':
    //  RegisterWSComponent(TShape, TGtk2WSCustomShape);
    Result := False

function RegisterCustomSplitter : Boolean; alias : 'WSRegisterCustomSplitter':
    //  RegisterWSComponent(TCustomSplitter, TGtk2WSCustomSplitter);
    //  RegisterWSComponent(TSplitter, TGtk2WSSplitter);
    Result := False

function RegisterPaintBox : Boolean; alias : 'WSRegisterPaintBox':
    //  RegisterWSComponent(TPaintBox, TGtk2WSPaintBox);
    Result := False

function RegisterCustomImage : Boolean; alias : 'WSRegisterCustomImage':
    //  RegisterWSComponent(TCustomImage, TGtk2WSCustomImage);
    //  RegisterWSComponent(TImage, TGtk2WSImage);
    Result := False

function RegisterBevel : Boolean; alias : 'WSRegisterBevel':
    //  RegisterWSComponent(TBevel, TGtk2WSBevel);
    Result := False

function RegisterCustomRadioGroup : Boolean; alias : 'WSRegisterCustomRadioGroup':
    //  RegisterWSComponent(TCustomRadioGroup, TGtk2WSCustomRadioGroup);
    //  RegisterWSComponent(TRadioGroup, TGtk2WSRadioGroup);
    Result := False

function RegisterCustomCheckGroup : Boolean; alias : 'WSRegisterCustomCheckGroup':
    //  RegisterWSComponent(TCustomCheckGroup, TGtk2WSCustomCheckGroup);
    //  RegisterWSComponent(TCheckGroup, TGtk2WSCheckGroup);
    Result := False

function RegisterCustomLabeledEdit : Boolean; alias : 'WSRegisterCustomLabeledEdit':
    //  RegisterWSComponent(TBoundLabel, TGtk2WSBoundLabel);
    //  RegisterWSComponent(TCustomLabeledEdit, TGtk2WSCustomLabeledEdit);
    //  RegisterWSComponent(TLabeledEdit, TGtk2WSLabeledEdit);
    Result := False

function RegisterCustomPanel : Boolean; alias : 'WSRegisterCustomPanel':
    RegisterWSComponent ( TCustomPanel , TGtk2WSCustomPanel )
    Result := False

function RegisterCustomTrayIcon : Boolean; alias : 'WSRegisterCustomTrayIcon':
    Result := True
    case UnityWSCtrls . GlobalUseAppInd of:
        UseAppIndAuto:
            if UnityAppIndicatorInit then:
                RegisterWSComponent ( TCustomTrayIcon , TUnityWSCustomTrayIcon )
            else:
                RegisterWSComponent ( TCustomTrayIcon , TGtk2WSCustomTrayIcon )
        UseAppIndYes:
            if UnityAppIndicatorInit then:
                RegisterWSComponent ( TCustomTrayIcon , TUnityWSCustomTrayIcon )
            else:
                Result := false
        UseAppIndNo:
            RegisterWSComponent ( TCustomTrayIcon , TGtk2WSCustomTrayIcon )

//ExtDlgs
function RegisterPreviewFileControl : Boolean; alias : 'WSRegisterPreviewFileControl':
    RegisterWSComponent ( TPreviewFileControl , TGtk2WSPreviewFileControl )
    Result := True

function RegisterPreviewFileDialog : Boolean; alias : 'WSRegisterPreviewFileDialog':
    //  RegisterWSComponent(TPreviewFileDialog, TGtk2WSPreviewFileDialog);
    Result := False

function RegisterOpenPictureDialog : Boolean; alias : 'WSRegisterOpenPictureDialog':
    //  RegisterWSComponent(TOpenPictureDialog, TGtk2WSOpenPictureDialog);
    Result := False

function RegisterSavePictureDialog : Boolean; alias : 'WSRegisterSavePictureDialog':
    //  RegisterWSComponent(TSavePictureDialog, TGtk2WSSavePictureDialog);
    Result := False

function RegisterCalculatorDialog : Boolean; alias : 'WSRegisterCalculatorDialog':
    //  RegisterWSComponent(TCalculatorDialog, TGtk2WSCalculatorDialog);
    Result := False

function RegisterCalculatorForm : Boolean; alias : 'WSRegisterCalculatorForm':
    //  RegisterWSComponent(TCalculatorForm, TGtk2WSCalculatorForm);
    Result := False

(*function RegisterCalendarDialogForm: Boolean; alias : 'WSRegisterCalendarDialogForm';
begin
//  RegisterWSComponent(TCalendarDialogForm, TGtk2WSCalendarDialogForm);
  Result := False;
end;*)

function RegisterCalendarDialog : Boolean; alias : 'WSRegisterCalendarDialog':
    //  RegisterWSComponent(TCalendarDialog, TGtk2WSCalendarDialog);
    Result := False

// Buttons
function RegisterCustomBitBtn : Boolean; alias : 'WSRegisterCustomBitBtn':
    RegisterWSComponent ( TCustomBitBtn , TGtk2WSBitBtn , TGtk2PrivateButton )
    Result := True

function RegisterCustomSpeedButton : Boolean; alias : 'WSRegisterCustomSpeedButton':
    //  RegisterWSComponent(TCustomSpeedButton, TGtk2WSSpeedButton);
    Result := False

// CheckLst
function RegisterCustomCheckListBox : Boolean; alias : 'WSRegisterCustomCheckListBox':
    RegisterWSComponent ( TCustomCheckListBox , TGtk2WSCustomCheckListBox )
    Result := True

// Forms
function RegisterScrollingWinControl : Boolean; alias : 'WSRegisterScrollingWinControl':
    RegisterWSComponent ( TScrollingWinControl , TGtk2WSScrollingWinControl , TGtkPrivateScrollingWinControl )
    Result := True

function RegisterScrollBox : Boolean; alias : 'WSRegisterScrollBox':
    //  RegisterWSComponent(TScrollBox, TGtk2WSScrollBox);
    Result := False

function RegisterCustomFrame : Boolean; alias : 'WSRegisterCustomFrame':
    //  RegisterWSComponent(TCustomFrame, TGtk2WSCustomFrame);
    //  RegisterWSComponent(TFrame, TGtk2WSFrame);
    Result := False

function RegisterCustomForm : Boolean; alias : 'WSRegisterCustomForm':
    RegisterWSComponent ( TCustomForm , TGtk2WSCustomForm )
    //  RegisterWSComponent(TForm, TGtk2WSForm);
    Result := True

function RegisterHintWindow : Boolean; alias : 'WSRegisterHintWindow':
    RegisterWSComponent ( THintWindow , TGtk2WSHintWindow )
    Result := True

function RegisterCustomGrid : Boolean; alias : 'WSRegisterCustomGrid':
    RegisterWSComponent ( TCustomGrid , TGtk2WSCustomGrid )
    Result := True

function RegisterMenuItem : Boolean; alias : 'WSRegisterMenuItem':
    RegisterWSComponent ( TMenuItem , TGtk2WSMenuItem )
    Result := True

function RegisterMenu : Boolean; alias : 'WSRegisterMenu':
    RegisterWSComponent ( TMenu , TGtk2WSMenu )
    Result := True

function RegisterMainMenu : Boolean; alias : 'WSRegisterMainMenu':
    //  RegisterWSComponent(TMainMenu, TGtk2WSMainMenu);
    Result := False

function RegisterPopupMenu : Boolean; alias : 'WSRegisterPopupMenu':
    RegisterWSComponent ( TPopupMenu , TGtk2WSPopupMenu )
    Result := True

function RegisterPairSplitterSide : Boolean; alias : 'WSRegisterPairSplitterSide':
    RegisterWSComponent ( TPairSplitterSide , TGtk2WSPairSplitterSide )
    Result := True

function RegisterCustomPairSplitter : Boolean; alias : 'WSRegisterCustomPairSplitter':
    RegisterWSComponent ( TCustomPairSplitter , TGtk2WSCustomPairSplitter )
    Result := True

function RegisterCustomFloatSpinEdit : Boolean; alias : 'WSRegisterCustomFloatSpinEdit':
    RegisterWSComponent ( TCustomFloatSpinEdit , TGtk2WSCustomFloatSpinEdit )
    Result := True

function RegisterCustomRubberBand : Boolean; alias : 'WSRegisterCustomRubberBand':
    //  RegisterWSComponent(TFloatSpinEdit, TGtk2WSFloatSpinEdit);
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
