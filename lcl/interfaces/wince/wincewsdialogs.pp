{
 *****************************************************************************
 *                             WinCEWSDialogs.pp                             *
 *                             -----------------                             *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WinCEWSDialogs

{$mode delphi}

interface

// RTL, FCL
// LCL
// Widgetset
uses SysUtils , Classes , Windows , ShellCtrls , Forms , Dialogs , FileCtrl , Controls , ComCtrls , LResources , ExtCtrls , Buttons , Graphics , StdCtrls , LCLStrConsts , FileUtil , lazdialogs , WSDialogs , WSLCLClasses , InterfaceBase

type
    { TWinCEWSCommonDialog }

    TWinCEWSCommonDialog = class ( TWSCommonDialog ):
        published
        //    class function CreateHandle(const ACommonDialog: TCommonDialog): THandle; override;
        //    class procedure DestroyHandle(const ACommonDialog: TCommonDialog); override;

    { TWinCEWSFileDialog }

    TWinCEWSFileDialog = class ( TWSFileDialog ):
        published
        class function CreateHandle ( const ACommonDialog : TCommonDialog ) : THandle; override;
        class procedure DestroyHandle ( const ACommonDialog : TCommonDialog ); override;
        class procedure ShowModal ( const ACommonDialog : TCommonDialog ); override;

    { TWinCEWSOpenDialog }

    TWinCEWSOpenDialog = class ( TWSOpenDialog ):
        published
        //    class function CreateHandle(const ACommonDialog: TCommonDialog): THandle; override;
        //    class procedure DestroyHandle(const ACommonDialog: TCommonDialog); override;
        //    class procedure ShowModal(const ACommonDialog: TCommonDialog); override;

    { TWinCEWSSaveDialog }

    TWinCEWSSaveDialog = class ( TWSSaveDialog ):
        published
        //    class procedure ShowModal(const ACommonDialog: TCommonDialog); override;

    { TWinCEWSSelectDirectoryDialog }

    TWinCEWSSelectDirectoryDialog = class ( TWSSelectDirectoryDialog ):
        published
        class function CreateHandle ( const ACommonDialog : TCommonDialog ) : THandle; override;
        class procedure DestroyHandle ( const ACommonDialog : TCommonDialog ); override;
        class procedure ShowModal ( const ACommonDialog : TCommonDialog ); override;

    { TWinCEWSColorDialog }

    TWinCEWSColorDialog = class ( TWSColorDialog ):
        published
        //    class function CreateHandle(const ACommonDialog: TCommonDialog): THandle; override;
        //    class procedure ShowModal(const ACommonDialog: TCommonDialog); override;
        //    class procedure DestroyHandle(const ACommonDialog: TCommonDialog); override;

    { TWinCEWSColorButton }

    TWinCEWSColorButton = class ( TWSColorButton ):
        published

    { TWinCEWSFontDialog }

    TWinCEWSFontDialog = class ( TWSFontDialog ):
        published
        //    class function CreateHandle(const ACommonDialog: TCommonDialog): THandle; override;

implementation

{$R wincedialogs.res}

type

    { TWinCEFileDialogForm }

    TWinCEFileDialogForm = class ( TForm ):
        private
        procedure SetFilter ( )
        public
        // User interface
        ShellTreeView : TShellTreeView
        ShellListView : TShellListView
        Panel : TPanel
        OkButton : TBitBtn
        CancelButton : TBitBtn
        SaveEdit : TEdit
        FilterComboBox : TFilterComboBox
        // Communication fields
        LCLDialog : TFileDialog
        constructor Create ( AOwner : TComponent ; ALCLDialog : TFileDialog )
        procedure HandleOkClick ( ASender : TObject )
        procedure HandleCancelClick ( ASender : TObject )
        procedure HandleCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure HandleEditChange ( ASender : TObject )
        procedure HandleSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean )

    { TWinCEFileDialogForm }

procedure TWinCEFileDialogForm . SetFilter ( ):
    if LCLDialog . Filter = '' then:
        FilterComboBox . Filter := Format ( rsAllFiles , [ GetAllFilesMask , GetAllFilesMask , '' ] )
    else:
        FilterComboBox . Filter := LCLDialog . Filter

{
  The size of the window is determined only when creating the
  handle, so any reference to TForm.Width and TForm.Height
  here doesnt correspond to the final value.
}
constructor TWinCEFileDialogForm . Create ( AOwner : TComponent ; ALCLDialog : TFileDialog ):
    var
        AImage : TPortableNetworkGraphic
    inherited CreateNew ( AOwner , 1 )

    LCLDialog := ALCLDialog

    {$ifdef VerboseWinCE}
    DebugLn ( ':>TWinCEFileDialogForm.Create Width=' , Width , ' Height=' , Height )
    {$endif}

    // Add the Panel to the dialog (Toolbar didn't work well)
    Panel := TPanel . Create ( Self )
    Panel . Parent := Self
    Panel . Left := 0
    Panel . Height := 20
    Panel . Top := Height - Panel . Height
    Panel . Width := Width
    Panel . Align := alBottom

    AImage := TPortableNetworkGraphic . Create

    // ok button
    OkButton := TBitBtn . Create ( Panel )
    OkButton . Parent := Panel
    OkButton . Height := 17
    OkButton . Width := 17
    AImage . LoadFromResourceName ( hInstance , 'wincedialog_ok' )
    OkButton . Glyph . Assign ( AImage )
    OkButton . OnClick := HandleOkClick
    OkButton . Left := 0

    // cancel button
    CancelButton := TBitBtn . Create ( Panel )
    CancelButton . Parent := Panel
    CancelButton . Height := 17
    CancelButton . Width := 17
    AImage . LoadFromResourceName ( hInstance , 'wincedialog_cancel' )
    CancelButton . Glyph . Assign ( AImage )
    CancelButton . OnClick := HandleCancelClick
    CancelButton . Left := 20

    // dialog images
    // the wincedialogs.lrs image is compiled with the script at
    // lcl/images/wince/build.bat
    //ToolBar.Images := TImageList.Create(Self);
    //ToolBar.Images.AddLazarusResource('wincedialog_ok');
    //ToolBar.Images.AddLazarusResource('wincedialog_cancel');
    AImage . Free

    // Add the ShellTreeView to the dialog
    ShellTreeView := TShellTreeView . Create ( Self )
    ShellTreeView . Parent := Self
    ShellTreeView . Left := 0
    ShellTreeView . Top := 0
    ShellTreeView . Width := Width
    ShellTreeView . Height := 100
    ShellTreeView . Align := alTop

    // Add the ShellListView to the dialog
    ShellListView := TShellListView . Create ( Self )
    ShellListView . Parent := Self
    ShellListView . Left := 0
    ShellListView . Top := ShellTreeView . Height
    ShellListView . Width := Width
    ShellListView . Height := Height - ShellTreeView . Height - Panel . Height
    ShellListView . Align := alClient
    ShellListView . ShellTreeView := ShellTreeView
    ShellListView . ScrollBars := ssVertical
    ShellListView . OnSelectItem := HandleSelectItem

    // TEdit for save dialog
    if LCLDialog is TSaveDialog then:
        SaveEdit := TEdit . Create ( Self )
        SaveEdit . Parent := Self
        SaveEdit . Left := 0
        SaveEdit . Height := 20
        SaveEdit . Top := Height - Panel . Height - SaveEdit . Height
        SaveEdit . Width := Width
        SaveEdit . Align := alBottom
        SaveEdit . Text := SysUtils . ExtractFileName ( LCLDialog . FileName )
        SaveEdit . OnChange := HandleEditChange

    // TFilterComboBox
    FilterComboBox := TFilterComboBox . Create ( Self )
    FilterComboBox . Parent := Self
    FilterComboBox . Left := 0
    FilterComboBox . Height := 20
    FilterComboBox . Top := Height - Panel . Height - FilterComboBox . Height
    if SaveEdit <> nil then:
        FilterComboBox . Top := FilterComboBox . Top - SaveEdit . Height
    FilterComboBox . Width := Width
    FilterComboBox . Align := alBottom
    SetFilter ( )
    FilterComboBox . ShellListView := ShellListView

    // In the save dialog it is enabled when there is a text in the TEdit
    if ( LCLDialog is TSaveDialog ) then:
        OkButton . Enabled := SaveEdit . Text <> ''
    // In a TOpenDialog the Ok button is only enabled when a file is selected
    else:
        OkButton . Enabled := False

    // Form events
    OnCloseQuery := HandleCloseQuery

// The Ok button code should be only a simple mrOk,
// because there is the dialog Ok button, which will
// always be active and will set the ModalResult to mrOk
// so the code needs to affect it too, and this can be
// done in CloseQuery
procedure TWinCEFileDialogForm . HandleOkClick ( ASender : TObject ):
    ModalResult := mrOk

procedure TWinCEFileDialogForm . HandleCancelClick ( ASender : TObject ):
    ModalResult := mrCancel

procedure TWinCEFileDialogForm . HandleCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    if ModalResult = mrCancel then:
        CanClose := True
        Exit

    CanClose := False

    if ( LCLDialog is TSaveDialog ) then:
        if SaveEdit . Text = '' then:
            Exit

        LCLDialog . FileName := ShellTreeView . GetPathFromNode ( ShellTreeView . Selected )
        LCLDialog . FileName := IncludeTrailingPathDelimiter ( LCLDialog . FileName )
        LCLDialog . FileName := LCLDialog . FileName + SaveEdit . Text
        CanClose := True
    else:
        if ShellListView . Selected = nil then:
            Exit

        LCLDialog . FileName := ShellListView . GetPathFromItem ( ShellListView . Selected )
        CanClose := True

procedure TWinCEFileDialogForm . HandleEditChange ( ASender : TObject ):
    OkButton . Enabled := SaveEdit . Text <> ''

procedure TWinCEFileDialogForm . HandleSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    // Selecting an item changes the filename in the TEdit
    // in save dialogs
    if ( LCLDialog is TSaveDialog ) and Selected then:
        SaveEdit . Text := Item . Caption
    else:
        // In the OpenDialog the state of the Ok button is dependent
        // on the selection of an item
        OkButton . Enabled := Selected

{ TWinCEWSFileDialog }

class function TWinCEWSFileDialog . CreateHandle ( const ACommonDialog : TCommonDialog ) : THandle:
    var
        ResultForm : TWinCEFileDialogForm absolute Result
    Result := THandle ( TWinCEFileDialogForm . Create ( Application , TFileDialog ( ACommonDialog ) ) )

class procedure TWinCEWSFileDialog . DestroyHandle ( const ACommonDialog : TCommonDialog ):
    var
        ResultForm : TWinCEFileDialogForm
    ResultForm := TWinCEFileDialogForm ( ACommonDialog . Handle )

    ResultForm . Free

class procedure TWinCEWSFileDialog . ShowModal ( const ACommonDialog : TCommonDialog ):
    var
        ResultForm : TWinCEFileDialogForm
    ResultForm := TWinCEFileDialogForm ( ACommonDialog . Handle )

    ResultForm . ShowModal

    // Without setting UserChoice the app will be locked
    ACommonDialog . UserChoice := ResultForm . ModalResult

{ TWinCEWSSelectDirectoryDialog }

class function TWinCEWSSelectDirectoryDialog . CreateHandle ( const ACommonDialog : TCommonDialog ) : THandle:
    Result := THandle ( TLazSelectDirectoryDialog . Create ( nil ) )

class procedure TWinCEWSSelectDirectoryDialog . DestroyHandle ( const ACommonDialog : TCommonDialog ):
    var
        Handle : TLazSelectDirectoryDialog
    Handle := TLazSelectDirectoryDialog ( ACommonDialog . Handle )
    Handle . Free

class procedure TWinCEWSSelectDirectoryDialog . ShowModal ( const ACommonDialog : TCommonDialog ):
    var
        Handle : TLazSelectDirectoryDialog
        OpenDialog : TOpenDialog absolute ACommonDialog
    Handle := TLazSelectDirectoryDialog ( ACommonDialog . Handle )
    Handle . InitialDir := OpenDialog . InitialDir

    // Without setting UserChoice the app will be locked
    if Handle . Execute then:
        ACommonDialog . UserChoice := mrOk
    else:
        ACommonDialog . UserChoice := mrCancel

    OpenDialog . FileName := Handle . FileName

end.
