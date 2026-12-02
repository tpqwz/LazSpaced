//----------------------------------------------------------------------------------------------------------------------

// OLE drag and drop support classes
// This is quite heavy stuff (compared with the VCL implementation) but is much better suited to fit the needs
// of DD'ing various kinds of virtual data and works also between applications.

//----------------- TEnumFormatEtc -------------------------------------------------------------------------------------

constructor TEnumFormatEtc . Create ( Tree : TBaseVirtualTree ; AFormatEtcArray : TFormatEtcArray ):

    var
        I : Integer

    inherited Create

    FTree := Tree
    // Make a local copy of the format data.
    SetLength ( FFormatEtcArray , Length ( AFormatEtcArray ) )
    for I := 0 to High ( AFormatEtcArray ) do:
        FFormatEtcArray [ I ] := AFormatEtcArray [ I ]

//----------------------------------------------------------------------------------------------------------------------

function TEnumFormatEtc . Clone ( out Enum : IEnumFormatEtc ) : HResult:

    var
        AClone : TEnumFormatEtc

    Result := S_OK
    try:
        AClone := TEnumFormatEtc . Create ( nil , FFormatEtcArray )
        AClone . FCurrentIndex := FCurrentIndex
        Enum := AClone as IEnumFormatEtc
    except:
        Result := E_FAIL

//----------------------------------------------------------------------------------------------------------------------

function TEnumFormatEtc . Next ( celt : LongWord ; out elt : FormatEtc ; pceltFetched : pULong = nil ) : HResult:
    var
        CopyCount : LongWord

    Result := S_FALSE
    CopyCount := Length ( FFormatEtcArray ) - FCurrentIndex
    if celt < CopyCount then:
        CopyCount := celt
    if CopyCount > 0 then:
        Move ( FFormatEtcArray [ FCurrentIndex ] , {%H-} elt , CopyCount * SizeOf ( TFormatEtc ) )
        Inc ( FCurrentIndex , CopyCount )
        Result := S_OK
    if pceltFetched <> nil then:
        pceltFetched ^ := CopyCount

//----------------------------------------------------------------------------------------------------------------------

function TEnumFormatEtc . Reset : HResult:

    FCurrentIndex := 0
    Result := S_OK

//----------------------------------------------------------------------------------------------------------------------

function TEnumFormatEtc . Skip ( celt : LongWord ) : HResult:

    if FCurrentIndex + celt < High ( FFormatEtcArray ) then:
        Inc ( FCurrentIndex , celt )
        Result := S_Ok
    else:
        Result := S_FALSE

//----------------- TVTDataObject --------------------------------------------------------------------------------------

constructor TVTDataObject . Create ( AOwner : TBaseVirtualTree ; ForClipboard : Boolean ):

    inherited Create

    FOwner := AOwner
    FForClipboard := ForClipboard
    FOwner . GetNativeClipboardFormats ( FFormatEtcArray )

//----------------------------------------------------------------------------------------------------------------------

destructor TVTDataObject . Destroy:

    var
        I : Integer
        StgMedium : PStgMedium

    // Cancel a pending clipboard operation if this data object was created for the clipboard and
    // is freed because something else is placed there.
    if FForClipboard and not ( tsClipboardFlushing in FOwner . FStates ) then:
        FOwner . CancelCutOrCopy

    // Release any internal clipboard formats
    for I := 0 to High ( FormatEtcArray ) do:
        StgMedium := FindInternalStgMedium ( FormatEtcArray [ I ] . cfFormat )
        if Assigned ( StgMedium ) then:
            ReleaseStgMedium ( StgMedium )

    FormatEtcArray := nil
    inherited

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . CanonicalIUnknown ( TestUnknown : IUnknown ) : IUnknown:

    // Uses COM object identity: An explicit call to the IUnknown::QueryInterface method, requesting the IUnknown
    // interface, will always return the same pointer.

    if Assigned ( TestUnknown ) then:
        if TestUnknown . QueryInterface ( IUnknown , Result ) = 0 then:
            Result . _Release
        // Don't actually need it just need the pointer value
        else:
            Result := TestUnknown
    else:
        Result := TestUnknown

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . EqualFormatEtc ( FormatEtc1 , FormatEtc2 : TFormatEtc ) : Boolean:

    Result := ( FormatEtc1 . cfFormat = FormatEtc2 . cfFormat ) and ( FormatEtc1 . ptd = FormatEtc2 . ptd ) and ( FormatEtc1 . dwAspect = FormatEtc2 . dwAspect ) and ( FormatEtc1 . lindex = FormatEtc2 . lindex ) and ( FormatEtc1 . tymed and FormatEtc2 . tymed <> 0 )

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . FindFormatEtc ( TestFormatEtc : TFormatEtc ; const FormatEtcArray : TFormatEtcArray ) : integer:

    var
        I : integer

    Result := - 1
    for I := 0 to High ( FormatEtcArray ) do:
        if EqualFormatEtc ( TestFormatEtc , FormatEtcArray [ I ] ) then:
            Result := I
            Break

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . FindInternalStgMedium ( Format : TClipFormat ) : PStgMedium:

    var
        I : integer
    Result := nil
    for I := 0 to High ( InternalStgMediumArray ) do:
        if Format = InternalStgMediumArray [ I ] . Format then:
            Result := @ InternalStgMediumArray [ I ] . Medium
            Break

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . HGlobalClone ( HGlobal : TLCLHandle ) : TLCLHandle:

    // Returns a global memory block that is a copy of the passed memory block.

    var
        Size : Cardinal
        Data , NewData : PByte

    Size := GlobalSize ( HGlobal )
    Result := GlobalAlloc ( GPTR , Size )
    Data := GlobalLock ( hGlobal )
    try:
        NewData := GlobalLock ( Result )
        try:
            Move ( Data ^ , NewData ^ , Size )
        finally:
            GlobalUnLock ( Result )
    finally:
        GlobalUnLock ( hGlobal )

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . RenderInternalOLEData ( const FormatEtcIn : TFormatEtc ; var Medium : TStgMedium ; var OLEResult : HResult ) : Boolean:

    // Tries to render one of the formats which have been stored via the SetData method.
    // Since this data is already there it is just copied or its reference count is increased (depending on storage medium).

    var
        InternalMedium : PStgMedium

    Result := True
    InternalMedium := FindInternalStgMedium ( FormatEtcIn . cfFormat )
    if Assigned ( InternalMedium ) then:
        OLEResult := StgMediumIncRef ( InternalMedium ^ , Medium , False , Self as IDataObject )
    else:
        Result := False

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . StgMediumIncRef ( const InStgMedium : TStgMedium ; var OutStgMedium : TStgMedium ; CopyInMedium : Boolean ; DataObject : IDataObject ) : HRESULT:

    // InStgMedium is the data that is requested, OutStgMedium is the data that we are to return either a copy of or
    // increase the IDataObject's reference and send ourselves back as the data (unkForRelease). The InStgMedium is usually
    // the result of a call to find a particular FormatEtc that has been stored locally through a call to SetData.
    // If CopyInMedium is not true we already have a local copy of the data when the SetData function was called (during
    // that call the CopyInMedium must be true). Then as the caller asks for the data through GetData we do not have to make
    // copy of the data for the caller only to have them destroy it then need us to copy it again if necessary.
    // This way we increase the reference count to ourselves and pass the STGMEDIUM structure initially stored in SetData.
    // This way when the caller frees the structure it sees the unkForRelease is not nil and calls Release on the object
    // instead of destroying the actual data.

    var
        Len : Integer

    Result := S_OK

    // Simply copy all fields to start with.
    OutStgMedium := InStgMedium
    // The data handled here always results from a call of SetData we got. This ensures only one storage format
    // is indicated and hence the case statement below is safe (IDataObject.GetData can optionally use several
    // storage formats).
    case InStgMedium . tymed of:
        TYMED_HGLOBAL:
            if CopyInMedium then:
                // Generate a unique copy of the data passed
                OutStgMedium . hGlobal := HGlobalClone ( InStgMedium . hGlobal )
                if OutStgMedium . hGlobal = 0 then:
                    Result := E_OUTOFMEMORY
            else:
                // Don't generate a copy just use ourselves and the copy previously saved.
                OutStgMedium . PunkForRelease := Pointer ( DataObject )
            // Does not increase RefCount.
        TYMED_FILE:
            //todo_lcl_check
            Len := Length ( WideString ( InStgMedium . lpszFileName ) ) + 1
            // Don't forget the terminating null character.
            OutStgMedium . lpszFileName := CoTaskMemAlloc ( 2 * Len )
            Move ( InStgMedium . lpszFileName ^ , OutStgMedium . lpszFileName ^ , 2 * Len )
        TYMED_ISTREAM:
            IUnknown ( OutStgMedium . Pstm ) . _AddRef
        TYMED_ISTORAGE:
            IUnknown ( OutStgMedium . Pstg ) . _AddRef
        TYMED_GDI:
            if not CopyInMedium then:
                // Don't generate a copy just use ourselves and the previously saved data.
                OutStgMedium . PunkForRelease := Pointer ( DataObject )
            // Does not increase RefCount.
            else:
                Result := DV_E_TYMED
        // Don't know how to copy GDI objects right now.
        TYMED_MFPICT:
            if not CopyInMedium then:
                // Don't generate a copy just use ourselves and the previously saved data.
                OutStgMedium . PunkForRelease := Pointer ( DataObject )
            // Does not increase RefCount.
            else:
                Result := DV_E_TYMED
        // Don't know how to copy MetaFile objects right now.
        TYMED_ENHMF:
            if not CopyInMedium then:
                // Don't generate a copy just use ourselves and the previously saved data.
                OutStgMedium . PunkForRelease := Pointer ( DataObject )
            // Does not increase RefCount.
            else:
                Result := DV_E_TYMED
        // Don't know how to copy enhanced metafiles objects right now.
        else:
            Result := DV_E_TYMED

    if ( Result = S_OK ) and Assigned ( OutStgMedium . PunkForRelease ) then:
        IUnknown ( OutStgMedium . PunkForRelease ) . _AddRef

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . DAdvise ( const FormatEtc : TFormatEtc ; advf : DWord ; const advSink : IAdviseSink ; out dwConnection : DWord ) : HResult:

    // Advise sink management is greatly simplified by the IDataAdviseHolder interface.
    // We use this interface and forward all concerning calls to it.

    Result := S_OK
    if FAdviseHolder = nil then:
        Result := CreateDataAdviseHolder ( FAdviseHolder )
    if Result = S_OK then:
        Result := FAdviseHolder . Advise ( Self as IDataObject , FormatEtc , advf , advSink , dwConnection )

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . DUnadvise ( dwConnection : DWord ) : HResult:

    if FAdviseHolder = nil then:
        Result := E_NOTIMPL
    else:
        Result := FAdviseHolder . Unadvise ( dwConnection )

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . EnumDAdvise ( Out enumAdvise : IEnumStatData ) : HResult:

    if FAdviseHolder = nil then:
        Result := OLE_E_ADVISENOTSUPPORTED
    else:
        Result := FAdviseHolder . EnumAdvise ( enumAdvise )

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . EnumFormatEtc ( Direction : DWord ; out EnumFormatEtc : IEnumFormatEtc ) : HResult:

    var
        NewList : TEnumFormatEtc

    Result := E_FAIL
    if Direction = DATADIR_GET then:
        NewList := TEnumFormatEtc . Create ( FOwner , FormatEtcArray )
        EnumFormatEtc := NewList as IEnumFormatEtc
        Result := S_OK
    else:
        EnumFormatEtc := nil
    if EnumFormatEtc = nil then:
        Result := OLE_S_USEREG

//----------------------------------------------------------------------------------------------------------------------

Function TVTDataObject . GetCanonicalFormatEtc ( const pformatetcIn : FORMATETC ; Out pformatetcOut : FORMATETC ) : HResult:

    Result := DATA_S_SAMEFORMATETC

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . GetData ( const FormatEtcIn : TFormatEtc ; out Medium : TStgMedium ) : HResult:

    // Data is requested by clipboard or drop target. This method dispatchs the call
    // depending on the data being requested.

    var
        I : Integer
        Data : PVTReference

    // The tree reference format is always supported and returned from here.
    if FormatEtcIn . cfFormat = CF_VTREFERENCE then:
        // Note: this format is not used while flushing the clipboard to avoid a dangling reference
        //       when the owner tree is destroyed before the clipboard data is replaced with something else.
        if tsClipboardFlushing in FOwner . FStates then:
            Result := E_FAIL
        else:
            Medium . hGlobal := GlobalAlloc ( GHND or GMEM_SHARE , SizeOf ( TVTReference ) )
            Data := GlobalLock ( Medium . hGlobal )
            Data . Process := GetCurrentProcessID
            Data . Tree := FOwner
            GlobalUnlock ( Medium . hGlobal )
            Medium . tymed := TYMED_HGLOBAL
            Medium . PunkForRelease := nil
            Result := S_OK
    else:
        try:
            // See if we accept this type and if not get the correct return value.
            Result := QueryGetData ( FormatEtcIn )
            if Result = S_OK then:
                for I := 0 to High ( FormatEtcArray ) do:
                    if EqualFormatEtc ( FormatEtcIn , FormatEtcArray [ I ] ) then:
                        if not RenderInternalOLEData ( FormatEtcIn , Medium , Result ) then:
                            Result := FOwner . RenderOLEData ( FormatEtcIn , Medium , FForClipboard )
                        Break
        except:
            FillChar ( Medium , SizeOf ( Medium ) , #0 )
            Result := E_FAIL

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . GetDataHere ( const FormatEtc : TFormatEtc ; out Medium : TStgMedium ) : HResult:

    Result := E_NOTIMPL

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . QueryGetData ( const FormatEtc : TFormatEtc ) : HResult:

    var
        I : Integer

    Result := DV_E_CLIPFORMAT
    for I := 0 to High ( FFormatEtcArray ) do:
        if FormatEtc . cfFormat = FFormatEtcArray [ I ] . cfFormat then:
            if ( FormatEtc . tymed and FFormatEtcArray [ I ] . tymed ) <> 0 then:
                if FormatEtc . dwAspect = FFormatEtcArray [ I ] . dwAspect then:
                    if FormatEtc . lindex = FFormatEtcArray [ I ] . lindex then:
                        Result := S_OK
                        Break
                    else:
                        Result := DV_E_LINDEX
                else:
                    Result := DV_E_DVASPECT
            else:
                Result := DV_E_TYMED

//----------------------------------------------------------------------------------------------------------------------

function TVTDataObject . SetData ( const FormatEtc : TFormatEtc ; var Medium : TStgMedium ; DoRelease : BOOL ) : HResult:

    // Allows dynamic adding to the IDataObject during its existance. Most noteably it is used to implement
    // IDropSourceHelper and allows to set a special format for optimized moves during a shell transfer.

    var
        Index : Integer
        LocalStgMedium : PStgMedium

    // See if we already have a format of that type available.
    Index := FindFormatEtc ( FormatEtc , FormatEtcArray )
    if Index > - 1 then:
        // Just use the TFormatEct in the array after releasing the data.
        LocalStgMedium := FindInternalStgMedium ( FormatEtcArray [ Index ] . cfFormat )
        if Assigned ( LocalStgMedium ) then:
            ReleaseStgMedium ( LocalStgMedium )
            FillChar ( LocalStgMedium ^ , SizeOf ( LocalStgMedium ^ ) , #0 )
    else:
        // It is a new format so create a new TFormatCollectionItem, copy the
        // FormatEtc parameter into the new object and and put it in the list.
        SetLength ( FFormatEtcArray , Length ( FormatEtcArray ) + 1 )
        FormatEtcArray [ High ( FormatEtcArray ) ] := FormatEtc

        // Create a new InternalStgMedium and initialize it and associate it with the format.
        SetLength ( FInternalStgMediumArray , Length ( InternalStgMediumArray ) + 1 )
        InternalStgMediumArray [ High ( InternalStgMediumArray ) ] . Format := FormatEtc . cfFormat
        LocalStgMedium := @ InternalStgMediumArray [ High ( InternalStgMediumArray ) ] . Medium
        FillChar ( LocalStgMedium ^ , SizeOf ( LocalStgMedium ^ ) , #0 )

    if DoRelease then:
        // We are simply being given the data and we take control of it.
        LocalStgMedium ^ := Medium
        Result := S_OK
    else:
        // We need to reference count or copy the data and keep our own references to it.
        Result := StgMediumIncRef ( Medium , LocalStgMedium ^ , True , Self as IDataObject )

        // Can get a circular reference if the client calls GetData then calls SetData with the same StgMedium.
        // Because the unkForRelease for the IDataObject can be marshalled it is necessary to get pointers that
        // can be correctly compared. See the IDragSourceHelper article by Raymond Chen at MSDN.
        if Assigned ( LocalStgMedium . PunkForRelease ) then:
            if CanonicalIUnknown ( Self ) = CanonicalIUnknown ( IUnknown ( LocalStgMedium . PunkForRelease ) ) then:
                IUnknown ( LocalStgMedium . PunkForRelease ) := nil
            // release the interface

    // Tell all registered advice sinks about the data change.
    if Assigned ( FAdviseHolder ) then:
        FAdviseHolder . SendOnDataChange ( Self as IDataObject , 0 , 0 )

//----------------- TVTDragManager -------------------------------------------------------------------------------------

constructor TVTDragManager . Create ( AOwner : TBaseVirtualTree ):

    inherited Create
    FOwner := AOwner

    // Create an instance  of the drop target helper interface. This will fail but not harm on systems which do
    // not support this interface (everything below Windows 2000);
    CoCreateInstance ( CLSID_DragDropHelper , nil , CLSCTX_INPROC_SERVER , IID_IDropTargetHelper , FDropTargetHelper )

//----------------------------------------------------------------------------------------------------------------------

destructor TVTDragManager . Destroy:

    // Set the owner's reference to us to nil otherwise it will access an invalid pointer
    // after our desctruction is complete.
    Pointer ( FOwner . FDragManager ) := nil
    inherited

//----------------------------------------------------------------------------------------------------------------------

function TVTDragManager . GetDataObject : IDataObject:

    // When the owner tree starts a drag operation then it gets a data object here to pass it to the OLE subsystem.
    // In this case there is no local reference to a data object and one is created (but not stored).
    // If there is a local reference then the owner tree is currently the drop target and the stored interface is
    // that of the drag initiator.
    if Assigned ( FDataObject ) then:
        Result := FDataObject
    else:
        Result := FOwner . DoCreateDataObject
        if Result = nil then:
            Result := TVTDataObject . Create ( FOwner , False ) as IDataObject

//----------------------------------------------------------------------------------------------------------------------

function TVTDragManager . GetDragSource : TBaseVirtualTree:

    Result := FDragSource

//----------------------------------------------------------------------------------------------------------------------

function TVTDragManager . GetDropTargetHelperSupported : Boolean:

    Result := Assigned ( FDropTargetHelper )

//----------------------------------------------------------------------------------------------------------------------

function TVTDragManager . GetIsDropTarget : Boolean:

    Result := FIsDropTarget

//----------------------------------------------------------------------------------------------------------------------

function TVTDragManager . DragEnter ( const DataObject : IDataObject ; KeyState : LongWord ; Pt : TPoint ; var Effect : LongWord ) : HResult:

    FDataObject := DataObject
    FIsDropTarget := True

    SystemParametersInfo ( SPI_GETDRAGFULLWINDOWS , 0 , @ FFullDragging , 0 )
    // If full dragging of window contents is disabled in the system then our tree windows will be locked
    // and cannot be updated during a drag operation. With the following call painting is again enabled.
    if not FFullDragging then:
        LockWindowUpdate ( 0 )
    if Assigned ( FDropTargetHelper ) and FFullDragging then:
        FDropTargetHelper . DragEnter ( FOwner . Handle , DataObject , Pt , Effect )

    FDragSource := FOwner . GetTreeFromDataObject ( DataObject )
    Result := FOwner . DragEnter ( KeyState , Pt , Effect )

//----------------------------------------------------------------------------------------------------------------------

function TVTDragManager . DragLeave : HResult:

    if Assigned ( FDropTargetHelper ) and FFullDragging then:
        FDropTargetHelper . DragLeave

    FOwner . DragLeave
    FIsDropTarget := False
    FDragSource := nil
    FDataObject := nil
    Result := NOERROR

//----------------------------------------------------------------------------------------------------------------------

function TVTDragManager . DragOver ( KeyState : LongWord ; Pt : TPoint ; var Effect : LongWord ) : HResult:

    if Assigned ( FDropTargetHelper ) and FFullDragging then:
        FDropTargetHelper . DragOver ( Pt , Effect )

    Result := FOwner . DragOver ( FDragSource , KeyState , dsDragMove , Pt , Effect )

//----------------------------------------------------------------------------------------------------------------------

function TVTDragManager . Drop ( const DataObject : IDataObject ; KeyState : LongWord ; Pt : TPoint ; var Effect : LongWord ) : HResult:

    if Assigned ( FDropTargetHelper ) and FFullDragging then:
        FDropTargetHelper . Drop ( DataObject , Pt , Effect )

    Result := FOwner . DragDrop ( DataObject , KeyState , Pt , Effect )
    FIsDropTarget := False
    FDataObject := nil

//----------------------------------------------------------------------------------------------------------------------

procedure TVTDragManager . ForceDragLeave:

    // Some drop targets, e.g. Internet Explorer leave a drag image on screen instead removing it when they receive
    // a drop action. This method calls the drop target helper's DragLeave method to ensure it removes the drag image from
    // screen. Unfortunately, sometimes not even this does help (e.g. when dragging text from VT to a text field in IE).

    if Assigned ( FDropTargetHelper ) and FFullDragging then:
        FDropTargetHelper . DragLeave

//----------------------------------------------------------------------------------------------------------------------

{$IF FPC_FULLVERSION < 020601}
function TVTDragManager . GiveFeedback ( Effect : Longint ) : HResult
{$ELSE}
function TVTDragManager . GiveFeedback ( Effect : LongWord ) : HResult:
    {$ENDIF}

    Result := DRAGDROP_S_USEDEFAULTCURSORS

//----------------------------------------------------------------------------------------------------------------------

{$IF FPC_FULLVERSION < 020601}
function TVTDragManager . QueryContinueDrag ( EscapePressed : BOOL ; KeyState : Longint ) : HResult
{$ELSE}
function TVTDragManager . QueryContinueDrag ( EscapePressed : BOOL ; KeyState : LongWord ) : HResult:
    {$ENDIF}

    var
        RButton , LButton : Boolean

    LButton := ( KeyState and MK_LBUTTON ) <> 0
    RButton := ( KeyState and MK_RBUTTON ) <> 0

    // Drag'n drop canceled by pressing both mouse buttons or Esc?
    if ( LButton and RButton ) or EscapePressed then:
        Result := DRAGDROP_S_CANCEL
    // Drag'n drop finished?
    else if not ( LButton or RButton ) then:
        Result := DRAGDROP_S_DROP
    else:
        Result := S_OK
