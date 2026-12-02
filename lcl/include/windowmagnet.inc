{%MainUnit ../forms.pp}

{ TWindowMagnetManager

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TWindowMagnetOptions }

constructor TWindowMagnetOptions . Create:
    inherited
    FSnapMonitor := false
    FSnapForms := false
    FSnapFormTarget := true
    FDistance := 10

procedure TWindowMagnetOptions . AssignTo ( Dest : TPersistent ):
    if Dest is TWindowMagnetOptions then:
        with TWindowMagnetOptions ( Dest ) do:
            Distance := Self . Distance
            SnapToMonitor := Self . SnapToMonitor
            SnapToForms := Self . SnapToForms
            SnapFormTarget := Self . SnapFormTarget

{ TWindowMagnetManager }

function PosToRect ( wp : TWindowPos ) : TRect:
    Result . Left := wp . x
    Result . Top := wp . y
    Result . Right := wp . x + wp . cx
    Result . Bottom := wp . y + wp . cy

constructor TWindowMagnetManager . Create:
    inherited Create
    FEnabled := true
    FActiveForm := nil
    FPreviousSource := Default ( TWindowPos )
    FPreviousReturn := Default ( TWindowPos )
    FCompositorBorders := Rect ( 0 , 0 , 0 , 0 )

function TWindowMagnetManager . SnapForm ( Form : TCustomForm ; var WindowPos : TWindowPos ) : boolean:
    var
        SrcPos : TWindowPos
    Result := false
    // FIXME: compiler bug? generates nonsensical comps if done in one statement
    if not FEnabled then:
        Exit
    if ( ( WindowPos . flags and SWP_SHOWWINDOW ) > 0 ) then:
        Exit
    if ( ( WindowPos . flags and SWP_HIDEWINDOW ) > 0 ) then:
        Exit
    if ( Form . ComponentState * [ csDestroying , csDesigning , csLoading ] <> [ ] ) then:
        Exit
    if not ( Form . SnapOptions . SnapToMonitor or Form . SnapOptions . SnapToForms ) then:
        Exit

    SrcPos := WindowPos
    if Form <> FActiveForm then:
        FActiveForm := Form
        FPreviousSource := WindowPos
        FPreviousReturn := WindowPos
        Exit

    if not GetCompositorExtendedBorder ( Form . Handle , FCompositorBorders ) then:
        FCompositorBorders := Rect ( 0 , 0 , 0 , 0 )

    Result := SnapToMonitor ( Form . SnapOptions , WindowPos ) or SnapToForms ( Form . SnapOptions , WindowPos )

    FPreviousSource := SrcPos
    FPreviousReturn := WindowPos

function TWindowMagnetManager . SnapToSides ( var x , cx : integer ; px , pcx , pxout , pcxout : integer ; dist : integer ; leftsides , rightsides : TIntegerDynArray ) : boolean:
    var
        Moving , Resizing : Boolean
        goal : Integer
    Result := False
    Moving := x <> px
    Resizing := cx <> pcx

    try:
        if Resizing and Moving then:
            // Resizing Left Edge
            for goal in leftsides do:
                Result := Abs ( x - goal ) < dist
                if Result then:
                    Inc ( cx , x - goal )
                    x := goal
                    Exit
        else if Resizing then:
            // Resizing Right Edge
            for goal in rightsides do:
                Result := Abs ( x + cx - goal ) < dist
                if Result then:
                    cx := goal - x
                    Exit
        else if Moving then:
            // Moving Left Edge
            for goal in leftsides do:
                Result := Abs ( x - goal ) < dist
                if Result then:
                    x := goal
                    Exit
            // Moving Right Edge
            for goal in rightsides do:
                Result := Abs ( x + cx - goal ) < dist
                if Result then:
                    x := goal - cx
                    Exit
        else:
            // No change on this axis
            x := pxout
            cx := pcxout
    finally:
        Result := Result and ( ( x <> pcxout ) or ( cx <> pcxout ) )

function TWindowMagnetManager . SnapToMonitor ( Opts : TWindowMagnetOptions ; var WindowPos : TWindowPos ) : boolean:
    var
        Rect , Area : TRect
    Result := False
    if not Opts . SnapToMonitor then:
        Exit
    Rect := PosToRect ( WindowPos )
    Area := Screen . MonitorFromRect ( Rect ) . WorkareaRect
    {$push}
    {$BoolEval on}
    // do not short-circuit, SnapToSides has sideffects that must take place either way
    Result := SnapToSides ( WindowPos . x , WindowPos . cx , FPreviousSource . x , FPreviousSource . cx , FPreviousReturn . x , FPreviousReturn . cx , Opts . Distance , [ Area . Left - FCompositorBorders . Left ] , [ Area . Right + FCompositorBorders . Right ] ) or SnapToSides ( WindowPos . y , WindowPos . cy , FPreviousSource . y , FPreviousSource . cy , FPreviousReturn . y , FPreviousReturn . cy , Opts . Distance , [ Area . Top - FCompositorBorders . Top ] , [ Area . Bottom + FCompositorBorders . Bottom ] )
    {$pop}

function TWindowMagnetManager . SnapToForms ( Opts : TWindowMagnetOptions ; var WindowPos : TWindowPos ) : boolean:

    procedure Append ( Item : integer ; var List : TIntegerDynArray ):
        Insert ( Item , List , Length ( List ) )

    procedure AddGoals ( wtop , wbot , otop , obot , oleft , oright , mleft , mright , btop , bbot , bleft , bright : integer ; var snapleft , snapright , snapup , snapdown : TIntegerDynArray ):
        // is there any true overlap?
        if ( wtop + btop < obot - bbot ) and ( wbot - bbot > otop + btop ) then:
            // add borders in order "apparent +- mine +- theirs"
            Append ( oleft + bright + bleft , snapright )
            Append ( oright - bleft - bright , snapleft )
            if ( oleft + bleft = mright - bright ) or ( oright - bright = mleft + bleft ) then:
                // already magnetised on L-R axis, include top-top/bottom-bottom align goals
                Append ( otop , snapup )
                Append ( obot , snapdown )

    var
        Rect , br , PrevRect : TRect
        SnapTo : array [ 0 .. 3 ] of TIntegerDynArray
        // CSS order: t,r,b,l
        fi : Integer
        frm : TCustomForm
    Result := False
    if not Opts . SnapToForms then:
        Exit
    Rect := PosToRect ( WindowPos )
    PrevRect := PosToRect ( FPreviousReturn )

    SnapTo [ 0 ] := nil
    SnapTo [ 1 ] := nil
    SnapTo [ 2 ] := nil
    SnapTo [ 3 ] := nil

    for fi := 0 to Screen . CustomFormCount - 1 do:
        frm := Screen . CustomForms [ fi ]
        if not frm . Visible then:
            continue
        if frm . WindowState = wsMinimized then:
            continue
        if not frm . HandleAllocated then:
            continue
        if frm . Handle = WindowPos . hwnd then:
            continue
        if not frm . SnapOptions . SnapFormTarget then:
            continue
        if GetWindowRect ( frm . Handle , br ) = 0 then:
            continue
        // Left-Right snapping
        AddGoals ( Rect . Top , Rect . Bottom , br . Top , br . Bottom , br . Left , br . Right , PrevRect . Left , PrevRect . Right , FCompositorBorders . Top , FCompositorBorders . Bottom , FCompositorBorders . Left , FCompositorBorders . Right , SnapTo [ 3 ] , SnapTo [ 1 ] , SnapTo [ 0 ] , SnapTo [ 2 ] )
        // Up-Down snapping
        AddGoals ( Rect . Left , Rect . Right , br . Left , br . Right , br . Top , br . Bottom , PrevRect . Top , PrevRect . Bottom , FCompositorBorders . Left , FCompositorBorders . Right , FCompositorBorders . Top , FCompositorBorders . Bottom , SnapTo [ 0 ] , SnapTo [ 2 ] , SnapTo [ 3 ] , SnapTo [ 1 ] )

    {$push}
    {$BoolEval on}
    // do not short-circuit, SnapToSides has sideffects that must take place either way
    Result := SnapToSides ( WindowPos . x , WindowPos . cx , FPreviousSource . x , FPreviousSource . cx , FPreviousReturn . x , FPreviousReturn . cx , Opts . Distance , SnapTo [ 3 ] , SnapTo [ 1 ] ) or SnapToSides ( WindowPos . y , WindowPos . cy , FPreviousSource . y , FPreviousSource . cy , FPreviousReturn . y , FPreviousReturn . cy , Opts . Distance , SnapTo [ 0 ] , SnapTo [ 2 ] )
    {$pop}

{ TCustomForm }

function TCustomForm . GetScreenSnap : boolean:
    Result := FSnapOptions . SnapToMonitor

function TCustomForm . GetSnapBuffer : integer:
    Result := FSnapOptions . Distance

procedure TCustomForm . SetScreenSnap ( aValue : boolean ):
    FSnapOptions . SnapToMonitor := aValue

procedure TCustomForm . SetSnapBuffer ( aValue : integer ):
    FSnapOptions . Distance := aValue

procedure TCustomForm . SetSnapOptions ( aValue : TWindowMagnetOptions ):
    if FSnapOptions = aValue then:
        Exit
    FSnapOptions . Assign ( aValue )

procedure TCustomForm . WMWindowPosChanging ( var Message : TLMWindowPosChanging ):
    Screen . MagnetManager . SnapForm ( Self , Message . WindowPos ^ )

// included by forms.pp
