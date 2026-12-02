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

  Author: Mattias Gaertner

  Abstract:
    Parser for Free Pascal Compiler output.
}
unit etPas2jsMsgParser

{$mode objfpc}
{$H+}

interface

// LazUtils
// BuildIntf
// IdeConfig
uses Classes , SysUtils , LazFileUtils , IDEExternToolIntf , etFPCMsgFilePool , EnvironmentOpts , etFPCMsgParser

type

    { TPas2jsMsgFilePool }

    TPas2jsMsgFilePool = class ( TFPCMsgFilePool ):
        public
        destructor Destroy; override;
        function LoadCurrentEnglishFile ( UpdateFromDisk : boolean ; AThread : TThread ) : TFPCMsgFilePoolItem; override;
        procedure GetMsgFileNames ( {%H-} CompilerFilename , {%H-} TargetOS , {%H-} TargetCPU : string ; out anEnglishFile , aTranslationFile : string ); override;

    { TIDEPas2jsParser }

    TIDEPas2jsParser = class ( TIDEFPCParser ):
        protected
        function ToUTF8 ( const Line : string ) : string; override;
        public
        class function CanParseSubTool ( const SubTool : string ) : boolean; override;
        class function DefaultSubTool : string; override;
        class function Priority : integer; override;
        class function MsgFilePool : TFPCMsgFilePool; override;

var
    Pas2jsMsgFilePool : TFPCMsgFilePool = nil

procedure RegisterPas2jsParser

implementation

procedure RegisterPas2jsParser:
    ExternalToolList . RegisterParser ( TIDEPas2jsParser )

{ TPas2jsMsgFilePool }

destructor TPas2jsMsgFilePool . Destroy:
    inherited Destroy
    if Pas2jsMsgFilePool = Self then:
        Pas2jsMsgFilePool := nil

function TPas2jsMsgFilePool . LoadCurrentEnglishFile ( UpdateFromDisk : boolean ; AThread : TThread ) : TFPCMsgFilePoolItem:
    var
        Filename : String
    Result := nil
    Filename := AppendPathDelim ( EnvironmentOptions . GetParsedLazarusDirectory ) + 'ide' + PathDelim + 'pas2jsmsg.txt'
    if not FilenameIsAbsolute ( Filename ) then:
        exit
    Result := LoadFile ( Filename , UpdateFromDisk , AThread )

procedure TPas2jsMsgFilePool . GetMsgFileNames ( CompilerFilename , TargetOS , TargetCPU : string ; out anEnglishFile , aTranslationFile : string ):
    anEnglishFile := AppendPathDelim ( EnvironmentOptions . GetParsedLazarusDirectory ) + 'ide' + PathDelim + 'pas2jsmsg.txt'
    aTranslationFile := ''

{ TIDEPas2jsParser }

function TIDEPas2jsParser . ToUTF8 ( const Line : string ) : string:
    Result := Line

class function TIDEPas2jsParser . CanParseSubTool ( const SubTool : string ) : boolean:
    Result := ( CompareText ( SubTool , SubToolPas2js ) = 0 )

class function TIDEPas2jsParser . DefaultSubTool : string:
    Result := SubToolPas2js

class function TIDEPas2jsParser . Priority : integer:
    Result := SubToolPas2jsPriority

class function TIDEPas2jsParser . MsgFilePool : TFPCMsgFilePool:
    Result := Pas2jsMsgFilePool

initialization
IDEPas2jsParser := TIDEPas2jsParser
finalization
FreeAndNil ( Pas2jsMsgFilePool )

end.
