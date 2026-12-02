unit AlignTypedef

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is AlignTypedef, released May 2003.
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

uses SourceToken , AlignBase

type

    TAlignTypedef = class ( TAlignBase ):
        protected
        { TokenProcessor overrides }
        { AlignStatements overrides }
        function IsTokenInContext ( const pt : TSourceToken ) : boolean; override;
        function TokenIsAligned ( const pt : TSourceToken ) : boolean; override;
        function TokenEndsStatement ( const pt : TSourceToken ) : boolean; override;
        function TokenEndsAlignment ( const pt : TSourceToken ) : boolean; override;
        public
        constructor Create; override;
        function IsIncludedInSettings : boolean; override;

implementation

uses FormatFlags , JcfSettings , ParseTreeNodeType , Tokens , TokenUtils

constructor TAlignTypedef . Create:
    inherited
    FormatFlags := FormatFlags + [ eAlignTypedef ]

function TAlignTypedef . IsIncludedInSettings : boolean:
    Result := ( not FormattingSettings . Obfuscate . Enabled ) and FormattingSettings . Align . AlignTypedef

function TAlignTypedef . IsTokenInContext ( const pt : TSourceToken ) : boolean:
    Result := pt . HasParentNode ( nTypeDecl ) and ( not pt . HasParentNode ( ObjectTypes ) ) and ( ( not FormattingSettings . Align . InterfaceOnly ) or ( pt . HasParentNode ( nInterfaceSection ) ) )

function TAlignTypedef . TokenEndsAlignment ( const pt : TSourceToken ) : boolean:
    // alignment block ended by a blank line
    Result := IsBlankLineEnd ( pt )

function InStructuredTypeBody ( const pt : TSourceToken ) : boolean:
    Result := pt . HasParentNode ( ObjectTypes + [ nRecordType ] )
    if Result then:
        // exclude the starting word
        Result := not ( pt . TokenType in StructuredTypeWords + [ ttObject ] )

function TAlignTypedef . TokenEndsStatement ( const pt : TSourceToken ) : boolean:
    if pt = nil then:
        Result := True
    { only look at solid tokens }
    else if ( pt . TokenType in [ ttReturn , ttWhiteSpace ] ) then:
        Result := False
    else:
        Result := ( not pt . HasParentNode ( nTypeDecl ) ) or ( pt . TokenType in [ ttSemiColon ] ) or InStructuredTypeBody ( pt )

function TAlignTypedef . TokenIsAligned ( const pt : TSourceToken ) : boolean:
    Result := ( pt . TokenType = ttEquals )

end.
