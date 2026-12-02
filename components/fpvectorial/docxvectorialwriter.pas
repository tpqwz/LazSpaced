{

docxvectorialwriter.pas

License: The same modified LGPL as the Free Pascal RTL
         See the file COPYING.modifiedLGPL for more details

THIS IS A UNIT CURRENTLY UNDER DEVELOPEMENT

      Current Functionality
          - Text support (inc Tabs and CRs)
          - Paragraph/Character Style Support
          - Supports Section Breaks (via PageSequences)
          - Supports Header and Footer
          - Supports Portrait/Landscape
          - Support Tables

      TODO
          - Add following to both FPVectorial AND DOCXWriter
            - Add Image Support (From file and from Stream, in Paragraph and in Table)
            - Add simple Work Fields (NumPage, PageCount, Filename (Full, part), DatePrinted)
            - Add TOC support
            - Consider Unicode Support (eek)

Writes an OOXML (Office Open XML) document

An OOXML document is a compressed ZIP file with the following files inside:

  [Content_Types].xml          - An index of all files, defines their content format
  _rels\.rels                  - Relationships between high level documents
  word\_rels\document.xml.rels - defines relationships to files required by document.xml (ie styles.xml)
  word\document.xml            - this is the main document.  Conforms to WordprocessingML
  word\styles.xml              - The Style Library
  word\header%d.xml            - One file per header
  word\footer%d.xml            - One file per footer
  word\numbering.xml           - Header and List numbering details
  media\*.[png, jpg, etc]      - Images

Specifications and examples obtained from:

http://openxmldeveloper.org/default.aspx
http://officeopenxml.com/
http://www.ecma-international.org/publications/standards/Ecma-376.htm
            - Office Open XML Part 4 - Markup Language Reference.docx (First edition)

AUTHORS: Mike Thompson, Felipe Monteiro de Carvalho

Change History
 0.1 - minimal document.xml produced
     - experimental support for styles (not working, hidden behind INCLUDE_STYLES define)
 0.2 - Refactored for new VectorialElement TvParagraph
     - Removed INCLUDE_STYLES define
     - Added support for Styles - resulting .docx contains ONLY styles defined in VectorialDocument
       Only Paragraph Style supported for now
     - Added IndentedStringList simply to prettify the resulting XML
 0.3 - Added support for Character Styles (named TextSpan Styles within FPVectorial
     - If Style.Name not defined, then create one based on index
     - Refactored PrepareTextRunStyle out of Prepare Styles.  Resulting XML is perfectly valid
       inside Document.XML and Style.xml, though FPVectorial currently does not support this
     - Closed out minor TODO items
 0.4 - realised <>'"& would break the resulting XML.  Added EscapeHTML when
       User defined text is outputted into the HTML
     - Multiple PageSequences are now handled.
     - Added support for Portrait/Landscape (reverse Width/Height if you want Landscape)
     - Added generic support for multiple files.  Link IDs and Relationships between
       Files are automatically handled.  Currently works for XML files only
       but should be easily extended for Image Support (code tagged with TODO)
     - Added support for Header and Footer.  Can be defined per PageSequence resulting
       in multiple headers and footers or just on the first PageSequence
       (in which case the rest of the document will inherit the same Header / Footer)
       Couldn't get the inline Header/Footers to work, so implemented as separate files.
     - Added handling for #11 (tab), #10 (line feed), #13 (CR) and #13#10 in Text Support
     - Significant refactoring of code, and formatted code with Jedi Code Format.
       I intend to Jedi Code Format before each Patch from here on
     - Added support for Alignment to Styles
 0.5 - Support TvParagraph margins
     - Added numbering.xml
 0.6 - Changed #11 (vert tab) to #09 (horiz tab, what it always should have been)
     - Added Table Support
     - Bug fix - Margin support in Styles fixed...
 0.7 - Added experimental LocalAlignment support to TvParagraph


}

Unit docxvectorialwriter

{$mode objfpc}
{$H+}

interface

{NOTE: might require zipper from FPC 2.6.2+ }
Uses Classes , SysUtils , zipper , fpimage , fpcanvas , fpvectorial , fpvutils , lazutf8 , Math

type
    TIndentOption = ( indInc , indDec , indNone )

    { TIndentedStringList }

    // Here to just to ensure the resulting xml files are pretty :-)
    { TODO : Replace this with a genuine XML handler }
    TIndentedStringList = Class ( TStringList ):
        private
        FIndent : String
        FIndentSteps : String
        public
        Constructor Create
        Function Add ( indBefore : TIndentOption = indNone ; S : String = '' ; indAfter : TIndentOption = indNone ) : Integer
        Function Add ( Const S : String ) : Integer; Override;
        Function Add ( Const S : String ; indAfter : TIndentOption ) : Integer

        Procedure IncIndent
        Procedure DecIndent

    TFileType = ( ftContentTypes , ftRelationships , ftDocRelationships )
    TFileTypes = Set Of TFileType

    { TFileInformation }

    TFileInformation = Class ( TObject ):
        private
        FStream : TStream
        Function GetStream : TStream
        public
        Index : Integer
        ContentType : String
        Path : String
        FileType : String
        MentionedIn : TFileTypes

        XML : TIndentedStringList
        // Free'd internally;
        //Image : TFPImage;  { TODO: How are we going to handle images? }

        Constructor Create
        Destructor Destroy; Override;
        Function ID : String
        Function Filename : String

        Procedure FreeStream

        Property Stream : TStream read GetStream
        // This creates a TSream, Call .FreeStream to free

    { TFileList }

    TFileList = Class ( TObject ):
        private
        FList : TList
        Function GetFile ( AIndex : Integer ) : TFileInformation
        public
        Constructor Create
        Destructor Destroy; Override;
        Function AddXMLFile ( AContentType : String ; APath : String ; AFileType : String ; AMentionedIn : TFileTypes ) : TFileInformation

        Function Count : Integer
        Property FileInformation [ AIndex : Integer ] : TFileInformation read GetFile
        Default

    { TvDOCXVectorialWriter }

    TvDOCXVectorialWriter = Class ( TvCustomVectorialWriter ):
        private
        FData : TvVectorialDocument

        FFiles : TFileList
        FPointSeparator : TFormatSettings

        Function PrepareContentTypes : String
        Function PrepareRelationships : String
        Function PrepareDocRelationships : String

        Procedure PrepareDocument
        Procedure PrepareStyles
        // Only created if FData has Styles defined
        Procedure PrepareNumbering
        // Only created if Numbered Styles exist

        Procedure PrepareTextRunStyle ( ADoc : TIndentedStringList ; AStyle : TvStyle )
        Function StyleNameToStyleID ( AStyle : TvStyle ) : String
        function FloatToDOCXStr ( x : Double ) : String
        public
        { General reading methods }
        Constructor Create; Override;
        Destructor Destroy; Override;
        Procedure WriteToFile ( AFileName : String ; AData : TvVectorialDocument ); Override;
        Procedure WriteToStream ( AStream : TStream ; AData : TvVectorialDocument ); Override;

implementation

Uses strutils , htmlelements

const
    XML_HEADER = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'

    { OOXML general XML constants }
    // Note: No leading '/'.  Add where required
    OOXML_PATH_TYPES = '[Content_Types].xml'
    OOXML_PATH_RELS_RELS = '_rels/.rels'
    OOXML_PATH_DOCUMENT_RELS = 'word/_rels/document.xml.rels'
    OOXML_PATH_DOCUMENT = 'word/document.xml'
    OOXML_PATH_STYLES = 'word/styles.xml'
    OOXML_PATH_HEADER = 'word/header%d.xml'
    // Use Format(OOXML_PATH_HEADER, [Index]);
    OOXML_PATH_FOOTER = 'word/footer%d.xml'
    // Use Format(OOXML_PATH_HEADER, [Index]);
    OOXML_PATH_NUMBERING = 'word/numbering.xml'

    OOXML_RELS = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'
    OOXML_TYPE_DOCUMENT = OOXML_RELS + '/officeDocument'
    OOXML_TYPE_STYLES = OOXML_RELS + '/styles'
    OOXML_TYPE_HEADER = OOXML_RELS + '/header'
    OOXML_TYPE_FOOTER = OOXML_RELS + '/footer'
    OOXML_TYPE_NUMBERING = OOXML_RELS + '/numbering'

    OOXML_CONTENTTYPE = 'application/vnd.openxmlformats-officedocument.wordprocessingml'
    OOXML_CONTENTTYPE_DOCUMENT = OOXML_CONTENTTYPE + '.document.main+xml'
    OOXML_CONTENTTYPE_STYLES = OOXML_CONTENTTYPE + '.styles+xml'
    OOXML_CONTENTTYPE_HEADER = OOXML_CONTENTTYPE + '.header+xml'
    OOXML_CONTENTTYPE_FOOTER = OOXML_CONTENTTYPE + '.footer+xml'
    OOXML_CONTENTTYPE_NUMBERING = OOXML_CONTENTTYPE + '.numbering+xml'

    // Shared between document.xml and each header.xml/footer.xml
    OOXML_DOCUMENT_NAMESPACE = 'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" ' + 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '

    TAG_HEADER = 'hdr'
    TAG_FOOTER = 'ftr'

    // Lookups...
    LU_ALIGN : Array [ TvStyleAlignment ] Of String = ( 'left' , 'right' , 'both' , 'center' )

    LU_NUMBERFORMAT : Array [ TvNumberFormat ] Of String = ( 'decimal' , 'lowerLetter' , 'lowerRoman' , 'upperLetter' , 'upperRoman' )

    LU_NUMBERFORMATFORUMLA : Array [ TvNumberFormat ] Of String = ( 'Arabic' , 'alphabetic' , 'roman' , 'ALPHABETIC' , 'Roman' )

    LU_ON_OFF : Array [ Boolean ] Of String = ( 'off' , 'on' )

    LU_BORDERTYPE : Array [ TvTableBorderType ] Of String = ( 'single' , 'dashed' , 'double' , 'none' , 'default' )

    LU_V_ALIGN : Array [ TvVerticalAlignment ] Of String = ( 'top' , 'bottom' , 'center' , 'both' )

    //ONE_POINT_IN_MM = 0.35278;

    // Generic Helper Units

Function PointsToTwipsS ( APoints : Double ) : String:
    // 1 Twip = 1/20 of a point
    Result := IntToStr ( Round ( 20 * APoints ) )

Function mmToPointS ( AMillimetres : Double ) : String:
    Result := IntToStr ( Round ( ( 0.0393701 * 1440 * AMillimetres ) / 20 ) )

Function mmToTwipsS ( AMillimetres : Double ) : String:
    // 1 Twip = 1 / 1440 of an inch - sigh...
    Result := IntToStr ( Round ( 0.0393701 * 1440 * AMillimetres ) )

Function DimAttribs ( ADimension : TvDimension ; AValueTag : String = 'w:w' ; ATypeTag : String = 'w:type' ) : String:
    var
        iValue : Integer
        sType : String
    Case ADimension . Units Of:
        dimMillimeter:
            iValue := Round ( 0.0393701 * 1440 * ADimension . Value )
            sType := 'dxa'
            // most values in docx must be in twips
        dimPercent:
            iValue := Round ( 50 * ADimension . Value )
            sType := 'pct'
            // 50ths of a percent
        dimPoint:
            iValue := Round ( 20 * ADimension . Value )
            sType := 'dxa'
            // most values in docx must be in twips

    Result := Format ( ' %s="%d" %s="%s" ' , [ AValueTag , iValue , ATypeTag , sType ] )

{ TFileInformation }

Constructor TFileInformation . Create:
    FStream := nil

    XML := nil
    Path := ''
    FileType := ''
    ContentType := ''
    Index := - 1
    MentionedIn := [ ]

Destructor TFileInformation . Destroy:
    If Assigned ( XML ) Then:
        XML . Free

    Inherited Destroy

Function TFileInformation . ID : String:
    Result := 'rId' + IntToStr ( Index )

Function TFileInformation . Filename : String:
    var
        i : Integer
    i := RPos ( '/' , Path )

    If i > 0 Then:
        Result := Copy ( Path , i + 1 , Length ( Path ) - i )
    else:
        Result := Path

Function TFileInformation . GetStream : TStream:
    If Not Assigned ( FStream ) Then:
        If Assigned ( XML ) Then:
            FStream := TMemoryStream . Create
            XML . SaveToStream ( FStream )
            FStream . Position := 0
        (*  { TODO : How are we going to handle images? }
    Else If Assigned(Image) Then
    Begin

    end;
  *)

    Result := FStream

Procedure TFileInformation . FreeStream:
    If Assigned ( FStream ) Then:
        FStream . Free
        FStream := nil

{ TFileList }

Function TFileList . GetFile ( AIndex : Integer ) : TFileInformation:
    Result := TFileInformation ( FList [ AIndex ] )

Constructor TFileList . Create:
    FList := TList . Create

Destructor TFileList . Destroy:
    While ( FList . Count > 0 ) Do:
        TFileInformation ( FList . Last ) . Free
        FList . Delete ( FList . Count - 1 )

    Inherited Destroy

Function TFileList . AddXMLFile ( AContentType : String ; APath : String ; AFileType : String ; AMentionedIn : TFileTypes ) : TFileInformation:
    Result := TFileInformation . Create
    Result . ContentType := AContentType
    Result . FileType := AFileType
    Result . Path := APath
    Result . MentionedIn := AMentionedIn
    Result . XML := TIndentedStringList . Create

    Result . Index := FList . Count
    FList . Add ( Result )

Function TFileList . Count : Integer:
    Result := FList . Count

{ TIndentedStringList }

Constructor TIndentedStringList . Create:
    inherited Create
    FIndent := ''
    FIndentSteps := ' '

Function TIndentedStringList . Add ( indBefore : TIndentOption ; S : String ; indAfter : TIndentOption ) : Integer:
    If indBefore = indInc Then:
        IncIndent
    else if indAfter = indDec Then:
        DecIndent

    Result := Inherited Add ( FIndent + S )

    If indAfter = indInc Then:
        IncIndent
    else if indBefore = indDec Then:
        DecIndent

Function TIndentedStringList . Add ( Const S : String ) : Integer:
    Result := Inherited Add ( FIndent + S )

Function TIndentedStringList . Add ( Const S : String ; indAfter : TIndentOption ) : Integer:
    Result := Add ( indNone , S , indAfter )

Procedure TIndentedStringList . DecIndent:
    FIndent := Copy ( FIndent , 1 , Length ( FIndent ) - Length ( FIndentSteps ) )

Procedure TIndentedStringList . IncIndent:
    FIndent := FIndent + FIndentSteps

{ TvDOCXVectorialWriter }

Constructor TvDOCXVectorialWriter . Create:
    Inherited Create

    FFiles := TFileList . Create
    // Format seetings to convert a string to a float
    FPointSeparator := DefaultFormatSettings
    FPointSeparator . DecimalSeparator := '.'
    FPointSeparator . ThousandSeparator := '#'
    // disable the thousand separator

Destructor TvDOCXVectorialWriter . Destroy:
    // Free's all the XML IndentedStringLists automagically
    FFiles . Free
    FFiles := nil

    Inherited Destroy

Function TvDOCXVectorialWriter . PrepareContentTypes : String:
    var
        i : Integer
    Result := XML_HEADER + LineEnding + '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">' + LineEnding + ' <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>' + LineEnding + ' <Default Extension="xml" ContentType="application/xml"/>' + LineEnding

    For i := 0 To FFiles . Count - 1 Do:
        If ftContentTypes In FFiles [ i ] . MentionedIn Then:
            Result := Result + ' <Override PartName="/' + FFiles [ i ] . Path + '" ContentType="' + FFiles [ i ] . ContentType + '"/>' + LineEnding

    Result := Result + '</Types>'

Function TvDOCXVectorialWriter . PrepareRelationships : String:
    var
        i : Integer
    Result := XML_HEADER + LineEnding + '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' + LineEnding

    For i := 0 To FFiles . Count - 1 Do:
        If ftRelationships In FFiles [ i ] . MentionedIn Then:
            Result := Result + ' <Relationship Id="' + FFiles [ i ] . ID + '" Type="' + FFiles [ i ] . FileType + '" Target="/' + FFiles [ i ] . Path + '"/>' + LineEnding

    Result := Result + '</Relationships>'

Function TvDOCXVectorialWriter . PrepareDocRelationships : String:
    var
        i : Integer
    Result := XML_HEADER + LineEnding + '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' + LineEnding

    For i := 0 To FFiles . Count - 1 Do:
        If ftDocRelationships In FFiles [ i ] . MentionedIn Then:
            Result := Result + ' <Relationship Id="' + FFiles [ i ] . ID + '" Type="' + FFiles [ i ] . FileType + '" Target="' + FFiles [ i ] . Filename + '"/>' + LineEnding

    Result := Result + '</Relationships>'

Procedure TvDOCXVectorialWriter . PrepareDocument:
    var
        // Generally this is document.xml, may also be header.xml or footer.xml though..
        oDocXML : TIndentedStringList
        iPage : Integer

    Procedure ProcessRichText ( ARichText : TvRichText ); Forward;
    Procedure AddTextRun ( sText : String ; AStyle : TvStyle ):
        var
            iLen , iStart , i : Integer
            sTemp : String
        // Don't both writing null Text Runs..
        If sText <> '' Then:
            i := 1
            iStart := 1
            iLen := Length ( sText )

            // Place all text between Tabs and CRs into individual Text Runs,
            // and render the Tabs and CRs appropriately
            While i <= iLen Do:
                If ( sText [ i ] In [ #10 , #09 , #13 ] ) Or ( i = iLen ) Then:
                    // Add the text before this point into a single Text Run
                    If i >= iStart Then:
                        // If end of line AND end of line isn't a special char, then
                        // inc(i) to ensure the math in the Copy works :-)
                        If ( i = iLen ) And Not ( sText [ i ] In [ #10 , #09 , #13 ] ) Then:
                            Inc ( i )

                        sTemp := Copy ( sText , iStart , i - iStart )

                        oDocXML . Add ( indInc , '<w:r>' )

                        If Assigned ( AStyle ) Then:
                            oDocXML . Add ( indInc , '<w:rPr>' )
                            oDocXML . Add ( ' <w:rStyle w:val="' + StyleNameToStyleID ( AStyle ) + '"/>' )
                            oDocXML . Add ( indDec , '</w:rPr>' )

                        oDocXML . Add ( ' <w:t>' + EscapeHTML ( sTemp ) + '</w:t>' )
                        oDocXML . Add ( indDec , '</w:r>' )

                    // Deal with the Tabs, LF and CRs appropriately
                    If sText [ i ] = #09 Then:
                        oDocXML . Add ( ' <w:r><w:tab/></w:r>' )
                    else if sText [ i ] In [ #10 , #11 , #13 ] Then:
                        oDocXML . Add ( ' <w:r><w:br/></w:r>' )

                        // Now deal with CRLF by skipping over any trailing LF
                        If ( i < iLen ) And ( sText [ i ] = #13 ) Then:
                            If sText [ i + 1 ] = #10 Then:
                                Inc ( i )

                    iStart := i + 1

                Inc ( i )

    Procedure AddField ( AField : TvField ):
        var
            sInstruction : String
            sDefault : String
        sInstruction := ''
        sDefault := ''

        Case AField . Kind of:
            vfkNumPages:
                sInstruction := ' NUMPAGES \* ' + LU_NUMBERFORMATFORUMLA [ AField . NumberFormat ] + ' \* MERGEFORMAT '
                sDefault := IntToStr ( FData . GetPageCount )
            vfkPage:
                sInstruction := ' PAGE \* ' + LU_NUMBERFORMATFORUMLA [ AField . NumberFormat ] + ' \* MERGEFORMAT '
                sDefault := IntToStr ( iPage + 1 )
            vfkAuthor:
                sInstruction := ' AUTHOR \* Caps \* MERGEFORMAT '
                sDefault := 'FPVECTORIAL'
            vfkDateCreated:
                sInstruction := ' CREATEDATE \@ "' + AField . DateFormat + '" \* MERGEFORMAT '
                sDefault := DateToStr ( Now )
            vfkDate:
                sInstruction := ' DATE \@ "' + AField . DateFormat + '" \* MERGEFORMAT '
                sDefault := DateToStr ( Now )

        If sInstruction <> '' Then:
            If Assigned ( AField . Style ) Then:
                oDocXML . Add ( indInc , '<w:rPr>' )
                oDocXML . Add ( ' <w:rStyle w:val="' + StyleNameToStyleID ( AField . Style ) + '"/>' )
                oDocXML . Add ( indDec , '</w:rPr>' )

            // Start the Formula
            oDocXML . Add ( '<w:r><w:fldChar w:fldCharType="begin"/></w:r>' )

            // Add the Instruction
            oDocXML . Add ( '<w:r><w:instrText xml:space="preserve">' + sInstruction + '</w:instrText></w:r>' )

            // SEPARATE the Field (above) from the result (below)
            oDocXML . Add ( '<w:r><w:fldChar w:fldCharType="separate"/></w:r>' )

            // Add the default text
            oDocXML . Add ( '<w:r><w:t>' + sDefault + '</w:t></w:r>' )

            // End the Forumla
            oDocXML . Add ( '<w:r><w:fldChar w:fldCharType="end"/></w:r>' )

    Procedure ProcessParagraph ( AParagraph : TvParagraph ; AListLevel : integer = - 1 ; ANumID : Integer = - 1 ):
        var
            i : Integer
            oEntity : TvEntity
            sTemp : String
        oDocXML . Add ( indInc , '<w:p>' )

        // Add the Paragraph Properties
        oDocXML . Add ( indInc , '<w:pPr>' , indInc )

        If Assigned ( AParagraph . Style ) Then:
            oDocXML . Add ( Format ( '<w:pStyle w:val="%s"/>' , [ StyleNameToStyleID ( AParagraph . Style ) ] ) )

        If ( AListLevel <> - 1 ) Then:
            oDocXML . Add ( '<w:numPr>' )
            oDocXML . Add ( indInc , Format ( '<w:ilvl w:val="%d"/>' , [ AListLevel ] ) )
            oDocXML . Add ( indDec , Format ( '<w:numId w:val="%d"/>' , [ ANumID ] ) )
            oDocXML . Add ( '</w:numPr>' )

        oDocXML . Add ( indDec , '</w:pPr>' , indDec )

        For i := 0 To AParagraph . GetEntitiesCount - 1 Do:
            oEntity := AParagraph . GetEntity ( i )

            // Adding the TvText like this means each line in the StringList
            // will result in a <BR/> adding to the XML
            If oEntity Is TvText Then:
                sTemp := TvText ( oEntity ) . Value . Text

                AddTextRun ( sTemp , TvText ( oEntity ) . Style )
            else if oEntity is TvField Then:
                AddField ( TvField ( oEntity ) )
            else:
                { TODO : What other entities in TvParagraph do I need to process }
                Raise Exception . Create ( 'Unsupported Entity: ' + oEntity . ClassName )

        oDocXML . Add ( indDec , '</w:p>' )

    Procedure ProcessList ( AList : TvList ):
        var
            i : Integer
            oEntity : TvEntity
        For i := 0 To AList . GetEntitiesCount - 1 Do:
            oEntity := AList . GetEntity ( i )

            If oEntity Is TvParagraph Then:
                If Not Assigned ( TvParagraph ( oEntity ) . Style ) Then:
                    TvParagraph ( oEntity ) . Style := AList . Style

                ProcessParagraph ( TvParagraph ( oEntity ) , AList . GetLevel ( ) , FData . FindListStyleIndex ( AList . ListStyle ) + 1 )
            else if oEntity Is TvList Then:
                ProcessList ( TvList ( oEntity ) )
            else:
                Raise Exception . Create ( 'Unsupported entity ' + oEntity . ClassName )

    Procedure ProcessHeaderFooter ( AElement : TvRichText ; ATag : String ):
        var
            oTemp : TIndentedStringList
            oFile : TFileInformation
        // If Header or Footer contains no elements, don't add them...
        If AElement . GetEntitiesCount > 0 Then:
            // Create additional XML files for each Header and Footer
            If ATag = TAG_HEADER Then:
                oFile := FFiles . AddXMLFile ( OOXML_CONTENTTYPE_HEADER , Format ( OOXML_PATH_HEADER , [ FFiles . Count ] ) , OOXML_TYPE_HEADER , [ ftContentTypes , ftDocRelationships ] )
            else:
                oFile := FFiles . AddXMLFile ( OOXML_CONTENTTYPE_FOOTER , Format ( OOXML_PATH_FOOTER , [ FFiles . Count ] ) , OOXML_TYPE_FOOTER , [ ftContentTypes , ftDocRelationships ] )

            // For the next few steps, all the ProcessXXX routines will be working on the header or footer...
            oTemp := oDocXML
            oDocXML := oFile . XML

            oDocXML . Add ( XML_HEADER )
            oDocXML . Add ( Format ( '<w:%s %s>' , [ ATag , OOXML_DOCUMENT_NAMESPACE + 'xml:space="preserve"' ] ) )

            ProcessRichText ( AElement )

            // Close the new xml file...
            oDocXML . Add ( Format ( '</w:%s>' , [ ATag ] ) )

            // ProcessXXX routines will now resume working on document.xml
            oDocXML := oTemp

            { TODO : FPVectorial currently doesn't support Odd or Even Page Header/Footers }
            // Add the reference to the newly created Header or Footer into the main document
            If ATag = TAG_HEADER Then:
                oDocXML . Add ( '<w:headerReference w:type="default" r:id="' + oFile . ID + '"/>' )
            else:
                oDocXML . Add ( '<w:footerReference w:type="default" r:id="' + oFile . ID + '"/>' )

    Procedure FinalisePage ( APageSequence : TvTextPageSequence ; ALastPage : Boolean ):
        var
            dWidth , dHeight : Double
            sTemp : String
        // For the final pagesequence only w:sectPr shouldn't be wrapped inside w:p or w:pPr
        If Not ALastPage Then:
            oDocXML . Add ( indInc , '<w:p>' )
            oDocXML . Add ( indInc , '<w:pPr>' )

        oDocXML . Add ( indInc , '<w:sectPr>' , indInc )

        ProcessHeaderFooter ( APageSequence . Header , TAG_HEADER )
        ProcessHeaderFooter ( APageSequence . Footer , TAG_FOOTER )

        // Define the Page Layout
        dWidth := APageSequence . Width
        If dWidth = 0 Then:
            dWidth := FData . Width
        If dWidth = 0 Then:
            dWidth := 210
        // Default A4

        dHeight := APageSequence . Height
        If dHeight = 0 Then:
            dHeight := FData . Height
        If dHeight = 0 Then:
            dHeight := 297
        // Default A4

        If ( ( dWidth <> 0 ) And ( dHeight <> 0 ) ) Then:
            sTemp := Format ( '<w:pgSz w:w="%s" w:h="%s"' , [ mmToTwipsS ( dWidth ) , mmToTwipsS ( dHeight ) ] )

            If dWidth < dHeight Then:
                sTemp := sTemp + '/>'
            else:
                sTemp := sTemp + ' w:orient="landscape"/>'

            oDocXML . Add ( sTemp )

        { TODO : Ensure these other properties can be set }
        //<w:cols w:space="708"/>
        //<w:docGrid w:linePitch="360"/>

        // page margins
        sTemp := Format ( '<w:pgMar w:top="%s" w:right="%s" w:bottom="%s" w:left="%s" w:header="708" w:footer="708" w:gutter="0"/>' , [ mmToTwipsS ( APageSequence . MarginTop ) , mmToTwipsS ( APageSequence . MarginRight ) , mmToTwipsS ( APageSequence . MarginBottom ) , mmToTwipsS ( APageSequence . MarginLeft ) ] )
        oDocXML . Add ( STemp )

        oDocXML . Add ( indDec , '</w:sectPr>' , indDec )

        If Not ALastPage Then:
            oDocXML . Add ( indDec , '</w:pPr>' )
            oDocXML . Add ( indDec , '</w:p>' )

    Procedure AddTableBorderProperty ( ATag : String ; ABorder : TvTableBorder ):
        var
            sAttrib : String
        If ABorder . LineType <> tbtDefault Then:
            sAttrib := ''

            If ABorder . LineType <> tbtNone Then:
                sAttrib := sAttrib + 'w:val="' + LU_BORDERTYPE [ ABorder . LineType ] + '" '

            sAttrib := sAttrib + 'w:space="' + mmToPointS ( ABorder . Spacing ) + '" '

            If ABorder . Width <> 0 Then:
                // Eights of a Point??  Really, they're just making this up...
                sAttrib := sAttrib + 'w:sz="' + mmToPointS ( Min ( 96 , Max ( 2 , 8 * ABorder . Width ) ) ) + '" '
            else:
                // 4 is the minimum
                sAttrib := sAttrib + 'w:sz="4" '

            If ABorder . Color <> FPColor ( 0 , 0 , 0 , 0 ) Then:
                sAttrib := sAttrib + 'w:color="' + FPColorToRGBHexString ( ABorder . Color ) + '" '
            else:
                sAttrib := sAttrib + 'w:color="auto" '

            oDocXML . Add ( Format ( '<%s %s/>' , [ ATag , Trim ( sAttrib ) ] ) )

    Procedure ProcessTable ( ATable : TvTable ):
        var
            i , j , k : Integer
            oRow : TvTableRow
            oCell : TvTableCell
            //sTemp : String;
        oDocXML . Add ( indInc , '<w:tbl>' )

        // Add the table properties
        oDocXML . Add ( indInc , '<w:tblPr>' , indInc )

        If ATable . PreferredWidth . Value <> 0 Then:
            oDocXML . Add ( Format ( '<w:tblW %s />' , [ DimAttribs ( ATable . PreferredWidth ) ] ) )

        oDocXML . Add ( indNone , '<w:tblBorders>' , indInc )

        AddTableBorderProperty ( 'w:left' , ATable . Borders . Left )
        AddTableBorderProperty ( 'w:right' , ATable . Borders . Right )
        AddTableBorderProperty ( 'w:top' , ATable . Borders . Top )
        AddTableBorderProperty ( 'w:bottom' , ATable . Borders . Bottom )
        AddTableBorderProperty ( 'w:insideH' , ATable . Borders . InsideHoriz )
        AddTableBorderProperty ( 'w:insideV' , ATable . Borders . InsideVert )

        oDocXML . Add ( indNone , '</w:tblBorders>' , indDec )

        If Assigned ( ATable . Style ) Then:
            oDocXML . Add ( '<w:tblStyle w:val="' + StyleNameToStyleID ( ATable . Style ) + '" />' )

        If ATable . SpacingBetweenCells <> 0 Then:
            oDocXML . Add ( '<w:tblCellSpacing w:w="' + mmToTwipsS ( ATable . SpacingBetweenCells ) + '" w:type="dxa" />' )

        If ATable . BackgroundColor <> FPColor ( 0 , 0 , 0 , 0 ) Then:
            oDocXML . Add ( Format ( '<w:shd w:val="clear" w:color="auto" w:fill="%s"/>' , [ FPColorToRGBHexString ( ATable . BackgroundColor ) ] ) )

        oDocXML . Add ( indDec , '</w:tblPr>' , indDec )

        // Define the grid.  Grid is used to determine cell widths
        // and boundaries
        oDocXML . Add ( indInc , '<w:tblGrid>' , indInc )

        // Percent cannot be set here, only absolutes
        If ATable . ColWidthsUnits = dimMillimeter Then:
            For k := Low ( ATable . ColWidths ) To High ( ATable . ColWidths ) Do:
                oDocXML . Add ( Format ( '<w:gridCol w:w="%s" />' , [ mmToTwipsS ( ATable . ColWidths [ k ] ) ] ) )
        else if ATable . ColWidthsUnits = dimPoint Then:
            For k := Low ( ATable . ColWidths ) To High ( ATable . ColWidths ) Do:
                oDocXML . Add ( Format ( '<w:gridCol w:w="%s" />' , [ IntToStr ( Round ( 20 * ATable . ColWidths [ k ] ) ) ] ) )

        oDocXML . Add ( indDec , '</w:tblGrid>' , indDec )

        For i := 0 To ATable . GetRowCount - 1 Do:
            oRow := ATable . GetRow ( i )
            oDocXML . Add ( indInc , '<w:tr>' )

            // Add the Row Properties
            oDocXML . Add ( indInc , '<w:trPr>' , indInc )

            If oRow . Header Then:
                oDocXML . Add ( '<w:tblHeader />' )

            If Not oRow . AllowSplitAcrossPage Then:
                oDocXML . Add ( '<w:cantSplit />' )

            If oRow . CellSpacing <> 0 Then:
                oDocXML . Add ( '<w:tblCellSpacing w:w="' + mmToTwipsS ( oRow . CellSpacing ) + '" w:type="dxa" />' )

            { TODO : w:hRule="exact", "auto" }
            If oRow . Height <> 0 Then:
                oDocXML . Add ( '<w:trHeight w:val="' + mmToTwipsS ( oRow . Height ) + '" w:hRule="atLeast"/>' )

            // Row Background Colour can't be applied here, have to apply to each cell in turn...

            oDocXML . Add ( indDec , '</w:trPr>' , indDec )

            For j := 0 To oRow . GetCellCount - 1 Do:
                oCell := oRow . GetCell ( j )

                oDocXML . Add ( indInc , '<w:tc>' )

                // Add the Cell Properties
                oDocXML . Add ( indInc , '<w:tcPr>' , indInc )

                oDocXML . Add ( indNone , '<w:tcBorders>' , indInc )

                AddTableBorderProperty ( 'w:left' , oCell . Borders . Left )
                AddTableBorderProperty ( 'w:right' , oCell . Borders . Right )
                AddTableBorderProperty ( 'w:top' , oCell . Borders . Top )
                AddTableBorderProperty ( 'w:bottom' , oCell . Borders . Bottom )

                oDocXML . Add ( indNone , '</w:tcBorders>' , indDec )

                // Row background color can't be applied at the row level, so we'll
                // apply it to each cell in turn (only if the cell doesn't have it's
                // own value assigned)
                If oCell . BackgroundColor <> FPColor ( 0 , 0 , 0 , 0 ) Then:
                    oDocXML . Add ( Format ( '<w:shd w:val="clear" w:color="auto" w:fill="%s"/>' , [ FPColorToRGBHexString ( oCell . BackgroundColor ) ] ) )
                else if oRow . BackgroundColor <> FPColor ( 0 , 0 , 0 , 0 ) Then:
                    oDocXML . Add ( Format ( '<w:shd w:val="clear" w:color="auto" w:fill="%s"/>' , [ FPColorToRGBHexString ( oRow . BackgroundColor ) ] ) )

                // Either use Cell Preferred Width, or ColWidths if defined as %
                If oCell . PreferredWidth . Value <> 0 Then:
                    oDocXML . Add ( Format ( '<w:tcW %s />' , [ DimAttribs ( oCell . PreferredWidth ) ] ) )
                else if ( j <= High ( ATable . ColWidths ) ) Then:
                    oDocXML . Add ( Format ( '<w:tcW %s />' , [ DimAttribs ( Dimension ( ATable . ColWidths [ j ] , ATable . ColWidthsUnits ) ) ] ) )

                If ATable . ColWidthsUnits <> dimPercent Then:
                    oDocXML . Add ( '<w:gridSpan w:val="' + IntToStr ( oCell . SpannedCols ) + '" />' )

                oDocXML . Add ( '<w:vAlign w:val="' + LU_V_ALIGN [ oCell . VerticalAlignment ] + '" />' )

                // cell padding
                oDocXML . Add ( '<w:tcMar>' , indInc )
                oDocXML . Add ( Format ( '<w:top w:w="%s" w:type="dxa"/>' , [ mmToTwipsS ( oCell . SpacingTop ) ] ) )
                oDocXML . Add ( Format ( '<w:start w:w="%s" w:type="dxa"/>' , [ mmToTwipsS ( oCell . SpacingLeft ) ] ) )
                oDocXML . Add ( Format ( '<w:bottom w:w="%s" w:type="dxa"/>' , [ mmToTwipsS ( oCell . SpacingBottom ) ] ) )
                oDocXML . Add ( Format ( '<w:end w:w="%s" w:type="dxa"/>' , [ mmToTwipsS ( oCell . SpacingRight ) ] ) )
                oDocXML . Add ( '</w:tcMar>' , indDec )

                oDocXML . Add ( indDec , '</w:tcPr>' , indDec )

                ProcessRichText ( oCell )

                oDocXML . Add ( indDec , '</w:tc>' )

            oDocXML . Add ( indDec , '</w:tr>' )

        oDocXML . Add ( indDec , '</w:tbl>' )

    (*
  Procedure ProcessImage(AImage : TvImage);
  begin

  end;
*)
    Procedure ProcessRichText ( ARichText : TvRichText ):
        var
            i : Integer
            oEntity : TvEntity
        For i := 0 To ARichText . GetEntitiesCount - 1 Do:
            oEntity := ARichText . GetEntity ( i )

            If oEntity Is TvParagraph Then:
                ProcessParagraph ( TvParagraph ( oEntity ) )
            else if oEntity Is TvList Then:
                ProcessList ( TvList ( oEntity ) )
            else if oEntity Is TvTable Then:
                ProcessTable ( TvTable ( oEntity ) )
            else if oEntity Is TvRichText Then:
                ProcessRichText ( TvRichText ( oEntity ) )
            (*
      Else If oEntity Is TvImage Then
        ProcessImage(TvImage(oEntity))
*)
            else:
                Raise Exception . Create ( 'Unsupported entity ' + oEntity . ClassName )

    var
        oPage : TvPage
        oPageSequence : TvTextPageSequence
        oFile : TFileInformation
    oFile := FFiles . AddXMLFile ( OOXML_CONTENTTYPE_DOCUMENT , OOXML_PATH_DOCUMENT , OOXML_TYPE_DOCUMENT , [ ftContentTypes , ftRelationships ] )
    oDocXML := oFile . XML

    oDocXML . Clear
    oDocXML . Add ( XML_HEADER )
    oDocXML . Add ( Format ( '<w:document %s>' , [ OOXML_DOCUMENT_NAMESPACE + 'xml:space="preserve"' ] ) )

    oDocXML . Add ( indInc , '<w:body>' )

    For iPage := 0 To FData . GetPageCount - 1 Do:
        oPage := FData . GetPageAsText ( iPage )

        If oPage Is TvTextPageSequence Then:
            oPageSequence := TvTextPageSequence ( oPage )

            ProcessRichText ( oPageSequence . MainText )

            // Add any dimensions, headers, footers etc
            FinalisePage ( oPageSequence , iPage = FData . GetPageCount - 1 )

    oDocXML . Add ( indDec , '</w:body>' )
    oDocXML . Add ( '</w:document>' )

Function TvDOCXVectorialWriter . StyleNameToStyleID ( AStyle : TvStyle ) : String:
    If Trim ( AStyle . Name ) <> '' Then:
        Result := StringReplace ( AStyle . Name , ' ' , '' , [ rfReplaceAll , rfIgnoreCase ] )
    else:
        Result := Format ( 'StyleID%d' , [ FData . FindStyleIndex ( AStyle ) ] )
        AStyle . Name := Result
        // Saves having to do the FindIndex later...

Function TvDOCXVectorialWriter . FloatToDOCXStr ( x : Double ) : String:
    Result := FloatToStr ( x , FPointSeparator )

Procedure TvDOCXVectorialWriter . PrepareTextRunStyle ( ADoc : TIndentedStringList ; AStyle : TvStyle ):
    ADoc . Add ( indInc , '<w:rPr>' , indInc )

    If ( spbfFontName In AStyle . SetElements ) And ( AStyle . Font . Name <> '' ) Then:
        ADoc . Add ( '<w:rFonts w:ascii="' + AStyle . Font . Name + '" w:hAnsi="' + AStyle . Font . Name + '"/>' )

    If spbfFontSize In AStyle . SetElements Then:
        { TODO : Where does the magic Font.Size*2 come from?  Confirm... }
        ADoc . Add ( '<w:sz w:val="' + FloatToDOCXStr ( 2 * AStyle . Font . Size ) + '"/>' )

    If spbfFontBold In AStyle . SetElements Then:
        ADoc . Add ( '<w:b w:val="' + LU_ON_OFF [ AStyle . Font . Bold ] + '"/>' )

    If spbfFontItalic In AStyle . SetElements Then:
        ADoc . Add ( '<w:i w:val="' + LU_ON_OFF [ AStyle . Font . Italic ] + '"/>' )

    If spbfFontUnderline In AStyle . SetElements Then:
        ADoc . Add ( '<w:u w:val="' + LU_ON_OFF [ AStyle . Font . Underline ] + '"/>' )

    If spbfFontStrikeThrough In AStyle . SetElements Then:
        ADoc . Add ( '<w:strike w:val="' + LU_ON_OFF [ AStyle . Font . StrikeThrough ] + '"/>' )

    If CompareColors ( AStyle . Font . Color , FPColor ( 0 , 0 , 0 , 0 ) ) <> 0 Then:
        ADoc . Add ( '<w:color w:val="' + FPColorToRGBHexString ( AStyle . Font . Color ) + '"/>' )

    // Can Word handled re-oriented text?  I hope not...
    If AStyle . Font . Orientation <> 0 Then:

    ADoc . DecIndent

    // Don't bother adding an empty tag..
    If ADoc [ ADoc . Count - 1 ] <> '<w:rPr>' Then:
        ADoc . Add ( indDec , '</w:rPr>' )
    else:
        ADoc . Delete ( ADoc . Count - 1 )
        ADoc . DecIndent

Procedure TvDOCXVectorialWriter . PrepareStyles:
    var
        sType , sTemp : String
        i : Integer
        oXML : TIndentedStringList
        oStyle : TvStyle
        oFile : TFileInformation

    // Only add this file if there are any styles defined...
    If FData . GetStyleCount > 0 Then:
        oFile := FFiles . AddXMLFile ( OOXML_CONTENTTYPE_STYLES , OOXML_PATH_STYLES , OOXML_TYPE_STYLES , [ ftContentTypes , ftDocRelationships ] )
        oXML := oFile . XML

        oXML . Clear
        oXML . Add ( XML_HEADER )
        oXML . Add ( Format ( '<w:styles %s>' , [ OOXML_DOCUMENT_NAMESPACE ] ) )

        For i := 0 To FData . GetStyleCount - 1 Do:
            oStyle := FData . GetStyle ( i )

            If oStyle . GetKind In [ vskTextBody , vskHeading ] Then:
                sType := 'paragraph'
            else if oStyle . GetKind In [ vskTextSpan ] Then:
                sType := 'character'
            else:
                { TODO : handle the other StyleKinds }
                Raise Exception . Create ( 'Unsupported StyleKind in ' + oStyle . Name )

            oXML . Add ( indInc , '<w:style w:type="' + sType + '" w:styleId="' + StyleNameToStyleID ( oStyle ) + '">' )

            // Add the name and inheritance values
            oXML . Add ( ' <w:name w:val="' + oStyle . Name + '"/>' )

            If Assigned ( oStyle . Parent ) Then:
                oXML . Add ( ' <w:basedOn w:val="' + StyleNameToStyleID ( oStyle . Parent ) + '"/> ' )

            { TODO : <w:qFormat/> doesn't always need to be set, but I don't yet understand the rules...  }
            oXML . Add ( ' <w:qFormat/> ' )
            // Latent Style Primary Style Setting.

            { TODO : Specification states you CANNOT redeclare a identical property
               declared in a parent. At the moment code is relying on Styles
               correctly defined up through hierarchy }
            If sType = 'paragraph' Then:
                // Add the Paragraph Properties
                oXML . Add ( indInc , '<w:pPr>' , indInc )

                // Define Before and After spacing
                If ( sseMarginTop In oStyle . SetElements ) Or ( sseMarginBottom In oStyle . SetElements ) Then:
                    sTemp := ''

                    If sseMarginTop In oStyle . SetElements Then:
                        sTemp := sTemp + ' w:before="' + mmToTwipsS ( oStyle . MarginTop ) + '"'

                    If sseMarginBottom In oStyle . SetElements Then:
                        sTemp := sTemp + ' w:after="' + mmToTwipsS ( oStyle . MarginBottom ) + '"'

                    oXML . Add ( Format ( '<w:spacing %s/>' , [ sTemp ] ) )

                If ( sseMarginLeft In oStyle . SetElements ) Or ( sseMarginRight In oStyle . SetElements ) Then:
                    sTemp := ''

                    If sseMarginLeft In oStyle . SetElements Then:
                        sTemp := sTemp + ' w:left="' + mmToTwipsS ( oStyle . MarginLeft ) + '"'

                    If sseMarginRight In oStyle . SetElements Then:
                        sTemp := sTemp + ' w:right="' + mmToTwipsS ( oStyle . MarginRight ) + '"'

                    oXML . Add ( Format ( '<w:ind %s/>' , [ sTemp ] ) )

                // Alignment
                If spbfAlignment In oStyle . SetElements Then:
                    oXML . Add ( '<w:jc w:val="' + LU_ALIGN [ oStyle . Alignment ] + '"/>' )

                // Suppress Spacing between identical paragraphs...
                If oStyle . SuppressSpacingBetweenSameParagraphs Then:
                    oXML . Add ( '<w:contextualSpacing/>' )

                oXML . DecIndent

                If oXML [ oXML . Count - 1 ] <> '<w:pPr>' Then:
                    oXML . Add ( indDec , '</w:pPr>' )
                else:
                    oXML . Delete ( oXML . Count - 1 )
                    oXML . DecIndent

            // Now add the actual formatting (rPr = Run Properties).
            PrepareTextRunStyle ( oXML , oStyle )

            oXML . Add ( indDec , '</w:style> ' )

        oXML . Add ( '</w:styles>' )

Procedure TvDOCXVectorialWriter . PrepareNumbering:
    var
        oXML : TIndentedStringList
        oStyle : TvListStyle
        oFile : TFileInformation
        i : Integer
        j : Integer
        oListLevelStyle : TvListLevelStyle
        sTotalLeader : String
        sCurrentLeader : String
        slvlText : String
    // Only add this file if there are any List styles defined...
    If FData . GetListStyleCount > 0 Then:
        oFile := FFiles . AddXMLFile ( OOXML_CONTENTTYPE_NUMBERING , OOXML_PATH_NUMBERING , OOXML_TYPE_NUMBERING , [ ftContentTypes , ftDocRelationships ] )
        oXML := oFile . XML

        oXML . Clear
        oXML . Add ( XML_HEADER )
        oXML . Add ( Format ( '<w:numbering %s>' , [ OOXML_DOCUMENT_NAMESPACE ] ) )

        For i := 0 To FData . GetListStyleCount - 1 Do:
            oStyle := FData . GetListStyle ( i )

            // abstractNumID allows us to group different list styles together.
            // The way fpvectorial uses it, there will be a one to one relationship
            // between abstractNumID and numID.
            //   abstractNumId is 0 based
            //   numID is 1 based.   Go figure...
            oXML . Add ( indInc , Format ( '<w:abstractNum w:abstractNumId="%d">' , [ i ] ) , indInc )

            sTotalLeader := ''

            For j := 0 To oStyle . GetListLevelStyleCount - 1 Do:
                oListLevelStyle := oStyle . GetListLevelStyle ( j )

                oXML . Add ( Format ( '<w:lvl w:ilvl="%d">' , [ oListLevelStyle . Level ] ) , indInc )

                with oListLevelStyle do:
                    sCurrentLeader := Format ( '%s%s%d%s' , [ Prefix , '%' , Level + 1 , Suffix ] )

                sTotalLeader := sTotalLeader + sCurrentLeader

                If oListLevelStyle . Kind = vlskBullet Then:
                    slvlText := oListLevelStyle . Bullet
                else if oListLevelStyle . DisplayLevels Then:
                    slvlText := sTotalLeader
                else:
                    slvlText := sCurrentLeader

                If oListLevelStyle . Kind = vlskBullet Then:
                    oXML . Add ( '<w:numFmt w:val="bullet"/>' )
                else:
                    // Numbered Lists
                    oXML . Add ( Format ( '<w:start w:val="%d"/>' , [ oListLevelStyle . Start ] ) )

                    oXML . Add ( '<w:numFmt w:val="' + LU_NUMBERFORMAT [ oListLevelStyle . NumberFormat ] + '"/>' )

                oXML . Add ( '<w:lvlText w:val="' + slvlText + '"/>' )
                oXML . Add ( '<w:lvlJc w:val="' + LU_ALIGN [ oListLevelStyle . Alignment ] + '"/>' )

                oXML . Add ( '<w:pPr>' )
                oXML . Add ( Format ( ' <w:ind w:left="%s" w:hanging="%s"/>' , [ mmToTwipsS ( oListLevelStyle . MarginLeft ) , mmToTwipsS ( oListLevelStyle . HangingIndent ) ] ) )
                oXML . Add ( '</w:pPr>' )

                oXML . Add ( '<w:rPr>' )
                oXML . Add ( Format ( ' <w:rFonts w:ascii="%s" w:hAnsi="%s"/>' , [ oListLevelStyle . LeaderFontName , oListLevelStyle . LeaderFontName ] ) )
                oXML . Add ( '</w:rPr>' )

                oXML . Add ( '</w:lvl>' , indDec )

            oXML . Add ( indDec , '</w:abstractNum>' , indDec )

        For i := 0 To FData . GetListStyleCount - 1 Do:
            oXML . Add ( indInc , Format ( '<w:num w:numId="%d">' , [ i + 1 ] ) )
            oXML . Add ( Format ( ' <w:abstractNumId w:val="%d"/>' , [ i ] ) )
            oXML . Add ( indDec , '</w:num>' )

        oXML . Add ( '</w:numbering>' )

Procedure TvDOCXVectorialWriter . WriteToFile ( AFileName : String ; AData : TvVectorialDocument ):
    var
        oStream : TFileStream
    If ExtractFileExt ( AFilename ) = '' Then:
        AFilename := AFilename + STR_DOCX_EXTENSION

    oStream := TFileStream . Create ( AFileName , fmCreate )
    try:
        WriteToStream ( oStream , AData )
    finally:
        FreeAndNil ( oStream )

Procedure TvDOCXVectorialWriter . WriteToStream ( AStream : TStream ; AData : TvVectorialDocument ):
    var
        oContentTypes , oRelsRels , oDocumentRels : TStringStream
        oZip : TZipper
        i : Integer
    FData := AData

    PrepareStyles
    PrepareDocument
    PrepareNumbering

    // These documents need building up with details of all included files,
    //   not worth the overhead of handling as StringLists
    oContentTypes := TStringStream . Create ( PrepareContentTypes )
    oRelsRels := TStringStream . Create ( PrepareRelationships )
    oDocumentRels := TStringStream . Create ( PrepareDocRelationships )

    oZip := TZipper . Create
    try:
        oZip . Entries . AddFileEntry ( oContentTypes , OOXML_PATH_TYPES )
        oZip . Entries . AddFileEntry ( oRelsRels , OOXML_PATH_RELS_RELS )
        oZip . Entries . AddFileEntry ( oDocumentRels , OOXML_PATH_DOCUMENT_RELS )

        For i := 0 To FFiles . Count - 1 Do:
            oZip . Entries . AddFileEntry ( FFiles [ i ] . Stream , FFiles [ i ] . Path )

        oZip . SaveToStream ( AStream )
    finally:
        oZip . Free

        For i := 0 To FFiles . Count - 1 Do:
            FFiles [ i ] . FreeStream

        oContentTypes . Free
        oRelsRels . Free
        oDocumentRels . Free

initialization
RegisterVectorialWriter ( TvDOCXVectorialWriter , vfDOCX )

end.
