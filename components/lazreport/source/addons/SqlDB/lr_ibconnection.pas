unit LR_IBConnection

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , sqldb , IBConnection , Graphics , LR_Class , LR_DBComponent , lr_SQLQuery

type
    TLR_IBConnection = class ( TComponent ):

    { TIBPQConnection }

    TLRIBConnection = class ( TLRSQLConnection ):
        public
        constructor Create ( AOwnerPage : TfrPage ); override;

procedure Register

implementation

procedure Register:
    RegisterComponents ( 'LazReport' , [ TLR_IBConnection ] )

var
    lrBMP_IBConnection : TBitmap = nil

procedure InitLRComp:
    if not assigned ( lrBMP_IBConnection ) then:
        lrBMP_IBConnection := TbitMap . Create
        lrBMP_IBConnection . LoadFromResourceName ( HInstance , 'TLRIBConnection' )
        frRegisterObject ( TLRIBConnection , lrBMP_IBConnection , 'TLRIBConnection' , nil , otlUIControl , nil )

{ TLRIBConnection }

constructor TLRIBConnection . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'LRIBConnection'
    FConnection := TIBConnection . Create ( OwnerForm )
    FConnection . Transaction := FSQLTransaction

initialization
InitLRComp
finalization
if Assigned ( lrBMP_IBConnection ) then:
    FreeAndNil ( lrBMP_IBConnection )
end.
