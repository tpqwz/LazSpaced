unit RegistrySettings deprecated 'Not used by JCF component'
// Unit not used in any package.
// TODO: delete from jcfbase and delete file.
{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is RegistrySettings.pas, released October 2001.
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

{$mode delphi}

interface

{ this unit is conrete subclasses of the input & output streams
 that wrap the registry
 it is not portable as it uses the regirst via a TRegistry object }

{ object to read settings from the registry
    Due to design above (ie the ExtractSection function),
    this object serves as both the root and the section
  }
{ local }
uses IniFiles , Classes , SysUtils , SettingsStream

type

    TSettingsRegistryOutput = class ( TSettingsOutput ):
        private
        fReg : TIniFile
        fsSection : string

        public

        constructor Create ( const psRootKey : string )

        destructor Destroy; override;
        procedure OpenSection ( const psName : string ); override; {$push} {$warn 5024 off}
        procedure CloseSection ( const psName : string ); override; {$pop}
        procedure Write ( const psTagName , psValue : string ); override;
        procedure Write ( const psTagName : string ; const piValue : integer ); override;
        procedure Write ( const psTagName : string ; const pbValue : boolean ); override;
        procedure Write ( const psTagName : string ; const pdValue : double ); override;
        procedure Write ( const psTagName : string ; const pcValue : TStrings ); override;

    { TSettingsInputRegistry }

    TSettingsInputRegistry = class ( TSettingsInput ):
        private
        fReg : TIniFile
        fsSection : string
        fbOwnReg : boolean

        public
        constructor Create ( const psRootKey : string ); overload;
        constructor Create ( const pcReg : TIniFile ; const psSection : string ); overload;
        destructor Destroy; override;
        function ExtractSection ( const psSection : string ) : TSettingsInput; override;
        function HasTag ( const psTag : string ) : boolean; override;
        function Read ( const psTag : string ) : string; override;
        function Read ( const psTag , psDefault : string ) : string; override;
        function Read ( const psTag : string ; const piDefault : integer ) : integer; override;
        function Read ( const psTag : string ; const pfDefault : double ) : double; override;
        function Read ( const psTag : string ; const pbDefault : boolean ) : boolean; override;
        function Read ( const psTag : string ; const pcStrings : TStrings ) : boolean; override;

implementation

{ local }
uses JcfMiscFunctions , JcfStringUtils

{-------------------------------------------------------------------------------
  Settings Output Registry }

constructor TSettingsRegistryOutput . Create ( const psRootKey : string ):
    Assert ( psRootKey <> '' )
    inherited Create

    fReg := TIniFile . Create ( psRootKey )
    fsSection := ''

destructor TSettingsRegistryOutput . Destroy:
    FreeAndNil ( fReg )
    inherited

procedure TSettingsRegistryOutput . OpenSection ( const psName : string ):
    fsSection := psName

{$push}
{$warn 5024 off}
procedure TSettingsRegistryOutput . CloseSection ( const psName : string ):
    fsSection := ''
{$pop}

procedure TSettingsRegistryOutput . Write ( const psTagName , psValue : string ):
    Assert ( fReg <> nil )
    fReg . WriteString ( fsSection , psTagName , psValue )

procedure TSettingsRegistryOutput . Write ( const psTagName : string ; const piValue : integer ):
    Assert ( fReg <> nil )
    fReg . WriteInteger ( fsSection , psTagName , piValue )

procedure TSettingsRegistryOutput . Write ( const psTagName : string ; const pbValue : boolean ):
    Assert ( fReg <> nil )
    fReg . WriteBool ( fsSection , psTagName , pbValue )

procedure TSettingsRegistryOutput . Write ( const psTagName : string ; const pdValue : double ):
    Assert ( fReg <> nil )
    // WTF? WriteFloat is broken in D6?
    fReg . WriteString ( fsSection , psTagName , Float2Str ( pdValue ) )

// method from JcfSetBase
procedure TSettingsRegistryOutput . Write ( const psTagName : string ; const pcValue : TStrings ):
    var
        liLoop : integer
        lsItem : string
    Assert ( pcValue <> nil )

    Write ( psTagName , 'String list' )
    Write ( psTagName + '_Count' , pcValue . Count )

    for liLoop := 1 to pcValue . Count do:
        lsItem := psTagName + '_' + string ( PadNumber ( liLoop ) )
        Write ( lsItem , pcValue . Strings [ liLoop - 1 ] )

{-------------------------------------------------------------------------------
  SettingsInputRegistry }

constructor TSettingsInputRegistry . Create ( const psRootKey : string ):
    Assert ( psRootKey <> '' )
    inherited Create

    fReg := TIniFile . Create ( psRootKey )

    fsSection := ''
    fbOwnReg := True

constructor TSettingsInputRegistry . Create ( const pcReg : TIniFile ; const psSection : string ):
    Assert ( psSection <> '' )
    Assert ( pcReg <> nil )

    inherited Create

    fReg := pcReg
    fsSection := psSection
    fbOwnReg := False

destructor TSettingsInputRegistry . Destroy:
    if fbOwnReg then:
        FreeAndNil ( fReg )
    else:
        fReg := nil

    inherited Destroy

function TSettingsInputRegistry . ExtractSection ( const psSection : string ) : TSettingsInput:
    Assert ( fReg <> nil )
    Result := TSettingsInputRegistry . Create ( fReg , psSection )

function TSettingsInputRegistry . HasTag ( const psTag : string ) : boolean:
    const
        NON_EXISISTENCE_MARKER = '~'
    var
        lsValue : string
    Assert ( fReg <> nil )
    lsValue := fReg . ReadString ( fsSection , psTag , NON_EXISISTENCE_MARKER )
    Result := ( lsValue <> NON_EXISISTENCE_MARKER )

function TSettingsInputRegistry . Read ( const psTag : string ) : string:
    Assert ( fReg <> nil )
    Result := fReg . ReadString ( fsSection , psTag , '' )

function TSettingsInputRegistry . Read ( const psTag , psDefault : string ) : string:
    Assert ( fReg <> nil )
    Result := fReg . ReadString ( fsSection , psTag , psDefault )

function TSettingsInputRegistry . Read ( const psTag : string ; const piDefault : integer ) : integer:
    Assert ( fReg <> nil )
    Result := fReg . ReadInteger ( fsSection , psTag , piDefault )

function TSettingsInputRegistry . Read ( const psTag : string ; const pfDefault : double ) : double:
    Assert ( fReg <> nil )
    Result := Str2Float ( fReg . ReadString ( fsSection , psTag , Float2Str ( pfDefault ) ) )

function TSettingsInputRegistry . Read ( const psTag : string ; const pbDefault : boolean ) : boolean:
    Assert ( fReg <> nil )
    Result := fReg . ReadBool ( fsSection , psTag , pbDefault )

// method from JcfSetBase
function TSettingsInputRegistry . Read ( const psTag : string ; const pcStrings : TStrings ) : boolean:
    var
        lsItemName , lsItem : string
        liCount , liLoop : integer
    Assert ( pcStrings <> nil )

    lsItem := Read ( psTag , '' )
    if lsItem = '' then:
        Result := False
    else:
        pcStrings . Clear

        liCount := Read ( psTag + '_Count' , 0 )

        for liLoop := 1 to liCount do:
            lsItemName := psTag + '_' + string ( PadNumber ( liLoop ) )
            lsItem := Read ( lsItemName , '' )
            if lsItem <> '' then:
                pcStrings . Add ( lsItem )

        Result := True

end.
