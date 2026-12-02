{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterXML.pas, released 2000-11-20.
The Initial Author of this file is Jeff Rafter.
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

History:
-------------------------------------------------------------------------------
2000-11-30 Removed mHashTable and MakeIdentTable per Michael Hieke

Known Issues:
- Nothing is really constrained (properly) to valid name chars
- Entity Refs are not constrained to valid name chars
- Support for "Combining Chars and Extender Chars" in names are lacking
- The internal DTD is not parsed (and not handled correctly)
-------------------------------------------------------------------------------}

{
@abstract(Provides an XML highlighter for SynEdit)
@author(Jeff Rafter-- Phil 4:13, based on SynHighlighterHTML by Hideo Koiso)
@created(2000-11-17)
@lastmod(2001-03-12)
The SynHighlighterXML unit provides SynEdit with an XML highlighter.
}

unit SynHighlighterXML

interface

{$I SynEdit.inc}

uses Classes , SysUtils , Graphics , SynEditTypes , SynEditHighlighter , SynEditHighlighterFoldBase , SynEditHighlighterXMLBase , SynEditStrConst , SynEditMiscClasses , SynEditMiscProcs , LazEditTextAttributes , LazEditHighlighter , LazEditFoldHighlighter

type
    //
    //These are unused at the moment
    {tkDocTypeAttrValue, tkDocTypeAttribute,
     tkDocTypeElement, tkDocTypeEqual
    }
    TtkTokenKind = ( tkAttribute , tkAttrValue , tkCDATA , tkComment , tkCommentSym , tkElement , tkEntityRef , tkEqual , tkNull , tkProcessingInstruction , tkSpace , tkSymbol , tkText , tknsAttribute , tknsAttrValue , tkDocType )

    // no decoratar / used for merge-bounds
    TtkTokenDecorator = ( tdNone , tdNameSpacePrefix , tdNameSpaceColon , tdNameSpaceDefinition , tdNameSpaceNoneStart , tdNameSpaceNoneEnd )

    //These are unused at the moment
    //ek 2001-11-11
    {rsDocTypeAttrValue, rsDocTypeAttribute,
     rsDocTypeElement, rsDocTypeEqual
    }
    TRangeState = ( rsAttribute , rsAttributeColon , rsAttributePostColon , rsAttrValue , rsCDATA , rsComment , rsElement , rsElementColon , rsElementPostColon , rsCloseElement , rsOpenElement , rsEqual , rsText , rsDocType , rsDocTypeSquareBraces )
    // At/Inside <? .. ?>
    // Only used when frange = rsAttrValue
    // in xmlns:foo-".."
    // In Entity &gt;  OVERRIDES whatever is in fRange
    TRangeFlag = ( rfProcessingInstruction , rfSingleQuote , rfNameSpace , rfEntityRef )
    TRangeFlags = set of TRangeFlag

    TRequiredState = ( reaNameSpaceSubToken )
    TRequiredStates = set of TRequiredState

    // <foo>...</node>
    // <!-- -->
    // <![CDATA[ ]]>
    // <!DOCTYPE
    // <?
    // internal types / not configurable
    TXmlCodeFoldBlockType = ( cfbtXmlNode , cfbtXmlComment , cfbtXmlCData , cfbtXmlDocType , cfbtXmlProcess , cfbtXmlNone )

type

    TProcTableProc = procedure of object

    { TSynXMLSyn }

    TSynXMLSyn = class ( TSynCustomXmlHighlighter ):
        private
        type
            TSynPasAttribute = ( attribElement , attribAttribute , attribNameSpaceAttribute , attribAttributeValue , attribNameSpaceAttributeValue , attribNamespaceDefinition , attribNamespacePrefix , attribNamespaceColon , attribText , attribCDATA , attribEntityRef , attribProcessingInstruction , attribProcessingInstructionSymbol , attribComment , attribCommentSymbol , attribDocType , attribSpace , attribSymbol )

            {$PUSH}
            {$PackEnum 1}
            {$PackSet 1}
            TRangeStore = bitpacked record case integer of 1 : ( fRange : TRangeState ; fRangeFlags : packed set of TRangeFlag ; ) ; 2 : ( p : Pointer ) ; end
            {$POP}
            {$if sizeof(TRangeStore) <> sizeof(Pointer)}
            {$error range storage needs fixing}
            {$endif}
        private
        fCommentSymbolAttri : TLazEditHighlighterAttributes
        FQuotesUseAttribValueAttri : Boolean
        fRange : TRangeState
        fRangeFlags : TRangeFlags
        fRequiredStates : TRequiredStates
        Run : Longint
        fTokenPos : Integer
        fTokenID : TtkTokenKind
        fTokenDecorator : TtkTokenDecorator
        fLineLen : Integer
        fElementAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fTextAttri : TLazEditHighlighterAttributes
        fEntityRefAttri : TLazEditHighlighterAttributes
        fProcessingInstructionAttri : TLazEditHighlighterAttributesModifier
        fNamespaceColonAttri : TLazEditHighlighterAttributesModifier
        fNamespaceDefinitionAttri : TLazEditHighlighterAttributesModifier
        fNamespacePrefixAttri : TLazEditHighlighterAttributesModifier
        fProcessingInstructionSymbolAttri : TLazEditHighlighterAttributes
        fCDATAAttri : TLazEditHighlighterAttributes
        fCommentAttri : TLazEditHighlighterAttributes
        fDocTypeAttri : TLazEditHighlighterAttributes
        fAttributeAttri : TLazEditHighlighterAttributes
        fNameSpaceAttributeAttri : TLazEditHighlighterAttributes
        fAttributeValueAttri : TLazEditHighlighterAttributes
        fNameSpaceAttributeValueAttri : TLazEditHighlighterAttributes
        fSymbolAttri : TLazEditHighlighterAttributes
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        FWantBracesParsed : Boolean
        procedure NullProc
        procedure CarriageReturnProc
        procedure LineFeedProc
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributesModifier )
        procedure SetAttributeEx ( AnIndex : TSynPasAttribute ; AValue : TLazEditTextAttribute )
        procedure SpaceProc
        procedure QuestionMarkProc
        procedure LessThanProc
        procedure GreaterThanProc
        procedure CommentProc
        procedure DocTypeProc
        procedure CDATAProc
        procedure TextProc
        procedure ElementProc
        procedure ElementColonProc
        procedure ElementPostColonProc
        procedure AttributeProc
        procedure AttributeColonProc
        procedure AttributePostColonProc
        procedure AttributeValueProc
        procedure EqualProc
        procedure IdentProc
        procedure MakeMethodTables
        function NextTokenIs ( T : String ) : Boolean
        procedure EntityRefProc
        protected
        function GetIdentChars : TSynIdentChars; override;
        function GetSampleSource : String; override;
        protected
        // folding
        procedure DoConfigChanged; override;
        procedure CreateRootCodeFoldBlock; override;
        function StartXmlCodeFoldBlock ( ABlockType : TXmlCodeFoldBlockType ) : Boolean
        function StartXmlNodeCodeFoldBlock ( ABlockType : TXmlCodeFoldBlockType ; OpenPos : Integer ; AName : String ) : Boolean
        procedure EndXmlNodeCodeFoldBlock ( ClosePos : Integer = - 1 ; AName : String = '' )
        function TopXmlCodeFoldBlockType ( DownIndex : Integer = 0 ) : TXmlCodeFoldBlockType

        function GetFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig; override;
        function GetFoldConfigCount : Integer; override;
        function GetFoldConfigInternalCount : Integer; override;
        function GetInitialDefaultFileFilterMask : string; override;
        public
        class function GetLanguageName : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; override;
        function GetEol : Boolean; override;
        function GetRange : Pointer; override;
        function GetTokenID : TtkTokenKind
        procedure InitForScanningLine; override;
        function GetToken : string; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenAttributeEx : TLazCustomEditTextAttribute; override;
        function GetTokenKind : integer; override;
        function GetTokenPos : Integer; override;
        procedure Next; override;
        procedure SetRange ( Value : Pointer ); override;
        procedure ReSetRange; override;
        function GetBracketContextAt ( const ALineIdx : TLineIdx ; const ALogX : IntPos ; const AByteLen : Integer ; const AKind : integer ; var AFlags : TLazEditBracketInfoFlags ; out AContext , ANestLevel : Integer ; var InternalInfo : PtrUInt ) : Boolean; override;
        property IdentChars
        published
        property ElementAttri : TLazEditHighlighterAttributes index attribElement read fElementAttri write SetAttribute
        property AttributeAttri : TLazEditHighlighterAttributes index attribAttribute read fAttributeAttri write SetAttribute
        property NamespaceAttributeAttri : TLazEditHighlighterAttributes index attribNameSpaceAttribute read fNameSpaceAttributeAttri write SetAttribute
        property AttributeValueAttri : TLazEditHighlighterAttributes index attribAttributeValue read fAttributeValueAttri write SetAttribute
        property NamespaceAttributeValueAttri : TLazEditHighlighterAttributes index attribNameSpaceAttributeValue read fNameSpaceAttributeValueAttri write SetAttribute
        property NamespaceDefinitionAttri : TLazEditHighlighterAttributesModifier index attribNamespaceDefinition read fNamespaceDefinitionAttri write SetAttribute
        property NamespacePrefixAttri : TLazEditHighlighterAttributesModifier index attribNamespacePrefix read fNamespacePrefixAttri write SetAttribute
        property NamespaceColonAttri : TLazEditHighlighterAttributesModifier index attribNamespaceColon read fNamespaceColonAttri write SetAttribute
        property TextAttri : TLazEditHighlighterAttributes index attribText read fTextAttri write SetAttribute
        property CDATAAttri : TLazEditHighlighterAttributes index attribCDATA read fCDATAAttri write SetAttribute
        property EntityRefAttri : TLazEditHighlighterAttributes index attribEntityRef read fEntityRefAttri write SetAttribute
        property ProcessingInstructionAttri : TLazEditHighlighterAttributesModifier index attribProcessingInstruction read fProcessingInstructionAttri write SetAttribute
        property ProcessingInstructionSymbolAttri : TLazEditHighlighterAttributes index attribProcessingInstructionSymbol read fProcessingInstructionSymbolAttri write SetAttribute
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property CommentSymbolAttri : TLazEditHighlighterAttributes index attribCommentSymbol read fCommentSymbolAttri write SetAttribute
        property DocTypeAttri : TLazEditHighlighterAttributes index attribDocType read fDocTypeAttri write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read fSpaceAttri write SetAttribute
        property SymbolAttri : TLazEditHighlighterAttributes index attribSymbol read fSymbolAttri write SetAttribute
        property QuotesUseAttribValueAttri : Boolean read FQuotesUseAttribValueAttri write FQuotesUseAttribValueAttri default False
        property WantBracesParsed : Boolean read FWantBracesParsed write FWantBracesParsed default True

implementation

const
    NameChars : set of char = [ '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' , '_' , '.' , ':' , '-' ]
    NameCharsNoColon : set of char = [ '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' , '_' , '.' , '-' ]

constructor TSynXMLSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    fElementAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrElementName , SYNS_XML_AttrElementName )
    fTextAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrText , SYNS_XML_AttrText )
    fSpaceAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrWhitespace , SYNS_XML_AttrWhitespace )
    fEntityRefAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrEntityReference , SYNS_XML_AttrEntityReference )
    fProcessingInstructionAttri := TLazEditHighlighterAttributesModifier . Create ( @ SYNS_AttrProcessingInstr , SYNS_XML_AttrProcessingInstr )
    fProcessingInstructionSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrProcessingInstrSym , SYNS_XML_AttrProcessingInstrSym )
    fCDATAAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrCDATASection , SYNS_XML_AttrCDATASection )
    fCommentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrComment , SYNS_XML_AttrComment )
    fCommentSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrCommentSym , SYNS_XML_AttrCommentSym )
    fDocTypeAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrDOCTYPESection , SYNS_XML_AttrDOCTYPESection )
    fAttributeAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrAttributeName , SYNS_XML_AttrAttributeName )
    fNameSpaceAttributeAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNamespaceAttrName , SYNS_XML_AttrNamespaceAttrName )
    fAttributeValueAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrAttributeValue , SYNS_XML_AttrAttributeValue )
    fNameSpaceAttributeValueAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNamespaceAttrValue , SYNS_XML_AttrNamespaceAttrValue )
    fSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSymbol , SYNS_XML_AttrSymbol )

    fNamespaceColonAttri := TLazEditHighlighterAttributesModifier . Create ( @ SYNS_AttrNamespaceIdentDef , SYNS_XML_AttrNamespaceIdentDef )
    fNamespaceDefinitionAttri := TLazEditHighlighterAttributesModifier . Create ( @ SYNS_AttrNamespaceIdentPrefix , SYNS_XML_AttrNamespaceIdentPrefix )
    fNamespacePrefixAttri := TLazEditHighlighterAttributesModifier . Create ( @ SYNS_AttrNamespaceColon , SYNS_XML_AttrNamespaceColon )

    fElementAttri . Foreground := clMaroon
    fElementAttri . Style := [ fsBold ]

    fDocTypeAttri . Foreground := clblue
    fDocTypeAttri . Style := [ fsItalic ]

    fCDATAAttri . Foreground := clOlive
    fCDATAAttri . Style := [ fsItalic ]

    fEntityRefAttri . Foreground := clblue
    fEntityRefAttri . Style := [ fsbold ]

    fProcessingInstructionAttri . Foreground := clblue
    fProcessingInstructionAttri . Background := clDefault
    fProcessingInstructionAttri . FrameColor := clDefault
    fProcessingInstructionAttri . Style := [ ]
    fProcessingInstructionAttri . StyleMask := [ low ( TFontStyle ) .. high ( TFontStyle ) ]
    fProcessingInstructionAttri . SetAllPriorities ( 100 )

    fProcessingInstructionSymbolAttri . Foreground := clblue
    fProcessingInstructionSymbolAttri . SetAllPriorities ( 150 )

    fTextAttri . Foreground := clBlack
    fTextAttri . Style := [ fsBold ]

    fAttributeAttri . Foreground := clMaroon
    fAttributeAttri . Style := [ ]

    fNameSpaceAttributeAttri . Foreground := clRed
    fNameSpaceAttributeAttri . Style := [ ]

    fAttributeValueAttri . Foreground := clNavy
    fAttributeValueAttri . Style := [ fsBold ]

    fNameSpaceAttributeValueAttri . Foreground := clRed
    fNameSpaceAttributeValueAttri . Style := [ fsBold ]

    fCommentAttri . Background := clSilver
    fCommentAttri . Foreground := clGray
    fCommentAttri . Style := [ fsbold , fsItalic ]
    fCommentSymbolAttri . Clear

    fSymbolAttri . Foreground := clblue
    fSymbolAttri . Style := [ ]

    AddAttribute ( fSymbolAttri )
    AddAttribute ( fProcessingInstructionAttri )
    AddAttribute ( fProcessingInstructionSymbolAttri )
    AddAttribute ( fDocTypeAttri )
    AddAttribute ( fCommentAttri )
    AddAttribute ( fCommentSymbolAttri )
    AddAttribute ( fElementAttri )
    AddAttribute ( fAttributeAttri )
    AddAttribute ( fNameSpaceAttributeAttri )
    AddAttribute ( fAttributeValueAttri )
    AddAttribute ( fNameSpaceAttributeValueAttri )
    AddAttribute ( fNamespaceColonAttri )
    AddAttribute ( fNamespaceDefinitionAttri )
    AddAttribute ( fNamespacePrefixAttri )
    AddAttribute ( fEntityRefAttri )
    AddAttribute ( fCDATAAttri )
    AddAttribute ( fSpaceAttri )
    AddAttribute ( fTextAttri )

    SetAttributesOnChange ( @ DefHighlightChange )
    DoConfigChanged

    MakeMethodTables
    fRange := rsText

procedure TSynXMLSyn . MakeMethodTables:
    var
        i : Char
    for i := #0 To #255 do:
        case i of:
            #0:
                fProcTable [ i ] := @ NullProc
            #10:
                fProcTable [ i ] := @ LineFeedProc
            #13:
                fProcTable [ i ] := @ CarriageReturnProc
            #1 .. #9 , #11 , #12 , #14 .. #32:
                fProcTable [ i ] := @ SpaceProc
            '?':
                fProcTable [ i ] := @ QuestionMarkProc
            '<':
                fProcTable [ i ] := @ LessThanProc
            '>':
                fProcTable [ i ] := @ GreaterThanProc
            else:
                fProcTable [ i ] := @ IdentProc

procedure TSynXMLSyn . InitForScanningLine:
    inherited
    fLineLen := Length ( CurrentLineText )
    Run := 0
    Next

procedure TSynXMLSyn . NullProc:
    fTokenID := tkNull

procedure TSynXMLSyn . CarriageReturnProc:
    fTokenID := tkSpace
    Inc ( Run )
    if LinePtr [ Run ] = #10 then:
        Inc ( Run )

procedure TSynXMLSyn . LineFeedProc:
    fTokenID := tkSpace
    Inc ( Run )

procedure TSynXMLSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribElement:
            FElementAttri . Assign ( AValue )
        attribAttribute:
            FAttributeAttri . Assign ( AValue )
        attribNameSpaceAttribute:
            FNameSpaceAttributeAttri . Assign ( AValue )
        attribAttributeValue:
            FAttributeValueAttri . Assign ( AValue )
        attribNameSpaceAttributeValue:
            FNameSpaceAttributeValueAttri . Assign ( AValue )
        attribNamespaceDefinition:
            FNamespaceDefinitionAttri . Assign ( AValue )
        attribNamespacePrefix:
            FNamespacePrefixAttri . Assign ( AValue )
        attribNamespaceColon:
            FNamespaceColonAttri . Assign ( AValue )
        attribText:
            FTextAttri . Assign ( AValue )
        attribCDATA:
            FCDATAAttri . Assign ( AValue )
        attribEntityRef:
            FEntityRefAttri . Assign ( AValue )
        attribProcessingInstruction:
            FProcessingInstructionAttri . Assign ( AValue )
        attribProcessingInstructionSymbol:
            FProcessingInstructionSymbolAttri . Assign ( AValue )
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribCommentSymbol:
            FCommentSymbolAttri . Assign ( AValue )
        attribDocType:
            FDocTypeAttri . Assign ( AValue )
        attribSpace:
            FSpaceAttri . Assign ( AValue )
        attribSymbol:
            FSymbolAttri . Assign ( AValue )

procedure TSynXMLSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributesModifier ):
    SetAttributeEx ( AnIndex , AValue )

procedure TSynXMLSyn . SetAttributeEx ( AnIndex : TSynPasAttribute ; AValue : TLazEditTextAttribute ):
    SetAttributeEx ( AnIndex , AValue )

procedure TSynXMLSyn . SpaceProc:
    Inc ( Run )
    fTokenID := tkSpace
    while LinePtr [ Run ] <= #32 do:
        if LinePtr [ Run ] in [ #0 , #9 , #10 , #13 ] then:
            break
        Inc ( Run )

procedure TSynXMLSyn . QuestionMarkProc:
    if ( rfProcessingInstruction in fRangeFlags ) and ( LinePtr [ Run + 1 ] = '>' ) then:
        fTokenID := tkProcessingInstruction
        fRange := rsText
        fRangeFlags := fRangeFlags - [ rfSingleQuote , rfNameSpace , rfProcessingInstruction ]
        Inc ( Run , 2 )
        if TopXmlCodeFoldBlockType = cfbtXmlProcess then:
            EndXmlCodeFoldBlock
    else:
        IdentProc

procedure TSynXMLSyn . LessThanProc:
    fRangeFlags := fRangeFlags - [ rfSingleQuote , rfNameSpace ]
    Inc ( Run )
    if ( LinePtr [ Run ] = '/' ) then:
        Inc ( Run )
        fTokenID := tkSymbol
        fRange := rsCloseElement
        exit

    if ( LinePtr [ Run ] = '!' ) then:
        if NextTokenIs ( '--' ) then:
            fTokenID := tkCommentSym
            fRange := rsComment
            StartXmlCodeFoldBlock ( cfbtXmlComment )
            Inc ( Run , 3 )
        else if NextTokenIs ( 'DOCTYPE' ) then:
            fTokenID := tkDocType
            fRange := rsDocType
            StartXmlCodeFoldBlock ( cfbtXmlDocType )
            Inc ( Run , 7 )
        else if NextTokenIs ( '[CDATA[' ) then:
            fTokenID := tkCDATA
            fRange := rsCDATA
            StartXmlCodeFoldBlock ( cfbtXmlCData )
            Inc ( Run , 7 )
        else:
            fTokenID := tkSymbol
            fRange := rsElement
            Inc ( Run )
    else if LinePtr [ Run ] = '?' then:
        fTokenID := tkProcessingInstruction
        fRange := rsElement
        Include ( fRangeFlags , rfProcessingInstruction )
        StartXmlCodeFoldBlock ( cfbtXmlProcess )
        Inc ( Run )
    else:
        fTokenID := tkSymbol
        fRange := rsOpenElement

procedure TSynXMLSyn . GreaterThanProc:
    fRangeFlags := fRangeFlags - [ rfSingleQuote , rfNameSpace ]
    if ( Run > 0 ) and ( LinePtr [ Run - 1 ] = '/' ) then:
        if TopXmlCodeFoldBlockType = cfbtXmlNode then:
            EndXmlNodeCodeFoldBlock

    fTokenId := tkSymbol
    fRange := rsText
    Inc ( Run )

procedure TSynXMLSyn . CommentProc:
    if ( LinePtr [ Run ] = '-' ) and ( LinePtr [ Run + 1 ] = '-' ) and ( LinePtr [ Run + 2 ] = '>' ) then:
        fTokenID := tkCommentSym
        fRange := rsText
        Inc ( Run , 3 )
        if TopXmlCodeFoldBlockType = cfbtXmlComment then:
            EndXmlCodeFoldBlock
        Exit

    fTokenID := tkComment

    if ( LinePtr [ Run ] In [ #0 , #10 , #13 ] ) then:
        fProcTable [ LinePtr [ Run ] ] ( )
        Exit

    while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
        if ( LinePtr [ Run ] = '-' ) and ( LinePtr [ Run + 1 ] = '-' ) and ( LinePtr [ Run + 2 ] = '>' ) then:
            fRange := rsComment
            break
        Inc ( Run )

procedure TSynXMLSyn . DocTypeProc:
    //ek 2001-11-11
    fTokenID := tkDocType

    if ( LinePtr [ Run ] In [ #0 , #10 , #13 ] ) then:
        fProcTable [ LinePtr [ Run ] ] ( )
        Exit

    case fRange of:
        rsDocType:
            while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
                case LinePtr [ Run ] of:
                    '[':
                        while True do:
                            inc ( Run )
                            case LinePtr [ Run ] of:
                                ']':
                                    Inc ( Run )
                                    Exit
                                #0 , #10 , #13:
                                    fRange := rsDocTypeSquareBraces
                                    Exit
                    '>':
                        fRange := rsAttribute
                        if TopXmlCodeFoldBlockType = cfbtXmlDocType then:
                            EndXmlCodeFoldBlock
                        Inc ( Run )
                        Break
                inc ( Run )
        rsDocTypeSquareBraces:
            while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
                if ( LinePtr [ Run ] = ']' ) then:
                    fRange := rsDocType
                    Inc ( Run )
                    Exit
                inc ( Run )

procedure TSynXMLSyn . CDATAProc:
    fTokenID := tkCDATA
    if ( LinePtr [ Run ] In [ #0 , #10 , #13 ] ) then:
        fProcTable [ LinePtr [ Run ] ] ( )
        Exit

    while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
        if ( Run >= 2 ) and ( LinePtr [ Run ] = '>' ) and ( LinePtr [ Run - 1 ] = ']' ) and ( LinePtr [ Run - 2 ] = ']' ) then:
            fRange := rsText
            Inc ( Run )
            if TopXmlCodeFoldBlockType = cfbtXmlCData then:
                EndXmlCodeFoldBlock
            break
        Inc ( Run )

procedure TSynXMLSyn . ElementProc:
    var
        NameStart , r : LongInt
        IsPreColon : Boolean
    if LinePtr [ Run ] = '/' then:
        Inc ( Run )
    NameStart := Run
    IsPreColon := False
    if not ( IsScanning or IsInNextToEOL ) and ( reaNameSpaceSubToken in fRequiredStates ) then:
        fTokenDecorator := tdNameSpaceNoneStart
        while ( LinePtr [ Run ] in NameCharsNoColon ) do:
            Inc ( Run )
        IsPreColon := LinePtr [ Run ] = ':'
        r := Run
        while ( LinePtr [ r ] in NameChars ) do:
            Inc ( r )
    else:
        while ( LinePtr [ Run ] in NameChars ) do:
            Inc ( Run )
        r := Run

    if fRange = rsOpenElement then:
        StartXmlNodeCodeFoldBlock ( cfbtXmlNode , NameStart , Copy ( LinePtr , NameStart + 1 , r - NameStart ) )

    if fRange = rsCloseElement then:
        EndXmlNodeCodeFoldBlock ( NameStart , Copy ( LinePtr , NameStart + 1 , r - NameStart ) )
    // TODO: defer until ">" reached

    fTokenID := tkElement

    if IsPreColon then:
        fRange := rsElementColon
        fTokenDecorator := tdNameSpacePrefix
    else:
        fRange := rsAttribute

procedure TSynXMLSyn . ElementColonProc:
    Inc ( Run )
    // just one colon
    fTokenID := tkElement
    fRange := rsElementPostColon
    fTokenDecorator := tdNameSpaceColon

procedure TSynXMLSyn . ElementPostColonProc:
    while ( LinePtr [ Run ] in NameChars ) do:
        Inc ( Run )
    fTokenID := tkElement
    fRange := rsAttribute
    fTokenDecorator := tdNameSpaceNoneEnd

procedure TSynXMLSyn . AttributeProc:
    //Check if we are starting on a closing quote
    if ( LinePtr [ Run ] in [ #34 , #39 ] ) then:
        fRangeFlags := fRangeFlags - [ rfSingleQuote , rfNameSpace ]
        if FQuotesUseAttribValueAttri then:
            if rfNameSpace in fRangeFlags then:
                fTokenID := tknsAttrValue
            else:
                fTokenID := tkAttrValue
        else:
            fTokenID := tkSymbol
        fRange := rsAttribute
        Inc ( Run )
        Exit

    //Check if this is an xmlns: attribute
    while ( LinePtr [ Run ] in NameCharsNoColon ) do:
        Inc ( Run )
    if ( Run - fTokenPos = 5 ) and ( StrLComp ( pchar ( 'xmlns' ) , LinePtr + fTokenPos , 5 ) = 0 ) and ( ( fLineLen - fTokenPos = 5 ) or ( ( LinePtr + fTokenPos + 5 ) ^ in [ ':' , '=' , #10 , #13 , #9 , #32 , #0 ] ) ) then:
        Include ( fRangeFlags , rfNameSpace )
        fTokenID := tknsAttribute
    else:
        fTokenID := tkAttribute
    fRange := rsEqual

    if not ( IsScanning or IsInNextToEOL ) and ( reaNameSpaceSubToken in fRequiredStates ) and ( LinePtr [ Run ] = ':' ) then:
        fTokenDecorator := tdNameSpaceNoneStart
        fRange := rsAttributeColon
        if not ( rfNameSpace in fRangeFlags ) then:
            fTokenDecorator := tdNameSpacePrefix
        exit

    //Read the rest of the name
    while ( LinePtr [ Run ] in NameChars ) do:
        Inc ( Run )

procedure TSynXMLSyn . AttributeColonProc:
    Inc ( Run )
    // just one colon
    if ( rfNameSpace in fRangeFlags ) then:
        fTokenID := tknsAttribute
    else:
        fTokenID := tkAttribute
    fRange := rsAttributePostColon
    fTokenDecorator := tdNameSpaceColon

procedure TSynXMLSyn . AttributePostColonProc:
    while ( LinePtr [ Run ] in NameChars ) do:
        Inc ( Run )
    if ( rfNameSpace in fRangeFlags ) then:
        fTokenID := tknsAttribute
        fTokenDecorator := tdNameSpaceDefinition
    else:
        fTokenID := tkAttribute
        fTokenDecorator := tdNameSpaceNoneEnd
    fRange := rsEqual

procedure TSynXMLSyn . EqualProc:
    fTokenID := tkEqual

    while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
        if ( LinePtr [ Run ] = '/' ) then:
            fTokenID := tkSymbol
            fRange := rsElement
            Inc ( Run )
            Exit
        else if ( LinePtr [ Run ] in [ #34 , #39 ] ) then:
            if FQuotesUseAttribValueAttri and ( Run > fTokenPos ) then:
                exit
            if ( LinePtr [ Run ] = #39 ) then:
                Include ( fRangeFlags , rfSingleQuote )
            fRange := rsAttrValue
            Inc ( Run )
            if FQuotesUseAttribValueAttri then:
                AttributeValueProc
            Exit
        Inc ( Run )

procedure TSynXMLSyn . AttributeValueProc:
    if rfNameSpace in fRangeFlags then:
        fTokenID := tknsAttrValue
    else:
        fTokenID := tkAttrValue

    if rfSingleQuote in fRangeFlags then:
        while not ( LinePtr [ Run ] in [ #0 , #10 , #13 , '&' , #39 ] ) do:
            Inc ( Run )
    else:
        while not ( LinePtr [ Run ] in [ #0 , #10 , #13 , '&' , #34 ] ) do:
            Inc ( Run )

    if LinePtr [ Run ] = '&' then:
        Include ( fRangeFlags , rfEntityRef )
        Exit

    if rfSingleQuote in fRangeFlags then:
        if LinePtr [ Run ] <> #39 then:
            Exit
    else:
        if LinePtr [ Run ] <> #34 then:
            Exit

    if FQuotesUseAttribValueAttri then:
        inc ( Run )

    fRange := rsAttribute
    Exclude ( fRangeFlags , rfSingleQuote )
    Exclude ( fRangeFlags , rfNameSpace )

procedure TSynXMLSyn . TextProc:
    const
        StopSet = [ #0 .. #31 , '<' , '&' ]
    if LinePtr [ Run ] in ( StopSet - [ '&' ] ) then:
        fProcTable [ LinePtr [ Run ] ] ( )
        exit

    fTokenID := tkText
    while not ( LinePtr [ Run ] in StopSet ) do:
        Inc ( Run )

    if ( LinePtr [ Run ] = '&' ) then:
        Include ( fRangeFlags , rfEntityRef )
        Exit

procedure TSynXMLSyn . EntityRefProc:
    fTokenID := tkEntityRef
    while not ( LinePtr [ Run ] in [ #0 .. #32 , ';' , '''' , '"' , '>' ] ) do:
        Inc ( Run )
    if ( LinePtr [ Run ] = ';' ) then:
        Inc ( Run )

    Exclude ( fRangeFlags , rfEntityRef )

function TSynXMLSyn . GetFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig:
    Result := inherited GetFoldConfigInstance ( Index )
    Result . Enabled := True
    if TXmlCodeFoldBlockType ( Index ) in [ cfbtXmlNode ] then:
        Result . SupportedModes := Result . SupportedModes + [ fmMarkup ]
        Result . Modes := Result . Modes + [ fmMarkup ]

procedure TSynXMLSyn . IdentProc:
    if rfEntityRef in fRangeFlags then:
        EntityRefProc
        exit

    case fRange of:
        rsElement , rsOpenElement , rsCloseElement:
            ElementProc ( )
        rsElementColon:
            ElementColonProc ( )
        rsElementPostColon:
            ElementPostColonProc ( )
        rsAttribute:
            AttributeProc ( )
        rsAttributeColon:
            AttributeColonProc ( )
        rsAttributePostColon:
            AttributePostColonProc ( )
        rsEqual:
            EqualProc ( )
        rsAttrValue:
            AttributeValueProc ( )
        else:

procedure TSynXMLSyn . Next:
    fTokenPos := Run
    fTokenDecorator := tdNone
    while fTokenPos = Run do:
        if rfEntityRef in fRangeFlags then:
            EntityRefProc
        else:
            case fRange of:
                rsText:
                    TextProc ( )
                rsComment:
                    CommentProc ( )
                rsDocType , rsDocTypeSquareBraces:
                    //ek 2001-11-11
                    DocTypeProc ( )
                rsCDATA:
                    CDATAProc ( )
                else:
                    fProcTable [ LinePtr [ Run ] ] ( )
        if fTokenId = tkNull then:
            // EOL
            break

function TSynXMLSyn . NextTokenIs ( T : String ) : Boolean:
    var
        I , Len : Integer
    Result := True
    Len := Length ( T )
    for I := 1 to Len do:
        if ( LinePtr [ Run + I ] <> T [ I ] ) then:
            Result := False
            Break

function TSynXMLSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
    case ATkClass of:
        tcComment:
            Result := fCommentAttri
        tcIdentifier:
            Result := fAttributeAttri
        tcKeyword:
            Result := fElementAttri
        tcWhiteSpace:
            Result := fSpaceAttri
        tcSymbol:
            Result := fSymbolAttri
        else:
            Result := nil

function TSynXMLSyn . GetEol : Boolean:
    Result := fTokenId = tkNull

function TSynXMLSyn . GetToken : string:
    var
        len : Longint
    Result := ''
    Len := ( Run - fTokenPos )
    SetString ( Result , ( LinePtr + fTokenPos ) , len )

procedure TSynXMLSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

function TSynXMLSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId

function TSynXMLSyn . GetTokenAttribute : TLazEditTextAttribute:
    var
        x1 , x2 : Integer
    case fTokenID of:
        tkElement:
            Result := fElementAttri
        tkAttribute:
            Result := fAttributeAttri
        tknsAttribute:
            Result := fNameSpaceAttributeAttri
        tkEqual:
            Result := fSymbolAttri
        tkAttrValue:
            Result := fAttributeValueAttri
        tknsAttrValue:
            Result := fNameSpaceAttributeValueAttri
        tkText:
            Result := fTextAttri
        tkCDATA:
            Result := fCDATAAttri
        tkEntityRef:
            Result := fEntityRefAttri
        tkProcessingInstruction:
            if fProcessingInstructionSymbolAttri . IsEnabled then:
                Result := fProcessingInstructionSymbolAttri
            else:
                Result := fSymbolAttri
        tkComment:
            Result := fCommentAttri
        tkCommentSym:
            if fCommentSymbolAttri . IsEnabled then:
                Result := fCommentSymbolAttri
            else:
                Result := fSymbolAttri
        tkDocType:
            Result := fDocTypeAttri
        tkSymbol:
            Result := fSymbolAttri
        tkSpace:
            Result := fSpaceAttri
        else:
            Result := nil
    if Result <> nil then:
        x1 := ToPos ( fTokenPos )
        x2 := ToPos ( Run )
        case fTokenDecorator of:
            tdNameSpacePrefix , tdNameSpaceNoneStart:
                x2 := fLineLen + 1
            tdNameSpaceColon:
                x1 := 1
                x2 := fLineLen + 1
            tdNameSpaceDefinition , tdNameSpaceNoneEnd:
                x1 := 1
        Result . SetFrameBoundsLog ( x1 , x2 )

function TSynXMLSyn . GetTokenAttributeEx : TLazCustomEditTextAttribute:
    var
        x1 , x2 : Integer
    Result := GetTokenAttribute
    x1 := ToPos ( fTokenPos )
    x2 := ToPos ( Run )

    if ( rfProcessingInstruction in fRangeFlags ) or ( fTokenID = tkProcessingInstruction ) then:
        if ( not ( rfProcessingInstruction in fRangeFlags ) ) or ( fTokenID <> tkProcessingInstruction ) then:
            x1 := 1
        if ( rfProcessingInstruction in fRangeFlags ) then:
            x2 := fLineLen + 1
        MergeModifierToTokenAttribute ( Result , fProcessingInstructionAttri , x1 , x2 )
        x1 := ToPos ( fTokenPos )
        x2 := ToPos ( Run )

    case fTokenDecorator of:
        tdNameSpacePrefix:
            MergeModifierToTokenAttribute ( Result , fNamespacePrefixAttri , x1 , x2 )
        tdNameSpaceColon:
            MergeModifierToTokenAttribute ( Result , fNamespaceColonAttri , x1 , x2 )
        tdNameSpaceDefinition:
            MergeModifierToTokenAttribute ( Result , fNamespaceDefinitionAttri , x1 , x2 )

function TSynXMLSyn . GetTokenKind : integer:
    Result := Ord ( fTokenId )

function TSynXMLSyn . GetTokenPos : Integer:
    Result := fTokenPos

function TSynXMLSyn . GetRange : Pointer:
    var
        t : TRangeStore
    t . fRange := fRange
    t . fRangeFlags := fRangeFlags
    CodeFoldRange . RangeType := t . p
    Result := inherited

procedure TSynXMLSyn . SetRange ( Value : Pointer ):
    var
        t : TRangeStore
    inherited
    t := TRangeStore ( CodeFoldRange . RangeType )
    fRange := t . fRange
    fRangeFlags := t . fRangeFlags

procedure TSynXMLSyn . ReSetRange:
    inherited
    fRange := rsText
    fRangeFlags := [ ]

function TSynXMLSyn . GetBracketContextAt ( const ALineIdx : TLineIdx ; const ALogX : IntPos ; const AByteLen : Integer ; const AKind : integer ; var AFlags : TLazEditBracketInfoFlags ; out AContext , ANestLevel : Integer ; var InternalInfo : PtrUInt ) : Boolean:
    { <> }
    if ( AKind = 0 ) and ( fTokenID in [ tkText , tkComment ] ) then:
        exit ( False )

    Result := inherited GetBracketContextAt ( ALineIdx , ALogX , AByteLen , AKind , AFlags , AContext , ANestLevel , InternalInfo )

    if AContext = ord ( tkEqual ) then:
        AContext := ord ( tkSymbol )

function TSynXMLSyn . GetIdentChars : TSynIdentChars:
    Result := [ '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' , '_' , '.' , '-' ] + TSynSpecialChars

class function TSynXMLSyn . GetLanguageName : string:
    Result := SYNS_LangXML

function TSynXMLSyn . GetSampleSource : String:
    Result := '<?xml version="1.0"?>'#13#10 + '<!DOCTYPE root ['#13#10 + ' ]>'#13#10 + '<!-- Comment -->'#13#10 + '<root version="&test;">'#13#10 + ' <![CDATA[ **CDATA section** ]]>'#13#10 + '</root>'

procedure TSynXMLSyn . DoConfigChanged:
    inherited DoConfigChanged
    fRequiredStates := [ ]
    if fNamespaceColonAttri . IsEnabled or fNamespaceDefinitionAttri . IsEnabled or fNamespacePrefixAttri . IsEnabled then:
        Include ( fRequiredStates , reaNameSpaceSubToken )

procedure TSynXMLSyn . CreateRootCodeFoldBlock:
    inherited CreateRootCodeFoldBlock
    RootCodeFoldBlock . InitRootBlockType ( Pointer ( PtrInt ( cfbtXmlNone ) ) )

function TSynXMLSyn . StartXmlCodeFoldBlock ( ABlockType : TXmlCodeFoldBlockType ) : Boolean:
    Result := inherited StartXmlCodeFoldBlock ( ord ( ABlockType ) )

function TSynXMLSyn . StartXmlNodeCodeFoldBlock ( ABlockType : TXmlCodeFoldBlockType ; OpenPos : Integer ; AName : String ) : Boolean:
    if not FFoldConfig [ ord ( cfbtXmlNode ) ] . Enabled then:
        exit ( False )
    Result := inherited StartXmlNodeCodeFoldBlock ( ord ( ABlockType ) , OpenPos , AName )

procedure TSynXMLSyn . EndXmlNodeCodeFoldBlock ( ClosePos : Integer ; AName : String ):
    if not FFoldConfig [ ord ( cfbtXmlNode ) ] . Enabled then:
        exit
    inherited EndXmlNodeCodeFoldBlock ( ClosePos , AName )

function TSynXMLSyn . TopXmlCodeFoldBlockType ( DownIndex : Integer ) : TXmlCodeFoldBlockType:
    Result := TXmlCodeFoldBlockType ( PtrUInt ( TopCodeFoldBlockType ( DownIndex ) ) )

function TSynXMLSyn . GetFoldConfigCount : Integer:
    // excluded cfbtXmlNone
    Result := ord ( high ( TXmlCodeFoldBlockType ) ) - ord ( low ( TXmlCodeFoldBlockType ) )

function TSynXMLSyn . GetFoldConfigInternalCount : Integer:
    // excluded cfbtXmlNone;
    Result := ord ( high ( TXmlCodeFoldBlockType ) ) - ord ( low ( TXmlCodeFoldBlockType ) ) + 1

function TSynXMLSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterXML

initialization
RegisterPlaceableHighlighter ( TSynXMLSyn )

end.
