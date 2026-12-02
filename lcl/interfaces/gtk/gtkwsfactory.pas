unit GtkWSFactory

{$mode objfpc}
{$H+}

interface
uses Classes , Controls , ComCtrls , ImgList , Calendar , StdCtrls , Spin , Dialogs , ExtCtrls , ExtDlgs , Buttons , CheckLst , Forms , Grids , Menus , PairSplitter , WSLCLClasses , WSDialogs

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
uses GtkWSButtons , GtkWSCalendar , GtkWSCheckLst , GtkWSComCtrls , GtkWSControls , GtkWSDialogs , GtkWSExtCtrls , GtkWSExtDlgs , GtkWSForms , GtkWSGrids , GtkWSImgList , GtkWSMenus , GtkWSSpin , GtkWSStdCtrls , GtkWSPairSplitter , GtkWSPrivate , Gtk1WSPrivate

// imglist
function RegisterCustomImageListResolution : Boolean; alias : 'WSRegisterCustomImageListResolution':
    //  RegisterWSComponent(TImageList, TGtkWSImageList);
    //  RegisterWSComponent(TCustomImageListResolution, TGtkWSCustomImageListResolution);
    Result := False

// controls
function RegisterDragImageListResolution : Boolean; alias : 'WSRegisterDragImageListResolution':
    RegisterWSComponent ( TDragImageListResolution , TGtkWSDragImageListResolution )
    Result := True

function RegisterLazAccessibleObject : Boolean; alias : 'WSRegisterLazAccessibleObject':
    Result := False

function RegisterControl : Boolean; alias : 'WSRegisterControl':
    //  RegisterWSComponent(TControl, TGtkWSControl);
    Result := False

function RegisterWinControl : Boolean; alias : 'WSRegisterWinControl':
    RegisterWSComponent ( TWinControl , TGtkWSWinControl , TGtkPrivateWidget )
    Result := True

function RegisterGraphicControl : Boolean; alias : 'WSRegisterGraphicControl':
    //  RegisterWSComponent(TGraphicControl, TGtkWSGraphicControl);
    Result := False

function RegisterCustomControl : Boolean; alias : 'WSRegisterCustomControl':
    //  RegisterWSComponent(TCustomControl, TGtkWSCustomControl);
    Result := False

// comctrls
function RegisterStatusBar : Boolean; alias : 'WSRegisterStatusBar':
    RegisterWSComponent ( TStatusBar , TGtkWSStatusBar )
    Result := True

function RegisterTabSheet : Boolean; alias : 'WSRegisterTabSheet':
    //  RegisterWSComponent(TCustomTabSheet, TGtkWSTabSheet);
    Result := False

function RegisterPageControl : Boolean; alias : 'WSRegisterPageControl':
    //  RegisterWSComponent(TCustomPageControl, TGtkWSPageControl);
    Result := False

function RegisterCustomListView : Boolean; alias : 'WSRegisterCustomListView':
    {$IFDEF GTK1}
    RegisterWSComponent ( TCustomListView , TGtkWSCustomListView , TGtkPrivateScrolling )
    Result := True
    {$ELSE}
    Result := False
    {$ENDIF}

function RegisterCustomProgressBar : Boolean; alias : 'WSRegisterCustomProgressBar':
    {$IFDEF GTK1}
    RegisterWSComponent ( TCustomProgressBar , TGtkWSProgressBar )
    Result := True
    {$ELSE}
    Result := False
    {$ENDIF}

function RegisterCustomUpDown : Boolean; alias : 'WSRegisterCustomUpDown':
    //  RegisterWSComponent(TCustomUpDown, TGtkWSCustomUpDown);
    //  RegisterWSComponent(TCustomUpDown, TGtkWSUpDown);
    Result := False

function RegisterCustomToolButton : Boolean; alias : 'WSRegisterCustomToolButton':
    //  RegisterWSComponent(TCustomToolButton, TGtkWSToolButton);
    Result := False

function RegisterToolBar : Boolean; alias : 'WSRegisterToolBar':
    RegisterWSComponent ( TToolBar , TGtkWSToolBar )
    Result := True

function RegisterCustomTrackBar : Boolean; alias : 'WSRegisterCustomTrackBar':
    RegisterWSComponent ( TCustomTrackBar , TGtkWSTrackBar )
    Result := True

function RegisterCustomTreeView : Boolean; alias : 'WSRegisterCustomTreeView':
    //  RegisterWSComponent(TCustomTreeView, TGtkWSCustomTreeView);
    //  RegisterWSComponent(TCustomTreeView, TGtkWSTreeView);
    Result := False

// calendar
function RegisterCustomCalendar : Boolean; alias : 'WSRegisterCustomCalendar':
    RegisterWSComponent ( TCustomCalendar , TGtkWSCustomCalendar )
    Result := True

// dialogs
function RegisterCommonDialog : Boolean; alias : 'WSRegisterCommonDialog':
    RegisterWSComponent ( TCommonDialog , TGtkWSCommonDialog )
    Result := True

function RegisterFileDialog : Boolean; alias : 'WSRegisterFileDialog':
    //  RegisterWSComponent(TFileDialog, TGtkWSFileDialog);
    Result := False

function RegisterOpenDialog : Boolean; alias : 'WSRegisterOpenDialog':
    RegisterWSComponent ( TOpenDialog , TGtkWSOpenDialog )
    Result := True

function RegisterSaveDialog : Boolean; alias : 'WSRegisterSaveDialog':
    //  RegisterWSComponent(TSaveDialog, TGtkWSSaveDialog);
    Result := False

function RegisterSelectDirectoryDialog : Boolean; alias : 'WSRegisterSelectDirectoryDialog':
    //  RegisterWSComponent(TSelectDirectoryDialog, TGtkWSSelectDirectoryDialog);
    Result := False

function RegisterColorDialog : Boolean; alias : 'WSRegisterColorDialog':
    RegisterWSComponent ( TColorDialog , TGtkWSColorDialog )
    Result := True

function RegisterColorButton : Boolean; alias : 'WSRegisterColorButton':
    //  RegisterWSComponent(TColorButton, TGtkWSColorButton);
    Result := False

function RegisterFontDialog : Boolean; alias : 'WSRegisterFontDialog':
    RegisterWSComponent ( TFontDialog , TGtkWSFontDialog )
    Result := True

function RegisterTaskDialog : Boolean; alias : 'WSRegisterTaskDialog':
    RegisterWSComponent ( TTaskDialog , TWSTaskDialog )
    Result := True

// StdCtrls
function RegisterCustomScrollBar : Boolean; alias : 'WSRegisterCustomScrollBar':
    RegisterWSComponent ( TScrollBar , TGtkWSScrollBar )
    Result := True

function RegisterCustomGroupBox : Boolean; alias : 'WSRegisterCustomGroupBox':
    RegisterWSComponent ( TCustomGroupBox , TGtkWSCustomGroupBox )
    //  RegisterWSComponent(TGroupBox, TGtkWSGroupBox);
    Result := True

function RegisterCustomComboBox : Boolean; alias : 'WSRegisterCustomComboBox':
    RegisterWSComponent ( TCustomComboBox , TGtkWSCustomComboBox )
    //  RegisterWSComponent(TComboBox, TGtkWSComboBox);
    Result := True

function RegisterCustomListBox : Boolean; alias : 'WSRegisterCustomListBox':
    //  RegisterWSComponent(TListBox, TGtkWSListBox);
    RegisterWSComponent ( TCustomListBox , TGtkWSCustomListBox , TGtk1PrivateList )
    Result := True

function RegisterCustomEdit : Boolean; alias : 'WSRegisterCustomEdit':
    RegisterWSComponent ( TCustomEdit , TGtkWSCustomEdit , TGtkPrivateEntry )
    Result := True

function RegisterCustomMemo : Boolean; alias : 'WSRegisterCustomMemo':
    RegisterWSComponent ( TCustomMemo , TGtkWSCustomMemo , TGtkPrivateScrolling )
    Result := True

function RegisterButtonControl : Boolean; alias : 'WSRegisterButtonControl':
    //  RegisterWSComponent(TButtonControl, TGtkWSButtonControl);
    Result := False

function RegisterCustomButton : Boolean; alias : 'WSRegisterCustomButton':
    RegisterWSComponent ( TCustomButton , TGtkWSButton , TGtk1PrivateButton )
    Result := True

function RegisterCustomCheckBox : Boolean; alias : 'WSRegisterCustomCheckBox':
    RegisterWSComponent ( TCustomCheckBox , TGtkWSCustomCheckBox )
    //  RegisterWSComponent(TCheckBox, TGtkWSCheckBox);
    Result := True

function RegisterToggleBox : Boolean; alias : 'WSRegisterToggleBox':
    RegisterWSComponent ( TToggleBox , TGtkWSToggleBox )
    Result := True

function RegisterRadioButton : Boolean; alias : 'WSRegisterRadioButton':
    RegisterWSComponent ( TRadioButton , TGtkWSRadioButton )
    Result := True

function RegisterCustomStaticText : Boolean; alias : 'WSRegisterCustomStaticText':
    //  RegisterWSComponent(TStaticText, TGtkWSStaticText);
    RegisterWSComponent ( TCustomStaticText , TGtkWSCustomStaticText )
    Result := True

function RegisterCustomLabel : Boolean; alias : 'WSRegisterCustomLabel':
    Result := False

// extctrls
function RegisterCustomPage : Boolean; alias : 'WSRegisterCustomPage':
    RegisterWSComponent ( TCustomPage , TGtkWSCustomPage )
    Result := True

function RegisterCustomNotebook : Boolean; alias : 'WSRegisterCustomNotebook':
    {$IFDEF GTK1}
    RegisterWSComponent ( TCustomTabControl , TGtkWSCustomTabControl , TGtk1PrivateNotebook )
    Result := True
    {$ELSE}
    Result := False
    {$ENDIF}

function RegisterCustomShape : Boolean; alias : 'WSRegisterCustomShape':
    //  RegisterWSComponent(TCustomShape, TGtkWSCustomShape);
    Result := False

function RegisterCustomSplitter : Boolean; alias : 'WSRegisterCustomSplitter':
    //  RegisterWSComponent(TSplitter, TGtkWSSplitter);
    //  RegisterWSComponent(TCustomSplitter, TGtkWSCustomSplitter);
    Result := False

function RegisterPaintBox : Boolean; alias : 'WSRegisterPaintBox':
    //  RegisterWSComponent(TPaintBox, TGtkWSPaintBox);
    Result := False

function RegisterCustomImage : Boolean; alias : 'WSRegisterCustomImage':
    //  RegisterWSComponent(TCustomImage, TGtkWSCustomImage);
    //  RegisterWSComponent(TImage, TGtkWSImage);
    Result := False

function RegisterBevel : Boolean; alias : 'WSRegisterBevel':
    //  RegisterWSComponent(TBevel, TGtkWSBevel);
    Result := False

function RegisterCustomRadioGroup : Boolean; alias : 'WSRegisterCustomRadioGroup':
    //  RegisterWSComponent(TCustomRadioGroup, TGtkWSCustomRadioGroup);
    //  RegisterWSComponent(TRadioGroup, TGtkWSRadioGroup);
    Result := False

function RegisterCustomCheckGroup : Boolean; alias : 'WSRegisterCustomCheckGroup':
    //  RegisterWSComponent(TCustomCheckGroup, TGtkWSCustomCheckGroup);
    //  RegisterWSComponent(TCheckGroup, TGtkWSCheckGroup);
    Result := False

function RegisterCustomLabeledEdit : Boolean; alias : 'WSRegisterCustomLabeledEdit':
    //  RegisterWSComponent(TCustomLabeledEdit, TGtkWSCustomLabeledEdit);
    //  RegisterWSComponent(TLabeledEdit, TGtkWSLabeledEdit);
    Result := False

function RegisterCustomPanel : Boolean; alias : 'WSRegisterCustomPanel':
    {$IFDEF GTK1}
    RegisterWSComponent ( TCustomPanel , TGtkWSCustomPanel )
    Result := True
    {$ELSE}
    Result := False
    {$ENDIF}

function RegisterCustomTrayIcon : Boolean; alias : 'WSRegisterCustomTrayIcon':
    RegisterWSComponent ( TCustomTrayIcon , TGtkWSCustomTrayIcon )
    Result := True

//ExtDlgs
function RegisterPreviewFileControl : Boolean; alias : 'WSRegisterPreviewFileControl':
    RegisterWSComponent ( TPreviewFileControl , TGtkWSPreviewFileControl )
    Result := True

function RegisterPreviewFileDialog : Boolean; alias : 'WSRegisterPreviewFileDialog':
    //  RegisterWSComponent(TPreviewFileDialog, TGtkWSPreviewFileDialog);
    Result := False

function RegisterOpenPictureDialog : Boolean; alias : 'WSRegisterOpenPictureDialog':
    //  RegisterWSComponent(TOpenPictureDialog, TGtkWSOpenPictureDialog);
    Result := False

function RegisterSavePictureDialog : Boolean; alias : 'WSRegisterSavePictureDialog':
    //  RegisterWSComponent(TSavePictureDialog, TGtkWSSavePictureDialog);
    Result := False

function RegisterCalculatorDialog : Boolean; alias : 'WSRegisterCalculatorDialog':
    //  RegisterWSComponent(TCalculatorDialog, TGtkWSCalculatorDialog);
    Result := False

function RegisterCalculatorForm : Boolean; alias : 'WSRegisterCalculatorForm':
    //  RegisterWSComponent(TCalculatorForm, TGtkWSCalculatorForm);
    Result := False

(*function RegisterCalendarDialogForm: Boolean; alias : 'WSRegisterCalendarDialogForm';
begin
//  RegisterWSComponent(TCalendarDialogForm, TGtkWSCalendarDialogForm);
  Result := False;
end;*)

function RegisterCalendarDialog : Boolean; alias : 'WSRegisterCalendarDialog':
    //  RegisterWSComponent(TCalendarDialog, TGtkWSCalendarDialog);
    Result := False

// Buttons
function RegisterCustomBitBtn : Boolean; alias : 'WSRegisterCustomBitBtn':
    RegisterWSComponent ( TCustomBitBtn , TGtkWSBitBtn , TGtk1PrivateButton )
    // register it to fallback to default
    Result := True

function RegisterCustomSpeedButton : Boolean; alias : 'WSRegisterCustomSpeedButton':
    Result := False

// CheckLst
function RegisterCustomCheckListBox : Boolean; alias : 'WSRegisterCustomCheckListBox':
    RegisterWSComponent ( TCustomCheckListBox , TGtkWSCustomCheckListBox )
    Result := True

// Forms
function RegisterScrollingWinControl : Boolean; alias : 'WSRegisterScrollingWinControl':
    RegisterWSComponent ( TScrollingWinControl , TGtkWSScrollingWinControl , TGtkPrivateScrollingWinControl )
    Result := True

function RegisterScrollBox : Boolean; alias : 'WSRegisterScrollBox':
    //  RegisterWSComponent(TScrollBox, TGtkWSScrollBox);
    Result := False

function RegisterCustomFrame : Boolean; alias : 'WSRegisterCustomFrame':
    //  RegisterWSComponent(TCustomFrame, TGtkWSCustomFrame);
    //  RegisterWSComponent(TFrame, TGtkWSFrame);
    Result := False

function RegisterCustomForm : Boolean; alias : 'WSRegisterCustomForm':
    RegisterWSComponent ( TCustomForm , TGtkWSCustomForm )
    //  RegisterWSComponent(TForm, TGtkWSForm);
    Result := True

function RegisterHintWindow : Boolean; alias : 'WSRegisterHintWindow':
    RegisterWSComponent ( THintWindow , TGtkWSHintWindow )
    Result := True

function RegisterCustomGrid : Boolean; alias : 'WSRegisterCustomGrid':
    RegisterWSComponent ( TCustomGrid , TGtkWSCustomGrid )
    Result := True

function RegisterMenuItem : Boolean; alias : 'WSRegisterMenuItem':
    RegisterWSComponent ( TMenuItem , TGtkWSMenuItem )
    Result := True

function RegisterMenu : Boolean; alias : 'WSRegisterMenu':
    RegisterWSComponent ( TMenu , TGtkWSMenu )
    Result := True

function RegisterMainMenu : Boolean; alias : 'WSRegisterMainMenu':
    //  RegisterWSComponent(TMainMenu, TGtkWSMainMenu);
    Result := False

function RegisterPopupMenu : Boolean; alias : 'WSRegisterPopupMenu':
    RegisterWSComponent ( TPopupMenu , TGtkWSPopupMenu )
    Result := True

function RegisterPairSplitterSide : Boolean; alias : 'WSRegisterPairSplitterSide':
    RegisterWSComponent ( TPairSplitterSide , TGtkWSPairSplitterSide )
    Result := True

function RegisterCustomPairSplitter : Boolean; alias : 'WSRegisterCustomPairSplitter':
    RegisterWSComponent ( TCustomPairSplitter , TGtkWSCustomPairSplitter , TGtkPrivatePaned )
    Result := True

function RegisterCustomFloatSpinEdit : Boolean; alias : 'WSRegisterCustomFloatSpinEdit':
    RegisterWSComponent ( TCustomFloatSpinEdit , TGtkWSCustomFloatSpinEdit )
    //  RegisterWSComponent(TFloatSpinEdit, TGtkWSFloatSpinEdit);
    Result := True

function RegisterCustomRubberBand : Boolean; alias : 'WSRegisterCustomRubberBand':
    Result := False

// ShellCtrls
function RegisterCustomShellTreeView : Boolean; alias : 'WSRegisterCustomShellTreeView':
    Result := False

function RegisterCustomShellListView : Boolean; alias : 'WSRegisterCustomShellListView':
    Result := False

function RegisterLazDeviceAPIs : Boolean; alias : 'WSRegisterLazDeviceAPIs':
    Result := False

end.
