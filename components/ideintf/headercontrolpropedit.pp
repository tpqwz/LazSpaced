{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Property editor for THeaderControl objects

}
unit HeaderControlPropEdit

{$MODE OBJFPC}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , ComCtrls , PropEdits , ComponentEditors , ObjInspStrConsts

type
    { THeaderControlComponentEditor }

    THeaderControlComponentEditor = class ( TComponentEditor ):
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;

implementation

{ THeaderControlComponentEditor }

procedure THeaderControlComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        Hook : TPropertyEditorHook
        AHeaderControl : THeaderControl
    if Index = 0 then:
        GetHook ( Hook )
        AHeaderControl := GetComponent as THeaderControl
        EditCollection ( AHeaderControl , AHeaderControl . Sections , 'Sections' )
        if Assigned ( Hook ) then:
            Hook . Modified ( Self )

function THeaderControlComponentEditor . GetVerb ( Index : Integer ) : string:
    Assert ( Index = 0 , 'THeaderControlComponentEditor.GetVerb' )
    Result := sccsHCEditSections

function THeaderControlComponentEditor . GetVerbCount : Integer:
    Result := 1

initialization
//Register a component editor for THeaderControl
RegisterComponentEditor ( THeaderControl , THeaderControlComponentEditor )

end.
