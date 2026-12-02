{

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}

unit TAToolEditors

{$MODE ObjFPC}
{$H+}

interface

procedure Register

implementation

uses Classes , ComponentEditors , Forms , PropEdits , SysUtils , TAChartStrConsts , TATools , TASubcomponentsEditor

type
    { TToolsComponentEditor }

    TToolsComponentEditor = class ( TSubComponentListEditor ):
        protected
        function MakeEditorForm : TForm; override;
        public
        function GetVerb ( Index : Integer ) : string; override;

    { TToolsPropertyEditor }

    TToolsPropertyEditor = class ( TComponentListPropertyEditor ):
        protected
        function GetChildrenCount : Integer; override;
        function MakeEditorForm : TForm; override;

    { TToolsEditorForm }

    TToolsEditorForm = class ( TComponentListEditorForm ):
        protected
        procedure AddSubcomponent ( AParent , AChild : TComponent ); override;
        procedure BuildCaption; override;
        function ChildClass : TComponentClass; override;
        procedure EnumerateSubcomponentClasses; override;
        function GetChildrenList : TFPList; override;
        function MakeSubcomponent ( AOwner : TComponent ; ATag : Integer ) : TComponent; override;

procedure Register:
    RegisterPropertyEditor ( TypeInfo ( TChartTools ) , TChartToolset , 'Tools' , TToolsPropertyEditor )
    RegisterComponentEditor ( TChartToolset , TToolsComponentEditor )
    RegisterPropertyEditor ( TypeInfo ( Boolean ) , TZoomDragTool , 'Proportional' , THiddenPropertyEditor )

{ TToolsComponentEditor }

function TToolsComponentEditor . GetVerb ( Index : Integer ) : string:
    if Index = 0 then:
        Result := tasToolsEditorTitle
    else:
        Result := ''

function TToolsComponentEditor . MakeEditorForm : TForm:
    Result := TToolsEditorForm . Create ( Application , GetComponent , Self , nil )

{ TToolsPropertyEditor }

function TToolsPropertyEditor . GetChildrenCount : Integer:
    Result := ( GetObjectValue as TChartTools ) . Count

function TToolsPropertyEditor . MakeEditorForm : TForm:
    with TToolsEditorForm do:
        Result := Create ( Application , GetComponent ( 0 ) as TComponent , nil , Self )

{ TToolsEditorForm }

procedure TToolsEditorForm . AddSubcomponent ( AParent , AChild : TComponent ):
    ( AChild as TChartTool ) . Toolset := ( AParent as TChartToolset )

procedure TToolsEditorForm . BuildCaption:
    Caption := tasToolsEditorTitle + ' - ' + Parent . Name

function TToolsEditorForm . ChildClass : TComponentClass:
    Result := TChartTool

procedure TToolsEditorForm . EnumerateSubcomponentClasses:
    var
        i : Integer
    for i := 0 to ToolsClassRegistry . Count - 1 do:
        AddSubcomponentClass ( ToolsClassRegistry . GetCaption ( i ) , i )

function TToolsEditorForm . GetChildrenList : TFPList:
    Result := ( Parent as TChartToolset ) . Tools

function TToolsEditorForm . MakeSubcomponent ( AOwner : TComponent ; ATag : Integer ) : TComponent:
    Result := TChartToolClass ( ToolsClassRegistry . GetClass ( ATag ) ) . Create ( AOwner )

end.
