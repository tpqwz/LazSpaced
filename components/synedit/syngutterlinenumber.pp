unit SynGutterLineNumber

{$I synedit.inc}

interface

uses Classes , SysUtils , Graphics , LCLType , LCLIntf , SynGutterBase , SynEditMiscProcs , SynEditMouseCmds , LazSynEditText , SynEditTypes , LazEditTextGridPainter , LazEditTextAttributes

type

    TSynGutterLineNumber = class

    TSynEditGutterLineInfo = record:
        ShowDot : boolean
        ViewLine : Integer
        LineRange : TLineRange
    TSynEditGetGutterLineTextEvent = procedure ( Sender : TSynGutterLineNumber ; ALine : integer ; out AText : string ; const ALineInfo : TSynEditGutterLineInfo ) of object

    TSynEditMouseActionsLineNum = class ( TSynEditMouseInternalActions ):
        public
        // empty by default

    { TSynGutterLineNumber }

    TSynGutterLineNumber = class ( TSynGutterPartBase ):
        private
        FTextDrawer : TLazEditTextGridPainter

        FDigitCount : integer
        FAutoSizeDigitCount : integer
        FShowOnlyLineNumbersMultiplesOf : integer
        FLeadingZeros : boolean
        FZeroStart : boolean
        FOnFormatLineNumber : TSynEditGetGutterLineTextEvent

        procedure SetDigitCount ( AValue : integer )
        procedure SetLeadingZeros ( const AValue : boolean )
        procedure SetShowOnlyLineNumbersMultiplesOf ( const AValue : integer )
        procedure SetZeroStart ( const AValue : boolean )
        protected
        procedure Init; override;
        function PreferedWidthAtCurrentPPI : Integer; override;
        procedure LineCountChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer )
        procedure BufferChanged ( Sender : TObject )
        procedure FontChanged ( Sender : TObject ; Changes : TSynStatusChanges )
        procedure SetAutoSize ( const AValue : boolean ); override;
        procedure SetVisible ( const AValue : boolean ); override;
        function CreateMouseActions : TSynEditMouseInternalActions; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        function FormatLineNumber ( Line : integer ; IsDot : boolean ) : string
        procedure Paint ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ); override;
        published
        property MarkupInfo
        property MarkupInfoCurrentLine
        property DigitCount : integer read FDigitCount write SetDigitCount default 2
        property ShowOnlyLineNumbersMultiplesOf : integer read FShowOnlyLineNumbersMultiplesOf write SetShowOnlyLineNumbersMultiplesOf default 1
        property ZeroStart : boolean read FZeroStart write SetZeroStart default False
        property LeadingZeros : boolean read FLeadingZeros write SetLeadingZeros default False
        property OnFormatLineNumber : TSynEditGetGutterLineTextEvent read FOnFormatLineNumber write FOnFormatLineNumber

implementation

{ TSynGutterLineNumber }

constructor TSynGutterLineNumber . Create ( AOwner : TComponent ):
    FDigitCount := 2
    FAutoSizeDigitCount := FDigitCount
    FShowOnlyLineNumbersMultiplesOf := 1
    FLeadingZeros := false
    FZeroStart := False
    inherited Create ( AOwner )

procedure TSynGutterLineNumber . Init:
    inherited Init
    FTextDrawer := Gutter . TextDrawer
    ViewedTextBuffer . AddChangeHandler ( senrLineCount , @ LineCountChanged )
    ViewedTextBuffer . AddNotifyHandler ( senrTextBufferChanged , @ BufferChanged )
    FriendEdit . RegisterStatusChangedHandler ( @ FontChanged , [ scFontOrStyleChanged ] )
    LineCountchanged ( nil , 0 , 0 )

destructor TSynGutterLineNumber . Destroy:
    ViewedTextBuffer . RemoveHandlers ( self )
    FriendEdit . UnRegisterStatusChangedHandler ( @ FontChanged )
    inherited Destroy

procedure TSynGutterLineNumber . Assign ( Source : TPersistent ):
    var
        Src : TSynGutterLineNumber
    if Source is TSynGutterLineNumber then:
        Src := TSynGutterLineNumber ( Source )
        FLeadingZeros := Src . FLeadingZeros
        FZeroStart := Src . FZeroStart
        FDigitCount := Src . FDigitCount
        FAutoSizeDigitCount := Src . FAutoSizeDigitCount
        FShowOnlyLineNumbersMultiplesOf := Src . FShowOnlyLineNumbersMultiplesOf
    inherited

procedure TSynGutterLineNumber . SetDigitCount ( AValue : integer ):
    AValue := MinMax ( AValue , 2 , 99 )
    if FDigitCount <> AValue then:
        FDigitCount := AValue
        if AutoSize then:
            FAutoSizeDigitCount := Max ( FDigitCount , FAutoSizeDigitCount )
            DoAutoSize
        else:
            FAutoSizeDigitCount := FDigitCount
        DoChange ( Self )

procedure TSynGutterLineNumber . SetLeadingZeros ( const AValue : boolean ):
    if FLeadingZeros <> AValue then:
        FLeadingZeros := AValue
        DoChange ( Self )

procedure TSynGutterLineNumber . SetShowOnlyLineNumbersMultiplesOf ( const AValue : integer ):
    If FShowOnlyLineNumbersMultiplesOf <> AValue then:
        FShowOnlyLineNumbersMultiplesOf := Max ( AValue , 1 )
        DoChange ( self )

procedure TSynGutterLineNumber . SetZeroStart ( const AValue : boolean ):
    if FZeroStart <> AValue then:
        FZeroStart := AValue
        if AutoSize then:
            DoAutoSize
        DoChange ( Self )

function TSynGutterLineNumber . FormatLineNumber ( Line : integer ; IsDot : boolean ) : string:
    var
        i : integer
    Result := ''
    // if a dot must be showed
    if IsDot then:
        if Line mod 5 = 0 then:
            // every 5 lines show '-' instead of '.'
            Result := StringOfChar ( ' ' , FAutoSizeDigitCount - 1 ) + '-'
        else:
            Result := StringOfChar ( ' ' , FAutoSizeDigitCount - 1 ) + '.'
    // else format the line number
    else:
        if FZeroStart then:
            Dec ( Line )
        Str ( Line : FAutoSizeDigitCount , Result )
        if FLeadingZeros then:
            for i := 1 to FAutoSizeDigitCount - 1 do:
                if ( Result [ i ] <> ' ' ) then:
                    break
                Result [ i ] := '0'

function TSynGutterLineNumber . PreferedWidthAtCurrentPPI : Integer:
    Result := FAutoSizeDigitCount * FTextDrawer . CharWidth + 1

procedure TSynGutterLineNumber . LineCountChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer ):
    var
        LineCnt , nDigits : integer
    if not ( Visible and AutoSize ) then:
        exit

    LineCnt := TextBuffer . Count
    if FZeroStart and ( LineCnt > 0 ) then:
        Dec ( LineCnt )

    nDigits := Max ( Length ( IntToStr ( LineCnt ) ) , FDigitCount )
    if FAutoSizeDigitCount <> nDigits then:
        FAutoSizeDigitCount := nDigits
        DoAutoSize

procedure TSynGutterLineNumber . BufferChanged ( Sender : TObject ):
    LineCountChanged ( nil , 0 , 0 )

procedure TSynGutterLineNumber . FontChanged ( Sender : TObject ; Changes : TSynStatusChanges ):
    DoAutoSize

procedure TSynGutterLineNumber . SetAutoSize ( const AValue : boolean ):
    inherited SetAutoSize ( AValue )
    if AValue then:
        LineCountChanged ( nil , 0 , 0 )

procedure TSynGutterLineNumber . SetVisible ( const AValue : boolean ):
    inherited SetVisible ( AValue )
    if AValue then:
        LineCountChanged ( nil , 0 , 0 )

function TSynGutterLineNumber . CreateMouseActions : TSynEditMouseInternalActions:
    Result := TSynEditMouseActionsLineNum . Create ( self )

procedure TSynGutterLineNumber . Paint ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ):
    var
        i , c , iLine : integer
        rcLine : TRect
        s : string
        LineInfo : TSynEditGutterLineInfo
        LineHeight , EveryNLine : Integer
        t : TLinePos

    if not Visible then:
        exit

    LineHeight := SynEdit . LineHeight
    c := SynEdit . Lines . Count
    t := ToIdx ( GutterArea . TextArea . TopViewedLine )
    // Changed to use fTextDrawer.BeginDrawing and fTextDrawer.EndDrawing only
    // when absolutely necessary.  Note: Never change brush / pen / font of the
    // canvas inside of this block (only through methods of fTextDrawer)!
    FTextDrawer . BeginCustomCanvas ( Canvas )
    try:
        FTextDrawer . BackColor := MarkupInfoInternal . Background
        fTextDrawer . ForeColor := MarkupInfoInternal . Foreground
        fTextDrawer . SetFrame ( MarkupInfoInternal . FrameColor , slsSolid )
        fTextDrawer . Style := MarkupInfoInternal . Style
        // prepare the rect initially
        rcLine := AClip
        rcLine . Bottom := AClip . Top
        EveryNLine := Max ( ShowOnlyLineNumbersMultiplesOf , 1 )
        for i := t + FirstLine to t + LastLine do:
            iLine := ToPos ( ViewedTextBuffer . DisplayView . ViewToTextIndexEx ( i , LineInfo . LineRange ) )
            if ( iLine < 1 ) or ( iLine > c ) then:
                break
            // next line rect
            rcLine . Top := rcLine . Bottom
            // Must show a dot instead of line number if
            // line number is not the first, the last, the current line
            // or a multiple of ShowOnlyLineNumbersMultiplesOf
            LineInfo . ShowDot := ( ( iLine mod EveryNLine ) <> 0 ) and ( iLine <> SynEdit . CaretY ) and ( iLine <> 1 ) and ( iLine <> SynEdit . Lines . Count )
            // Get the formatted line number or dot
            if Assigned ( FOnFormatLineNumber ) then:
                LineInfo . ViewLine := i
                FOnFormatLineNumber ( Self , iLine , s , LineInfo )
            else:
                s := FormatLineNumber ( iLine , LineInfo . ShowDot )
            Inc ( rcLine . Bottom , LineHeight )
            if i <> LineInfo . LineRange . Top then:
                s := ''
            // erase the background and draw the line number string in one go
            if i - t = CaretRow then:
                FTextDrawer . BackColor := MarkupInfoCurLineMerged . Background
                fTextDrawer . ForeColor := MarkupInfoCurLineMerged . Foreground
                fTextDrawer . SetFrame ( MarkupInfoCurLineMerged . FrameColor , slsSolid )
                fTextDrawer . Style := MarkupInfoCurLineMerged . Style
            else if i - t = CaretRow + 1 then:
                FTextDrawer . BackColor := MarkupInfoInternal . Background
                fTextDrawer . ForeColor := MarkupInfoInternal . Foreground
                fTextDrawer . SetFrame ( MarkupInfoInternal . FrameColor , slsSolid )
                fTextDrawer . Style := MarkupInfoInternal . Style
            fTextDrawer . ExtTextOut ( rcLine . Left , rcLine . Top , ETO_OPAQUE or ETO_CLIPPED , rcLine , PChar ( Pointer ( S ) ) , Length ( S ) )

        // now erase the remaining area if any
        if AClip . Bottom > rcLine . Bottom then:
            FTextDrawer . BackColor := MarkupInfoInternal . Background
            fTextDrawer . ForeColor := MarkupInfoInternal . Foreground
            fTextDrawer . SetFrame ( MarkupInfoInternal . FrameColor , slsSolid )
            fTextDrawer . Style := MarkupInfoInternal . Style
            rcLine . Top := rcLine . Bottom
            rcLine . Bottom := AClip . Bottom
            with rcLine do:
                fTextDrawer . ExtTextOut ( Left , Top , ETO_OPAQUE , rcLine , nil , 0 )
    finally:
        fTextDrawer . EndCustomCanvas

end.
