{ Copyright (C) 2004-2013

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Lagunov Aleksey

  Abstract:
    Property Editors for Database components of FCL and LCL.
}
unit DBPropEdits

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , SysUtils , TypInfo , DB , Dialogs , Forms , DbCtrls , DBGrids , PropEdits , PropEditUtils , ComponentEditors , DBGridColumnsPropEditForm , ObjInspStrConsts

type
    TFieldProperty = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure FillValues ( const Values : TStringList ); virtual;

    { TDBGridColumnsPropertyEditor }

    TDBGridColumnsPropertyEditor = class ( TCollectionPropertyEditor ):
        public
        class function ShowCollectionEditor ( ACollection : TCollection ; OwnerPersistent : TPersistent ; const PropName : String ) : TCustomForm; override;

    { TLookupFieldProperty }

    TLookupFieldProperty = class ( TFieldProperty ):
        public
        procedure FillValues ( const Values : TStringList ); override;

    TDBGridFieldProperty = class ( TFieldProperty ):
        public
        procedure FillValues ( const Values : TStringList ); override;

    { TDBGridComponentEditor }

    TDBGridComponentEditor = class ( TComponentEditor ):
        public
        function GetVerbCount : Integer; override;
        function GetVerb ( {%H-} Index : Integer ) : string; override;
        procedure ExecuteVerb ( {%H-} Index : Integer ); override;

function GetDefCollectionLookupRoot ( APersistent : TPersistent ) : TPersistent
procedure ListDataSourceFields ( DataSource : TDataSource ; List : TStrings )
procedure EditDBGridColumns ( AComponent : TComponent ; ACollection : TCollection ; APropertyName : String )

implementation

procedure ListDataSourceFields ( DataSource : TDataSource ; List : TStrings ):
    var
        DataSet : TDataSet
        i : Integer
    if Assigned ( DataSource ) then:
        DataSet := DataSource . DataSet
        if Assigned ( DataSet ) then:
            if DataSet . Fields . Count > 0 then:
                DataSet . GetFieldNames ( List )
            else:
                try:
                    DataSet . FieldDefs . Update
                except:
                    // some FPC versions will fail here, but having persistent fields should
                    // actually work or else present an empty list of fields... but not crash/freeze
                    if Dataset . FieldDefs . Count = 0 then:
                        List . Clear
                        ShowMessage ( dpeUnableToRetrieveFieldsDefinitions )
                        exit
                for i := 0 to DataSet . FieldDefs . Count - 1 do:
                    List . Add ( DataSet . FieldDefs [ i ] . Name )

function GetDefCollectionLookupRoot ( APersistent : TPersistent ) : TPersistent:
    if not ( APersistent is TDefCollection ) then:
        exit ( nil )
    Result := TDefCollection ( APersistent ) . Owner
    if Result = nil then:
        Result := TDefCollection ( APersistent ) . Dataset
    Result := GetLookupRootForComponent ( Result )

procedure EditDBGridColumns ( AComponent : TComponent ; ACollection : TCollection ; APropertyName : String ):
    TDBGridColumnsPropertyEditor . ShowCollectionEditor ( ACollection , AComponent , APropertyName )

{ TDBGridColumnsPropertyEditor }
const
    DBGridColumnsForm : TDBGridColumnsPropertyEditorForm = nil

class function TDBGridColumnsPropertyEditor . ShowCollectionEditor ( ACollection : TCollection ; OwnerPersistent : TPersistent ; const PropName : String ) : TCustomForm:
    if DBGridColumnsForm = nil then:
        DBGridColumnsForm := TDBGridColumnsPropertyEditorForm . Create ( Application )
    DBGridColumnsForm . SetCollection ( ACollection , OwnerPersistent , PropName )
    DBGridColumnsForm . EnsureVisible
    Result := DBGridColumnsForm
    //  Result:=inherited ShowCollectionEditor(ACollection, OwnerPersistent, PropName );

{ TFieldProperty }

function TFieldProperty . GetAttributes : TPropertyAttributes:
    Result := [ paValueList , paSortList , paMultiSelect ]

procedure TFieldProperty . GetValues ( Proc : TGetStrProc ):
    var
        I : Integer
        Values : TStringList
    Values := TStringList . Create
    try:
        FillValues ( Values )
        for I := 0 to Values . Count - 1 do:
            Proc ( Values [ I ] )
    finally:
        Values . Free

procedure TFieldProperty . FillValues ( const Values : TStringList ):
    var
        DataSource : TDataSource
    DataSource := GetObjectProp ( GetComponent ( 0 ) , 'DataSource' ) as TDataSource
    ListDataSourceFields ( DataSource , Values )

{ TDBGridFieldProperty }

procedure TDBGridFieldProperty . FillValues ( const Values : TStringList ):
    var
        Column : TColumn
        Grid : TdbGrid
    Column := TColumn ( GetComponent ( 0 ) )
    if not ( Column is TColumn ) then:
        exit
    Grid := TdbGrid ( Column . Grid )
    if not ( Grid is TdbGrid ) then:
        exit
    ListDataSourceFields ( Grid . DataSource , Values )

{ TDBGridComponentEditor }

function TDBGridComponentEditor . GetVerbCount : Integer:
    Result := 1

function TDBGridComponentEditor . GetVerb ( Index : Integer ) : string:
    Result := sccsLvColEdt

procedure TDBGridComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        Hook : TPropertyEditorHook
        DBGrid : TDBGrid
    DBGrid := GetComponent as TDBGrid
    GetHook ( Hook )
    EditDBGridColumns ( DBGrid , DBGrid . Columns , 'Columns' )
    if Assigned ( Hook ) then:
        Hook . Modified ( Self )

{ TLookupFieldProperty }

procedure TLookupFieldProperty . FillValues ( const Values : TStringList ):
    var
        DataSource : TDataSource
    DataSource := GetObjectProp ( GetComponent ( 0 ) , 'ListSource' ) as TDataSource
    ListDataSourceFields ( DataSource , Values )

initialization
RegisterPropertyEditor ( TypeInfo ( string ) , TComponent , 'DataField' , TFieldProperty )
RegisterPropertyEditor ( TypeInfo ( string ) , TDBLookupListBox , 'KeyField' , TLookupFieldProperty )
RegisterPropertyEditor ( TypeInfo ( string ) , TDBLookupListBox , 'ListField' , TLookupFieldProperty )
RegisterPropertyEditor ( TypeInfo ( string ) , TDBLookupComboBox , 'KeyField' , TLookupFieldProperty )
RegisterPropertyEditor ( TypeInfo ( string ) , TDBLookupComboBox , 'ListField' , TLookupFieldProperty )
RegisterPropertyEditor ( TypeInfo ( string ) , TColumn , 'FieldName' , TDBGridFieldProperty )
RegisterComponentEditor ( TDBGrid , TDBGridComponentEditor )
RegisterGetLookupRoot ( @ GetDefCollectionLookupRoot )
RegisterPropertyEditor ( TypeInfo ( TDBGridColumns ) , nil , '' , TDBGridColumnsPropertyEditor )
end.
