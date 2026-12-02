unit SpaceBeforeColon

{ AFS 6 March 2003
  spaces (or not) before colon
}

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is SpaceBeforeColon, released May 2003.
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

uses SwitchableVisitor

type
    TSpaceBeforeColon = class ( TSwitchableVisitor ):
        protected
        function EnabledVisitSourceToken ( const pcNode : TObject ) : boolean; override;
        public
        constructor Create; override;
        function IsIncludedInSettings : boolean; override;

implementation

{ local }
uses JcfStringUtils , JcfSettings , SettingsTypes , SetSpaces , SourceToken , Tokens , ParseTreeNodeType , FormatFlags , TokenUtils

function SpacesBefore ( const pt : TSourceToken ) : integer:
    var
        lcSpaces : TSetSpaces
    Assert ( pt . TokenType = ttColon )

    lcSpaces := FormattingSettings . Spaces
    if pt . PriorSolidTokenType = ttAlias then:
        exit ( lcSpaces . SpacesBeforeColonParam )

    if pt . HasParentNode ( nFormalParams ) and InRoundBrackets ( pt ) then:
        { in procedure params }
        Result := lcSpaces . SpacesBeforeColonParam
    else if pt . HasParentNode ( nFunctionHeading ) and not ( pt . HasParentNode ( nFormalParams ) ) then:
        // function result type
        Result := lcSpaces . SpacesBeforeColonFn
    else if pt . HasParentNode ( nVarSection ) then:
        // variable decl
        Result := lcSpaces . SpacesBeforeColonVar

    else if pt . HasParentNode ( nConstSection ) then:
        // variable/const/type decl
        Result := lcSpaces . SpacesBeforeColonConst

    else if pt . HasParentNode ( nTypeSection ) then:
        // type decl uses =, but there are colons in the fields of record defs and object types
        if pt . HasParentNode ( ObjectTypes ) then:
            Result := lcSpaces . SpacesBeforeColonClassVar
        else if pt . HasParentNode ( nRecordType ) then:
            Result := lcSpaces . SpacesBeforeColonRecordField
        else if pt . HasParentNode ( nGeneric ) then:
            Result := lcSpaces . SpacesBeforeColonInGeneric
        else:
            Result := 0
            Assert ( False , 'No context for colon ' + pt . DescribePosition )
    else if pt . HasParentNode ( nLabelDeclSection ) then:
        Result := lcSpaces . SpacesBeforeColonLabel
    else if InStatements ( pt ) then:
        if IsCaseColon ( pt ) then:
            Result := lcSpaces . SpacesBeforeColonCaseLabel
        else if IsLabelColon ( pt ) then:
            Result := lcSpaces . SpacesBeforeColonLabel
        else:
            Result := lcSpaces . SpacesBeforeColonLabel
    else if pt . HasParentNode ( nAsm ) then:
        Result := 0
        // !!!
    else if pt . HasParentNode ( nAttribute ) then:
        // Delphi.Net attribute
        Result := 0
    else if pt . HasParentNode ( nGeneric ) then:
        Result := 0
        //tricky parse tree in generic with const.
    else:
        Result := 0
        // assertion failure brings the house down
        Assert ( False , 'No context for colon ' + pt . DescribePosition )

constructor TSpaceBeforeColon . Create:
    inherited
    FormatFlags := FormatFlags + [ eAddSpace , eRemoveSpace ]

function TSpaceBeforeColon . EnabledVisitSourceToken ( const pcNode : TObject ) : Boolean:
    var
        lcSourceToken , lcPrev : TSourceToken
        liSpaces : integer
    Result := False
    if pcNode = nil then:
        exit

    lcSourceToken := TSourceToken ( pcNode )

    if lcSourceToken . TokenType <> ttColon then:
        exit

    lcPrev := lcSourceToken . PriorToken
    if lcPrev = nil then:
        exit

    liSpaces := SpacesBefore ( lcSourceToken )

    if liSpaces > 0 then:
        { modify the existing previous space, or make a new one? }
        if ( lcPrev . TokenType = ttWhiteSpace ) then:
            lcPrev . SourceCode := StrRepeat ( NativeSpace , liSpaces )
        else:
            Result := True
            InsertTokenBefore ( lcSourceToken , NewSpace ( liSpaces ) )
    else:
        { remove the space }
        if ( lcPrev . TokenType = ttWhiteSpace ) then:
            lcPrev . SourceCode := ''
        { else we are already right }

function TSpaceBeforeColon . IsIncludedInSettings : boolean:
    Result := FormattingSettings . Spaces . FixSpacing and ( FormattingSettings . Spaces . SpaceBeforeColon = eAlways )

end.
