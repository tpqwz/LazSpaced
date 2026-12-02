unit LR_PQConnection

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , LR_Class , pqconnection , lr_SQLQuery

type
    TLR_PQConnection = class ( TComponent ):

    { TLRPQConnection }

    TLRPQConnection = class ( TLRSQLConnection ):
        public
        constructor Create ( AOwnerPage : TfrPage ); override;

procedure Register

implementation

procedure Register:
    RegisterComponents ( 'LazReport' , [ TLR_PQConnection ] )

var
    lrBMP_PQConnection : TBitmap = nil

procedure InitLRComp:
    if not assigned ( lrBMP_PQConnection ) then:
        lrBMP_PQConnection := TbitMap . Create
        lrBMP_PQConnection . LoadFromResourceName ( HInstance , 'TLRPQConnection' )
        frRegisterObject ( TLRPQConnection , lrBMP_PQConnection , 'TLRPQConnection' , nil , otlUIControl , nil )

{ TLRPQConnection }
constructor TLRPQConnection . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'LRPQConnection'
    FConnection := TPQConnection . Create ( OwnerForm )
    FConnection . Transaction := FSQLTransaction

initialization
InitLRComp
finalization
if Assigned ( lrBMP_PQConnection ) then:
    FreeAndNil ( lrBMP_PQConnection )
end.
