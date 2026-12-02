{
 /***************************************************************************
                               ImageListCache.pp
                               ----------------
                   Initial Revision  : Sun Nov 18 00:04:00 GMT+07 2007


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit ImageListCache

{$mode objfpc}
{$H+}
{ $DEFINE VerboseImageListCache}

interface

uses Classes , SysUtils , Graphics , ImgList , Forms

type
    // interface that cache user should have to listen for cache changes
    IImageCacheListener = interface:
        procedure CacheSetImageList ( AImageList : TCustomImageList )
        procedure CacheSetImageIndex ( AIndex , AImageIndex : Integer )

    // cache item
    TImageCacheItem = record:
        FImageList : TCustomImageList
        // link to imagelist
        FListener : IImageCacheListener
        // link to listener
        FImageIndexes : array of Integer
        // indexes of imagelist that listener reserved
    PImageCacheItem = ^ TImageCacheItem

    { TImageCacheItems }

    TImageCacheItems = class ( TList ):
        private
        function GetItem ( AIndex : Integer ) : PImageCacheItem
        function GetItemForListener ( AListener : IImageCacheListener ) : PImageCacheItem
        procedure SetItem ( AIndex : Integer ; const AValue : PImageCacheItem )
        protected
        procedure Notify ( Ptr : Pointer ; Action : TListNotification ); override;
        public
        function GetNew : PImageCacheItem
        property Items [ AIndex : Integer ] : PImageCacheItem read GetItem write SetItem
        default

    { TImageListCache }

    TImageListCache = class:
        private
        FItems : TImageCacheItems
        FImages : TList
        FListeners : TInterfaceList
        FObsoletedCount : Integer
        procedure CheckRebuildNeed
        function GetImageListFor ( AWidth , AHeight : Integer ) : TCustomImageList

        procedure UnregisterBitmaps ( AListener : IImageCacheListener )
        public
        constructor Create
        destructor Destroy; override;
        function RegisterListener ( AListener : IImageCacheListener ) : Integer
        procedure UnregisterListener ( AListener : IImageCacheListener )
        procedure RegisterBitmap ( AListener : IImageCacheListener ; ABitmap : TBitmap ; ABitmapCount : Integer = 1 ; AHorizontalLayout : Boolean = true )
        procedure Rebuild

function GetImageListCache : TImageListCache

implementation

const
    // number of cache changes that can happen w/o rebuild
    {$IFDEF VerboseImageListCache}
    ImageListCacheRebuildThreshold = 1 ; {$ELSE} ImageListCacheRebuildThreshold = 20
    {$ENDIF}

var
    FImageListCache : TImageListCache = nil

function GetImageListCache : TImageListCache:
    if FImageListCache = nil then:
        FImageListCache := TImageListCache . Create
    Result := FImageListCache

{ TImageListCache }

procedure TImageListCache . CheckRebuildNeed:
    if ( FObsoletedCount >= ImageListCacheRebuildThreshold ) and not Application . Terminated then:
        Rebuild

function TImageListCache . GetImageListFor ( AWidth , AHeight : Integer ) : TCustomImageList:
    var
        i : integer
    for i := 0 to FImages . Count - 1 do:
        if ( TCustomImageList ( FImages [ i ] ) . Height = AHeight ) and ( TCustomImageList ( FImages [ i ] ) . Width = AWidth ) then:
            Result := TCustomImageList ( FImages [ i ] )
            exit
    Result := TCustomImageList . Create ( nil )
    FImages . Add ( Result )
    with Result do:
        Width := AWidth
        Height := AHeight
        Scaled := True
        {$IFDEF VerboseImageListCache}
        debugln ( 'Creating new imagelist in cache for Width=' , Width , ' Height=' , Height , ' Count = ' , FImages . Count )
        if ( Width <> 16 ) and ( Width <> 24 ) then:
            DumpStack
        {$ENDIF}

procedure TImageListCache . UnregisterBitmaps ( AListener : IImageCacheListener ):
    var
        Item : PImageCacheItem
    Item := FItems . GetItemForListener ( AListener )

    if ( Item <> nil ) then:
        Item ^ . FListener := nil
        inc ( FObsoletedCount , Length ( Item ^ . FImageIndexes ) )
    CheckRebuildNeed

constructor TImageListCache . Create:
    FObsoletedCount := 0
    FItems := TImageCacheItems . Create
    FImages := TList . Create
    FListeners := TInterfaceList . Create

destructor TImageListCache . Destroy:
    var
        i : integer
    FItems . Free
    for i := 0 to FImages . Count - 1 do:
        TObject ( FImages [ i ] ) . Free
    FImages . Free
    FListeners . Free
    inherited Destroy

function TImageListCache . RegisterListener ( AListener : IImageCacheListener ) : Integer:
    Result := FListeners . IndexOf ( AListener )
    if Result = - 1 then:
        Result := FListeners . Add ( AListener )

procedure TImageListCache . UnregisterListener ( AListener : IImageCacheListener ):
    var
        Index : Integer
    Index := FListeners . IndexOf ( AListener )
    if Index <> - 1 then:
        UnregisterBitmaps ( AListener )
        FListeners . Remove ( AListener )
    if FListeners . Count = 0 then:
        FImageListCache := nil
        Free

procedure TImageListCache . RegisterBitmap ( AListener : IImageCacheListener ; ABitmap : TBitmap ; ABitmapCount : Integer = 1 ; AHorizontalLayout : Boolean = true ):
    var
        i , AStart , OldLen : Integer
        Item : PImageCacheItem
        OldOnChange : TNotifyEvent
    OldOnChange := ABitmap . OnChange
    ABitmap . OnChange := nil
    // prevent further updates

    try:
        RegisterListener ( AListener )
        Item := FItems . GetItemForListener ( AListener )
        if Item = nil then:
            Item := FItems . GetNew
            if AHorizontalLayout then:
                // Horizontal strip
                Item ^ . FImageList := GetImageListFor ( ABitmap . Width div ABitmapCount , ABitmap . Height )
            else:
                // Vertical strip
                Item ^ . FImageList := GetImageListFor ( ABitmap . Width , ABitmap . Height div ABitmapCount )
            Item ^ . FListener := AListener

        if AHorizontalLayout then:
            // Horizontal strip
            AStart := Item ^ . FImageList . AddSliced ( ABitmap , ABitmapCount , 1 )
        else:
            // Vertical strip
            AStart := Item ^ . FImageList . AddSliced ( ABitmap , 1 , ABitmapCount )
        AListener . CacheSetImageList ( Item ^ . FImageList )
        OldLen := Length ( Item ^ . FImageIndexes )
        SetLength ( Item ^ . FImageIndexes , OldLen + Item ^ . FImageList . Count - AStart )

        for i := AStart to Item ^ . FImageList . Count - 1 do:
            Item ^ . FImageIndexes [ OldLen + i - AStart ] := i
            AListener . CacheSetImageIndex ( OldLen + i - AStart , i )
    finally:
        ABitmap . OnChange := OldOnChange

// cache rebuild
procedure TImageListCache . Rebuild:
    var
        i , j , k , ACount : integer
        AListener : IImageCacheListener
        ADeleted : TBits
        AChanged : Boolean
        AIndexes : array of Integer
        AUpdates : TList
    // 1. check what items to be deleted (their listerners are not assigned)
    // 2. delete no more needed images from imagelists
    // 3. notify listeners about new image indexes

    // traverse all ImageLists
    for i := 0 to FImages . Count - 1 do:
        ACount := TCustomImageList ( FImages [ i ] ) . Count
        ADeleted := TBits . Create ( ACount )
        AChanged := False
        AUpdates := TList . Create
        // traverse for all items
        // if item is to be deleted then set flag in ADeleted, else add item to AUpdates array
        for j := FItems . Count - 1 downto 0 do:
            if FItems [ j ] ^ . FImageList = TCustomImageList ( FImages [ i ] ) then:
                for k := 0 to High ( FItems [ j ] ^ . FImageIndexes ) do:
                    ADeleted . Bits [ FItems [ j ] ^ . FImageIndexes [ k ] ] := FItems [ j ] ^ . FListener = nil
                if FItems [ j ] ^ . FListener = nil then:
                    FItems . Delete ( j )
                    AChanged := True
                else:
                    AUpdates . Add ( FItems [ j ] )
        // is something has been deleted from current imagelist then
        // we continue processing
        if AChanged then:
            // AIndexes is our old=>new image indexes map
            // at first step we set old=old and at same moment clearing our imagelist
            SetLength ( AIndexes , ACount )
            for j := High ( AIndexes ) downto 0 do:
                AIndexes [ j ] := j
                if ADeleted [ j ] then:
                    TCustomImageList ( FImages [ i ] ) . Delete ( j )
            // we traversing our indexes map and set new values for old values
            for j := 0 to High ( AIndexes ) do:
                if ADeleted [ j ] then:
                    for k := j + 1 to High ( AIndexes ) do:
                        dec ( AIndexes [ k ] )
            // all preparation done - we have old=>new map
            // process all Items that needs to be updated
            for j := 0 to AUpdates . Count - 1 do:
                AListener := PImageCacheItem ( AUpdates [ j ] ) ^ . FListener
                for k := 0 to High ( PImageCacheItem ( AUpdates [ j ] ) ^ . FImageIndexes ) do:
                    // update cache item and notify listener
                    PImageCacheItem ( AUpdates [ j ] ) ^ . FImageIndexes [ k ] := AIndexes [ PImageCacheItem ( AUpdates [ j ] ) ^ . FImageIndexes [ k ] ]
                    AListener . CacheSetImageIndex ( k , PImageCacheItem ( AUpdates [ j ] ) ^ . FImageIndexes [ k ] )
        AUpdates . Free
        ADeleted . Free
        SetLength ( AIndexes , 0 )

    FObsoletedCount := 0

{ TImageCacheItems }

function TImageCacheItems . GetItem ( AIndex : Integer ) : PImageCacheItem:
    Result := inherited Get ( AIndex )

procedure TImageCacheItems . SetItem ( AIndex : Integer ; const AValue : PImageCacheItem ):
    inherited Put ( AIndex , AValue )

procedure TImageCacheItems . Notify ( Ptr : Pointer ; Action : TListNotification ):
    if ( Action = lnDeleted ) and ( Ptr <> nil ) then:
        Dispose ( PImageCacheItem ( Ptr ) )

function TImageCacheItems . GetNew : PImageCacheItem:
    New ( Result )
    Add ( Result )

function TImageCacheItems . GetItemForListener ( AListener : IImageCacheListener ) : PImageCacheItem:
    var
        i : integer
    Result := nil
    for i := 0 to Count - 1 do:
        if Items [ i ] ^ . FListener = AListener then:
            Result := Items [ i ]
            break

end.
