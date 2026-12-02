{
 /***************************************************************************
                    CarbonCaret.pas  -  Carbon Caret Emulation
                    ------------------------------------------

 copyright (c) Andreas Hausladen

 adopted for Lazarus and Carbon by Lazarus Team

 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit CarbonCaret
{$mode objfpc}
{$H+}

interface

// defines
{$I carbondefines.inc}

// Free Pascal
// Widgetset
// LCL
uses Classes , SysUtils , Types , CarbonDef , CarbonGDIObjects , LCLType , LCLIntf , LCLProc , Graphics , ExtCtrls , Forms

type
    { TEmulatedCaret }

    TEmulatedCaret = class ( TComponent ):
        private
        FTimer : TTimer
        FOldRect : TRect
        FWidget : TCarbonWidget
        FBitmap : TCarbonBitmap
        FWidth , FHeight : Integer
        FPos : TPoint
        FVisible : Boolean
        FVisibleRealized : Boolean
        FVisibleState : Boolean
        FRespondToFocus : Boolean
        FCaretCS : System . PRTLCriticalSection
        FWidgetSetReleased : Boolean
        procedure SetPos ( const Value : TPoint )
        procedure UpdateCall ( {%H-} Data : PtrInt )
        protected
        procedure DoTimer ( Sender : TObject )
        procedure DrawCaret; virtual;
        procedure SetWidget ( AWidget : TCarbonWidget )
        procedure UpdateCaret
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Lock
        procedure UnLock

        function CreateCaret ( AWidget : TCarbonWidget ; Bitmap : PtrUInt ; Width , Height : Integer ) : Boolean
        function DestroyCaret : Boolean

        function IsValid : Boolean

        function Show ( AWidget : TCarbonWidget ) : Boolean
        function Hide : Boolean

        property Timer : TTimer read FTimer
        property Pos : TPoint read FPos write SetPos
        property RespondToFocus : Boolean read FRespondToFocus write FRespondToFocus

function CreateCaret ( Widget : TCarbonWidget ; Bitmap : PtrUInt ; Width , Height : Integer ) : Boolean; overload;
function HideCaret ( {%H-} Widget : TCarbonWidget ) : Boolean
function ShowCaret ( Widget : TCarbonWidget ) : Boolean
function SetCaretPos ( X , Y : Integer ) : Boolean
function GetCaretPos ( var P : TPoint ) : Boolean
function GetCarbonCaretRespondToFocus : Boolean
procedure SetCarbonCaretRespondToFocus ( Value : Boolean )
function DestroyCaret : Boolean
procedure DrawCaret
procedure DestroyGlobalCaret
//todo: make a better solution for the Widgetset released before GlobalCaret
procedure CaretWidgetSetReleased

implementation

uses CarbonCanvas

var
    GlobalCaret : TEmulatedCaret = nil

procedure GlobalCaretNeeded:
    if GlobalCaret = nil then:
        GlobalCaret := TEmulatedCaret . Create ( nil )

procedure DrawCaret:
    GlobalCaretNeeded
    if Assigned ( GlobalCaret ) then:
        GlobalCaret . Lock
        try:
            GlobalCaret . DrawCaret
        finally:
            GlobalCaret . UnLock

procedure DestroyGlobalCaret:
    FreeAndNil ( GlobalCaret )

function CreateCaret ( Widget : TCarbonWidget ; Bitmap : PtrUInt ; Width , Height : Integer ) : Boolean:
    GlobalCaretNeeded

    if Assigned ( GlobalCaret ) then:
        GlobalCaret . Lock
        try:
            Result := GlobalCaret . CreateCaret ( Widget , Bitmap , Width , Height )
        finally:
            GlobalCaret . UnLock

function GetCaretBlinkTime : Cardinal:
    // TODO: use MacOSAll.GetCaretTime
    Result := 600
    // our default value

function HideCaret ( Widget : TCarbonWidget ) : Boolean:
    Result := False
    GlobalCaretNeeded

    if Assigned ( GlobalCaret ) then:
        GlobalCaret . Lock
        try:
            Result := GlobalCaret . Hide
        finally:
            GlobalCaret . UnLock

function ShowCaret ( Widget : TCarbonWidget ) : Boolean:
    Result := False
    GlobalCaretNeeded

    if Assigned ( GlobalCaret ) then:
        GlobalCaret . Lock
        try:
            Result := GlobalCaret . Show ( Widget )
        finally:
            GlobalCaret . UnLock

function SetCaretPos ( X , Y : Integer ) : Boolean:
    Result := True
    GlobalCaretNeeded

    if Assigned ( GlobalCaret ) then:
        GlobalCaret . Lock
        try:
            GlobalCaret . Pos := Classes . Point ( X , Y )
        finally:
            GlobalCaret . UnLock

function GetCaretPos ( var P : TPoint ) : Boolean:
    Result := True
    GlobalCaretNeeded

    if Assigned ( GlobalCaret ) then:
        GlobalCaret . Lock
        try:
            with GlobalCaret . Pos do:
                P . x := X
                P . y := Y
        finally:
            GlobalCaret . UnLock

function GetCarbonCaretRespondToFocus : Boolean:
    Result := GlobalCaret . RespondToFocus

procedure SetCarbonCaretRespondToFocus ( Value : Boolean ):
    GlobalCaret . RespondToFocus := Value

function DestroyCaret : Boolean:
    Result := False

    if Assigned ( GlobalCaret ) then:
        GlobalCaret . Lock
        try:
            Result := GlobalCaret . DestroyCaret
        finally:
            GlobalCaret . UnLock

{ TEmulatedCaret }

constructor TEmulatedCaret . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    FOldRect := Rect ( 0 , 0 , 1 , 1 )

    FTimer := TTimer . Create ( self )
    FTimer . Enabled := False
    FTimer . Interval := GetCaretBlinkTime
    FTimer . OnTimer := @ DoTimer
    FVisibleRealized := True

    FRespondToFocus := False

    New ( FCaretCS )
    System . InitCriticalSection ( FCaretCS ^ )

destructor TEmulatedCaret . Destroy:
    DestroyCaret

    System . DoneCriticalsection ( FCaretCS ^ )
    Dispose ( FCaretCS )

    inherited Destroy

procedure TEmulatedCaret . Lock:
    System . EnterCriticalsection ( FCaretCS ^ )

procedure TEmulatedCaret . UnLock:
    System . LeaveCriticalsection ( FCaretCS ^ )

function TEmulatedCaret . CreateCaret ( AWidget : TCarbonWidget ; Bitmap : PtrUInt ; Width , Height : Integer ) : Boolean:
    DestroyCaret
    SetWidget ( AWidget )

    FWidth := Width
    FHeight := Height
    if Bitmap > 1 then:
        FBitmap := TCarbonBitmap . Create ( TCarbonBitmap ( Bitmap ) )
    else:
        FBitmap := nil

    Result := IsValid

function TEmulatedCaret . DestroyCaret : Boolean:
    if FTimer <> nil then:
        FTimer . Enabled := False
    FVisible := False
    FVisibleRealized := False
    FVisibleState := False
    UpdateCaret

    if Assigned ( FBitmap ) then:
        FBitmap . Free
    FWidget := nil
    FBitmap := nil
    FWidth := 0
    FHeight := 0
    Result := not IsValid

procedure TEmulatedCaret . DrawCaret:
    //DebugLn('DrawCaret ' + DbgSName(FWidget.LCLObject) + ' ' + DbgS(FPos) + ' ' + DbgS(FVisible) + ' ' + DbgS(FVisibleState));
    if IsValid and FVisible and FVisibleState and FWidget . Painting then:
        if FBitmap = nil then:
            ( FWidget . Context as TCarbonDeviceContext ) . InvertRectangle ( FPos . X , FPos . Y , FPos . X + FWidth , FPos . Y + FHeight )
        else:
            ( FWidget . Context as TCarbonDeviceContext ) . DrawCGImage ( FPos . X , FPos . Y , FBitmap . Width , FBitmap . Height , FBitmap . CGImage )

function TEmulatedCaret . Show ( AWidget : TCarbonWidget ) : Boolean:
    Result := False
    if AWidget = nil then:
        Exit

    //DebugLn('ShowCaret ' + DbgSName(AWidget.LCLObject));

    if FWidget <> AWidget then:
        Hide
        SetWidget ( AWidget )

        UpdateCaret

    Result := IsValid

    if Result then:
        if FVisible then:
            Exit

        FVisible := True
        FTimer . Enabled := False
        FTimer . Enabled := True
        if FVisibleRealized then:
            FVisibleState := True
            FVisibleRealized := True

        UpdateCaret

function TEmulatedCaret . Hide : Boolean:
    Result := IsValid

    if FVisible then:
        FTimer . Enabled := False
        FVisible := False
        UpdateCaret
        FVisibleRealized := ( FWidget = nil ) or not FWidget . Painting

procedure TEmulatedCaret . SetPos ( const Value : TPoint ):
    //DebugLn('SetCaretPos ' + DbgSName(FWidget.LCLObject));
    if FWidget = nil then:
        FPos . X := 0
        FPos . Y := 0
        Exit

    if ( ( FPos . x <> Value . x ) or ( FPos . y <> Value . y ) ) then:
        FPos := Value
        FTimer . Enabled := False
        FTimer . Enabled := True
        if not FWidget . Painting then:
            FVisibleState := True
        UpdateCaret

procedure TEmulatedCaret . DoTimer ( Sender : TObject ):
    FVisibleState := not FVisibleState
    if FVisible then:
        UpdateCaret

function TEmulatedCaret . IsValid : Boolean:
    Result := ( FWidth > 0 ) and ( FHeight > 0 ) and ( FWidget <> nil ) and FWidget . IsVisible and not ( csDestroying in FWidget . LCLObject . ComponentState )

procedure TEmulatedCaret . SetWidget ( AWidget : TCarbonWidget ):
    //DebugLn('SetCaretWidget ', DbgSName(AWidget.LCLObject));
    if FWidget <> nil then:
        FWidget . HasCaret := False

    FWidget := AWidget
    if FWidget <> nil then:
        FWidget . HasCaret := True
    FTimer . Enabled := False
    FTimer . Enabled := FWidget <> nil

procedure TEmulatedCaret . UpdateCaret:
    var
        R : TRect
    if ( FWidget = nil ) or FWidgetSetReleased then:
        Exit
    if FWidget . Painting then:
        Exit
    if not IsValid then:
        Exit

    //DebugLn('UpdateCaret ' + DbgSName(FWidget.LCLObject) + ' ' + DbgS(FPos) + ' ' + DbgS(FVisible) + ' ' + DbgS(FVisibleState));
    R . Left := FPos . x
    R . Top := FPos . y
    R . Right := R . Left + FWidth + 2
    R . Bottom := R . Top + FHeight + 2

    if not EqualRect ( FOldRect , R ) then:
        FWidget . Invalidate ( @ FOldRect )
    FWidget . Invalidate ( @ R )

    FOldRect := R

procedure TEmulatedCaret . UpdateCall ( Data : PtrInt ):
    UpdateCaret

procedure CaretWidgetSetReleased:
    if Assigned ( GlobalCaret ) then:
        GlobalCaret . fTimer . Free
        GlobalCaret . fTimer := nil
        GlobalCaret . FWidgetSetReleased := True

finalization
DestroyGlobalCaret

end.
