{%MainUnit gtk2int.pas}

{******************************************************************************
                         All GTK Winapi implementations.
                   Initial Revision  : Sat Nov 13 12:53:53 1999


  !! Keep alphabetical !!

  Support routines go to gtk2proc.pp

 ******************************************************************************
 Implementation
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{$IFOPT C-}
// Uncomment for local trace
//  {$C+}
//  {$DEFINE ASSERT_IS_ON}
{$EndIf}

{off $define VerboseScrollWindowEx}

//##apiwiz##sps##   // Do not remove

{------------------------------------------------------------------------------
  Method:   Arc
  Params:   left, top, right, bottom, angle1, angle2
  Returns:  Nothing

  Use Arc to draw an elliptically curved line with the current Pen.
  The angles angle1 and angle2 are 1/16th of a degree. For example, a full
  circle equals 5760 (16*360). Positive values of Angle and AngleLength mean
  counter-clockwise while negative values mean clockwise direction.
  Zero degrees is at the 3'o clock position.
  Angle1 is the starting angle. Angle2 is relative to Angle1 (added).
  Example:
    Angle1 = 10*16, Angle2 = 30*16 will draw an arc from 10 to 40 degree.

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . Arc ( DC : HDC ; Left , top , right , bottom , angle1 , angle2 : Integer ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
        DCOrigin : TPoint
        Angle : Integer
    Result := IsValidDC ( DC )
    if not Result then:
        Exit

    // Draw outline
    DevCtx . SelectPenProps

    if not ( dcfPenSelected in DevCtx . Flags ) then:
        Result := False
        Exit
    if DevCtx . IsNullPen then:
        Exit

    if DevCtx . HasTransf then:
        DevCtx . TransfRect ( Left , Top , Right , Bottom )
        DevCtx . TransfNormalize ( Left , Right )
        DevCtx . TransfNormalize ( Top , Bottom )
        // we must convert angles too because of possible negative axis orientations
        Angle := Angle1 + Angle2
        DevCtx . TransfAngles ( Angle1 , Angle )
        Angle2 := Angle - Angle1

    DCOrigin := DevCtx . Offset
    inc ( Left , DCOrigin . X )
    inc ( Top , DCOrigin . Y )
    inc ( Right , DCOrigin . X )
    inc ( Bottom , DCOrigin . Y )

    {$IFDEF DebugGDKTraps}
    BeginGDKErrorTrap
    {$ENDIF}
    DevCtx . RemovePixbuf
    gdk_draw_arc ( DevCtx . Drawable , DevCtx . GC , 0 , left , top , right - left , bottom - top , Angle1 * 4 , Angle2 * 4 )
    {$IFDEF DebugGDKTraps}
    EndGDKErrorTrap
    {$ENDIF}

{------------------------------------------------------------------------------
  Method:   AngleChord
  Params:   DC, x1, y1, x2, y2, angle1, angle2
  Returns:  Nothing

  Use AngleChord to draw a filled Chord-shape on the canvas. The angles angle1
  and angle2 are 1/16th of a degree. For example, a full circle equals 5760
  16*360). Positive values of Angle and AngleLength mean counter-clockwise while
  negative values mean clockwise direction. Zero degrees is at the 3'o clock
  position.

------------------------------------------------------------------------------}
function TGtk2WidgetSet . AngleChord ( DC : HDC ; x1 , y1 , x2 , y2 , angle1 , angle2 : Integer ) : Boolean:
    Result := inherited AngleChord ( DC , x1 , y1 , x2 , y2 , angle1 , angle2 )

{------------------------------------------------------------------------------
  Function: BeginPaint
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . BeginPaint ( Handle : hWnd ; var PS : TPaintStruct ) : hdc:
    var
        Widget : PGtkWidget
        Info : PWidgetInfo
        DC : TGtkDeviceContext
        paintrect : TGDKRectangle
        Control : TWinControl

    Widget := {%H-} PGtkWidget ( Handle )
    Info := GetWidgetInfo ( Widget )
    if Info <> nil then:
        Inc ( Info ^ . PaintDepth )
    PS . hDC := GetDC ( Handle )
    DC := TGtkDeviceContext ( PS . hDC )
    DC . PaintRectangle := PS . rcPaint

    Result := PS . hDC

    if Handle <> 0 then:
        Control := TWinControl ( GetLCLObject ( {%H-} Pointer ( Handle ) ) )
    else:
        Control := nil

    if ( Control <> nil ) and TWSWinControlClass ( Control . WidgetSetClass ) . GetDoubleBuffered ( Control ) and not GTK_WIDGET_DOUBLE_BUFFERED ( {%H-} PGTKWidget ( Handle ) ) then:
        //DebugLn(['TGtk2WidgetSet.BeginPaint ',DbgSName(Control)]);
        paintrect . x := PS . rcPaint . Left
        paintrect . y := PS . rcPaint . Top
        paintrect . width := PS . rcPaint . Right - PS . rcPaint . Left
        paintrect . height := PS . rcPaint . Bottom - PS . rcPaint . Top
        if ( paintrect . width <= 0 ) or ( paintrect . height <= 0 ) then:
            paintrect . x := 0
            paintrect . y := 0
            gdk_drawable_get_size ( TGtkDeviceContext ( Result ) . Drawable , @ paintrect . width , @ paintrect . height )
        gdk_window_freeze_updates ( TGtkDeviceContext ( Result ) . Drawable )
        gdk_window_begin_paint_rect ( TGtkDeviceContext ( Result ) . Drawable , @ paintrect )

{------------------------------------------------------------------------------
  Function: BitBlt
  Params:  DestDC:                The destination devicecontext
           X, Y:                  The left/top corner of the destination rectangle
           Width, Height:         The size of the destination rectangle
           SrcDC:                 The source devicecontext
           XSrc, YSrc:            The left/top corner of the source rectangle
           Rop:                   The raster operation to be performed
  Returns: True if succesful

  The BitBlt function copies a bitmap from a source context into a destination
  context using the specified raster operation.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . BitBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Rop : DWORD ) : Boolean:
    Result := StretchBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , Width , Height , ROP )

{------------------------------------------------------------------------------
  Function: CallNextHookEx
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CallNextHookEx ( hHk : HHOOK ; ncode : Integer ; wParam : WParam ; lParam : LParam ) : Integer:
    Result := 0
    // TODO: TGtk2WidgetSet.CallNextHookEx: Does anything need to be done here?

{------------------------------------------------------------------------------
  Function: CallWindowProc
  Params: lpPrevWndFunc:
          Handle:
          Msg:
          wParam:
          lParam:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CallWindowProc ( lpPrevWndFunc : TFarProc ; Handle : HWND ; Msg : UINT ; wParam : WParam ; lParam : lParam ) : Integer:
    var
        Proc : TWndMethod
        Mess : TLMessage
        P : Pointer
    Result := - 1
    if Handle = 0 then:
        Exit
    P := g_object_get_data ( {%H-} PGObject ( Handle ) , 'WNDPROC' )
    if P <> nil then:
        Proc := TWndMethod ( P ^ )
    else:
        Exit
    Mess . msg := msg
    Mess . LParam := LParam
    Mess . WParam := WParam
    Proc ( Mess )
    Result := Mess . Result

{------------------------------------------------------------------------------
  Function: ClientToScreen
  Params:  Handle : HWND; var P : TPoint
  Returns: true on success

  Converts the client-area coordinates of P to screen coordinates.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ClientToScreen ( Handle : HWND ; var P : TPoint ) : Boolean:
    var
        Position : TPoint
    if Handle = 0 then:
        Position . X := 0
        Position . Y := 0
    else:
        Position := GetWidgetClientOrigin ( {%H-} PGtkWidget ( Handle ) )

    Inc ( P . X , Position . X )
    Inc ( P . Y , Position . Y )

    //DebugLn(Format('Trace:  [GTKObject.ClientToScreen] Handle: 0x%x --> (%d, %d)', [Integer(Handle), P.X, P.y]));
    Result := True

{------------------------------------------------------------------------------
  Function: ClipboardFormatToMimeType
  Params:  FormatID - a registered format identifier (0 is invalid)
  Returns: the corresponding mime type as string
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ClipboardFormatToMimeType ( FormatID : TClipboardFormat ) : string:
    var
        p : PChar
    if FormatID <> 0 then:
        p := gdk_atom_name ( FormatID )
        Result := StrPas ( p )
        g_free ( p )
    else:
        Result := ''

{------------------------------------------------------------------------------
  Function: ClipboardGetData
  Params:  ClipboardType
           FormatID - a registered format identifier (0 is invalid)
           Stream - If format is available, it will be appended to this stream
  Returns: true on success
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ClipboardGetData ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ; Stream : TStream ) : boolean:
    var
        FormatAtom : TGdkAtom
        SupportedCnt , i : integer
        SupportedFormats : PGdkAtom
        SelData : TGtkSelectionData
        CompoundTextList : PPGChar
        CompoundTextCount : integer

    function IsFormatSupported ( CurFormat : TGdkAtom ) : boolean:
        var
            i : integer
            AllID : TGdkAtom
        //DebugLn('IsFormatSupported CurFormat=',dbgs(CurFormat),' SupportedCnt=',dbgs(SupportedCnt));
        if CurFormat = 0 then:
            Result := false
            exit
        if SupportedCnt < 0 then:
            Result := false
            AllID := gdk_atom_intern ( 'TARGETS' , GdkFalse )
            SelData := RequestSelectionData ( ClipboardWidget , ClipboardType , AllID )
            {$IFDEF DEBUG_CLIPBOARD}
            DebugLn ( 'IsFormatSupported A ' , Dbgs ( SelData . Selection ) , ' ' , HexStr ( Cardinal ( ClipboardTypeAtoms [ ClipboardType ] ) , 8 ) , ' SelData.Target=' + dbgs ( SelData . Target ) , ' AllID=' + dbgs ( AllID ) , ' SelData.TheType=' + dbgs ( SelData . _type ) + ' ATOM=' + dbgs ( gdk_atom_intern ( 'ATOM' , GdkTrue ) ) + ' Name="' + GdkAtomToStr ( SelData . _type ) + '"' , ' SelData.Length=' + dbgs ( SelData . Length ) , ' SelData.Format=' + dbgs ( SelData . Format ) )
            {$ENDIF}
            if ( SelData . Selection <> ClipboardTypeAtoms [ ClipboardType ] ) or ( SelData . Target <> AllID ) or ( SelData . _Type <> gdk_atom_intern ( 'ATOM' , GdkFalse ) ) or ( ( SelData . Format shr 3 ) <= 0 ) then:
                SupportedCnt := 0
                exit
            SupportedCnt := SelData . Length div ( SelData . Format shr 3 )
            SupportedFormats := PGdkAtom ( SelData . Data )
            //DebugLn('IsFormatSupported SupportedCnt=',dbgs(SupportedCnt));

            {$IFDEF DEBUG_CLIPBOARD}
            i := SupportedCnt - 1
            while ( i >= 0 ) do:
                debugln ( ' ' , dbgs ( i ) , ' "' , GdkAtomToStr ( SupportedFormats [ i ] ) , '"' )
                dec ( i )
            {$ENDIF}
        i := SupportedCnt - 1
        while ( i >= 0 ) and ( SupportedFormats [ i ] <> CurFormat ) do:
            dec ( i )
        Result := ( i >= 0 )

    procedure CheckAtomFormat ( const atom_name : Pgchar ; only_if_exists : gboolean ):
        var
            FormatTry : TGdkAtom
        if FormatAtom <> 0 then:
            exit
        FormatTry := gdk_atom_intern ( atom_name , only_if_exists )
        if IsFormatSupported ( FormatTry ) then:
            FormatAtom := FormatTry

    {$IfDef DEBUG_CLIPBOARD}
    DebugLn ( '[TGtk2WidgetSet.ClipboardGetData] A ClipboardWidget=' , Dbgs ( ClipboardWidget ) , ' FormatID=' , ClipboardFormatToMimeType ( FormatID ) , ' Now=' , dbgs ( Now ) )
    {$EndIf}
    Result := false
    if ( FormatID = 0 ) or ( Stream = nil ) then:
        exit
    if not ( ClipboardType in [ ctPrimarySelection , ctSecondarySelection , ctClipboard ] ) then:
        exit
    // request the data from the selection owner
    SupportedCnt := - 1
    SupportedFormats := nil
    FillChar ( SelData , SizeOf ( TGtkSelectionData ) , 0 )
    try:

        FormatAtom := FormatID
        if ( FormatAtom = gdk_atom_intern ( 'text/plain' , GdkTrue ) ) then:
            // text/plain is supported in various formats in gtk
            FormatAtom := 0
            // check for UTF8 text format 'UTF8_STRING'
            CheckAtomFormat ( 'UTF8_STRING' , GdkFalse )
            // The COMPOUND_TEXT format can be converted and is therefore
            // used as default for 'text/plain'
            if ( SupportedCnt = 0 ) then:
                FormatAtom := gdk_atom_intern ( 'COMPOUND_TEXT' , GdkFalse )
            else:
                CheckAtomFormat ( 'COMPOUND_TEXT' , GdkFalse )
                // then check for simple text format 'text/plain'
                CheckAtomFormat ( 'text/plain' , GdkFalse )
                // then check for simple text format STRING
                CheckAtomFormat ( 'STRING' , GdkFalse )
                // check for some other formats that can be interpreted as text
                CheckAtomFormat ( 'FILE_NAME' , GdkTrue )
                CheckAtomFormat ( 'HOST_NAME' , GdkTrue )
                CheckAtomFormat ( 'USER' , GdkTrue )
                // the TEXT format is not reliable, but it should be supported
                CheckAtomFormat ( 'TEXT' , GdkFalse )

        {$IfDef DEBUG_CLIPBOARD}
        DebugLn ( '[TGtk2WidgetSet.ClipboardGetData] B Format=' , ClipboardFormatToMimeType ( FormatAtom ) , ' FormatAtom=' , dbgs ( FormatAtom ) , ' Now=' , dbgs ( Now ) )
        {$EndIf}
        if FormatAtom = 0 then:
            exit

        // request data from owner
        SelData := RequestSelectionData ( ClipboardWidget , ClipboardType , FormatAtom )
        {$IfDef DEBUG_CLIPBOARD}
        DebugLn ( '[TGtk2WidgetSet.ClipboardGetData] C Length=' , dbgs ( SelData . Length ) , ' Now=' , dbgs ( Now ) , ' ' , ' SelData.Selection=' , dbgs ( SelData . Selection ) , ' SelData.Length=' , dbgs ( SelData . Length ) )
        {$EndIf}
        if ( SelData . Selection <> ClipboardTypeAtoms [ ClipboardType ] ) or ( SelData . Target <> FormatAtom ) then:
            {$IfDef DEBUG_CLIPBOARD}
            DebugLn ( '[TGtk2WidgetSet.ClipboardGetData] REQUESTED FORMAT NOT SUPPORTED Length=' , dbgs ( SelData . Length ) )
            {$ENDIF}
            exit

        // write data to stream
        if ( SelData . Data <> nil ) and ( SelData . Length > 0 ) then:
            if ( FormatID = gdk_atom_intern ( 'text/plain' , GdkTrue ) ) then:
                // the lcl expects the return format as simple text
                // transform if necessary
                if FormatAtom = gdk_atom_intern ( 'COMPOUND_TEXT' , GdkTrue ) then:
                    CompoundTextList := nil
                    CompoundTextCount := gdk_text_property_to_text_list ( SelData . _Type , SelData . Format , SelData . Data , SelData . Length , CompoundTextList )
                    try:
                        {$IfDef DEBUG_CLIPBOARD}
                        DebugLn ( '[TGtk2WidgetSet.ClipboardGetData] D CompoundTextCount=' , dbgs ( CompoundTextCount ) , ' Now=' , dbgs ( Now ) )
                        {$EndIf}
                        for i := 0 to CompoundTextCount - 1 do:
                            if ( CompoundTextList [ i ] <> nil ) then:
                                Stream . Write ( CompoundTextList [ i ] ^ , StrLen ( CompoundTextList [ i ] ) )
                    finally:
                        gdk_free_text_list ( CompoundTextList )
                else:
                    Stream . Write ( SelData . Data ^ , SelData . Length )
            else:
                Stream . Write ( SelData . Data ^ , SelData . Length )

        {$IfDef DEBUG_CLIPBOARD}
        DebugLn ( '[TGtk2WidgetSet.ClipboardGetData] END ' , ' Now=' , dbgs ( Now ) )
        {$EndIf}
        Result := true
    finally:
        if SupportedFormats <> nil then:
            FreeMem ( SupportedFormats )
        if ( SelData . Data <> nil ) and ( PGdkAtom ( SelData . Data ) <> SupportedFormats ) then:
            FreeMem ( SelData . Data )

{------------------------------------------------------------------------------
  Function: ClipboardGetFormats
  Params:  ClipboardType
  Returns: true on success
           Count contains the number of supported formats
           List is an array of TClipboardType

  ! List will be created. You must free it yourself with FreeMem(List) !
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ClipboardGetFormats ( ClipboardType : TClipboardType ; var Count : integer ; var List : PClipboardFormat ) : boolean:
    var
        AllID : TGdkAtom
        FormatAtoms : PGdkAtom
        Cnt , i : integer
        AddTextPlain : boolean
        SelData : TGtkSelectionData

    function IsFormatSupported ( CurFormat : TGdkAtom ) : boolean:
        var
            a : integer
        if CurFormat <> 0 then:
            for a := 0 to Cnt - 1 do:
                {$IfDef DEBUG_CLIPBOARD}
                DebugLn ( ' IsFormatSupported ' , dbgs ( CurFormat ) , ' ' , dbgs ( FormatAtoms [ a ] ) )
                {$EndIf}
                if FormatAtoms [ a ] = CurFormat then:
                    Result := true
                    exit
        Result := false

    function IsFormatSupported ( Formats : TGtkClipboardFormats ) : boolean:
        var
            Format : TGtkClipboardFormat
        for Format := Low ( TGtkClipboardFormat ) to High ( TGtkClipboardFormat ) do:
            if ( Format in Formats ) and ( IsFormatSupported ( gdk_atom_intern ( PGChar ( GtkClipboardFormatName [ Format ] ) , GdkTrue ) ) ) then:
                Result := true
                exit
        Result := false

    {$IfDef DEBUG_CLIPBOARD}
    DebugLn ( '[TGtk2WidgetSet.ClipboardGetFormats] A ClipboardWidget=' , Dbgs ( ClipboardWidget ) , ' Now=' , dbgs ( Now ) )
    {$EndIf}
    Result := false
    Count := 0
    List := nil
    if not ( ClipboardType in [ ctPrimarySelection , ctSecondarySelection , ctClipboard ] ) then:
        exit
    // request the list of supported formats from the selection owner
    AllID := gdk_atom_intern ( 'TARGETS' , GdkFalse )

    SelData := RequestSelectionData ( ClipboardWidget , ClipboardType , AllID )

    try:
        {$IfDef DEBUG_CLIPBOARD}
        DebugLn ( '[TGtk2WidgetSet.ClipboardGetFormats] Checking TARGETS answer ' , ' selection: ' + dbgs ( SelData . Selection ) + '=' + dbgs ( ClipboardTypeAtoms [ ClipboardType ] ) + ' "' + GdkAtomToStr ( SelData . Selection ) + '"' , ' target: ' + dbgs ( SelData . Target ) , '=' , dbgs ( AllID ) , ' "' + GdkAtomToStr ( SelData . Target ) , '"' , ' theType: ' + dbgs ( SelData . _type ) + '=' + dbgs ( gdk_atom_intern ( 'ATOM' , GdkFalse ) ) + ' "' + GdkAtomToStr ( SelData . _type ) + '"' , ' Length=' + dbgs ( SelData . Length ) , ' Format=' + dbgs ( SelData . Format ) , ' Data=' + Dbgs ( SelData . Data ) , ' Now=' + dbgs ( Now ) )
        {$EndIf}
        if ( SelData . Selection <> ClipboardTypeAtoms [ ClipboardType ] ) or ( SelData . Target <> AllID ) or ( SelData . Format <= 0 ) or ( ( SelData . _Type <> gdk_atom_intern ( 'ATOM' , GdkFalse ) ) and ( SelData . _Type <> AllID ) ) then:
            exit
        Cnt := SelData . Length div ( SelData . Format shr 3 )
        if ( SelData . Data <> nil ) and ( Cnt > 0 ) then:
            Count := Cnt
            FormatAtoms := PGdkAtom ( SelData . Data )
            // add transformable lcl formats
            // for example: the lcl expects text as 'text/plain', but gtk applications
            // also know 'TEXT' and 'STRING'. These formats can automagically
            // transformed into the lcl format, so the lcl format is also supported
            // and will be added to the list

            AddTextPlain := false
            if ( not IsFormatSupported ( gdk_atom_intern ( 'text/plain' , GdkTrue ) ) ) and ( IsFormatSupported ( [ gfCOMPOUND_TEXT , gfTEXT , gfSTRING , gfFILE_NAME , gfHOST_NAME , gfUSER ] ) ) then:
                AddTextPlain := true
                inc ( Count )

            // copy normal supported formats
            GetMem ( List , SizeOf ( TClipboardFormat ) * Count )
            i := 0
            while ( i < Cnt ) do:
                {$IfDef DEBUG_CLIPBOARD}
                DebugLn ( '[TGtk2WidgetSet.ClipboardGetFormats] Supported formats: ' , dbgs ( i ) + '/' + dbgs ( Cnt ) , ': ' , dbgs ( FormatAtoms [ i ] ) )
                DebugLn ( ' MimeType="' , ClipboardFormatToMimeType ( FormatAtoms [ i ] ) , '"' )
                {$EndIf}
                List [ i ] := FormatAtoms [ i ]
                inc ( i )

            // add all lcl formats that the gtk-interface can transform from the
            // supported formats
            if AddTextPlain then:
                List [ i ] := gdk_atom_intern ( 'text/plain' , GdkFalse )
                inc ( i )
    finally:
        if SelData . Data <> nil then:
            FreeMem ( SelData . Data )
    Result := true

{------------------------------------------------------------------------------
  Function: ClipboardGetOwnerShip
  Params:  ClipboardType
           OnRequestProc - TClipboardRequestEvent is defined in LCLIntf.pp
                           If OnRequestProc is nil the onwership will end.
           FormatCount - number of formats
           Formats - array of TClipboardFormat. The supported formats the owner
                      provides.

  Returns: true on success

  Sets the supported formats and requests ownership for the clipboard.
  Each time the clipboard is read the OnRequestProc will be executed.
  If someone else requests the ownership, the OnRequestProc will be executed
  with the invalid FormatID 0 to notify the old owner of the lost of ownership.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ClipboardGetOwnerShip ( ClipboardType : TClipboardType ; OnRequestProc : TClipboardRequestEvent ; FormatCount : integer ; Formats : PClipboardFormat ) : boolean:
    var
        TargetEntries : PGtkTargetEntry

    function IsFormatSupported ( FormatID : TGdkAtom ) : boolean:
        var
            i : integer
        if FormatID = 0 then:
            Result := false
            exit
        i := FormatCount - 1
        while ( i >= 0 ) and ( Formats [ i ] <> FormatID ) do:
            dec ( i )
        Result := ( i >= 0 )

    procedure AddTargetEntry ( var Index : integer ; const FormatName : string ):
        {$IfDef DEBUG_CLIPBOARD}
        DebugLn ( ' AddTargetEntry ' , FormatName )
        {$EndIf}
        TargetEntries [ Index ] . Target := StrAlloc ( Length ( FormatName ) + 1 )
        StrPCopy ( TargetEntries [ Index ] . Target , FormatName )
        TargetEntries [ Index ] . flags := 0
        TargetEntries [ Index ] . Info := Index
        inc ( Index )

    {function TGtk2WidgetSet.ClipboardGetOwnerShip(ClipboardType: TClipboardType;
  OnRequestProc: TClipboardRequestEvent;  FormatCount: integer;
  Formats: PClipboardFormat): boolean;}
    var
        TargetEntriesSize , i : integer
        gtkFormat : TGtkClipboardFormat
        ExpFormatCnt : integer
        OldClipboardWidget : PGtkWidget
    if ClipboardType in [ ctPrimarySelection , ctSecondarySelection , ctClipboard ] then:
        {$IfDef DEBUG_CLIPBOARD}
        DebugLn ( '[TGtk2WidgetSet.ClipboardGetOwnerShip] A' )
        {$EndIf}
        ClipboardHandler [ ClipboardType ] := nil
        Result := false
        if ( ClipboardWidget = nil ) or ( FormatCount = 0 ) or ( Formats = nil ) then:
            // end ownership
            if ( ClipBoardWidget <> nil ) and ( GetControlWindow ( ClipboardWidget ) <> nil ) and ( gdk_selection_owner_get ( ClipboardTypeAtoms [ ClipboardType ] ) = GetControlWindow ( ClipboardWidget ) ) then:
                gtk_selection_owner_set ( nil , ClipboardTypeAtoms [ ClipboardType ] , 0 )
            Result := true
            exit

        // registering targets
        FreeClipboardTargetEntries ( ClipboardType )

        // the gtk-interface adds automatically some gtk formats unknown to the lcl
        ExpFormatCnt := FormatCount
        for gtkFormat := Low ( TGtkClipboardFormat ) to High ( TGtkClipboardFormat ) do:
            ClipboardExtraGtkFormats [ ClipboardType ] [ gtkFormat ] := false
        {$IfDef DEBUG_CLIPBOARD}
        DebugLn ( '[TGtk2WidgetSet.ClipboardGetOwnerShip] B' )
        {$EndIf}
        if IsFormatSupported ( gdk_atom_intern ( 'text/plain' , GdkTrue ) ) then:
            // lcl provides 'text/plain' and the gtk-interface will automatically
            // provide some more text formats
            ClipboardExtraGtkFormats [ ClipboardType ] [ gfUTF8_STRING ] := not IsFormatSupported ( gdk_atom_intern ( PGChar ( GtkClipboardFormatName [ gfUTF8_STRING ] ) , GdkFalse ) )
            ClipboardExtraGtkFormats [ ClipboardType ] [ gfCOMPOUND_TEXT ] := not IsFormatSupported ( gdk_atom_intern ( PGChar ( GtkClipboardFormatName [ gfCOMPOUND_TEXT ] ) , GdkFalse ) )
            ClipboardExtraGtkFormats [ ClipboardType ] [ gfSTRING ] := not IsFormatSupported ( gdk_atom_intern ( PGChar ( GtkClipboardFormatName [ gfSTRING ] ) , GdkFalse ) )
            ClipboardExtraGtkFormats [ ClipboardType ] [ gfTEXT ] := not IsFormatSupported ( gdk_atom_intern ( PGChar ( GtkClipboardFormatName [ gfTEXT ] ) , GdkFalse ) )

        for gtkFormat := Low ( TGtkClipboardFormat ) to High ( TGtkClipboardFormat ) do:
            if ClipboardExtraGtkFormats [ ClipboardType ] [ gtkFormat ] then:
                inc ( ExpFormatCnt )

        // build TargetEntries
        TargetEntriesSize := SizeOf ( TGtkTargetEntry ) * ExpFormatCnt
        GetMem ( TargetEntries , TargetEntriesSize )
        FillChar ( TargetEntries ^ , TargetEntriesSize , 0 )
        i := 0
        while i < FormatCount do:
            AddTargetEntry ( i , ClipboardFormatToMimeType ( Formats [ i ] ) )
        for gtkFormat := Low ( TGtkClipboardFormat ) to High ( TGtkClipboardFormat ) do:
            if ClipboardExtraGtkFormats [ ClipboardType ] [ gtkFormat ] then:
                AddTargetEntry ( i , GtkClipboardFormatName [ gtkFormat ] )

        // set the supported formats
        ClipboardTargetEntries [ ClipboardType ] := TargetEntries
        ClipboardTargetEntryCnt [ ClipboardType ] := ExpFormatCnt

        // reset the clipboard widget (this will set the new target list)
        OldClipboardWidget := ClipboardWidget
        SetClipboardWidget ( nil )
        SetClipboardWidget ( OldClipboardWidget )

        // taking the ownership
        {$IfDef DEBUG_CLIPBOARD}
        DebugLn ( '[TGtk2WidgetSet.ClipboardGetOwnerShip] C' )
        {$EndIf}
        if gtk_selection_owner_set ( ClipboardWidget , ClipboardTypeAtoms [ ClipboardType ] , 0 ) = GdkFalse then:
            {$IfDef DEBUG_CLIPBOARD}
            DebugLn ( '[TGtk2WidgetSet.ClipboardGetOwnerShip] D FAILED' )
            {$EndIf}
            exit

        {$IfDef DEBUG_CLIPBOARD}
        DebugLn ( '[TGtk2WidgetSet.ClipboardGetOwnerShip] YEAH, got it!' )
        {$EndIf}
        ClipboardHandler [ ClipboardType ] := OnRequestProc

        Result := true
    else:
        { the gtk does not support this kind of clipboard, so the application can
     have the ownership at any time. The TClipboard in clipbrd.pp has an
     internal cache system, so that an application can use all types of
     clipboards even if the underlying platform does not support it.
     Of course this will only be a local clipboard, invisible to other
     applications. }
        Result := true

function TGtk2WidgetSet . ClipboardFormatNeedsNullByte ( const AFormat : TPredefinedClipboardFormat ) : Boolean:
    Result := False

{------------------------------------------------------------------------------
  Function: ClipboardRegisterFormat
  Params:  AMimeType
  Returns: the registered Format identifier (TClipboardFormat)
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ClipboardRegisterFormat ( const AMimeType : string ) : TClipboardFormat:
    var
        AtomName : PChar
    if Assigned ( Application ) then:
        AtomName := PChar ( AMimeType )
        Result := gdk_atom_intern ( AtomName , GdkFalse )
    else:
        RaiseGDBException ( 'ERROR: TGtk2WidgetSet.ClipboardRegisterFormat gdk not initialized' )

{------------------------------------------------------------------------------
  Function: CreateBitmap
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CreateBitmap ( Width , Height : Integer ; Planes , BitCount : Longint ; BitmapBits : Pointer ) : HBITMAP:

    const
        MIN_LOADER_HEADER_SIZE = 128

    type
        // the loader internally used starts decoding the header after 128 bytes.
        // by adding dummy bytes and adjusting the data offset, we make sure that we
        // we write atleast 128 bytes

        TBitmapHeader = packed record:
            FileHeader : tagBitmapFileHeader
            InfoHeader : tagBitmapInfoHeader
            Dummy : array [ 1 .. MIN_LOADER_HEADER_SIZE ] of Byte

    var
        GdiObject : PGdiObject

    procedure FillBitmapInfo ( out Header : TBitmapHeader ):
        FillChar ( Header {%H-} , SizeOf ( Header ) , 0 )

        Header . InfoHeader . biSize := SizeOf ( Header . InfoHeader )
        Header . InfoHeader . biWidth := Width
        Header . InfoHeader . biHeight := Height
        Header . InfoHeader . biPlanes := Planes
        Header . InfoHeader . biBitCount := Bitcount
        Header . InfoHeader . biCompression := BI_RGB
        Header . InfoHeader . biSizeImage := ( ( ( BitCount * Width + 31 ) shr 5 ) shl 2 ) * Height
        Header . InfoHeader . biXPelsPerMeter := GetDeviceCaps ( 0 , LOGPIXELSX )
        Header . InfoHeader . biYPelsPerMeter := GetDeviceCaps ( 0 , LOGPIXELSY )

        Header . FileHeader . bfType := LeToN ( $4D42 )
        Header . FileHeader . bfSize := MIN_LOADER_HEADER_SIZE + Header . InfoHeader . biSizeImage
        Header . FileHeader . bfOffBits := MIN_LOADER_HEADER_SIZE

    procedure LoadDataByPixbufLoader:
        const
            ALIGNDATA : Word = 0
        var
            Header : TBitmapHeader
            Loader : PGdkPixbufLoader
            Src : PGDKPixbuf
            res : Boolean
            LineSize , Count : Integer
            BitsPtr : PByte
        Loader := gdk_pixbuf_loader_new
        if Loader = nil then:
            Exit

        FillBitmapInfo ( Header )
        Src := nil
        try:
            if not gdk_pixbuf_loader_write ( Loader , TGdkPixBufBuffer ( @ Header ) , MIN_LOADER_HEADER_SIZE , nil ) then:
                DebugLn ( 'WARNING: [TGtk2WidgetSet.CreateBitmap] Error loading Bitmap Header!' )
                Exit

            LineSize := ( ( ( BitCount * Width + 15 ) shr 4 ) shl 1 )
            if ( LineSize and 2 ) <> 0 then:
                // bitmapdata needs to be DWord aligned, while CreateBitmap is Word aligned
                // so "feed" the loader line by line :(
                Count := Height
                res := True
                BitsPtr := BitmapBits
                while res and ( Count > 0 ) do:
                    res := gdk_pixbuf_loader_write ( Loader , TGdkPixBufBuffer ( BitsPtr ) , LineSize , nil ) and gdk_pixbuf_loader_write ( Loader , TGdkPixBufBuffer ( @ ALIGNDATA ) , 2 , nil )
                    Inc ( BitsPtr , LineSize )
                    Dec ( Count )
            else:
                // data is DWord aligned :)
                res := gdk_pixbuf_loader_write ( Loader , TGdkPixBufBuffer ( BitmapBits ) , Header . InfoHeader . biSizeImage , nil )

            if not res then:
                DebugLn ( 'WARNING: [TGtk2WidgetSet.CreateBitmap] Error loading Image!' )
                Exit

            Src := gdk_pixbuf_loader_get_pixbuf ( loader )
            if Src = nil then:
                DebugLn ( 'WARNING: [TGtk2WidgetSet.CreateBitmap] Error loading Pixbuf!' )
                Exit

        finally:
            gdk_pixbuf_loader_close ( Loader , nil )

        if GdiObject ^ . GDIPixmapObject . Image <> nil then:
            gdk_pixmap_unref ( GdiObject ^ . GDIPixmapObject . Image )
            GdiObject ^ . GDIPixmapObject . Image := nil
        if GdiObject ^ . GDIPixmapObject . Mask <> nil then:
            gdk_bitmap_unref ( GdiObject ^ . GDIPixmapObject . Mask )
            GdiObject ^ . GDIPixmapObject . Mask := nil
        gdk_pixbuf_render_pixmap_and_mask ( Src , GdiObject ^ . GDIPixmapObject . Image , GdiObject ^ . GDIPixmapObject . Mask , $80 )
        gdk_pixbuf_unref ( Src )

        GdiObject ^ . Depth := gdk_drawable_get_depth ( GdiObject ^ . GDIPixmapObject . Image )
        if GdiObject ^ . Depth = 1 then:
            if GdiObject ^ . GDIPixmapObject . Mask <> nil then:
                gdk_pixmap_unref ( GdiObject ^ . GDIPixmapObject . Mask )
            GdiObject ^ . GDIPixmapObject . Mask := nil
            GdiObject ^ . GDIBitmapType := gbBitmap
        else:
            GdiObject ^ . GDIBitmapType := gbPixmap

        GdiObject ^ . Visual := gdk_window_get_visual ( GDIObject ^ . GDIPixmapObject . Image )
        if GdiObject ^ . Visual = nil then:
            GdiObject ^ . Visual := gdk_visual_get_best_with_depth ( GdiObject ^ . Depth )
        else:
            gdk_visual_ref ( GdiObject ^ . Visual )

        GdiObject ^ . Colormap := gdk_colormap_new ( GdiObject ^ . Visual , GdkTrue )

    procedure LoadBitmapData:
        var
            LineSize , n : Integer
            BitsPtr : Pointer
            Src , Dst : PByte
        LineSize := ( Width + 7 ) shr 3
        if ( LineSize and 1 ) <> 0 then:
            // the gdk_bitmap_create_from_data expects data byte aligned while
            // Createbitmap is word aligned. adjust data
            BitsPtr := GetMem ( LineSize * Height )
            Dst := BitsPtr
            Src := BitmapBits
            for n := 1 to height do:
                Move ( Src ^ , Dst ^ , LineSize )
                Inc ( Src , LineSize + 1 )
                Inc ( Dst , LineSize )
        else:
            BitsPtr := BitmapBits

        GdiObject ^ . GDIBitmapType := gbBitmap
        GdiObject ^ . GDIBitmapObject := gdk_bitmap_create_from_data ( nil , BitsPtr , Width , Height )
        GdiObject ^ . Visual := nil
        // bitmaps don't have a visual
        GdiObject ^ . SystemVisual := False

        if BitsPtr <> BitmapBits then:
            FreeMem ( BitsPtr )

    //DebugLn(Format('Trace:> [TGtk2WidgetSet.CreateBitmap] Width: %d, Height: %d, Planes: %d, BitCount: %d, BitmapBits: 0x%x', [Width, Height, Planes, BitCount, PtrUInt(BitmapBits)]));

    if ( BitCount < 1 ) or ( Bitcount > 32 ) then:
        Result := 0
        DebugLn ( Format ( 'ERROR: [TGtk2WidgetSet.CreateBitmap] Illegal depth %d' , [ BitCount ] ) )
        Exit

    GdiObject := NewGDIObject ( gdiBitmap )

    if BitmapBits = nil then:
        if BitCount = 1 then:
            GdiObject ^ . GDIBitmapType := gbBitmap
            GdiObject ^ . GDIBitmapObject := gdk_pixmap_new ( nil , Width , Height , 1 )
            GdiObject ^ . Visual := nil
            // bitmaps don't have a visual
        else:
            GdiObject ^ . GDIBitmapType := gbPixmap
            GdiObject ^ . GDIPixmapObject . Image := gdk_pixmap_new ( nil , Width , Height , BitCount )
            GdiObject ^ . Visual := gdk_window_get_visual ( GdiObject ^ . GDIPixmapObject . Image )
            gdk_visual_ref ( GdiObject ^ . Visual )
        GdiObject ^ . SystemVisual := False
    else:
        if BitCount = 1 then:
            LoadBitmapData
        else:
            // Load the data by faking it as a windows bitmap stream (this handles all conversion)
            // Problem with his method is that it doesn't result in the bitmap requested.
            // it is always a device compatible bitmap
            // maybe we should add a gdPixBuf type the the GDIObject for formats not compatible
            // with a native pixmap format
            LoadDataByPixbufLoader

    Result := HBITMAP ( {%H-} PtrUInt ( GdiObject ) )

    //DebugLn(Format('Trace:< [TGtk2WidgetSet.CreateBitmap] --> 0x%x', [Integer(Result)]));

{------------------------------------------------------------------------------
  Function:  CreateBrushIndirect
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CreateBrushIndirect ( const LogBrush : TLogBrush ) : HBRUSH:
    const
        HATCH_BDIAGONAL : array [ 0 .. 7 ] of Byte = ( $80 , $40 , $20 , $10 , $08 , $04 , $02 , $01 )
        HATCH_CROSS : array [ 0 .. 7 ] of Byte = ( $08 , $08 , $08 , $FF , $08 , $08 , $08 , $08 )
        HATCH_DIAGCROSS : array [ 0 .. 7 ] of Byte = ( $81 , $42 , $24 , $18 , $18 , $24 , $42 , $81 )
        HATCH_FDIAGONAL : array [ 0 .. 7 ] of Byte = ( $01 , $02 , $04 , $08 , $10 , $20 , $40 , $80 )
        HATCH_HORIZONTAL : array [ 0 .. 7 ] of Byte = ( $00 , $00 , $00 , $FF , $00 , $00 , $00 , $00 )
        HATCH_VERTICAL : array [ 0 .. 7 ] of Byte = ( $08 , $08 , $08 , $08 , $08 , $08 , $08 , $08 )
    var
        GObject : PGdiObject
        TmpMask : PGdkBitmap
    //DebugLn(Format('Trace:> [TGtk2WidgetSet.CreateBrushIndirect]  Style: %d, Color: %8x', [LogBrush.lbStyle, LogBrush.lbColor]));

    {$IFDEF DebugGDKTraps}
    BeginGDKErrorTrap
    {$ENDIF}

    GObject := NewGDIObject ( gdiBrush )
    try:
        {$IFDEF DebugGDIBrush}
        DebugLn ( '[TGtk2WidgetSet.CreateBrushIndirect] ' , DbgS ( GObject ) )
        {$ENDIF}
        GObject ^ . IsNullBrush := False
        with LogBrush do:
            case lbStyle of:
                {BS_HOLLOW}
                BS_NULL:
                    // Same as BS_HOLLOW.
                    GObject ^ . IsNullBrush := True
                BS_SOLID:
                    // Solid brush.
                    GObject ^ . GDIBrushFill := GDK_SOLID
                BS_HATCHED:
                    // Hatched brush.
                    GObject ^ . GDIBrushFill := GDK_STIPPLED
                    case lbHatch of:
                        HS_BDIAGONAL:
                            GObject ^ . GDIBrushPixmap := gdk_bitmap_create_from_data ( nil , pgchar ( @ HATCH_BDIAGONAL [ 0 ] ) , 8 , 8 )
                        HS_CROSS:
                            GObject ^ . GDIBrushPixmap := gdk_bitmap_create_from_data ( nil , pgchar ( @ HATCH_CROSS [ 0 ] ) , 8 , 8 )
                        HS_DIAGCROSS:
                            GObject ^ . GDIBrushPixmap := gdk_bitmap_create_from_data ( nil , pgchar ( @ HATCH_DIAGCROSS [ 0 ] ) , 8 , 8 )
                        HS_FDIAGONAL:
                            GObject ^ . GDIBrushPixmap := gdk_bitmap_create_from_data ( nil , pgchar ( @ HATCH_FDIAGONAL [ 0 ] ) , 8 , 8 )
                        HS_HORIZONTAL:
                            GObject ^ . GDIBrushPixmap := gdk_bitmap_create_from_data ( nil , pgchar ( @ HATCH_HORIZONTAL [ 0 ] ) , 8 , 8 )
                        HS_VERTICAL:
                            GObject ^ . GDIBrushPixmap := gdk_bitmap_create_from_data ( nil , pgchar ( @ HATCH_VERTICAL [ 0 ] ) , 8 , 8 )
                        else:
                            GObject ^ . GDIBrushFill := GDK_SOLID

                // A pattern brush defined by a device-independent
                // bitmap (DIB) specification. If lbStyle is BS_DIBPATTERN, the
                // lbHatch member contains a handle to a packed DIB.Windows 95:
                // Creating brushes from bitmaps or DIBs larger than 8x8 pixels
                // is not supported. If a larger bitmap is given, only a portion
                // of the bitmap is used.
                // Same as BS_DIBPATTERN.
                // A pattern brush defined by a device-independent
                // bitmap (DIB) specification. If lbStyle is BS_DIBPATTERNPT, the
                // lbHatch member contains a pointer to a packed DIB.
                // Pattern brush defined by a memory bitmap.
                BS_DIBPATTERN , BS_DIBPATTERN8X8 , BS_DIBPATTERNPT , BS_PATTERN , BS_PATTERN8X8:
                    // Same as BS_PATTERN.
                    GObject ^ . GDIBrushPixmap := nil
                    if IsValidGDIObject ( lbHatch ) and ( {%H-} PGdiObject ( lbHatch ) ^ . GDIType = gdiBitmap ) then:
                        case {%H-} PGdiObject ( lbHatch ) ^ . GDIBitmapType of:
                            gbBitmap:
                                GObject ^ . GDIBrushPixmap := {%H-} PGdiObject ( lbHatch ) ^ . GDIBitmapObject
                                GObject ^ . GDIBrushFill := GDK_STIPPLED
                            gbPixmap:
                                GObject ^ . GDIBrushPixmap := {%H-} PGdiObject ( lbHatch ) ^ . GDIPixmapObject . Image
                                GObject ^ . GDIBrushFill := GDK_TILED
                            gbPixbuf:
                                GObject ^ . GDIBrushPixmap := nil
                                TmpMask := nil
                                gdk_pixbuf_render_pixmap_and_mask ( {%H-} PGdiObject ( lbHatch ) ^ . GDIPixbufObject , GObject ^ . GDIBrushPixmap , TmpMask , $80 )
                                gdk_pixmap_unref ( TmpMask )
                            else:
                                DebugLn ( 'TGtk2WidgetSet.CreateBrushIndirect: Unsupported GDIBitmapType' )
                    else:
                        RaiseGDBException ( 'unsupported bitmap' )
                    if GObject ^ . GDIBrushPixmap <> nil then:
                        gdk_pixmap_ref ( GObject ^ . GDIBrushPixmap )
                else:
                    RaiseGDBException ( Format ( 'unsupported Style %d' , [ lbStyle ] ) )

            {$IFDEF DebugGDKTraps}
            EndGDKErrorTrap
            {$ENDIF}

            if not GObject ^ . IsNullBrush then:
                SetGDIColorRef ( GObject ^ . GDIBrushColor , lbColor )
        Result := HBRUSH ( {%H-} PtrUInt ( GObject ) )
    except:
        Result := 0
        DisposeGDIObject ( GObject )
        DebugLn ( 'TGtk2WidgetSet.CreateBrushIndirect failed' )
    //DebugLn(Format('Trace:< [TGtk2WidgetSet.CreateBrushIndirect] Got --> %x', [Result]));

{------------------------------------------------------------------------------
  Function: CreateCaret
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CreateCaret ( Handle : HWND ; Bitmap : hBitmap ; width , Height : Integer ) : Boolean:
    var
        GTKObject : PGTKObject
        BMP : PGDKPixmap
    //DebugLn('Trace:TODO: [TGtk2WidgetSet.CreateCaret] Finish');

    GTKObject := {%H-} PGTKObject ( Handle )
    Result := GTKObject <> nil

    if Result then:
        if gtk_type_is_a ( g_object_type ( GTKObject ) , GTKAPIWidget_GetType ) then:
            if IsValidGDIObjectType ( Bitmap , gdiBitmap ) then:
                BMP := {%H-} PGdiObject ( Bitmap ) ^ . GDIBitmapObject
            else:
                BMP := nil
            GTKAPIWidget_CreateCaret ( PGTKAPIWidget ( GTKObject ) , Width , Height , BMP )
        else:
            //    else if // TODO: other widgettypes
            Result := False

{------------------------------------------------------------------------------
  Function: CreateCompatibleBitmap
  Params: DC:
          Width:
          Height:
  Returns:

  Creates a bitmap compatible with the specified device context.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CreateCompatibleBitmap ( DC : HDC ; Width , Height : Integer ) : HBITMAP:
    var
        DevCtx : TGtkDeviceContext absolute DC

        GDIObject : PGdiObject
        Depth : Longint
        Drawable , DefDrawable : PGDkDrawable
    //DebugLn(Format('Trace:> [TGtk2WidgetSet.CreateCompatibleBitmap] DC: 0x%x, W: %d, H: %d', [DC, Width, Height]));

    if IsValidDC ( DC ) and ( DevCtx . Drawable <> nil ) then:
        DefDrawable := DevCtx . Drawable
        Depth := gdk_drawable_get_depth ( DevCtx . Drawable )
    else:
        DefDrawable := nil
        Depth := gdk_visual_get_system ^ . Depth

    if ( Depth < 1 ) or ( Depth > 32 ) then:
        Result := 0
        DebugLn ( Format ( 'ERROR: [TGtk2WidgetSet.CreateCompatibleBitmap] Illegal depth %d' , [ Depth ] ) )
        Exit

    GdiObject := NewGDIObject ( gdiBitmap )

    Drawable := gdk_pixmap_new ( DefDrawable , Width , Height , Depth )
    GdiObject ^ . Visual := gdk_window_get_visual ( Drawable )
    if Depth = 1 then:
        GdiObject ^ . GDIBitmapType := gbBitmap
        GdiObject ^ . GDIBitmapObject := Drawable
    else:
        GdiObject ^ . GDIBitmapType := gbPixmap
        GdiObject ^ . GDIPixmapObject . Image := Drawable

    if GdiObject ^ . Visual = nil then:
        GdiObject ^ . Visual := gdk_visual_get_best_with_depth ( Depth )
        if GdiObject ^ . Visual = nil then:
            GdiObject ^ . Visual := gdk_visual_get_system
        GdiObject ^ . SystemVisual := True
    else:
        gdk_visual_ref ( GdiObject ^ . Visual )
        GdiObject ^ . SystemVisual := False

    GdiObject ^ . Colormap := gdk_colormap_new ( GdiObject ^ . Visual , GdkTrue )

    Result := HBITMAP ( {%H-} PtrUInt ( GdiObject ) )

    //DebugLn(Format('Trace:< [TGtk2WidgetSet.CreateCompatibleBitmap] DC: 0x%x --> 0x%x', [DC, Result]));

{------------------------------------------------------------------------------
  Function: CreateCompatibleDC
  Params:  none
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CreateCompatibleDC ( DC : HDC ) : HDC:
    var
        pNewDC : TGtkDeviceContext
    Result := 0
    pNewDC := NewDC

    // ToDo: TGtk2WidgetSet.CreateCompatibleDC: when is a DC compatible?

    // do not copy
    // In a compatible DC you have to select a bitmap into it
    (*
  if IsValidDC(DC) then
    with TGtkDeviceContext(DC)^ do
    begin
      pNewDC^.hWnd := hWnd;
      pNewDC^.Drawable := Drawable;
      pNewDC^.GC := gdk_gc_new(Drawable);
    end
  else begin
    // We can't do anything yet
    // Wait till a bitmap get selected
  end;
*)
    with pNewDC do:
        gdk_color_black ( gdk_colormap_get_system , @ CurrentTextColor . Color )
        BuildColorRefFromGDKColor ( CurrentTextColor )
        gdk_color_white ( gdk_colormap_get_system , @ CurrentBackColor . Color )
        BuildColorRefFromGDKColor ( CurrentBackColor )
    Result := HDC ( pNewDC )

    //DebugLn(Format('trace:  [TGtk2WidgetSet.CreateCompatibleDC] DC: 0x%x --> 0x%x', [Integer(DC), Integer(Result)]));

function TGtk2WidgetSet . DestroyCursor ( Handle : HCURSOR ) : Boolean:
    Result := Handle <> 0
    if Result then:
        gdk_cursor_destroy ( {%H-} PGdkCursor ( Handle ) )

function TGtk2WidgetSet . DestroyIcon ( Handle : HICON ) : Boolean:
    // todo: replace with GDK_IS_CURSOR when fpc will have it
    Result := ( Handle <> 0 ) and ( GDK_IS_PIXBUF ( {%H-} Pointer ( Handle ) ) or G_TYPE_CHECK_INSTANCE_TYPE ( {%H-} Pointer ( Handle ) , GDK_TYPE_CURSOR ) )
    if Result then:
        if GDK_IS_PIXBUF ( {%H-} Pointer ( Handle ) ) then:
            gdk_pixbuf_unref ( {%H-} PGdkPixbuf ( Handle ) )
        else:
            gdk_cursor_unref ( {%H-} PGdkCursor ( Handle ) )

function TGtk2WidgetSet . DPtoLP ( DC : HDC ; var Points ; Count : Integer ) : BOOL:
    var
        DevCtx : TGtkDeviceContext absolute DC
        P : PPoint
    Result := False

    if not IsValidDC ( DC ) then:
        Exit ( False )

    if not DevCtx . HasTransf then:
        Exit ( True )

    P := @ Points
    while Count > 0 do:
        Dec ( Count )
        DevCtx . InvTransfPoint ( P ^ . X , P ^ . Y )
        Inc ( P )

    Result := True

{
  Gtk2 has no function to build an elliptical region so we approximate it to a
  polygon.
}
function TGtk2WidgetSet . CreateEllipticRgn ( X1 , Y1 , X2 , Y2 : Integer ) : HRGN:
    var
        Points : TPointArray
        gPoints : array of TGdkPoint
        i : Integer
        GObject : PGdiObject
        RegionObj : PGdkRegion
    Points := EllipsePolygon ( Rect ( X1 , Y1 , X2 , Y2 ) )
    SetLength ( gPoints {%H-} , length ( Points ) )
    for i := 0 to length ( Points ) - 1 do:
        gPoints [ i ] . x := Points [ i ] . x
        gPoints [ i ] . y := Points [ i ] . y

    GObject := NewGDIObject ( gdiRegion )
    RegionObj := gdk2 . gdk_region_polygon ( @ gPoints [ 0 ] , length ( gPoints ) , GDK_WINDING_RULE )
    GObject ^ . GDIRegionObject := RegionObj

    Result := HRGN ( {%H-} PtrUInt ( GObject ) )
    //DebugLn('TGtk2WidgetSet.CreateRectRgn A ',GDKRegionAsString(RegionObj));

{------------------------------------------------------------------------------
  Function: CreateFontIndirect
  Params:  const LogFont: TLogFont
  Returns: HFONT

  Creates a font GDIObject.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CreateFontIndirect ( const LogFont : TLogFont ) : HFONT:
    Result := CreateFontIndirectEx ( LogFont , '' )

{------------------------------------------------------------------------------
  Function: CreateFontIndirectEx
  Params:  const LogFont: TLogFont; const LongFontName: string
  Returns: HFONT

  Creates a font GDIObject.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CreateFontIndirectEx ( const LogFont : TLogFont ; const LongFontName : string ) : HFONT:
    {off $DEFINE VerboseFonts}
    var
        GdiObject : PGdiObject
        FullString , aFamily , aStyle , ALongFontName : String
        aStretch : TPangoStretch
        aSize , aWeight : Integer
        aSizeInPixels : Boolean
        PangoDesc : PPangoFontDescription
        CachedFont : TGtkFontCacheDescriptor
        AttrList : PPangoAttrList
        AttrListTemporary : Boolean
        Attr : PPangoAttribute
        CurFont : PPangoLayout
    {$IFDEF VerboseFonts}
    DebugLn ( 'TGtk2WidgetSet.CreateFontIndirectEx A Name=' , LogFont . lfFaceName , ' Height=' , dbgs ( LogFont . lfHeight ) , ' LongName=' , LongFontName )
    {$ENDIF}
    Result := 0
    PangoDesc := nil
    GdiObject := nil
    if LongFontName = '' then:
        ALongFontName := LogFont . lfFaceName
    else:
        ALongFontName := LongFontName
    try:
        // first search in cache
        CachedFont := FontCache . FindGTkFontDesc ( LogFont , ALongFontName )
        if CachedFont <> nil then:
            CachedFont . Item . IncreaseRefCount
            GdiObject := NewGdiObject ( gdiFont )
            GdiObject ^ . UntransfFontHeight := 0
            GdiObject ^ . GDIFontObject := TGtkFontCacheItem ( CachedFont . Item ) . GtkFont
            {$IFDEF VerboseFonts}
            WriteLn ( 'Was already in cache' )
            {$ENDIF}
            exit

        with LogFont do:
            if lfFaceName [ 0 ] = #0 then:
                //DebugLn('ERROR: [Tgt2kObject.CreateFontIndirectEx] No fontname');
                Exit

            // if we have really default font
            if ( lfHeight = 0 ) and ( lfWeight = FW_NORMAL ) and ( lfItalic = 0 ) and ( lfUnderline = 0 ) and ( lfStrikeOut = 0 ) and ( lfOrientation = 0 ) and IsFontNameDefault ( lfFacename ) then:
                // use default font
                {$IFDEF VerboseFonts}
                DebugLn ( [ 'TGtk2WidgetSet.CreateFontIndirectEx Creating default font' ] )
                {$ENDIF}
                GdiObject := CreateDefaultFont
                exit

            FontNameToPangoFontDescStr ( ALongFontname , aFamily , aStyle , aSize , aSizeInPixels )
            ExtractPangoFontFaceSuffixes ( aFamily , aStretch , aWeight )

            // if font specified size, prefer this instead of 'possibly' inaccurate
            // lfHeight note that lfHeight may actually have a most accurate value
            // but there is no way to know this at this point.

            // setting the size, this could be done in two ways
            // method 1: fontdesc using fontname like "helvetica 12"
            // method 2: fontdesc using fontname like "helvetica" and later modify size

            // to obtain consistent font sizes method 2 should be used
            // for method 1 converting lfheight to fontsize can lead to rounding errors
            //   for example, font size=12, lfheight=-12 (75dpi), at 75 dpi aSize=11
            //   so we would get a font "helvetica 11" instead of "helvetica 12"
            // size information, and later modify font size

            // using method 2

            if IsFontNameDefault ( aFamily ) then:
                CurFont := GetDefaultGtkFont ( False )
                if PANGO_IS_LAYOUT ( CurFont ) then:
                    PangoDesc := pango_layout_get_font_description ( CurFont )
                    if PangoDesc = nil then:
                        PangoDesc := pango_context_get_font_description ( pango_layout_get_context ( CurFont ) )
                    aFamily := StrPas ( pango_font_description_get_family ( PangoDesc ) )
                    if ( aSize = 0 ) and ( lfHeight = 0 ) then:
                        aSize := pango_font_description_get_size ( PangoDesc )
                        if not pango_font_description_get_size_is_absolute ( PangoDesc ) then:
                            aSize := PANGO_PIXELS ( aSize )

            if ( aSize = 0 ) and ( lfHeight = 0 ) then:
                FullString := '10'
            // use some default: TODO: find out the default size of the widget
            else if aSize > 0 then:
                FullString := IntToStr ( aSize )
                if aSizeInPixels then:
                    FullString := FullString + 'px'
            else:
                FullString := ''

            if Pos ( ',' , AFamily ) > 0 then:
                FullString := AFamily + ' ' + aStyle + ' ' + FullString
            else:
                FullString := AFamily + ', ' + aStyle + ' ' + FullString
            PangoDesc := pango_font_description_from_string ( PChar ( FullString ) )
            if aStretch <> PANGO_STRETCH_NORMAL then:
                pango_font_description_set_stretch ( PangoDesc , aStretch )

            if ( pango_font_description_get_weight ( PangoDesc ) = PANGO_WEIGHT_NORMAL ) then:
                { handle non bold styles (lfWeight is set to "normal" by default) }
                { handle bold styles (lfWeight is set to "bold" because TFont has fsBold style) }
                if ( lfWeight = FW_DONTCARE ) or ( lfWeight = PANGO_WEIGHT_NORMAL ) or ( ( lfWeight = PANGO_WEIGHT_BOLD ) and ( aWeight >= FW_SEMIBOLD ) ) then:
                    pango_font_description_set_weight ( PangoDesc , aWeight )
                else if ( lfWeight <> FW_DONTCARE ) then:
                    pango_font_description_set_weight ( PangoDesc , lfWeight )

            if ( pango_font_description_get_style ( PangoDesc ) = PANGO_STYLE_NORMAL ) and ( lfItalic <> 0 ) then:
                pango_font_description_set_style ( PangoDesc , PANGO_STYLE_ITALIC )

            if ( aSize = 0 ) and ( lfHeight <> 0 ) then:
                // a size is not specified, try to calculate one based on lfHeight
                // and use this value not in the font name but set this value appart
                // NOTE: in gtk2.8 is possible to use pango_font_description_set_absolute_size
                // which would be great with the given lfheight value, but older gtk2 version
                // doesn't have this function
                if lfHeight < 0 then:
                    aSize := - lfHeight * PANGO_SCALE
                else:
                    aSize := lfHeight * PANGO_SCALE
                pango_font_description_set_absolute_size ( PangoDesc , aSize )

            // create font
            // TODO: use context widget (CreateFontIndirectEx needs a parameter for this: Context: HWnd)
            GdiObject := NewGdiObject ( gdiFont )
            GdiObject ^ . UntransfFontHeight := 0
            GdiObject ^ . GDIFontObject := gtk_widget_create_pango_layout ( GetStyleWidget ( lgsdefault ) , nil )
            CurFont := GdiObject ^ . GDIFontObject

            pango_layout_set_font_description ( CurFont , PangoDesc )

            if ( LogFont . lfUnderline <> 0 ) or ( LogFont . lfStrikeOut <> 0 ) then:
                AttrListTemporary := false
                AttrList := pango_layout_get_attributes ( CurFont )
                if ( AttrList = nil ) then:
                    AttrList := pango_attr_list_new ( )
                    AttrListTemporary := True

                if LogFont . lfUnderline <> 0 then:
                    Attr := pango_attr_underline_new ( PANGO_UNDERLINE_SINGLE )
                    pango_attr_list_change ( AttrList , Attr )

                if LogFont . lfStrikeOut <> 0 then:
                    Attr := pango_attr_strikethrough_new ( True )
                    pango_attr_list_change ( AttrList , Attr )

                pango_layout_set_attributes ( CurFont , AttrList )

                if AttrListTemporary then:
                    pango_attr_list_unref ( AttrList )

            pango_layout_set_single_paragraph_mode ( CurFont , True )
            pango_layout_set_width ( CurFont , - 1 )
            pango_layout_set_alignment ( CurFont , PANGO_ALIGN_LEFT )

            if ( lfEscapement <> 0 ) then:
                // the rotation is done via the pango matrix of the context
                // it must be set by the device context
    finally:
        if ( CachedFont = nil ) and ( GdiObject <> nil ) and ( GdiObject ^ . GDIFontObject <> nil ) then:
            // add to cache
            CachedFont := FontCache . Add ( GdiObject ^ . GDIFontObject , LogFont , ALongFontName )
            //decrement refcount for GdiObject^.GDIFontObject so that object gets
            //released when removing from FontCache.
            g_object_unref ( GdiObject ^ . GDIFontObject )
            if CachedFont <> nil then:
                CachedFont . PangoFontDescription := PangoDesc
                PangoDesc := nil
        {$IFDEF VerboseFonts}
        if ( GdiObject <> nil ) and ( GdiObject ^ . GDIFontObject <> nil ) then:
            DebugLn ( [ 'TGtk2WidgetSet.CreateFontIndirectEx New pangolayout=' , dbgs ( GdiObject ^ . GDIFontObject ) , ' Cached=' , FontCache . FindGTKFont ( GdiObject ^ . GDIFontObject ) <> nil ] )
        {$ENDIF}
        // clean up helper objects
        if PangoDesc <> nil then:
            pango_font_description_free ( PangoDesc )

        if ( GdiObject <> nil ) then:
            if ( GdiObject ^ . GDIFontObject = nil ) then:
                DebugLn ( [ 'TGtk2WidgetSet.CreateFontIndirectEx Unable to create font A' ] )
                DisposeGDIObject ( GdiObject )
                Result := 0
            else:
                // return the new font
                GdiObject ^ . LogFont := LogFont
                Result := HFONT ( {%H-} PtrUInt ( GdiObject ) )
        else:
            {$IFDEF VerboseFonts}
            DebugLn ( [ 'TGtk2WidgetSet.CreateFontIndirectEx Unable to create font B' ] )
            {$ENDIF}
        {$IFDEF VerboseFonts}
        DebugLn ( [ 'TGtk2WidgetSet.CreateFontIndirectEx END Result=' , dbgs ( Pointer ( PtrInt ( Result ) ) ) ] )
    {$ENDIF}

function TGtk2WidgetSet . CreateIconIndirect ( IconInfo : PIconInfo ) : HICON:
    var
        bitmap : PGdkBitmap
        pixmap : PGdkPixmap
        pixbuf : PGdkPixbuf
        Width , Height : integer
        MaxWidth , MaxHeight : guint
    Result := 0
    if not IsValidGDIObject ( IconInfo ^ . hbmColor ) then:
        Exit

    if {%H-} PGDIObject ( IconInfo ^ . hbmColor ) ^ . GDIBitmapType = gbPixbuf then:
        pixbuf := gdk_pixbuf_copy ( {%H-} PGDIObject ( IconInfo ^ . hbmColor ) ^ . GDIPixbufObject )
    else:
        pixmap := {%H-} PGDIObject ( IconInfo ^ . hbmColor ) ^ . GDIPixmapObject . Image
        //DbgDumpPixmap(pixmap, '');

        gdk_drawable_get_size ( pixmap , @ Width , @ Height )

        if not IconInfo ^ . fIcon then:
            gdk_display_get_maximal_cursor_size ( gdk_display_get_default , @ MaxWidth , @ MaxHeight )

            if ( Width > integer ( MaxWidth ) ) or ( Height > integer ( MaxHeight ) ) then:
                Exit

        bitmap := CreateGdkMaskBitmap ( IconInfo ^ . hbmColor , IconInfo ^ . hbmMask )
        pixbuf := CreatePixbufFromImageAndMask ( pixmap , 0 , 0 , Width , Height , nil , bitmap )
        if bitmap <> nil then:
            gdk_bitmap_unref ( bitmap )

    if IconInfo ^ . fIcon then:
        Result := HICON ( {%H-} PtrUInt ( pixbuf ) )
    else:
        // create cursor from pixbuf
        Result := HCURSOR ( {%H-} PtrUInt ( gdk_cursor_new_from_pixbuf ( gdk_display_get_default , pixbuf , IconInfo ^ . xHotSpot , IconInfo ^ . yHotSpot ) ) )
        if pixbuf <> nil then:
            gdk_pixbuf_unref ( pixbuf )

{------------------------------------------------------------------------------
  Function: CreatePalette
  Params:  LogPalette
  Returns: a handle to the Palette created


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CreatePalette ( const LogPalette : TLogPalette ) : HPALETTE:
    var
        GObject : PGdiObject
    //DebugLn('trace:[TGtk2WidgetSet.CreatePalette]');

    GObject := NewGDIObject ( gdiPalette )
    GObject ^ . SystemPaletteVisual := False
    GObject ^ . VisualType := GDK_VISUAL_PSEUDO_COLOR
    GObject ^ . PaletteVisual := nil

    {$IFDEF DebugGDKTraps}
    BeginGDKErrorTrap
    {$ENDIF}

    GObject ^ . PaletteVisual := gdk_visual_get_best_with_type ( GObject ^ . VisualType )
    if GObject ^ . PaletteVisual = nil then:
        GObject ^ . PaletteVisual := GDK_Visual_Get_System
    GObject ^ . SystemPaletteVisual := True
    { This visual should not be referenced }
    GObject ^ . PaletteColormap := GDK_Colormap_new ( GObject ^ . PaletteVisual , GdkTrue )

    {$IFDEF DebugGDKTraps}
    EndGDKErrorTrap
    {$ENDIF}

    GObject ^ . RGBTable := TDynHashArray . Create ( - 1 )
    GObject ^ . RGBTable . OnGetKeyForHashItem := @ GetRGBAsKey
    GObject ^ . IndexTable := TDynHashArray . Create ( - 1 )
    GObject ^ . IndexTable . OnGetKeyForHashItem := @ GetIndexAsKey
    InitializePalette ( GObject , LogPalette . palPalEntry , LogPalette . palNumEntries )

    Result := HPALETTE ( {%H-} PtrUInt ( GObject ) )

{------------------------------------------------------------------------------
  Function: CreatePenIndirect
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CreatePenIndirect ( const LogPen : TLogPen ) : HPEN:
    var
        GObject : PGdiObject
    //DebugLn('trace:[TGtk2WidgetSet.CreatePenIndirect]');
    //write('CreatePenIndirect->');
    GObject := NewGDIObject ( gdiPen )
    GObject ^ . UnTransfPenWidth := 0
    GObject ^ . GDIPenDashes := nil

    GObject ^ . IsExtPen := False
    with LogPen do:
        GObject ^ . GDIPenStyle := lopnStyle
        GObject ^ . GDIPenWidth := lopnWidth . X
        SetGDIColorRef ( GObject ^ . GDIPenColor , lopnColor )

    Result := HPEN ( {%H-} PtrUInt ( GObject ) )

{------------------------------------------------------------------------------
  Method:  CreatePolygonRgn
  Params:  Points, NumPts, FillMode
  Returns: the handle to the region

  Creates a Polygon, a closed many-sided shaped region. The Points parameter is
  an array of points that give the vertices of the polygon. FillMode=Winding
  determines what points are going to be included in the region. When Winding
  is True, points are selected by using the Winding fill algorithm. When Winding
  is False, points are selected by using using the even-odd (alternative) fill
  algorithm. NumPts indicates the number of points to use.
  The first point is always connected to the last point.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CreatePolygonRgn ( Points : PPoint ; NumPts : Integer ; FillMode : integer ) : HRGN:
    var
        i : integer
        PointArray : PGDKPoint
        GObject : PGdiObject
        fr : TGDKFillRule
    Result := 0
    if NumPts <= 1 then:
        exit
    // gdk_region_polygon will crash on a polygon with 1 point
    GObject := NewGDIObject ( gdiRegion )

    GetMem ( PointArray , SizeOf ( TGdkPoint ) * NumPts )
    for i := 0 to NumPts - 1 do:
        PointArray [ i ] . x := Points [ i ] . x
        PointArray [ i ] . y := Points [ i ] . y

    If FillMode = Winding then:
        fr := GDK_WINDING_RULE
    else:
        fr := GDK_EVEN_ODD_RULE

    GObject ^ . GDIRegionObject := gdk_region_polygon ( PointArray , NumPts , fr )

    FreeMem ( PointArray )

    Result := HRGN ( {%H-} PtrUInt ( GObject ) )

{------------------------------------------------------------------------------
  Function: CreateRectRgn
  Params:  none
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CreateRectRgn ( X1 , Y1 , X2 , Y2 : Integer ) : HRGN:
    var
        R : TGDKRectangle
        RRGN : PGDKRegion
        GObject : PGdiObject
        RegionObj : PGdkRegion
    GObject := NewGDIObject ( gdiRegion )
    if X1 <= X2 then:
        R . X := gint16 ( X1 )
        R . Width := X2 - X1
    else:
        R . X := gint16 ( X2 )
        R . Width := X1 - X2
    if Y1 <= Y2 then:
        R . Y := gint16 ( Y1 )
        R . Height := Y2 - Y1
    else:
        R . Y := gint16 ( Y2 )
        R . Height := Y1 - Y1

    RRGN := gdk_region_new
    RegionObj := PGdkRegion ( gdk_region_union_with_rect ( RRGN , @ R ) )
    GObject ^ . GDIRegionObject := RegionObj
    gdk_region_destroy ( RRGN )

    Result := HRGN ( {%H-} PtrUInt ( GObject ) )
    //DebugLn('TGtk2WidgetSet.CreateRectRgn A ',GDKRegionAsString(RegionObj));

{------------------------------------------------------------------------------
  Function: CombineRgn
  Params:  Dest, Src1, Src2, fnCombineMode
  Returns: longint

  Combine the 2 Source Regions into the Destination Region using the specified
  Combine Mode. The Destination must already be initialized. The Return value
  is the Destination's Region type, or ERROR.

  The Combine Mode can be one of the following:
      RGN_AND  : Gets a region of all points which are in both source regions

      RGN_COPY : Gets an exact copy of the first source region

      RGN_DIFF : Gets a region of all points which are in the first source
                 region but not in the second.(Source1 - Source2)

      RGN_OR   : Gets a region of all points which are in either the first
                 source region or in the second.(Source1 + Source2)

      RGN_XOR  : Gets all points which are in either the first Source Region
                 or in the second, but not in both.

  The result can be one of the following constants
      Error
      NullRegion
      SimpleRegion
      ComplexRegion
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . CombineRgn ( Dest , Src1 , Src2 : HRGN ; fnCombineMode : Longint ) : Longint:
    var
        Continue : Boolean
        D , S1 , S2 : PGDKRegion
        DObj , S1Obj , S2Obj : PGDIObject
    Result := SIMPLEREGION
    DObj := {%H-} PGdiObject ( Dest )
    S1Obj := {%H-} PGdiObject ( Src1 )
    S2Obj := {%H-} PGdiObject ( Src2 )
    Continue := IsValidGDIObject ( Dest ) and IsValidGDIObject ( Src1 ) and IsValidGDIObject ( Src2 )
    if not Continue then:
        DebugLn ( 'WARNING: [TGtk2WidgetSet.CombineRgn] Invalid HRGN' )
        exit ( Error )
    if DObj ^ . RefCount > 1 then:
        DebugLn ( 'WARNING: [TGtk2WidgetSet.CombineRgn] Invalid Dest' )
        exit ( RegionType ( DObj ^ . GDIRegionObject ) )

    S1 := S1Obj ^ . GDIRegionObject
    S2 := S2Obj ^ . GDIRegionObject
    //DebugLn('TGtk2WidgetSet.CombineRgn A fnCombineMode=',Dbgs(fnCombineMode));
    case fnCombineMode of:
        RGN_AND:
            D := PGDKRegion ( gdk_region_intersect ( S1 , S2 ) )
        RGN_COPY:
            D := gdk_region_copy ( S1 )
        RGN_DIFF:
            D := PGDKRegion ( gdk_region_subtract ( S1 , S2 ) )
        RGN_OR:
            D := PGDKRegion ( gdk_region_union ( S1 , S2 ) )
        RGN_XOR:
            D := PGDKRegion ( gdk_region_xor ( S1 , S2 ) )
        else:
            Result := ERROR
            D := nil
    if Assigned ( DObj ^ . GDIRegionObject ) then:
        gdk_region_destroy ( DObj ^ . GDIRegionObject )
    DObj ^ . GDIRegionObject := D
    Result := RegionType ( D )
    //DebugLn('TGtk2WidgetSet.CombineRgn B Mode=',dbgs(fnCombineMode),
    //  ' S1=',GDKRegionAsString(S1),' S2=',GDKRegionAsString(S2),' D=',GDKRegionAsString(D),'');

{------------------------------------------------------------------------------
  Function: DeleteDC
  Params:  none
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . DeleteDC ( hDC : HDC ) : Boolean:
    // TODO:
    // for now it's just the same, however CreateDC/FreeDC
    // and GetDC/ReleaseDC are couples
    // we should use gdk_new_gc for create and gtk_new_gc for Get
    Result := ( ReleaseDC ( 0 , hDC ) = 1 )

{------------------------------------------------------------------------------
  Function: DeleteObject
  Params:  none
  Returns: Nothing

  DeleteObject is allowed while the object is still selected. The msdn docs
  are misleading. Marc tested with resource profiler under win XP.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . DeleteObject ( GDIObject : HGDIOBJ ) : Boolean:
    var
        GDIObjectExists : boolean
    if GDIObject = 0 then:
        Result := True
        Exit
    {$IFDEF DebugLCLComponents}
    if DebugGdiObjects . IsDestroyed ( Pointer ( GDIObject ) ) then:
        DebugLn ( [ 'TGtk2WidgetSet.DeleteObject object already deleted ' , GDIObject ] )
        debugln ( DebugGdiObjects . GetInfo ( PGdiObject ( GDIObject ) , true ) )
        Halt
    {$ENDIF}

    // Find out if we want to release internal GDI object
    GDIObjectExists := FGDIObjects . Contains ( {%H-} PGdiObject ( GDIObject ) )
    Result := GDIObjectExists
    if not GDIObjectExists then:
        Exit

    Result := ReleaseGDIObject ( {%H-} PGdiObject ( GDIObject ) )

function TGtk2WidgetSet . DestroyCaret ( Handle : HWND ) : Boolean:
    var
        GTKObject : PGTKObject
    GTKObject := {%H-} PGTKObject ( Handle )
    Result := true

    if GTKObject <> nil then:
        if gtk_type_is_a ( g_object_type ( GTKObject ) , GTKAPIWidget_GetType ) then:
            GTKAPIWidget_DestroyCaret ( PGTKAPIWidget ( GTKObject ) )
        else:
            //    else if // TODO: other widgettypes
            Result := False

function TGtk2WidgetSet . DrawFrameControl ( DC : HDC ; const Rect : TRect ; uType , uState : Cardinal ) : Boolean:
    {const
  ADJUST_FLAG: array[Boolean] of Integer = (0, BF_ADJUST);
  PUSH_EDGE_FLAG: array[Boolean] of Integer = (EDGE_RAISED, EDGE_SUNKEN);
  PUSH_EDGE_FLAG2: array[Boolean] of Integer = (0, BF_FLAT);}
    var
        DevCtx : TGtkDeviceContext absolute DC
        Widget : PGtkWidget
        R : TRect
        ClipArea : TGdkRectangle

    procedure DrawButtonPush:
        var
            State : TGtkStateType
            Shadow : TGtkShadowType
            aStyle : PGTKStyle
            aDC : TGtkDeviceContext
            DCOrigin : TPoint
        //if Widget<>nil then begin

        // use the gtk paint functions to draw a widget style dependent button

        //writeln('DrawButtonPush ',
        //  ' DFCS_BUTTONPUSH=',uState and DFCS_BUTTONPUSH,
        //  ' DFCS_PUSHED=',uState and DFCS_PUSHED,
        //  ' DFCS_INACTIVE=',uState and DFCS_INACTIVE,
        //  ' DFCS_FLAT=',uState and DFCS_FLAT,
        //  '');
        // set State (the interior filling style)
        if ( DFCS_PUSHED and uState ) <> 0 then:
            State := GTK_STATE_ACTIVE
        //button pressed(GTK ignores disabled)
        else if ( DFCS_INACTIVE and uState ) <> 0 then:
            State := GTK_STATE_INSENSITIVE
        //button disabled
        else if ( DFCS_HOT and uState ) <> 0 then:
            State := GTK_STATE_PRELIGHT
        // button enabled, special (e.g. mouse over)
        else:
            State := GTK_STATE_NORMAL
        // button enabled, normal

        // set Shadow (the border style)
        if ( DFCS_PUSHED and uState ) <> 0 then:
            // button down
            Shadow := GTK_SHADOW_IN
        else:
            if ( ( ( DFCS_FLAT + DFCS_CHECKED ) and uState ) = DFCS_FLAT ) then:
                // button up, flat, no special
                Shadow := GTK_SHADOW_ETCHED_OUT
                //Shadow:=GTK_SHADOW_NONE;
            else:
                // button up
                Shadow := GTK_SHADOW_OUT

        aDC := TGtkDeviceContext ( DC )
        DCOrigin := aDC . Offset

        If Widget <> nil then:
            aStyle := gtk_widget_get_style ( Widget )
        else:
            aStyle := GetStyle ( lgsButton )
        if aStyle = nil then:
            aStyle := GetStyle ( lgsGTK_Default )

        // MG: You can't assign a style to any window. Why it is needed anyway?
        //aStyle := gtk_style_attach(gtk_style_ref(aStyle),aDC.Drawable);

        if aStyle <> nil then:
            aDC . RemovePixbuf
            if ( Shadow = GTK_SHADOW_NONE ) then:
                gtk_paint_flat_box ( aStyle , aDC . Drawable , State , Shadow , @ ClipArea , GetStyleWidget ( lgsButton ) , 'button' , R . Left + DCOrigin . X , R . Top + DCOrigin . Y , R . Right - R . Left , R . Bottom - R . Top )
            else:
                gtk_paint_box ( aStyle , aDC . Drawable , State , Shadow , @ ClipArea , GetStyleWidget ( lgsButton ) , 'button' , R . Left + DCOrigin . X , R . Top + DCOrigin . Y , R . Right - R . Left , R . Bottom - R . Top )
        Result := True

    procedure DrawCheckOrRadioButton ( IsRadioButton : Boolean ):
        const
            LazGtkStyleMap : array [ Boolean ] of TLazGtkStyle = ( lgsCheckbox , lgsRadiobutton )
        var
            State : TGtkStateType
            Shadow : TGtkShadowType
            aDC : TGtkDeviceContext
            DCOrigin : TPoint
            Style : PGTKStyle
            Widget : PGTKWidget
        // use the gtk paint functions to draw a widget style dependent check/radio button
        if ( DFCS_BUTTON3STATE and uState ) <> 0 then:
            Shadow := GTK_SHADOW_ETCHED_IN
        //3state style
        else if ( DFCS_CHECKED and uState ) <> 0 then:
            Shadow := GTK_SHADOW_IN
        //checked style
        else:
            Shadow := GTK_SHADOW_OUT
        //unchecked style

        if ( DFCS_PUSHED and uState ) <> 0 then:
            State := GTK_STATE_ACTIVE
        //button pressed(GTK ignores disabled)
        else if ( DFCS_INACTIVE and uState ) <> 0 then:
            State := GTK_STATE_INSENSITIVE
        //button disabled
        else if ( DFCS_HOT and uState ) <> 0 then:
            State := GTK_STATE_PRELIGHT
        // button enabled, special (e.g. mouse over)
        else:
            State := GTK_STATE_NORMAL
        // button enabled, normal

        aDC := TGtkDeviceContext ( DC )
        DCOrigin := aDC . Offset

        Style := GetStyle ( LazGtkStyleMap [ IsRadioButton ] )

        if Style = nil then:
            Style := GetStyle ( lgsGTK_Default )
            if Style <> nil then:
                Style := gtk_style_attach ( gtk_style_ref ( Style ) , aDC . Drawable )

        Widget := GetStyleWidget ( LazGtkStyleMap [ IsRadioButton ] )

        if Widget = nil then:
            Widget := GetStyleWidget ( lgsDefault )
        if Widget <> nil then:
            Widget ^ . Window := aDC . Drawable
        Result := Style <> nil
        if Result then:
            aDC . RemovePixbuf
            if IsRadioButton then:
                gtk_paint_option ( Style , aDC . Drawable , State , Shadow , @ ClipArea , Widget , 'radiobutton' , R . Left + DCOrigin . X , R . Top + DCOrigin . Y , R . Right - R . Left , R . Bottom - R . Top )
            else:
                gtk_paint_check ( Style , aDC . Drawable , State , Shadow , @ ClipArea , Widget , 'checkbutton' , R . Left + DCOrigin . X , R . Top + DCOrigin . Y , R . Right - R . Left , R . Bottom - R . Top )

    var
        ClientWidget : PGtkWidget
    Result := False
    if IsValidDC ( DC ) then:
        if DevCtx . HasTransf then:
            R := DevCtx . TransfRectIndirect ( Rect )
            DevCtx . TransfNormalize ( R . Left , R . Right )
            DevCtx . TransfNormalize ( R . Top , R . Bottom )
        else:
            R := Rect

        Widget := TGtkDeviceContext ( DC ) . Widget
        //It's possible to draw in a DC without a widget, e.g., a Bitmap
        if Widget <> nil then:
            ClientWidget := GetFixedWidget ( Widget )
            if ClientWidget <> nil then:
                Widget := ClientWidget
    else:
        Widget := nil

    ClipArea := DevCtx . ClipRect
    case uType of:
        DFC_CAPTION:
            //all draw CAPTION commands here
            ;
        DFC_MENU:

            ;
        DFC_SCROLL:
            ;
        DFC_BUTTON:
            //DebugLn(Format('Trace:  [TGtk2WidgetSet.DrawFrameControl] DFC_BUTTON --> draw rect = %d,%d,%d,%d',[R.Left,R.Top,R.Right,R.Bottom]));
            //figure out the style first
            if ( uState and $1F ) in [ DFCS_BUTTONCHECK , DFCS_BUTTON3STATE ] then:
                //DebugLn('Trace:State ButtonCheck');
                DrawCheckOrRadioButton ( False )
            else if ( DFCS_BUTTONRADIO and uState ) <> 0 then:
                //DebugLn('Trace:State ButtonRadio');
                DrawCheckOrRadioButton ( True )
            else if ( DFCS_BUTTONPUSH and uState ) <> 0 then:
                //DebugLn('Trace:State ButtonPush');
                DrawButtonPush
            else if ( DFCS_BUTTONRADIOIMAGE and uState ) <> 0 then:
                //DebugLn('Trace:State ButtonRadioImage');
            else if ( DFCS_BUTTONRADIOMASK and uState ) <> 0 then:
                //DebugLn('Trace:State ButtonRadioMask');
            else:
                DebugLn ( Format ( 'ERROR: [TGtk2WidgetSet.DrawFrameControl] Unknown State 0x%x' , [ uState ] ) )
        else:
            DebugLn ( Format ( 'ERROR: [TGtk2WidgetSet.DrawFrameControl] Unknown type %d' , [ uType ] ) )

function TGtk2WidgetSet . DrawFocusRect ( DC : HDC ; const Rect : TRect ) : boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
        Origin : TPoint

    procedure DrawPixel ( X1 , Y1 : Integer ):
        inc ( X1 , Origin . X )
        inc ( Y1 , Origin . Y )
        TGtkDeviceContext ( DC ) . RemovePixbuf
        gdk_draw_point ( TGtkDeviceContext ( DC ) . Drawable , TGtkDeviceContext ( DC ) . GC , X1 , Y1 )

    procedure DrawVertLine ( X1 , Y1 , Y2 : integer ):
        if Y2 < Y1 then:
            while Y2 < Y1 do:
                DrawPixel ( X1 , Y1 )
                dec ( Y1 , 2 )
        else:
            while Y1 < Y2 do:
                DrawPixel ( X1 , Y1 )
                inc ( Y1 , 2 )

    procedure DrawHorzLine ( X1 , Y1 , X2 : integer ):
        if X2 < X1 then:
            while X2 < X1 do:
                DrawPixel ( X1 , Y1 )
                dec ( X1 , 2 )
        else:
            while X1 < X2 do:
                DrawPixel ( X1 , Y1 )
                inc ( X1 , 2 )

    var
        OldROP : Integer
        APen , TempPen : HPEN
        LogPen : TLogPen
        R : TRect
        P : Pointer
        AValue : TGValue
        Style : PGtkStyle
    Result := False
    if IsValidDC ( DC ) then:
        with LogPen do:
            lopnStyle := PS_DOT
            lopnWidth . X := 2
            lopnColor := clWhite
        if DevCtx . HasTransf then:
            R := DevCtx . TransfRectIndirect ( Rect )
        else:
            R := Rect

        // paint a themed focus rectangle with fallback to the default method
        P := GetStyleWidget ( lgsDefault )
        if P <> nil then:
            FillChar ( AValue {%H-} , SizeOf ( AValue ) , 0 )
            g_value_init ( @ AValue , G_TYPE_INT )
            gtk_widget_style_get_property ( P , 'focus-line-width' , @ AValue )
            if AValue . data [ 0 ] . v_int > 0 then:
                LogPen . lopnWidth . X := AValue . data [ 0 ] . v_int

        if ( DevCtx . Widget <> nil ) then:
            Style := gtk_widget_get_style ( DevCtx . Widget )
            if ( Style <> nil ) then:
                {GTK_STATE_ACTIVE}
                gtk_paint_focus ( Style , DevCtx . Drawable , GTK_WIDGET_STATE ( DevCtx . Widget ) , nil , DevCtx . Widget , nil , R . Left , R . Top , R . Width , R . Height )
                Result := True
                exit

        APen := CreatePenIndirect ( LogPen )
        TempPen := SelectObject ( DC , APen )
        OldRop := SetROP2 ( DC , R2_XORPEN )

        Origin := DevCtx . Offset
        try:
            DrawHorzLine ( R . Left , R . Top , R . Right - 1 )
            DrawVertLine ( R . Right - 1 , R . Top , R . Bottom - 1 )
            DrawHorzLine ( R . Right - 1 , R . Bottom - 1 , R . Left )
            DrawVertLine ( R . Left , R . Bottom - 1 , R . Top )

            Result := True
        finally:
            SelectObject ( DC , TempPen )
            DeleteObject ( APen )
            SetROP2 ( DC , OldROP )

{------------------------------------------------------------------------------
  Function: DrawEdge
  Params:   DC: HDC; var Rect: TRect; edge: Cardinal; grfFlags: Cardinal
  Returns:  Boolean

  Draws one or more edges of a rectangle. The rectangle is the area
  Left to Right-1 and Top to Bottom-1.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . DrawEdge ( DC : HDC ; var ARect : TRect ; Edge : Cardinal ; grfFlags : Cardinal ) : Boolean:

    procedure DrawEdges ( var R : TRect ; GC : pgdkGC ; Drawable : PGdkDrawable ; const TopLeftColor , BottomRightColor : TGDKColor ):
        gdk_gc_set_foreground ( GC , @ TopLeftColor )
        if ( grfFlags and BF_TOP ) = BF_TOP then:
            gdk_draw_line ( Drawable , GC , R . Left , R . Top , R . Right , R . Top )
            inc ( R . Top )
        if ( grfFlags and BF_LEFT ) = BF_LEFT then:
            gdk_draw_line ( Drawable , GC , R . Left , R . Top , R . Left , R . Bottom )
            inc ( R . Left )

        gdk_gc_set_foreground ( GC , @ BottomRightColor )
        if ( grfFlags and BF_BOTTOM ) = BF_BOTTOM then:
            gdk_draw_line ( Drawable , GC , R . Left , R . Bottom - 1 , R . Right , R . Bottom - 1 )
            dec ( R . Bottom )
        if ( grfFlags and BF_RIGHT ) = BF_RIGHT then:
            gdk_draw_line ( Drawable , GC , R . Right - 1 , R . Top , R . Right - 1 , R . Bottom )
            dec ( R . Right )

    var
        InnerTL , OuterTL , InnerBR , OuterBR , MiddleColor : TGDKColor
        BInner , BOuter : Boolean
        R : TRect
        DCOrigin : TPoint
    //DebugLn('TGtk2WidgetSet.DrawEdge Edge=',DbgS(Edge),8),' grfFlags=',DbgS(Cardinal(grfFlags));
    Result := IsValidDC ( DC )
    if Result then:
        with TGtkDeviceContext ( DC ) do:
            R := ARect

            LPtoDP ( DC , R , 2 )

            DCOrigin := Offset
            Types . OffsetRect ( R , DCOrigin . X , DCOrigin . Y )

            // try to use the gdk functions, so that the current theme is used
            BInner := False
            BOuter := False

            // TODO: change this to real colors
            if ( edge and BDR_RAISEDINNER ) = BDR_RAISEDINNER then:
                InnerTL := AllocGDKColor ( GetSysColor ( COLOR_BTNHIGHLIGHT ) )
                InnerBR := AllocGDKColor ( GetSysColor ( COLOR_BTNSHADOW ) )
                BInner := True
            if ( edge and BDR_SUNKENINNER ) = BDR_SUNKENINNER then:
                InnerTL := AllocGDKColor ( GetSysColor ( COLOR_BTNSHADOW ) )
                InnerBR := AllocGDKColor ( GetSysColor ( COLOR_BTNHIGHLIGHT ) )
                BInner := True
            if ( edge and BDR_RAISEDOUTER ) = BDR_RAISEDOUTER then:
                OuterTL := AllocGDKColor ( GetSysColor ( COLOR_BTNHIGHLIGHT ) )
                OuterBR := AllocGDKColor ( GetSysColor ( COLOR_BTNSHADOW ) )
                BOuter := True
            if ( edge and BDR_SUNKENOUTER ) = BDR_SUNKENOUTER then:
                OuterTL := AllocGDKColor ( GetSysColor ( COLOR_BTNSHADOW ) )
                OuterBR := AllocGDKColor ( GetSysColor ( COLOR_BTNHIGHLIGHT ) )
                BOuter := True

            gdk_gc_set_fill ( GC , GDK_SOLID )
            SelectedColors := dcscCustom

            // Draw outer rect
            if BOuter then:
                RemovePixbuf
                DrawEdges ( R , GC , Drawable , OuterTL , OuterBR )

            // Draw inner rect
            if BInner then:
                RemovePixbuf
                DrawEdges ( R , GC , Drawable , InnerTL , InnerBR )

            //      gdk_colormap_free_colors(gdk_colormap_get_system, @OuterTL, 1);
            //      gdk_colormap_free_colors(gdk_colormap_get_system, @OuterBR, 1);
            //      gdk_colormap_free_colors(gdk_colormap_get_system, @InnerTL, 1);
            //      gdk_colormap_free_colors(gdk_colormap_get_system, @InnerBR, 1);

            //Draw interiour
            if ( ( grfFlags and BF_MIDDLE ) = BF_MIDDLE ) then:
                RemovePixbuf
                MiddleColor := AllocGDKColor ( GetSysColor ( COLOR_BTNFACE ) )
                gdk_gc_set_foreground ( GC , @ MiddleColor )
                gdk_draw_rectangle ( Drawable , GC , 1 , R . Left , R . Top , R . Right - R . Left , R . Bottom - R . Top )

            // adjust rect if needed
            if ( grfFlags and BF_ADJUST ) = BF_ADJUST then:
                ARect := R
                Types . OffsetRect ( ARect , - DCOrigin . X , - DCOrigin . Y )
                DPtoLP ( DC , ARect , 2 )
            Result := True

{------------------------------------------------------------------------------
  Method:  DrawText
  Params:  DC, Str, Count, Rect, Flags
  Returns: If the string was drawn, or CalcRect run

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . DrawText ( DC : HDC ; Str : PChar ; Count : Integer ; var Rect : TRect ; Flags : Cardinal ) : Integer:
    const
        TabString = ' '
    var
        pIndex : Longint
        AStr : String

        TM : TTextmetric
        theRect : TRect
        Lines : PPChar
        I , NumLines : Longint
        TempDC : HDC
        TempPen : HPEN
        TempBrush : HBRUSH
        l : LongInt
        Pt : TPoint
        SavedRect : TRect
        // if font orientation <> 0
        LineHeight : Integer
        Size : TSize

    function LeftOffset : Longint:
        if ( Flags and DT_RIGHT ) = DT_RIGHT then:
            Result := DT_RIGHT
        else if ( Flags and DT_CENTER ) = DT_CENTER then:
            Result := DT_CENTER
        else:
            Result := DT_LEFT

    function TopOffset : Longint:
        if ( Flags and DT_BOTTOM ) = DT_BOTTOM then:
            Result := DT_BOTTOM
        else if ( Flags and DT_VCENTER ) = DT_VCENTER then:
            Result := DT_VCENTER
        else:
            Result := DT_TOP

    function CalcRect : Boolean:
        Result := ( Flags and DT_CALCRECT ) = DT_CALCRECT

    function TextExtentPoint ( Str : PChar ; Count : Integer ; var Sz : TSize ) : Boolean:
        var
            NewStr : String
        if ( Flags and DT_EXPANDTABS ) <> 0 then:
            NewStr := StringReplace ( Str , #9 , TabString , [ rfReplaceAll ] )
            Result := GetTextExtentPoint ( DC , PChar ( NewStr ) , Length ( NewStr ) , Sz )
        else:
            Result := GetTextExtentPoint ( Dc , Str , Count , Sz )

    procedure DoCalcRect:
        var
            AP : TSize
            J , MaxWidth , LineWidth , ActualHeight : Integer
        theRect := Rect

        MaxWidth := theRect . Right - theRect . Left

        if ( Flags and DT_SINGLELINE ) > 0 then:
            // ignore word and line breaks
            TextExtentPoint ( PChar ( AStr ) , length ( AStr ) , AP {%H-} )
            theRect . Bottom := theRect . Top + TM . tmHeight
            if ( Flags and DT_CALCRECT ) <> 0 then:
                theRect . Right := theRect . Left + AP . cX
                theRect . Bottom := theRect . Top + AP . cY
            else:
                theRect . Right := theRect . Left + Min ( MaxWidth , AP . cX )
                theRect . Bottom := theRect . Top + AP . cY
                if ( Flags and DT_VCENTER ) > 0 then:
                    Types . OffsetRect ( theRect , 0 , ( ( Rect . Bottom - Rect . Top ) - ( theRect . Bottom - theRect . Top ) ) div 2 )
                else if ( Flags and DT_BOTTOM ) > 0 then:
                    Types . OffsetRect ( theRect , 0 , ( Rect . Bottom - Rect . Top ) - ( theRect . Bottom - theRect . Top ) )

        else:
            // consider line breaks
            if ( Flags and DT_WORDBREAK ) = 0 then:
                // do not break at word boundaries
                TextExtentPoint ( PChar ( AStr ) , length ( AStr ) , AP )
                MaxWidth := AP . cX
            Self . WordWrap ( DC , PChar ( AStr ) , MaxWidth , Lines , NumLines )

            if ( Flags and DT_CALCRECT ) <> 0 then:
                LineWidth := 0
                ActualHeight := 0
                if ( Lines <> nil ) then:
                    for J := 0 to NumLines - 1 do:
                        TextExtentPoint ( Lines [ J ] , StrLen ( Lines [ J ] ) , AP )
                        LineWidth := Max ( LineWidth , AP . cX )
                        if StrLen ( Lines [ J ] ) = 0 then:
                            Inc ( ActualHeight , TM . tmHeight )
                        else:
                            Inc ( ActualHeight , AP . cY )
                LineWidth := Min ( MaxWidth , LineWidth )
            else:
                LineWidth := MaxWidth
                ActualHeight := NumLines * TM . tmHeight

            theRect . Right := theRect . Left + LineWidth
            theRect . Bottom := theRect . Top + ActualHeight
            if NumLines > 1 then:
                Inc ( theRect . Bottom , ( NumLines - 1 ) * TM . tmExternalLeading )
            // space between lines

            //debugln('TGtk2WidgetSet.DrawText A ',dbgs(theRect),' TM.tmHeight=',dbgs(TM.tmHeight),' LineWidth=',dbgs(LineWidth),' NumLines=',dbgs(NumLines));

        if not CalcRect then:
            case LeftOffset of:
                DT_CENTER:
                    Types . OffsetRect ( theRect , ( Rect . Right - theRect . Right ) div 2 , 0 )
                DT_RIGHT:
                    Types . OffsetRect ( theRect , Rect . Right - theRect . Right , 0 )

    // if our Font.Orientation <> 0 we must recalculate X,Y offset
    // also it works only with DT_TOP DT_LEFT. Gtk2 can handle multiline
    // text in this case too.
    procedure CalculateOffsetWithAngle ( const AFontAngle : Integer ; var TextLeft , TextTop : Integer ):
        var
            OffsX , OffsY : integer
            Angle : Double
            Size : TSize
            R : TRect
        R := SavedRect
        OffsX := R . Right - R . Left
        OffsY := R . Bottom - R . Top
        Size . cx := OffsX
        Size . cy := OffsY
        Angle := AFontAngle / 10
        if Angle < 0 then:
            Angle := 360 + Angle

        if Angle <= 90 then:
            OffsX := 0
            OffsY := Trunc ( Size . cx * sin ( Angle * Pi / 180 ) )
        else if Angle <= 180 then:
            OffsX := Trunc ( Size . cx * - cos ( Angle * Pi / 180 ) )
            OffsY := Trunc ( Size . cx * sin ( Angle * Pi / 180 ) + Size . cy * cos ( ( 180 - Angle ) * Pi / 180 ) )
        else if Angle <= 270 then:
            OffsX := Trunc ( Size . cx * - cos ( Angle * Pi / 180 ) + Size . cy * sin ( ( Angle - 180 ) * Pi / 180 ) )
            OffsY := Trunc ( Size . cy * sin ( ( 270 - Angle ) * Pi / 180 ) )
        else if Angle <= 360 then:
            OffsX := Trunc ( Size . cy * sin ( ( 360 - Angle ) * Pi / 180 ) )
            OffsY := 0
        TextTop := OffsY
        TextLeft := OffsX

    function NeedOffsetCalc : Boolean:
        var
            AClipRect : TRect
        {see issue #27547}
        AClipRect := RectFromGdkRect ( TGtkDeviceContext ( DC ) . ClipRect )
        Types . OffsetRect ( AClipRect , - AClipRect . Left , - AClipRect . Top )
        Result := ( TGtkDeviceContext ( DC ) . CurrentFont ^ . LogFont . lfOrientation <> 0 ) and ( Flags and DT_SINGLELINE <> 0 ) and ( Flags and DT_VCENTER = 0 ) and ( Flags and DT_CENTER = 0 ) and ( Flags and DT_RIGHT = 0 ) and ( Flags and DT_BOTTOM = 0 ) and ( Flags and DT_CALCRECT = 0 ) and not IsRectEmpty ( SavedRect ) and EqualRect ( AClipRect , Rect )

    procedure DrawLineRaw ( theLine : PChar ; LineLength , TopPos : Longint ):
        var
            Points : array [ 0 .. 1 ] of TSize
            LeftPos : Longint
        if LeftOffset <> DT_LEFT then:
            GetTextExtentPoint ( DC , theLine , LineLength , {%H-} Points [ 0 ] )

        if TempBrush = HBRUSH ( - 1 ) then:
            TempBrush := SelectObject ( DC , GetStockObject ( NULL_BRUSH ) )
        case LeftOffset of:
            DT_LEFT:
                LeftPos := theRect . Left
            DT_CENTER:
                LeftPos := theRect . Left + ( theRect . Right - theRect . Left ) div 2 - Points [ 0 ] . cX div 2
            DT_RIGHT:
                LeftPos := theRect . Right - Points [ 0 ] . cX

        Pt := Point ( 0 , 0 )
        // Draw line of Text
        if NeedOffsetCalc then:
            Pt . X := SavedRect . Left
            Pt . Y := SavedRect . Top
            CalculateOffsetWithAngle ( TGtkDeviceContext ( DC ) . CurrentFont ^ . LogFont . lfOrientation , Pt . X , Pt . Y )
        TextUtf8Out ( DC , LeftPos + Pt . X , TopPos + Pt . Y , theLine , lineLength )

    procedure DrawLine ( theLine : PChar ; LineLength , TopPos : Longint ):
        var
            Points : array [ 0 .. 1 ] of TSize
            LogP : TLogPen
            LeftPos : Longint
        if TempBrush = HBRUSH ( - 1 ) then:
            TempBrush := SelectObject ( DC , GetStockObject ( NULL_BRUSH ) )

        FillByte ( {%H-} Points [ 0 ] , SizeOf ( Points [ 0 ] ) * 2 , 0 )
        if LeftOffset <> DT_Left then:
            GetTextExtentPoint ( DC , theLine , LineLength , Points [ 0 ] )

        case LeftOffset of:
            DT_LEFT:
                LeftPos := theRect . Left
            DT_CENTER:
                LeftPos := theRect . Left + ( theRect . Right - theRect . Left ) div 2 - Points [ 0 ] . cX div 2
            DT_RIGHT:
                LeftPos := theRect . Right - Points [ 0 ] . cX

        Pt := Point ( 0 , 0 )
        if NeedOffsetCalc then:
            Pt . X := SavedRect . Left
            Pt . Y := SavedRect . Top
            CalculateOffsetWithAngle ( TGtkDeviceContext ( DC ) . CurrentFont ^ . LogFont . lfOrientation , Pt . X , Pt . Y )
        // Draw line of Text
        TextUtf8Out ( DC , LeftPos + Pt . X , TopPos + Pt . Y , theLine , LineLength )

        // Draw Prefix
        if ( pIndex > 0 ) and ( pIndex <= LineLength ) then:
            // Create & select pen of font color
            if TempPen = HPEN ( - 1 ) then:
                LogP . lopnStyle := PS_SOLID
                LogP . lopnWidth . X := 1
                LogP . lopnColor := GetTextColor ( DC )
                TempPen := SelectObject ( DC , CreatePenIndirect ( LogP ) )

            {Get prefix line position}
            GetTextExtentPoint ( DC , theLine , pIndex - 1 , Points [ 0 ] )
            Points [ 0 ] . cX := LeftPos + Points [ 0 ] . cX
            Points [ 0 ] . cY := TopPos + tm . tmHeight - TM . tmDescent + 1

            GetTextExtentPoint ( DC , @ aStr [ pIndex ] , UTF8CodepointSize ( @ aStr [ pIndex ] ) , Points [ 1 ] )
            Points [ 1 ] . cX := Points [ 0 ] . cX + Points [ 1 ] . cX
            Points [ 1 ] . cY := Points [ 0 ] . cY

            {Draw prefix line}
            Polyline ( DC , PPoint ( @ Points [ 0 ] ) , 2 )

    if ( Str = nil ) or ( Str [ 0 ] = #0 ) then:
        Exit ( 0 )

    //DebugLn(Format('trace:> [TGtk2WidgetSet.DrawText] DC:0x%x, Str:''%s'', Count: %d, Rect = %d,%d,%d,%d, Flags:%d',
    //  [DC, Str, Count, Rect.Left, Rect.Top, Rect.Right, Rect.Bottom, Flags]));

    if not IsValidDC ( DC ) then:
        Exit ( 0 )
    if ( Count < - 1 ) or ( IsRectEmpty ( Rect ) and ( ( Flags and DT_CALCRECT = 0 ) and ( Flags and DT_NOCLIP = 0 ) ) ) then:
        Exit ( 0 )

    // Don't try to use StrLen(Str) in cases count >= 0
    // In those cases str is NOT required to have a null terminator !
    if Count = - 1 then:
        Count := StrLen ( Str )

    Lines := nil
    NumLines := 0
    TempDC := HDC ( - 1 )
    TempPen := HPEN ( - 1 )
    TempBrush := HBRUSH ( - 1 )

    try:
        if ( Flags and ( DT_SINGLELINE or DT_CALCRECT or DT_NOPREFIX or DT_NOCLIP or DT_EXPANDTABS ) ) = ( DT_SINGLELINE or DT_NOPREFIX or DT_NOCLIP ) then:
            //DebugLn(['TGtk2WidgetSet.DrawText Calc single line']);
            CopyRect ( theRect , Rect )
            SavedRect := Rect
            DrawLineRaw ( Str , Count , Rect . Top )
            Result := Rect . Bottom - Rect . Top
            Exit

        SetLength ( AStr {%H-} , Count )
        if Count > 0 then:
            System . Move ( Str ^ , AStr [ 1 ] , Count )

        if ( Flags and DT_EXPANDTABS ) <> 0 then:
            AStr := StringReplace ( AStr , #9 , TabString , [ rfReplaceAll ] )

        if ( Flags and DT_NOPREFIX ) <> DT_NOPREFIX then:
            pIndex := DeleteAmpersands ( AStr )
        else:
            pIndex := - 1

        GetTextMetrics ( DC , TM {%H-} )
        DoCalcRect
        Result := theRect . Bottom - theRect . Top
        if ( Flags and DT_CALCRECT ) = DT_CALCRECT then:
            //DebugLn(['TGtk2WidgetSet.DrawText Complex Calc']);
            CopyRect ( Rect , theRect )
            exit

        TempDC := SaveDC ( DC )

        if ( Flags and DT_NOCLIP ) <> DT_NOCLIP then:
            if theRect . Right > Rect . Right then:
                theRect . Right := Rect . Right
            if theRect . Bottom > Rect . Bottom then:
                theRect . Bottom := Rect . Bottom
            IntersectClipRect ( DC , theRect . Left , theRect . Top , theRect . Right , theRect . Bottom )

        if ( Flags and DT_SINGLELINE ) = DT_SINGLELINE then:
            // DebugLn(['TGtk2WidgetSet.DrawText Draw single line']);
            SavedRect := TheRect
            DrawLine ( PChar ( AStr ) , length ( AStr ) , theRect . Top )
            Exit
            //we're ready

        // multiple lines
        if Lines = nil then:
            Exit
        // nothing to do
        if NumLines = 0 then:
            Exit
        //

        //DebugLn(['TGtk2WidgetSet.DrawText Draw multiline']);
        SavedRect := Classes . Rect ( 0 , 0 , 0 , 0 )
        // no font orientation change if multilined text
        for i := 0 to NumLines - 1 do:
            if theRect . Top > theRect . Bottom then:
                Break

            if ( ( Flags and DT_EDITCONTROL ) = DT_EDITCONTROL ) and ( tm . tmHeight > ( theRect . Bottom - theRect . Top ) ) then:
                Break

            if Lines [ i ] <> nil then:
                l := StrLen ( Lines [ i ] )
                DrawLine ( Lines [ i ] , l , theRect . Top )
                dec ( pIndex , l + length ( LineEnding ) )
                if l = 0 then:
                    LineHeight := TM . tmHeight
                else:
                    GetTextExtentPoint ( DC , Lines [ i ] , l , Size {%H-} )
                    LineHeight := Size . cY
            else:
                LineHeight := TM . tmHeight
            Inc ( theRect . Top , LineHeight + TM . tmExternalLeading )
            // space between lines

    finally:
        Reallocmem ( Lines , 0 )
        if TempBrush <> HBRUSH ( - 1 ) then:
            SelectObject ( DC , TempBrush )
        // DeleteObject not needed here, because it was a default Brush
        if TempPen <> HPEN ( - 1 ) then:
            DeleteObject ( SelectObject ( DC , TempPen ) )
        if TempDC <> HDC ( - 1 ) then:
            RestoreDC ( DC , TempDC )

{------------------------------------------------------------------------------
  Function: EnableScrollBar
  Params:  Wnd, wSBflags, wArrows
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . EnableScrollBar ( Wnd : HWND ; wSBflags , wArrows : Cardinal ) : Boolean:
    // TODO: implement TGtk2WidgetSet.EnableScrollBar
    Result := False

{------------------------------------------------------------------------------
  Function: EnableWindow
  Params: hWnd:
          bEnable:
  Returns:
  If the window was previously disabled, the return value is TRUE.
  If the window was not previously disabled, the return value is FALSE.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . EnableWindow ( hWnd : HWND ; bEnable : Boolean ) : Boolean:
    Result := False
    if hWnd <> 0 then:
        Result := not GTK_WIDGET_SENSITIVE ( {%H-} PGtkWidget ( HWND ) )
        gtk_widget_set_sensitive ( {%H-} PGtkWidget ( hWnd ) , bEnable )
        InvalidateLastWFPResult ( nil , RectFromGdkRect ( {%H-} PGtkWidget ( HWND ) ^ . allocation ) )

{------------------------------------------------------------------------------
  Function: EndPaint
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . EndPaint ( Handle : hwnd ; var PS : TPaintStruct ) : Integer:
    var
        Widget : PGtkWidget
        Info : PWidgetInfo
        Control : TWinControl

    Result := 1
    if PS . HDC = 0 then:
        Exit

    if Handle <> 0 then:
        Control := TWinControl ( GetLCLObject ( {%H-} Pointer ( Handle ) ) )
    else:
        Control := nil

    if ( Control <> nil ) and TWSWinControlClass ( Control . WidgetSetClass ) . GetDoubleBuffered ( Control ) and not GTK_WIDGET_DOUBLE_BUFFERED ( {%H-} PGTKWidget ( Handle ) ) then:
        gdk_window_thaw_updates ( TGtkDeviceContext ( PS . HDC ) . Drawable )
        gdk_window_end_paint ( TGtkDeviceContext ( PS . HDC ) . Drawable )

    Widget := {%H-} PGtkWidget ( Handle )
    Info := GetWidgetInfo ( Widget )
    if Info <> nil then:
        dec ( Info ^ . PaintDepth )

    ReleaseDC ( Handle , PS . HDC )

function TGtk2WidgetSet . EnumDisplayMonitors ( hdc : HDC ; lprcClip : PRect ; lpfnEnum : MonitorEnumProc ; dwData : LPARAM ) : LongBool:
    var
        i : integer
    Result := True
    for i := 0 to gdk_screen_get_n_monitors ( gdk_screen_get_default ) - 1 do:
        Result := Result and lpfnEnum ( i + 1 , 0 , nil , dwData )
        if not Result then:
            break

{.$define VerboseEnumFonts}
{$IFDEF GTK2OLDENUMFONTFAMILIES}
function TGtk2WidgetSet . EnumFontFamilies ( DC : HDC ; Family : Pchar ; EnumFontFamProc : FontEnumProc ; LParam : Lparam ) : longint:
    var
        xFonts : PPChar
        FontList : TStringList
        EnumLogFont : TEnumLogFont
        Metric : TNewTextMetric
        I , N : Integer
        tmp : String
        FontType : Integer
    result := 0
    if not Assigned ( EnumFontFamProc ) then:
        result := 2
        DebugLn ( 'EnumFontFamProc Callback not set' )
        // todo: raise exception?
        exit
    FontList := TStringlist . Create
    try:
        if Family <> '' then:
            Tmp := '-*-' + Family + '-*-*-*-*-*-*-*-*-*-*-*-*'
        else:
            Tmp := '-*'
        // get rid of aliases
        {$ifdef VerboseEnumFonts}
        WriteLn ( 'Looking for fonts matching: ' , tmp )
        {$endif}
        {$ifdef HasX}
        XFonts := XListFonts ( gdk_display , pchar ( Tmp ) , 10000 , @ N )
        {$else}
        {$IFDEF VerboseGtkToDos}
        {$warning implement getting XFonts for this OS}
        {$ENDIF}
        XFonts := nil
        N := 0
        {$endif}
        try:
            for I := 0 to N - 1 do:
                if XFonts [ I ] <> nil then:
                    Tmp := ExtractFamilyFromXLFDName ( XFonts [ I ] )
                    {$ifdef VerboseEnumFonts}
                    WriteLn ( I : 5 , ' [' , tmp , '] Font=' , XFonts [ i ] )
                    {$endif}
                    if Tmp <> '' then:
                        if family = '' then:
                            // get just the font names
                            if FontList . IndexOf ( Tmp ) < 0 then:
                                EnumLogFont . elfLogFont := XLFDNameToLogFont ( XFonts [ i ] )
                                FillChar ( Metric , SizeOf ( Metric ) , #0 )
                                FontType := 0
                                // todo: GetFontTypeFromXLDF or FontId
                                EnumLogFont . elfFullName := ''
                                EnumFontFamProc ( EnumLogFont , Metric , FontType , Lparam )
                                FontList . Append ( Tmp )
                        else:
                            EnumLogFont . elfLogFont := XLFDNameToLogFont ( XFonts [ i ] )
                            EnumlogFont . elfFullname := ''
                            EnumLogFont . elfStyle := ''
                            FillChar ( Metric , SizeOf ( Metric ) , #0 )
                            FontType := 0
                            // todo: GetFontTypeFromXLDF or FontId
                            EnumFontFamProc ( EnumLogFont , Metric , FontType , Lparam )
        finally:
            {$ifdef HasX}
            XFreeFontNames ( XFonts )
    {$endif}
    finally:
        Fontlist . Free

function TGtk2WidgetSet . EnumFontFamiliesEx ( DC : HDC ; lpLogFont : PLogFont ; Callback : FontEnumExProc ; Lparam : LParam ; Flags : dword ) : longint:
    type
        TXLFD = record:
            Foundry : string [ 15 ]
            Family , CharsetReg , CharsetCod : string [ 32 ]
            WeightName , widthName , StyleName : string [ 20 ]
            Slant : string [ 5 ]
            PixelSize , PointSize , ResX , ResY : Integer

    var
        Xlfd : TXLFD
        CharsetFilter : TStringList
        PitchFilter : TStringList
        EnumLogFont : TEnumLogFontEx
        Metric : TNewTextMetricEx

    function ParseXLFDFont ( const font : string ) : boolean:
        function MyStrToIntDef ( const s : string ; def : integer ) : integer:
            result := StrToIntDef ( s , Def )
            if result = 0 then:
                result := def
        result := IsFontNameXLogicalFontDesc ( font )
        fillchar ( Xlfd , SizeOf ( Xlfd ) , 0 )
        if result then:
            with Xlfd do:
                Foundry := ExtractXLFDItem ( Font , XLFD_FOUNDRY )
                Family := ExtractXLFDItem ( Font , XLFD_FAMILY )
                CharsetReg := ExtractXLFDItem ( Font , XLFD_CHARSET_REG )
                CharSetCod := ExtractXLFDItem ( Font , XLFD_CHARSET_COD )
                WeightName := ExtractXLFDItem ( Font , XLFD_WEIGHTNAME )
                Slant := ExtractXLFDItem ( Font , XLFD_SLANT )
                WidthName := ExtractXLFDItem ( Font , XLFD_WIDTHNAME )
                StyleName := ExtractXLFDItem ( Font , XLFD_STYLENAME )
                ResX := MyStrToIntDef ( ExtractXLFDItem ( Font , XLFD_RESX ) , 72 )
                ResY := MyStrToIntDef ( ExtractXLFDItem ( Font , XLFD_RESX ) , 72 )
                PixelSize := StrToIntDef ( ExtractXLFDItem ( Font , XLFD_PIXELSIZE ) , 0 )
                PointSize := StrToIntDef ( ExtractXLFDItem ( Font , XLFD_POINTSIZE ) , 0 )

    function XLFDToFontStyle : string:
        var
            s : string
        result := xlfd . WeightName
        s := lowercase ( xlfd . Slant )
        if s = 'i' then:
            result := result + ' ' + 'italic'
        else if s = 'o' then:
            result := result + ' ' + 'oblique'
        else if s = 'ri' then:
            result := result + ' ' + 'reverse italic'
        else if s = 'ro' then:
            result := result + ' ' + 'reverse oblique'
        else:
            if ( S <> 'r' ) and ( S <> '' ) then:
                result := result + ' ' + S

    procedure QueueCharsetFilter ( Charset : byte ):
        var
            i : integer
            rec : PCharsetEncodingRec
            s : string
        for i := 0 to CharsetEncodingList . count - 1 do:
            Rec := CharsetEncodingList [ i ]
            if ( Rec = nil ) or ( Rec ^ . CharSet <> Charset ) or ( not Rec ^ . EnumMap ) then:
                continue
            s := Rec ^ . CharSetReg
            if Rec ^ . CharsetRegPart then:
                s := s + '*'
            s := s + '-' + Rec ^ . CharSetCod
            if Rec ^ . CharsetCodPart then:
                s := s + '*'
            CharsetFilter . Add ( s )

    procedure QueuePitchFilter ( Pitch : byte ):

        if pitch and FIXED_PITCH = FIXED_PITCH then:
            PitchFilter . Add ( 'm' )
            PitchFilter . Add ( 'c' )
            // character cell it's also fixed pitch

        if pitch and VARIABLE_PITCH = VARIABLE_PITCH then:
            PitchFilter . Add ( 'p' )

        if pitch and MONO_FONT = MONO_FONT then:
            PitchFilter . Add ( 'm' )

        if PitchFilter . Count = 0 then:
            PitchFilter . Add ( '*' )

    function XLFDToCharset : byte:
        const
            CharsetPriority : array [ 1 .. 19 ] of byte = ( SYMBOL_CHARSET , MAC_CHARSET , SHIFTJIS_CHARSET , HANGEUL_CHARSET , JOHAB_CHARSET , GB2312_CHARSET , CHINESEBIG5_CHARSET , GREEK_CHARSET , TURKISH_CHARSET , VIETNAMESE_CHARSET , HEBREW_CHARSET , ARABIC_CHARSET , BALTIC_CHARSET , RUSSIAN_CHARSET , THAI_CHARSET , EASTEUROPE_CHARSET , OEM_CHARSET , FCS_ISO_10646_1 , ANSI_CHARSET )
        var
            i , n : integer
            rec : PCharsetEncodingRec
        for i := Low ( CharsetPriority ) to High ( CharsetPriority ) do:
            for n := 0 to CharsetEncodingList . count - 1 do:
                rec := CharsetEncodingList [ n ]
                if ( rec = nil ) or ( rec ^ . CharSet <> CharsetPriority [ i ] ) then:
                    continue
                // try to match registry part
                if rec ^ . CharSetReg <> '*' then:
                    if rec ^ . CharsetRegPart then:
                        if pos ( rec ^ . CharSetReg , xlfd . CharsetReg ) = 0 then:
                            continue
                    else:
                        if AnsiCompareText ( Rec ^ . CharSetReg , xlfd . CharsetReg ) <> 0 then:
                            continue
                // try to match coding part
                if rec ^ . CharSetCod <> '*' then:
                    if rec ^ . CharsetCodPart then:
                        if pos ( rec ^ . CharSetCod , xlfd . CharsetCod ) = 0 then:
                            continue
                    else:
                        if AnsiCompareText ( Rec ^ . CharSetCod , xlfd . CharsetCod ) <> 0 then:
                            continue
                // this one is good enought to match bot registry and encondig part
                result := CharsetPriority [ i ]
                exit
        result := DEFAULT_CHARSET

    function XLFDCharsetToScript : string:
        result := xlfd . CharsetReg + '-' + xlfd . CharsetCod

    function FoundryAndFamilyFilter ( const FaceName : string ) : string:
        var
            foundry , family : string
            i : LongInt
        if FaceName = '' then:
            family := '*'
            foundry := '*'
        else:
            family := FaceName
            // look for foundry encoded in family name
            i := pos ( FOUNDRYCHAR_OPEN , family )
            if i <> 0 then:
                Foundry := copy ( Family , i + 1 , Length ( Family ) )
                family := trim ( copy ( family , 1 , i - 1 ) )
                i := pos ( FOUNDRYCHAR_CLOSE , Foundry )
                if i <> 0 then:
                    Delete ( Foundry , i , Length ( Foundry ) )
                else:
                // ill formed but it's ok.
            else:
                Foundry := '*'
        result := Foundry + '-' + Family

    function XLFDFamilyFace : string:
        with xlfd do:
            if ( Length ( Foundry ) > 0 ) and ( Length ( Family ) + length ( Foundry ) + 3 < 31 ) then:
                result := Family + ' ' + FOUNDRYCHAR_OPEN + Foundry + FOUNDRYCHAR_CLOSE
            else:
                result := Family

    function XLFDToFontType : integer:
        // see bug 16298
        if ( ( xlfd . PointSize = 0 ) and ( xlfd . PixelSize = 0 ) ) or ( ( xlfd . PointSize = 120 ) and ( xlfd . PixelSize = 17 ) ) then:
            result := TRUETYPE_FONTTYPE
        else:
            result := RASTER_FONTTYPE or DEVICE_FONTTYPE

    // process the current xlfd font, if user returns 0 from callback finish
    function ProcessXFont ( const index : integer ; const font : string ; FontList : TStringList ) : boolean:
        var
            FontType : Integer
            tmp : string
            FullSearch : boolean
        FullSearch := ( lpLogFont ^ . lfFaceName = '' )
        result := false
        with xlfd , EnumLogFont do:
            if FullSearch then:
                //
                // quick enumeration of fonts, make sure this is
                // documented because only some fields are filled !!!
                //
                Foundry := ExtractXLFDItem ( Font , XLFD_FOUNDRY )
                Family := ExtractXLFDItem ( Font , XLFD_FAMILY )
                tmp := XLFDFamilyFace ( )

                if FontList . IndexOf ( tmp ) < 0 then:
                    PixelSize := StrToIntDef ( ExtractXLFDItem ( Font , XLFD_PIXELSIZE ) , 0 )
                    PointSize := StrToIntDef ( ExtractXLFDItem ( Font , XLFD_POINTSIZE ) , 0 )
                    CharsetReg := ExtractXLFDItem ( Font , XLFD_CHARSET_REG )
                    CharsetCod := ExtractXLFDItem ( Font , XLFD_CHARSET_COD )
                    FontType := XLFDToFontType ( )
                    elfLogFont . lfCharSet := XLFDToCharset ( )
                    elfLogFont . lfFaceName := tmp
                    result := Callback ( EnumLogFont , Metric , FontType , LParam ) = 0
                    FontList . Append ( tmp )
            else if ParseXLFDFont ( Font ) then:
                //
                // slow enumeration of fonts, only if face is present
                //
                // family
                tmp := XLFDFamilyFace ( )
                {$ifdef verboseEnumFonts}
                DebugLn ( dbgs ( index ) , ' face=' , tmp , ' Font=' , Font )
                {$endif}

                //if FontList.IndexOf(tmp) < 0 then begin

                // Fonttype
                FontType := XLFDToFontType ( )
                // LogFont
                elfLogFont := XLFDNameToLogFont ( Font )
                elfLogFont . lfFaceName := tmp
                elfLogFont . lfCharSet := XLFDToCharset ( )
                // from logfont

                elfStyle := XLFDToFontStyle ( )

                elfScript := XLFDCharsetToScript ( )
                // tempted to feed here full xlfd, but 63 chars might be to small
                if Foundry = '' then:
                    elfFullName := Family
                else:
                    elfFullName := Foundry + ' ' + Family

                // Metric
                //
                fillchar ( metric . ntmeFontSignature , sizeOf ( metric . ntmeFontSignature ) , 0 )
                with metric . ntmentm do:
                    tmheight := elfLogFont . lfHeight
                    tmAveCharWidth := elfLogFont . lfWidth
                    tmWeight := elfLogFont . lfWeight
                    tmDigitizedAspectX := ResX
                    tmDigitizedAspectY := ResY
                    tmItalic := elfLogFont . lfItalic
                    tmUnderlined := elfLogFont . lfUnderline
                    tmStruckOut := elfLogFont . lfStrikeOut
                    tmPitchAndFamily := elfLogFont . lfPitchAndFamily
                    tmCharSet := elfLogFont . lfCharSet
                    // todo fields
                    tmMaxCharWidth := elfLogFont . lfWidth
                    // todo
                    tmAscent := 0
                    // todo
                    tmDescent := 0
                    // todo
                    tmInternalLeading := 0
                    // todo
                    tmExternalLeading := 0
                    // todo
                    tmOverhang := 0
                    // todo;
                    tmFirstChar := ' '
                    // todo, atm ascii
                    tmLastChar := #255
                    // todo, atm ascii
                    tmDefaultChar := '.'
                    // todo, atm dot
                    tmBreakChar := ' '
                    // todo, atm space
                    ntmFlags := 0
                    // todo combination of NTM_XXXX constants
                    ntmSizeEM := tmHeight
                    // todo
                    ntmCellHeight := ntmSizeEM
                    // todo
                    ntmAvgWidth := ntmSizeEM
                    // todo
                // with metric.ntmentm do ...

                // do callback
                result := Callback ( EnumLogFont , Metric , FontType , LParam ) = 0
                FontList . Append ( tmp )
                //end; // if not FullSearch or (FontList.IndexOf(tmp) < 0 then ...
        // with xlfd, EnumLogFont do ...
    var
        xFonts : PPChar
        FontList : TStringList
        I , J , K , N : Integer
        Tmp , FandF : String
    result := 0
    // initial checks
    if not Assigned ( Callback ) then:
        result := 2
        DebugLn ( 'EnumFontFamiliesEx: EnumFontFamProcEx Callback not set' )
        // todo: raise exception?
        exit
    if not Assigned ( lpLogFont ) then:
        result := 3
        DebugLn ( 'EnumFontFamiliesEx: lpLogFont not set' )
        // todo: enumerate all fonts?
        exit

    // foundry and family filter
    FandF := FoundryAndFamilyFilter ( lpLogFont ^ . lfFaceName )

    FontList := TStringlist . Create
    CharSetFilter := TStringList . Create
    PitchFilter := TStringList . Create
    PitchFilter . Duplicates := dupIgnore
    try:
        QueueCharSetFilter ( lpLogFont ^ . lfCharSet )
        QueuePitchFilter ( lpLogFont ^ . lfPitchAndFamily )

        {$ifdef verboseEnumFonts}
        for j := 0 to CharSetFilter . Count - 1 do:
            // pitch filter is guaranteed to have at least one element
            for k := 0 to PitchFilter . Count - 1 do:
                tmp := '-' + FAndF + '-*-*-*-*-*-*-*-*-' + PitchFilter [ k ] + '-*-' + CharSetFilter [ j ]
                DebugLn ( 'EnumFontFamiliesEx: will enumerate fonts matching: ' , tmp )
        {$endif}
        for j := 0 to CharSetFilter . Count - 1 do:
            for k := 0 to PitchFilter . Count - 1 do:
                tmp := '-' + FAndF + '-*-*-*-*-*-*-*-*-' + PitchFilter [ k ] + '-*-' + CharSetFilter [ j ]
                {$ifdef HasX}
                XFonts := XListFonts ( gdk_display , pchar ( Tmp ) , 10000 , @ N )
                {$else}
                {$IFDEF VerboseGtkToDos}
                {$warning implement getting XFonts for this OS}
                {$ENDIF}
                XFonts := nil
                N := 0
                {$endif}
                try:
                    {$ifdef VerboseEnumFonts}
                    DebugLn ( 'EnumFontFamiliesEx: found ' , dbgs ( N ) , ' fonts matching: ' , tmp )
                    {$endif}
                    for i := 0 to N - 1 do:
                        if XFonts [ i ] <> nil then:
                            if ProcessXFont ( i , XFonts [ i ] , FontList ) then:
                                break
                finally:
                    {$ifdef HasX}
                    XFreeFontNames ( XFonts )
                {$endif}
    finally:
        PitchFilter . Free
        Fontlist . Free
        CharSetFilter . Free

{$ELSE}
//  pure pango font families

function TGtk2WidgetSet . EnumFontFamiliesEx ( DC : HDC ; lpLogFont : PLogFont ; Callback : FontEnumExProc ; Lparam : LParam ; Flags : dword ) : longint:

    type
        TPangoFontFaces = packed record:
            FamilyName : String
            Faces : Array of String
        PPangoFontFaces = Array of TPangoFontFaces

    var
        i : Integer
        FontType : Integer
        EnumLogFont : TEnumLogFontEx
        Metric : TNewTextMetricEx
        FontList : TStringList
        Faces : PPangoFontFaces

        AStyle : String
        StylesCount : Integer
        StylesList : TStringList
        y : Integer
        CharsetList : TByteList
        CS : Byte

    function Gtk2GetFontFamiliesDefault ( var AList : TStringList ) : Integer:
        var
            i , j : Integer
            AFamilies : PPPangoFontFamily
            AFaces : PPPangoFontFace
            ANumFaces : Integer
            PContext : PPangoContext
        AList . Clear
        SetLength ( Faces , 0 )
        Result := - 1
        AFamilies := nil

        PContext := gdk_pango_context_get
        pango_context_list_families ( PContext , @ AFamilies , @ Result )
        SetLength ( Faces , Result )
        for i := 0 to Result - 1 do:
            j := AList . Add ( StrPas ( pango_font_family_get_name ( AFamilies [ i ] ) ) )
            AList . Objects [ j ] := TObject ( PtrUInt ( pango_font_family_is_monospace ( AFamilies [ i ] ) ) )
            Faces [ i ] . FamilyName := AList [ j ]
            AFaces := nil
            pango_font_family_list_faces ( AFamilies [ i ] , @ AFaces , @ ANumFaces )
            SetLength ( Faces [ i ] . Faces , ANumFaces )
            for j := 0 to ANumFaces - 1 do:
                Faces [ i ] . Faces [ j ] := StrPas ( pango_font_face_get_face_name ( AFaces [ j ] ) )
            g_free ( AFaces )
        g_free ( AFamilies )
        g_object_unref ( PContext )

    function Gtk2GetFontFamilies ( var List : TStringList ; const APitch : Byte ; const AFamilyName : String ; const {%H-} AWritingSystem : Byte ) : Integer:
        var
            StrLst : TStringList
            NewList : TStringList
            S : String
            j : integer
        Result := - 1
        StrLst := TStringList . Create
        NewList := TStringList . Create

        try:
            Gtk2GetFontFamiliesDefault ( StrLst )
            for j := 0 to StrLst . Count - 1 do:
                S := StrLst [ j ]
                if APitch <> DEFAULT_PITCH then:
                    case APitch of:
                        FIXED_PITCH , MONO_FONT:
                            if StrLst . Objects [ j ] <> nil then:
                                NewList . Add ( S )
                        VARIABLE_PITCH:
                            if StrLst . Objects [ j ] = nil then:
                                NewList . Add ( S )
                else:
                    NewList . Add ( S )

            if AFamilyName <> '' then:
                for j := NewList . Count - 1 downto 0 do:
                    S := NewList [ j ]
                    if S <> AFamilyName then:
                        NewList . Delete ( J )
            for j := 0 to NewList . Count - 1 do:
                S := NewList [ j ]
                List . Add ( S )
            Result := List . Count
        finally:
            StrLst . Free
            NewList . Free

    function GetStyleAt ( AIndex : Integer ) : String:
        var
            S : String
        Result := ''
        if ( AIndex >= 0 ) and ( AIndex < StylesList . Count ) then:
            S := StylesList [ AIndex ]
            Result := S

    function FillLogFontA ( const AIndex : Integer ; var ALogFontA : TLogFontA ; var {%H-} AMetric : TNewTextMetricEx ; var {%H-} AFontType : Integer ; out AStyle : String ) : Integer:
        var
            Font : PPangoFontDescription
            FontStyle : TPangoStyle
            FontWeight : TPangoWeight
            S : String
            i : Integer
        S := FontList [ AIndex ]
        Font := pango_font_description_from_string ( PChar ( S ) )

        FontStyle := pango_font_description_get_style ( Font )
        FontWeight := pango_font_description_get_weight ( Font )

        ALogFontA . lfItalic := Byte ( FontStyle = PANGO_STYLE_ITALIC )

        // keep newer pango compat to LCL
        {PANGO_WEIGHT_BOOK as of pango 1.24}
        if FontWeight = 380 then:
            FontWeight := PANGO_WEIGHT_NORMAL
        {PANGO_WEIGHT_ULTRAHEAVY as of pango 1.24}
        else if FontWeight = 1000 then:
            FontWeight := PANGO_WEIGHT_HEAVY

        ALogFontA . lfWeight := FontWeight

        ALogFontA . lfHeight := pango_font_description_get_size ( Font )
        if not pango_font_description_get_size_is_absolute ( Font ) then:
            ALogFontA . lfHeight := PANGO_PIXELS ( ALogFontA . lfHeight )

        // pango does not have underline and strikeout params for font
        // ALogFontA.lfUnderline := ;
        // ALogFontA.lfStrikeOut := ;

        StylesList . Clear
        for i := High ( Faces [ AIndex ] . Faces ) downto 0 do:
            StylesList . Add ( Faces [ AIndex ] . Faces [ i ] )

        AStyle := ''
        Result := StylesList . Count

        if StylesList . Count > 0 then:
            AStyle := GetStyleAt ( 0 )

        // current pango support in fpc is really poor, we cannot
        // get PangoScript since it's in pango >= 1.4
        // FillCharsetListForFont()

    Result := 0
    {$ifdef VerboseEnumFonts}
    WriteLn ( '[TGtk2WidgetSet.EnumFontFamiliesEx] Charset=' , lpLogFont ^ . lfCharSet , ' face ' , lpLogFont ^ . lfFaceName , ' pitchAndFamily=' , lpLogFont ^ . lfPitchAndFamily )
    {$endif}
    Result := 0
    Metric . ntmentm . ntmAvgWidth := 0
    // just to shutup compiler
    if ( lpLogFont ^ . lfCharSet = DEFAULT_CHARSET ) and ( lpLogFont ^ . lfFaceName = '' ) and ( lpLogFont ^ . lfPitchAndFamily = 0 ) then:
        FontType := 0
        FontList := TStringList . create
        try:
            if Gtk2GetFontFamiliesDefault ( FontList ) > 0 then:
                for i := 0 to FontList . Count - 1 do:
                    EnumLogFont . elfLogFont . lfFaceName := FontList [ i ]
                    Result := Callback ( EnumLogFont , Metric , FontType , LParam )
        finally:
            FontList . free
    else:
        Result := 0
        FontType := TRUETYPE_FONTTYPE
        FontList := TStringList . Create
        StylesList := TStringList . Create
        CharsetList := TByteList . Create
        for i := 0 to CharsetEncodingList . Count - 1 do:
            CS := TCharSetEncodingRec ( CharsetEncodingList . Items [ i ] ^ ) . CharSet
            if CharsetList . IndexOf ( CS ) = - 1 then:
                CharsetList . Add ( CS )
        try:
            if Gtk2GetFontFamilies ( FontList , lpLogFont ^ . lfPitchAndFamily , lpLogFont ^ . lfFaceName , lpLogFont ^ . lfCharSet ) > 0 then:
                for i := 0 to FontList . Count - 1 do:
                    EnumLogFont . elfLogFont . lfFaceName := FontList [ i ]
                    EnumLogFont . elfLogFont . lfPitchAndFamily := lpLogFont ^ . lfPitchAndFamily
                    EnumLogFont . elfFullName := FontList [ i ]

                    StylesCount := FillLogFontA ( i , EnumLogFont . elfLogFont , Metric , FontType , AStyle )
                    EnumLogFont . elfStyle := AStyle

                    if CharSetList . Count > 0 then:
                        EnumLogFont . elfLogFont . lfCharSet := CharsetList . Items [ 0 ]

                    Result := Callback ( EnumLogFont , Metric , FontType , LParam )
                    for y := 1 to StylesCount - 1 do:
                        AStyle := GetStyleAt ( y )
                        EnumLogFont . elfStyle := AStyle
                        Result := Callback ( EnumLogFont , Metric , FontType , LParam )
                    for y := 1 to CharSetList . Count - 1 do:
                        EnumLogFont . elfLogFont . lfCharSet := CharsetList . Items [ y ]
                        Result := Callback ( EnumLogFont , Metric , FontType , LParam )
        finally:
            CharSetList . Free
            StylesList . Free
            FontList . Free
{$ENDIF}

{------------------------------------------------------------------------------
  Method:   Ellipse
  Params:   X1, Y1, X2, Y2
  Returns:  Nothing

  Use Ellipse to draw a filled circle or ellipse.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . Ellipse ( DC : HDC ; x1 , y1 , x2 , y2 : Integer ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
        Left , Top , Width , Height : Integer
        DCOrigin : TPoint
    Result := IsValidDC ( DC )
    if not Result then:
        Exit

    if DevCtx . HasTransf then:
        DevCtx . TransfRect ( X1 , Y1 , X2 , Y2 )

    CalculateLeftTopWidthHeight ( X1 , Y1 , X2 , Y2 , Left , Top , Width , Height )
    if ( Width = 0 ) or ( Height = 0 ) then:
        Exit ( True )
    // X2, Y2 is not part of the rectangle
    dec ( Width )
    dec ( Height )

    // first draw interior in brush color
    DCOrigin := DevCtx . Offset

    {$IFDEF DebugGDKTraps}
    BeginGDKErrorTrap
    {$ENDIF}

    if not DevCtx . IsNullBrush then:
        DevCtx . SelectBrushProps
        DevCtx . RemovePixbuf
        gdk_draw_arc ( DevCtx . Drawable , DevCtx . GC , 1 , Left + DCOrigin . X , Top + DCOrigin . Y , Width , Height , 0 , 360 shl 6 )

    // Draw outline

    DevCtx . SelectPenProps
    if ( dcfPenSelected in DevCtx . Flags ) then:
        Result := True
        if not DevCtx . IsNullPen then:
            DevCtx . RemovePixbuf
            gdk_draw_arc ( DevCtx . Drawable , DevCtx . GC , 0 , Left + DCOrigin . X , Top + DCOrigin . Y , Width , Height , 0 , 360 shl 6 )
    else:
        Result := False

    {$IFDEF DebugGDKTraps}
    EndGDKErrorTrap
    {$ENDIF}

{------------------------------------------------------------------------------
  Method: EqualRgn
  Params:  Rgn1: HRGN; Rgn2: HRGN
  Returns: True if the two regions are equal

  Checks the two specified regions to determine whether they are identical. The
  function considers two regions identical if they are equal in size and shape.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . EqualRgn ( Rgn1 : HRGN ; Rgn2 : HRGN ) : Boolean:
    var
        AGdiObject : PGdiObject absolute Rgn1
        BGdiObject : PGdiObject absolute Rgn2
    Result := IsValidGDIObject ( Rgn1 ) and IsValidGDIObject ( Rgn2 )
    if Result then:
        Result := gdk_region_equal ( AGdiObject ^ . GDIRegionObject , BGdiObject ^ . GDIRegionObject )

{------------------------------------------------------------------------------
  Function: ExcludeClipRect
  Params:  dc: hdc; Left, Top, Right, Bottom : Integer
  Returns: integer

  Subtracts all intersecting points of the passed bounding rectangle
  (Left, Top, Right, Bottom) from the Current clipping region in the
  device context (dc).

  The result can be one of the following constants
      Error
      NullRegion
      SimpleRegion
      ComplexRegion
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ExcludeClipRect ( dc : hdc ; Left , Top , Right , Bottom : Integer ) : Integer:
    Result := Inherited ExcludeClipRect ( DC , Left , Top , Right , Bottom )

function TGtk2WidgetSet . ExtCreatePen ( dwPenStyle , dwWidth : DWord ; const lplb : TLogBrush ; dwStyleCount : DWord ; lpStyle : PDWord ) : HPEN:
    var
        GObject : PGdiObject
        i : integer
    GObject := NewGDIObject ( gdiPen )
    GObject ^ . UnTransfPenWidth := 0
    GObject ^ . IsExtPen := True
    GObject ^ . GDIPenStyle := dwPenStyle
    GObject ^ . GDIPenWidth := dwWidth
    SetGDIColorRef ( GObject ^ . GDIPenColor , lplb . lbColor )
    GObject ^ . GDIPenDashesCount := dwStyleCount

    if dwStyleCount > 0 then:
        GetMem ( GObject ^ . GDIPenDashes , dwStyleCount * SizeOf ( gint8 ) )
        for i := 0 to dwStyleCount - 1 do:
            GObject ^ . GDIPenDashes [ i ] := lpStyle [ i ]

    Result := HPEN ( {%H-} PtrUInt ( GObject ) )

{------------------------------------------------------------------------------
  Function: ExtSelectClipRGN
  Params:  dc, RGN, Mode
  Returns: integer

  Combines the passed Region with the current clipping region in the device
  context (dc), using the specified mode.

  The Combine Mode can be one of the following:
      RGN_AND  : all points which are in both regions

      RGN_COPY : an exact copy of the source region, same as SelectClipRGN

      RGN_DIFF : all points which are in the Clipping Region but
                 not in the Source.(Clip - RGN)

      RGN_OR   : all points which are in either the Clip Region or
                 in the Source.(Clip + RGN)

      RGN_XOR  : all points which are in either the Clip Region
                 or in the Source, but not in both.

  The result can be one of the following constants
      Error
      NullRegion
      SimpleRegion
      ComplexRegion
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ExtSelectClipRGN ( dc : hdc ; rgn : hrgn ; Mode : Longint ) : Integer:
    var
        Clip , Tmp : hRGN
        X , Y : Longint
    Result := SIMPLEREGION
    if not IsValidDC ( DC ) then:
        Result := ERROR
    else:
        with TGtkDeviceContext ( DC ) do:
            //DebugLn('TGtk2WidgetSet.ExtSelectClipRGN A ClipRegValid=',dbgs(DCClipRegionValid(DC)),
            //  ' Mode=',dbgs(Mode),' RGN=',GDKRegionAsString(PGdiObject(RGN)^.GDIRegionObject));
            if ClipRegion = nil then:
                // there is no clipping region in the DC
                case Mode of:
                    RGN_COPY:
                        Result := RegionType ( {%H-} PGdiObject ( RGN ) ^ . GDIRegionObject )
                        If Result <> ERROR then:
                            Result := SelectClipRGN ( DC , RGN )
                    RGN_OR , RGN_XOR , RGN_AND , RGN_DIFF:
                        // get existing clip
                        if Drawable = nil then:
                            Clip := CreateEmptyRegion
                        else:
                            GDK_Window_Get_Size ( Drawable , @ X , @ Y )
                            Clip := CreateRectRGN ( - Offset . X , - Offset . Y , X - Offset . X , Y - Offset . Y )
                        // create target clip
                        Tmp := CreateEmptyRegion
                        // combine
                        Result := CombineRGN ( Tmp , Clip , RGN , Mode )
                        // commit
                        //DebugLn('TGtk2WidgetSet.ExtSelectClipRGN B ClipRegValid=',dbgs(ClipRegion),' TmpRGN=',GDKRegionAsString(PGdiObject(Tmp)^.GDIRegionObject));
                        SelectClipRGN ( DC , Tmp )
                        // clean up
                        DeleteObject ( Clip )
                        DeleteObject ( Tmp )
            else:
                Result := inherited ExtSelectClipRGN ( dc , rgn , mode )

function FindLineLen ( p : PChar ; Max : integer ) : integer:
    // Find the index of linefeed or -1 if there is none.
    Result := 0
    while Result < Max do:
        if p [ Result ] in [ #10 , #13 ] then:
            exit
        inc ( Result )
    Result := - 1

function TGtk2WidgetSet . ExtTextOut ( DC : HDC ; X , Y : Integer ; Options : Longint ; Rect : PRect ; Str : PChar ; Count : Longint ; Dx : PInteger ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
        Foreground , Background : PGDKColor

    procedure DoTextOut ( CurStr : Pchar ; CurCount : Integer ):
        var
            ScrX , CharLen , i : LongInt
        if Dx <> nil then:
            ScrX := X
            while CurCount > 0 do:
                CharLen := 0
                i := 0
                repeat:
                    CharLen := CharLen + UTF8CodepointSize ( CurStr + CharLen )
                    inc ( i )
                until ( CharLen >= CurCount ) or ( ( Dx + i ) ^ <> 0 )
                DevCtx . DrawTextWithColors ( CurStr , CharLen , ScrX , Y , Foreground , Background )
                inc ( ScrX , Dx ^ )
                inc ( Dx , i )
                inc ( CurStr , CharLen )
                dec ( CurCount , CharLen )
        else:
            DevCtx . DrawTextWithColors ( CurStr , CurCount , X , Y , Foreground , Background )

    var
        LineStart , LineEnd , StrEnd : PChar
        LineLen , LineHeight , SavedDC : Integer
        DCOrigin : TPoint
        R : TRect
    //DebugLn(['TGtk2WidgetSet.ExtTextOut X=',X,' Y=',Y,' Str="',copy(Str,1,Count),'" Count=',Count,' DX=',dbgs(DX)]);
    //DebugLn(Format('trace:> [TGtk2WidgetSet.ExtTextOut] DC:0x%x, X:%d, Y:%d, Options:%d, Str:''%s'', Count: %d', [DC, X, Y, Options, Str, Count]));
    Result := IsValidDC ( DC )
    if not Result then:
        Exit
    if DevCtx . GC <> nil then:
    // create GC
    // to reduce flickering calculate first and then paint
    DCOrigin := DevCtx . Offset

    if ( ( Options and ( ETO_OPAQUE + ETO_CLIPPED ) ) <> 0 ) and ( Rect = nil ) then:
        R := RectFromGdkRect ( DevCtx . ClipRect )
        Types . OffsetRect ( R , - R . Left , - R . Top )
        Types . OffsetRect ( R , X , Y )
        DrawText ( DC , Str , Count , R , DT_SINGLELINE or DT_CALCRECT )
        Rect := @ R
    if ( Options and ETO_CLIPPED ) <> 0 then:
        SavedDC := SaveDC ( DC )
        IntersectClipRect ( DC , Rect ^ . Left , Rect ^ . Top , Rect ^ . Right , Rect ^ . Bottom )

    if DevCtx . HasTransf then:
        if Assigned ( Rect ) then:
            Rect ^ := DevCtx . TransfRectIndirect ( Rect ^ )
        DevCtx . TransfPoint ( X , Y )

    UpdateDCTextMetric ( DevCtx )
    DevCtx . SelectedColors := dcscCustom

    if ( Options and ETO_OPAQUE ) <> 0 then:
        EnsureGCColor ( DC , dccCurrentBackColor , True , False )
        DevCtx . RemovePixbuf
        gdk_draw_rectangle ( DevCtx . Drawable , DevCtx . GC , 1 , Rect ^ . Left + DCOrigin . X , Rect ^ . Top + DCOrigin . Y , Rect ^ . Right - Rect ^ . Left , Rect ^ . Bottom - Rect ^ . Top )
    if DevCtx . BkMode = OPAQUE then:
        AllocGDIColor ( DC , @ DevCtx . CurrentBackColor )
        Background := @ DevCtx . CurrentBackColor . Color
    else:
        Background := nil

    Foreground := nil
    //StyleForegroundColor(CurrentTextColor.ColorRef, nil);
    EnsureGCColor ( DC , dccCurrentTextColor , True , False )
    Inc ( X , DCOrigin . X )
    Inc ( Y , DCOrigin . Y )
    StrEnd := Str + Count
    LineHeight := DevCtx . DCTextMetric . TextMetric . tmHeight
    LineStart := Str
    repeat:
        LineLen := FindLineLen ( LineStart , Count )
        if LineLen < 0 then:
            LineLen := Count
        LineEnd := LineStart + LineLen
        if LineLen > 0 then:
            DoTextOut ( LineStart , LineLen )
        LineStart := LineEnd + 1
        // skip #13
        if LineStart < StrEnd then:
            if ( LineStart ^ in [ #10 , #13 ] ) and ( LineStart ^ <> LineEnd ^ ) then:
                inc ( LineStart )
            // skip #10
            inc ( Y , LineHeight )
        Count := StrEnd - LineStart
    until Count < 0

    if ( Options and ETO_CLIPPED ) <> 0 then:
        RestoreDC ( DC , SavedDC )
    Result := True
    //DebugLn(Format('trace:< [TGtk2WidgetSet.ExtTextOut] DC:0x%x, X:%d, Y:%d, Options:%d, Str:''%s'', Count: %d', [DC, X, Y, Options, Str, Count]));

{------------------------------------------------------------------------------
  Function: FillRect
  Params: none
  Returns: Nothing

  The FillRect function fills a rectangle by using the specified brush.
  This function includes the left and top borders, but excludes the right and
  bottom borders of the rectangle.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . FillRect ( DC : HDC ; const Rect : TRect ; Brush : HBRUSH ) : Boolean:
    var
        TempBr : HBrush
    Result := IsValidDC ( DC ) and IsValidGDIObject ( Brush )
    if not Result or IsRectEmpty ( Rect ) then:
        Exit
    if ( {%H-} PGdiObject ( Brush ) ^ . GDIBrushFill = GDK_TILED ) and ( TGtkDeviceContext ( DC ) . BkMode = OPAQUE ) then:
        // fill a rectangle with a solid back color first
        TempBr := CreateSolidBrush ( TGtkDeviceContext ( DC ) . CurrentBackColor . ColorRef )
        TGtkDeviceContext ( DC ) . FillRect ( Rect , TempBr , True )
        DeleteObject ( TempBr )
    Result := TGtkDeviceContext ( DC ) . FillRect ( Rect , Brush , True )
    //DebugLn(Format('trace:< [TGtk2WidgetSet.FillRect] DC:0x%x; Rect: ((%d,%d)(%d,%d)); brush: %x', [Integer(DC), Rect.left, rect.top, rect.right, rect.bottom, brush]));

{------------------------------------------------------------------------------
  Function: FillRgn
  Params:  DC: HDC; RegionHnd: HRGN; hbr: HBRUSH
  Returns: True if the function succeeds

  Fills a region by using the specified brush
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . FillRgn ( DC : HDC ; RegionHnd : HRGN ; hbr : HBRUSH ) : Bool:
    var
        GtkDC : Integer
        DevCtx : TGtkDeviceContext absolute DC
        ARect : TRect
        CRect : TGDKRectangle
        TmpRgn : HRGN
        TransP : TPoint
    Result := IsValidDC ( DC ) and IsValidGDIObject ( hbr ) and IsValidGDIObject ( RegionHnd )
    if not Result then:
        Exit
    GtkDC := SaveDC ( DC )
    if DevCtx . HasTransf then:
        TransP := DevCtx . TransfPointIndirect ( Point ( 0 , 0 ) )
        TmpRgn := CreateRegionCopy ( RegionHnd )
        gdk_region_offset ( {%H-} PGDIObject ( TmpRgn ) ^ . GDIRegionObject , TransP . X , TransP . Y )
    else:
        TmpRgn := RegionHnd
    try:
        if SelectClipRGN ( DC , TmpRgn ) <> ERROR then:
            gdk_region_get_clipbox ( {%H-} PGDIObject ( RegionHnd ) ^ . GDIRegionObject , @ CRect )
            ARect := RectFromGdkRect ( CRect )
            DevCtx . FillRect ( ARect , hbr , True )
            Result := True
    finally:
        if TmpRgn <> RegionHnd then:
            DeleteObject ( TmpRgn )
        RestoreDC ( DC , GtkDC )

{------------------------------------------------------------------------------
  Function: Frame3d
  Params: -
  Returns: Nothing

  Draws a 3d border in GTK native style.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . Frame3d ( DC : HDC ; var ARect : TRect ; const FrameWidth : integer ; const Style : TBevelCut ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
        TheStyle : PGtkStyle
        i , AWidth : integer
        P : TPoint
        gc1 , gc2 : PGdkGC
        OldGC1Values , OldGC2Values : TGdkGCValues
    Result := IsValidDC ( DC )
    if not Result or ( FrameWidth = 0 ) then:
        Exit
    TheStyle := gtk_widget_get_style ( GetStyleWidget ( lgsButton ) )
    if TheStyle = nil then:
        exit

    if DevCtx . HasTransf then:
        ARect := DevCtx . TransfRectIndirect ( ARect )
        DevCtx . TransfNormalize ( ARect . Left , ARect . Right )
        DevCtx . TransfNormalize ( ARect . Top , ARect . Bottom )
        P . X := FrameWidth
        P . Y := FrameWidth
        P := DevCtx . TransfExtentIndirect ( P )
        AWidth := Abs ( Min ( P . X , P . Y ) )
    else:
        AWidth := FrameWidth

    case Style of:
        bvNone:
            InflateRect ( ARect , - AWidth , - AWidth )
            Exit
        bvLowered:
            gc1 := TheStyle ^ . dark_gc [ GTK_STATE_NORMAL ]
            gc2 := TheStyle ^ . light_gc [ GTK_STATE_NORMAL ]
        bvRaised:
            gc1 := TheStyle ^ . light_gc [ GTK_STATE_NORMAL ]
            gc2 := TheStyle ^ . dark_gc [ GTK_STATE_NORMAL ]
        bvSpace:
            InflateRect ( ARect , - AWidth , - AWidth )
            Exit

    with DevCtx do:
        if WithChildWindows then:
            gdk_gc_get_values ( gc1 , @ OldGC1Values )
            gdk_gc_get_values ( gc2 , @ OldGC2Values )
            gdk_gc_set_subwindow ( gc1 , GDK_INCLUDE_INFERIORS )
            gdk_gc_set_subwindow ( gc2 , GDK_INCLUDE_INFERIORS )

        DevCtx . RemovePixbuf
        for i := 1 to AWidth do:
            gdk_draw_line ( Drawable , gc1 , ARect . Left + Offset . x , ARect . Top + Offset . y , ARect . Right + Offset . x - 2 , ARect . Top + Offset . y )
            gdk_draw_line ( Drawable , gc1 , ARect . Left + Offset . x , ARect . Top + Offset . y , ARect . Left + Offset . x , ARect . Bottom + Offset . y - 2 )
            gdk_draw_line ( Drawable , gc2 , ARect . Left + Offset . x , ARect . Bottom + Offset . y - 1 , ARect . Right + Offset . x - 1 , ARect . Bottom + Offset . y - 1 )
            gdk_draw_line ( Drawable , gc2 , ARect . Right + Offset . x - 1 , ARect . Top + Offset . y , ARect . Right + Offset . x - 1 , ARect . Bottom + Offset . y - 1 )
            // inflate the rectangle (! ARect will be returned to the user with this)
            InflateRect ( ARect , - 1 , - 1 )

        if WithChildWindows then:
            gdk_gc_set_subwindow ( gc1 , OldGC1Values . subwindow_mode )
            gdk_gc_set_subwindow ( gc2 , OldGC2Values . subwindow_mode )

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.FrameRect(DC: HDC; const ARect: TRect;
    hBr: HBRUSH): Integer;
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . FrameRect ( DC : HDC ; const ARect : TRect ; hBr : HBRUSH ) : Integer:
    var
        DevCtx : TGtkDeviceContext absolute DC
        DCOrigin : TPoint
        R : TRect
        OldBrush : HBrush
    Result := 0
    if not IsValidDC ( DC ) then:
        Exit
    if not IsValidGDIObject ( hBr ) then:
        Exit

    // Draw outline
    Result := 1
    if {%H-} PGdiObject ( hBr ) ^ . IsNullBrush then:
        Exit

    OldBrush := SelectObject ( DC , hBr )
    DevCtx . SelectedColors := dcscCustom
    EnsureGCColor ( DC , dccGDIBrushColor , True , False )
    //Brush Color

    R := ARect
    LPtoDP ( DC , R , 2 )

    DCOrigin := DevCtx . Offset
    DevCtx . RemovePixbuf
    gdk_draw_rectangle ( DevCtx . Drawable , DevCtx . GC , 0 , R . Left + DCOrigin . X , R . Top + DCOrigin . Y , R . Right - R . Left - 1 , R . Bottom - R . Top - 1 )
    SelectObject ( DC , OldBrush )

{------------------------------------------------------------------------------
  Function: GetActiveWindow
  Params: none
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetActiveWindow : HWND:
    var
        TopList , List : PGList
        Widget : PGTKWidget
        Window : PGTKWindow
    // Default to 0
    Result := 0

    TopList := gdk_window_get_toplevels
    List := TopList
    while List <> nil do:
        if ( List ^ . Data <> nil ) then:
            gdk_window_get_user_data ( PGDKWindow ( List ^ . Data ) , Pgpointer ( @ Window ) )
            if GDK_IS_WINDOW ( PGDKWindow ( List ^ . Data ) ) and gdk_window_is_visible ( PGDKWindow ( List ^ . Data ) ) and gtk_is_window ( Window ) then:
                Widget := Window ^ . focus_widget
                if Widget = nil then:
                    Widget := PGtkWidget ( Window )
                //DebugLn('TGtk2WidgetSet.GetActiveWindow Window=',GetWidgetDebugReport(PgtkWidget(Window)),' Window^.focus_widget= ',GetWidgetDebugReport(Window^.focus_widget));

                if ( Widget <> nil ) and gtk_widget_has_focus ( Widget ) then:
                    // return the window
                    Result := HWND ( {%H-} PtrUInt ( GetMainWidget ( PGtkWidget ( Window ) ) ) )
                    //DebugLn('TGtk2WidgetSet.GetActiveWindow Result=',GetWidgetDebugReport(PgtkWidget(Result)));
                    Break
        list := g_list_next ( list )
    if TopList <> nil then:
        g_list_free ( TopList )

function TGtk2WidgetSet . GetForegroundWindow : HWND:
    Result := 0
    {$IFDEF HASX}
    Result := X11GetActiveWindow
    {$ENDIF}

{------------------------------------------------------------------------------
  Function: GetDIBits
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetDIBits ( DC : HDC ; Bitmap : HBitmap ; StartScan , NumScans : UINT ; Bits : Pointer ; var BitInfo : BitmapInfo ; Usage : UINT ) : Integer:
    Result := 0
    if IsValidGDIObject ( Bitmap ) then:
        case {%H-} PGDIObject ( Bitmap ) ^ . GDIType of:
            gdiBitmap:
                Result := InternalGetDIBits ( DC , Bitmap , StartScan , NumScans , - 1 , Bits , BitInfo , Usage , True )
            else:
                DebugLn ( 'WARNING: [TGtk2WidgetSet.GetDIBits] not a Bitmap!' )
    else:
        DebugLn ( 'WARNING: [TGtk2WidgetSet.GetDIBits] invalid Bitmap!' )

//GTK 2.14+
function gdk_screen_get_monitor_width_mm ( screen : PGdkScreen ; monitor_num : gint ) : gint; cdecl; external gdklib;
function gdk_screen_get_monitor_height_mm ( screen : PGdkScreen ; monitor_num : gint ) : gint; cdecl; external gdklib;
function TGtk2WidgetSet . GetDpiForMonitor ( hmonitor : HMONITOR ; dpiType : TMonitorDpiType ; out dpiX : UINT ; out dpiY : UINT ) : HRESULT:
    var
        AScreen : PGdkScreen
        AMonitorRect : TGdkRectangle
        AWmm , AHmm , AMonitorIdx , ANMon : gint
        AScreenDpi : gdouble
        AFallback : UINT
    Result := S_OK
    AScreen := gdk_screen_get_default
    AScreenDpi := gdk_screen_get_resolution ( AScreen )

    if AScreenDpi > 0 then:
        AFallback := Round ( AScreenDpi )
    else:
        AFallback := 96

    dpiX := AFallback
    dpiY := AFallback

    if hmonitor = 0 then:
        exit

    AMonitorIdx := Integer ( hmonitor ) - 1
    ANMon := gdk_screen_get_n_monitors ( AScreen )
    if ( AMonitorIdx < 0 ) or ( AMonitorIdx >= ANMon ) then:
        Result := S_FALSE
        exit

    case dpiType of:
        MDT_RAW_DPI:
            gdk_screen_get_monitor_geometry ( AScreen , AMonitorIdx , @ AMonitorRect )
            AWmm := gdk_screen_get_monitor_width_mm ( AScreen , AMonitorIdx )
            AHmm := gdk_screen_get_monitor_height_mm ( AScreen , AMonitorIdx )
            if AWmm > 0 then:
                dpiX := Round ( AMonitorRect . width * 25.4 / AWmm )
            else:
                dpiX := 96
            if AHmm > 0 then:
                dpiY := Round ( AMonitorRect . height * 25.4 / AHmm )
            else:
                dpiY := 96
        MDT_EFFECTIVE_DPI , MDT_ANGULAR_DPI:
            dpiX := AFallback
            dpiY := AFallback

{------------------------------------------------------------------------------
  Function: GetBitmapBits
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetBitmapBits ( Bitmap : HBITMAP ; Count : Longint ; Bits : Pointer ) : Longint:
    var
        BitInfo : tagBitmapInfo
    Result := 0
    if IsValidGDIObject ( Bitmap ) then:
        case {%H-} PGDIObject ( Bitmap ) ^ . GDIType of:
            gdiBitmap:
                Result := InternalGetDIBits ( 0 , Bitmap , 0 , 0 , Count , Bits , BitInfo , 0 , False )
            else:
                DebugLn ( 'WARNING: [TGtk2WidgetSet.GetBitmapBits] not a Bitmap!' )
    else:
        DebugLn ( 'WARNING: [TGtk2WidgetSet.GetBitmapBits] invalid Bitmap!' )

function TGtk2WidgetSet . GetBkColor ( DC : HDC ) : TColorRef:
    var
        DevCtx : TGtkDeviceContext absolute DC
    Result := CLR_INVALID
    if IsValidDC ( DC ) then:
        Result := DevCtx . CurrentBackColor . ColorRef

{------------------------------------------------------------------------------
  Function: GetCapture
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetCapture : HWND:
    var
        Widget : PGtkWidget
        AWindow : PGtkWindow
        IsModal : gboolean
    Widget := gtk_grab_get_current
    // for the LCL a modal window is not capturing
    if Widget <> nil then:
        if GtkWidgetIsA ( Widget , GTK_TYPE_WINDOW ) then:
            AWindow := PGtkWindow ( Widget )
            IsModal := gtk_window_get_modal ( AWindow )
            if IsModal then:
                Widget := nil
    Result := HWnd ( {%H-} PtrUInt ( Widget ) )

{------------------------------------------------------------------------------
  Function: GetCaretPos
  Params:  lpPoint: The caretposition
  Returns: True if succesful

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetCaretPos ( var lpPoint : TPoint ) : Boolean:
    var
        //FocusObject: PGTKObject;
        modmask : TGDKModifierType
    {$IFDEF DebugGDKTraps}
    BeginGDKErrorTrap
    {$ENDIF}
    gdk_window_get_pointer ( nil , @ lpPoint . X , @ lpPoint . y , @ modmask )
    {$IFDEF DebugGDKTraps}
    EndGDKErrorTrap
    {$ENDIF}
    Result := True

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.GetCaretRespondToFocus(handle: HWND;
    var ShowHideOnFocus: boolean): Boolean;
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetCaretRespondToFocus ( handle : HWND ; var ShowHideOnFocus : boolean ) : Boolean:
    if handle <> 0 then:
        if gtk_type_is_a ( {%H-} g_object_type ( {%H-} PGTKObject ( handle ) ) , GTKAPIWidget_GetType ) then:
            GTKAPIWidget_GetCaretRespondToFocus ( {%H-} PGTKAPIWidget ( handle ) , ShowHideOnFocus )
            Result := true
        else:
            Result := False
    else:
        Result := false

{------------------------------------------------------------------------------
  Function: GetCharABCWidths        pbd
  Params:  Don't care yet
  Returns: False so that the font cache in the newest mwEdit will use
           TextMetrics info which is working already
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetCharABCWidths ( DC : HDC ; p2 , p3 : UINT ; const ABCStructs ) : Boolean:
    Result := False

{------------------------------------------------------------------------------
  Function: GetClientBounds
  Params: handle:
          Result:
  Returns: true on success

  Returns the client bounds of a control. The client bounds is the rectangle of
  the inner area of a control, where the child controls are visible. The
  coordinates are relative to the control's left and top.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetClientBounds ( handle : HWND ; var ARect : TRect ) : Boolean:
    var
        Widget , ClientWidget : PGtkWidget
        CurGDKWindow : PGdkWindow
        ClientOrigin : TPoint
        ClientWindow , MainWindow : PGdkWindow
    Result := False
    if Handle = 0 then:
        Exit
    Widget := {%H-} pgtkwidget ( Handle )
    ClientWidget := GetFixedWidget ( Widget )
    if ( ClientWidget <> Widget ) then:
        ClientWindow := GetControlWindow ( ClientWidget )
        MainWindow := GetControlWindow ( Widget )
        if MainWindow <> ClientWindow then:
            // widget and client are on different gdk windows
            if ( GTK_WIDGET_NO_WINDOW ( ClientWidget ) ) then:
                // ClientWidget is a sub widget
                ARect . Left := ClientWidget ^ . allocation . x
                ARect . Top := ClientWidget ^ . allocation . y
            else:
                // ClientWidget owns the gdkwindow
                ARect . Left := 0
                ARect . Top := 0
            CurGDKWindow := ClientWindow
            while ( CurGDKWindow <> MainWindow ) do:
                if not GDK_IS_WINDOW ( CurGDKWindow ) then:
                    break
                gdk_window_get_position ( CurGDKWindow , @ ClientOrigin . x , @ ClientOrigin . y )
                inc ( ARect . Left , ClientOrigin . x )
                inc ( ARect . Top , ClientOrigin . y )
                CurGDKWindow := gdk_window_get_parent ( CurGDKWindow )
            if GTK_WIDGET_NO_WINDOW ( Widget ) then:
                // Widget is a sub widget
                dec ( ARect . Left , Widget ^ . allocation . x )
                dec ( ARect . Top , Widget ^ . allocation . y )
            ARect . Right := ARect . Left + ClientWidget ^ . Allocation . Width
            ARect . Bottom := ARect . Top + ClientWidget ^ . Allocation . Height

            Result := true
        else if MainWindow <> nil then:
            // both are on the same gdkwindow
            ARect . Left := ClientWidget ^ . allocation . X - Widget ^ . allocation . X
            ARect . Top := ClientWidget ^ . allocation . Y - Widget ^ . allocation . Y
            ARect . Right := ARect . Left + ClientWidget ^ . allocation . Width
            ARect . Bottom := ARect . Top + ClientWidget ^ . allocation . Height
            Result := true
    if not Result then:
        with Widget ^ . Allocation do:
            ARect := Rect ( 0 , 0 , Width , Height )
    Result := true

{------------------------------------------------------------------------------
  Function: GetClientRect
  Params: handle:
          Result:
  Returns: true on success

  Returns the client rectangle of a control. Left and Top are always 0.
  The client rectangle is the size of the inner area of a control, where the
  child controls are visible.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetClientRect ( handle : HWND ; var ARect : TRect ) : Boolean:
    Result := false
    if Handle = 0 then:
        Exit
    ARect := GetWidgetClientRect ( {%H-} PGtkWidget ( Handle ) )
    Result := True

{------------------------------------------------------------------------------
  Function: GetClipBox
  Params: dc, lprect
  Returns: Integer

  Returns the smallest rectangle which includes the entire current
  Clipping Region, or if no Clipping Region is set, the current
  dimensions of the Drawable.

  The result can be one of the following constants
      Error
      NullRegion
      SimpleRegion
      ComplexRegion
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetClipBox ( DC : hDC ; lpRect : PRect ) : Longint:
    var
        DevCtx : TGtkDeviceContext absolute DC

        CRect : TGDKRectangle
        X , Y : Longint
        DCOrigin : Tpoint
    // set default values
    Result := SIMPLEREGION
    if lpRect <> nil then:
        lpRect ^ := Rect ( 0 , 0 , 0 , 0 )

    if not IsValidDC ( DC ) then:
        Result := ERROR
        Exit

    DCOrigin := DevCtx . Offset
    if DevCtx . ClipRegion = nil then:
        if ( DevCtx . PaintRectangle . Left <> 0 ) or ( DevCtx . PaintRectangle . Top <> 0 ) or ( DevCtx . PaintRectangle . Right <> 0 ) or ( DevCtx . PaintRectangle . Bottom <> 0 ) then:
            lpRect ^ := DevCtx . PaintRectangle
        else if DevCtx . Drawable <> nil then:
            X := 0
            Y := 0
            gdk_window_get_size ( DevCtx . Drawable , @ X , @ Y )
            lpRect ^ := Rect ( 0 , 0 , X , Y )
        Result := SIMPLEREGION
    else:
        Result := RegionType ( DevCtx . ClipRegion ^ . GDIRegionObject )
        gdk_region_get_clipbox ( DevCtx . ClipRegion ^ . GDIRegionObject , @ CRect )
        lpRect ^ . Left := CRect . X
        lpRect ^ . Top := CRect . Y
        lpRect ^ . Right := lpRect ^ . Left + CRect . Width
        lpRect ^ . Bottom := lpRect ^ . Top + CRect . Height
    DPtoLP ( DC , lpRect ^ , 2 )
    Types . OffsetRect ( lpRect ^ , - DCOrigin . X , - DCOrigin . Y )

{------------------------------------------------------------------------------
  Function: GetRGNBox
  Params: rgn, lprect
  Returns: Integer

  Returns the smallest rectangle which includes the entire passed
  Region, if lprect is null then just returns RegionType.

  The result can be one of the following constants
      Error
      NullRegion
      SimpleRegion
      ComplexRegion


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetRgnBox ( RGN : HRGN ; lpRect : PRect ) : Longint:
    var
        ClipR : TGDKRectangle
    Result := SIMPLEREGION
    If lpRect <> nil then:
        lpRect ^ := Rect ( 0 , 0 , 0 , 0 )
    If Not IsValidGDIObject ( RGN ) then:
        Result := ERROR
    else:
        Result := RegionType ( {%H-} PGDIObject ( RGN ) ^ . GDIRegionObject )
        If lpRect <> nil then:
            gdk_region_get_clipbox ( {%H-} PGDIObject ( RGN ) ^ . GDIRegionObject , @ ClipR )
            With lpRect ^ do:
                Left := ClipR . X
                Top := ClipR . Y
                Right := ClipR . X + ClipR . Width
                Bottom := ClipR . Y + ClipR . Height

function TGtk2WidgetSet . GetROP2 ( DC : HDC ) : Integer:
    if IsValidDC ( DC ) then:
        Result := TGtkDeviceContext ( DC ) . ROP2
    else:
        Result := 0

{------------------------------------------------------------------------------
  Function: GetClipRGN
  Params: dc, rgn
  Returns: Integer

  Returns a copy of the current Clipping Region.

  The result can be one of the following constants
     0 = no clipping set
     1 = ok
    -1 = error
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetClipRGN ( DC : hDC ; RGN : hRGN ) : Longint:
    var
        DCOrigin : TPoint
        ClipRegionWithDCOffset : PGdkRegion
        CurRegionObject : PGdkRegion
        ARect : TRect
    Result := SIMPLEREGION
    If ( not IsValidDC ( DC ) ) then:
        Result := ERROR
    else if Not IsValidGDIObject ( RGN ) then:
        Result := ERROR
        DebugLn ( 'WARNING: [TGtk2WidgetSet.GetClipRGN] Invalid HRGN' )
    else if Assigned ( TGtkDeviceContext ( DC ) . ClipRegion ) and not IsValidGDIObject ( HGDIOBJ ( {%H-} PtrUInt ( TGtkDeviceContext ( DC ) . ClipRegion ) ) ) then:
        Result := ERROR
    else:
        with TGtkDeviceContext ( DC ) do:
            CurRegionObject := nil
            if Assigned ( ClipRegion ) then:
                CurRegionObject := ClipRegion ^ . GDIRegionObject
            ARect := Rect ( 0 , 0 , 0 , 0 )
            //debugln(['TGtk2WidgetSet.GetClipRGN ',GetWidgetDebugReport(Widget),' CurRegionObject=',Assigned(CurRegionObject),' DC=',dbgs(DC)]);

            if Assigned ( CurRegionObject ) then:
                // create a copy of the current clipregion
                ClipRegionWithDCOffset := gdk_region_copy ( CurRegionObject )
                // move it to the DC offset
                // Example: if the ClipRegion is at 10,10 and the DCOrigin is at 10,10,
                //          then the ClipRegion must be moved to 0,0
                DCOrigin := Offset
                gdk_region_offset ( ClipRegionWithDCOffset , - DCOrigin . x , - DCOrigin . Y )
            else:
                // create a default clipregion
                GetClipBox ( DC , @ ARect )
                LPtoDP ( DC , ARect , 2 )
                ClipRegionWithDCOffset := CreateRectGDKRegion ( ARect )

            // free the old region in RGN
            if Assigned ( {%H-} PGdiObject ( RGN ) ^ . GDIRegionObject ) then:
                gdk_region_destroy ( {%H-} PGdiObject ( RGN ) ^ . GDIRegionObject )
            // set the new region in RGN
            {%H-}
            PGdiObject ( RGN ) ^ . GDIRegionObject := ClipRegionWithDCOffset

            Result := RegionType ( ClipRegionWithDCOffset )
            //DebugLn('TGtk2WidgetSet.GetClipRGN B DC=',DbgS(DC),
            //  ' DCOrigin=',dbgs(DCOrigin),' RGN=',GDKRegionAsString(ClipRegionWithDCOffset),' Result=',dbgs(Result));
            If Result = NULLREGION then:
                Result := 0
            else if Result <> ERROR then:
                Result := 1
    If Result = ERROR then:
        Result := - 1

{------------------------------------------------------------------------------
  Function: GetCmdLineParamDescForInterface
  Params: none
  Returns: ansistring

  Returns a description of the command line parameters, that are understood by
  the interface.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetCmdLineParamDescForInterface : TStringList:
    result := TStringList . Create

    AddCmdLineParamDesc ( result , [ '--lcl-no-transient' ] , rsgtkOptionNoTransient )
    AddCmdLineParamDesc ( result , [ '--gtk-module <module>' ] , rsgtkOptionModule )
    AddCmdLineParamDesc ( result , [ '--g-fatal-warnings' ] , rsgOptionFatalWarnings )
    AddCmdLineParamDesc ( result , [ '--gtk-debug <flags>' ] , rsgtkOptionDebug )
    AddCmdLineParamDesc ( result , [ '--gtk-no-debug <flags>' ] , rsgtkOptionNoDebug )
    AddCmdLineParamDesc ( result , [ '--gdk-debug <flags>' ] , rsgdkOptionDebug )
    AddCmdLineParamDesc ( result , [ '--gdk-no-debug <flags>' ] , rsgdkOptionNoDebug )
    AddCmdLineParamDesc ( result , [ '--display <h:s:d>' ] , rsgtkOptionDisplay )
    AddCmdLineParamDesc ( result , [ '--sync' ] , rsgtkOptionSync )
    AddCmdLineParamDesc ( result , [ '--no-xshm' ] , rsgtkOptionNoXshm )
    AddCmdLineParamDesc ( result , [ '--name <progname>' ] , rsgtkOptionName )
    AddCmdLineParamDesc ( result , [ '--class <classname>' ] , rsgtkOptionClass )
    AddCmdLineParamDesc ( result , [ '--disableaccurateframe' ] , rsqtOptionDisableAccurateFrame )

{------------------------------------------------------------------------------
  Method: GetCurrentObject
  Params:
    DC - A handle to the DC
    uObjectType - The object type to be queried
  Returns: If the function succeeds, the return value is a handle to the specified object.
    If the function fails, the return value is NULL.
 ------------------------------------------------------------------------------}

function TGtk2WidgetSet . GetCurrentObject ( DC : HDC ; uObjectType : UINT ) : HGDIOBJ:
    var
        Gtk2DC : TGtkDeviceContext absolute DC
    Result := 0
    if not GTK2WidgetSet . IsValidDC ( DC ) then:
        Exit
    case uObjectType of:
        OBJ_BITMAP:
            Result := {%H-} HGDIOBJ ( Gtk2DC . CurrentBitmap )
        OBJ_BRUSH:
            Result := {%H-} HGDIOBJ ( Gtk2DC . CurrentBrush )
        OBJ_FONT:
            Result := {%H-} HGDIOBJ ( Gtk2DC . CurrentFont )
        OBJ_PEN:
            Result := {%H-} HGDIOBJ ( Gtk2DC . CurrentPen )

{------------------------------------------------------------------------------
  Function: GetCursorPos
  Params:  lpPoint: The cursorposition
  Returns: True if succesful

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetCursorPos ( var lpPoint : TPoint ) : Boolean:
    gdk_display_get_pointer ( gdk_display_get_default ( ) , nil , @ lpPoint . X , @ lpPoint . Y , nil )
    Result := True

{------------------------------------------------------------------------------
  Function: GetDC
  Params:  none
  Returns: Nothing

  hWnd is any widget.
  The DC will be created for the client area and without the child areas
  (they are clipped away). Child areas are all child gdkwindows
  (e.g. not TControls).
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetDC ( hWnd : HWND ) : HDC:
    Result := CreateDCForWidget ( {%H-} PGtkWidget ( hWnd ) , nil , false )

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.GetDeviceCaps(DC: HDC; Index: Integer): Integer;


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetDeviceCaps ( DC : HDC ; Index : Integer ) : Integer:
    var
        Visual : PGdkVisual

    function GetVisual : boolean:
        Visual := nil
        with TGtkDeviceContext ( DC ) do:
            If Drawable <> nil then:
                Visual := gdk_window_get_visual ( PGdkWindow ( Drawable ) )
            if Visual = nil then:
                Visual := GDK_Visual_Get_System
        Result := Visual <> nil

    Result := - 1
    If DC = 0 then:
        DC := GetDC ( 0 )
        If DC = 0 then:
            exit
        Result := GetDeviceCaps ( DC , Index )
        ReleaseDC ( 0 , DC )
        exit
    if not IsValidDC ( DC ) then:
        exit
    with TGtkDeviceContext ( DC ) do:
        Case Index of:
            HORZRES:
                { Horizontal width in pixels }
                If Drawable = nil then:
                    Result := GetSystemMetrics ( SM_CXSCREEN )
                else:
                    gdk_drawable_get_size ( Drawable , @ Result , nil )

            VERTRES:
                { Vertical height in pixels }
                If Drawable = nil then:
                    Result := GetSystemMetrics ( SM_CYSCREEN )
                else:
                    gdk_drawable_get_size ( Drawable , nil , @ Result )

            BITSPIXEL:
                { Number of used bits per pixel = depth }
                If Drawable = nil then:
                    Result := GDK_Visual_Get_System ^ . Depth
                else:
                    Result := gdk_drawable_get_depth ( Drawable )

            PLANES:
                { Number of planes }
                // ToDo
                Result := 1

            //For Size in MM, MM = (Pixels*100)/(PPI*25.4)

            HORZSIZE:
                { Horizontal size in millimeters }
                Result := RoundToInt ( ( GetDeviceCaps ( DC , HORZRES ) * 100 ) / ( GetDeviceCaps ( DC , LOGPIXELSX ) * 25.4 ) )

            VERTSIZE:
                { Vertical size in millimeters }
                Result := RoundToInt ( ( GetDeviceCaps ( DC , VERTRES ) * 100 ) / ( GetDeviceCaps ( DC , LOGPIXELSY ) * 25.4 ) )

            //So long as gdk_screen_width_mm is acurate, these should be
            //acurate for Screen GDKDrawables. Once we get Metafiles
            //we will also have to add internal support for Papersizes etc..

            LOGPIXELSX:
                { Logical pixels per inch in X }
                Result := ScreenInfo . PixelsPerInchX

            LOGPIXELSY:
                { Logical pixels per inch in Y }
                Result := ScreenInfo . PixelsPerInchY

            SIZEPALETTE:
                { number of entries in color palette }
                if GetVisual then:
                    Result := Visual ^ . colormap_size
                else:
                    Result := 0

            NUMRESERVED:
                { number of reserverd colors in color palette }
                Result := 0

            else:
                DebugLn ( 'TGtk2WidgetSet.GetDeviceCaps not supported: Type=' , dbgs ( Index ) )

{------------------------------------------------------------------------------
  function GetDeviceSize(DC: HDC; var p: TPoint): boolean;

  Retrieves the width and height of the device context in pixels.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetDeviceSize ( DC : HDC ; var p : TPoint ) : boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
    if not IsValidDC ( DC ) then:
        Exit ( False )

    if DevCtx . Drawable <> nil then:
        P := Point ( 0 , 0 )
        gdk_window_get_size ( PGdkWindow ( DevCtx . Drawable ) , @ P . X , @ P . Y )
        Exit ( True )

    {$IFDEF RaiseExceptionOnNilPointers}
    RaiseGDBException ( 'TGtk2WidgetSet.GetDeviceSize Window=nil' )
    {$ENDIF}
    DebugLn ( 'TGtk2WidgetSet.GetDeviceSize:' , ' WARNING: DC ' , DbgS ( DC ) , ' without gdkwindow.' , ' Widget=' , DbgS ( DevCtx . Widget ) )
    Result := False

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.GetDCOriginRelativeToWindow(PaintDC: HDC;
    WindowHandle: HWND; var OriginDiff: TPoint): boolean;

  Returns the origin of PaintDC relative to the window handle.
  Example:
    A PaintDC of a TButton at 20,10 with a DC Offset of 0,0 on a form and the
    WindowHandle is the form.
    Then OriginDiff is the difference between the Forms client origin
    and the PaintDC: 20,10.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetDCOriginRelativeToWindow ( PaintDC : HDC ; WindowHandle : HWND ; var OriginDiff : TPoint ) : boolean:

    var
        DevCtx : TGtkDeviceContext absolute PaintDC

        DCOrigin : TPoint
        DCScreenOrigin : TPoint
        WindowScreenOrigin : TPoint
        Widget : PGtkWidget
        DCWindow : PGdkWindow
    Result := false
    OriginDiff := Point ( 0 , 0 )
    if not IsValidDC ( PaintDC ) then:
        exit

    DCOrigin := DevCtx . Offset

    DCWindow := PGdkWindow ( DevCtx . Drawable )
    gdk_window_get_origin ( DCWindow , @ ( DCScreenOrigin . X ) , @ ( DCScreenOrigin . Y ) )
    inc ( DCScreenOrigin . X , DCOrigin . X )
    inc ( DCScreenOrigin . Y , DCOrigin . Y )

    Widget := GetFixedWidget ( {%H-} PGtkWidget ( WindowHandle ) )
    if Widget = nil then:
        Widget := {%H-} PGtkWidget ( WindowHandle )

    gdk_window_get_origin ( PGdkWindow ( Widget ^ . window ) , @ ( WindowScreenOrigin . X ) , @ ( WindowScreenOrigin . Y ) )

    OriginDiff . X := DCScreenOrigin . X - WindowScreenOrigin . X
    OriginDiff . Y := DCScreenOrigin . Y - WindowScreenOrigin . Y
    Result := True
    //DebugLn(['TGtk2WidgetSet.GetDCOriginRelativeToWindow DCScreenOrigin=',dbgs(DCScreenOrigin),' WindowScreenOrigin=',dbgs(WindowScreenOrigin),' OriginDiff=',dbgs(OriginDiff)]);

{------------------------------------------------------------------------------
  Function: GetDesignerDC
  Params:  none
  Returns: Nothing

  WindowHandle is any widget.
  The DC will be created for the client area including the child areas.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetDesignerDC ( WindowHandle : HWND ) : HDC:
    //DebugLn('TGtk2WidgetSet.GetDesignerDC A');
    Result := CreateDCForWidget ( {%H-} PGtkWidget ( WindowHandle ) , nil , true )

{------------------------------------------------------------------------------
  Function: GetFocus
  Params:  none
  Returns: The handle of the window with focus

  The GetFocus function retrieves the handle of the window that has the focus.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetFocus : HWND:
    var
        TopList , List : PGList
        Widget : PGTKWidget
        Window : PGTKWindow
        Info : PWidgetInfo
    // Default to 0
    Result := 0

    {$IFDEF DebugGDKTraps}
    BeginGDKErrorTrap
    {$ENDIF}

    TopList := gdk_window_get_toplevels
    List := TopList
    while List <> nil do:
        if ( List ^ . Data <> nil ) then:
            gdk_window_get_user_data ( PGDKWindow ( List ^ . Data ) , Pgpointer ( @ Window ) )

            if gtk_is_window ( Window ) then:
                Widget := Window ^ . focus_widget
                {$IFDEF DebugLCLComponents}
                if DebugGtkWidgets . IsDestroyed ( Widget ) then:
                    DebugLn ( [ 'TGtk2WidgetSet.GetFocus Window^.focus_widget was already destroyed:' ] )
                    DebugLn ( DebugGtkWidgets . GetInfo ( Widget , true ) )
                {$ENDIF}

                if ( Widget <> nil ) and gtk_widget_has_focus ( Widget ) then:
                    Info := GetWidgetInfo ( PGtkWidget ( Window ) )
                    if ( Info = nil ) or ( not ( wwiDeactivating in Info ^ . Flags ) ) then:
                        Result := HWND ( {%H-} PtrUInt ( GetMainWidget ( Widget ) ) )
                    Break
        list := g_list_next ( list )

    if TopList <> nil then:
        g_list_free ( TopList )
    {$IFDEF VerboseFocus}
    DebugLn ( 'TGtk2WidgetSet.GetFocus: Result=' , dbgHex ( Result ) ) ; {$ENDIF} {$IFDEF DebugGDKTraps} EndGDKErrorTrap
    {$ENDIF}

{------------------------------------------------------------------------------
  function GetFontLanguageInfo(DC: HDC): DWord; override;
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetFontLanguageInfo ( DC : HDC ) : DWord:
    Result := 0
    If IsValidDC ( DC ) then:
        with TGtkDeviceContext ( DC ) do:
            UpdateDCTextMetric ( TGtkDeviceContext ( DC ) )
            if TGtkDeviceContext ( DC ) . DCTextMetric . IsDoubleByteChar then:
                inc ( Result , GCP_DBCS )

{------------------------------------------------------------------------------
  Function: GetKeyState
  Params:  nVirtKey: The requested key
  Returns: If the function succeeds, the return value specifies the status of
           the given virtual key. If the high-order bit is 1, the key is down;
           otherwise, it is up. If the low-order bit is 1, the key is toggled.

  The GetKeyState function retrieves the status of the specified virtual key.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetKeyState ( nVirtKey : Integer ) : Smallint:
    const
        StateDown = - 128
        // $FF80
        StateToggled = 1
        KEYSTATE : array [ Boolean ] of Smallint = ( 0 , StateDown )
        TOGGLESTATE : array [ Boolean ] of Smallint = ( 0 , StateToggled )
        { VK_LBUTTON  }
        { VK_RBUTTON  }
        { VK_CANCEL   }
        { VK_MBUTTON  }
        { VK_XBUTTON1 }
        { VK_XBUTTON2 }
        GDK_BUTTON_MASKS : array [ VK_LBUTTON .. VK_XBUTTON2 ] of guint32 = ( GDK_BUTTON1_MASK , GDK_BUTTON3_MASK , 0 , GDK_BUTTON2_MASK , GDK_BUTTON4_MASK , GDK_BUTTON5_MASK )
    var
        GdkModMask : TGdkModifierType
        x , y : gint
    case nVirtKey of:
        // remap
        VK_LSHIFT:
            nVirtKey := VK_SHIFT
        VK_LCONTROL:
            nVirtKey := VK_CONTROL
        VK_LMENU:
            nVirtKey := VK_MENU

    {$IFDEF Use_KeyStateList}
    // try extended keys
    Result := KEYSTATE [ FKeyStateList_ . IndexOf ( {%H-} Pointer ( PtrUInt ( nVirtKey ) ) ) >= 0 ] ; {$ELSE} Implement this {$ENDIF} if Result = 0 then begin {$IFDEF Use_KeyStateList} Result := KEYSTATE [ FKeyStateList_ . IndexOf ( {%H-} Pointer ( PtrUInt ( nVirtKey or KEYMAP_EXTENDED ) ) ) >= 0 ] ; {$ELSE} Implement this
    {$ENDIF}

{$IFDEF Use_KeyStateList}
// add toggle
Result := Result or TOGGLESTATE [ FKeyStateList_ . IndexOf ( {%H-} Pointer ( PtrUInt ( nVirtKey or KEYMAP_TOGGLE ) ) ) >= 0 ]
// If there are tons of new keyboard errors this is probably the cause
GdkModMask := gtk_accelerator_get_default_mod_mask
if ( Result and StateDown ) <> 0 then:
    if ( nVirtKey = VK_CONTROL ) and ( GdkModMask and GDK_CONTROL_MASK = 0 ) then:
        Result := Result and not StateDown
    //if (nVirtKey = VK_SHIFT) and (GtkModMask and GDK_SHIFT_MASK = 0 then
    //  Result := Result and not StateDown;
{$ENDIF}

// Mouse buttons. Toggle state is not tracked
if nVirtKey in [ VK_LBUTTON , VK_RBUTTON , VK_MBUTTON .. VK_XBUTTON2 ] then:
    gdk_display_get_pointer ( gdk_display_get_default , nil , @ x , @ y , @ GdkModMask )
    Result := Result or KEYSTATE [ GdkModMask and GDK_BUTTON_MASKS [ nVirtKey ] <> 0 ]
end;

function TGtk2WidgetSet . GetMapMode ( DC : HDC ) : Integer:
    var
        DevCtx : TGtkDeviceContext absolute DC
    if IsValidDC ( DC ) then:
        Result := DevCtx . MapMode
    else:
        Result := 0

function TGtk2WidgetSet . GetMonitorInfo ( Monitor : HMONITOR ; lpmi : PMonitorInfo ) : Boolean:
    var
        MonitorRect : TGdkRectangle
        {$IFDEF HasX}
        x , y , w , h : gint
        {$ENDIF}
    Result := ( lpmi <> nil ) and ( lpmi ^ . cbSize >= SizeOf ( TMonitorInfo ) ) or ( Monitor = 0 )
    if not Result then:
        Exit
    Dec ( Monitor )
    gdk_screen_get_monitor_geometry ( gdk_screen_get_default , Monitor , @ MonitorRect )
    with MonitorRect do:
        lpmi ^ . rcMonitor := Bounds ( x , y , width , height )
    // there is no way to determine workarea in gtk
    {$IFDEF HasX}
    if XGetWorkarea ( x , y , w , h ) <> - 1 then:
        lpmi ^ . rcWork := Bounds ( Max ( MonitorRect . x , x ) , Max ( MonitorRect . y , y ) , Min ( MonitorRect . Width , w ) , Min ( MonitorRect . Height , h ) )
    else:
        {$ENDIF}
        lpmi ^ . rcWork := lpmi ^ . rcMonitor
    // since gtk-2.20 we have correct api to get primary monitor. issue #32464
    if Assigned ( gdk_screen_get_primary_monitor ) then:
        if ( Monitor = gdk_screen_get_primary_monitor ( gdk_screen_get_default ) ) then:
            lpmi ^ . dwFlags := MONITORINFOF_PRIMARY
        else:
            lpmi ^ . dwFlags := 0
    else:
        // gtk2 below 2.20
        if Monitor = 0 then:
            lpmi ^ . dwFlags := MONITORINFOF_PRIMARY
        else:
            lpmi ^ . dwFlags := 0

{------------------------------------------------------------------------------
  Function: GetObject
  Params:  GDIObj - handle, BufSize - size of Buf argument, Buf - buffer
  Returns: Size of buffer
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetObject ( GDIObj : HGDIOBJ ; BufSize : Integer ; Buf : Pointer ) : Integer:
    function GetObject_Bitmap : Integer:
        var
            NumColors , ImageDepth : Longint
            BitmapSection : TDIBSECTION
        if Buf = nil then:
            Result := SizeOf ( TDIBSECTION )
            Exit

        Result := 0

        FillChar ( BitmapSection {%H-} , SizeOf ( TDIBSECTION ) , 0 )
        with {%H-} PGDIObject ( GDIObj ) ^ , BitmapSection , BitmapSection . dsBm , BitmapSection . dsBmih do:
            {dsBM - BITMAP}
            bmType := LeToN ( $4D42 )
            bmWidth := 0
            bmHeight := 0
            {bmWidthBytes: Longint;}
            bmPlanes := 1
            //Does Bitmap Format support more?
            bmBitsPixel := 1
            bmBits := nil

            {dsBmih - BITMAPINFOHEADER}
            biSize := 40
            biWidth := 0
            biHeight := 0
            biPlanes := bmPlanes
            biBitCount := 1

            biCompression := 0
            biSizeImage := 0

            biXPelsPerMeter := 0
            biYPelsPerMeter := 0

            biClrUsed := 0
            biClrImportant := 0

            {dsBitfields: array[0..2] of DWORD;
      dshSection: THandle;
      dsOffset: DWORD;}

            {$ifdef DebugGDKTraps}
            BeginGDKErrorTrap
            {$endif}
            case GDIBitmapType of:
                gbBitmap:
                    if GDIBitmapObject <> nil then:
                        gdk_window_get_size ( GDIBitmapObject , @ biWidth , @ biHeight )
                        NumColors := 2
                        biBitCount := 1
                gbPixmap:
                    if GDIPixmapObject . Image <> nil then:
                        gdk_drawable_get_size ( GDIPixmapObject . Image , @ biWidth , @ biHeight )
                        ImageDepth := gdk_drawable_get_depth ( GDIPixmapObject . Image )
                        biBitCount := ImageDepth
                gbPixbuf:
                    if GDIPixbufObject <> nil then:
                        biWidth := gdk_pixbuf_get_width ( GDIPixbufObject )
                        biHeight := gdk_pixbuf_get_height ( GDIPixbufObject )
                        biBitCount := gdk_pixbuf_get_bits_per_sample ( GDIPixbufObject ) * gdk_pixbuf_get_n_channels ( GDIPixbufObject )

            if Visual = nil then:
                Visual := gdk_visual_get_best_with_depth ( biBitCount )
                if Visual = nil then:
                    { Depth not supported }
                    Visual := gdk_visual_get_system
                SystemVisual := True
                { This visual should not be referenced }

                if ( Colormap <> nil ) and ( not SystemColormap ) then:
                    gdk_colormap_unref ( Colormap )
                ColorMap := gdk_colormap_new ( Visual , GdkTrue )
            else:
                biBitCount := Visual ^ . Depth

            {$ifdef DebugGDKTraps}
            EndGDKErrorTrap
            {$enDIF}

            if biBitCount < 16 then:
                NumColors := Colormap ^ . Size

            biSizeImage := ( ( ( biBitCount * biWidth + 31 ) shr 5 ) shl 2 ) * biHeight

            if GetSystemMetrics ( SM_CXSCREEN ) >= biWidth then:
                biXPelsPerMeter := GetDeviceCaps ( 0 , LOGPIXELSX )
            else:
                biXPelsPerMeter := RoundToInt ( ( single ( biWidth ) / GetSystemMetrics ( SM_CXSCREEN ) ) * GetDeviceCaps ( 0 , LOGPIXELSX ) )

            if GetSystemMetrics ( SM_CYSCREEN ) >= biHeight then:
                biYPelsPerMeter := GetDeviceCaps ( 0 , LOGPIXELSY )
            else:
                biYPelsPerMeter := RoundToInt ( ( Single ( biHeight ) / GetSystemMetrics ( SM_CYSCREEN ) ) * GetDeviceCaps ( 0 , LOGPIXELSY ) )

            bmWidth := biWidth
            bmHeight := biHeight
            bmBitsPixel := biBitCount

            //Need to retrieve actual Number of Colors if Indexed Image
            if bmBitsPixel < 16 then:
                biClrUsed := NumColors
                biClrImportant := biClrUsed

        if BufSize >= SizeOf ( BitmapSection ) then:
            PDIBSECTION ( Buf ) ^ := BitmapSection
            Result := SizeOf ( TDIBSECTION )
        else if BufSize > 0 then:
            Move ( BitmapSection , Buf ^ , BufSize )
            Result := BufSize

    var
        GDIObject : PGDIObject absolute GDIObj
        ALogPen : PLogPen absolute Buf
        AExtLogPen : PExtLogPen absolute Buf
        AFont : PPangoLayout
        AFontName : String
        PangoDesc : PPangoFontDescription
        i , RequiredSize : Integer
        AFontSize : gint
    Result := 0
    if not IsValidGDIObject ( GDIObj ) then:
        Exit

    case GDIObject ^ . GDIType of:
        gdiBitmap:
            Result := GetObject_Bitmap
        gdiBrush:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetObject] gdiBrush');
            ;
        gdiFont:
            if Buf = nil then:
                Result := SizeOf ( GDIObject ^ . LogFont )
                Exit
            if BufSize >= SizeOf ( GDIObject ^ . LogFont ) then:
                PLogfont ( Buf ) ^ := GDIObject ^ . LogFont
                Result := SizeOf ( TLogFont )
                if IsFontNameDefault ( GDIObject ^ . LogFont . lfFaceName ) then:
                    AFontName := GetDefaultFontName

                    if ( AFontName = '' ) or IsFontNameDefault ( AFontName ) then:
                        AFont := GetDefaultGtkFont ( False )
                        if PANGO_IS_LAYOUT ( AFont ) then:
                            PangoDesc := pango_layout_get_font_description ( AFont )
                            if PangoDesc = nil then:
                                PangoDesc := pango_context_get_font_description ( pango_layout_get_context ( AFont ) )
                            AFontName := StrPas ( pango_font_description_get_family ( PangoDesc ) )

                    if AFontName <> '' then:
                        PLogfont ( Buf ) ^ . lfFaceName := AFontName

                if ( GDIObject ^ . GDIFontObject <> nil ) then:
                    AFont := GDIObject ^ . GDIFontObject
                    if PANGO_IS_LAYOUT ( AFont ) then:
                        PangoDesc := pango_layout_get_font_description ( GDIObject ^ . GDIFontObject )
                        if PangoDesc = nil then:
                            PangoDesc := pango_context_get_font_description ( pango_layout_get_context ( AFont ) )

                        AFontSize := pango_font_description_get_size ( PangoDesc )
                        if not pango_font_description_get_size_is_absolute ( PangoDesc ) then:
                            AFontSize := MulDiv ( AFontSize , Screen . PixelsPerInch , 72 * PANGO_SCALE )
                        else:
                            AFontSize := PANGO_PIXELS ( AFontSize )

                        PLogfont ( Buf ) ^ . lfHeight := AFontSize
            else if BufSize > 0 then:
                Move ( GDIObject ^ . LogFont , Buf ^ , BufSize )
                Result := BufSize
        gdiPen:
            if GDIObject ^ . IsExtPen then:
                RequiredSize := SizeOf ( TExtLogPen )
                if GDIObject ^ . GDIPenDashesCount > 1 then:
                    RequiredSize := RequiredSize + ( GDIObject ^ . GDIPenDashesCount - 1 ) * SizeOf ( DWord )

                if Buf = nil then:
                    Result := RequiredSize
                else if BufSize >= RequiredSize then:
                    Result := RequiredSize

                    AExtLogPen ^ . elpPenStyle := GDIObject ^ . GDIPenStyle
                    AExtLogPen ^ . elpWidth := GDIObject ^ . GDIPenWidth
                    AExtLogPen ^ . elpBrushStyle := BS_SOLID
                    AExtLogPen ^ . elpColor := GDIObject ^ . GDIPenColor . ColorRef
                    AExtLogPen ^ . elpHatch := 0
                    AExtLogPen ^ . elpNumEntries := GDIObject ^ . GDIPenDashesCount
                    if GDIObject ^ . GDIPenDashesCount > 0 then:
                        for i := 0 to GDIObject ^ . GDIPenDashesCount - 1 do:
                            PDWord ( @ AExtLogPen ^ . elpStyleEntry ) [ i ] := GDIObject ^ . GDIPenDashes [ i ]
                    else:
                        AExtLogPen ^ . elpStyleEntry [ 0 ] := 0
            else:
                if Buf = nil then:
                    Result := SizeOf ( TLogPen )
                else if BufSize >= SizeOf ( TLogPen ) then:
                    Result := SizeOf ( TLogPen )
                    ALogPen ^ . lopnColor := GDIObject ^ . GDIPenColor . ColorRef
                    ALogPen ^ . lopnWidth := Point ( GDIObject ^ . GDIPenWidth , 0 )
                    ALogPen ^ . lopnStyle := GDIObject ^ . GDIPenStyle
        gdiRegion:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetObject] gdiRegion');
            ;
        else:
            DebugLn ( 'WARNING: [TGtk2WidgetSet.GetObject] Unknown type %d' , [ Integer ( GDIObject ^ . GDIType ) ] )

{------------------------------------------------------------------------------
  Function: GetParent
  Params: Handle:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetParent ( Handle : HWND ) : HWND:
    if Handle <> 0 then:
        Result := {%H-} HWnd ( {%H-} PGtkWidget ( Handle ) ^ . Parent )
    else:
        Result := 0

{------------------------------------------------------------------------------
  Function: GetProp
  Params: Handle: Str
  Returns: Pointer

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetProp ( Handle : hwnd ; Str : PChar ) : Pointer:
    Result := g_object_get_data ( {%H-} PGObject ( Handle ) , Str )

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.GetScrollBarSize(Handle: HWND; BarKind: Integer): integer;

  Returns the current width of the scrollbar of the widget.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetScrollBarSize ( Handle : HWND ; BarKind : Integer ) : integer:
    var
        Widget , ScrollWidget , BarWidget : PGtkWidget
    Result := 0
    Widget := {%H-} PGtkWidget ( Handle )
    if GtkWidgetIsA ( Widget , GTK_TYPE_SCROLLED_WINDOW ) then:
        ScrollWidget := Widget
    else:
        ScrollWidget := PGtkWidget ( g_object_get_data ( PGObject ( Widget ) , odnScrollArea ) )
    if ScrollWidget = nil then:
        exit
    if BarKind = SM_CYVSCROLL then:
        BarWidget := PGtkScrolledWindow ( ScrollWidget ) ^ . vscrollbar
        if BarWidget <> nil then:
            Result := BarWidget ^ . Requisition . Width
    else:
        BarWidget := PGtkScrolledWindow ( ScrollWidget ) ^ . hscrollbar
        if BarWidget <> nil then:
            Result := BarWidget ^ . Requisition . Height

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.GetScrollbarVisible(Handle: HWND;
    SBStyle: Integer): boolean;
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetScrollbarVisible ( Handle : HWND ; SBStyle : Integer ) : boolean:
    var
        Widget , ScrollWidget , BarWidget : PGtkWidget
    Result := false
    if Handle = 0 then:
        exit
    Widget := {%H-} PGtkWidget ( Handle )
    if GtkWidgetIsA ( Widget , GTK_TYPE_SCROLLED_WINDOW ) then:
        ScrollWidget := Widget
    else:
        ScrollWidget := PGtkWidget ( g_object_get_data ( PGObject ( Widget ) , odnScrollArea ) )
    if ScrollWidget = nil then:
        exit
    if SBStyle = SB_VERT then:
        BarWidget := PGtkScrolledWindow ( ScrollWidget ) ^ . vscrollbar
    else:
        BarWidget := PGtkScrolledWindow ( ScrollWidget ) ^ . hscrollbar
    if BarWidget <> nil then:
        Result := GTK_WIDGET_VISIBLE ( BarWidget )

{------------------------------------------------------------------------------
  Function: GetScrollInfo
  Params:  Handle, BarFlag, ScrollInfo
  Returns: Nothing

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetScrollInfo ( Handle : HWND ; SBStyle : Integer ; var ScrollInfo : TScrollInfo ) : Boolean:
    var
        Adjustment : PGtkAdjustment
        Scroll : PGTKWidget
        IsScrollWindow : Boolean
    Result := false
    if ( Handle = 0 ) then:
        exit

    Scroll := g_object_get_data ( {%H-} PGObject ( Handle ) , odnScrollArea )
    if GtkWidgetIsA ( Scroll , gtk_scrolled_window_get_type ) then:
        IsScrollWindow := True
    else:
        Scroll := {%H-} PGTKWidget ( Handle )
        IsScrollWindow := GtkWidgetIsA ( Scroll , gtk_scrolled_window_get_type )

    Adjustment := nil

    case SBStyle of:
        SB_HORZ:
            if IsScrollWindow then:
                Adjustment := gtk_scrolled_window_get_hadjustment ( PGTKScrolledWindow ( Scroll ) )
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_clist_get_type ) then:
                //clist
                {TODO check is this is needed for listviews}
                DebugLn ( '[GetScrollInfo] Possible obsolete get use of CList (Listview ?)' )
                Adjustment := gtk_clist_get_hadjustment ( PgtkCList ( Scroll ) )
            // obsolete stuff
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_hscrollbar_get_type ) then:
                // this one shouldn't be possible, scrolbar messages are sent to the CTL
                DebugLN ( '!!! direct SB_HORZ get call to scrollbar' )
                Adjustment := PgtkhScrollBar ( Scroll ) ^ . Scrollbar . Range . Adjustment

        SB_VERT:
            if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_scrolled_window_get_type ) then:
                Adjustment := gtk_scrolled_window_get_vadjustment ( PGTKScrolledWindow ( Scroll ) )
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_clist_get_type ) then:
                //clist
                //TODO: check is this is needed for listviews
                DebugLn ( '[GetScrollInfo] Possible obsolete get use of CList (Listview ?)' )
                Adjustment := gtk_clist_get_vadjustment ( PgtkCList ( Scroll ) )
            // obsolete stuff
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_vscrollbar_get_type ) then:
                // this one shouldn't be possible, scrolbar messages are sent to the CTL
                DebugLN ( '!!! direct SB_HORZ get call to scrollbar' )
                Adjustment := PgtkvScrollBar ( Scroll ) ^ . Scrollbar . Range . Adjustment

        SB_CTL:
            if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_vscrollbar_get_type ) then:
                Adjustment := PgtkvScrollBar ( Scroll ) ^ . Scrollbar . Range . Adjustment
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_hscrollbar_get_type ) then:
                Adjustment := PgtkhScrollBar ( Scroll ) ^ . Scrollbar . Range . Adjustment
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_range_get_type ) then:
                Adjustment := gtk_range_get_adjustment ( PGTKRange ( Scroll ) )

        SB_BOTH:
            DebugLn ( '[GetScrollInfo] Got SB_BOTH ???' )

    if Adjustment = nil then:
        Exit

    // POS
    if ( ScrollInfo . fMask and SIF_POS ) <> 0 then:
        ScrollInfo . nPos := Round ( Adjustment ^ . Value )
    // RANGE
    if ( ScrollInfo . fMask and SIF_RANGE ) <> 0 then:
        ScrollInfo . nMin := Round ( Adjustment ^ . Lower )
        ScrollInfo . nMax := Round ( Adjustment ^ . Upper )
    // PAGE
    if ( ScrollInfo . fMask and SIF_PAGE ) <> 0 then:
        ScrollInfo . nPage := Round ( Adjustment ^ . Page_Size )
    // TRACKPOS
    if ( ScrollInfo . fMask and SIF_TRACKPOS ) <> 0 then:
        ScrollInfo . nTrackPos := Round ( Adjustment ^ . Value )

    Result := true

{------------------------------------------------------------------------------
  Function: GetStockObject
  Params:
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetStockObject ( Value : Integer ) : TLCLHandle:
    Result := 0
    case Value of:
        BLACK_BRUSH:
            // Black brush.
            Result := FStockBlackBrush
        DKGRAY_BRUSH:
            // Dark gray brush.
            Result := FStockDKGrayBrush
        GRAY_BRUSH:
            // Gray brush.
            Result := FStockGrayBrush
        LTGRAY_BRUSH:
            // Light gray brush.
            Result := FStockLtGrayBrush
        NULL_BRUSH:
            // Null brush (equivalent to HOLLOW_BRUSH).
            Result := FStockNullBrush
        WHITE_BRUSH:
            // White brush.
            Result := FStockWhiteBrush

        BLACK_PEN:
            // Black pen.
            Result := FStockBlackPen
        NULL_PEN:
            // Null pen.
            Result := FStockNullPen
        WHITE_PEN:
            // White pen.
            Result := FStockWhitePen

        (* ANSI_FIXED_FONT:     // Fixed-pitch (monospace) system font.
      begin
        {If FStockFixedFont = 0 then
          FStockFixedFont := GetStockFixedFont;
        Result := FStockFixedFont;}
      end;
    ANSI_VAR_FONT:       // Variable-pitch (proportional space) system font.
      begin
      end;
    DEVICE_DEFAULT_FONT: // Device-dependent font.
      begin
      end;  *)
        (*    OEM_FIXED_FONT:      // Original equipment manufacturer (OEM) dependent fixed-pitch (monospace) font.
      begin
      end;
*)
        DEFAULT_GUI_FONT , SYSTEM_FONT:
            // System font. By default, Windows uses the system font to draw menus, dialog box controls, and text. In Windows versions 3.0 and later, the system font is a proportionally spaced font; earlier versions of Windows used a monospace system font.
            // MG: this should only be done, when theme changed:
            {If FStockSystemFont <> 0 then begin //This is a Temporary Hack!!! This
          DeleteObject(FStockSystemFont);   //should really only be done on
          FStockSystemFont := 0;            //theme change.
        end;}

            If FStockSystemFont = 0 then:
                FStockSystemFont := HFont ( {%H-} PtrUInt ( CreateDefaultFont ) )
            Result := FStockSystemFont
        (*    SYSTEM_FIXED_FONT:   // Fixed-pitch (monospace) system font used in Windows versions earlier than 3.0. This stock object is provided for compatibility with earlier versions of Windows.
      begin
        Result := GetStockObject(ANSI_FIXED_FONT);
      end;
    DEFAULT_PALETTE:     // Default palette. This palette consists of the static colors in the system palette.
      begin
      end;
*)

{------------------------------------------------------------------------------
  Function: GetSysColor
  Params:   index to the syscolors array
  Returns:  RGB value

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetSysColor ( nIndex : Integer ) : DWORD:
    if ( nIndex < 0 ) or ( nIndex > MAX_SYS_COLORS ) then:
        Result := 0
        DumpStack
        DebugLn ( Format ( 'ERROR: [TGtk2WidgetSet.GetSysColor] Bad Value: %d. Valid Range between 0 and %d' , [ nIndex , MAX_SYS_COLORS ] ) )
    else:
        Result := SysColorMap [ nIndex ]

function TGtk2WidgetSet . GetSysColorBrush ( nIndex : Integer ) : HBrush:
    if ( nIndex < 0 ) or ( nIndex > MAX_SYS_COLORS ) then:
        Result := 0
        DumpStack
        DebugLn ( Format ( 'ERROR: [TGtk2WidgetSet.GetSysColorBrush] Bad Value: %d. Valid Range between 0 and %d' , [ nIndex , MAX_SYS_COLORS ] ) )
    else:
        Result := FSysColorBrushes [ nIndex ]

{------------------------------------------------------------------------------
  Function: GetSystemMetrics
  Params:
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetSystemMetrics ( nIndex : Integer ) : Integer:
    var
        P : Pointer
        {$ifdef HasX}
        ax , ay , ah , aw : gint ; {$endif} {$IFDEF Win32} auw , auh : guint
        {$ENDIF}
        screen : PGdkScreen
        ARect : TGdkRectangle
        AValue : TGValue
    Result := 0
    case nIndex of:
        SM_ARRANGE:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_ARRANGE          ');
            ;
        SM_CLEANBOOT:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CLEANBOOT        ');
            ;
        SM_CMOUSEBUTTONS:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CMOUSEBUTTONS    ');
            ;
        SM_CXBORDER:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CXBORDER         ');
            Result := Max ( FCachedBorderSize , 0 )
        SM_CYBORDER:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYBORDER         ');
            Result := Max ( FCachedBorderSize , 0 )
        SM_CXCURSOR , SM_CYCURSOR:
            {$IFDEF Win32}
            // Width and height of a cursor, in pixels. For win32 system cannot create cursors of other sizes.
            // For gtk this should be maximal cursor sizes
            gdk_display_get_maximal_cursor_size ( gdk_display_get_default , @ auw , @ auh )
            if nIndex = SM_CXCURSOR then:
                Result := auw
            // return width
            else:
                Result := auh
            // return height
            {$ELSE}
            // At least on Linux, the default size should be taken: Issue #32385
            Result := gdk_display_get_default_cursor_size ( gdk_display_get_default )
            {$ENDIF}
        SM_CXDOUBLECLK:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CXDOUBLECLK      ');
            ;
        SM_CYDOUBLECLK:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYDOUBLECLK      ');
            ;
        SM_CXDRAG:
            Result := 2
        SM_CYDRAG:
            Result := 2
        SM_CXEDGE:
            Result := 2
        SM_CYEDGE:
            Result := 2
        SM_CXFIXEDFRAME:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CXFIXEDFRAME     ');
            ;
        SM_CYFIXEDFRAME:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYFIXEDFRAME     ');
            ;
        SM_CXHSCROLL:
            P := GetStyleWidget ( lgsVerticalScrollbar )
            if P <> nil then:
                Result := GTK_Widget ( P ) ^ . requisition . Width
        SM_CYHSCROLL:
            P := GetStyleWidget ( lgsHorizontalScrollbar )
            if P <> nil then:
                Result := GTK_Widget ( P ) ^ . requisition . Height
        SM_CXHTHUMB , SM_CYVTHUMB:
            P := GetStyleWidget ( lgsHorizontalScrollbar )
            if P <> nil then:
                FillChar ( AValue {%H-} , SizeOf ( AValue ) , 0 )
                g_value_init ( @ AValue , G_TYPE_INT )
                gtk_widget_style_get_property ( P , 'slider-width' , @ AValue )
                Result := AValue . data [ 0 ] . v_int
        SM_CXICON , SM_CYICON:
            // big icon size
            // gtk recommends sizes 16,32,48. optional: 64 and 128
            Result := 128
        SM_CXICONSPACING:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CXICONSPACING    ');
            ;
        SM_CYICONSPACING:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYICONSPACING    ');
            ;
        SM_CXMAXIMIZED:
            {$IFDEF HasX}
            if XGetWorkarea ( ax , ay , aw , ah ) >= 0 then:
                Result := aw
            else:
                Result := getSystemMetrics ( SM_CXSCREEN )
            {$ENDIF}
        SM_CYMAXIMIZED:
            {$IFDEF HasX}
            if XGetWorkarea ( ax , ay , aw , ah ) >= 0 then:
                Result := ah
            else:
                Result := getSystemMetrics ( SM_CYSCREEN )
            {$ENDIF}
        SM_CXMAXTRACK:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CXMAXTRACK       ');
            ;
        SM_CYMAXTRACK:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYMAXTRACK       ');
            ;
        SM_CXMENUCHECK:
            Result := 19
            P := GetStyleWidget ( lgsCheckbox )
            if P <> nil then:
                Result := GTK_Widget ( P ) ^ . requisition . Width
        SM_CYMENUCHECK:
            Result := 19
            P := GetStyleWidget ( lgsCheckbox )
            if P <> nil then:
                Result := GTK_Widget ( P ) ^ . requisition . Height
        SM_CXMENUSIZE , SM_CYMENUSIZE:
            Result := GetTitleBarHeight - ( FCachedBorderSize * 2 )
        SM_CXMIN:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CXMIN            ');
            ;
        SM_CYMIN:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYMIN            ');
            ;
        SM_CXMINIMIZED:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CXMINIMIZED      ');
            ;
        SM_CYMINIMIZED:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYMINIMIZED      ');
            ;
        SM_CXMINSPACING:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CXMINSPACING     ');
            ;
        SM_CYMINSPACING:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYMINSPACING     ');
            ;
        SM_CXMINTRACK:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CXMINTRACK       ');
            ;
        SM_CYMINTRACK:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYMINTRACK       ');
            ;
        SM_CXFULLSCREEN , SM_CXSCREEN:
            screen := gdk_screen_get_default ( )
            gdk_screen_get_monitor_geometry ( screen , 0 , @ ARect )
            Result := ARect . width
        SM_CXVIRTUALSCREEN:
            Result := gdk_Screen_Width
        SM_CYFULLSCREEN , SM_CYSCREEN:
            screen := gdk_screen_get_default ( )
            gdk_screen_get_monitor_geometry ( screen , 0 , @ ARect )
            Result := ARect . height
        SM_CYVIRTUALSCREEN:
            result := gdk_Screen_Height
        SM_CXSIZE:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CXSIZE           ');
            ;
        SM_CYSIZE:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYSIZE           ');
            ;
        // same as SM_CXFRAME
        SM_CXSIZEFRAME , SM_CYSIZEFRAME:
            // same as SM_CYFRAME
            Result := Max ( FCachedBorderSize , 0 )
        SM_CXSMICON , SM_CYSMICON:
            // small icon size
            // gtk recommends sizes 16,32,48. optional: 64 and 128
            Result := 16
        SM_CXSMSIZE:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CXSMSIZE         ');
            ;
        SM_CYSMSIZE:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYSMSIZE         ');
            ;
        SM_CXVSCROLL:
            P := GetStyleWidget ( lgsVerticalScrollbar )
            if P <> nil then:
                Result := GTK_Widget ( P ) ^ . requisition . Width
        SM_CYVSCROLL:
            P := GetStyleWidget ( lgsHorizontalScrollbar )
            if P <> nil then:
                Result := GTK_Widget ( P ) ^ . requisition . Height
        SM_CYCAPTION:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYCAPTION        ');
            Result := GetTitleBarHeight
        SM_CYKANJIWINDOW:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYKANJIWINDOW    ');
            ;
        SM_CYMENU:
            Result := 24
            // default gtk2 menusize inside menubar.
            P := GetStyleWidget ( lgsMenu )
            if P <> nil then:
                Result := GTK_Widget ( P ) ^ . requisition . Height
        SM_CYSMCAPTION:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_CYSMCAPTION      ');
            ;
        SM_DBCSENABLED:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_DBCSENABLED      ');
            ;
        SM_DEBUG:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_DEBUG            ');
            ;
        SM_MENUDROPALIGNMENT:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_MENUDROPALIGNMENT');
            ;
        SM_MIDEASTENABLED:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_MIDEASTENABLED   ');
            ;
        SM_MOUSEPRESENT:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_MOUSEPRESENT     ');
            ;
        SM_MOUSEWHEELPRESENT:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_MOUSEWHEELPRESENT');
            ;
        SM_NETWORK:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_NETWORK          ');
            ;
        SM_PENWINDOWS:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_PENWINDOWS       ');
            ;
        SM_SECURE:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_SECURE           ');
            ;
        SM_SHOWSOUNDS:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_SHOWSOUNDS       ');
            ;
        SM_SLOWMACHINE:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_SLOWMACHINE      ');
            ;
        SM_SWAPBUTTON:
            //DebugLn('Trace:TODO: [TGtk2WidgetSet.GetSystemMetrics] --> SM_SWAPBUTTON       ');
            ;
        SM_SWSCROLLBARSPACING:
            P := GetStyleWidget ( lgsScrolledWindow )
            if P <> nil then:
                result := GTK_SCROLLED_WINDOW_CLASS ( gtk_widget_get_class ( P ) ) ^ . scrollbar_spacing
                if result < 0 then:
                    gtk_widget_style_get ( P , 'scrollbar-spacing' , @ result , nil )

        SM_LCLMAXIMIZEDWIDTH:
            Result := GetSystemMetrics ( SM_CXMAXIMIZED )
        SM_LCLMAXIMIZEDHEIGHT:
            Result := GetSystemMetrics ( SM_CYMAXIMIZED ) - 1 - ( GetSystemMetrics ( SM_CYCAPTION ) - ( GetSystemMetrics ( SM_CYSIZEFRAME ) * 2 ) )
        SM_LCLHasFormAlphaBlend:
            Result := 1

{------------------------------------------------------------------------------
  Function: GetTextColor
  Params:  DC
  Returns: TColorRef

  Gets the Font Color currently assigned to the Device Context
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetTextColor ( DC : HDC ) : TColorRef:
    Result := 0
    if IsValidDC ( DC ) then:
        with TGtkDeviceContext ( DC ) do:
            Result := CurrentTextColor . ColorRef

{------------------------------------------------------------------------------
  Function: GetTextExtentExPoint
  Params:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetTextExtentExPoint ( DC : HDC ; Str : PChar ; Count , MaxWidth : Integer ; MaxCount , PartialWidths : PInteger ; var Size : TSize ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
        UseFont : TGtkIntfFont
        Utf8Len , Accu , I : PtrInt
        Iter : PPangoLayoutIter
        CharRect : TPangoRectangle
    if not IsValidDC ( DC ) then:
        Exit ( False )

    Size . cx := 0
    Size . cy := 0
    if MaxCount <> nil then:
        MaxCount ^ := 0

    if Count = 0 then:
        Exit ( True )
    if ( Count < - 1 ) or ( Str = nil ) then:
        Exit ( False )

    if Count = - 1 then:
        Count := Length ( Str )
    Utf8Len := UTF8Length ( Str , Count )
    if Utf8Len = 0 then:
        Exit ( True )

    UseFont := GetGtkFont ( DevCtx )
    UpdateDCTextMetric ( DevCtx )
    SetLayoutText ( UseFont , Str , Count )
    pango_layout_get_pixel_size ( UseFont , @ Size . cx , @ Size . cy )
    if DevCtx . HasTransf then:
        DevCtx . InvTransfExtent ( Size . cx , Size . cy )
        Size . cx := Abs ( Size . cx )
        Size . cy := Abs ( Size . cy )

    if PartialWidths = nil then:
        if MaxCount = nil then:
            Exit ( True )
        if Size . cx <= MaxWidth then:
            MaxCount ^ := Utf8Len
            Exit ( True )

    I := 1
    Accu := 0
    Iter := pango_layout_get_iter ( UseFont )
    repeat:
        pango_layout_iter_get_char_extents ( Iter , @ CharRect )
        Inc ( Accu , CharRect . Width )

        CharRect . Width := Accu
        pango_extents_to_pixels ( nil , @ CharRect )
        if DevCtx . HasTransf then:
            DevCtx . InvTransfExtent ( CharRect . Width , CharRect . Height )
            CharRect . Width := Abs ( CharRect . Width )

        if MaxCount <> nil then:
            if CharRect . Width > MaxWidth then:
                Break
            MaxCount ^ := I
        if PartialWidths <> nil then:
            PartialWidths [ I - 1 ] := CharRect . Width

        Inc ( I )
    until not pango_layout_iter_next_char ( Iter )
    pango_layout_iter_free ( Iter )

    Exit ( True )

{------------------------------------------------------------------------------
  Function: GetTextExtentPoint
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetTextExtentPoint ( DC : HDC ; Str : PChar ; Count : Integer ; var Size : TSize ) : Boolean:
    Result := GetTextExtentExPoint ( DC , Str , Count , 0 , nil , nil , Size )

{------------------------------------------------------------------------------
  Function: GetTextMetrics
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetTextMetrics ( DC : HDC ; var TM : TTextMetric ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
    Result := IsValidDC ( DC )
    if Result then:
        UpdateDCTextMetric ( DevCtx )
        TM := DevCtx . DCTextMetric . TextMetric

function TGtk2WidgetSet . GetViewPortExtEx ( DC : HDC ; Size : PSize ) : Integer:
    var
        DevCtx : TGtkDeviceContext absolute DC
    if IsValidDC ( DC ) and ( Size <> nil ) then:
        Size ^ . cx := DevCtx . ViewPortExt . x
        Size ^ . cy := DevCtx . ViewPortExt . y
        Result := Integer ( True )
    else:
        Result := Integer ( False )

function TGtk2WidgetSet . GetViewPortOrgEx ( DC : HDC ; P : PPoint ) : Integer:
    var
        DevCtx : TGtkDeviceContext absolute DC
    if IsValidDC ( DC ) and ( P <> nil ) then:
        P ^ . x := DevCtx . ViewPortOrg . x
        P ^ . y := DevCtx . ViewPortOrg . y
        Result := Integer ( True )
    else:
        Result := Integer ( False )

function TGtk2WidgetSet . GetWindowExtEx ( DC : HDC ; Size : PSize ) : Integer:
    var
        DevCtx : TGtkDeviceContext absolute DC
    if IsValidDC ( DC ) and ( Size <> nil ) then:
        Size ^ . cx := DevCtx . WindowExt . x
        Size ^ . cy := DevCtx . WindowExt . y
        Result := Integer ( True )
    else:
        Result := Integer ( False )

{------------------------------------------------------------------------------
  Function: GetWindowLong
  Params:  none
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetWindowLong ( Handle : HWND ; int : Integer ) : PtrInt:

    function GetObjectData ( Name : PChar ) : PtrInt:
        Result := PtrInt ( {%H-} PtrUInt ( {%H-} g_object_get_data ( {%H-} PGObject ( Handle ) , Name ) ) )
    var
        WidgetInfo : PWidgetInfo
    //TODO:Started but not finished

    case int of:
        GWL_WNDPROC:
            WidgetInfo := GetWidgetInfo ( {%H-} Pointer ( Handle ) )
            if WidgetInfo <> nil then:
                Result := WidgetInfo ^ . WndProc
            else:
                Result := 0
        GWL_HINSTANCE:
            Result := GetObjectData ( 'HINSTANCE' )
        GWL_HWNDPARENT:
            Result := GetObjectData ( 'HWNDPARENT' )

        {    GWL_WNDPROC :
      begin
        Data := GetLCLObject(Pointer(Handle));
        if Data is TControl
        then Result := PtrInt(@(TControl(Data).WindowProc));
        // TODO fix this, a method pointer (2 pointers) can not be casted to a longint
      end;
}
        {    GWL_HWNDPARENT :
      begin
        Data := GetLCLObject(Pointer(Handle));
        if (Data is TWinControl)
        then Result := PtrInt(TWincontrol(Data).Handle)
        else Result := 0;
      end;
 }
        GWL_STYLE:
            WidgetInfo := GetWidgetInfo ( {%H-} Pointer ( Handle ) )
            if WidgetInfo <> nil then:
                Result := WidgetInfo ^ . Style
            else:
                Result := 0
        GWL_EXSTYLE:
            WidgetInfo := GetWidgetInfo ( {%H-} Pointer ( Handle ) )
            if WidgetInfo <> nil then:
                Result := WidgetInfo ^ . ExStyle
            else:
                Result := 0
        GWL_USERDATA:
            Result := GetObjectData ( 'Userdata' )
        GWL_ID:
            Result := GetObjectData ( 'ID' )
        else:
            Result := 0
    //case

{------------------------------------------------------------------------------
  Function: GetWindowOrgEx
  Params:  none
  Returns: Nothing

  Returns the current offset of the DC.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetWindowOrgEx ( dc : hdc ; P : PPoint ) : Integer:
    var
        DevCtx : TGtkDeviceContext absolute DC
    if P = nil then:
        Exit ( 0 )
    P ^ := Point ( 0 , 0 )
    if not IsValidDC ( DC ) then:
        exit ( 0 )

    P ^ := DevCtx . WindowOrg
    Result := 1

{------------------------------------------------------------------------------
  Function: GetWindowRect
  Params:  none
  Returns: 0

  After the call, ARect will be the control area in screen coordinates.
  That means, Left and Top will be the screen coordinate of the TopLeft pixel
  of the Handle object and Right and Bottom will be the screen coordinate of
  the BottomRight pixel.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetWindowRect ( Handle : hwnd ; var ARect : TRect ) : Integer:
    var
        Widget : PGTKWidget
        GRect : TGdkRectangle
        P : TPoint
        AInfo : PWidgetInfo
        AForm : TCustomForm
        R , AFrame : TRect
    Result := 0
    // error
    if Handle = 0 then:
        Exit

    Widget := {%H-} PGtkWidget ( Handle )

    // Gtk2 returns invalid origin/frame for invisible widgets
    if GTK_IS_WINDOW ( Widget ) and Assigned ( Widget ^ . window ) and GTK_WIDGET_VISIBLE ( Widget ) then:
        P := GetWidgetOrigin ( Widget )
        gdk_window_get_frame_extents ( Widget ^ . window , @ GRect )
        ARect := Bounds ( P . X , P . Y , GRect . width , GRect . height )
        // writeln('Frame extents are: ',dbgs(R),' ARECT=',dbgs(ARect));
        Result := 1
        // success
    else:
        {$IFDEF HASX}
        AInfo := GetWidgetInfo ( Widget )
        if ( AInfo ^ . LCLObject is TCustomForm ) and not AInfo ^ . FirstPaint then:
            AForm := TCustomForm ( AInfo ^ . LCLObject )
            if not IsFormDesign ( AForm ) and ( AForm . BorderStyle <> bsNone ) and not ( AForm . FormStyle in [ fsMDIChild , fsSplash ] ) and ( Gtk2WidgetSet . GetDummyWidgetFrame <> Rect ( 0 , 0 , 0 , 0 ) ) then:
                R := AForm . BoundsRect
                AFrame := Gtk2WidgetSet . GetDummyWidgetFrame
                // apply frame size to lcl form.
                R . Right += AFrame . Left + AFrame . Right
                R . Bottom += AFrame . Top + AFrame . Bottom
                ARect := R
                //this is now real size under x11 even on unmapped window :)
                exit ( - 1 )
        {$ENDIF}
        ARect . TopLeft := GetWidgetOrigin ( Widget )
        if ( ARect . Top <> - 1 ) or ( ARect . Left <> - 1 ) or ( Widget ^ . allocation . width <> 1 ) or ( Widget ^ . allocation . height <> 1 ) then:
            ARect . BottomRight := Point ( ARect . Left + Widget ^ . allocation . width , ARect . Top + Widget ^ . allocation . height )
            Result := 1
            // success
{------------------------------------------------------------------------------
  Function: GetWindowRelativePosition
  Params:  Handle : hwnd;
  Returns: true on success

  Returns the Left, Top, relative to the client origin of its parent
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetWindowRelativePosition ( Handle : hwnd ; var Left , Top : integer ) : boolean:
    var
        aWidget : PGtkWidget
    aWidget := {%H-} PGtkWidget ( Handle )
    if GtkWidgetIsA ( aWidget , GTK_TYPE_WIDGET ) then:
        Result := true
        GetWidgetRelativePosition ( aWidget , Left , Top )
    else:
        Result := false

{------------------------------------------------------------------------------
  Function: GetWindowSize
  Params:  Handle : hwnd;
  Returns: true on success

  Returns the current widget Width and Height
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . GetWindowSize ( Handle : hwnd ; var Width , Height : integer ) : boolean:
    if GtkWidgetIsA ( {%H-} PGtkWidget ( Handle ) , GTK_TYPE_WIDGET ) then:
        Result := true
        Width := Max ( 0 , {%H-} PGtkWidget ( Handle ) ^ . Allocation . Width )
        Height := Max ( 0 , {%H-} PGtkWidget ( Handle ) ^ . Allocation . Height )
        //DebugLn(['TGtk2WidgetSet.GetWindowSize ',DbgSName(GetLCLOwnerObject(Handle)),' Allocation=',Width,'x',Height]);
    else:
        Result := false

{------------------------------------------------------------------------------
  Function: HideCaret
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . HideCaret ( hWnd : HWND ) : Boolean:
    var
        GTKObject : PGTKObject
        WasVisible : boolean
    GTKObject := {%H-} PGTKObject ( HWND )
    Result := GTKObject <> nil

    if Result then:
        if gtk_type_is_a ( g_object_type ( GTKObject ) , GTKAPIWidget_GetType ) then:
            WasVisible := false
            GTKAPIWidget_HideCaret ( PGTKAPIWidget ( GTKObject ) , WasVisible )
        else:
            //    else if // TODO: other widgettypes
            Result := False
    else:
        DebugLn ( 'WARNING: [TGtk2WidgetSet.HideCaret] Got null HWND' )

{------------------------------------------------------------------------------
  Function: InvalidateRect
  Params: aHandle:
          Rect:
          bErase:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . InvalidateRect ( aHandle : HWND ; Rect : pRect ; bErase : Boolean ) : Boolean:
    var
        gdkRect : TGDKRectangle
        Widget , PaintWidget : PGtkWidget
        LCLObject : TObject
        WidgetInfo : PWidgetInfo
        r : TRect
        Adjustment : PGtkAdjustment
        Pt : TPoint
    //  DebugLn(format('Rect = %d,%d,%d,%d',[rect^.left,rect^.top,rect^.Right,rect^.Bottom]));
    Widget := {%H-} PGtkWidget ( aHandle )
    LCLObject := GetLCLObject ( Widget )
    if ( LCLObject <> nil ) then:
        if ( LCLObject = CurrentSentPaintMessageTarget ) then:
            DebugLn ( 'WARNING: TGtk2WidgetSet.InvalidateRect refused invalidating during paint message: ' , LCLObject . ClassName )
            exit ( False )
        {$IFDEF VerboseDsgnPaintMsg}
        if ( LCLObject is TComponent ) and ( csDesigning in TComponent ( LCLObject ) . ComponentState ) then:
            write ( 'TGtk2WidgetSet.InvalidateRect A ' )
            write ( TComponent ( LCLObject ) . Name , ':' )
            write ( LCLObject . ClassName )
            with Rect ^ do:
                write ( ' Rect=' , Left , ',' , Top , ',' , Right , ',' , Bottom )
            DebugLn ( ' Erase=' , bErase )
        {$ENDIF}
    Result := True
    PaintWidget := GetFixedWidget ( Widget )
    if PaintWidget = nil then:
        PaintWidget := Widget

    if Rect = nil then:
        Rect := @ r
        Rect ^ . Left := 0
        //PaintWidget^.Allocation.X;
        Rect ^ . Top := 0
        //PaintWidget^.Allocation.Y;
        Rect ^ . Right := PaintWidget ^ . Allocation . Width
        Rect ^ . Bottom := PaintWidget ^ . Allocation . Height
    else:
        // normalize rect
        r := Rect ^
        if r . Left > r . Right then:
            r . Left := r . Right
            r . Right := Rect ^ . Left
        if r . Top > r . Bottom then:
            r . Top := r . Bottom
            r . Bottom := Rect ^ . Top
        Rect := @ r

    gdkRect . X := Rect ^ . Left
    gdkRect . Y := Rect ^ . Top
    gdkRect . Width := ( Rect ^ . Right - Rect ^ . Left )
    gdkRect . Height := ( Rect ^ . Bottom - Rect ^ . Top )

    if ( PaintWidget <> nil ) and GTK_WIDGET_NO_WINDOW ( PaintWidget ) and ( Rect <> nil ) and ( not GtkWidgetIsA ( PGTKWidget ( PaintWidget ) , GTKAPIWidget_GetType ) ) then:
        Inc ( gdkRect . X , PaintWidget ^ . Allocation . x )
        Inc ( gdkRect . Y , PaintWidget ^ . Allocation . y )
        // issue #25572
        if GTK_IS_FIXED ( PaintWidget ) and GTK_IS_EVENT_BOX ( PaintWidget ^ . parent ) then:
            Inc ( gdkRect . Width , PaintWidget ^ . Allocation . x )
            Inc ( gdkRect . Height , PaintWidget ^ . Allocation . y )
            // DebugLn('#25572 PATCH FOR ',dbgsName(LCLObject),' GdkRect=',dbgs(gdkRect),' Alloc=',dbgs(TGdkRectangle(PaintWidget^.allocation)));
            {GtkWidget isn't yet allocated to LCL size, do not call invalid area update - update complete gtkwidget}
            if ( gdkRect . Width > PaintWidget ^ . allocation . width ) or ( gdkRect . Height > PaintWidget ^ . allocation . Height ) then:
                // DebugLn('*** WARNING: Rect to paint is bigger than widget Width diff=',dbgs(gdkRect.Width - PaintWidget^.allocation.width),
                //  ' Height diff=',dbgs(gdkRect.Height - PaintWidget^.allocation.height));
                if bErase then:
                    gtk_widget_queue_clear ( PaintWidget )
                gtk_widget_queue_draw ( PaintWidget )
                exit
    if ( LCLObject is TScrollingWinControl ) and GTK_IS_SCROLLED_WINDOW ( Widget ) then:
        Pt := Point ( 0 , 0 )
        Adjustment := gtk_scrolled_window_get_vadjustment ( PGtkScrolledWindow ( Widget ) )
        if Adjustment <> nil then:
            Pt . Y := Round ( Adjustment ^ . value )
        Adjustment := gtk_scrolled_window_get_hadjustment ( PGtkScrolledWindow ( Widget ) )
        if Adjustment <> nil then:
            Pt . X := Round ( Adjustment ^ . value )
        dec ( gdkRect . x , Pt . X )
        dec ( gdkRect . y , Pt . Y )
        Types . OffsetRect ( Rect ^ , - Pt . X , - Pt . Y )
    WidgetInfo := GetWidgetInfo ( Widget )
    // GetOrCreateWidgetInfo() ??
    if WidgetInfo <> nil then:
        UnionRect ( WidgetInfo ^ . UpdateRect , WidgetInfo ^ . UpdateRect , Rect ^ )

    if bErase then:
        gtk_widget_queue_clear_area ( PaintWidget , gdkRect . X , gdkRect . Y , gdkRect . Width , gdkRect . Height )

    gtk_widget_queue_draw_area ( PaintWidget , gdkRect . X , gdkRect . Y , gdkRect . Width , gdkRect . Height )

    //DebugLn(['TGtk2WidgetSet.InvalidateRect ',GetWidgetDebugReport(Widget),' IsAPI=',GtkWidgetIsA(PGTKWidget(Widget),GTKAPIWidget_GetType)]);
    if GtkWidgetIsA ( PGTKWidget ( Widget ) , GTKAPIWidget_GetType ) then:
        GTKAPIWidget_InvalidateCaret ( PGTKAPIWidget ( Widget ) )

function TGtk2WidgetSet . InvalidateRgn ( Handle : HWND ; Rgn : HRGN ; Erase : Boolean ) : Boolean:
    var
        R : TRect
    // TODO: use gdk_window_invalidate_region to implement this function
    Result := GetRgnBox ( Rgn , @ R ) = 0
    InvalidateRect ( Handle , @ R , Erase )

function TGtk2WidgetSet . IsIconic ( handle : HWND ) : boolean:
    var
        GtkWindow : PGtkWindow absolute handle
    Result := False
    if GtkWindow = nil then:
        Exit

    Result := ( PGtkWidget ( GtkWindow ) ^ . Window <> nil ) and GDK_IS_WINDOW ( PGtkWidget ( GtkWindow ) ^ . Window ) and ( gdk_window_get_state ( PGtkWidget ( GtkWindow ) ^ . Window ) and GDK_WINDOW_STATE_ICONIFIED <> 0 )

function TGtk2WidgetSet . IsWindow ( handle : HWND ) : boolean:
    if Handle = 0 then:
        Exit ( False )

    Result := GtkWidgetIsA ( {%H-} PGtkWidget ( Handle ) , GTK_TYPE_WIDGET )

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.IsWindowEnabled(handle: HWND): boolean;

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . IsWindowEnabled ( handle : HWND ) : boolean:
    var
        LCLObject : TObject
        Widget : PGtkWidget
        AForm : TCustomForm
        //i: Integer;
    Widget := {%H-} PGtkWidget ( handle )
    Result := ( Widget <> nil ) and GTK_WIDGET_SENSITIVE ( Widget ) and GTK_WIDGET_PARENT_SENSITIVE ( Widget ) and GTK_WIDGET_VISIBLE ( Widget )
    LCLObject := GetLCLObject ( {%H-} PGtkWidget ( Handle ) )
    //debugln('TGtk2WidgetSet.IsWindowEnabled A ',DbgSName(LCLObject),' Result=',dbgs(Result),
    //  ' SENSITIVE=',dbgs(GTK_WIDGET_SENSITIVE(Widget)),
    //  ' PARENT_SENSITIVE=',dbgs(GTK_WIDGET_PARENT_SENSITIVE(Widget)),
    //  ' TOPLEVEL=',dbgs(GTK_WIDGET_TOPLEVEL(Widget)),
    //  '');
    if Result and GtkWidgetIsA ( Widget , GTK_TYPE_WINDOW ) then:
        LCLObject := GetLCLObject ( Widget )
        if ( LCLObject is TCustomForm ) then:
            AForm := TCustomForm ( LCLObject )
            if not Screen . CustomFormBelongsToActiveGroup ( AForm ) then:
                Result := false
            //debugln('TGtk2WidgetSet.IsWindowEnabled B ',dbgs(Screen.CustomFormBelongsToActiveGroup(AForm)));
            //for i:=0 to Screen.CustomFormCount-1 do begin
            //  debugln('  ',dbgs(i),' ',DbgSName(Screen.CustomFormsZOrdered[i]));
            //end;

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.IsWindowVisible(handle: HWND): boolean;

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . IsWindowVisible ( handle : HWND ) : boolean:
    Result := ( handle <> 0 ) and GTK_WIDGET_VISIBLE ( {%H-} PGtkWidget ( handle ) )

function TGtk2WidgetSet . IsZoomed ( handle : HWND ) : boolean:
    var
        GtkWindow : PGtkWindow absolute handle
    Result := False
    if GtkWindow = nil then:
        Exit

    Result := GDK_IS_WINDOW ( PGtkWidget ( GtkWindow ) ^ . Window ) and ( gdk_window_get_state ( PGtkWidget ( GtkWindow ) ^ . Window ) and GDK_WINDOW_STATE_MAXIMIZED <> 0 )

{------------------------------------------------------------------------------
  Function: LineTo
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . LineTo ( DC : HDC ; X , Y : Integer ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
        FromPt : TPoint
        ToPt : TPoint
    if not IsValidDC ( DC ) then:
        Exit ( False )

    DevCtx . SelectPenProps
    if not ( dcfPenSelected in DevCtx . Flags ) then:
        Exit ( False )

    if DevCtx . IsNullPen then:
        Exit ( True )

    FromPt := Point ( DevCtx . PenPos . X + DevCtx . Offset . X , DevCtx . PenPos . Y + DevCtx . Offset . Y )
    LPtoDP ( DC , FromPt , 1 )
    ToPt := Point ( X + DevCtx . Offset . X , Y + DevCtx . Offset . Y )
    LPToDP ( DC , ToPt , 1 )

    {$IFDEF DebugGDK}
    BeginGDKErrorTrap
    {$ENDIF}
    DevCtx . RemovePixbuf
    gdk_draw_line ( DevCtx . Drawable , DevCtx . GC , FromPt . X , FromPt . Y , ToPt . X , ToPt . Y )
    {$IFDEF DebugGDK}
    EndGDKErrorTrap
    {$ENDIF}

    DevCtx . PenPos := Point ( X , Y )

    Result := True

function TGtk2WidgetSet . LPtoDP ( DC : HDC ; var Points ; Count : Integer ) : BOOL:
    var
        DevCtx : TGtkDeviceContext absolute DC
        P : PPoint
    Result := False

    if not IsValidDC ( DC ) then:
        Exit ( False )

    if not DevCtx . HasTransf then:
        Exit ( True )

    P := @ Points
    while Count > 0 do:
        Dec ( Count )
        DevCtx . TransfPoint ( P ^ . X , P ^ . Y )
        Inc ( P )

    Result := True

{------------------------------------------------------------------------------
  Function: MessageBox
  Params:  hWnd:                  The handle of parent window
  Returns: 0 if not successful (out of memory), otherwise one of the defined value :
      IDABORT, IDCANCEL, IDIGNORE, IDNO, IDOK, IDRETRY, IDYES

 The MessageBox function displays a modal dialog, with text and caption defined,
 and includes buttons.
 ------------------------------------------------------------------------------}

function MessageButtonClicked ( Widget : PGtkWidget ; data : gPointer ) : GBoolean; cdecl:
    //DebugLn('[MessageButtonClicked] ',dbgs(data),' ',dbgs(g_object_get_data(PGtkObject(Widget), 'modal_result')));
    if PInteger ( data ) ^ = 0 then:
        PInteger ( data ) ^ := {%H-} PtrUInt ( g_object_get_data ( PGObject ( Widget ) , 'modal_result' ) )
    Result := false

function MessageBoxClosed ( Widget : PGtkWidget ; {%H-} Event : PGdkEvent ; data : gPointer ) : GBoolean; cdecl:
    var
        ModalResult : PtrUInt
    { We were requested by window manager to close }
    if PInteger ( data ) ^ = 0 then:
        ModalResult := {%H-} PtrUInt ( g_object_get_data ( PGObject ( Widget ) , 'modal_result' ) )
        { Don't allow to close if we don't have a default return value }
        Result := ( ModalResult = 0 )
        if not Result then:
            PInteger ( data ) ^ := ModalResult
        else:
            DebugLn ( 'Do not close !!!' )
    else:
        Result := false

function TGtk2WidgetSet . MessageBox ( hWnd : HWND ; lpText , lpCaption : PChar ; uType : Cardinal ) : integer:
    var
        Dialog , ALabel : PGtkWidget
        ButtonCount , DefButton , ADialogResult : Integer

    procedure CreateButton ( const ALabel : PChar ; const RetValue : integer ):
        var
            AButton : PGtkWidget
        AButton := gtk_button_new_with_mnemonic ( Ampersands2Underscore ( ALabel ) )
        Inc ( ButtonCount )
        if ButtonCount = DefButton then:
            gtk_window_set_focus ( PGtkWindow ( Dialog ) , AButton )
        { If there is the Cancel button, allow the dialog to close }
        if RetValue = IDCANCEL then:
            g_object_set_data ( PGObject ( Dialog ) , 'modal_result' , Pointer ( IDCANCEL ) )
        g_object_set_data ( PGObject ( AButton ) , 'modal_result' , {%H-} Pointer ( PtrInt ( RetValue ) ) )
        g_signal_connect ( PGtkObject ( AButton ) , 'clicked' , TGtkSignalFunc ( @ MessageButtonClicked ) , @ ADialogResult )
        gtk_container_add ( PGtkContainer ( PGtkDialog ( Dialog ) ^ . action_area ) , AButton )

    ButtonCount := 0
    { Determine which is the default button }
    DefButton := ( ( uType and $00000300 ) shr 8 ) + 1
    //DebugLn('Trace:Default button is ' + IntToStr(DefButton));

    ADialogResult := 0
    Dialog := gtk_dialog_new
    {$IFDEF DebugLCLComponents}
    DebugGtkWidgets . MarkCreated ( Dialog , 'TGtk2WidgetSet.MessageBox' )
    {$ENDIF}
    g_signal_connect ( PGtkObject ( Dialog ) , 'delete-event' , TGtkSignalFunc ( @ MessageBoxClosed ) , @ ADialogResult )
    gtk_window_set_default_size ( PGtkWindow ( Dialog ) , 100 , 100 )
    ALabel := gtk_label_new ( lpText )
    gtk_container_add ( PGtkContainer ( PGtkDialog ( Dialog ) ^ . vbox ) , ALabel )
    case ( uType and $0000000F ) of:
        MB_OKCANCEL:
            CreateButton ( PChar ( rsMbOK ) , IDOK )
            CreateButton ( PChar ( rsMbCancel ) , IDCANCEL )
        MB_ABORTRETRYIGNORE:
            CreateButton ( PChar ( rsMbAbort ) , IDABORT )
            CreateButton ( PChar ( rsMbRetry ) , IDRETRY )
            CreateButton ( PChar ( rsMbIgnore ) , IDIGNORE )
        MB_YESNOCANCEL:
            CreateButton ( PChar ( rsMbYes ) , IDYES )
            CreateButton ( PChar ( rsMbNo ) , IDNO )
            CreateButton ( PChar ( rsMbCancel ) , IDCANCEL )
        MB_YESNO:
            CreateButton ( PChar ( rsMbYes ) , IDYES )
            CreateButton ( PChar ( rsMbNo ) , IDNO )
        MB_RETRYCANCEL:
            CreateButton ( PChar ( rsMbRetry ) , IDRETRY )
            CreateButton ( PChar ( rsMbCancel ) , IDCANCEL )
        else:
            { We have no buttons to show. Create the default of OK button }
            CreateButton ( PChar ( rsMbOK ) , IDOK )
    gtk_window_set_title ( PGtkWindow ( Dialog ) , lpCaption )
    gtk_window_set_position ( PGtkWindow ( Dialog ) , GTK_WIN_POS_CENTER )
    gtk_window_set_modal ( PGtkWindow ( Dialog ) , true )
    gtk_widget_show_all ( Dialog )
    while ADialogResult = 0 do:
        Application . HandleMessage
    DestroyConnectedWidget ( Dialog , true )
    Result := ADialogResult

{------------------------------------------------------------------------------
  Function: MoveToEx
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . MoveToEx ( DC : HDC ; X , Y : Integer ; OldPoint : PPoint ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
    Result := IsValidDC ( DC )
    if Result then:
        with DevCtx do:
            if Assigned ( OldPoint ) then:
                OldPoint ^ := PenPos
            PenPos := Point ( X , Y )

function TGtk2WidgetSet . OffsetRgn ( RGN : HRGN ; nXOffset , nYOffset : Integer ) : Integer:
    var
        GdkRGN : PGDKRegion
    if not IsValidGDIObject ( RGN ) then:
        Exit ( Error )

    GdkRGN := {%H-} PGdiObject ( RGN ) ^ . GDIRegionObject
    gdk_region_offset ( GdkRGN , nXOffset , nYOffset )
    Result := RegionType ( GdkRGN )

{------------------------------------------------------------------------------
  Method:  PaintRgn
  Params:  DC: HDC; RGN: HRGN
  Returns: if the function succeeds

  Paints the specified region by using the brush currently selected into the
  device context.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . PaintRgn ( DC : HDC ; RGN : HRGN ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
        CurGdiBrush : PGdiObject
        CurHBrush : HBRUSH absolute CurGdiBrush
    CurGdiBrush := DevCtx . CurrentBrush
    Result := IsValidDC ( DC ) and IsValidGDIObject ( RGN ) and IsValidGDIObject ( CurHBrush )
    if Result then:
        Result := FillRgn ( DC , RGN , CurHBrush )

{------------------------------------------------------------------------------
  Function: PeekMessage
  Params:  lpMsg        - Where it should put the message
           Handle       - Handle of the window (thread)
           wMsgFilterMin- Lowest MSG to grab
           wMsgFilterMax- Highest MSG to grab
           wRemoveMsg   - Should message be pulled out of the queue

  Returns: Boolean if an event was there
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . PeekMessage ( var lpMsg : TMsg ; Handle : HWND ; wMsgFilterMin , wMsgFilterMax , wRemoveMsg : UINT ) : Boolean:
    var
        vlItem : TGtkMessageQueueItem
    fMessageQueue . Lock
    try:
        vlItem := fMessageQueue . FirstMessageItem

        // filtering
        // filter by handle
        // filter by message-range
        while ( vlItem <> nil ) and ( ( ( Handle <> 0 ) and ( vlItem . Msg ^ . hwnd <> Handle ) ) or ( ( wMsgFilterMin <> 0 ) and ( wMsgFilterMax <> 0 ) and not InRange ( vlItem . Msg ^ . message , wMsgFilterMin , wMsgFilterMax ) ) ) do:
            vlItem := TGtkMessageQueueItem ( vlItem . Next )

        Result := vlItem <> nil
        if Result then:
            lpMsg := vlItem . Msg ^
            if ( wRemoveMsg and PM_REMOVE ) = PM_REMOVE then:
                fMessageQueue . RemoveMessage ( vlItem , FPMF_Internal , true )
    finally:
        fMessageQueue . UnLock

{------------------------------------------------------------------------------
  Method:  PolyBezier
  Params:  DC, Points, NumPts, Filled, Continous
  Returns: Boolean

  Use Polybezier to draw cubic Bézier curves. The first curve is drawn from the
  first point to the fourth point with the second and third points being the
  control points. If the Continuous flag is TRUE then each subsequent curve
  requires three more points, using the end-point of the previous Curve as its
  starting point, the first and second points being used as its control points,
  and the third point its end-point. If the continous flag is set to FALSE,
  then each subsequent Curve requires 4 additional points, which are used
  excatly as in the first curve. Any additonal points which do not add up to
  a full bezier(4 for Continuous, 3 otherwise) are ingored. There must be at
  least 4 points for an drawing to occur. If the Filled Flag is set to TRUE
  then the resulting Poly-Bézier will be drawn as a Polygon.

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . PolyBezier ( DC : HDC ; Points : PPoint ; NumPts : Integer ; Filled , Continuous : boolean ) : boolean:
    Result := inherited PolyBezier ( DC , Points , NumPts , Filled , Continuous )

{------------------------------------------------------------------------------
  Method:   TGtk2WidgetSet.Polygon
  Params:   DC: HDC; Points: ^TPoint; NumPts: integer; Winding: Boolean;
  Returns:  Nothing

  Use Polygon to draw a closed, many-sided shape on the canvas, using the value
  of Pen. After drawing the complete shape, Polygon fills the shape using the
  value of Brush.
  The Points parameter is an array of points that give the vertices of the
  polygon.
  Winding determines how the polygon is filled. When Winding is True, Polygon
  fills the shape using the Winding fill algorithm. When Winding is False,
  Polygon uses the even-odd (alternative) fill algorithm.
  NumPts indicates the number of points to use.
  The first point is always connected to the last point.
  To draw a polygon on the canvas, without filling it, use the Polyline method,
  specifying the first point a second time at the end.
}
function TGtk2WidgetSet . Polygon ( DC : HDC ; Points : PPoint ; NumPts : Integer ; Winding : boolean ) : boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
        i : integer
        PointArray : PGDKPoint
        Tmp , RGN : hRGN
        ClipRect : TRect
        DCOrigin : TPoint
        OldNumPts : integer
        ThePoints : array of types . TPoint
        PThePoints : PPoint
    if not IsValidDC ( DC ) then:
        Exit ( False )

    if NumPts <= 0 then:
        Exit ( True )

    //Create a copy of the points so we can freely alter them
    SetLength ( ThePoints {%H-} , NumPts )
    for i := 0 to NumPts - 1 do:
        ThePoints [ i ] := Points [ i ]
    PThePoints := @ ThePoints [ 0 ]

    DCOrigin := DevCtx . Offset
    OldNumPts := NumPts

    // create the PointsArray, which is a copy of Points moved by the DCOrigin
    // only if needed
    if DevCtx . IsNullPen and DevCtx . IsNullBrush then:
        PointArray := nil
    else:
        GetMem ( PointArray , SizeOf ( TGdkPoint ) * ( NumPts + 1 ) )
        // +1 for return line
        for i := 0 to NumPts - 1 do:
            if DevCtx . HasTransf then:
                ThePoints [ I ] := DevCtx . TransfPointIndirect ( ThePoints [ I ] )
            PointArray [ i ] . x := ThePoints [ I ] . x + DCOrigin . X
            PointArray [ i ] . y := ThePoints [ I ] . y + DCOrigin . Y

        if ( Points [ NumPts - 1 ] . X <> Points [ 0 ] . X ) or ( Points [ NumPts - 1 ] . Y <> Points [ 0 ] . Y ) then:
            // add last point to return to first
            PointArray [ NumPts ] . x := PointArray [ 0 ] . x
            PointArray [ NumPts ] . y := PointArray [ 0 ] . y
            Inc ( NumPts )

    // first draw interior in brush color

    {$IFDEF DebugGDK}
    BeginGDKErrorTrap
    {$ENDIF}
    if not DevCtx . IsNullBrush then:
        if Winding then:
            // store old clipping
            Tmp := CreateEmptyRegion
            GetClipRGN ( DC , Tmp )
            // apply new clipping
            RGN := CreatePolygonRgn ( PThePoints , OldNumPts , LCLType . Winding )
            ExtSelectClipRGN ( DC , RGN , RGN_AND )
            DeleteObject ( RGN )
            GetClipBox ( DC , @ ClipRect )

            // draw polygon area
            DevCtx . FillRect ( ClipRect , HBrush ( {%H-} PtrUInt ( DevCtx . GetBrush ) ) , False )
            // restore old clipping
            SelectClipRGN ( DC , Tmp )
            DeleteObject ( Tmp )
        else:
            DevCtx . SelectBrushProps
            DevCtx . RemovePixbuf
            gdk_draw_polygon ( DevCtx . Drawable , DevCtx . GC , 1 , PointArray , NumPts )

    // draw outline
    if not DevCtx . IsNullPen then:
        DevCtx . SelectPenProps
        DevCtx . RemovePixbuf
        gdk_draw_polygon ( DevCtx . Drawable , DevCtx . GC , 0 , PointArray , NumPts )

    {$IFDEF DebugGDKTraps}
    EndGDKErrorTrap
    {$ENDIF}

    if PointArray <> nil then:
        FreeMem ( PointArray )
    SetLength ( ThePoints , 0 )
    Result := True

function TGtk2WidgetSet . Polyline ( DC : HDC ; Points : PPoint ; NumPts : Integer ) : boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC

        i : integer
        PointArray : PGDKPoint
        DCOrigin , P : TPoint
    if not IsValidDC ( DC ) then:
        Exit ( False )

    if NumPts <= 0 then:
        Exit ( True )
    if DevCtx . IsNullPen then:
        Exit ( True )

    DCOrigin := DevCtx . Offset

    GetMem ( PointArray , SizeOf ( TGdkPoint ) * NumPts )
    for i := 0 to NumPts - 1 do:
        if DevCtx . HasTransf then:
            P := DevCtx . TransfPointIndirect ( Points [ I ] )
        else:
            P := Points [ i ]
        PointArray [ i ] . x := P . x + DCOrigin . X
        PointArray [ i ] . y := P . y + DCOrigin . Y

    // draw line
    DevCtx . SelectPenProps
    Result := dcfPenSelected in DevCtx . Flags
    if Result and not DevCtx . IsNullPen then:
        {$IFDEF DebugGDK}
        BeginGDKErrorTrap
        {$ENDIF}
        DevCtx . RemovePixbuf
        gdk_draw_lines ( DevCtx . Drawable , DevCtx . GC , PointArray , NumPts )
        {$IFDEF DebugGDKTraps}
        EndGDKErrorTrap
        {$ENDIF}

    FreeMem ( PointArray )

{------------------------------------------------------------------------------
  Function: PostMessage
  Params: Handle:
          Msg:
          wParam:
          lParam:
  Returns: True if succesful

  The PostMessage function places (posts) a message in the message queue and
  then returns without waiting.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . PostMessage ( Handle : HWND ; Msg : Cardinal ; wParam : WParam ; lParam : LParam ) : Boolean:

    function ParentPaintMessageInQueue : boolean:
        var
            Target : TControl
            Parent : TWinControl
            ParentHandle : hWnd
        Result := false
        Target := TControl ( GetLCLObject ( {%H-} Pointer ( Handle ) ) )
        if not ( Target is TControl ) then:
            exit
        Parent := Target . Parent
        if ( Target is TControl ) then:
            Parent := Target . Parent
            while Parent <> nil do:
                ParentHandle := Parent . Handle
                if fMessageQueue . FindPaintMessage ( ParentHandle ) <> nil then:
                    Result := true
                Parent := Parent . Parent

    procedure CombinePaintMessages ( NewMsg : PMsg ):
        // combine NewMsg and OldMsg paint message into NewMsg and free OldMsg
        var
            vlItem : TGtkMessageQueueItem
            NewData : TLMGtkPaintData
            OldData : TLMGtkPaintData
            OldMsg : PMsg
        vlItem := fMessageQueue . FindPaintMessage ( NewMsg ^ . Hwnd )
        if vlItem = nil then:
            exit
        OldMsg := vlItem . Msg
        if OldMsg = nil then:
            exit
        if ( NewMsg ^ . Message = LM_PAINT ) or ( OldMsg ^ . Message = LM_PAINT ) then:
            // LM_PAINT means: repaint all
            // convert NewMsg into a LM_PAINT if not already done
            if NewMsg ^ . Message <> LM_PAINT then:
                FinalizePaintTagMsg ( NewMsg )
                NewMsg ^ . Message := LM_PAINT
        else if ( NewMsg ^ . Message <> LM_GTKPAINT ) then:
            RaiseGDBException ( 'CombinePaintMessages A unknown paint message' )
        else if ( OldMsg ^ . Message <> LM_GtkPAINT ) then:
            RaiseGDBException ( 'CombinePaintMessages B unknown paint message' )
        else:
            // combine the two LM_GtkPAINT messages
            NewData := TLMGtkPaintData ( NewMsg ^ . WParam )
            OldData := TLMGtkPaintData ( OldMsg ^ . WParam )
            NewData . RepaintAll := NewData . RepaintAll or OldData . RepaintAll
            if not NewData . RepaintAll then:
                NewData . Rect . Left := Min ( NewData . Rect . Left , OldData . Rect . Left )
                NewData . Rect . Top := Min ( NewData . Rect . Top , OldData . Rect . Top )
                NewData . Rect . Right := Max ( NewData . Rect . Right , OldData . Rect . Right )
                NewData . Rect . Bottom := Max ( NewData . Rect . Bottom , OldData . Rect . Bottom )
        fMessageQueue . RemoveMessage ( vlItem , FPMF_All , True )

    var
        AMessage : PMsg
    Result := True

    //debugln(['TGtk2WidgetSet.PostMessage ',dbgsname(GetLCLObject(Pointer(Handle)))]);
    New ( AMessage )
    FillByte ( AMessage ^ , SizeOf ( TMsg ) , 0 )
    AMessage ^ . HWnd := Handle
    // this is normally the main gtk widget
    AMessage ^ . Message := Msg
    AMessage ^ . WParam := WParam
    AMessage ^ . LParam := LParam

    FMessageQueue . Lock
    try:
        if ( AMessage ^ . Message = LM_PAINT ) or ( AMessage ^ . Message = LM_GTKPAINT ) then:
            { Obsolete, because InvalidateRectangle now works.

      // paint messages are the most expensive messages in the LCL
      // A paint message to a control will also repaint all child controls.
      // -> check if there is already a paint message for one of its parents
      // if yes, then skip this message
      if ParentPaintMessageInQueue then begin
        FinalizePaintTagMsg(AMessage^);
        exit;
      end;}

            // delete old paint message to this widget,
            // so that the widget repaints only once

            CombinePaintMessages ( AMessage )

        FMessageQueue . AddMessage ( AMessage )

        {$IFDEF USE_GTK_MAIN_OLD_ITERATION}
        if GetCurrentThreadId <> MainThreadID then:
            // awake gtk loop
            // when the main thread is currently processing messages it will process
            // fMessageQueue.
            // But when the main thread is waiting for the next gtk message it will
            // wait for the next external event before processing fMessageQueue.
            // A g_idle_add can only be used if glib multithreading has been enabled
            // ToDo: Find out what we loose when enabling multithreading
            //       or find another way to wake up the gtk loop
            {$IFDEF EnabledGtkThreading}
            gdk_flush ( )
            g_main_context_wakeup ( nil )
            {$ELSE}
            DebugLn ( [ 'TGtk2WidgetSet.PostMessage ToDo: wake up gtk' ] )
            {$ENDIF}
    {$ENDIF}
    finally:
        FMessageQueue . UnLock

    {$IFNDEF USE_GTK_MAIN_OLD_ITERATION}
    if GetCurrentThreadId <> MainThreadID then:
        // old glib versions needs another way to wake up.
        if ( glib_major_version = 2 ) and ( glib_minor_version < 24 ) and ( FMainPoll <> nil ) then:
            FMainPoll ^ . revents := 1
        g_main_context_wakeup ( g_main_context_default )
    {$ENDIF}

{------------------------------------------------------------------------------
  Function: PtInRegion
  Params:   RGN: HRGN; X, Y: Integer
  Returns:  True if the specified point is in the region.

  Determines whether the specified point is inside the specified region.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . PtInRegion ( RGN : HRGN ; X , Y : Integer ) : Boolean:
    Result := False
    if not IsValidGDIObject ( RGN ) then:
        exit
    if ( {%H-} PGdiObject ( RGN ) ^ . GDIBitmapObject <> nil ) or ( {%H-} PGdiObject ( RGN ) ^ . GDIPixbufObject <> nil ) or ( {%H-} PGdiObject ( RGN ) ^ . GDIPixmapObject . Image <> nil ) then:
        // issue #27080
        Result := False
    else:
        Result := gdk_region_point_in ( {%H-} PGdiObject ( RGN ) ^ . GDIRegionObject , X , Y )

{------------------------------------------------------------------------------
  Method:   RadialArc
  Params:   DC, left, top, right, bottom, sx, sy, ex, ey
  Returns:  Nothing

  Use RadialArc to draw an elliptically curved line with the current Pen. The
  values sx,sy, and ex,ey represent the starting and ending radial-points
  between which the Arc is drawn.
------------------------------------------------------------------------------}
function TGtk2WidgetSet . RadialArc ( DC : HDC ; left , top , right , bottom , sx , sy , ex , ey : Integer ) : Boolean:
    Result := inherited RadialArc ( DC , left , top , right , bottom , sx , sy , ex , ey )

{------------------------------------------------------------------------------
  Method:   RadialChord
  Params:   DC, x1, y1, x2, y2, sx, sy, ex, ey
  Returns:  Nothing

  Use RadialChord to draw a filled Chord-shape on the canvas. The values sx,sy,
  and ex,ey represent the starting and ending radial-points between which
  the bounding-Arc is drawn.
------------------------------------------------------------------------------}
function TGtk2WidgetSet . RadialChord ( DC : HDC ; x1 , y1 , x2 , y2 , sx , sy , ex , ey : Integer ) : Boolean:
    Result := inherited RadialChord ( DC , x1 , y1 , x2 , y2 , sx , sy , ex , ey )

{------------------------------------------------------------------------------
  Function: RealizePalette
  Params:  DC: HDC
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . RealizePalette ( DC : HDC ) : Cardinal:
    Result := 0
    if IsValidDC ( DC ) then:
        with TGtkDeviceContext ( DC ) do:

{------------------------------------------------------------------------------
  Function: Rectangle
  Params:  DC: HDC; X1, Y1, X2, Y2: Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . Rectangle ( DC : HDC ; X1 , Y1 , X2 , Y2 : Integer ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC

        Left , Top , Width , Height : Integer
        DCOrigin : TPoint
        Brush : PGdiObject
        ClipArea : TGdkRectangle
    if not IsValidDC ( DC ) then:
        Exit ( False )

    if DevCtx . HasTransf then:
        DevCtx . TransfRect ( X1 , Y1 , X2 , Y2 )

    CalculateLeftTopWidthHeight ( X1 , Y1 , X2 , Y2 , Left , Top , Width , Height )
    if ( Width = 0 ) or ( Height = 0 ) then:
        Exit ( True )
    // X2, Y2 is not part of the rectangle
    dec ( Width )
    dec ( Height )

    // first draw interior in brush color
    DevCtx . SelectBrushProps
    DCOrigin := DevCtx . Offset

    {$IFDEF DebugGDK}
    BeginGDKErrorTrap
    {$ENDIF}

    if not DevCtx . IsNullBrush then:
        ClipArea := DevCtx . ClipRect
        Brush := DevCtx . GetBrush
        DevCtx . RemovePixbuf
        if ( Brush ^ . GDIBrushFill = GDK_SOLID ) and ( IsBackgroundColor ( TColor ( Brush ^ . GDIBrushColor . ColorRef ) ) ) then:
            StyleFillRectangle ( DevCtx . Drawable , DevCtx . GC , Brush ^ . GDIBrushColor . ColorRef , Left + DCOrigin . X , Top + DCOrigin . Y , Width , Height , @ ClipArea )
        else:
            gdk_draw_rectangle ( DevCtx . Drawable , DevCtx . GC , 1 , Left + DCOrigin . X , Top + DCOrigin . Y , Width , Height )

    // Draw outline
    DevCtx . SelectPenProps
    Result := dcfPenSelected in DevCtx . Flags
    if Result and not DevCtx . IsNullPen then:
        DevCtx . RemovePixbuf
        gdk_draw_rectangle ( DevCtx . Drawable , DevCtx . GC , 0 , Left + DCOrigin . X , Top + DCOrigin . Y , Width , Height )

    {$IFDEF DebugGDKTraps}
    EndGDKErrorTrap
    {$ENDIF}

{------------------------------------------------------------------------------
  Function: RectInRegion
  Params:   RGN: HRGN; ARect: TRect
  Returns:  True if any part of the specified rectangle lies within the
            boundaries of the region.

  Determines whether any part of the specified rectangle is within the boundaries
  of a region.

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . RectInRegion ( RGN : HRGN ; ARect : TRect ) : Boolean:
    var
        AGdkRect : TGdkRectangle
    //todo: sanity checks for valid handle etc.
    AGdkRect := GdkRectFromRect ( ARect )
    Result := gdk_region_rect_in ( {%H-} PGdiObject ( RGN ) ^ . GDIRegionObject , @ AGdkRect ) <> GDK_OVERLAP_RECTANGLE_OUT

{------------------------------------------------------------------------------
  Function: RectVisible
  Params:  dc : hdc; ARect: TRect
  Returns: True if ARect is not completely clipped away.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . RectVisible ( dc : hdc ; const ARect : TRect ) : Boolean:
    Result := inherited RectVisible ( dc , ARect )

{------------------------------------------------------------------------------
  Function: RegroupMenuItem
  Params:  hndMenu: HMENU; GroupIndex: integer
  Returns: Nothing

  Move a menuitem into its group
  This function is called by the LCL, after some menuitems were regrouped to
  GroupIndex. The hndMenu is one of them.
  Update all radio groups.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . RegroupMenuItem ( hndMenu : HMENU ; GroupIndex : integer ) : Boolean:

    const
        GROUPIDX_DATANAME = 'GroupIndex'

    function GetGroup : PGSList:
        var
            Item , orgList : PGList
            parent : PGTKWidget
        Result := nil
        parent := gtk_widget_get_parent ( {%H-} Pointer ( hndMenu ) )
        if parent = nil then:
            Exit

        Item := gtk_container_get_children ( PGTKContainer ( parent ) )
        orgList := Item
        while Item <> nil do:
            // exclude ourself
            if ( Item ^ . Data <> {%H-} Pointer ( hndMenu ) ) and gtk_is_radio_menu_item ( Item ^ . Data ) and ( GroupIndex = Integer ( {%H-} PtrUInt ( g_object_get_data ( Item ^ . Data , GROUPIDX_DATANAME ) ) ) ) then:
                Result := gtk_radio_menu_item_get_group ( PGtkRadioMenuItem ( Item ^ . Data ) )
                Exit
            Item := Item ^ . Next
        if Assigned ( orgList ) then:
            g_list_free ( orgList )

    var
        RadioGroup : PGSList
        //CurrentGroupIndex: Integer;
    Result := False

    if not gtk_is_radio_menu_item ( {%H-} Pointer ( hndMenu ) ) then:
        DebugLn ( 'WARNING: TGtk2WidgetSet.RegroupMenuItem: handle is not a GTK_RADIO_MENU_ITEM' )
        Exit

    //CurrentGroupIndex := integer({%H-}PtrUInt(g_object_get_data({%H-}Pointer(hndMenu), GROUPIDX_DATANAME)));

    // Update needed ?
    { if GroupIndex = CurrentGroupIndex
  then begin
    Result := True;
    Exit;
  end;}

    // Remove current group
    gtk_radio_menu_item_set_group ( {%H-} PGtkRadioMenuItem ( hndMenu ) , nil )
    g_object_set_data ( {%H-} Pointer ( hndMenu ) , GROUPIDX_DATANAME , nil )

    // Check remove only
    { if GroupIndex = 0
  then begin
    Result := True;
    Exit;
  end;  }

    // Try to find new group
    RadioGroup := GetGroup

    // Set new group
    g_object_set_data ( {%H-} Pointer ( hndMenu ) , GROUPIDX_DATANAME , {%H-} Pointer ( PtrInt ( GroupIndex ) ) )
    if RadioGroup = nil then:
        // We're the only member, get a group
        RadioGroup := gtk_radio_menu_item_group ( {%H-} PGtkRadioMenuItem ( hndMenu ) )
    else:
        gtk_radio_menu_item_set_group ( {%H-} PGtkRadioMenuItem ( hndMenu ) , RadioGroup )
    //radiogroup^.data
    //radiogroup^.next
    // Refetch newgroup list
    RadioGroup := gtk_radio_menu_item_group ( {%H-} PGtkRadioMenuItem ( hndMenu ) )
    // Update checks
    UpdateRadioGroupChecks ( RadioGroup )
    Result := True

{------------------------------------------------------------------------------
  Function: ReleaseCapture
  Params:  none
  Returns: True if succesful

  The ReleaseCapture function releases the mouse capture from a window
  and restores normal mouse input processing.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ReleaseCapture : Boolean:
    SetCapture ( 0 )
    Result := True

function TGtk2WidgetSet . ReleaseDC ( hWnd : HWND ; DC : HDC ) : Integer:
    var
        aDC , pSavedDC : TGtkDeviceContext
        g : TGDIType
        CurGDIObject : PGDIObject
    //DebugLn(['[TGtk2WidgetSet.ReleaseDC] ',DC,'  ',FDeviceContexts.Count]);
    Result := 0

    if ( DC <> 0 ) then:
        if FDeviceContexts . Contains ( {%H-} Pointer ( DC ) ) then:
            aDC := TGtkDeviceContext ( DC )

            // clear references to all GDI objects
            for g := Low ( TGDIType ) to high ( TGDIType ) do:
                {if aDC.GDIObjects[g]<>nil then
          if FindDCWithGDIObject(aDC.GDIObjects[g])=nil then
            RaiseGDBException('');}
                aDC . GDIObjects [ g ] := nil
                // clear the reference, decrease DCCount

            // Release all saved device contexts (the owned GDI objects will be freed)
            pSavedDC := aDC . SavedContext
            if pSavedDC <> nil then:
                ReleaseDC ( 0 , HDC ( pSavedDC ) )
                aDC . SavedContext := nil

            //DebugLn(['TGtk2WidgetSet.ReleaseDC DC=',dbgs(TGtkDeviceContext(aDC)),' ClipRegion=',dbgs(aDC.ClipRegion)]);
            // free all owned GDI objects
            for g := Low ( TGDIType ) to high ( TGDIType ) do:
                CurGDIObject := aDC . OwnedGDIObjects [ g ]
                if CurGDIObject <> nil then:
                    if CurGDIObject ^ . Owner <> aDC then:
                        RaiseGDBException ( '' )
                    DeleteObject ( HGDIOBJ ( {%H-} PtrUInt ( CurGDIObject ) ) )
                    if aDC . OwnedGDIObjects [ g ] <> nil then:
                        RaiseGDBException ( '' )

            //DebugLn(['TGtk2WidgetSet.ReleaseDC DC=',dbghex(PtrInt(DC)),' Font=',dbghex(PtrInt(aDC.CurrentFont))]);

            {FreeGDIColor(aDC.CurrentTextColor);
      FreeGDIColor(aDC.CurrentBackColor);}

            try:
                { On root window, we don't allocate a graphics context and so we do not free}
                if aDC . HasGC then:
                    gdk_gc_unref ( aDC . GC )
                    aDC . GC := nil
            except:
                on E : Exception do:
                    // Nothing, just try to unref it
                    // (it segfaults if the window doesnt exist anymore :-)
                    DebugLn ( 'TGtk2WidgetSet.ReleaseDC: ' , E . Message )

            DisposeDC ( aDC )
            Result := 1

{------------------------------------------------------------------------------
  Function: RemoveProp
  Params: Handle: Handle of the object
          Str: Name of the property to remove
  Returns: The handle of the property (0=failure)

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . RemoveProp ( Handle : HWND ; Str : PChar ) : TLCLHandle:
    g_object_set_data ( {%H-} PGObject ( handle ) , Str , nil )
    Result := 1

{------------------------------------------------------------------------------
  Function: RestoreDC
  Params:  none
  Returns: Nothing


-------------------------------------------------------------------------------}
function TGtk2WidgetSet . RestoreDC ( DC : HDC ; SavedDC : Integer ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
        SavedDevCtx : TGtkDeviceContext
    if not IsValidDC ( DC ) then:
        Exit ( False )
    if SavedDC <= 0 then:
        Exit ( False )
    repeat:
        SavedDevCtx := DevCtx . SavedContext
        Dec ( SavedDC )

        // TODO copy bitmap too
        // clear the GDIObjects in pSavedDC, so they are not freed by DeleteDC
        Result := DevCtx . CopyDataFrom ( SavedDevCtx , True , True , True )
        DevCtx . SavedContext := SavedDevCtx . SavedContext
        SavedDevCtx . SavedContext := nil
        DevCtx . SelectRegion

        // free saved DC
        DeleteDC ( HDC ( SavedDevCtx ) )
    until SavedDC <= 0

{------------------------------------------------------------------------------
  Method:   RoundRect
  Params:   X1, Y1, X2, Y2, RX, RY
  Returns:  If succesfull

  Draws a Rectangle with optional rounded corners. RY is the radial height
  of the corner arcs, RX is the radial width. If either is less than or equal to
  0, the routine simly calls to standard Rectangle.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . RoundRect ( DC : hDC ; X1 , Y1 , X2 , Y2 : Integer ; RX , RY : Integer ) : Boolean:
    Result := inherited RoundRect ( DC , X1 , Y1 , X2 , Y2 , RX , RY )

{------------------------------------------------------------------------------
  Function: SaveDc
  Params:  DC: a DC to save
  Returns: 0 if the functions fails otherwise a positive integer identifing
           the saved DC

  The SaveDC function saves the current state of the specified device
  context (DC) by copying its elements to a context stack.
-------------------------------------------------------------------------------}
function TGtk2WidgetSet . SaveDC ( DC : HDC ) : Integer:
    var
        DevCtx : TGtkDeviceContext absolute DC
        aSavedDC : TGtkDeviceContext
    Result := 0
    if IsValidDC ( DC ) then:
        aSavedDC := NewDC
        aSavedDC . CopyDataFrom ( DevCtx , False , True , False )
        aSavedDC . SavedContext := DevCtx . SavedContext
        DevCtx . SavedContext := aSavedDC
        Result := 1

{------------------------------------------------------------------------------
  Function: ScreenToClient
  Params: Handle:
          P:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ScreenToClient ( Handle : HWND ; var P : TPoint ) : Integer:
    var
        X , Y : Integer
        Widget : PGTKWidget
        Window : PGdkWindow
    if Handle = 0 then:
        X := 0
        Y := 0
    else:
        Widget := GetFixedWidget ( {%H-} pgtkwidget ( Handle ) )
        if Widget = nil then:
            Widget := {%H-} pgtkwidget ( Handle )
        if Widget = nil then:
            X := 0
            Y := 0
        else:
            Window := GetControlWindow ( Widget )
            {$IFDEF DebugGDK}
            BeginGDKErrorTrap
            {$ENDIF}
            if Window <> nil then:
                gdk_window_get_origin ( Window , @ X , @ Y )
                // set pos to client coords. issue #21366
                if GTK_WIDGET_NO_WINDOW ( Widget ) and ( gtk_widget_get_parent ( Widget ) <> nil ) then:
                    P . X := P . X - X - Widget ^ . allocation . x
                    P . Y := P . Y - Y - Widget ^ . allocation . y
                    Result := - 1
                    exit

            else:
                X := 0
                Y := 0
            {$IFDEF DebugGDKTraps}
            EndGDKErrorTrap
            {$ENDIF}

    //DebugLn('[TGtk2WidgetSet.ScreenToClient] ',x,',',y,' P=',P.X,',',P.Y);
    dec ( P . X , X )
    dec ( P . Y , Y )
    Result := - 1

{------------------------------------------------------------------------------
  Function: ScrollWindowEx
  Params:  hWnd:       handle of window to scroll
           dx:         horizontal amount to scroll
           dy:         vertical amount to scroll
           prcScroll:  pointer to scroll rectangle
           prcClip:    pointer to clip rectangle
           hrgnUpdate: handle of update region
           prcUpdate:  pointer to update rectangle
           flags:      scrolling flags

  Returns: True if succesfull;

  The ScrollWindowEx function scrolls the content of the specified window's
  client area
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ScrollWindowEx ( hWnd : HWND ; dx , dy : Integer ; prcScroll , prcClip : PRect ; hrgnUpdate : HRGN ; prcUpdate : PRect ; flags : UINT ) : Boolean:
    var
        Widget : PGtkWidget
        Window : PGdkWindow
        {$ifdef GTK_2_8}
        // area to invalidate
        Region : PGdkRegion ; RClient , RFullSource , RUsableSource , RTarget , RUsableTarget : TRect ; Rect1 : TGdkRectangle ; Rect2 : TRect ; WidgetInfo : PWidgetInfo
        {$ENDIF}
    Result := False
    if ( dy = 0 ) and ( dx = 0 ) then:
        exit
    {$IFDEF DisableGtk2ScrollWindow}
    exit
    {$ENDIF}
    // prcScroll, prcClip are not supported under gdk yet
    if ( hWnd = 0 ) then:
        exit
    // or (prcScroll <> nil) or (prcClip <> nil) then Exit;

    Widget := {%H-} pgtkwidget ( hWnd )
    Widget := GetFixedWidget ( Widget )
    if Widget = nil then:
        exit
    Window := GetControlWindow ( Widget )
    if Window = nil then:
        exit

    Result := true

    {$ifdef GTK_2_8}
    //Widget^.Allocation.Left;
    //Widget^.Allocation.Top;
    RClient . Left := 0 ; RClient . Top := 0 ; RClient . Right := Widget ^ . Allocation . width ; RClient . Bottom := Widget ^ . Allocation . height
    RFullSource := RClient
    {$ifdef VerboseScrollWindowEx}
    DebugLn ( [ 'ScrollWindowEx A RClient=' , dbgs ( RClient ) , ' dy=' , dy , ' scroll=' , dbgs ( prcScroll ^ ) , ' clip=' , dbgs ( prcClip ^ ) ] )
    {$ENDIF}

    // Any part of RFullSource, that is not targeted by the move must later be invalidated
    if PrcScroll <> nil then:
        RFullSource . Left := Max ( RClient . Left , PrcScroll ^ . Left )
        RFullSource . Top := Max ( RClient . Top , PrcScroll ^ . Top )
        RFullSource . Right := Min ( RClient . Right , PrcScroll ^ . Right )
        RFullSource . Bottom := Min ( RClient . Bottom , PrcScroll ^ . Bottom )

    // Target is expected to be completly filled with valid content by move,
    // any part that can not be filled must be invalidated
    RTarget . Left := Max ( RClient . Left , RFullSource . Left + dx )
    RTarget . Top := Max ( RClient . Top , RFullSource . Top + dy )
    RTarget . Right := Min ( RClient . Right , RFullSource . Right + dx )
    RTarget . Bottom := Min ( RClient . Bottom , RFullSource . Bottom + dy )
    if ( PrcClip <> nil ) then:
        RTarget . Left := Max ( RTarget . Left , prcClip ^ . Left )
        RTarget . Top := Max ( RTarget . Top , prcClip ^ . Top )
        RTarget . Right := Min ( RTarget . Right , prcClip ^ . Right )
        RTarget . Bottom := Min ( RTarget . Bottom , prcClip ^ . Bottom )

    // Only Source that will fit into target
    RUsableSource . Left := Max ( RTarget . Left - dx , RFullSource . Left )
    RUsableSource . Top := Max ( RTarget . Top - dy , RFullSource . Top )
    RUsableSource . Right := Min ( RTarget . Right - dx , RFullSource . Right )
    RUsableSource . Bottom := Min ( RTarget . Bottom - dy , RFullSource . Bottom )
    {$ifdef VerboseScrollWindowEx}
    DebugLn ( [ 'ScrollWindowEx B RFullSource=' , dbgs ( RFullSource ) , ' RUsableSource=' , dbgs ( RUsableSource ) ] )
    {$ENDIF}

    // And also, only Source that is valid
    WidgetInfo := GetWidgetInfo ( Widget )
    if WidgetInfo <> nil then:
        {$ifdef VerboseScrollWindowEx}
        DebugLn ( [ 'ScrollWindowEx C ' , dbgs ( WidgetInfo ^ . UpdateRect ) ] )
        {$ENDIF}
        // exclude allready invalidated area
        // "UpdateRect.Bottom > 0" => there is an UpdateRect / Top is valid
        if ( dy < 0 ) and ( WidgetInfo ^ . UpdateRect . Bottom > 0 ) then:
            RUsableSource . Bottom := Min ( RUsableSource . Bottom , WidgetInfo ^ . UpdateRect . Top )
        if ( dy > 0 ) and ( RUsableSource . Top < WidgetInfo ^ . UpdateRect . Bottom ) then:
            RUsableSource . Top := WidgetInfo ^ . UpdateRect . Bottom

        if ( dx < 0 ) and ( WidgetInfo ^ . UpdateRect . Right > 0 ) then:
            RUsableSource . Right := Min ( RUsableSource . Right , WidgetInfo ^ . UpdateRect . Left )
        if ( dx > 0 ) and ( RUsableSource . Left < WidgetInfo ^ . UpdateRect . Right ) then:
            RUsableSource . Left := WidgetInfo ^ . UpdateRect . Right
    {$ifdef VerboseScrollWindowEx}
    DebugLn ( [ 'ScrollWindowEx D RUsableSource=' , dbgs ( RUsableSource ) ] )
    {$ENDIF}

    // TODO: content moved into currently invalidated space, may reduce the inval rect
    // All of RUsableTarget should be validated;
    RUsableTarget . Left := Max ( RTarget . Left , RUsableSource . Left + dx )
    RUsableTarget . Top := Max ( RTarget . Top , RUsableSource . Top + dy )
    RUsableTarget . Right := Min ( RTarget . Right , RUsableSource . Right + dx )
    RUsableTarget . Bottom := Min ( RTarget . Bottom , RUsableSource . Bottom + dy )
    {$ifdef VerboseScrollWindowEx}
    DebugLn ( [ 'ScrollWindowEx D RUsableTarget=' , dbgs ( RUsableTarget ) ] )
    {$ENDIF}

    Rect1 := GdkRectFromRect ( RUsableSource )

    if ( Rect1 . height > 0 ) and ( Rect1 . width > 0 ) then:
        Region := gdk_region_rectangle ( @ Rect1 )
        gdk_window_move_region ( Window , Region , dx , dy )
        gdk_region_destroy ( Region )

        if ( flags and SW_INVALIDATE ) <> 0 then:
            //invalidate
            If RUsableTarget . Left > RFullSource . Left then:
                Rect2 := RFullSource
                Rect2 . Right := RUsableTarget . Left
                {$ifdef VerboseScrollWindowEx}
                DebugLn ( [ 'ScrollWindowEx Invalidate Src Left' , dbgs ( Rect2 ) ] )
                {$ENDIF}
                InvalidateRect ( hWnd , @ Rect2 , false )
                if ( prcUpdate <> nil ) and ( dx > 0 ) then:
                    prcUpdate ^ := Rect2

            If RUsableTarget . Right < RFullSource . Right then:
                Rect2 := RFullSource
                Rect2 . Left := RUsableTarget . Right
                {$ifdef VerboseScrollWindowEx}
                DebugLn ( [ 'ScrollWindowEx Invalidate Src Right' , dbgs ( Rect2 ) ] )
                {$ENDIF}
                InvalidateRect ( hWnd , @ Rect2 , false )
                if ( prcUpdate <> nil ) and ( dx < 0 ) then:
                    prcUpdate ^ := Rect2

            If RUsableTarget . Top > RFullSource . Top then:
                Rect2 := RFullSource
                Rect2 . Bottom := RUsableTarget . Top
                {$ifdef VerboseScrollWindowEx}
                DebugLn ( [ 'ScrollWindowEx Invalidate Src Top' , dbgs ( Rect2 ) ] )
                {$ENDIF}
                InvalidateRect ( hWnd , @ Rect2 , false )
                if ( prcUpdate <> nil ) and ( dy > 0 ) then:
                    prcUpdate ^ := Rect2

            If RUsableTarget . Bottom < RFullSource . Bottom then:
                Rect2 := RFullSource
                Rect2 . Top := RUsableTarget . Bottom
                {$ifdef VerboseScrollWindowEx}
                DebugLn ( [ 'ScrollWindowEx Invalidate Src Bottom' , dbgs ( Rect2 ) ] )
                {$ENDIF}
                InvalidateRect ( hWnd , @ Rect2 , false )
                if ( prcUpdate <> nil ) and ( dy < 0 ) then:
                    prcUpdate ^ := Rect2

            If RUsableTarget . Left > RTarget . Left then:
                Rect2 := RTarget
                Rect2 . Right := RUsableTarget . Left
                {$ifdef VerboseScrollWindowEx}
                DebugLn ( [ 'ScrollWindowEx Invalidate TARGET Left' , dbgs ( Rect2 ) ] )
                {$ENDIF}
                InvalidateRect ( hWnd , @ Rect2 , false )

            If RUsableTarget . Right < RTarget . Right then:
                Rect2 := RTarget
                Rect2 . Left := RUsableTarget . Right
                {$ifdef VerboseScrollWindowEx}
                DebugLn ( [ 'ScrollWindowEx Invalidate TARGET Right' , dbgs ( Rect2 ) ] )
                {$ENDIF}
                InvalidateRect ( hWnd , @ Rect2 , false )

            If RUsableTarget . Top > RTarget . Top then:
                Rect2 := RTarget
                Rect2 . Bottom := RUsableTarget . Top
                {$ifdef VerboseScrollWindowEx}
                DebugLn ( [ 'ScrollWindowEx Invalidate TARGET Top' , dbgs ( Rect2 ) ] )
                {$ENDIF}
                InvalidateRect ( hWnd , @ Rect2 , false )

            If RUsableTarget . Bottom < RTarget . Bottom then:
                Rect2 := RTarget
                Rect2 . Top := RUsableTarget . Bottom
                {$ifdef VerboseScrollWindowEx}
                DebugLn ( [ 'ScrollWindowEx Invalidate TARGET Bottom' , dbgs ( Rect2 ) ] )
                {$ENDIF}
                InvalidateRect ( hWnd , @ Rect2 , false )
    else:
        if ( flags and SW_INVALIDATE ) <> 0 then:
            // invalidate, nothing to scroll
            {$ifdef VerboseScrollWindowEx}
            DebugLn ( [ 'ScrollWindowEx Invalidate all' , dbgs ( RUsableSource ) ] )
            {$ENDIF}
            InvalidateRect ( hWnd , @ RFullSource , false )
            InvalidateRect ( hWnd , @ RTarget , false )
        else:
            Result := False
    {$ELSE}
    gdk_window_scroll ( Window , dx , dy )
    Result := true
    {$ENDIF}

{------------------------------------------------------------------------------
  Function: SelectClipRGN
  Params:  DC, RGN
  Returns: longint

  Sets the DeviceContext's ClipRegion. The Return value
  is the new clip regions type, or ERROR.

  The result can be one of the following constants
      Error
      NullRegion
      SimpleRegion
      ComplexRegion

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SelectClipRGN ( DC : hDC ; RGN : HRGN ) : Longint:
    var
        DevCtx : TGtkDeviceContext absolute DC

        RegObj : PGdkRegion
        DCOrigin : TPoint
        OldClipRegion : PGDIObject
    if not IsValidDC ( DC ) then:
        Exit ( ERROR )

    // clear old clipregion
    if Assigned ( DevCtx . ClipRegion ) then:
        OldClipRegion := DevCtx . ClipRegion
        DevCtx . ClipRegion := nil
        // decrease DCCount
        if OldClipRegion = DevCtx . OwnedGDIObjects [ gdiRegion ] then:
            DeleteObject ( HGDIOBJ ( {%H-} PtrUInt ( OldClipRegion ) ) )

    if RGN = 0 then:
        DevCtx . SelectRegion
        Exit ( NULLREGION )

    if IsValidGDIObject ( RGN ) then:
        DevCtx . ClipRegion := {%H-} PGdiObject ( CreateRegionCopy ( RGN ) )
        DevCtx . OwnedGDIObjects [ gdiRegion ] := DevCtx . ClipRegion
        RegObj := DevCtx . ClipRegion ^ . GDIRegionObject
        DCOrigin := DevCtx . Offset

        gdk_region_offset ( RegObj , DCOrigin . x , DCOrigin . Y )
        DevCtx . SelectRegion

        Exit ( RegionType ( RegObj ) )

    // error handling
    Result := ERROR
    DebugLn ( 'WARNING: [TGtk2WidgetSet.SelectClipRGN] Invalid RGN' )
    {$ifdef TraceGdiCalls}
    DebugLn ( )
    DebugLn ( 'TraceCall for invalid object: ' )
    DumpBackTrace ( PgdiObject ( RGN ) ^ . StackAddrs )
    DebugLn ( )
    {$endif}

{------------------------------------------------------------------------------
  Function: SelectObject
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SelectObject ( DC : HDC ; GDIObj : HGDIOBJ ) : HGDIOBJ:

    var
        DevCtx : TGtkDeviceContext absolute DC
        GDIObject : PGdiObject absolute GDIObj
        ResultObj : PGdiObject absolute Result

    procedure RaiseInvalidGDIType:
        RaiseGDBException ( 'TGtk2WidgetSet.SelectObject Invalid GDIType ' + IntToStr ( ord ( {%H-} PGdiObject ( GDIObj ) ^ . GDIType ) ) )

    {$ifdef DebugLCLComponents}
    procedure DebugInvalidDC:
        DebugLn ( [ 'TGtk2WidgetSet.SelectObject DC=' , dbghex ( DC ) , ' IsValidDC(DC)=' , IsValidDC ( DC ) , ' GDIObj=' , dbghex ( GDIObj ) ] )
        DumpStack
        DebugLn ( [ 'DebugInvalidGDIObject DC:' ] )
        Debugln ( DebugDeviceContexts . GetInfo ( Pointer ( DC ) , true ) )

    procedure DebugInvalidGDIObject:
        DebugLn ( [ 'TGtk2WidgetSet.SelectObject DC=' , dbghex ( DC ) , ' GDIObj=' , dbghex ( GDIObj ) , ' IsValidGDIObject(GDIObj)=' , IsValidGDIObject ( GDIObj ) ] )
        DumpStack
        DebugLn ( [ 'DebugInvalidGDIObject GDIObj:' ] )
        Debugln ( DebugGdiObjects . GetInfo ( Pointer ( GDIObj ) , true ) )
    {$endif}

    Result := 0

    if not IsValidDC ( DC ) then:
        {$ifdef DebugLCLComponents}
        DebugInvalidDC
        {$endif}
        Exit

    if not IsValidGDIObject ( GDIObj ) then:
        {$ifdef DebugLCLComponents}
        DebugInvalidGDIObject
        {$endif}
        Exit
    case GDIObject ^ . GDIType of:
        gdiPen , gdiBitmap:
            ResultObj := DevCtx . SelectObject ( GDIObject )

        gdiBrush:
            ResultObj := DevCtx . GetBrush
            // always create, because a valid GDIObject is needed to restore
            if DevCtx . CurrentBrush = GDIObject then:
                Exit

            DevCtx . CurrentBrush := GDIObject
            DevCtx . SelectedColors := dcscCustom

        gdiFont:
            ResultObj := DevCtx . GetFont
            // always create, because a valid GDIObject is needed to restore
            if ( DevCtx . CurrentFont = GDIObject ) and not DevCtx . HasTransf then:
                Exit

            DevCtx . CurrentFont := GDIObject

            DevCtx . SetTextMetricsValid ( False )
            DevCtx . SelectedColors := dcscCustom

        gdiRegion:
            ResultObj := DevCtx . ClipRegion
            if DevCtx . GC <> nil then:
                SelectClipRGN ( DC , GDIObj )
            else:
                DevCtx . ClipRegion := nil

        else:
            RaiseInvalidGDIType

{------------------------------------------------------------------------------
  Function: SelectPalette
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SelectPalette ( DC : HDC ; Palette : HPALETTE ; ForceBackground : Boolean ) : HPALETTE:
    //TODO: Implement this;
    Result := 0

{------------------------------------------------------------------------------
  Function: SendMessage
  Params: hWnd:
          Msg:
          wParam:
          lParam:
  Returns:

  The SendMessage function sends the specified message to a window or windows.
  The function calls the window procedure for the specified window and does
  not return until the window procedure has processed the message.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SendMessage ( HandleWnd : HWND ; Msg : Cardinal ; wParam : WParam ; lParam : LParam ) : LResult:
    var
        OldMsg : Cardinal

    procedure PreparePaintMessage ( {%H-} TargetObject : TObject ; var AMessage : TLMessage ):
        var
            GtkPaintData : TLMGtkPaintData
            OldGtkPaintMsg : TLMGtkPaint
        (* MG: old trick. Not used anymore, but it might be, that someday there
           will be component, that works better with this, so it is kept.
    { The LCL repaints controls in a top-down hierachy. But the gtk sends
      gtkdraw events bottom-up. So, controls at the bottom are repainted
      many times. To avoid this the queue is checked for LM_PAINT messages
      for the parent control. If there is a parent LM_PAINT, this message
      is ignored.}
    if (Target is TControl) then begin
      ParentControl:=TControl(Target).Parent;
      while ParentControl<>nil do begin
        ParentHandle:=TWinControl(ParentControl).Handle;
        if FindPaintMessage(ParentHandle)<>nil then begin
          {$IFDEF VerboseDsgnPaintMsg}
          if (csDesigning in TComponent(Target).ComponentState) then begin
            DebugLn('TGtk2WidgetSet.SendMessage A ',
              TComponent(Target).Name,':',Target.ClassName,
              ' Parent Message found: ',ParentControl.Name,':',ParentControl.ClassName
              );
          end;
          {$ENDIF}
          if Msg=LM_PAINT then
            ReleaseDC(0,AMessage.WParam);
          //exit;
        end;
        ParentControl:=ParentControl.Parent;
      end;
    end; *)
        {$IFDEF VerboseDsgnPaintMsg}
        if ( csDesigning in TComponent ( TargetObject ) . ComponentState ) then:
            write ( 'TGtk2WidgetSet.SendMessage B ' , TComponent ( TargetObject ) . Name , ':' , TargetObject . ClassName , ' GtkPaint=' , AMessage . Msg = LM_GtkPAINT )
            if AMessage . Msg = LM_GtkPAINT then:
                if AMessage . wParam <> 0 then:
                    with TLMGtkPaintData ( AMessage . wParam ) do:
                        write ( ' GtkPaintData(' , ' Widget=' , DbgS ( Widget ) , '=' , GetWidgetClassName ( Widget ) , ' State=' , State , ' Rect=' , Rect . Left , ',' , Rect . Top , ',' , Rect . Right , ',' , Rect . Bottom , ' RepaintAll=' , RepaintAll , ')' )
                else:
                    write ( ' GtkPaintData=nil' )
            DebugLn ( '' )
        {$ENDIF}

        if AMessage . Msg = LM_GTKPAINT then:
            OldGtkPaintMsg := TLMGtkPaint ( AMessage )
            GtkPaintData := OldGtkPaintMsg . Data
            // convert LM_GTKPAINT to LM_PAINT
            AMessage := TLMessage ( GtkPaintMessageToPaintMessage ( TLMGtkPaint ( AMessage ) , False ) )
            GtkPaintData . Free

    procedure DisposePaintMessage ( {%H-} TargetObject : TObject ; var AMessage : TLMessage ):
        if OldMsg = LM_GTKPAINT then:
            FinalizePaintMessage ( @ AMessage )
        else if ( AMessage . Msg = LM_PAINT ) and ( AMessage . WParam <> 0 ) then:
            // free DC
            ReleaseDC ( 0 , AMessage . WParam )
            AMessage . WParam := 0

    var
        AMessage : TLMessage
        Target : TObject
    OldMsg := Msg

    AMessage . Msg := Msg
    AMessage . WParam := WParam
    AMessage . LParam := LParam
    AMessage . Result := 0

    Target := GetLCLObject ( {%H-} Pointer ( HandleWnd ) )

    if Target <> nil then:
        if ( Msg = LM_PAINT ) or ( Msg = LM_GTKPAINT ) then:
            PreparePaintMessage ( Target , AMessage )
            Result := DoDeliverPaintMessage ( Target , TLMPaint ( AMessage ) )
        else:
            Result := DeliverMessage ( Target , AMessage )
        // deliver it

        if ( Msg = LM_PAINT ) or ( Msg = LM_GTKPAINT ) then:
            DisposePaintMessage ( Target , AMessage )

{------------------------------------------------------------------------------
  function SetActiveWindow(Handle: HWND): HWND;


------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetActiveWindow ( Handle : HWND ) : HWND:
    // ToDo
    Result := GetActiveWindow
    if ( Handle <> 0 ) and GtkWidgetIsA ( {%H-} PGtkWidget ( Handle ) , GTK_TYPE_WINDOW ) then:
        if GTK_WIDGET_VISIBLE ( {%H-} PGtkWidget ( Handle ) ) then:
            gtk_window_present ( {%H-} PGtkWindow ( Handle ) )
    else:
        Result := 0
    // if not active window return error

{------------------------------------------------------------------------------
  Function: SetBkColor        pbd
  Params:  DC:    Device context to change the text background color
           Color: RGB Tuple
  Returns: Old Background color


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetBkColor ( DC : HDC ; Color : TColorRef ) : TColorRef:
    Result := CLR_INVALID
    if IsValidDC ( DC ) then:
        with TGtkDeviceContext ( DC ) do:
            Result := CurrentBackColor . ColorRef
            SetGDIColorRef ( CurrentBackColor , Color )

{------------------------------------------------------------------------------
  Function: SetBkMode
  Params: DC:
          bkMode:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetBkMode ( DC : HDC ; bkMode : Integer ) : Integer:
    var
        DevCtx : TGtkDeviceContext absolute DC
    // Your code here
    Result := DevCtx . BkMode
    DevCtx . BkMode := bkMode

{------------------------------------------------------------------------------
  Function: SetCapture
  Params:  Value: Handle of window to capture
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetCapture ( AHandle : HWND ) : HWND:
    var
        Widget : PGtkWidget
        CaptureWidget : PGtkWidget
        {$IfDef VerboseMouseCapture}
        toplevel : PGtkWidget ; WndGroup : PGtkWindowGroup ; DefWndGroup : PGtkWindowGroup
        {$EndIf}
    Widget := {%H-} PGtkWidget ( AHandle )
    {$IfDef VerboseMouseCapture}
    DebugLn ( 'TGtk2WidgetSet.SetCapture Widget=[' , GetWidgetDebugReport ( Widget ) , '] gtk=[' , GetWidgetDebugReport ( gtk_grab_get_current ) , '] MouseCaptureWidget=[' , GetWidgetDebugReport ( MouseCaptureWidget ) , ']' )
    {$EndIf}

    // return old capture handle
    Result := GetCapture

    if ( Result <> 0 ) then:
        {$IfDef VerboseMouseCapture}
        DebugLn ( 'TGtk2WidgetSet.SetCapture gtk_grab_remove=[' , GetWidgetDebugReport ( gtk_grab_get_current ) , ']' )
        {$EndIf}
        gtk_grab_remove ( gtk_grab_get_current )
    if ( MouseCaptureWidget <> nil ) and ( gtk_grab_get_current = nil ) and ( GTK_WIDGET_HAS_GRAB ( MouseCaptureWidget ) ) then:
        {$IfDef VerboseMouseCapture}
        DebugLn ( 'TGtk2WidgetSet.SetCapture gtk_grab_get_current=nil, but GTK_WIDGET_HAS_GRAB(MouseCaptureWidget)=true => gtk_grab_remove=[' , GetWidgetDebugReport ( MouseCaptureWidget ) , ']' )
        {$EndIf}
        gtk_grab_remove ( MouseCaptureWidget )

    MouseCaptureWidget := nil

    if Widget = nil then:
        exit

    CaptureWidget := GetDefaultMouseCaptureWidget ( Widget )
    if CaptureWidget = nil then:
        {$IfDef VerboseMouseCapture}
        DebugLn ( 'TGtk2WidgetSet.SetCapture GetDefaultMouseCaptureWidget failed for widget=[' , GetWidgetDebugReport ( Widget ) , ']' )
        {$EndIf}
        exit
    {$IfDef VerboseMouseCapture}
    // ubuntu liboverlay intercepts gtk_grab_add for LCLWinapiClient
    // ToDo: find out how to grab LCLWinapiClient with ubuntu liboverlay
    if GtkWidgetIsA ( Widget , GTK_TYPE_SCROLLED_WINDOW ) then:
        debugln ( [ 'TGtk2WidgetSet.SetCapture is api widget ' , ' widget=' , GetWidgetClassName ( Widget ) , ' container.container.focus_child=' , GetWidgetClassName ( PGtkScrolledWindow ( Widget ) ^ . container . container . focus_child ) , ' container.child=' , GetWidgetClassName ( PGtkScrolledWindow ( Widget ) ^ . container . child ) , '' ] )
        //CaptureWidget:=PGtkScrolledWindow(Widget)^.container;
    {$EndIf}

    {$IfDef VerboseMouseCapture}
    DebugLn ( [ 'TGtk2WidgetSet.SetCapture gtk_grab_add=[' , GetWidgetDebugReport ( CaptureWidget ) , '] has_grab=' , gtk_widget_has_grab ( CaptureWidget ) , ' is_sensitive=' , gtk_widget_is_sensitive ( CaptureWidget ) ] )
    toplevel := gtk_widget_get_toplevel ( CaptureWidget )
    if ( toplevel <> nil ) and ( ord ( gdk_window_get_window_type ( toplevel ^ . window ) ) = GDK_WINDOW_OFFSCREEN_lcl ) then:
        debugln ( [ 'WARNING: TGtk2WidgetSet.SetCapture capturewidget is offscreen' ] )
    WndGroup := GetGtkWindowGroup ( CaptureWidget )
    DefWndGroup := GetGtkWindowGroup ( CaptureWidget )
    debugln ( [ 'TGtk2WidgetSet.SetCapture WndGroup=' , dbgs ( WndGroup ) , ' DefWndGroup=' , dbgs ( DefWndGroup ) , ' same=' , WndGroup = DefWndGroup ] )
    // Note: liboverlay: gtk_grab_add sets gtk_widget_has_grab, but gtk_grab_get_current returns nil
    // ToDo: check window group
    {$EndIf}
    MouseCaptureWidget := CaptureWidget
    gtk_grab_add ( CaptureWidget )
    if gtk_grab_get_current = CaptureWidget then:
        {$IfDef VerboseMouseCapture}
        DebugLn ( 'TGtk2WidgetSet.SetCapture gtk_grab_add success: gtk_grab_get_current=[' , GetWidgetDebugReport ( gtk_grab_get_current ) , ']' )
        {$EndIf}
    else:
        {$IfDef VerboseMouseCapture}
        if gtk_widget_has_grab ( CaptureWidget ) then:
            DebugLn ( 'WARNING: TGtk2WidgetSet.SetCapture gtk_grab_add failed (partial success): gtk_grab_get_current=[' , GetWidgetDebugReport ( gtk_grab_get_current ) , '] has_grab=true' )
        else:
            DebugLn ( 'WARNING: TGtk2WidgetSet.SetCapture gtk_grab_add failed (complete): gtk_grab_get_current=[' , GetWidgetDebugReport ( gtk_grab_get_current ) , '] has_grab=false' )
        {$EndIf}

    if MouseCaptureWidget <> nil then:
        SendMessage ( HWnd ( {%H-} PtrUInt ( MouseCaptureWidget ) ) , LM_CAPTURECHANGED , 0 , Result )

{------------------------------------------------------------------------------
  Function: SetCaretPos
  Params:  new position x, y
  Returns: true on success

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetCaretPos ( X , Y : Integer ) : Boolean:
    var
        FocusObject : PGTKObject
    FocusObject := {%H-} PGTKObject ( GetFocus )
    Result := SetCaretPosEx ( {%H-} PtrUInt ( FocusObject ) , X , Y )

{------------------------------------------------------------------------------
  Function: SetCaretPos
  Params:  new position x, y
  Returns: true on success

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetCaretPosEx ( Handle : HWnd ; X , Y : Integer ) : Boolean:
    var
        GtkObject : PGTKObject
    GtkObject := {%H-} PGTKObject ( Handle )
    Result := GtkObject <> nil

    if Result then:
        if gtk_type_is_a ( g_object_type ( GtkObject ) , GTKAPIWidget_GetType ) then:
            GTKAPIWidget_SetCaretPos ( PGTKAPIWidget ( GtkObject ) , X , Y )
        else:
            //    else if // TODO: other widgettypes
            Result := False

{------------------------------------------------------------------------------
  Function: SetCaretRespondToFocus
  Params:  handle : Handle of a TWinControl
           ShowHideOnFocus: true = caret is hidden on focus lost
  Returns: true on success

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetCaretRespondToFocus ( handle : HWND ; ShowHideOnFocus : boolean ) : Boolean:
    if handle <> 0 then:
        if gtk_type_is_a ( g_object_type ( {%H-} PGTKObject ( handle ) ) , GTKAPIWidget_GetType ) then:
            GTKAPIWidget_SetCaretRespondToFocus ( {%H-} PGTKAPIWidget ( handle ) , ShowHideOnFocus )
            Result := true
        else:
            Result := False
    else:
        Result := false

{------------------------------------------------------------------------------
  Function: SetCursor
  Params  : hCursor - cursor handle
  Returns : current cursor
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetCursor ( ACursor : HCURSOR ) : HCURSOR:
    // set global gtk cursor
    Result := FGlobalCursor
    if ACursor = FGlobalCursor then:
        Exit
    if ACursor = Screen . Cursors [ crDefault ] then:
        SetGlobalCursor ( 0 )
    else:
        SetGlobalCursor ( ACursor )
    FGlobalCursor := ACursor

{------------------------------------------------------------------------------
  Function: SetCursorPos
  Params: X:
          Y:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetCursorPos ( X , Y : Integer ) : Boolean:
    {$ifdef GTK_2_8}
    begin:
        gdk_display_warp_pointer ( gdk_display_get_default ( ) , gdk_screen_get_default ( ) , X , Y )
        Result := True
    {$else GTK_2_8}
    {$IFDEF HasX}
    var
        dpy : PDisplay
    begin:
        Result := False
        {$IFDEF DebugGDKTraps}
        BeginGDKErrorTrap
        {$ENDIF}
        try:
            dpy := gdk_display
            XWarpPointer ( dpy , 0 , RootWindow ( dpy , DefaultScreen ( dpy ) ) , 0 , 0 , 0 , 0 , X , Y )
            Result := True
            XFlush ( dpy )
        finally:
            {$IFDEF DebugGDKTraps}
            EndGDKErrorTrap
    {$ENDIF}
    {$ELSE HasX}
    begin:
        Result := False
        DebugLn ( 'TGtk2WidgetSet.SetCursorPos not implemented for this platform' )
    // Can this call TWin32WidgetSet.SetCursorPos?
    {$ENDIF HasX}
    {$endif GTK_2_8}

    {------------------------------------------------------------------------------
  Function: SetFocus
  Params:  hWnd: Handle of new focus window
  Returns: The old focus window

  The SetFocus function sets the keyboard focus to the specified window
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetFocus ( hWnd : HWND ) : HWND:
    {off $DEFINE VerboseFocus}
    var
        Widget , TopLevel , NewFocusWidget : PGtkWidget
        Info : PWidgetInfo
        {$IfDef VerboseFocus}
        AWinControl : TWinControl
        {$EndIf}
        NewTopLevelWidget : PGtkWidget
        NewTopLevelObject : TObject
        NewForm : TCustomForm
    if hwnd = 0 then:
        Result := 0
        exit
    Widget := {%H-} PGtkWidget ( hWnd )
    {$IfDef VerboseFocus}
    DebugLn ( '' )
    DebuglnEnter ( 'TGtk2WidgetSet.SetFocus INIT' )
    DebugLn ( 'A hWnd=' , GetWidgetDebugReport ( Widget ) )
    //DebugLn(getStackTrace(true));
    //if GtkWidgetIsA(Widget,GTK_TYPE_NOTEBOOK) then DumpStack;
    {$EndIf}

    // return the old focus handle
    Result := GetFocus
    NewFocusWidget := nil

    TopLevel := gtk_widget_get_toplevel ( Widget )
    {$IfDef VerboseFocus}
    Debugln ( 'B TopLevel=' , DbgS ( TopLevel ) , ' OldFocus=' , GetWidgetDebugReport ( PGtkWidget ( Result ) ) )
    if not GTK_WIDGET_VISIBLE ( Widget ) then:
        DebugLnExit ( 'TGtk2WidgetSet.SetFocus EXIT: Widget is not visible' )
        raise Exception . Create ( 'TGtk2WidgetSet.SetFocus: Widget is not visible' )
    {$EndIf}

    if Result = hWnd then:
        {$IfDef VerboseFocus}
        DebugLnExit ( 'TGtk2WidgetSet.SetFocus EXIT: focusing same control' )
        {$EndIf}
        exit

    if GtkWidgetIsA ( TopLevel , gtk_window_get_type ) then:
        // TopLevel is a gtkwindow
        {$IfDef VerboseFocus}
        AWinControl := TWinControl ( GetNearestLCLObject ( PGtkWindow ( TopLevel ) ^ . focus_widget ) )
        DbgOut ( 'C TopLevel is a gtkwindow ' )
        DbgOut ( ' focus_widget=' , DbgS ( PGtkWindow ( TopLevel ) ^ . focus_widget ) )
        DebugLn ( ' LCLParent=' , dbgsName ( AWinControl ) )
        {$EndIf}

        NewTopLevelObject := GetNearestLCLObject ( TopLevel )
        if ( NewTopLevelObject is TCustomForm ) then:
            NewForm := TCustomForm ( NewTopLevelObject )
            if Screen . GetCurrentModalFormZIndex > Screen . CustomFormZIndex ( NewForm ) then:
                // there is a modal form above -> focus forbidden
                {$IfDef VerboseFocus}
                DebugLn ( ' there is a modal form above -> focus forbidden' )
                {$EndIf}
                exit

        NewFocusWidget := FindFocusWidget ( Widget )

        {$IfDef VerboseFocus}
        DbgOut ( 'G NewFocusWidget=' , DbgS ( NewFocusWidget ) , ' ' , DbgSName ( GetNearestLCLObject ( NewFocusWidget ) ) )
        DbgOut ( [ ' WidVisible=' , GTK_WIDGET_VISIBLE ( PGtkWidget ( NewFocusWidget ) ) ] )
        DbgOut ( [ ' WidRealized=' , GTK_WIDGET_REALIZED ( PGtkWidget ( NewFocusWidget ) ) ] )
        DbgOut ( [ ' WidMapped=' , GTK_WIDGET_MAPPED ( PGtkWidget ( NewFocusWidget ) ) ] )
        DbgOut ( [ ' WidCanfocus=' , GTK_WIDGET_CAN_FOCUS ( PGtkWidget ( NewFocusWidget ) ) ] )
        DbgOut ( [ ' TopLvlVisible=' , GTK_WIDGET_VISIBLE ( PGtkWidget ( TopLevel ) ) ] )
        DebugLn ( '' )
        {$EndIf}
        if ( NewFocusWidget <> nil ) and GTK_WIDGET_CAN_FOCUS ( NewFocusWidget ) then:
            if ( PGtkWindow ( TopLevel ) ^ . Focus_Widget <> NewFocusWidget ) then:
                {$IfDef VerboseFocus}
                DebugLn ( 'H SETTING NewFocusWidget=' , dbgs ( NewFocusWidget ) , ' ' , DbgSName ( GetNearestLCLObject ( NewFocusWidget ) ) )
                //DebugLn('TGtk2WidgetSet.SetFocus TopLevel[',DebugGtkWidgets.GetInfo(TopLevel,false),'] NewFocusWidget=[',DebugGtkWidgets.GetInfo(NewFocusWidget,false),']');
                DebugLnEnter ( 'Recursive focus INIT' )
                {$EndIf}
                gtk_window_set_focus ( PGtkWindow ( TopLevel ) , NewFocusWidget )
                {$IfDef VerboseFocus}
                DebugLnExit ( 'Recursive focus DONE' )
                DebugLn ( 'I NewTopLevel FocusWidget=' , DbgS ( PGtkWindow ( TopLevel ) ^ . Focus_Widget ) , ' Success=' , dbgs ( PGtkWindow ( TopLevel ) ^ . Focus_Widget = NewFocusWidget ) )
                {$EndIf}
    else:
        NewFocusWidget := Widget

    if ( NewFocusWidget <> nil ) and not gtk_widget_has_focus ( NewFocusWidget ) then:
        // grab the focus to the parent window
        NewTopLevelWidget := gtk_widget_get_toplevel ( NewFocusWidget )
        NewTopLevelObject := GetNearestLCLObject ( NewTopLevelWidget )
        if ( Screen <> nil ) and ( Screen . GetCurrentModalForm <> nil ) and ( NewTopLevelObject <> Screen . GetCurrentModalForm ) then:
            {$IFDEF VerboseFocus}
            DebugLn ( 'There is a modal form -> not grabbing' )
            {$ENDIF}
        else:
            {$IfDef VerboseFocus}
            DebugLn ( 'J Grabbing focus ' , GetWidgetDebugReport ( NewFocusWidget ) )
            {$EndIf}
            if NewTopLevelObject is TCustomForm then:
                Info := GetWidgetInfo ( NewTopLevelWidget )
                if ( Info <> nil ) and not ( wwiActivating in Info ^ . Flags ) then:
                    SetForegroundWindow ( TCustomForm ( NewTopLevelObject ) . Handle )
            gtk_widget_grab_focus ( NewFocusWidget )

    {$IfDef VerboseFocus}
    AWinControl := TWinControl ( GetNearestLCLObject ( NewFocusWidget ) )
    NewFocusWidget := PGtkWidget ( GetFocus )
    DebugLnExit ( 'TGtk2WidgetSet.SetFocus END hWnd=' , DbgS ( hWnd ) , ' NewFocus=' , DbgS ( NewFocusWidget ) , ' NewLCLParent=' , dbgsName ( AWinControl ) )
    {$EndIf}

{------------------------------------------------------------------------------
  Function: SetForegroundWindow
  Params: hWnd:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetForegroundWindow ( hWnd : HWND ) : boolean:
    var
        {$IFDEF VerboseFocus}
        LCLObject : TControl
        {$ENDIF}
        GdkWindow : PGdkWindow
        AForm : TCustomForm
    {$IFDEF VerboseFocus}
    DbgOut ( 'TGtk2WidgetSet.SetForegroundWindow hWnd=' , DbgS ( hWnd ) )
    LCLObject := TControl ( GetLCLObject ( Pointer ( hWnd ) ) )
    if LCLObject <> nil then:
        DebugLn ( ' LCLObject=' , LCLObject . Name , ':' , LCLObject . ClassName )
    else:
        DebugLn ( ' LCLObject=nil' )
    {$ENDIF}
    Result := GtkWidgetIsA ( {%H-} PGtkWidget ( hWnd ) , GTK_TYPE_WINDOW )
    if Result then:
        GdkWindow := GetControlWindow ( {%H-} PgtkWidget ( hwnd ) )
        if GdkWindow <> nil then:
            if not gdk_window_is_visible ( GdkWindow ) then:
                Result := False
                Exit
            AForm := TCustomForm ( GetLCLObject ( {%H-} PgtkWidget ( hwnd ) ) )
            if ( AForm is TCustomForm ) and ( AForm . Parent = nil ) then:
                if Screen . CustomFormZIndex ( AForm ) < Screen . GetCurrentModalFormZIndex then:
                    debugln ( 'TGtk2WidgetSet.SetForegroundWindow Form=' , DbgSName ( AForm ) , ' can not be raised, because ' , DbgSName ( Screen . GetCurrentModalForm ) , ' is modal and above.' )
                    Result := False
                    exit
                Screen . MoveFormToZFront ( AForm )
            {$IFDEF DebugGDKTraps}
            BeginGDKErrorTrap
            {$ENDIF}
            gdk_window_show ( GdkWindow )
            gdk_window_raise ( GdkWindow )
            gdk_window_focus ( GdkWindow , gtk_get_current_event_time )
            {$IFDEF DebugGDKTraps}
            EndGDKErrorTrap
            {$ENDIF}
            // this currently will bring the window to the current desktop and focus it
            gtk_window_present ( {%H-} PGtkWindow ( hWnd ) )

function TGtk2WidgetSet . SetMapMode ( DC : HDC ; fnMapMode : Integer ) : Integer:
    var
        DevCtx : TGtkDeviceContext absolute DC
    Result := Integer ( False )
    if not IsValidDC ( DC ) then:
        Exit ( 0 )
    DevCtx . MapMode := fnMapMode
    Result := Integer ( True )

function TGtk2WidgetSet . SetParent ( hWndChild : HWND ; hWndParent : HWND ) : HWND:
    var
        Fixed : PGtkWidget
        LCLObject : TObject
    Result := GetParent ( hWndChild )

    if Result = hWndParent then:
        Exit

    // for window we need to move it content to HBox
    if GTK_IS_WINDOW ( {%H-} PGtkWidget ( hWndChild ) ) then:
        LCLObject := GetLCLObject ( {%H-} PGtkWidget ( hWndChild ) )
        if LCLObject <> nil then:
            Controls . RecreateWnd ( TWinControl ( LCLObject ) )
        Exit

    if Result <> 0 then:
        // unparent first
        gtk_widget_ref ( {%H-} PGtkWidget ( hWndChild ) )
        if GTK_IS_CONTAINER ( {%H-} Pointer ( Result ) ) then:
            gtk_container_remove ( {%H-} PGtkContainer ( Result ) , {%H-} PGtkWidget ( hWndChild ) )
        else:
            gtk_widget_unparent ( {%H-} PGtkWidget ( hWndChild ) )

    Fixed := GetFixedWidget ( {%H-} PGtkWidget ( hWndParent ) )
    if Fixed <> nil then:
        FixedPutControl ( Fixed , {%H-} PGtkWidget ( hWndChild ) , {%H-} PGtkWidget ( hWndChild ) ^ . allocation . x , {%H-} PGtkWidget ( hWndChild ) ^ . allocation . y )
        RegroupAccelerator ( {%H-} PGtkWidget ( hWndChild ) )
    else:
        gtk_widget_set_parent ( {%H-} PGtkWidget ( hWndChild ) , {%H-} PGtkWidget ( hWndParent ) )

    if Result <> 0 then:
        gtk_widget_unref ( {%H-} PGtkWidget ( hWndChild ) )

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.SetProp(Handle: hwnd; Str : PChar;
                              Data : Pointer) : Boolean;
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetProp ( Handle : hwnd ; Str : PChar ; Data : Pointer ) : Boolean:
    g_object_set_data ( {%H-} pGObject ( handle ) , Str , data )
    Result := true

{------------------------------------------------------------------------------
  Method: SetRectRgn
  Params:  aRGN: HRGN; X1, Y1, X2, Y2 : Integer
  Returns: True if the function succeeds

  Converts a region into a rectangular region with the specified coordinates.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetRectRgn ( aRGN : HRGN ; X1 , Y1 , X2 , Y2 : Integer ) : Boolean:

    procedure Swap ( var A , B : Integer ):
        var
            Tmp : Integer
        Tmp := A
        A := B
        B := Tmp

    var
        AGdiObject : PGdiObject absolute aRGN
    Result := IsValidGDIObject ( aRGN )
    if Result then:
        if ( X1 > X2 ) then:
            swap ( X1 , X2 )
        if ( Y1 > Y2 ) then:
            swap ( Y1 , Y2 )
        AGdiObject ^ . GDIRegionObject := CreateRectGDKRegion ( Rect ( X1 , Y1 , X2 , Y2 ) )
        Result := True

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.SetROPMode(Handle: hwnd; Str : PChar;
                              Data : Pointer) : Boolean;
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetROP2 ( DC : HDC ; Mode : Integer ) : Integer:
    var
        DevCtx : TGtkDeviceContext absolute DC
    if not IsValidDC ( DC ) then:
        Exit ( 0 )

    Result := DevCtx . ROP2
    DevCtx . ROP2 := Mode

{------------------------------------------------------------------------------
  Function: SetScrollInfo
  Params:  none
  Returns: The new position value

  nPage >= 0
  nPage <= nMax-nMin+1
  nPos >= nMin
  nPos <= nMax - Max(nPage-1,0)
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetScrollInfo ( Handle : HWND ; SBStyle : Integer ; ScrollInfo : TScrollInfo ; bRedraw : Boolean ) : Integer:
    var
        HasChanged : boolean

    procedure SetRangeUpdatePolicy ( Range : PGtkRange ):
        var
            UpdPolicy : TGTKUpdateType
        case ScrollInfo . nTrackPos of:
            SB_POLICY_DISCONTINUOUS:
                UpdPolicy := GTK_UPDATE_DISCONTINUOUS
            SB_POLICY_DELAYED:
                UpdPolicy := GTK_UPDATE_DELAYED
            else:
                UpdPolicy := GTK_UPDATE_CONTINUOUS
        if gtk_range_get_update_policy ( Range ) = UpdPolicy then:
            exit
        gtk_range_set_update_policy ( Range , UpdPolicy )
        HasChanged := true

    procedure SetScrolledWindowUpdatePolicy ( ScrolledWindow : PGTKScrolledWindow ):
        var
            Range : PGtkRange
        case SBStyle of:
            SB_VERT:
                Range := PGtkRange ( ScrolledWindow ^ . vscrollbar )
            SB_HORZ:
                Range := PGtkRange ( ScrolledWindow ^ . hscrollbar )
            else:
                exit
        SetRangeUpdatePolicy ( Range )

    procedure SetLayoutSize ( layout : PGtkLayout ; width : guint ; height : guint ):
        var
            OldWidth : guint
            OldHeight : guint
        gtk_layout_get_size ( layout , @ OldWidth , @ OldHeight )
        if ( OldWidth = width ) and ( OldHeight = height ) then:
            exit
        HasChanged := true
        gtk_layout_set_size ( layout , width , height )

    procedure SetGDouble ( var v : gdouble ; NewValue : gdouble ):
        if v = NewValue then:
            exit
        v := NewValue
        HasChanged := true

    const
        POLICY : array [ BOOLEAN ] of TGTKPolicyType = ( GTK_POLICY_NEVER , GTK_POLICY_ALWAYS )
    var
        Layout : PgtkLayout
        Scroll : PGTKWidget
        IsScrollWindow : Boolean
        IsScrollbarVis : boolean
        Adjustment : PGtkAdjustment
    Result := 0
    if ( Handle = 0 ) then:
        exit
    HasChanged := false

    {DebugLn(['TGtk2WidgetSet.SetScrollInfo A Widget=',GetWidgetDebugReport(PGtkWidget(Handle)),' SBStyle=',SBStyle,
    ' ScrollInfo=[',
      'cbSize=',ScrollInfo.cbSize,
      ',fMask=',ScrollInfo.fMask,
      ',nMin=',ScrollInfo.nMin,
      ',nMax=',ScrollInfo.nMax,
      ',nPage=',ScrollInfo.nPage,
      ',nPos=',ScrollInfo.nPos,
      ',nTrackPos=',ScrollInfo.nTrackPos,
      ']']);}

    Scroll := g_object_get_data ( {%H-} PGObject ( Handle ) , odnScrollArea )
    if GtkWidgetIsA ( Scroll , gtk_scrolled_window_get_type ) then:
        IsScrollWindow := True
    else:
        Scroll := {%H-} PGTKWidget ( Handle )
        IsScrollWindow := GtkWidgetIsA ( Scroll , gtk_scrolled_window_get_type )

    if IsScrollWindow then:
        Layout := GetFixedWidget ( {%H-} PGTKObject ( Handle ) )
        if not GtkWidgetIsA ( PGtkWidget ( Layout ) , gtk_layout_get_type ) then:
            Layout := nil
    else:
        Layout := nil

    // scrollbar update policy
    if ( Scrollinfo . fmask and SIF_UPDATEPOLICY <> 0 ) then:
        if IsScrollWindow then:
            SetScrolledWindowUpdatePolicy ( PGTKScrolledWindow ( Scroll ) )
        else if GtkWidgetIsA ( PgtkWidget ( Scroll ) , gtk_clist_get_type ) then:
            SetScrolledWindowUpdatePolicy ( PGTKScrolledWindow ( @ PgtkCList ( Scroll ) ^ . container ) )
        else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_hscrollbar_get_type ) then:
            SetRangeUpdatePolicy ( PgtkRange ( Scroll ) )
        else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_vscrollbar_get_type ) then:
            SetRangeUpdatePolicy ( PgtkRange ( Scroll ) )
        else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_range_get_type ) then:
            SetRangeUpdatePolicy ( PGTKRange ( Scroll ) )

    Adjustment := nil
    case SBStyle of:
        SB_HORZ:
            if IsScrollWindow then:
                Adjustment := gtk_scrolled_window_get_hadjustment ( PGTKScrolledWindow ( Scroll ) )
                if Layout <> nil then:
                    if ( ScrollInfo . fMask and SIF_RANGE ) <> 0 then:
                        SetLayoutSize ( Layout , ScrollInfo . nMax - ScrollInfo . nMin , Layout ^ . height )
                    Result := round ( Layout ^ . hadjustment ^ . value )
            // obsolete stuff
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_hscrollbar_get_type ) then:
                // this one shouldn't be possible, scrollbar messages are sent to the CTL
                DebugLN ( '!!! direct SB_HORZ set call to scrollbar' )
                Adjustment := PgtkhScrollBar ( Scroll ) ^ . Scrollbar . Range . Adjustment
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_clist_get_type ) then:
                //clist
                //TODO: check if this is needed for listviews
                DebugLn ( '[SetScrollInfo] Possible obsolete set use of CList (Listview ?)' )
                Adjustment := gtk_clist_get_hadjustment ( PgtkCList ( Scroll ) )

        SB_VERT:
            if IsScrollWindow then:
                Adjustment := gtk_scrolled_window_get_vadjustment ( PGTKScrolledWindow ( Scroll ) )
                if Layout <> nil then:
                    if ( ScrollInfo . fMask and SIF_RANGE ) <> 0 then:
                        SetLayoutSize ( Layout , Layout ^ . Width , ScrollInfo . nMax - ScrollInfo . nMin )
                    Result := round ( Layout ^ . vadjustment ^ . value )
            // obsolete stuff
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_vscrollbar_get_type ) then:
                // this one shouldn't be possible, scrollbar messages are sent to the CTL
                DebugLN ( '!!! direct SB_VERT call to scrollbar' )
                Adjustment := PgtkvScrollBar ( Scroll ) ^ . Scrollbar . Range . Adjustment
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_clist_get_type ) then:
                //TODO: check is this is needed for listviews
                DebugLn ( '[SetScrollInfo] Possible obsolete set use of CList (Listview ?)' )
                Adjustment := gtk_clist_get_vadjustment ( PgtkCList ( Scroll ) )

        SB_CTL:
            if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_vscrollbar_get_type ) then:
                Adjustment := PgtkvScrollBar ( Scroll ) ^ . Scrollbar . Range . Adjustment
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_hscrollbar_get_type ) then:
                Adjustment := PgtkhScrollBar ( Scroll ) ^ . Scrollbar . Range . Adjustment
            else if GtkWidgetIsA ( PGtkWidget ( Scroll ) , gtk_range_get_type ) then:
                Adjustment := gtk_range_get_adjustment ( PGTKRange ( Scroll ) )
        SB_BOTH:
            DebugLn ( '[SetScrollInfo] Got SB_BOTH ???' )

    if Adjustment = nil then:
        exit

    if ( ScrollInfo . fMask and SIF_RANGE ) <> 0 then:
        SetGDouble ( Adjustment ^ . lower , ScrollInfo . nMin )
        SetGDouble ( Adjustment ^ . upper , ScrollInfo . nMax )
    if ( ScrollInfo . fMask and SIF_PAGE ) <> 0 then:
        // 0 <= nPage <= nMax-nMin+1
        SetGDouble ( Adjustment ^ . page_size , ScrollInfo . nPage )
        SetGDouble ( Adjustment ^ . page_size , Min ( Max ( Adjustment ^ . page_size , 0 ) , Adjustment ^ . upper - Adjustment ^ . lower + 1 ) )
        SetGDouble ( Adjustment ^ . page_increment , ( Adjustment ^ . page_size / 6 ) + 1 )
    if ( ScrollInfo . fMask and SIF_POS ) <> 0 then:
        // nMin <= nPos <= nMax - Max(nPage-1,0)
        SetGDouble ( Adjustment ^ . value , ScrollInfo . nPos )
        SetGDouble ( Adjustment ^ . value , Max ( Adjustment ^ . value , Adjustment ^ . lower ) )
        SetGDouble ( Adjustment ^ . value , Min ( Adjustment ^ . value , Adjustment ^ . upper - Max ( Adjustment ^ . page_size - 1 , 0 ) ) )

    // check if scrollbar should be hidden
    IsScrollbarVis := true
    if ( ( ScrollInfo . fMask and ( SIF_RANGE or SIF_PAGE ) ) <> 0 ) and ( ( SBStyle = SB_HORZ ) or ( SBStyle = SB_VERT ) ) then:
        if ( Adjustment ^ . lower >= ( Adjustment ^ . upper - Max ( adjustment ^ . page_size - 1 , 0 ) ) ) then:
            if ( ScrollInfo . fMask and SIF_DISABLENOSCROLL ) = 0 then:
                IsScrollbarVis := false
            else:
            // scrollbar should look disabled (no thumbbar and grayed appearance)
            // maybe not possible in gtk

    Result := Round ( Adjustment ^ . value )

    if not HasChanged then:
        exit

    {DebugLn('');
  DebugLn('[TGtk2WidgetSet.SetScrollInfo] Result=',Result,
  ' Lower=',RoundToInt(Lower),
  ' Upper=',RoundToInt(Upper),
  ' Page_Size=',RoundToInt(Page_Size),
  ' Page_Increment=',RoundToInt(Page_Increment),
  ' bRedraw=',bRedraw,
  ' Handle=',DbgS(Handle));}

    // do we have to set this always ?
    // ??? what is this for code ????
    // why not change adjustment if we don't do a redraw ???
    if bRedraw then:
        // immediate draw

        if IsScrollWindow then:
            case SBStyle of:
                SB_HORZ:
                    g_object_set ( PGTKObject ( Scroll ) , 'hscrollbar_policy' , [ POLICY [ IsScrollbarVis ] , nil ] )
                SB_VERT:
                    g_object_set ( PGTKObject ( Scroll ) , 'vscrollbar_policy' , [ POLICY [ IsScrollbarVis ] , nil ] )
        else:
            gtk_widget_queue_draw ( PGTKWidget ( Scroll ) )

        (*
    DebugLn('TGtk2WidgetSet.SetScrollInfo:' +
     ' lower=%d/%d upper=%d/%d value=%d/%d' +
     ' step_increment=%d/1 page_increment=%d/%d page_size=%d/%d', [
     Round(lower),nMin, Round(upper),nMax, Round(value),nPos,
     Round(step_increment), Round(page_increment),nPage, Round(page_size),nPage]
    );
*)
        gtk_adjustment_changed ( Adjustment )

{------------------------------------------------------------------------------
  Function: SetSysColors
  Params:  cElements: the number of elements
           lpaElements: array with element numbers
           lpaRgbValues: array with colors
  Returns: 0 if unsuccesful

  The SetSysColors function sets the colors for one or more display elements.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetSysColors ( cElements : Integer ; const lpaElements ; const lpaRgbValues ) : Boolean:
    var
        n : Integer
        Element : LongInt
    Result := False
    if cElements > MAX_SYS_COLORS then:
        Exit

    for n := 0 to cElements - 1 do:
        Element := PInteger ( @ lpaElements ) [ n ]
        if ( Element > MAX_SYS_COLORS ) or ( Element < 0 ) then:
            Exit
        SysColorMap [ Element ] := PDword ( @ lpaRgbValues ) [ n ]
        //DebugLn(Format('Trace:[TGtk2WidgetSet.SetSysColor] Index %d (%8x) --> %8x', [PLongArray(lpaElements)^[n], SysColorMap[PLongArray(lpaElements)^[n]], PLongArray(lpaRgbValues)^[n]]));

    Graphics . UpdateHandleObjects ( True )

    FreeSystemBrushes
    InitSystemBrushes

    for n := 0 to Screen . CustomFormCount - 1 do:
        if Screen . CustomForms [ n ] . HandleAllocated then:
            Screen . CustomForms [ n ] . Invalidate

    //TODO send WM_SYSCOLORCHANGE
    Result := True

{------------------------------------------------------------------------------
  Function: SetTextCharacterExtra
  Params: _hdc:
          nCharExtra:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetTextCharacterExtra ( DC : hdc ; nCharExtra : Integer ) : Integer:
    // Your code here
    Result := 0

{------------------------------------------------------------------------------
  Function: SetTextColor
  Params:  hdc: Identifies the device context.
           Color: Specifies the color of the text.
  Returns: The previous color if succesful, CLR_INVALID otherwise

  The SetTextColor function sets the text color for the specified device
  context to the specified color.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetTextColor ( DC : HDC ; Color : TColorRef ) : TColorRef:
    Result := CLR_INVALID
    if IsValidDC ( DC ) then:
        with TGtkDeviceContext ( DC ) do:
            Result := CurrentTextColor . ColorRef
            SetGDIColorRef ( CurrentTextColor , Color )
            if Result <> Color then:
                SelectedColors := dcscCustom
            // force SelectGDKTextProps to ensure text color

function TGtk2WidgetSet . SetViewPortExtEx ( DC : HDC ; XExtent , YExtent : Integer ; OldSize : PSize ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
    Result := False
    if not IsValidDC ( DC ) then:
        Exit
    if OldSize <> nil then:
        OldSize ^ . cx := DevCtx . ViewPortExt . x
        OldSize ^ . cy := DevCtx . ViewPortExt . y
    if ( XExtent <> DevCtx . ViewPortExt . x ) or ( YExtent <> DevCtx . ViewPortExt . y ) then:
        case DevCtx . MapMode of:
            MM_ANISOTROPIC , MM_ISOTROPIC:
                DevCtx . ViewPortExt := Point ( XExtent , YExtent )
                Result := True

function TGtk2WidgetSet . SetViewPortOrgEx ( DC : HDC ; NewX , NewY : Integer ; OldPoint : PPoint ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
    Result := False
    if not IsValidDC ( DC ) then:
        Exit
    if OldPoint <> nil then:
        OldPoint ^ . x := DevCtx . ViewPortOrg . x
        OldPoint ^ . y := DevCtx . ViewPortOrg . y
    if ( NewX <> DevCtx . ViewPortOrg . x ) or ( NewY <> DevCtx . ViewPortOrg . y ) then:
        DevCtx . ViewPortOrg := Point ( NewX , NewY )
        Result := True

function TGtk2WidgetSet . SetWindowExtEx ( DC : HDC ; XExtent , YExtent : Integer ; OldSize : PSize ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
    Result := False
    if not IsValidDC ( DC ) then:
        Exit
    if OldSize <> nil then:
        OldSize ^ . cx := DevCtx . WindowExt . x
        OldSize ^ . cy := DevCtx . WindowExt . y
    if ( XExtent <> DevCtx . WindowExt . x ) or ( YExtent <> DevCtx . WindowExt . y ) then:
        case DevCtx . MapMode of:
            MM_ANISOTROPIC , MM_ISOTROPIC:
                DevCtx . WindowExt := Point ( XExtent , YExtent )
                Result := True
    Result := True

{------------------------------------------------------------------------------
  Function: TextOut
  Params: DC:
          X:
          Y:
          Str:
          Count:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetWindowLong ( Handle : HWND ; Idx : Integer ; NewLong : PtrInt ) : PtrInt:
    var
        Data : Pointer
        WidgetInfo : PWidgetInfo
    //TODO: Finish this;
    Result := 0
    Data := {%H-} Pointer ( NewLong )

    case idx of:
        GWL_WNDPROC:
            WidgetInfo := GetWidgetInfo ( {%H-} Pointer ( Handle ) )
            if WidgetInfo <> nil then:
                WidgetInfo ^ . WndProc := NewLong
        GWL_HINSTANCE:
            g_object_set_data ( {%H-} pgobject ( Handle ) , 'HINSTANCE' , Data )
        GWL_HWNDPARENT:
            g_object_set_data ( {%H-} pgobject ( Handle ) , 'HWNDPARENT' , Data )
        GWL_STYLE:
            WidgetInfo := GetWidgetInfo ( {%H-} Pointer ( Handle ) )
            if WidgetInfo <> nil then:
                WidgetInfo ^ . Style := NewLong
        GWL_EXSTYLE:
            WidgetInfo := GetWidgetInfo ( {%H-} Pointer ( Handle ) )
            if WidgetInfo <> nil then:
                WidgetInfo ^ . ExStyle := NewLong
        GWL_USERDATA:
            g_object_set_data ( {%H-} pgobject ( Handle ) , 'Userdata' , Data )
        GWL_ID:
            g_object_set_data ( {%H-} pgobject ( Handle ) , 'ID' , Data )
    //case

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.SetWindowOrgEx(DC : HDC; NewX, NewY : Integer;
    OldPoint: PPoint) : Boolean;

  Sets the DC offset for the specified device context.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetWindowOrgEx ( dc : hdc ; NewX , NewY : Integer ; OldPoint : PPoint ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
    if Assigned ( OldPoint ) then:
        GetWindowOrgEx ( DC , OldPoint )

    if not IsValidDC ( DC ) then:
        exit ( False )

    DevCtx . WindowOrg := Point ( NewX , NewY )
    Result := True

{------------------------------------------------------------------------------
  function TGtk2WidgetSet.SetWindowPos(hWnd: HWND; hWndInsertAfter: HWND;
    X, Y, cx, cy: Integer; uFlags: UINT): Boolean;

  hWnd: Widget to move
  hWndInsertAfter:
    HWND_BOTTOM to move bottommost
    HWND_TOP to move topmost
    the Widget, that should lie just on top of hWnd
  uFlags:
    SWP_NOMOVE: ignore X, Y
    SWP_NOSIZE: ignore cx, cy
    SWP_NOZORDER: ignore hWndInsertAfter
    SWP_NOREDRAW: skip instant redraw
    SWP_NOACTIVATE: skip switching focus

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetWindowPos ( hWnd : HWND ; hWndInsertAfter : HWND ; X , Y , cx , cy : Integer ; uFlags : UINT ) : Boolean:

    procedure SetZOrderOnFixedWidget ( Widget , FixedWidget : PGtkWidget ):
        var
            OldListItem : PGList
            AfterWidget : PGtkWidget
            AfterListItem : PGList
        OldListItem := FindFixedChildListItem ( PGtkFixed ( FixedWidget ) , Widget )
        if OldListItem = nil then:
            DebugLn ( 'TGtk2WidgetSet.SetWindowPos.SetZOrderOnFixedWidget WARNING: Widget not on parents fixed widget' )
            exit
        AfterWidget := nil
        AfterListItem := nil
        if hWndInsertAfter = HWND_BOTTOM then:
            //debugln('HWND_BOTTOM');
            // HWND_BOTTOM
        else if hWndInsertAfter = HWND_TOP then:
            //debugln('HWND_TOP');
            // HWND_TOP
            AfterListItem := FindFixedLastChildListItem ( PGtkFixed ( FixedWidget ) )
        else if hWndInsertAfter = 0 then:
            DebugLn ( 'TGtk2WidgetSet.SetWindowPos.SetZOrderOnFixedWidget WARNING: hWndInsertAfter=0' )
            exit
        else:
            // hWndInsertAfter
            AfterWidget := {%H-} PGtkWidget ( hWndInsertAfter )
            AfterListItem := FindFixedChildListItem ( PGtkFixed ( FixedWidget ) , AfterWidget )
            //debugln('AfterWidget=',GetWidgetDebugReport(AfterWidget));
        if ( AfterListItem = nil ) and ( AfterWidget <> nil ) then:
            DebugLn ( 'TGtk2WidgetSet.SetWindowPos.SetZOrderOnFixedWidget WARNING: AfterWidget not on parents fixed widget' )
            exit
        if ( OldListItem = AfterListItem ) or ( OldListItem ^ . next = AfterListItem ) then:
            {$IFDEF EnableGtkZReordering}
            DebugLn ( 'TGtk2WidgetSet.SetWindowPos.SetZOrderOnFixedWidget Hint: Already there' )
            {$ENDIF}
            exit
        //DebugLn('TGtk2WidgetSet.SetWindowPos Moving GList entry');

        // reorder
        {$IFDEF EnableGtkZReordering}
        // MG: This trick does not work properly
        debugln ( 'SetZOrderOnFixedWidget FixedWidget=[' + GetWidgetDebugReport ( FixedWidget ) + ']' , ' Widget=[' + GetWidgetDebugReport ( Widget ) + ']' , ' AfterWidget=[' + GetWidgetDebugReport ( AfterWidget ) + ']' )
        MoveGListLinkBehind ( PGtkFixed ( FixedWidget ) ^ . children , OldListItem , AfterListItem )
        if GTK_WIDGET_VISIBLE ( FixedWidget ) and GTK_WIDGET_VISIBLE ( Widget ) and GTK_WIDGET_MAPPED ( Widget ) then:
            DebugLn ( 'TGtk2WidgetSet.SetWindowPos.SetZOrderOnFixedWidget resize ..' )
            gtk_widget_queue_resize ( FixedWidget )
            AfterListItem := PGtkFixed ( FixedWidget ) ^ . children
            while AfterListItem <> nil do:
                AfterWidget := GetFixedChildListWidget ( AfterListItem )
                DebugLn ( 'TGtk2WidgetSet.SetWindowPos.SetZOrderOnFixedWidget A ' , GetWidgetDebugReport ( AfterWidget ) )
                AfterListItem := AfterListItem ^ . next
        {$ENDIF}

    procedure SetZOrderOnLayoutWidget ( {%H-} Widget , {%H-} LayoutWidget : PGtkWidget ):
        //DebugLn('TGtk2WidgetSet.SetWindowPos.SetZOrderOnLayoutWidget Not implemented: ZOrdering .. on ',GetWidgetDebugReport(LayoutWidget));

    var
        Widget : PGTKWidget
        FixedWidget : PGtkWidget
        Allocation : TGTKAllocation
    Result := false
    Widget := {%H-} PGtkWidget ( hWnd )
    {DebugLn('[TGtk2WidgetSet.SetWindowPos] ',GetWidgetDebugReport(Widget),
    ' Top=',hWndInsertAfter=HWND_TOP,
    ' SWP_NOZORDER=',(SWP_NOZORDER and uFlags)<>0,
    ' SWP_NOSIZE=',(SWP_NOSIZE and uFlags)<>0,
    ' SWP_NOMOVE=',(SWP_NOMOVE and uFlags)<>0,
    '');}
    if GtkWidgetIsA ( Widget , GTK_TYPE_WINDOW ) then:
        Result := True
        exit
        { case hWndInsertAfter of
        HWND_BOTTOM: ;  //gdk_window_lower(Widget^.Window);
        HWND_TOP:    gtk_window_set_position(PGtkWindow(hWnd),GTK_WIN_POS_CENTER);
                    //gdk_window_raise(Widget^.Window);
      end;
    }

    if ( SWP_NOMOVE and uFlags = 0 ) and ( SWP_NOSIZE and uFlags = 0 ) then:
        // optimize if pos & size needed, so we allocate in one shot.
        Allocation . X := X
        Allocation . Y := Y
        Allocation . Width := cx
        Allocation . Height := cy
        gtk_widget_size_allocate ( Widget , @ Allocation )
    else:
        if ( SWP_NOMOVE and uFlags = 0 ) then:
            Allocation . X := X
            Allocation . Y := Y
            Allocation . Width := Widget ^ . Allocation . Width
            Allocation . Height := Widget ^ . Allocation . Height
            gtk_widget_size_allocate ( Widget , @ Allocation )

        if ( SWP_NOSIZE and uFlags = 0 ) then:
            Allocation . X := Widget ^ . Allocation . x
            Allocation . Y := Widget ^ . Allocation . y
            Allocation . Width := cx
            Allocation . Height := cy
            gtk_widget_size_allocate ( Widget , @ Allocation )

    if ( SWP_NOZORDER and uFlags ) = 0 then:
        FixedWidget := Widget ^ . Parent
        if FixedWidget = nil then:
            exit

        //DebugLn('TGtk2WidgetSet.SetWindowPos ZOrdering .. on ',GetWidgetDebugReport(FixedWidget));
        if GtkWidgetIsA ( FixedWidget , GTK_Fixed_Get_Type ) then:
            // parent's client area is a gtk_fixed widget
            SetZOrderOnFixedWidget ( Widget , FixedWidget )
        else if GtkWidgetIsA ( FixedWidget , GTK_Layout_Get_Type ) then:
            // parent's client area is a gtk_layout widget
            SetZOrderOnLayoutWidget ( Widget , FixedWidget )
        else:
            //DebugLn('TGtk2WidgetSet.SetWindowPos Not implemented: ZOrdering .. on ',GetWidgetDebugReport(FixedWidget));
            exit
    Result := true

{------------------------------------------------------------------------------
  Function SetWindowRgn
  Params: hWnd: HWND;  hRgn: HRGN; bRedraw: Boolean
  Returns: 0 - fails, in other case success
------------------------------------------------------------------------------}
function TGtk2WidgetSet . SetWindowRgn ( hWnd : HWND ; hRgn : HRGN ; bRedraw : Boolean ) : longint:
    var
        Widget : PGtkWidget
        Window : PGdkWindow
        ShapeRegion : PGdkRegion
        LCLObject : TObject
    if ( hRgn <> 0 ) and not IsValidGDIObject ( hRgn ) then:
        Exit ( 0 )
    // For normal widgets we should use GetFixedWidget,
    // but for TForm we should apply the region in the raw hWnd
    LCLObject := GetLCLObject ( {%H-} PGtkWidget ( hWnd ) )
    if LCLObject is TCustomForm then:
        Widget := {%H-} PGtkWidget ( hWnd )
    else:
        Widget := GetFixedWidget ( {%H-} PGtkWidget ( hWnd ) )
        if Widget = nil then:
            Widget := {%H-} PGtkWidget ( hWnd )
    if Widget = nil then:
        Exit ( 0 )
    if GtkWidgetIsA ( gtk_widget_get_toplevel ( Widget ) , gtk_window_get_type ) and not gtk_widget_realized ( Widget ) then:
        gtk_widget_realize ( Widget )
    // associate with window
    Window := GetControlWindow ( Widget )
    if Window = nil then:
        Exit ( 0 )
    if hRgn = 0 then:
        ShapeRegion := nil
    else:
        ShapeRegion := {%H-} PGDIObject ( hRgn ) ^ . GDIRegionObject
    gdk_window_shape_combine_region ( Window , ShapeRegion , 0 , 0 )
    if bRedraw then:
        gdk_window_invalidate_region ( Window , ShapeRegion , True )
    if hRgn <> 0 then:
        DeleteObject ( hRgn )
    Result := 1

{------------------------------------------------------------------------------
  Function: ShowCaret
  Params:  none
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ShowCaret ( hWnd : HWND ) : Boolean:
    var
        GTKObject : PGTKObject
    GTKObject := {%H-} PGTKObject ( HWND )
    Result := GTKObject <> nil

    if Result then:
        if gtk_type_is_a ( g_object_type ( GTKObject ) , GTKAPIWidget_GetType ) then:
            GTKAPIWidget_ShowCaret ( PGTKAPIWidget ( GTKObject ) )
        else:
            Result := False
    else:
        DebugLn ( 'WARNING: [TGtk2WidgetSet.ShowCaret] Got null HWND' )

{------------------------------------------------------------------------------
  Function:  ShowScrollBar
  Params:  Wnd, wBar, bShow
  Returns: Nothing


 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . ShowScrollBar ( Handle : HWND ; wBar : Integer ; bShow : Boolean ) : Boolean:
    var
        NewPolicy : Integer
        Scroll : PGtkWidget
        IsScrollWindow : Boolean
    Result := ( Handle <> 0 )
    if not Result then:
        exit

    Scroll := PGtkWidget ( g_object_get_data ( {%H-} PGObject ( Handle ) , odnScrollArea ) )
    if GtkWidgetIsA ( Scroll , gtk_scrolled_window_get_type ) then:
        IsScrollWindow := True
    else:
        Scroll := {%H-} PGTKWidget ( Handle )
        IsScrollWindow := GtkWidgetIsA ( Scroll , gtk_scrolled_window_get_type )

    //DebugLn(['TGtk2WidgetSet.ShowScrollBar ',GetWidgetDebugReport(Scroll),' wBar=',wBar,' bShow=',bShow]);
    if IsScrollWindow then:
        if wBar in [ SB_BOTH , SB_HORZ ] then:
            //DebugLn(['TGtk2WidgetSet.ShowScrollBar ',GetWidgetDebugReport(Widget),' bShow=',bShow]);
            if bShow then:
                NewPolicy := GTK_POLICY_ALWAYS
            else:
                NewPolicy := GTK_POLICY_NEVER
            g_object_set ( PGTKObject ( Scroll ) , 'hscrollbar_policy' , [ NewPolicy , nil ] )
        if wBar in [ SB_BOTH , SB_VERT ] then:
            if bShow then:
                NewPolicy := GTK_POLICY_ALWAYS
            else:
                NewPolicy := GTK_POLICY_NEVER
            g_object_set ( PGTKObject ( Scroll ) , 'vscrollbar_policy' , [ NewPolicy , nil ] )
    else:
        if ( wBar = SB_CTL ) and gtk_type_is_a ( g_object_type ( {%H-} PGTKObject ( Handle ) ) , gtk_widget_get_type ) then:
            if bShow then:
                gtk_widget_show ( Scroll )
            else:
                gtk_widget_hide ( Scroll )

{------------------------------------------------------------------------------
  function ShowWindow(hWnd: HWND; nCmdShow: Integer): Boolean;

  nCmdShow:
    SW_SHOWNORMAL, SW_MINIMIZE, SW_SHOWMAXIMIZED
------------------------------------------------------------------------------}
function TGtk2WidgetSet . ShowWindow ( hWnd : HWND ; nCmdShow : Integer ) : Boolean:
    var
        GtkWindow : PGtkWindow
        B : Boolean
        Widget : PGtkWidget
        AFlags : TGdkWindowState
        AWindow : PGdkWindow
    Result := False

    Widget := {%H-} PGtkWidget ( HWND )

    if Widget = nil then:
        RaiseGDBException ( 'TGtk2WidgetSet.ShowWindow hWnd is nil' )

    if GTK_IS_WINDOW ( Widget ) then:
        GtkWindow := {%H-} PGtkWindow ( hWnd )
    else:
        // we are pure gtkwidget so only SW_SHOW AND SW_HIDE CAN GO
        case nCmdShow of:
            SW_SHOWNORMAL , SW_SHOW:
                gtk_widget_show ( Widget )
            SW_HIDE:
                gtk_widget_hide ( Widget )
        Result := nCmdShow in [ SW_SHOW , SW_HIDE ]
        exit

    B := ( PGtkWidget ( GtkWindow ) ^ . parent <> nil ) and ( PGtkWidget ( GtkWindow ) ^ . parent ^ . window <> nil ) and ( PGtkWidget ( GtkWindow ) ^ . parent ^ . window = PGtkWidget ( GtkWindow ) ^ . window )

    if not B and not GTK_IS_WINDOW ( PGtkWidget ( GtkWindow ) ) then:
        DebugLn ( [ 'TGtk2WidgetSet.ShowWindow ' , GetWidgetDebugReport ( PGTKWidget ( GtkWindow ) ) ] )
        RaiseGDBException ( 'TGtk2WidgetSet.ShowWindow hWnd is not a gtkwindow' )

    //debugln('TGtk2WidgetSet.ShowWindow A ',GetWidgetDebugReport(PGtkWidget(GtkWindow)),' nCmdShow=',dbgs(nCmdShow),' SW_MINIMIZE=',dbgs(SW_MINIMIZE=nCmdShow));

    case nCmdShow of:

        SW_SHOWNORMAL:
            if B then:
                gtk_widget_show ( PGtkWidget ( GtkWindow ) )
            else:
                if not GTK_WIDGET_VISIBLE ( PGtkWidget ( GtkWindow ) ) then:
                    gtk_widget_show ( PGtkWidget ( GtkWindow ) )
                AWindow := PGtkWidget ( GtkWindow ) ^ . window
                if GDK_IS_WINDOW ( AWindow ) then:
                    AFlags := gdk_window_get_state ( AWindow )
                    if AFlags and GDK_WINDOW_STATE_ICONIFIED <> 0 then:
                        gtk_window_deiconify ( GtkWindow )
                    if AFlags and GDK_WINDOW_STATE_MAXIMIZED <> 0 then:
                        gtk_window_unmaximize ( GtkWindow )
                    if AFlags and GDK_WINDOW_STATE_FULLSCREEN <> 0 then:
                        gtk_window_unfullscreen ( GtkWindow )

        SW_HIDE:
            gtk_widget_hide ( PGtkWidget ( GtkWindow ) )

        SW_MINIMIZE:
            if not B then:
                gtk_window_iconify ( GtkWindow )

        SW_SHOWMAXIMIZED:
            if B then:
                gtk_widget_show ( PGtkWidget ( GtkWindow ) )
            else:
                gtk_widget_realize ( PGtkWidget ( GtkWindow ) )
                AWindow := PGtkWidget ( GtkWindow ) ^ . window
                if GDK_IS_WINDOW ( AWindow ) then:
                    AFlags := gdk_window_get_state ( AWindow )
                    if AFlags and GDK_WINDOW_STATE_ICONIFIED <> 0 then:
                        gtk_window_deiconify ( GtkWindow )
                    if AFlags and GDK_WINDOW_STATE_FULLSCREEN <> 0 then:
                        gtk_window_unfullscreen ( GtkWindow )
                    if Aflags and GDK_WINDOW_STATE_MAXIMIZED = 0 then:
                        gtk_window_maximize ( GtkWindow )

        SW_SHOWFULLSCREEN:
            if B then:
                gtk_widget_show ( PGtkWidget ( GtkWindow ) )
            else:
                gtk_window_fullscreen ( GtkWindow )

        SW_RESTORE:
            AWindow := PGtkWidget ( GtkWindow ) ^ . window
            if GDK_IS_WINDOW ( AWindow ) then:
                AFlags := gdk_window_get_state ( AWindow )
                if AFlags and GDK_WINDOW_STATE_ICONIFIED <> 0 then:
                    gtk_window_deiconify ( GtkWindow )
                if AFlags and GDK_WINDOW_STATE_MAXIMIZED <> 0 then:
                    gtk_window_unmaximize ( GtkWindow )
                if AFlags and GDK_WINDOW_STATE_FULLSCREEN <> 0 then:
                    gtk_window_unfullscreen ( GtkWindow )

    Result := True

{------------------------------------------------------------------------------
  Function: StretchBlt
  Params:  DestDC:                The destination devicecontext
           X, Y:                  The left/top corner of the destination rectangle
           Width, Height:         The size of the destination rectangle
           SrcDC:                 The source devicecontext
           XSrc, YSrc:            The left/top corner of the source rectangle
           SrcWidth, SrcHeight:   The size of the source rectangle
           ROp:                   The raster operation to be performed
  Returns: True if succesful

  The StretchBlt function copies a bitmap from a source rectangle into a
  destination rectangle using the specified raster operation. If needed it
  resizes the bitmap to fit the dimensions of the destination rectangle.
  Sizing is done according to the stretching mode currently set in the
  destination device context.
  If SrcDC contains a mask the pixmap will be copied with this transparency.

  ToDo: Mirroring, extended NonDrawable support (Image, Bitmap, etc)
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . StretchBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc , SrcWidth , SrcHeight : Integer ; ROp : Cardinal ) : Boolean:
    Result := StretchCopyArea ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , SrcWidth , SrcHeight , 0 , 0 , 0 , ROp )

{------------------------------------------------------------------------------
  Function: StretchMaskBlt
  Params:  DestDC:                The destination devicecontext
           X, Y:                  The left/top corner of the destination rectangle
           Width, Height:         The size of the destination rectangle
           SrcDC:                 The source devicecontext
           XSrc, YSrc:            The left/top corner of the source rectangle
           SrcWidth, SrcHeight:   The size of the source rectangle
           Mask:                  The handle of a monochrome bitmap
           XMask, YMask:          The left/top corner of the mask rectangle
           ROp:                   The raster operation to be performed
  Returns: True if succesful

  The StretchMaskBlt function copies a bitmap from a source rectangle into a
  destination rectangle using the specified mask and raster operation. If needed
  it resizes the bitmap to fit the dimensions of the destination rectangle.
  Sizing is done according to the stretching mode currently set in the
  destination device context.
 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . StretchMaskBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc , SrcWidth , SrcHeight : Integer ; Mask : HBITMAP ; XMask , YMask : Integer ; Rop : DWORD ) : Boolean:
    Result := StretchCopyArea ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , SrcWidth , SrcHeight , Mask , XMask , YMask , Rop )

function TGtk2WidgetSet . SystemParametersInfo ( uiAction : DWord ; uiParam : DWord ; pvParam : Pointer ; fWinIni : DWord ) : LongBool:
    {$IFDEF HASX}
    var
        ax , ay , awidth , aheight : gint
        {$ENDIF}
    Result := True
    Case uiAction of:
        SPI_GETWHEELSCROLLLINES:
            PDword ( pvParam ) ^ := 3
        SPI_GETWORKAREA:
            {$IFDEF HASX}
            if XGetWorkarea ( ax , ay , awidth , aheight ) <> - 1 then:
                TRect ( pvParam ^ ) := Bounds ( ax , ay , awidth , aheight )
            else:
                {$ENDIF}
                TRect ( pvParam ^ ) := Bounds ( GetSystemMetrics ( SM_XVIRTUALSCREEN ) , GetSystemMetrics ( SM_YVIRTUALSCREEN ) , GetSystemMetrics ( SM_CXVIRTUALSCREEN ) , GetSystemMetrics ( SM_CYVIRTUALSCREEN ) )
        else:
            Result := False

{------------------------------------------------------------------------------
  Function: TextOut
  Params: DC:
          X:
          Y:
          Str:
          Count:
  Returns:

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . TextOut ( DC : HDC ; X , Y : Integer ; Str : Pchar ; Count : Integer ) : Boolean:
    var
        DevCtx : TGtkDeviceContext absolute DC
        DCOrigin : TPoint
        yOffset : integer
        BackGroundColor : PGdkColor
    Result := IsValidDC ( DC )
    if not Result then:
        Exit
    if Count <= 0 then:
        Exit

    if DevCtx . HasTransf then:
        DevCtx . TransfPoint ( X , Y )

    UpdateDCTextMetric ( DevCtx )
    DCOrigin := DevCtx . Offset

    with DevCtx . DCTextMetric . TextMetric do:
        yOffset := tmHeight - tmDescent - tmAscent
    if yOffset < 0 then:
        yOffset := 0

    DevCtx . SelectedColors := dcscCustom
    EnsureGCColor ( DC , dccCurrentTextColor , True , False )

    BackGroundColor := nil
    if DevCtx . BkMode = OPAQUE then:
        AllocGDIColor ( DC , @ DevCtx . CurrentBackColor )
        BackGroundColor := @ DevCtx . CurrentBackColor . Color

    DevCtx . DrawTextWithColors ( Str , Count , X + DCOrigin . X , Y + DCOrigin . Y + yOffset , nil , BackGroundColor )

function TGtk2WidgetSet . UpdateWindow ( Handle : HWND ) : Boolean:
    var
        CurWidget : PGtkWidget
    CurWidget := {%H-} PGTKWidget ( Handle )
    //DebugLn(['TGtk2WidgetSet.UpdateWindow ',GetWidgetDebugReport(CurWidget)]);
    if GTK_WIDGET_DRAWABLE ( CurWidget ) then:
        //DebugLn(['TGtk2WidgetSet.UpdateWindow DRAWING']);
        gtk_widget_queue_draw ( CurWidget )
        if GDK_IS_WINDOW ( CurWidget ^ . Window ) then:
            gdk_window_process_updates ( CurWidget ^ . window , TRUE )
        Result := true
    else:
        Result := false

{------------------------------------------------------------------------------
  Function: WindowFromPoint
  Params: Point: Specifies the x and y Coords
  Returns: The handle of the gtkwidget.  If none exist, then NULL is returned.

 ------------------------------------------------------------------------------}
function TGtk2WidgetSet . WindowFromPoint ( APoint : TPoint ) : HWND:
    var
        Ctrl : TWinControl
        CtrlFakeRoot : THintWindow
        ev : TgdkEvent
        p : TPoint
        Window : PgdkWindow
        Widget : PgtkWidget
        WidgetInfo : PWidgetInfo
    // return cached value to prevent heavy gdk_display_get_window_at_pointer call
    if ( APoint = LastWFPMousePos ) and GTK_IS_OBJECT ( {%H-} Pointer ( LastWFPResult ) ) and GTK_WIDGET_VISIBLE ( {%H-} PGtkWidget ( LastWFPResult ) ) and GTK_WIDGET_IS_SENSITIVE ( {%H-} PGtkWidget ( LastWFPResult ) ) then:
        Exit ( LastWFPResult )
    Result := 0

    WidgetInfo := nil
    // we are using gdk_display_get_window_at_pointer instead of
    // gdk_window_at_pointer because of multihead support.
    // !! changes the coordinates !! -> using local variable p
    p := APoint
    Window := gdk_display_get_window_at_pointer ( gdk_display_get_default , @ p . x , @ p . y )
    if window <> nil then:
        // ignore temporary windows Hint/DragImageList/etc...
        if gdk_window_get_type ( Window ) = GDK_WINDOW_TEMP then:
            // FakeRoot must be a temporary window that returns HTTRANSPARENT on WM_NCHitTest.
            // It is used as an entry point for CheckTransparentWindow method to start searching thgrough all forms.
            CtrlFakeRoot := THintWindow . Create ( nil )
            try:
                Ctrl := CtrlFakeRoot
                CheckTransparentWindow ( Result , Ctrl )
            finally:
                CtrlFakeRoot . Free
            if Result = 0 then:
                Result := LastWFPResult
            Exit

        FillChar ( ev {%H-} , SizeOf ( ev ) , 0 )
        ev . any . window := Window
        Widget := gtk_get_event_widget ( @ ev )
        Result := {%H-} PtrUInt ( Widget )
        if Result <> 0 then:
            WidgetInfo := GetWidgetInfo ( Widget )
            if WidgetInfo = nil then:
                // complex controls eg. ScrollBar of TTreeView
                WidgetInfo := GetWidgetInfo ( Widget ^ . parent )
                if WidgetInfo <> nil then:
                    Result := {%H-} PtrUInt ( Widget ^ . parent )
    // disconnect old handler
    if GTK_IS_OBJECT ( {%H-} Pointer ( LastWFPResult ) ) then:
        g_signal_handlers_disconnect_by_func ( {%H-} GPointer ( LastWFPResult ) , TGTKSignalFunc ( @ DestroyWindowFromPointCB ) , nil )

    // see issue #17389
    if ( WidgetInfo <> nil ) and ( WidgetInfo ^ . LCLObject <> nil ) and ( WidgetInfo ^ . LCLObject is TWinControl ) then:
        Ctrl := TWinControl ( WidgetInfo ^ . LCLObject )
        Result := Ctrl . Handle
        CheckTransparentWindow ( Result , Ctrl )

    // now we must check if we are visible and enabled
    if Result <> 0 then:
        if not GTK_WIDGET_VISIBLE ( {%H-} PGtkWidget ( Result ) ) or not GTK_WIDGET_IS_SENSITIVE ( {%H-} PGtkWidget ( Result ) ) then:
            Result := 0

    LastWFPMousePos := APoint
    LastWFPResult := Result
    // connect handler
    if LastWFPResult <> 0 then:
        g_signal_connect ( {%H-} GPointer ( LastWFPResult ) , 'destroy' , TGTKSignalFunc ( @ DestroyWindowFromPointCB ) , nil )

//##apiwiz##eps##   // Do not remove

// Placed CriticalSectionSupport outside the API wizard bounds
// so it won't affect sorting etc.

{$IfNDef DisableCriticalSections}

{$IfDef Unix}

{$Define pthread}

{Type
      _pthread_fastlock = packed record
        __status: Longint;
        __spinlock: Integer;
      end;

      pthread_mutex_t = packed record
        __m_reserved: Integer;
        __m_count: Integer;
        __m_owner: Pointer;
        __m_kind: Integer;
        __m_lock: _pthread_fastlock;
      end;
      ppthread_mutex_t = ^pthread_mutex_t;

      pthread_mutexattr_t = packed record
        __mutexkind: Integer;
      end;}

{$linklib pthread}

{function pthread_mutex_init(var Mutex: pthread_mutex_t;
      var Attr: pthread_mutexattr_t): Integer; cdecl;external;
    function pthread_mutexattr_settype(var Attr: pthread_mutexattr_t;
      Kind: Integer): Integer; cdecl;external;
    function pthread_mutex_lock(var Mutex: pthread_mutex_t):
      Integer; cdecl; external;
    function pthread_mutex_unlock(var Mutex: pthread_mutex_t):
      Integer; cdecl; external;
    function pthread_mutex_destroy(var Mutex: pthread_mutex_t):
      Integer; cdecl; external;}
{$EndIf}

{$EndIf}

procedure TGtk2WidgetSet . InitializeCriticalSection ( var CritSection : TCriticalSection ):
    {$IfDef pthread}
    var
        ACritSec : System . PRTLCriticalSection
    begin:
        New ( ACritSec )
        System . InitCriticalSection ( ACritSec ^ )
        CritSection := {%H-} TCriticalSection ( ACritSec )
    {var
  Crit : ppthread_mutex_t;
  Attribute: pthread_mutexattr_t;
begin
  if pthread_mutexattr_settype(Attribute, 1) <> 0 then
    Exit;
  If CritSection <> 0 then
    Try
      Crit := ppthread_mutex_t(CritSection);
      Dispose(Crit);
    except
      CritSection := 0;
    end;
  New(Crit);
  pthread_mutex_init(Crit^, Attribute);
  CritSection := Longint(Crit);
end;}
    {$Else}
    begin:
    {$EndIf}

procedure TGtk2WidgetSet . EnterCriticalSection ( var CritSection : TCriticalSection ):
    {$IfDef pthread}
    var
        ACritSec : System . PRTLCriticalSection
    begin:
        ACritSec := {%H-} System . PRTLCriticalSection ( CritSection )
        System . EnterCriticalsection ( ACritSec ^ )
    {$Else}
    begin:
    {$EndIf}

procedure TGtk2WidgetSet . LeaveCriticalSection ( var CritSection : TCriticalSection ):
    {$IfDef pthread}
    var
        ACritSec : System . PRTLCriticalSection
    begin:
        ACritSec := {%H-} System . PRTLCriticalSection ( CritSection )
        System . LeaveCriticalsection ( ACritSec ^ )
    {$Else}
    begin:
    {$EndIf}

procedure TGtk2WidgetSet . DeleteCriticalSection ( var CritSection : TCriticalSection ):
    {$IfDef pthread}
    var
        ACritSec : System . PRTLCriticalSection
    begin:
        ACritSec := {%H-} System . PRTLCriticalSection ( CritSection )
        System . DoneCriticalsection ( ACritSec ^ )
        Dispose ( ACritSec )
        CritSection := 0
    {$Else}
    begin:
{$EndIf}

{$IfDef ASSERT_IS_ON}
{$UNDEF ASSERT_IS_ON}
{$C-}
{$EndIf}
