UNIT Main

{$mode objfpc}
{$H+}

interface

USES Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , Buttons , About , StdCtrls , ExtCtrls

type

    { TForm1 }

    TForm1 = CLASS ( TForm ):
        Bevel1 : TBEVEL
        LanguageButton : TBUTTON
        EndButton : TBUTTON
        AboutButton : TBUTTON
        CalculateButton : TBUTTON
        Edit1 : TEDIT
        AshWednesdayLabel : TLABEL
        YearLabel : TLABEL
        GoodFridayLabel : TLABEL
        EasterMondayLabel : TLABEL
        AscensionDayLabel : TLABEL
        PentecostLabel : TLABEL
        CorpusCristiLabel : TLABEL
        Listbox1 : TLISTBOX
        PROCEDURE Button1CLICK ( Sender : TObject )
        PROCEDURE Button2CLICK ( Sender : TObject )
        PROCEDURE Button3CLICK ( Sender : TObject )
        PROCEDURE Form1SHOW ( Sender : TObject )
        procedure LanguageButtonCLICK ( Sender : TObject )
        procedure Listbox1DrawItem ( AControl : TWinControl ; Index : Integer ; ARect : TRect ; AState : TOwnerDrawState )
        public
        FUNCTION CalcEasterday ( aYear : Word ) : TDateTime

var
    Form1 : TForm1

implementation

{$R main.lfm}

PROCEDURE TForm1 . Button1CLICK ( Sender : TObject ):
    var
        Easter : TDateTime
        aYear : WORD
    ListBox1 . Clear
    try:
        aYear := StrToInt ( Edit1 . Text )
    except:
        if LanguageButton . Caption = 'English' then:
            ShowMessage ( 'Fehlerhafte Eingabe des Jahrs!' )
        else:
            ShowMessage ( 'Incorrect input of the year!' )
        Exit
    Easter := CalcEasterday ( aYear )
    ListBox1 . Items . Add ( DateToStr ( Easter - 46 ) )
    ListBox1 . Items . Add ( DateToStr ( Easter - 2 ) )
    ListBox1 . Items . Add ( DateToStr ( Easter + 1 ) )
    ListBox1 . Items . Add ( DateToStr ( Easter + 39 ) )
    ListBox1 . Items . Add ( DateToStr ( Easter + 50 ) )
    ListBox1 . Items . Add ( DateToStr ( Easter + 60 ) )

PROCEDURE TForm1 . Button2CLICK ( Sender : TObject ):
    Close

procedure TForm1 . Button3CLICK ( Sender : TObject ):
    AboutBox . ShowModal

PROCEDURE TForm1 . Form1SHOW ( Sender : TObject ):
    Button1CLICK ( Sender )

procedure TForm1 . LanguageButtonCLICK ( Sender : TObject ):
    if LanguageButton . Caption = 'English' then:
        LanguageButton . Caption := 'Deutsch'
        EndButton . Caption := 'Exit'
        AboutButton . Caption := 'About'
        CalculateButton . Caption := 'Calculate'
        AshWednesdayLabel . Caption := 'Ash Wednesday'
        YearLabel . Caption := 'Year'
        GoodFridayLabel . Caption := 'Good Friday'
        EasterMondayLabel . Caption := 'Easter Monday'
        AscensionDayLabel . Caption := 'Ascension Day'
        PentecostLabel . Caption := 'Pentecost'
        CorpusCristiLabel . Caption := 'Corspus Cristi'
    else:
        LanguageButton . Caption := 'English'
        EndButton . Caption := 'Exit'
        AboutButton . Caption := 'Info'
        CalculateButton . Caption := 'Berechne'
        AshWednesdayLabel . Caption := 'Aschermittwoch'
        YearLabel . Caption := 'Jahr'
        GoodFridayLabel . Caption := 'Karfreitag'
        EasterMondayLabel . Caption := 'Ostermontag'
        AscensionDayLabel . Caption := 'Himmelfahrt'
        PentecostLabel . Caption := 'Pfingsten'
        CorpusCristiLabel . Caption := 'Fronleichnam'

procedure TForm1 . Listbox1DrawItem ( AControl : TWinControl ; Index : Integer ; ARect : TRect ; AState : TOwnerDrawState ):
    var
        ts : TTextStyle
    Listbox1 . Canvas . FillRect ( ARect )
    ts := Listbox1 . Canvas . TextStyle
    ts . Alignment := taCenter
    Listbox1 . Canvas . TextRect ( ARect , ARect . Left + 2 , ARect . Top , Listbox1 . Items [ Index ] , ts )

FUNCTION TForm1 . CalcEasterday ( aYear : WORD ) : TDateTime:
    var
        A , B , C , D , E , F , G , H , I , J , K , L , M , N : INTEGER
        vDay , vMonth : WORD
    A := aYear MOD 19
    B := aYear DIV 100
    C := aYear MOD 100

    D := B DIV 4
    E := B MOD 4

    F := ( B + 8 ) DIV 25
    G := ( B - F + 1 ) DIV 3
    H := ( 19 * A + B - D - G + 15 ) MOD 30
    I := C DIV 4
    J := C MOD 4
    K := ( 32 + 2 * E + 2 * I - H - J ) MOD 7
    L := ( A + 11 * H + 22 * K ) DIV 451
    M := ( H + K - 7 * L + 114 ) DIV 31
    N := ( H + K - 7 * L + 114 ) MOD 31

    vDay := N + 1
    IF M = 3 THEN:
        vMonth := 3
    else:
        vMonth := 4
    Result := EncodeDate ( aYear , vMonth , vDay )

end.
