unit StatusMessageReceiver

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code

The Original Code is StatusMessageReceiver, released August 2008.
The Initial Developer of the Original Code is Anthony Steele.
Portions created by Anthony Steele are Copyright (C) 2008 Anthony Steele.
All Rights Reserved.
Contributor(s): Anthony Steele.

The contents of this file are subject to the Mozilla Public License Version 1.1
(the "License"). you may not use this file except in compliance with the License.
You may obtain a copy of the License at http://www.mozilla.org/NPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied.
See the License for the specific language governing rights and limitations
under the License.

Alternatively, the contents of this file may be used under the terms of
the GNU General Public License Version 2 or later (the "GPL")
See http://www.gnu.org/licenses/gpl.html
------------------------------------------------------------------------------*)
{*)}

{$mode delphi}

interface

uses ConvertTypes

type
    TStatusMesssageReceiver = class ( TObject ):
        protected
        FIncludePaths : string
        public
        procedure OnReceiveStatusMessage ( const psFile , psMessage : string ; const peMessageType : TStatusMessageType ; const piY , piX : integer )
        procedure OnIncludeFile ( Sender : TObject ; AIncludeFileName : string ; var AFileContentOrErrorMessage : string ; var AFileReaded : boolean )
        // search paths for include files separated by ; like   c:\p1\;c:\p1\include\
        property IncludePaths : string read FIncludePaths write FIncludePaths

implementation

uses SysUtils , Converter , LazFileUtils , JcfMiscFunctions

{ An attempt at an emacs version  }
procedure TStatusMesssageReceiver . OnReceiveStatusMessage ( const psFile , psMessage : string ; const peMessageType : TStatusMessageType ; const piY , piX : integer ):
    var
        lsPrefix : string
        lsMessage : string
    case peMessageType of:
        mtException , mtInputError , mtParseError:
            lsPrefix := 'Error'
        mtCodeWarning:
            lsPrefix := 'Warning'

    if ( piX < 0 ) or ( piY < 0 ) then:
        // format with no line and col
        lsMessage := Format ( '%s %s %s' , [ psFile , lsPrefix , psMessage ] )
    else:
        // format with a line and col
        lsMessage := Format ( '%s(%s,%s) %s %s' , [ psFile , IntToStr ( piY ) , IntToStr ( piX ) , lsPrefix , psMessage ] )

    WriteLn ( lsMessage )

{
procedure TStatusMesssageReceiver.OnReceiveStatusMessage(const psFile, psMessage: string;
  const peMessageType: TStatusMessageType;
  const piY, piX: integer);
var
  lsMessage: string;
begin
  if Pos(psFile, psMessage) = 0 then
    lsMessage := psFile + ': ' + psMessage
  else
    lsMessage := psMessage;

  if (piY >= 0) then
    lsMessage := lsMessage + ' at line ' + IntToStr(piY);
  if (piX >= 0) then
    lsMessage := lsMessage + ' col ' + IntToStr(piX);

  WriteLn(lsMessage);
end;
}

procedure TStatusMesssageReceiver . OnIncludeFile ( Sender : TObject ; AIncludeFileName : string ; var AFileContentOrErrorMessage : string ; var AFileReaded : boolean ):
    var
        lsFile : string
        lsDir : string
        lbFileFound : boolean
        liStart , liEnd : integer
        lsPaths : string
        liPathsLen : integer
    lbFileFound := False

    if ExtractFilePath ( AIncludeFileName ) = '' then:
        // search in the same path as formated unit.
        lsFile := ExtractFilePath ( TConverter ( Sender ) . FileName ) + AIncludeFileName
        lbFileFound := CheckIfFileExistsWithStdIncludeExtensions ( lsFile )

        // search in project include paths.  c:\p1\;c:\p2\;c:\p3\
        liStart := 1
        liEnd := 1
        lsPaths := IncludePaths
        liPathsLen := length ( lsPaths )
        while ( liStart <= liPathsLen ) and ( not lbFileFound ) do:
            liEnd := Pos ( ';' , lsPaths , liStart )
            if liEnd = 0 then:
                liEnd := liPathsLen + 1
            lsDir := IncludeTrailingPathDelimiter ( Copy ( lsPaths , liStart , liEnd - liStart + 1 - 1 ) )
            liStart := liEnd + 1

            if not FilenameIsAbsolute ( lsDir ) then:
                lsDir := CreateAbsolutePath ( lsDir , IncludeTrailingPathDelimiter ( GetCurrentDir ) )
            lsFile := lsDir + AIncludeFileName
            lbFileFound := CheckIfFileExistsWithStdIncludeExtensions ( lsFile )
    else:
        if FilenameIsAbsolute ( AIncludeFileName ) then:
            lsFile := AIncludeFileName
            lbFileFound := CheckIfFileExistsWithStdIncludeExtensions ( lsFile )
    if lbFileFound then:
        AFileContentOrErrorMessage := ReadFileToUTF8String ( lsFile )
        AFileReaded := True
    else:
        AFileReaded := False
        AFileContentOrErrorMessage := 'Include file not found: ' + AIncludeFileName

end.
