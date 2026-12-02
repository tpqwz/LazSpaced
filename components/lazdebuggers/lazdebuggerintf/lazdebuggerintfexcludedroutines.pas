{***************************************************************************
 *                                                                         *
 * This unit is distributed under the LGPL version 2                       *
 *                                                                         *
 * Additionally this unit can be used under any newer version (3 or up)    *
 * of the LGPL                                                             *
 *                                                                         *
 * Users are also granted the same "linking exception" as defined          *
 * for the LCL.                                                            *
 * See the LCL license for details                                         *
 *                                                                         *
 *                                                                         *
 ***************************************************************************
 @author(Martin Friebe)
}
unit LazDebuggerIntfExcludedRoutines

{$mode objfpc}
{$H+}
{$Interfaces CORBA}

interface

uses Classes , fgl , SysUtils , LazDebuggerIntfSynchronizedList

type

    //mfkPathGlob,
    //mfkPathRegEx
    //mfkFilePathGlob,
    TDbgExeProcMatchFileKind = ( mfkFileName , mfkFilePathRegEx )
    //mpkAddress
    //mpkAddressRange
    //mpkSourceLine
    TDbgExeProcMatchNameKind = ( mpkName , mpkRegEx )

    IDbgExeProcSelectorIntf = interface:
        [ '{BAB83BC7-1376-48B3-BB6D-FE7BC5539EB8}' ] function GetFileMatchKind : TDbgExeProcMatchFileKind
        function GetFileMatchValue : String
        function GetNameMatchKind : TDbgExeProcMatchNameKind
        function GetNameMatchValue : TStringArray

    //IDbgExeProcSelectorSyncOriginIntf = interface(IDbgExeProcSelectorIntf) ['{1E0BDA5D-B503-4C7C-9F57-BD4633D0B17E}']
    //  function GetSyncOrigin: IDbgSynchronizedOriginEntryIntf;
    //end;

    IDbgExeProcSelectorListIntf = interface ( IDbgSyncAbleOriginIntf ):
        [ '{24D3B4F5-CB17-4F37-B7B6-347277E5D3FB}' ] function GetEntry ( AnIndex : Integer ) : IDbgExeProcSelectorIntf
        function Count : integer

        property Entries [ AnIndex : integer ] : IDbgExeProcSelectorIntf read GetEntry
        default

    IDbgExcludedRoutinesIntf = interface

    IDbgExcludedRoutinesNotifyHandlerIntf = interface:
        [ '{D92922FA-CBCF-4379-AD9C-1ACFBA34CE9B}' ] procedure DoChanged ( Sender : IDbgExcludedRoutinesIntf )

    IDbgExcludedRoutinesIntf = interface ( IDbgExeProcSelectorListIntf ):
        [ '{6551682A-EBA2-4C84-96C9-BE3077CBBB34}' ] procedure AddNotifyHandler ( AHandler : IDbgExcludedRoutinesNotifyHandlerIntf )
        procedure RemoveNotifyHandler ( AHandler : IDbgExcludedRoutinesNotifyHandlerIntf )

    { TDbgExeProcSelectorTemplate }

    generic TDbgExeProcSelectorTemplate < _Base : TObject > = class ( _Base , IDbgExeProcSelectorIntf ):
        strict private
        FFileMatchKind : TDbgExeProcMatchFileKind
        FFileMatchValue : String
        FNameMatchKind : TDbgExeProcMatchNameKind
        FNameMatchValue : TStringArray
        private
        function GetFileMatchKind : TDbgExeProcMatchFileKind
        function GetFileMatchValue : String
        function GetNameMatchKind : TDbgExeProcMatchNameKind
        function GetNameMatchValue : TStringArray
        procedure SetFileMatchKind ( AValue : TDbgExeProcMatchFileKind )
        procedure SetFileMatchValue ( AValue : String )
        procedure SetNameMatchKind ( AValue : TDbgExeProcMatchNameKind )
        procedure SetNameMatchValue ( AValue : TStringArray )
        protected
        procedure Changed; virtual;
        public
        property FileMatchKind : TDbgExeProcMatchFileKind read GetFileMatchKind write SetFileMatchKind
        property FileMatchValue : String read GetFileMatchValue write SetFileMatchValue
        property NameMatchKind : TDbgExeProcMatchNameKind read GetNameMatchKind write SetNameMatchKind
        property NameMatchValue : TStringArray read GetNameMatchValue write SetNameMatchValue

    { TDbgExeProcSelectorListTemplate }

    generic TDbgExeProcSelectorListTemplate < _BASE : TObject ; _ITM : class > = class ( _BASE ):
        private
        type
            TDbgExeProcSelectorObjectList = specialize TFPGObjectList < _ITM >
        public
        type
            TDbgExeProcSelectorListTemplate_Item = _ITM
        private
        FList : TDbgExeProcSelectorObjectList
        function GetEntry ( AnIndex : integer ) : _ITM
        protected
        //    function GetSynchronizedListIntf: IDbgSynchronizedOriginListIntf; virtual; abstract;
        procedure DoDestroy
        property List : TDbgExeProcSelectorObjectList read FList
        public
        constructor Create
        procedure Clear
        function Count : integer
        property Entries [ AnIndex : integer ] : _ITM read GetEntry
        default

    { TDbgExcludedRoutinesNotifyHandlerTemplate }

    generic TDbgExcludedRoutinesNotifyHandlerTemplate < _Base : TObject > = class ( _Base , IDbgExcludedRoutinesNotifyHandlerIntf ):
        public
        procedure DoChanged ( Sender : IDbgExcludedRoutinesIntf )

    { TDbgExcludedRoutinesTemplate }

    //specialize TRefCountedGeneric<_Base>
    {, IDbgExeProcSelectorListIntf}
    generic TDbgExcludedRoutinesTemplate < _Base : TObject > = class ( _Base ):
        private
        type
            THandlerList = specialize TFPGList < IDbgExcludedRoutinesNotifyHandlerIntf >
        private
        FHandlerList : THandlerList
        protected
        procedure Init
        procedure CallHandlersDoChange ( ASender : IDbgExcludedRoutinesIntf )
        public
        constructor Create
        procedure DoDestroy; inline;
        procedure AddNotifyHandler ( AHandler : IDbgExcludedRoutinesNotifyHandlerIntf )
        procedure RemoveNotifyHandler ( AHandler : IDbgExcludedRoutinesNotifyHandlerIntf )

    { TDbgExeProcSelectorSyncTargetList
    This list can NOT be used as source for another sync-target.
    It does not change the timestamp of any newly added entry. Therefore such
    a timestamp would not be seen by a further sync-target.
    To add this entries will need 2 ChangeStamps, one to compare with their source,
    and one to show if they have been newly added to the list.
    The "newly added" would have to follow the global change-counter to be valid
    for all sync-target lists.
  }

    { TDbgExeProcSelectorSyncTargetgTemplate }

    generic TDbgExeProcSelectorSyncTargetgTemplate < _BASE : TObject > = class ( specialize TDbgExeProcSelectorTemplate < _BASE > , IDbgSynchronizedTargetEntryIntf ):
        private
        FMainEntry : IDbgExeProcSelectorIntf
        FOriginEntry : IDbgExeProcSelectorIntf
        FSyncEntry : IDbgSynchronizedOriginEntryIntf
        protected
        function GetID : QWord
        function HasDeletedOrigin : boolean
        procedure DoDestroy
        public
        constructor Create ( AnOriginEntry : IDbgExeProcSelectorIntf ; ASyncEntry : IDbgSynchronizedOriginEntryIntf ); virtual;
        procedure Update
        property OriginEntry : IDbgExeProcSelectorIntf read FMainEntry
        property SyncEntry : IDbgSynchronizedOriginEntryIntf read FSyncEntry
        property ID : QWord read GetID

    {Base}
    {Item}
    generic TDbgExeProcSelectorSyncTargetListTemplate < _BASE , _ITEM : class > = class ( specialize TDbgExeProcSelectorListTemplate < specialize TDbgSynchronizedListExTemplate < _BASE , IDbgExeProcSelectorListIntf > , specialize TDbgExeProcSelectorSyncTargetgTemplate < _ITEM > > ):
        public
        type
            TDbgExeProcSelectorSyncTargetEntryClass = class of TDbgExeProcSelectorListTemplate_Item
            TDbgExeProcSelectorSyncUpdateAction = ( uaChanged , uaAdded , uaDelete )
        private
        FChangeStamp : QWord
        protected
        procedure BeginUpdatingFrom ( AList : IDbgExeProcSelectorListIntf ; ARemoveAllDangling : boolean ); virtual;
        (* EntryClass MUST return a subclass in which DESTROY calls DoDestroy *)
        procedure EndUpdatingFrom ( AList : IDbgExeProcSelectorListIntf ; ARemoveAllDangling : boolean ); virtual;
        function EntryClass : TDbgExeProcSelectorSyncTargetEntryClass; virtual;
        function GetSyncTargetEntry ( AnIndex : integer ) : IDbgSynchronizedTargetEntryIntf; override;
        procedure AddSyncedEntryFor ( AnOriginIndex : integer ; ASrcList : IDbgExeProcSelectorListIntf ; AnOrigin : IDbgSynchronizedOriginEntryIntf ); override;
        procedure UpdateSyncedEntryAt ( AnOriginIndex , ATargetIndex : integer ; ASrcList : IDbgExeProcSelectorListIntf ; AnOrigin : IDbgSynchronizedOriginEntryIntf ); override;
        procedure DeleteSyncedEntryAt ( AnOriginIndex , ATargetIndex : integer ; ASrcList : IDbgExeProcSelectorListIntf ; AnOrigin : IDbgSynchronizedOriginEntryIntf ); override;
        procedure DoEntryChanged ( AnManagedIndex : Integer ; ANewValue : IDbgExeProcSelectorIntf ; AnAction : TDbgExeProcSelectorSyncUpdateAction ); virtual;
        public
        procedure UpdateFrom ( AList : IDbgExeProcSelectorListIntf ; ARemoveAllDangling : boolean = True )
        procedure RemoveItemsWithDeletedMain
        property ChangeStamp : QWord read FChangeStamp

    TDbgExeProcSelectorSyncTargetList = class ( specialize TDbgExeProcSelectorSyncTargetListTemplate < TObject , TObject > ):
        public
        type
            TDbgExeProcSelectorSyncTargetList_Entry = class ( TDbgExeProcSelectorListTemplate_Item ):
                public
                // call DoDestroy
                destructor Destroy; override;
        private
        FMainList : IDbgExeProcSelectorListIntf
        protected
        procedure SetMainList ( AValue : IDbgExeProcSelectorListIntf )
        function EntryClass : TDbgExeProcSelectorSyncTargetEntryClass; override;
        public
        destructor Destroy; override;
        procedure Update
        procedure UpdateFrom ( AList : IDbgExeProcSelectorListIntf ; ARemoveAllDangling : boolean = True )

        property MainList : IDbgExeProcSelectorListIntf read FMainList write SetMainList

implementation

{ TDbgExeProcSelectorTemplate }

function TDbgExeProcSelectorTemplate . GetFileMatchKind : TDbgExeProcMatchFileKind:
    Result := FFileMatchKind

function TDbgExeProcSelectorTemplate . GetFileMatchValue : String:
    Result := FFileMatchValue

function TDbgExeProcSelectorTemplate . GetNameMatchKind : TDbgExeProcMatchNameKind:
    Result := FNameMatchKind

function TDbgExeProcSelectorTemplate . GetNameMatchValue : TStringArray:
    Result := FNameMatchValue

procedure TDbgExeProcSelectorTemplate . SetFileMatchKind ( AValue : TDbgExeProcMatchFileKind ):
    if FFileMatchKind = AValue then:
        exit
    FFileMatchKind := AValue
    Changed

procedure TDbgExeProcSelectorTemplate . SetFileMatchValue ( AValue : String ):
    if FFileMatchValue = AValue then:
        exit
    FFileMatchValue := AValue
    Changed

procedure TDbgExeProcSelectorTemplate . SetNameMatchKind ( AValue : TDbgExeProcMatchNameKind ):
    if FNameMatchKind = AValue then:
        exit
    FNameMatchKind := AValue
    Changed

procedure TDbgExeProcSelectorTemplate . SetNameMatchValue ( AValue : TStringArray ):
    if FNameMatchValue = AValue then:
        exit
    FNameMatchValue := AValue
    Changed

procedure TDbgExeProcSelectorTemplate . Changed:
    //

{ TDbgExeProcSelectorListTemplate }

function TDbgExeProcSelectorListTemplate . GetEntry ( AnIndex : integer ) : _ITM:
    Result := FList [ AnIndex ]

procedure TDbgExeProcSelectorListTemplate . DoDestroy:
    FList . Free

constructor TDbgExeProcSelectorListTemplate . Create:
    FList := TDbgExeProcSelectorObjectList . Create ( True )
    inherited

procedure TDbgExeProcSelectorListTemplate . Clear:
    FList . Clear

function TDbgExeProcSelectorListTemplate . Count : integer:
    Result := FList . Count

{ TDbgExcludedRoutinesNotifyHandlerTemplate }

procedure TDbgExcludedRoutinesNotifyHandlerTemplate . DoChanged ( Sender : IDbgExcludedRoutinesIntf ):
    //

{ TDbgExcludedRoutinesTemplate }

procedure TDbgExcludedRoutinesTemplate . Init:
    FHandlerList := THandlerList . Create

procedure TDbgExcludedRoutinesTemplate . CallHandlersDoChange ( ASender : IDbgExcludedRoutinesIntf ):
    var
        i : Integer
    for i := 0 to FHandlerList . Count - 1 do:
        FHandlerList [ i ] . DoChanged ( ASender )

constructor TDbgExcludedRoutinesTemplate . Create:
    Init
    inherited

procedure TDbgExcludedRoutinesTemplate . DoDestroy:
    FHandlerList . Destroy
    inherited

procedure TDbgExcludedRoutinesTemplate . AddNotifyHandler ( AHandler : IDbgExcludedRoutinesNotifyHandlerIntf ):
    FHandlerList . Add ( AHandler )

procedure TDbgExcludedRoutinesTemplate . RemoveNotifyHandler ( AHandler : IDbgExcludedRoutinesNotifyHandlerIntf ):
    FHandlerList . Remove ( AHandler )

{ TDbgExeProcSelectorSyncTargetgTemplate }

function TDbgExeProcSelectorSyncTargetgTemplate . GetID : QWord:
    Result := FSyncEntry . ID

function TDbgExeProcSelectorSyncTargetgTemplate . HasDeletedOrigin : boolean:
    Result := FSyncEntry . IsDeleted

constructor TDbgExeProcSelectorSyncTargetgTemplate . Create ( AnOriginEntry : IDbgExeProcSelectorIntf ; ASyncEntry : IDbgSynchronizedOriginEntryIntf ):
    FOriginEntry := AnOriginEntry
    FSyncEntry := ASyncEntry
    FSyncEntry . AddReference

    inherited Create
    Update

procedure TDbgExeProcSelectorSyncTargetgTemplate . DoDestroy:
    FSyncEntry . ReleaseReference
    inherited

procedure TDbgExeProcSelectorSyncTargetgTemplate . Update:
    FileMatchKind := FOriginEntry . GetFileMatchKind
    FileMatchValue := FOriginEntry . GetFileMatchValue
    NameMatchKind := FOriginEntry . GetNameMatchKind
    NameMatchValue := FOriginEntry . GetNameMatchValue

{ TDbgExeProcSelectorSyncTargetListTemplate }

function DoCompareEntries ( const Item1 , Item2 : TDbgExeProcSelectorSyncTargetList . TDbgExeProcSelectorListTemplate_Item ) : Integer:
    if Item1 . GetID < Item2 . GetID then:
        Result := - 1
    else if Item1 . GetID > Item2 . GetID then:
        Result := 1
    else:
        Result := 0

procedure TDbgExeProcSelectorSyncTargetListTemplate . BeginUpdatingFrom ( AList : IDbgExeProcSelectorListIntf ; ARemoveAllDangling : boolean ):
    //

procedure TDbgExeProcSelectorSyncTargetListTemplate . EndUpdatingFrom ( AList : IDbgExeProcSelectorListIntf ; ARemoveAllDangling : boolean ):
    //

procedure TDbgExeProcSelectorSyncTargetListTemplate . RemoveItemsWithDeletedMain:
    RemoveEntriesWithDeletedOrigin ( Count )

function TDbgExeProcSelectorSyncTargetListTemplate . EntryClass : TDbgExeProcSelectorSyncTargetEntryClass:
    Result := TDbgExeProcSelectorListTemplate_Item

procedure TDbgExeProcSelectorSyncTargetListTemplate . AddSyncedEntryFor ( AnOriginIndex : integer ; ASrcList : IDbgExeProcSelectorListIntf ; AnOrigin : IDbgSynchronizedOriginEntryIntf ):
    var
        Src : IDbgExeProcSelectorIntf
        n : Integer
    Src := ASrcList . Entries [ AnOriginIndex ]
    n := FList . Add ( EntryClass . Create ( Src , AnOrigin ) )
    DoEntryChanged ( n , Src , uaAdded )

procedure TDbgExeProcSelectorSyncTargetListTemplate . UpdateSyncedEntryAt ( AnOriginIndex , ATargetIndex : integer ; ASrcList : IDbgExeProcSelectorListIntf ; AnOrigin : IDbgSynchronizedOriginEntryIntf ):
    var
        Src : IDbgExeProcSelectorIntf
    Src := ASrcList . Entries [ AnOriginIndex ]
    DoEntryChanged ( ATargetIndex , Src , uaChanged )
    FList [ ATargetIndex ] . Update

procedure TDbgExeProcSelectorSyncTargetListTemplate . DeleteSyncedEntryAt ( AnOriginIndex , ATargetIndex : integer ; ASrcList : IDbgExeProcSelectorListIntf ; AnOrigin : IDbgSynchronizedOriginEntryIntf ):
    var
        Src : IDbgExeProcSelectorIntf
    Src := ASrcList . Entries [ AnOriginIndex ]
    DoEntryChanged ( ATargetIndex , Src , uaDelete )
    FList . Delete ( ATargetIndex )

function TDbgExeProcSelectorSyncTargetListTemplate . GetSyncTargetEntry ( AnIndex : integer ) : IDbgSynchronizedTargetEntryIntf:
    Result := FList [ AnIndex ]

procedure TDbgExeProcSelectorSyncTargetListTemplate . DoEntryChanged ( AnManagedIndex : Integer ; ANewValue : IDbgExeProcSelectorIntf ; AnAction : TDbgExeProcSelectorSyncUpdateAction ):
    //

procedure TDbgExeProcSelectorSyncTargetListTemplate . UpdateFrom ( AList : IDbgExeProcSelectorListIntf ; ARemoveAllDangling : boolean ):
    if ARemoveAllDangling then:
        RemoveItemsWithDeletedMain
    UpdateListFrom ( AList , AList . Count , FChangeStamp )

procedure TDbgExeProcSelectorSyncTargetList . SetMainList ( AValue : IDbgExeProcSelectorListIntf ):
    var
        SyncList : IDbgSynchronizedOriginListIntf
        i : Integer
    if FMainList = AValue then:
        Exit
    FMainList := AValue
    List . Clear
    SyncList := FMainList . GetSynchronizedListIntf
    for i := 0 to FMainList . Count - 1 do:
        List . Add ( EntryClass . Create ( FMainList [ i ] , SyncList [ i ] ) )
    FChangeStamp := SyncList . ChangeStamp

function TDbgExeProcSelectorSyncTargetList . EntryClass : TDbgExeProcSelectorSyncTargetEntryClass:
    Result := TDbgExeProcSelectorSyncTargetList_Entry

destructor TDbgExeProcSelectorSyncTargetList . Destroy:
    inherited Destroy
    DoDestroy

procedure TDbgExeProcSelectorSyncTargetList . Update:
    List . Sort ( @ DoCompareEntries )
    if FMainList <> nil then:
        UpdateListFrom ( FMainList , FList . Count , FChangeStamp )

procedure TDbgExeProcSelectorSyncTargetList . UpdateFrom ( AList : IDbgExeProcSelectorListIntf ; ARemoveAllDangling : boolean ):
    List . Sort ( @ DoCompareEntries )
    inherited UpdateFrom ( AList , ARemoveAllDangling )

{ TDbgExeProcSelectorSyncTargetList.TDbgExeProcSelectorSyncTargetList_Entry }

destructor TDbgExeProcSelectorSyncTargetList . TDbgExeProcSelectorSyncTargetList_Entry . Destroy:
    inherited Destroy
    DoDestroy

end.
