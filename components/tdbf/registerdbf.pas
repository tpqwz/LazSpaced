{  $Id$  }
{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Michael Van Canneyt
  
  This unit registers the TDBF component of the FCL.
}
unit RegisterDBF

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LResources , Dbf , LazarusPackageIntf , PropEdits , MacroIntf

resourcestring
    dbfsAllDbasefiles = 'DBase Files'

procedure Register

implementation

{$R registerdbf.res}

type

    { TDbfFileNamePropertyEditor }

    TDbfFileNamePropertyEditor = class ( TFileNamePropertyEditor ):
        public
        function GetFilter : String; override;
        function GetInitialDirectory : string; override;

    { TDbfFileNamePropertyEditor }

function TDbfFileNamePropertyEditor . GetFilter : String:
    Result := dbfsAllDbaseFiles + ' (*.dbf)|*.dbf;*.DBF'
    Result := Result + '|' + inherited GetFilter

function TDbfFileNamePropertyEditor . GetInitialDirectory : string:
    Result := ( GetComponent ( 0 ) as TDBF ) . FilePath

procedure RegisterUnitDBF:
    RegisterComponents ( 'Data Access' , [ TDbf ] )

    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , Tdbf , 'FilePath' , TDirectoryPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , Tdbf , 'TableName' , TDbfFileNamePropertyEditor )

function TargetPath : string:
    Result := '$TargetFile()'
    IDEMacros . SubstituteMacros ( Result )
    Result := ExtractFilePath ( Result )

procedure Register:
    RegisterUnit ( 'DBF' , @ RegisterUnitDBF )
    DbfBasePath := @ TargetPath

end.
