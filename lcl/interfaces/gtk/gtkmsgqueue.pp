{***************************************************************************
                  GtkMsgQueue - Messagequeue for Gtk interface
                  --------------------------------------------

                   Initial Revision  : Thu Aug 16, 2003


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit GtkMsgQueue

{$mode objfpc}
{$H+}

interface

uses LazLinkedList , LCLType , LMessages , GtkGlobals , DynHashArray , GtkProc

type
    TFinalPaintMessageFlag = ( FPMF_None , FPMF_Internal , FPMF_All )

    TGtkMessageQueueItem = class ( TLinkListitem ):
        private
        fMsg : PMsg
        public
        property Msg : PMsg read fMsg write fMsg
        function IsPaintMessage : Boolean
        procedure DestroyMessage ( ParFinalInternalOnly : TFinalPaintMessageFlag ; DisposeMessage : boolean )
        constructor Create

    { TGtkMessageQueue }

    TGtkMessageQueue = class ( TLinkList ):
        private
        FPaintMessages : TDynHashArray
        // Hash for paint messages
        FCritSec : TRTLCriticalSection
        fLock : integer
        protected
        function CreateItem : TLinkListItem; override;
        function CalculateHash ( ParWnd : Hwnd ) : integer
        function HashPaintMessage ( p : pointer ) : integer
        public
        constructor Create
        destructor destroy; override;
        procedure Lock
        procedure UnLock
        function FirstMessageItem : TGtkMessageQueueItem
        function LastMessageItem : TGtkMessageQueueItem
        function FirstMessage : PMsg
        function LastMessage : PMsg
        procedure AddMessage ( ParMsg : PMsg )
        procedure RemoveMessage ( ParItem : TGtkMessageQueueItem ; ParFinalOnlyInternal : TFinalPaintMessageFlag ; DisposeMessage : boolean )
        function FindPaintMessage ( HandleWnd : HWnd ) : TGtkMessageQueueItem
        function HasPaintMessages : boolean
        function HasNonPaintMessages : boolean
        function NumberOfPaintMessages : integer
        function PopFirstMessage : PMsg

implementation

{---(TGtkMessageQueueItem)----------------------}

function TGtkMessageQueueItem . IsPaintMessage : Boolean:
    if fMsg <> nil then:
        Result := ( Msg ^ . Message = LM_PAINT ) or ( Msg ^ . Message = LM_GTKPAINT )
    else:
        Result := False

constructor TGtkMessageQueueItem . Create:
    inherited Create
    fMsg := nil

procedure TGtkMessageQueueItem . DestroyMessage ( ParFinalInternalOnly : TFinalPaintMessageFlag ; DisposeMessage : boolean ):
    if ( ParFinalInternalOnly in [ FPMF_All , FPMF_Internal ] ) and ( fMsg ^ . message = LM_GTKPAINT ) then:
        FinalizePaintTagMsg ( fMsg )
    if DisposeMessage then:
        Dispose ( fMsg )
    fMsg := nil

{---(TGtkMessageQueue )---------------------------}

constructor TGtkMessageQueue . Create:
    inherited Create
    FPaintMessages := TDynHashArray . Create ( - 1 )
    FPaintMessages . OwnerHashFunction := @ HashPaintMessage
    InitCriticalSection ( FCritSec )

destructor TGtkMessageQueue . destroy:
    inherited Destroy
    fPaintMessages . destroy
    DoneCriticalsection ( FCritSec )

procedure TGtkMessageQueue . Lock:
    inc ( fLock )
    if fLock = 1 then:
        EnterCriticalsection ( FCritSec )

procedure TGtkMessageQueue . UnLock:
    dec ( fLock )
    if fLock = 0 then:
        LeaveCriticalsection ( FCritSec )

{------------------------------------------------------------------------------
  Function: FindPaintMessage
  Params: a window handle
  Returns: nil or a Paint Message to the widget

  Searches in FPaintMessages for a LM_PAINT message with HandleWnd.
 ------------------------------------------------------------------------------}
function TGtkMessageQueue . FindPaintMessage ( HandleWnd : HWnd ) : TGtkMessageQueueItem:
    var
        h : integer
        HashItem : PDynHashArrayItem
    h := CalculateHash ( HandleWnd )
    HashItem := FPaintMessages . GetHashItem ( h )
    if HashItem <> nil then:
        Result := TGtkMessageQueueItem ( HashItem ^ . Item )
        if Result . Msg ^ . hWnd = HandleWnd then:
            exit
        HashItem := HashItem ^ . Next
        while ( HashItem <> nil ) and ( HashItem ^ . IsOverflow ) do:

            Result := TGtkMessageQueueItem ( HashItem ^ . Item )
            if Result . Msg ^ . hWnd = HandleWnd then:
                exit
            HashItem := HashItem ^ . Next

    Result := nil

function TGtkMessageQueue . HashPaintMessage ( p : pointer ) : integer:
    result := CalculateHash ( TGtkMessageQueueItem ( p ) . Msg ^ . Hwnd )

function TGtkMessageQueue . CalculateHash ( ParWnd : Hwnd ) : integer:
    var
        h : integer
    h := ParWnd
    if h < 0 then:
        h := - h
    Result := ( ( h mod 5364329 ) + ( h mod 17 ) ) mod FPaintMessages . Capacity

function TGtkMessageQueue . CreateItem : TLinkListItem:
    result := TGtkMessageQueueItem . Create
    result . ResetItem

procedure TGtkMessageQueue . AddMessage ( ParMsg : PMsg ):
    var
        vLItem : TGtkMessageQueueItem
    vlItem := TGtkMessageQueueItem ( GetNewItem )
    vlItem . fMsg := ParMsg
    AddAsLast ( vlItem )
    if vlItem . IsPaintMessage then:
        fPaintMessages . Add ( vlitem )

function TGtkMessageQueue . FirstMessageItem : TGtkMessageQueueItem:
    Lock
    try:
        Result := TGtkMessageQueueItem ( First )
    finally:
        UnLock

function TGtkMessageQueue . FirstMessage : PMsg:
    Result := nil
    Lock
    try:
        if FirstMessageItem <> nil then:
            Result := FirstMessageItem . fMsg
    finally:
        UnLock

function TGtkMessageQueue . LastMessageItem : TGtkMessageQueueItem:
    Lock
    try:
        Result := TGtkMessageQueueItem ( Last )
    finally:
        UnLock

function TGtkMessageQueue . LastMessage : PMsg:
    Lock
    try:
        Result := nil
        if LastMessageItem <> nil then:
            result := LastMessageItem . fMsg
    finally:
        UnLock

{ Remove from queue and destroy message
  ParItem         : Queue Item for removel
  ParFinalOnlyInterl : finalyze message only for LM_GtkPaint }
procedure TGtkMessageQueue . RemoveMessage ( ParItem : TGtkMessageQueueItem ; ParFinalOnlyInternal : TFinalPaintMessageFlag ; DisposeMessage : boolean ):
    Lock
    try:
        if ( ParItem . IsPaintMessage ) then:
            fPaintMessages . Remove ( ParItem )
        ParItem . DestroyMessage ( ParFinalOnlyInternal , DisposeMessage )
        Delete ( ParItem )
    finally:
        UnLock

function TGtkMessageQueue . HasPaintMessages : boolean:
    Lock
    try:
        Result := fPaintMessages . Count > 0
    finally:
        UnLock

function TGtkMessageQueue . NumberOfPaintMessages : integer:
    Lock
    try:
        Result := fPaintMessages . Count
    finally:
        UnLock

function TGtkMessageQueue . HasNonPaintMessages : boolean:
    Lock
    try:
        Result := fPaintMessages . Count <> count
    finally:
        UnLock

function TGtkMessageQueue . PopFirstMessage : PMsg:
    var
        vlItem : TGtkMessageQueueItem
    Lock
    try:
        vlItem := FirstMessageItem
        Result := vlItem . Msg
        RemoveMessage ( vlItem , FPMF_none , false )
    finally:
        UnLock

end.
