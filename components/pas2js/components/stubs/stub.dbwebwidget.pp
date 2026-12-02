{
    This file is part of the Free Pascal run time library.
    Copyright (c) 2019-Now by Michael Van Canneyt, member of the
    Free Pascal development team

    WEB Widget Set - DB-Aware widget stubs

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit stub . dbwebwidget

{$mode objfpc}

interface

uses Sysutils , Classes , stub . webwidget , db

type

    { TCustomDBLoopTemplateWidget }
    TDBFieldValueData = Class ( TLoopTemplateValue ):
        Field : TField
    TGetFieldValueEvent = Procedure ( Sender : TObject ; aData : TDBFieldValueData ) of object

    { TDBLoopTemplateGroup }

    TDBLoopTemplateGroup = Class ( TLoopTemplateGroup ):
        private
        FFieldList : String
        public
        Procedure Assign ( Source : TPersistent ); override;
        published
        Property FieldList : String Read FFieldList Write FFieldList

    TDBLoopTemplateValueEvent = Procedure ( Sender : TObject ; aDataset : TDataset ; aValue : TLoopTemplateValue ) of object
    TLoopDatalink = class ( TDataLink )

    TCustomDBLoopTemplateWidget = Class ( TCustomLoopTemplateWidget ):
        private
        FLink : TLoopDatalink
        FOnFormatField : TGetFieldValueEvent
        FOnGetGroupValue : TDBLoopTemplateValueEvent
        function GetDataset : TDataset
        function GetDatasource : TDatasource
        procedure SetDatasource ( AValue : TDatasource )
        protected
        Class Function CreateGroups ( aOwner : TComponent ) : TLoopTemplateGroupList; override;
        protected
        Property Datasource : TDatasource Read GetDatasource Write SetDatasource
        Property OnFormatField : TGetFieldValueEvent Read FOnFormatField Write FOnFormatField
        public
        Constructor create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        Property Dataset : TDataset Read GetDataset
        Property OnGetGroupValue : TDBLoopTemplateValueEvent Read FOnGetGroupValue Write FOnGetGroupValue

    TDBLoopTemplateWidget = Class ( TCustomDBLoopTemplateWidget ):
        published
        Property Groups
        Property HeaderTemplate
        Property ItemTemplate
        Property FooterTemplate
        Property OnGetValue
        Property References
        Property Datasource
        Property OnFormatField
        Property OnGetGroupValue

implementation

{ TCustomDBLoopTemplateWidget }

function TCustomDBLoopTemplateWidget . GetDataset : TDataset:
    if Assigned ( Datasource ) then:
        Result := Datasource . Dataset
    else:
        Result := Nil

function TCustomDBLoopTemplateWidget . GetDatasource : TDatasource:
    Result := FLink . Datasource

procedure TCustomDBLoopTemplateWidget . SetDatasource ( AValue : TDatasource ):
    FLink . Datasource := aValue

class function TCustomDBLoopTemplateWidget . CreateGroups ( aOwner : TComponent ) : TLoopTemplateGroupList:
    Result := TLoopTemplateGroupList . Create ( aOwner , TDBLoopTemplateGroup )

constructor TCustomDBLoopTemplateWidget . create ( aOwner : TComponent ):
    inherited create ( aOwner )
    FLink := TLoopDataLink . Create

destructor TCustomDBLoopTemplateWidget . Destroy:
    FreeAndNil ( FLink )
    inherited Destroy

{ TDBLoopTemplateGroup }

procedure TDBLoopTemplateGroup . Assign ( Source : TPersistent ):

    var
        G : TDBLoopTemplateGroup absolute Source

    if Source is TDBLoopTemplateGroup then:
        FieldList := G . FieldList
    inherited Assign ( Source )

end.
