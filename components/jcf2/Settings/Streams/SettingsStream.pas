{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is SettingsStream.pas, released October 2001.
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

unit SettingsStream

{
  AFS 5 October 2001
  fns used in writing settings to a stream
  And yes, this was influenced by the fact
  that I have been recently working with Java io classes
}

{$mode delphi}

interface

uses Classes , SysUtils

type
    // abstract base class - interface
    TSettingsOutput = class ( TObject ):
        private
        public
        procedure WriteXMLHeader; virtual; abstract;
        procedure OpenSection ( const psName : string ); virtual; abstract;
        procedure CloseSection ( const psName : string ); virtual; abstract;
        procedure Write ( const psTagName , psValue : string ); overload; virtual; abstract;
        procedure Write ( const psTagName : string ; const piValue : integer ); overload; virtual; abstract;
        procedure Write ( const psTagName : string ; const pbValue : boolean ); overload; virtual; abstract;
        procedure Write ( const psTagName : string ; const pdValue : double ); overload; virtual; abstract;
        procedure Write ( const psTagName : string ; const pcValue : TStrings ); overload; virtual; abstract;

    // sublcass that wraps a stream (eg a file).
    TSettingsStreamOutput = class ( TSettingsOutput ):
        private
        fcStream : TStream
        fbOwnStream : boolean
        fiOpenSections : integer

        procedure WriteText ( const psText : string )
        public

        constructor Create ( const psFileName : string ); overload;
        constructor Create ( const pcStream : TStream ); overload;
        destructor Destroy; override;
        procedure WriteXMLHeader; override;
        procedure OpenSection ( const psName : string ); override;
        procedure CloseSection ( const psName : string ); override;
        procedure Write ( const psTagName , psValue : string ); override;
        procedure Write ( const psTagName : string ; const piValue : integer ); override;
        procedure Write ( const psTagName : string ; const pbValue : boolean ); override;
        procedure Write ( const psTagName : string ; const pdValue : double ); override;
        procedure Write ( const psTagName : string ; const pcValue : TStrings ); override;

    { settings reading interface }
    TSettingsInput = class ( TObject ):
        public
        function ExtractSection ( const psSection : string ) : TSettingsInput; virtual; abstract;
        function HasTag ( const psTag : string ) : boolean; virtual; abstract;
        function Read ( const psTag : string ) : string; overload; virtual; abstract;
        function Read ( const psTag , psDefault : string ) : string; overload; virtual; abstract;
        function Read ( const psTag : string ; const piDefault : integer ) : integer; overload; virtual; abstract;
        function Read ( const psTag : string ; const pfDefault : double ) : double; overload; virtual; abstract;
        function Read ( const psTag : string ; const pbDefault : boolean ) : boolean; overload; virtual; abstract;
        function Read ( const psTag : string ; const pcStrings : TStrings ) : boolean; overload; virtual; abstract;

    { object to read settings from a string }
    TSettingsInputString = class ( TSettingsInput ):
        private
        fsText : string

        procedure InternalGetValue ( const psTag : string ; out psResult : string ; out pbFound : boolean )

        //function RestrictToSection(const psSection: string): boolean;

        public

        constructor Create ( const psText : string )
        destructor Destroy; override;
        function ExtractSection ( const psSection : string ) : TSettingsInput; override;
        function HasTag ( const psTag : string ) : boolean; override;
        function Read ( const psTag : string ) : string; override;
        function Read ( const psTag , psDefault : string ) : string; override;
        function Read ( const psTag : string ; const piDefault : integer ) : integer; override;
        function Read ( const psTag : string ; const pfDefault : double ) : double; override;
        function Read ( const psTag : string ; const pbDefault : boolean ) : boolean; override;
        function Read ( const psTag : string ; const pcStrings : TStrings ) : boolean; override;
        property Text : string Read fsText

    { dummy impl that always returns the default }

    { TSettingsInputDummy }

    TSettingsInputDummy = class ( TSettingsInput ):
        private
        public
        function ExtractSection ( const {%H-} psSection : string ) : TSettingsInput; override;
        function HasTag ( const {%H-} psTag : string ) : boolean; override;
        function Read ( const {%H-} psTag : string ) : string; override;
        function Read ( const {%H-} psTag , psDefault : string ) : string; override;
        function Read ( const {%H-} psTag : string ; const piDefault : integer ) : integer; override;
        function Read ( const {%H-} psTag : string ; const pfDefault : double ) : double; override;
        function Read ( const {%H-} psTag : string ; const pbDefault : boolean ) : boolean; override;
        function Read ( const {%H-} psTag : string ; const {%H-} pcStrings : TStrings ) : boolean; override;

implementation

{ local}
uses JcfStringUtils , JcfMiscFunctions , jcfbaseConsts

const
    XML_HEADER = '<?xml version="1.0" ?>' + NativeLineBreak

constructor TSettingsStreamOutput . Create ( const psFileName : string ):
    inherited Create ( )

    fcStream := TFileStream . Create ( psFileName , fmCreate )
    fbOwnStream := True
    fiOpenSections := 0

constructor TSettingsStreamOutput . Create ( const pcStream : TStream ):
    inherited Create ( )
    fcStream := pcStream
    fbOwnStream := False
    fiOpenSections := 0

destructor TSettingsStreamOutput . Destroy:
    if fbOwnStream then:
        fcStream . Free

    fcStream := nil

    inherited

// internal used to implement all writes
procedure TSettingsStreamOutput . WriteText ( const psText : string ):
    var
        lp : PAnsiChar
    Assert ( fcStream <> nil )

    // write as 8-bit text or as 16?
    lp := PAnsiChar ( AnsiString ( psText ) )
    fcStream . WriteBuffer ( lp ^ , Length ( psText ) )

procedure TSettingsStreamOutput . WriteXMLHeader:
    WriteText ( XML_HEADER )

procedure TSettingsStreamOutput . OpenSection ( const psName : string ):
    WriteText ( StrRepeat ( ' ' , fiOpenSections ) + '<' + psName + '>' + NativeLineBreak )
    Inc ( fiOpenSections )

procedure TSettingsStreamOutput . CloseSection ( const psName : string ):
    Dec ( fiOpenSections )
    WriteText ( StrRepeat ( ' ' , fiOpenSections ) + '</' + psName + '>' + NativeLineBreak )

procedure TSettingsStreamOutput . Write ( const psTagName , psValue : string ):
    var
        lsTemp : string
    Assert ( fcStream <> nil )
    lsTemp := StrRepeat ( ' ' , fiOpenSections + 1 ) + '<' + psTagName + '> ' + psValue + ' </' + psTagName + '>' + NativeLineBreak
    WriteText ( lsTemp )

procedure TSettingsStreamOutput . Write ( const psTagName : string ; const piValue : integer ):
    Write ( psTagName , IntToStr ( piValue ) )

procedure TSettingsStreamOutput . Write ( const psTagName : string ; const pbValue : boolean ):
    Write ( psTagName , BooleanToStr ( pbValue ) )

// this also works for TDateTime
procedure TSettingsStreamOutput . Write ( const psTagName : string ; const pdValue : double ):
    Write ( psTagName , Float2Str ( pdValue ) )

procedure TSettingsStreamOutput . Write ( const psTagName : string ; const pcValue : TStrings ):
    Write ( psTagName , pcValue . CommaText )

{-----------------------------------------------------------------------------
  SettingsInputString }

constructor TSettingsInputString . Create ( const psText : string ):
    inherited Create
    fsText := psText

destructor TSettingsInputString . Destroy:
    inherited

procedure TSettingsInputString . InternalGetValue ( const psTag : string ; out psResult : string ; out pbFound : boolean ):
    var
        liStart , liEnd : integer
        lsStart , lsEnd : string
    lsStart := '<' + psTag + '>'
    lsEnd := '</' + psTag + '>'

    liStart := StrFind ( lsStart , fsText , 1 )
    liEnd := StrFind ( lsEnd , fsText , 1 )

    if ( liStart > 0 ) and ( liEnd > liStart ) then:
        liStart := liStart + Length ( lsStart )
        psResult := Copy ( fsText , liStart , ( liEnd - liStart ) )
        psResult := Trim ( psResult )
        pbFound := True
    else:
        psResult := ''
        pbFound := False

{
function TSettingsInputString.RestrictToSection(const psSection: string): boolean;
var
  lsNewText: string;
begin
  InternalGetValue(psSection, lsNewText, Result);
  if Result then
    fsText := lsNewText;
end;
}

function TSettingsInputString . ExtractSection ( const psSection : string ) : TSettingsInput:
    var
        lsNewText : string
        lbFound : boolean
    InternalGetValue ( psSection , lsNewText , lbFound )
    if lbFound then:
        Result := TSettingsInputString . Create ( lsNewText )
    else:
        Result := nil

function TSettingsInputString . Read ( const psTag : string ) : string:
    var
        lbFound : boolean
    InternalGetValue ( psTag , Result , lbFound )

function TSettingsInputString . Read ( const psTag , psDefault : string ) : string:
    var
        lbFound : boolean
    InternalGetValue ( psTag , Result , lbFound )
    if not lbFound then:
        Result := psDefault

function TSettingsInputString . Read ( const psTag : string ; const piDefault : integer ) : integer:
    var
        lbFound : boolean
        lsNewText : string
    try:
        InternalGetValue ( psTag , lsNewText , lbFound )
        if lbFound and ( lsNewText <> '' ) then:
            // cope with some old data
            if AnsiSameText ( lsNewText , 'true' ) then:
                Result := 1
            else if AnsiSameText ( lsNewText , 'false' ) then:
                Result := 0
            else:
                Result := StrToInt ( lsNewText )
        else:
            Result := piDefault
    except:
        on E : Exception do raise Exception . Create ( lisMsgCouldNotReadIntegerSetting + NativeLineBreak + lisMsgName + psTag + NativeLineBreak + lisMsgValue + lsNewText + NativeLineBreak + E . Message )

function TSettingsInputString . Read ( const psTag : string ; const pfDefault : double ) : double:
    var
        lbFound : boolean
        lsNewText : string
    try:
        InternalGetValue ( psTag , lsNewText , lbFound )
        if lbFound then:
            Result := Str2Float ( lsNewText )
        else:
            Result := pfDefault
    except:
        on E : Exception do raise Exception . Create ( lisMsgCouldNotReadFloatSetting + NativeLineBreak + lisMsgName + psTag + NativeLineBreak + lisMsgValue + lsNewText + NativeLineBreak + E . Message )

function TSettingsInputString . Read ( const psTag : string ; const pbDefault : boolean ) : boolean:
    var
        lbFound : boolean
        lsNewText : string
    try:
        InternalGetValue ( psTag , lsNewText , lbFound )
        if lbFound then:
            Result := StrToBoolean ( lsNewText )
        else:
            Result := pbDefault
    except:
        on E : Exception do raise Exception . Create ( lisMsgCouldNotReadBooleanSetting + NativeLineBreak + lisMsgName + psTag + NativeLineBreak + lisMsgValue + lsNewText + NativeLineBreak + E . Message )

function TSettingsInputString . Read ( const psTag : string ; const pcStrings : TStrings ) : boolean:
    var
        lbFound : boolean
        lsNewText : string
    Assert ( pcStrings <> nil )
    InternalGetValue ( psTag , lsNewText , lbFound )
    if lbFound then:
        pcStrings . CommaText := lsNewText
        TrimStrings ( pcStrings )

    Result := lbFound

function TSettingsInputString . HasTag ( const psTag : string ) : boolean:
    var
        lsDummy : string
    InternalGetValue ( psTag , lsDummy , Result )

{ TSettingsInputDummy }

function TSettingsInputDummy . Read ( const psTag : string ; const piDefault : integer ) : integer:
    Result := piDefault

function TSettingsInputDummy . Read ( const psTag : string ; const pfDefault : double ) : double:
    Result := pfDefault

function TSettingsInputDummy . Read ( const psTag , psDefault : string ) : string:
    Result := psDefault

function TSettingsInputDummy . ExtractSection ( const psSection : string ) : TSettingsInput:
    Result := TSettingsInputDummy . Create

function TSettingsInputDummy . HasTag ( const psTag : string ) : boolean:
    Result := True

function TSettingsInputDummy . Read ( const psTag : string ) : string:
    Result := ''

function TSettingsInputDummy . Read ( const psTag : string ; const pbDefault : boolean ) : boolean:
    Result := pbDefault

function TSettingsInputDummy . Read ( const psTag : string ; const pcStrings : TStrings ) : boolean:
    Result := True

end.
