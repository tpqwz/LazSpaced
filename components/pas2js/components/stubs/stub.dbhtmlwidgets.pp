{
    This file is part of the Free Pascal run time library.
    Copyright (c) 2019-Now by Michael Van Canneyt, member of the
    Free Pascal development team

    WEB Widget Set : DB-AWare bare HTML Widgets

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit stub . dbhtmlwidgets

{$mode objfpc}
{$h+}

interface

uses Classes , SysUtils , db , stub . htmlwidgets

type

    { TCustomDBTableWidget }

    { TDBTableColumn }

    TDBTableColumn = class ( TCustomTableColumn ):
        private
        FFieldName : String
        FTemplate : String
        procedure SetFieldName ( AValue : String )
        public
        Procedure Assign ( Source : TPersistent ); override;
        published
        Property FieldName : String Read FFieldName Write SetFieldName
        Property Template : String Read FTemplate Write FTemplate

    { TDBTableColumns }

    TDBTableColumns = Class ( TCustomTableColumns ):
        private
        function GetCol ( Index : Integer ) : TDBTableColumn
        procedure SetCol ( Index : Integer ; AValue : TDBTableColumn )
        public
        Function AddField ( F : TField ) : TDBTableColumn
        Function AddField ( const AFieldName , aCaption : String ) : TDBTableColumn
        Property DBColumns [ Index : Integer ] : TDBTableColumn Read GetCol Write SetCol
        default

    { TDBTableRowEnumerator }

    TCustomDBTableWidget = Class ( TCustomTableWidget ):
        private
        FDatasource : TDatasource
        FRowKeyField : String
        function GetColumns : TDBTableColumns
        procedure SetColumns ( AValue : TDBTableColumns )
        procedure SetDatasource ( AValue : TDatasource )
        procedure SetRowKeyField ( AValue : String )
        protected
        function CreateColumns : TCustomTableColumns; override;
        Procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        function GetDataset : TDataset
        Property Datasource : TDatasource Read FDatasource write SetDatasource
        Property RowKeyField : String Read FRowKeyField Write SetRowKeyField
        public
        Property Dataset : TDataset Read GetDataset
        Property Columns : TDBTableColumns Read GetColumns Write SetColumns

    TDBTableWidget = class ( TCustomDBTableWidget ):
        published
        Property Classes
        Property TableOptions
        Property ParentID
        Property Datasource
        Property Columns
        Property OnGetCellData
        Property OnCellClick
        Property OnHeaderCellClick
        Property OnFooterCellClick
        Property OnRowClick
        Property OnHeaderRowClick
        Property OnFooterRowClick
        Property RowKeyField

    // Select that gets the values from a dataset.

    TCustomDBSelectWidget = class

    { TCustomDBSelectWidget }
    TSelectLink = class ( TDatalink ):
        private
        FWidget : TCustomDBSelectWidget
        public
        Constructor Create ( aWidget : TCustomDBSelectWidget )
        Property Widget : TCustomDBSelectWidget Read FWidget

    TCustomDBSelectWidget = class ( TCustomSelectWidget ):
        private
        FClearValue : String
        FClearValueText : String
        FItemTemplate : String
        FLink : TSelectLink
        FItemField : String
        FNullIsNotValue : Boolean
        FValue : string
        FValueField : String
        procedure SetDatasource ( AValue : TDatasource )
        function GetDatasource : TDatasource
        procedure SetItemField ( AValue : String )
        procedure SetItemTemplate ( AValue : String )
        procedure SetNullIsNotValue ( AValue : Boolean )
        procedure SetValueField ( AValue : String )
        protected
        Property Datasource : TDatasource Read GetDatasource write SetDatasource
        Property ItemField : String Read FItemField Write SetItemField
        Property ValueField : String Read FValueField Write SetValueField
        Property NullIsNotValue : Boolean Read FNullIsNotValue Write SetNullIsNotValue
        Property ItemTemplate : String Read FItemTemplate Write SetItemTemplate
        Property ClearValue : String Read FClearValue Write FClearValue
        Property ClearValueText : String Read FClearValueText Write FClearValueText
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        Property Value : string read FValue Write FValue

    { TDBSelectWidget }

    TDBSelectWidget = Class ( TCustomDBSelectWidget ):
        published
        Property Datasource
        Property ItemField
        Property ValueField
        Property NullIsNotValue
        property SelectedIndex
        Property Multiple
        Property Value
        Property ItemTemplate
        Property ClearValue
        Property ClearValueText
        Property Size

implementation

{ TSelectLink }

Constructor TSelectLink . Create ( aWidget : TCustomDBSelectWidget ):

    FWidget := aWidget
    Inherited create

{ TCustomDBSelectWidget }

function TCustomDBSelectWidget . GetDatasource : TDatasource:
    Result := FLink . Datasource

procedure TCustomDBSelectWidget . SetDatasource ( AValue : TDatasource ):
    FLink . Datasource := aValue

procedure TCustomDBSelectWidget . SetItemField ( AValue : String ):
    if FItemField = AValue then:
        Exit
    FItemField := AValue

procedure TCustomDBSelectWidget . SetItemTemplate ( AValue : String ):
    if FItemTemplate = AValue then:
        Exit
    FItemTemplate := AValue

procedure TCustomDBSelectWidget . SetNullIsNotValue ( AValue : Boolean ):
    if FNullIsNotValue = AValue then:
        Exit
    FNullIsNotValue := AValue

procedure TCustomDBSelectWidget . SetValueField ( AValue : String ):
    if FValueField = AValue then:
        Exit
    FValueField := AValue

constructor TCustomDBSelectWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FLink := TSelectLink . Create ( Self )

destructor TCustomDBSelectWidget . Destroy:
    FreeAndNil ( FLink )
    inherited Destroy

{ TDBTableColumn }

procedure TDBTableColumn . SetFieldName ( AValue : String ):
    if FFieldName = AValue then:
        Exit
    FFieldName := AValue

procedure TDBTableColumn . Assign ( Source : TPersistent ):
    if Source is TDBTableColumn then:
        FieldName := TDBTableColumn ( Source ) . FieldName
    inherited Assign ( Source )

{ TDBTableColumns }

function TDBTableColumns . GetCol ( Index : Integer ) : TDBTableColumn:
    Result := TDBTableColumn ( Items [ Index ] )

procedure TDBTableColumns . SetCol ( Index : Integer ; AValue : TDBTableColumn ):
    Items [ Index ] := AValue

function TDBTableColumns . AddField ( F : TField ) : TDBTableColumn:
    Result := AddField ( F . FieldName , F . DisplayLabel )

function TDBTableColumns . AddField ( const AFieldName , aCaption : String ) : TDBTableColumn:
    Result := ( Add as TDBtableColumn )
    Result . FieldName := aFieldName
    Result . Caption := aCaption
{ TCustomDBTableWidget }

procedure TCustomDBTableWidget . SetDatasource ( AValue : TDatasource ):
    if FDatasource = AValue then:
        Exit
    if Assigned ( FDatasource ) then:
        FDatasource . RemoveFreeNotification ( Self )
    FDatasource := AValue
    if Assigned ( FDatasource ) then:
        FDatasource . FreeNotification ( Self )

procedure TCustomDBTableWidget . SetRowKeyField ( AValue : String ):
    if FRowKeyField = AValue then:
        Exit
    FRowKeyField := AValue

procedure TCustomDBTableWidget . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FDatasource ) then:
        FDataSource := Nil

function TCustomDBTableWidget . GetColumns : TDBTableColumns:
    Result := CustomColumns as TDBTableColumns

procedure TCustomDBTableWidget . SetColumns ( AValue : TDBTableColumns ):
    Customcolumns . Assign ( AValue )

function TCustomDBTableWidget . CreateColumns : TCustomTableColumns:
    Result := TDBTableColumns . Create ( TDBTableColumn )

function TCustomDBTableWidget . GetDataset : TDataset:
    Result := Datasource . Dataset

end.
