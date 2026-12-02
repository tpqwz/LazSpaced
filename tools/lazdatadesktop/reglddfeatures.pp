unit reglddfeatures

{
  Adding support for new connection types requires implementing a Data Dictionary for your connection type
  see fcl-db/src/datadict for many implementations.
  When done so, add the unit to the uses clause in the implementation, register it in RegisterDDEngines
  and likely add a connection callback to RegisterConnectionCallBacks.
}

{$mode objfpc}
{$H+}

interface

// DBF
// Data dictionary support for database types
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
// Descendents for all classes
// code generators
// data Export
uses fpdddbf , {$IFDEF VER3_3} fpddfb , fpddmysql40 , fpddmysql41 , fpddmysql50 , fpddmysql51 , fpddmysql55 , fpddmysql56 , fpddmysql57 , fpddmysql80 , fpddoracle , fpddpq , fpddsqlite3 , fpddodbc , fpddmssql , {$ELSE} fpddWrappers , {$ENDIF} fpcgfieldmap , fpcgtypesafedataset , fpcgSQLConst , fpcgdbcoll , fpcgCreateDBF , fpcgtiOPF , fpstdExports , fpxmlxsdexport , fpdbexport

procedure registerengines
procedure RegisterExportFormats

implementation

procedure RegisterExportFormats:

    RegisterXMLXSDExportFormat
    RegisterStdFormats

procedure registerengines:

    RegisterFBDDEngine
    RegisterMySQL40DDEngine
    RegisterMySQL41DDEngine
    RegisterMySQL50DDEngine
    RegisterMySQL51DDEngine
    RegisterMySQL55DDEngine
    RegisterMySQL56DDEngine
    RegisterMySQL57DDEngine
    RegisterMySQL80DDEngine
    RegisterOracleDDEngine
    RegisterPostgreSQLDDengine
    RegisterSQLite3DDEngine
    RegisterODBCDDengine
    RegisterMSSQLDDEngine

end.
