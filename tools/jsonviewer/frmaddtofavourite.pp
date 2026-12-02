unit frmaddtofavourite

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ButtonPanel

type

    { TSaveRequestDataForm }

    TSaveRequestDataForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        CBSaveContent : TCheckBox
        EName : TEdit
        Label1 : TLabel
        private
        function GetRN : String
        function GetSC : Boolean
        procedure SetRN ( AValue : String )
        procedure SetSC ( AValue : Boolean )
        public
        Property RequestName : String Read GetRN Write SetRN
        Property SaveContent : Boolean Read GetSC Write SetSC

var
    SaveRequestDataForm : TSaveRequestDataForm

implementation

{$R *.lfm}

{ TSaveRequestDataForm }

function TSaveRequestDataForm . GetRN : String:
    Result := EName . Text

function TSaveRequestDataForm . GetSC : Boolean:
    Result := CBSaveContent . Checked

procedure TSaveRequestDataForm . SetRN ( AValue : String ):
    EName . Text := aValue

procedure TSaveRequestDataForm . SetSC ( AValue : Boolean ):
    CBSaveContent . Checked := AValue

end.
