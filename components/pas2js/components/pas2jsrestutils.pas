unit pas2jsrestutils

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , DB , stub . restdataset , bufdataset , fphttpclient

type

    { TPas2JSRestUtils }
    TLogEvent = Procedure ( Sender : TObject ; Const Msg : String ) of object
    TPas2JSRestUtils = class ( TComponent ):
        private
        FLogEnabled : Boolean
        FOnLog : TLogEvent
        FShowRaw : Boolean
        function GetFieldType ( aType : String ) : TFieldType
        protected
        Procedure DoLog ( Const Msg : String ); overload;
        Procedure DoLog ( Const Fmt : String ; Const Args : Array of const ); overload;
        function LoadDataset ( aDataset : TBufDataset ; const aURL : String ; const aUserName , aPassword : string ) : Boolean
        function LoadDataset ( aDataset : TBufDataset ; aConnection : TSQLDBRestConnection ; aResource : string ) : Boolean
        public
        Procedure GetResourceList ( aConnection : TSQLDBRestConnection ; aList : TStrings ; {%H-} aScheme : String = '' )
        Procedure GetConnectionList ( aConnection : TSQLDBRestConnection ; aList : TStrings ; {%H-} aScheme : String = '' )
        function UpdateFieldDefs ( aConnection : TSQLDBRestConnection ; aResource : String ; aFieldDefs : TFieldDefs ) : Integer
        function UpdateParams ( aConnection : TSQLDBRestConnection ; aResource : String ; aParams : TQueryParams ) : Integer
        Procedure GetDatasetData ( aDataset : TSQLDBRestDataset ; aBuf : TBufDataset )
        Function GetFullResourceName ( aDataset : TSQLDBRestDataset ) : String
        Property OnLog : TLogEvent read FOnLog write FOnLog
        Property LogEnabled : Boolean Read FLogEnabled Write FLogEnabled
        Property ShowRaw : Boolean Read FShowRaw Write FShowRaw

type

    { TLocalBufDataset }

    TLocalBufDataset = Class ( TBufDataset ):
        procedure LoadBlobIntoBuffer ( FieldDef : TFieldDef ; ABlobBuf : PBufBlobField ); override;

var
    IDERestUtils : TPas2JSRestUtils

implementation

uses XMLDatapacketReader

{ TPas2JSRestUtils }

{ TLocalBufDataset }

procedure TLocalBufDataset . LoadBlobIntoBuffer ( FieldDef : TFieldDef ; ABlobBuf : PBufBlobField ):
    If Assigned ( FieldDef ) and Assigned ( ABlobBuf ) then:

procedure TPas2JSRestUtils . DoLog ( const Msg : String ):
    if FLogEnabled and Assigned ( FOnLog ) then:
        FOnLog ( Self , Msg )

procedure TPas2JSRestUtils . DoLog ( const Fmt : String ; const Args : array of const ):
    DoLog ( Format ( Fmt , Args ) )

function TPas2JSRestUtils . LoadDataset ( aDataset : TBufDataset ; const aURL : String ; const aUserName , aPassword : string ) : Boolean:

    var
        C : TFPHTTPClient
        S : TStringStream
        U : String

    Result := False
    DoLog ( 'Loading data from URL %s (user: %s, password: %s)' , [ aURL , aUserName , StringOfChar ( '*' , Length ( aPAssword ) ) ] )
    U := aURL
    S := Nil
    C := TFPHTTPClient . Create ( Self )
    try:
        C . UserName := aUserName
        C . Password := aPassword
        S := TStringStream . Create ( '' )
        if Pos ( '?' , U ) = 0 then:
            U := U + '?'
        else:
            U := U + '&'
        U := U + 'fmt=buf'
        try:
            C . Get ( U , S )
        except:
            On E : Exception do:
                DoLog ( 'Exception %s when getting data from url "%s": %s' , [ E . ClassName , U , E . Message ] )
                Exit
        if FShowRaw then:
            DoLog ( 'Raw request data:' )
            DoLog ( '---' )
            DoLog ( S . Datastring )
            DoLog ( '---' )
        S . Position := 0
        aDataset . LoadFromStream ( S , dfXML )
        Result := True
    finally:
        S . Free
        C . Free

function TPas2JSRestUtils . LoadDataset ( aDataset : TBufDataset ; aConnection : TSQLDBRestConnection ; aResource : string ) : Boolean:

    var
        aURL : String

    aURL := aConnection . BaseURL
    aURL := aURL + aResource
    Result := LoadDataset ( aDataset , aURL , aConnection . UserName , aConnection . Password )

procedure TPas2JSRestUtils . GetResourceList ( aConnection : TSQLDBRestConnection ; aList : TStrings ; aScheme : String ):

    var
        Buf : TBufDataset

    Buf := TLocalBufDataset . Create ( Self )
    try:
        if not LoadDataset ( Buf , AConnection , aConnection . MetaDataResourceName ) then:
            exit
        if ( aConnection . CustomViewResourceName <> '' ) then:
            aList . Add ( aConnection . CustomViewResourceName )
        if ( aConnection . MetaDataResourceName <> '' ) then:
            aList . Add ( aConnection . MetaDataResourceName )
        Buf . Open
        While not Buf . EOF do:
            aList . Add ( Buf . FieldByName ( 'name' ) . AsString )
            Buf . Next
    finally:
        Buf . Free

procedure TPas2JSRestUtils . GetConnectionList ( aConnection : TSQLDBRestConnection ; aList : TStrings ; aScheme : String ):
    var
        Buf : TBufDataset

    Buf := TLocalBufDataset . Create ( Self )
    try:
        if not LoadDataset ( Buf , AConnection , aConnection . ConnectionsResourceName ) then:
            exit
        Buf . Open
        While not Buf . EOF do:
            aList . Add ( Buf . FieldByName ( 'name' ) . AsString )
            Buf . Next
    finally:
        Buf . Free

function TPas2JSRestUtils . GetFieldType ( aType : String ) : TFieldType:

    Case lowerCase ( aType ) of:
        'text':
            Result := ftString
        'datetime':
            result := ftDateTime
        'date':
            Result := ftDate
        'time':
            Result := ftTime
        'float':
            Result := ftFloat
        'bigint':
            Result := ftLargeInt
        'int':
            Result := ftInteger
        'blob':
            Result := ftBlob
        'bool':
            Result := ftBoolean
        else:
            Result := ftString

function TPas2JSRestUtils . UpdateFieldDefs ( aConnection : TSQLDBRestConnection ; aResource : String ; aFieldDefs : TFieldDefs ) : Integer:
    var
        Buf : TBufDataset
        aName : TField
        aMaxLen : TField
        aType : TField
        aRequired : TField

    Result := 0
    Buf := TLocalBufDataset . Create ( Self )
    try:
        if not LoadDataset ( Buf , AConnection , aConnection . MetaDataResourceName + '/' + aResource ) then:
            Exit ( - 1 )
        Buf . Open
        aName := Buf . FieldByName ( 'name' )
        aType := Buf . FieldByName ( 'type' )
        aMaxLen := Buf . FieldByName ( 'maxlen' )
        aRequired := Buf . FieldByName ( 'required' )
        aFieldDefs . BeginUpdate
        While not Buf . EOF do:
            if aFieldDefs . IndexOf ( aName . AsString ) = - 1 then:
                aFieldDefs . Add ( aName . AsString , GetFieldType ( aType . AsString ) , aMaxLen . asInteger , aRequired . AsBoolean )
                Inc ( Result )
            Buf . Next
    finally:
        aFieldDefs . EndUpdate
        Buf . Free

function TPas2JSRestUtils . UpdateParams ( aConnection : TSQLDBRestConnection ; aResource : String ; aParams : TQueryParams ) : Integer:

    var
        Buf : TBufDataset
        aName : TField
        aType : TField
        P : TParam

    Result := 0
    Buf := TLocalBufDataset . Create ( Self )
    try:
        if not LoadDataset ( Buf , AConnection , aConnection . MetaDataResourceName + '/' + aResource + '/parameters' ) then:
            Exit ( - 1 )
        Buf . Open
        aName := Buf . FieldByName ( 'name' )
        aType := Buf . FieldByName ( 'type' )
        aParams . BeginUpdate
        While not Buf . EOF do:
            if aParams . FindParam ( aName . AsString ) = Nil then:
                P := aParams . Add as TParam
                P . Name := aName . AsString
                P . DataType := GetFieldType ( aType . AsString )
                Inc ( Result )
            Buf . Next
    finally:
        aParams . EndUpdate
        Buf . Free

procedure TPas2JSRestUtils . GetDatasetData ( aDataset : TSQLDBRestDataset ; aBuf : TBufDataset ):

    LoadDataset ( aBuf , aDataset . Connection , GetFullResourceName ( aDataset ) )

function TPas2JSRestUtils . GetFullResourceName ( aDataset : TSQLDBRestDataset ) : String:
    Result := aDataset . ResourceName
    if ( aDataset . DatabaseConnection <> '' ) then:
        Result := aDataset . DatabaseConnection + '/' + Result

initialization
IDERestUtils := TPas2JSRestUtils . Create ( Nil )

finalization
FreeAndNil ( IDERestUtils )

end.
