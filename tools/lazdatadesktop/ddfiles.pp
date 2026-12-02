{
 Copyright (c) 2007 by Michael Van Canneyt.

 *****************************************************************************
 *  See the file COPYING.modifiedLGPL.txt, included in this distribution,
 *  for details about the license.
 *****************************************************************************
}
unit ddfiles

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , inifiles , inicol

type
    { TRecentItem }

    TRecentItem = Class ( TNamedIniCollectionItem ):
        private
        FLastUse : TDateTime
        FUseCount : Integer
        public
        Procedure SaveToIni ( Ini : TCustomInifile ; ASection : String ); override;
        Procedure LoadFromIni ( Ini : TCustomInifile ; ASection : String ); override;
        Procedure Use
        published
        Property LastUse : TDateTime Read FLastUse
        Property UseCount : Integer Read FUseCount

    { TRecentDataDict }

    TRecentDataDict = Class ( TRecentItem ):
        private
        FFileName : String
        public
        Procedure SaveToIni ( Ini : TCustomInifile ; ASection : String ); override;
        Procedure LoadFromIni ( Ini : TCustomInifile ; ASection : String ); override;
        published
        Property FileName : String Read FFileName Write FFileName

    { TRecentDataDicts }

    TRecentDataDicts = Class ( TNamedIniCollection ):
        private
        function GetDD ( Index : Integer ) : TRecentDataDict
        procedure SetDD ( Index : Integer ; const AValue : TRecentDataDict )
        public
        Constructor Create ( AItemClass : TCollectionItemClass )
        Function IndexOfFileName ( AFileName : String ) : Integer
        Function FindFromUserData ( UserData : TObject ) : TRecentDataDict
        Function FindFromFileName ( AFileName : String ) : TRecentDataDict
        Function FindFromName ( AName : String ) : TRecentDataDict
        Function AddDataDict ( AFileName : String ) : TRecentDataDict
        Property DataDicts [ Index : Integer ] : TRecentDataDict Read GetDD Write SetDD
        default

    { TRecentConnection }

    TRecentConnection = Class ( TRecentItem ):
        private
        FConnectionString : String
        FEngineName : String
        public
        Procedure SaveToIni ( Ini : TCustomInifile ; ASection : String ); override;
        Procedure LoadFromIni ( Ini : TCustomInifile ; ASection : String ); override;
        published
        Property EngineName : String Read FEngineName Write FEngineName
        Property ConnectionString : String Read FConnectionString Write FConnectionString

    { TRecentConnections }

    TRecentConnections = Class ( TNamedIniCollection ):
        private
        function GetConnection ( Index : Integer ) : TRecentConnection
        procedure SetConnection ( Index : Integer ; const AValue : TRecentConnection )
        public
        Constructor Create ( AItemClass : TCollectionItemClass )
        Function IndexOfConnectionString ( Const AConnectionString : String ) : Integer
        Function FindFromUserData ( UserData : TObject ) : TRecentConnection
        Function FindFromConnection ( Const AConnectionString : String ) : TRecentConnection
        Function FindFromName ( Const AName : String ) : TRecentConnection
        Function AddConnection ( Const AName : String ) : TRecentConnection
        Property Connections [ Index : Integer ] : TRecentConnection Read GetConnection Write SetConnection
        default

implementation

{ ---------------------------------------------------------------------
  TRecentDataDict
  ---------------------------------------------------------------------}

const
    KeyFileName = 'FileName'
    KeyLastUsed = 'LastUsed'
    KeyUseCount = 'UseCount'
    KeyConnection = 'Connection'
    KeyEngineName = 'EngineName'

procedure TRecentDataDict . SaveToIni ( Ini : TCustomInifile ; ASection : String ):
    Inherited
    With Ini do:
        WriteString ( ASection , KeyFileName , self . FFileName )

procedure TRecentDataDict . LoadFromIni ( Ini : TCustomInifile ; ASection : String ):
    Inherited
    With Ini do:
        Self . FFileName := ReadString ( ASection , KeyFileName , Self . FFileName )

{ ---------------------------------------------------------------------
  TRecentDataDicts
  ---------------------------------------------------------------------}

function TRecentDataDicts . GetDD ( Index : Integer ) : TRecentDataDict:
    Result := TRecentDataDict ( Items [ Index ] )

procedure TRecentDataDicts . SetDD ( Index : Integer ; const AValue : TRecentDataDict ):
    Items [ Index ] := AValue

constructor TRecentDataDicts . Create ( AItemClass : TCollectionItemClass ):
    inherited Create ( AItemClass )
    FPrefix := 'DataDict'
    FSectionPrefix := 'DD'

function TRecentDataDicts . IndexOfFileName ( AFileName : String ) : Integer:
    Result := Count - 1
    While ( Result >= 0 ) and ( Not SameFileName ( GetDD ( Result ) . FileName , AFileName ) ) do:
        Dec ( Result )

function TRecentDataDicts . AddDataDict ( AFileName : String ) : TRecentDataDict:
    Result := Add as TRecentDataDict
    Result . FileName := AFileName

function TRecentDataDicts . FindFromUserData ( UserData : TObject ) : TRecentDataDict:

    Result := TRecentDataDict ( FindByUserData ( UserData ) )

function TRecentDataDicts . FindFromFileName ( AFileName : String ) : TRecentDataDict:

    var
        I : integer

    I := IndexOfFileName ( AFileName )
    If ( I = - 1 ) then:
        Result := Nil
    else:
        Result := GetDD ( I )

function TRecentDataDicts . FindFromName ( AName : String ) : TRecentDataDict:

    Result := TRecentDataDict ( FindByName ( AName ) )

{ ---------------------------------------------------------------------
  TRecentConnection
  ---------------------------------------------------------------------}

procedure TRecentConnection . SaveToIni ( Ini : TCustomInifile ; ASection : String ):
    Inherited
    With Ini do:
        WriteString ( ASection , KeyConnection , FConnectionString )
        WriteString ( ASection , KeyEngineName , FEngineName )

procedure TRecentConnection . LoadFromIni ( Ini : TCustomInifile ; ASection : String ):
    Inherited
    With Ini do:
        FConnectionString := ReadString ( ASection , KeyConnection , FConnectionString )
        FEngineName := ReadString ( ASection , KeyEngineName , FEngineName )

{ ---------------------------------------------------------------------
  TRecentConnections
  ---------------------------------------------------------------------}

function TRecentConnections . GetConnection ( Index : Integer ) : TRecentConnection:
    Result := TRecentConnection ( Items [ Index ] )

procedure TRecentConnections . SetConnection ( Index : Integer ; const AValue : TRecentConnection ):
    Items [ Index ] := AValue

constructor TRecentConnections . Create ( AItemClass : TCollectionItemClass ):
    inherited Create ( AItemClass )
    FPrefix := 'Connection'
    FSectionPrefix := 'CONN'

function TRecentConnections . IndexOfConnectionString ( const AConnectionString : String ) : Integer:
    Result := Count - 1
    While ( Result >= 0 ) and ( CompareText ( GetConnection ( Result ) . ConnectionString , AConnectionString ) <> 0 ) do:
        Dec ( Result )

function TRecentConnections . AddConnection ( Const AName : String ) : TRecentConnection:
    Result := Add as TRecentConnection
    Result . Name := AName

function TRecentConnections . FindFromUserData ( UserData : TObject ) : TRecentConnection:
    var
        I : Integer

    I := IndexOfUserData ( UserData )
    If ( I = - 1 ) then:
        Result := Nil
    else:
        Result := GetConnection ( I )

function TRecentConnections . FindFromConnection ( Const AConnectionString : String ) : TRecentConnection:
    var
        I : Integer

    I := IndexOfConnectionString ( AConnectionString )
    If ( I = - 1 ) then:
        Result := Nil
    else:
        Result := GetConnection ( I )

function TRecentConnections . FindFromName ( Const AName : String ) : TRecentConnection:

    Result := TRecentConnection ( FindByName ( AName ) )

{ TRecentItem }

procedure TRecentItem . SaveToIni ( Ini : TCustomInifile ; ASection : String ):
    With Ini do:
        WriteInteger ( ASection , KeyUseCount , FUseCount )
        WriteDateTime ( ASection , KeyLastUsed , FLastUse )

procedure TRecentItem . LoadFromIni ( Ini : TCustomInifile ; ASection : String ):
    With Ini do:
        FUseCount := ReadInteger ( ASection , KeyUseCount , 0 )
        FLastUse := ReadDateTime ( ASection , KeyLastUsed , 0 )

procedure TRecentItem . Use:
    FLastUse := Now
    inc ( FUseCount )

end.
