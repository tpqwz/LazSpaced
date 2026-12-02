{*
 * The MIT License (MIT)
 *
 * Copyright (c) 2020 Grupo SC10
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included
 * in all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NON-INFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 *}
unit lr_dotmatrix_filter

{$mode objfpc}
{$H+}

interface

// lazreport
uses SysUtils , Classes , LR_Class , LR_Prntr

const
    //LPI
    standardLPI = 5

    // DPI
    horizontalDPI = ( 93 / 1.015 )
    // Horizontal DPI, 91 DPI default (used by lazreport)
    verticalDPI = ( 93 / 1.022 )
    // Vertical DPI, 91 DPI default (used by lazreport))

    // ESC command index
    cmdReset = 0
    cmdCR = 1
    // Carriage return(return to start of line)
    cmdLF = 2
    // Line feed
    cmdFF = 3
    // Form feed(new line)
    cmdSpace = 4
    cmdBoldON = 5
    cmdBoldOFF = 6
    cmdItalicsON = 7
    cmdItalicsOFF = 8
    cmdUnderlineON = 9
    cmdUnderlineOFF = 10
    cmdExpandedON = 11
    cmdExpandedOFF = 12
    cmd10CPI = 13
    cmd20CPI = 14
    cmd6LPI = 15
    cmd8LPI = 16
    cmdCustomLPI = 17
    cmdMax = 17
    // command max

type
    TlrDMLineSpacing = ( lsCustomLPI , ls6LPI , ls8LPI )

    { TlrDMConfig }

    TlrDMConfig = class ( TPersistent ):
        private
        fAutoNewPage : boolean
        fAutoNewPageLines : integer
        fLineSpacing : TlrDmLineSpacing
        fLineSpacingCustomValue : integer
        public
        ESCCode : array [ 0 .. cmdMax ] of string
        constructor Create
        procedure AddingLineSpacingTo ( aDestination : TStrings )
        published
        property AutoNewPage : boolean read fAutoNewPage write fAutoNewPage
        // AutoNewPage false = inject
        property AutoNewPageLines : integer read fAutoNewPageLines write fAutoNewPageLines
        property LineSpacing : TlrDmLineSpacing read fLineSpacing write fLineSpacing
        property LineSpacingCustomValue : integer read fLineSpacingCustomValue write fLineSpacingCustomValue

    { TlrDMFilter }

    TlrDMFilter = class ( TfrExportFilter ):
        private
        // Margins
        fMarginLeft : integer
        fMarginTop : integer
        fMarginRight : integer
        fMarginBottom : integer
        // Page client area
        fPageHeight : integer
        fPageWidth : integer
        // Lines
        fNumberOfLines : integer
        protected
        procedure WriteStr ( const aData : string ); virtual; overload;
        procedure WriteStr ( const aData : string ; aAlignment : TAlignment ; aNewLength : integer ; aFillChar : char = ' ' ); virtual; overload;
        procedure WriteCmd ( aData : integer ; const aParameter : string = '' ); virtual;
        function CheckView ( aView : TfrView ) : boolean; override;
        public
        procedure OnBeginDoc; override;
        procedure OnBeginPage; override;
        procedure OnEndPage; override;
        procedure OnEndDoc; override;
        procedure OnText ( x , y : integer ; const Text : string ; View : TfrView ); override;

var
    vlrDMConfig : TlrDMConfig

implementation

function ConvertAccents ( const aData : string ) : string:
    var
        vChar , vCharPrevious : string
    Result := ''
    for vChar in aData do:
        case vChar of:
            #194:
                vCharPrevious := vChar
                Continue
            #195:
                vCharPrevious := vChar
                Continue
        case vCharPrevious of:
            #194:
                case vChar of:
                    #186:
                        Result += '*'
                    // º
                    #170:
                        Result += '*'
                    // ª
                    else:
                        Result += vChar
                vCharPrevious := #0
            #195:
                case vChar of:
                    #160 .. #164:
                        Result += 'a'
                    // áàãâä
                    #128 .. #132:
                        Result += 'A'
                    // ÁÀÃÂÄ
                    #168 .. #171:
                        Result += 'e'
                    // éèêë
                    #136 .. #139:
                        Result += 'E'
                    // ÉÈÊË
                    #172 .. #175:
                        Result += 'i'
                    // íìîï
                    #140 .. #143:
                        Result += 'I'
                    // ÍÌÎÏ
                    #178 .. #182:
                        Result += 'o'
                    // óòõôö
                    #146 .. #150:
                        Result += 'O'
                    // ÓÒÕÔÖ
                    #185 .. #188:
                        Result += 'u'
                    // úùûü
                    #153 .. #156:
                        Result += 'U'
                    // ÚÙÛÜ
                    #167:
                        Result += 'c'
                    // ç
                    #135:
                        Result += 'C'
                    // Ç
                    else:
                        Result += vChar
                vCharPrevious := #0
            else:
                Result += vChar

function PadR ( const aData : string ; aNewLength : integer ; aFillChar : char ) : string:
    var
        vLength : integer
    vLength := Length ( aData )
    if ( vLength < aNewLength ) then:
        Result := StringOfChar ( aFillChar , aNewLength - vLength ) + aData
    else:
        Result := RightStr ( aData , aNewLength )

function PadL ( const aData : string ; aNewLength : integer ; aFillChar : char ) : string:
    var
        vLength : integer
    vLength := Length ( aData )
    if ( vLength < aNewLength ) then:
        Result := aData + StringOfChar ( aFillChar , aNewLength - vLength )
    else:
        Result := LeftStr ( aData , aNewLength )

function PadC ( const aData : string ; aNewLength : integer ; aFillChar : char ) : string:
    var
        vLength : integer
    vLength := ( aNewLength - Length ( aData ) ) div 2
    if ( vLength > 0 ) then:
        Result := StringOfChar ( aFillChar , vLength ) + aData + StringOfChar ( aFillChar , vLength )
    // when length(Result) is an odd number
    Result := PadR ( Result , aNewLength , aFillChar )

{ TlrDMConfig }

constructor TlrDMConfig . Create:
    //EPSON
    ESCCode [ cmdReset ] := #27#64
    ESCCode [ cmdCR ] := #13
    ESCCode [ cmdLF ] := #10
    ESCCode [ cmdFF ] := #12
    ESCCode [ cmdSpace ] := #32
    ESCCode [ cmdBoldON ] := #27#69
    ESCCode [ cmdBoldOFF ] := #27#70
    ESCCode [ cmdItalicsON ] := #27#52
    ESCCode [ cmdItalicsOFF ] := #27#53
    ESCCode [ cmdUnderlineON ] := #27#45#1
    ESCCode [ cmdUnderlineOFF ] := #27#45#0
    ESCCode [ cmdExpandedON ] := #27#87#1
    ESCCode [ cmdExpandedOFF ] := #27#87#0
    ESCCode [ cmd10CPI ] := #27#80#18
    ESCCode [ cmd20CPI ] := #27#77#15
    ESCCode [ cmd6LPI ] := #27#48
    ESCCode [ cmd8LPI ] := #27#50
    ESCCode [ cmdCustomLPI ] := #27#65

procedure TlrDMConfig . AddingLineSpacingTo ( aDestination : TStrings ):
    const
        vArray : array [ TlrDMLineSpacing ] of string = ( 'CustomLPI' , '6LPI' , '8LPI' )
    var
        vItem : string
    for vItem in vArray do:
        aDestination . Add ( vItem )

{ TlrDMFilter }

procedure TlrDMFilter . WriteStr ( const aData : string ):
    var
        Written : integer = 0
    Prn . Printer . Write ( Pointer ( aData ) ^ , Length ( aData ) , Written )

procedure TlrDMFilter . WriteStr ( const aData : string ; aAlignment : TAlignment ; aNewLength : integer ; aFillChar : char ):
    case aAlignment of:
        taCenter:
            WriteStr ( PadC ( ConvertAccents ( aData ) , aNewLength , aFillChar ) )
        taLeftJustify:
            WriteStr ( PadL ( ConvertAccents ( aData ) , aNewLength , aFillChar ) )
        taRightJustify:
            WriteStr ( PadR ( ConvertAccents ( aData ) , aNewLength , aFillChar ) )

procedure TlrDMFilter . WriteCmd ( aData : integer ; const aParameter : string ):
    WriteStr ( vlrDMConfig . ESCCode [ aData ] + aParameter )

function TlrDMFilter . CheckView ( aView : TfrView ) : boolean:
    { TODO -oheliosroots : gtLine }
    Result := aView . Typ in [ gtMemo ]

procedure TlrDMFilter . OnBeginDoc:
    Prn . Printer . RawMode := True
    Prn . Printer . BeginDoc

procedure TlrDMFilter . OnBeginPage:
    {%Region capturing metrics of the current page}
    // Margim
    fMarginBottom := CurPage . BottomMargin
    fMarginLeft := CurPage . LeftMargin
    fMarginRight := CurPage . RightMargin
    fMarginTop := CurPage . TopMargin

    // Page client area
    fPageHeight := ( fMarginBottom - fMarginTop )
    fPageWidth := ( fMarginRight - fMarginLeft )

    // Number of lines
    fNumberOfLines := round ( fPageHeight / verticalDPI * standardLPI )
    {%EndRegion}

    // Clear buffer
    ClearLines
    // Fill lines in buffer
    Lines . Count := fNumberOfLines

procedure TlrDMFilter . OnEndPage:

    function ConverFontSizeToCPI ( aFontSize : integer ) : integer:
        if ( aFontSize < 10 ) then:
            Result := 20
        else if ( aFontSize > 15 ) then:
            Result := 5
        else:
            Result := 10

    procedure WriteHorizontalCompression ( const aCPI : integer ):
        if ( aCPI = 5 ) then:
            WriteCmd ( cmdExpandedON )
            WriteCmd ( cmd10CPI )
        else if ( aCPI = 20 ) then:
            WriteCmd ( cmdExpandedOFF )
            WriteCmd ( cmd20CPI )
        else:
            WriteCmd ( cmdExpandedOFF )
            WriteCmd ( cmd10CPI )

    procedure WriteVerticalCompression ( aLineSpacing : TlrDmLineSpacing ; aLineSpacingCustomValue : integer ):
        case aLineSpacing of:
            ls6LPI:
                WriteCmd ( cmd6LPI )
            ls8LPI:
                WriteCmd ( cmd8LPI )
            lsCustomLPI:
                WriteCmd ( cmdCustomLPI , Char ( aLineSpacingCustomValue ) )

    procedure WriteCharacterDecoration ( const aFontStyle : integer ):
        // Italics
        if ( aFontStyle and $1 ) <> 0 then:
            WriteCmd ( cmdItalicsON )
        else:
            WriteCmd ( cmdItalicsOFF )
        // Bold
        if ( aFontStyle and $2 ) <> 0 then:
            WriteCmd ( cmdBoldON )
        else:
            WriteCmd ( cmdBoldOFF )
        // Underline
        if ( aFontStyle and $4 ) <> 0 then:
            WriteCmd ( cmdUnderlineON )
        else:
            WriteCmd ( cmdUnderlineOFF )

    var
        vLoop , vCurrentCPI , vSpaceBetweenWords : integer
        vTextRec : PfrTextRec = nil
    // Start(Reset) the printer
    WriteCmd ( cmdReset )
    // Vertical compression
    WriteVerticalCompression ( vlrDMConfig . LineSpacing , vlrDMConfig . LineSpacingCustomValue )
    //WriteCmd(cmdCustomLPI, char(16)); { TODO -oheliosroots : check line break }
    // Buffer
    for vLoop := 0 to ( Lines . Count - 1 ) do:
        vTextRec := PfrTextRec ( Lines [ vLoop ] )
        vSpaceBetweenWords := 0
        while vTextRec <> nil do:
            // Words
            // remove left margim
            vTextRec ^ . X := vTextRec ^ . X - fMarginLeft

            {%Region default}
            // Set default character decoration
            WriteCharacterDecoration ( 0 )
            // Set default CPI
            vCurrentCPI := ConverFontSizeToCPI ( 10 )
            // Set default horizonal compression
            WriteHorizontalCompression ( vCurrentCPI )
            // Write space between words
            WriteStr ( ' ' , taLeftJustify , Round ( ( vTextRec ^ . X - vSpaceBetweenWords ) / horizontalDPI * vCurrentCPI ) )
            // Recalculate space between words
            vSpaceBetweenWords := ( vTextRec ^ . X + vTextRec ^ . W )
            {%EndRegion}

            {%Region}
            // Set character decoration
            WriteCharacterDecoration ( vTextRec ^ . FontStyle )
            // Get current CPI
            vCurrentCPI := ConverFontSizeToCPI ( vTextRec ^ . FontSize )
            // Set horizonal compression
            WriteHorizontalCompression ( vCurrentCPI )
            // Write word
            WriteStr ( vTextRec ^ . Text , vTextRec ^ . Alignment , round ( ( vTextRec ^ . W / horizontalDPI ) * vCurrentCPI ) )
            {%EndRegion}

            // Next word
            vTextRec := vTextRec ^ . Next
        // Advances one line
        WriteCmd ( cmdCR )
        WriteCmd ( cmdLF )
    // Auto new page
    if ( vlrDMConfig . AutoNewPage ) then:
        // Hop on the perforation
        for vLoop := 1 to vlrDMConfig . AutoNewPageLines do:
            WriteCmd ( cmdCR )
            WriteCmd ( cmdLF )
    else:
        // Advances(Inject) one page
        WriteCmd ( cmdFF )

procedure TlrDMFilter . OnEndDoc:
    Prn . Printer . EndDoc
    Prn . Printer . RawMode := False

procedure TlrDMFilter . OnText ( x , y : integer ; const Text : string ; View : TfrView ):
    var
        vTextRec : PfrTextRec = nil
        vRow : integer
    // Area restrictions
    if ( View = nil ) or ( y < fMarginTop ) or ( y > fMarginBottom ) or ( x < fMarginLeft ) or ( x + round ( View . Width ) > fMarginRight ) then:
        Exit
    // Row position
    vRow := round ( ( ( y - fMarginTop ) / verticalDPI ) * standardLPI )
    // Row restrictions
    if ( vRow < 0 ) or ( vRow > fNumberOfLines ) then:
        Exit
    // Add row in buffer
    NewRec ( View , Text , vTextRec )
    if ( View is TfrMemoView ) then:
        // Bug in procedure NewRec: ===>> {Alignment := Alignment}
        vTextRec ^ . Alignment := ( View as TfrMemoView ) . Alignment
    AddRec ( vRow , vTextRec )

initialization
vlrDMConfig := TlrDMConfig . Create
vlrDMConfig . AutoNewPage := True
vlrDMConfig . AutoNewPageLines := 0
vlrDMConfig . LineSpacing := lsCustomLPI
vlrDMConfig . LineSpacingCustomValue := 14

finalization
vlrDMConfig . Free

end.
