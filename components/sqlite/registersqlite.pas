{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit registersqlite

{$Mode ObjFpc}
{$H+}

interface

uses Classes , SysUtils , LResources , LazarusPackageIntf , PropEdits , ComponentEditors , sqliteds , SqliteComponentEditor

procedure Register

implementation

{$R sqliteicon.res}

procedure RegisterUnitSqliteds:
    RegisterComponents ( 'Data Access' , [ TSqliteDataset ] )

procedure Register:

    RegisterUnit ( 'sqliteds' , @ RegisterUnitSqliteds )
    RegisterComponentEditor ( TSqliteDataset , TSqliteEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TSqliteDataset , 'FileName' , TFileNamePropertyEditor )

end.
