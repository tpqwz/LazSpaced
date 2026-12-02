{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterPerl.pas, released 2000-04-10.
The Original Code is based on the DcjSynPerl.pas file from the
mwEdit component suite by Martin Waldenburg and other developers, the Initial
Author of this file is Michael Trier.
All Rights Reserved.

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

Known Issues:
  - Using q, qq, qw, qx, m, s, tr will not properly parse the contained
    information.
  - Not very optimized.
-------------------------------------------------------------------------------}
{
@abstract(Provides a Perl syntax highlighter for SynEdit)
@author(Michael Trier)
@created(1999, converted to SynEdit 2000-04-10 by Michael Hieke)
@lastmod(2000-06-23)
The SynHighlighterPerl unit provides SynEdit with a Perl syntax highlighter.
}
unit SynHighlighterPerl

{$I synedit.inc}

interface

uses SysUtils , Classes , LCLIntf , LCLType , Controls , Graphics , SynEditTypes , SynEditHighlighter , SynEditStrConst , LazEditTextAttributes , LazEditHighlighter

type
    TtkTokenKind = ( tkComment , tkIdentifier , tkKey , tkNull , tkNumber , tkOperator , tkPragma , tkSpace , tkString , tkSymbol , tkUnknown , tkVariable )

    TProcTableProc = procedure of object
    TIdentFuncTableFunc = function : TtkTokenKind of object

    { TSynPerlSyn }

    TSynPerlSyn = class ( TSynCustomHighlighter ):
        private
        type
            TSynPasAttribute = ( attribComment , attribIdentifier , attribInvalid , attribKey , attribNumber , attribOperator , attribPragma , attribSpace , attribString , attribSymbol , attribVariable )
        private
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        Run : LongInt
        fStringLen : Integer
        fToIdent : PChar
        fTokenPos : Integer
        FTokenID : TtkTokenKind
        fIdentFuncTable : array [ 0 .. 2167 ] of TIdentFuncTableFunc
        fCommentAttri : TLazEditHighlighterAttributes
        fIdentifierAttri : TLazEditHighlighterAttributes
        fInvalidAttri : TLazEditHighlighterAttributes
        fKeyAttri : TLazEditHighlighterAttributes
        fNumberAttri : TLazEditHighlighterAttributes
        fOperatorAttri : TLazEditHighlighterAttributes
        fPragmaAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fStringAttri : TLazEditHighlighterAttributes
        fSymbolAttri : TLazEditHighlighterAttributes
        fVariableAttri : TLazEditHighlighterAttributes
        function KeyHash ( ToHash : PChar ) : Integer
        function KeyComp ( const aKey : String ) : Boolean
        function Func109 : TtkTokenKind
        function Func113 : TtkTokenKind
        function Func196 : TtkTokenKind
        function Func201 : TtkTokenKind
        function Func204 : TtkTokenKind
        function Func207 : TtkTokenKind
        function Func209 : TtkTokenKind
        function Func211 : TtkTokenKind
        function Func214 : TtkTokenKind
        function Func216 : TtkTokenKind
        function Func219 : TtkTokenKind
        function Func221 : TtkTokenKind
        function Func224 : TtkTokenKind
        function Func225 : TtkTokenKind
        function Func226 : TtkTokenKind
        function Func230 : TtkTokenKind
        function Func232 : TtkTokenKind
        function Func233 : TtkTokenKind
        function Func248 : TtkTokenKind
        function Func254 : TtkTokenKind
        function Func255 : TtkTokenKind
        function Func257 : TtkTokenKind
        function Func262 : TtkTokenKind
        function Func263 : TtkTokenKind
        function Func269 : TtkTokenKind
        function Func280 : TtkTokenKind
        function Func282 : TtkTokenKind
        function Func306 : TtkTokenKind
        function Func307 : TtkTokenKind
        function Func310 : TtkTokenKind
        function Func314 : TtkTokenKind
        function Func317 : TtkTokenKind
        function Func318 : TtkTokenKind
        function Func320 : TtkTokenKind
        function Func322 : TtkTokenKind
        function Func325 : TtkTokenKind
        function Func326 : TtkTokenKind
        function Func327 : TtkTokenKind
        function Func330 : TtkTokenKind
        function Func331 : TtkTokenKind
        function Func333 : TtkTokenKind
        function Func335 : TtkTokenKind
        function Func337 : TtkTokenKind
        function Func338 : TtkTokenKind
        function Func340 : TtkTokenKind
        function Func345 : TtkTokenKind
        function Func346 : TtkTokenKind
        function Func368 : TtkTokenKind
        function Func401 : TtkTokenKind
        function Func412 : TtkTokenKind
        function Func413 : TtkTokenKind
        function Func415 : TtkTokenKind
        function Func419 : TtkTokenKind
        function Func420 : TtkTokenKind
        function Func421 : TtkTokenKind
        function Func424 : TtkTokenKind
        function Func425 : TtkTokenKind
        function Func426 : TtkTokenKind
        function Func428 : TtkTokenKind
        function Func430 : TtkTokenKind
        function Func431 : TtkTokenKind
        function Func432 : TtkTokenKind
        function Func433 : TtkTokenKind
        function Func434 : TtkTokenKind
        function Func436 : TtkTokenKind
        function Func437 : TtkTokenKind
        function Func438 : TtkTokenKind
        function Func439 : TtkTokenKind
        function Func440 : TtkTokenKind
        function Func441 : TtkTokenKind
        function Func442 : TtkTokenKind
        function Func444 : TtkTokenKind
        function Func445 : TtkTokenKind
        function Func447 : TtkTokenKind
        function Func448 : TtkTokenKind
        function Func456 : TtkTokenKind
        function Func458 : TtkTokenKind
        function Func470 : TtkTokenKind
        function Func477 : TtkTokenKind
        function Func502 : TtkTokenKind
        function Func522 : TtkTokenKind
        function Func523 : TtkTokenKind
        function Func525 : TtkTokenKind
        function Func527 : TtkTokenKind
        function Func530 : TtkTokenKind
        function Func531 : TtkTokenKind
        function Func534 : TtkTokenKind
        function Func535 : TtkTokenKind
        function Func536 : TtkTokenKind
        function Func537 : TtkTokenKind
        function Func539 : TtkTokenKind
        function Func542 : TtkTokenKind
        function Func543 : TtkTokenKind
        function Func545 : TtkTokenKind
        function Func546 : TtkTokenKind
        function Func547 : TtkTokenKind
        function Func548 : TtkTokenKind
        function Func549 : TtkTokenKind
        function Func552 : TtkTokenKind
        function Func555 : TtkTokenKind
        function Func556 : TtkTokenKind
        function Func557 : TtkTokenKind
        function Func562 : TtkTokenKind
        function Func569 : TtkTokenKind
        function Func570 : TtkTokenKind
        function Func622 : TtkTokenKind
        function Func624 : TtkTokenKind
        function Func627 : TtkTokenKind
        function Func630 : TtkTokenKind
        function Func632 : TtkTokenKind
        function Func637 : TtkTokenKind
        function Func640 : TtkTokenKind
        function Func642 : TtkTokenKind
        function Func643 : TtkTokenKind
        function Func645 : TtkTokenKind
        function Func647 : TtkTokenKind
        function Func648 : TtkTokenKind
        function Func649 : TtkTokenKind
        function Func650 : TtkTokenKind
        function Func651 : TtkTokenKind
        function Func652 : TtkTokenKind
        function Func655 : TtkTokenKind
        function Func656 : TtkTokenKind
        function Func657 : TtkTokenKind
        function Func658 : TtkTokenKind
        function Func665 : TtkTokenKind
        function Func666 : TtkTokenKind
        function Func667 : TtkTokenKind
        function Func672 : TtkTokenKind
        function Func675 : TtkTokenKind
        function Func677 : TtkTokenKind
        function Func687 : TtkTokenKind
        function Func688 : TtkTokenKind
        function Func716 : TtkTokenKind
        function Func719 : TtkTokenKind
        function Func727 : TtkTokenKind
        function Func728 : TtkTokenKind
        function Func731 : TtkTokenKind
        function Func734 : TtkTokenKind
        function Func740 : TtkTokenKind
        function Func741 : TtkTokenKind
        function Func743 : TtkTokenKind
        function Func746 : TtkTokenKind
        function Func749 : TtkTokenKind
        function Func750 : TtkTokenKind
        function Func752 : TtkTokenKind
        function Func753 : TtkTokenKind
        function Func754 : TtkTokenKind
        function Func759 : TtkTokenKind
        function Func761 : TtkTokenKind
        function Func762 : TtkTokenKind
        function Func763 : TtkTokenKind
        function Func764 : TtkTokenKind
        function Func765 : TtkTokenKind
        function Func768 : TtkTokenKind
        function Func769 : TtkTokenKind
        function Func773 : TtkTokenKind
        function Func774 : TtkTokenKind
        function Func775 : TtkTokenKind
        function Func815 : TtkTokenKind
        function Func821 : TtkTokenKind
        function Func841 : TtkTokenKind
        function Func842 : TtkTokenKind
        function Func845 : TtkTokenKind
        function Func853 : TtkTokenKind
        function Func855 : TtkTokenKind
        function Func857 : TtkTokenKind
        function Func860 : TtkTokenKind
        function Func864 : TtkTokenKind
        function Func867 : TtkTokenKind
        function Func868 : TtkTokenKind
        function Func869 : TtkTokenKind
        function Func870 : TtkTokenKind
        function Func873 : TtkTokenKind
        function Func874 : TtkTokenKind
        function Func876 : TtkTokenKind
        function Func877 : TtkTokenKind
        function Func878 : TtkTokenKind
        function Func881 : TtkTokenKind
        function Func883 : TtkTokenKind
        function Func890 : TtkTokenKind
        function Func892 : TtkTokenKind
        function Func906 : TtkTokenKind
        function Func933 : TtkTokenKind
        function Func954 : TtkTokenKind
        function Func956 : TtkTokenKind
        function Func965 : TtkTokenKind
        function Func968 : TtkTokenKind
        function Func974 : TtkTokenKind
        function Func978 : TtkTokenKind
        function Func981 : TtkTokenKind
        function Func985 : TtkTokenKind
        function Func986 : TtkTokenKind
        function Func988 : TtkTokenKind
        function Func1056 : TtkTokenKind
        function Func1077 : TtkTokenKind
        function Func1079 : TtkTokenKind
        function Func1084 : TtkTokenKind
        function Func1086 : TtkTokenKind
        function Func1091 : TtkTokenKind
        function Func1093 : TtkTokenKind
        function Func1095 : TtkTokenKind
        function Func1103 : TtkTokenKind
        function Func1105 : TtkTokenKind
        function Func1107 : TtkTokenKind
        function Func1136 : TtkTokenKind
        function Func1158 : TtkTokenKind
        function Func1165 : TtkTokenKind
        function Func1169 : TtkTokenKind
        function Func1172 : TtkTokenKind
        function Func1176 : TtkTokenKind
        function Func1202 : TtkTokenKind
        function Func1211 : TtkTokenKind
        function Func1215 : TtkTokenKind
        function Func1218 : TtkTokenKind
        function Func1223 : TtkTokenKind
        function Func1230 : TtkTokenKind
        function Func1273 : TtkTokenKind
        function Func1277 : TtkTokenKind
        function Func1283 : TtkTokenKind
        function Func1327 : TtkTokenKind
        function Func1343 : TtkTokenKind
        function Func1361 : TtkTokenKind
        function Func1379 : TtkTokenKind
        function Func1396 : TtkTokenKind
        function Func1402 : TtkTokenKind
        function Func1404 : TtkTokenKind
        function Func1409 : TtkTokenKind
        function Func1421 : TtkTokenKind
        function Func1425 : TtkTokenKind
        function Func1440 : TtkTokenKind
        function Func1520 : TtkTokenKind
        function Func1523 : TtkTokenKind
        function Func1673 : TtkTokenKind
        function Func1752 : TtkTokenKind
        function Func1762 : TtkTokenKind
        function Func1768 : TtkTokenKind
        function Func2167 : TtkTokenKind
        procedure AndSymbolProc
        procedure CRProc
        procedure ColonProc
        procedure CommentProc
        procedure EqualProc
        procedure GreaterProc
        procedure IdentProc
        procedure LFProc
        procedure LowerProc
        procedure MinusProc
        procedure NotSymbolProc
        procedure NullProc
        procedure NumberProc
        procedure OrSymbolProc
        procedure PlusProc
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        procedure SlashProc
        procedure SpaceProc
        procedure StarProc
        procedure StringInterpProc
        procedure StringLiteralProc
        procedure SymbolProc
        procedure XOrSymbolProc
        procedure UnknownProc
        function AltFunc : TtkTokenKind
        procedure InitIdent
        function IdentKind ( MayBe : PChar ) : TtkTokenKind
        procedure MakeMethodTables
        protected
        function GetIdentChars : TSynIdentChars; override;
        function GetInitialDefaultFileFilterMask : string; override;
        public
        class function GetLanguageName : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; override;
        function GetEol : Boolean; override;
        function GetTokenID : TtkTokenKind
        procedure InitForScanningLine; override;
        function GetToken : String; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenKind : integer; override;
        function GetTokenPos : Integer; override;
        procedure Next; override;
        published
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property IdentifierAttri : TLazEditHighlighterAttributes index attribIdentifier read fIdentifierAttri write SetAttribute
        property InvalidAttri : TLazEditHighlighterAttributes index attribInvalid read fInvalidAttri write SetAttribute
        property KeyAttri : TLazEditHighlighterAttributes index attribKey read fKeyAttri write SetAttribute
        property NumberAttri : TLazEditHighlighterAttributes index attribNumber read fNumberAttri write SetAttribute
        property OperatorAttri : TLazEditHighlighterAttributes index attribOperator read fOperatorAttri write SetAttribute
        property PragmaAttri : TLazEditHighlighterAttributes index attribPragma read fPragmaAttri write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read fSpaceAttri write SetAttribute
        property StringAttri : TLazEditHighlighterAttributes index attribString read fStringAttri write SetAttribute
        property SymbolAttri : TLazEditHighlighterAttributes index attribSymbol read fSymbolAttri write SetAttribute
        property VariableAttri : TLazEditHighlighterAttributes index attribVariable read fVariableAttri write SetAttribute

implementation

var
    Identifiers : array [ #0 .. #255 ] of ByteBool
    //  mHashTable: array[#0..#255] of Integer;

procedure MakeIdentTable:
    var
        I : Char
    for I := #0 to #255 do:
        Case I of:
            '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z':
                Identifiers [ I ] := True
            else:
                Identifiers [ I ] := False
        {Case I in['%', '@', '$', '_', 'a'..'z', 'A'..'Z'] of
      True:
        begin
          if (I > #64) and (I < #91) then mHashTable[I] := Ord(I) - 64 else
            if (I > #96) then mHashTable[I] := Ord(I) - 95;
        end;
    else mHashTable[I] := 0;
    end;}

procedure TSynPerlSyn . InitIdent:
    var
        I : Integer
    for I := 0 to 2167 do:
        Case I of:
            109:
                fIdentFuncTable [ I ] := @ Func109
            113:
                fIdentFuncTable [ I ] := @ func113
            196:
                fIdentFuncTable [ I ] := @ func196
            201:
                fIdentFuncTable [ I ] := @ func201
            204:
                fIdentFuncTable [ I ] := @ func204
            207:
                fIdentFuncTable [ I ] := @ func207
            209:
                fIdentFuncTable [ I ] := @ func209
            211:
                fIdentFuncTable [ I ] := @ func211
            214:
                fIdentFuncTable [ I ] := @ func214
            216:
                fIdentFuncTable [ I ] := @ func216
            219:
                fIdentFuncTable [ I ] := @ func219
            221:
                fIdentFuncTable [ I ] := @ func221
            224:
                fIdentFuncTable [ I ] := @ func224
            225:
                fIdentFuncTable [ I ] := @ func225
            226:
                fIdentFuncTable [ I ] := @ func226
            230:
                fIdentFuncTable [ I ] := @ func230
            232:
                fIdentFuncTable [ I ] := @ func232
            233:
                fIdentFuncTable [ I ] := @ func233
            248:
                fIdentFuncTable [ I ] := @ func248
            254:
                fIdentFuncTable [ I ] := @ func254
            255:
                fIdentFuncTable [ I ] := @ func255
            257:
                fIdentFuncTable [ I ] := @ func257
            262:
                fIdentFuncTable [ I ] := @ func262
            263:
                fIdentFuncTable [ I ] := @ func263
            269:
                fIdentFuncTable [ I ] := @ func269
            280:
                fIdentFuncTable [ I ] := @ func280
            282:
                fIdentFuncTable [ I ] := @ func282
            306:
                fIdentFuncTable [ I ] := @ func306
            307:
                fIdentFuncTable [ I ] := @ func307
            310:
                fIdentFuncTable [ I ] := @ func310
            314:
                fIdentFuncTable [ I ] := @ func314
            317:
                fIdentFuncTable [ I ] := @ func317
            318:
                fIdentFuncTable [ I ] := @ func318
            320:
                fIdentFuncTable [ I ] := @ func320
            322:
                fIdentFuncTable [ I ] := @ func322
            325:
                fIdentFuncTable [ I ] := @ func325
            326:
                fIdentFuncTable [ I ] := @ func326
            327:
                fIdentFuncTable [ I ] := @ func327
            330:
                fIdentFuncTable [ I ] := @ func330
            331:
                fIdentFuncTable [ I ] := @ func331
            333:
                fIdentFuncTable [ I ] := @ func333
            335:
                fIdentFuncTable [ I ] := @ func335
            337:
                fIdentFuncTable [ I ] := @ func337
            338:
                fIdentFuncTable [ I ] := @ func338
            340:
                fIdentFuncTable [ I ] := @ func340
            345:
                fIdentFuncTable [ I ] := @ func345
            346:
                fIdentFuncTable [ I ] := @ func346
            368:
                fIdentFuncTable [ I ] := @ func368
            401:
                fIdentFuncTable [ I ] := @ func401
            412:
                fIdentFuncTable [ I ] := @ func412
            413:
                fIdentFuncTable [ I ] := @ func413
            415:
                fIdentFuncTable [ I ] := @ func415
            419:
                fIdentFuncTable [ I ] := @ func419
            420:
                fIdentFuncTable [ I ] := @ func420
            421:
                fIdentFuncTable [ I ] := @ func421
            424:
                fIdentFuncTable [ I ] := @ func424
            425:
                fIdentFuncTable [ I ] := @ func425
            426:
                fIdentFuncTable [ I ] := @ func426
            428:
                fIdentFuncTable [ I ] := @ func428
            430:
                fIdentFuncTable [ I ] := @ func430
            431:
                fIdentFuncTable [ I ] := @ func431
            432:
                fIdentFuncTable [ I ] := @ func432
            433:
                fIdentFuncTable [ I ] := @ func433
            434:
                fIdentFuncTable [ I ] := @ func434
            436:
                fIdentFuncTable [ I ] := @ func436
            437:
                fIdentFuncTable [ I ] := @ func437
            438:
                fIdentFuncTable [ I ] := @ func438
            439:
                fIdentFuncTable [ I ] := @ func439
            440:
                fIdentFuncTable [ I ] := @ func440
            441:
                fIdentFuncTable [ I ] := @ func441
            442:
                fIdentFuncTable [ I ] := @ func442
            444:
                fIdentFuncTable [ I ] := @ func444
            445:
                fIdentFuncTable [ I ] := @ func445
            447:
                fIdentFuncTable [ I ] := @ func447
            448:
                fIdentFuncTable [ I ] := @ func448
            456:
                fIdentFuncTable [ I ] := @ func456
            458:
                fIdentFuncTable [ I ] := @ func458
            470:
                fIdentFuncTable [ I ] := @ func470
            477:
                fIdentFuncTable [ I ] := @ func477
            502:
                fIdentFuncTable [ I ] := @ func502
            522:
                fIdentFuncTable [ I ] := @ func522
            523:
                fIdentFuncTable [ I ] := @ func523
            525:
                fIdentFuncTable [ I ] := @ func525
            527:
                fIdentFuncTable [ I ] := @ func527
            530:
                fIdentFuncTable [ I ] := @ func530
            531:
                fIdentFuncTable [ I ] := @ func531
            534:
                fIdentFuncTable [ I ] := @ func534
            535:
                fIdentFuncTable [ I ] := @ func535
            536:
                fIdentFuncTable [ I ] := @ func536
            537:
                fIdentFuncTable [ I ] := @ func537
            539:
                fIdentFuncTable [ I ] := @ func539
            542:
                fIdentFuncTable [ I ] := @ func542
            543:
                fIdentFuncTable [ I ] := @ func543
            545:
                fIdentFuncTable [ I ] := @ func545
            546:
                fIdentFuncTable [ I ] := @ func546
            547:
                fIdentFuncTable [ I ] := @ func547
            548:
                fIdentFuncTable [ I ] := @ func548
            549:
                fIdentFuncTable [ I ] := @ func549
            552:
                fIdentFuncTable [ I ] := @ func552
            555:
                fIdentFuncTable [ I ] := @ func555
            556:
                fIdentFuncTable [ I ] := @ func556
            557:
                fIdentFuncTable [ I ] := @ func557
            562:
                fIdentFuncTable [ I ] := @ func562
            569:
                fIdentFuncTable [ I ] := @ func569
            570:
                fIdentFuncTable [ I ] := @ func570
            622:
                fIdentFuncTable [ I ] := @ func622
            624:
                fIdentFuncTable [ I ] := @ func624
            627:
                fIdentFuncTable [ I ] := @ func627
            630:
                fIdentFuncTable [ I ] := @ func630
            632:
                fIdentFuncTable [ I ] := @ func632
            637:
                fIdentFuncTable [ I ] := @ func637
            640:
                fIdentFuncTable [ I ] := @ func640
            642:
                fIdentFuncTable [ I ] := @ func642
            643:
                fIdentFuncTable [ I ] := @ func643
            645:
                fIdentFuncTable [ I ] := @ func645
            647:
                fIdentFuncTable [ I ] := @ func647
            648:
                fIdentFuncTable [ I ] := @ func648
            649:
                fIdentFuncTable [ I ] := @ func649
            650:
                fIdentFuncTable [ I ] := @ func650
            651:
                fIdentFuncTable [ I ] := @ func651
            652:
                fIdentFuncTable [ I ] := @ func652
            655:
                fIdentFuncTable [ I ] := @ func655
            656:
                fIdentFuncTable [ I ] := @ func656
            657:
                fIdentFuncTable [ I ] := @ func657
            658:
                fIdentFuncTable [ I ] := @ func658
            665:
                fIdentFuncTable [ I ] := @ func665
            666:
                fIdentFuncTable [ I ] := @ func666
            667:
                fIdentFuncTable [ I ] := @ func667
            672:
                fIdentFuncTable [ I ] := @ func672
            675:
                fIdentFuncTable [ I ] := @ func675
            677:
                fIdentFuncTable [ I ] := @ func677
            687:
                fIdentFuncTable [ I ] := @ func687
            688:
                fIdentFuncTable [ I ] := @ func688
            716:
                fIdentFuncTable [ I ] := @ func716
            719:
                fIdentFuncTable [ I ] := @ func719
            727:
                fIdentFuncTable [ I ] := @ func727
            728:
                fIdentFuncTable [ I ] := @ func728
            731:
                fIdentFuncTable [ I ] := @ func731
            734:
                fIdentFuncTable [ I ] := @ func734
            740:
                fIdentFuncTable [ I ] := @ func740
            741:
                fIdentFuncTable [ I ] := @ func741
            743:
                fIdentFuncTable [ I ] := @ func743
            746:
                fIdentFuncTable [ I ] := @ func746
            749:
                fIdentFuncTable [ I ] := @ func749
            750:
                fIdentFuncTable [ I ] := @ func750
            752:
                fIdentFuncTable [ I ] := @ func752
            753:
                fIdentFuncTable [ I ] := @ func753
            754:
                fIdentFuncTable [ I ] := @ func754
            759:
                fIdentFuncTable [ I ] := @ func759
            761:
                fIdentFuncTable [ I ] := @ func761
            762:
                fIdentFuncTable [ I ] := @ func762
            763:
                fIdentFuncTable [ I ] := @ func763
            764:
                fIdentFuncTable [ I ] := @ func764
            765:
                fIdentFuncTable [ I ] := @ func765
            768:
                fIdentFuncTable [ I ] := @ func768
            769:
                fIdentFuncTable [ I ] := @ func769
            773:
                fIdentFuncTable [ I ] := @ func773
            774:
                fIdentFuncTable [ I ] := @ func774
            775:
                fIdentFuncTable [ I ] := @ func775
            815:
                fIdentFuncTable [ I ] := @ func815
            821:
                fIdentFuncTable [ I ] := @ func821
            841:
                fIdentFuncTable [ I ] := @ func841
            842:
                fIdentFuncTable [ I ] := @ func842
            845:
                fIdentFuncTable [ I ] := @ func845
            853:
                fIdentFuncTable [ I ] := @ func853
            855:
                fIdentFuncTable [ I ] := @ func855
            857:
                fIdentFuncTable [ I ] := @ func857
            860:
                fIdentFuncTable [ I ] := @ func860
            864:
                fIdentFuncTable [ I ] := @ func864
            867:
                fIdentFuncTable [ I ] := @ func867
            868:
                fIdentFuncTable [ I ] := @ func868
            869:
                fIdentFuncTable [ I ] := @ func869
            870:
                fIdentFuncTable [ I ] := @ func870
            873:
                fIdentFuncTable [ I ] := @ func873
            874:
                fIdentFuncTable [ I ] := @ func874
            876:
                fIdentFuncTable [ I ] := @ func876
            877:
                fIdentFuncTable [ I ] := @ func877
            878:
                fIdentFuncTable [ I ] := @ func878
            881:
                fIdentFuncTable [ I ] := @ func881
            883:
                fIdentFuncTable [ I ] := @ func883
            890:
                fIdentFuncTable [ I ] := @ func890
            892:
                fIdentFuncTable [ I ] := @ func892
            906:
                fIdentFuncTable [ I ] := @ func906
            933:
                fIdentFuncTable [ I ] := @ func933
            954:
                fIdentFuncTable [ I ] := @ func954
            956:
                fIdentFuncTable [ I ] := @ func956
            965:
                fIdentFuncTable [ I ] := @ func965
            968:
                fIdentFuncTable [ I ] := @ func968
            974:
                fIdentFuncTable [ I ] := @ func974
            978:
                fIdentFuncTable [ I ] := @ func978
            981:
                fIdentFuncTable [ I ] := @ func981
            985:
                fIdentFuncTable [ I ] := @ func985
            986:
                fIdentFuncTable [ I ] := @ func986
            988:
                fIdentFuncTable [ I ] := @ func988
            1056:
                fIdentFuncTable [ I ] := @ func1056
            1077:
                fIdentFuncTable [ I ] := @ func1077
            1079:
                fIdentFuncTable [ I ] := @ func1079
            1084:
                fIdentFuncTable [ I ] := @ func1084
            1086:
                fIdentFuncTable [ I ] := @ func1086
            1091:
                fIdentFuncTable [ I ] := @ func1091
            1093:
                fIdentFuncTable [ I ] := @ func1093
            1095:
                fIdentFuncTable [ I ] := @ func1095
            1103:
                fIdentFuncTable [ I ] := @ func1103
            1105:
                fIdentFuncTable [ I ] := @ func1105
            1107:
                fIdentFuncTable [ I ] := @ func1107
            1136:
                fIdentFuncTable [ I ] := @ func1136
            1158:
                fIdentFuncTable [ I ] := @ func1158
            1165:
                fIdentFuncTable [ I ] := @ func1165
            1169:
                fIdentFuncTable [ I ] := @ func1169
            1172:
                fIdentFuncTable [ I ] := @ func1172
            1176:
                fIdentFuncTable [ I ] := @ func1176
            1202:
                fIdentFuncTable [ I ] := @ func1202
            1211:
                fIdentFuncTable [ I ] := @ func1211
            1215:
                fIdentFuncTable [ I ] := @ func1215
            1218:
                fIdentFuncTable [ I ] := @ func1218
            1223:
                fIdentFuncTable [ I ] := @ func1223
            1230:
                fIdentFuncTable [ I ] := @ func1230
            1273:
                fIdentFuncTable [ I ] := @ func1273
            1277:
                fIdentFuncTable [ I ] := @ func1277
            1283:
                fIdentFuncTable [ I ] := @ func1283
            1327:
                fIdentFuncTable [ I ] := @ func1327
            1343:
                fIdentFuncTable [ I ] := @ func1343
            1361:
                fIdentFuncTable [ I ] := @ func1361
            1379:
                fIdentFuncTable [ I ] := @ func1379
            1396:
                fIdentFuncTable [ I ] := @ func1396
            1402:
                fIdentFuncTable [ I ] := @ func1402
            1404:
                fIdentFuncTable [ I ] := @ func1404
            1409:
                fIdentFuncTable [ I ] := @ func1409
            1421:
                fIdentFuncTable [ I ] := @ func1421
            1425:
                fIdentFuncTable [ I ] := @ func1425
            1440:
                fIdentFuncTable [ I ] := @ func1440
            1520:
                fIdentFuncTable [ I ] := @ func1520
            1523:
                fIdentFuncTable [ I ] := @ func1523
            1673:
                fIdentFuncTable [ I ] := @ func1673
            1752:
                fIdentFuncTable [ I ] := @ func1752
            1762:
                fIdentFuncTable [ I ] := @ func1762
            1768:
                fIdentFuncTable [ I ] := @ func1768
            2167:
                fIdentFuncTable [ I ] := @ func2167
            else:
                fIdentFuncTable [ I ] := @ AltFunc

function TSynPerlSyn . KeyHash ( ToHash : PChar ) : Integer:
    Result := 0
    while ToHash ^ in [ '%' , '@' , '$' , '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ] do:
        inc ( Result , Integer ( ToHash ^ ) )
        inc ( ToHash )
    fStringLen := ToHash - fToIdent
{ KeyHash }

function TSynPerlSyn . KeyComp ( const aKey : String ) : Boolean:
    var
        I : Integer
        Temp : PChar
    Temp := fToIdent
    if Length ( aKey ) = fStringLen then:
        Result := True
        for i := 1 to fStringLen do:
            if Temp ^ <> aKey [ i ] then:
                Result := False
                break
            inc ( Temp )
    else:
        Result := False
{ KeyComp }

function TSynPerlSyn . Func109 : TtkTokenKind:
    if KeyComp ( 'm' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func113 : TtkTokenKind:
    if KeyComp ( 'q' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func196 : TtkTokenKind:
    if KeyComp ( '$NR' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func201 : TtkTokenKind:
    if KeyComp ( '$RS' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func204 : TtkTokenKind:
    if KeyComp ( 'ge' ) then:
        Result := tkOperator
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func207 : TtkTokenKind:
    if KeyComp ( 'lc' ) then:
        Result := tkKey
    else if KeyComp ( 'if' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func209 : TtkTokenKind:
    if KeyComp ( 'le' ) then:
        Result := tkOperator
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func211 : TtkTokenKind:
    if KeyComp ( 'ne' ) then:
        Result := tkOperator
    else if KeyComp ( 'do' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func214 : TtkTokenKind:
    if KeyComp ( 'eq' ) then:
        Result := tkOperator
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func216 : TtkTokenKind:
    if KeyComp ( 'uc' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func219 : TtkTokenKind:
    if KeyComp ( 'gt' ) then:
        Result := tkOperator
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func221 : TtkTokenKind:
    if KeyComp ( 'no' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func224 : TtkTokenKind:
    if KeyComp ( 'lt' ) then:
        Result := tkOperator
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func225 : TtkTokenKind:
    if KeyComp ( 'or' ) then:
        Result := tkOperator
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func226 : TtkTokenKind:
    if KeyComp ( 'qq' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func230 : TtkTokenKind:
    if KeyComp ( 'tr' ) then:
        Result := tkKey
    else if KeyComp ( 'my' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func232 : TtkTokenKind:
    if KeyComp ( 'qw' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func233 : TtkTokenKind:
    if KeyComp ( 'qx' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func248 : TtkTokenKind:
    if KeyComp ( '$GID' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func254 : TtkTokenKind:
    if KeyComp ( '$ARG' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func255 : TtkTokenKind:
    if KeyComp ( '%INC' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func257 : TtkTokenKind:
    if KeyComp ( '$PID' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func262 : TtkTokenKind:
    if KeyComp ( '$UID' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func263 : TtkTokenKind:
    if KeyComp ( '$SIG' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func269 : TtkTokenKind:
    if KeyComp ( '$ENV' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func280 : TtkTokenKind:
    if KeyComp ( '$ORS' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func282 : TtkTokenKind:
    if KeyComp ( '@INC' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func306 : TtkTokenKind:
    if KeyComp ( 'die' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func307 : TtkTokenKind:
    if KeyComp ( 'and' ) then:
        Result := tkOperator
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func310 : TtkTokenKind:
    if KeyComp ( 'abs' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func314 : TtkTokenKind:
    if KeyComp ( 'eof' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func317 : TtkTokenKind:
    if KeyComp ( 'ref' ) then:
        Result := tkKey
    else if KeyComp ( 'chr' ) then:
        Result := tkKey
    else if KeyComp ( '$EGID' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func318 : TtkTokenKind:
    if KeyComp ( 'vec' ) then:
        Result := tkKey
    else if KeyComp ( 'map' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func320 : TtkTokenKind:
    if KeyComp ( 'cmp' ) then:
        Result := tkOperator
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func322 : TtkTokenKind:
    if KeyComp ( 'tie' ) then:
        Result := tkKey
    else if KeyComp ( 'log' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func325 : TtkTokenKind:
    if KeyComp ( 'hex' ) then:
        Result := tkKey
    else if KeyComp ( 'ord' ) then:
        Result := tkKey
    else if KeyComp ( 'cos' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func326 : TtkTokenKind:
    if KeyComp ( 'oct' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func327 : TtkTokenKind:
    if KeyComp ( 'for' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func330 : TtkTokenKind:
    if KeyComp ( 'sin' ) then:
        Result := tkKey
    else if KeyComp ( 'sub' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func331 : TtkTokenKind:
    if KeyComp ( '$EUID' ) then:
        Result := tkVariable
    else if KeyComp ( 'int' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func333 : TtkTokenKind:
    if KeyComp ( 'use' ) then:
        Result := tkKey
    else if KeyComp ( 'exp' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func335 : TtkTokenKind:
    if KeyComp ( 'pop' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func337 : TtkTokenKind:
    if KeyComp ( 'not' ) then:
        Result := tkOperator
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func338 : TtkTokenKind:
    if KeyComp ( 'pos' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func340 : TtkTokenKind:
    if KeyComp ( '$ARGV' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func345 : TtkTokenKind:
    if KeyComp ( 'xor' ) then:
        Result := tkOperator
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func346 : TtkTokenKind:
    if KeyComp ( '$OFMT' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func368 : TtkTokenKind:
    if KeyComp ( '@ARGV' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func401 : TtkTokenKind:
    if KeyComp ( '$MATCH' ) then:
        Result := tkVariable
    else if KeyComp ( 'each' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func412 : TtkTokenKind:
    if KeyComp ( 'read' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func413 : TtkTokenKind:
    if KeyComp ( 'bind' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func415 : TtkTokenKind:
    if KeyComp ( 'pack' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func419 : TtkTokenKind:
    if KeyComp ( 'getc' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func420 : TtkTokenKind:
    if KeyComp ( 'glob' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func421 : TtkTokenKind:
    if KeyComp ( 'exec' ) then:
        Result := tkKey
    else if KeyComp ( 'rand' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func424 : TtkTokenKind:
    if KeyComp ( 'seek' ) then:
        Result := tkKey
    else if KeyComp ( 'eval' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func425 : TtkTokenKind:
    if KeyComp ( 'else' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func426 : TtkTokenKind:
    if KeyComp ( 'chop' ) then:
        Result := tkKey
    else if KeyComp ( 'redo' ) then:
        Result := tkKey
    else if KeyComp ( 'send' ) then:
        Result := tkKey
    else if KeyComp ( '$ERRNO' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func428 : TtkTokenKind:
    if KeyComp ( 'kill' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func430 : TtkTokenKind:
    if KeyComp ( 'grep' ) then:
        Result := tkKey
    else if KeyComp ( 'pipe' ) then:
        Result := tkKey
    else if KeyComp ( 'link' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func431 : TtkTokenKind:
    if KeyComp ( 'time' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func432 : TtkTokenKind:
    if KeyComp ( 'recv' ) then:
        Result := tkKey
    else if KeyComp ( 'join' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func433 : TtkTokenKind:
    if KeyComp ( 'tell' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func434 : TtkTokenKind:
    if KeyComp ( 'open' ) then:
        Result := tkKey
    else if KeyComp ( 'fork' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func436 : TtkTokenKind:
    if KeyComp ( 'last' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func437 : TtkTokenKind:
    if KeyComp ( 'wait' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func438 : TtkTokenKind:
    if KeyComp ( 'dump' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func439 : TtkTokenKind:
    if KeyComp ( 'less' ) then:
        Result := tkPragma
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func440 : TtkTokenKind:
    if KeyComp ( 'warn' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func441 : TtkTokenKind:
    if KeyComp ( 'goto' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func442 : TtkTokenKind:
    if KeyComp ( 'exit' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func444 : TtkTokenKind:
    if KeyComp ( 'vars' ) then:
        Result := tkPragma
    else if KeyComp ( 'keys' ) then:
        Result := tkKey
    else if KeyComp ( 'stat' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func445 : TtkTokenKind:
    if KeyComp ( 'subs' ) then:
        Result := tkPragma
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func447 : TtkTokenKind:
    if KeyComp ( 'next' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func448 : TtkTokenKind:
    if KeyComp ( 'push' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func456 : TtkTokenKind:
    if KeyComp ( 'sort' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func458 : TtkTokenKind:
    if KeyComp ( 'sqrt' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func470 : TtkTokenKind:
    if KeyComp ( 'atan2' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func477 : TtkTokenKind:
    if KeyComp ( '$PERLDB' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func502 : TtkTokenKind:
    if KeyComp ( '$SUBSEP' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func522 : TtkTokenKind:
    if KeyComp ( 'chdir' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func523 : TtkTokenKind:
    if KeyComp ( 'local' ) then:
        Result := tkKey
    else if KeyComp ( 'chmod' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func525 : TtkTokenKind:
    if KeyComp ( 'alarm' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func527 : TtkTokenKind:
    if KeyComp ( 'flock' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func530 : TtkTokenKind:
    if KeyComp ( 'undef' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func531 : TtkTokenKind:
    if KeyComp ( 'elsif' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func534 : TtkTokenKind:
    if KeyComp ( 'close' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func535 : TtkTokenKind:
    if KeyComp ( 'mkdir' ) then:
        Result := tkKey
    else if KeyComp ( 'fcntl' ) then:
        Result := tkKey
    else if KeyComp ( 'chomp' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func536 : TtkTokenKind:
    if KeyComp ( 'index' ) then:
        Result := tkKey
    else if KeyComp ( 'srand' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func537 : TtkTokenKind:
    if KeyComp ( 'sleep' ) then:
        Result := tkKey
    else if KeyComp ( 'while' ) then:
        Result := tkKey
    else if KeyComp ( 'bless' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func539 : TtkTokenKind:
    if KeyComp ( 'ioctl' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func542 : TtkTokenKind:
    if KeyComp ( 'shift' ) then:
        Result := tkKey
    else if KeyComp ( 'rmdir' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func543 : TtkTokenKind:
    if KeyComp ( 'chown' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func545 : TtkTokenKind:
    if KeyComp ( 'umask' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func546 : TtkTokenKind:
    if KeyComp ( 'times' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func547 : TtkTokenKind:
    if KeyComp ( 'reset' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func548 : TtkTokenKind:
    if KeyComp ( 'semop' ) then:
        Result := tkKey
    else if KeyComp ( 'utime' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func549 : TtkTokenKind:
    if KeyComp ( 'untie' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func552 : TtkTokenKind:
    if KeyComp ( 'lstat' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func555 : TtkTokenKind:
    if KeyComp ( 'write' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func556 : TtkTokenKind:
    if KeyComp ( 'split' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func557 : TtkTokenKind:
    if KeyComp ( 'print' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func562 : TtkTokenKind:
    if KeyComp ( 'crypt' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func569 : TtkTokenKind:
    if KeyComp ( 'study' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func570 : TtkTokenKind:
    if KeyComp ( '$WARNING' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func622 : TtkTokenKind:
    if KeyComp ( '$BASETIME' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func624 : TtkTokenKind:
    if KeyComp ( 'locale' ) then:
        Result := tkPragma
    else if KeyComp ( 'accept' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func627 : TtkTokenKind:
    if KeyComp ( 'caller' ) then:
        Result := tkKey
    else if KeyComp ( 'delete' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func630 : TtkTokenKind:
    if KeyComp ( 'scalar' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func632 : TtkTokenKind:
    if KeyComp ( 'rename' ) then:
        Result := tkKey
    else if KeyComp ( '$PREMATCH' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func637 : TtkTokenKind:
    if KeyComp ( 'fileno' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func640 : TtkTokenKind:
    if KeyComp ( 'splice' ) then:
        Result := tkKey
    else if KeyComp ( 'select' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func642 : TtkTokenKind:
    if KeyComp ( 'length' ) then:
        Result := tkKey
    else if KeyComp ( 'unpack' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func643 : TtkTokenKind:
    if KeyComp ( 'gmtime' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func645 : TtkTokenKind:
    if KeyComp ( 'semget' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func647 : TtkTokenKind:
    if KeyComp ( 'msgget' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func648 : TtkTokenKind:
    if KeyComp ( 'shmget' ) then:
        Result := tkKey
    else if KeyComp ( 'semctl' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func649 : TtkTokenKind:
    if KeyComp ( 'socket' ) then:
        Result := tkKey
    else if KeyComp ( 'format' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func650 : TtkTokenKind:
    if KeyComp ( 'rindex' ) then:
        Result := tkKey
    else if KeyComp ( 'msgctl' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func651 : TtkTokenKind:
    if KeyComp ( 'shmctl' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func652 : TtkTokenKind:
    if KeyComp ( 'msgsnd' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func655 : TtkTokenKind:
    if KeyComp ( 'listen' ) then:
        Result := tkKey
    else if KeyComp ( 'chroot' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func656 : TtkTokenKind:
    if KeyComp ( 'values' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func657 : TtkTokenKind:
    if KeyComp ( 'unlink' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func658 : TtkTokenKind:
    if KeyComp ( 'msgrcv' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func665 : TtkTokenKind:
    if KeyComp ( 'strict' ) then:
        Result := tkPragma
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func666 : TtkTokenKind:
    if KeyComp ( 'unless' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func667 : TtkTokenKind:
    if KeyComp ( 'import' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func672 : TtkTokenKind:
    if KeyComp ( 'return' ) then:
        Result := tkKey
    else if KeyComp ( 'exists' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func675 : TtkTokenKind:
    if KeyComp ( 'substr' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func677 : TtkTokenKind:
    if KeyComp ( 'system' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func687 : TtkTokenKind:
    if KeyComp ( '$OS_ERROR' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func688 : TtkTokenKind:
    if KeyComp ( '$DEBUGGING' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func716 : TtkTokenKind:
    if KeyComp ( 'package' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func719 : TtkTokenKind:
    if KeyComp ( 'defined' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func727 : TtkTokenKind:
    if KeyComp ( '$POSTMATCH' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func728 : TtkTokenKind:
    if KeyComp ( 'foreach' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func731 : TtkTokenKind:
    if KeyComp ( 'readdir' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func734 : TtkTokenKind:
    if KeyComp ( 'binmode' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func740 : TtkTokenKind:
    if KeyComp ( 'shmread' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func741 : TtkTokenKind:
    if KeyComp ( 'dbmopen' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func743 : TtkTokenKind:
    if KeyComp ( 'seekdir' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func746 : TtkTokenKind:
    if KeyComp ( 'connect' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func749 : TtkTokenKind:
    if KeyComp ( 'getppid' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func750 : TtkTokenKind:
    if KeyComp ( 'integer' ) then:
        Result := tkPragma
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func752 : TtkTokenKind:
    if KeyComp ( 'telldir' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func753 : TtkTokenKind:
    if KeyComp ( 'opendir' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func754 : TtkTokenKind:
    if KeyComp ( 'waitpid' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func759 : TtkTokenKind:
    if KeyComp ( 'lcfirst' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func761 : TtkTokenKind:
    if KeyComp ( 'getpgrp' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func762 : TtkTokenKind:
    if KeyComp ( 'sigtrap' ) then:
        Result := tkPragma
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func763 : TtkTokenKind:
    if KeyComp ( 'sysread' ) then:
        Result := tkKey
    else if KeyComp ( 'syscall' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func764 : TtkTokenKind:
    if KeyComp ( 'reverse' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func765 : TtkTokenKind:
    if KeyComp ( 'require' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func768 : TtkTokenKind:
    if KeyComp ( 'ucfirst' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func769 : TtkTokenKind:
    if KeyComp ( 'unshift' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func773 : TtkTokenKind:
    if KeyComp ( 'setpgrp' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func774 : TtkTokenKind:
    if KeyComp ( 'sprintf' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func775 : TtkTokenKind:
    if KeyComp ( 'symlink' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func815 : TtkTokenKind:
    if KeyComp ( '$PROCESS_ID' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func821 : TtkTokenKind:
    if KeyComp ( '$EVAL_ERROR' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func841 : TtkTokenKind:
    if KeyComp ( 'dbmclose' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func842 : TtkTokenKind:
    if KeyComp ( 'readlink' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func845 : TtkTokenKind:
    if KeyComp ( 'getgrgid' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func853 : TtkTokenKind:
    if KeyComp ( 'getgrnam' ) then:
        Result := tkKey
    else if KeyComp ( 'closedir' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func855 : TtkTokenKind:
    if KeyComp ( 'endgrent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func857 : TtkTokenKind:
    if KeyComp ( 'getlogin' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func860 : TtkTokenKind:
    if KeyComp ( 'formline' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func864 : TtkTokenKind:
    if KeyComp ( 'getgrent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func867 : TtkTokenKind:
    if KeyComp ( 'getpwnam' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func868 : TtkTokenKind:
    if KeyComp ( '$ACCUMULATOR' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func869 : TtkTokenKind:
    if KeyComp ( 'endpwent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func870 : TtkTokenKind:
    if KeyComp ( 'truncate' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func873 : TtkTokenKind:
    if KeyComp ( 'getpwuid' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func874 : TtkTokenKind:
    if KeyComp ( 'constant' ) then:
        Result := tkPragma
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func876 : TtkTokenKind:
    if KeyComp ( 'setgrent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func877 : TtkTokenKind:
    if KeyComp ( '$FORMAT_NAME' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func878 : TtkTokenKind:
    if KeyComp ( 'getpwent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func881 : TtkTokenKind:
    if KeyComp ( '$CHILD_ERROR' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func883 : TtkTokenKind:
    if KeyComp ( 'shmwrite' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func890 : TtkTokenKind:
    if KeyComp ( 'setpwent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func892 : TtkTokenKind:
    if KeyComp ( 'shutdown' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func906 : TtkTokenKind:
    if KeyComp ( 'syswrite' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func933 : TtkTokenKind:
    if KeyComp ( '$INPLACE_EDIT' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func954 : TtkTokenKind:
    if KeyComp ( 'localtime' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func956 : TtkTokenKind:
    if KeyComp ( '$PROGRAM_NAME' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func965 : TtkTokenKind:
    if KeyComp ( 'endnetent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func968 : TtkTokenKind:
    if KeyComp ( 'rewinddir' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func974 : TtkTokenKind:
    if KeyComp ( 'getnetent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func978 : TtkTokenKind:
    if KeyComp ( '$REAL_USER_ID' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func981 : TtkTokenKind:
    if KeyComp ( 'quotemeta' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func985 : TtkTokenKind:
    if KeyComp ( 'wantarray' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func986 : TtkTokenKind:
    if KeyComp ( 'setnetent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func988 : TtkTokenKind:
    if KeyComp ( '$PERL_VERSION' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1056 : TtkTokenKind:
    if KeyComp ( '$REAL_GROUP_ID' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1077 : TtkTokenKind:
    if KeyComp ( 'socketpair' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1079 : TtkTokenKind:
    if KeyComp ( '$SYSTEM_FD_MAX' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1084 : TtkTokenKind:
    if KeyComp ( 'endhostent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1086 : TtkTokenKind:
    if KeyComp ( 'endservent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1091 : TtkTokenKind:
    if KeyComp ( 'getsockopt' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1093 : TtkTokenKind:
    if KeyComp ( 'gethostent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1095 : TtkTokenKind:
    if KeyComp ( 'getservent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1103 : TtkTokenKind:
    if KeyComp ( 'setsockopt' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1105 : TtkTokenKind:
    if KeyComp ( 'sethostent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1107 : TtkTokenKind:
    if KeyComp ( 'setservent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1136 : TtkTokenKind:
    if KeyComp ( '$LIST_SEPARATOR' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1158 : TtkTokenKind:
    if KeyComp ( '$EXECUTABLE_NAME' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1165 : TtkTokenKind:
    if KeyComp ( 'getpeername' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1169 : TtkTokenKind:
    if KeyComp ( 'getsockname' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1172 : TtkTokenKind:
    if KeyComp ( '$FORMAT_FORMFEED' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1176 : TtkTokenKind:
    if KeyComp ( 'diagnostics' ) then:
        Result := tkPragma
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1202 : TtkTokenKind:
    if KeyComp ( 'endprotoent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1211 : TtkTokenKind:
    if KeyComp ( 'getprotoent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1215 : TtkTokenKind:
    if KeyComp ( '$FORMAT_TOP_NAME' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1218 : TtkTokenKind:
    if KeyComp ( 'getpriority' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1223 : TtkTokenKind:
    if KeyComp ( 'setprotoent' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1230 : TtkTokenKind:
    if KeyComp ( 'setpriority' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1273 : TtkTokenKind:
    if KeyComp ( '$LAST_PAREN_MATCH' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1277 : TtkTokenKind:
    if KeyComp ( 'getnetbyaddr' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1283 : TtkTokenKind:
    if KeyComp ( 'getnetbyname' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1327 : TtkTokenKind:
    if KeyComp ( '$OUTPUT_AUTOFLUSH' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1343 : TtkTokenKind:
    if KeyComp ( '$EFFECTIVE_USER_ID' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1361 : TtkTokenKind:
    if KeyComp ( '$FORMAT_LINES_LEFT' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1379 : TtkTokenKind:
    if KeyComp ( '$INPUT_LINE_NUMBER' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1396 : TtkTokenKind:
    if KeyComp ( 'gethostbyaddr' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1402 : TtkTokenKind:
    if KeyComp ( 'gethostbyname' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1404 : TtkTokenKind:
    if KeyComp ( 'getservbyname' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1409 : TtkTokenKind:
    if KeyComp ( '$MULTILINE_MATCHING' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1421 : TtkTokenKind:
    if KeyComp ( '$EFFECTIVE_GROUP_ID' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1425 : TtkTokenKind:
    if KeyComp ( '$FORMAT_PAGE_NUMBER' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1440 : TtkTokenKind:
    if KeyComp ( 'getservbyport' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1520 : TtkTokenKind:
    if KeyComp ( 'getprotobyname' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1523 : TtkTokenKind:
    if KeyComp ( '$SUBSCRIPT_SEPARATOR' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1673 : TtkTokenKind:
    if KeyComp ( '$FORMAT_LINES_PER_PAGE' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1752 : TtkTokenKind:
    if KeyComp ( 'getprotobynumber' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1762 : TtkTokenKind:
    if KeyComp ( '$INPUT_RECORD_SEPARATOR' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func1768 : TtkTokenKind:
    if KeyComp ( '$OUTPUT_FIELD_SEPARATOR' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . Func2167 : TtkTokenKind:
    if KeyComp ( '$FORMAT_LINE_BREAK_CHARACTERS' ) then:
        Result := tkVariable
    else:
        Result := tkIdentifier

function TSynPerlSyn . AltFunc : TtkTokenKind:
    Result := tkIdentifier

function TSynPerlSyn . IdentKind ( MayBe : PChar ) : TtkTokenKind:
    var
        HashKey : Integer
    fToIdent := MayBe
    HashKey := KeyHash ( MayBe )
    if HashKey < 2168 then:
        Result := fIdentFuncTable [ HashKey ] ( )
    else:
        Result := tkIdentifier

procedure TSynPerlSyn . MakeMethodTables:
    var
        I : Char
    for I := #0 to #255 do:
        case I of:
            '&':
                fProcTable [ I ] := @ AndSymbolProc
            #13:
                fProcTable [ I ] := @ CRProc
            ':':
                fProcTable [ I ] := @ ColonProc
            '#':
                fProcTable [ I ] := @ CommentProc
            '=':
                fProcTable [ I ] := @ EqualProc
            '>':
                fProcTable [ I ] := @ GreaterProc
            '%' , '@' , '$' , 'A' .. 'Z' , 'a' .. 'z' , '_':
                fProcTable [ I ] := @ IdentProc
            #10:
                fProcTable [ I ] := @ LFProc
            '<':
                fProcTable [ I ] := @ LowerProc
            '-':
                fProcTable [ I ] := @ MinusProc
            '!':
                fProcTable [ I ] := @ NotSymbolProc
            #0:
                fProcTable [ I ] := @ NullProc
            '0' .. '9' , '.':
                fProcTable [ I ] := @ NumberProc
            '|':
                fProcTable [ I ] := @ OrSymbolProc
            '+':
                fProcTable [ I ] := @ PlusProc
            '/':
                fProcTable [ I ] := @ SlashProc
            #1 .. #9 , #11 , #12 , #14 .. #32:
                fProcTable [ I ] := @ SpaceProc
            '*':
                fProcTable [ I ] := @ StarProc
            #34:
                fProcTable [ I ] := @ StringInterpProc
            #39:
                fProcTable [ I ] := @ StringLiteralProc
            '^':
                fProcTable [ I ] := @ XOrSymbolProc
            '(' , ')' , '[' , ']' , '\' , '{' , '}' , ',' , ';' , '?' , '~':
                fProcTable [ I ] := @ SymbolProc
            else:
                fProcTable [ I ] := @ UnknownProc

constructor TSynPerlSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fCommentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrComment , SYNS_XML_AttrComment )
    fCommentAttri . Style := [ fsItalic ]
    AddAttribute ( fCommentAttri )
    fIdentifierAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIdentifier , SYNS_XML_AttrIdentifier )
    AddAttribute ( fIdentifierAttri )
    fInvalidAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIllegalChar , SYNS_XML_AttrIllegalChar )
    AddAttribute ( fInvalidAttri )
    fKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrReservedWord , SYNS_XML_AttrReservedWord )
    fKeyAttri . Style := [ fsBold ]
    AddAttribute ( fKeyAttri )
    fNumberAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNumber , SYNS_XML_AttrNumber )
    AddAttribute ( fNumberAttri )
    fOperatorAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrOperator , SYNS_XML_AttrOperator )
    AddAttribute ( fOperatorAttri )
    fPragmaAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrPragma , SYNS_XML_AttrPragma )
    fPragmaAttri . Style := [ fsBold ]
    AddAttribute ( fPragmaAttri )
    fSpaceAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSpace , SYNS_XML_AttrSpace )
    fSpaceAttri . Foreground := clWindow
    AddAttribute ( fSpaceAttri )
    fStringAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrString , SYNS_XML_AttrString )
    AddAttribute ( fStringAttri )
    fSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSymbol , SYNS_XML_AttrSymbol )
    AddAttribute ( fSymbolAttri )
    fVariableAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrVariable , SYNS_XML_AttrVariable )
    fVariableAttri . Style := [ fsBold ]
    AddAttribute ( fVariableAttri )
    SetAttributesOnChange ( @ DefHighlightChange )
    InitIdent
    MakeMethodTables
{ Create }

procedure TSynPerlSyn . InitForScanningLine:
    inherited
    Run := 0
    Next

procedure TSynPerlSyn . AndSymbolProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {bit and assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '&':
            if LinePtr [ Run + 2 ] = '=' then:
                {logical and assign}
                inc ( Run , 3 )
            else:
                {logical and}
                inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {bit and}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . CRProc:
    fTokenID := tkSpace
    Case LinePtr [ Run + 1 ] of:
        #10:
            inc ( Run , 2 )
        else:
            inc ( Run )

procedure TSynPerlSyn . ColonProc:
    Case LinePtr [ Run + 1 ] of:
        ':':
            {double colon}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {colon}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . CommentProc:
    fTokenID := tkComment
    repeat:
        case LinePtr [ Run ] of:
            #0 , #10 , #13:
                break
        inc ( Run )
    until LinePtr [ Run ] = #0

procedure TSynPerlSyn . EqualProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {logical equal}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '>':
            {digraph}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '~':
            {bind scalar to pattern}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {assign}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . GreaterProc:
    Case LinePtr [ Run + 1 ] of:
        '=':
            {greater than or equal to}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '>':
            if LinePtr [ Run + 2 ] = '=' then:
                {shift right assign}
                inc ( Run , 3 )
            else:
                {shift right}
                inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {greater than}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . IdentProc:
    Case LinePtr [ Run ] of:
        '$':
            Case LinePtr [ Run + 1 ] of:
                '!' .. '+' , '-' .. '@' , '[' .. ']' , '_' , '`' , '|' , '~':
                    {predefined variables}
                    inc ( Run , 2 )
                    fTokenID := tkVariable
                    exit
                '^':
                    Case LinePtr [ Run + 2 ] of:
                        'A' , 'D' , 'F' , 'I' , 'L' , 'P' , 'T' , 'W' , 'X':
                            {predefined variables}
                            inc ( Run , 3 )
                            fTokenID := tkVariable
                            exit
                        #0 , #10 , #13:
                            {predefined variables}
                            inc ( Run , 2 )
                            fTokenID := tkVariable
                            exit
        '%':
            Case LinePtr [ Run + 1 ] of:
                '=':
                    {mod assign}
                    inc ( Run , 2 )
                    fTokenID := tkSymbol
                    exit
                #0 , #10 , #13:
                    {mod}
                    inc ( Run )
                    fTokenID := tkSymbol
                    exit
        'x':
            Case LinePtr [ Run + 1 ] of:
                '=':
                    {repetition assign}
                    inc ( Run , 2 )
                    fTokenID := tkSymbol
                    exit
                #0 , #10 , #13:
                    {repetition}
                    inc ( Run )
                    fTokenID := tkSymbol
                    exit
    {regular identifier}
    fTokenID := IdentKind ( ( LinePtr + Run ) )
    inc ( Run , fStringLen )
    while Identifiers [ LinePtr [ Run ] ] do:
        inc ( Run )

procedure TSynPerlSyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )

procedure TSynPerlSyn . LowerProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            if LinePtr [ Run + 2 ] = '>' then:
                {compare - less than, equal, greater}
                inc ( Run , 3 )
            else:
                {less than or equal to}
                inc ( Run , 2 )
            fTokenID := tkSymbol
        '<':
            if LinePtr [ Run + 2 ] = '=' then:
                {shift left assign}
                inc ( Run , 3 )
            else:
                {shift left}
                inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {less than}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . MinusProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {subtract assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '-':
            {decrement}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '>':
            {arrow}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {subtract}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . NotSymbolProc:
    case LinePtr [ Run + 1 ] of:
        '~':
            {logical negated bind like =~}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '=':
            {not equal}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {not}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . NullProc:
    fTokenID := tkNull

procedure TSynPerlSyn . NumberProc:
    if LinePtr [ Run ] = '.' then:
        case LinePtr [ Run + 1 ] of:
            '.':
                inc ( Run , 2 )
                if LinePtr [ Run ] = '.' then:
                    {sed range}
                    inc ( Run )

                fTokenID := tkSymbol
                {range}
                exit
            '=':
                inc ( Run , 2 )
                fTokenID := tkSymbol
                {concatenation assign}
                exit
            'a' .. 'z' , 'A' .. 'Z' , '_':
                fTokenID := tkSymbol
                {concatenation}
                inc ( Run )
                exit

    fTokenID := tkNumber

    if ( LinePtr [ Run ] = '0' ) and ( LinePtr [ Run + 1 ] in [ 'x' , 'X' ] ) then:
        inc ( Run , 2 )
        while LinePtr [ Run ] in [ '0' .. '9' , 'A' .. 'F' , 'a' .. 'f' ] do:
            inc ( Run )
        exit

    inc ( Run )
    while LinePtr [ Run ] in [ '0' .. '9' ] do:
        inc ( Run )
    if ( LinePtr [ Run ] = '.' ) and not ( LinePtr [ Run + 1 ] = '.' ) then:
        inc ( Run )
        while LinePtr [ Run ] in [ '0' .. '9' ] do:
            inc ( Run )
    if ( LinePtr [ Run ] = 'e' ) or ( LinePtr [ Run ] = 'E' ) then:
        inc ( Run )
        if ( LinePtr [ Run ] = '+' ) or ( LinePtr [ Run ] = '-' ) then:
            inc ( Run )
        while LinePtr [ Run ] in [ '0' .. '9' ] do:
            inc ( Run )

procedure TSynPerlSyn . OrSymbolProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {bit or assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '|':
            if LinePtr [ Run + 2 ] = '=' then:
                {logical or assign}
                inc ( Run , 3 )
            else:
                {logical or}
                inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {bit or}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . PlusProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {add assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '+':
            {increment}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {add}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribIdentifier:
            FIdentifierAttri . Assign ( AValue )
        attribInvalid:
            FInvalidAttri . Assign ( AValue )
        attribKey:
            FKeyAttri . Assign ( AValue )
        attribNumber:
            FNumberAttri . Assign ( AValue )
        attribOperator:
            FOperatorAttri . Assign ( AValue )
        attribPragma:
            FPragmaAttri . Assign ( AValue )
        attribSpace:
            FSpaceAttri . Assign ( AValue )
        attribString:
            FStringAttri . Assign ( AValue )
        attribSymbol:
            FSymbolAttri . Assign ( AValue )
        attribVariable:
            FVariableAttri . Assign ( AValue )

procedure TSynPerlSyn . SlashProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {division assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {division}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . SpaceProc:
    inc ( Run )
    fTokenID := tkSpace
    while LinePtr [ Run ] in [ #1 .. #9 , #11 , #12 , #14 .. #32 ] do:
        inc ( Run )

procedure TSynPerlSyn . StarProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            {multiply assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '*':
            if LinePtr [ Run + 2 ] = '=' then:
                {exponentiation assign}
                inc ( Run , 3 )
            else:
                {exponentiation}
                inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {multiply}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . StringInterpProc:
    fTokenID := tkString
    if ( LinePtr [ Run + 1 ] = #34 ) and ( LinePtr [ Run + 2 ] = #34 ) then:
        inc ( Run , 2 )
    repeat:
        case LinePtr [ Run ] of:
            #0 , #10 , #13:
                break
            #92:
                { backslash quote not the ending one }
                if LinePtr [ Run + 1 ] = #34 then:
                    inc ( Run )
        inc ( Run )
    until LinePtr [ Run ] = #34
    if LinePtr [ Run ] <> #0 then:
        inc ( Run )

procedure TSynPerlSyn . StringLiteralProc:
    fTokenID := tkString
    repeat:
        case LinePtr [ Run ] of:
            #0 , #10 , #13:
                break
        inc ( Run )
    until LinePtr [ Run ] = #39
    if LinePtr [ Run ] <> #0 then:
        inc ( Run )

procedure TSynPerlSyn . SymbolProc:
    inc ( Run )
    fTokenId := tkSymbol

procedure TSynPerlSyn . XOrSymbolProc:
    Case LinePtr [ Run + 1 ] of:
        '=':
            {xor assign}
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            {xor}
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPerlSyn . UnknownProc:
    {$IFDEF SYN_MBCSSUPPORT}
    if LinePtr [ Run ] in LeadBytes then:
        Inc ( Run , 2 )
    else:
        {$ENDIF}
        inc ( Run )
    // continued utf8 subcode
    while ( LinePtr [ Run ] in [ #128 .. #191 ] ) OR ( ( LinePtr [ Run ] <> #0 ) and ( fProcTable [ LinePtr [ Run ] ] = @ UnknownProc ) ) do:
        inc ( Run )
    fTokenID := tkUnknown

procedure TSynPerlSyn . Next:
    fTokenPos := Run
    fProcTable [ LinePtr [ Run ] ] ( )

function TSynPerlSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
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
        tcSymbol:
            Result := fSymbolAttri
        tcNumber:
            Result := fNumberAttri
        tcVariable:
            Result := fVariableAttri
        else:
            Result := nil

function TSynPerlSyn . GetEol : Boolean:
    Result := fTokenID = tkNull

function TSynPerlSyn . GetToken : String:
    var
        Len : LongInt
    Result := ''
    Len := Run - fTokenPos
    SetString ( Result , ( LinePtr + fTokenPos ) , Len )

procedure TSynPerlSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

function TSynPerlSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId

function TSynPerlSyn . GetTokenAttribute : TLazEditTextAttribute:
    case fTokenID of:
        tkComment:
            Result := fCommentAttri
        tkIdentifier:
            Result := fIdentifierAttri
        tkKey:
            Result := fKeyAttri
        tkNumber:
            Result := fNumberAttri
        tkOperator:
            Result := fOperatorAttri
        tkPragma:
            Result := fPragmaAttri
        tkSpace:
            Result := fSpaceAttri
        tkString:
            Result := fStringAttri
        tkSymbol:
            Result := fSymbolAttri
        tkUnknown:
            Result := fInvalidAttri
        tkVariable:
            Result := fVariableAttri
        else:
            Result := nil

function TSynPerlSyn . GetTokenKind : integer:
    Result := Ord ( fTokenId )

function TSynPerlSyn . GetTokenPos : Integer:
    Result := fTokenPos

function TSynPerlSyn . GetIdentChars : TSynIdentChars:
    Result := [ '%' , '@' , '$' , '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ] + TSynSpecialChars

function TSynPerlSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterPerl

class function TSynPerlSyn . GetLanguageName : string:
    Result := SYNS_LangPerl

initialization
MakeIdentTable
RegisterPlaceableHighlighter ( TSynPerlSyn )

end.
