{
 **********************************************************************
  See the file COPYING.FPC, included in this distribution,
  for details about the license.
 **********************************************************************

  Register the Paradox component

  Copyright (C) 2008, Michael Van Canneyt michael@freepascal.org

}
unit regparadox

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , propedits , lresources , LazarusPackageIntf , paradox

type
    TParadoxFileNamePropertyEditor = class ( TFileNamePropertyEditor ):
        public
        function GetFilter : String; override;
        function GetInitialDirectory : string; override;

    TParadoxBlobFileNamePropertyEditor = class ( TFileNamePropertyEditor ):
        public
        function GetFilter : String; override;
        function GetInitialDirectory : string; override;

procedure register

implementation

{$R regparadox.res}

resourcestring
    SParadoxFiles = 'Paradox files'
    SParadoxBlobFiles = 'Paradox blob files'

    { TParadoxFileNamePropertyEditor }

function TParadoxFileNamePropertyEditor . GetFilter : String:
    Result := SParadoxFiles + ' (*.db)|*.db'
    Result := Result + '|' + inherited GetFilter

function TParadoxFileNamePropertyEditor . GetInitialDirectory : string:
    Result := ( GetComponent ( 0 ) as TParadox ) . FileName
    Result := ExtractFilePath ( Result )

{ TParadoxBlobFileNamePropertyEditor }

function TParadoxBlobFileNamePropertyEditor . GetFilter : String:
    Result := SParadoxBlobFiles + ' (*.mb)|*.mb'
    Result := Result + '|' + inherited GetFilter

function TParadoxBlobFileNamePropertyEditor . GetInitialDirectory : string:
    Result := ( GetComponent ( 0 ) as TParadox ) . BlobFileName
    Result := ExtractFilePath ( Result )

procedure registerunitparadox:

    Registercomponents ( 'Data Access' , [ TParadox ] )

procedure register:

    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TParadox , 'FileName' , TParadoxFileNamePropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TParadox , 'BlobFileName' , TParadoxBlobFileNamePropertyEditor )
    RegisterUnit ( 'paradox' , @ RegisterUnitParadox )

end.
