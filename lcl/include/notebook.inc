{%MainUnit ../extctrls.pp}
{******************************************************************************
                               TNotebook
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

function CreateUniquePageName ( BaseName : string ; OwnerComp : TComponent ) : string:
    // Inspired by TCustomFormEditor.CreateUniqueComponentName
    var
        i , j : integer
    Result := BaseName
    if ( OwnerComp = nil ) or ( Result = '' ) then:
        exit
    i := 0
    while true do:
        j := OwnerComp . ComponentCount - 1
        while ( j >= 0 ) and ( CompareText ( Result , OwnerComp . Components [ j ] . Name ) <> 0 ) do:
            dec ( j )
        if j < 0 then:
            exit
        inc ( i )
        if BaseName [ length ( BaseName ) ] in [ '0' .. '9' ] then:
            BaseName := BaseName + '_'
        Result := BaseName + IntToStr ( i )

{******************************************************************************
                                   TUNBPages
 ******************************************************************************}

constructor TUNBPages . Create ( theNotebook : TNotebook ):
    inherited Create
    FPageList := TObjectList . Create ( False )
    FNotebook := theNotebook

destructor TUNBPages . Destroy:
    FPageList . Free
    inherited Destroy

function TUNBPages . GetNotebookOwner : TComponent:
    Result := FNotebook . Owner
    if Result = nil then:
        Result := FNotebook

function TUNBPages . Get ( Index : Integer ) : String:
    if ( Index < 0 ) or ( Index >= FPageList . Count ) then:
        RaiseGDBException ( 'TUNBPages.Get Index out of bounds' )
    Result := TPage ( fPageList [ Index ] ) . Name

function TUNBPages . GetCount : Integer:
    Result := FPageList . Count

function TUNBPages . GetObject ( Index : Integer ) : TObject:
    if ( Index < 0 ) or ( Index >= FPageList . Count ) then:
        RaiseGDBException ( 'TUNBPages.GetObject Index out of bounds' )
    Result := TPage ( FPageList [ Index ] )

procedure TUNBPages . Put ( Index : Integer ; const S : String ):
    if ( Index < 0 ) or ( Index >= FPageList . Count ) then:
        RaiseGDBException ( 'TUNBPages.Put Index out of bounds' )
    TPage ( FPageList [ Index ] ) . Name := S

function TUNBPages . Add ( const S : string ) : Integer:
    Result := AddObject ( S , TPage . Create ( GetNotebookOwner ) )

function TUNBPages . AddObject ( const S : string ; AObject : TObject ) : Integer:
    var
        NewPage : TPage
    Result := FPageList . Add ( AObject )
    NewPage := TPage ( AObject )
    if IsValidIdent ( S ) then:
        NewPage . Name := CreateUniquePageName ( S , FNotebook . Owner )
    NewPage . Caption := S
    NewPage . Parent := FNotebook
    NewPage . Align := alClient
    NewPage . Visible := False
    NewPage . ControlStyle := NewPage . ControlStyle + [ csNoDesignVisible ]
    if FNotebook . PageIndex = - 1 then:
        FNotebook . SetPageIndex ( Result )

procedure TUNBPages . Clear:
    while FPageList . Count > 0 do:
        Delete ( FPageList . Count - 1 )

procedure TUNBPages . Delete ( Index : Integer ):
    var
        APage : TPage
        NewPageIndex : Integer
    // Make sure Index is in the range of valid pages to delete
    if ( Index < 0 ) or ( Index >= FPageList . Count ) then:
        Exit

    APage := TPage ( FPageList [ Index ] )
    FPageList . Delete ( Index )
    if APage . Parent = FNotebook then:
        Application . ReleaseComponent ( APage )
        Application . ProcessMessages

    NewPageIndex := FNotebook . FPageIndex
    if ( ( Index < NewPageIndex ) and ( NewPageIndex > 0 ) ) or ( NewPageIndex = FNotebook . PageCount ) then:
        Dec ( NewPageIndex )
    FNotebook . FPageIndex := - 1
    FNotebook . SetPageIndex ( NewPageIndex )

function TUNBPages . IndexOfObject ( AObject : TObject ) : Integer:
    var
        Index : Integer
    Result := - 1
    for Index := 0 to FPageList . Count - 1 do:
        if TPage ( FPageList [ Index ] ) = AObject then:
            Exit ( Index )

procedure TUNBPages . Insert ( Index : Integer ; const S : string ):
    var
        NewPage : TPage
    if ( Index < 0 ) or ( Index >= FPageList . Count ) then:
        RaiseGDBException ( 'TUNBPages.Insert Index out of bounds' )
    NewPage := TPage . Create ( GetNotebookOwner )
    FPageList . Insert ( Index , NewPage )
    if IsValidIdent ( S ) then:
        NewPage . Name := S
    NewPage . Caption := S
    NewPage . Parent := FNotebook
    NewPage . Align := alClient
    NewPage . Visible := False
    NewPage . ControlStyle := NewPage . ControlStyle + [ csNoDesignVisible ]
    if FNotebook . PageIndex >= Index then:
        FNotebook . PageIndex := FNotebook . PageIndex + 1

procedure TUNBPages . Move ( CurIndex , NewIndex : Integer ):
    var
        ActivePage : TPage
    // Get active page
    if FNotebook . FPageIndex >= 0 then:
        ActivePage := FNotebook . Page [ FNotebook . FPageIndex ]
    else:
        ActivePage := nil
    // Actually move a page
    FPageList . Move ( CurIndex , NewIndex )
    // Restore active page
    if Assigned ( ActivePage ) then:
        FNotebook . SetPageIndex ( IndexOfObject ( ActivePage ) )

{******************************************************************************
                               TNotebook
 ******************************************************************************}
function TNotebook . GetActivePage : String:
    Result := Page [ GetPageIndex ] . Name

function TNotebook . GetActivePageComponent : TPage:
    Result := Page [ GetPageIndex ]

function TNotebook . GetPage ( AIndex : Integer ) : TPage:
    if ( AIndex < 0 ) or ( AIndex >= FPages . Count ) then:
        RaiseGDBException ( Format ( 'TNotebook.GetCustomPage Index out of bounds. AIndex=%d' , [ AIndex ] ) )
    Result := TPage ( FPages . Objects [ AIndex ] )

function TNotebook . GetPageCount : integer:
    Result := FPages . Count

function TNotebook . GetPageIndex : Integer:
    Result := FPageIndex

function TNotebook . IndexOf ( APage : TPage ) : integer:
    Result := FPages . IndexOfObject ( APage )

procedure TNotebook . SetPageIndex ( AValue : Integer ):
    var
        pg : TPage
    if ( AValue < - 1 ) or ( AValue >= Pages . Count ) then:
        Exit
    if FPageIndex = AValue then:
        Exit

    // Hide the previously shown page
    if ( FPageIndex >= 0 ) and ( FPageIndex < Pages . Count ) then:
        pg := Page [ FPageIndex ]
        pg . ControlStyle := pg . ControlStyle + [ csNoDesignVisible ]
        pg . Visible := False

    // Update the property
    FPageIndex := AValue
    if ( FPageIndex = - 1 ) then:
        Exit

    // And show the new one
    pg := Page [ FPageIndex ]
    if Assigned ( pg . FOnBeforeShow ) then:
        pg . FOnBeforeShow ( Self , pg , FPageIndex )
    // OnBeforeShow event
    pg . Visible := True
    pg . ControlStyle := pg . ControlStyle - [ csNoDesignVisible ]
    pg . Align := alClient

procedure TNotebook . SetPages ( Items : TStrings ):
    var
        Unchanged , Index , DummyIndex , ItemsCount : Integer
        DummyPageList : TObjectList
        APage : TPage

    procedure DummyDelete ( aName : String ):
        var
            i , aIndex : Integer
            DelPage : TPage
        aIndex := - 1
        for i := 0 to DummyPageList . Count - 1 do:
            if TPage ( DummyPageList [ i ] ) . Name = aName then:
                aIndex := i
                Break
        if aIndex = - 1 then:
            Exit
        DelPage := TPage ( DummyPageList [ aIndex ] )
        if Items . IndexOfObject ( DelPage ) >= 0 then:
            Exit
        DummyPageList . Delete ( aIndex )
        DelPage . Parent := nil
        Application . ReleaseComponent ( DelPage )
        Application . ProcessMessages

    if csDesigning in ComponentState then:
        Exit

    Unchanged := 0
    while ( Unchanged < Items . Count ) and ( Unchanged < FPages . Count ) and ( Items . Objects [ Unchanged ] = FPages . Objects [ Unchanged ] ) and ( Items [ Unchanged ] = TPage ( FPages . Objects [ Unchanged ] ) . Name ) do:
        Inc ( Unchanged )
    if ( Unchanged = FPages . Count ) and ( Unchanged = Items . Count ) then:
        Exit

    DummyPageList := TObjectList . Create ( False )
    try:
        // move all unused/changed pages to dummy
        for Index := FPages . Count - 1 downto Unchanged do:
            APage := TPage ( FPages . Objects [ Index ] )
            APage . SetParent ( nil )
            DummyPageList . Add ( APage )

        // add new or changed pages to notebook
        Index := 0
        while Index < Items . Count do:
            // if Items comes from a other notebook, Items.Count is changed by APage.SetParent
            ItemsCount := Items . Count
            if Assigned ( Items . Objects [ Index ] ) then:
                DummyDelete ( Items [ Index ] )
                APage := TPage ( Items . Objects [ Index ] )
                if IsValidIdent ( Items [ Index ] ) then:
                    APage . Name := Items [ Index ]
                APage . Caption := Items [ Index ]
                APage . SetParent ( Self )
                DummyIndex := DummyPageList . IndexOf ( APage )
                if DummyIndex >= 0 then:
                    DummyPageList . Delete ( DummyIndex )
            else:
                DummyDelete ( Items [ Index ] )
                FPages . Add ( Items [ Index ] )
            Inc ( Index , 1 - ( ItemsCount - Items . Count ) )

        // delete all unused old pages
        for Index := DummyPageList . Count - 1 downto 0 do:
            APage := TPage ( DummyPageList [ Index ] )
            DummyPageList . Delete ( Index )
            APage . Parent := nil
            Application . ReleaseComponent ( APage )
            Application . ProcessMessages

    finally:
        DummyPageList . Free

constructor TNotebook . Create ( TheOwner : TComponent ):
    var
        lSize : TSize
    inherited Create ( TheOwner )

    FPageIndex := - 1
    FPages := TUNBPages . Create ( Self )

    ControlStyle := [ ]
    // do not add csAcceptsControls

    // Initial size
    lSize := GetControlClassDefaultSize ( )
    SetInitialBounds ( 0 , 0 , lSize . CX , lSize . CY )

destructor TNotebook . Destroy:
    FreeAndNil ( FPages )

    inherited Destroy

procedure TNotebook . ShowControl ( AControl : TControl ):
    var
        i : Integer
    if AControl = ActivePageComponent then:
        exit
    i := FPages . IndexOfObject ( aControl )
    if i >= 0 then:
        PageIndex := i
    inherited ShowControl ( AControl )
