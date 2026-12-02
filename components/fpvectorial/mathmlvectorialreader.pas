{
Reads a MathML Document

License: The same modified LGPL as the Free Pascal RTL
         See the file COPYING.modifiedLGPL for more details

AUTHORS: Felipe Monteiro de Carvalho
}
unit mathmlvectorialreader

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Laz2_XMLRead , Laz2_DOM , fpvectorial

type
    { TvMathMLVectorialReader }

    TvMathMLVectorialReader = class ( TvCustomVectorialReader ):
        private
        FPointSeparator , FCommaSeparator : TFormatSettings
        function StringToFloat ( AStr : string ) : Single
        public
        { General reading methods }
        constructor Create; override;
        Destructor Destroy; override;
        procedure AddNodeToFormula ( ANode : TDOMNode ; APage : TvVectorialPage ; var AFormula : TvFormula )
        procedure ReadFormulaFromNodeChildren ( ACurNode : TDOMNode ; APage : TvVectorialPage ; var AFormula : TvFormula )
        procedure ReadFromStream ( AStream : TStream ; AData : TvVectorialDocument ); override;
        procedure ReadFromXML ( Doc : TXMLDocument ; AData : TvVectorialDocument ); override;

implementation

{ TvMathMLVectorialReader }

function TvMathMLVectorialReader . StringToFloat ( AStr : string ) : Single:
    Result := StrToInt ( AStr )

constructor TvMathMLVectorialReader . Create:
    inherited Create

    FPointSeparator := DefaultFormatSettings
    FPointSeparator . DecimalSeparator := '.'
    FPointSeparator . ThousandSeparator := '#'
    // disable the thousand separator

destructor TvMathMLVectorialReader . Destroy:
    inherited Destroy

procedure TvMathMLVectorialReader . AddNodeToFormula ( ANode : TDOMNode ; APage : TvVectorialPage ; var AFormula : TvFormula ):
    var
        lNodeName , lNodeText , lSubNodeName : DOMString
        lFormula , lFormulaBottom : TvFormula
        lFormElem : TvFormulaElement
        lMFracRow : TDOMNode
        lSubNodeNameStr : DOMString
        lNodeTextLen : Integer
    lNodeName := ANode . NodeName
    lNodeText := GetTextContentsFromNode ( ANode )

    // mi - variables
    // Examples:
    // <mi>x</mi>
    if lNodeName = 'mi' then:
        AFormula . AddElementWithKindAndText ( fekVariable , lNodeText )
    // mn - numbers
    // Examples:
    // <mn>4</mn>
    else if lNodeName = 'mn' then:
        AFormula . AddElementWithKindAndText ( fekVariable , lNodeText )
    // <mo>=</mo>
    else if lNodeName = 'mo' then:
        lNodeTextLen := Length ( lNodeText )
        // equal
        if lNodeText = '=' then:
            AFormula . AddElementWithKind ( fekEqual )
        // minus
        else if ( lNodeText = '&#x2212;' ) or ( lNodeText = #$E2#$88#$92 ) or ( lNodeText = '-' ) then:
            AFormula . AddElementWithKind ( fekSubtraction )
        // &InvisibleTimes;
        else if ( lNodeText = '&#x2062;' ) or ( lNodeText = #$E2#$81#$A2 ) then:
            AFormula . AddElementWithKind ( fekMultiplication )
        // &PlusMinus;
        else if ( lNodeText = '&#x00B1;' ) or ( lNodeText = #$C2#$B1 ) or ( lNodeText = '±' ) then:
            AFormula . AddElementWithKind ( fekPlusMinus )
        //
        else:
            AFormula . AddElementWithKindAndText ( fekVariable , lNodeText )
    // Fraction
    // should contain two sets of: <mrow>...elements...</mrow>
    else if lNodeName = 'mfrac' then:
        // Top line
        lMFracRow := ANode . FirstChild
        lSubNodeName := lMFracRow . NodeName
        if lSubNodeName = 'mrow' then:
            lFormula := TvFormula . Create ( APage )
            ReadFormulaFromNodeChildren ( lMFracRow , APage , lFormula )
        else:
            raise Exception . Create ( Format ( '[TvMathMLVectorialReader.ReadFormulaFromNode] Error reading mfrac: expected mrow, got %s' , [ lSubNodeName ] ) )
        // Bottom line
        lMFracRow := lMFracRow . NextSibling
        lSubNodeName := lMFracRow . NodeName
        if lSubNodeName = 'mrow' then:
            lFormulaBottom := TvFormula . Create ( APage )
            ReadFormulaFromNodeChildren ( lMFracRow , APage , lFormulaBottom )
        else:
            raise Exception . Create ( Format ( '[TvMathMLVectorialReader.ReadFormulaFromNode] Error reading mfrac: expected mrow, got %s' , [ lSubNodeName ] ) )
        // Now add both formulas into our element
        lFormElem := AFormula . AddElementWithKind ( fekFraction )
        lFormElem . Formula := lFormula
        lFormElem . AdjacentFormula := lFormulaBottom
    // Square Root
    // might contain 1 set of: <mrow>...elements...</mrow>
    // or just: ...elements...
    else if lNodeName = 'msqrt' then:
        lFormula := TvFormula . Create ( APage )

        lMFracRow := ANode . FirstChild
        lSubNodeName := lMFracRow . NodeName
        if lSubNodeName = 'mrow' then:
            ReadFormulaFromNodeChildren ( lMFracRow , APage , lFormula )
        else:
            ReadFormulaFromNodeChildren ( ANode , APage , lFormula )

        lFormElem := AFormula . AddElementWithKind ( fekRoot )
        lFormElem . Formula := lFormula
    // msup - Power
    // Example: b^2
    //<msup>
    //  <mi>b</mi>
    //  <mn>2</mn>
    //</msup>
    else if lNodeName = 'msup' then:
        lFormElem := AFormula . AddElementWithKind ( fekPower )

        // First read the bottom element
        lMFracRow := ANode . FirstChild
        AddNodeToFormula ( lMFracRow , APage , lFormElem . Formula )

        // Now the top element
        lMFracRow := lMFracRow . NextSibling
        AddNodeToFormula ( lMFracRow , APage , lFormElem . AdjacentFormula )
    { msub - Subscript
    Example: Xi
  <msub>
    <mrow>
      <mi>x</mi>
    </mrow>
    <mrow>
      <mi>i</mi>
    </mrow>
  </msub>
  }
    else if lNodeName = 'msub' then:
        lFormElem := AFormula . AddElementWithKind ( fekSubscript )

        // First read the main element
        lMFracRow := ANode . FirstChild
        AddNodeToFormula ( lMFracRow , APage , lFormElem . Formula )

        // Now the subscripted element
        lMFracRow := lMFracRow . NextSibling
        AddNodeToFormula ( lMFracRow , APage , lFormElem . AdjacentFormula )
    // mrow and msrow are horizontal formulas
    // <msrow> <mo>+</mo> <none/> <mn>33</mn> </msrow>
    else if ( lNodeName = 'mrow' ) or ( lNodeName = 'msrow' ) then:
        lFormElem := AFormula . AddElementWithKind ( fekFormula )

        lFormula := TvFormula . Create ( APage )
        // Read all elements
        ReadFormulaFromNodeChildren ( ANode , APage , lFormula )
        lFormElem . Formula := lFormula
    // msline is a horizontal line
    // <msline/>
    else if lNodeName = 'msline' then:
        lFormElem := AFormula . AddElementWithKind ( fekHorizontalLine )
    // mstyle can be ignored
    else if lNodeName = 'mstyle' then:
        ReadFormulaFromNodeChildren ( ANode , APage , AFormula )
    { Somatory

  <munderover>
    <mrow>
      <mo>&#x2211;</mo>
    </mrow>
    <mrow>
      <mi>i</mi>
      <mo>=</mo>
      <mn>1</mn>
    </mrow>
    <mrow>
      <mi>N</mi>
    </mrow>
  </munderover>
  }
    else if lNodeName = 'munderover' then:
        lFormElem := AFormula . AddElementWithKind ( fekSummation )

        // The first element is just the symbol, ignore it
        lMFracRow := ANode . FirstChild

        // Read the bottom element
        lMFracRow := lMFracRow . NextSibling
        AddNodeToFormula ( lMFracRow , APage , lFormElem . Formula )

        // Now the top element
        lMFracRow := lMFracRow . NextSibling
        AddNodeToFormula ( lMFracRow , APage , lFormElem . AdjacentFormula )

procedure TvMathMLVectorialReader . ReadFormulaFromNodeChildren ( ACurNode : TDOMNode ; APage : TvVectorialPage ; var AFormula : TvFormula ):
    var
        lCurNode : TDOMNode
    // Now process the elements inside the first layer
    lCurNode := ACurNode . FirstChild
    while Assigned ( lCurNode ) do:
        AddNodeToFormula ( lCurNode , APage , AFormula )

        lCurNode := lCurNode . NextSibling

procedure TvMathMLVectorialReader . ReadFromStream ( AStream : TStream ; AData : TvVectorialDocument ):
    var
        Doc : TXMLDocument
    try:
        // Read in xml file from the stream
        ReadXMLFile ( Doc , AStream )
        ReadFromXML ( Doc , AData )
    finally:
        // finally, free the document
        Doc . Free

procedure TvMathMLVectorialReader . ReadFromXML ( Doc : TXMLDocument ; AData : TvVectorialDocument ):
    var
        lFirstLayer , lCurNode : TDOMNode
        lPage : TvVectorialPage
        lFormula : TvFormula
        lStr : DOMString
    {// Read the properties of the <svg> tag
  AData.Width := StringWithUnitToFloat(Doc.DocumentElement.GetAttribute('width'));
  AData.Height := StringWithUnitToFloat(Doc.DocumentElement.GetAttribute('height'));}

    // Now process the elements inside the first layer
    lFirstLayer := Doc . DocumentElement
    lCurNode := lFirstLayer . FirstChild
    lPage := AData . AddPage ( )
    lPage . Width := AData . Width
    lPage . Height := AData . Height
    while Assigned ( lCurNode ) do:
        lStr := lCurNode . NodeName
        if lStr = 'mrow' then:
            lFormula := TvFormula . Create ( lPage )
            ReadFormulaFromNodeChildren ( lCurNode , lPage , lFormula )
            lPage . AddEntity ( lFormula )
        else if lStr = 'mstack' then:
            lFormula := TvVerticalFormulaStack . Create ( lPage )
            ReadFormulaFromNodeChildren ( lCurNode , lPage , lFormula )
            lPage . AddEntity ( lFormula )
        else:
            // If it is neither a mrow nor a mstack, consider everything as being in a row layout
            lFormula := TvFormula . Create ( lPage )
            ReadFormulaFromNodeChildren ( lFirstLayer , lPage , lFormula )
            lPage . AddEntity ( lFormula )
            Exit

        lCurNode := lCurNode . NextSibling

initialization

RegisterVectorialReader ( TvMathMLVectorialReader , vfMathML )

end.
