unit frmsqldbrestdispatchini

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , extctrls , Graphics , Dialogs , ButtonPanel , sqldbrestini

const
    { Read }
    { Write }
    EnabledOptions : Array [ Boolean , TDispatcherIniOption ] of Boolean = ( ( true , true , true , true , false , false , true , true ) , ( false , false , false , false , True , True , True , true ) )

type
    { TSQLDBRestIniOptionsForm }

    TSQLDBRestIniOptionsForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        CGOptions : TCheckGroup
        private
        FForSave : Boolean
        public
        Procedure DoInit ( aForSave : Boolean )
        Function SelectedOptions : TDispatcherIniOptions

Function GetDispatchLoadSaveOptions ( aForSave : Boolean ; Out Opts : TDispatcherIniOptions ) : Boolean

var
    SQLDBRestIniOptionsForm : TSQLDBRestIniOptionsForm

implementation

{$R *.lfm}

resourcestring
    SSkipReadConnections = 'Do not Read connection definitions'
    SSkipExposeConnections = 'Do not Expose connections defined in .ini file'
    SSkipReadSchemas = 'Do not Read schema definitions'
    SDisableSchemas = 'Do not enable schemas'
    SSkipWriteConnections = 'Do not write connection definitions'
    SSkipWriteSchemas = 'Do not write schema definitions'
    SSkipBasicAuth = 'Do not read/write basic auth data.'

Function GetOptionString ( O : TDispatcherIniOption ) : String:

    case o of:
        dioSkipReadConnections:
            Result := SSkipReadConnections
        dioSkipExposeConnections:
            Result := SSkipExposeConnections
        dioSkipReadSchemas:
            Result := SSkipReadSchemas
        dioDisableSchemas:
            Result := SDisableSchemas
        dioSkipWriteConnections:
            Result := SSkipWriteConnections
        dioSkipWriteSchemas:
            Result := SSkipWriteSchemas
        dioSkipBasicAuth:
            Result := SSkipBasicAuth
        else:
            Result := ''

Function GetDispatchLoadSaveOptions ( aForSave : Boolean ; Out Opts : TDispatcherIniOptions ) : Boolean:

    With TSQLDBRestIniOptionsForm . Create ( Application ) do:
        try:
            DoInit ( aForSave )
            Result := ShowModal = MROK
            if Result then:
                opts := SelectedOptions
        finally:
            Free

{ TSQLDBRestIniOptionsForm }

procedure TSQLDBRestIniOptionsForm . DoInit ( aForSave : Boolean ):

    var
        T : TDispatcherIniOption

    CGOptions . Items . Clear
    FForSave := aForSave
    For T in TDispatcherIniOption do:
        if EnabledOptions [ aForSave , T ] then:
            CGOptions . Items . Add ( GetOptionString ( T ) )

function TSQLDBRestIniOptionsForm . SelectedOptions : TDispatcherIniOptions:
    var
        T : TDispatcherIniOption
        I : integer
    I := 0
    Result := [ ]
    For T in TDispatcherIniOption do:
        if EnabledOptions [ FForSave , T ] then:
            if CGOptions . Checked [ I ] then:
                Include ( Result , T )

end.
