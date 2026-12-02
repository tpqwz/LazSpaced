unit frmheader

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ButtonPanel , IniPropStorage

type

    { THeaderForm }

    THeaderForm = class ( TForm ):
        BPHeader : TButtonPanel
        CBName : TComboBox
        CBValue : TComboBox
        PSHeaders : TIniPropStorage
        LCBName : TLabel
        LCBValue : TLabel
        procedure CBNameChange ( Sender : TObject )
        procedure CBValueChange ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure FormShow ( Sender : TObject )
        private
        procedure CheckOK
        function GetComboBox ( AIndex : Integer ) : TCombobox
        function GetString ( AIndex : Integer ) : String
        procedure SetString ( AIndex : Integer ; AValue : String )
        function ValidInput : Boolean

        public
        Property HeaderName : String Index 1 Read GetString Write SetString
        Property HeaderValue : String Index 2 Read GetString Write SetString

var
    HeaderForm : THeaderForm

implementation

{$R *.lfm}

{ THeaderForm }
function THeaderForm . ValidInput : Boolean:

    Result := ( CBName . Text <> '' ) and ( CBValue . Text <> '' ) and ( Pos ( ':' , CBName . Text ) = 0 )

procedure THeaderForm . CheckOK:

    BPHeader . OKButton . Enabled := ValidInput

function THeaderForm . GetComboBox ( AIndex : Integer ) : TCombobox:

    Case AIndex Of:
        1:
            Result := CBName
        2:
            Result := CBValue

function THeaderForm . GetString ( AIndex : Integer ) : String:
    Result := GetComboBox ( AIndex ) . Text

procedure THeaderForm . SetString ( AIndex : Integer ; AValue : String ):
    GetComboBox ( AIndex ) . Text := AValue

procedure THeaderForm . CBNameChange ( Sender : TObject ):
    CheckOK

procedure THeaderForm . CBValueChange ( Sender : TObject ):
    CheckOK

procedure THeaderForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    With CBName do:
        if Items . IndexOf ( Text ) = - 1 then:
            Items . Add ( Text )
    With CBValue do:
        if Items . IndexOf ( Text ) = - 1 then:
            Items . Add ( Text )

procedure THeaderForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    CanClose := ( ModalResult <> mrOK ) or ValidInput

procedure THeaderForm . FormShow ( Sender : TObject ):
    CheckOK

end.
