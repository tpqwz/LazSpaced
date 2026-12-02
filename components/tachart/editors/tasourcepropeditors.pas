unit TASourcePropEditors

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , PropEdits

type
    TDataPointsPropertyEditor = class ( TPropertyEditor ):
        public
        procedure Edit; override;
        function GetAttributes : TPropertyAttributes; override;
        function GetValue : AnsiString; override;

procedure Register

implementation

uses Controls , TASources , TADataPointsEditor

procedure Register:
    RegisterPropertyEditor ( TypeInfo ( TStrings ) , TListChartSource , 'DataPoints' , TDataPointsPropertyEditor )

{ TDataPointsPropertyEditor }

procedure TDataPointsPropertyEditor . Edit:
    if DataPointsEditor ( GetComponent ( 0 ) as TListChartSource ) then:
        Modified

function TDataPointsPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paDialog , paMultiSelect , paReadOnly , paRevertable ]

function TDataPointsPropertyEditor . GetValue : AnsiString:
    Result := ( GetObjectValue as TStrings ) . Text

end.
