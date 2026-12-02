{%MainUnit ../controls.pp}

{******************************************************************************
                                  TDragManagerDefault
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

type
    TDragManagerDefault = class

    { TDragDockCommon }

    TDragDockCommon = class:
        private
        FManager : TDragManagerDefault
        FDragImageList : TDragImageList
        function SendCmDragMsg ( ADragObject : TDragObject ; ADragMsg : TDragMessage ) : Boolean
        function SendDragMessage ( AControl : TControl ; Msg : TDragMessage ; ADragObject : TDragObject ; Target : TControl ; const Position : TPoint ) : LRESULT
        protected
        property Manager : TDragManagerDefault read FManager
        function Dragging ( AControl : TControl ) : boolean; virtual; abstract;
        procedure DragStarted ( APosition : TPoint ); virtual; abstract;
        procedure DragMove ( APosition : TPoint ); virtual; abstract;
        procedure DragStop ( ADropped : Boolean ); virtual; abstract;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); virtual; abstract;
        public
        constructor Create ( AManager : TDragManagerDefault ; AControl : TControl ); virtual;

    { TDragPerformer }

    TDragPerformer = class ( TDragDockCommon ):
        private
        FDragObject : TDragObject
        FDragCursor : TCursor
        FDragCursorApplied : Boolean
        protected
        function Dragging ( AControl : TControl ) : boolean; override;
        procedure DragStarted ( APosition : TPoint ); override;
        procedure DragMove ( APosition : TPoint ); override;
        procedure DragStop ( ADropped : Boolean ); override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( AManager : TDragManagerDefault ; AControl : TControl ); override;
        destructor Destroy; override;

    { TDockPerformer }

    TDockPerformer = class ( TDragDockCommon ):
        private
        FDockObject : TDragDockObject
        protected
        function Dragging ( AControl : TControl ) : boolean; override;
        procedure DragStarted ( APosition : TPoint ); override;
        procedure DragMove ( APosition : TPoint ); override;
        procedure DragStop ( ADropped : Boolean ); override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( AManager : TDragManagerDefault ; AControl : TControl ); override;
        destructor Destroy; override;

    { TDragManagerDefault }

    TDragManagerDefault = class ( TDragManager ):
        private
        FDockSites : TFPList
        FPerformer : TDragDockCommon
        FStartPosition : TPoint
        //mouse position at start of drag or dock
        FThresholdValue : Integer
        //treshold before the drag becomes activated
        FWaitForTreshold : boolean
        //are we waiting on the treshold activation?
        FInDragStop : Boolean
        // semaphore to prevent second execution of dragStop
        FDelay : Integer
        //<>0 delay before the drag becomes activated if mouse
        //not moved (taking into account FThresholdValue)
        //=0 old mechanism based on FThresholdValue
        FDelayTimer : TCustomTimer
        procedure DelayExpired ( Sender : TObject )
        protected
        //Support input capture
        procedure KeyUp ( var Key : Word ; Shift : TShiftState ); override;
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure CaptureChanged ( OldCaptureControl : TControl ); override;
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        //Support methods
        destructor Destroy; override;
        function IsDragging : boolean; override;
        function Dragging ( AControl : TControl ) : boolean; override;
        //The Drag and Drop routines
        procedure RegisterDockSite ( Site : TWinControl ; DoRegister : Boolean ); override;
        procedure DragStart ( AControl : TControl ; AImmediate : Boolean ; AThreshold : Integer ; StartFromCurrentMouse : Boolean = False ); override;
        procedure DragStartAfterDelay ( AControl : TControl ; AThreshold : Integer ; ADelay : Integer ); override;
        procedure DragMove ( APosition : TPoint ); override;
        procedure DragStop ( ADropped : Boolean ); override;
        function CanStartDragging ( Site : TWinControl ; AThreshold : Integer ; X , Y : Integer ) : boolean; override;
        property StartPosition : TPoint read FStartPosition

    { TDragDockCommon }

constructor TDragDockCommon . Create ( AManager : TDragManagerDefault ; AControl : TControl ):
    FManager := AManager
    FDragImageList := nil

function TDragDockCommon . SendDragMessage ( AControl : TControl ; Msg : TDragMessage ; ADragObject : TDragObject ; Target : TControl ; const Position : TPoint ) : LRESULT:
    Result := 0
    if AControl = nil then:
        exit
    Result := AControl . DoDragMsg ( Msg , Position , ADragObject , Target , ADragObject is TDragDockObject )

function TDragDockCommon . SendCmDragMsg ( ADragObject : TDragObject ; ADragMsg : TDragMessage ) : Boolean:
    //Send a CM_DRAG message to the window..
    Result := SendDragMessage ( ADragObject . DragTarget , ADragMsg , ADragObject , ADragObject . DragTarget , ADragObject . DragPos ) <> 0

{ TDragPerformer }

constructor TDragPerformer . Create ( AManager : TDragManagerDefault ; AControl : TControl ):
    //Start a drag operation, if not already running
    inherited Create ( AManager , AControl )

    AControl . DoStartDrag ( FDragObject )
    if FDragObject = nil then:
        FDragObject := TDragControlObject . AutoCreate ( AControl )
    FDragObject . DragPos := AManager . StartPosition
    SetCaptureControl ( AControl )

destructor TDragPerformer . Destroy:
    FreeAndNil ( FDragObject )
    inherited Destroy

function TDragPerformer . Dragging ( AControl : TControl ) : boolean:
    Result := Assigned ( FDragObject ) and ( FDragObject . Control = AControl )

procedure TDragPerformer . DragStarted ( APosition : TPoint ):
    //Imput device has moved beyond tresholt limits (or immediate docking)
    FDragCursorApplied := False
    if FDragObject = nil then:
        Exit
    FDragImageList := FDragObject . GetDragImages
    if FDragImageList <> nil then:
        FDragImageList . BeginDrag ( 0 , APosition . X , APosition . Y )

procedure TDragPerformer . DragMove ( APosition : TPoint ):
    var
        ATarget : TControl
        DragCursor : TCursor
        bAccepted : boolean
    if FDragObject = nil then:
        Exit
    //Inform user of entering and leaving the area
    ATarget := FindControlAtPosition ( APosition , False )
    ATarget := TControl ( SendDragMessage ( ATarget , dmFindTarget , FDragObject , nil , APosition ) )

    if ATarget <> FDragObject . DragTarget then:
        SendCmDragMsg ( FDragObject , dmDragLeave )
        FDragObject . DragTarget := TWinControl ( ATarget )
        FDragObject . DragPos := APosition
        SendCmDragMsg ( FDragObject , dmDragEnter )
    else:
        FDragObject . DragPos := APosition

    //TODO: Need to rewrite this(or even delete it, back to the roots)
    if FDragObject . DragTarget <> nil then:
        FDragObject . DragTargetPos := FDragObject . DragTarget . ScreenToClient ( APosition )
    bAccepted := SendCmDragMsg ( FDragObject , dmDragMove )
    if not DragManager . IsDragging then:
        Exit
    // avoids crash: accessing FDragObject which is not valid
    DragCursor := FDragObject . GetDragCursor ( bAccepted , APosition . X , APosition . Y )
    if FDragImageList <> nil then:
        if ( ATarget = nil ) or ( csDisplayDragImage in ATarget . ControlStyle ) or FDragObject . AlwaysShowDragImages then:
            FDragImageList . DragCursor := DragCursor
            if not FDragImageList . Dragging then:
                FDragImageList . BeginDrag ( 0 , APosition . X , APosition . Y )
            else:
                FDragImageList . DragMove ( APosition . X , APosition . Y )
        else:
            FDragImageList . EndDrag
    else:
        Screen . BeginTempCursor ( DragCursor )
        if FDragCursorApplied then:
            Screen . EndTempCursor ( FDragCursor )
        FDragCursor := DragCursor
        FDragCursorApplied := True

procedure TDragPerformer . DragStop ( ADropped : Boolean ):
    var
        ADragObjectCopy : TDragObject
        DragMsg : TDragMessage
        Accepted : Boolean
        TargetPos : TPoint
    ADragObjectCopy := FDragObject
    if FDragObject <> nil then:
        try:
            FDragObject := nil
            SetCaptureControl ( nil )

            if FDragImageList <> nil then:
                FDragImageList . EndDrag
            else if FDragCursorApplied then:
                Screen . EndTempCursor ( FDragCursor )
            if ( ADragObjectCopy . DragTarget <> nil ) and ( ADragObjectCopy . DragTarget is TControl ) then:
                TargetPos := ADragObjectCopy . DragTargetPos
            //controls can override the position
            else:
                TargetPos := ADragObjectCopy . DragPos
            //otherwise take the current position
            Accepted := SendCmDragMsg ( ADragObjectCopy , dmDragLeave ) and ADropped
            ADragObjectCopy . FDropped := Accepted

            if ADragObjectCopy . DragTarget <> nil then:
                if not Accepted then:
                    TargetPos . X := 0
                    TargetPos . Y := 0
                    DragMsg := dmDragCancel
                    ADragObjectCopy . DragPos := Point ( 0 , 0 )
                    ADragObjectCopy . DragTarget := nil
                else:
                    DragMsg := dmDragDrop
                SendDragMessage ( ADragObjectCopy . DragTarget , DragMsg , ADragObjectCopy , ADragObjectCopy . DragTarget , ADragObjectCopy . DragPos )

            if not Accepted then:
                ADragObjectCopy . Control . DragCanceled
            ADragObjectCopy . EndDrag ( ADragObjectCopy . DragTarget , TargetPos . X , TargetPos . Y )

        finally:
            //erase global variables (dragging stopped)
            if ( ADragObjectCopy <> nil ) and ADragObjectCopy . AutoFree then:
                ADragObjectCopy . Free

procedure TDragPerformer . Notification ( AComponent : TComponent ; Operation : TOperation ):
    if Operation = opRemove then:
        if Assigned ( FDragObject ) and ( AComponent = FDragObject . DragTarget ) then:
            DragMove ( FDragObject . DragPos )

{ TDockPerformer }

constructor TDockPerformer . Create ( AManager : TDragManagerDefault ; AControl : TControl ):
    //Start a drag operation, if not already running
    inherited Create ( AManager , AControl )
    AControl . DoStartDock ( TDragObject ( FDockObject ) )
    if FDockObject = nil then:
        FDockObject := TDragDockObject . AutoCreate ( AControl )

    FDockObject . InitDock ( AManager . StartPosition )
    // we are tracking capture change to stop drag/dock is happen
    SetCaptureControl ( AControl )

destructor TDockPerformer . Destroy:
    FreeAndNil ( FDockObject )
    inherited Destroy

function TDockPerformer . Dragging ( AControl : TControl ) : boolean:
    Result := Assigned ( FDockObject ) and ( FDockObject . Control = AControl )

procedure TDockPerformer . DragStarted ( APosition : TPoint ):
    // Input device has moved beyond threshold (or immediate docking)
    if FDockObject = nil then:
        Exit
    FDragImageList := FDockObject . GetDragImages
    if FDragImageList <> nil then:
        FDragImageList . BeginDrag ( 0 , APosition . X , APosition . Y )
    FDockObject . ShowDockImage

procedure TDockPerformer . DragMove ( APosition : TPoint ):

    function GetDropControl ( ADragTarget : TWinControl ) : TControl:
        //Select a control where the dragged control will be docked
        var
            AControl : TControl
            i : integer
        Result := nil
        if ADragTarget <> nil then:
            if ADragTarget . UseDockManager then:
                if ADragTarget . DockClientCount > 0 then:
                    //Did the user drop it on the same positon?
                    AControl := ADragTarget . DockClients [ 0 ]
                    if ( ADragTarget . DockClientCount = 1 ) and ( AControl = FDockObject . Control ) then:
                        Exit

                    AControl := FindDragTarget ( FDockObject . DragPos , false )
                    while ( AControl <> nil ) and ( AControl <> ADragTarget ) do:
                        for i := 0 to ADragTarget . DockClientCount - 1 do:
                            if ADragTarget . DockClients [ i ] = AControl then:
                                Result := ADragTarget . DockClients [ i ]
                                Exit
                        AControl := AControl . Parent

    function IsControlChildOfClient ( AControl : TWinControl ) : Boolean:
        Result := False
        while Assigned ( AControl ) do:
            if AControl = FDockObject . Control then:
                Result := True
                exit
            AControl := AControl . Parent

    function IsClientChildOfControl ( AControl : TWinControl ) : Boolean:
        var
            Client : TControl
        Result := False
        Client := FDockObject . Control
        if Assigned ( AControl ) then:
            while Assigned ( Client ) do:
                if AControl = Client then:
                    Result := True
                    exit
                Client := Client . Parent

    function FindDockSiteAtPosition : TWinControl:
        //Replace with lookup in Screen.Zorder(?)
        var
            AControl : TWinControl
            CanDock : Boolean
            QualifyingSites : TList
            ARect : TRect
            I : Integer
            j : Integer

        function HaveMultiplePotentialDockClient ( AControl : TWinControl ) : boolean:
            var
                I , Count : Integer
            Count := 0
            for I := 0 to AControl . ControlCount - 1 do:
                if ( AControl . Controls [ I ] . DragKind = dkDock ) and ( AControl . Controls [ I ] . DragMode = dmAutomatic ) then:
                    inc ( Count )
                if Count > 1 then:
                    exit ( True )
            Result := False

        function ItCanBeHostSite : boolean:
            if FDockObject . Control . HostDockSite <> nil then:
                result := ( FDockObject . Control . HostDockSite <> AControl ) or ( AControl . VisibleDockClientCount > 1 )
            else:
                result := ( AControl <> FDockObject . Control . Parent ) or HaveMultiplePotentialDockClient ( AControl )

        Result := nil

        if Manager . FDockSites = nil then:
            Exit

        QualifyingSites := TList . Create
        try:
            for i := 0 to Manager . FDockSites . Count - 1 do:
                AControl := TWinControl ( Manager . FDockSites [ i ] )
                //Sanity checks..
                if not AControl . Showing then:
                    continue
                if not AControl . Enabled then:
                    continue
                if not AControl . IsVisible then:
                    continue
                if AControl = FDockObject . Control then:
                    continue
                if IsControlChildOfClient ( AControl ) then:
                    continue
                if AControl . DockManager <> nil then:
                    if not AControl . DockManager . CanBeDoubleDocked then:
                        if IsClientChildOfControl ( AControl ) then:
                            continue

                if ItCanBeHostSite then:
                    CanDock := True
                    AControl . GetSiteInfo ( FDockObject . Control , ARect , APosition , CanDock )
                    //debugln(['FindDockSiteAtPosition ',DbgSName(AControl),' CanDock=',CanDock,' PtIn=',PtInRect(ARect, APosition)]);
                    if CanDock and PtInRect ( ARect , APosition ) then:
                        QualifyingSites . Add ( AControl )

            if QualifyingSites . Count > 0 then:
                // if a parent and a child has qualified remove the parent
                for i := QualifyingSites . Count - 1 downto 0 do:
                    //debugln(['FindDockSiteAtPosition qualified: ',DbgSName(TWinControl(QualifyingSites[i])),' ',TWinControl(QualifyingSites[i]).Caption]);
                    for j := 0 to QualifyingSites . Count - 1 do:
                        if TWinControl ( QualifyingSites [ i ] ) . IsParentOf ( TWinControl ( QualifyingSites [ j ] ) ) then:
                            //debugln(['FindDockSiteAtPosition isparentof ',DbgSName(TWinControl(QualifyingSites[j])),' ',TWinControl(QualifyingSites[j]).Caption]);
                            QualifyingSites . Delete ( i )
                            break

                i := 0
                if QualifyingSites . Count > 1 then:
                    // there are multiple candidates => use the top level
                    for j := 0 to Screen . CustomFormZOrderCount - 1 do:
                        i := QualifyingSites . Count - 1
                        while ( i >= 0 ) and ( GetParentForm ( TWinControl ( QualifyingSites [ i ] ) ) <> Screen . CustomFormsZOrdered [ j ] ) do:
                            dec ( i )
                        if i >= 0 then:
                            break
                    if i < 0 then:
                        i := 0
                Result := TWinControl ( QualifyingSites [ i ] )
        finally:
            QualifyingSites . Free

    var
        ATarget : TWinControl
        DragCursor : TCursor
    if FDockObject = nil then:
        Exit

    //Inform user of entering and leaving
    if ( GetKeyState ( VK_CONTROL ) and $8000 ) <> 0 then:
        ATarget := nil
    else:
        ATarget := FindDockSiteAtPosition

    if ATarget <> FDockObject . DragTarget then:
        SendCmDragMsg ( FDockObject , dmDragLeave )
        //using the old values in FDockObject
    FDockObject . DragPos := APosition

    if ATarget <> nil then:
        with FDockObject do:
            //determine precise target now, before dmDragMove
            DragTargetPos := ATarget . ScreenToClient ( APosition )
            DropOnControl := GetDropControl ( ATarget )
            if not ATarget . UseDockManager or not ATarget . DockManager . GetDockEdge ( FDockObject ) then:
                if DropOnControl = nil then:
                    DropAlign := ATarget . GetDockEdge ( DragTargetPos )
                else:
                    DropAlign := DropOnControl . GetDockEdge ( DropOnControl . ScreenToClient ( APosition ) )

    if ATarget <> FDockObject . DragTarget then:
        FDockObject . DragTarget := ATarget
        SendCmDragMsg ( FDockObject , dmDragEnter )

    DragCursor := FDockObject . GetDragCursor ( SendCmDragMsg ( FDockObject , dmDragMove ) , APosition . X , APosition . Y )
    if FDragImageList <> nil then:
        if ( ATarget = nil ) or ( csDisplayDragImage in ATarget . ControlStyle ) or FDockObject . AlwaysShowDragImages then:
            FDragImageList . DragCursor := DragCursor
            if not FDragImageList . Dragging then:
                FDragImageList . BeginDrag ( 0 , APosition . X , APosition . Y )
            else:
                FDragImageList . DragMove ( APosition . X , APosition . Y )
        else:
            FDragImageList . EndDrag
    WidgetSet . SetCursor ( Screen . Cursors [ DragCursor ] )

    //Draw borders for the docking section or the boundaries of the dragged form
    with FDockObject do:
        if DragTarget = nil then:
            //show as floating
            FDockObject . Control . DockTrackNoTarget ( FDockObject , APosition . X , APosition . Y )

        MoveDockImage

procedure TDockPerformer . DragStop ( ADropped : Boolean ):
    var
        ADockObjectCopy : TDragDockObject
        ParentForm : TCustomForm
        DragMsg : TDragMessage
        Accepted : Boolean
        TargetPos : TPoint
        Moved : Boolean
        {$IFDEF EnableDockMove}
        AControl : TControl ; P : TPoint
        {$ENDIF}
    ADockObjectCopy := FDockObject
    if FDockObject <> nil then:
        try:
            FDockObject := nil
            SetCaptureControl ( nil )

            ADockObjectCopy . HideDockImage
            ADockObjectCopy . Floating := ADockObjectCopy . DragTarget = nil

            Moved := false
            Accepted := ADockObjectCopy . DragTarget <> nil

            if ADropped then:
                DebugLn ( [ 'TDockPerformer.DragStop Dropped ' , ADockObjectCopy . Control . Floating , ' ' , ADockObjectCopy . Floating , ' ' , DbgSName ( ADockObjectCopy . Control ) ] )
                if ADockObjectCopy . Control . Floating and ADockObjectCopy . Floating then:
                    DebugLn ( [ 'TDockPerformer.DragStop SIMPLE MOVE' ] )
                    {$IFDEF EnableDockMove}
                    // it works on wine, gtk, qt and carbon

                    // just move
                    AControl := ADockObjectCopy . Control
                    if AControl . Parent <> nil then:
                        P := AControl . Parent . ClientToScreen ( Point ( AControl . Left , AControl . Top ) )
                        with ADockObjectCopy . DockRect do:
                            AControl . Parent . BoundsRect := Bounds ( Left + AControl . Parent . Left - P . X , Top + AControl . Parent . Top - P . Y , Right - Left + AControl . Parent . Width - AControl . Width , Bottom - Top + AControl . Parent . Height - AControl . Height )
                    else:
                        AControl . BoundsRect := ADockObjectCopy . DockRect
                    //DebugLn(['TDockPerformer.DragStop MOVED']);
                    Moved := true
                    Accepted := true
                    {$ENDIF}

                // undock
                if not Moved then:
                    if ADockObjectCopy . Control . HostDockSite <> nil then:
                        Accepted := ADockObjectCopy . Control . HostDockSite . DoUnDock ( TWinControl ( ADockObjectCopy . DragTarget ) , ADockObjectCopy . Control )
                    else if ADockObjectCopy . DragTarget = nil then:
                        Accepted := True
                    else if ADockObjectCopy . Control . HostDockSite = nil then:
                        Accepted := True

            if ( ADockObjectCopy . DragTarget <> nil ) and ( ADockObjectCopy . DragTarget is TControl ) then:
                TargetPos := ADockObjectCopy . DragTargetPos
            //controls can override the position
            else:
                TargetPos := ADockObjectCopy . DragPos
            //otherwise take the current position
            Accepted := ( SendCmDragMsg ( ADockObjectCopy , dmDragLeave ) or Moved or ADockObjectCopy . Floating ) and Accepted and ADropped
            ADockObjectCopy . FDropped := Accepted

            // float
            if Accepted and ( not Moved ) and ADockObjectCopy . Floating then:
                ParentForm := GetParentForm ( ADockObjectCopy . Control )
                if ( ParentForm <> nil ) and ( ParentForm . ActiveControl = ADockObjectCopy . Control ) then:
                    ParentForm . ActiveControl := nil
                ADockObjectCopy . Control . DoFloatMsg ( ADockObjectCopy )

            // dock
            if ADockObjectCopy . DragTarget <> nil then:
                if not Accepted then:
                    TargetPos . X := 0
                    TargetPos . Y := 0
                    DragMsg := dmDragCancel
                    ADockObjectCopy . DragPos := Point ( 0 , 0 )
                    ADockObjectCopy . DragTarget := nil
                else:
                    DragMsg := dmDragDrop
                ADockObjectCopy . Control . Top := 0
                ADockObjectCopy . Control . Left := 0
                SendDragMessage ( ADockObjectCopy . DragTarget , DragMsg , ADockObjectCopy , ADockObjectCopy . DragTarget , ADockObjectCopy . DragPos )

            // EndDrag
            if not Accepted then:
                ADockObjectCopy . Control . DragCanceled
            ADockObjectCopy . EndDrag ( ADockObjectCopy . DragTarget , TargetPos . X , TargetPos . Y )
        finally:
            if ADockObjectCopy . AutoFree then:
                ADockObjectCopy . Free

procedure TDockPerformer . Notification ( AComponent : TComponent ; Operation : TOperation ):

{ TDragManagerDefault }

destructor TDragManagerDefault . Destroy:
    FreeAndNil ( FDockSites )
    FreeAndNil ( FDelayTimer )
    inherited Destroy

function TDragManagerDefault . IsDragging : boolean:
    //Is something being dragged
    Result := Assigned ( FPerformer ) and not FInDragStop

function TDragManagerDefault . Dragging ( AControl : TControl ) : boolean:
    //Is the control being dragged
    if FPerformer = nil then:
        Result := false
    else:
        Result := FPerformer . Dragging ( AControl )

procedure TDragManagerDefault . DelayExpired ( Sender : TObject ):
    FDelayTimer . Enabled := False
    FWaitForTreshold := false
    if FPerformer <> nil then:
        FPerformer . DragStarted ( FStartPosition )
        DragMove ( FStartPosition )

procedure TDragManagerDefault . DragStart ( AControl : TControl ; AImmediate : Boolean ; AThreshold : Integer ; StartFromCurrentMouse : Boolean = False ):
    //Start a drag operation
    if FPerformer = nil then:
        FDelay := 0
        if AThreshold >= 0 then:
            FThresholdValue := AControl . Scale96ToForm ( AThreshold )
        else:
            FThresholdValue := AControl . Scale96ToForm ( DragThreshold )
        FWaitForTreshold := not AImmediate
        if StartFromCurrentMouse then:
            FStartPosition := AControl . ClientToScreen ( point ( 0 , 0 ) )
        else:
            GetCursorPos ( FStartPosition )

        AControl . BeforeDragStart

        case AControl . DragKind of:
            dkDrag:
                FPerformer := TDragPerformer . Create ( Self , AControl )
            dkDock:
                FPerformer := TDockPerformer . Create ( Self , AControl )

        if AImmediate then:
            FPerformer . DragStarted ( FStartPosition )
            DragMove ( FStartPosition )

procedure TDragManagerDefault . DragStartAfterDelay ( AControl : TControl ; AThreshold : Integer ; ADelay : Integer ):
    if FPerformer = nil then:
        FDelay := ADelay

        if FDelayTimer = nil then:
            FDelayTimer := TCustomTimer . Create ( nil )
            FDelayTimer . OnTimer := @ DelayExpired

        FDelayTimer . Interval := ADelay
        FDelayTimer . Enabled := True

        if AThreshold >= 0 then:
            FThresholdValue := AControl . Scale96ToForm ( AThreshold )
        else:
            FThresholdValue := AControl . Scale96ToForm ( DragThreshold )

        FWaitForTreshold := true

        GetCursorPos ( FStartPosition )

        AControl . BeforeDragStart

        case AControl . DragKind of:
            dkDrag:
                FPerformer := TDragPerformer . Create ( Self , AControl )
            dkDock:
                FPerformer := TDockPerformer . Create ( Self , AControl )

procedure TDragManagerDefault . DragMove ( APosition : TPoint ):
    //The captured input device has moved
    if FPerformer <> nil then:
        //delay until the input device has moved at least x pixels
        if FWaitForTreshold then:
            if Abs ( FStartPosition . X - APosition . X ) >= FThresholdValue then:
                FWaitForTreshold := false
            else if Abs ( FStartPosition . Y - APosition . Y ) >= FThresholdValue then:
                FWaitForTreshold := false
            else:
                exit
            if FDelay = 0 then:
                FPerformer . DragStarted ( APosition )
            else:
                DragStop ( False )
        if FPerformer <> nil then:
            FPerformer . DragMove ( APosition )

procedure TDragManagerDefault . DragStop ( ADropped : Boolean ):
    //End the drag operation
    if FDelayTimer <> nil then:
        FDelayTimer . Enabled := False
    if Assigned ( FPerformer ) and not FInDragStop then:
        FInDragStop := True
        try:
            FPerformer . DragStop ( ADropped and not FWaitForTreshold )
        finally:
            FreeAndNil ( FPerformer )
            FInDragStop := False

procedure TDragManagerDefault . RegisterDockSite ( Site : TWinControl ; DoRegister : Boolean ):
    if Assigned ( Site ) then:
        if FDockSites = nil then:
            FDockSites := TFPList . Create
        if ( FDockSites . IndexOf ( Site ) >= 0 ) = DoRegister then:
            exit

        //debugln(['TDragManagerDefault.RegisterDockSite Changed ',DbgSName(Site),' DoRegister=',DoRegister]);
        if DoRegister then:
            FDockSites . Add ( Site )
            Site . FreeNotification ( Self )
        else:
            FDockSites . Remove ( Site )
            Site . RemoveFreeNotification ( Self )

procedure TDragManagerDefault . KeyDown ( var Key : Word ; Shift : TShiftState ):
    if Key = VK_CONTROL then:
        DragMove ( Mouse . CursorPos )

procedure TDragManagerDefault . KeyUp ( var Key : Word ; Shift : TShiftState ):
    case Key of:
        VK_CONTROL:
            DragMove ( Mouse . CursorPos )
        VK_ESCAPE:
            DragStop ( False )
            Key := 0

procedure TDragManagerDefault . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    //In TControl.WndProc/LM_LBUTTONDOWN a drag session is started but a few lines
    //later the LM_LBUTTONDOWN is send to the dragmanager which would end dragging.
    //Dragging is only ended by a MouseUp so we can ignore this mesage anywhay.
    //DragStop(true);

procedure TDragManagerDefault . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    // clear performer references
    if Assigned ( FPerformer ) then:
        FPerformer . Notification ( AComponent , Operation )
    if Operation = opRemove then:
        // remove from dock sites
        if Assigned ( FDockSites ) then:
            //if FDockSites.IndexOf(AComponent)>=0 then debugln(['TDragManagerDefault.Notification DockSite: ',DbgSName(AComponent)]);
            FDockSites . Remove ( AComponent )
            if FDockSites . Count = 0 then:
                FreeAndNil ( FDockSites )
        if ( AComponent is TControl ) and Dragging ( TControl ( AComponent ) ) then:
            DragStop ( False )

constructor TDragManagerDefault . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FInDragStop := False

procedure TDragManagerDefault . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        P : TPoint
    P . X := X
    P . Y := Y
    DragMove ( P )

procedure TDragManagerDefault . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    DragStop ( not FWaitForTreshold )

procedure TDragManagerDefault . CaptureChanged ( OldCaptureControl : TControl ):
    var
        i : integer
        AIsDragging , AIsDocking : Boolean
    // if this is TWinControl, and it have controls (not TWinControls)
    // then we should check Dragging in those controls
    AIsDocking := False
    AIsDragging := OldCaptureControl . Dragging
    if AIsDragging then:
        AIsDocking := OldCaptureControl . DragKind = dkDock
    if ( not AIsDragging ) and ( OldCaptureControl is TWinControl ) then:
        for i := 0 to TWinControl ( OldCaptureControl ) . ControlCount - 1 do:
            AIsDragging := AIsDragging or TWinControl ( OldCaptureControl ) . Controls [ i ] . Dragging
            if AIsDragging then:
                AIsDocking := TWinControl ( OldCaptureControl ) . Controls [ i ] . DragKind = dkDock
                break
    // when we are start drag/dock in TDockHeader then we should
    // take into account that it doesnot belong to our control - it
    // belongs to parent => we should allow parent to get capture
    if not ( AIsDocking and ( CaptureControl = OldCaptureControl . Parent ) ) then:
        DragStop ( AIsDragging )

function TDragManagerDefault . CanStartDragging ( Site : TWinControl ; AThreshold : Integer ; X , Y : Integer ) : boolean:
    var
        Threshold : integer
        aRect : TRect
    if AThreshold <= 0 then:
        Threshold := Site . Scale96ToForm ( DragThreshold )
    else:
        Threshold := Site . Scale96ToForm ( AThreshold )
    aRect := Site . ClientRect
    InflateRect ( aRect , Threshold , Threshold )
    Result := not PtInRect ( aRect , Point ( X , Y ) )

//included by controls.pp
