{
 *****************************************************************************
 *                                Gtk3WSFactory.pp                           *
 *                                ----------                                 *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit Gtk3WSFactory

{$mode objfpc}
{$H+}

interface
uses Classes , Controls , ComCtrls , Calendar , StdCtrls , Dialogs , ExtCtrls , ExtDlgs , Buttons , Spin , CheckLst , Forms , Menus , ImgList , PairSplitter , WSLCLClasses , WSDialogs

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
(*
uses
  Gtk2WSArrow,
  Gtk2WSButtons,
  Gtk2WSCalendar,
  Gtk2WSCheckLst,
  Gtk2WSComCtrls,
  Gtk2WSControls,
  Gtk2WSDialogs,
  Gtk2WSExtCtrls,
  Gtk2WSExtDlgs,
  Gtk2WSForms,
  Gtk2WSGrids,
  {%H-}Gtk2WSImgList,
  Gtk2WSMenus,
  Gtk2WSSpin,
  Gtk2WSStdCtrls,
  Gtk2WSPairSplitter,
  Gtk2WSPrivate;
*)
uses Gtk3WSImgList , Gtk3WSControls , Gtk3WSForms , Gtk3WSButtons , Gtk3WSStdCtrls , Gtk3WSComCtrls , Gtk3WSExtCtrls , Gtk3WSSpin , Gtk3WSMenus , Gtk3WSCalendar , Gtk3WSDialogs , Gtk3WSCheckLst , Gtk3WSExtDlgs , gtk3wssplitter , Gtk3WSTrayIcon , ayatana_appindicator

// imglist
function RegisterCustomImageListResolution : Boolean; alias : 'WSRegisterCustomImageListResolution':
    //  RegisterWSComponent(TImageList, TGtk3WSImageList);
    //RegisterWSComponent(TCustomImageListResolution, TGtk3WSCustomImageListResolution);
    Result := False

// controls
function RegisterDragImageListResolution : Boolean; alias : 'WSRegisterDragImageListResolution':
    RegisterWSComponent ( TDragImageListResolution , TGtk3WSDragImageListResolution )
    Result := True

function RegisterLazAccessibleObject : Boolean; alias : 'WSRegisterLazAccessibleObject':
    // RegisterWSLazAccessibleObject(TGtk3WSLazAccessibleObject);
    Result := False

function RegisterControl : Boolean; alias : 'WSRegisterControl':
    RegisterWSComponent ( TControl , TGtk3WSControl )
    Result := True

function RegisterWinControl : Boolean; alias : 'WSRegisterWinControl':
    RegisterWSComponent ( TWinControl , TGtk3WSWinControl )
    Result := True

function RegisterGraphicControl : Boolean; alias : 'WSRegisterGraphicControl':
    //  RegisterWSComponent(TGraphicControl, TGtk3WSGraphicControl);
    Result := False

function RegisterCustomControl : Boolean; alias : 'WSRegisterCustomControl':
    RegisterWSComponent ( TCustomControl , TGtk3WSCustomControl )
    Result := True

// comctrls
function RegisterStatusBar : Boolean; alias : 'WSRegisterStatusBar':
    RegisterWSComponent ( TStatusBar , TGtk3WSStatusBar )
    Result := True

function RegisterTabSheet : Boolean; alias : 'WSRegisterTabSheet':
    //  RegisterWSComponent(TCustomTabSheet, TGtk3WSTabSheet);
    Result := False

function RegisterPageControl : Boolean; alias : 'WSRegisterPageControl':
    //  RegisterWSComponent(TCustomPageControl, TGtk3WSPageControl);
    Result := False

function RegisterCustomListView : Boolean; alias : 'WSRegisterCustomListView':
    RegisterWSComponent ( TCustomListView , TGtk3WSCustomListView )
    Result := True

function RegisterCustomProgressBar : Boolean; alias : 'WSRegisterCustomProgressBar':
    RegisterWSComponent ( TCustomProgressBar , TGtk3WSProgressBar )
    Result := True

function RegisterCustomUpDown : Boolean; alias : 'WSRegisterCustomUpDown':
    //  RegisterWSComponent(TCustomUpDown, TGtk3WSCustomUpDown);
    Result := False

function RegisterCustomToolButton : Boolean; alias : 'WSRegisterCustomToolButton':
    //  RegisterWSComponent(TCustomToolButton, TGtk3WSToolButton);
    Result := False

function RegisterToolBar : Boolean; alias : 'WSRegisterToolBar':
    RegisterWSComponent ( TToolBar , TGtk3WSToolBar )
    Result := True

function RegisterCustomTrackBar : Boolean; alias : 'WSRegisterCustomTrackBar':
    RegisterWSComponent ( TCustomTrackBar , TGtk3WSTrackBar )
    Result := True

function RegisterCustomTreeView : Boolean; alias : 'WSRegisterCustomTreeView':
    //  RegisterWSComponent(TCustomTreeView, TGtk3WSCustomTreeView);
    Result := False

// calendar
function RegisterCustomCalendar : Boolean; alias : 'WSRegisterCustomCalendar':
    RegisterWSComponent ( TCustomCalendar , TGtk3WSCustomCalendar )
    Result := True

// dialogs
function RegisterCommonDialog : Boolean; alias : 'WSRegisterCommonDialog':
    RegisterWSComponent ( TCommonDialog , TGtk3WSCommonDialog )
    Result := True

function RegisterFileDialog : Boolean; alias : 'WSRegisterFileDialog':
    RegisterWSComponent ( TFileDialog , TGtk3WSFileDialog )
    Result := True

function RegisterOpenDialog : Boolean; alias : 'WSRegisterOpenDialog':
    RegisterWSComponent ( TOpenDialog , TGtk3WSOpenDialog )
    Result := True

function RegisterSaveDialog : Boolean; alias : 'WSRegisterSaveDialog':
    RegisterWSComponent ( TSaveDialog , TGtk3WSSaveDialog )
    Result := True

function RegisterSelectDirectoryDialog : Boolean; alias : 'WSRegisterSelectDirectoryDialog':
    RegisterWSComponent ( TSelectDirectoryDialog , TGtk3WSSelectDirectoryDialog )
    Result := True

function RegisterColorDialog : Boolean; alias : 'WSRegisterColorDialog':
    RegisterWSComponent ( TColorDialog , TGtk3WSColorDialog )
    Result := True

function RegisterColorButton : Boolean; alias : 'WSRegisterColorButton':
    //  RegisterWSComponent(TColorButton, TGtk3WSColorButton);
    Result := False

function RegisterFontDialog : Boolean; alias : 'WSRegisterFontDialog':
    RegisterWSComponent ( TFontDialog , TGtk3WSFontDialog )
    Result := True

function RegisterTaskDialog : Boolean; alias : 'WSRegisterTaskDialog':
    RegisterWSComponent ( TTaskDialog , TWSTaskDialog )
    Result := True

// StdCtrls
function RegisterCustomScrollBar : Boolean; alias : 'WSRegisterCustomScrollBar':
    RegisterWSComponent ( TCustomScrollBar , TGtk3WSScrollBar )
    Result := True

function RegisterCustomGroupBox : Boolean; alias : 'WSRegisterCustomGroupBox':
    RegisterWSComponent ( TCustomGroupBox , TGtk3WSCustomGroupBox )
    Result := True

function RegisterCustomComboBox : Boolean; alias : 'WSRegisterCustomComboBox':
    RegisterWSComponent ( TCustomComboBox , TGtk3WSCustomComboBox )
    Result := True

function RegisterCustomListBox : Boolean; alias : 'WSRegisterCustomListBox':
    RegisterWSComponent ( TCustomListBox , TGtk3WSCustomListBox )
    Result := True

function RegisterCustomEdit : Boolean; alias : 'WSRegisterCustomEdit':
    RegisterWSComponent ( TCustomEdit , TGtk3WSCustomEdit )
    Result := True

function RegisterCustomMemo : Boolean; alias : 'WSRegisterCustomMemo':
    RegisterWSComponent ( TCustomMemo , TGtk3WSCustomMemo )
    Result := True

function RegisterButtonControl : Boolean; alias : 'WSRegisterButtonControl':
    // RegisterWSComponent(TButtonControl, TGtk3WSButtonControl);
    Result := False

function RegisterCustomButton : Boolean; alias : 'WSRegisterCustomButton':
    RegisterWSComponent ( TCustomButton , TGtk3WSButton )
    Result := True

function RegisterCustomCheckBox : Boolean; alias : 'WSRegisterCustomCheckBox':
    RegisterWSComponent ( TCustomCheckBox , TGtk3WSCustomCheckBox )
    Result := True

function RegisterToggleBox : Boolean; alias : 'WSRegisterToggleBox':
    RegisterWSComponent ( TToggleBox , TGtk3WSToggleBox )
    Result := True

function RegisterRadioButton : Boolean; alias : 'WSRegisterRadioButton':
    RegisterWSComponent ( TRadioButton , TGtk3WSRadioButton )
    Result := True

function RegisterCustomStaticText : Boolean; alias : 'WSRegisterCustomStaticText':
    RegisterWSComponent ( TCustomStaticText , TGtk3WSCustomStaticText )
    Result := True

function RegisterCustomLabel : Boolean; alias : 'WSRegisterCustomLabel':
    //  RegisterWSComponent(TCustomLabel, TGtk3WSCustomLabel);
    //  RegisterWSComponent(TLabel, TGtk3WSLabel);
    Result := False

// extctrls
function RegisterCustomPage : Boolean; alias : 'WSRegisterCustomPage':
    RegisterWSComponent ( TCustomPage , TGtk3WSCustomPage )
    Result := True

function RegisterCustomNotebook : Boolean; alias : 'WSRegisterCustomNotebook':
    RegisterWSComponent ( TCustomTabControl , TGtk3WSCustomTabControl )
    Result := True

function RegisterCustomShape : Boolean; alias : 'WSRegisterCustomShape':
    //  RegisterWSComponent(TCustomShape, TGtk2WSCustomShape);
    Result := False

function RegisterCustomSplitter : Boolean; alias : 'WSRegisterCustomSplitter':
    RegisterWSComponent ( TCustomSplitter , TGtk3WSCustomSplitter )
    Result := true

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
    RegisterWSComponent ( TCustomRadioGroup , TGtk3WSCustomRadioGroup )
    Result := True

function RegisterCustomCheckGroup : Boolean; alias : 'WSRegisterCustomCheckGroup':
    RegisterWSComponent ( TCustomCheckGroup , TGtk3WSCustomCheckGroup )
    Result := True

function RegisterCustomLabeledEdit : Boolean; alias : 'WSRegisterCustomLabeledEdit':
    //  RegisterWSComponent(TBoundLabel, TGtk2WSBoundLabel);
    //  RegisterWSComponent(TCustomLabeledEdit, TGtk2WSCustomLabeledEdit);
    //  RegisterWSComponent(TLabeledEdit, TGtk2WSLabeledEdit);
    Result := False

function RegisterCustomPanel : Boolean; alias : 'WSRegisterCustomPanel':
    RegisterWSComponent ( TCustomPanel , TGtk3WSCustomPanel )
    // RegisterWSComponent(TPanel, TGtk2WSPanel);
    Result := True

function RegisterCustomTrayIcon : Boolean; alias : 'WSRegisterCustomTrayIcon':
    // RegisterWSComponent(TCustomTrayIcon, TGtk2WSCustomTrayIcon);
    Result := True
    if Gtk3AppIndicatorInit then:
        RegisterWSComponent ( TCustomTrayIcon , TGtk3WSTrayIcon )
    else:
        Result := False

//ExtDlgs
function RegisterPreviewFileControl : Boolean; alias : 'WSRegisterPreviewFileControl':
    RegisterWSComponent ( TPreviewFileControl , TGtk3WSPreviewFileControl )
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
    RegisterWSComponent ( TCustomBitBtn , TGtk3WSBitBtn )
    Result := True

function RegisterCustomSpeedButton : Boolean; alias : 'WSRegisterCustomSpeedButton':
    //  RegisterWSComponent(TCustomSpeedButton, TGtk2WSSpeedButton);
    Result := False

// CheckLst
function RegisterCustomCheckListBox : Boolean; alias : 'WSRegisterCustomCheckListBox':
    RegisterWSComponent ( TCustomCheckListBox , TGtk3WSCustomCheckListBox )
    Result := True

// Forms
function RegisterScrollingWinControl : Boolean; alias : 'WSRegisterScrollingWinControl':
    RegisterWSComponent ( TScrollingWinControl , TGtk3WSScrollingWinControl )
    Result := True

function RegisterScrollBox : Boolean; alias : 'WSRegisterScrollBox':
    //  RegisterWSComponent(TScrollBox, TGtk2WSScrollBox);
    Result := False

function RegisterCustomFrame : Boolean; alias : 'WSRegisterCustomFrame':
    //  RegisterWSComponent(TCustomFrame, TGtk2WSCustomFrame);
    //  RegisterWSComponent(TFrame, TGtk2WSFrame);
    Result := False

function RegisterCustomForm : Boolean; alias : 'WSRegisterCustomForm':
    RegisterWSComponent ( TCustomForm , TGtk3WSCustomForm )
    //  RegisterWSComponent(TForm, TGtk2WSForm);
    Result := True

function RegisterHintWindow : Boolean; alias : 'WSRegisterHintWindow':
    RegisterWSComponent ( THintWindow , TGtk3WSHintWindow )
    Result := True

function RegisterCustomGrid : Boolean; alias : 'WSRegisterCustomGrid':
    //  RegisterWSComponent(TCustomGrid, TGtk2WSCustomGrid);
    Result := False

function RegisterMenuItem : Boolean; alias : 'WSRegisterMenuItem':
    RegisterWSComponent ( TMenuItem , TGtk3WSMenuItem )
    Result := True

function RegisterMenu : Boolean; alias : 'WSRegisterMenu':
    RegisterWSComponent ( TMenu , TGtk3WSMenu )
    Result := True

function RegisterMainMenu : Boolean; alias : 'WSRegisterMainMenu':
    //  RegisterWSComponent(TMainMenu, TGtk2WSMainMenu);
    Result := False

function RegisterPopupMenu : Boolean; alias : 'WSRegisterPopupMenu':
    RegisterWSComponent ( TPopupMenu , TGtk3WSPopupMenu )
    Result := True

function RegisterPairSplitterSide : Boolean; alias : 'WSRegisterPairSplitterSide':
    Result := False

function RegisterCustomPairSplitter : Boolean; alias : 'WSRegisterCustomPairSplitter':
    Result := False

function RegisterCustomFloatSpinEdit : Boolean; alias : 'WSRegisterCustomFloatSpinEdit':
    RegisterWSComponent ( TCustomFloatSpinEdit , TGtk3WSCustomFloatSpinEdit )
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
