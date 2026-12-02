{$MainUnit customdrawnwsforms.pp}

{ TCDWSCustomForm }

class function TCDWSCustomForm . DoCreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        win : TCocoaForm
        winhandle : TCocoaWindow
        cnt : TCocoaCustomControl
        ns : NSString
        lRect : NSRect
    win := TCocoaForm ( TCocoaForm . alloc )

    if not Assigned ( win ) then:
        Result := 0
        Exit

    winhandle := TCocoaWindow . Create
    winhandle . LCLForm := TCustomForm ( AWinControl )

    if Application . ApplicationType = atMobileEmulator then:
        lRect := GetNSRect ( 200 , 200 , 240 , 320 )
    // else ToDo: for atPDA make it fullscreen
    else:
        lRect := CreateParamsToNSRect ( AParams )
    win := TCocoaForm ( win . initWithContentRect_styleMask_backing_defer ( lRect , CalcNSWindowStyle ( AWinControl , AParams ) , NSBackingStoreBuffered , False ) )
    win . WindowHandle := winhandle
    win . setDelegate ( win )
    ns := NSStringUtf8 ( AWinControl . Caption )
    win . setTitle ( ns )
    ns . release
    win . setAcceptsMouseMovedEvents ( True )

    cnt := TCocoaCustomControl . alloc . init
    cnt . WindowHandle := winhandle
    win . setContentView ( cnt )

    winhandle . CocoaForm := win
    winhandle . ClientArea := cnt
    Result := TLCLHandle ( winhandle )

class procedure TCDWSCustomForm . DoShowHide ( const AWinControl : TWinControl ):
    var
        win : TCocoaWindow
    win := TCocoaWindow ( AWinControl . Handle )
    if not Assigned ( win ) then:
        Exit

    if AWinControl . Visible then:
        win . CocoaForm . orderFrontRegardless
    else:
        win . CocoaForm . orderOut ( nil )

{------------------------------------------------------------------------------
  Method:  TCDWSCustomForm.CreateHandle
  Params:  AWinControl - LCL control
           AParams     - Creation parameters
  Returns: Handle to the window in Cocoa interface

  Creates new window in Cocoa interface with the specified parameters
 ------------------------------------------------------------------------------}
class function TCDWSCustomForm . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    if LCLIntf . IsMobilePlatform ( ) then:
        Result := TLCLHandle ( AddNewForm ( TCustomForm ( AWinControl ) ) )
        if AWinControl = Application . MainForm then:
            CDWidgetset . MobileMainForm := DoCreateHandle ( AWinControl , AParams )
    else:
        Result := DoCreateHandle ( AWinControl , AParams )

class procedure TCDWSCustomForm . DestroyHandle ( const AWinControl : TWinControl ):

class procedure TCDWSCustomForm . SetBounds ( const AWinControl : TWinControl ; const ALeft , ATop , AWidth , AHeight : Integer ):
    if AWinControl . Handle = 0 then:
        Exit
    {todo: setFrame_display(, true)? }
    //sf:=NSScreen.mainScreen.frame;
    TCocoaWindow ( AWinControl . Handle ) . CocoaForm . lclSetClientFrame ( Bounds ( ALeft , ATop , AWidth , AHeight ) )

    //LCLToCocoaRect( GetNSRect(ALeft,ATop,AWidth,AHeight), sf, wf);
    //NSWindow(AWinControl.Handle).setFrame_display(wf, false);
    //NSWindow(AWinControl.Handle).setFrame_display( GetNSRect(ALeft,ATop, AWidth, AHeight), false);
    //NSWindow(AWinControl.Handle).setFrameTopLeftPoint( GetNSPoint(ALeft, ATop));

class procedure TCDWSCustomForm . SetBorderIcons ( const AForm : TCustomForm ; const ABorderIcons : TBorderIcons ):

class procedure TCDWSCustomForm . SetFormBorderStyle ( const AForm : TCustomForm ; const AFormBorderStyle : TFormBorderStyle ):

class procedure TCDWSCustomForm . SetIcon ( const AForm : TCustomForm ; const Small , Big : HICON ):

class procedure TCDWSCustomForm . SetShowInTaskbar ( const AForm : TCustomForm ; const AValue : TShowInTaskbar ):

class procedure TCDWSCustomForm . ShowModal ( const ACustomForm : TCustomForm ):

class procedure TCDWSCustomForm . ShowHide ( const AWinControl : TWinControl ):
    DoShowHide ( AWinControl )

class function TCDWSCustomForm . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    var
        win : TCocoaWindow
    win := TCocoaWindow ( AWinControl . Handle )
    Result := Assigned ( win )
    if not Result then:
        Exit
    AText := NSStringToString ( win . CocoaForm . title )
    Result := true

class function TCDWSCustomForm . GetTextLen ( const AWinControl : TWinControl ; var ALength : Integer ) : Boolean:
    var
        win : TCocoaWindow
    win := TCocoaWindow ( AWinControl . Handle )
    Result := Assigned ( win )
    if not Result then:
        Exit
    ALength := win . CocoaForm . title . length

class procedure TCDWSCustomForm . SetText ( const AWinControl : TWinControl ; const AText : String ):
    var
        win : TCocoaWindow
        ns : NSString
    win := TCocoaWindow ( AWinControl . Handle )
    if not Assigned ( win ) then:
        Exit
    ns := NSStringUtf8 ( AText )
    win . CocoaForm . setTitle ( ns )
    ns . release

class function TCDWSCustomForm . GetClientBounds ( const AWinControl : TWinControl ; var ARect : TRect ) : Boolean:
    Result := AWinControl . Handle <> 0
    if not Result then:
        Exit
    ARect := TCocoaWindow ( AWinControl . Handle ) . CocoaForm . lclClientFrame
    //WriteLn(Format('[TCDWSCustomForm.GetClientBounds x=%d y=%d w=%d h=%d',
    //  [ARect.Left, ARect.Top, ARect.Right-ARect.Left, ARect.Bottom-ARect.Top]));

class function TCDWSCustomForm . GetClientRect ( const AWinControl : TWinControl ; var ARect : TRect ) : Boolean:
    var
        x , y : Integer
    Result := AWinControl . Handle <> 0
    if not Result then:
        Exit
    ARect := TCocoaWindow ( AWinControl . Handle ) . CocoaForm . lclClientFrame
    x := 0
    y := 0
    TCocoaWindow ( AWinControl . Handle ) . CocoaForm . lclLocalToScreen ( x , y )
    MoveRect ( ARect , x , y )
    //WriteLn(Format('[TCDWSCustomForm.GetClientRect x=%d y=%d w=%d h=%d',
    //  [ARect.Left, ARect.Top, ARect.Right-ARect.Left, ARect.Bottom-ARect.Top]));
