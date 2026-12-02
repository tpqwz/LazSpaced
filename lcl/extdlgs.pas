{
 /***************************************************************************
                               extdlgs.pas
                               -----------
                Component Library Extended dialogs Controls


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit ExtDlgs

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
uses Types , Classes , SysUtils , LCLType , LCLStrConsts , LCLPlatformDef , InterfaceBase , Controls , Dialogs , Graphics , ExtCtrls , StdCtrls , Forms , Calendar , Buttons , CalcForm , GraphType , FileUtil , LazFileUtils , Masks

type

    { TPreviewFileControl }

    TPreviewFileDialog = class

    TPreviewFileControl = class ( TWinControl ):
        private
        FPreviewFileDialog : TPreviewFileDialog
        protected
        class procedure WSRegisterClass; override;
        class function GetControlClassDefaultSize : TSize; override;
        procedure SetPreviewFileDialog ( const AValue : TPreviewFileDialog )
        procedure CreateParams ( var Params : TCreateParams ); override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        property PreviewFileDialog : TPreviewFileDialog read FPreviewFileDialog write SetPreviewFileDialog

    { TPreviewFileDialog }

    TPreviewFileDialog = class ( TOpenDialog ):
        private
        FPreviewFileControl : TPreviewFileControl
        function GetPreviewFileControl : TPreviewFileControl
        protected
        class procedure WSRegisterClass; override;
        procedure CreatePreviewControl; virtual;
        procedure InitPreviewControl; virtual;
        function DoExecute : boolean; override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        property PreviewFileControl : TPreviewFileControl read GetPreviewFileControl

    { TOpenPictureDialog }

const
    DefaultOpenDialogPictureOptions = DefaultOpenDialogOptions + [ ofAutoPreview ]

type

    TOpenPictureDialog = class ( TPreviewFileDialog ):
        private
        FDefaultFilter : string
        FImageCtrl : TImage
        FPictureGroupBox : TGroupBox
        FPreviewFilename : string
        protected
        class procedure WSRegisterClass; override;
        function IsFilterStored : Boolean; virtual;
        property ImageCtrl : TImage read FImageCtrl
        property PictureGroupBox : TGroupBox read FPictureGroupBox
        procedure InitPreviewControl; override;
        procedure ClearPreview; virtual;
        procedure UpdatePreview; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        procedure DoClose; override;
        procedure DoSelectionChange; override;
        procedure DoShow; override;
        function GetFilterExt : String
        property DefaultFilter : string read FDefaultFilter
        published
        property Filter stored IsFilterStored
        property Options default DefaultOpenDialogPictureOptions

    { TSavePictureDialog }

    TSavePictureDialog = class ( TOpenPictureDialog ):
        protected
        class procedure WSRegisterClass; override;
        function DefaultTitle : string; override;
        public
        constructor Create ( TheOwner : TComponent ); override;

    { TExtCommonDialog }

    // A common base class for custom drawn dialogs (Calculator and Calendar).
    TExtCommonDialog = class ( TCommonDialog ):
        private
        FDialogPosition : TPosition
        FLeft : Integer
        FTop : Integer
        FDlgForm : TCustomForm
        protected
        function GetLeft : Integer; virtual;
        function GetHeight : Integer; override;
        function GetTop : Integer; virtual;
        function GetWidth : Integer; override;
        procedure SetLeft ( AValue : Integer ); virtual;
        procedure SetTop ( AValue : Integer ); virtual;
        property DlgForm : TCustomForm read FDlgForm write FDlgForm
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        property Left : Integer read GetLeft write SetLeft
        property Top : Integer read GetTop write SetTop
        published
        property DialogPosition : TPosition read FDialogPosition write FDialogPosition default poMainFormCenter

    { TCalculatorDialog }

    TCalculatorDialog = class ( TExtCommonDialog ):
        private
        FLayout : TCalculatorLayout
        FValue : Double
        FMemory : Double
        FPrecision : Byte
        FBeepOnError : Boolean
        FOnChange : TNotifyEvent
        FOnCalcKey : TKeyPressEvent
        FOnDisplayChange : TNotifyEvent
        FDialogScale : integer
        FColorBtnDigits , FColorBtnOthers , FColorBtnMemory , FColorBtnOk , FColorBtnCancel , FColorBtnClear , FColorDisplayText , FColorDisplayBack : TColor
        function GetDisplay : Double
        procedure SetDialogScale ( AValue : integer )
        protected
        class procedure WSRegisterClass; override;
        procedure OnDialogClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure OnDialogShow ( Sender : TObject )
        procedure OnDialogCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure Change; virtual;
        procedure CalcKey ( var Key : char ); virtual;
        function DefaultTitle : string; override;
        procedure DisplayChange; virtual;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function Execute : Boolean; override;
        property CalcDisplay : Double read GetDisplay
        property Memory : Double read FMemory
        published
        property BeepOnError : Boolean read FBeepOnError write FBeepOnError default True
        property CalculatorLayout : TCalculatorLayout read FLayout write FLayout default clNormal
        property Precision : Byte read FPrecision write FPrecision default CalcDefPrecision
        property Title
        property Value : Double read FValue write FValue
        property OnCalcKey : TKeyPressEvent read FOnCalcKey write FOnCalcKey
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        property OnDisplayChange : TNotifyEvent read FOnDisplayChange write FOnDisplayChange
        property DialogScale : integer read FDialogScale write SetDialogScale default 100
        property ColorBtnDigits : TColor read FColorBtnDigits write FColorBtnDigits
        property ColorBtnMemory : TColor read FColorBtnMemory write FColorBtnMemory
        property ColorBtnOk : TColor read FColorBtnOk write FColorBtnOk
        property ColorBtnCancel : TColor read FColorBtnCancel write FColorBtnCancel
        property ColorBtnClear : TColor read FColorBtnClear write FColorBtnClear
        property ColorBtnOthers : TColor read FColorBtnOthers write FColorBtnOthers
        property ColorDisplayText : TColor read FColorDisplayText write FColorDisplayText
        property ColorDisplayBack : TColor read FColorDisplayBack write FColorDisplayBack

    { TCalendarDialog }

    TCalendarDialog = class ( TExtCommonDialog ):
        private
        FDate : TDateTime
        FDayChanged : TNotifyEvent
        FDisplaySettings : TDisplaySettings
        FMonthChanged : TNotifyEvent
        FYearChanged : TNotifyEvent
        FOnChange : TNotifyEvent
        FOKCaption : TCaption
        FCancelCaption : TCaption
        FCalendar : TCalendar
        FFirstDayOfWeek : TCalDayOfWeek
        okButton : TButton
        cancelButton : TButton
        panel : TPanel
        procedure DialogClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure DialogCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure DialogShow ( Sender : TObject )
        procedure CalendarDayChanged ( Sender : TObject )
        procedure CalendarMonthChanged ( Sender : TObject )
        procedure CalendarYearChanged ( Sender : TObject )
        procedure CalendarChange ( Sender : TObject )
        protected
        class procedure WSRegisterClass; override;
        procedure GetNewDate ( Sender : TObject )
        //or onClick
        procedure CalendarDblClick ( Sender : TObject )
        function DefaultTitle : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        function Execute : Boolean; override;
        property Left : Integer read GetLeft write SetLeft
        property Top : Integer read GetTop write SetTop
        published
        property Date : TDateTime read FDate write FDate
        property DisplaySettings : TDisplaySettings read FDisplaySettings write FDisplaySettings default DefaultDisplaySettings
        property FirstDayOfWeek : TCalDayOfWeek read FFirstDayOfWeek write FFirstDayOfWeek default dowDefault
        property OKCaption : TCaption read FOKCaption write FOKCaption
        property CancelCaption : TCaption read FCancelCaption write FCancelCaption

        property OnDayChanged : TNotifyEvent read FDayChanged write FDayChanged
        property OnMonthChanged : TNotifyEvent read FMonthChanged write FMonthChanged
        property OnYearChanged : TNotifyEvent read FYearChanged write FYearChanged
        property OnChange : TNotifyEvent read FOnChange write FOnChange

procedure Register

implementation

//no need as buttons don't have glyphs now
//{$R lcl_calc_images.res}

uses WSExtDlgs , Math

procedure Register:
    RegisterComponents ( 'Dialogs' , [ TOpenPictureDialog , TSavePictureDialog , TCalendarDialog , TCalculatorDialog ] )

{ TPreviewFileControl }

class procedure TPreviewFileControl . WSRegisterClass:
    inherited WSRegisterClass
    RegisterPreviewFileControl

procedure TPreviewFileControl . SetPreviewFileDialog ( const AValue : TPreviewFileDialog ):
    if FPreviewFileDialog = AValue then:
        exit
    FPreviewFileDialog := AValue

procedure TPreviewFileControl . CreateParams ( var Params : TCreateParams ):
    inherited CreateParams ( Params )
    if Params . WndParent = 0 then:
        Params . Style := Params . Style and not WS_CHILD

class function TPreviewFileControl . GetControlClassDefaultSize : TSize:
    Result . CX := 200
    Result . CY := 200

constructor TPreviewFileControl . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FCompStyle := csPreviewFileControl
    SetInitialBounds ( 0 , 0 , GetControlClassDefaultSize . CX , GetControlClassDefaultSize . CY )

{ TPreviewFileDialog }

function TPreviewFileDialog . GetPreviewFileControl : TPreviewFileControl:
    if not Assigned ( fPreviewFileControl ) then:
        Self . CreatePreviewControl
    Result := fPreviewFileControl

class procedure TPreviewFileDialog . WSRegisterClass:
    inherited WSRegisterClass
    RegisterPreviewFileDialog

procedure TPreviewFileDialog . CreatePreviewControl:
    if FPreviewFileControl <> nil then:
        exit
    FPreviewFileControl := TPreviewFileControl . Create ( Self )
    FPreviewFileControl . PreviewFileDialog := Self
    InitPreviewControl

procedure TPreviewFileDialog . InitPreviewControl:
    FPreviewFileControl . Name := 'PreviewFileControl'

function TPreviewFileDialog . DoExecute : boolean:
    CreatePreviewControl
    Result := inherited DoExecute

constructor TPreviewFileDialog . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FCompStyle := csPreviewFileDialog

{ TOpenPictureDialog }

class procedure TOpenPictureDialog . WSRegisterClass:
    inherited WSRegisterClass
    RegisterOpenPictureDialog

function TOpenPictureDialog . IsFilterStored : Boolean:
    Result := ( Filter <> FDefaultFilter )

procedure TOpenPictureDialog . DoClose:
    ClearPreview
    inherited DoClose

procedure TOpenPictureDialog . DoSelectionChange:
    UpdatePreview
    inherited DoSelectionChange

procedure TOpenPictureDialog . DoShow:
    ClearPreview
    inherited DoShow

procedure TOpenPictureDialog . InitPreviewControl:
    inherited InitPreviewControl
    FPictureGroupBox . Parent := PreviewFileControl

procedure TOpenPictureDialog . ClearPreview:
    FPictureGroupBox . Caption := 'None'
    FImageCtrl . Picture := nil

procedure TOpenPictureDialog . UpdatePreview:
    var
        CurFilename : String
        FileIsValid : boolean
    CurFilename := FileName
    if CurFilename = FPreviewFilename then:
        exit

    FPreviewFilename := CurFilename
    FileIsValid := FileExistsUTF8 ( FPreviewFilename ) and ( not DirPathExists ( FPreviewFilename ) ) and FileIsReadable ( FPreviewFilename )
    if FileIsValid and FPictureGroupBox . HandleAllocated then:
        //on e.g. Vista+ this isn't used, so don't load the image
        try:
            FImageCtrl . Picture . LoadFromFile ( FPreviewFilename )
            FPictureGroupBox . Caption := Format ( '(%dx%d)' , [ FImageCtrl . Picture . Width , FImageCtrl . Picture . Height ] )
        except:
            FileIsValid := False
    if not FileIsValid then:
        ClearPreview

constructor TOpenPictureDialog . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    Options := DefaultOpenDialogPictureOptions
    FDefaultFilter := GraphicFilter ( TGraphic ) + '|' + Format ( rsAllFiles , [ GetAllFilesMask , GetAllFilesMask , '' ] )
    Filter := FDefaultFilter

    FPictureGroupBox := TGroupBox . Create ( Self )
    with FPictureGroupBox do:
        Name := 'FPictureGroupBox'
        Align := alClient

    FImageCtrl := TImage . Create ( Self )
    with FImageCtrl do:
        Name := 'FImageCtrl'
        Parent := FPictureGroupBox
        Align := alClient
        Center := true
        Proportional := true

function TOpenPictureDialog . GetFilterExt : String:
    var
        ParsedFilter : TParseStringList
    Result := ''

    ParsedFilter := TParseStringList . Create ( Filter , '|' )
    try:
        if ( FilterIndex > 0 ) and ( FilterIndex * 2 <= ParsedFilter . Count ) then:
            Result := AnsiLowerCase ( ParsedFilter [ FilterIndex * 2 - 1 ] )
            // remove *.*
            if ( Result <> '' ) and ( Result [ 1 ] = '*' ) then:
                Delete ( Result , 1 , 1 )
            if ( Result <> '' ) and ( Result [ 1 ] = '.' ) then:
                Delete ( Result , 1 , 1 )
            if ( Result <> '' ) and ( Result [ 1 ] = '*' ) then:
                Delete ( Result , 1 , 1 )
            // remove all after ;
            if Pos ( ';' , Result ) > 0 then:
                Delete ( Result , Pos ( ';' , Result ) , MaxInt )

        if Result = '' then:
            Result := DefaultExt
    finally:
        ParsedFilter . Free

{ TSavePictureDialog }

class procedure TSavePictureDialog . WSRegisterClass:
    inherited WSRegisterClass
    RegisterSavePictureDialog

function TSavePictureDialog . DefaultTitle : string:
    Result := rsfdFileSaveAs

constructor TSavePictureDialog . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    fCompStyle := csSaveFileDialog

{ ---------------------------------------------------------------------
  Auxiliary
  ---------------------------------------------------------------------}

procedure SetDefaultFont ( AFont : TFont ; Layout : TCalculatorLayout ):

    with AFont do:
        Color := clWindowText
        Name := 'MS Sans Serif'
        Size := 8
        Style := [ fsBold ]

{ TExtCommonDialog }

function TExtCommonDialog . GetLeft : Integer:
    if Assigned ( FDlgForm ) then:
        FLeft := FDlgForm . Left
    Result := FLeft

function TExtCommonDialog . GetHeight : Integer:
    if Assigned ( DlgForm ) then:
        Result := DlgForm . Height
    else:
        Result := inherited GetHeight

function TExtCommonDialog . GetTop : Integer:
    if Assigned ( FDlgForm ) then:
        FTop := FDlgForm . Top
    Result := FTop

function TExtCommonDialog . GetWidth : Integer:
    if Assigned ( DlgForm ) then:
        Result := DlgForm . Width
    else:
        Result := inherited GetWidth

procedure TExtCommonDialog . SetLeft ( AValue : Integer ):
    if Assigned ( FDlgForm ) then:
        FDlgForm . Left := AValue
    FLeft := AValue

procedure TExtCommonDialog . SetTop ( AValue : Integer ):
    if Assigned ( FDlgForm ) then:
        FDlgForm . Top := AValue
    FTop := AValue

constructor TExtCommonDialog . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FDialogPosition := poMainFormCenter
    // Set the initial location on screen.

destructor TExtCommonDialog . Destroy:
    inherited Destroy

{ TCalculatorDialog }

constructor TCalculatorDialog . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FPrecision := CalcDefPrecision
    FBeepOnError := True
    FDialogScale := 100
    FLayout := clNormal

    FColorBtnDigits := cColorBtnDigits
    FColorBtnOthers := cColorBtnOthers
    FColorBtnMemory := cColorBtnMemory
    FColorBtnOk := cColorBtnOk
    FColorBtnCancel := cColorBtnCancel
    FColorBtnClear := cColorBtnClear
    FColorDisplayText := cColorDisplayText
    FColorDisplayBack := cColorDisplayBack

destructor TCalculatorDialog . Destroy:
    FOnChange := nil
    FOnDisplayChange := nil
    inherited Destroy

class procedure TCalculatorDialog . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCalculatorDialog

procedure TCalculatorDialog . OnDialogClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    DoClose

procedure TCalculatorDialog . OnDialogShow ( Sender : TObject ):
    DoShow

procedure TCalculatorDialog . OnDialogCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    UserChoice := DlgForm . ModalResult
    DoCanClose ( CanClose )

function TCalculatorDialog . GetDisplay : Double:
    if Assigned ( DlgForm ) then:
        Result := TCalculatorForm ( DlgForm ) . CalcPanel . DisplayValue
    else:
        Result := FValue

procedure TCalculatorDialog . SetDialogScale ( AValue : integer ):
    const
        cMinSize = 80
        cMaxSize = 400
    if FDialogScale = AValue then:
        Exit
    FDialogScale := Max ( cMinSize , Min ( cMaxSize , AValue ) )

procedure TCalculatorDialog . CalcKey ( var Key : char ):
    if Assigned ( FOnCalcKey ) then:
        FOnCalcKey ( Self , Key )

function TCalculatorDialog . DefaultTitle : string:
    Result := rsCalculator

procedure TCalculatorDialog . DisplayChange:
    if Assigned ( FOnDisplayChange ) then:
        FOnDisplayChange ( Self )

procedure TCalculatorDialog . Change:
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

function TCalculatorDialog . Execute : Boolean:
    var
        CPanel : TCalculatorPanel
    cColorBtnDigits := FColorBtnDigits
    cColorBtnOthers := FColorBtnOthers
    cColorBtnMemory := FColorBtnMemory
    cColorBtnOk := FColorBtnOk
    cColorBtnCancel := FColorBtnCancel
    cColorBtnClear := FColorBtnClear
    cColorDisplayText := FColorDisplayText
    cColorDisplayBack := FColorDisplayBack

    DlgForm := CreateCalculatorForm ( Application , FLayout , HelpContext )
    try:
        ResetShowCloseFlags
        ( DlgForm as TCalculatorForm ) . OnCalcKey := @ Self . CalcKey
        ( DlgForm as TCalculatorForm ) . OnDisplayChange := @ Self . DisplayChange
        ( DlgForm as TCalculatorForm ) . OnShow := @ Self . OnDialogShow
        ( DlgForm as TCalculatorForm ) . OnClose := @ Self . OnDialogClose
        ( DlgForm as TCalculatorForm ) . OnCloseQuery := @ Self . OnDialogCloseQuery

        if FDialogScale <> 100 then:
            DlgForm . ScaleBy ( FDialogScale , 100 )
        if ( csDesigning in ComponentState ) then:
            DlgForm . Position := poScreenCenter
        else:
            DlgForm . Position := DialogPosition
        if ( DlgForm . Position = poDesigned ) then:
            DlgForm . Left := FLeft
            DlgForm . Top := FTop
        else:
            FLeft := DlgForm . Left
            FTop := DlgForm . Top
        CPanel := TCalculatorForm ( DlgForm ) . CalcPanel

        DlgForm . Caption := Title
        CPanel . Memory := FMemory
        CPanel . UpdateMemoryLabel
        If Precision > 2 then:
            CPanel . Precision := Precision
        else:
            CPanel . Precision := 2
        CPanel . BeepOnError := BeepOnError
        if FValue <> 0 then:
            CPanel . DisplayValue := FValue
            CPanel . Status := csFirst
            CPanel . OperatorChar := '='
        Result := ( DlgForm . ShowModal = mrOk )
        FLeft := DlgForm . Left
        FTop := DlgForm . Top
        //update private fields FHeight and FWidth of ancestor
        SetHeight ( DlgForm . Height )
        SetWidth ( DlgForm . Width )
        if Result then:
            FMemory := CPanel . Memory
            if CPanel . DisplayValue <> FValue then:
                FValue := CPanel . DisplayValue
                Change
    finally:
        DlgForm . Free
        DlgForm := nil

{ ---------------------------------------------------------------------
  TCalendarDialog
  ---------------------------------------------------------------------}

{ TCalendarDialog }

constructor TCalendarDialog . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    DisplaySettings := DefaultDisplaySettings
    FirstDayOfWeek := dowDefault
    Date := trunc ( Now )
    OKCaption := rsMbOK
    CancelCaption := rsMbCancel

procedure TCalendarDialog . GetNewDate ( Sender : TObject ):
    //or onClick
    Date := FCalendar . DateTime

procedure TCalendarDialog . CalendarDblClick ( Sender : TObject ):
    var
        CalendarForm : TForm
        P : TPoint
        htRes : TCalendarPart
    P := FCalendar . ScreenToClient ( Mouse . CursorPos )
    //if FCalendar.HitTest(P) in [cpNoWhere, cpDate] then
    htRes := FCalendar . HitTest ( P )
    {(htRes = cpNoWhere) or }
    if ( ( htRes = cpDate ) and ( FCalendar . GetCalendarView = cvMonth ) ) then:
        GetNewDate ( Sender )
        CalendarForm := TForm ( TComponent ( Sender ) . Owner )
        // close the calendar dialog
        CalendarForm . ModalResult := mrOk

function TCalendarDialog . DefaultTitle : string:
    Result := rsPickDate

procedure TCalendarDialog . DialogClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    //if Assigned(OnClose) then OnClose(Self);
    DoClose

procedure TCalendarDialog . DialogCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    //if Assigned(OnCanClose) then OnCanClose(Sender, CanClose);
    if DlgForm . ModalResult = mrOK then:
        UserChoice := mrOk
    else:
        UserChoice := mrCancel
    DoCanClose ( CanClose )

procedure TCalendarDialog . DialogShow ( Sender : TObject ):
    var
        frm : TForm
        NBtnSize , NSpace , NCalSize : integer
    const
        cSpace = 16
        // space between 2 buttons
    // Calendar form size for Cocoa cannot be fixed on WS level
    // see issue 35336
    if WidgetSet . LCLPlatform = lpCocoa then:
        frm := TForm ( Sender )

        okButton . Constraints . MinWidth := 0
        okButton . Constraints . MaxWidth := 0
        cancelButton . Constraints . MinWidth := 0
        cancelButton . Constraints . MaxWidth := 0
        okButton . AutoSize := true
        cancelButton . AutoSize := true
        FCalendar . AutoSize := true

        NBtnSize := Max ( okButton . Width , cancelButton . Width )
        NCalSize := FCalendar . Width
        NSpace := NBtnSize * 2 + cSpace
        NSpace := Max ( NCalSize , NSpace )

        frm . AutoSize := false
        okButton . AutoSize := false
        cancelButton . AutoSize := false

        frm . ClientWidth := NSpace
        panel . Anchors := [ ]
        FCalendar . Align := alNone
        FCalendar . Left := ( NSpace - NCalSize ) div 2
        okButton . Width := NBtnSize
        cancelButton . Width := NBtnSize
        cancelButton . Left := 0
        okButton . Left := frm . ClientWidth - okButton . Width

    DoShow

procedure TCalendarDialog . CalendarDayChanged ( Sender : TObject ):
    GetNewDate ( Self )
    if Assigned ( FDayChanged ) then:
        FDayChanged ( Self )

procedure TCalendarDialog . CalendarMonthChanged ( Sender : TObject ):
    GetNewDate ( Self )
    if Assigned ( FMonthChanged ) then:
        FMonthChanged ( Self )

procedure TCalendarDialog . CalendarYearChanged ( Sender : TObject ):
    GetNewDate ( Self )
    if Assigned ( FYearChanged ) then:
        FYearChanged ( Self )

procedure TCalendarDialog . CalendarChange ( Sender : TObject ):
    //Date already updated in OnCalendarXXXChanged
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

class procedure TCalendarDialog . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCalendarDialog

function TCalendarDialog . Execute : boolean:
    const
        dw = 8
        bbs = 2
    DlgForm := TForm . CreateNew ( Application , 0 )
    try:
        ResetShowCloseFlags
        DlgForm . DisableAlign
        DlgForm . Caption := Title
        if ( csDesigning in ComponentState ) then:
            DlgForm . Position := poScreenCenter
        else:
            DlgForm . Position := DialogPosition
        if ( DlgForm . Position = poDesigned ) then:
            DlgForm . Left := FLeft
            DlgForm . Top := FTop
        else:
            FLeft := DlgForm . Left
            FTop := DlgForm . Top
        DlgForm . BorderStyle := bsDialog
        DlgForm . AutoScroll := false
        DlgForm . AutoSize := true
        DlgForm . OnShow := @ DialogShow
        DlgForm . OnClose := @ DialogClose
        DlgForm . OnCloseQuery := @ DialogCloseQuery

        FCalendar := TCalendar . Create ( DlgForm )
        with FCalendar do:
            Parent := DlgForm
            Align := alTop
            DateTime := Self . Date
            TabStop := True
            DisplaySettings := Self . DisplaySettings
            FirstDayOfWeek := Self . FirstDayOfWeek
            OnDayChanged := @ CalendarDayChanged
            OnMonthChanged := @ CalendarMonthChanged
            OnYearChanged := @ CalendarYearChanged
            OnChange := @ CalendarChange
            OnDblClick := @ CalendarDblClick

        panel := TPanel . Create ( DlgForm )
        with panel do:
            Parent := DlgForm
            Caption := ''
            Height := 32
            AnchorToCompanion ( akTop , 0 , FCalendar )
            BevelOuter := bvLowered

        okButton := TButton . Create ( DlgForm )
        with okButton do:
            Parent := panel
            Caption := OKCaption
            Constraints . MinWidth := 75
            Constraints . MaxWidth := FCalendar . Width div 2 - bbs
            Width := DlgForm . Canvas . TextWidth ( OKCaption ) + 2 * dw
            ModalResult := mrOK
            OnClick := @ GetNewDate
            //Align:=alRight;
            Anchors := [ akTop , akRight ]
            BorderSpacing . Right := bbs
            AnchorSide [ akRight ] . Side := asrRight
            AnchorSide [ akRight ] . Control := panel
            AnchorVerticalCenterTo ( panel )
            Default := True

        cancelButton := TButton . Create ( DlgForm )
        with cancelButton do:
            Parent := panel
            Caption := CancelCaption
            Constraints . MinWidth := 75
            Constraints . MaxWidth := FCalendar . Width div 2
            Width := DlgForm . Canvas . TextWidth ( CancelCaption ) + 2 * dw
            ModalResult := mrCancel
            //Align:=alLeft;
            BorderSpacing . Left := bbs
            Anchors := [ akLeft , akTop ]
            AnchorSide [ akLeft ] . Side := asrLeft
            AnchorSide [ akLeft ] . Control := panel
            AnchorVerticalCenterTo ( panel )
            Cancel := True
        DlgForm . ClientWidth := FCalendar . Width
        DlgForm . ClientHeight := panel . Top + panel . Height

        DlgForm . EnableAlign
        Result := DlgForm . ShowModal = mrOK
        FLeft := DlgForm . Left
        FTop := DlgForm . Top
        //update private fields FHeight and FWidth of ancestor
        SetHeight ( DlgForm . Height )
        SetWidth ( DlgForm . Width )
    finally:
        DlgForm . Free
        DlgForm := nil

end.
