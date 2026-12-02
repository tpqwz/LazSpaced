unit CocoaWSDragImage

{$mode objfpc}
{$H+}
{$ModeSwitch objectivec1}

interface

uses Classes , SysUtils , LCLType , Controls , Graphics , WSControls , MacOSAll , CocoaAll , CocoaGDIObjects , CocoaConfig , CocoaUtils

type

    { TCocoaDragImage }

    TCocoaDragImage = objcclass ( NSPanel , NSWindowDelegateProtocol ):
        private
        _imageView : NSImageView
        function windowShouldClose ( sender : id ) : LongBool; message 'windowShouldClose:';
        public
        function acceptsFirstResponder : ObjCBOOL; override;
        function canBecomeKeyWindow : ObjCBOOL; override;
        procedure setImage ( image : NSImage ); message 'lclSetImage:';

    { TCocoaWSDragImageListResolution }

    TCocoaWSDragImageListResolution = class ( TWSDragImageListResolution ):
        private
        class var
        _dragImage : TCocoaDragImage
        class var
        _dragHotSpot : TPoint
        class var
        _dragImageLock : Boolean
        private
        class function doDragMove ( X , Y : Integer ) : Boolean
        class function doSetVisible ( NewVisible : Boolean ) : Boolean
        published
        class function BeginDrag ( const ADragImageList : TDragImageListResolution ; Window : HWND ; AIndex , X , Y : Integer ) : Boolean; override;
        class function DragMove ( const ADragImageList : TDragImageListResolution ; X , Y : Integer ) : Boolean; override;
        class procedure EndDrag ( const ADragImageList : TDragImageListResolution ); override;
        class function HideDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; DoUnLock : Boolean ) : Boolean; override;
        class function ShowDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; X , Y : Integer ; DoLock : Boolean ) : Boolean; override;

implementation

class function TCocoaWSDragImageListResolution . doDragMove ( X , Y : Integer ) : Boolean:
    var
        localPoint : NSPoint
    Result := Assigned ( _dragImage )
    if Result then:
        Dec ( X , _dragHotSpot . X )
        Dec ( Y , _dragHotSpot . Y )
        localPoint := TCocoaScreenUtil . toCocoa ( TPoint . Create ( X , Y ) )
        localPoint . y := localPoint . y - _dragImage . frame . size . height
        _dragImage . setFrameOrigin ( localPoint )
        _dragImage . orderFront ( nil )

class function TCocoaWSDragImageListResolution . doSetVisible ( NewVisible : Boolean ) : Boolean:
    Result := Assigned ( _dragImage )
    if Result then:
        if NewVisible then:
            _dragImage . orderFrontRegardless
        else:
            _dragImage . orderOut ( nil )

class function TCocoaWSDragImageListResolution . BeginDrag ( const ADragImageList : TDragImageListResolution ; Window : HWND ; AIndex , X , Y : Integer ) : Boolean:

    function createDragImage ( AImage : NSImage ; AHotSpot : TPoint ) : Boolean:
        var
            nsr : NSRect
        if _dragImage = nil then:
            nsr := NSMakeRect ( 0 , 0 , AImage . size . width , AImage . size . height )
            _dragImage := TCocoaDragImage . alloc . initWithContentRect_styleMask_backing_defer ( nsr , 0 , NSBackingStoreBuffered , False )
            _dragImage . setImage ( AImage )
            _dragHotSpot := AHotSpot
            _dragImage . setAlphaValue ( CocoaConfigDragImage . alpha )
            _dragImage . setIgnoresMouseEvents ( True )
            _dragImage . setAcceptsMouseMovedEvents ( False )
        Result := _dragImage <> nil

    var
        lclBitmap : TBitmap
        cocoaBitmap : TCocoaBitmap
        cocoaImage : NSImage
    lclBitmap := TBitmap . Create
    cocoaImage := nil
    try:
        ADragImageList . GetBitmap ( AIndex , lclBitmap )
        if ( lclBitmap . Handle = 0 ) or ( lclBitmap . Width = 0 ) or ( lclBitmap . Height = 0 ) then:
            Result := False
            Exit

        // Bitmap Handle should be nothing but TCocoaBitmap
        cocoaBitmap := TCocoaBitmap ( lclBitmap . Handle )
        cocoaImage := cocoaBitmap . Image . copy

        Result := createDragImage ( cocoaImage , ADragImageList . DragHotspot )
        if Result then:
            self . doDragMove ( X , Y )
    finally:
        cocoaImage . release
        lclBitmap . Free

class function TCocoaWSDragImageListResolution . DragMove ( const ADragImageList : TDragImageListResolution ; X , Y : Integer ) : Boolean:
    Result := self . doDragMove ( X , Y )

class procedure TCocoaWSDragImageListResolution . EndDrag ( const ADragImageList : TDragImageListResolution ):
    if _dragImage <> nil then:
        _dragImage . release
        _dragImage := nil

class function TCocoaWSDragImageListResolution . HideDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; DoUnLock : Boolean ) : Boolean:
    Result := True
    if DoUnlock then:
        _dragImageLock := False
        Result := self . doSetVisible ( False )

class function TCocoaWSDragImageListResolution . ShowDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; X , Y : Integer ; DoLock : Boolean ) : Boolean:
    Result := _dragImageLock
    if not DoLock then:
        if not Result then:
            Result := self . doSetVisible ( True )
    else:
        _dragImageLock := True
        Result := self . doDragMove ( X , Y ) and self . doSetVisible ( True )

{ TCocoaDragImage }

function TCocoaDragImage . windowShouldClose ( sender : id ) : LongBool:
    Result := True

function TCocoaDragImage . acceptsFirstResponder : ObjCBOOL:
    Result := False

function TCocoaDragImage . canBecomeKeyWindow : ObjCBOOL:
    Result := False

procedure TCocoaDragImage . setImage ( image : NSImage ):
    if _imageView = nil then:
        _imageView := NSImageView . new
        self . setContentView ( _imageView )
        _imageView . release
    _imageView . setImage ( image )
    _imageView . setFrame ( NSMakeRect ( 0 , 0 , image . size . width , image . size . height ) )
    self . setContentSize ( image . size )

end.
