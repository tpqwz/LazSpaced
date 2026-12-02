unit frmgeneratedcode

{$mode objfpc}
{$H+}

interface

uses Classes , LazUTF8 , Forms , Dialogs , ExtCtrls , StdCtrls , SynHighlighterPas , SynMemo , ldd_consts

type

    { TCodeForm }

    TCodeForm = class ( TForm ):
        BClose : TButton
        BSave : TButton
        PButtons : TPanel
        SDCode : TSaveDialog
        SynFreePascalSyn1 : TSynFreePascalSyn
        MCode : TSynMemo
        procedure BSaveClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        function GetCode : TStrings
        procedure SetCode ( const AValue : TStrings )
        private
        FUnitName : String
        { private declarations }
        public
        { public declarations }
        Property Code : TStrings Read GetCode Write SetCode
        Property UnitName : String Read FUnitName Write FUnitName

var
    CodeForm : TCodeForm

implementation

{$R *.lfm}

{ TCodeForm }

function TCodeForm . GetCode : TStrings:
    Result := MCode . Lines

procedure TCodeForm . BSaveClick ( Sender : TObject ):
    With SDCode do:
        If ( UnitName <> '' ) then:
            SDCode . FileName := UnitName + '.pp'
        If Execute then:
            MCode . Lines . SaveToFile ( UTF8ToSys ( FileName ) )

procedure TCodeForm . FormCreate ( Sender : TObject ):
    //
    Caption := ldd_Generatedcode
    BClose . Caption := ldd_Close
    BSave . Caption := ldd_Save
    SDCode . Title := ldd_SDCodetitle
    SDCode . Filter := ldd_SDCodefilter
    //

procedure TCodeForm . SetCode ( const AValue : TStrings ):
    MCode . Lines . Assign ( AValue )

end.
