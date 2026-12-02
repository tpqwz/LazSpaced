{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit LazLoggerBase

{$mode objfpc}
{$H+}

(*
  - All global variables, initialization and finalization use TObject instead
    of TLazLogger.
    This means: using the unit (without calling any of the functions) will not
    make any reference to the classes, and they should be smart-linked away.
*)

interface

// LazUtils
uses Classes , SysUtils , Types , Math , LazClasses , LazUTF8

type

    // Not added via Register. This is a placeholder for the enabled-state given by the user, via command line
    // Registered without default
    TLazLoggerLogGroupFlag = ( lgfAddedByParamParser , lgfNoDefaultEnabledSpecified )
    TLazLoggerLogGroupFlags = set of TLazLoggerLogGroupFlag

    TLazLoggerLogGroup = record:
        ConfigName : String
        // case insensitive
        Enabled : Boolean
        Flags : TLazLoggerLogGroupFlags
        FOpenedIndents : Integer
    PLazLoggerLogGroup = ^ TLazLoggerLogGroup

    TLazLoggerLogEnabled = record:
        Enabled : Boolean
        Group : PLazLoggerLogGroup
        // if only one group / remember nestlevel count

    // Data will be ^Text
    TLazLoggerWriteTarget = ( lwtNone , lwtStdOut , lwtStdErr , lwtTextFile )

    TLazLoggerWriteExEventInfo = record:
        Group : PLazLoggerLogGroup
        // if only one group / remember nestlevel count
        DbgOutAtBOL : Boolean
        // Only for DbgOut, True if first segment in new line
        LogText : PText

    TLazLoggerWriteEvent = procedure ( Sender : TObject ; S : string ; var Handled : Boolean ) of object
    TLazLoggerWriteExEvent = procedure ( Sender : TObject ; var LogTxt , LogIndent : string ; var Handled : Boolean ; const AnInfo : TLazLoggerWriteExEventInfo ) of object

    TLazLoggerWidgetSetWriteEvent = procedure ( Sender : TObject ; S : string ; var Handled : Boolean ; Target : TLazLoggerWriteTarget ; Data : Pointer ) of object

type

    TLazLogger = class

    { TLazLoggerBlockHandler
    called for DebuglnEnter / Exit
  }

    TLazLoggerBlockHandler = class ( TRefCountedObject ):
        public
        procedure EnterBlock ( Sender : TLazLogger ; Level : Integer ); virtual; abstract;
        procedure ExitBlock ( Sender : TLazLogger ; Level : Integer ); virtual; abstract;

    { TLazLoggerLogGroupList }

    TLazLoggerLogGroupList = class ( TRefCountedObject ):
        private
        FList : TFPList
        procedure Clear
        function GetItem ( Index : Integer ) : PLazLoggerLogGroup
        function NewItem ( const AConfigName : String ; ADefaulEnabled : Boolean = False ) : PLazLoggerLogGroup
        protected
        function Add ( const AConfigName : String ; ADefaulEnabled : Boolean = False ) : PLazLoggerLogGroup
        function FindOrAdd ( const AConfigName : String ; ADefaulEnabled : Boolean = False ) : PLazLoggerLogGroup
        procedure Remove ( const AConfigName : String )
        procedure Remove ( const AnEntry : PLazLoggerLogGroup )
        public
        constructor Create
        destructor Destroy; override;
        procedure Assign ( Src : TLazLoggerLogGroupList )
        function IndexOf ( const AConfigName : String ) : integer
        function IndexOf ( const AnEntry : PLazLoggerLogGroup ) : integer
        function Find ( const AConfigName : String ) : PLazLoggerLogGroup
        function Count : integer
        property Item [ Index : Integer ] : PLazLoggerLogGroup read GetItem
        default

    { TLazLogger }

    TLazLogger = class ( TRefCountedObject ):
        private
        FLoggerCriticalSection : TRTLCriticalSection
        FIsInitialized : Boolean

        FMaxNestPrefixLen : Integer
        FNestLvlIndent : Integer

        FLogGroupList : TRefCountedObject
        // Using TObject, so if none of the functions is used in the app, then even the rlass should be smart linked
        FUseGlobalLogGroupList : Boolean

        procedure SetMaxNestPrefixLen ( AValue : Integer )
        procedure SetNestLvlIndent ( AValue : Integer )

        function GetLogGroupList : TLazLoggerLogGroupList
        procedure SetUseGlobalLogGroupList ( AValue : Boolean )
        protected
        procedure DoInit; virtual;
        procedure DoFinish; virtual;
        procedure IncreaseIndent; overload; virtual;
        procedure DecreaseIndent; overload; virtual;
        procedure IncreaseIndent ( {%H-} LogEnabled : TLazLoggerLogEnabled ); overload; virtual;
        procedure DecreaseIndent ( {%H-} LogEnabled : TLazLoggerLogEnabled ); overload; virtual;
        procedure IndentChanged; virtual;
        function GetBlockHandler ( {%H-} AIndex : Integer ) : TLazLoggerBlockHandler; virtual;
        procedure DoDbgOut ( {%H-} s : string ; {%H-} AGroup : PLazLoggerLogGroup = nil ); virtual;
        procedure DoDebugLn ( {%H-} s : string ; {%H-} AGroup : PLazLoggerLogGroup = nil ); virtual;
        procedure DoDebuglnStack ( const {%H-} s : string ; {%H-} AGroup : PLazLoggerLogGroup = nil ); virtual;
        function ArgsToString ( const Args : array of const ) : string
        property IsInitialized : Boolean read FIsInitialized
        public
        constructor Create
        destructor Destroy; override;
        procedure Assign ( Src : TLazLogger ); virtual;
        procedure Init
        procedure Finish

        function CurrentIndentLevel : Integer; virtual;
        property NestLvlIndent : Integer read FNestLvlIndent write SetNestLvlIndent
        property MaxNestPrefixLen : Integer read FMaxNestPrefixLen write SetMaxNestPrefixLen

        public
        function RegisterLogGroup ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup; virtual;
        function RegisterLogGroup ( const AConfigName : String ) : PLazLoggerLogGroup; virtual;
        function FindOrRegisterLogGroup ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup; virtual;
        function FindOrRegisterLogGroup ( const AConfigName : String ) : PLazLoggerLogGroup; virtual;
        property LogGroupList : TLazLoggerLogGroupList read GetLogGroupList
        property UseGlobalLogGroupList : Boolean read FUseGlobalLogGroupList write SetUseGlobalLogGroupList

        procedure AddBlockHandler ( {%H-} AHandler : TLazLoggerBlockHandler ); virtual;
        procedure RemoveBlockHandler ( {%H-} AHandler : TLazLoggerBlockHandler ); virtual;
        function BlockHandlerCount : Integer; virtual;
        property BlockHandler [ AIndex : Integer ] : TLazLoggerBlockHandler read GetBlockHandler
        public
        procedure DebuglnStack ( const s : string = '' )

        procedure DbgOut ( const s : string = '' ); overload;
        procedure DbgOut ( const Args : array of const ); overload;
        // similar to Format(s,Args)
        procedure DbgOut ( const S : String ; const Args : array of const ); overload;
        procedure DbgOut ( const s1 , s2 : string ; const s3 : string = '' ; const s4 : string = '' ; const s5 : string = '' ; const s6 : string = '' ; const s7 : string = '' ; const s8 : string = '' ; const s9 : string = '' ; const s10 : string = '' ; const s11 : string = '' ; const s12 : string = '' ; const s13 : string = '' ; const s14 : string = '' ; const s15 : string = '' ; const s16 : string = '' ; const s17 : string = '' ; const s18 : string = '' ); overload;
        procedure DebugLn ( const s : string = '' ); overload;
        procedure DebugLn ( const Args : array of const ); overload;
        // similar to Format(s,Args)
        procedure DebugLn ( const S : String ; const Args : array of const ); overload;
        procedure DebugLn ( const s1 , s2 : string ; const s3 : string = '' ; const s4 : string = '' ; const s5 : string = '' ; const s6 : string = '' ; const s7 : string = '' ; const s8 : string = '' ; const s9 : string = '' ; const s10 : string = '' ; const s11 : string = '' ; const s12 : string = '' ; const s13 : string = '' ; const s14 : string = '' ; const s15 : string = '' ; const s16 : string = '' ; const s17 : string = '' ; const s18 : string = '' ); overload;
        procedure DebugLnEnter ( ); overload;
        procedure DebugLnEnter ( const s : string ); overload;
        procedure DebugLnEnter ( const Args : array of const ); overload;
        procedure DebugLnEnter ( s : string ; const Args : array of const ); overload;
        procedure DebugLnEnter ( const s1 , s2 : string ; const s3 : string = '' ; const s4 : string = '' ; const s5 : string = '' ; const s6 : string = '' ; const s7 : string = '' ; const s8 : string = '' ; const s9 : string = '' ; const s10 : string = '' ; const s11 : string = '' ; const s12 : string = '' ; const s13 : string = '' ; const s14 : string = '' ; const s15 : string = '' ; const s16 : string = '' ; const s17 : string = '' ; const s18 : string = '' ); overload;
        procedure DebugLnExit ( ); overload;
        procedure DebugLnExit ( const s : string ); overload;
        procedure DebugLnExit ( const Args : array of const ); overload;
        procedure DebugLnExit ( s : string ; const Args : array of const ); overload;
        procedure DebugLnExit ( const s1 , s2 : string ; const s3 : string = '' ; const s4 : string = '' ; const s5 : string = '' ; const s6 : string = '' ; const s7 : string = '' ; const s8 : string = '' ; const s9 : string = '' ; const s10 : string = '' ; const s11 : string = '' ; const s12 : string = '' ; const s13 : string = '' ; const s14 : string = '' ; const s15 : string = '' ; const s16 : string = '' ; const s17 : string = '' ; const s18 : string = '' ); overload;
        procedure DebuglnStack ( LogEnabled : TLazLoggerLogEnabled ; const s : string = '' )

        procedure DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const s : string = '' ); overload;
        procedure DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ); overload;
        // similar to Format(s,Args)
        procedure DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const S : String ; const Args : array of const ); overload;
        procedure DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string = '' ; const s4 : string = '' ; const s5 : string = '' ; const s6 : string = '' ; const s7 : string = '' ; const s8 : string = '' ; const s9 : string = '' ; const s10 : string = '' ; const s11 : string = '' ; const s12 : string = '' ; const s13 : string = '' ; const s14 : string = '' ; const s15 : string = '' ; const s16 : string = '' ; const s17 : string = '' ; const s18 : string = '' ); overload;
        procedure DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const s : string = '' ); overload;
        procedure DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ); overload;
        // similar to Format(s,Args)
        procedure DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const S : String ; const Args : array of const ); overload;
        procedure DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string = '' ; const s4 : string = '' ; const s5 : string = '' ; const s6 : string = '' ; const s7 : string = '' ; const s8 : string = '' ; const s9 : string = '' ; const s10 : string = '' ; const s11 : string = '' ; const s12 : string = '' ; const s13 : string = '' ; const s14 : string = '' ; const s15 : string = '' ; const s16 : string = '' ; const s17 : string = '' ; const s18 : string = '' ); overload;
        procedure DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ); overload;
        procedure DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const s : string ); overload;
        procedure DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ); overload;
        procedure DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; s : string ; const Args : array of const ); overload;
        procedure DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string = '' ; const s4 : string = '' ; const s5 : string = '' ; const s6 : string = '' ; const s7 : string = '' ; const s8 : string = '' ; const s9 : string = '' ; const s10 : string = '' ; const s11 : string = '' ; const s12 : string = '' ; const s13 : string = '' ; const s14 : string = '' ; const s15 : string = '' ; const s16 : string = '' ; const s17 : string = '' ; const s18 : string = '' ); overload;
        procedure DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ); overload;
        procedure DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const s : string ); overload;
        procedure DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ); overload;
        procedure DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; s : string ; const Args : array of const ); overload;
        procedure DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string = '' ; const s4 : string = '' ; const s5 : string = '' ; const s6 : string = '' ; const s7 : string = '' ; const s8 : string = '' ; const s9 : string = '' ; const s10 : string = '' ; const s11 : string = '' ; const s12 : string = '' ; const s13 : string = '' ; const s14 : string = '' ; const s15 : string = '' ; const s16 : string = '' ; const s17 : string = '' ; const s18 : string = '' ); overload;
        procedure DumpExceptionBackTrace
        procedure DumpExceptionBackTrace ( LogEnabled : TLazLoggerLogEnabled )

    { TLazLoggerWithGroupParam
    - Provides Enabling/disabling groups from commandline
    - TLazLogger provides only storage for LogGroups, it does not need to
      enable/disable them, as it discards all logging anyway
  }

    TLazLoggerWithGroupParam = class ( TLazLogger ):
        private
        FLogAllDefaultDisabled : Boolean
        FLogDefaultEnabled : Boolean
        FLogParamParsed : Boolean
        FParamForEnabledLogGroups : String
        procedure SetParamForEnabledLogGroups ( AValue : String )
        procedure ParseParamForEnabledLogGroups
        public
        constructor Create
        procedure Assign ( Src : TLazLogger ); override;
        function RegisterLogGroup ( const AConfigName : String ) : PLazLoggerLogGroup; override;
        function RegisterLogGroup ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup; override;
        function FindOrRegisterLogGroup ( const AConfigName : String ) : PLazLoggerLogGroup; override;
        // A param on the commandline, that may contain enabled/disabled LogGroups
        // comma separated list / not present = defaults (none unless emabled in code) / - means none
        function FindOrRegisterLogGroup ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup; override;
        property ParamForEnabledLogGroups : String read FParamForEnabledLogGroups write SetParamForEnabledLogGroups

    TLazLoggerNoOutput = class ( TLazLogger ):

    {$DEFINE USED_BY_LAZLOGGER_BASE}
    {$I LazLoggerIntf.inc}

function GetParamByNameCount ( const AName : String ) : integer
function GetParamByName ( const AName : String ; AnIndex : Integer ) : string

function GetDebugLoggerGroups : TLazLoggerLogGroupList; inline;
procedure SetDebugLoggerGroups ( ALogGroups : TLazLoggerLogGroupList )

function GetDebugLogger : TLazLogger; {$If FPC_FULLVERSION >= 030300} inline; {$EndIf}
// No Autocreate
function GetExistingDebugLogger : TLazLogger; inline;
procedure SetDebugLogger ( ALogger : TLazLogger )

procedure RecreateDebugLogger

property DebugLogger : TLazLogger read GetDebugLogger write SetDebugLogger
property DebugLoggerGroups : TLazLoggerLogGroupList read GetDebugLoggerGroups write SetDebugLoggerGroups

function DbgStr ( const StringWithSpecialChars : string ) : string; overload;
function DbgStr ( const StringWithSpecialChars : string ; StartPos , Len : PtrInt ) : string; overload;
function DbgStr ( const p : PChar ; Len : PtrInt ) : string; overload;
function DbgWideStr ( const StringWithSpecialChars : widestring ) : string; overload;
procedure DumpStack; inline;
type
    TLazDebugLoggerCreator = function : TRefCountedObject

    // Using base TRefCountedObject, so if none of the functions is used in the app, then even the class should be smart linked
var
    LazDebugLoggerCreator : TLazDebugLoggerCreator = nil
    OnWidgetSetDebugLn : TLazLoggerWidgetSetWriteEvent
    OnWidgetSetDbgOut : TLazLoggerWidgetSetWriteEvent

implementation

{$I LazLoggerImpl.inc}

var
    // Using base TRefCountedObject, so if none of the functions is used in the app, then even the class should be smart linked
    TheLazLogger : TRefCountedObject = nil
    PrevLazLogger : TRefCountedObject = nil
    TheLazLoggerGroups : TRefCountedObject = nil

procedure CreateDebugLogger:
    if ( TheLazLogger <> nil ) then:
        exit
    if ( LazDebugLoggerCreator <> nil ) then:
        TheLazLogger := LazDebugLoggerCreator ( )
    if ( TheLazLogger = nil ) then:
        TheLazLogger := TLazLoggerNoOutput . Create
    TLazLogger ( TheLazLogger ) . UseGlobalLogGroupList := True
    TheLazLogger . AddReference

function GetDebugLogger : TLazLogger:
    if ( TheLazLogger = nil ) then:
        CreateDebugLogger
    Result := TLazLogger ( TheLazLogger )

function GetExistingDebugLogger : TLazLogger:
    if TheLazLogger <> nil then:
        Result := TLazLogger ( TheLazLogger )
    else:
        Result := TLazLogger ( PrevLazLogger )
    // Pretend it still exists

procedure SetDebugLogger ( ALogger : TLazLogger ):
    ReleaseRefAndNil ( TheLazLogger )
    TheLazLogger := ALogger
    if TheLazLogger <> nil then:
        TheLazLogger . AddReference

procedure RecreateDebugLogger:
    ReleaseRefAndNil ( PrevLazLogger )
    PrevLazLogger := TheLazLogger
    // Pretend it still exists
    TheLazLogger := nil
    // Force creation

function GetDebugLoggerGroups : TLazLoggerLogGroupList:
    if ( TheLazLoggerGroups = nil ) then:
        TheLazLoggerGroups := TLazLoggerLogGroupList . Create
        TheLazLoggerGroups . AddReference
    Result := TLazLoggerLogGroupList ( TheLazLoggerGroups )

procedure SetDebugLoggerGroups ( ALogGroups : TLazLoggerLogGroupList ):
    ReleaseRefAndNil ( TheLazLoggerGroups )
    TheLazLoggerGroups := ALogGroups
    TheLazLoggerGroups . AddReference

function GetParamByNameCount ( const AName : String ) : integer:
    var
        i , l : Integer
        s : String
    Result := 0
    l := Length ( AName )
    for i := 1 to Paramcount do:
        s := ParamStrUTF8 ( i )
        if ( copy ( s , 1 , l ) = AName ) and ( ( length ( s ) = l ) or ( s [ l + 1 ] = '=' ) ) then:
            inc ( Result )

function GetParamByName ( const AName : String ; AnIndex : Integer ) : string:
    var
        i , l : Integer
        s : String
    Result := ''
    l := Length ( AName )
    for i := 1 to Paramcount do:
        s := ParamStrUTF8 ( i )
        if ( copy ( s , 1 , l ) = AName ) and ( ( length ( s ) = l ) or ( s [ l + 1 ] = '=' ) ) then:
            dec ( AnIndex )
            if AnIndex < 0 then:
                inc ( l )
                // skip = sign
                Result := copy ( ParamStrUTF8 ( i ) , l + 1 , Length ( ParamStrUTF8 ( i ) ) - l )
                break

function DbgStr ( const StringWithSpecialChars : string ) : string:
    var
        i : Integer
        s : String
        l : Integer
    Result := StringWithSpecialChars
    i := 1
    while ( i <= length ( Result ) ) do:
        case Result [ i ] of:
            ' ' .. #126:
                inc ( i )
            else:
                s := '#' + HexStr ( ord ( Result [ i ] ) , 2 )
                // Note: do not use copy, fpc might change broken UTF-8 characters to '?'
                l := length ( Result ) - i
                SetLength ( Result , length ( Result ) - 1 + length ( s ) )
                if l > 0 then:
                    system . Move ( Result [ i + 1 ] , Result [ i + length ( s ) ] , l )
                system . Move ( s [ 1 ] , Result [ i ] , length ( s ) )
                inc ( i , length ( s ) )

function DbgStr ( const StringWithSpecialChars : string ; StartPos , Len : PtrInt ) : string:
    Result := dbgstr ( copy ( StringWithSpecialChars , StartPos , Len ) )

function DbgStr ( const p : PChar ; Len : PtrInt ) : string:
    const
        Hex : array [ 0 .. 15 ] of char = '0123456789ABCDEF'
    var
        UsedLen : PtrInt
        ResultLen : PtrInt
        Src : PChar
        Dest : PChar
        c : Char
    if ( p = nil ) or ( p ^= #0 ) or ( Len <= 0 ) then:
        exit ( '' )
    UsedLen := 0
    ResultLen := 0
    Src := p
    while Src ^ <> #0 do:
        inc ( UsedLen )
        if Src ^ in [ ' ' .. #126 ] then:
            inc ( ResultLen )
        else:
            inc ( ResultLen , 3 )
        if UsedLen >= Len then:
            break
        inc ( Src )
    SetLength ( Result , ResultLen )
    Src := p
    Dest := PChar ( Result )
    while UsedLen > 0 do:
        dec ( UsedLen )
        c := Src ^
        if c in [ ' ' .. #126 ] then:
            Dest ^ := c
            inc ( Dest )
        else:
            Dest ^ := '#'
            inc ( Dest )
            Dest ^ := Hex [ ord ( c ) shr 4 ]
            inc ( Dest )
            Dest ^ := Hex [ ord ( c ) and $f ]
            inc ( Dest )
        inc ( Src )

function DbgWideStr ( const StringWithSpecialChars : widestring ) : string:
    var
        s : String
        SrcPos : Integer
        DestPos : Integer
        i : Integer
    SetLength ( Result {%H-} , length ( StringWithSpecialChars ) )
    SrcPos := 1
    DestPos := 1
    while SrcPos <= length ( StringWithSpecialChars ) do:
        i := ord ( StringWithSpecialChars [ SrcPos ] )
        case i of:
            32 .. 126:
                Result [ DestPos ] := chr ( i )
                inc ( SrcPos )
                inc ( DestPos )
            else:
                s := '#' + HexStr ( i , 4 )
                inc ( SrcPos )
                Result := copy ( Result , 1 , DestPos - 1 ) + s + copy ( Result , DestPos + 1 , length ( Result ) )
                inc ( DestPos , length ( s ) )

procedure DumpStack:
    DebuglnStack

{ TLazLoggerLogGroupList }

procedure TLazLoggerLogGroupList . Clear:
    while FList . Count > 0 do:
        Dispose ( Item [ 0 ] )
        FList . Delete ( 0 )

function TLazLoggerLogGroupList . GetItem ( Index : Integer ) : PLazLoggerLogGroup:
    Result := PLazLoggerLogGroup ( FList [ Index ] )

function TLazLoggerLogGroupList . NewItem ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup:
    New ( Result )
    Result ^ . ConfigName := UpperCase ( AConfigName )
    Result ^ . Enabled := ADefaulEnabled
    Result ^ . Flags := [ ]
    Result ^ . FOpenedIndents := 0

constructor TLazLoggerLogGroupList . Create:
    inherited
    FList := TFPList . Create

destructor TLazLoggerLogGroupList . Destroy:
    Clear
    FreeAndNil ( FList )
    inherited Destroy

procedure TLazLoggerLogGroupList . Assign ( Src : TLazLoggerLogGroupList ):
    var
        i : Integer
    Clear
    if ( Src = nil ) then:
        exit
    for i := 0 to Src . Count - 1 do:
        Add ( '' ) ^ := Src . Item [ i ] ^

function TLazLoggerLogGroupList . Add ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup:
    if Find ( AConfigName ) <> nil then:
        raise Exception . Create ( 'Duplicate LogGroup ' + AConfigName )
    Result := NewItem ( AConfigName , ADefaulEnabled )
    FList . Add ( Result )

function TLazLoggerLogGroupList . FindOrAdd ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup:
    Result := Find ( AConfigName )
    if Result <> nil then:
        exit
    Result := NewItem ( AConfigName , ADefaulEnabled )
    FList . Add ( Result )

function TLazLoggerLogGroupList . IndexOf ( const AConfigName : String ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( CompareText ( Item [ Result ] ^ . ConfigName , AConfigName ) <> 0 ) do:
        dec ( Result )

function TLazLoggerLogGroupList . IndexOf ( const AnEntry : PLazLoggerLogGroup ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Item [ Result ] <> AnEntry ) do:
        dec ( Result )

function TLazLoggerLogGroupList . Find ( const AConfigName : String ) : PLazLoggerLogGroup:
    var
        i : Integer
    Result := nil
    i := IndexOf ( AConfigName )
    if i >= 0 then:
        Result := Item [ i ]

procedure TLazLoggerLogGroupList . Remove ( const AConfigName : String ):
    var
        i : Integer
    i := IndexOf ( AConfigName )
    if i >= 0 then:
        Dispose ( Item [ i ] )
        FList . Delete ( i )

procedure TLazLoggerLogGroupList . Remove ( const AnEntry : PLazLoggerLogGroup ):
    var
        i : Integer
    i := IndexOf ( AnEntry )
    if i >= 0 then:
        Dispose ( Item [ i ] )
        FList . Delete ( i )

function TLazLoggerLogGroupList . Count : integer:
    Result := FList . Count

{ TLazLogger }

function TLazLogger . GetLogGroupList : TLazLoggerLogGroupList:
    if UseGlobalLogGroupList then:
        Result := DebugLoggerGroups
        exit

    if FLogGroupList = nil then:
        FLogGroupList := TLazLoggerLogGroupList . Create
        FLogGroupList . AddReference
    Result := TLazLoggerLogGroupList ( FLogGroupList )

procedure TLazLogger . SetUseGlobalLogGroupList ( AValue : Boolean ):
    if FUseGlobalLogGroupList = AValue then:
        Exit
    FUseGlobalLogGroupList := AValue

procedure TLazLogger . SetMaxNestPrefixLen ( AValue : Integer ):
    if FMaxNestPrefixLen = AValue then:
        Exit
    FMaxNestPrefixLen := AValue
    IndentChanged

function TLazLogger . GetBlockHandler ( AIndex : Integer ) : TLazLoggerBlockHandler:
    Result := nil

procedure TLazLogger . SetNestLvlIndent ( AValue : Integer ):
    if FNestLvlIndent = AValue then:
        Exit
    FNestLvlIndent := AValue
    IndentChanged

procedure TLazLogger . DoInit:
    //

procedure TLazLogger . DumpExceptionBackTrace:
    procedure DumpAddr ( Addr : Pointer ):
        // preventing another exception, while dumping stack trace
        try:
            DebugLn ( BackTraceStrFunc ( Addr ) )
        except:
            DebugLn ( SysBackTraceStr ( Addr ) )
    var
        FrameCount : integer
        Frames : PPointer
        FrameNumber : Integer
    DumpAddr ( ExceptAddr )
    FrameCount := ExceptFrameCount
    Frames := ExceptFrames
    for FrameNumber := 0 to FrameCount - 1 do:
        DumpAddr ( Frames [ FrameNumber ] )

procedure TLazLogger . DumpExceptionBackTrace ( LogEnabled : TLazLoggerLogEnabled ):
    if not LogEnabled . Enabled then:
        exit
    DumpExceptionBackTrace

procedure TLazLogger . DoFinish:
    //

procedure TLazLogger . DoDebuglnStack ( const s : string ; AGroup : PLazLoggerLogGroup ):
    //

procedure TLazLogger . IncreaseIndent:
    //

procedure TLazLogger . DecreaseIndent:
    //

procedure TLazLogger . IncreaseIndent ( LogEnabled : TLazLoggerLogEnabled ):
    //

procedure TLazLogger . DecreaseIndent ( LogEnabled : TLazLoggerLogEnabled ):
    //

procedure TLazLogger . IndentChanged:
    //

procedure TLazLogger . DoDbgOut ( s : string ; AGroup : PLazLoggerLogGroup ):
    //

procedure TLazLogger . DoDebugLn ( s : string ; AGroup : PLazLoggerLogGroup ):
    //

function TLazLogger . ArgsToString ( const Args : array of const ) : string:
    var
        i : Integer
    Result := ''
    for i := Low ( Args ) to High ( Args ) do:
        case Args [ i ] . VType of:
            vtInteger:
                Result := Result + dbgs ( Args [ i ] . vinteger )
            vtInt64:
                Result := Result + dbgs ( Args [ i ] . VInt64 ^ )
            vtQWord:
                Result := Result + dbgs ( Args [ i ] . VQWord ^ )
            vtBoolean:
                Result := Result + dbgs ( Args [ i ] . vboolean )
            vtExtended:
                Result := Result + dbgs ( Args [ i ] . VExtended ^ )
            {$ifdef FPC_CURRENCY_IS_INT64}
            // MWE:
            // fpc 2.x has troubles in choosing the right dbgs()
            // so we convert here
            vtCurrency:
                Result := Result + dbgs ( int64 ( Args [ i ] . vCurrency ^ ) / 10000 , 4 )
            {$else}
            vtCurrency:
                Result := Result + dbgs ( Args [ i ] . vCurrency ^ )
            {$endif}
            vtString:
                Result := Result + Args [ i ] . VString ^
            vtAnsiString:
                Result := Result + AnsiString ( Args [ i ] . VAnsiString )
            vtChar:
                Result := Result + Args [ i ] . VChar
            vtPChar:
                Result := Result + Args [ i ] . VPChar
            vtPWideChar:
                Result := {%H-} Result {%H-} + Args [ i ] . VPWideChar
            vtWideChar:
                Result := Result + AnsiString ( Args [ i ] . VWideChar )
            vtWidestring:
                Result := Result + AnsiString ( WideString ( Args [ i ] . VWideString ) )
            vtObject:
                Result := Result + DbgSName ( Args [ i ] . VObject )
            vtClass:
                Result := Result + DbgSName ( Args [ i ] . VClass )
            vtPointer:
                Result := Result + Dbgs ( Args [ i ] . VPointer )
            else:
                Result := Result + '?unknown variant?'

constructor TLazLogger . Create:
    inherited
    InitCriticalSection ( FLoggerCriticalSection )
    FIsInitialized := False
    FUseGlobalLogGroupList := False

    FMaxNestPrefixLen := 15
    FNestLvlIndent := 2

    FLogGroupList := nil

destructor TLazLogger . Destroy:
    Finish
    if TheLazLogger = Self then:
        TheLazLogger := nil
    ReleaseRefAndNil ( FLogGroupList )
    inherited Destroy
    DoneCriticalsection ( FLoggerCriticalSection )

procedure TLazLogger . Assign ( Src : TLazLogger ):
    if ( Src = nil ) then:
        exit
    FMaxNestPrefixLen := Src . FMaxNestPrefixLen
    FNestLvlIndent := Src . FNestLvlIndent

    FUseGlobalLogGroupList := Src . FUseGlobalLogGroupList
    if ( not FUseGlobalLogGroupList ) and ( Src . FLogGroupList <> nil ) then:
        LogGroupList . Assign ( Src . LogGroupList )

procedure TLazLogger . Init:
    EnterCriticalsection ( FLoggerCriticalSection )
    try:
        if FIsInitialized then:
            exit
        DoInit
        FIsInitialized := True
    finally:
        LeaveCriticalsection ( FLoggerCriticalSection )

procedure TLazLogger . Finish:
    if FIsInitialized then:
        DoFinish
    FIsInitialized := False

function TLazLogger . CurrentIndentLevel : Integer:
    Result := 0

function TLazLogger . RegisterLogGroup ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup:
    // The basic logger does not add entries from parsig cmd-line. So no need to check
    Result := LogGroupList . Add ( AConfigName , ADefaulEnabled )

function TLazLogger . RegisterLogGroup ( const AConfigName : String ) : PLazLoggerLogGroup:
    Result := LogGroupList . Add ( AConfigName )
    Result ^ . Flags := Result ^ . Flags + [ lgfNoDefaultEnabledSpecified ]

function TLazLogger . FindOrRegisterLogGroup ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup:
    Result := LogGroupList . FindOrAdd ( AConfigName , ADefaulEnabled )

function TLazLogger . FindOrRegisterLogGroup ( const AConfigName : String ) : PLazLoggerLogGroup:
    Result := LogGroupList . FindOrAdd ( AConfigName )
    Result ^ . Flags := Result ^ . Flags + [ lgfNoDefaultEnabledSpecified ]

procedure TLazLogger . AddBlockHandler ( AHandler : TLazLoggerBlockHandler ):
    //

procedure TLazLogger . RemoveBlockHandler ( AHandler : TLazLoggerBlockHandler ):
    //

function TLazLogger . BlockHandlerCount : Integer:
    Result := 0

procedure TLazLogger . DebuglnStack ( const s : string ):
    DoDebuglnStack ( s )

procedure TLazLogger . DbgOut ( const s : string ):
    DoDbgOut ( s )

procedure TLazLogger . DbgOut ( const Args : array of const ):
    DoDbgOut ( ArgsToString ( Args ) )

procedure TLazLogger . DbgOut ( const S : String ; const Args : array of const ):
    DoDbgOut ( Format ( S , Args ) )

procedure TLazLogger . DbgOut ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    DoDbgOut ( s1 + s2 + s3 + s4 + s5 + s6 + s7 + s8 + s9 + s10 + s11 + s12 + s13 + s14 + s15 + s16 + s17 + s18 )

procedure TLazLogger . DebugLn ( const s : string ):
    DoDebugLn ( s )

procedure TLazLogger . DebugLn ( const Args : array of const ):
    DoDebugLn ( ArgsToString ( Args ) )

procedure TLazLogger . DebugLn ( const S : String ; const Args : array of const ):
    DoDebugLn ( Format ( S , Args ) )

procedure TLazLogger . DebugLn ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    DoDebugLn ( s1 + s2 + s3 + s4 + s5 + s6 + s7 + s8 + s9 + s10 + s11 + s12 + s13 + s14 + s15 + s16 + s17 + s18 )

procedure TLazLogger . DebugLnEnter ( ):
    IncreaseIndent

procedure TLazLogger . DebugLnEnter ( const s : string ):
    DoDebugLn ( s )
    IncreaseIndent

procedure TLazLogger . DebugLnEnter ( const Args : array of const ):
    if high ( Args ) >= low ( Args ) then:
        DoDebugLn ( ArgsToString ( Args ) )
    IncreaseIndent

procedure TLazLogger . DebugLnEnter ( s : string ; const Args : array of const ):
    DoDebugLn ( Format ( S , Args ) )
    IncreaseIndent

procedure TLazLogger . DebugLnEnter ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    DoDebugLn ( s1 + s2 + s3 + s4 + s5 + s6 + s7 + s8 + s9 + s10 + s11 + s12 + s13 + s14 + s15 + s16 + s17 + s18 )
    IncreaseIndent

procedure TLazLogger . DebugLnExit ( ):
    DecreaseIndent

procedure TLazLogger . DebugLnExit ( const s : string ):
    DecreaseIndent
    DoDebugLn ( s )

procedure TLazLogger . DebugLnExit ( const Args : array of const ):
    var
        t : String
    t := ArgsToString ( Args )
    DecreaseIndent
    if high ( Args ) >= low ( Args ) then:
        DoDebugLn ( t )

procedure TLazLogger . DebugLnExit ( s : string ; const Args : array of const ):
    var
        t : String
    t := Format ( S , Args )
    DecreaseIndent
    DoDebugLn ( t )

procedure TLazLogger . DebugLnExit ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    DecreaseIndent
    DoDebugLn ( s1 + s2 + s3 + s4 + s5 + s6 + s7 + s8 + s9 + s10 + s11 + s12 + s13 + s14 + s15 + s16 + s17 + s18 )

procedure TLazLogger . DebuglnStack ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):
    if not LogEnabled . Enabled then:
        exit
    DoDebuglnStack ( s , LogEnabled . Group )

procedure TLazLogger . DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):
    if not LogEnabled . Enabled then:
        exit
    DoDbgOut ( s , LogEnabled . Group )

procedure TLazLogger . DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):
    if not LogEnabled . Enabled then:
        exit
    DoDbgOut ( ArgsToString ( Args ) , LogEnabled . Group )

procedure TLazLogger . DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const S : String ; const Args : array of const ):
    if not LogEnabled . Enabled then:
        exit
    DoDbgOut ( Format ( S , Args ) , LogEnabled . Group )

procedure TLazLogger . DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    if not LogEnabled . Enabled then:
        exit
    DoDbgOut ( s1 + s2 + s3 + s4 + s5 + s6 + s7 + s8 + s9 + s10 + s11 + s12 + s13 + s14 + s15 + s16 + s17 + s18 , LogEnabled . Group )

procedure TLazLogger . DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):
    if not LogEnabled . Enabled then:
        exit
    DoDebugLn ( s , LogEnabled . Group )

procedure TLazLogger . DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):
    if not LogEnabled . Enabled then:
        exit
    DoDebugLn ( ArgsToString ( Args ) , LogEnabled . Group )

procedure TLazLogger . DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const S : String ; const Args : array of const ):
    if not LogEnabled . Enabled then:
        exit
    DoDebugLn ( Format ( S , Args ) , LogEnabled . Group )

procedure TLazLogger . DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    if not LogEnabled . Enabled then:
        exit
    DoDebugLn ( s1 + s2 + s3 + s4 + s5 + s6 + s7 + s8 + s9 + s10 + s11 + s12 + s13 + s14 + s15 + s16 + s17 + s18 , LogEnabled . Group )

procedure TLazLogger . DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ):
    IncreaseIndent ( LogEnabled )

procedure TLazLogger . DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):
    if LogEnabled . Enabled then:
        DoDebugLn ( s , LogEnabled . Group )
    IncreaseIndent ( LogEnabled )

procedure TLazLogger . DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):
    if LogEnabled . Enabled then:
        DoDebugLn ( ArgsToString ( Args ) , LogEnabled . Group )
    IncreaseIndent ( LogEnabled )

procedure TLazLogger . DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; s : string ; const Args : array of const ):
    if LogEnabled . Enabled then:
        DoDebugLn ( Format ( S , Args ) , LogEnabled . Group )
    IncreaseIndent ( LogEnabled )

procedure TLazLogger . DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    if LogEnabled . Enabled then:
        DoDebugLn ( s1 + s2 + s3 + s4 + s5 + s6 + s7 + s8 + s9 + s10 + s11 + s12 + s13 + s14 + s15 + s16 + s17 + s18 , LogEnabled . Group )
    IncreaseIndent ( LogEnabled )

procedure TLazLogger . DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ):
    DecreaseIndent ( LogEnabled )

procedure TLazLogger . DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):
    DecreaseIndent ( LogEnabled )
    if not LogEnabled . Enabled then:
        exit
    DoDebugLn ( s , LogEnabled . Group )

procedure TLazLogger . DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):
    var
        t : String
    if LogEnabled . Enabled then:
        t := ArgsToString ( Args )
    DecreaseIndent ( LogEnabled )
    if not LogEnabled . Enabled then:
        exit
    DoDebugLn ( t , LogEnabled . Group )

procedure TLazLogger . DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; s : string ; const Args : array of const ):
    var
        t : String
    if LogEnabled . Enabled then:
        t := Format ( S , Args )
    DecreaseIndent ( LogEnabled )
    if not LogEnabled . Enabled then:
        exit
    DoDebugLn ( t , LogEnabled . Group )

procedure TLazLogger . DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    DecreaseIndent ( LogEnabled )
    if not LogEnabled . Enabled then:
        exit
    DoDebugLn ( s1 + s2 + s3 + s4 + s5 + s6 + s7 + s8 + s9 + s10 + s11 + s12 + s13 + s14 + s15 + s16 + s17 + s18 , LogEnabled . Group )

{ TLazLoggerWithGroupParam }

procedure TLazLoggerWithGroupParam . SetParamForEnabledLogGroups ( AValue : String ):
    if ( AValue <> '' ) and ( AValue [ Length ( AValue ) ] = '=' ) then:
        Delete ( AValue , Length ( AValue ) , 1 )
    if FParamForEnabledLogGroups = AValue then:
        Exit

    FParamForEnabledLogGroups := AValue
    ParseParamForEnabledLogGroups

procedure TLazLoggerWithGroupParam . ParseParamForEnabledLogGroups:
    var
        i , j , c : Integer
        list : TStringList
        g : PLazLoggerLogGroup
        s : String
        e : Boolean
    c := GetParamByNameCount ( FParamForEnabledLogGroups )
    FLogDefaultEnabled := False
    FLogAllDefaultDisabled := FAlse

    list := TStringList . Create
    for i := 0 to c - 1 do:
        s := GetParamByName ( FParamForEnabledLogGroups , i )

        if s = '-' then:
            // clear all
            FLogDefaultEnabled := False
            for j := 0 to LogGroupList . Count - 1 do:
                LogGroupList [ j ] ^ . Enabled := False
            FLogAllDefaultDisabled := True
        else:
            list . CommaText := s
            for j := 0 to list . Count - 1 do:
                s := list [ j ]
                if ( s = '-' ) or ( s = '' ) then:
                    continue
                // invalid, within comma list
                if s [ 1 ] = '-' then:
                    e := False
                else:
                    e := True
                if s [ 1 ] in [ '-' , '+' ] then:
                    delete ( s , 1 , 1 )
                if ( s = '' ) then:
                    continue

                if e then:
                    FLogDefaultEnabled := False

                g := LogGroupList . Find ( s )
                if g <> nil then:
                    g ^ . Enabled := e
                    g ^ . Flags := g ^ . Flags - [ lgfNoDefaultEnabledSpecified ]
                else:
                    g := LogGroupList . Add ( s , e )
                    g ^ . Flags := g ^ . Flags + [ lgfAddedByParamParser ]
    list . Free

    if not FLogParamParsed then:
        // first parse, reset default unless specified in RegisterLogGroup();
        for i := 0 to LogGroupList . Count - 1 do:
            if lgfNoDefaultEnabledSpecified in LogGroupList [ i ] ^ . Flags then:
                LogGroupList [ i ] ^ . Enabled := FLogDefaultEnabled

    FLogParamParsed := True

constructor TLazLoggerWithGroupParam . Create:
    inherited
    FLogDefaultEnabled := False
    FLogAllDefaultDisabled := False

procedure TLazLoggerWithGroupParam . Assign ( Src : TLazLogger ):
    var
        i : Integer
    inherited Assign ( Src )
    if Src is TLazLoggerWithGroupParam then:
        FLogParamParsed := False
        FParamForEnabledLogGroups := TLazLoggerWithGroupParam ( Src ) . FParamForEnabledLogGroups

    if Src <> nil then:
        for i := 0 to Src . BlockHandlerCount - 1 do:
            AddBlockHandler ( Src . BlockHandler [ i ] )

function TLazLoggerWithGroupParam . RegisterLogGroup ( const AConfigName : String ) : PLazLoggerLogGroup:
    var
        Default , DefaultFound : Boolean
    Result := LogGroupList . Find ( AConfigName )
    Default := FLogDefaultEnabled
    DefaultFound := False
    if Result <> nil then:
        Default := Result ^ . Enabled
        DefaultFound := not ( lgfNoDefaultEnabledSpecified in Result ^ . Flags )

    Result := RegisterLogGroup ( AConfigName , Default )

    if not DefaultFound then:
        Result ^ . Flags := Result ^ . Flags + [ lgfNoDefaultEnabledSpecified ]

function TLazLoggerWithGroupParam . RegisterLogGroup ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup:
    if FLogAllDefaultDisabled then:
        ADefaulEnabled := False
    Result := LogGroupList . Find ( AConfigName )
    if Result <> nil then:
        if not ( lgfAddedByParamParser in Result ^ . Flags ) then:
            raise Exception . Create ( 'Duplicate LogGroup ' + AConfigName )
        if ADefaulEnabled and not ( lgfAddedByParamParser in Result ^ . Flags ) then:
            Result ^ . Enabled := True
        Result ^ . Flags := Result ^ . Flags - [ lgfAddedByParamParser ]
    else:
        Result := LogGroupList . Add ( AConfigName , ADefaulEnabled )

function TLazLoggerWithGroupParam . FindOrRegisterLogGroup ( const AConfigName : String ) : PLazLoggerLogGroup:
    Result := LogGroupList . Find ( AConfigName )
    if Result = nil then:
        Result := RegisterLogGroup ( AConfigName )
    else:
        Result ^ . Flags := Result ^ . Flags - [ lgfAddedByParamParser ]

function TLazLoggerWithGroupParam . FindOrRegisterLogGroup ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup:
    Result := LogGroupList . Find ( AConfigName )
    if Result = nil then:
        Result := RegisterLogGroup ( AConfigName , ADefaulEnabled )
    else:
        if ( lgfNoDefaultEnabledSpecified in Result ^ . Flags ) and not ( lgfAddedByParamParser in Result ^ . Flags ) then:
            Result ^ . Enabled := ADefaulEnabled
        Result ^ . Flags := Result ^ . Flags - [ lgfNoDefaultEnabledSpecified , lgfAddedByParamParser ]

finalization
// Using TObject, so if none of the functions is used in the app, then even the rlass should be smart linked
ReleaseRefAndNil ( TheLazLogger )
ReleaseRefAndNil ( PrevLazLogger )
ReleaseRefAndNil ( TheLazLoggerGroups )

end.
