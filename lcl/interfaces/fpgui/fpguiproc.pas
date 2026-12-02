{
 *****************************************************************************
 *                                FpGuiProc.pp                               *
 *                              ---------------                              *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.LCL, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit fpguiproc

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fpg_base , Graphics , LCLType
//, fpg_style, fpg_stylemanager;

function TColorToTfpgColor ( AColor : TColor ) : TfpgColor
function TTfpgColorToTColor ( AColor : TfpgColor ) : TColor
procedure TfpgRectToRect ( const AfpguiRect : TfpgRect ; var ARect : TRect ); inline;
procedure TRectTofpgRect ( const ARect : TRect ; var AfpguiRect : TfpgRect ); inline;
function TFontToTfpgFontDesc ( const AFont : TFont ) : string
function TFontToTfpgFontDesc ( const AFont : TFontData ) : string
procedure AdjustRectToOrg ( var ARect : TRect ; const AOrgPoint : TPoint ); overload;
procedure AdjustRectToOrg ( var AfpgRect : TfpgRect ; const AOrgPoint : TPoint ); overload;
procedure AdjustPointToOrg ( var APoint : TPoint ; const AOrgPoint : TPoint )
function GetSysColorRGB ( const Index : Integer ) : DWORD
procedure AdjustToZeroLeftTop ( var ARect : TRect )
function KeycodeToWindowsVirtKey ( KeyCode : word ) : Byte
function DebugMessage ( msg : TfpgMessageRec ) : string

implementation
{.$DEFINE FPGUIDEBUGCOLOR}
{
  Converts from TColor to TfpgColor

  TfpgColor   = type longword;    // Always in RRGGBB (Alpha, Red, Green, Blue) format!!
}
function TColorToTfpgColor ( AColor : TColor ) : TfpgColor:
    var
        RGBColor : TColorRef
        RGBTriple : fpg_base . TRGBTriple
    if ( AColor and $FF000000 ) <> 0 then:
        if AColor = clDefault then:
            Result := fpg_base . clWindowBackground
            exit
        else:
            if ( AColor and $80000000 ) <> 0 then:
                Result := GetSysColorRGB ( AColor and $FF )
                exit
            {$IFDEF FPGUIDEBUGCOLOR}
            writeln ( 'FPGUI: Missing color ' , hexStr ( AColor , 8 ) )
            {$ENDIF}
    RGBColor := ColorToRGB ( AColor )
    RGBTriple . Alpha := 0
    RGBTriple . Red := Graphics . Red ( RGBColor )
    RGBTriple . Green := Graphics . Green ( RGBColor )
    RGBTriple . Blue := Graphics . Blue ( RGBColor )

    Result := RGBTripleTofpgColor ( RGBTriple )

function TTfpgColorToTColor ( AColor : TfpgColor ) : TColor:
    var
        RGBTriple : fpg_base . TRGBTriple
    RGBTriple := fpgColorToRGBTriple ( AColor )
    Result := RGBToColor ( RGBTriple . Red , RGBTriple . Green , RGBTriple . Blue )

procedure TfpgRectToRect ( const AfpguiRect : TfpgRect ; var ARect : TRect ):
    with AfpguiRect do:
        ARect := Rect ( Left , Top , Width , Height )

procedure TRectTofpgRect ( const ARect : TRect ; var AfpguiRect : TfpgRect ); inline:
    with ARect do:
        AfpguiRect . Left := Left
        AfpguiRect . Top := Top
        AfpguiRect . Width := Right - Left
        AfpguiRect . Height := Bottom - Top

function TFontToTfpgFontDesc ( const AFont : TFont ) : string:
    var
        fontdesc : string
    fontdesc := AFont . Name
    if AFont . Size > 0 then:
        { TODO -oJose Mejuto : This conversion seems to be performed somewhere in the WinAPI interface, but now keep it here while the right position is not found }
        fontdesc := fontdesc + '-' + inttostr ( round ( ( AFont . Size * AFont . PixelsPerInch ) / 96 ) )
    if fsBold in AFont . Style then:
        fontdesc := fontdesc + ':bold'
    if fsItalic in AFont . Style then:
        fontdesc := fontdesc + ':italic'
    if fsUnderline in AFont . Style then:
        fontdesc := fontdesc + ':underline'
    if fsStrikeOut in AFont . Style then:
        fontdesc := fontdesc + ':strikeout'
    Result := fontdesc

function TFontToTfpgFontDesc ( const AFont : TFontData ) : string:
    var
        fontdesc : string
    fontdesc := AFont . Name
    if AFont . Height > 0 then:
        { TODO -oJose Mejuto : This conversion seems to be performed somewhere in the WinAPI interface, but now keep it here while the right position is not found }
        fontdesc := fontdesc + '-' + inttostr ( AFont . Height )
    if fsBold in AFont . Style then:
        fontdesc := fontdesc + ':bold'
    if fsItalic in AFont . Style then:
        fontdesc := fontdesc + ':italic'
    if fsUnderline in AFont . Style then:
        fontdesc := fontdesc + ':underline'
    if fsStrikeOut in AFont . Style then:
        fontdesc := fontdesc + ':strikeout'
    Result := fontdesc

procedure AdjustRectToOrg ( var ARect : TRect ; const AOrgPoint : TPoint ):
    With ARect , AOrgPoint do:
        Left := Left - x
        Top := Top - y

procedure AdjustRectToOrg ( var AfpgRect : TfpgRect ; const AOrgPoint : TPoint ); overload:
    With AfpgRect , AOrgPoint do:
        Left := Left - x
        Top := Top - y

procedure AdjustPointToOrg ( var APoint : TPoint ; const AOrgPoint : TPoint ):
    APoint . x := APoint . x - AOrgPoint . x
    APoint . y := APoint . y - AOrgPoint . y

function fpgSysColorToRGB ( const afpgColor : TfpgColor ) : DWORD:
    var
        r : fpg_base . TRGBTriple
    r := fpgColorToRGBTriple ( afpgColor )
    Result := r . Blue shl 16 or r . Green shl 8 or r . Red

function GetSysColorRGB ( const Index : Integer ) : DWORD:
    case Index of:
        COLOR_SCROLLBAR:
            Result := fpgSysColorToRGB ( fpg_base . clScrollBar )
        COLOR_BACKGROUND:
            Result := fpgSysColorToRGB ( fpg_base . clWindowBackground )
        COLOR_ACTIVECAPTION:
            Result := fpgSysColorToRGB ( fpg_base . clSelectionText )
        COLOR_INACTIVECAPTION:
            Result := fpgSysColorToRGB ( fpg_base . clInactiveSelText )
        COLOR_MENU:
            Result := fpgSysColorToRGB ( fpg_base . clButtonFace )
        COLOR_WINDOW:
            Result := fpgSysColorToRGB ( fpg_base . clWindowBackground )
        COLOR_WINDOWFRAME:
            Result := fpgSysColorToRGB ( fpg_base . clWidgetFrame )
        COLOR_MENUTEXT:
            Result := fpgSysColorToRGB ( fpg_base . clMenuText )
        COLOR_WINDOWTEXT:
            Result := fpgSysColorToRGB ( fpg_base . clText1 )
        COLOR_CAPTIONTEXT:
            Result := fpgSysColorToRGB ( fpg_base . clText1 )
        COLOR_ACTIVEBORDER:
            Result := fpgSysColorToRGB ( fpg_base . clSelection )
        COLOR_INACTIVEBORDER:
            Result := fpgSysColorToRGB ( fpg_base . clInactiveSel )
        COLOR_APPWORKSPACE:
            Result := fpgSysColorToRGB ( fpg_base . clWindowBackground )
        COLOR_HIGHLIGHT:
            Result := fpgSysColorToRGB ( fpg_base . clSelection )
        COLOR_HIGHLIGHTTEXT:
            Result := fpgSysColorToRGB ( fpg_base . clSelectionText )
        COLOR_BTNFACE:
            Result := fpgSysColorToRGB ( fpg_base . clButtonFace )
        COLOR_BTNSHADOW:
            Result := fpgSysColorToRGB ( fpg_base . clShadow1 )

        COLOR_GRAYTEXT:
            Result := fpgSysColorToRGB ( fpg_base . clShadow1 )
        COLOR_BTNTEXT:
            Result := fpgSysColorToRGB ( fpg_base . clText1 )
        {    COLOR_INACTIVECAPTIONTEXT     : Result:=GetColor(QPaletteInactive, QPaletteText);
}
        COLOR_BTNHIGHLIGHT:
            Result := fpgSysColorToRGB ( fpg_base . clHilite1 )

        COLOR_3DDKSHADOW:
            Result := fpgSysColorToRGB ( fpg_base . clShadow1 )
        COLOR_3DLIGHT:
            Result := fpgSysColorToRGB ( fpg_base . clHilite1 )
        {
    COLOR_INFOTEXT                : Result:=GetClInfo(False);
    COLOR_INFOBK                  : Result:=GetClInfo(True);
    // PBD: 25 is unassigned in all the docs I can find
    //      if someone finds what this is supposed to be then fill it in
    //      note defaults below, and cl[ColorConst] in graphics
    COLOR_HOTLIGHT                : Result:=GetColor(QPaletteActive,   QPaletteLight);
    COLOR_GRADIENTACTIVECAPTION   : Result:=GetColor(QPaletteActive,   QPaletteHighlight);
    COLOR_GRADIENTINACTIVECAPTION : Result:=GetColor(QPaletteInactive, QPaletteBase);
    }
        COLOR_FORM:
            Result := fpgSysColorToRGB ( fpg_base . clWindowBackground )
        {
    COLOR_clForeground..COLOR_clHighlightedText
                                  : Result:=GetColor(QPaletteActive,   nIndex - COLOR_clForeground);
    COLOR_clNormalForeground..COLOR_clNormalHighlightedText
                                  : Result:=GetColor(QPaletteInactive, nIndex - COLOR_clNormalForeground);
    COLOR_clDisabledForeground..COLOR_clDisabledHighlightedText
                                  : Result:=GetColor(QPaletteDisabled, nIndex - COLOR_clDisabledForeground);
    COLOR_clActiveForeground..COLOR_clActiveHighlightedText
                                  : Result:=GetColor(QPaletteActive,   nIndex - COLOR_clActiveForeground);}
        otherwise:
            //writeln('Missing Color Index: ',Index);
            Result := clRed

procedure AdjustToZeroLeftTop ( var ARect : TRect ):
    ARect . Right := ARect . Right - ARect . Left
    ARect . Bottom := ARect . Bottom - ARect . Top
    ARect . Left := 0
    ARect . Top := 0

function KeycodeToWindowsVirtKey ( KeyCode : word ) : Byte:
    const
        // $00
        // $01  VK_LBUTTON
        // $02  VK_RBUTTON
        // $03  VK_CANCEL
        // $04  VK_MBUTTON
        // $05  VK_XBUTTON1
        // $06  VK_XBUTTON2
        // $07
        // $08  VK_BACK
        // $09  VK_TAB
        // $0a
        // $0b
        // $0c  VK_CLEAR
        // $0d  VK_RETURN
        // $0e
        // $0f
        // $10  VK_SHIFT
        // $11  VK_CONTROL
        // $12  VK_MENU
        // $13  VK_PAUSE
        // $14  VK_CAPITAL
        // $15  VK_KANA
        // $16
        // $17  VK_JUNJA
        // $18  VK_FINAL
        // $19  VK_HANJA
        // $1a
        // $1b  VK_ESCAPE
        // $1c  VK_CONVERT
        // $1d  VK_NONCONVERT
        // $1e  VK_ACCEPT
        // $1f  VK_MODECHANGE
        // $20  VK_SPACE
        // $21  VK_PRIOR
        // $22  VK_NEXT
        // $23  VK_END
        // $24  VK_HOME
        // $25  VK_LEFT
        // $26  VK_UP
        // $27  VK_RIGHT
        // $28  VK_DOWN
        // $29  VK_SELECT
        // $2a  VK_PRINT
        // $2b  VK_EXECUTE
        // $2c  VK_SNAPSHOT
        // $2d  VK_INSERT
        // $2e  VK_DELETE
        // $2f  VK_HELP
        // $30  '0'
        // $31  '1'
        // $32  '2'
        // $33  '3'
        // $34  '4'
        // $35  '5'
        // $36  '6'
        // $37  '7'
        // $38  '8'
        // $39  '9'
        // $3a
        // $3b
        // $3c
        // $3d
        // $3e
        // $3f
        // $40
        // $41  'A'
        // $42  'B'
        // $43  'C'
        // $44  'D'
        // $45  'E'
        // $46  'F'
        // $47  'G'
        // $48  'H'
        // $49  'I'
        // $4a  'J'
        // $4b  'K'
        // $4c  'L'
        // $4d  'M'
        // $4e  'N'
        // $4f  'O'
        // $50  'P'
        // $51  'Q'
        // $52  'R'
        // $53  'S'
        // $54  'T'
        // $55  'U'
        // $56  'V'
        // $57  'W'
        // $58  'X'
        // $59  'Y'
        // $5a  'Z'
        // $5b  VK_LWIN
        // $5c  VK_RWIN
        // $5d  VK_APPS
        // $5e
        // $5f  VK_SLEEP
        // $60  VK_NUMPAD0
        // $61  VK_NUMPAD1
        // $62  VK_NUMPAD2
        // $63  VK_NUMPAD3
        // $64  VK_NUMPAD4
        // $65  VK_NUMPAD5
        // $66  VK_NUMPAD6
        // $67  VK_NUMPAD7
        // $68  VK_NUMPAD8
        // $69  VK_NUMPAD9
        // $6a  VK_MULTIPLY
        // $6b  VK_ADD
        // $6c  VK_SEPARATOR
        // $6d  VK_SUBTRACT
        // $6e  VK_DECIMAL
        // $6f  VK_DIVIDE
        // $70  VK_F1
        // $71  VK_F2
        // $72  VK_F3
        // $73  VK_F4
        // $74  VK_F5
        // $75  VK_F6
        // $76  VK_F7
        // $77  VK_F8
        // $78  VK_F9
        // $79  VK_F10
        // $7a  VK_F11
        // $7b  VK_F12
        // $7c  VK_F13
        // $7d  VK_F14
        // $7e  VK_F15
        // $7f  VK_F16
        // $80  VK_F17
        // $81  VK_F18
        // $82  VK_F19
        // $83  VK_F20
        // $84  VK_F21
        // $85  VK_F22
        // $86  VK_F23
        // $87  VK_F24
        // $88
        // $89
        // $8a
        // $8b
        // $8c
        // $8d
        // $8e
        // $8f
        // $90  VK_NUMLOCK
        // $91  VK_SCROLL
        // $92  VK_OEM_NEC_EQUAL
        // $93  VK_OEM_FJ_MASSHOU
        // $94  VK_OEM_FJ_TOUROKU
        // $95  VK_OEM_FJ_LOYA
        // $96  VK_OEM_FJ_ROYA
        // $97
        // $98
        // $99
        // $9a
        // $9b
        // $9c
        // $9d
        // $9e
        // $9f
        // $a0  VK_LSHIFT
        // $a1  VK_RSHIFT
        // $a2  VK_LCONTROL
        // $a3  VK_RCONTROL
        // $a4  VK_LMENU
        // $a5  VK_RMENU
        // $a6  VK_BROWSER_BACK
        // $a7  VK_BROWSER_FORWARD
        // $a8  VK_BROWSER_REFRESH
        // $a9  VK_BROWSER_STOP
        // $aa  VK_BROWSER_SEARCH
        // $ab  VK_BROWSER_FAVORITES
        // $ac  VK_BROWSER_HOME
        // $ad  VK_VOLUME_MUTE
        // $ae  VK_VOLUME_DOWN
        // $af  VK_VOLUME_UP
        // $b0  VK_MEDIA_NEXT_TRACK
        // $b1  VK_MEDIA_PREV_TRACK
        // $b2  VK_MEDIA_STOP
        // $b3  VK_MEDIA_PLAY_PAUSE
        // $b4  VK_LAUNCH_MAIL
        // $b5  VK_LAUNCH_MEDIA_SELECT
        // $b6  VK_LAUNCH_APP1
        // $b7  VK_LAUNCH_APP2
        // $b8
        // $b9
        {U Umlaut}
        // $ba  VK_OEM_1
        {+ char}
        // $bb  VK_OEM_PLUS
        {, char}
        // $bc  VK_OEM_COMMA
        {- char}
        // $bd  VK_OEM_MINUS
        {. char}
        // $be  VK_OEM_PERIOD
        {# char}
        // $bf  VK_OEM_2
        {O Umlaut}
        // $c0  VK_OEM_3
        // $c1
        // $c2
        // $c3
        // $c4
        // $c5
        // $c6
        // $c7
        // $c8
        // $c9
        // $ca
        // $cb
        // $cc
        // $cd
        // $ce
        // $cf
        // $d0
        // $d1
        // $d2
        // $d3
        // $d4
        // $d5
        // $d6
        // $d7
        // $d8
        // $d9
        // $da
        // $db  VK_OEM_4
        // $dc  VK_OEM_5
        // $dd  VK_OEM_6
        {A Umlaut}
        // $de  VK_OEM_7
        // $df  VK_OEM_8
        // $e0
        // $e1  VK_OEM_AX
        {< char}
        // $e2  VK_OEM_102
        // $e3  VK_ICO_HELP
        // $e4  VK_ICO_00
        // $e5  VK_PROCESSKEY
        // $e6  VK_ICO_CLEAR
        // $e7  VK_PACKET
        // $e8
        // $e9  VK_OEM_RESET
        // $ea  VK_OEM_JUMP
        // $eb  VK_OEM_PA1
        // $ec  VK_OEM_PA2
        // $ed  VK_OEM_PA3
        // $ee  VK_OEM_WSCTRL
        // $ef  VK_OEM_CUSEL
        // $f0  VK_OEM_ATTN
        // $f1  VK_OEM_FINISH
        // $f2  VK_OEM_COPY
        // $f3  VK_OEM_AUTO
        // $f4  VK_OEM_ENLW
        // $f5  VK_OEM_BACKTAB
        // $f6  VK_ATTN
        // $f7  VK_CRSEL
        // $f8  VK_EXSEL
        // $f9  VK_EREOF
        // $fa  VK_PLAY
        // $fb  VK_ZOOM
        // $fc  VK_NONAME
        // $fd  VK_PA1
        // $fe  VK_OEM_CLEAR
        // $ff
        TranslTable : array [ Byte ] of Integer = ( - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , keyBackSpace , keyTab , - 1 , - 1 , keyClear , keyReturn , - 1 , - 1 , keyShift , keyCtrl , keyAlt , keyPause , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , keyEscape , - 1 , - 1 , - 1 , keyModeSwitch , $20 , keyPrior , keyNext , keyEnd , keyHome , keyLeft , keyUp , keyRight , keyDown , keySelect , keyPrintScreen , keyExecute , keyPrintScreen , keyInsert , keyDelete , keyHelp , $30 , $31 , $32 , $33 , $34 , $35 , $36 , $37 , $38 , $39 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , $41 , $42 , $43 , $44 , $45 , $46 , $47 , $48 , $49 , $4a , $4b , $4c , $4d , $4e , $4f , $50 , $51 , $52 , $53 , $54 , $55 , $56 , $57 , $58 , $59 , $5a , - 1 , - 1 , keyMenu , - 1 , - 1 , keyP0 , keyP1 , keyP2 , keyP3 , keyP4 , keyP5 , keyP6 , keyP7 , keyP8 , keyP9 , keyPAsterisk , keyPPlus , keyPSeparator , keyPMinus , keyPDecimal , keyPSlash , keyF1 , keyF2 , keyF3 , keyF4 , keyF5 , keyF6 , keyF7 , keyF8 , keyF9 , keyF10 , keyF11 , keyF12 , keyF13 , keyF14 , keyF15 , keyF16 , keyF17 , keyF18 , keyF19 , keyF20 , keyF21 , keyF22 , keyF23 , keyF24 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , keyNumLock , keyScroll , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , keyShiftL , keyShiftR , keyCtrlL , keyCtrlR , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , $dc , $2b , $2c , $2d , $2e , $23 , $d6 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , keyDeadCircumflex , keyDeadAcute , $c4 , - 1 , - 1 , - 1 , $3c , - 1 , keyP5 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 )
    var
        j : integer
    for j := Low ( TranslTable ) to High ( TranslTable ) do:
        if TranslTable [ j ] = KeyCode then:
            exit ( j )
    exit ( Byte ( KeyCode ) )

function DebugMessage ( msg : TfpgMessageRec ) : string:
    result := ''
    Result := format ( 'MSG: %d, Params Rect: %d,%d-%d,%d' , [ msg . MsgCode , msg . Params . rect . Left , msg . Params . rect . Top , msg . Params . rect . Right , msg . Params . rect . Bottom ] )

end.
