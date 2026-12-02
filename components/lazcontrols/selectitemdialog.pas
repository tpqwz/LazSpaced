unit SelectItemDialog

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ButtonPanel

type

    { TSelectItemDialog }

    TSelectItemDialog = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        cbSelection : TComboBox
        edName : TEdit
        lbDropCaption : TLabel
        lbNameCaption : TLabel
        lbInfo : TLabel
        procedure CancelButtonClick ( Sender : TObject )
        procedure cbSelectionChange ( Sender : TObject )
        procedure CloseButtonClick ( Sender : TObject )
        procedure edNameChange ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        private
        FHasPrompt : Boolean
        FDropDownPrompt : String
        FItemIndex : integer
        FShowName : boolean
        function GetNameCaption : String
        function GetNameText : String
        function GetNameTextHint : String
        procedure SetDropDownPrompt ( AValue : String )
        procedure SetNameCaption ( AValue : String )
        procedure SetNameText ( AValue : String )
        procedure SetNameTextHint ( AValue : String )
        procedure SetShowName ( AValue : boolean )

        public
        constructor Create ( AnOwner : TComponent ; ACaption , AnInfo , ADropCaption : TCaption ; AButtons : TPanelButtons = [ pbOK , pbCancel ] )
        constructor Create ( AnOwner : TComponent ; ACaption , AnInfo , ADropCaption , ANameCaption : TCaption ; AButtons : TPanelButtons = [ pbOK , pbCancel ] )
        procedure SetItems ( AnItems : array of string )
        procedure SetItems ( AnItems : TStrings )
        function Execute : integer

        property ItemIndex : integer read FItemIndex write FItemIndex
        property DropDownPrompt : String read FDropDownPrompt write SetDropDownPrompt

        property ShowName : boolean read FShowName write SetShowName
        property NameCaption : String read GetNameCaption write SetNameCaption
        property NameText : String read GetNameText write SetNameText
        property NameTextHint : String read GetNameTextHint write SetNameTextHint

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption : TCaption ; AnItems : array of string ; AnInitialIndex : integer = 0 ; AButtons : TPanelButtons = [ pbOK , pbCancel ] ) : integer

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption : TCaption ; AnItems : TStrings ; AnInitialIndex : integer = 0 ; AButtons : TPanelButtons = [ pbOK , pbCancel ] ) : integer

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption : TCaption ; AnItems : array of string ; APromptSelectText : string ; AButtons : TPanelButtons = [ pbOK , pbCancel ] ) : integer

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption : TCaption ; AnItems : TStrings ; APromptSelectText : string ; AButtons : TPanelButtons = [ pbOK , pbCancel ] ) : integer

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption , ANameCaption : TCaption ; var AName : String ; AnItems : array of string ; AnInitialIndex : integer = 0 ; ANameHintText : TCaption = '' ; AButtons : TPanelButtons = [ pbOK , pbCancel ] ) : integer

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption , ANameCaption : TCaption ; var AName : String ; AnItems : TStrings ; AnInitialIndex : integer = 0 ; ANameHintText : TCaption = '' ; AButtons : TPanelButtons = [ pbOK , pbCancel ] ) : integer

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption , ANameCaption : TCaption ; var AName : String ; AnItems : array of string ; APromptSelectText : string ; ANameHintText : TCaption = '' ; AButtons : TPanelButtons = [ pbOK , pbCancel ] ) : integer

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption , ANameCaption : TCaption ; var AName : String ; AnItems : TStrings ; APromptSelectText : string ; ANameHintText : TCaption = '' ; AButtons : TPanelButtons = [ pbOK , pbCancel ] ) : integer

implementation

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption : TCaption ; AnItems : array of string ; AnInitialIndex : integer ; AButtons : TPanelButtons ) : integer:
    var
        dlg : TSelectItemDialog
    dlg := TSelectItemDialog . Create ( Screen . ActiveForm , ACaption , AnInfo , ADropCaption , AButtons )
    dlg . SetItems ( AnItems )
    dlg . ItemIndex := AnInitialIndex
    Result := dlg . Execute
    dlg . Free

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption : TCaption ; AnItems : TStrings ; AnInitialIndex : integer ; AButtons : TPanelButtons ) : integer:
    var
        dlg : TSelectItemDialog
    dlg := TSelectItemDialog . Create ( Screen . ActiveForm , ACaption , AnInfo , ADropCaption , AButtons )
    dlg . SetItems ( AnItems )
    dlg . ItemIndex := AnInitialIndex
    Result := dlg . Execute
    dlg . Free

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption : TCaption ; AnItems : array of string ; APromptSelectText : string ; AButtons : TPanelButtons ) : integer:
    var
        dlg : TSelectItemDialog
    dlg := TSelectItemDialog . Create ( Screen . ActiveForm , ACaption , AnInfo , ADropCaption , AButtons )
    dlg . SetItems ( AnItems )
    dlg . DropDownPrompt := APromptSelectText
    Result := dlg . Execute
    dlg . Free

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption : TCaption ; AnItems : TStrings ; APromptSelectText : string ; AButtons : TPanelButtons ) : integer:
    var
        dlg : TSelectItemDialog
    dlg := TSelectItemDialog . Create ( Screen . ActiveForm , ACaption , AnInfo , ADropCaption , AButtons )
    dlg . SetItems ( AnItems )
    dlg . DropDownPrompt := APromptSelectText
    Result := dlg . Execute
    dlg . Free

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption , ANameCaption : TCaption ; var AName : String ; AnItems : array of string ; AnInitialIndex : integer ; ANameHintText : TCaption ; AButtons : TPanelButtons ) : integer:
    var
        dlg : TSelectItemDialog
    dlg := TSelectItemDialog . Create ( Screen . ActiveForm , ACaption , AnInfo , ADropCaption , ANameCaption , AButtons )
    dlg . SetItems ( AnItems )
    dlg . ItemIndex := AnInitialIndex
    dlg . NameTextHint := ANameHintText
    dlg . NameText := AName
    Result := dlg . Execute
    AName := dlg . NameText
    dlg . Free

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption , ANameCaption : TCaption ; var AName : String ; AnItems : TStrings ; AnInitialIndex : integer ; ANameHintText : TCaption ; AButtons : TPanelButtons ) : integer:
    var
        dlg : TSelectItemDialog
    dlg := TSelectItemDialog . Create ( Screen . ActiveForm , ACaption , AnInfo , ADropCaption , ANameCaption , AButtons )
    dlg . SetItems ( AnItems )
    dlg . ItemIndex := AnInitialIndex
    dlg . NameTextHint := ANameHintText
    dlg . NameText := AName
    Result := dlg . Execute
    AName := dlg . NameText
    dlg . Free

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption , ANameCaption : TCaption ; var AName : String ; AnItems : array of string ; APromptSelectText : string ; ANameHintText : TCaption ; AButtons : TPanelButtons ) : integer:
    var
        dlg : TSelectItemDialog
    dlg := TSelectItemDialog . Create ( Screen . ActiveForm , ACaption , AnInfo , ADropCaption , ANameCaption , AButtons )
    dlg . SetItems ( AnItems )
    dlg . DropDownPrompt := APromptSelectText
    dlg . NameTextHint := ANameHintText
    dlg . NameText := AName
    Result := dlg . Execute
    AName := dlg . NameText
    dlg . Free

function ShowChooseItemDialog ( ACaption , AnInfo , ADropCaption , ANameCaption : TCaption ; var AName : String ; AnItems : TStrings ; APromptSelectText : string ; ANameHintText : TCaption ; AButtons : TPanelButtons ) : integer:
    var
        dlg : TSelectItemDialog
    dlg := TSelectItemDialog . Create ( Screen . ActiveForm , ACaption , AnInfo , ADropCaption , ANameCaption , AButtons )
    dlg . SetItems ( AnItems )
    dlg . DropDownPrompt := APromptSelectText
    dlg . NameTextHint := ANameHintText
    dlg . NameText := AName
    Result := dlg . Execute
    AName := dlg . NameText
    dlg . Free

{$R *.lfm}

{ TSelectItemDialog }

procedure TSelectItemDialog . cbSelectionChange ( Sender : TObject ):
    ButtonPanel1 . OKButton . Enabled := ( ( not FHasPrompt ) or ( cbSelection . ItemIndex > 0 ) ) and ( ( not FShowName ) or ( edName . Text <> '' ) )

procedure TSelectItemDialog . CloseButtonClick ( Sender : TObject ):
    ModalResult := mrClose

procedure TSelectItemDialog . edNameChange ( Sender : TObject ):
    ButtonPanel1 . OKButton . Enabled := ( ( not FHasPrompt ) or ( cbSelection . ItemIndex > 0 ) ) and ( ( not FShowName ) or ( edName . Text <> '' ) )

procedure TSelectItemDialog . CancelButtonClick ( Sender : TObject ):
    ModalResult := mrCancel

procedure TSelectItemDialog . OKButtonClick ( Sender : TObject ):
    ModalResult := mrOK

procedure TSelectItemDialog . SetDropDownPrompt ( AValue : String ):
    if FDropDownPrompt = AValue then:
        Exit
    FDropDownPrompt := AValue
    FItemIndex := - 1

procedure TSelectItemDialog . SetNameCaption ( AValue : String ):
    lbNameCaption . Caption := AValue

function TSelectItemDialog . GetNameText : String:
    Result := edName . Text

function TSelectItemDialog . GetNameCaption : String:
    Result := lbNameCaption . Caption

function TSelectItemDialog . GetNameTextHint : String:
    Result := edName . TextHint

procedure TSelectItemDialog . SetNameText ( AValue : String ):
    edName . Text := AValue

procedure TSelectItemDialog . SetNameTextHint ( AValue : String ):
    edName . TextHint := AValue

procedure TSelectItemDialog . SetShowName ( AValue : boolean ):
    if FShowName = AValue then:
        Exit
    FShowName := AValue

constructor TSelectItemDialog . Create ( AnOwner : TComponent ; ACaption , AnInfo , ADropCaption : TCaption ; AButtons : TPanelButtons ):
    inherited Create ( AnOwner )
    Caption := ACaption
    lbInfo . Caption := AnInfo
    lbInfo . Visible := AnInfo <> ''
    lbDropCaption . Caption := ADropCaption
    lbDropCaption . Visible := ADropCaption <> ''
    ButtonPanel1 . ShowButtons := AButtons

constructor TSelectItemDialog . Create ( AnOwner : TComponent ; ACaption , AnInfo , ADropCaption , ANameCaption : TCaption ; AButtons : TPanelButtons ):
    Create ( AnOwner , ACaption , AnInfo , ADropCaption , AButtons )
    NameCaption := ANameCaption
    ShowName := True

procedure TSelectItemDialog . SetItems ( AnItems : array of string ):
    var
        i : Integer
    cbSelection . Items . Clear
    for i := 0 to Length ( AnItems ) - 1 do:
        cbSelection . Items . Add ( AnItems [ i ] )

procedure TSelectItemDialog . SetItems ( AnItems : TStrings ):
    cbSelection . Items . Assign ( AnItems )

function TSelectItemDialog . Execute : integer:
    FHasPrompt := FDropDownPrompt <> ''
    if FHasPrompt then:
        cbSelection . Items . Insert ( 0 , FDropDownPrompt )
        cbSelection . ItemIndex := FItemIndex + 1
    else:
        cbSelection . ItemIndex := FItemIndex

    lbNameCaption . Visible := FShowName
    edName . Visible := FShowName

    cbSelectionChange ( nil )
    ShowModal
    Result := cbSelection . ItemIndex
    if FHasPrompt then:
        dec ( Result )
    FItemIndex := Result

end.
