{
    This file is part of the Free Pascal run time library.
    Copyright (c) 2019 by Michael Van Canneyt, member of the
    Free Pascal development team

    Simple SQLDBRESTBridge JSON dataset component and connection stubs.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

unit stub . restdataset

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , db , fpJSONDataset , stub . web

type

    { TSQLDBRestConnection }
    // We don't need the actual objects in the IDE.

    TDataRequest = Class ( TObject )
    TRecordUpdateDescriptor = Class ( TObject )

    TRestGetURLEvent = Procedure ( Sender : TComponent ; aRequest : TDataRequest ; Var aURL : String ) of Object
    TRestUpdateURLEvent = Procedure ( Sender : TComponent ; aRequest : TRecordUpdateDescriptor ; Var aURL : String ) of Object
    TSetupHTTPRequestEvent = Procedure ( Sender : TComponent ; aHTTPRequest : TJSXMLHttpRequest ) of Object

    TSQLDBRestConnection = Class ( TComponent ):
        private
        FBaseURL : String
        FConnectionsResourceName : String
        FCustomViewResourceName : String
        FDataProperty : String
        FmetaDataProperty : String
        FMetaDataResourceName : String
        FonGetResources : TNotifyEvent
        FOnGetURL : TRestGetURLEvent
        FOnSetupHTTPRequest : TSetupHTTPRequestEvent
        FOnUpdateURL : TRestUpdateURLEvent
        FPageParam : String
        FPassword : String
        FUserName : String
        function DoStoreDataProp : Boolean
        function DoStoreMetadata : Boolean
        function DoStoreMetadataProp : Boolean
        public
        Constructor Create ( AOwner : TComponent ); override;
        published
        // Property name used to indicate metadata
        Property metaDataProperty : String read FmetaDataProperty Write FmetaDataProperty Stored DoStoreMetadataProp
        // Property name for data array
        Property DataProperty : String read FDataProperty Write FDataProperty Stored DoStoreDataProp
        // Name of the MetaData resource
        Property MetaDataResourceName : String Read FMetaDataResourceName Write FMetaDataResourceName Stored DoStoreMetadata
        // Username for Basic authentication
        Property UserName : String Read FUserName Write FUserName
        // Password for Basic authentication
        Property Password : String Read FPassword Write FPassword
        // Name of the Connections resource
        Property ConnectionsResourceName : String Read FConnectionsResourceName Write FConnectionsResourceName
        // Name of the CustomView resource
        Property CustomViewResourceName : String Read FCustomViewResourceName Write FCustomViewResourceName
        // Name of Callback when resources are retrieved
        Property OnGetResources : TNotifyEvent Read FonGetResources Write FOnGetResources
        // Base URL for the REST resources
        Property BaseURL : String Read FBaseURL Write FBaseURL
        // Name of the paging parameter
        Property PageParam : String Read FPageParam Write FPageParam
        // callback to get the REST GET url
        Property OnGetURL : TRestGetURLEvent Read FOnGetURL Write FOnGetURL
        // callback to get the REST Update/Post url
        Property OnUpdateURL : TRestUpdateURLEvent Read FOnUpdateURL Write FOnUpdateURL
        // Property to perform additional setup
        Property OnSetupHTTPRequest : TSetupHTTPRequestEvent Read FOnSetupHTTPRequest Write FOnSetupHTTPRequest

    { TQueryParam }

    TQueryParam = class ( TParam ):
        private
        FEnabled : Boolean
        public
        Procedure Assign ( Source : TPersistent ); override;
        published
        Property Enabled : Boolean Read FEnabled Write FEnabled

    { TQueryParams }

    TQueryParams = Class ( TParams ):
        private
        function GetP ( aIndex : Integer ) : TQueryParam
        procedure SetP ( aIndex : Integer ; AValue : TQueryParam )
        public
        Property Params [ aIndex : Integer ] : TQueryParam Read GetP Write SetP
        default

    TGetQueryParamsEvent = Procedure ( Sender : TDataset ; IsReadURL : Boolean ; var QueryString : String ) of object

    TUpdateStatus = ( usModified , usInserted , usDeleted )
    TUpdateStatusSet = Set of TUpdateStatus

    TResolveStatus = ( rsUnresolved , rsResolving , rsResolved , rsResolveFailed )
    TResolveStatusSet = Set of TResolveStatus

    TUpdateMode = ( upWhereAll , upWhereChanged , upWhereKeyOnly )
    TResolverResponse = ( rrSkip , rrAbort , rrMerge , rrApply , rrIgnore )
    JSValue = variant

    TResolveInfo = record:
        Data : JSValue
        Status : TUpdateStatus
        ResolveStatus : TResolveStatus
        Error : String
        // Only filled on error.
        BookMark : TBookmark
        _private : JSValue
        // for use by descendents of TDataset
    TResolveInfoArray = Array of TResolveInfo

    // Record so we can extend later on
    TResolveResults = record:
        Records : TResolveInfoArray

    TOnRecordResolveEvent = Procedure ( Sender : TDataset ; info : TResolveInfo ) of object
    TApplyUpdatesEvent = Procedure ( Sender : TDataset ; info : TResolveResults ) of object
    TDatasetLoadFailEvent = procedure ( DataSet : TDataSet ; ID : Integer ; Const ErrorMsg : String ) of object

    { TSQLDBRestDataset }

    TSQLDBRestDataset = Class ( TJSONDataset ):
        private
        FAfterApplyUpdates : TApplyUpdatesEvent
        FAfterRefresh : TDataSetNotifyEvent
        FBeforeApplyUpdates : TDatasetNotifyEvent
        FConnection : TSQLDBRestConnection
        FDatabaseConnection : String
        FOnGetQueryParams : TGetQueryParamsEvent
        FOnLoadFail : TDatasetLoadFailEvent
        FOnRecordResolved : TOnRecordResolveEvent
        FParams : TQueryParams
        FResourceID : String
        FResourceName : String
        FSQL : TStrings
        FAutoApplyUpdates : Boolean
        function CreateQueryParams : TQueryParams
        procedure SetConnection ( AValue : TSQLDBRestConnection )
        procedure SetParams ( AValue : TQueryParams )
        procedure SetSQL ( AValue : TStrings )
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        published
        // Connection to use
        Property Connection : TSQLDBRestConnection Read FConnection Write SetConnection
        // Resource we want to get
        Property ResourceName : String Read FResourceName Write FResourceName
        // SQL to send when using the CustomView resource
        Property SQL : TStrings Read FSQL Write SetSQL
        // Database connection name. Will be prepended to REST resource name.
        property DatabaseConnection : String Read FDatabaseConnection Write FDatabaseConnection
        // Parameters to be used in request
        Property Params : TQueryParams Read FParams Write SetParams
        // Event to adapt parameters when issuing a request
        Property OnGetQueryParams : TGetQueryParamsEvent Read FOnGetQueryParams Write FOnGetQueryParams
        // If set, it will be appended to the URL in a GET operation.
        Property ResourceID : String Read FResourceID Write FResourceID
        // Automatically call ApplyUpdates when a Post/Delete happens.
        Property AutoApplyUpdates : Boolean Read FAutoApplyUpdates Write FAutoApplyUpdates
        // REST  update events
        Property BeforeApplyUpdates : TDatasetNotifyEvent Read FBeforeApplyUpdates Write FBeforeApplyUpdates
        Property AfterApplyUpdates : TApplyUpdatesEvent Read FAfterApplyUpdates Write FAfterApplyUpdates
        property AfterRefresh : TDataSetNotifyEvent read FAfterRefresh write FAfterRefresh
        Property OnRecordResolved : TOnRecordResolveEvent Read FOnRecordResolved Write FOnRecordResolved
        property OnLoadFail : TDatasetLoadFailEvent Read FOnLoadFail Write FOnLoadFail

implementation

const
    DataProp = 'data'
    MetaDataProp = 'metaData'
    MetaDataResource = 'metadata'

    { TQueryParams }

function TQueryParams . GetP ( aIndex : Integer ) : TQueryParam:
    Result := TQueryParam ( Items [ aIndex ] )

procedure TQueryParams . SetP ( aIndex : Integer ; AValue : TQueryParam ):
    Items [ aIndex ] := aValue

{ TQueryParam }

procedure TQueryParam . Assign ( Source : TPersistent ):
    var
        P : TQueryParam absolute Source

    if Source is TQueryParam then:
        FEnabled := P . Enabled
    inherited Assign ( Source )

{ TSQLDBRestDataset }

procedure TSQLDBRestDataset . SetConnection ( AValue : TSQLDBRestConnection ):
    if FConnection = AValue then:
        Exit
    if Assigned ( FConnection ) then:
        FConnection . RemoveFreeNotification ( Self )
    FConnection := AValue
    if Assigned ( FConnection ) then:
        FConnection . FreeNotification ( Self )

procedure TSQLDBRestDataset . SetParams ( AValue : TQueryParams ):
    if FParams = AValue then:
        Exit
    FParams . Assign ( AValue )

procedure TSQLDBRestDataset . SetSQL ( AValue : TStrings ):
    if FSQL = AValue then:
        Exit
    FSQL . Assign ( AValue )

constructor TSQLDBRestDataset . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FSQL := TStringList . Create
    FParams := CreateQueryParams

function TSQLDBRestDataset . CreateQueryParams : TQueryParams:
    Result := TQueryParams . Create ( Self , TQueryParam )

destructor TSQLDBRestDataset . Destroy:
    FreeAndNil ( FParams )
    FreeAndNil ( FSQL )
    inherited Destroy

{ TSQLDBRestConnection }

function TSQLDBRestConnection . DoStoreDataProp : Boolean:
    Result := FDataProperty <> DataProp

function TSQLDBRestConnection . DoStoreMetadata : Boolean:
    Result := FmetaDataProperty <> MetaDataProp

function TSQLDBRestConnection . DoStoreMetadataProp : Boolean:
    Result := FMetaDataResourceName <> MetaDataResource

constructor TSQLDBRestConnection . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FMetaDataResourceName := MetaDataResource
    FmetaDataProperty := MetaDataProp
    FDataProperty := DataProp

end.
