{
 /***************************************************************************
                        QtCaret.pas  -  Qt Caret Emulation
                       -------------------------------------

 copyright (c) Andreas Hausladen

 adopted for Lazarus and Qt5 by Lazarus Team

 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit QtCaret
{$mode objfpc}
{$H+}

interface

{off $DEFINE VerboseQtCaret}

{$I qtdefines.inc}

// Bindings
// Free Pascal
// Widgetset
// LCL
uses qt6 , Classes , SysUtils , Types , QtObjects , QtWidgets , LCLType , LCLIntf , Graphics , ExtCtrls

type

    { TEmulatedCaret }

    TEmulatedCaret = class ( TComponent ):
        private
        FCaretDirty : Boolean
        FCaretDirtyPos : TQtPoint
        FTimer : TTimer
        FOldRect : TRect
        FWidget : TQtWidget
        FPixmap : QPixmapH
        FLastValidWidth , FLastValidHeight : Integer
        FWidth , FHeight : Integer
        FPos : TQtPoint
        FVisible : Boolean
        FVisibleState : Boolean
        FRespondToFocus : Boolean
        FCritSect : TCriticalSection
        procedure SetPos ( const Value : TQtPoint )
        protected
        procedure DoTimer ( Sender : TObject )
        procedure DrawCaret; virtual;
        function CreateColorPixmap ( Color : PtrUInt ) : QPixmapH
        procedure SetWidget ( AWidget : TQtWidget )
        procedure UpdateCaret ( const AForceUpdate : Boolean = False )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Lock
        procedure Unlock

        function CreateCaret ( AWidget : TQtWidget ; Pixmap : QPixmapH ; Width , Height : Integer ) : Boolean
        function DestroyCaret : Boolean

        function IsValid : Boolean

        function Show ( AWidget : TQtWidget ) : Boolean
        function Hide : Boolean

        property CaretDirty : Boolean read FCaretDirty
        property Timer : TTimer read FTimer
        property Pos : TQtPoint read FPos write SetPos
        property RespondToFocus : Boolean read FRespondToFocus write FRespondToFocus

function CreateCaret ( Widget : TQtWidget ; Pixmap : QPixmapH ; Width , Height : Integer ) : Boolean; overload;
function CreateCaret ( Widget : TQtWidget ; ColorCaret : PtrUInt ; Width , Height : Integer ) : Boolean; overload;
function HideCaret ( Widget : TQtWidget ) : Boolean
function ShowCaret ( Widget : TQtWidget ) : Boolean
function SetCaretPos ( X , Y : Integer ) : Boolean
function GetCaretPos ( var Pt : TPoint ) : Boolean
function GetQtCaretRespondToFocus : Boolean
procedure SetQtCaretRespondToFocus ( Value : Boolean )
function DestroyCaret : Boolean
procedure DrawCaret
procedure DestroyGlobalCaret
function GlobalCaretDirty : Boolean

implementation
uses qtint {$IFDEF VerboseQtCaret} , LCLProc {$ENDIF}
var
    GlobalCaret : TEmulatedCaret = nil

procedure GlobalCaretNeeded:
    if GlobalCaret = nil then:
        GlobalCaret := TEmulatedCaret . Create ( nil )

function GlobalCaretDirty : Boolean:
    Result := False
    if GlobalCaret <> nil then:
        Result := GlobalCaret . CaretDirty

procedure DrawCaret:
    GlobalCaretNeeded
    if Assigned ( GlobalCaret ) then:
        GlobalCaret . Lock
        try:
            GlobalCaret . DrawCaret
        finally:
            GlobalCaret . Unlock

procedure DestroyGlobalCaret:
    FreeAndNil ( GlobalCaret )

function CreateCaret ( Widget : TQtWidget ; Pixmap : QPixmapH ; Width , Height : Integer ) : Boolean:
    GlobalCaretNeeded
    GlobalCaret . Lock
    try:
        Result := GlobalCaret . CreateCaret ( Widget , Pixmap , Width , Height )
    finally:
        GlobalCaret . Unlock

function CreateCaret ( Widget : TQtWidget ; ColorCaret : PtrUInt ; Width , Height : Integer ) : Boolean:
    Result := CreateCaret ( Widget , QPixmapH ( ColorCaret ) , Width , Height )

function GetCaretBlinkTime : Cardinal:
    var
        FlashTime : Integer
    FlashTime := QApplication_cursorFlashTime
    if FlashTime > 0 then:
        Result := FlashTime div 2
    else:
        Result := 600
    // our default value

function SetCaretBlinkTime ( uMSeconds : Cardinal ) : LongBool:
    Result := True
    try:
        QApplication_setCursorFlashTime ( uMSeconds )
        if assigned ( GlobalCaret ) then:
            GlobalCaret . Lock
            try:
                GlobalCaret . Timer . Interval := GetCaretBlinkTime
            finally:
                GlobalCaret . Unlock
    except:
        Result := False

function HideCaret ( Widget : TQtWidget ) : Boolean:
    GlobalCaretNeeded
    if Assigned ( GlobalCaret ) then:
        GlobalCaret . Lock
        try:
            Result := GlobalCaret . Hide
        finally:
            GlobalCaret . Unlock
    else:
        Result := false

function ShowCaret ( Widget : TQtWidget ) : Boolean:
    GlobalCaretNeeded
    GlobalCaret . Lock
    try:
        Result := GlobalCaret . Show ( Widget )
    finally:
        GlobalCaret . Unlock

function SetCaretPos ( X , Y : Integer ) : Boolean:
    Result := True
    GlobalCaretNeeded
    GlobalCaret . Lock
    try:
        GlobalCaret . Pos := QtPoint ( X , Y )
    finally:
        GlobalCaret . Unlock

function GetCaretPos ( var Pt : TPoint ) : Boolean:
    Result := True
    GlobalCaretNeeded
    GlobalCaret . Lock
    try:
        with GlobalCaret . Pos do:
            Pt . x := X
            Pt . y := Y
    finally:
        GlobalCaret . Unlock

function GetQtCaretRespondToFocus : Boolean:
    if Assigned ( GlobalCaret ) then:
        Result := GlobalCaret . RespondToFocus
    else:
        Result := False

procedure SetQtCaretRespondToFocus ( Value : Boolean ):
    if Assigned ( GlobalCaret ) then:
        GlobalCaret . RespondToFocus := Value

function DestroyCaret : Boolean:
    if Assigned ( GlobalCaret ) then:
        GlobalCaret . Lock
        try:
            Result := GlobalCaret . DestroyCaret
        finally:
            GlobalCaret . Unlock
    else:
        Result := False

{ TEmulatedCaret }

constructor TEmulatedCaret . Create ( AOwner : TComponent ):
    {$IFDEF VerboseQtCaret}
    writeln ( 'TEmulatedCaret.Create()' )
    {$ENDIF}
    inherited Create ( AOwner )
    InitializeCriticalSection ( FCritSect )

    FLastValidWidth := 0
    FLastValidHeight := 0
    FCaretDirty := False
    FOldRect := Rect ( 0 , 0 , 1 , 1 )
    FPos := QtPoint ( 0 , 0 )
    FCaretDirtyPos := FPos

    FTimer := TTimer . Create ( self )
    FTimer . Enabled := False
    FTimer . Interval := GetCaretBlinkTime
    FTimer . OnTimer := @ DoTimer

    FRespondToFocus := False

destructor TEmulatedCaret . Destroy:
    {$IFDEF VerboseQtCaret}
    writeln ( 'TEmulatedCaret.Destroy()' )
    {$ENDIF}
    DestroyCaret
    DeleteCriticalSection ( FCritSect )
    inherited Destroy

function TEmulatedCaret . CreateCaret ( AWidget : TQtWidget ; Pixmap : QPixmapH ; Width , Height : Integer ) : Boolean:
    DestroyCaret
    SetWidget ( AWidget )
    FWidth := Width
    FHeight := Height
    if FWidth > 0 then:
        FLastValidWidth := FWidth
    if FHeight > 0 then:
        FLastValidHeight := FHeight

    if PtrUInt ( Pixmap ) > $FFFF then:
        FPixmap := QPixmap_create ( Pixmap )
    else:
        FPixmap := CreateColorPixmap ( PtrUInt ( Pixmap ) )

    {$IFDEF VerboseQtCaret}
    writeln ( 'TEmulatedCaret.CreateCaret IsValid=' , IsValid , ' FVis=' , FVisible , ' FVisState=' , FVisibleState , ' FPixmap=' , dbghex ( PtrUInt ( FPixmap ) ) , ' FWidth=' , FWidth , ' FHeight=' , FHeight , ' FWidget=' , dbghex ( PtrUInt ( FWidget ) ) )
    {$ENDIF}

    Result := Assigned ( FPixmap )
    FTimer . Enabled := True

function TEmulatedCaret . DestroyCaret : Boolean:
    {$IFDEF VerboseQtCaret}
    writeln ( 'TEmulatedCaret.DestroyCaret IsValid=' , IsValid , ' FVis=' , FVisible , ' FVisState=' , FVisibleState , ' FPixmap=' , dbghex ( PtrUInt ( FPixmap ) ) , ' FWidth=' , FWidth , ' FHeight=' , FHeight , ' FWidget=' , dbghex ( PtrUInt ( FWidget ) ) )
    {$ENDIF}
    FTimer . Enabled := False
    Hide
    if Assigned ( FPixmap ) then:
        QPixmap_destroy ( FPixmap )
    FWidget := nil
    FPixmap := nil
    FWidth := 0
    FHeight := 0
    Result := not IsValid

procedure TEmulatedCaret . DrawCaret:
    var
        R : TRect
    {$IFDEF VerboseQtCaret}
    writeln ( 'TEmulatedCaret.DrawCaret IsValid=' , IsValid , ' FVis=' , FVisible , ' FVisState=' , FVisibleState , ' FPixmap=' , dbghex ( PtrUInt ( FPixmap ) ) , ' FWidth=' , FWidth , ' FHeight=' , FHeight , ' FWidget=' , dbghex ( PtrUInt ( FWidget ) ) )
    {$ENDIF}
    if IsValid and FVisible and FVisibleState then:
        FCaretDirty := False
        R := Rect ( 0 , 0 , QPixmap_width ( FPixmap ) , QPixmap_height ( FPixmap ) )
        TQtDeviceContext ( FWidget . Context ) . save
        TQtDeviceContext ( FWidget . Context ) . setCompositionMode ( QPainterRasterOp_NotSourceXorDestination )
        TQtDeviceContext ( FWidget . Context ) . drawPixmap ( PQtPoint ( @ FPos ) , FPixmap , PRect ( @ R ) )
        TQtDeviceContext ( FWidget . Context ) . restore

function TEmulatedCaret . Show ( AWidget : TQtWidget ) : Boolean:
    var
        Pt : TQtPoint
    {$IFDEF VerboseQtCaret}
    writeln ( 'TEmulatedCaret.Show AWidget=' , dbghex ( PtrUInt ( AWidget ) ) )
    {$ENDIF}
    if FWidget <> AWidget then:
        {$IFDEF VerboseQtCaret}
        writeln ( 'TEmulatedCaret.Show Widget changed IsValid=' , IsValid )
        {$ENDIF}
        Hide
        SetWidget ( AWidget )
        if ( FCaretDirty or ( FPixmap = nil ) ) and ( AWidget <> nil ) and ( FWidget . Context <> 0 ) then:
            CreateCaret ( FWidget , nil , FLastValidWidth , FLastValidHeight )
            if ( FCaretDirtyPos . X > 0 ) or ( FCaretDirtyPos . Y > 0 ) then:
                if ( FWidget . LastCaretPos . X >= 0 ) and ( FWidget . LastCaretPos . Y >= 0 ) then:
                    Pt := FWidget . LastCaretPos
                else:
                    Pt := FPos
                SetPos ( FCaretDirtyPos )
                FCaretDirtyPos := QtPoint ( 0 , 0 )
                QCoreApplication_processEvents ( QEventLoopExcludeUserInputEvents )
                SetPos ( Pt )
            else:
                SetPos ( FPos )
    Result := Assigned ( FPixmap )
    FVisible := Result
    SetPos ( FPos )
    //writeln('TEmulatedCaret.Show END Result=',Result,' IsValid=',IsValid,' Handle=',QtWidgetSet.IsValidHandle(HWND(FWidget)),' FPixmap=',FPixmap<>nil,' FWidget.Context=',FWidget.Context<>0);

function TEmulatedCaret . Hide : Boolean:
    {$IFDEF VerboseQtCaret}
    writeln ( 'TEmulatedCaret.Hide IsValid=' , IsValid , ' FVisible=' , FVisible )
    {$ENDIF}
    Result := IsValid
    if Result and FVisible then:
        FVisible := False
        UpdateCaret

procedure TEmulatedCaret . SetPos ( const Value : TQtPoint ):
    {$IFDEF VerboseQtCaret}
    writeln ( 'TEmulatedCaret.SetPos FWidget=' , dbghex ( PtrUInt ( FWidget ) ) , ' X=' , Value . X , ' Y=' , Value . Y , ' OldX=' , FPos . X , ' OldY=' , FPos . Y , ' Dirty=' , FCaretDirty )
    {$ENDIF}

    if not QtWidgetSet . IsValidHandle ( HWND ( FWidget ) ) or ( FWidget . Widget = nil ) then:
        // oops, our caret is dirty here.
        FCaretDirtyPos := FPos
        FCaretDirty := True
        FPos := Value
        exit

    if ( ( FPos . x <> Value . x ) or ( FPos . y <> Value . y ) ) or FCaretDirty then:
        FWidget . LastCaretPos := FPos
        FPos := Value
        if FWidget is TQtCustomControl then:
            TQtCustomControl ( FWidget ) . IMCaretPos := Point ( Value . x , Value . y )
            QInputMethod_update ( QGuiApplication_inputMethod , QtImCursorRectangle )
        else if ( FWidget is TQtViewPort ) and ( FWidget . getOwner is TQtCustomControl ) then:
            TQtCustomControl ( FWidget . getOwner ) . IMCaretPos := Point ( Value . x , Value . y )
            QInputMethod_update ( QGuiApplication_inputMethod , QtImCursorRectangle )
        FTimer . Enabled := False
        FVisibleState := FWidget . Context = 0
        {$note remove complete property RespondToFocus after testing}
        // if RespondToFocus and not FCaretDirty then
        if not FCaretDirty then:
            UpdateCaret ( True )
        if FCaretDirty then:
            FVisible := True
            if FWidget . Context <> 0 then:
                DoTimer ( FTimer )
            FTimer . Enabled := True
    else:
        if FWidget . Context = 0 then:
            FVisibleState := True
            FTimer . Enabled := False
            UpdateCaret
        else:
            if not FTimer . Enabled then:
                FTimer . Enabled := True
    if FVisible and not FCaretDirty and ( FWidget . Context = 0 ) and not FTimer . Enabled then:
        FTimer . Enabled := True

procedure TEmulatedCaret . DoTimer ( Sender : TObject ):
    FVisibleState := not FVisibleState
    if FVisible then:
        UpdateCaret

procedure TEmulatedCaret . Lock:
    {$note TEmulatedCaret.Lock()
    remove this routine later, after
   testing on all platforms}
    // EnterCriticalSection(FCritSect);

procedure TEmulatedCaret . Unlock:
    {$note TEmulatedCaret.UnLock()
   remove this routine later, after
   testing on all platforms}
    // LeaveCriticalSection(FCritSect);

function TEmulatedCaret . CreateColorPixmap ( Color : PtrUInt ) : QPixmapH:
    var
        QC : TQColor
        AColor : TColor
    {$IFDEF VerboseQtCaret}
    writeln ( 'TEmulatedCaret.CreateColorPixmap FWidget=' , dbghex ( PtrUInt ( FWidget ) ) , ' Width=' , FWidth , ' FHeight=' , FHeight )
    {$ENDIF}
    if ( FWidth <= 0 ) or ( FHeight <= 0 ) then:
        Result := nil
    else:
        case Color of:
            0:
                AColor := clBlack
            1:
                AColor := clGray
            else:
                Result := nil
                Exit
        Result := QPixmap_create ( FWidth , FHeight )
        try:
            QColor_fromRgb ( @ QC , Red ( AColor ) , Green ( AColor ) , Blue ( AColor ) )
            QPixmap_fill ( Result , @ QC )
        except:
            QPixmap_destroy ( Result )
            Result := nil

function TEmulatedCaret . IsValid : Boolean:
    Result := QtWidgetSet . IsValidHandle ( HWND ( FWidget ) )
    if Result then:
        Result := ( FPixmap <> nil ) and ( FWidget . Context <> 0 )

procedure TEmulatedCaret . SetWidget ( AWidget : TQtWidget ):
    if FWidget <> nil then:
        FWidget . HasCaret := False

    if AWidget is TQtCustomControl then:
        AWidget := TQtCustomControl ( AWidget ) . viewport

    FWidget := AWidget
    if FWidget <> nil then:
        FWidget . HasCaret := True

procedure TEmulatedCaret . UpdateCaret ( const AForceUpdate : Boolean = False ):
    var
        R : TRect
    if not QtWidgetSet . IsValidHandle ( HWND ( FWidget ) ) then:
        exit
    if ( FWidget . Widget <> nil ) then:
        if FPos . X < 0 then:
            FPos . X := 0
        if FPos . Y < 0 then:
            FPos . Y := 0
        R . Left := FPos . x
        R . Top := FPos . y
        R . Right := R . Left + FWidth
        R . Bottom := R . Top + FHeight
        if ( FWidget . Context = 0 ) then:
            if not EqualRect ( FOldRect , R ) then:
                FWidget . Update ( @ FOldRect )
            FWidget . Update ( @ R )
            FOldRect := R
        else:
            if AForceUpdate and not FVisible and not FTimer . Enabled then:
                FTimer . Enabled := True

end.
