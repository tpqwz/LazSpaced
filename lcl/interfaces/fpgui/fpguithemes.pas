unit fpguithemes

{$mode objfpc}
{$H+}

interface

// rtl
// lcl
// fpgui
uses Classes , SysUtils , Controls , Graphics , Themes , LCLType , LazUTF8 , Types , fpguiobjects , fpg_base , fpg_main , fpguiproc

{.$DEFINE FPGUIDEBUGTHEMES}

type

    { TFPGUIThemeServices }

    TFPGUIThemeServices = class ( TThemeServices ):
        private
        protected
        //function GetTheme(Element: TThemedElement): HTHEME;
        function InitThemes : Boolean; override;
        function UseThemes : Boolean; override;
        function ThemedControlsEnabled : Boolean; override;
        procedure InternalDrawParentBackground ( Window : HWND ; Target : HDC ; Bounds : PRect ); override;
        public
        destructor Destroy; override;
        (*
    function GetDetailRegion(DC: HDC; Details: TThemedElementDetails; const R: TRect): HRGN; override;
    function GetStockImage(StockID: LongInt; out Image, Mask: HBitmap): Boolean; override;
    function GetOption(AOption: TThemeOption): Integer; override;
    function GetTextExtent(DC: HDC; Details: TThemedElementDetails; const S: String; Flags: Cardinal; BoundingRect: PRect): TRect; override;
    *)
        function GetDetailSize ( Details : TThemedElementDetails ) : TSize; override;
        (*
    procedure DrawEdge(DC: HDC; Details: TThemedElementDetails; const R: TRect; Edge, Flags: Cardinal;
      AContentRect: PRect = nil); override;
    procedure DrawIcon(DC: HDC; Details: TThemedElementDetails; const R: TRect;
      himl: HIMAGELIST; Index: Integer); override;
    procedure DrawIcon(ACanvas: TPersistent; Details: TThemedElementDetails;
      const P: TPoint; AImageList: TPersistent; Index: Integer); override;
    *)
        (*
    procedure DrawText(DC: HDC; Details: TThemedElementDetails;
      const S: String; R: TRect; Flags, Flags2: Cardinal); override;
    procedure DrawText(ACanvas: TPersistent; Details: TThemedElementDetails;
      const S: String; R: TRect; Flags, Flags2: Cardinal); override;

    procedure DrawTextEx(DC: HDC; Details: TThemedElementDetails;
      const S: String; R: TRect; Flags: Cardinal; Options: PDTTOpts);
    *)
        procedure DrawElement ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; ClipRect : PRect = nil ); override;
        (*
    function HasTransparentParts(Details: TThemedElementDetails): Boolean; override;
    procedure PaintBorder(Control: TObject; EraseLRCorner: Boolean); override;
    *)
        function ContentRect ( DC : HDC ; Details : TThemedElementDetails ; BoundingRect : TRect ) : TRect; override;

implementation

uses TmSchema

const
    // teButton
    // teClock
    // teComboBox
    // teEdit
    // teExplorerBar
    // teHeader
    // teListView
    // teMenu
    // tePage
    // teProgress
    // teRebar
    // teScrollBar
    // teSpin
    // teStartPanel
    // teStatus
    // teTab
    // teTaskBand
    // teTaskBar
    // teToolBar
    // teToolTip
    // teTrackBar
    // teTrayNotify
    // teTreeview
    // teWindow
    ThemeDataNames : array [ TThemedElement ] of pchar = ( 'button' , 'clock' , 'combobox' , 'edit' , 'explorerbar' , 'header' , 'listview' , 'menu' , 'page' , 'progress' , 'rebar' , 'scrollbar' , 'spin' , 'startpanel' , 'status' , 'tab' , 'taskband' , 'taskbar' , 'toolbar' , 'tooltip' , 'trackbar' , 'traynotify' , 'treeview' , 'window' )

    { TFPGUIThemeServices }

function TFPGUIThemeServices . InitThemes : Boolean:
    Result := inherited InitThemes

function TFPGUIThemeServices . UseThemes : Boolean:
    Result := inherited UseThemes

function TFPGUIThemeServices . ThemedControlsEnabled : Boolean:
    Result := inherited ThemedControlsEnabled

destructor TFPGUIThemeServices . Destroy:
    inherited Destroy

function TFPGUIThemeServices . GetDetailSize ( Details : TThemedElementDetails ) : TSize:
    {$IFDEF FPGUIDEBUGTHEMES}
    writeln ( 'GetDetailSize: ' , ThemeDataNames [ Details . Element ] , ',' , Details . Part , ',' , Details . State )
    {$ENDIF}
    Result := inherited GetDetailSize ( Details )

procedure TFPGUIThemeServices . DrawElement ( DC : HDC ; Details : TThemedElementDetails ; const R : TRect ; ClipRect : PRect ):
    var
        ADC : TFPGUIDeviceContext
        fpgRect : TfpgRect
        fpgRect2 : TfpgRect
    ADC := TFPGUIDeviceContext ( DC )
    fpgRect := ADC . PrepareRectOffsets ( R )
    {$IFDEF FPGUIDEBUGTHEMES}
    writeln ( 'DrawElement: ' , ThemeDataNames [ Details . Element ] , ',' , Details . Part , ',' , Details . State )
    {$ENDIF}
    case Details . Element of:
        teRebar:
            case Details . Part of:
                RP_GRIPPERVERT:
                    ADC . fpgCanvas . DrawButtonFace ( fpgRect , [ ] )
                    InflateRect ( fpgRect , - 2 , - 2 )
                    fpgRect2 := fpgRect
                    fpgRect . Height := fpgRect . Height div 2
                    fpgRect2 . Top := fpgRect . Top + fpgRect . Height + 1
                    fpgRect2 . Height := fpgRect . Height
                    ADC . fpgCanvas . Color := clText1
                    if ( fpgRect . Width > 2 ) and ( fpgRect . Height > 2 ) then:
                        ADC . fpgCanvas . DrawDirectionArrow ( fpgRect , TArrowDirection . adUp )
                    if ( fpgRect2 . Width > 2 ) and ( fpgRect2 . Height > 2 ) then:
                        ADC . fpgCanvas . DrawDirectionArrow ( fpgRect2 , TArrowDirection . adDown )
                RP_GRIPPER:
                    ADC . fpgCanvas . DrawButtonFace ( fpgRect , [ ] )
                    InflateRect ( fpgRect , - 2 , - 2 )
                    fpgRect2 := fpgRect
                    fpgRect . Width := fpgRect . Width div 2
                    fpgRect2 . Left := fpgRect . Left + fpgRect . Width + 1
                    fpgRect2 . Width := fpgRect . Width
                    ADC . fpgCanvas . Color := clText1
                    if ( fpgRect . Width > 2 ) and ( fpgRect . Height > 2 ) then:
                        ADC . fpgCanvas . DrawDirectionArrow ( fpgRect , TArrowDirection . adLeft )
                    if ( fpgRect2 . Width > 2 ) and ( fpgRect2 . Height > 2 ) then:
                        ADC . fpgCanvas . DrawDirectionArrow ( fpgRect2 , TArrowDirection . adRight )
                otherwise:
                    ADC . fpgCanvas . DrawButtonFace ( fpgRect , [ ] )
        teButton:
            case Details . Part of:
                BP_PUSHBUTTON:
                    case Details . State of:
                        PBS_DEFAULTED:
                            ADC . fpgCanvas . DrawButtonFace ( fpgRect , [ btfIsDefault ] )
                        PBS_DISABLED:
                            ADC . fpgCanvas . DrawButtonFace ( fpgRect , [ btfDisabled ] )
                        PBS_HOT:
                            ADC . fpgCanvas . DrawButtonFace ( fpgRect , [ btfHover ] )
                        PBS_NORMAL:
                            ADC . fpgCanvas . DrawButtonFace ( fpgRect , [ ] )
                        PBS_PRESSED:
                            ADC . fpgCanvas . DrawButtonFace ( fpgRect , [ btfIsPressed ] )
                otherwise:
                    ADC . fpgCanvas . DrawButtonFace ( fpgRect , [ ] )
        teToolBar:
            case Details . Part of:
                TP_BUTTON:
                    case Details . State of:
                        TS_DISABLED:
                            ADC . fpgCanvas . Color := clShadow2
                            ADC . fpgCanvas . FillRectangle ( fpgRect )
                        TS_NORMAL:
                            ADC . fpgCanvas . Color := clWindowBackground
                            ADC . fpgCanvas . FillRectangle ( fpgRect )
                        TS_PRESSED:
                            ADC . fpgCanvas . DrawButtonFace ( fpgRect , [ btfIsPressed ] )
                otherwise:
                    ADC . fpgCanvas . DrawButtonFace ( fpgRect , [ ] )
        otherwise:
            {$IFDEF FPGUIDEBUGTHEMES}
            writeln ( 'Inherit DrawElement: ' , ThemeDataNames [ Details . Element ] , ',' , Details . Part , ',' , Details . State )
            {$ENDIF}
            inherited DrawElement ( DC , Details , R , ClipRect )

function TFPGUIThemeServices . ContentRect ( DC : HDC ; Details : TThemedElementDetails ; BoundingRect : TRect ) : TRect:
    {$IFDEF FPGUIDEBUGTHEMES}
    writeln ( 'Inherit ContentRect: ' , ThemeDataNames [ Details . Element ] , ',' , Details . Part , ',' , Details . State )
    {$ENDIF}
    Result := inherited ContentRect ( DC , Details , BoundingRect )

procedure TFPGUIThemeServices . InternalDrawParentBackground ( Window : HWND ; Target : HDC ; Bounds : PRect ):
    inherited

end.
