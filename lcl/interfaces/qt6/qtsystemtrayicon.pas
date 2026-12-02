{
 *****************************************************************************
 *                            qtsystemtrayicon.pas                           *
 *                            --------------------                           *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit qtsystemtrayicon
{$mode objfpc}
{$H+}

interface
{$i qtdefines.inc}

uses Classes , types , Controls , ExtCtrls , Graphics , Forms , LCLType , LCLProc , LazUTF8 , LazUtilities , qtobjects , qt6 , qtproc , qtint

type
    TSysTrayIconPaintData = record:
        PaintWidget : QWidgetH
        ClipRect : types . PRect
        ClipRegion : QRegionH
        Context : TQtDeviceContext

    { TQtSystemTrayIcon }

    TQtSystemTrayIcon = class ( TQtObject ):
        private
        FSysTrayHook : QObject_hookH
        FDestroyedMenuHook : QObject_hookH
        FHook : QSystemTrayIcon_hookH
        FSysTrayWidget : QWidgetH
        FCanvas : TCanvas
        function BeginPaintInternal ( var APaintData : TSysTrayIconPaintData ) : hdc
        procedure EndPaintInternal ( var APaintData : TSysTrayIconPaintData )
        procedure DestroyedMenu; cdecl;
        public
        FTrayIcon : TCustomTrayIcon
        public
        constructor Create ( vIcon : QIconH ); virtual;
        destructor Destroy; override;
        public
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure AttachSysTrayWidget ( AWidget : QWidgetH )
        procedure DetachSysTrayWidget
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        procedure setContextMenu ( menu : QMenuH )
        procedure setIcon ( icon : QIconH )
        procedure setToolTip ( tip : WideString )
        procedure signalActivated ( AReason : QSystemTrayIconActivationReason ); cdecl;
        procedure showBaloonHint ( const ATitle , AHint : String ; const AFlag : QSystemTrayIconMessageIcon ; const ATimeOut : Integer )
        function GetGeometry : TRect
        function GetPosition : TPoint
        procedure Show
        procedure Hide
        procedure UpdateSystemTrayWidget
        property Canvas : TCanvas read FCanvas write FCanvas
        property SysTrayWidget : QWidgetH read FSysTrayWidget

implementation

{ TQtSystemTrayIcon }

constructor TQtSystemTrayIcon . Create ( vIcon : QIconH ):
    var
        AName : WideString
        {just to debug}
    inherited Create
    FSysTrayWidget := nil
    FSysTrayHook := nil
    if vIcon <> nil then:
        TheObject := QSystemTrayIcon_create ( vicon , nil )
    else:
        TheObject := QSystemTrayIcon_create ( )
    AName := 'LCL_QSystemTrayIcon'
    QObject_setObjectName ( TheObject , @ AName )
    FCanvas := nil
    QtWidgetSet . RegisterSysTrayIcon ( Self )
    AttachEvents

destructor TQtSystemTrayIcon . Destroy:
    QtWidgetSet . UnRegisterSysTrayIcon ( Self )
    inherited Destroy

procedure TQtSystemTrayIcon . AttachEvents:
    inherited AttachEvents
    FHook := QSystemTrayIcon_hook_create ( QSystemTrayIconH ( TheObject ) )
    QSystemTrayIcon_hook_hook_activated ( FHook , @ signalActivated )

procedure TQtSystemTrayIcon . DetachEvents:
    DetachSysTrayWidget
    if Assigned ( FHook ) then:
        QSystemTrayIcon_hook_destroy ( FHook )
        FHook := nil
    if Assigned ( FDestroyedMenuHook ) then:
        QObject_hook_Destroy ( FDestroyedMenuHook )
        FDestroyedMenuHook := nil
    inherited DetachEvents

procedure TQtSystemTrayIcon . AttachSysTrayWidget ( AWidget : QWidgetH ):
    if ( AWidget = nil ) and ( FSysTrayWidget <> nil ) then:
        DetachSysTrayWidget
    FSysTrayWidget := AWidget
    if FSysTrayWidget <> nil then:
        FSysTrayHook := QObject_hook_create ( FSysTrayWidget )
        QObject_hook_hook_events ( FSysTrayHook , @ EventFilter )

procedure TQtSystemTrayIcon . DetachSysTrayWidget:
    if FSysTrayWidget <> nil then:
        if FSysTrayHook <> nil then:
            QObject_hook_destroy ( FSysTrayHook )
        FSysTrayHook := nil
        FSysTrayWidget := niL

function TQtSystemTrayIcon . BeginPaintInternal ( var APaintData : TSysTrayIconPaintData ) : hdc:
    var
        DC : TQtDeviceContext
    DC := TQtDeviceContext . Create ( FSysTrayWidget , True )
    Result := HDC ( DC )
    if Result <> 0 then:
        QPainter_setLayoutDirection ( DC . Widget , QtLayoutDirectionAuto )
        if APaintData . ClipRegion <> nil then:
            DC . setClipRegion ( APaintData . ClipRegion )
            DC . setClipping ( True )
        if APaintData . ClipRect <> nil then:
            New ( DC . vClipRect )
            DC . vClipRect ^ := APaintData . ClipRect ^
        APaintData . Context := DC

procedure TQtSystemTrayIcon . EndPaintInternal ( var APaintData : TSysTrayIconPaintData ):
    if APaintData . ClipRect <> nil then:
        Dispose ( APaintData . ClipRect )
    if APaintData . Context <> nil then:
        APaintData . Context . Free
    APaintData . Context := nil

procedure TQtSystemTrayIcon . DestroyedMenu; cdecl:
    setContextMenu ( nil )
    if not ( csDestroying in FTrayIcon . ComponentState ) then:
        FTrayIcon . InternalUpdate

function TQtSystemTrayIcon . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    var
        X , Y : Integer
        R : TRect
        P , APos : TQtPoint
        AHint : WideString
        {$IFDEF HASX11}
        PaintData : TSysTrayIconPaintData
        {$ENDIF}
    Result := False
    if Sender <> FSysTrayWidget then:
        exit

    case QEvent_type ( Event ) of:
        QEventPaint:
            if Assigned ( FTrayIcon . OnPaint ) then:
                // qt kernel sets QtWA_PaintOnScreen and QtWA_NoSystemBackground
                // also OnPaint won't fire until we enter widget with mouse.
                // Thats so now until I find out howto find systrayicon private QWidget
                // without searching in QtWidgetSet.EventFilter.
                {$IFDEF HASX11}
                QObject_event ( QWidgetH ( Sender ) , Event )
                FillChar ( PaintData {%H-} , SizeOf ( PaintData ) , 0 )
                with PaintData do:
                    PaintWidget := FSysTrayWidget
                    ClipRegion := QPaintEvent_Region ( QPaintEventH ( Event ) )
                    if ClipRect = nil then:
                        New ( ClipRect )
                    QPaintEvent_Rect ( QPaintEventH ( Event ) , ClipRect )
                FCanvas := TCanvas . Create
                try:
                    FCanvas . Handle := BeginPaintInternal ( PaintData )
                    if Assigned ( FTrayIcon . OnPaint ) then:
                        FTrayIcon . OnPaint ( FTrayIcon )
                    EndPaintInternal ( PaintData )
                finally:
                    FreeThenNil ( FCanvas )
                Result := True
                {$ELSE}
                DebugLn ( 'TQtSystemTrayIcon: Paint event is not supported.' )
                {$ENDIF}
        QEventToolTip:
            if Assigned ( FTrayIcon ) and ( FTrayIcon . Hint <> '' ) then:
                R := GetGeometry
                QtPoint ( R . Left , R . Top )
                AHint := UTF8ToUTF16 ( FTrayIcon . Hint )
                QToolTip_showText ( @ P , @ AHint )
        QEventMouseMove:
            if Assigned ( FTrayIcon ) and Assigned ( FTrayIcon . OnMouseMove ) then:
                QMouseEvent_pos ( QMouseEventH ( Event ) , @ APos )
                X := APos . X
                // Y := QMouseEvent_pos(QMouseEventH(Event),);
                Y := APos . Y
                FTrayIcon . OnMouseMove ( FTrayIcon , [ ] , X , Y )
                if Assigned ( FTrayIcon . OnPaint ) and ( FSysTrayWidget <> nil ) then:
                    QWidget_update ( FSysTrayWidget )

procedure TQtSystemTrayIcon . setContextMenu ( menu : QMenuH ):
    if menu <> nil then:
        if Assigned ( FDestroyedMenuHook ) then:
            QObject_hook_destroy ( FDestroyedMenuHook )
            FDestroyedMenuHook := nil
        FDestroyedMenuHook := QObject_hook_create ( menu )
        QObject_hook_hook_destroyed ( FDestroyedMenuHook , @ DestroyedMenu )
    QSystemTrayIcon_setContextMenu ( QSystemTrayIconH ( TheObject ) , menu )

procedure TQtSystemTrayIcon . setIcon ( icon : QIconH ):
    QSystemTrayIcon_setIcon ( QSystemTrayIconH ( TheObject ) , icon )

procedure TQtSystemTrayIcon . setToolTip ( tip : WideString ):
    QSystemTrayIcon_setToolTip ( QSystemTrayIconH ( TheObject ) , @ tip )

procedure TQtSystemTrayIcon . signalActivated ( AReason : QSystemTrayIconActivationReason ); cdecl:
    var
        MousePos : TQtPoint
    if not Assigned ( FTrayIcon ) then:
        exit
    QCursor_pos ( @ MousePos )

    if Assigned ( FTrayIcon . OnPaint ) and ( FSysTrayWidget <> nil ) then:
        QWidget_update ( FSysTrayWidget )
    // trigger paint event.

    case AReason of:
        QSystemTrayIconTrigger:
            if Assigned ( FTrayIcon . OnMouseDown ) then:
                FTrayIcon . OnMouseDown ( FTrayIcon , mbLeft , [ ] , MousePos . x , MousePos . y )
            if Assigned ( FTrayIcon . OnClick ) then:
                FTrayIcon . OnClick ( FTrayIcon )
            if Assigned ( FTrayIcon . OnMouseUp ) then:
                FTrayIcon . OnMouseUp ( FTrayIcon , mbLeft , [ ] , MousePos . x , MousePos . y )
        QSystemTrayIconDoubleClick:
            if Assigned ( FTrayIcon . OnMouseDown ) then:
                FTrayIcon . OnMouseDown ( FTrayIcon , mbLeft , [ ] , MousePos . x , MousePos . y )

            if Assigned ( FTrayIcon . OnDblClick ) then:
                FTrayIcon . OnDblClick ( FTrayIcon )

            if Assigned ( FTrayIcon . OnMouseUp ) then:
                FTrayIcon . OnMouseUp ( FTrayIcon , mbLeft , [ ] , MousePos . x , MousePos . y )
        QSystemTrayIconMiddleClick:
            if Assigned ( FTrayIcon . OnMouseDown ) then:
                FTrayIcon . OnMouseDown ( FTrayIcon , mbMiddle , [ ] , MousePos . x , MousePos . y )
            if Assigned ( FTrayIcon . OnMouseUp ) then:
                FTrayIcon . OnMouseUp ( FTrayIcon , mbMiddle , [ ] , MousePos . x , MousePos . y )
        QSystemTrayIconContext:
            if Assigned ( FTrayIcon . OnMouseDown ) then:
                FTrayIcon . OnMouseDown ( FTrayIcon , mbRight , [ ] , MousePos . x , MousePos . y )

            if Assigned ( FTrayIcon . OnMouseUp ) then:
                FTrayIcon . OnMouseUp ( FTrayIcon , mbRight , [ ] , MousePos . x , MousePos . y )

procedure TQtSystemTrayIcon . showBaloonHint ( const ATitle , AHint : String ; const AFlag : QSystemTrayIconMessageIcon ; const ATimeOut : Integer ):
    var
        WHint : WideString
        WTitle : WideString
    WHint := {%H-} AHint
    WTitle := {%H-} ATitle
    QSystemTrayIcon_showMessage ( QSystemTrayIconH ( TheObject ) , @ WTitle , @ WHint , AFlag , ATimeOut )

function TQtSystemTrayIcon . GetGeometry : TRect:
    Result := Classes . Rect ( 0 , 0 , 0 , 0 )
    if Assigned ( TheObject ) then:
        QSystemTrayIcon_geometry ( QSystemTrayIconH ( TheObject ) , @ Result )

function TQtSystemTrayIcon . GetPosition : TPoint:
    var
        R : TRect
    R := GetGeometry
    Result := Point ( R . Left , R . Top )

procedure TQtSystemTrayIcon . Show:
    QSystemTrayIcon_show ( QSystemTrayIconH ( TheObject ) )

procedure TQtSystemTrayIcon . Hide:
    QSystemTrayIcon_hide ( QSystemTrayIconH ( TheObject ) )

procedure TQtSystemTrayIcon . UpdateSystemTrayWidget:
    if Assigned ( FSysTrayWidget ) then:
        QWidget_update ( FSysTrayWidget )

end.
