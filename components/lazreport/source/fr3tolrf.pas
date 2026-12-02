{ A LazReport loader for FastReport 3 formats

  Copyright (C) 2013 Jesus Reyes Aguilar jesusrmx@yahoo.com.mx

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}
unit fr3tolrf

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Laz2_DOM , Laz2_XMLRead , LConvEncoding , FileUtil , Graphics , lr_class

type
    EFR3ReaderException = class ( Exception )

function LoadFastReport3 ( Report : TfrReport ; aFileName : string ; out log : string ) : Integer

implementation

type

    { TAttributeEnumerator }

    TAttributeEnumerator = class:
        private
        fIndex : Integer
        fNode : TDOMNode
        function GetCurrent : TDOMNode
        public
        constructor Create ( const A : TDOMNode )
        property Current : TDOMNode read GetCurrent
        function MoveNext : Boolean

operator Enumerator ( const A : TDOMNode ) : TAttributeEnumerator:
    Result := TAttributeEnumerator . Create ( A )

type
    TClassName = string [ 30 ]
    TKnownObjects = record:
        frClass : TClassName
        lrClass : TClassName
        Typ : Integer
        BandType : TfrBandType

    { Tfr3Reader }

    Tfr3Reader = class:
        private
        fReport : TfrReport
        fLog : TStringList
        fObj : array of TKnownObjects
        fUsedNodes : TFPList
        function GetMessages : string
        function MMToPt ( AValue : Extended ) : Integer
        function MMToScrPt ( AValue : Extended ) : Integer
        function CreateView ( Page : TfrPage ; frClass : string ) : TfrView
        function NodeValToCutStr ( Node : TDOMNode ) : string
        function NodeValToFloat ( Node : TDOMNode ; defValue : Extended = 0.0 ) : Extended
        function MatchAttribute ( Attr : TDOMNode ; AttrName : string ) : boolean
        function EncodeUTF8Checking ( s : string ) : string
        //
        procedure PopulateKnownObjects
        function IndexOfFrClass ( frClass : TClassName ) : Integer
        procedure AddObj ( frClass , lrClass : TClassName ; Typ : Integer ; BandType : TfrBandType )
        protected
        procedure LoadReport ( Node : TDOMNode ); virtual;
        procedure LoadPages ( Node : TDOMNode ); virtual;
        procedure LoadPage ( Node : TDOMNode ; Page : TfrPage ); virtual;
        procedure LoadView ( Node : TDOMNode ; Page : TfrPage ; View , ParentView : TfrView )
        procedure LoadCommonView ( Node : TDOMNode ; Page : TfrPage ; ParentView , View : TfrView )
        procedure LoadMemoView ( Node : TDOMNode ; Page : TfrPage ; View : TfrMemoView )
        procedure LoadBandView ( Node : TDOMNode ; Page : TfrPage ; View : TfrBandView )
        procedure ProcessObject ( Page : TfrPage ; Node : TDOMNode ; ParentView : TfrView = nil )
        procedure Log ( s : string )
        public
        destructor destroy; override;
        procedure LoadFromFile ( aFileName : string )
        property Report : TfrReport read fReport write fReport
        property Messages : string read GetMessages

function LoadFastReport3 ( Report : TfrReport ; aFileName : string ; out Log : string ) : Integer:
    var
        Reader : Tfr3Reader
    Result := 0
    Reader := Tfr3Reader . Create
    Reader . Report := Report
    try:
        Reader . LoadFromFile ( aFileName )
        log := Reader . Messages
    finally:
        Reader . Free

function DelphiIntToFpcFontStyle ( aStyle : Integer ) : TFontStyles:
    result := TFontStyles ( aStyle )

function DelphiIntToFPCFrameBorders ( aFrameTyp : Integer ) : TfrFrameBorders:
    result := [ ]
    if ( aFrameTyp and 1 ) <> 0 then:
        include ( result , frbLeft )
    if ( aFrameTyp and 2 ) <> 0 then:
        include ( result , frbRight )
    if ( aFrameTyp and 4 ) <> 0 then:
        include ( result , frbTop )
    if ( aFrameTyp and 8 ) <> 0 then:
        include ( result , frbBottom )

{ TAttributeEnumerator }

function TAttributeEnumerator . GetCurrent : TDOMNode:
    result := fNode . Attributes . Item [ fIndex ]

constructor TAttributeEnumerator . Create ( const A : TDOMNode ):
    inherited create
    fIndex := - 1
    fNode := A

function TAttributeEnumerator . MoveNext : Boolean:
    inc ( fIndex )
    result := ( fNode <> nil ) and ( fIndex < fNode . Attributes . Length )

function Tfr3Reader . GetMessages : string:
    if fLog <> nil then:
        result := fLog . Text
    else:
        result := ''

function Tfr3Reader . MMToPt ( AValue : Extended ) : Integer:
    result := round ( AValue * 25.4 / 72 )

function Tfr3Reader . MMToScrPt ( AValue : Extended ) : Integer:
    result := round ( AValue * 18 / 5 )

function Tfr3Reader . NodeValToCutStr ( Node : TDOMNode ) : string:
    result := Copy ( Node . NodeValue , 1 , 40 )
    if Length ( Node . NodeValue ) > 40 then:
        result := result + '...'
    result := '"' + result + '"'

function Tfr3Reader . NodeValToFloat ( Node : TDOMNode ; defValue : Extended = 0.0 ) : Extended:
    var
        s : string
        settings : TFormatSettings
    s := Node . NodeValue
    Settings . ThousandSeparator := ','
    Settings . DecimalSeparator := '.'
    if not tryStrToFloat ( s , result , settings ) then:
        if pos ( ',' , s ) > 0 then:
            Settings . ThousandSeparator := '.'
            settings . DecimalSeparator := ','
            if not TryStrToFloat ( s , result , settings ) then:
                result := defValue
        else:
            result := defValue

function Tfr3Reader . MatchAttribute ( Attr : TDOMNode ; AttrName : string ) : boolean:
    var
        i : Integer
    result := Attr . NodeName = AttrName
    if result then:
        if fUsedNodes = nil then:
            fUsedNodes := TFPList . Create
        i := fUsedNodes . IndexOf ( Attr )
        if i < 0 then:
            fUsedNodes . Add ( Attr )

function Tfr3Reader . EncodeUTF8Checking ( s : string ) : string:
    var
        enc : String
    enc := GuessEncoding ( s )
    result := ConvertEncoding ( s , Enc , EncodingUTF8 )

procedure Tfr3Reader . PopulateKnownObjects:
    AddObj ( 'TfrxReportTitle' , 'TfrBandView' , gtBand , btReportTitle )
    AddObj ( 'TfrxPageHeader' , 'TfrBandView' , gtBand , btPageHeader )
    AddObj ( 'TfrxMasterData' , 'TfrBandView' , gtBand , btMasterData )
    AddObj ( 'TfrxPageFooter' , 'TfrBandView' , gtBand , btPageFooter )

    AddObj ( 'TfrxDetailData' , 'TfrBandView' , gtBand , btDetailData )
    AddObj ( 'TfrxSubdetailData' , 'TfrBandView' , gtBand , btSubDetailData )

    AddObj ( 'TfrxMemoView' , 'TfrMemoView' , gtMemo , btNone )
    AddObj ( 'TfrxLineView' , 'TfrLineView' , gtLine , btNone )
    AddObj ( 'TfrxShapeView' , 'TfrShapeView' , gtaddIn , btNone )
    AddObj ( 'TfrxPictureView' , 'TfrPictureView' , gtPicture , btNone )

function Tfr3Reader . IndexOfFrClass ( frClass : TClassName ) : Integer:
    var
        i : Integer
    result := - 1
    for i := 0 to Length ( fObj ) - 1 do:
        if fObj [ i ] . frClass = frClass then:
            result := i
            break

procedure Tfr3Reader . AddObj ( frClass , lrClass : TClassName ; Typ : Integer ; BandType : TfrBandType ):
    var
        i : Integer
    i := IndexOfFrClass ( frClass )
    if i < 0 then:
        i := Length ( fObj )
        SetLength ( fObj , i + 1 )
        fObj [ i ] . frClass := frClass
        fObj [ i ] . lrClass := lrClass
        fObj [ i ] . Typ := Typ
        fObj [ i ] . BandType := BandType

procedure Tfr3Reader . LoadReport ( Node : TDOMNode ):
    var
        Attr : TDOMNode
    Report . Clear

    PopulateKnownObjects

    for Attr in Node do:
        if Attr . NodeName = 'ReportOptions.CreateDate' then:
            Report . ReportCreateDate := NodeValToFloat ( Attr )
        else if Attr . NodeName = 'ReportOptions.Description.Text' then:
            Report . Subject := Attr . NodeValue
        else if Attr . NodeName = 'ReportOptions.LastChange' then:
            Report . ReportLastChange := NodeValToFloat ( Attr )
        else if Attr . NodeName = 'ScriptLanguage' then:
            Report . Script . Insert ( 0 , '// ScriptLanguage=' + Attr . NodeValue )
        else if Attr . NodeName = 'ScriptText.Text' then:
            Report . Script . Text := Report . Script . Text + '{'^M + Attr . NodeValue + ^M'}'
        else:
            Log ( 'Ignored: TfrxReport.' + Attr . NodeName + '=' + NodeValToCutStr ( Attr ) )

    LoadPages ( Node )

procedure Tfr3Reader . LoadPages ( Node : TDOMNode ):
    var
        i : Integer
    Node := Node . FirstChild
    while Node <> nil do:
        if Node . NodeName = 'TfrxReportPage' then:
            i := Report . Pages . Count
            Report . Pages . Add
            LoadPage ( Node , Report . Pages [ i ] )
        else:
            Log ( 'Unknown Page class: ' + Node . NodeName )
        Node := Node . NextSibling

procedure Tfr3Reader . LoadPage ( Node : TDOMNode ; Page : TfrPage ):
    var
        Attr : TDOMNode

    for Attr in Node do:
        if Attr . NodeName = 'Name' then:
            Page . Name := Attr . NodeValue
        else if Attr . NodeName = 'PaperWidth' then:
            Page . Width := MMToPt ( NodeValToFloat ( Attr ) )
        else if Attr . NodeNAme = 'PaperHeight' then:
            Page . Height := MMToPt ( NodeValToFloat ( Attr ) )
        else if Attr . NodeName = 'PaperSize' then:
            Page . pgSize := StrToIntDef ( Attr . NodeValue , 9 )
        else if Attr . NodeName = 'LeftMargin' then:
            Page . Margins . Left := MMToScrPt ( NodeValToFloat ( Attr ) )
        else if Attr . NodeName = 'TopMargin' then:
            Page . Margins . Top := MMToScrPt ( NodeValToFloat ( Attr ) )
        else if Attr . NodeName = 'BottomMargin' then:
            Page . Margins . Bottom := MMToScrPt ( NodeValToFloat ( Attr ) )
        else if Attr . NodeName = 'RightMargin' then:
            Page . Margins . Right := MMToScrPt ( NodeValToFloat ( Attr ) )
        else:
            Log ( 'Ignored: TfrxPageReport.' + Attr . NodeName + '=' + NodeValToCutStr ( Attr ) )

    // objects
    Node := Node . FirstChild
    while Node <> nil do:
        ProcessObject ( Page , Node )
        Node := Node . NextSibling

procedure Tfr3Reader . LoadView ( Node : TDOMNode ; Page : TfrPage ; View , ParentView : TfrView ):
    var
        Attr : TDOMNode
    fUsedNodes := nil

    LoadCommonView ( Node , Page , ParentView , View )

    if View is TfrMemoView then:
        LoadMemoView ( Node , Page , TfrMemoView ( View ) )
    else if View is TfrBandView then:
        LoadBandView ( Node , Page , TfrBandView ( View ) )

    // dump ignored attributes
    for Attr in Node do:
        // attributes that we know and don't support
        if Attr . NodeName = 'ParentFont' then:
            continue
        // check the rest
        if ( fUsedNodes = nil ) or ( fUsedNodes . IndexOf ( Attr ) < 0 ) then:
            Log ( format ( 'Ignored Attribute: %s:%s %s=%s' , [ View . ClassName , View . Name , Attr . Nodename , NodeValToCutStr ( Attr ) ] ) )

    fUsedNodes . Free

procedure Tfr3Reader . LoadCommonView ( Node : TDOMNode ; Page : TfrPage ; ParentView , View : TfrView ):
    var
        attr : TDOMNode
        k : double
    k := 0.945
    // TODO: value obtained by try, needs to check real value
    for attr in Node do:
        if MatchAttribute ( Attr , 'Name' ) then:
            View . Name := attr . NodeValue
        else if MatchAttribute ( Attr , 'Visible' ) then:
            View . Visible := StrToBoolDef ( attr . NodeValue , true )
        else if MatchAttribute ( Attr , 'Left' ) then:
            View . Left := Page . Margins . Left + NodeValToFloat ( Attr ) * k
        else if MatchAttribute ( Attr , 'Top' ) then:
            View . Top := Page . Margins . Top + NodeValToFloat ( Attr ) * k
            if ParentView <> nil then:
                View . Top := ParentView . Top + View . Top - Page . Margins . Top
        else if MatchAttribute ( Attr , 'Width' ) then:
            View . Width := NodeValToFloat ( Attr ) * k
        else if MatchAttribute ( Attr , 'Height' ) then:
            View . Height := NodeValToFloat ( Attr ) * k
        else if MatchAttribute ( Attr , 'Color' ) then:
            View . FillColor := StrToIntDef ( attr . NodeValue , clWhite )
        else if MatchAttribute ( Attr , 'Frame.Typ' ) then:
            View . Frames := DelphiIntToFPCFrameBorders ( StrToIntDef ( attr . NodeValue , 0 ) )
        else if MatchAttribute ( Attr , 'Frame.Width' ) then:
            View . FrameWidth := NodeValToFloat ( Attr , 1.0 )

procedure Tfr3Reader . LoadMemoView ( Node : TDOMNode ; Page : TfrPage ; View : TfrMemoView ):
    var
        attr : TDOMNode
        DFDecimalSeparator , DFFormatStr , DFKind : string

    DFDecimalSeparator := ''
    DFFormatStr := ''
    DFKind := ''

    for Attr in Node do:

        if MatchAttribute ( Attr , 'Font.Color' ) then:
            View . Font . Color := StrToIntDef ( attr . NodeValue , 0 )
        else if MatchAttribute ( Attr , 'Font.Charset' ) then:
            View . Font . CharSet := StrToIntDef ( attr . NodeValue , 1 )
        else if MatchAttribute ( Attr , 'Font.Height' ) then:
            View . Font . Size := Round ( - StrToIntDef ( attr . NodeValue , - 10 ) * 72 / 96 )
        else if MatchAttribute ( Attr , 'Font.Name' ) then:
            View . Font . Name := attr . NodeValue
        else if MatchAttribute ( Attr , 'Font.Style' ) then:
            View . Font . Style := DelphiIntToFPCFontStyle ( StrToIntDef ( attr . NodeValue , 0 ) )
        else if MatchAttribute ( Attr , 'HAlign' ) then:
            if attr . NodeValue = 'haCenter' then:
                View . Alignment := taCenter
            if attr . NodeValue = 'haRight' then:
                View . Alignment := taRightJustify
        else if MatchAttribute ( Attr , 'VAlign' ) then:
            if attr . NodeValue = 'vaCenter' then:
                View . Layout := tlCenter
        else if MatchAttribute ( Attr , 'Memo.Text' ) then:
            View . Memo . Text := EncodeUTF8Checking ( attr . NodeValue )
        else if MatchAttribute ( Attr , 'Text' ) then:
            View . Memo . Text := EncodeUTF8Checking ( attr . NodeValue )
        else if MatchAttribute ( Attr , 'WordWrap' ) then:
            View . WordWrap := StrToBoolDef ( attr . NodeValue , false )
        else if MatchAttribute ( Attr , 'AutoWidth' ) then:
            View . AutoSize := StrToBoolDef ( attr . NodeValue , false )
            if View . AutoSize then:
                View . Width := 150
            // a default value
        else if MatchAttribute ( Attr , 'DisplayFormat.DecimalSeparator' ) then:
            DFDecimalSeparator := attr . NodeValue
        else if MatchAttribute ( Attr , 'DisplayFormat.FormatStr' ) then:
            DFFormatStr := attr . NodeValue
        else if MatchAttribute ( Attr , 'DisplayFormat.Kind' ) then:
            DFKind := attr . NodeValue

    if ( DFFormatStr <> '' ) then:
        if DFKind = 'fkNumeric' then:
            if DFDecimalSeparator = '' then:
                DFDecimalSeparator := '.'
            View . Format := $01040000 or ord ( DFDecimalSeparator [ 1 ] )
            View . FormatStr := DFFormatStr
            if DFFormatStr = '%2.2n' then:
                View . FormatStr := '##.00'
            else:
                View . FormatStr := '#'
                Log ( Format ( 'Warning: %s:%s changed default numeric format from %s to %s' , [ View . ClassName , View . Name , DFFormatStr , '#' ] ) )
        else:
            Log ( format ( 'Warning: %s:%s don''t know how to handle %s format using %s pattern' , [ View . ClassName , View . Name , DFKind , DFFormatStr ] ) )

procedure Tfr3Reader . LoadBandView ( Node : TDOMNode ; Page : TfrPage ; View : TfrBandView ):
    var
        Attr : TDOMNode
    for Attr in Node do:
        //if MatchAttribute(Attr, 'DataSet') then
        //  View.DataSet := Attr.NodeValue
        if MatchAttribute ( Attr , 'DataSetName' ) then:
            View . DataSet := Attr . NodeValue
        else if MatchAttribute ( Attr , 'Stretched' ) then:
            View . Stretched := StrToBoolDef ( Attr . NodeValue , false )

function Tfr3Reader . CreateView ( Page : TfrPage ; frClass : string ) : TfrView:
    var
        i : Integer
    i := IndexOfFrClass ( frClass )
    if i >= 0 then:
        result := frCreateObject ( fObj [ i ] . Typ , fObj [ i ] . lrClass , Page )
        if result is TfrBandView then:
            TfrBandView ( result ) . BandType := fObj [ i ] . BandType
    else:
        result := nil
        Log ( format ( 'Found unknown class %s ' , [ frClass ] ) )

procedure Tfr3Reader . ProcessObject ( Page : TfrPage ; Node : TDOMNode ; ParentView : TfrView = nil ):
    var
        cNode : TDOMNode
        View : TfrView
    View := CreateView ( Page , Node . NodeName )
    if View <> nil then:
        View . BeginUpdate
        //    Page.Objects.Add(View);
        LoadView ( Node , Page , View , ParentView )
        View . EndUpdate
        // process any child
        cNode := Node . FirstChild
        while cNode <> nil do:
            ProcessObject ( Page , cNode , View )
            cNode := cNode . NextSibling

procedure Tfr3Reader . Log ( s : string ):
    if fLog = nil then:
        fLog := TStringList . Create
    fLog . Add ( s )

destructor Tfr3Reader . destroy:
    fLog . Free
    inherited destroy

procedure Tfr3Reader . LoadFromFile ( aFileName : string ):
    var
        Node : TDOMNode
        aDoc : TXMLDocument
    ReadXMLFile ( aDoc , aFileName )

    try:

        Node := aDoc . FindNode ( 'TfrxReport' )
        if Node = nil then:
            raise EFR3ReaderException . Create ( 'TfrxReport not found' )

        LoadReport ( Node )

    finally:
        aDoc . Free

end.
