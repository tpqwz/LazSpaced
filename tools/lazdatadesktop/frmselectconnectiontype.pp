unit frmselectconnectiontype

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Dialogs , StdCtrls , ButtonPanel , lazdatadeskstr

type

    { TSelectConnectionTypeForm }

    TSelectConnectionTypeForm = class ( TForm ):
        BPConnections : TButtonPanel
        LBConnections : TListBox
        procedure FormCreate ( Sender : TObject )
        private
        function GetSelected : String
        { private declarations }
        public
        { public declarations }
        Property SelectedConnection : String Read GetSelected

var
    SelectConnectionTypeForm : TSelectConnectionTypeForm

implementation

{$R *.lfm}

uses fpdatadict

{ TSelectConnectionTypeForm }

type

    { TEngineObject }

    TEngineObject = Class ( TComponent ):
        private
        FEN : String
        public
        Property EngineName : String Read FEN Write FEN

procedure TSelectConnectionTypeForm . FormCreate ( Sender : TObject ):

    var
        L : TstringList
        I : Integer
        E : TEngineObject
        dd , dt : string
        cap : TFPDDEngineCapabilities

    //
    Caption := sld_Selectaconnectiontype
    //
    L := TStringList . Create
    try:
        GetDictionaryEngineList ( L )
        L . Sorted := True
        For i := 0 to L . Count - 1 do:
            GetDictionaryEngineInfo ( L [ i ] , dd , dt , cap )
            E := TEngineObject . Create ( Self )
            E . EngineName := L [ i ]
            LBConnections . Items . AddObject ( DD , E )
    finally:
        L . Free

function TSelectConnectionTypeForm . GetSelected : String:
    If LBConnections . ItemIndex = - 1 then:
        Result := ''
    else:
        Result := TengineObject ( LBConnections . Items . Objects [ LBConnections . ItemIndex ] ) . EngineName

end.
