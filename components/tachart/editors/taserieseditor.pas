{
 /***************************************************************************
                               TASeriesEditor.pas
                               ----------------
              Component Library Standard Graph Design-time Editors


 ***************************************************************************/

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Alexander Klenin

}
unit TASeriesEditor

{$MODE ObjFPC}
{$H+}

interface

procedure Register

implementation

uses Classes , ComponentEditors , Forms , Menus , PropEdits , SysUtils , TAChartStrConsts , TAGraph , TASubcomponentsEditor

type
    { TSeriesComponentEditor }

    TSeriesComponentEditor = class ( TSubComponentListEditor ):
        protected
        function MakeEditorForm : TForm; override;
        public
        function GetVerb ( Index : Integer ) : string; override;

    { TSeriesPropertyEditor }

    TSeriesPropertyEditor = class ( TComponentListPropertyEditor ):
        protected
        function GetChildrenCount : Integer; override;
        function MakeEditorForm : TForm; override;

    { TSeriesEditorForm }

    TSeriesEditorForm = class ( TComponentListEditorForm ):
        protected
        procedure AddSubcomponent ( AParent , AChild : TComponent ); override;
        procedure BuildCaption; override;
        function ChildClass : TComponentClass; override;
        procedure EnumerateSubcomponentClasses; override;
        function GetChildrenList : TFPList; override;
        function MakeSubcomponent ( AOwner : TComponent ; ATag : Integer ) : TComponent; override;

procedure Register:
    RegisterPropertyEditor ( TypeInfo ( TChartSeriesList ) , TChart , 'Series' , TSeriesPropertyEditor )
    RegisterComponentEditor ( TChart , TSeriesComponentEditor )

{ TSeriesComponentEditor }

function TSeriesComponentEditor . GetVerb ( Index : Integer ) : string:
    case Index of:
        0:
            Result := sesSeriesEditorTitle
        else:
            Result := ''

function TSeriesComponentEditor . MakeEditorForm : TForm:
    Result := TSeriesEditorForm . Create ( Application , GetComponent , Self , nil )

{ TSeriesPropertyEditor }

function TSeriesPropertyEditor . GetChildrenCount : Integer:
    Result := ( GetObjectValue as TChartSeriesList ) . Count

function TSeriesPropertyEditor . MakeEditorForm : TForm:
    with TSeriesEditorForm do:
        Result := Create ( Application , GetComponent ( 0 ) as TComponent , nil , Self )

{ TSeriesEditorForm }

procedure TSeriesEditorForm . AddSubcomponent ( AParent , AChild : TComponent ):
    ( AParent as TChart ) . AddSeries ( AChild as TBasicChartSeries )

procedure TSeriesEditorForm . BuildCaption:
    Caption := sesSeriesEditorTitle + ' - ' + Parent . Name

function TSeriesEditorForm . ChildClass : TComponentClass:
    Result := TBasicChartSeries

procedure TSeriesEditorForm . EnumerateSubcomponentClasses:
    var
        i : Integer
    for i := 0 to SeriesClassRegistry . Count - 1 do:
        AddSubcomponentClass ( SeriesClassRegistry . GetCaption ( i ) , i )

function TSeriesEditorForm . GetChildrenList : TFPList:
    Result := ( Parent as TChart ) . Series . List

function TSeriesEditorForm . MakeSubcomponent ( AOwner : TComponent ; ATag : Integer ) : TComponent:
    Result := TSeriesClass ( SeriesClassRegistry . GetClass ( ATag ) ) . Create ( AOwner )

end.
