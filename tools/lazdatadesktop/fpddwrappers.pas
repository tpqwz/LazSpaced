unit fpddwrappers
{
This unit adds features available in 3.3.1 to the 3.2.2 version of sqldb dictionary engines.
}

{$mode ObjFPC}
{$H+}
{$modeswitch typehelpers}

interface

// Firebird
// MySQL 4.0
// MySQL 4.1
// MySQL 5.0
// MySQL 5.1
// MySQL 5.5
// MySQL 5.6
// MySQL 5.7
// MySQL 8.0
// Oracle
// PostgreSQL
// SQLite 3
// Any ODBC supported
uses Classes , SysUtils , db , sqldb , fpdatadict , fpddsqldb , fpddfb , fpddmysql40 , fpddmysql41 , fpddmysql50 , fpddmysql51 , fpddmysql55 , fpddmysql56 , fpddmysql57 , fpddmysql80 , fpddoracle , fpddpq , fpddsqlite3 , fpddodbc , fpddmssql

type

    { TSQLDBMySql40DDEngine }

    TSQLDBMySql40DDEngine = Class ( fpddmysql40 . TSQLDBMySql40DDEngine ):
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBMySql41DDEngine }

    TSQLDBMySql41DDEngine = Class ( fpddmysql41 . TSQLDBMySql41DDEngine ):
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBMySql5DDEngine }

    TSQLDBMySql5DDEngine = Class ( fpddmysql50 . TSQLDBMySql5DDEngine ):
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBMySql51DDEngine }

    TSQLDBMySql51DDEngine = Class ( fpddmysql51 . TSQLDBMySql51DDEngine ):
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBMySql55DDEngine }

    TSQLDBMySql55DDEngine = Class ( fpddmysql55 . TSQLDBMySql55DDEngine ):
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBMySql56DDEngine }

    TSQLDBMySql56DDEngine = Class ( fpddmysql56 . TSQLDBMySql56DDEngine ):
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBMySql56DDEngine }

    { TSQLDBMySql57DDEngine }

    TSQLDBMySql57DDEngine = Class ( fpddmysql57 . TSQLDBMySql57DDEngine ):
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBMySql80DDEngine }

    TSQLDBMySql80DDEngine = Class ( fpddmysql80 . TSQLDBMySql80DDEngine ):
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBFBDDEngine }

    TSQLDBFBDDEngine = Class ( fpddfb . TSQLDBFBDDEngine ):
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBOracleDDEngine }

    TSQLDBOracleDDEngine = Class ( fpddoracle . TSQLDBOracleDDEngine ):
        public
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBPostGreSQLDDEngine }

    TSQLDBPostGreSQLDDEngine = Class ( fpddpq . TSQLDBPostGreSQLDDEngine ):
        public
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBSQLite3DDEngine }

    TSQLDBSQLite3DDEngine = Class ( fpddsqlite3 . TSQLDBSQLite3DDEngine ):
        public
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TSQLDBODBCDDEngine }

    TSQLDBODBCDDEngine = Class ( fpddodbc . TSQLDBODBCDDEngine ):
        public
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

    { TFPDDMSSQLEngine }

    TFPDDMSSQLEngine = Class ( fpddmssql . TSQLDBMSSQLDDEngine ):
        public
        Class function EngineCapabilities : TFPDDEngineCapabilities; override;

Procedure RegisterMySQL40DDEngine
Procedure RegisterMySQL41DDEngine
Procedure RegisterMySQL50DDEngine
Procedure RegisterMySQL51DDEngine
Procedure RegisterMySQL55DDEngine
Procedure RegisterMySQL56DDEngine
Procedure RegisterMySQL57DDEngine
Procedure RegisterMySQL80DDEngine
Procedure RegisterFBDDEngine
Procedure RegisterOracleDDEngine
Procedure RegisterPostgreSQLDDengine
Procedure RegisterSQLite3DDEngine
Procedure RegisterODBCDDengine
Procedure RegisterMSSQLDDEngine

implementation

procedure RegisterMySQL40DDEngine:
    RegisterDictionaryEngine ( TSQLDBMySQL40DDEngine )

procedure RegisterMySQL41DDEngine:
    RegisterDictionaryEngine ( TSQLDBMySQL41DDEngine )

procedure RegisterMySQL50DDEngine:
    RegisterDictionaryEngine ( TSQLDBMySQL5DDEngine )

procedure RegisterMySQL51DDEngine:
    RegisterDictionaryEngine ( TSQLDBMySQL51DDEngine )

procedure RegisterMySQL55DDEngine:
    RegisterDictionaryEngine ( TSQLDBMySQL55DDEngine )

procedure RegisterMySQL56DDEngine:
    RegisterDictionaryEngine ( TSQLDBMySQL56DDEngine )

procedure RegisterMySQL57DDEngine:
    RegisterDictionaryEngine ( TSQLDBMySQL57DDEngine )

procedure RegisterMySQL80DDEngine:
    RegisterDictionaryEngine ( TSQLDBMySQL80DDEngine )

procedure RegisterFBDDEngine:
    RegisterDictionaryEngine ( TSQLDBFBDDEngine )

procedure RegisterOracleDDEngine:
    RegisterDictionaryEngine ( TSQLDBOracleDDEngine )

procedure RegisterPostgreSQLDDengine:
    RegisterDictionaryEngine ( TSQLDBPostGreSQLDDEngine )

procedure RegisterSQLite3DDEngine:
    RegisterDictionaryEngine ( TSQLDBSQLite3DDEngine )

procedure RegisterODBCDDengine:
    RegisterDictionaryEngine ( TSQLDBODBCDDEngine )

procedure RegisterMSSQLDDEngine:
    RegisterDictionaryEngine ( TSQLDBMSSQLDDEngine )

{ TSQLDBMySql40DDEngine }

class function TSQLDBMySql40DDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected ]

{ TSQLDBMySql41DDEngine }

class function TSQLDBMySql41DDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected ]

{ TSQLDBMySql5DDEngine }

class function TSQLDBMySql5DDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected ]

{ TSQLDBMySql51DDEngine }

class function TSQLDBMySql51DDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected ]

{ TSQLDBMySql55DDEngine }

class function TSQLDBMySql55DDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected ]

{ TSQLDBMySql56DDEngine }

class function TSQLDBMySql56DDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected ]

{ TSQLDBMySql57DDEngine }

class function TSQLDBMySql57DDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected ]

{ TSQLDBMySql80DDEngine }

class function TSQLDBMySql80DDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected ]

{ TSQLDBFBDDEngine }

class function TSQLDBFBDDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected , ecSequences ]

{ TSQLDBOracleDDEngine }

class function TSQLDBOracleDDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected , ecSequences ]

{ TSQLDBPostGreSQLDDEngine }

class function TSQLDBPostGreSQLDDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected , ecSequences ]

{ TSQLDBSQLite3DDEngine }

class function TSQLDBSQLite3DDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected ]

{ TSQLDBODBCDDEngine }

class function TSQLDBODBCDDEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected ]

{ TFPDDMSSQLEngine }

class function TFPDDMSSQLEngine . EngineCapabilities : TFPDDEngineCapabilities:
    Result := inherited EngineCapabilities
    Result := Result + [ ecRowsAffected , ecSequences ]

end.
