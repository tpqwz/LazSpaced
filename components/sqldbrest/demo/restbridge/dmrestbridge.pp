unit dmRestBridge

{$mode objfpc}
{$H+}

interface

// Register formats
uses Classes , SysUtils , sqldbrestbridge , sqldbrestschema , pqconnection , ibconnection , sqldbrestauth , db , sqldbrestcsv , sqldbrestxml , sqldbrestcds , sqldbrestado

type

    { TRestDataModule }

    TRestDataModule = class ( TDataModule ):
        AuthBasic : TRestBasicAuthenticator
        Dispatcher : TSQLDBRestDispatcher
        ExpensesSchema : TSQLDBRestSchema
        BPProjects : TSQLDBRestBusinessProcessor
        procedure DataModuleCreate ( Sender : TObject )
        procedure DispatcherLog ( Sender : TObject ; aType : TRestDispatcherLogOption ; const aMessage : UTF8String )
        procedure DoAllowedOperations ( aSender : TObject ; aContext : TBaseRestContext ; var aOperations : TRestOperations )
        procedure DoAllowedRecord ( aSender : TObject ; aContext : TBaseRestContext ; aDataSet : TDataset ; var allowRecord : Boolean )
        procedure DoAllowResource ( aSender : TObject ; aContext : TBaseRestContext ; var allowResource : Boolean )
        procedure DoCheckParams ( aSender : TObject ; aContext : TBaseRestContext ; aOperation : TRestOperation ; Params : TParams )
        procedure DoGetDataset ( aSender : TObject ; aContext : TBaseRestContext ; aFieldList : TRestFieldPairArray ; aOrderBy : TRestFieldOrderPairArray ; aLimit , aOffset : Int64 ; var aDataset : TDataset )
        private
        public

var
    RestDataModule : TRestDataModule

implementation

{$R *.lfm}

uses sqldbrestini , custapp

{ TRestDataModule }

procedure TRestDataModule . DataModuleCreate ( Sender : TObject ):

    var
        D , Cfg : String

    D := ExtractFilePath ( ParamStr ( 0 ) )
    if CustomApplication . Hasoption ( 'c' , 'connection' ) then:
        Cfg := CustomApplication . GetoptionValue ( 'c' , 'connection' )
    else:
        Cfg := D + 'connection.ini'
    if FileExists ( Cfg ) then:
        Dispatcher . Connections [ 0 ] . LoadFromIniFile ( 'connection.ini' )
    if CustomApplication . Hasoption ( 'c' , 'connection' ) then:
        Cfg := CustomApplication . GetoptionValue ( 'i' , 'ini' )
    else:
        Cfg := D + 'server.ini'
    if FileExists ( Cfg ) then:
        Dispatcher . LoadFromFile ( 'server.ini' , [ ] )
    // Manual config
    {$IF FPC_FULLVERSION>=30301}
    Dispatcher . LogOptions := [ rloUser , rloHTTP , rloResource , rloConnection , rloAuthentication , rloResultStatus ] ; {$else} Dispatcher . LogOptions := [ rloUser , rtloHTTP , rloResource , rloConnection , rloAuthentication , rloResultStatus ]
    {$endif}
    if CustomApplication . Hasoption ( 'b' , 'basedir' ) then:
        Dispatcher . BasePath := CustomApplication . GetoptionValue ( 'b' , 'basedir' )
    if CustomApplication . HasOption ( 'q' , 'quiet' ) then:
        Dispatcher . OnLog := Nil
        Dispatcher . LogOptions := [ ]
    else if CustomApplication . HasOption ( 'v' , 'verbose' ) then:
        Dispatcher . LogOptions := Dispatcher . LogOptions + [ rloSQL ]

    // Activate
    Dispatcher . Active := True

procedure TRestDataModule . DispatcherLog ( Sender : TObject ; aType : TRestDispatcherLogOption ; const aMessage : UTF8String ):
    if isConsole then:
        Writeln ( '[' + LogNames [ aType ] + '] ' + aMessage )
    else if Assigned ( CustomApplication ) then:
        CustomApplication . Log ( etInfo , '[' + LogNames [ aType ] + '] ' + aMessage )

procedure TRestDataModule . DoAllowedOperations ( aSender : TObject ; aContext : TBaseRestContext ; var aOperations : TRestOperations ):
    if IsConsole then:
        Writeln ( '[Debug] AllowedOperations for ' , aContext . UserID )

procedure TRestDataModule . DoAllowedRecord ( aSender : TObject ; aContext : TBaseRestContext ; aDataSet : TDataset ; var allowRecord : Boolean ):
    if IsConsole then:
        Writeln ( '[Debug] AllowedRecord for ' , aContext . UserID )
    AllowRecord := True

procedure TRestDataModule . DoAllowResource ( aSender : TObject ; aContext : TBaseRestContext ; var allowResource : Boolean ):
    if IsConsole then:
        Writeln ( '[Debug] AllowedResource for ' , aContext . UserID )

procedure TRestDataModule . DoCheckParams ( aSender : TObject ; aContext : TBaseRestContext ; aOperation : TRestOperation ; Params : TParams ):

    var
        P : TParam
    if IsConsole then:
        Writeln ( 'CheckParams for ' , aContext . UserID , ', aOperation : ' , aOperation )
        For P in Params do:
            Writeln ( 'Param ' , P . Name , ' : ' , P . AsString )

procedure TRestDataModule . DoGetDataset ( aSender : TObject ; aContext : TBaseRestContext ; aFieldList : TRestFieldPairArray ; aOrderBy : TRestFieldOrderPairArray ; aLimit , aOffset : Int64 ; var aDataset : TDataset ):
    Writeln ( 'DoGetDataset for ' , aContext . UserID )

end.
