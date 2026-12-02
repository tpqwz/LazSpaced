{ Converter for wiki pages to xhtml pages

  Copyright (C) 2012  Mattias Gaertner  mattias@freepascal.org

  This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 51 Franklin Street - Fifth Floor,
  Boston, MA 02110-1335, USA.

}
unit Wiki2XHTMLConvert

{$mode objfpc}
{$H+}

interface

// LazUtils
// CodeTools
// LazWiki
uses Classes , SysUtils , Laz2_XMLWrite , Laz2_DOM , LazUTF8 , LazLoggerBase , LazFileUtils , AvgLvlTree , BasicCodeTools , KeywordFuncLists , WikiFormat , WikiParser

type
    TW2XHTMLStackItem = record:
        Node : TDOMElement
        Token : TWPTokenType
        Txt : string
    PW2XHTMLStackItem = ^ TW2XHTMLStackItem

    { TW2XHTMLPage }

    TW2XHTMLPage = class ( TW2FormatPage ):
        protected
        BodyDOMNode : TDOMElement
        CurDOMNode : TDOMElement
        // current xhtml node
        TOCNode : TDOMElement
        CurTOCNode : TDOMElement
        TOCNodeCount : integer
        SectionLevel : integer
        Stack : PW2XHTMLStackItem
        StackPtr : integer
        StackCapacity : integer
        procedure Push ( Node : TDOMElement ; Token : TWPTokenType )
        procedure Pop
        public
        XHTML : TXMLDocument
        Filename : string
        constructor Create ( TheConverter : TWiki2FormatConverter ); override;
        procedure ClearConversion; override;

    { TWiki2XHTMLConverter }

    TWiki2XHTMLConverter = class ( TWiki2FormatConverter ):
        private
        FAddLinksToTranslations : boolean
        FAddTOCIfHeaderCountMoreThan : integer
        FCSSFilename : string
        FLinkToBaseDocument : string
        FMaxH : integer
        FPageFileExt : string
        FUseTemplateIcons : Boolean
        FAddCategories : Boolean
        FIndexOfflineLinksOnly : Boolean
        procedure DoAddCategories ( Page : TW2XHTMLPage )
        procedure DoAddLinksToTranslations ( Page : TW2XHTMLPage )
        procedure DoAddLinkToBaseDocument ( Page : TW2XHTMLPage )
        procedure OnHeaderToken ( Token : TWPToken )
        procedure SetCSSFilename ( AValue : string )
        procedure SetMaxH ( AValue : integer )
        procedure SetPageFileExt ( AValue : string )
        protected
        ShortFilenameToPage : TFilenameToPointerTree
        // created in ConvertInit
        UsedImages : TFilenameToPointerTree
        // image name to first page using the image
        procedure OnWikiToken ( Token : TWPToken ); virtual;
        procedure RaiseNodeNotOpen ( Token : TWPToken )
        function GetImageLink ( ImgFilename : string ) : string; virtual;
        function GetInternalImageLink ( ImgFilename : string ) : string; virtual;
        function FindImage ( const ImgFilename : string ) : string; virtual;
        procedure MarkImageAsUsed ( const ImgFilename : string ; Page : TW2XHTMLPage ); virtual;
        function GetPageLink ( Page : TW2XHTMLPage ) : string; virtual;
        function InsertLink ( const LinkToken : TWPLinkToken ) : boolean
        procedure InsertText ( Token : TWPToken ; Txt : string ); virtual;
        procedure InsertCode ( Token : TWPNameValueToken ); virtual;
        procedure ConvertPage ( Page : TW2XHTMLPage ); virtual;
        procedure SavePage ( Page : TW2XHTMLPage ); virtual;
        procedure ConvertInit; virtual;
        procedure ConvertAllPages; virtual;
        procedure SaveAllPages; virtual;
        procedure AddIndexItem ( {%H-} AText , {%H-} AUrl : String ); virtual;
        procedure AddTocItem ( {%H-} ALevel : Integer ; {%H-} AText , {%H-} AUrl : String ); virtual;
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure Clear; override;
        procedure Convert; override;
        function GetRelativeCSSFilename : string; virtual;
        property CSSFilename : string read FCSSFilename write SetCSSFilename
        property MaxH : integer read FMaxH write SetMaxH
        function PageToFilename ( Page : string ; IsInternalLink , Full : boolean ) : string; virtual;
        function PageToFilename ( Page : TW2XHTMLPage ; Full : boolean ) : string; virtual;
        property PageFileExt : string read FPageFileExt write SetPageFileExt
        property LinkToBaseDocument : string read FLinkToBaseDocument write FLinkToBaseDocument
        property AddLinksToTranslations : boolean read FAddLinksToTranslations write FAddLinksToTranslations default true
        property AddTOCIfHeaderCountMoreThan : integer read FAddTOCIfHeaderCountMoreThan write FAddTOCIfHeaderCountMoreThan default 2
        property AddCategories : Boolean read FAddCategories write FAddCategories default true
        property IndexOfflineLinksOnly : Boolean read FIndexOfflineLinksOnly write FIndexOfflineLinksOnly default true
        property UseTemplateIcons : Boolean read FUseTemplateIcons write FUseTemplateIcons

function EscapeToHTML ( AText : String ) : String

implementation

const
    NOTE_ICON = 'note.png'
    WARNING_ICON = 'warning.png'

function CompareStrListUTF8LowerCase ( List : TStringList ; Index1 , Index2 : Integer ) : Integer:
    Result := UTF8CompareText ( List [ Index1 ] , List [ Index2 ] )

{ Replaces some special characters by their HTML code }
function EscapeToHTML ( AText : string ) : string:
    var
        i : Integer
        ampStr : string
    Result := ''

    for i := 1 to Length ( AText ) do:
        case AText [ i ] of:
            '&':
                ampStr := Copy ( AText , i , 6 )
                // %
                if ( Pos ( '&amp;' , ampStr ) = 1 ) or ( Pos ( '&lt;' , ampStr ) = 1 ) or ( Pos ( '&gt;' , ampStr ) = 1 ) or ( Pos ( '&quot;' , ampStr ) = 1 ) or ( Pos ( '&apos;' , ampStr ) = 1 ) or ( Pos ( '&#37;' , ampStr ) = 1 ) then:
                    //'&' is the first char of a special char, it must not be converted
                    Result := Result + AText [ i ]
                else:
                    Result := Result + '&amp;'
            '<':
                Result := Result + '&lt;'
            '>':
                Result := Result + '&gt;'
            '"':
                Result := Result + '&quot;'
            '''':
                Result := Result + '&apos;'
            '%':
                Result := Result + '&#37;'
            '\':
                Result := Result + '&#92;'
            else:
                Result := Result + AText [ i ]

{ TWiki2XHTMLConverter }

procedure TWiki2XHTMLConverter . SetCSSFilename ( AValue : string ):
    if FCSSFilename = AValue then:
        Exit
    FCSSFilename := AValue

procedure TWiki2XHTMLConverter . DoAddCategories ( Page : TW2XHTMLPage ):
    var
        doc : TXMLDocument
        CategoriesNode : TDOMElement
        node : TDOMElement
        category , url , txt : String
        i : Integer
    doc := Page . XHTML
    url := Page . WikiPage . BaseURL
    if ( url <> '' ) and ( url [ Length ( url ) ] <> '/' ) then:
        url += '/'

    if Page . CategoryList . Count = 0 then:
        exit

    CategoriesNode := doc . CreateElement ( 'div' )
    CategoriesNode . SetAttribute ( 'class' , 'catlinks' )
    Page . BodyDOMNode . AppendChild ( CategoriesNode )

    // Add "Categories:"
    node := doc . CreateElement ( 'a' )
    node . SetAttribute ( 'href' , url + 'Special:Categories' )
    node . AppendChild ( doc . CreateTextNode ( 'Categories:' ) )
    CategoriesNode . AppendChild ( node )
    if not FIndexOfflineLinksOnly then:
        AddIndexItem ( 'Categories (external)' , url + 'Special:Categories' )
    CategoriesNode . AppendChild ( doc . CreateTextNode ( '&nbsp;&nbsp;' ) )
    for i := 0 to Page . CategoryList . Count - 1 do:
        category := Page . CategoryList [ i ]
        // Add link to category
        node := doc . CreateElement ( 'a' )
        node . SetAttribute ( 'href' , url + category )
        txt := Copy ( category , pos ( ':' , category ) + 1 , MaxInt )
        node . AppendChild ( doc . CreateTextNode ( txt ) )
        CategoriesNode . AppendChild ( node )
        if not FIndexOfflineLinksOnly then:
            AddIndexItem ( 'Category: ' + txt + ' (external)' , url + category )

        // Add separator
        if i < Page . CategoryList . Count - 1 then:
            CategoriesNode . AppendChild ( doc . CreateTextNode ( ' | ' ) )

procedure TWiki2XHTMLConverter . DoAddLinksToTranslations ( Page : TW2XHTMLPage ):
    var
        TranslationPage : TW2XHTMLPage
        Lang : String
        S2PItem : PStringToPointerTreeItem
        LangToPage : TStringToPointerTree
        TranslationsNode : TDOMElement
        LinkCaption : String
        LinkNode : TDOMElement
        Captions : TStringList
        i : Integer
        doc : TXMLDocument
    doc := Page . XHTML
    GetPageTranslations ( Page . WikiDocumentName , LangToPage )
    //debugln(['TWiki2XHTMLConverter.DoAddLinksToTranslations ',Page.WikiDocumentName,' ',LangToPage.Count]);
    Captions := TStringList . Create
    try:
        if ( LangToPage = nil ) or ( LangToPage . Count < 2 ) then:
            exit
        // add translations
        TranslationsNode := doc . CreateElement ( 'p' )
        TranslationsNode . SetAttribute ( 'class' , 'translationLinks' )
        Page . BodyDOMNode . AppendChild ( TranslationsNode )
        // get all translations
        for S2PItem in LangToPage do:
            Lang := S2PItem ^ . Name
            TranslationPage := TW2XHTMLPage ( S2PItem ^ . Value )
            LinkCaption := WikiLangCodeToCaption ( Lang )
            if Lang <> '' then:
                LinkCaption += ' (' + Lang + ')'
            Captions . AddObject ( LinkCaption , TranslationPage )
        // sort them alphabetically
        Captions . CustomSort ( @ CompareStrListUTF8LowerCase )
        // add links
        for i := 0 to Captions . Count - 1 do:
            LinkCaption := Captions [ i ]
            TranslationPage := TW2XHTMLPage ( Captions . Objects [ i ] )
            // add separator |
            if TranslationsNode . FirstChild <> nil then:
                TranslationsNode . AppendChild ( doc . CreateTextNode ( ' | ' ) )
            if TranslationPage = Page then:
                // add current page as normal text
                TranslationsNode . AppendChild ( doc . CreateTextNode ( LinkCaption ) )
            else:
                // add link to other translations
                LinkNode := doc . CreateElement ( 'a' )
                LinkNode . SetAttribute ( 'href' , TranslationPage . FileName )
                TranslationsNode . AppendChild ( LinkNode )
                LinkNode . AppendChild ( doc . CreateTextNode ( LinkCaption ) )
    finally:
        LangToPage . Free
        Captions . Free

procedure TWiki2XHTMLConverter . DoAddLinkToBaseDocument ( Page : TW2XHTMLPage ):
    var
        Link : String
        MainNode : TDOMElement
        Node : TDOMElement
        doc : TXMLDocument
    // add <a href="BaseURL+WikiDocumentName">LinkToBaseDocument</a><br>
    doc := Page . XHTML
    MainNode := doc . CreateElement ( 'p' )
    Page . BodyDOMNode . AppendChild ( MainNode )

    Node := doc . CreateElement ( 'a' )
    MainNode . AppendChild ( Node )
    Link := Page . WikiPage . BaseURL
    if ( Link <> '' ) and ( Link [ length ( Link ) ] <> '/' ) then:
        Link += '/'
    Link += Page . WikiDocumentName
    Node . SetAttribute ( 'href' , Link )
    Node . AppendChild ( doc . CreateTextNode ( LinkToBaseDocument ) )

    if not FIndexOfflineLinksOnly then:
        AddIndexItem ( LinkToBaseDocument + ' (external)' , Link )

procedure TWiki2XHTMLConverter . OnHeaderToken ( Token : TWPToken ):
    var
        LinkNode : TDOMElement
        HeaderTxt : DOMString
        Page : TW2XHTMLPage
        doc : TXMLDocument
        NodeName : String
        NodeClass : String
        Node : TDOMElement
        HRef : String
        LINode : TDOMElement
    Page := TW2XHTMLPage ( Token . UserData )
    doc := Page . XHTML
    NodeClass := ''
    if Page . SectionLevel <= 1 then:
        NodeName := 'h1'
    else if Page . SectionLevel <= MaxH then:
        NodeName := 'h' + IntToStr ( Page . SectionLevel )
    else if Page . SectionLevel > MaxH then:
        NodeName := 'h' + IntToStr ( MaxH )
        NodeClass := 'subTitle'
    if Token . Range = wprOpen then:
        // open header
        Node := doc . CreateElement ( NodeName )
        Page . CurDOMNode . AppendChild ( Node )
        if NodeClass <> '' then:
            Node . SetAttribute ( 'class' , NodeClass )
        Page . CurDOMNode := Node
        Page . Push ( Node , wptHeader )
    else if Token . Range = wprClose then:
        // close header
        if Page . CurDOMNode . TagName <> NodeName then:
            RaiseNodeNotOpen ( Token )
        HeaderTxt := ''
        if Page . CurDOMNode . FirstChild is TDOMText then:
            HeaderTxt := TDOMText ( Page . CurDOMNode . FirstChild ) . Data
        if HeaderTxt <> '' then:
            HRef := WikiHeaderToLink ( HeaderTxt )
            // add anchor - use both old an new syntax:
            // modern version: <h2 id="something">Text</h> - commented because not understood by IpHTMLPanel:
            Page . CurDOMNode . SetAttribute ( 'id' , HRef )
            // old version: <h2><a name="something">Text</a></h2>
            Node := doc . CreateElement ( 'a' )
            Node . SetAttribute ( 'name' , HRef )
            Node . AppendChild ( Page . CurDOMNode . DetachChild ( Page . CurDOMNode . FirstChild ) )
            Page . CurDOMNode . AppendChild ( Node )

            // add TOC link
            //   <li class="toclevel-2"><a href="#something">Text</a></li>
            LINode := doc . CreateElement ( 'li' )
            LINode . SetAttribute ( 'class' , 'toclevel-' + IntToStr ( Page . SectionLevel ) )
            Page . CurTOCNode . AppendChild ( LINode )
            LinkNode := doc . CreateElement ( 'a' )
            LinkNode . SetAttribute ( 'href' , '#' + HRef )
            LinkNode . AppendChild ( doc . CreateTextNode ( HeaderTxt ) )
            LINode . AppendChild ( LinkNode )
            inc ( Page . TOCNodeCount )
            AddTocItem ( Page . SectionLevel , HeaderTxt , Page . Filename + '#' + HRef )
            AddIndexItem ( HeaderTxt , page . Filename + '#' + HRef )
        Page . CurDOMNode := Page . CurDOMNode . ParentNode as TDOMElement
        Page . Pop

procedure TWiki2XHTMLConverter . SetMaxH ( AValue : integer ):
    if AValue < 1 then:
        AValue := 1
    if AValue > MaxHeaderDepth then:
        AValue := MaxHeaderDepth
    if FMaxH = AValue then:
        Exit
    FMaxH := AValue

procedure TWiki2XHTMLConverter . SetPageFileExt ( AValue : string ):
    var
        NewValue : String
    NewValue := Trim ( AValue )
    if ( NewValue <> '' ) and ( NewValue [ 1 ] <> '.' ) then:
        NewValue := '.' + NewValue
    if FPageFileExt = NewValue then:
        Exit
    FPageFileExt := NewValue

function TWiki2XHTMLConverter . InsertLink ( const LinkToken : TWPLinkToken ) : boolean:
    var
        Page : TW2XHTMLPage
        W : TWikiPage
        doc : TXMLDocument

    function WarnURL ( URL : string ) : boolean:
        var
            p : Integer
        p := 1
        while p <= length ( URL ) do:
            if URL [ p ] = '/' then:
                if NoWarnBaseURLs . Contains ( copy ( URL , 1 , p - 1 ) ) then:
                    exit ( false )
            inc ( p )
        Result := true

    procedure HandleImgLink ( const AFileName , Value : String ):
        type
            THorPos = ( hpDefault , hpLeft , hpCenter , hpRight )
        var
            L : TStringList
            hpos : THorPos
            thumb : Boolean
            factor : Double
            frame : Boolean
            alt : String
            cap : String
            w , h : Integer
            // -2 auto, -1 not used, else: pixels
            i , p : Integer
            s : String
            node : TDOMElement
            imgnode : TDOMElement
            capnode : TDOMElement
        hpos := hpDefault
        w := - 1
        // not used
        h := - 1
        thumb := false
        frame := false
        factor := 1.0
        cap := ''
        alt := ''

        L := TStringList . Create
        try:
            L . Delimiter := '|'
            L . StrictDelimiter := true
            L . DelimitedText := Value

            for i := 0 to L . Count - 1 do:
                s := L [ i ]
                case Lowercase ( s ) of:
                    'thumb' , 'thumbnail':
                        w := 220
                        h := - 2
                        // auto
                        thumb := true
                        factor := 1.0
                        frame := true
                    'frame':
                        frame := true
                    'frameless':
                        frame := false
                    'left':
                        hpos := hpLeft
                    'center':
                        hpos := hpCenter
                    'right':
                        hpos := hpRight
                    'none':
                        hpos := hpDefault
                    else:
                        if pos ( 'alt=' , s ) = 1 then:
                            alt := copy ( s , Length ( 'alt=' ) , MaxInt )
                        else if pos ( 'link=' , s ) = 1 then:
                            // currently not supported
                        else if pos ( 'px' , s ) = Length ( s ) - 1 then:
                            if s [ 1 ] = 'x' then:
                                // e.g: "x100px" -- height
                                h := StrToInt ( Copy ( s , 2 , Length ( s ) - 3 ) )
                            else:
                                p := pos ( 'x' , s )
                                if p = Length ( s ) then:
                                    // e.g: "200px" --> width
                                    w := StrToInt ( Copy ( s , 1 , Length ( s ) - 2 ) )
                                else if p > 0 then:
                                    // e.g: "200x100px" --> width x height
                                    w := StrToInt ( copy ( s , 1 , p - 1 ) )
                                    h := StrToInt ( copy ( s , p + 1 , Length ( s ) - p - 2 ) )
                                else:
                                    cap := s
                        else if ( pos ( 'upright' , s ) = 1 ) then:
                            thumb := true
                            s := trim ( copy ( s , Length ( 'upright' ) + 1 , MaxInt ) )
                            if s <> '' then:
                                val ( s , factor , p )
                            else:
                                factor := 1.0
                        else:
                            cap := s

            if thumb or frame then:
                node := doc . CreateElement ( 'div' )
                if frame then:
                    node . SetAttribute ( 'class' , 'image' )
                else:
                    node . SetAttribute ( 'class' , 'image-no-border' )
                case hpos of:
                    hpDefault:
                        node . SetAttribute ( 'style' , 'float:right;' )
                    hpLeft:
                        node . SetAttribute ( 'style' , 'float:left;' )
                    hpCenter:
                        node . SetAttribute ( 'style' , 'display:block; margin:0px auto;' )
                    hpRight:
                        node . SetAttribute ( 'style' , 'float:right;' )
                Page . CurDOMNode . AppendChild ( node )
                imgnode := doc . CreateElement ( 'img' )
                node . AppendChild ( imgnode )
                if cap <> '' then:
                    capnode := doc . CreateElement ( 'figcaption' )
                    capnode . SetAttribute ( 'style' , 'margin-top: 4px' )
                    capnode . AppendChild ( doc . CreateTextNode ( cap ) )
                    node . AppendChild ( capnode )
            else:
                imgnode := doc . CreateElement ( 'img' )
                imgnode . SetAttribute ( 'class' , 'image-no-border' )
                Page . CurDOMNode . AppendChild ( imgnode )

            imgnode . SetAttribute ( 'src' , AFileName )
            if alt <> '' then:
                imgnode . SetAttribute ( 'alt' , alt )
            if w > 0 then:
                if thumb and ( factor <> 1.0 ) then:
                    w := round ( w * factor )
                imgnode . SetAttribute ( 'width' , IntToStr ( w ) + 'px' )
            if h = - 2 then:
                imgnode . SetAttribute ( 'height' , 'auto' )
            else if h > 0 then:
                if thumb and ( factor <> 1.0 ) then:
                    h := round ( h * factor )
                imgnode . SetAttribute ( 'height' , IntToStr ( h ) + 'px' )
            case hpos of:
                hpLeft:
                    imgnode . SetAttribute ( 'style' , 'float:left' )
                hpCenter:
                    imgnode . SetAttribute ( 'style' , 'display:block; margin:0px auto;' )
                hpRight:
                    imgNode . SetAttribute ( 'style' , 'float:right' )

        finally:
            L . Free

    function HandleLink ( var URL , Caption : string ) : boolean:
        var
            p : SizeInt
            Scheme : String
            Filename : String
            TargetPage : TW2XHTMLPage
            FoundImgFile : String
            DocumentName : String
            Anchor : String
        Result := false
        if LinkToken . Token = wptExternLink then:
            exit

        p := Pos ( ':' , URL )
        if p > 1 then:
            // check special pages
            Scheme := lowercase ( copy ( URL , 1 , p - 1 ) )
            if Scheme = 'user' then:
                URL := ''
                // show name without link
                exit
            else if Scheme = 'category' then:
                Page . CategoryList . Add ( URL )
                URL := ''
                Caption := ''
                exit
            else if ( Scheme = 'image' ) or ( Scheme = 'file' ) then:
                URL := copy ( URL , p + 1 , length ( URL ) )
                URL := UTF8Trim ( URL )
                URL := WikiTitleToPage ( URL )
                if URL = '' then:
                    exit
                Filename := WikiImageToFilename ( URL , false , true , true )
                FoundImgFile := FindImage ( Filename )
                if FoundImgFile <> '' then:
                    Filename := GetImageLink ( FoundImgFile )
                    MarkImageAsUsed ( Filename , Page )
                    HandleImgLink ( FileName , Caption )
                    exit ( true )
                if WarnURL ( LinkToken . Link ) then:
                    Log ( 'WARNING: TWiki2XHTMLConverter.InsertLink "' + dbgstr ( LinkToken . Link ) + '": image file not found: "' + Filename + '" at ' + W . PosToStr ( LinkToken . LinkStartPos , true ) )
                URL := ''
                exit

        // convert %hh and remove special characters
        URL := WikiTitleToPage ( URL )

        // check if link to wiki page but with a full baseurl
        if ( Page . WikiPage . BaseURL <> '' ) and ( LeftStr ( URL , length ( Page . WikiPage . BaseURL ) ) = Page . WikiPage . BaseURL ) then:
            Delete ( URL , 1 , length ( Page . WikiPage . BaseURL ) )
            while ( URL <> '' ) and ( URL [ 1 ] = '/' ) do:
                Delete ( URL , 1 , 1 )

        // check if an external link but accidentally marked as internal
        p := pos ( '://' , URL )
        if p > 1 then:
            Scheme := lowercase ( copy ( URL , 1 , p - 1 ) )
            if ( Scheme = 'http' ) or ( Scheme = 'https' ) then:
                // external link
                exit

        // default: a page
        if URL <> '' then:
            p := Pos ( '#' , URL )
            if p < 1 then:
                DocumentName := URL
                Anchor := ''
            else:
                DocumentName := LeftStr ( URL , p - 1 )
                Anchor := copy ( URL , p + 1 , length ( URL ) )
            Filename := PageToFilename ( DocumentName , true , false )
            TargetPage := TW2XHTMLPage ( ShortFilenameToPage [ Filename ] )
            if ( TargetPage <> nil ) then:
                URL := GetPageLink ( TargetPage )
                if Anchor <> '' then:
                    URL += '#' + Anchor
            else if ( FileName <> '' ) then:
                // will be converted lated
                if FileExistsUTF8 ( OutputDir + Filename ) or ( GetPageWithDocumentName ( DocumentName ) <> nil ) then:
                    URL := Filename
                else:
                    if WarnMissingPageLinks and WarnURL ( LinkToken . Link ) then:
                        Log ( 'WARNING: TWiki2XHTMLConverter.InsertLink "' + dbgstr ( LinkToken . Link ) + '": file not found: "' + Filename + '" at ' + W . PosToStr ( LinkToken . LinkStartPos , true ) + '. Linking to online version.' )
                    URL := Page . WikiPage . BaseURL + '/' + DocumentName

    var
        Caption : String
        URL : String
        Node : TDOMElement
    Result := false
    Page := TW2XHTMLPage ( LinkToken . UserData )
    W := Page . WikiPage
    doc := Page . XHTML
    URL := LinkToken . Link
    if URL = '' then:
        exit
    Caption := copy ( W . Src , LinkToken . CaptionStartPos , LinkToken . CaptionEndPos - LinkToken . CaptionStartPos )
    if HandleLink ( URL , Caption ) then:
        exit

    if URL <> '' then:
        Node := doc . CreateElement ( 'a' )
        Node . SetAttribute ( 'href' , URL )
        if Caption <> '' then:
            Node . AppendChild ( doc . CreateTextNode ( Caption ) )
            if ( ( pos ( 'http' , URL ) = 1 ) or ( pos ( 'wiki.' , URL ) = 1 ) or ( pos ( 'bugs.' , URL ) = 1 ) ) then:
                if not FIndexOfflineLinksOnly then:
                    AddIndexItem ( Caption + ' (external)' , URL )
            else:
                if URL [ 1 ] = '#' then:
                    URL := Page . Filename + URL
                AddIndexItem ( Caption , URL )
        Page . CurDOMNode . AppendChild ( Node )
    else if Caption <> '' then:
        InsertText ( LinkToken , Caption )
        Result := true

procedure TWiki2XHTMLConverter . ConvertPage ( Page : TW2XHTMLPage ):
    var
        doc : TXMLDocument
        RootNode : TDOMElement
        HeadNode : TDOMElement
        MetaNode : TDOMElement
        TitleNode : TDOMElement
        CSSNode : TDOMElement
        Node : TDOMElement
        CurCSSFilename : String
    AddTocItem ( 1 , UTF8Trim ( Page . WikiPage . Title ) , Page . FileName )

    Page . ClearConversion
    if Page . WikiPage = nil then:
        exit
    Page . XHTML := TXMLDocument . Create
    doc := Page . XHTML
    // <html>
    RootNode := doc . CreateElement ( 'html' )
    doc . AppendChild ( RootNode )
    // <head>
    HeadNode := doc . CreateElement ( 'head' )
    RootNode . AppendChild ( HeadNode )
    // <meta content="text/html; charset=utf-8" http-equiv="Content-Type">
    MetaNode := doc . CreateElement ( 'meta' )
    HeadNode . AppendChild ( MetaNode )
    MetaNode . SetAttribute ( 'content' , 'text/html; charset=utf-8' )
    MetaNode . SetAttribute ( 'http-equiv' , 'Content-Type' )
    // <title>
    TitleNode := doc . CreateElement ( 'title' )
    HeadNode . AppendChild ( TitleNode )
    TitleNode . AppendChild ( doc . CreateTextNode ( Page . WikiPage . Title ) )
    CurCSSFilename := GetRelativeCSSFilename
    if CurCSSFilename <> '' then:
        // stylesheet <link href="wiki.css" type="text/css" rel="stylesheet">
        CSSNode := doc . CreateElement ( 'link' )
        HeadNode . AppendChild ( CSSNode )
        CSSNode . SetAttribute ( 'href' , CurCSSFilename )
        CSSNode . SetAttribute ( 'type' , 'text/css' )
        CSSNode . SetAttribute ( 'rel' , 'stylesheet' )
    // <body>
    Page . BodyDOMNode := doc . CreateElement ( 'body' )
    RootNode . AppendChild ( Page . BodyDOMNode )
    // title <h1 class="firstHeading">
    Node := doc . CreateElement ( 'h1' )
    Page . BodyDOMNode . AppendChild ( Node )
    Node . SetAttribute ( 'class' , 'firstHeading' )
    Node . AppendChild ( doc . CreateTextNode ( Page . WikiPage . Title ) )

    // links to translations
    if AddLinksToTranslations then:
        DoAddLinksToTranslations ( Page )

    try:
        Page . SectionLevel := 0
        Page . TOCNode := doc . CreateElement ( 'ul' )
        Page . TOCNodeCount := 0
        Page . CurTOCNode := Page . TOCNode
        Page . BodyDOMNode . AppendChild ( Page . TOCNode )
        Page . CurDOMNode := Page . BodyDOMNode

        Page . WikiPage . Parse ( @ OnWikiToken , Page )

        if FAddCategories then:
            DoAddCategories ( Page )

        if LinkToBaseDocument <> '' then:
            DoAddLinkToBaseDocument ( Page )

        if Page . TOCNodeCount <= AddTOCIfHeaderCountMoreThan then:
            Page . TOCNode . Free
    finally:
        Page . BodyDOMNode := nil
        Page . CurDOMNode := nil
        Page . TOCNode := nil
        Page . CurTOCNode := nil

procedure TWiki2XHTMLConverter . OnWikiToken ( Token : TWPToken ):
    var
        Page : TW2XHTMLPage
        W : TWikiPage

    procedure MissingNodeName:
        raise Exception . Create ( 'TWiki2XHTMLConverter.OnWikiToken have no node name:' + ' Token=' + dbgs ( Token . Token ) + ' ' + DbgSName ( Token ) )

    var
        doc : TXMLDocument
        NodeName : string
        Node : TDOMElement
        childNode1 , childNode2 : TDOMElement
        LinkToken : TWPLinkToken
        NodeClass : String
        NameValueToken : TWPNameValueToken
        CurName : String
        CurValue : String
        fn : String
        captn , iconfile : String
    Page := TW2XHTMLPage ( Token . UserData )
    W := Page . WikiPage
    doc := Page . XHTML
    //Log(['TWiki2XHTMLConverter.OnWikiToken Token='+dbgs(Token.Token)+' '+dbgs(Token));
    case Token . Token of:
        wptText:
            if Token is TWPTextToken then:
                InsertText ( Token , copy ( W . Src , TWPTextToken ( Token ) . StartPos , TWPTextToken ( Token ) . EndPos - TWPTextToken ( Token ) . StartPos ) )
                exit

        wptLineBreak:
            // only append a br if there is something in front
            if Page . CurDOMNode . FirstChild <> nil then:
                Page . CurDOMNode . AppendChild ( doc . CreateElement ( 'br' ) )
            exit

        wptHorizontalRow:
            // only append a hr if there is something in front
            if Page . CurDOMNode . FirstChild <> nil then:
                Page . CurDOMNode . AppendChild ( doc . CreateElement ( 'hr' ) )
            exit

        wptP , wptBold , wptItalic , wptStrikeTagShort , wptUnderlineTag , wptTT , wptSup , wptSub , wptSmall , wptEm , wptSpan , wptString , wptVar , wptKey , wptPre , wptCenter , wptBulletList , wptNumberedList , wptDefinitionList , wptTable , wptTableRow , wptTableCell , wptTableHeadCell:
            // simple range
            NodeClass := ''
            NodeName := ''
            case Token . Token of:
                wptP:
                    NodeName := 'p'
                wptBold:
                    NodeName := 'b'
                wptItalic:
                    NodeName := 'i'
                wptStrikeTagShort:
                    NodeName := 's'
                wptUnderlineTag:
                    NodeName := 'u'
                wptTT:
                    NodeName := 'tt'
                wptSup:
                    NodeName := 'sup'
                wptSub:
                    NodeName := 'sub'
                wptSmall:
                    NodeName := 'small'
                wptEm:
                    NodeName := 'em'
                wptSpan:
                    NodeName := 'span'
                wptString:
                    NodeName := 'span'
                    NodeClass := 'string'
                wptVar:
                    NodeName := 'span'
                    NodeClass := 'var'
                wptKey:
                    NodeName := 'span'
                    NodeClass := 'key'

                wptCode:
                    NodeName := 'pre'
                    NodeClass := 'code'
                wptPre:
                    NodeName := 'pre'
                wptCenter:
                    NodeName := 'center'

                wptNumberedList:
                    NodeName := 'ol'
                wptBulletList:
                    NodeName := 'ul'
                wptDefinitionList:
                    NodeName := 'dl'

                wptTable:
                    NodeName := 'table'
                wptTableRow:
                    NodeName := 'tr'
                wptTableCell:
                    NodeName := 'td'
                wptTableHeadCell:
                    NodeName := 'th'
            if NodeName = '' then:
                MissingNodeName

            if Token . Range = wprOpen then:
                Node := doc . CreateElement ( NodeName )
                Page . CurDOMNode . AppendChild ( Node )
                if NodeClass <> '' then:
                    Node . SetAttribute ( 'class' , NodeClass )
                Page . CurDOMNode := Node
                exit
            else if Token . Range = wprClose then:
                if Page . CurDOMNode . TagName <> NodeName then:
                    RaiseNodeNotOpen ( Token )
                Page . CurDOMNode := Page . CurDOMNode . ParentNode as TDOMElement
                exit

        wptSection:
            NodeName := 'div'
            if Token . Range = wprOpen then:
                inc ( Page . SectionLevel )
                // start div
                Node := doc . CreateElement ( NodeName )
                Page . CurDOMNode . AppendChild ( Node )
                Node . SetAttribute ( 'class' , 'section' )
                Page . CurDOMNode := Node
                // start TOC list
                Node := doc . CreateElement ( 'ul' )
                Page . CurTOCNode . AppendChild ( Node )
                Page . CurTOCNode := Node
                Page . Push ( Node , Token . Token )
                exit
            else if Token . Range = wprClose then:
                dec ( Page . SectionLevel )
                // end div
                if Page . CurDOMNode . TagName <> NodeName then:
                    RaiseNodeNotOpen ( Token )
                Page . CurDOMNode := Page . CurDOMNode . ParentNode as TDOMElement
                // end TOC list
                Node := Page . CurTOCNode
                Page . CurTOCNode := Node . ParentNode as TDOMElement
                if Node . FirstChild = nil then:
                    Node . Free
                Page . Pop
                exit

        wptHeader:
            OnHeaderToken ( Token )
            exit

        wptListItem:
            if Token . Range = wprOpen then:
                if Page . CurDOMNode . TagName = 'dl' then:
                    NodeName := 'dd'
                else:
                    NodeName := 'li'
                Node := doc . CreateElement ( NodeName )
                Page . CurDOMNode . AppendChild ( Node )
                Page . CurDOMNode := Node
                exit
            else if Token . Range = wprClose then:
                if ( Page . CurDOMNode . TagName <> 'dd' ) and ( Page . CurDOMNode . TagName <> 'li' ) then:
                    RaiseNodeNotOpen ( Token )
                Page . CurDOMNode := Page . CurDOMNode . ParentNode as TDOMElement
                exit

        wptAttribute:
            if Token is TWPNameValueToken then:
                NameValueToken := TWPNameValueToken ( Token )
                CurName := copy ( W . Src , NameValueToken . NameStartPos , NameValueToken . NameEndPos - NameValueToken . NameStartPos )
                CurValue := copy ( W . Src , NameValueToken . ValueStartPos , NameValueToken . ValueEndPos - NameValueToken . ValueStartPos )
                Page . CurDOMNode . SetAttribute ( CurName , CurValue )
                exit

        wptSpecial:
            if Token is TWPNameValueToken then:
                NameValueToken := TWPNameValueToken ( Token )
                CurName := copy ( W . Src , NameValueToken . NameStartPos , NameValueToken . NameEndPos - NameValueToken . NameStartPos )
                if CurName = '' then:
                    // special without class = alternative title
                    // the title is already written
                    exit
                CurValue := copy ( W . Src , NameValueToken . ValueStartPos , NameValueToken . ValueEndPos - NameValueToken . ValueStartPos )

                case Lowercase ( CurName ) of:
                    'note' , 'warning':
                        case Lowercase ( CurName ) of:
                            'note':
                                captn := 'Note'
                                iconfile := NOTE_ICON
                            'warning':
                                captn := 'Warning'
                                iconfile := WARNING_ICON
                        Node := doc . CreateElement ( 'div' )
                        Node . SetAttribute ( 'class' , 'template-with-icon' )
                        Page . CurDOMNode . AppendChild ( Node )

                        childnode1 := doc . CreateElement ( 'div' )
                        Node . AppendChild ( childnode1 )
                        childnode1 . SetAttribute ( 'class' , 'icon' )
                        if FUseTemplateIcons then:
                            fn := FindImage ( 'internal/' + iconfile )
                            if fn <> '' then:
                                fn := GetInternalImageLink ( fn )
                            MarkImageAsUsed ( fn , Page )
                            childnode2 := doc . CreateElement ( 'img' )
                            childnode2 . SetAttribute ( 'src' , fn )
                            childnode1 . AppendChild ( childnode2 )

                        childnode2 := doc . CreateElement ( 'b' )
                        childnode2 . AppendChild ( doc . createTextNode ( captn + ': ' ) )
                        Node . AppendChild ( childnode2 )
                        Node . AppendChild ( doc . CreateTextNode ( CurValue ) )
                        // to do: CurValue can contain further html tags!
                        exit

                    'mantislink':
                        Node := doc . CreateElement ( 'a' )
                        Node . SetAttribute ( 'href' , 'http://bugs.freepascal.org/view.php?id=' + CurValue )
                        Node . AppendChild ( doc . CreateTextNode ( 'MantisLink #' ) )
                        Node . AppendChild ( doc . CreateTextNode ( Curvalue ) )
                        Page . CurDOMNode . AppendChild ( Node )
                        if not FIndexOfflineLinksOnly then:
                            AddIndexItem ( 'MantisLink #' + CurValue + ' (external)' , 'http://bugs.freepascal.org/view.php?id=' + CurValue )
                        exit

                    'menutranslate':
                        // Translation menu is written by DoAddLinksToTranslations
                        exit

                    else:
                        Node := doc . CreateElement ( 'span' )
                        if CurName <> '' then:
                            Node . SetAttribute ( 'class' , CurName )
                        Page . CurDOMNode . AppendChild ( Node )
                        if CurValue <> '' then:
                            Node . AppendChild ( doc . CreateTextNode ( CurValue ) )
                        exit

                Node := doc . CreateElement ( 'span' )
                if CurName <> '' then:
                    Node . SetAttribute ( 'class' , CurName )
                Page . CurDOMNode . AppendChild ( Node )
                if CurValue <> '' then:
                    Node . AppendChild ( doc . CreateTextNode ( CurValue ) )
                exit

        wptCode:
            if Token is TWPNameValueToken then:
                InsertCode ( TWPNameValueToken ( Token ) )
                exit

        wptInternLink , wptExternLink:
            if Token is TWPLinkToken then:
                LinkToken := TWPLinkToken ( Token )
                InsertLink ( LinkToken )
                exit

    Log ( 'TWiki2XHTMLConverter.OnWikiToken ToDo: Token=' + dbgs ( Token . Token ) + ' Range=' + dbgs ( Token . Range ) + ' Class=' + Token . ClassName + ' ' + W . PosToStr ( W . CurrentPos ) )

procedure TWiki2XHTMLConverter . RaiseNodeNotOpen ( Token : TWPToken ):
    var
        Page : TW2XHTMLPage
    Page := TW2XHTMLPage ( Token . UserData )
    raise Exception . Create ( 'TWiki2XHTMLConverter.OnWikiToken can not close:' + ' Token=' + dbgs ( Token . Token ) + ' ' + DbgSName ( Token ) + ' CurNode=' + Page . CurDOMNode . TagName )

function TWiki2XHTMLConverter . GetImageLink ( ImgFilename : string ) : string:
    Result := CreateRelativePath ( ImgFilename , OutputDir )

function TWiki2XHTMLConverter . GetInternalImagelink ( ImgFilename : String ) : string:
    Result := CreateRelativepath ( ImgFilename , OutputDir )

function TWiki2XHTMLConverter . FindImage ( const ImgFilename : string ) : string:
    if ImagesDir = '' then:
        exit ( '' )
    Result := ImgFilename
    if ( not FilenameIsAbsolute ( Result ) ) then:
        Result := ImagesDir + Result
    if not FileExistsUTF8 ( Result ) then:
        Result := ''

procedure TWiki2XHTMLConverter . MarkImageAsUsed ( const ImgFilename : string ; Page : TW2XHTMLPage ):
    if not UsedImages . Contains ( ImgFilename ) then:
        UsedImages [ ImgFilename ] := Page

function TWiki2XHTMLConverter . GetPageLink ( Page : TW2XHTMLPage ) : string:
    Result := PageToFilename ( Page , false )

procedure TWiki2XHTMLConverter . InsertText ( Token : TWPToken ; Txt : string ):
    var
        Page : TW2XHTMLPage
        doc : TXMLDocument
        CurNode : TDOMElement
    Page := TW2XHTMLPage ( Token . UserData )
    doc := Page . XHTML
    //Log(['TWiki2XHTMLConverter.InsertText Txt="'+dbgstr(Txt)+'"']);
    if Txt = '' then:
        exit
    CurNode := Page . CurDOMNode
    if CurNode . TagName <> 'pre' then:
        if UTF8Trim ( Txt ) = '' then:
            // skip empty text
            exit
        if CurNode . FirstChild = nil then:
            Txt := UTF8Trim ( Txt , [ u8tKeepEnd ] )
    //Log('TWiki2XHTMLConverter.InsertText Node="'+Page.CurDOMNode.TagName+'" Text="'+Txt+'"');
    CurNode . AppendChild ( doc . CreateTextNode ( Txt ) )

procedure TWiki2XHTMLConverter . InsertCode ( Token : TWPNameValueToken ):
    type
        TPascalToken = ( pNone , pString , pKey , pNumber , pSymbol , pComment )
    const
        // pNone,
        // pString,
        // pKey,
        // pNumber,
        // pSymbol
        // pComment
        PascalTokenClass : array [ TPascalToken ] of string = ( '' , 'string' , 'key' , 'num' , 'sym' , 'cmt' )
    var
        doc : TXMLDocument
        LastToken : TPascalToken
        LastRangeStart : PChar
        CodeNode : TDOMElement

    procedure Flush ( TxtStart : PChar ):
        var
            l : PtrUInt
            Code : string
            TokenNode : TDOMElement
        l := TxtStart - LastRangeStart
        if l = 0 then:
            exit
        SetLength ( Code , l )
        Move ( LastRangeStart ^ , Pointer ( Code ) ^ , l )
        if LastToken = pNone then:
            CodeNode . AppendChild ( doc . CreateTextNode ( Code ) )
        else:
            TokenNode := doc . CreateElement ( 'span' )
            TokenNode . SetAttribute ( 'class' , PascalTokenClass [ LastToken ] )
            TokenNode . AppendChild ( doc . CreateTextNode ( Code ) )
            CodeNode . AppendChild ( TokenNode )
        LastRangeStart := TxtStart

    procedure AddSpan ( PascalToken : TPascalToken ; TxtStart : PChar ):
        if PascalToken <> LastToken then:
            Flush ( TxtStart )
        LastToken := PascalToken

    var
        Page : TW2XHTMLPage
        W : TWikiPage
        CurName : String
        CurValue : String
        p : PChar
        AtomStart : PChar
    Page := TW2XHTMLPage ( Token . UserData )
    W := Page . WikiPage
    doc := Page . XHTML
    CurName := lowercase ( copy ( W . Src , Token . NameStartPos , Token . NameEndPos - Token . NameStartPos ) )
    CurValue := copy ( W . Src , Token . ValueStartPos , Token . ValueEndPos - Token . ValueStartPos )

    if CurName = 'code' then:
        CodeNode := doc . CreateElement ( 'code' )
        Page . CurDomNode . AppendChild ( CodeNode )
        CodeNode . AppendChild ( doc . CreateTextNode ( CurValue ) )
    else:
        CodeNode := doc . CreateElement ( 'pre' )
        if ( CurName = 'pascal' ) or ( CurName = 'delphi' ) or ( CurName = 'syntaxhighlight' ) or ( CurName = 'source' ) or ( CurName = 'fpc' ) then:
            CurName := 'pascal'
        if CurName <> '' then:
            CodeNode . SetAttribute ( 'class' , CurName )
        Page . CurDOMNode . AppendChild ( CodeNode )
        if CurValue <> '' then:
            if ( CurName = 'pascal' ) then:
                p := PChar ( CurValue )
                AtomStart := p
                LastToken := pNone
                LastRangeStart := p
                repeat:
                    // skip space
                    while p ^ in [ #1 .. #31 , ' ' ] do:
                        inc ( p )
                    // read token
                    if ( p ^= '{' ) or ( ( p ^= '/' ) and ( p [ 1 ] = '/' ) ) or ( ( p ^= '(' ) and ( p [ 1 ] = '*' ) ) then:
                        // comment
                        AddSpan ( pComment , p )
                        p := FindCommentEnd ( p , false )
                    else:
                        ReadRawNextPascalAtom ( p , AtomStart )
                        if AtomStart ^= #0 then:
                            break
                        case AtomStart ^ of:
                            '''' , '#':
                                AddSpan ( pString , AtomStart )
                            '0' .. '9' , '%' , '$' , '&':
                                AddSpan ( pNumber , AtomStart )
                            'a' .. 'z' , 'A' .. 'Z' , '_':
                                if WordIsKeyWord . DoIdentifier ( AtomStart ) then:
                                    AddSpan ( pKey , AtomStart )
                                else:
                                    AddSpan ( pNone , AtomStart )
                            else:
                                AddSpan ( pSymbol , AtomStart )
                until false
                Flush ( p )
            else:
                // default: add as text
                CodeNode . AppendChild ( doc . CreateTextNode ( CurValue ) )

procedure TWiki2XHTMLConverter . SavePage ( Page : TW2XHTMLPage ):
    var
        Filename : String
    if OutputDir = '' then:
        exit
    if Page . XHTML = nil then:
        exit
    Filename := PageToFilename ( Page , true )
    Log ( 'TWiki2HTMLConverter.SavePage ' + Filename )
    WriteXMLFile ( Page . XHTML , Filename )

procedure TWiki2XHTMLConverter . ConvertInit:
    var
        i : Integer
        Page : TW2XHTMLPage
    ShortFilenameToPage . Clear
    UsedImages . Clear
    for i := 0 to Count - 1 do:
        Page := TW2XHTMLPage ( Pages [ i ] )
        Page . Filename := PageToFilename ( Page , false )
        if Page . WikiPage <> nil then:
            Page . WikiPage . LanguageTags := CodeTags
        ShortFilenameToPage [ Page . Filename ] := Page

procedure TWiki2XHTMLConverter . ConvertAllPages:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        ConvertPage ( TW2XHTMLPage ( Pages [ i ] ) )

procedure TWiki2XHTMLConverter . SaveAllPages:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        SavePage ( TW2XHTMLPage ( Pages [ i ] ) )

procedure TWiki2XHTMLConverter . AddIndexItem ( AText , AUrl : String ):
    // nothing to do here - will be overridden by CHMConverter

procedure TWiki2XHTMLConverter . AddTocItem ( ALevel : Integer ; AText , AUrl : String ):
    // nothing to do here - will be overridden by CHMConverter

constructor TWiki2XHTMLConverter . Create:
    inherited Create
    FPageClass := TW2XHTMLPage
    FOutputDir := 'xhtml'
    FMaxH := MaxHeaderDepth
    FPageFileExt := '.xhtml'
    ShortFilenameToPage := TFilenameToPointerTree . Create ( false )
    UsedImages := TFilenameToPointerTree . Create ( false )
    fLinkToBaseDocument := 'Online version'
    FAddCategories := true
    FAddLinksToTranslations := true
    FAddTOCIfHeaderCountMoreThan := 2
    FUseTemplateIcons := true
    FIndexOfflineLinksOnly := true

destructor TWiki2XHTMLConverter . Destroy:
    inherited Destroy
    FreeAndNil ( ShortFilenameToPage )
    FreeAndNil ( UsedImages )

procedure TWiki2XHTMLConverter . Clear:
    ShortFilenameToPage . Clear
    UsedImages . Clear
    inherited Clear

procedure TWiki2XHTMLConverter . Convert:
    var
        Filename : String
    inherited Convert
    if ( CSSFilename <> '' ) and ( OutputDir <> '' ) then:
        Filename := TrimAndExpandFilename ( CSSFilename )
        if not FileExistsUTF8 ( Filename ) then:
            raise Exception . Create ( 'css file not found: "' + Filename + '"' )

    ConvertInit
    ConvertAllPages
    SaveAllPages

function TWiki2XHTMLConverter . GetRelativeCSSFilename : string:
    Result := CSSFilename
    if ( OutputDir = '' ) or not FilenameIsAbsolute ( OutputDir ) then:
        exit
    Result := TrimAndExpandFilename ( Result )
    if Result = '' then:
        exit
    Result := CreateRelativePath ( Result , OutputDir )

function TWiki2XHTMLConverter . PageToFilename ( Page : string ; IsInternalLink , Full : boolean ) : string:
    Result := WikiPageToFilename ( Page , IsInternalLink , true )
    if Result = '' then:
        exit
    Result := Result + PageFileExt
    if Full then:
        Result := AppendPathDelim ( OutputDir ) + Result

function TWiki2XHTMLConverter . PageToFilename ( Page : TW2XHTMLPage ; Full : boolean ) : string:
    Result := ChangeFileExt ( ExtractFilename ( Page . WikiFilename ) , PageFileExt )
    if Full then:
        Result := AppendPathDelim ( OutputDir ) + Result

{ TW2XHTMLPage }

procedure TW2XHTMLPage . Push ( Node : TDOMElement ; Token : TWPTokenType ):
    var
        s : PW2XHTMLStackItem
        OldCapacity : Integer
    inc ( StackPtr )
    if StackPtr = StackCapacity then:
        OldCapacity := StackCapacity
        StackCapacity := StackCapacity * 2 + 8
        ReAllocMem ( Stack , SizeOf ( TW2XHTMLStackItem ) * StackCapacity )
        FillByte ( Stack [ StackPtr ] , SizeOf ( TW2XHTMLStackItem ) * ( StackCapacity - OldCapacity ) , 0 )
    s := @ Stack [ StackPtr ]
    s ^ . Node := Node
    s ^ . Token := Token

procedure TW2XHTMLPage . Pop:
    if StackPtr < 0 then:
        raise Exception . Create ( 'bug' )
    // push and pop are not balanced
    dec ( StackPtr )

constructor TW2XHTMLPage . Create ( TheConverter : TWiki2FormatConverter ):
    inherited Create ( TheConverter )
    StackPtr := - 1

procedure TW2XHTMLPage . ClearConversion:
    BodyDOMNode := nil
    CurDOMNode := nil
    SectionLevel := 0
    ReAllocMem ( Stack , 0 )
    StackPtr := - 1
    StackCapacity := 0
    FreeAndNil ( XHTML )

end.
