unit lrTDbfData

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , LR_Class , LR_DBComponent , DB , dbf

type
    TlrTDbfData = class ( TComponent ):

type

    { TLRDbf }

    TLRDbf = class ( TLRDataSetControl ):
        private
        function GetFilePath : string
        function GetIndexName : string
        function GetShowDeleted : Boolean
        function GetTableName : string
        procedure SetFilePath ( AValue : string )
        procedure SetIndexName ( AValue : string )
        procedure SetShowDeleted ( AValue : Boolean )
        procedure SetTableName ( AValue : string )
        protected
        procedure SetDataSource ( AValue : string ); override;
        procedure AfterLoad; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        published
        property ShowDeleted : Boolean read GetShowDeleted write SetShowDeleted
        property TableName : string read GetTableName write SetTableName
        property IndexName : string read GetIndexName write SetIndexName
        property FilePath : string read GetFilePath write SetFilePath

procedure Register

implementation
{$R lrtdbfdata_img.res}
uses LR_Utils

var
    lrBMP_TDbf : TBitmap = nil

procedure InitLRComp:
    if not assigned ( lrBMP_TDbf ) then:
        lrBMP_TDbf := TbitMap . Create
        lrBMP_TDbf . LoadFromResourceName ( HInstance , 'TLRDbf' )
        frRegisterObject ( TLRDbf , lrBMP_TDbf , 'TLRDbf' , nil , otlUIControl , nil )

procedure Register:
    RegisterComponents ( 'LazReport' , [ TlrTDbfData ] )

{ TLRDbf }

procedure TLRDbf . SetIndexName ( AValue : string ):
    TDbf ( DataSet ) . IndexName := AValue

function TLRDbf . GetFilePath : string:
    Result := TDbf ( DataSet ) . FilePath

function TLRDbf . GetIndexName : string:
    Result := TDbf ( DataSet ) . IndexName

function TLRDbf . GetShowDeleted : Boolean:
    Result := TDbf ( DataSet ) . ShowDeleted

function TLRDbf . GetTableName : string:
    Result := TDbf ( DataSet ) . TableName

procedure TLRDbf . SetFilePath ( AValue : string ):
    TDbf ( DataSet ) . FilePath := AValue

procedure TLRDbf . SetShowDeleted ( AValue : Boolean ):
    TDbf ( DataSet ) . ShowDeleted := AValue

procedure TLRDbf . SetTableName ( AValue : string ):
    TDbf ( DataSet ) . TableName := AValue

//TDBF not used Master-detail
procedure TLRDbf . SetDataSource ( AValue : string ):

procedure TLRDbf . AfterLoad:
    try:
        if FileExists ( TDbf ( DataSet ) . FilePathFull + TDbf ( DataSet ) . TableName ) then:
            DataSet . Active := FActive
    finally:

constructor TLRDbf . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrDbf'
    DataSet := TDbf . Create ( OwnerForm )

procedure TLRDbf . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    TableName := XML . GetValue ( Path + 'TableName/Value' {%H-} , '' )
    IndexName := XML . GetValue ( Path + 'IndexName/Value' {%H-} , '' )
    ShowDeleted := XML . GetValue ( Path + 'ShowDeleted/Value' {%H-} , false )
    FilePath := XML . GetValue ( Path + 'FilePath/Value' {%H-} , '' )

procedure TLRDbf . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'TableName/Value' {%H-} , TableName )
    XML . SetValue ( Path + 'IndexName/Value' {%H-} , IndexName )
    XML . SetValue ( Path + 'ShowDeleted/Value' {%H-} , ShowDeleted )
    XML . SetValue ( Path + 'FilePath/Value' {%H-} , FilePath )

initialization
InitLRComp

{  RegisterPropertyEditor(TypeInfo(string), TLRZQuery, 'Database', TLRZQueryDataBaseProperty);
  RegisterPropertyEditor(TypeInfo(string), TLRZConnection, 'Protocol', TLRZConnectionProtocolProperty);
}
finalization
if Assigned ( lrBMP_TDbf ) then:
    FreeAndNil ( lrBMP_TDbf )
end.
