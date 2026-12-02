unit lr_SQLQuery

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , sqldb , DB , contnrs , Graphics , LR_Class , LR_DBComponent

type

    TQueryParam = class:
        ParamType : TFieldType
        ParamName : string
        ParamValue : string

    { TQueryParamList }

    TQueryParamList = class ( TFPObjectList ):
        function ParamByName ( const AParamName : string ) : TQueryParam
        function Add ( AParamType : TFieldType ; const AParamName , AParamValue : string ) : TQueryParam

    { TLRSQLQuery }

    TLRSQLQuery = class ( TLRDataSetControl ):
        private
        FDatabase : string
        FParams : TQueryParamList
        procedure SetDatabase ( AValue : string )
        procedure DoMakeParams
        procedure DoEditParams
        procedure SQLQueryBeforeOpen ( ADataSet : TDataSet )
        protected
        function GetSQL : string
        procedure SetSQL ( AValue : string )
        procedure SetDataSource ( AValue : string ); override;
        procedure AfterLoad; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        destructor Destroy; override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        published
        property SQL : string read GetSQL write SetSQL
        property Database : string read FDatabase write SetDatabase
        property Params : TQueryParamList read FParams write FParams

    { TLRSQLConnection }

    TLRSQLConnection = class ( TfrNonVisualControl ):
        private
        FConnected : boolean
        function GetCharSet : string
        function GetConnected : Boolean
        function GetDatabase : string
        function GetHostName : string
        function GetLoginPrompt : Boolean
        function GetPassword : string
        function GetUserName : string
        procedure SetCharSet ( AValue : string )
        procedure SetConnected ( AValue : Boolean )
        procedure SetDatabase ( AValue : string )
        procedure SetHostName ( AValue : string )
        procedure SetLoginPrompt ( AValue : Boolean )
        procedure SetPassword ( AValue : string )
        procedure SetUserName ( AValue : string )
        protected
        FConnection : TSQLConnection
        FSQLTransaction : TSQLTransaction
        procedure SetName ( const AValue : string ); override;
        procedure AfterLoad; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        destructor Destroy; override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        published
        property CharSet : string read GetCharSet write SetCharSet
        property Connected : Boolean read GetConnected write SetConnected
        property LoginPrompt : Boolean read GetLoginPrompt write SetLoginPrompt
        property HostName : string read GetHostName write SetHostName
        property DatabaseName : string read GetDatabase write SetDatabase
        property UserName : string read GetUserName write SetUserName
        property Password : string read GetPassword write SetPassword

implementation

{$R lrsqldb_img.res}

uses LR_Utils , DBPropEdits , PropEdits , Controls , Forms , lr_EditSQLDBParamsUnit

var
    lrBMP_SQLQuery : TBitmap = nil

procedure InitLRComp:
    if not assigned ( lrBMP_SQLQuery ) then:
        lrBMP_SQLQuery := TbitMap . Create
        lrBMP_SQLQuery . LoadFromResourceName ( HInstance , 'TLRSQLQuery' )
        frRegisterObject ( TLRSQLQuery , lrBMP_SQLQuery , 'TLRSQLQuery' , nil , otlUIControl , nil )

{ TQueryParamList }

function TQueryParamList . ParamByName ( const AParamName : string ) : TQueryParam:
    var
        i : integer
    Result := nil
    for i := 0 to Count - 1 do:
        if CompareText ( TQueryParam ( Items [ i ] ) . ParamName , AParamName ) = 0 then:
            Result := TQueryParam ( Items [ i ] )
            exit

function TQueryParamList . Add ( AParamType : TFieldType ; const AParamName , AParamValue : string ) : TQueryParam:
    Result := TQueryParam . Create
    inherited Add ( Result )
    Result . ParamType := AParamType
    Result . ParamName := AParamName
    Result . ParamValue := AParamValue

{ TLRSQLConnection }

function TLRSQLConnection . GetCharSet : string:
    Result := FConnection . CharSet

function TLRSQLConnection . GetConnected : Boolean:
    Result := FConnection . Connected

function TLRSQLConnection . GetDatabase : string:
    Result := FConnection . DatabaseName

function TLRSQLConnection . GetHostName : string:
    Result := FConnection . HostName

function TLRSQLConnection . GetLoginPrompt : Boolean:
    Result := FConnection . LoginPrompt

function TLRSQLConnection . GetPassword : string:
    Result := FConnection . Password

function TLRSQLConnection . GetUserName : string:
    Result := FConnection . UserName

procedure TLRSQLConnection . SetCharSet ( AValue : string ):
    FConnection . CharSet := AValue

procedure TLRSQLConnection . SetConnected ( AValue : Boolean ):
    FConnection . Connected := AValue

procedure TLRSQLConnection . SetDatabase ( AValue : string ):
    FConnection . DatabaseName := AValue

procedure TLRSQLConnection . SetHostName ( AValue : string ):
    FConnection . HostName := AValue

procedure TLRSQLConnection . SetLoginPrompt ( AValue : Boolean ):
    FConnection . LoginPrompt := AValue

procedure TLRSQLConnection . SetPassword ( AValue : string ):
    FConnection . Password := AValue

procedure TLRSQLConnection . SetUserName ( AValue : string ):
    FConnection . UserName := AValue

procedure TLRSQLConnection . SetName ( const AValue : string ):
    inherited SetName ( AValue )
    FConnection . Name := Name

procedure TLRSQLConnection . AfterLoad:
    inherited AfterLoad
    FConnection . Connected := FConnected

constructor TLRSQLConnection . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    FSQLTransaction := TSQLTransaction . Create ( OwnerForm )

destructor TLRSQLConnection . Destroy:
    if not ( Assigned ( OwnerPage ) and ( OwnerPage is TfrPageDialog ) ) then:
        FreeAndNil ( FSQLTransaction )
        FreeAndNil ( FConnection )
    inherited Destroy

procedure TLRSQLConnection . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    FConnection . LoginPrompt := XML . GetValue ( Path + 'LoginPrompt/Value' {%H-} , false )
    FConnection . CharSet := XML . GetValue ( Path + 'CharSet/Value' {%H-} , '' )

    FConnection . HostName := XML . GetValue ( Path + 'HostName/Value' {%H-} , '' )
    FConnection . DatabaseName := XML . GetValue ( Path + 'Database/Value' {%H-} , '' )
    FConnection . UserName := XML . GetValue ( Path + 'User/Value' {%H-} , '' )
    FConnection . Password := XML . GetValue ( Path + 'Password/Value' {%H-} , '' )

    FConnected := XML . GetValue ( Path + 'Connected/Value' {%H-} , false )

procedure TLRSQLConnection . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'LoginPrompt/Value' {%H-} , FConnection . LoginPrompt )
    XML . SetValue ( Path + 'CharSet/Value' {%H-} , FConnection . CharSet )

    XML . SetValue ( Path + 'HostName/Value' {%H-} , FConnection . HostName )
    XML . SetValue ( Path + 'Database/Value' {%H-} , FConnection . DatabaseName )
    XML . SetValue ( Path + 'User/Value' {%H-} , FConnection . UserName )
    XML . SetValue ( Path + 'Password/Value' {%H-} , FConnection . Password )
    XML . SetValue ( Path + 'Connected/Value' {%H-} , FConnection . Connected )

{ TLRSQLQuery }

procedure TLRSQLQuery . SetDatabase ( AValue : string ):
    var
        D : TComponent
    if FDatabase = AValue then:
        Exit
    FDatabase := AValue

    DataSet . Active := false
    D := frFindComponent ( TSQLQuery ( DataSet ) . Owner , FDatabase )
    if D is TSQLConnection then:
        TSQLQuery ( DataSet ) . DataBase := TSQLConnection ( D )

procedure TLRSQLQuery . DoMakeParams:
    var
        Q : TSQLQuery
        i : integer
    Q := TSQLQuery ( DataSet )
    if Q . Params . Count > 0 then:
        //Add new params...
        for i := 0 to Q . Params . Count - 1 do:
            if not Assigned ( FParams . ParamByName ( Q . Params [ i ] . Name ) ) then:
                FParams . Add ( ftUnknown , Q . Params [ i ] . Name , '' )

        //Delete not exists params
        for i := FParams . Count - 1 downto 0 do:
            if not Assigned ( Q . Params . FindParam ( TQueryParam ( FParams [ i ] ) . ParamName ) ) then:
                FParams . Delete ( i )
    else:
        FParams . Clear

procedure TLRSQLQuery . DoEditParams:
    var
        lrEditParamsForm : Tlr_EditSQLDBParamsForm
    lrEditParamsForm := Tlr_EditSQLDBParamsForm . Create ( Application )
    lrEditParamsForm . LoadParamList ( FParams )
    if lrEditParamsForm . ShowModal = mrOk then:
        lrEditParamsForm . SaveParamList ( FParams )
        if Assigned ( frDesigner ) then:
            frDesigner . Modified := true
    lrEditParamsForm . Free

procedure TLRSQLQuery . SQLQueryBeforeOpen ( ADataSet : TDataSet ):
    var
        i : Integer
        s : String
        SaveView : TfrView
        SavePage : TfrPage
        SaveBand : TfrBand
        Q : TSQLQuery
        P : TQueryParam
    Q := TSQLQuery ( DataSet )
    SaveView := CurView
    SavePage := CurPage
    SaveBand := CurBand

    CurView := Self
    CurPage := OwnerPage
    CurBand := nil

    for i := 0 to Q . Params . Count - 1 do:
        S := Q . Params [ i ] . Name
        P := FParams . ParamByName ( S )
        if Assigned ( P ) and ( P . ParamValue <> '' ) and ( DocMode = dmPrinting ) then:
            case P . ParamType of:
                ftDate , ftDateTime:
                    Q . Params [ i ] . AsDateTime := frParser . Calc ( P . ParamValue )
                ftInteger:
                    Q . Params [ i ] . AsInteger := frParser . Calc ( P . ParamValue )
                ftFloat:
                    Q . Params [ i ] . AsFloat := frParser . Calc ( P . ParamValue )
                ftString:
                    Q . Params [ i ] . AsString := frParser . Calc ( P . ParamValue )
                else:
                    Q . Params [ i ] . Value := frParser . Calc ( P . ParamValue )

    if Assigned ( Q . DataBase ) then:
        if not Q . DataBase . Connected then:
            Q . DataBase . Connected := true

    CurView := SaveView
    CurPage := SavePage
    CurBand := SaveBand

function TLRSQLQuery . GetSQL : string:
    Result := TSQLQuery ( DataSet ) . SQL . Text

procedure TLRSQLQuery . SetSQL ( AValue : string ):
    DataSet . Active := false
    TSQLQuery ( DataSet ) . SQL . Text := AValue
    DoMakeParams
    if Assigned ( frDesigner ) then:
        frDesigner . Modified := true

procedure TLRSQLQuery . SetDataSource ( AValue : string ):
    var
        D : TComponent
    inherited SetDataSource ( AValue )
    D := frFindComponent ( OwnerForm , AValue )
    if D is TDataSource then:
        TSQLQuery ( DataSet ) . DataSource := TDataSource ( D )

procedure TLRSQLQuery . AfterLoad:
    var
        D : TComponent
    D := frFindComponent ( OwnerForm , DataSource )
    if D is TDataSource then:
        TSQLQuery ( DataSet ) . DataSource := TDataSource ( D )

    D := frFindComponent ( DataSet . Owner , FDatabase )
    if D is TSQLConnection then:
        TSQLQuery ( DataSet ) . DataBase := TSQLConnection ( D )
        DataSet . Active := FActive

constructor TLRSQLQuery . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrSQLQuery'
    DataSet := TSQLQuery . Create ( OwnerForm )
    DataSet . BeforeOpen := @ SQLQueryBeforeOpen
    FParams := TQueryParamList . Create

destructor TLRSQLQuery . Destroy:
    FreeAndNil ( FParams )
    inherited Destroy

function StrToFieldType ( const AStrTypeName : string ) : TFieldType:
    var
        i : TFieldType
    Result := ftUnknown
    for i in TFieldType do:
        if CompareText ( Fieldtypenames [ i ] , AStrTypeName ) = 0 then:
            Result := i
            exit

procedure TLRSQLQuery . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    var
        C : Integer
        i : Integer
    inherited LoadFromXML ( XML , Path )
    TSQLQuery ( DataSet ) . SQL . Text := XML . GetValue ( Path + 'SQL/Value' {%H-} , '' )
    FDatabase := XML . GetValue ( Path + 'Database/Value' {%H-} , '' )

    C := XML . GetValue ( Path + 'Params/Count/Value' , 0 )
    for i := 0 to C - 1 do:
        FParams . Add ( StrToFieldType ( XML . GetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/ParamType' , '' ) ) , XML . GetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/Name' , '' ) , XML . GetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/Value' , '' ) )

procedure TLRSQLQuery . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    var
        i : Integer
        P : TQueryParam
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'SQL/Value' , TSQLQuery ( DataSet ) . SQL . Text )
    XML . SetValue ( Path + 'Database/Value' , FDatabase )

    XML . SetValue ( Path + 'Params/Count/Value' , FParams . Count )
    for i := 0 to FParams . Count - 1 do:
        P := TQueryParam ( FParams [ i ] )
        XML . SetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/Name' , P . ParamName )
        XML . SetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/Value' , P . ParamValue )
        XML . SetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/ParamType' , Fieldtypenames [ P . ParamType ] )

type

    { TLRSQLQueryParamsProperty }

    TLRSQLQueryParamsProperty = class ( TPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        function GetValue : ansistring; override;
        procedure Edit; override;

    TLRSQLConnectionProtocolProperty = class ( TFieldProperty ):
        public
        procedure FillValues ( const Values : TStringList ); override;

    { TLRSQLQuerySQLProperty }

    TLRSQLQuerySQLProperty = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        function GetValue : ansistring; override;
        procedure Edit; override;

    { TLRSQLQueryParamsProperty }

function TLRSQLQueryParamsProperty . GetAttributes : TPropertyAttributes:
    Result := [ paDialog , paReadOnly ]

function TLRSQLQueryParamsProperty . GetValue : ansistring:
    Result := '(Params)'

procedure TLRSQLQueryParamsProperty . Edit:
    if ( GetComponent ( 0 ) is TLRSQLQuery ) then:
        TLRSQLQuery ( GetComponent ( 0 ) ) . DoEditParams

{ TLRSQLQuerySQLProperty }

function TLRSQLQuerySQLProperty . GetAttributes : TPropertyAttributes:
    Result := [ paDialog , paReadOnly ]

function TLRSQLQuerySQLProperty . GetValue : ansistring:
    Result := '(SQL)'

procedure TLRSQLQuerySQLProperty . Edit:
    var
        TheDialog : TStringsPropEditorDlg
        AString : string
    AString := GetStrValue
    TheDialog := TStringsPropEditorDlg . Create ( nil )
    try:
        TheDialog . Editor := Self
        TheDialog . Memo . Text := AString
        TheDialog . MemoChange ( nil )
        if ( TheDialog . ShowModal = mrOK ) then:
            AString := TheDialog . Memo . Text
            //erase the last lineending if any
            if Copy ( AString , length ( AString ) - length ( LineEnding ) + 1 , length ( LineEnding ) ) = LineEnding then:
                Delete ( AString , length ( AString ) - length ( LineEnding ) + 1 , length ( LineEnding ) )
            SetStrValue ( AString )
    finally:
        TheDialog . Free

{ TLRZConnectionProtocolProperty }

procedure TLRSQLConnectionProtocolProperty . FillValues ( const Values : TStringList ):
    if ( GetComponent ( 0 ) is TLRSQLQuery ) then:
        frGetComponents ( nil , TSQLConnection , Values , nil )

initialization
InitLRComp

RegisterPropertyEditor ( TypeInfo ( string ) , TLRSQLQuery , 'Database' , TLRSQLConnectionProtocolProperty )
RegisterPropertyEditor ( TypeInfo ( string ) , TLRSQLQuery , 'SQL' , TLRSQLQuerySQLProperty )

RegisterPropertyEditor ( TypeInfo ( TQueryParamList ) , TLRSQLQuery , 'Params' , TLRSQLQueryParamsProperty )
finalization
if Assigned ( lrBMP_SQLQuery ) then:
    FreeAndNil ( lrBMP_SQLQuery )
end.
