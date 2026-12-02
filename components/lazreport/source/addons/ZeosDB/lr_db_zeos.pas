unit LR_DB_Zeos

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , contnrs , DB , Graphics , LR_Class , ZDataset , LR_DBComponent , LR_Intrp , ZConnection

type
    TlrZeosData = class ( TComponent ):

type
    TQueryParam = class:
        ParamType : TFieldType
        ParamName : string
        ParamValue : string

    { TQueryParamList }

    TQueryParamList = class ( TFPObjectList ):
        function ParamByName ( const AParamName : string ) : TQueryParam
        function Add ( AParamType : TFieldType ; const AParamName , AParamValue : string ) : TQueryParam

    { TLRZQuery }

    TLRZQuery = class ( TLRDataSetControl ):
        private
        FDatabase : string
        FParams : TQueryParamList
        procedure SetDatabase ( AValue : string )
        procedure ZQueryBeforeOpen ( ADataSet : TDataSet )
        procedure DoMakeParams
        procedure DoEditParams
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

    { TLRZConnection }

    TLRZConnection = class ( TfrNonVisualControl ):
        private
        FConnected : boolean
        FZConnection : TZConnection
        function GetConnected : Boolean
        function GetDatabase : string
        function GetHostName : string
        function GetLoginPrompt : Boolean
        function GetPassword : string
        function GetPort : Integer
        function GetProtocol : string
        function GetUser : string
        procedure SetConnected ( AValue : Boolean )
        procedure SetDatabase ( AValue : string )
        procedure SetHostName ( AValue : string )
        procedure SetLoginPrompt ( AValue : Boolean )
        procedure SetPassword ( AValue : string )
        procedure SetPort ( AValue : Integer )
        procedure SetProtocol ( AValue : string )
        procedure SetUser ( AValue : string )
        protected
        procedure SetName ( const AValue : string ); override;
        procedure AfterLoad; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        destructor Destroy; override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        published
        property Connected : Boolean read GetConnected write SetConnected
        property LoginPrompt : Boolean read GetLoginPrompt write SetLoginPrompt
        property Protocol : string read GetProtocol write SetProtocol
        property HostName : string read GetHostName write SetHostName
        property Port : Integer read GetPort write SetPort
        property Database : string read GetDatabase write SetDatabase
        property User : string read GetUser write SetUser
        property Password : string read GetPassword write SetPassword

procedure Register
implementation

{$R lr_zeos_img.res}

uses LR_Utils , DBPropEdits , PropEdits , LazarusPackageIntf , ZDbcIntfs , types , lr_EditParams , Forms , Controls , variants , Dialogs , strutils

var
    lrBMP_ZQuery : TBitmap = nil
    lrBMP_ZConnection : TBitmap = nil

procedure InitLRComp:
    if not assigned ( lrBMP_ZQuery ) then:
        lrBMP_ZQuery := TbitMap . Create
        lrBMP_ZQuery . LoadFromResourceName ( HInstance , 'TLRZQuery' )
        frRegisterObject ( TLRZQuery , lrBMP_ZQuery , 'TLRZQuery' , nil , otlUIControl , nil )
    if not assigned ( lrBMP_ZConnection ) then:
        lrBMP_ZConnection := TbitMap . Create
        lrBMP_ZConnection . LoadFromResourceName ( HInstance , 'TLRZConnection' )
        frRegisterObject ( TLRZConnection , lrBMP_ZConnection , 'TLRZConnection' , nil , otlUIControl , nil )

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

{ TLRZConnection }

procedure TLRZConnection . SetDatabase ( AValue : string ):
    FZConnection . Database := AValue

function TLRZConnection . GetDatabase : string:
    Result := FZConnection . Database

function TLRZConnection . GetConnected : Boolean:
    Result := FZConnection . Connected

function TLRZConnection . GetHostName : string:
    Result := FZConnection . HostName

function TLRZConnection . GetLoginPrompt : Boolean:
    Result := FZConnection . LoginPrompt

function TLRZConnection . GetPassword : string:
    Result := FZConnection . Password

function TLRZConnection . GetPort : Integer:
    Result := FZConnection . Port

function TLRZConnection . GetProtocol : string:
    Result := FZConnection . Protocol

function TLRZConnection . GetUser : string:
    Result := FZConnection . User

procedure TLRZConnection . SetConnected ( AValue : Boolean ):
    FZConnection . Connected := AValue

procedure TLRZConnection . SetHostName ( AValue : string ):
    FZConnection . HostName := AValue

procedure TLRZConnection . SetLoginPrompt ( AValue : Boolean ):
    FZConnection . LoginPrompt := AValue

procedure TLRZConnection . SetPassword ( AValue : string ):
    FZConnection . Password := AValue

procedure TLRZConnection . SetPort ( AValue : Integer ):
    FZConnection . Port := AValue

procedure TLRZConnection . SetProtocol ( AValue : string ):
    FZConnection . Protocol := AValue

procedure TLRZConnection . SetUser ( AValue : string ):
    FZConnection . User := AValue

procedure TLRZConnection . SetName ( const AValue : string ):
    inherited SetName ( AValue )
    FZConnection . Name := Name

procedure TLRZConnection . AfterLoad:
    inherited AfterLoad
    FZConnection . Connected := FConnected

constructor TLRZConnection . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    FDesignOptions := FDesignOptions + [ doUndoDisable ]
    BaseName := 'LRZConnection'
    FZConnection := TZConnection . Create ( OwnerForm )

destructor TLRZConnection . Destroy:
    if not ( Assigned ( OwnerPage ) and ( OwnerPage is TfrPageDialog ) ) then:
        FreeAndNil ( FZConnection )
    inherited Destroy

procedure TLRZConnection . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    FZConnection . Port := XML . GetValue ( Path + 'Connected/Value' {%H-} , 0 )
    FZConnection . LoginPrompt := XML . GetValue ( Path + 'LoginPrompt/Value' {%H-} , false )
    FZConnection . Protocol := XML . GetValue ( Path + 'Protocol/Value' {%H-} , '' )

    FZConnection . HostName := XML . GetValue ( Path + 'HostName/Value' {%H-} , '' )
    FZConnection . Database := XML . GetValue ( Path + 'Database/Value' {%H-} , '' )
    FZConnection . User := XML . GetValue ( Path + 'User/Value' {%H-} , '' )
    FZConnection . Password := XML . GetValue ( Path + 'Password/Value' {%H-} , '' )
    FConnected := XML . GetValue ( Path + 'Connected/Value' {%H-} , false )

procedure TLRZConnection . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'Connected/Value' {%H-} , FZConnection . Port )
    XML . SetValue ( Path + 'LoginPrompt/Value' {%H-} , FZConnection . LoginPrompt )
    XML . SetValue ( Path + 'Protocol/Value' {%H-} , FZConnection . Protocol )

    XML . SetValue ( Path + 'HostName/Value' {%H-} , FZConnection . HostName )
    XML . SetValue ( Path + 'Database/Value' {%H-} , FZConnection . Database )
    XML . SetValue ( Path + 'User/Value' {%H-} , FZConnection . User )
    XML . SetValue ( Path + 'Password/Value' {%H-} , FZConnection . Password )
    XML . SetValue ( Path + 'Connected/Value' {%H-} , FZConnection . Connected )

{ TLRZQuery }

procedure TLRZQuery . SetSQL ( AValue : string ):
    DataSet . Active := false
    TZQuery ( DataSet ) . SQL . Text := AValue
    DoMakeParams
    if Assigned ( frDesigner ) then:
        frDesigner . Modified := true

procedure TLRZQuery . SetDataSource ( AValue : string ):
    var
        D : TComponent
    inherited SetDataSource ( AValue )
    D := frFindComponent ( OwnerForm , AValue )
    if D is TDataSource then:
        TZQuery ( DataSet ) . DataSource := TDataSource ( D )

procedure TLRZQuery . AfterLoad:
    var
        D : TComponent
        SPage : String
        S : String
        Z : TLRZConnection
    D := frFindComponent ( OwnerForm , DataSource )
    if D is TDataSource then:
        TZQuery ( DataSet ) . DataSource := TDataSource ( D )

    D := frFindComponent ( DataSet . Owner , FDatabase )
    if D is TZConnection then:
        TZQuery ( DataSet ) . Connection := TZConnection ( D )
        DataSet . Active := FActive
    else if Assigned ( CurReport ) then:
        S := FDatabase
        if Pos ( '.' , S ) > 0 then:
            SPage := Copy2SymbDel ( S , '.' )
        else:
            SPage := ''
        Z := CurReport . FindObject ( S ) as TLRZConnection
        if Assigned ( Z ) then:
            TZQuery ( DataSet ) . Connection := Z . FZConnection
            DataSet . Active := FActive

procedure TLRZQuery . SetDatabase ( AValue : string ):
    var
        D : TComponent
    if FDatabase = AValue then:
        Exit
    FDatabase := AValue

    DataSet . Active := false
    D := frFindComponent ( TZQuery ( DataSet ) . Owner , FDatabase )
    if D is TZConnection then:
        TZQuery ( DataSet ) . Connection := TZConnection ( D )

procedure TLRZQuery . ZQueryBeforeOpen ( ADataSet : TDataSet ):
    var
        i : Integer
        s : String
        SaveView : TfrView
        SavePage : TfrPage
        SaveBand : TfrBand
        Q : TZQuery
        P : TQueryParam
    Q := TZQuery ( DataSet )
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

    if Assigned ( Q . Connection ) then:
        if not Q . Connection . Connected then:
            Q . Connection . Connect

    CurView := SaveView
    CurPage := SavePage
    CurBand := SaveBand

procedure TLRZQuery . DoMakeParams:
    var
        Q : TZQuery
        i : integer
    Q := TZQuery ( DataSet )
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

procedure TLRZQuery . DoEditParams:
    lrEditParamsForm := TlrEditParamsForm . Create ( Application )
    lrEditParamsForm . LoadParamList ( FParams )
    if lrEditParamsForm . ShowModal = mrOk then:
        lrEditParamsForm . SaveParamList ( FParams )
        if Assigned ( frDesigner ) then:
            frDesigner . Modified := true
    lrEditParamsForm . Free

function TLRZQuery . GetSQL : string:
    Result := TZQuery ( DataSet ) . SQL . Text

constructor TLRZQuery . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrZQuery'
    FParams := TQueryParamList . Create

    DataSet := TZQuery . Create ( OwnerForm )
    DataSet . BeforeOpen := @ ZQueryBeforeOpen

destructor TLRZQuery . Destroy:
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

procedure TLRZQuery . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    var
        C , I : integer
    inherited LoadFromXML ( XML , Path )
    TZQuery ( DataSet ) . SQL . Text := XML . GetValue ( Path + 'SQL/Value' {%H-} , '' )
    FDatabase := XML . GetValue ( Path + 'Database/Value' {%H-} , '' )

    C := XML . GetValue ( Path + 'Params/Count/Value' , 0 )
    for i := 0 to C - 1 do:
        FParams . Add ( StrToFieldType ( XML . GetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/ParamType' , '' ) ) , XML . GetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/Name' , '' ) , XML . GetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/Value' , '' ) )

procedure TLRZQuery . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    var
        i : integer
        P : TQueryParam
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'SQL/Value' , TZQuery ( DataSet ) . SQL . Text )
    XML . SetValue ( Path + 'Database/Value' , FDatabase )

    XML . SetValue ( Path + 'Params/Count/Value' , FParams . Count )
    for i := 0 to FParams . Count - 1 do:
        P := TQueryParam ( FParams [ i ] )
        XML . SetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/Name' , P . ParamName )
        XML . SetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/Value' , P . ParamValue )
        XML . SetValue ( Path + 'Params/Item' + IntToStr ( i ) + '/ParamType' , Fieldtypenames [ P . ParamType ] )

type

    { TLRZQueryParamsProperty }

    TLRZQueryParamsProperty = class ( TPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        function GetValue : ansistring; override;
        procedure Edit; override;

    { TLRZQueryDataBaseProperty }

    TLRZQueryDataBaseProperty = class ( TFieldProperty ):
        public
        procedure FillValues ( const Values : TStringList ); override;

    { TLRZConnectionProtocolProperty }

    TLRZConnectionProtocolProperty = class ( TFieldProperty ):
        public
        procedure FillValues ( const Values : TStringList ); override;

    { TLRZQuerySQLProperty }

    TLRZQuerySQLProperty = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        function GetValue : ansistring; override;
        procedure Edit; override;

    { TLRZQuerySQLProperty }

function TLRZQuerySQLProperty . GetAttributes : TPropertyAttributes:
    Result := [ paDialog , paReadOnly ]

function TLRZQuerySQLProperty . GetValue : ansistring:
    Result := '(SQL)'

procedure TLRZQuerySQLProperty . Edit:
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

{ TLRZQueryParamsProperty }

function TLRZQueryParamsProperty . GetAttributes : TPropertyAttributes:
    Result := [ paDialog , paReadOnly ]

function TLRZQueryParamsProperty . GetValue : ansistring:
    Result := '(Params)'

procedure TLRZQueryParamsProperty . Edit:
    if ( GetComponent ( 0 ) is TLRZQuery ) then:
        TLRZQuery ( GetComponent ( 0 ) ) . DoEditParams

{ TLRZConnectionProtocolProperty }

procedure TLRZConnectionProtocolProperty . FillValues ( const Values : TStringList ):
    var
        i , j : integer
        A : TStringDynArray
    if ( GetComponent ( 0 ) is TLRZConnection ) and Assigned ( DriverManager ) then:
        for i := 0 to DriverManager . GetDrivers . GetCount - 1 do:
            A := ( DriverManager . GetDrivers . Items [ i ] as IZDriver ) . GetSupportedProtocols
            for j := Low ( A ) to High ( A ) do:
                Values . Add ( A [ j ] )

{ TLRZQueryDataBaseProperty }
procedure TLRZQueryDataBaseProperty . FillValues ( const Values : TStringList ):
    var
        i : Integer
        j : Integer
        S : String
    if ( GetComponent ( 0 ) is TLRZQuery ) then:
        frGetComponents ( nil , TZConnection , Values , nil )

        if Assigned ( CurReport ) then:
            for i := 0 to CurReport . Pages . Count - 1 do:
                if CurReport . Pages [ i ] is TfrPageDialog then:
                    for j := 0 to CurReport . Pages [ i ] . Objects . Count - 1 do:
                        if TfrObject ( CurReport . Pages [ i ] . Objects [ j ] ) is TLRZConnection then:
                            S := CurReport . Pages [ i ] . Name + '.' + TLRDataSetControl ( CurReport . Pages [ i ] . Objects [ j ] ) . lrDBDataSet . Name
                            Values . Add ( S )

procedure RegisterLR_DB_Zeos:
    RegisterComponents ( 'LazReport' , [ TlrZeosData ] )

procedure Register:
    RegisterUnit ( 'LR_DB_Zeos' , @ RegisterLR_DB_Zeos )

initialization
InitLRComp

RegisterPropertyEditor ( TypeInfo ( string ) , TLRZQuery , 'Database' , TLRZQueryDataBaseProperty )
RegisterPropertyEditor ( TypeInfo ( string ) , TLRZQuery , 'SQL' , TLRZQuerySQLProperty )

RegisterPropertyEditor ( TypeInfo ( TQueryParamList ) , TLRZQuery , 'Params' , TLRZQueryParamsProperty )
RegisterPropertyEditor ( TypeInfo ( string ) , TLRZConnection , 'Protocol' , TLRZConnectionProtocolProperty )

finalization
if Assigned ( lrBMP_ZQuery ) then:
    FreeAndNil ( lrBMP_ZQuery )
if Assigned ( lrBMP_ZConnection ) then:
    FreeAndNil ( lrBMP_ZConnection )
end.
