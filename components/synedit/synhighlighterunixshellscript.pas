{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterUNIXShellScript.pas, released 2001-11-13.
The Initial Author of this file is Stefan Ascher.
All Rights Reserved.
Portions by Jan Verhoeven (http://jansfreeware.com/jfdelphi.htm)

Contributors to the SynEdit and mwEdit projects are listed in the
Contributors.txt file.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

$Id$

You may retrieve the latest version of this file at the SynEdit home page,
located at http://SynEdit.SourceForge.net

Contributors:

Tom Lisjac <vlx@users.sourceforge.net>
  Initially adapted for use with Lazarus and FPC - 2003-06-11
  Changes can be found by searching for: ////TL

Known Issues:

-------------------------------------------------------------------------------}
{
@abstract(Provides a UNIX Shell Script highlighter for SynEdit)
@author(Stefan Ascher <stievie2002@yahoo.com>)
@created(10 November 2001)
The SynHighlighterUNIXShellScript unit provides SynEdit with a UNIX Shell Script highlighter.
}

unit synhighlighterunixshellscript

{$I SynEdit.inc}

interface

uses Graphics , GraphType , LazUTF8 , SynEditTypes , SynEditHighlighter , SysUtils , Classes , SynEditStrConst , LazEditTextAttributes , LazEditHighlighter

type
    TtkTokenKind = ( tkComment , tkIdentifier , tkKey , tkNull , tkNumber , tkSecondKey , tkSpace , tkString , tkSymbol , tkVariable , tkUnknown )

    //rsAnsi, rsPasStyle, rsCStyle
    TRangeState = ( rsUnknown , rsString , rsStringEsc , rsStringDbl , rsStringDblEsc )

    TProcTableProc = procedure of object

type

    { TSynUNIXShellScriptSyn }

    TSynUNIXShellScriptSyn = class ( TSynCustomHighlighter ):
        private
        type
            TSynPasAttribute = ( attribComment , attribIdentifier , attribKey , attribSecondKey , attribNumber , attribSpace , attribString , attribSymbol , attribVar , attribUnknown )
        private
        fRange : TRangeState
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        Run : LongInt
        fTokenPos : Integer
        FTokenID : TtkTokenKind
        fStringAttri : TLazEditHighlighterAttributes
        fSymbolAttri : TLazEditHighlighterAttributes
        fKeyAttri : TLazEditHighlighterAttributes
        fSecondKeyAttri : TLazEditHighlighterAttributes
        fNumberAttri : TLazEditHighlighterAttributes
        fCommentAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fIdentifierAttri : TLazEditHighlighterAttributes
        fVarAttri : TLazEditHighlighterAttributes
        fUnknownAttri : TLazEditHighlighterAttributes
        fKeyWords : TStrings
        fSecondKeys : TStrings
        procedure BraceOpenProc
        procedure PointCommaProc
        procedure CRProc
        procedure IdentProc
        procedure LFProc
        procedure NullProc
        procedure NumberProc
        procedure RoundOpenProc
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        procedure SlashProc
        procedure BackSlashProc
        procedure SpaceProc
        procedure DoStringProc ( AnEndChar : Char ; AnEscape : Boolean )
        procedure StringProc
        procedure UnknownProc
        procedure MakeMethodTables
        procedure AnsiProc
        procedure PasStyleProc
        procedure CStyleProc
        procedure DollarProc
        procedure DotProc
        procedure SetSecondKeys ( const Value : TStrings )
        protected
        function GetIdentChars : TSynIdentChars; override;
        function GetInitialDefaultFileFilterMask : string; override;
        public
        class function GetLanguageName : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; override;
        function GetEol : Boolean; override;
        function GetRange : Pointer; override;
        function GetTokenID : TtkTokenKind
        /////TL: Added 2003-06-11
        procedure InitForScanningLine; override;
        //mh 2000-11-08
        function IsKeyword ( const AKeyword : string ) : boolean; override;
        function IsSecondKeyWord ( aToken : string ) : Boolean
        function GetToken : string; override;
        /////TL: Added 2003-06-11
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenKind : integer; override;
        function GetTokenPos : Integer; override;
        procedure Next; override;
        procedure SetRange ( Value : Pointer ); override;
        procedure ResetRange; override;
        published
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property IdentifierAttri : TLazEditHighlighterAttributes index attribIdentifier read fIdentifierAttri write SetAttribute
        property KeyAttri : TLazEditHighlighterAttributes index attribKey read fKeyAttri write SetAttribute
        property SecondKeyAttri : TLazEditHighlighterAttributes index attribSecondKey read fSecondKeyAttri write SetAttribute
        property SecondKeyWords : TStrings read fSecondKeys write SetSecondKeys
        property NumberAttri : TLazEditHighlighterAttributes index attribNumber read FNumberAttri write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read fSpaceAttri write SetAttribute
        property StringAttri : TLazEditHighlighterAttributes index attribString read fStringAttri write SetAttribute
        property SymbolAttri : TLazEditHighlighterAttributes index attribSymbol read fSymbolAttri write SetAttribute
        property VarAttri : TLazEditHighlighterAttributes index attribVar read fVarAttri write SetAttribute
        property UnknownAttri : TLazEditHighlighterAttributes index attribUnknown read fUnknownAttri write SetAttribute

implementation

const
    ShellScriptKeysCount = 110
    ShellScriptKeys : array [ 1 .. ShellScriptKeysCount ] of string = ( 'AWK' , 'BANNER' , 'BASENAME' , 'BDIFF' , 'BG' , 'BREAK' , 'CASE' , 'CAT' , 'CC' , 'CD' , 'CHDIR' , 'CHGRP' , 'CHMOD' , 'CHOWN' , 'CLEAR' , 'COMPRESS' , 'CONTINUE' , 'CP' , 'CPIO' , 'CUT' , 'DATE' , 'DD' , 'DIFF' , 'DF' , 'DO' , 'DONE' , 'DTPAD' , 'ECHO' , 'ELIF' , 'ELSE' , 'ESAC' , 'EVAL' , 'EXIT' , 'EXPORT' , 'EXPR' , 'FG' , 'FI' , 'FINGER' , 'FOLD' , 'FOR' , 'FTP' , 'G++' , 'GCC' , 'GETOPTS' , 'GREP' , 'GZIP' , 'HEAD' , 'HASH' , 'IF' , 'IN' , 'JOBS' , 'KILL' , 'LD' , 'LOGIN' , 'LN' , 'LS' , 'MAKE' , 'MKDIR' , 'MT' , 'MV' , 'NEWGRP' , 'NOHUP' , 'PASTE' , 'PING' , 'PERL' , 'PG' , 'PR' , 'PS' , 'PWD' , 'OD' , 'RCP' , 'READ' , 'REMSH' , 'RETURN' , 'RM' , 'RSH' , 'RWHO' , 'SED' , 'SET' , 'SH' , 'SHIFT' , 'STOP' , 'STRINGS' , 'STRIP' , 'SYNC' , 'TAIL' , 'TAR' , 'TELNET' , 'TEST' , 'TIMES' , 'THEN' , 'TPUT' , 'TRAP' , 'TRUE' , 'TTY' , 'TYPE' , 'ULIMIT' , 'UMASK' , 'UNSET' , 'UNTIL' , 'UUDECODE' , 'UUENCODE' , 'VI' , 'WAIT' , 'WC' , 'WHILE' , 'WHO' , 'XTERN' , 'ZCAT' , 'ZIP' )
    ShellScriptSecondKeysCount = 23
    ShellScriptSecondKeys : array [ 1 .. ShellScriptSecondKeysCount ] of string = ( 'CDPATH' , 'EDITOR' , 'HOME' , 'IFS' , 'LANG' , 'LC_TYPE' , 'LC_MESSAGES' , 'LD_LIBRARY_PATH' , 'LOGNAME' , 'MAIL' , 'MAILCHECK' , 'MAILPATH' , 'MANPATH' , 'PATH' , 'PS1' , 'PS2' , 'PWD' , 'SHACCT' , 'SHELL' , 'SHLIB_PATH' , 'TERM' , 'TERMCAP' , 'TZ' )

var
    Identifiers : array [ #0 .. #255 ] of ByteBool

procedure MakeIdentTable:
    var
        I : Char
    for I := #0 to #255 do:
        case I of:
            '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' , '-' , '~':
                Identifiers [ I ] := True
            else:
                Identifiers [ I ] := False

function TSynUNIXShellScriptSyn . IsKeyword ( const AKeyword : string ) : boolean:
    var
        I : Integer
    Result := TStringList ( fKeywords ) . Find ( AKeyword , I )
    {  First := 0;
  Last := fKeywords.Count - 1;
  Result := False;
  Token := UpperCase(AKeyword);
  while First <= Last do begin
    I := (First + Last) shr 1;
    Compare := CompareStr(fKeywords[I], Token);
    if Compare = 0 then begin
      Result := True;
      break;
    end else
      if Compare < 0 then First := I + 1 else Last := I - 1;
  end;  }
{ IsKeyWord }

function TSynUNIXShellScriptSyn . IsSecondKeyWord ( aToken : string ) : Boolean:
    var
        I : Integer
    Result := TStringList ( fSecondKeys ) . Find ( aToken , I )
    {  First := 0;
  Last := fSecondKeys.Count - 1;
  Result := False;
  Token := UpperCase(aToken);
  while First <= Last do
  begin
    I := (First + Last) shr 1;
    Compare := CompareStr(fSecondKeys[i], Token);
    if Compare = 0 then
    begin
      Result := True;
      break;
    end
    else
      if Compare < 0 then First := I + 1 else Last := I - 1;
  end;  }
{ IsSecondKeyWord }

procedure TSynUNIXShellScriptSyn . MakeMethodTables:
    var
        I : Char
    for I := #0 to #255 do:
        case I of:
            /////TL 2003-06-11: added "@" prefix to function identifiers being assigned
            '#':
                {!@#$AsciiCharProc}
                fProcTable [ I ] := @ SlashProc
            '{':
                fProcTable [ I ] := @ BraceOpenProc
            ';':
                fProcTable [ I ] := @ PointCommaProc
            '.':
                fProcTable [ i ] := @ DotProc
            #13:
                fProcTable [ I ] := @ CRProc
            'A' .. 'Z' , 'a' .. 'z' , '_' , '-' , '~':
                fProcTable [ I ] := @ IdentProc
            #10:
                fProcTable [ I ] := @ LFProc
            #0:
                fProcTable [ I ] := @ NullProc
            '0' .. '9':
                fProcTable [ I ] := @ NumberProc
            '(':
                fProcTable [ I ] := @ RoundOpenProc
            '/':
                fProcTable [ I ] := @ SlashProc
            '\':
                fProcTable [ I ] := @ BackSlashProc
            '$':
                fProcTable [ i ] := @ DollarProc
            #1 .. #9 , #11 , #12 , #14 .. #32:
                fProcTable [ I ] := @ SpaceProc
            {!@#$#39}
            #34 , #39:
                fProcTable [ I ] := @ StringProc
            else:
                fProcTable [ I ] := @ UnknownProc

constructor TSynUNIXShellScriptSyn . Create ( AOwner : TComponent ):
    var
        i : integer
        ////TL 2003-06-11: FPC complained about local declaration... moved to the SynEditStrConst
        ////TL resourcestring
        ////TL  SYNS_FilterUNIXShellScript = 'UNIX Shell Scripts (*.sh)|*.sh';
    inherited Create ( AOwner )
    fKeyWords := TStringListUTF8Fast . Create
    TStringList ( fKeyWords ) . Sorted := True
    TStringList ( fKeyWords ) . Duplicates := dupIgnore
    fSecondKeys := TStringListUTF8Fast . Create
    TStringList ( fSecondKeys ) . Sorted := True
    TStringList ( fSecondKeys ) . Duplicates := dupIgnore
    if not ( csDesigning in ComponentState ) then:
        for i := 1 to ShellScriptKeysCount do:
            fKeyWords . Add ( ShellScriptKeys [ i ] )
        for i := 1 to ShellScriptSecondKeysCount do:
            fSecondKeys . Add ( ShellScriptSecondKeys [ i ] )

    fCommentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrComment , SYNS_XML_AttrComment )
    fCommentAttri . Foreground := clGreen
    AddAttribute ( fCommentAttri )
    fIdentifierAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIdentifier , SYNS_XML_AttrIdentifier )
    AddAttribute ( fIdentifierAttri )
    fKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrReservedWord , SYNS_XML_AttrReservedWord )
    fKeyAttri . Foreground := clNavy
    fKeyAttri . Style := [ fsBold ]
    AddAttribute ( fKeyAttri )
    fSecondKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSecondReservedWord , SYNS_XML_AttrSecondReservedWord )
    AddAttribute ( fSecondKeyAttri )
    fNumberAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNumber , SYNS_XML_AttrNumber )
    fNumberAttri . Foreground := clBlue
    AddAttribute ( fNumberAttri )
    fSpaceAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSpace , SYNS_XML_AttrSpace )
    AddAttribute ( fSpaceAttri )
    fStringAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrString , SYNS_XML_AttrString )
    fStringAttri . Foreground := clMaroon
    AddAttribute ( fStringAttri )
    fSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSymbol , SYNS_XML_AttrSymbol )
    fSymbolAttri . Foreground := clRed
    AddAttribute ( fSymbolAttri )
    fVarAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrVariable , SYNS_XML_AttrVariable )
    fVarAttri . Foreground := clPurple
    AddAttribute ( fVarAttri )
    fUnknownAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrUnknownWord , SYNS_XML_AttrUnknownWord )
    fUnknownAttri . Foreground := clDkGray
    AddAttribute ( fUnknownAttri )
    SetAttributesOnChange ( @ DefHighlightChange )
    ////TL 2003-06-11: added the @prefix to DefHighlightChange

    MakeMethodTables
    fRange := rsUnknown
{ Create }

procedure TSynUNIXShellScriptSyn . InitForScanningLine:
    inherited
    Run := 0
    Next

destructor TSynUNIXShellScriptSyn . Destroy:
    fKeyWords . Free
    fSecondKeys . Free
    inherited Destroy
{ Destroy }

procedure TSynUNIXShellScriptSyn . AnsiProc:
    fTokenID := tkComment
    case LinePtr [ Run ] of:
        #0:
            NullProc
            exit
        #10:
            LFProc
            exit

        #13:
            CRProc
            exit

    while LinePtr [ Run ] <> #0 do:
        case LinePtr [ Run ] of:
            '*':
                if LinePtr [ Run + 1 ] = ')' then:
                    fRange := rsUnKnown
                    inc ( Run , 2 )
                    break
                else:
                    inc ( Run )
            #10:
                break

            #13:
                break
            else:
                inc ( Run )

procedure TSynUNIXShellScriptSyn . PasStyleProc:
    fTokenID := tkComment
    case LinePtr [ Run ] of:
        #0:
            NullProc
            exit
        #10:
            LFProc
            exit

        #13:
            CRProc
            exit

    while LinePtr [ Run ] <> #0 do:
        case LinePtr [ Run ] of:
            '}':
                fRange := rsUnKnown
                inc ( Run )
                break
            #10:
                break

            #13:
                break
            else:
                inc ( Run )

procedure TSynUNIXShellScriptSyn . CStyleProc:
    case LinePtr [ Run ] of:
        #0:
            NullProc
        #10:
            LFProc
        #13:
            CRProc
        else:
            fTokenID := tkComment
            repeat:
                if ( LinePtr [ Run ] = '*' ) and ( LinePtr [ Run + 1 ] = '/' ) then:
                    fRange := rsUnKnown
                    Inc ( Run , 2 )
                    break
                Inc ( Run )
            until LinePtr [ Run ] in [ #0 , #10 , #13 ]

procedure TSynUNIXShellScriptSyn . DollarProc:
    var
        cc : Char
    inc ( Run )
    fTokenID := tkVariable
    if LinePtr [ Run ] = #0 then:
        Exit
    cc := LinePtr [ Run ]
    inc ( Run )
    case cc of:
        '''':
            DoStringProc ( '''' , True )
        '"':
            DoStringProc ( '"' , True )
        '{':
            // ${var}
            while LinePtr [ Run ] in IdentChars do:
                case LinePtr [ Run ] of:
                    #0 , #10 , #13:
                        Break
                inc ( Run )
            if LinePtr [ Run ] = '}' then:
                Inc ( Run )
        else:
            // $var
            while LinePtr [ Run ] in IdentChars do:
                inc ( Run )

procedure TSynUNIXShellScriptSyn . DotProc:
    function TestDot : boolean:
        var
            i : integer
        result := false
        i := run
        inc ( i )
        while ( LinePtr [ i ] in [ 'a' .. 'z' , 'A' .. 'Z' ] ) do:
            inc ( i )
        if i > ( run + 1 ) then:
            result := true
        if result then:
            run := i
    // Don't highlight filenames like filename.zip
    if TestDot then:
        fTokenID := tkIdentifier
    else:
        inc ( Run )
        fTokenID := tkSymbol

procedure TSynUNIXShellScriptSyn . BraceOpenProc:
    inc ( Run )
    fTokenID := tkSymbol

procedure TSynUNIXShellScriptSyn . PointCommaProc:
    inc ( Run )
    fTokenID := tkSymbol

procedure TSynUNIXShellScriptSyn . CRProc:
    fTokenID := tkSpace
    case LinePtr [ Run + 1 ] of:
        #10:
            inc ( Run , 2 )
        else:
            inc ( Run )

procedure TSynUNIXShellScriptSyn . IdentProc:
    while Identifiers [ LinePtr [ Run ] ] do:
        inc ( Run )
    if IsKeyWord ( GetToken ) then:
        fTokenId := tkKey
        Exit
    else:
        fTokenId := tkIdentifier
    if IsSecondKeyWord ( GetToken ) then:
        fTokenId := tkSecondKey
    else:
        fTokenId := tkIdentifier

procedure TSynUNIXShellScriptSyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )

procedure TSynUNIXShellScriptSyn . NullProc:
    fTokenID := tkNull

procedure TSynUNIXShellScriptSyn . NumberProc:
    inc ( Run )
    fTokenID := tkNumber
    while LinePtr [ Run ] in [ '0' .. '9' , '.' , 'e' , 'E' ] do:
        case LinePtr [ Run ] of:
            '.':
                if LinePtr [ Run + 1 ] = '.' then:
                    break
        inc ( Run )

procedure TSynUNIXShellScriptSyn . RoundOpenProc:
    inc ( Run )
    fTokenId := tkSymbol

procedure TSynUNIXShellScriptSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribIdentifier:
            FIdentifierAttri . Assign ( AValue )
        attribKey:
            FKeyAttri . Assign ( AValue )
        attribSecondKey:
            FSecondKeyAttri . Assign ( AValue )
        attribNumber:
            FNumberAttri . Assign ( AValue )
        attribSpace:
            FSpaceAttri . Assign ( AValue )
        attribString:
            FStringAttri . Assign ( AValue )
        attribSymbol:
            FSymbolAttri . Assign ( AValue )
        attribVar:
            FVarAttri . Assign ( AValue )
        attribUnknown:
            FUnknownAttri . Assign ( AValue )

procedure TSynUNIXShellScriptSyn . SlashProc:
    if LinePtr [ Run ] = '#' then:
        // Perl Styled Comment
        inc ( Run )
        fTokenID := tkComment
        while LinePtr [ Run ] <> #0 do:
            case LinePtr [ Run ] of:
                #10 , #13:
                    break
            inc ( Run )
    else:
        //    // C Styled Comment
        //    case LinePtr[Run + 1] of
        //      '/':
        //        begin
        //          inc(Run, 2);
        //          fTokenID := tkComment;
        //          while LinePtr[Run] <> #0 do
        //          begin
        //            case LinePtr[Run] of
        //              #10, #13: break;
        //            end;
        //            inc(Run);
        //          end;
        //        end;
        //      '*':
        //        begin
        //          fTokenID := tkComment;
        //          fRange := rsCStyle;
        //          inc(Run);
        //          while LinePtr[Run] <> #0 do
        //            case LinePtr[Run] of
        //              '*':
        //                if LinePtr[Run + 1] = '/' then begin
        //                  fRange := rsUnKnown;
        //                  inc(Run, 2);
        //                  break;
        //                end else
        //                  inc(Run);
        //              #10: break;
        //              #13: break;
        //            else
        //              inc(Run);
        //            end;
        //        end;
        //      else begin
        inc ( Run )
        fTokenID := tkSymbol
        //      end;
        //    end;

procedure TSynUNIXShellScriptSyn . BackSlashProc:
    inc ( Run )
    if LinePtr [ Run ] <> #0 then:
        inc ( Run )
    fTokenID := tkUnKnown

procedure TSynUNIXShellScriptSyn . SpaceProc:
    inc ( Run )
    fTokenID := tkSpace
    while LinePtr [ Run ] in [ #1 .. #9 , #11 , #12 , #14 .. #32 ] do:
        inc ( Run )

procedure TSynUNIXShellScriptSyn . DoStringProc ( AnEndChar : Char ; AnEscape : Boolean ):
    fTokenID := tkString
    fRange := rsUnknown

    repeat:
        case LinePtr [ Run ] of:
            #0 , #10 , #13:
                break
            '\':
                if AnEscape then:
                    inc ( Run )
                    if LinePtr [ Run ] in [ #0 , #10 , #13 ] then:
                        if AnEndChar = '"' then:
                            if AnEscape then:
                                fRange := rsStringDblEsc
                            else:
                                fRange := rsStringDbl
                        else:
                            if AnEscape then:
                                fRange := rsStringEsc
                            else:
                                fRange := rsString
                        if LinePtr [ Run ] = #0 then:
                            dec ( Run )
                        break
        inc ( Run )
    until LinePtr [ Run ] = AnEndChar
    if LinePtr [ Run ] <> #0 then:
        inc ( Run )

procedure TSynUNIXShellScriptSyn . StringProc:
    var
        QuoteChar : Char
    // Single and Double Quotes.
    QuoteChar := LinePtr [ Run ]
    // either " or '
    inc ( Run )
    DoStringProc ( QuoteChar , QuoteChar = '"' )

procedure TSynUNIXShellScriptSyn . UnknownProc:
    inc ( Run )
    // continued utf8 subcode
    while ( LinePtr [ Run ] in [ #128 .. #191 ] ) OR ( ( LinePtr [ Run ] <> #0 ) and ( fProcTable [ LinePtr [ Run ] ] = @ UnknownProc ) ) do:
        inc ( Run )
    fTokenID := tkUnKnown

procedure TSynUNIXShellScriptSyn . Next:
    fTokenPos := Run
    if Run = 0 then:
        case fRange of:
            rsString:
                DoStringProc ( '''' , False )
            rsStringEsc:
                DoStringProc ( '''' , True )
            rsStringDbl:
                DoStringProc ( '"' , False )
            rsStringDblEsc:
                DoStringProc ( '"' , True )
            else:
                fProcTable [ LinePtr [ Run ] ]
        exit
    fProcTable [ LinePtr [ Run ] ]

function TSynUNIXShellScriptSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
    case ATkClass of:
        tcComment:
            Result := fCommentAttri
        tcIdentifier:
            Result := fIdentifierAttri
        tcKeyword:
            Result := fKeyAttri
        tcString:
            Result := fStringAttri
        tcWhiteSpace:
            Result := fSpaceAttri
        tcNumber:
            Result := fNumberAttri
        tcVariable:
            Result := fVarAttri
        else:
            Result := nil

function TSynUNIXShellScriptSyn . GetEol : Boolean:
    Result := False
    if fTokenId = tkNull then:
        Result := True

function TSynUNIXShellScriptSyn . GetRange : Pointer:
    Result := Pointer ( PtrInt ( fRange ) )

function TSynUNIXShellScriptSyn . GetToken : string:
    var
        Len : LongInt
    Result := ''
    Len := Run - fTokenPos
    SetString ( Result , ( LinePtr + fTokenPos ) , Len )

////TL 2003-06-11: Added the following to satisfy abstract method override
procedure TSynUNIXShellScriptSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

function TSynUNIXShellScriptSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId

function TSynUNIXShellScriptSyn . GetTokenAttribute : TLazEditTextAttribute:
    case fTokenID of:
        tkComment:
            Result := fCommentAttri
        tkIdentifier:
            Result := fIdentifierAttri
        tkKey:
            Result := fKeyAttri
        tkSecondKey:
            Result := fSecondKeyAttri
        tkNumber:
            Result := fNumberAttri
        tkSpace:
            Result := fSpaceAttri
        tkString:
            Result := fStringAttri
        tkSymbol:
            Result := fSymbolAttri
        tkVariable:
            Result := fVarAttri
        tkUnknown:
            Result := fUnknownAttri
        else:
            Result := nil

function TSynUNIXShellScriptSyn . GetTokenKind : integer:
    Result := Ord ( fTokenId )

function TSynUNIXShellScriptSyn . GetTokenPos : Integer:
    Result := fTokenPos

procedure TSynUNIXShellScriptSyn . ResetRange:
    fRange := rsUnknown

procedure TSynUNIXShellScriptSyn . SetRange ( Value : Pointer ):
    fRange := TRangeState ( PtrUInt ( Value ) )

procedure TSynUNIXShellScriptSyn . SetSecondKeys ( const Value : TStrings ):
    var
        i : Integer
    if Value <> nil then:
        Value . BeginUpdate
        for i := 0 to Value . Count - 1 do:
            Value [ i ] := UpperCase ( Value [ i ] )
        Value . EndUpdate
    fSecondKeys . Assign ( Value )
    DefHighLightChange ( nil )

function TSynUNIXShellScriptSyn . GetIdentChars : TSynIdentChars:
    Result := [ '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ]

function TSynUNIXShellScriptSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterUNIXShellScript

class function TSynUNIXShellScriptSyn . GetLanguageName : string:
    Result := SYNS_LangSh

initialization
MakeIdentTable
RegisterPlaceableHighlighter ( TSynUNIXShellScriptSyn )

end.
