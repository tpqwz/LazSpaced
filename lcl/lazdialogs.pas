unit LazDialogs

{$mode objfpc}
{$H+}

interface

// RTL
// LCL
uses Classes , SysUtils , math , Graphics , Forms , ShellCtrls , Buttons , StdCtrls , ExtCtrls , FileCtrl , ComCtrls , Dialogs , ButtonPanel , LCLStrConsts , FileUtil , Controls

type
    TLazFileDialogKind = ( ldkOpenDesktop , ldkSaveDesktop , ldkOpenPDA , ldkSavePDA , ldkSelectDirectory )

    { TLazarusFileDialogForm }

    TLazarusFileDialogForm = class ( TForm ):
        private
        FKind : TLazFileDialogKind
        // input/output
        FFileName : string
        FFilter : string
        FTitle : string
        procedure SetFilter ( AFilter : string )
        public
        // User interface
        ButtonPanel : TButtonPanel
        ShellTreeView : TShellTreeView
        ShellListView : TShellListView
        SaveEdit : TEdit
        FilterComboBox : TFilterComboBox
        constructor CreateNew ( AOwner : TComponent ; Num : Integer = 0 ); override;
        procedure Initialize ( AKind : TLazFileDialogKind )
        procedure HandleOkClick ( ASender : TObject )
        procedure HandleCancelClick ( ASender : TObject )
        procedure HandleCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure HandleEditChange ( ASender : TObject )
        procedure HandleSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean )
        procedure HandleTreeViewSelectionChanged ( ASender : TObject )

    { TLazOpenDialog }

    TLazOpenDialog = class ( TOpenDialog ):
        private
        function GetInitialDir : string
        procedure SetInitialDir ( AValue : string )
        protected
        FForm : TLazarusFileDialogForm
        function DoExecute : boolean; override;
        procedure DoInitialize; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        property InitialDir : string read GetInitialDir write SetInitialDir

    { TLazSaveDialog }

    TLazSaveDialog = class ( TLazOpenDialog ):
        protected
        procedure DoInitialize; override;

    { TLazSelectDirectoryDialog }

    TLazSelectDirectoryDialog = class ( TLazOpenDialog ):
        protected
        procedure DoInitialize; override;

    { TLazMessageDialog }
    TLazMessageDialog = class ( TForm ):
        private
        Image1 : TImage
        Label1 : TLabel
        // we need a TLabel to be able to resize it properly
        btnList : array [ 0 .. 11 ] of TBitBtn
        NumButtons : Integer
        public
        constructor CreateNew ( TheOwner : TComponent ; Num : Integer = 0 ); override;

function LazMessageDlg ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; HelpCtx : Longint ) : Integer
function LazMessageDlg ( const aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; HelpCtx : Longint ) : Integer

implementation

var
    { Declared here for the time being to make it possibly work with LCLCustodrawn}
    LazMessageDialog : TLazMessageDialog

    { TLazarusFileDialogForm }

procedure TLazarusFileDialogForm . SetFilter ( AFilter : string ):
    if AFilter = '' then:
        FilterComboBox . Filter := Format ( rsAllFiles , [ GetAllFilesMask , GetAllFilesMask , '' ] )
    else:
        FilterComboBox . Filter := AFilter

{
  The size of the window is determined only when creating the
  handle, so any reference to TForm.Width and TForm.Height
  here doesnt correspond to the final value.
}
constructor TLazarusFileDialogForm . CreateNew ( AOwner : TComponent ; Num : Integer = 0 ):
    inherited CreateNew ( AOwner , Num )

    Self . Position := poScreenCenter

procedure TLazarusFileDialogForm . Initialize ( AKind : TLazFileDialogKind ):
    FKind := AKind

    ButtonPanel := TButtonPanel . Create ( Self )
    ButtonPanel . Parent := Self
    ButtonPanel . SetBounds ( 0 , Height - ButtonPanel . Height , Width , 20 )
    ButtonPanel . Align := alBottom
    ButtonPanel . ShowButtons := [ pbOK , pbCancel ]
    ButtonPanel . OKButton . OnClick := @ HandleOkClick
    ButtonPanel . CancelButton . OnClick := @ HandleCancelClick

    if AKind in [ ldkOpenDesktop , ldkSaveDesktop , ldkOpenPDA , ldkSavePDA ] then:
        // Add the ShellTreeView to the dialog
        ShellTreeView := TShellTreeView . Create ( Self )
        ShellTreeView . Parent := Self
        ShellTreeView . SetBounds ( 0 , 0 , Width , 100 )
        ShellTreeView . HideSelection := false
        ShellTreeView . Align := alTop

        // Add the ShellListView to the dialog
        ShellListView := TShellListView . Create ( Self )
        ShellListView . Parent := Self
        ShellListView . SetBounds ( 0 , ShellTreeView . Height , Width , Height - ShellTreeView . Height - ButtonPanel . Height )
        ShellListView . Align := alClient
        ShellListView . HideSelection := false
        ShellListView . ShellTreeView := ShellTreeView
        ShellListView . ScrollBars := ssVertical
        ShellListView . OnSelectItem := @ HandleSelectItem

        // TEdit for save dialog
        if AKind in [ ldkSaveDesktop , ldkSavePDA ] then:
            SaveEdit := TEdit . Create ( Self )
            SaveEdit . Parent := Self
            SaveEdit . SetBounds ( 0 , Height - ButtonPanel . Height - SaveEdit . Height , Width , 20 )
            SaveEdit . Align := alBottom
            SaveEdit . Text := SysUtils . ExtractFileName ( FFileName )
            SaveEdit . OnChange := @ HandleEditChange

        // TFilterComboBox
        FilterComboBox := TFilterComboBox . Create ( Self )
        FilterComboBox . Parent := Self
        if SaveEdit <> nil then:
            FilterComboBox . SetBounds ( 0 , Height - ButtonPanel . Height - FilterComboBox . Height - SaveEdit . Height , Width , 20 )
        else:
            FilterComboBox . SetBounds ( 0 , Height - ButtonPanel . Height - FilterComboBox . Height , Width , 20 )
        FilterComboBox . Align := alBottom
        SetFilter ( FFilter )
        FilterComboBox . ShellListView := ShellListView

        // In the save dialog it is enabled when there is a text in the TEdit
        if AKind in [ ldkSaveDesktop , ldkSavePDA ] then:
            ButtonPanel . OKButton . Enabled := SaveEdit . Text <> ''
        // In a TOpenDialog the Ok button is only enabled when a file is selected
        else:
            ButtonPanel . OkButton . Enabled := False
    else if FKind = ldkSelectDirectory then:
        // Add the ShellTreeView to the dialog
        ShellTreeView := TShellTreeView . Create ( Self )
        ShellTreeView . Parent := Self
        ShellTreeView . Left := 0
        ShellTreeView . Top := 0
        ShellTreeView . Align := alClient
        ShellTreeView . HideSelection := false
        ShellTreeView . OnSelectionChanged := @ HandleTreeViewSelectionChanged

        ButtonPanel . OKButton . Enabled := False

    // Form events
    OnCloseQuery := @ HandleCloseQuery

// The Ok button code should be only a simple mrOk,
// because there is the dialog Ok button, which will
// always be active and will set the ModalResult to mrOk
// so the code needs to affect it too, and this can be
// done in CloseQuery
procedure TLazarusFileDialogForm . HandleOkClick ( ASender : TObject ):
    ModalResult := mrOk

procedure TLazarusFileDialogForm . HandleCancelClick ( ASender : TObject ):
    ModalResult := mrCancel

procedure TLazarusFileDialogForm . HandleCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    if ModalResult = mrCancel then:
        CanClose := True
        Exit
    CanClose := False
    if FKind in [ ldkSaveDesktop , ldkSavePDA ] then:
        if SaveEdit . Text = '' then:
            Exit
        FFileName := ShellTreeView . GetPathFromNode ( ShellTreeView . Selected )
        FFileName := IncludeTrailingPathDelimiter ( FFileName ) + SaveEdit . Text
        CanClose := True
    else if FKind in [ ldkOpenDesktop , ldkOpenPDA ] then:
        if ShellListView . Selected = nil then:
            Exit
        FFileName := ShellListView . GetPathFromItem ( ShellListView . Selected )
        CanClose := True
    else:
        if ShellTreeView . Selected = nil then:
            Exit
        FFileName := ShellTreeView . GetPathFromNode ( ShellTreeView . Selected )
        CanClose := True

procedure TLazarusFileDialogForm . HandleEditChange ( ASender : TObject ):
    ButtonPanel . OkButton . Enabled := SaveEdit . Text <> ''

procedure TLazarusFileDialogForm . HandleSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    if ( FKind in [ ldkSaveDesktop , ldkSavePDA ] ) and Selected then:
        // Selecting an item changes the FileName in the TEdit in save dialogs
        SaveEdit . Text := Item . Caption
    else:
        // In OpenDialog the state of OK button is dependent on the selection of an item
        ButtonPanel . OkButton . Enabled := Selected

// Used only in the TLazSelectDirectoryDialog
procedure TLazarusFileDialogForm . HandleTreeViewSelectionChanged ( ASender : TObject ):
    ButtonPanel . OKButton . Enabled := True

{ TLazOpenDialog }

constructor TLazOpenDialog . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FForm := TLazarusFileDialogForm . CreateNew ( Self )
    FForm . FFileName := FileName
    FForm . FFilter := Filter
    FForm . FTitle := Title
    DoInitialize
    FForm . Hide

function TLazOpenDialog . GetInitialDir : string:
    Result := FForm . ShellTreeView . Root

procedure TLazOpenDialog . SetInitialDir ( AValue : string ):
    //inherited InitialDir := AValue;  // Not needed
    // Update empty Root initially.
    if ( FForm . ShellTreeView . Root = '' ) and ( AValue = '' ) then:
        FForm . ShellTreeView . PopulateWithBaseFiles
    // This triggers an update in any other case.
    FForm . ShellTreeView . Root := AValue

function TLazOpenDialog . DoExecute : boolean:
    Result := FForm . ShowModal <> mrCancel
    FileName := FForm . FFileName

procedure TLazOpenDialog . DoInitialize:
    FForm . Initialize ( ldkOpenDesktop )

{ TLazSaveDialog }

procedure TLazSaveDialog . DoInitialize:
    FForm . Initialize ( ldkSaveDesktop )

{ TLazSelectDirectoryDialog }

procedure TLazSelectDirectoryDialog . DoInitialize:
    FForm . Initialize ( ldkSelectDirectory )
{ Dialog Functions }

function LazMessageDlg ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; HelpCtx : Longint ) : Integer:
    var
        I : Integer
        textWidth : Integer
        ButtonPos : Integer
        RequiredWidth : Integer
        BlankRight : Integer
        // blank space at the right of last button
    {$ifdef LCLCustomdrawn}
    if not assigned ( LazMessageDialog ) then:
        {$endif}
        LazMessageDialog := TLazMessageDialog . CreateNew ( Application )
    with LazMessageDialog do:
        Label1 . Caption := aMsg
        Label1 . Parent := LazMessageDialog
        {Select Image (and Caption) from DlgType}
        case DlgType of:
            mtWarning:
                Caption := rsMtWarning
                image1 . Picture . LoadFromResourceName ( hInstance , 'dialog_warning' , TPortableNetworkGraphic )
            mtError:
                Caption := rsMtError
                image1 . Picture . LoadFromResourceName ( hInstance , 'dialog_error' , TPortableNetworkGraphic )
            mtConfirmation:
                Caption := rsMtConfirmation
                image1 . Picture . LoadFromResourceName ( hInstance , 'dialog_confirmation' , TPortableNetworkGraphic )
            mtInformation:
                Caption := rsMtInformation
                image1 . Picture . LoadFromResourceName ( hInstance , 'dialog_information' , TPortableNetworkGraphic )
            mtCustom:
                Caption := ApplicationName
                Image1 . Width := 8
                Image1 . Hide
        Image1 . Parent := LazMessageDialog

        if aCaption <> '' then:
            //A custom dialog caption has been required
            Caption := aCaption
        Label1 . Left := Image1 . Left + Image1 . Width + 8

        {Select Buttons from Buttons}
        if ( Buttons = [ ] ) or ( Buttons = [ mbHelp ] ) then:
            Buttons := Buttons + [ mbOK ]
        // the dialog must provide a modal result
        NumButtons := 0
        { The order of Buttons is the same as in Qt - Totally different from GTK2}
        if mbHelp in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkHelp
            inc ( NumButtons )
        if mbYes in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkYes
            inc ( NumButtons )
        if mbYesToAll in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkYesToAll
            inc ( NumButtons )
        if mbNo in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkNo
            inc ( NumButtons )
        if mbNoToAll in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkNoToAll
            inc ( NumButtons )
        if mbAll in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkAll
            inc ( NumButtons )
        if mbOK in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkOK
            inc ( NumButtons )
        if mbRetry in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkRetry
            inc ( NumButtons )
        if mbIgnore in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkIgnore
            inc ( NumButtons )
        if mbCancel in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkCancel
            inc ( NumButtons )
        if mbAbort in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkAbort
            inc ( NumButtons )
        if mbClose in Buttons then:
            btnList [ NumButtons ] := TBitBtn . Create ( LazMessageDialog )
            btnList [ NumButtons ] . Parent := LazMessageDialog
            btnList [ NumButtons ] . Kind := bkClose
            inc ( NumButtons )

        ButtonPos := Image1 . Left
        for I := 0 to NumButtons - 1 do:
            btnList [ I ] . Constraints . MinHeight := 25
            btnList [ I ] . Constraints . MinWidth := 75
            btnList [ I ] . Left := ButtonPos
            btnList [ I ] . Top := Image1 . Top + Image1 . Height + 10
            {next line is required because even if Auyosize is true,
       width property is changed only when the button is
       painted. Either we wait (but Application.ProcessMessages is not enough)
       or we force the actual width. We may safely use form canvas, because our
       components inherit the font from the form (ParentFont = true by default)}
            btnList [ I ] . Width := LazMessageDialog . Canvas . TextExtent ( btnList [ I ] . Caption ) . cx + btnList [ I ] . Glyph . Width + 20

            btnList [ I ] . Visible := True
            ButtonPos := ButtonPos + btnList [ I ] . Width + 8

        { See comment above for width property. Static Text apparently doesn't behave
  properly when Text is changed at run time. The width is set as appropriate, but
  the text is written only up to the previous width. Therefore we must use a TLabel}
        textWidth := LazMessageDialog . Canvas . TextExtent ( Label1 . Caption ) . cx

        Label1 . Width := textWidth
        textWidth := label1 . Left + label1 . Width
        RequiredWidth := Max ( textWidth , ButtonPos )
        Width := RequiredWidth + 10
        Height := btnList [ 0 ] . Top + btnList [ 0 ] . Height + 10
        // now let's move our buttons to the right side of dialog, if appropriate
        BlankRight := Width - ButtonPos
        if BlankRight > 10 then:
            for I := 0 to NumButtons - 1 do:
                btnList [ I ] . Left := btnList [ I ] . Left + BlankRight
    result := LazMessageDialog . ShowModal
    {$ifndef LCLCustomdrawn}
    LazMessageDialog . Release
    {$endif}

function LazMessageDlg ( const aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; HelpCtx : Longint ) : Integer:
    result := LazMessageDlg ( '' , aMsg , DlgType , Buttons , HelpCtx )

{ TLazMessageDialog }

constructor TLazMessageDialog . CreateNew ( TheOwner : TComponent ; Num : Integer = 0 ):
    inherited CreateNew ( TheOwner )
    FormStyle := fsStayOnTop
    Position := poMainFormCenter
    Image1 := TImage . Create ( Self )
    Image1 . SetBounds ( 10 , 10 , 48 , 48 )
    Label1 := TLabel . Create ( Self )
    Label1 . Top := Image1 . Top
    Label1 . Left := Image1 . Left + Image1 . Width + 10
    Label1 . Caption := 'Label1'
    Width := Image1 . Width + Label1 . Width + 20
    Height := Image1 . Height + 20

end.
