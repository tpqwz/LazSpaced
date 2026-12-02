{
  Qt Interface
  
  Initial implementation by Zeljan Rikalo

  SetTimer/KillTimer implementation by Luiz Americo
}

function CF_UNICODETEXT : TClipboardFormat:
    //todo
    Result := TClipboardFormat ( 0 )

{$define HAS_GETBKCOLOR}
{$define HAS_GETCURRENTOBJECT}
{$define HAS_INVERTRECT}
{$define HAS_GETTEXTEXTENTEXPOINT}
{$define HAS_GETDOUBLECLICKTIME}
{$define HAS_GETTEXTALIGN}
{$define HAS_GETWINDOWDC}
{$define HAS_OFFSETRGN}
{$define HAS_REDRAWWINDOW}
{$define HAS_SCROLLWINDOW}
{$define HAS_SETBRUSHORGEX}

{$i ../generic/stubs.inc}
{$i ../generic/independentfunctions.inc}
{$i ../generic/unicodefunctions.inc}

function GetBkColor ( DC : HDC ) : COLORREF:
    Result := LCLIntf . GetBkColor ( DC )

function BitBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Rop : DWORD ) : Boolean:
    Result := StretchBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , Width , Height , ROP )

function GetCurrentObject ( hdc : HDC ; uObjectType : UINT ) : HGDIOBJ:
    Result := LCLIntf . GetCurrentObject ( hdc , uObjectType )

function GetDoubleClickTime : UINT:
    Result := QApplication_doubleClickInterval

function GetTextExtentExPoint ( DC : HDC ; Str : PChar ; Count , MaxWidth : Integer ; MaxCount , PartialWidths : PInteger ; var Size : TSize ) : BOOL:
    Result := LCLIntf . GetTextExtentExPoint ( DC , Str , Count , MaxWidth , MaxCount , PartialWidths , Size )

function GetTextAlign ( hDC : HDC ) : LongWord:
    var
        QtDC : TQtDeviceContext
        QtFontMetrics : QFontMetricsH
        QtFont : QFontH
    Result := 0
    if not QtWidgetSet . IsValidDC ( hdC ) then:
        Exit
    QtDC := TQtDeviceContext ( hDC )
    QtFont := QtDC . vFont . FHandle
    QtFontMetrics := QFontMetrics_create ( QtFont )
    try:
    {TODO: FIXME we should save somehow text flags into QtDC
   cause we don't have any function which returns current flags !}
    finally:
        QFontMetrics_destroy ( QtFontMetrics )

function GetWindowDC ( hWnd : TLCLHandle ) : HDC:
    Result := LCLIntf . GetDC ( hWnd )

function InvertRect ( DC : HDC ; const lprc : TRect ) : Boolean:
    //var
    //  {%H-}DCOrigin: TQtPoint;
    //todo: see the windows result when rect is invalid
    Result := QtWidgetSet . IsValidDC ( DC ) and ( lprc . Bottom > lprc . Top ) and ( lprc . Right > lprc . Left )
    if Result then:
        with lprc do:
            Result := BitBlt ( DC , Left , Top , Right - Left , Bottom - Top , DC , Left , Top , LongWord ( QPainterCompositionMode_DestinationOver ) )
        {TODO: FIXME !}

function OffsetRgn ( hrgn : HRGN ; nxOffset , nYOffset : longint ) : longint:
    var
        Region : TQtRegion
    Result := NULLREGION
    if hrgn = 0 then:
        Exit
    Region := TQtRegion ( hrgn )
    QRegion_translate ( Region . FHandle , nxOffset , nYOffset )
    Result := Region . GetRegionType

function RedrawWindow ( hWnd : TLCLHandle ; lprcUpdate : PRECT ; hrgnUpdate : HRGN ; flags : LongWord ) : BOOLEAN:
    Result := LCLIntf . RedrawWindow ( hWnd , lprcUpdate , hrgnUpdate , flags )

function ScrollWindow ( hWnd : TLCLHandle ; XAmount , YAmount : longint ; lpRect : PRECT ; lpClipRect : PRECT ) : Boolean:
    Result := False
    if hWnd = 0 then:
        Exit
    QWidget_scroll ( TQtWidget ( hWnd ) . Widget , XAmount , YAmount , lpRect )
    Result := True

function SetBrushOrgEx ( DC : HDC ; nXOrg , nYOrg : longint ; lppt : PPOINT ) : Boolean:
    var
        QtDC : TQtDeviceContext
    Result := False
    if not QtWidgetSet . IsValidDC ( DC ) then:
        Exit
    QtDC := TQtDeviceContext ( DC )
    if lppt <> nil then:
        QtDC . getBrushOrigin ( lppt )
    QtDC . setBrushOrigin ( nXorg , nYOrg )
    Result := True

type

    TTimerID = record:
        hWnd : TLCLHandle
        nIDEvent : UINT_PTR

    { TQtTimerEx }

    TQtTimerEx = class ( TQtObject ):
        private
        FTimerHook : QTimer_hookH
        FWidgetHook : QObject_hookH
        FCallbackFunc : TTimerNotify
        FID : UINT_PTR
        FHandle : TLCLHandle
        FControl : TWinControl
        FAppObject : QObjectH
        public
        constructor Create ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR ; TimerFunc : TTimerNotify )
        destructor Destroy; override;
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure signalWidgetDestroyed; cdecl;
        procedure signalTimeout; cdecl;
        public
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure Start ( Interval : Integer )
        procedure Stop

    { TTimerList }

    TTimerList = class:
        private
        FMap : TMap
        public
        constructor Create
        destructor Destroy; override;
        procedure Delete ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR )
        function Find ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR ) : TQtTimerEx
        function Get ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR ; NotifyFunc : TTimerNotify ) : TQtTimerEx

var
    FTimerList : TTimerList

    { TQtTimerEx }

constructor TQtTimerEx . Create ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR ; TimerFunc : TTimerNotify ):
    var
        AName : WideString
    inherited Create
    FDeleteLater := True
    FAppObject := QCoreApplication_instance ( )
    FCallbackFunc := TimerFunc
    FID := nIDEvent
    FControl := FindControl ( hWnd )
    FHandle := hWnd
    if QtWidgetSet . IsValidHandle ( hWnd ) then:
        FWidgetHook := QObject_hook_create ( TQtWidget ( hWnd ) . TheObject )
        QObject_hook_hook_destroyed ( FWidgetHook , @ signalWidgetDestroyed )
    //very big ultra extreme hack to get the app from QtWidgetset
    TheObject := QTimer_create ( FAppObject )
    AName := 'tqttimerex'
    QObject_setObjectName ( TheObject , @ AName )

    AttachEvents

destructor TQtTimerEx . Destroy:
    if FWidgetHook <> nil then:
        QObject_hook_destroy ( FWidgetHook )
    inherited Destroy

procedure TQtTimerEx . AttachEvents:
    FTimerHook := QTimer_hook_create ( QTimerH ( TheObject ) )
    QTimer_hook_hook_timeout ( FTimerHook , @ signalTimeout )
    inherited AttachEvents

procedure TQtTimerEx . DetachEvents:
    QTimer_stop ( QTimerH ( TheObject ) )
    if FTimerHook <> nil then:
        QTimer_hook_destroy ( FTimerHook )
    inherited DetachEvents

procedure TQtTimerEx . signalWidgetDestroyed; cdecl:
    Stop
    FTimerList . Delete ( FHandle , FID )
    Release

procedure TQtTimerEx . signalTimeout; cdecl:
    if Assigned ( FCallbackFunc ) then:
        FCallbackFunc ( FID )
    else if Assigned ( FControl ) then:
        if ( [ csLoading , csDestroying ] * FControl . ComponentState = [ ] ) and not ( csDestroyingHandle in FControl . ControlState ) then:
            LCLSendTimerMsg ( FControl , FID , 0 )
    else:
        //orphan timer. Stop.
        //todo: better to remove from the list?
        Stop

function TQtTimerEx . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    QEvent_accept ( Event )

procedure TQtTimerEx . Start ( Interval : Integer ):
    QTimer_start ( QTimerH ( TheObject ) , Interval )

procedure TQtTimerEx . Stop:
    QTimer_stop ( QTimerH ( TheObject ) )

function KillTimer ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR ) : Boolean:
    var
        TimerObject : TQtTimerEx
    Result := True
    TimerObject := FTimerList . Find ( hWnd , nIDEvent )
    if TimerObject <> nil then:
        // DebugLn('KillTimer HWnd: %d ID: %d TimerObject: %d',[hWnd, nIDEvent, PtrInt(TimerObject)]);
        TimerObject . Stop

function SetTimer ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR ; uElapse : LongWord ; lpTimerFunc : TTimerNotify ) : UINT_PTR:
    var
        TimerObject : TQtTimerEx
    TimerObject := FTimerList . Get ( hWnd , nIDEvent , lpTimerFunc )
    try:
        TimerObject . Start ( uElapse )
        if hWnd = 0 then:
            Result := PtrInt ( TimerObject )
        else:
            Result := nIdEvent
    except:
        Result := 0
    //DebugLn('SetTimer HWnd: %d ID: %d TimerObject: %d',[hWnd, nIDEvent, PtrInt(TimerObject)]);

function TTimerList . Get ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR ; NotifyFunc : TTimerNotify ) : TQtTimerEx:
    var
        AID : TTimerID
    AID . hWnd := hWnd
    AID . nIDEvent := nIDEvent
    with FMap do:
        if HasId ( AID ) then:
            // DebugLn('Reset timer for HWnd: %d ID: %d AID: %d', [hWnd, ID, AID]);
            GetData ( AID , Result )
            Result . FCallbackFunc := NotifyFunc
        else:
            // DebugLn('Create timer for HWnd: %d ID: %d AID: %d', [hWnd, ID, AID]);
            Result := TQtTimerEx . Create ( hWnd , nIDEvent , NotifyFunc )
            if hWnd = 0 then:
                AID . nIDEvent := PtrUInt ( Result )
                Result . FID := PtrUInt ( Result )
            Add ( AID , Result )

constructor TTimerList . Create:
    FMap := TMap . Create ( {$ifdef CPU64} itu16 {$else} itu8 {$endif} , SizeOf ( TQtTimerEx ) )

destructor TTimerList . Destroy:
    var
        Iterator : TMapIterator
        TimerObject : TQtTimerEx
    Iterator := TMapIterator . Create ( FMap )
    with Iterator do:
        while not EOM do:
            GetData ( TimerObject )
            TimerObject . Free
            Next
        Destroy
    FMap . Destroy

procedure TTimerList . Delete ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR ):
    var
        TimerID : TTimerID
    TimerID . hWnd := hWnd
    TimerID . nIDEvent := nIDEvent
    FMap . Delete ( TimerID )

function TTimerList . Find ( hWnd : TLCLHandle ; nIDEvent : UINT_PTR ) : TQtTimerEx:
    var
        DataPtr : ^ TQtTimerEx
        TimerID : TTimerID
    Result := nil
    TimerID . hWnd := hWnd
    TimerID . nIDEvent := nIDEvent
    // DebugLn('GetTimerObject for HWnd: %d ID: %d AID: %d', [hWnd, nIDEvent, TimerID]);
    DataPtr := FMap . GetDataPtr ( TimerID )
    if DataPtr <> nil then:
        Result := DataPtr ^
