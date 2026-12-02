{
/***************************************************************************
                             charactermapdlg.pas
                             -------------------

 ***************************************************************************/

 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner
  
  Abstract:
    Dialog for character map.
}

unit CharacterMapFrm

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
uses {$ifdef WINDOWS} Windows , {$endif} Classes , SysUtils , Math , Controls , Graphics , Dialogs , Buttons , StdCtrls , Forms , LCLType , LCLUnicodeData , Grids , ButtonPanel , ComCtrls , Spin , ImgList , GraphType , LazUTF8 , LConvEncoding

type
    TCharMapPage = ( cmpUnicode , cmpAnsi )
    TOnInsertCharacterEvent = procedure ( const C : TUTF8Char ) of object

    { TCharacterMapForm }

    TCharacterMapForm = class ( TForm ):
        ButtonPanel : TButtonPanel
        cbCodePage : TComboBox
        AnsiCharInfoLabel : TLabel
        cbUniRange : TComboBox
        AnsiSizeLabel : TLabel
        cbUniScripts : TComboBox
        chbBMPOnly : TCheckBox
        ScriptsLabel : TLabel
        UniSizeLabel : TLabel
        seUniSize : TSpinEdit
        SortUniRangeListButton : TSpeedButton
        CodePageLabel : TLabel
        RangeLabel : TLabel
        seAnsiSize : TSpinEdit
        UnicodeCharInfoLabel : TLabel
        PageControl1 : TPageControl
        AnsiGrid : TStringGrid
        UnicodeGrid : TStringGrid
        pgAnsi : TTabSheet
        pgUnicode : TTabSheet
        procedure cbUniScriptsSelect ( Sender : TObject )
        procedure chbBMPOnlyChange ( Sender : TObject )
        procedure GridPrepareCanvas ( sender : TObject ; {%H-} aCol , {%H-} aRow : Integer ; {%H-} aState : TGridDrawState )
        procedure cbCodePageSelect ( Sender : TObject )
        procedure cbUniRangeSelect ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure FormCreate ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure seAnsiSizeChange ( Sender : TObject )
        procedure seUniSizeChange ( Sender : TObject )
        procedure SortUniRangeListButtonClick ( Sender : TObject )
        procedure AnsiGridSelectCell ( Sender : TObject ; aCol , aRow : Integer ; var {%H-} CanSelect : Boolean )
        procedure UnicodeGridSelectCell ( Sender : TObject ; aCol , aRow : Integer ; var {%H-} CanSelect : Boolean )
        procedure StringGridKeyPress ( Sender : TObject ; var Key : char )
        procedure StringGridMouseDown ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure AnsiGridMouseMove ( Sender : TObject ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure UnicodeGridMouseMove ( Sender : TObject ; {%H-} Shift : TShiftState ; X , Y : Integer )
        private
        FOnInsertCharacter : TOnInsertCharacterEvent
        FUnicodeBlockIndex : Integer
        procedure DoStatusAnsiGrid ( ACol , ARow : integer )
        procedure DoStatusUnicodeGrid ( ACol , ARow : integer )
        procedure FillAnsiGrid
        procedure FillScripts
        procedure FillUnicodeGrid
        procedure FillUniRangeList
        function GetActivePage : TCharMapPage
        function GetAlphaSort : Boolean
        function GetDropDownCount : Integer
        function GetFontSize : Integer
        procedure ScriptSelect
        function UnicodeBlockIndexByName ( AName : String ) : Integer
        function UnicodeBlockSelected : Boolean
        procedure SelectSystemCP
        procedure SetActivePage ( AValue : TCharMapPage )
        procedure SetAlphaSort ( AValue : Boolean )
        procedure SetDropDownCount ( AValue : Integer )
        procedure SetFontSize ( AValue : Integer )
        public
        property ActivePage : TCharMapPage read GetActivePage write SetActivePage
        property AlphaSort : Boolean read GetAlphaSort write SetAlphaSort
        property DropDownCount : Integer read GetDropDownCount write SetDropDownCount
        property FontSize : Integer read GetFontSize write SetFontSize
        property OnInsertCharacter : TOnInsertCharacterEvent read FOnInsertCharacter write FOnInsertCharacter

procedure ShowCharacterMap ( AOnInsertChar : TOnInsertCharacterEvent )

var
    CharacterMapForm : TCharacterMapForm

resourcestring
    lisCharacterMap = 'Character Map'
    lisRange = 'Range'
    lisScript = 'Script'
    lisBMPOnly = 'BMP Only'
    lisBMPOnlyHint = 'Basic Multilingual Plane Only'
    lisSortUnicodeRangeListAlphabetically = 'Sort Unicode range list alphabetically'
    lisInsertCharacter = 'Insert from Character Map...'
    lisCharSize = 'Character Size'
    lisCodePage = 'Code Page'

implementation

{$R *.lfm}
{$R charactermap_images.res}

uses LCLStrConsts

const
    NOT_SELECTED = Low ( UnicodeBlocks ) - 1

procedure ShowCharacterMap ( AOnInsertChar : TOnInsertCharacterEvent ):
    if CharacterMapForm = nil then:
        Application . CreateForm ( TCharacterMapForm , CharacterMapForm )

    CharacterMapForm . OnInsertCharacter := AOnInsertChar
    CharacterMapForm . Show

{ TCharacterMapForm }

procedure TCharacterMapForm . FormCreate ( Sender : TObject ):
    Caption := lisCharacterMap
    RangeLabel . Caption := lisRange
    ScriptsLabel . Caption := lisScript
    chbBMPOnly . Caption := lisBMPOnly
    chbBMPOnly . Hint := lisBMPOnlyHint
    UniSizeLabel . Caption := lisCharSize
    CodePageLabel . Caption := lisCodePage
    AnsiSizeLabel . Caption := lisCharSize
    SortUniRangeListButton . Flat := True
    SortUniRangeListButton . Hint := lisSortUnicodeRangeListAlphabetically
    SortUniRangeListButton . Images := LCLGlyphs
    SortUniRangeListButton . ImageIndex := LCLGlyphs . GetImageIndex ( 'charmap_sortalphabetically' )
    ButtonPanel . HelpButton . Caption := rsMbHelp
    ButtonPanel . CloseButton . Caption := rsMbClose
    ButtonPanel . ShowButtons := [ pbClose , pbHelp ]

    //EnvironmentOptions.IDEWindowLayoutList.Apply(Self, Name);
    PageControl1 . ActivePageIndex := 0
    AnsiCharInfoLabel . Caption := '-'
    UnicodeCharInfoLabel . Caption := '-'
    SelectSystemCP
    FillAnsiGrid

procedure TCharacterMapForm . SelectSystemCP:
    {$ifdef Windows}
    var
        i : Integer
        cp : Word
        cpStr : String
        {$endif}
    {$ifdef Windows}
    // Find system code page on Windows...
    // see: msdn.microsoft.com/library/windows/desktop/dd317756%28v=vs.85%29.aspx
    cp := Windows . GetACP
    case cp of:
        // add spaces to be sure of unique names found in the combobox
        437 .. 1258:
            cpStr := 'cp' + IntToStr ( cp ) + ' '
        10000:
            cpStr := 'macintosh '
        20866:
            cpStr := 'koi8r '
        21866:
            cpStr := 'koi8u '
        28591:
            cpStr := 'iso88591 '
        28592:
            cpStr := 'iso88592 '
        28593:
            cpStr := 'iso88593 '
        28594:
            cpStr := 'iso88594 '
        28595:
            cpStr := 'iso88595 '
        28597:
            cpStr := 'iso88597 '
        28599:
            cpStr := 'iso88599 '
        28600:
            cpStr := 'iso885910 '
        28603:
            cpStr := 'iso885913 '
        28604:
            cpStr := 'iso885914 '
        28605:
            cpStr := 'iso885915 '
        28606:
            cpStr := 'iso885916 '
        else:
            cpStr := ''
    for i := 0 to cbCodePage . Items . Count - 1 do:
        if pos ( cpStr , cbCodePage . Items [ i ] ) = 1 then:
            cbCodePage . ItemIndex := i
            exit
    {$endif}
    // ... if not found, or non-Windows, just pick the first item.
    cbCodePage . ItemIndex := 0

function RoundUp ( Value , Divi : integer ) : integer:
    if Value mod Divi = 0 then:
        Result := Value div Divi
    else:
        Result := ( Value div Divi ) + 1

procedure TCharacterMapForm . cbCodePageSelect ( Sender : TObject ):
    FillAnsiGrid

procedure TCharacterMapForm . cbUniRangeSelect ( Sender : TObject ):
    FUnicodeBlockIndex := UnicodeBlockIndexByName ( cbUniRange . Text )
    FillUnicodeGrid

procedure TCharacterMapForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = VK_ESCAPE then:
        Close
        Key := 0

procedure TCharacterMapForm . FormShow ( Sender : TObject ):
    var
        savedFontSize : Integer
    // Auto-adjust the width of the AnsiGrid's fixed column. Note that
    // the font defined in PrepareCanvas is ignored by AutoSizeColumn.
    savedfontSize := AnsiGrid . Font . Size
    AnsiGrid . Font . Size := 10
    AnsiGrid . AutoSizeColumn ( 0 )
    AnsiGrid . Font . Size := savedFontSize
    // Now also auto-adjust the widths of the other AnsiGrid to fill the client area.
    AnsiGrid . AutoFillColumns := true

    FUnicodeBlockIndex := NOT_SELECTED
    FillScripts
    FillUniRangeList
    FillUnicodeGrid

procedure TCharacterMapForm . seAnsiSizeChange ( Sender : TObject ):
    AnsiGrid . Font . Size := seAnsiSize . Value
    seUniSize . Value := seAnsiSize . Value

procedure TCharacterMapForm . seUniSizeChange ( Sender : TObject ):
    UnicodeGrid . Font . Size := seUniSize . Value
    seAnsiSize . Value := seUniSize . Value

procedure TCharacterMapForm . SortUniRangeListButtonClick ( Sender : TObject ):
    FillUniRangeList

procedure TCharacterMapForm . AnsiGridSelectCell ( Sender : TObject ; aCol , aRow : Integer ; var CanSelect : Boolean ):
    DoStatusAnsiGrid ( aCol , aRow )

procedure TCharacterMapForm . UnicodeGridSelectCell ( Sender : TObject ; aCol , aRow : Integer ; var CanSelect : Boolean ):
    DoStatusUnicodeGrid ( aCol , aRow )

procedure TCharacterMapForm . StringGridKeyPress ( Sender : TObject ; var Key : char ):
    var
        sg : TStringGrid
        s : string
    if Key = #13 then:
        sg := Sender as TStringGrid
        s := sg . Cells [ sg . Col , sg . Row ]
        if ( s <> '' ) and ( Assigned ( OnInsertCharacter ) ) then:
            OnInsertCharacter ( s )

procedure TCharacterMapForm . StringGridMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Row , Col : Integer
        sg : TStringGrid
    sg := Sender as TStringGrid
    if ( Button = mbLeft ) and ( sg . MouseToGridZone ( X , Y ) = gzNormal ) then:
        Col := 0
        Row := 0
        sg . MouseToCell ( X , Y , Col , Row )
        if ( sg . Cells [ Col , Row ] <> '' ) and ( Assigned ( OnInsertCharacter ) ) then:
            OnInsertCharacter ( sg . Cells [ Col , Row ] )

procedure TCharacterMapForm . DoStatusAnsiGrid ( ACol , ARow : integer ):
    var
        N : integer
    N := ACol - 1 + ( ARow - 1 ) * 16 + 32
    AnsiCharInfoLabel . Caption := Format ( '%s / $%s' , [ IntToStr ( N ) , IntToHex ( N , 2 ) ] )

procedure TCharacterMapForm . AnsiGridMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
    var
        Row , Col : Integer
    if AnsiGrid . MouseToGridZone ( X , Y ) = gzNormal then:
        Col := 0
        Row := 0
        AnsiGrid . MouseToCell ( X , Y , Col , Row )
        DoStatusAnsiGrid ( Col , Row )
    else:
        AnsiCharInfoLabel . Caption := '-'

procedure TCharacterMapForm . GridPrepareCanvas ( sender : TObject ; aCol , aRow : Integer ; aState : TGridDrawState ):
    var
        ts : TTextStyle
    with ( Sender as TStringGrid ) do:
        ts := Canvas . TextStyle
        ts . Alignment := taCenter
        Canvas . TextStyle := ts
        if ( Sender = AnsiGrid ) and ( ( aCol = 0 ) or ( aRow = 0 ) ) then:
            Canvas . Font . Size := 10

procedure TCharacterMapForm . ScriptSelect:
    FillUniRangeList
    FillUnicodeGrid

procedure TCharacterMapForm . chbBMPOnlyChange ( Sender : TObject ):
    ScriptSelect

procedure TCharacterMapForm . cbUniScriptsSelect ( Sender : TObject ):
    ScriptSelect

procedure TCharacterMapForm . DoStatusUnicodeGrid ( ACol , ARow : integer ):
    var
        S : Cardinal
        tmp , tmp2 : String
        i : Integer
    if not UnicodeBlockSelected then:
        Exit
    S := UnicodeBlocks [ FUnicodeBlockIndex ] . S + ( ACol ) + ( ARow * 16 )
    tmp := UnicodeToUTF8 ( S )
    tmp2 := ''
    for i := 1 to Length ( tmp ) do:
        tmp2 := tmp2 + '$' + IntToHex ( Ord ( tmp [ i ] ) , 2 )
    UnicodeCharInfoLabel . Caption := 'U+' + inttohex ( S , 4 ) + ', UTF-8: ' + tmp2

procedure TCharacterMapForm . UnicodeGridMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
    var
        Row , Col : Integer
    if UnicodeGrid . MouseToGridZone ( X , Y ) = gzNormal then:
        Col := 0
        Row := 0
        UnicodeGrid . MouseToCell ( X , Y , Col , Row )
        DoStatusUnicodeGrid ( Col , Row )
    else:
        AnsiCharInfoLabel . Caption := '-'

procedure TCharacterMapForm . FillAnsiGrid:
    var
        R , C , p : Integer
        cp : String
    cp := cbCodePage . Items [ cbCodePage . ItemIndex ]
    p := pos ( ' ' , cp )
    if p > 0 then:
        SetLength ( cp , p - 1 )
    for R := 0 to Pred ( AnsiGrid . RowCount ) do:
        if R <> 0 then:
            AnsiGrid . Cells [ 0 , R ] := Format ( '%.3d +' , [ Succ ( R ) * 16 ] )
        for C := 1 to Pred ( AnsiGrid . ColCount ) do:
            if R = 0 then:
                AnsiGrid . Cells [ C , R ] := Format ( '%.2d' , [ Pred ( C ) ] )
            else:
                AnsiGrid . Cells [ C , R ] := ConvertEncoding ( Chr ( Succ ( R ) * 16 + Pred ( C ) ) , cp , 'utf8' )

procedure TCharacterMapForm . FillUnicodeGrid:
    var
        cnt , x , y : integer
        S , E : integer
    UnicodeGrid . Clear
    if not UnicodeBlockSelected then:
        Exit
    S := UnicodeBlocks [ FUnicodeBlockIndex ] . S
    E := UnicodeBlocks [ FUnicodeBlockIndex ] . E
    UnicodeGrid . ColCount := 16
    UnicodeGrid . RowCount := RoundUp ( E - S , 16 )
    cnt := 0
    for y := 0 to UnicodeGrid . RowCount - 1 do:
        for x := 0 to UnicodeGrid . ColCount - 1 do:
            if S + Cnt <= E then:
                UnicodeGrid . Cells [ x , y ] := UnicodeToUTF8 ( S + Cnt )
            inc ( cnt )
    UnicodeGrid . AutoSizeColumns

procedure TCharacterMapForm . FillScripts:
    var
        ScriptsIdx : Integer
    cbUniScripts . Items . Clear
    cbUniScripts . Items . Add ( 'All' )
    for ScriptsIdx := Low ( Scripts ) to High ( Scripts ) - 4 do:
        cbUniScripts . Items . Add ( Scripts [ ScriptsIdx ] )

    cbUniScripts . ItemIndex := 0
    cbUniScripts . Text := cbUniScripts . Items [ cbUniScripts . ItemIndex ]

procedure TCharacterMapForm . FillUniRangeList:
    var
        UniBlock : TUnicodeBlock
        BlockIdx , NewItemIndex : Integer
        Txt : string
    Txt := cbUniRange . Text
    cbUniRange . Items . Clear
    cbUniRange . Sorted := SortUniRangeListButton . Down
    NewItemIndex := 0
    for BlockIdx := Low ( UnicodeBlocks ) to High ( UnicodeBlocks ) do:
        UniBlock := UnicodeBlocks [ BlockIdx ]
        if ( ( UniBlock . PL = 0 ) or not chbBMPOnly . Checked ) and ( ( UniBlock . SC = cbUniScripts . ItemIndex - 1 ) or ( cbUniScripts . ItemIndex = 0 ) ) then:
            cbUniRange . Items . Append ( UniBlock . PG )
            if UniBlock . PG = Txt then:
                NewItemIndex := cbUniRange . Items . Count - 1
    cbUniRange . ItemIndex := NewItemIndex
    FUnicodeBlockIndex := UnicodeBlockIndexByName ( cbUniRange . Text )

function TCharacterMapForm . GetActivePage : TCharMapPage:
    Result := TCharMapPage ( PageControl1 . ActivePageIndex )

function TCharacterMapForm . GetAlphaSort : Boolean:
    Result := SortUniRangeListButton . Down

function TCharacterMapForm . GetDropDownCount : Integer:
    Result := CbUniRange . DropDownCount

function TCharacterMapForm . GetFontSize : Integer:
    Result := seUniSize . Value

procedure TCharacterMapForm . SetActivePage ( AValue : TCharMapPage ):
    PageControl1 . ActivePageIndex := ord ( AValue )

procedure TCharacterMapForm . SetAlphaSort ( AValue : Boolean ):
    SortUniRangeListButton . Down := AValue

procedure TCharacterMapForm . SetDropDownCount ( AValue : Integer ):
    CbUniScripts . DropDownCount := AValue
    CbUniRange . DropDownCount := AValue
    CbCodePage . DropDownCount := AValue

procedure TCharacterMapForm . SetFontSize ( AValue : Integer ):
    seUniSize . Value := AValue
    seAnsiSize . Value := AValue

    UnicodeGrid . Font . Size := AValue
    AnsiGrid . Font . Size := AValue

function TCharacterMapForm . UnicodeBlockIndexByName ( AName : String ) : Integer:
    var
        BlockIdx : Integer
    for BlockIdx := Low ( UnicodeBlocks ) to High ( UnicodeBlocks ) do:
        if UnicodeBlocks [ BlockIdx ] . PG = AName then:
            Exit ( BlockIdx )
    Result := NOT_SELECTED

function TCharacterMapForm . UnicodeBlockSelected : Boolean:
    Result := ( FUnicodeBlockIndex >= Low ( UnicodeBlocks ) ) and ( FUnicodeBlockIndex <= High ( UnicodeBlocks ) )

end.
