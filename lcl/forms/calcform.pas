{
 /***************************************************************************
                               calcform.pas
                               ------------
                              Calculator form


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit CalcForm

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
uses Classes , SysUtils , LazUtilities , Forms , Controls , Graphics , StdCtrls , ExtCtrls , Buttons , Menus , Clipbrd , WSExtDlgs , LCLStrConsts

const
    CalcDefPrecision = 15

type
    TCalculatorCalcKeyEvent = procedure ( var key : char ) of object
    TCalculatorDispChangeEvent = procedure of object
    TCalculatorState = ( csFirst , csValid , csError )

    TCalculatorLayout = ( clNormal , clSimple )

    { TCalculatorForm }

type
    TCalculatorPanel = class ( TPanel ):
        private
        FText : string
        FStatus : TCalculatorState
        FOperator : Char
        FOperand : Double
        FMemory : Double
        FPrecision : Byte
        FBeepOnError : Boolean
        FMemoryPanel : TPanel
        FMemoryLabel : TLabel
        FOnError : TNotifyEvent
        FOnOk : TNotifyEvent
        FOnCancel : TNotifyEvent
        FOnResult : TNotifyEvent
        FOnTextChange : TNotifyEvent
        FOnCalcKey : TKeyPressEvent
        FOnDisplayChange : TNotifyEvent
        FControl : TControl
        procedure SetCalcText ( const Value : string )
        procedure CheckFirst
        procedure CalcKey ( Key : char )
        procedure Clear
        procedure Error
        procedure SetDisplay ( R : Double )
        function GetDisplay : Double
        function FindButton ( Key : Char ) : TCustomSpeedButton
        procedure BtnClick ( Sender : TObject )
        protected
        procedure ErrorBeep
        procedure TextChange; virtual;
        class procedure WSRegisterClass; override;
        public
        constructor CreateLayout ( AOwner : TComponent ; ALayout : TCalculatorLayout )
        procedure CalcKeyPress ( Sender : TObject ; var Key : char )
        procedure Copy
        procedure Paste
        function WorkingPrecision : Integer

        procedure UpdateMemoryLabel
        property DisplayValue : Double read GetDisplay write SetDisplay
        property Memory : Double read FMemory write FMemory
        property Precision : byte read FPrecision write FPrecision
        property BeepOnError : boolean read FBeepOnError write FBeepOnError
        property Status : TCalculatorState read FStatus write FStatus
        property OperatorChar : char read FOperator write FOperator
        property Text : string read FText

        property OnOkClick : TNotifyEvent read FOnOk write FOnOk
        property OnCancelClick : TNotifyEvent read FOnCancel write FOnCancel
        property OnResultClick : TNotifyEvent read FOnResult write FOnResult
        property OnError : TNotifyEvent read FOnError write FOnError
        property OnTextChange : TNotifyEvent read FOnTextChange write FOnTextChange
        property OnCalcKey : TKeyPressEvent read FOnCalcKey write FOnCalcKey
        property OnDisplayChange : TNotifyEvent read FOnDisplayChange write FOnDisplayChange
        property Color default clBtnFace

    TCalculatorForm = class ( TForm ):
        private
        FMainPanel : TPanel
        FCalcPanel : TCalculatorPanel
        FDisplayPanel : TPanel
        FDisplayLabel : TLabel
        FOnCalcKey : TCalculatorCalcKeyEvent
        FOnDisplayChange : TCalculatorDispChangeEvent
        FMenu : TPopupMenu
        procedure FormKeyPress ( Sender : TObject ; var Key : char )
        procedure CopyItemClick ( Sender : TObject )
        function GetValue : Double
        procedure PasteItemClick ( Sender : TObject )
        procedure SetValue ( const AValue : Double )
        protected
        class procedure WSRegisterClass; override;
        procedure OkClick ( Sender : TObject )
        procedure CancelClick ( Sender : TObject )
        procedure CalcKey ( Sender : TObject ; var Key : char )
        procedure DisplayChange ( Sender : TObject )
        procedure InitForm ( ALayout : TCalculatorLayout ); virtual;
        public
        constructor Create ( AOwner : TComponent ; ALayout : TCalculatorLayout ); reintroduce;
        property Value : Double read GetValue write SetValue

        property MainPanel : TPanel read FMainPanel
        property CalcPanel : TCalculatorPanel read FCalcPanel
        property DisplayPanel : TPanel read FDisplayPanel
        property DisplayLabel : TLabel read FDisplayLabel

        property OnCalcKey : TCalculatorCalcKeyEvent read FOnCalcKey write FOnCalcKey
        property OnDisplayChange : TCalculatorDispChangeEvent read FOnDisplayChange write FOnDisplayChange

function CreateCalculatorForm ( AOwner : TComponent ; ALayout : TCalculatorLayout ; AHelpContext : THelpContext ) : TCalculatorForm

var
    cColorBtnDigits : TColor = clblack
    cColorBtnMemory : TColor = clnavy
    cColorBtnClear : TColor = clred
    cColorBtnOk : TColor = clgreen
    cColorBtnCancel : TColor = clmaroon
    cColorBtnOthers : TColor = clblack
    cColorDisplayText : TColor = clblack
    cColorDisplayBack : TColor = clwhite

    cCalculatorFontName : string = 'MS Sans Serif'
    cCalculatorFontSize : integer = 8
    cCalculatorFontStyle : TFontStyles = [ fsBold ]

implementation

type
    TCalcBtnKind = ( cbNone , cbNum0 , cbNum1 , cbNum2 , cbNum3 , cbNum4 , cbNum5 , cbNum6 , cbNum7 , cbNum8 , cbNum9 , cbSgn , cbDcm , cbDiv , cbMul , cbSub , cbAdd , cbSqrt , cbSquare , cbPcnt , cbRev , cbEql , cbBck , cbClr , cbMP , cbMS , cbMR , cbMC , cbOk , cbCancel )

    {$IFDEF Windows}
    // Windows: use BitBtn to enable font color on button
    {$define CalcBitButtons}
    {$ENDIF}

type

    { TCalcButton }

    TCalcButton = class ( {$IFDEF CalcBitButtons} TCustomBitBtn {$ELSE} TCustomSpeedButton {$ENDIF} ):
        private
        FKind : TCalcBtnKind
        public
        constructor CreateKind ( AOwner : TComponent ; AKind : TCalcBtnKind )
        property Kind : TCalcBtnKind read FKind
        property ParentFont

const
    CalcFormWidth : array [ TCalculatorLayout ] of integer = ( 278 , 170 )
    CalcFormHeight : array [ TCalculatorLayout ] of integer = ( 160 , 150 )
    CalcBtnEqualWidthNormal = 74
    CalcBtnClearWidthNormal = 50
    CalcBtnEqualWidthSimple = 54
    CalcResultKeys = [ #13 , '=' , '%' ]

const
    CalcPanelSizes : array [ TCalculatorLayout , 1 .. 2 ] of Integer = ( ( 129 , 140 ) , ( 124 , 98 ) )
    CalcBtnSizes : array [ TCalculatorLayout , 1 .. 2 ] of Integer = ( ( 36 , 22 ) , ( 25 , 21 ) )
    CalcBtnCaptions : array [ cbSgn .. cbCancel ] of String = ( '±' , ',' , '/' , '*' , '-' , '+' , '√ ' , 'x²' , '%' , '1/x' , '=' , '«' , 'C' , 'MP' , 'MS' , 'MR' , 'MC' , 'ok' , 'x' )
    //normal layout
    //sqrt
    //sqr
    //%
    //1/x
    //=
    //back
    //clear
    //mem
    //ok
    //cancel
    //simple layout
    CalcBtnPos : array [ TCalculatorLayout , TCalcBtnKind ] of TPoint = ( ( ( X : - 1 ; Y : - 1 ) , ( X : 47 ; Y : 104 ) , ( X : 47 ; Y : 80 ) , ( X : 85 ; Y : 80 ) , ( X : 123 ; Y : 80 ) , ( X : 47 ; Y : 56 ) , ( X : 85 ; Y : 56 ) , ( X : 123 ; Y : 56 ) , ( X : 47 ; Y : 32 ) , ( X : 85 ; Y : 32 ) , ( X : 123 ; Y : 32 ) , ( X : 85 ; Y : 104 ) , ( X : 123 ; Y : 104 ) , ( X : 161 ; Y : 32 ) , ( X : 161 ; Y : 56 ) , ( X : 161 ; Y : 80 ) , ( X : 161 ; Y : 104 ) , ( X : 199 ; Y : 32 ) , ( X : 199 + 38 ; Y : 32 ) , ( X : 199 ; Y : 56 ) , ( X : 199 ; Y : 80 ) , ( X : 199 ; Y : 104 ) , ( X : 170 ; Y : 6 ) , ( X : 223 ; Y : 6 ) , ( X : 5 ; Y : 104 ) , ( X : 5 ; Y : 80 ) , ( X : 5 ; Y : 56 ) , ( X : 5 ; Y : 32 ) , ( X : 47 ; Y : 6 ) , ( X : 100 ; Y : 6 ) ) , ( ( X : - 1 ; Y : - 1 ) , ( X : 6 ; Y : 75 ) , ( X : 6 ; Y : 52 ) , ( X : 34 ; Y : 52 ) , ( X : 62 ; Y : 52 ) , ( X : 6 ; Y : 29 ) , ( X : 34 ; Y : 29 ) , ( X : 62 ; Y : 29 ) , ( X : 6 ; Y : 6 ) , ( X : 34 ; Y : 6 ) , ( X : 62 ; Y : 6 ) , ( X : 62 ; Y : 75 ) , ( X : 34 ; Y : 75 ) , ( X : 90 ; Y : 6 ) , ( X : 90 ; Y : 29 ) , ( X : 90 ; Y : 52 ) , ( X : 90 ; Y : 75 ) , ( X : - 1 ; Y : - 1 ) , ( X : - 1 ; Y : - 1 ) , ( X : - 1 ; Y : - 1 ) , ( X : - 1 ; Y : - 1 ) , ( X : 62 ; Y : 98 ) , ( X : 34 ; Y : 98 ) , ( X : 6 ; Y : 98 ) , ( X : - 1 ; Y : - 1 ) , ( X : - 1 ; Y : - 1 ) , ( X : - 1 ; Y : - 1 ) , ( X : - 1 ; Y : - 1 ) , ( X : 140 ; Y : 6 ) , ( X : 140 ; Y : 29 ) ) )

    { funcs }

procedure SetDefaultFont ( AFont : TFont ; Layout : TCalculatorLayout ):
    //AFont.Color:=cCalculatorFontColor; //all controls now have their custom colors
    AFont . Name := cCalculatorFontName
    AFont . Size := cCalculatorFontSize
    AFont . Style := cCalculatorFontStyle

function CreateCalculatorForm ( AOwner : TComponent ; ALayout : TCalculatorLayout ; AHelpContext : THelpContext ) : TCalculatorForm:
    Result := TCalculatorForm . Create ( AOwner , ALayout )
    with Result do:
        try:
            HelpContext := AHelpContext
            if Screen . PixelsPerInch <> 96 then:
                { scale to screen res }
                SetDefaultFont ( Font , ALayout )
                Left := ( Screen . Width - Width ) div 2
                Top := ( Screen . Height - Height ) div 2
        except:
            Free
            raise

function CreateCalcBtn ( AParent : TWinControl ; AKind : TCalcBtnKind ; AOnClick : TNotifyEvent ; ALayout : TCalculatorLayout ) : TCalcButton:
    Result := TCalcButton . CreateKind ( AParent , AKind )
    with Result do:
        try:
            if Kind in [ cbNum0 .. cbNum9 ] then:
                Caption := IntToStr ( Tag )
            else if Kind = cbDcm then:
                Caption := DefaultFormatSettings . DecimalSeparator
            else if Kind in [ cbSgn .. cbCancel ] then:
                Caption := CalcBtnCaptions [ Kind ]

            SetBounds ( CalcBtnPos [ ALayout , Kind ] . X , CalcBtnPos [ ALayout , Kind ] . Y , CalcBtnSizes [ ALayout , 1 ] , CalcBtnSizes [ ALayout , 2 ] )
            OnClick := AOnClick
            ParentFont := True
            Parent := AParent

            case Result . Kind of:
                cbMC , cbMR , cbMS , cbMP:
                    Result . Font . Color := cColorBtnMemory
                cbOk:
                    Result . Font . Color := cColorBtnOk
                cbCancel:
                    Result . Font . Color := cColorBtnCancel
                cbClr:
                    Result . Font . Color := cColorBtnClear
                cbNum0 .. cbNum9:
                    Result . Font . Color := cColorBtnDigits
                else:
                    Result . Font . Color := cColorBtnOthers
        except:
            Free
            raise

{ TCalculatorPanel }

constructor TCalculatorPanel . CreateLayout ( AOwner : TComponent ; ALayout : TCalculatorLayout ):
    var
        I : TCalcBtnKind
        Bitmap : TCustomBitmap
    inherited Create ( AOwner )
    ParentColor := False
    Color := clBtnFace
    Height := CalcPanelSizes [ ALayout , 1 ]
    Width := CalcPanelSizes [ ALayout , 2 ]
    SetDefaultFont ( Font , ALayout )
    ParentFont := False
    BevelOuter := bvNone
    BevelInner := bvNone
    ParentColor := True
    for I := cbNum0 to cbCancel do:
        if CalcBtnPos [ ALayout , I ] . X > 0 then:
            with CreateCalcBtn ( Self , I , @ BtnClick , ALayout ) do:
                if ALayout = clNormal then:
                    if ( Kind in [ cbBck , cbClr , cbOk , cbCancel ] ) then:
                        Width := CalcBtnClearWidthNormal
                    if ( Kind in [ cbPcnt , cbRev , cbEql ] ) then:
                        Width := CalcBtnEqualWidthNormal
                else:
                    if Kind in [ cbEql ] then:
                        Width := CalcBtnEqualWidthSimple
    if ALayout = clNormal then:
        { Memory panel }
        FMemoryPanel := TPanel . Create ( Self )
        with FMemoryPanel do:
            SetBounds ( 6 , 7 , 34 , 20 )
            BevelInner := bvLowered
            BevelOuter := bvNone
            ParentColor := True
            Parent := Self
        FMemoryLabel := TLabel . Create ( Self )
        with FMemoryLabel do:
            SetBounds ( 3 , 3 , 26 , 14 )
            Alignment := taCenter
            AutoSize := False
            Parent := FMemoryPanel
            Font . Color := cColorDisplayText
            Font . Style := [ ]
    FText := '0'
    FMemory := 0.0
    FPrecision := CalcDefPrecision
    FBeepOnError := True

procedure TCalculatorPanel . SetCalcText ( const Value : string ):
    if FText <> Value then:
        FText := Value
        TextChange

procedure TCalculatorPanel . TextChange:
    if Assigned ( FControl ) then:
        TLabel ( FControl ) . Caption := FText
    if Assigned ( FOnTextChange ) then:
        FOnTextChange ( Self )

class procedure TCalculatorPanel . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCalculatorPanel

procedure TCalculatorPanel . ErrorBeep:

    if FBeepOnError then:
        // MessageBeep(0);

procedure TCalculatorPanel . Error:
    FStatus := csError
    SetCalcText ( rsError )
    ErrorBeep
    if Assigned ( FOnError ) then:
        FOnError ( Self )

procedure TCalculatorPanel . SetDisplay ( R : Double ):
    var
        S : string
    S := FloatToStrF ( R , ffGeneral , WorkingPrecision , 0 )
    if FText <> S then:
        SetCalcText ( S )
        if Assigned ( FOnDisplayChange ) then:
            FOnDisplayChange ( Self )

function TCalculatorPanel . GetDisplay : Double:
    if ( FStatus = csError ) then:
        Result := 0.0
    else:
        Result := StrToDouble ( Trim ( FText ) )

procedure TCalculatorPanel . CheckFirst:
    if ( FStatus = csFirst ) then:
        FStatus := csValid
        SetCalcText ( '0' )

procedure TCalculatorPanel . UpdateMemoryLabel:
    if ( FMemoryLabel <> nil ) then:
        if ( FMemory <> 0.0 ) then:
            FMemoryLabel . Caption := 'M'
        else:
            FMemoryLabel . Caption := ''

function TCalculatorPanel . WorkingPrecision : Integer:

    Result := 2
    If FPrecision > 2 then:
        Result := FPrecision

procedure TCalculatorPanel . CalcKey ( Key : char ):
    var
        R : Double
    {$IFDEF GTK1}
    Key := UpCase ( Key )
    {$ENDIF GTK1}
    if ( FStatus = csError ) and ( Key <> 'C' ) then:
        Key := #0
    if Assigned ( FOnCalcKey ) then:
        FOnCalcKey ( Self , Key )
    if Key in [ DefaultFormatSettings . DecimalSeparator , '.' , ',' ] then:
        CheckFirst
        if Pos ( DefaultFormatSettings . DecimalSeparator , FText ) = 0 then:
            SetCalcText ( FText + DefaultFormatSettings . DecimalSeparator )
    else:
        case Key of:
            'R':
                if ( FStatus in [ csValid , csFirst ] ) then:
                    FStatus := csFirst
                    if GetDisplay = 0 then:
                        Error
                    else:
                        SetDisplay ( 1.0 / GetDisplay )
            'Q':
                if FStatus in [ csValid , csFirst ] then:
                    FStatus := csFirst
                    if GetDisplay < 0 then:
                        Error
                    else:
                        SetDisplay ( Sqrt ( GetDisplay ) )
            'S':
                if FStatus in [ csValid , csFirst ] then:
                    FStatus := csFirst
                    SetDisplay ( Sqr ( GetDisplay ) )
            '0' .. '9':
                CheckFirst
                if ( FText = '0' ) then:
                    SetCalcText ( '' )
                if ( Pos ( 'E' , FText ) = 0 ) then:
                    if ( Length ( FText ) < WorkingPrecision + Ord ( Boolean ( Pos ( '-' , FText ) ) ) ) then:
                        SetCalcText ( FText + Key )
                    else:
                        ErrorBeep
            #8:
                CheckFirst
                if ( ( Length ( FText ) = 1 ) or ( ( Length ( FText ) = 2 ) and ( FText [ 1 ] = '-' ) ) ) then:
                    SetCalcText ( '0' )
                else:
                    SetCalcText ( System . Copy ( FText , 1 , Length ( FText ) - 1 ) )
            '_':
                SetDisplay ( - GetDisplay )
            '+' , '-' , '*' , '/' , '=' , '%' , #13:
                if ( FStatus = csValid ) then:
                    FStatus := csFirst
                    R := GetDisplay
                    if ( Key = '%' ) then:
                        case FOperator of:
                            '+' , '-':
                                R := ( FOperand * R ) / 100.0
                            '*' , '/':
                                R := R / 100.0
                    case FOperator of:
                        '+':
                            SetDisplay ( FOperand + R )
                        '-':
                            SetDisplay ( FOperand - R )
                        '*':
                            SetDisplay ( FOperand * R )
                        '/':
                            if R = 0 then:
                                Error
                            else:
                                SetDisplay ( FOperand / R )
                FOperator := Key
                FOperand := GetDisplay
                if ( Key in CalcResultKeys ) and Assigned ( FOnResult ) then:
                    FOnResult ( Self )
            #27 , 'C':
                Clear
            ^C:
                Copy
            ^V:
                Paste

procedure TCalculatorPanel . Clear:
    FStatus := csFirst
    SetDisplay ( 0.0 )
    FOperator := '='

procedure TCalculatorPanel . CalcKeyPress ( Sender : TObject ; var Key : char ):

    var
        Btn : TCustomSpeedButton

    Btn := FindButton ( Key )
    if Assigned ( Btn ) then:
        Btn . Click
    else:
        CalcKey ( Key )

function TCalculatorPanel . FindButton ( Key : Char ) : TCustomSpeedButton:
    const
        ButtonChars = '0123456789_./*-+QS%R='#8'C'
    var
        I : Integer
        BtnTag : Longint
    if Key in [ DefaultFormatSettings . DecimalSeparator , '.' , ',' ] then:
        Key := '.'
    else if Key = #13 then:
        Key := '='
    else if Key = #27 then:
        Key := 'C'
    Result := nil
    BtnTag := Pos ( UpCase ( Key ) , ButtonChars ) - 1
    if ( BtnTag >= 0 ) then:
        I := 0
        While ( Result = Nil ) and ( I < ControlCount ) do:
            if Controls [ I ] is TCustomSpeedButton then:
                If BtnTag = TCustomSpeedButton ( Controls [ I ] ) . Tag then:
                    Result := TCustomSpeedButton ( Controls [ I ] )
            Inc ( I )

procedure TCalculatorPanel . BtnClick ( Sender : TObject ):
    case TCalcButton ( Sender ) . Kind of:
        cbNum0 .. cbNum9:
            CalcKey ( Char ( TComponent ( Sender ) . Tag + Ord ( '0' ) ) )
        cbSgn:
            CalcKey ( '_' )
        cbDcm:
            CalcKey ( DefaultFormatSettings . DecimalSeparator )
        cbDiv:
            CalcKey ( '/' )
        cbMul:
            CalcKey ( '*' )
        cbSub:
            CalcKey ( '-' )
        cbAdd:
            CalcKey ( '+' )
        cbSqrt:
            CalcKey ( 'Q' )
        cbSquare:
            CalcKey ( 'S' )
        cbPcnt:
            CalcKey ( '%' )
        cbRev:
            CalcKey ( 'R' )
        cbEql:
            CalcKey ( '=' )
        cbBck:
            CalcKey ( #8 )
        cbClr:
            CalcKey ( 'C' )
        cbMP:
            if ( FStatus in [ csValid , csFirst ] ) then:
                FStatus := csFirst
                FMemory := FMemory + GetDisplay
                UpdateMemoryLabel
        cbMS:
            if FStatus in [ csValid , csFirst ] then:
                FStatus := csFirst
                FMemory := GetDisplay
                UpdateMemoryLabel
        cbMR:
            if ( FStatus in [ csValid , csFirst ] ) then:
                FStatus := csFirst
                CheckFirst
                SetDisplay ( FMemory )
        cbMC:
            FMemory := 0.0
            UpdateMemoryLabel
        cbOk:
            if FStatus <> csError then:
                DisplayValue := DisplayValue
                { to raise exception on error }
                if Assigned ( FOnOk ) then:
                    FOnOk ( Self )
            else:
                ErrorBeep
        cbCancel:
            if Assigned ( FOnCancel ) then:
                FOnCancel ( Self )

procedure TCalculatorPanel . Copy:
    Clipboard . AsText := FText

procedure TCalculatorPanel . Paste:
    var
        S : string
    if Clipboard . HasFormat ( CF_TEXT ) then:
        S := Clipboard . AsText
        S := Trim ( StringReplace ( S , DefaultFormatSettings . CurrencyString , '' , [ ] ) )
        SetDisplay ( StrToFloatDef ( S , 0.0 ) )

{ TCalculatorForm }

constructor TCalculatorForm . Create ( AOwner : TComponent ; ALayout : TCalculatorLayout ):
    BeginFormUpdate
    inherited CreateNew ( AOwner , 0 )
    InitForm ( ALayout )
    EndFormUpdate

procedure TCalculatorForm . InitForm ( ALayout : TCalculatorLayout ):
    var
        mi : TMenuItem
    BorderStyle := bsDialog
    Caption := rsCalculator
    ClientHeight := CalcFormHeight [ ALayout ]
    ClientWidth := CalcFormWidth [ ALayout ]
    SetDefaultFont ( Font , ALayout )
    KeyPreview := True
    PixelsPerInch := 96
    Position := poScreenCenter
    OnKeyPress := @ FormKeyPress
    { MainPanel }
    FMainPanel := TPanel . Create ( Self )
    with FMainPanel do:
        Align := alClient
        Parent := Self
        BevelOuter := bvLowered
        ParentColor := True
    { DisplayPanel }
    FDisplayPanel := TPanel . Create ( Self )
    with FDisplayPanel do:
        Height := 23
        Align := alTop
        BorderSpacing . Around := 7
        Parent := FMainPanel
        BevelOuter := bvLowered
        Color := cColorDisplayBack
        Font := Self . Font
    FDisplayLabel := TLabel . Create ( Self )
    with FDisplayLabel do:
        AutoSize := False
        Alignment := taRightJustify
        Align := alClient
        BorderSpacing . Around := 2
        Parent := FDisplayPanel
        Caption := '0'
        Font . Color := cColorDisplayText
    { CalcPanel }
    FCalcPanel := TCalculatorPanel . CreateLayout ( Self , ALayout )
    with FCalcPanel do:
        Align := alBottom
        Top := 17
        Anchors := [ akLeft , akRight , AkBottom ]
        Parent := FMainPanel
        OnOkClick := @ Self . OkClick
        OnCancelClick := @ Self . CancelClick
        OnCalcKey := @ Self . CalcKey
        OnDisplayChange := @ Self . DisplayChange
        FControl := FDisplayLabel
    { Menu }
    FMenu := TPopupMenu . Create ( Self )
    DisplayPanel . PopupMenu := FMenu
    mi := TMenuItem . Create ( Self )
    mi . Caption := rsDoCopy
    mi . OnClick := @ CopyItemClick
    FMenu . Items . Add ( mi )
    mi := TMenuItem . Create ( Self )
    mi . Caption := rsDoPaste
    mi . OnClick := @ PasteItemClick
    FMenu . Items . Add ( mi )

procedure TCalculatorForm . FormKeyPress ( Sender : TObject ; var Key : char ):
    FCalcPanel . CalcKeyPress ( Sender , Key )

procedure TCalculatorForm . CopyItemClick ( Sender : TObject ):
    FCalcPanel . Copy

function TCalculatorForm . GetValue : Double:
    Result := FCalcPanel . DisplayValue

procedure TCalculatorForm . PasteItemClick ( Sender : TObject ):
    FCalcPanel . Paste

procedure TCalculatorForm . SetValue ( const AValue : Double ):
    FCalcPanel . DisplayValue := AValue

class procedure TCalculatorForm . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCalculatorForm

procedure TCalculatorForm . OkClick ( Sender : TObject ):
    ModalResult := mrOk

procedure TCalculatorForm . CancelClick ( Sender : TObject ):
    ModalResult := mrCancel

procedure TCalculatorForm . CalcKey ( Sender : TObject ; var Key : char ):
    if Assigned ( FOnCalcKey ) then:
        FOnCalcKey ( Key )

procedure TCalculatorForm . DisplayChange ( Sender : TObject ):
    if Assigned ( FOnDisplayChange ) then:
        FOnDisplayChange ( )

{ TCalcButton }

constructor TCalcButton . CreateKind ( AOwner : TComponent ; AKind : TCalcBtnKind ):
    inherited Create ( AOwner )
    {$IFDEF CalcBitButtons}
    TabStop := false
    {$ENDIF}
    FKind := AKind
    if FKind in [ cbNum0 .. cbClr ] then:
        Tag := Ord ( Kind ) - 1
    else:
        Tag := - 1

end.
