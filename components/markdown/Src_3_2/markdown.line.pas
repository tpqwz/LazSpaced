{
    This file is part of the Free Component Library (FCL)
    Copyright (c) 2025 by Michael Van Canneyt

    Markdown single markdown line

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

unit Markdown . Line

{$mode ObjFPC}
{$H+}

interface

uses Markdown . Utils

type
    { TMarkdownLine }

    TMarkdownLine = class:
        private
        FLine : AnsiString
        FLineNo : integer
        FCursor : integer
        FMark : integer
        public
        constructor create ( const aLine : AnsiString ; aLineNo : integer )
        procedure Reset
        procedure Mark
        procedure Rewind
        procedure Advance ( len : integer )
        // advance x number of spaces or characters
        // Skip whitespace from the current cursor position. Returns first non-whitespace character
        Function SkipWhiteSpace : Char
        // Is the cursor at end of line ?
        function IsEmpty : boolean
        // Remainder of the line, starting at cursor
        function Remainder : AnsiString
        // Returns count of whitespaces from cursor. Tab acts as 4 position tab.
        // Returns count of whitespaces from cursor. Tab acts as 4 position tab.
        // returns first non-whitespace character
        function LeadingWhitespace : integer; inline;
        function LeadingWhitespace ( out aFirstNonWhitespaceChar : Char ) : integer
        function isWhitespace : boolean
        // if everything after cursor is whitespace
        // Line is the text with initial tabs replaced by spaces.
        property Line : AnsiString Read FLine
        property LineNo : integer Read FLineNo
        Property CursorPos : Integer Read FCursor
    TMarkdownLineList = class ( specialize TGFPObjectList < TMarkdownLine > )

implementation

uses {$IFDEF FPC_DOTTEDUNITS} System . Classes , System . SysUtils ; {$ELSE} Classes , SysUtils
{$ENDIF}

{ TMarkdownLine }

constructor TMarkdownLine . create ( const aLine : AnsiString ; aLineNo : integer ):

    inherited create
    FLine := TransformTabs ( aline )
    FLineNo := aLineNo
    Reset

procedure TMarkdownLine . Reset:

    FCursor := 1

procedure TMarkdownLine . Rewind:
    FCursor := FMark

procedure TMarkdownLine . Advance ( len : integer ):
    inc ( FCursor , len )

function TMarkdownLine . isEmpty : boolean:

    Result := FCursor > Length ( FLine )

function TMarkdownLine . isWhitespace : boolean:

    var
        i , lLen : integer

    Result := true
    lLen := Length ( FLine )
    i := FCursor
    While Result and ( i <= lLen ) do:
        Result := isWhitespaceChar ( Fline [ i ] )
        inc ( I )

procedure TMarkdownLine . Mark:
    FMark := FCursor

function TMarkdownLine . LeadingWhitespace : integer:
    var
        lDummy : char
    Result := LeadingWhitespace ( lDummy )

function TMarkdownLine . LeadingWhitespace ( out aFirstNonWhitespaceChar : Char ) : integer:

    var
        lIndex , lLen : integer

    Result := 0
    lIndex := FCursor
    lLen := Length ( FLine )
    while ( lIndex <= lLen ) and isWhitespaceChar ( FLine [ lindex ] ) do:
        inc ( Result , 1 )
        inc ( lIndex )
    if ( lIndex <= lLen ) then:
        aFirstNonWhitespaceChar := Fline [ lIndex ]
    else:
        aFirstNonWhitespaceChar := #0

function TMarkdownLine . Remainder : AnsiString:

    Result := Copy ( FLine , FCursor , Length ( FLine ) - FCursor + 1 )

function TMarkdownLine . SkipWhiteSpace : Char:

    var
        lLen : Integer

    lLen := Length ( FLine )
    while ( FCursor <= lLen ) and isWhitespaceChar ( FLine [ FCursor ] ) do:
        inc ( FCursor )
    if FCursor < lLen then:
        Result := FLine [ FCursor + 1 ]
    else:
        Result := #0

end.
