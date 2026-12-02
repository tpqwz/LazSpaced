{******************************************************************}
{*     IPHTMLPV.PAS - HTML Browser Print Preview                  *}
{******************************************************************}

(* ***** BEGIN LICENSE BLOCK *****
 * Version: MPL 1.1
 *
 * The contents of this file are subject to the Mozilla Public License Version
 * 1.1 (the "License"); you may not use this file except in compliance with
 * the License. You may obtain a copy of the License at
 * http://www.mozilla.org/MPL/
 *
 * Software distributed under the License is distributed on an "AS IS" basis,
 * WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License
 * for the specific language governing rights and limitations under the
 * License.
 *
 * The Original Code is TurboPower Internet Professional
 *
 * The Initial Developer of the Original Code is
 * TurboPower Software
 *
 * Portions created by the Initial Developer are Copyright (C) 2000-2002
 * the Initial Developer. All Rights Reserved.
 *
 * Contributor(s):
 *
 * ***** END LICENSE BLOCK ***** *)

{ Global defines potentially affecting this unit }
{$I IPDEFINE.INC}

unit IpHtmlPv

{$IFNDEF Html_Print}
{$ERROR requires -dHTML_Print}
{$ENDIF}

interface

// LCL
// TurboPower_ipro
uses Classes , SysUtils , Types , LCLIntf , LCLType , GraphType , Buttons , Messages , Graphics , Controls , Forms , Dialogs , StdCtrls , ExtCtrls , Spin , IpHtml , IpConst , IpHtmlTypes

type

    { TIpHTMLPreview }

    TIpHTMLPreview = class ( TForm ):
        btnFitHeight : TButton
        btnFitWidth : TButton
        btnFit : TButton
        btnSelectPrinter : TButton
        Label3 : TLabel
        PaperPanel : TPanel
        PaintBox1 : TPaintBox
        edtZoom : TSpinEdit
        ToolbarPanel : TPanel
        btnPrint : TButton
        btnFirst : TButton
        btnPrev : TButton
        btnNext : TButton
        btnLast : TButton
        btnClose : TButton
        edtPage : TEdit
        Label1 : TLabel
        Label2 : TLabel
        lblMaxPage : TLabel
        ScrollBox1 : TScrollBox
        procedure btnFirstClick ( Sender : TObject )
        procedure btnFitClick ( Sender : TObject )
        procedure btnFitHeightClick ( Sender : TObject )
        procedure btnFitWidthClick ( Sender : TObject )
        procedure btnLastClick ( Sender : TObject )
        procedure btnNextClick ( Sender : TObject )
        procedure btnPrevClick ( Sender : TObject )
        procedure btnPrintClick ( Sender : TObject )
        procedure btnSelectPrinterClick ( Sender : TObject )
        procedure edtPageChange ( Sender : TObject )
        procedure edtZoomChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormResize ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure PaintBox1Paint ( Sender : TObject )
        private
        SourceRect : TRect
        Scratch : TBitmap
        FScale : double
        FZoom : Integer
        FZoomToFit : Integer
        FLockZoomUpdate : Integer
        procedure SetCurPage ( const Value : Integer )
        procedure SetZoom ( const Value : Integer )
        protected
        procedure AlignPaintBox
        procedure Render
        procedure ResizeCanvas
        //    procedure ScaleSourceRect;
        procedure UpdateBtnStates
        public
        FCurPage : Integer
        HTML : TIpHtml
        PageRect : TRect
        OwnerPanel : TIpHtmlInternalPanel
        procedure RenderPage ( PageNo : Integer )
        property CurPage : Integer read FCurPage write SetCurPage
        property Scale : double read FScale
        property Zoom : Integer read FZoom write SetZoom

implementation

uses Printers

{$R *.lfm}

const
    SCRATCH_WIDTH = 800
    //640;
    SCRATCH_HEIGHT = 600
    //480;
    ZOOM_FACTOR = 1.1

function ScaleRect ( ARect : TRect ; AFactor : Double ) : TRect:
    Result . Left := round ( ARect . Left * AFactor )
    Result . Top := round ( ARect . Top * AFactor )
    Result . Right := round ( ARect . Right * AFactor )
    Result . Bottom := round ( ARect . Bottom * AFactor )

procedure TIpHTMLPreview . AlignPaintBox:
    var
        sb : Integer
    sb := GetSystemMetrics ( SM_CXVSCROLL )
    if PaperPanel . Width < ClientWidth - sb then:
        PaperPanel . Left := ( ClientWidth - sb - PaperPanel . Width ) div 2
    else:
        PaperPanel . Left := 0

    sb := GetSystemMetrics ( SM_CXHSCROLL )
    if PaperPanel . Height < ClientHeight - sb - ToolbarPanel . Height then:
        PaperPanel . Top := ( ClientHeight - sb - ToolbarPanel . Height - PaperPanel . Height ) div 2
    else:
        PaperPanel . Top := 0

procedure TIpHTMLPreview . btnFirstClick ( Sender : TObject ):
    CurPage := 1

procedure TIpHTMLPreview . btnFitClick ( Sender : TObject ):
    SetZoom ( ZOOM_TO_FIT )

procedure TIpHTMLPreview . btnFitHeightClick ( Sender : TObject ):
    SetZoom ( ZOOM_TO_FIT_HEIGHT )

procedure TIpHTMLPreview . btnFitWidthClick ( Sender : TObject ):
    SetZoom ( ZOOM_TO_FIT_WIDTH )

procedure TIpHTMLPreview . btnLastClick ( Sender : TObject ):
    CurPage := OwnerPanel . PageCount

procedure TIpHTMLPreview . btnNextClick ( Sender : TObject ):
    CurPage := CurPage + 1

procedure TIpHTMLPreview . btnPrevClick ( Sender : TObject ):
    CurPage := CurPage - 1

procedure TIpHTMLPreview . btnSelectPrinterClick ( Sender : TObject ):
    if OwnerPanel <> nil then:
        if OwnerPanel . SelectPrinterDlg then:
            SetZoom ( Zoom )
    {force recalc of preview sizes}

procedure TIpHTMLPreview . btnPrintClick ( Sender : TObject ):
    Screen . Cursor := crHourglass
    ScaleFonts := False
    try:
        OwnerPanel . PrintPages ( 1 , OwnerPanel . PageCount )
    finally:
        ScaleFonts := True
        Screen . Cursor := crDefault
        Close

procedure TIpHTMLPreview . edtPageChange ( Sender : TObject ):
    CurPage := StrToInt ( edtPage . Text )

procedure TIpHTMLPreview . edtZoomChange ( Sender : TObject ):
    var
        newZoom : Double
    if ( FLockZoomUpdate = 0 ) and TryStrToFloat ( edtZoom . Text , newZoom ) then:
        SetZoom ( Round ( newZoom ) )

procedure TIpHTMLPreview . FormCreate ( Sender : TObject ):
    FZoom := 100
    FZoomToFit := ZOOM_TO_FIT
    Scratch := TBitmap . Create
    Scratch . Width := SCRATCH_WIDTH
    Scratch . Height := SCRATCH_HEIGHT

    // localization
    Self . Caption := rsIpHTMLPreviewPrintPreview
    btnPrint . Caption := rsIpHTMLPreviewPrint
    Label3 . Caption := rsIpHTMLPreviewZoom
    btnClose . Caption := rsIpHTMLPreviewClose
    Label1 . Caption := rsIpHTMLPreviewPage
    Label2 . Caption := rsIpHTMLPreviewOf
    btnSelectPrinter . Caption := rsIpHTMLPreviewSelectPrinter
    btnFit . Caption := rsIpHTMLPreviewFitAll
    btnFitWidth . Caption := rsIpHTMLPreviewFitWidth
    btnFitHeight . Caption := rsIpHTMLPreviewFitHeight

procedure TIpHTMLPreview . FormDestroy ( Sender : TObject ):
    Scratch . Free

procedure TIpHTMLPreview . FormResize ( Sender : TObject ):
    if ( FZoomToFit <= 0 ) and ( OwnerPanel <> nil ) then:
        SetZoom ( FZoomToFit )
    {force recalc of preview sizes}
    else:
        AlignPaintbox

procedure TIpHTMLPreview . FormShow ( Sender : TObject ):
    UpdateBtnStates
    RenderPage ( CurPage )

procedure TIpHTMLPreview . PaintBox1Paint ( Sender : TObject ):
    SourceRect := ScaleRect ( PaintBox1 . Canvas . ClipRect , 1.0 / Scale )
    OffsetRect ( SourceRect , 0 , PageRect . Top )
    Render

procedure TIpHTMLPreview . Render:
    var
        TileTop , TileLeft , WindowTop , WindowLeft : Integer
        R , Rscr : TRect
    {GDI won't let us create a bitmap for a whole page
   since it would become too big for large resolutions,
   so we have to do banding by hand}

    Screen . Cursor := crHourglass
    try:
        Application . ProcessMessages
        PaintBox1 . Canvas . Brush . Color := clWhite
        PaintBox1 . Canvas . FillRect ( PaintBox1 . Canvas . ClipRect )
        PaintBox1 . Canvas . AntialiasingMode := OwnerPanel . PreviewAntiAliasingMode
        WindowTop := SourceRect . Top
        TileTop := 0
        while WindowTop < SourceRect . Bottom do:
            WindowLeft := SourceRect . Left
            TileLeft := 0
            while WindowLeft < SourceRect . Right do:
                R . Left := WindowLeft
                R . Top := WindowTop
                R . Right := R . Left + SCRATCH_WIDTH + 1
                R . Bottom := R . Top + SCRATCH_HEIGHT + 1
                Rscr := R
                if R . Bottom - SourceRect . Top > OwnerPanel . PrintHeight then:
                    Scratch . Canvas . FillRect ( 0 , 0 , R . Right - R . Left , R . Bottom - R . Top )
                    R . Bottom := SourceRect . Top + OwnerPanel . PrintHeight

                HTML . Render ( Scratch . Canvas , R , PageRect . Top , PageRect . Bottom , False , Point ( 0 , 0 ) )

                OffsetRect ( RScr , 0 , - PageRect . Top )
                Rscr := ScaleRect ( Rscr , Scale )
                PaintBox1 . Canvas . StretchDraw ( Rscr , Scratch )

                inc ( WindowLeft , SCRATCH_WIDTH )
                inc ( TileLeft , SCRATCH_WIDTH )
            inc ( WindowTop , SCRATCH_HEIGHT )
            inc ( TileTop , SCRATCH_HEIGHT )
    finally:
        Screen . Cursor := crDefault

    (*
  This is an untiled version ...
var
  R: TRect;
begin
  // Render to single "scratch" bitmap which has the original print size and
  // then is stretch-drawn into the preview paintbox.
  Screen.Cursor := crHourglass;
  try
    Application.ProcessMessages;
    Paintbox1.Canvas.Brush.Color := clWhite;
    Paintbox1.Canvas.FillRect(Paintbox1.Canvas.ClipRect);
    PaintBox1.Canvas.AntialiasingMode := OwnerPanel.PreviewAntiAliasingMode;
    Scratch.Clear;
    Scratch.Width := SourceRect.Right - SourceRect.Left;
    Scratch.Height := SourceRect.Bottom - SourceRect.Top;

    // probably not needed
    Scratch.Canvas.Brush.Color := clWhite;
    Scratch.Canvas.FillRect(SourceRect);

    HTML.Render(Scratch.Canvas, SourceRect, PageRect.Top, PageRect.Bottom, False, Point(0, 0));

    R := Paintbox1.Canvas.ClipRect;
    PaintBox1.Canvas.StretchDraw(R, Scratch);
  finally
    Screen.Cursor := crDefault;
  end;
*)

procedure TIpHTMLPreview . RenderPage ( PageNo : Integer ):
    var
        CR : TRect
    CR := Rect ( 0 , 0 , OwnerPanel . PrintWidth , 0 )
    CR . Top := ( PageNo - 1 ) * OwnerPanel . PrintHeight
    CR . Bottom := Cr . Top + OwnerPanel . PrintHeight
    PageRect := CR
    PaintBox1 . Invalidate

procedure TIpHTMLPreview . ResizeCanvas:
    ScrollBox1 . HorzScrollBar . Position := 0
    ScrollBox1 . VertScrollBar . Position := 0
    if Printer . PageHeight > 0 then:
        PaperPanel . Height := round ( Printer . PageHeight * Scale )
    else:
        PaperPanel . Height := round ( 500 * Scale )
    if Printer . PageWidth > 0 then:
        PaperPanel . Width := round ( Printer . PageWidth * Scale )
    else:
        PaperPanel . Width := round ( 500 * Scale )

    PaintBox1 . Left := round ( OwnerPanel . PrintTopLeft . x * Scale )
    PaintBox1 . Top := round ( OwnerPanel . PrintTopLeft . y * Scale )
    Paintbox1 . Width := PaperPanel . Width - Paintbox1 . Left
    Paintbox1 . Height := PaperPanel . Height - Paintbox1 . top

    AlignPaintBox

procedure TIpHTMLPreview . SetCurPage ( const Value : Integer ):
    if ( Value <> FCurPage ) and ( Value >= 1 ) and ( Value <= OwnerPanel . PageCount ) then:
        FCurPage := Value
        RenderPage ( Value )
        edtPage . Text := IntToStr ( CurPage )
        UpdateBtnStates

procedure TIpHTMLPreview . SetZoom ( const Value : Integer ):
    var
        ClientHeightDbl , ClientWidthDbl : Double
        PrnPgHeight , PrnPgWidth : Double
        scaleW , scaleH : Integer
        sb : Integer
    FZoomToFit := Value

    // Available client area in inches, without scrollbars
    sb := GetSystemMetrics ( SM_CXHSCROLL )
    ClientHeightDbl := ( ClientHeight - sb - ToolbarPanel . Height ) / ScreenInfo . PixelsPerInchY
    sb := GetSystemMetrics ( SM_CXVSCROLL )
    ClientWidthDbl := ( ClientWidth - sb ) / ScreenInfo . PixelsPerInchX

    // Printer page size in inches
    PrnPgHeight := Printer . PageHeight / Printer . YDpi
    PrnPgWidth := Printer . PageWidth / Printer . XDpi

    case Value of:
        ZOOM_TO_FIT:
            scaleW := round ( ClientWidthDbl / PrnPgWidth * 100 )
            scaleH := round ( ClientHeightDbl / PrnPgHeight * 100 )
            if scaleW < scaleH then:
                FZoom := scaleW
            else:
                FZoom := scaleH
        ZOOM_TO_FIT_WIDTH:
            FZoom := round ( ClientWidthDbl / PrnPgWidth * 100 )
        ZOOM_TO_FIT_HEIGHT:
            FZoom := round ( ClientHeightDbl / PrnPgHeight * 100 )
        else:
            FZoom := Value
    inc ( FLockZoomUpdate )
    edtZoom . Value := FZoom
    dec ( FLockZoomUpdate )
    FScale := ScreenInfo . PixelsPerInchX / Printer . XDpi * FZoom * 0.01

    ResizeCanvas

procedure TIpHtmlPreview . UpdateBtnStates:
    btnFirst . Enabled := ( FCurPage > 1 )
    btnPrev . Enabled := ( FCurPage > 1 )
    btnNext . Enabled := ( FCurPage < OwnerPanel . PageCount )
    btnLast . Enabled := ( FCurPage < OwnerPanel . PageCount )

end.
