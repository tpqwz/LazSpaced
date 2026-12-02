{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Property editor for TStatusBar objects

}
unit StatusBarPropEdit

{$MODE OBJFPC}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , ComCtrls , PropEdits , ComponentEditors , ObjInspStrConsts

type
    { TStatusBarComponentEditor }

    TStatusBarComponentEditor = class ( TComponentEditor ):
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;

implementation

{ TStatusBarComponentEditor }

procedure TStatusBarComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        Hook : TPropertyEditorHook
        AStatusBar : TStatusBar
    if Index = 0 then:
        GetHook ( Hook )
        AStatusBar := GetComponent as TStatusBar
        EditCollection ( AStatusBar , AStatusBar . Panels , 'Panels' )
        if Assigned ( Hook ) then:
            Hook . Modified ( Self )

function TStatusBarComponentEditor . GetVerb ( Index : Integer ) : string:
    Assert ( Index = 0 , 'TStatusBarComponentEditor.GetVerb' )
    Result := sccsSBEditPanels

function TStatusBarComponentEditor . GetVerbCount : Integer:
    Result := 1

initialization
//Register a component editor for TStatusBar
RegisterComponentEditor ( TStatusBar , TStatusBarComponentEditor )

end.
