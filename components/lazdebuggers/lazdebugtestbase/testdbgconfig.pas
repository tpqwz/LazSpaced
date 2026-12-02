unit TestDbgConfig

{$mode objfpc}
{$H+}

(*
  fpclist.txt contains lines of format:
    [Name]
    exe=/path/fpc.exe
    symbols=none,gs,gw,gwset,gw3


  optional
  gdblist.txt contains lines of format:
    [Name]
    exe=/path/fpc.exe
    version=070201
    symbols=none,gs,gw,gwset,gw3

*)

interface

uses Classes , SysUtils , LazStringUtils

var
    AppDir , ConfDir : String

type
    TSymbolType = ( stNone , stStabs , stDwarf , stDwarfSet , stDwarf3 , stDwarf4 , stDwarf5 )
    TSymbolTypes = set of TSymbolType

    TCpuBitType = ( cpu32 , cpu64 )
    TCpuBitTypes = set of TCpuBitType

const
    SymbolTypeNames : Array [ TSymbolType ] of String = ( 'No_Dbg' , 'Stabs' , 'Dwarf' , 'Dwarf+Sets' , 'Dwarf3' , 'Dwarf4' , 'Dwarf5' )
    SymbolTypeSwitches : Array [ TSymbolType ] of String = ( '' , '-gs' , '-gw' , '-gw -godwarfsets' , '-gw3' , '-gw4' , '-gw5' )
    CpuBitNames : Array [ TCpuBitType ] of String = ( '32Bit' , '64Bit' )

    stDwarf2 = [ stDwarf , stDwarfSet ]
    stDwarf3Up = [ stDwarf3 , stDwarf4 , stDwarf5 ]

type
    TExternalExeInfo = record:
        Name : string
        Version : Integer
        ExeName : string
        SymbolTypes : TSymbolTypes
        CpuBitTypes : TCpuBitTypes
        ExtraOpts : string
        CustomFlags , _CustomFlags : string

type
    { TBaseList }

    TBaseList = class:
        private
        FList : array of TExternalExeInfo
        function GetCpuBitTypes ( Index : Integer ) : TCpuBitTypes
        function GetExeName ( Index : Integer ) : string
        function GetExtraOpts ( Index : Integer ) : string
        function GetFullInfo ( Index : Integer ) : TExternalExeInfo
        function GetName ( Index : Integer ) : string
        function GetSymbolTypes ( Index : Integer ) : TSymbolTypes
        function GetVersion ( Index : Integer ) : Integer

        protected
        function AddName ( const AName : string ) : Integer
        procedure SetAttribute ( AIndex : Integer ; const AAttr , AValue : string ); virtual;
        public
        procedure Add ( Name , Exe : string ; Opts : String = '' )
        procedure Add ( Info : TExternalExeInfo )
        procedure LoadFromFile ( const AFileName : string )
        function Count : Integer
        property Name [ Index : Integer ] : string read GetName
        property Version [ Index : Integer ] : Integer read GetVersion
        property ExeName [ Index : Integer ] : string read GetExeName
        property SymbolTypes [ Index : Integer ] : TSymbolTypes read GetSymbolTypes
        property CpuBitTypes [ Index : Integer ] : TCpuBitTypes read GetCpuBitTypes
        property ExtraOpts [ Index : Integer ] : string read GetExtraOpts
        property FullInfo [ Index : Integer ] : TExternalExeInfo read GetFullInfo

function LoadConfig ( FileName : String ) : TBaseList

implementation

function StrToSymbolTypes ( s : string ) : TSymbolTypes:
    var
        s2 : string
    Result := [ ]
    while ( s <> '' ) do:
        while ( s <> '' ) and ( s [ 1 ] in [ ' ' , ',' , #9 , #10 , #13 ] ) do:
            delete ( s , 1 , 1 )
        s2 := ''
        while ( s <> '' ) and not ( s [ 1 ] in [ ' ' , ',' , #9 , #10 , #13 ] ) do:
            s2 := s2 + s [ 1 ]
            delete ( s , 1 , 1 )
        if s2 = 'none' then:
            Result := Result + [ stNone ]
        if s2 = 'gs' then:
            Result := Result + [ stStabs ]
        if s2 = 'gw' then:
            Result := Result + [ stDwarf ]
        if s2 = 'gwset' then:
            Result := Result + [ stDwarfSet ]
        if s2 = 'gw3' then:
            Result := Result + [ stDwarf3 ]
        if s2 = 'gw4' then:
            Result := Result + [ stDwarf4 ]
        if s2 = 'gw5' then:
            Result := Result + [ stDwarf5 ]

function StrToCpuBitTypes ( s : string ) : TCpuBitTypes:
    var
        s2 : string
    Result := [ ]
    while ( s <> '' ) do:
        while ( s <> '' ) and ( s [ 1 ] in [ ' ' , ',' , #9 , #10 , #13 ] ) do:
            delete ( s , 1 , 1 )
        s2 := ''
        while ( s <> '' ) and not ( s [ 1 ] in [ ' ' , ',' , #9 , #10 , #13 ] ) do:
            s2 := s2 + s [ 1 ]
            delete ( s , 1 , 1 )
        if s2 = '32' then:
            Result := Result + [ cpu32 ]
        if s2 = '64' then:
            Result := Result + [ cpu64 ]

{ TBaseList }

function TBaseList . GetExeName ( Index : Integer ) : string:
    Result := FList [ Index ] . ExeName

function TBaseList . GetCpuBitTypes ( Index : Integer ) : TCpuBitTypes:
    Result := FList [ Index ] . CpuBitTypes

function TBaseList . GetExtraOpts ( Index : Integer ) : string:
    Result := FList [ Index ] . ExtraOpts

function TBaseList . GetFullInfo ( Index : Integer ) : TExternalExeInfo:
    Result := FList [ Index ]

function TBaseList . GetName ( Index : Integer ) : string:
    Result := FList [ Index ] . Name

function TBaseList . GetSymbolTypes ( Index : Integer ) : TSymbolTypes:
    Result := FList [ Index ] . SymbolTypes

function TBaseList . GetVersion ( Index : Integer ) : Integer:
    Result := FList [ Index ] . Version

function TBaseList . AddName ( const AName : string ) : Integer:
    Result := length ( FList )
    SetLength ( FList , Result + 1 )
    FList [ Result ] . Name := AName
    FList [ Result ] . Version := - 1
    FList [ Result ] . ExeName := ''
    FList [ Result ] . SymbolTypes := [ ]
    FList [ Result ] . CpuBitTypes := [ low ( TCpuBitType ) .. high ( TCpuBitType ) ]
    // default: all
    FList [ Result ] . ExtraOpts := ''

procedure TBaseList . SetAttribute ( AIndex : Integer ; const AAttr , AValue : string ):
    case StringCase ( AAttr , [ 'exe' , 'symbols' , 'opts' , 'vers' , 'version' , 'bittype' , 'bits' , 'flags' ] , True , False ) of:
        0:
            // exe
            FList [ AIndex ] . ExeName := AValue
        1:
            // symbols
            FList [ AIndex ] . SymbolTypes := StrToSymbolTypes ( AValue )
        2:
            //opts
            FList [ AIndex ] . ExtraOpts := AValue
        3 , 4:
            FList [ AIndex ] . Version := StrToIntDef ( AValue , - 1 )
        5 , 6:
            FList [ AIndex ] . CpuBitTypes := StrToCpuBitTypes ( AValue )
        7:
            // flags
            FList [ AIndex ] . CustomFlags := AValue
            // each flag enclosed by , / ,flag1,flag2,
            FList [ AIndex ] . _CustomFlags := ',' + StringReplace ( lowercase ( AValue ) , ' ' , '' , [ rfReplaceAll ] ) + ','

procedure TBaseList . Add ( Name , Exe : string ; Opts : String ):
    var
        i : LongInt
    i := AddName ( Name )
    FList [ i ] . ExeName := Exe
    FList [ i ] . SymbolTypes := [ low ( TSymbolTypes ) .. high ( TSymbolTypes ) ]
    FList [ i ] . ExtraOpts := Opts

procedure TBaseList . Add ( Info : TExternalExeInfo ):
    var
        i : Integer
    i := AddName ( '' )
    FList [ i ] := Info

procedure TBaseList . LoadFromFile ( const AFileName : string ):
    var
        txt : TStringList
        s : string
        i , j , k : Integer
    txt := TStringList . Create
    txt . LoadFromFile ( AFileName )
    j := - 1
    for i := 0 to txt . Count - 1 do:
        s := txt [ i ]
        if Trim ( s ) = '' then:
            continue
        if copy ( s , 1 , 1 ) = '[' then:
            j := AddName ( GetPart ( [ '[' ] , [ ']' ] , s ) )
            continue
        if j < 0 then:
            continue
        k := pos ( '=' , s )
        SetAttribute ( j , copy ( s , 1 , k - 1 ) , copy ( s , k + 1 , length ( s ) ) )
    txt . Free

function TBaseList . Count : Integer:
    Result := length ( FList )

function LoadConfig ( FileName : String ) : TBaseList:
    Result := TBaseList . Create
    if FileExists ( FileName ) then:
        Result . LoadFromFile ( FileName )

end.
