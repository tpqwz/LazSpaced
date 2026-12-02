{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Joost van der Sluis
  
  This unit registers the sqldb components of the FCL.
}
unit registersqldb

{$mode objfpc}
{$H+}
{$modeswitch typehelpers}

{$DEFINE HASIBCONNECTION}
{$DEFINE HASMYSQL55CONNECTION}
{$DEFINE HASMYSQL4CONNECTION}
{$DEFINE HASPQCONNECTION}
{$DEFINE HASSQLITE3CONNECTION}
{$DEFINE HASORACLECONNECTION}

// MS SQL Server and Sybase ASE connectors were introduced in the FPC 2.7 development branch,
//  and backported to 2.6.1. Operating systems should match FPC packages\fcl-db\fpmake.pp
{$IF DEFINED(BEOS) OR DEFINED(HAIKU) OR DEFINED(LINUX) OR DEFINED(FREEBSD) OR DEFINED (NETBSD) OR DEFINED(OPENBSD) OR DEFINED(WIN32) OR DEFINED(WIN64)}
{$DEFINE HASMSSQLCONNECTION}
{$DEFINE HASSYBASECONNECTION}
{$ENDIF}

// These were backported to FPC 2.6.2
{$DEFINE HASFBADMIN}
{$DEFINE HASPQEVENT}
{$DEFINE HASFBEVENT}
{$DEFINE HASLIBLOADER}

{$DEFINE HASMYSQL56CONNECTION}
{$DEFINE HASMYSQL57CONNECTION}
{$IF FPC_FULLVERSION >= 30202}
{$DEFINE HASMYSQL80CONNECTION}
{$ENDIF}

interface

// mssqlconn provide both MS SQL Server and Sybase ASE connectors.
uses Classes , SysUtils , typinfo , db , sqldb , sqldbstrconst , {$IFDEF HASIBCONNECTION} ibconnection , {$ENDIF} {$IFDEF HASMSSQLCONNECTION} mssqlconn , {$ENDIF} odbcconn , {$IFDEF HASPQCONNECTION} pqconnection , {$IFDEF HASPQEVENT} pqteventmonitor , {$ENDIF} {$ENDIF} {$IFDEF HASORACLECONNECTION} oracleconnection , {$ENDIF} {$IFDEF HASMYSQL4CONNECTION} mysql40conn , mysql41conn , {$ENDIF} mysql50conn , mysql51conn , {$IFDEF HASMYSQL55CONNECTION} mysql55conn , {$ENDIF} {$IFDEF HASMYSQL56CONNECTION} mysql56conn , {$ENDIF} {$IFDEF HASMYSQL57CONNECTION} mysql57conn , {$ENDIF} {$IFDEF HASMYSQL80CONNECTION} mysql80conn , {$ENDIF} {$IFDEF HASSQLITE3CONNECTION} sqlite3conn , {$ENDIF} {$IFDEF HASFBADMIN} fbadmin , {$ENDIF} {$IFDEF HASFBEVENT} fbeventmonitor , {$ENDIF} propedits , sqlstringspropertyeditordlg , controls , forms , LazFileUtils , {$IFDEF HASLIBLOADER} sqldblib , {$ENDIF} sqlscript , fpsqltree , fpsqlparser , LazarusPackageIntf , lazideintf , srceditorintf , ProjectIntf , IDEMsgIntf , IDEExternToolIntf , ComponentEditors , fieldseditor , bufdatasetdsgn , PropEditUtils , CodeCache , CodeToolManager

type
    { TSQLStringsPropertyEditor }

    TSQLStringsPropertyEditor = class ( TStringsPropertyEditor ):
        private
        procedure EditSQL
        public
        procedure Edit; override;
        function CreateEnhancedDlg ( s : TStrings ) : TSQLStringsPropertyEditorDlg; virtual;
        function GetAttributes : TPropertyAttributes; override;

    { TSQLFirebirdFileNamePropertyEditor }

    TSQLFirebirdFileNamePropertyEditor = class ( TFileNamePropertyEditor ):
        public
        function GetFilter : String; override;
        function GetInitialDirectory : string; override;

    {$IFDEF HASSQLITE3CONNECTION}

    { TSQLSQLite3FileNamePropertyEditor }

    TSQLSQLite3FileNamePropertyEditor = class ( TFileNamePropertyEditor ):
        public
        function GetFilter : string; override;
        function GetInitialDirectory : string; override;

    {$ENDIF}

    { TSQLFileDescriptor }

    TSQLFileDescriptor = class ( TProjectFileDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetResourceSource ( const {%H-} ResourceName : string ) : string; override;
        function CreateSource ( const {%H-} Filename , {%H-} SourceName , {%H-} ResourceName : string ) : string; override;

    { TSQLDBConnectorTypePropertyEditor }

    TSQLDBConnectorTypePropertyEditor = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure SetValue ( const NewValue : ansistring ); override;

    {$IFDEF HASLIBLOADER}

    { TSQLDBLibraryLoaderLibraryNamePropertyEditor }

    TSQLDBLibraryLoaderLibraryNamePropertyEditor = class ( TFileNamePropertyEditor ):
        public
        function GetFilter : String; override;

    {$ENDIF}

    TSQLSyntaxChecker = Class ( TComponent ):
        private
        FStatementCount , FSQLErr : Integer
        FSFN : String
        procedure CheckSQLStatement ( Sender : TObject ; Statement : TStrings ; var StopExecution : Boolean )
        public
        Procedure ShowMessage ( Const Msg : String )
        Procedure ShowMessage ( Const Fmt : String ; Args : Array of const )
        Procedure ShowException ( Const Msg : String ; E : Exception )
        function CheckSQL ( S : TStream ) : TModalResult
        function CheckSource ( Sender : TObject ; var Handled : boolean ) : TModalResult
        Property SourceFileName : String Read FSFN

    { TSQLQueryEditor }

    TSQLQueryEditor = class ( TBufDatasetDesignEditor ):
        private
        FVOffset : Integer
        protected
        procedure DesignUpdateSQL ( aQuery : TSQLQuery ); virtual;
        procedure GenerateUpdateSQL ( aQuery : TSQLQuery ); virtual;
        procedure EditSQL ( aQuery : TSQLQuery ); virtual;
        procedure DoEditSQL ( aQuery : TSQLQuery ); virtual;
        public
        constructor Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ); override;
        procedure ExecuteVerb ( Index : integer ); override;
        function GetVerb ( Index : integer ) : string; override;
        function GetVerbCount : integer; override;

    { TSQLScriptEditor }

    TSQLScriptEditor = class ( TComponentEditor ):
        private
        FVOffset : Integer
        protected
        procedure EditScript ( aScript : TSQLScript ); virtual;
        procedure DoEditScript ( aScript : TSQLScript ); virtual;
        public
        constructor Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ); override;
        procedure ExecuteVerb ( Index : integer ); override;
        function GetVerb ( Index : integer ) : string; override;
        function GetVerbCount : integer; override;

procedure Register

implementation

{$R registersqldb.res}

uses dialogs , generatesqldlg , dynlibs

procedure RegisterUnitSQLdb:
    RegisterComponents ( 'SQLdb' , [ TSQLQuery , TSQLTransaction , TSQLScript , TSQLConnector {$IFDEF HASMSSQLCONNECTION} , TMSSQLConnection {$ENDIF} {$IFDEF HASSYBASECONNECTION} , TSybaseConnection {$ENDIF} {$IFDEF HASPQCONNECTION} , TPQConnection {$IFDEF HASPQEVENT} , TPQTEventMonitor {$ENDIF} {$ENDIF} {$IFDEF HASORACLECONNECTION} , TOracleConnection {$ENDIF} , TODBCConnection {$IFDEF HASMYSQL4CONNECTION} , TMySQL40Connection , TMySQL41Connection {$ENDIF} , TMySQL50Connection , TMySQL51Connection {$IFDEF HASMYSQL55CONNECTION} , TMySQL55Connection {$ENDIF} {$IFDEF HASMYSQL56CONNECTION} , TMySQL56Connection {$ENDIF} {$IFDEF HASMYSQL57CONNECTION} , TMySQL57Connection {$ENDIF} {$IFDEF HASMYSQL80CONNECTION} , TMySQL80Connection {$ENDIF} {$IFDEF HASSQLITE3CONNECTION} , TSQLite3Connection {$ENDIF} {$IFDEF HASIBCONNECTION} , TIBConnection {$ENDIF} {$IFDEF HASFBADMIN} , TFBAdmin {$ENDIF} {$IFDEF HASFBEVENT} , TFBEventMonitor {$ENDIF} {$IFDEF HASLIBLOADER} , TSQLDBLibraryLoader {$ENDIF} ] )

type

    { TConnectionHelper }

    TConnectionHelper = Class ( TSQLConnection ):
        public
        Function GenerateStatement ( Q : TCustomSQLQuery ; aKind : TUpdateKind ; Out WithReturning : Boolean ) : String

    { TConnectionHelper }

function TConnectionHelper . GenerateStatement ( Q : TCustomSQLQuery ; aKind : TUpdateKind ; Out WithReturning : Boolean ) : String:
    WithReturning := False
    Case aKind of:
        ukModify:
            Result := Self . ConstructUpdateSQL ( Q , WithReturning )
        ukDelete:
            Result := Self . ConstructDeleteSQL ( Q )
        ukInsert:
            Result := Self . ConstructInsertSQL ( Q , WithReturning )

{ TSQLQueryEditor }

procedure TSQLQueryEditor . DesignUpdateSQL ( aQuery : TSQLQuery ):

    if GenerateSQL ( aQuery ) then:
        Modified

procedure TSQLQueryEditor . GenerateUpdateSQL ( aQuery : TSQLQuery ):

    var
        TH : TConnectionHelper
        R : Boolean

    if not Assigned ( aQuery . SQLConnection ) then:
        ShowMessage ( SErrConnectionNotAssigned )
    else:
        TH := TConnectionHelper ( Aquery . SQLConnection )
        R := False
        aQuery . UpdateSQL . Text := TH . GenerateStatement ( aQuery , ukModify , R )
        aQuery . DeleteSQL . Text := TH . GenerateStatement ( aQuery , ukDelete , R )
        aQuery . InsertSQL . Text := TH . GenerateStatement ( aQuery , ukInsert , R )
        Modified

procedure TSQLQueryEditor . EditSQL ( aQuery : TSQLQuery ):

    var
        TheDialog : TSQLStringsPropertyEditorDlg
        Strings : TStrings

    Strings := aQuery . SQL
    TheDialog := TSQLStringsPropertyEditorDlg . Create ( Application )
    try:
        TheDialog . SQLEditor . Text := Strings . Text
        TheDialog . Caption := Format ( SSQLStringsPropertyEditorDlgTitle , [ 'SQL' ] )
        TheDialog . Connection := ( aQuery . DataBase as TSQLConnection )
        TheDialog . Transaction := ( aQuery . Transaction as TSQLTransaction )
        if ( TheDialog . ShowModal = mrOK ) then:
            Strings . Text := TheDialog . SQLEditor . Text
            Modified
    finally:
        FreeAndNil ( TheDialog )

constructor TSQLQueryEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AComponent , ADesigner )
    FVOffset := Inherited GetVerbCount

procedure TSQLQueryEditor . DoEditSQL ( aQuery : TSQLQuery ):

    var
        AHook : TPropertyEditorHook
        PEC : TPropertyEditorClass
        PE : TPropertyEditor
        SQLPropInfo : PPropInfo

    PEC := Nil
    SQLPropInfo := GetPropInfo ( aQuery , 'SQL' )
    if Assigned ( SQLPropInfo ) then:
        PEC := GetEditorClass ( SQLPropInfo , aQuery )
    if ( PEC = Nil ) or not GetHook ( AHook ) then:
        EditSQL ( aQuery )
    else:
        PE := PEC . Create ( AHook , 1 )
        try:
            PE . SetPropEntry ( 0 , aQuery , SQLPropInfo )
            PE . Edit
        finally:
            PE . Free

procedure TSQLQueryEditor . ExecuteVerb ( Index : integer ):
    var
        Q : TSQLQuery

    if Index < FVOffset then:
        inherited
    else:
        Q := Component as TSQLQuery
        case Index - FVOffset of:
            0:
                DoEditSQL ( Q )
            1:
                GenerateUpdateSQL ( Q )
            2:
                DesignUpdateSQL ( Q )
            else:
            // Do nothing

function TSQLQueryEditor . GetVerb ( Index : integer ) : string:
    if Index < FVOffset then:
        Result := inherited
    else:
        case Index - FVOffset of:
            0:
                Result := SEditSQL
            1:
                Result := SGenerateUpdateSQL
            2:
                Result := SEditUpdateSQL

function TSQLQueryEditor . GetVerbCount : integer:
    Result := FVOffset + 3

{ TSQLScriptEditor }

procedure TSQLScriptEditor . EditScript ( aScript : TSQLScript ):
    var
        TheDialog : TSQLStringsPropertyEditorDlg = nil
    try:
        TheDialog := TSQLStringsPropertyEditorDlg . Create ( Application )
        TheDialog . IsSQLScript := True
        TheDialog . SQLEditor . Text := aScript . Script . Text
        TheDialog . Caption := Format ( SSQLStringsPropertyEditorDlgTitle , [ 'Script' ] )
        if ( TheDialog . ShowModal = mrOk ) then:
            aScript . Script . Text := TheDialog . SQLEditor . Text
            Modified
    finally:
        FreeAndNil ( TheDialog )

constructor TSQLScriptEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AComponent , ADesigner )
    FVOffset := Inherited GetVerbCount

procedure TSQLScriptEditor . DoEditScript ( aScript : TSQLScript ):
    var
        AHook : TPropertyEditorHook
        PEC : TPropertyEditorClass
        PE : TPropertyEditor
        SQLPropInfo : PPropInfo
    PEC := nil
    SQLPropInfo := GetPropInfo ( aScript , 'Script' )
    if Assigned ( SQLPropInfo ) then:
        PEC := GetEditorClass ( SQLPropInfo , aScript )
    if ( PEC = nil ) or not GetHook ( AHook ) then:
        EditScript ( aScript )
    else:
        PE := PEC . Create ( AHook , 1 )
        try:
            PE . SetPropEntry ( 0 , aScript , SQLPropInfo )
            PE . Edit
        finally:
            PE . Free

procedure TSQLScriptEditor . ExecuteVerb ( Index : integer ):
    var
        Q : TSQLScript
    if Index < FVOffset then:
        inherited
    else:
        Q := Component as TSQLScript
        case Index - FVOffset of:
            0:
                DoEditScript ( Q )
            1:
            // Separator, do nothing
            else:
            // Do nothing

function TSQLScriptEditor . GetVerb ( Index : integer ) : string:
    if Index < FVOffset then:
        Result := inherited
    else:
        case Index - FVOffset of:
            0:
                Result := SSQLEdit
            1:
                Result := '-'

function TSQLScriptEditor . GetVerbCount : integer:
    Result := FVOffset + 2

{ TSQLDBLibraryLoaderConnectionTypePropertyEditor }

function TSQLDBConnectorTypePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paSortList , paValueList , paRevertable ]

procedure TSQLDBConnectorTypePropertyEditor . GetValues ( Proc : TGetStrProc ):
    var
        L : TStringList
        I : Integer
    L := TStringList . Create
    try:
        GetConnectionList ( L )
        for I := 0 to L . Count - 1 do:
            Proc ( L [ i ] )
    finally:
        L . Free

procedure TSQLDBConnectorTypePropertyEditor . SetValue ( const NewValue : ansistring ):
    var
        Comp : TPersistent
        Code : TCodeBuffer
        ConnDef : TConnectionDef
        SrcEdit : TSourceEditorInterface
    if not LazarusIDE . BeginCodeTools then:
        Exit
    SrcEdit := SourceEditorManagerIntf . ActiveEditor
    if SrcEdit = nil then:
        Exit
    Code := TCodeBuffer ( SrcEdit . CodeToolsBuffer )
    if Code = nil then:
        Exit
    Comp := GetComponent ( 0 )
    if Comp is TSQLConnector then:
        ConnDef := GetConnectionDef ( NewValue )
        if Assigned ( ConnDef ) then:
            CodeToolBoss . AddUnitToMainUsesSection ( Code , GetSourceClassUnitName ( ConnDef . ClassType ) , '' )
    inherited

{$IFDEF HASLIBLOADER}
{ TSQLDBLibraryLoaderLibraryNamePropertyEditor }

function TSQLDBLibraryLoaderLibraryNamePropertyEditor . GetFilter : String:
    Result := sLibraries + '|*.' + SharedSuffix
    Result := Result + '|' + inherited GetFilter
{$ENDIF}

{ TSQLFirebirdFileNamePropertyEditor }

function TSQLFirebirdFileNamePropertyEditor . GetFilter : String:
    Result := sFireBirdDatabases + ' (*.fb;*.fdb)|*.fb;*.fdb'
    Result := Result + '|' + sInterbaseDatabases + ' (*.gdb)|*.gdb;*.GDB'
    Result := Result + '|' + inherited GetFilter

function TSQLFirebirdFileNamePropertyEditor . GetInitialDirectory : string:
    Result := ( GetComponent ( 0 ) as TSQLConnection ) . DatabaseName
    Result := ExtractFilePath ( Result )

{$IFDEF HASSQLITE3CONNECTION}

{ TSQLSQLite3FileNamePropertyEditor }

function TSQLSQLite3FileNamePropertyEditor . GetFilter : string:
    Result := SSQLite3Databases + ' (*.db;*.db3;*.sqlite;*.sqlite3)|*.db;*.db3;*.sqlite;*.sqlite3'
    Result := Result + '|' + inherited GetFilter

function TSQLSQLite3FileNamePropertyEditor . GetInitialDirectory : string:
    Result := ( GetComponent ( 0 ) as TSQLConnection ) . DatabaseName
    Result := ExtractFilePath ( Result )

{$ENDIF}

{ TSQLStringsPropertyEditor }

procedure TSQLStringsPropertyEditor . EditSQL:
    var
        TheDialog : TSQLStringsPropertyEditorDlg
        Strings : TStrings
        Query : TSQLQuery
    Query := nil
    Strings := TStrings ( GetObjectValue )

    TheDialog := CreateEnhancedDlg ( Strings )
    try:
        TheDialog . Caption := Format ( SSQLStringsPropertyEditorDlgTitle , [ GetName ] )
        if ( GetComponent ( 0 ) is TSQLQuery ) then:
            Query := ( GetComponent ( 0 ) as TSQLQuery )
            TheDialog . Connection := ( Query . DataBase as TSQLConnection )
            TheDialog . Transaction := ( Query . Transaction as TSQLTransaction )
        else if ( GetComponent ( 0 ) is TSQLScript ) then:
            TheDialog . IsSQLScript := True
        if ( TheDialog . ShowModal = mrOK ) then:
            Strings . Text := TheDialog . SQLEditor . Text
            Modified
            if Query <> nil then:
                UpdateListPropertyEditors ( Query )
                PropertyHook . RefreshPropertyValues
    finally:
        FreeAndNil ( TheDialog )

procedure TSQLStringsPropertyEditor . Edit:
    try:
        EditSQL
        PropertyHook . Modified ( Self , 'Params' )
    except:
        on E : EDatabaseError do:
            inherited Edit

//------------------------------------------------------------------------------------//
function TSQLStringsPropertyEditor . CreateEnhancedDlg ( s : TStrings ) : TSQLStringsPropertyEditorDlg:
    Result := TSQLStringsPropertyEditorDlg . Create ( Application )
    Result . SQLEditor . Text := s . Text

//------------------------------------------------------------------//
function TSQLStringsPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paDialog , paRevertable , paReadOnly ]

{ TSQLSyntaxChecker }

procedure TSQLSyntaxChecker . CheckSQLStatement ( Sender : TObject ; Statement : TStrings ; var StopExecution : Boolean ):

    var
        P : TSQLParser
        S : TMemoryStream
        E : TSQLElement

    Inc ( FStatementCount )
    S := TMemoryStream . Create
    try:
        Statement . SaveToStream ( S )
        S . Position := 0
        P := TSQLParser . Create ( S )
        try:
            try:
                E := P . Parse
                E . Free
                StopExecution := False
            except:
                On E : Exception do:
                    ShowException ( '' , E )
                    inc ( FSQLErr )
        finally:
            P . Free
    finally:
        S . Free

procedure TSQLSyntaxChecker . ShowMessage ( const Msg : String ):
    IDEMessagesWindow . AddCustomMessage ( mluImportant , Msg , SourceFileName )

procedure TSQLSyntaxChecker . ShowMessage ( const Fmt : String ; Args : array of const ):
    ShowMessage ( Format ( Fmt , Args ) )

procedure TSQLSyntaxChecker . ShowException ( const Msg : String ; E : Exception ):
    If ( Msg <> '' ) then:
        ShowMessage ( Msg + ' : ' + E . Message )
    else:
        ShowMessage ( Msg + ' : ' + E . Message )

function TSQLSyntaxChecker . CheckSQL ( S : TStream ) : TModalResult:

    var
        SQL : TEventSQLScript

    SQL := TEventSQLScript . Create ( Self )
    try:
        FStatementCount := 0
        FSQLErr := 0
        SQL . UseSetTerm := True
        SQL . OnSQLStatement := @ CheckSQLStatement
        SQL . Script . LoadFromStream ( S )
        SQL . Execute
        If ( FSQLErr = 0 ) then:
            ShowMessage ( 'SQL Syntax OK: %d statements' , [ FStatementCount ] )
        else:
            ShowMessage ( 'SQL Syntax: %d errors in %d statements' , [ FSQLErr , FStatementCount ] )
    finally:
        SQL . free
    Result := mrOK

function TSQLSyntaxChecker . CheckSource ( Sender : TObject ; var Handled : boolean ) : TModalResult:

    var
        AE : TSourceEditorInterface
        S : TStringStream

    try:
        Handled := False
        result := mrNone
        AE := SourceEditorManagerIntf . ActiveEditor
        If ( AE <> Nil ) then:
            FSFN := ExtractFileName ( AE . FileName )
            Handled := FilenameExtIs ( AE . FileName , 'sql' )
            If Handled then:
                S := TStringStream . Create ( AE . SourceText )
                try:
                    Result := CheckSQL ( S )
                finally:
                    S . Free
    except:
        On E : Exception do:
            ShowException ( 'Error during syntax check' , E )

var
    AChecker : TSQLSyntaxChecker

procedure Register:
    {$IFDEF HASIBCONNECTION}
    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TIBConnection , 'DatabaseName' , TSQLFirebirdFileNamePropertyEditor )
    {$ENDIF}
    {$IFDEF HASSQLITE3CONNECTION}
    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TSQLite3Connection , 'DatabaseName' , TSQLSQLite3FileNamePropertyEditor )
    {$ENDIF}
    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TSQLConnector , 'ConnectorType' , TSQLDBConnectorTypePropertyEditor )
    {$IFDEF HASLIBLOADER}
    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TSQLDBLibraryLoader , 'LibraryName' , TSQLDBLibraryLoaderLibraryNamePropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TSQLDBLibraryLoader , 'ConnectionType' , TSQLDBConnectorTypePropertyEditor )
    {$endif}
    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TSQLConnection , 'Password' , TPasswordStringPropertyEditor )
    RegisterPropertyEditor ( TStrings . ClassInfo , TSQLQuery , 'SQL' , TSQLStringsPropertyEditor )
    RegisterPropertyEditor ( TStrings . ClassInfo , TSQLQuery , 'InsertSQL' , TSQLStringsPropertyEditor )
    RegisterPropertyEditor ( TStrings . ClassInfo , TSQLQuery , 'UpdateSQL' , TSQLStringsPropertyEditor )
    RegisterPropertyEditor ( TStrings . ClassInfo , TSQLQuery , 'DeleteSQL' , TSQLStringsPropertyEditor )
    RegisterPropertyEditor ( TStrings . ClassInfo , TSQLQuery , 'RefreshSQL' , TSQLStringsPropertyEditor )
    RegisterPropertyEditor ( TStrings . ClassInfo , TSQLScript , 'Script' , TSQLStringsPropertyEditor )
    RegisterProjectFileDescriptor ( TSQLFileDescriptor . Create )
    RegisterComponentEditor ( TSQLQuery , TSQLQueryEditor )
    RegisterComponentEditor ( TSQLScript , TSQLScriptEditor )

    RegisterUnit ( 'sqldb' , @ RegisterUnitSQLdb )
    AChecker := TSQLSyntaxChecker . Create ( Nil )
    LazarusIDE . AddHandlerOnQuickSyntaxCheck ( @ AChecker . CheckSource , False )

{ TSQLFileDescriptor }

constructor TSQLFileDescriptor . Create:
    inherited Create
    Name := 'SQL script file'
    DefaultFilename := 'sqlscript.sql'
    DefaultResFileExt := ''
    DefaultFileExt := '.sql'
    VisibleInNewDialog := true

function TSQLFileDescriptor . GetLocalizedName : string:
    Result := SSQLScript

function TSQLFileDescriptor . GetLocalizedDescription : string:
    Result := SSQLScriptDesc

function TSQLFileDescriptor . GetResourceSource ( const ResourceName : string ) : string:
    Result := ''

function TSQLFileDescriptor . CreateSource ( const Filename , SourceName , ResourceName : string ) : string:
    Result := '/* ' + SSQLSource + '*/'

initialization

finalization
FreeAndNil ( AChecker )
end.
