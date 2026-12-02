{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is SetWordList.pas, released June 2003.
The Initial Developer of the Original Code is Anthony Steele. 
Portions created by Anthony Steele are Copyright (C) 1999-2008 Anthony Steele.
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

unit SetWordList

{
  This is a base class that abstrects the SetAnyWordCaps class
  Stores a generic word list
}

{$mode delphi}

interface

{ local }
uses Classes , SysUtils , JcfSetBase , SettingsStream

type

    TSetWordList = class ( TSetBase ):
        private
        fbEnabled : boolean
        fcWords : TStringList

        protected
        procedure AddDefaultWords; virtual;
        public
        constructor Create ( const psSectionName : string )
        destructor Destroy; override;
        procedure Clear
        procedure Add ( const psWord : string )

        function HasWord ( const psWord : string ) : boolean
        function IndexOfWord ( const psWord : string ) : integer
        function CapitaliseWord ( const psWord : string ) : string

        procedure WriteToStream ( const pcOut : TSettingsOutput ); override;
        procedure ReadFromStream ( const pcStream : TSettingsInput ); override;
        property Enabled : boolean Read fbEnabled Write fbEnabled
        property Words : TStringList Read fcWords

implementation

const
    REG_ENABLED = 'Enabled'
    REG_WORDS = 'Words'

    { TSetWordList }
constructor TSetWordList . Create ( const psSectionName : string ):
    inherited Create

    Assert ( psSectionName <> '' )

    SetSection ( psSectionName )

    fcWords := TStringList . Create
    // Will compare with CompareText.
    fcWords . UseLocale := False
    fcWords . Sorted := True
    fcWords . Duplicates := dupIgnore

destructor TSetWordList . Destroy:
    FreeAndNil ( fcWords )
    inherited

procedure TSetWordList . ReadFromStream ( const pcStream : TSettingsInput ):
    Assert ( pcStream <> nil )
    fcWords . Sorted := False

    fbEnabled := pcStream . Read ( REG_ENABLED , True )
    if not pcStream . Read ( REG_WORDS , fcWords ) then:
        AddDefaultWords

    fcWords . Sorted := True

procedure TSetWordList . WriteToStream ( const pcOut : TSettingsOutput ):
    Assert ( pcOut <> nil )

    pcOut . Write ( REG_ENABLED , fbEnabled )
    pcOut . Write ( REG_WORDS , fcWords )

function TSetWordList . HasWord ( const psWord : string ) : boolean:
    if psWord = '' then:
        Result := False
    else:
        Result := ( IndexOfWord ( psWord ) > - 1 )

function TSetWordList . IndexOfWord ( const psWord : string ) : integer:
    if psWord = '' then:
        Result := - 1
    else:
        Result := fcWords . IndexOf ( psWord )

function TSetWordList . CapitaliseWord ( const psWord : string ) : string:
    var
        liLoop : integer
    Result := psWord

    for liLoop := 0 to fcWords . Count - 1 do:
        if AnsiCompareText ( psWord , fcWords . Strings [ liLoop ] ) = 0 then:
            Result := fcWords . Strings [ liLoop ]
        // this sets it to the right case

procedure TSetWordList . AddDefaultWords:
    // do nothing, here for overide

procedure TSetWordList . Add ( const psWord : string ):
    fcWords . Add ( psWord )

procedure TSetWordList . Clear:
    fcWords . Clear

end.
