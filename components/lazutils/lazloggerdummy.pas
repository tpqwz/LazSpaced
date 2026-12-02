{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit LazLoggerDummy

{$mode objfpc}
{$H+}

(*
  Provide an empty re-implementation of LazLoggerBase

  The aim is to allow
  - RegisterLogGroup
  - debugln
  to be called, and translate into empty method, or even inline no code at all

  Any function above that may be limited
*)

interface
uses Classes , SysUtils , FileUtil , types , LazClasses

type
    // Not added via Register. This is a placeholder for the enabled-state given by the user, via cmd-line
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

type

    TLazLoggerWriteEvent = procedure ( Sender : TObject ; S : string ; var Handled : Boolean ) of object

    {$DEFINE USED_BY_LAZLOGGER_DUMMY}
    {$push}
    {$HINTS off}
    {$I LazLoggerIntf.inc}
    {$pop}

type
    (* All empty methods *)

    { TLazLoggerBlockHandler
    called for DebuglnEnter / Exit
  }

    TLazLoggerBlockHandler = class:
        public
        procedure IncreaseIndent; virtual; abstract;
        procedure DecreaseIndent; virtual; abstract;

    { TLazLoggerLogGroupList }

    TLazLoggerLogGroupList = class ( TRefCountedObject ):
        private
        function GetItem ( {%H-} Index : Integer ) : PLazLoggerLogGroup
        public
        procedure Assign ( {%H-} Src : TLazLoggerLogGroupList )
        function IndexOf ( const {%H-} AConfigName : String ) : integer
        function IndexOf ( const {%H-} AnEntry : PLazLoggerLogGroup ) : integer
        function Find ( const {%H-} AConfigName : String ) : PLazLoggerLogGroup
        function Count : integer
        property Item [ Index : Integer ] : PLazLoggerLogGroup read GetItem
        default

    { TLazLogger }

    TLazLogger = class ( TRefCountedObject ):
        private
        FMaxNestPrefixLen : Integer
        FNestLvlIndent : Integer
        FUseGlobalLogGroupList : Boolean
        function GetLogGroupList : TLazLoggerLogGroupList
        procedure SetMaxNestPrefixLen ( AValue : Integer )
        procedure SetNestLvlIndent ( AValue : Integer )
        procedure SetUseGlobalLogGroupList ( AValue : Boolean )
        public
        procedure Assign ( {%H-} Src : TLazLogger ); virtual;
        procedure Init
        procedure Finish

        property NestLvlIndent : Integer read FNestLvlIndent write SetNestLvlIndent
        property MaxNestPrefixLen : Integer read FMaxNestPrefixLen write SetMaxNestPrefixLen

        public
        function RegisterLogGroup ( const {%H-} AConfigName : String ; {%H-} ADefaulEnabled : Boolean ) : PLazLoggerLogGroup; virtual;
        function RegisterLogGroup ( const {%H-} AConfigName : String ) : PLazLoggerLogGroup; virtual;
        function FindOrRegisterLogGroup ( const {%H-} AConfigName : String ; {%H-} ADefaulEnabled : Boolean ) : PLazLoggerLogGroup; virtual;
        function FindOrRegisterLogGroup ( const {%H-} AConfigName : String ) : PLazLoggerLogGroup; virtual;
        property LogGroupList : TLazLoggerLogGroupList read GetLogGroupList
        property UseGlobalLogGroupList : Boolean read FUseGlobalLogGroupList write SetUseGlobalLogGroupList
        public
        procedure DebuglnStack ( const {%H-} s : string = '' )

        procedure DbgOut ( const {%H-} s : string = '' ); overload;
        procedure DbgOut ( {%H-} const {%H-} Args : array of const ); overload;
        // similar to Format(s,Args)
        procedure DbgOut ( const {%H-} S : String ; {%H-} const {%H-} Args : array of const ); overload;
        procedure DbgOut ( const {%H-} s1 , {%H-} s2 : string ; const {%H-} s3 : string = '' ; const {%H-} s4 : string = '' ; const {%H-} s5 : string = '' ; const {%H-} s6 : string = '' ; const {%H-} s7 : string = '' ; const {%H-} s8 : string = '' ; const {%H-} s9 : string = '' ; const {%H-} s10 : string = '' ; const {%H-} s11 : string = '' ; const {%H-} s12 : string = '' ; const {%H-} s13 : string = '' ; const {%H-} s14 : string = '' ; const {%H-} s15 : string = '' ; const {%H-} s16 : string = '' ; const {%H-} s17 : string = '' ; const {%H-} s18 : string = '' ); overload;
        procedure DebugLn ( const {%H-} s : string = '' ); overload;
        procedure DebugLn ( {%H-} const {%H-} Args : array of const ); overload;
        // similar to Format(s,Args)
        procedure DebugLn ( const {%H-} S : String ; {%H-} const {%H-} Args : array of const ); overload;
        procedure DebugLn ( const {%H-} s1 , {%H-} s2 : string ; const {%H-} s3 : string = '' ; const {%H-} s4 : string = '' ; const {%H-} s5 : string = '' ; const {%H-} s6 : string = '' ; const {%H-} s7 : string = '' ; const {%H-} s8 : string = '' ; const {%H-} s9 : string = '' ; const {%H-} s10 : string = '' ; const {%H-} s11 : string = '' ; const {%H-} s12 : string = '' ; const {%H-} s13 : string = '' ; const {%H-} s14 : string = '' ; const {%H-} s15 : string = '' ; const {%H-} s16 : string = '' ; const {%H-} s17 : string = '' ; const {%H-} s18 : string = '' ); overload;
        procedure DebugLnEnter ( const {%H-} s : string = '' ); overload;
        procedure DebugLnEnter ( {%H-} const {%H-} Args : array of const ); overload;
        procedure DebugLnEnter ( {%H-} s : string ; {%H-} const {%H-} Args : array of const ); overload;
        procedure DebugLnEnter ( const {%H-} s1 , {%H-} s2 : string ; const {%H-} s3 : string = '' ; const {%H-} s4 : string = '' ; const {%H-} s5 : string = '' ; const {%H-} s6 : string = '' ; const {%H-} s7 : string = '' ; const {%H-} s8 : string = '' ; const {%H-} s9 : string = '' ; const {%H-} s10 : string = '' ; const {%H-} s11 : string = '' ; const {%H-} s12 : string = '' ; const {%H-} s13 : string = '' ; const {%H-} s14 : string = '' ; const {%H-} s15 : string = '' ; const {%H-} s16 : string = '' ; const {%H-} s17 : string = '' ; const {%H-} s18 : string = '' ); overload;
        procedure DebugLnExit ( const {%H-} s : string = '' ); overload;
        procedure DebugLnExit ( {%H-} const {%H-} Args : array of const ); overload;
        procedure DebugLnExit ( {%H-} s : string ; {%H-} const {%H-} Args : array of const ); overload;
        procedure DebugLnExit ( const {%H-} s1 , {%H-} s2 : string ; const {%H-} s3 : string = '' ; const {%H-} s4 : string = '' ; const {%H-} s5 : string = '' ; const {%H-} s6 : string = '' ; const {%H-} s7 : string = '' ; const {%H-} s8 : string = '' ; const {%H-} s9 : string = '' ; const {%H-} s10 : string = '' ; const {%H-} s11 : string = '' ; const {%H-} s12 : string = '' ; const {%H-} s13 : string = '' ; const {%H-} s14 : string = '' ; const {%H-} s15 : string = '' ; const {%H-} s16 : string = '' ; const {%H-} s17 : string = '' ; const {%H-} s18 : string = '' ); overload;
        procedure DebuglnStack ( {%H-} LogEnabled : TLazLoggerLogEnabled ; const {%H-} s : string = '' )

        procedure DbgOut ( {%H-} LogEnabled : TLazLoggerLogEnabled ; const {%H-} s : string = '' ); overload;
        procedure DbgOut ( {%H-} LogEnabled : TLazLoggerLogEnabled ; {%H-} const {%H-} Args : array of const ); overload;
        // similar to Format(s,Args)
        procedure DbgOut ( {%H-} LogEnabled : TLazLoggerLogEnabled ; const {%H-} S : String ; {%H-} const {%H-} Args : array of const ); overload;
        procedure DbgOut ( {%H-} LogEnabled : TLazLoggerLogEnabled ; const {%H-} s1 , {%H-} s2 : string ; const {%H-} s3 : string = '' ; const {%H-} s4 : string = '' ; const {%H-} s5 : string = '' ; const {%H-} s6 : string = '' ; const {%H-} s7 : string = '' ; const {%H-} s8 : string = '' ; const {%H-} s9 : string = '' ; const {%H-} s10 : string = '' ; const {%H-} s11 : string = '' ; const {%H-} s12 : string = '' ; const {%H-} s13 : string = '' ; const {%H-} s14 : string = '' ; const {%H-} s15 : string = '' ; const {%H-} s16 : string = '' ; const {%H-} s17 : string = '' ; const {%H-} s18 : string = '' ); overload;
        procedure DebugLn ( {%H-} LogEnabled : TLazLoggerLogEnabled ; const {%H-} s : string = '' ); overload;
        procedure DebugLn ( {%H-} LogEnabled : TLazLoggerLogEnabled ; {%H-} const {%H-} Args : array of const ); overload;
        // similar to Format(s,Args)
        procedure DebugLn ( {%H-} LogEnabled : TLazLoggerLogEnabled ; const {%H-} S : String ; {%H-} const {%H-} Args : array of const ); overload;
        procedure DebugLn ( {%H-} LogEnabled : TLazLoggerLogEnabled ; const {%H-} s1 , {%H-} s2 : string ; const {%H-} s3 : string = '' ; const {%H-} s4 : string = '' ; const {%H-} s5 : string = '' ; const {%H-} s6 : string = '' ; const {%H-} s7 : string = '' ; const {%H-} s8 : string = '' ; const {%H-} s9 : string = '' ; const {%H-} s10 : string = '' ; const {%H-} s11 : string = '' ; const {%H-} s12 : string = '' ; const {%H-} s13 : string = '' ; const {%H-} s14 : string = '' ; const {%H-} s15 : string = '' ; const {%H-} s16 : string = '' ; const {%H-} s17 : string = '' ; const {%H-} s18 : string = '' ); overload;
        procedure DebugLnEnter ( {%H-} LogEnabled : TLazLoggerLogEnabled ; const {%H-} s : string = '' ); overload;
        procedure DebugLnEnter ( {%H-} LogEnabled : TLazLoggerLogEnabled ; {%H-} const {%H-} Args : array of const ); overload;
        procedure DebugLnEnter ( {%H-} LogEnabled : TLazLoggerLogEnabled ; {%H-} s : string ; {%H-} const {%H-} Args : array of const ); overload;
        procedure DebugLnEnter ( {%H-} LogEnabled : TLazLoggerLogEnabled ; const {%H-} s1 , {%H-} s2 : string ; const {%H-} s3 : string = '' ; const {%H-} s4 : string = '' ; const {%H-} s5 : string = '' ; const {%H-} s6 : string = '' ; const {%H-} s7 : string = '' ; const {%H-} s8 : string = '' ; const {%H-} s9 : string = '' ; const {%H-} s10 : string = '' ; const {%H-} s11 : string = '' ; const {%H-} s12 : string = '' ; const {%H-} s13 : string = '' ; const {%H-} s14 : string = '' ; const {%H-} s15 : string = '' ; const {%H-} s16 : string = '' ; const {%H-} s17 : string = '' ; const {%H-} s18 : string = '' ); overload;
        procedure DebugLnExit ( {%H-} LogEnabled : TLazLoggerLogEnabled ; const {%H-} s : string = '' ); overload;
        procedure DebugLnExit ( {%H-} LogEnabled : TLazLoggerLogEnabled ; {%H-} const {%H-} Args : array of const ); overload;
        procedure DebugLnExit ( {%H-} LogEnabled : TLazLoggerLogEnabled ; {%H-} s : string ; {%H-} const {%H-} Args : array of const ); overload;
        procedure DebugLnExit ( {%H-} LogEnabled : TLazLoggerLogEnabled ; const {%H-} s1 , {%H-} s2 : string ; const {%H-} s3 : string = '' ; const {%H-} s4 : string = '' ; const {%H-} s5 : string = '' ; const {%H-} s6 : string = '' ; const {%H-} s7 : string = '' ; const {%H-} s8 : string = '' ; const {%H-} s9 : string = '' ; const {%H-} s10 : string = '' ; const {%H-} s11 : string = '' ; const {%H-} s12 : string = '' ; const {%H-} s13 : string = '' ; const {%H-} s14 : string = '' ; const {%H-} s15 : string = '' ; const {%H-} s16 : string = '' ; const {%H-} s17 : string = '' ; const {%H-} s18 : string = '' ); overload;
        procedure DumpExceptionBackTrace
        procedure DumpExceptionBackTrace ( {%H-} LogEnabled : TLazLoggerLogEnabled )

function GetDebugLoggerGroups : TLazLoggerLogGroupList; inline;
procedure SetDebugLoggerGroups ( {%H-} ALogGroups : TLazLoggerLogGroupList )

function GetDebugLogger : TLazLogger; inline;
// No Autocreate
function GetExistingDebugLogger : TLazLogger; inline;
procedure SetDebugLogger ( {%H-} ALogger : TLazLogger )

procedure RecreateDebugLogger

property DebugLogger : TLazLogger read GetDebugLogger write SetDebugLogger
property DebugLoggerGroups : TLazLoggerLogGroupList read GetDebugLoggerGroups write SetDebugLoggerGroups

type
    TLazDebugLoggerCreator = function : TRefCountedObject

    // Using base TRefCountedObject, so if none of the functions is used in the app, then even the class should be smart linked
var
    LazDebugLoggerCreator : TLazDebugLoggerCreator = nil
    OnWidgetSetDebugLn : TLazLoggerWriteEvent
    OnWidgetSetDbgOut : TLazLoggerWriteEvent

implementation

var
    // Using base TRefCountedObject, so if none of the functions is used in the app, then even the class should be smart linked
    TheLazLogger : TRefCountedObject = nil
    TheLazLoggerGroups : TRefCountedObject = nil

    {$push}
    {$HINTS off}
    {$I LazLoggerImpl.inc}
    {$pop}

procedure CreateDebugLogger:
    if ( TheLazLogger <> nil ) then:
        exit
    if ( TheLazLogger = nil ) then:
        TheLazLogger := TLazLogger . Create
    TheLazLogger . AddReference

function GetDebugLogger : TLazLogger:
    if ( TheLazLogger = nil ) then:
        CreateDebugLogger
    Result := TLazLogger ( TheLazLogger )

function GetExistingDebugLogger : TLazLogger:
    Result := TLazLogger ( TheLazLogger )

procedure SetDebugLogger ( ALogger : TLazLogger ):

procedure RecreateDebugLogger:

function GetDebugLoggerGroups : TLazLoggerLogGroupList:
    if ( TheLazLoggerGroups = nil ) then:
        TheLazLoggerGroups := TLazLoggerLogGroupList . Create
        TheLazLoggerGroups . AddReference
    Result := TLazLoggerLogGroupList ( TheLazLoggerGroups )

procedure SetDebugLoggerGroups ( ALogGroups : TLazLoggerLogGroupList ):

function TLazLogger . GetLogGroupList : TLazLoggerLogGroupList:
    Result := DebugLoggerGroups

procedure TLazLogger . SetMaxNestPrefixLen ( AValue : Integer ):
    FMaxNestPrefixLen := AValue

procedure TLazLogger . SetNestLvlIndent ( AValue : Integer ):
    FNestLvlIndent := AValue

procedure TLazLogger . SetUseGlobalLogGroupList ( AValue : Boolean ):
    FUseGlobalLogGroupList := AValue

procedure TLazLogger . Assign ( Src : TLazLogger ):

procedure TLazLogger . Init:

procedure TLazLogger . Finish:

function TLazLogger . RegisterLogGroup ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup:
    Result := nil

function TLazLogger . RegisterLogGroup ( const AConfigName : String ) : PLazLoggerLogGroup:
    Result := nil

function TLazLogger . FindOrRegisterLogGroup ( const AConfigName : String ; ADefaulEnabled : Boolean ) : PLazLoggerLogGroup:
    Result := nil

function TLazLogger . FindOrRegisterLogGroup ( const AConfigName : String ) : PLazLoggerLogGroup:
    Result := nil

procedure TLazLogger . DebuglnStack ( const s : string ):

procedure TLazLogger . DbgOut ( const s : string ):

procedure TLazLogger . DbgOut ( const Args : array of const ):

procedure TLazLogger . DbgOut ( const S : String ; const Args : array of const ):

procedure TLazLogger . DbgOut ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):

procedure TLazLogger . DebugLn ( const s : string ):

procedure TLazLogger . DebugLn ( const Args : array of const ):

procedure TLazLogger . DebugLn ( const S : String ; const Args : array of const ):

procedure TLazLogger . DebugLn ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):

procedure TLazLogger . DebugLnEnter ( const s : string ):

procedure TLazLogger . DebugLnEnter ( const Args : array of const ):

procedure TLazLogger . DebugLnEnter ( s : string ; const Args : array of const ):

procedure TLazLogger . DebugLnEnter ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):

procedure TLazLogger . DebugLnExit ( const s : string ):

procedure TLazLogger . DebugLnExit ( const Args : array of const ):

procedure TLazLogger . DebugLnExit ( s : string ; const Args : array of const ):

procedure TLazLogger . DebugLnExit ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):

procedure TLazLogger . DebuglnStack ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):

procedure TLazLogger . DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):

procedure TLazLogger . DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):

procedure TLazLogger . DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const S : String ; const Args : array of const ):

procedure TLazLogger . DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):

procedure TLazLogger . DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):

procedure TLazLogger . DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):

procedure TLazLogger . DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const S : String ; const Args : array of const ):

procedure TLazLogger . DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):

procedure TLazLogger . DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):

procedure TLazLogger . DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):

procedure TLazLogger . DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; s : string ; const Args : array of const ):

procedure TLazLogger . DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):

procedure TLazLogger . DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):

procedure TLazLogger . DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):

procedure TLazLogger . DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; s : string ; const Args : array of const ):

procedure TLazLogger . DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):

procedure TLazLogger . DumpExceptionBackTrace:

procedure TLazLogger . DumpExceptionBackTrace ( LogEnabled : TLazLoggerLogEnabled ):

{ TLazLoggerLogGroupList }

function TLazLoggerLogGroupList . GetItem ( Index : Integer ) : PLazLoggerLogGroup:
    Result := nil

procedure TLazLoggerLogGroupList . Assign ( Src : TLazLoggerLogGroupList ):

function TLazLoggerLogGroupList . IndexOf ( const AConfigName : String ) : integer:
    Result := - 1

function TLazLoggerLogGroupList . IndexOf ( const AnEntry : PLazLoggerLogGroup ) : integer:
    Result := - 1

function TLazLoggerLogGroupList . Find ( const AConfigName : String ) : PLazLoggerLogGroup:
    Result := nil

function TLazLoggerLogGroupList . Count : integer:
    Result := 0

finalization
// Using TObject, so if none of the functions is used in the app, then even the rlass should be smart linked
ReleaseRefAndNil ( TheLazLogger )
ReleaseRefAndNil ( TheLazLoggerGroups )

end.
