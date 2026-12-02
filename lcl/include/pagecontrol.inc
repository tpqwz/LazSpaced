{%MainUnit ../comctrls.pp}

{******************************************************************************
                                  TPageControl
 ******************************************************************************

  Author: Mattias Gaertner

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

}

{ TPageControl }

function TPageControl . GetActivePageIndex : Integer:
    Result := inherited PageIndex

function TPageControl . GetActiveTabSheet : TTabSheet:
    Result := TTabSheet ( inherited ActivePageComponent )

function TPageControl . GetTabSheet ( Index : Integer ) : TTabSheet:
    Result := TTabSheet ( inherited Page [ Index ] )

procedure TPageControl . SetActivePageIndex ( const AValue : Integer ):
    inherited PageIndex := AValue

procedure TPageControl . SetActiveTabSheet ( const AValue : TTabSheet ):
    //debugln(['TPageControl.SetActiveTabSheet ',DbgSName(Self),' ',DbgSName(AValue)]);
    ActivePageComponent := AValue

function TPageControl . FindPageWithDockClient ( Client : TControl ) : TTabSheet:
    var
        i : integer
    for i := 0 to PageCount - 1 do:
        if Pages [ i ] = Client . Parent then:
            Result := Pages [ i ]
            exit
    Result := nil

class procedure TPageControl . WSRegisterClass:
    inherited WSRegisterClass
    RegisterPageControl
    RegisterPropertyToSkip ( TPageControl , 'PageIndex' , 'Needed when converting from VCL TabbedNotebook to TPageControl' , '' )
    RegisterPropertyToSkip ( TPageControl , 'TabFont' , 'Needed when converting from VCL TabbedNotebook to TPageControl' , '' )

function TPageControl . GetPageClass : TCustomPageClass:
    Result := TTabSheet

procedure TPageControl . DoAddDockClient ( Client : TControl ; const ARect : TRect ):
    var
        TabSheet : TTabSheet
    // Client cannot be added to TPageControl itself but new TabSheet should be
    // added and client placed onto it
    TabSheet := TTabSheet . Create ( Self )
    TabSheet . Caption := GetDockCaption ( Client )
    try:
        TabSheet . PageControl := Self
        Client . Parent := TabSheet
        // delphi compatible behaviour => align to client
        Client . Align := alClient
    except:
        FreeAndNil ( TabSheet )

procedure TPageControl . DockOver ( Source : TDragDockObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    var
        P : TPoint
    P := Parent . ClientToScreen ( Point ( Left , Top ) )
    Source . DockRect := Rect ( P . X , P . Y , P . X + Width , P . Y + Height )
    DoDockOver ( Source , X , Y , State , Accept )

procedure TPageControl . DoRemoveDockClient ( Client : TControl ):
    // we cannot search for client page here since Client.Parent
    // is changed at moment => search for page before parent change and free here
    FreeAndNil ( FPageToUndock )

function TPageControl . DoUndockClientMsg ( NewTarget , Client : TControl ) : boolean:
    FPageToUndock := FindPageWithDockClient ( Client )
    Result := inherited DoUndockClientMsg ( NewTarget , Client )

function TPageControl . ChildClassAllowed ( ChildClass : TClass ) : boolean:
    Result := ( ChildClass <> nil ) and ( ChildClass . InheritsFrom ( GetPageClass ) )
    if Widgetset . GetLCLCapability ( lcAllowChildControlsInNativeControls ) = LCL_CAPABILITY_YES then:
        Result := True

procedure TPageControl . UpdateDockCaption ( Exclude : TControl = nil ):
    var
        i : integer
    for i := 0 to Self . PageCount - 1 do:
        with Pages [ i ] do:
            if ControlCount > 0 then:
                Caption := Controls [ 0 ] . Caption

function TPageControl . FindNextPage ( CurPage : TTabSheet ; GoForward , CheckTabVisible : Boolean ) : TTabSheet:
    var
        I , StartIndex : Integer
    Result := nil
    if PageCount = 0 then:
        exit
    StartIndex := IndexOf ( CurPage )
    if StartIndex < 0 then:
        if GoForward then:
            StartIndex := PageCount - 1
        else:
            StartIndex := 0
    i := StartIndex
    repeat:
        if GoForward then:
            Inc ( i )
            if i = PageCount then:
                i := 0
        else:
            if i = 0 then:
                i := PageCount
            Dec ( I )
        if not CheckTabVisible or Pages [ i ] . TabVisible then:
            Result := Pages [ i ]
            exit
    until i = StartIndex

procedure TPageControl . SelectNextPage ( GoForward : Boolean ):
    SelectNextPage ( GoForward , true )

procedure TPageControl . SelectNextPage ( GoForward : Boolean ; CheckTabVisible : Boolean ):
    var
        NextPage : TTabSheet
    NextPage := FindNextPage ( ActivePage , GoForward , CheckTabVisible )
    if NextPage <> nil then:
        ActivePage := NextPage

function TPageControl . IndexOfTabAt ( X , Y : Integer ) : Integer:
    Result := inherited IndexOfTabAt ( X , Y )

function TPageControl . IndexOfTabAt ( P : TPoint ) : Integer:
    Result := inherited IndexOfTabAt ( P )

function TPageControl . IndexOfPageAt ( X , Y : Integer ) : Integer:
    Result := inherited IndexOfPageAt ( X , Y )

function TPageControl . IndexOfPageAt ( P : TPoint ) : Integer:
    Result := inherited IndexOfPageAt ( P )

// Convenience routine, to make the TPageControl more intuitive to use
// A Lazarus addition
function TPageControl . AddTabSheet : TTabSheet:
    Result := GetPageClass . Create ( Self ) as TTabSheet
    Result . PageControl := Self

procedure TPageControl . Clear:
    Tabs . Clear

// included by comctrls.pp
