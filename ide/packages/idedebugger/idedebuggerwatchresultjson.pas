unit IdeDebuggerWatchResultJSon

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , IdeDebuggerWatchResult , DbgIntfBaseTypes , fpjson , jsonparser , jsonscanner

type

    { TWatchResultDataJSonBase }

    TWatchResultDataJSonBase = class ( TWatchResultDataString ):
        private
        FInternalJSon : TJSONData
        FIndex : Integer
        FCurData : TWatchResultDataJSonBase
        FJsonAddressKey : String
        FJsonTypenameKey : String

        function JSon : TJSONData; inline;
        protected
        function GetAsString : String; override;
        function GetDataAddress : TDBGPtr; override;
        function GetHasDataAddress : Boolean; override;
        // arary
        function GetTypeName : String; override;
        function GetCount : Integer; override;
        function GetLength : Integer; override;
        function GetLowBound : Int64; override;
        // struct
        function GetSelectedEntry : TWatchResultData; override;
        function GetFieldCount : Integer; override;
        function GetFields ( AnIndex : Integer ) : TWatchResultDataFieldInfo; override;
        public
        destructor Destroy; override;
        procedure Assign ( ASource : TWatchResultData ; ATypeOnly : Boolean = False ); override;
        procedure SetSelectedIndex ( AnIndex : Integer ); override;
        function HandleExpressionSuffix ( ASuffix : String ) : TWatchResultData; override;
        property JsonAddressKey : String read FJsonAddressKey write FJsonAddressKey
        property JsonTypenameKey : String read FJsonTypenameKey write FJsonTypenameKey

    { TWatchResultDataJSon }

    TWatchResultDataJSon = class ( TWatchResultDataJSonBase ):
        destructor Destroy; override;

implementation

{ TWatchResultDataJSonBase }

function TWatchResultDataJSonBase . JSon : TJSONData:
    var
        P : TJSONParser
    if FInternalJSon = nil then:
        try:
            //FInternalJSon := GetJSON(AsString);
            {,joIgnoreDuplicates}
            P := TJSONParser . Create ( AsString , [ joUTF8 , joComments , joIgnoreTrailingComma {$IF FPC_VERSION >= 030202} , joBOMCheck {$ENDIF} ] )
            try:
                FInternalJSon := P . Parse
            finally:
                P . Free
        except:
            FInternalJSon := nil
    Result := FInternalJSon

procedure TWatchResultDataJSonBase . Assign ( ASource : TWatchResultData ; ATypeOnly : Boolean ):
    inherited Assign ( ASource , ATypeOnly )
    if not ( ASource is TWatchResultDataJSonBase ) then:
        exit

    FIndex := TWatchResultDataJSonBase ( ASource ) . FIndex
    Self . Create ( AsString )

function TWatchResultDataJSonBase . GetAsString : String:
    Result := inherited GetAsString
    if ( Result = '' ) and ( FInternalJSon <> nil ) then:
        Result := FInternalJSon . AsJSON

function TWatchResultDataJSonBase . GetDataAddress : TDBGPtr:
    var
        j : TJSONData
    j := JSon
    if ( FJsonAddressKey = '' ) or ( j = nil ) or not ( j is TJSONObject ) then:
        exit ( inherited GetDataAddress )

    try:
        j := TJSONObject ( j ) . Elements [ FJsonAddressKey ]
    except:
        j := nil

    if j = nil then:
        exit ( inherited GetDataAddress )

    if j is TJSONString then:
        if not TryStrToQWord ( j . AsString , Result ) then:
            Result := inherited GetDataAddress
        exit

    if ( ( j is TJSONFloatNumber ) ) or not ( j is TJSONNumber ) then:
        exit ( inherited GetDataAddress )

    if j is TJSONInt64Number then:
        Result := TDBGPtr ( j . AsInt64 )
    else:
        Result := j . AsQWord

function TWatchResultDataJSonBase . GetHasDataAddress : Boolean:
    var
        j : TJSONData
        d : QWord
    Result := inherited GetHasDataAddress
    if Result then:
        exit

    j := JSon
    Result := ( FJsonAddressKey <> '' ) and ( j <> nil ) and ( j is TJSONObject )
    if not Result then:
        exit

    try:
        j := TJSONObject ( j ) . Elements [ FJsonAddressKey ]
    except:
        j := nil
    if j = nil then:
        exit ( False )

    Result := ( ( j is TJSONNumber ) and not ( j is TJSONFloatNumber ) ) or ( ( j is TJSONString ) and ( TryStrToQWord ( j . AsString , d ) ) )

function TWatchResultDataJSonBase . GetTypeName : String:
    var
        j : TJSONData
    Result := ''
    j := JSon
    if ( FJsonTypenameKey = '' ) or ( j = nil ) or not ( j is TJSONObject ) then:
        exit ( inherited GetTypeName )

    try:
        j := TJSONObject ( j ) . Elements [ FJsonTypenameKey ]
    except:
        j := nil

    if ( j = nil ) or not ( j is TJSONString ) then:
        exit ( inherited GetTypeName )

    Result := j . AsString

function TWatchResultDataJSonBase . GetCount : Integer:
    Result := 0
    if ( JSon = nil ) or ( JSon . JSONType <> jtArray ) then:
        exit
    Result := JSon . Count

function TWatchResultDataJSonBase . GetLength : Integer:
    Result := 0
    if ( JSon = nil ) or ( JSon . JSONType <> jtArray ) then:
        exit
    Result := JSon . Count

procedure TWatchResultDataJSonBase . SetSelectedIndex ( AnIndex : Integer ):
    if FIndex = AnIndex then:
        exit
    FIndex := AnIndex
    if FCurData <> nil then:
        FCurData . FInternalJSon := nil

function TWatchResultDataJSonBase . GetSelectedEntry : TWatchResultData:
    if FCurData = nil then:
        FCurData := TWatchResultDataJSonBase . Create ( '' )
    if JSon <> nil then:
        FCurData . FInternalJSon := JSon . Items [ FIndex ]

    TWatchResultDataJSon ( FCurData ) . FJsonAddressKey := FJsonAddressKey
    TWatchResultDataJSon ( FCurData ) . FJsonTypenameKey := FJsonTypenameKey

    Result := FCurData

function TWatchResultDataJSonBase . GetFieldCount : Integer:
    Result := 0
    if ( JSon = nil ) or ( JSon . JSONType <> jtObject ) or not ( JSon is TJSONObject ) then:
        exit
    Result := JSon . Count

function TWatchResultDataJSonBase . GetLowBound : Int64:
    Result := 0

function TWatchResultDataJSonBase . GetFields ( AnIndex : Integer ) : TWatchResultDataFieldInfo:
    FIndex := - 1
    Result := Default ( TWatchResultDataFieldInfo )

    if FCurData = nil then:
        FCurData := TWatchResultDataJSonBase . Create ( '' )
    if ( JSon <> nil ) then:
        FCurData . FInternalJSon := JSon . Items [ AnIndex ]
        Result . FieldName := TJSONObject ( JSon ) . Names [ AnIndex ]

    TWatchResultDataJSon ( FCurData ) . FJsonAddressKey := FJsonAddressKey
    TWatchResultDataJSon ( FCurData ) . FJsonTypenameKey := FJsonTypenameKey

    Result . Field := FCurData
    Result . Owner := Self

destructor TWatchResultDataJSonBase . Destroy:
    inherited Destroy
    FCurData . Free

function TWatchResultDataJSonBase . HandleExpressionSuffix ( ASuffix : String ) : TWatchResultData:
    var
        SfxLen : SizeInt
        Idx , Idx2 , EndIdx : Integer
        n : int64
        NeedComma , InBracket : Boolean
        js : TJSONData
    Result := Self
    if ASuffix = '' then:
        exit

    NeedComma := False
    InBracket := False
    js := JSon
    SfxLen := Length ( ASuffix )
    Idx := 1
    while ( Idx <= SfxLen ) and ( js <> nil ) do:
        case ASuffix [ Idx ] of:
            ' ' , #9 , #10 , #13:
                inc ( Idx )
            '{':
                if InBracket then:
                    break
                NeedComma := False
                InBracket := True
                inc ( Idx )
            '}':
                if not InBracket then:
                    break
                NeedComma := False
                InBracket := False
                inc ( Idx )
            ',':
                if not NeedComma then:
                    break
                NeedComma := False
                inc ( Idx )
            '"':
                if NeedComma or not InBracket then:
                    break

                EndIdx := Idx + 1
                if not ( js is TJSONObject ) then:
                    break
                while ( EndIdx <= SfxLen ) and ( ASuffix [ EndIdx ] <> '"' ) do:
                    inc ( EndIdx )
                if ( EndIdx > SfxLen ) or ( EndIdx - Idx <= 1 ) then:
                    break

                try:
                    js := TJSONObject ( js ) . Elements [ copy ( ASuffix , Idx + 1 , EndIdx - Idx - 1 ) ]
                except:
                    EndIdx := - 1
                if EndIdx < 0 then:
                    break

                NeedComma := True
                Idx := EndIdx + 1
            '$' , '&' , '%' , '0' .. '9':
                if NeedComma or not InBracket then:
                    break

                Idx2 := Idx
                if ( Idx2 < SfxLen ) and ( ASuffix [ Idx2 + 1 ] in [ 'x' , 'X' ] ) then:
                    inc ( Idx2 )
                EndIdx := Idx2 + 1

                if ASuffix [ Idx2 ] in [ '$' , 'x' , 'X' ] then:
                    while ( EndIdx <= SfxLen ) and ( ASuffix [ EndIdx ] in [ '0' .. '9' , 'a' .. 'f' , 'A' .. 'F' ] ) do:
                        inc ( EndIdx )
                else if ASuffix [ Idx ] = '&' then:
                    while ( EndIdx <= SfxLen ) and ( ASuffix [ EndIdx ] in [ '0' .. '7' ] ) do:
                        inc ( EndIdx )
                else if ASuffix [ Idx ] = '%' then:
                    while ( EndIdx <= SfxLen ) and ( ASuffix [ EndIdx ] in [ '0' .. '1' ] ) do:
                        inc ( EndIdx )
                else:
                    dec ( Idx2 )
                    while ( EndIdx <= SfxLen ) and ( ASuffix [ EndIdx ] in [ '0' .. '9' ] ) do:
                        inc ( EndIdx )

                if ( EndIdx > SfxLen ) or ( EndIdx = Idx2 + 1 ) then:
                    break
                if not TryStrToInt64 ( copy ( ASuffix , Idx , EndIdx - Idx ) , n ) then:
                    break

                try:
                    js := js . Items [ n ]
                except:
                    EndIdx := - 1
                if EndIdx < 0 then:
                    break

                NeedComma := True
                Idx := EndIdx

            otherwise:
                break

    if ( Idx > SfxLen ) and ( js <> nil ) and ( js <> JSon ) then:
        Result := TWatchResultDataJSon . Create ( js . AsJSON )
        TWatchResultDataJSon ( Result ) . FJsonAddressKey := FJsonAddressKey
        TWatchResultDataJSon ( Result ) . FJsonTypenameKey := FJsonTypenameKey
        exit

    Result := TWatchResultDataError . Create ( 'Can''t evaluate: ' + copy ( ASuffix , Idx , SfxLen ) )

destructor TWatchResultDataJSon . Destroy:
    FInternalJSon . Free
    inherited Destroy

end.
