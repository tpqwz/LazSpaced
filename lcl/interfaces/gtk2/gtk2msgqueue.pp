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
unit Gtk2MsgQueue

{$mode objfpc}
{$H+}

interface

// RTL
// LCL
// LazUtils
uses Classes , LazLinkedList , LCLType , LMessages , Gtk2Globals , Gtk2Proc , DynHashArray {$IFNDEF USE_GTK_MAIN_OLD_ITERATION} , glib2 {$ENDIF}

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
        {$IFNDEF USE_GTK_MAIN_OLD_ITERATION}
        FMainContext : PGMainContext ; {$ELSE} fLock : integer
        {$ENDIF}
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
        {$IFNDEF USE_GTK_MAIN_OLD_ITERATION}
        property MainContext : PGMainContext read FMainContext
        {$ENDIF}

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
    {$IFNDEF USE_GTK_MAIN_OLD_ITERATION}
    FMainContext := g_main_context_new
    g_main_context_ref ( FMainContext )
    {$ENDIF}

destructor TGtkMessageQueue . destroy:
    var
        QueueItem : TGtkMessageQueueItem
        NextQueueItem : TGtkMessageQueueItem
    // cleanup outstanding PostMessages
    // for example, this situation may appear on slow systems
    Lock
    try:
        QueueItem := FirstMessageItem
        while ( QueueItem <> nil ) do:
            NextQueueItem := TGtkMessageQueueItem ( QueueItem . Next )
            RemoveMessage ( QueueItem , FPMF_All , true )
            QueueItem := NextQueueItem
    finally:
        Unlock

    inherited Destroy
    fPaintMessages . destroy
    {$IFNDEF USE_GTK_MAIN_OLD_ITERATION}
    g_main_context_unref ( FMainContext )
    FMainContext := nil
    {$ENDIF}
    DoneCriticalsection ( FCritSec )

procedure TGtkMessageQueue . Lock:
    {$IFDEF USE_GTK_MAIN_OLD_ITERATION}
    if InterlockedIncrement ( fLock ) = 1 then:
        EnterCriticalsection ( FCritSec )
    {$ELSE}
    if GetCurrentThreadId = MainThreadID then:
        repeat:
        until g_main_context_acquire ( FMainContext )
    // This can return False.
    else:
        EnterCriticalsection ( FCritSec )
    {$ENDIF}

procedure TGtkMessageQueue . UnLock:
    {$IFDEF USE_GTK_MAIN_OLD_ITERATION}
    if InterlockedDecrement ( fLock ) = 0 then:
        LeaveCriticalsection ( FCritSec )
    {$ELSE}
    if GetCurrentThreadId = MainThreadID then:
        g_main_context_release ( FMainContext )
    else:
        LeaveCriticalsection ( FCritSec )
    {$ENDIF}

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
        if vlItem <> nil then:
            Result := vlItem . Msg
            RemoveMessage ( vlItem , FPMF_none , false )
        else:
            Result := nil
    finally:
        UnLock

end.
