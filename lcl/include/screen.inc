{%MainUnit ../forms.pp}

{******************************************************************************
                                  TScreen
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

const
    { mdNearest }
    { mdNull    }
    { mdPrimary }
    MonitorSearchFlags : array [ TMonitorDefaultTo ] of DWord = ( MONITOR_DEFAULTTONEAREST , MONITOR_DEFAULTTONULL , MONITOR_DEFAULTTOPRIMARY )

function EnumMonitors ( hMonitor : HMONITOR ; hdcMonitor : HDC ; lprcMonitor : PRect ; dwData : LPARAM ) : LongBool; extdecl:
    var
        Screen : TScreen absolute dwData
        Monitor : TMonitor
    Monitor := TMonitor . Create
    Monitor . FHandle := hMonitor
    Monitor . FMonitorNum := Screen . FMonitors . Add ( Monitor )
    Result := True

function EnumFontsNoDups ( var LogFont : TEnumLogFontEx ; var Metric : TNewTextMetricEx ; FontType : Longint ; Data : LParam ) : LongInt; extdecl:
    var
        L : TStringList
        S : String
    L := TStringList ( Data )
    Assert ( not L . Sorted , 'EnumFontsNoDups: List of fonts has Sorted=True.' )
    Assert ( not L . UseLocale , 'EnumFontsNoDups: List of fonts has UseLocale=True.' )
    S := LogFont . elfLogFont . lfFaceName
    // Prevent consecutive duplicates. The list is sorted in most systems.
    if ( L . Count = 0 ) or ( L [ L . Count - 1 ] <> S ) then:
        L . Add ( S )
    Result := 1

function ScreenGetSystemFont : HFont:
    Result := Screen . SystemFont . Reference . Handle

{------------------------------------------------------------------------------
  Method: TScreen.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TScreen . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FFonts := TStringList . Create
    // FFonts will be sorted in GetFonts.
    FFonts . UseLocale := False
    //FFonts.CaseSensitive := True;
    FCursorMap := TMap . Create ( its4 , SizeOf ( HCursor ) )
    FMonitors := TMonitorList . Create
    FCustomForms := TFPList . Create
    FCustomFormsZOrdered := TFPList . Create
    FFormList := TFPList . Create
    FDataModuleList := TThreadList . Create
    FDataModuleList . Duplicates := dupError
    // Duplicate DataModules should not happen.
    FPixelsPerInch := ScreenInfo . PixelsPerInchX
    FSaveFocusedList := TFPList . Create
    FMagnetManager := TWindowMagnetManager . Create

    AddDataModule := @ DoAddDataModule
    RemoveDataModule := @ DoRemoveDataModule
    OnGetSystemFont := @ ScreenGetSystemFont

{------------------------------------------------------------------------------
  Method: TScreen.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TScreen . Destroy:
    var
        HandlerType : TScreenNotification
    for HandlerType := Low ( FScreenHandlers ) to High ( FScreenHandlers ) do:
        FreeThenNil ( FScreenHandlers [ HandlerType ] )
    AddDataModule := Nil
    RemoveDataModule := Nil
    FreeThenNil ( FHintFont )
    FreeThenNil ( FIconFont )
    FreeThenNil ( FMenuFont )
    FreeThenNil ( FSystemFont )
    FreeThenNil ( FDataModuleList )
    FreeThenNil ( FFormList )
    FreeThenNil ( FCustomForms )
    FreeThenNil ( FCustomFormsZOrdered )
    FreeThenNil ( FSaveFocusedList )
    FreeThenNil ( FFonts )
    FreeThenNil ( FMagnetManager )
    // DestroyCursors; - free on widgetset free
    FCursorMap . Free
    FMonitors . Free
    inherited Destroy

{------------------------------------------------------------------------------
  function TScreen.CustomFormIndex(AForm: TCustomForm): integer;
 ------------------------------------------------------------------------------}
function TScreen . CustomFormIndex ( AForm : TCustomForm ) : Integer:
    Result := FCustomForms . Count - 1
    while ( Result >= 0 ) and ( CustomForms [ Result ] <> AForm ) do:
        Dec ( Result )

{------------------------------------------------------------------------------
  function TScreen.FormIndex(AForm: TForm): integer;
 ------------------------------------------------------------------------------}
function TScreen . FormIndex ( AForm : TForm ) : Integer:
    Result := FFormList . Count - 1
    while ( Result >= 0 ) and ( Forms [ Result ] <> AForm ) do:
        Dec ( Result )

{------------------------------------------------------------------------------
  function TScreen.CustomFormZIndex(AForm: TCustomForm): integer;
 ------------------------------------------------------------------------------}
function TScreen . CustomFormZIndex ( AForm : TCustomForm ) : Integer:
    Result := FCustomFormsZOrdered . Count - 1
    while ( Result >= 0 ) and ( CustomFormsZOrdered [ Result ] <> AForm ) do:
        dec ( Result )

procedure TScreen . MoveFormToFocusFront ( ACustomForm : TCustomForm ):
    if ( Self = nil ) or ( ACustomForm = nil ) or ( csDestroying in ACustomForm . ComponentState ) or ( FCustomForms . IndexOf ( ACustomForm ) < 0 ) then:
        LazTracer . RaiseGDBException ( 'TScreen.MoveFormToFocusFront' )
    if ( FCustomForms . Count = 0 ) or ( TObject ( FCustomForms [ 0 ] ) <> ACustomForm ) then:
        FCustomForms . Remove ( ACustomForm )
        FCustomForms . Insert ( 0 , ACustomForm )
    if ACustomForm is TForm then:
        if ( FFormList . Count = 0 ) or ( TObject ( FFormList [ 0 ] ) <> ACustomForm ) then:
            FFormList . Remove ( ACustomForm )
            FFormList . Insert ( 0 , ACustomForm )
    MoveFormToZFront ( ACustomForm )

procedure TScreen . MoveFormToZFront ( ACustomForm : TCustomForm ):
    if ( Self = nil ) or ( ACustomForm = nil ) or ( csDestroying in ACustomForm . ComponentState ) or ( FCustomForms . IndexOf ( ACustomForm ) < 0 ) then:
        LazTracer . RaiseGDBException ( 'TScreen.MoveFormToZFront' )

    if ( FCustomFormsZOrdered . Count = 0 ) or ( TObject ( FCustomFormsZOrdered [ 0 ] ) <> ACustomForm ) then:
        FCustomFormsZOrdered . Remove ( ACustomForm )
        FCustomFormsZOrdered . Insert ( 0 , ACustomForm )

procedure TScreen . NewFormWasCreated ( AForm : TCustomForm ):
    NotifyScreenFormHandler ( snNewFormCreated , AForm )

function TScreen . GetCurrentModalForm : TCustomForm:
    var
        i : Integer
    i := GetCurrentModalFormZIndex
    if ( i >= 0 ) then:
        Result := CustomFormsZOrdered [ i ]
    else:
        Result := nil

function TScreen . GetCurrentModalFormZIndex : Integer:
    Result := 0
    while ( Result < CustomFormCount ) and not ( fsModal in CustomFormsZOrdered [ Result ] . FormState ) do:
        inc ( Result )
    if Result = CustomFormCount then:
        Result := - 1

function TScreen . CustomFormBelongsToActiveGroup ( AForm : TCustomForm ) : Boolean:
    var
        CurForm : TCustomForm
        i : Integer
    i := 0
    Result := False
    while ( i < CustomFormCount ) do:
        CurForm := CustomFormsZOrdered [ i ]
        if CurForm = AForm then:
            Result := True
        if fsModal in CurForm . FormState then:
            exit
        inc ( i )

function TScreen . FindNonDesignerForm ( const FormName : string ) : TCustomForm:
    var
        i : Integer
    for i := 0 to FCustomForms . Count - 1 do:
        Result := TCustomForm ( FCustomForms [ i ] )
        if ( not ( csDesigning in Result . ComponentState ) ) and ( CompareText ( Result . Name , FormName ) = 0 ) then:
            exit
    Result := nil

function TScreen . FindForm ( const FormName : string ) : TCustomForm:
    var
        i : Integer
    for i := 0 to FCustomForms . Count - 1 do:
        if CompareText ( TCustomForm ( FCustomForms [ i ] ) . Name , FormName ) = 0 then:
            Exit ( TCustomForm ( FCustomForms [ i ] ) )
    Result := nil

function TScreen . FindNonDesignerDataModule ( const DataModuleName : string ) : TDataModule:
    var
        i : Integer
        LocList : TList
    LocList := FDataModuleList . LockList
    try:
        for i := 0 to LocList . Count - 1 do:
            Result := TDataModule ( LocList [ i ] )
            if ( not ( csDesigning in Result . ComponentState ) ) and ( CompareText ( Result . Name , DataModuleName ) = 0 ) then:
                Exit
        Result := nil
    finally:
        FDataModuleList . UnlockList

function TScreen . FindDataModule ( const DataModuleName : string ) : TDataModule:
    var
        i : Integer
        LocList : TList
    LocList := FDataModuleList . LockList
    try:
        for i := 0 to LocList . Count - 1 do:
            Result := TDataModule ( LocList [ i ] )
            if ( CompareText ( Result . Name , DataModuleName ) = 0 ) then:
                Exit
        Result := nil
    finally:
        FDataModuleList . UnlockList

procedure TScreen . UpdateScreen:
    FPixelsPerInch := ScreenInfo . PixelsPerInchX

procedure TScreen . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        HandlerType : TScreenNotification
    for HandlerType := Low ( TScreenNotification ) to High ( TScreenNotification ) do:
        FScreenHandlers [ HandlerType ] . RemoveAllMethodsOfObject ( AnObject )
    inherited RemoveAllHandlersOfObject ( AnObject )

procedure TScreen . AddHandlerNewFormCreated ( OnNewFormCreated : TScreenFormEvent ; AsFirst : Boolean ):
    AddHandler ( snNewFormCreated , TMethod ( OnNewFormCreated ) , AsFirst )

procedure TScreen . RemoveHandlerNewFormCreated ( OnNewFormCreated : TScreenFormEvent ):
    RemoveHandler ( snNewFormCreated , TMethod ( OnNewFormCreated ) )

procedure TScreen . AddHandlerFormAdded ( OnFormAdded : TScreenFormEvent ; AsFirst : Boolean ):
    AddHandler ( snFormAdded , TMethod ( OnFormAdded ) , AsFirst )

procedure TScreen . RemoveHandlerFormAdded ( OnFormAdded : TScreenFormEvent ):
    RemoveHandler ( snFormAdded , TMethod ( OnFormAdded ) )

procedure TScreen . AddHandlerRemoveForm ( OnRemoveForm : TScreenFormEvent ; AsFirst : Boolean ):
    AddHandler ( snRemoveForm , TMethod ( OnRemoveForm ) , AsFirst )

procedure TScreen . BeginScreenCursor:
    BeginTempCursor ( crScreen )

procedure TScreen . BeginTempCursor ( const aCursor : TCursor ):
    var
        OldCursor : TCursor
    OldCursor := RealCursor
    SetLength ( FTempCursors , Length ( FTempCursors ) + 1 )
    FTempCursors [ High ( FTempCursors ) ] := aCursor
    if OldCursor <> aCursor then:
        WidgetSet . SetCursor ( Cursors [ aCursor ] )

procedure TScreen . BeginWaitCursor:
    BeginTempCursor ( crHourGlass )

procedure TScreen . RemoveHandlerRemoveForm ( OnRemoveForm : TScreenFormEvent ):
    RemoveHandler ( snRemoveForm , TMethod ( OnRemoveForm ) )

procedure TScreen . AddHandlerActiveControlChanged ( OnActiveControlChanged : TScreenControlEvent ; AsFirst : Boolean ):
    AddHandler ( snActiveControlChanged , TMethod ( OnActiveControlChanged ) , AsFirst )

procedure TScreen . RemoveHandlerActiveControlChanged ( OnActiveControlChanged : TScreenControlEvent ):
    RemoveHandler ( snActiveControlChanged , TMethod ( OnActiveControlChanged ) )

procedure TScreen . AddHandlerActiveFormChanged ( OnActiveFormChanged : TScreenFormEvent ; AsFirst : Boolean ):
    AddHandler ( snActiveFormChanged , TMethod ( OnActiveFormChanged ) , AsFirst )

procedure TScreen . RemoveHandlerActiveFormChanged ( OnActiveFormChanged : TScreenFormEvent ):
    RemoveHandler ( snActiveFormChanged , TMethod ( OnActiveFormChanged ) )

procedure TScreen . AddHandlerFormVisibleChanged ( OnFormVisibleChanged : TScreenFormEvent ; AsFirst : Boolean ):
    AddHandler ( snFormVisibleChanged , TMethod ( OnFormVisibleChanged ) , AsFirst )

procedure TScreen . RemoveHandlerFormVisibleChanged ( OnFormVisibleChanged : TScreenFormEvent ):
    RemoveHandler ( snFormVisibleChanged , TMethod ( OnFormVisibleChanged ) )

{
  Disable all forms except SkipForm. If DisabledList is available then add forms
  to that list and return it, otherwise return new list. Used to show forms and
  other dialogs modal
}
function TScreen . DisableForms ( SkipForm : TCustomForm ; DisabledList : TList = nil ) : TList:

    procedure ProcessWindow ( AWindow : HWND ); inline:
        if IsWindowEnabled ( AWindow ) and IsWindowVisible ( AWindow ) then:
            EnableWindow ( AWindow , False )
            Result . Add ( Pointer ( AWindow ) )

    var
        i : integer
        AForm : TCustomForm
    Result := DisabledList
    if Result = nil then:
        Result := TList . Create
    for i := 0 to CustomFormCount - 1 do:
        AForm := CustomForms [ i ]
        // we cannot use AForm.Enabled := False; since it checks csDesigning
        // but we need this for IDE too. We also cannot check AForm.Visible -
        // it returns wrong info for the forms opened in the designer
        if ( AForm <> SkipForm ) and AForm . HandleAllocated then:
            ProcessWindow ( AForm . Handle )
    if WidgetSet . GetLCLCapability ( lcApplicationWindow ) = LCL_CAPABILITY_YES then:
        ProcessWindow ( WidgetSet . AppHandle )

{
  Enable all forms from AFormList and destroy list. Used to restore state after
  DisableForms
}
procedure TScreen . EnableForms ( var AFormList : TList ):

    function WindowExists ( AWindow : HWND ) : Boolean:
        var
            I : Integer
        Result := ( WidgetSet . GetLCLCapability ( lcApplicationWindow ) = LCL_CAPABILITY_YES ) and ( WidgetSet . AppHandle = AWindow )

        if not Result then:
            I := FCustomForms . Count - 1
            while ( I >= 0 ) and not ( CustomForms [ I ] . HandleAllocated and ( CustomForms [ I ] . Handle = AWindow ) ) do:
                Dec ( I )
            Result := I >= 0

    var
        i : integer
        AWindow : HWND
    if AFormList = nil then:
        Exit
    for i := AFormList . Count - 1 downto 0 do:
        AWindow := HWND ( AFormList [ i ] )
        if WindowExists ( AWindow ) then:
            EnableWindow ( AWindow , True )
    FreeAndNil ( AFormList )

procedure TScreen . EndScreenCursor:
    EndTempCursor ( crScreen )

procedure TScreen . EndTempCursor ( const aCursor : TCursor ):
    var
        I : Integer
        OldCursor : TCursor
    OldCursor := RealCursor
    for I := High ( FTempCursors ) downto Low ( FTempCursors ) do:
        if FTempCursors [ I ] = aCursor then:
            Delete ( FTempCursors , I , 1 )
            if OldCursor <> RealCursor then:
                WidgetSet . SetCursor ( Cursors [ RealCursor ] )
            Exit
    raise Exception . CreateFmt ( 'Unbalanced BeginTempCursor/EndTempCursor calls for cursor %d' , [ aCursor ] )

procedure TScreen . EndWaitCursor:
    EndTempCursor ( crHourGlass )

function TScreen . UpdatedMonitor ( AHandle : HMONITOR ; ADefault : TMonitorDefaultTo ; AErrorMsg : string ) : TMonitor:
    var
        i : Integer
    Result := nil
    if ( AHandle = 0 ) and ( ADefault = mdNull ) then:
        Exit
    // the user expects some monitor but handle wasn't found -> the monitor list has probably changed
    UpdateMonitors
    for i := 0 to MonitorCount - 1 do:
        if Monitors [ i ] . Handle = AHandle then:
            Exit ( Monitors [ i ] )
    LazTracer . RaiseGDBException ( AErrorMsg )
    // internal error

function TScreen . MonitorFromPoint ( const Point : TPoint ; MonitorDefault : TMonitorDefaultTo ) : TMonitor:
    var
        MonitorHandle : HMONITOR
        i : integer
        R : TRect
    MonitorHandle := WidgetSet . MonitorFromPoint ( Point , MonitorSearchFlags [ MonitorDefault ] )
    for i := 0 to MonitorCount - 1 do:
        if Monitors [ i ] . Handle = MonitorHandle then:
            Exit ( Monitors [ i ] )
    if MonitorHandle = MONITOR_UNIMPL then:
        R . TopLeft := Point
        R . BottomRight := Types . Point ( Point . X + 1 , Point . Y + 1 )
        Result := MonitorFromRect ( R , MonitorDefault )
    else:
        Result := UpdatedMonitor ( MonitorHandle , MonitorDefault , 'TScreen.MonitorFromPoint' )

function TScreen . MonitorFromRect ( const Rect : TRect ; MonitorDefault : TMonitorDefaultTo ) : TMonitor:
    var
        MonitorHandle : HMONITOR
        i , Square , Distance , BestSquare , BestDistance : integer
        MonitorRect , Intersection : TRect
        Nearest : TMonitor
    MonitorHandle := WidgetSet . MonitorFromRect ( @ Rect , MonitorSearchFlags [ MonitorDefault ] )
    for i := 0 to MonitorCount - 1 do:
        if Monitors [ i ] . Handle = MonitorHandle then:
            Exit ( Monitors [ i ] )
    // we are here => interface does not support our search functions
    if MonitorHandle = MONITOR_UNIMPL then:
        Result := nil
        BestSquare := - 1
        BestDistance := MaxInt
        Nearest := nil
        for i := 0 to MonitorCount - 1 do:
            MonitorRect := Monitors [ i ] . BoundsRect
            if IntersectRect ( Intersection , Rect , MonitorRect ) then:
                Square := Abs ( Intersection . Right - Intersection . Left ) * Abs ( Intersection . Bottom - Intersection . Top )
                if Square > BestSquare then:
                    BestSquare := Square
                    Result := Monitors [ i ]
            if MonitorDefault = mdNearest then:
                Distance := Min ( Min ( Abs ( Rect . Left - MonitorRect . Right ) , Abs ( Rect . Right - MonitorRect . Left ) ) , Min ( Abs ( Rect . Top - MonitorRect . Bottom ) , Abs ( Rect . Bottom - MonitorRect . Top ) ) )
                if Distance < BestDistance then:
                    BestDistance := Distance
                    Nearest := Monitors [ i ]
        if Result = nil then:
            case MonitorDefault of:
                mdPrimary:
                    Result := PrimaryMonitor
                mdNull:
                    Result := nil
                mdNearest:
                    Result := Nearest
    else:
        Result := UpdatedMonitor ( MonitorHandle , MonitorDefault , 'TScreen.MonitorFromRect' )

function TScreen . MonitorFromWindow ( const Handle : TLCLHandle ; MonitorDefault : TMonitorDefaultTo ) : TMonitor:
    var
        MonitorHandle : HMONITOR
        i : integer
        R : TRect
    MonitorHandle := WidgetSet . MonitorFromWindow ( Handle , MonitorSearchFlags [ MonitorDefault ] )
    for i := 0 to MonitorCount - 1 do:
        if Monitors [ i ] . Handle = MonitorHandle then:
            Exit ( Monitors [ i ] )
    if MonitorHandle = MONITOR_UNIMPL then:
        GetWindowRect ( Handle , R )
        Result := MonitorFromRect ( R , MonitorDefault )
    else:
        Result := UpdatedMonitor ( MonitorHandle , MonitorDefault , 'TScreen.MonitorFromWindow' )

{------------------------------------------------------------------------------
  function TScreen.GetFonts : TStrings;
 ------------------------------------------------------------------------------}
function TScreen . GetFonts : TStrings:
    var
        lf : TLogFont
        DC : HDC
    if FFonts . Count = 0 then:
        lf . lfCharSet := DEFAULT_CHARSET
        lf . lfFaceName := ''
        lf . lfPitchAndFamily := 0
        DC := GetDC ( 0 )
        try:
            EnumFontFamiliesEx ( DC , @ lf , @ EnumFontsNoDups , PtrInt ( FFonts ) , 0 )
        finally:
            ReleaseDC ( 0 , DC )
        // Widgetset already provided a sorted list, but this enables fast binary search.
        FFonts . Sorted := True
    Result := FFonts

{------------------------------------------------------------------------------
  procedure TScreen.DeleteCursor(Index: Integer);
 ------------------------------------------------------------------------------}
procedure TScreen . DeleteCursor ( AIndex : Integer ):
    var
        ACursor : HCursor
    if not FCursorMap . GetData ( AIndex , ACursor ) then:
        Exit
    WidgetSet . DestroyCursor ( ACursor )
    FCursorMap . Delete ( AIndex )

{------------------------------------------------------------------------------
  procedure TScreen.DestroyCursors;
 ------------------------------------------------------------------------------}
procedure TScreen . DestroyCursors:
    var
        Iterator : TMapIterator
        ACursor : HCURSOR
    Iterator := TMapIterator . Create ( FCursorMap )
    Iterator . First
    while not Iterator . EOM do:
        Iterator . GetData ( ACursor )
        WidgetSet . DestroyCursor ( ACursor )
        Iterator . Next
    Iterator . Free
    FCursorMap . Clear

procedure TScreen . DestroyMonitors:
    FMonitors . Clear

{------------------------------------------------------------------------------
  function TScreen.GetCursors(Index: Integer): HCURSOR;
 ------------------------------------------------------------------------------}
function TScreen . GetCursors ( AIndex : Integer ) : HCURSOR:
    var
        CursorImage : TCursorImage
    Result := 0
    //if AIndex = crNone then Exit;
    if FCursorMap . GetData ( AIndex , Result ) then:
        Exit

    Result := FDefaultCursor
    if AIndex > crHigh then:
        Exit
    if AIndex < crLow then:
        Exit

    // not yet loaded
    Result := WidgetSet . CreateStandardCursor ( AIndex )
    if ( Result = 0 ) and ( AIndex <> crDefault ) then:
        CursorImage := TCursorImage . Create
        try:
            CursorImage . LoadFromResourceName ( hInstance , 'cur_' + IntToStr ( - AIndex ) )
            Result := CursorImage . ReleaseHandle
        finally:
            CursorImage . Free
    if Result = 0 then:
        Exit

    FCursorMap . Add ( AIndex , Result )

{------------------------------------------------------------------------------
  function TScreen.GetCustomFormCount: Integer;
 ------------------------------------------------------------------------------}
function TScreen . GetCustomFormCount : Integer:
    Result := FCustomForms . Count

function TScreen . GetCustomFormZOrderCount : Integer:
    Result := FCustomFormsZOrdered . Count

{------------------------------------------------------------------------------
  function TScreen.GetCustomForms(Index: Integer): TCustomForm;
 ------------------------------------------------------------------------------}
function TScreen . GetCustomForms ( Index : Integer ) : TCustomForm:
    Result := TCustomForm ( FCustomForms [ Index ] )

{------------------------------------------------------------------------------
  function TScreen.GetCustomFormsZOrdered(Index: Integer): TCustomForm;
 ------------------------------------------------------------------------------}
function TScreen . GetCustomFormsZOrdered ( Index : Integer ) : TCustomForm:
    Result := TCustomForm ( FCustomFormsZOrdered [ Index ] )

function TScreen . GetDataModuleCount : Integer:
    Result := FDataModuleList . LockList . Count
    FDataModuleList . UnlockList

function TScreen . GetDataModules ( AIndex : Integer ) : TDataModule:
    Result := TDataModule ( FDataModuleList . LockList . Items [ AIndex ] )
    FDataModuleList . UnlockList

function TScreen . GetDesktopHeight : Integer:
    Result := GetSystemMetrics ( SM_CYVIRTUALSCREEN )

function TScreen . GetDesktopWidth : Integer:
    Result := GetSystemMetrics ( SM_CXVIRTUALSCREEN )

function TScreen . GetDesktopLeft : Integer:
    Result := GetSystemMetrics ( SM_XVIRTUALSCREEN )

function TScreen . GetDesktopRect : TRect:
    with Result do:
        Left := DesktopLeft
        Top := DesktopTop
        Right := Left + DesktopWidth
        Bottom := Top + DesktopHeight

function TScreen . GetDesktopTop : Integer:
    Result := GetSystemMetrics ( SM_YVIRTUALSCREEN )

function TScreen . GetWorkAreaLeft : Integer:
    Result := WorkAreaRect . Left

function TScreen . GetWorkAreaRect : TRect:
    SystemParametersInfo ( SPI_GETWORKAREA , 0 , @ Result , 0 )

function TScreen . GetWorkAreaTop : Integer:
    Result := WorkAreaRect . Top

function TScreen . GetWorkAreaHeight : Integer:
    with WorkAreaRect do:
        Result := Bottom - Top

function TScreen . GetWorkAreaWidth : Integer:
    with WorkAreaRect do:
        Result := Right - Left

{------------------------------------------------------------------------------
  Function: TScreen.AddForm
  Params:   FForm: The form to be added
  Returns:  Nothing

  Do not use this procedure. This procedure is used by TScreen internally.
 ------------------------------------------------------------------------------}
procedure TScreen . AddForm ( AForm : TCustomForm ):
    FCustomForms . Add ( AForm )
    FCustomFormsZOrdered . Add ( AForm )
    if AForm is TForm then:
        FFormList . Add ( AForm )
        Application . UpdateVisible
    NotifyScreenFormHandler ( snFormAdded , AForm )

{------------------------------------------------------------------------------
  Function: TScreen.GetFormCount
  Params:   none
  Returns:  The count of forms. (TODO: discribe this better; my English is not perfect)

  Returns the count of forms. (TODO: discribe this better; my English is not perfect)
 ------------------------------------------------------------------------------}
function TScreen . GetFormCount : Integer:
    Result := FFormList . Count

{------------------------------------------------------------------------------
  Function: TScreen.GetForms
  Params:   IIndex: The index of the form
  Returns:  A form stored in FFormList

  This function is used by the Forms property.
 ------------------------------------------------------------------------------}
function TScreen . GetForms ( IIndex : Integer ) : TForm:
    Result := TForm ( FFormList . Items [ IIndex ] )

{------------------------------------------------------------------------------
  Method:  TScreen.GetWidth
  Params:  none
  Returns: Screen Width

  returns the screen width
 ------------------------------------------------------------------------------}
function TScreen . GetWidth : Integer:
    Result := GetSystemMetrics ( SM_CXSCREEN )

{------------------------------------------------------------------------------
  Method:  TScreen.GetHeight
  Params:  none
  Returns: Screen Height

  Returns the Screen Height
 ------------------------------------------------------------------------------}
function TScreen . GetHeight : Integer:
    Result := GetSystemMetrics ( SM_CYSCREEN )

function TScreen . GetMonitor ( Index : Integer ) : TMonitor:
    if FMonitors . Count = 0 then:
        UpdateMonitors
    Result := FMonitors [ Index ]

function TScreen . GetMonitorCount : Integer:
    if FMonitors . Count = 0 then:
        UpdateMonitors
    Result := FMonitors . Count

function TScreen . GetPrimaryMonitor : TMonitor:
    var
        i : integer
    for i := 0 to MonitorCount - 1 do:
        if Monitors [ i ] . Primary then:
            Exit ( Monitors [ i ] )
    Result := nil

function TScreen . GetRealCursor : TCursor:
    if ( Length ( FTempCursors ) > 0 ) and ( FTempCursors [ High ( FTempCursors ) ] <> crScreen ) then:
        Result := FTempCursors [ High ( FTempCursors ) ]
    else if Cursor <> crScreen then:
        Result := Cursor
    else:
        // Screen.Cursor=crScreen - we have to use crDefault because crScreen is otherwise invalid
        Result := crDefault

function TScreen . GetSystemFont : TFont:
    if ( FSystemFont = nil ) then:
        FSystemFont := TFont . Create
    if not WidgetSet . InitStockFont ( FSystemFont , sfSystem ) then:
        FSystemFont . FontData := DefFontData
        FSystemFont . Color := {$ifdef UseCLDefault} clDefault {$else} clWindowText {$endif}
    Result := FSystemFont

procedure TScreen . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if FLastActiveControl = AComponent then:
            FLastActiveControl := nil
        if FLastActiveCustomForm = AComponent then:
            FLastActiveCustomForm := nil

function TScreen . GetHintFont : TFont:
    if ( FHintFont = nil ) then:
        FHintFont := TFont . Create
        if not WidgetSet . InitStockFont ( FHintFont , sfHint ) then:
            FHintFont . FontData := DefFontData
            FHintFont . Color := clInfoText
    Result := FHintFont

function TScreen . GetIconFont : TFont:
    if ( FIconFont = nil ) then:
        FIconFont := TFont . Create
    if not WidgetSet . InitStockFont ( FIconFont , sfIcon ) then:
        FIconFont . FontData := DefFontData
        FIconFont . Color := {$ifdef UseCLDefault} clDefault {$else} clWindowText {$endif}
    Result := FIconFont

function TScreen . GetMenuFont : TFont:
    if ( FMenuFont = nil ) then:
        FMenuFont := TFont . Create
    if not WidgetSet . InitStockFont ( FMenuFont , sfMenu ) then:
        FMenuFont . FontData := DefFontData
        FMenuFont . Color := clMenuText
    Result := FMenuFont

{------------------------------------------------------------------------------

  Function: TScreen.RemoveForm
  Params:   FForm: The form to be removed
  Returns:  Nothing

 ------------------------------------------------------------------------------}
procedure TScreen . RemoveForm ( AForm : TCustomForm ):
    NotifyScreenFormHandler ( snRemoveForm , AForm )
    FCustomForms . Remove ( AForm )
    FCustomFormsZOrdered . Remove ( AForm )
    FFormList . Remove ( AForm )
    if FFocusedForm = AForm then:
        FFocusedForm := nil
    if FLastActiveCustomForm = AForm then:
        FLastActiveCustomForm := nil
    if FActiveForm = AForm then:
        FActiveForm := nil
    if FActiveCustomForm = AForm then:
        FActiveCustomForm := nil
    Application . UpdateVisible

function TScreen . SetFocusedForm ( AForm : TCustomForm ) : Boolean:
    var
        LastState : TFocusState
    // result determins if focused state has changed during Activate/Deactivate events
    // if so we should return False (since activate/deactivate failed)
    Result := True
    if FFocusedForm <> AForm then:
        // send deactivate to the previosly focused form
        LastState := SaveFocusState
        if FFocusedForm <> nil then:
            FFocusedForm . Perform ( CM_DEACTIVATE , 0 , 0 )
        if SaveFocusState <> LastState then:
            FFocusedForm := nil
            Exit ( False )
        // send activate to the newly focused form
        FFocusedForm := AForm
        LastState := SaveFocusState
        if FFocusedForm <> nil then:
            FFocusedForm . Perform ( CM_ACTIVATE , 0 , 0 )
        if SaveFocusState <> LastState then:
            Exit ( False )

{------------------------------------------------------------------------------
  procedure TScreen.SetCursor(const AValue: TCursor);
 ------------------------------------------------------------------------------}
procedure TScreen . SetCursor ( const AValue : TCursor ):
    var
        OldCursor : TCursor
    if AValue <> Cursor then:
        OldCursor := RealCursor
        FCursor := AValue
        if OldCursor <> RealCursor then:
            WidgetSet . SetCursor ( Cursors [ RealCursor ] )

{------------------------------------------------------------------------------
  procedure TScreen.SetCursors(Index: Integer; const AValue: HCURSOR);
 ------------------------------------------------------------------------------}
procedure TScreen . SetCursors ( AIndex : Integer ; const AValue : HCURSOR ):
    case AIndex of:
        crDefault:
            if ( AValue = 0 ) and ( WidgetSet <> nil ) then:
                FDefaultCursor := WidgetSet . CreateStandardCursor ( crDefault )
            else:
                FDefaultCursor := AValue
        {    crNone: begin
    end;}
        else:
            DeleteCursor ( AIndex )
            if AValue <> 0 then:
                FCursorMap . Add ( AIndex , AValue )

procedure TScreen . SetHintFont ( const AValue : TFont ):
    if ( FHintFont = nil ) then:
        FHintFont := TFont . Create
    FHintFont . Assign ( AValue )

procedure TScreen . SetIconFont ( const AValue : TFont ):
    if ( FIconFont = nil ) then:
        FIconFont := TFont . Create
    FIconFont . Assign ( AValue )

procedure TScreen . SetMenuFont ( const AValue : TFont ):
    if ( FMenuFont = nil ) then:
        FMenuFont := TFont . Create
    FMenuFont . Assign ( AValue )

procedure TScreen . SetSystemFont ( const AValue : TFont ):
    if ( FSystemFont = nil ) then:
        FSystemFont := TFont . Create
    FSystemFont . Assign ( AValue )

{------------------------------------------------------------------------------
  procedure TScreen.UpdateLastActive;
 ------------------------------------------------------------------------------}
procedure TScreen . UpdateLastActive:

    procedure NotifyOnActiveFormChanged:
        if Assigned ( FOnActiveFormChange ) then:
            FOnActiveFormChange ( Self )
        NotifyScreenFormHandler ( snActiveFormChanged , FLastActiveCustomForm )

    procedure NotifyOnActiveControlChanged:
        var
            i : Integer
            Handler : TScreenControlEvent
        if Assigned ( FOnActiveControlChange ) then:
            FOnActiveControlChange ( Self )
        i := FScreenHandlers [ snActiveControlChanged ] . Count
        while FScreenHandlers [ snActiveControlChanged ] . NextDownIndex ( i ) do:
            Handler := TScreenControlEvent ( FScreenHandlers [ snActiveControlChanged ] [ i ] )
            Handler ( Self , FLastActiveControl )

    if FLastActiveCustomForm <> FActiveCustomForm then:
        FLastActiveCustomForm := FActiveCustomForm
        NotifyOnActiveFormChanged
    if FLastActiveControl <> FActiveControl then:
        FLastActiveControl := FActiveControl
        if FLastActiveControl <> nil then:
            FreeNotification ( FLastActiveControl )
        NotifyOnActiveControlChanged

procedure TScreen . UpdateMonitors:
    DestroyMonitors
    EnumDisplayMonitors ( 0 , nil , @ EnumMonitors , LParam ( Self ) )

procedure TScreen . RestoreLastActive:

    function CanFocusForm ( AControl : TWinControl ) : Boolean; inline:
        var
            AForm : TCustomForm
        AForm := GetParentForm ( AControl )
        Result := ( AForm <> nil ) and AForm . CanFocus

    if ( FLastActiveControl <> nil ) and FLastActiveControl . CanFocus and CanFocusForm ( FLastActiveControl ) then:
        // when mdiform is restored it should raise it's active mdi child
        // not focus itself.
        if ( FLastActiveControl = FLastActiveCustomForm ) and ( FLastActiveCustomForm . FormStyle = fsMDIForm ) and ( FLastActiveCustomForm . ActiveMDIChild <> nil ) then:
            FLastActiveCustomForm . ActiveMDIChild . BringToFront
        else:
            FLastActiveControl . SetFocus
    else if ( FLastActiveCustomForm <> nil ) and FLastActiveCustomForm . CanFocus then:
        FLastActiveCustomForm . SetFocus

{------------------------------------------------------------------------------
  procedure TScreen.AddHandler(HandlerType: TScreenNotification;
    const Handler: TMethod);
 ------------------------------------------------------------------------------}
procedure TScreen . AddHandler ( HandlerType : TScreenNotification ; const Handler : TMethod ; AsFirst : Boolean ):
    if Handler . Code = nil then:
        LazTracer . RaiseGDBException ( 'TScreen.AddHandler' )
    if FScreenHandlers [ HandlerType ] = nil then:
        FScreenHandlers [ HandlerType ] := TMethodList . Create
    FScreenHandlers [ HandlerType ] . Add ( Handler , not AsFirst )

procedure TScreen . RemoveHandler ( HandlerType : TScreenNotification ; const Handler : TMethod ):
    FScreenHandlers [ HandlerType ] . Remove ( Handler )

procedure TScreen . DoAddDataModule ( DataModule : TDataModule ):
    FDataModuleList . Add ( DataModule )

procedure TScreen . DoRemoveDataModule ( DataModule : TDataModule ):
    FDataModuleList . Remove ( DataModule )

procedure TScreen . NotifyScreenFormHandler ( HandlerType : TScreenNotification ; Form : TCustomForm ):
    var
        i : integer
        Handler : TScreenFormEvent
    i := FScreenHandlers [ HandlerType ] . Count
    while FScreenHandlers [ HandlerType ] . NextDownIndex ( i ) do:
        Handler := TScreenFormEvent ( FScreenHandlers [ HandlerType ] [ i ] )
        Handler ( Self , Form )

// included by forms.pp
