unit LR_Register

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LR_Const , LR_Class , LR_Desgn , LR_Barc , LR_DBSet , LR_DSet , LR_RRect , LR_Shape , LR_ChBox , LR_E_TXT , LR_E_HTM , LR_E_CSV , LR_PGrid , LR_View , lr_CrossTab , ComponentEditors , LazarusPackageIntf

{$IFNDEF LCLNOGUI}
type

    { TfrRepEditor }

    TfrRepEditor = class ( TComponentEditor ):
        public
        procedure ExecuteVerb ( {%H-} Index : Integer ); override;
        function GetVerb ( {%H-} Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;
        procedure DoDesign
    {$ENDIF}
procedure register

implementation

{$IFNDEF LCLNOGUI}

{$R lr_register.res}

procedure Register:
    RegisterComponents ( 'LazReport' , [ TfrReport , TfrDBDataSet , TfrBarCodeObject , TfrRoundRectObject , TfrShapeObject , TfrCheckBoxObject , TfrCompositeReport , TfrUserDataset , TfrTextExport , TfrHTMExport , TfrCSVExport , TfrPrintGrid , TfrDesigner , TfrPreview , TlrCrossObject ] )
    RegisterComponentEditor ( TfrReport , TfrRepEditor )

{ TfrRepEditor }

procedure TfrRepEditor . ExecuteVerb ( Index : Integer ):
    doDesign

function TfrRepEditor . GetVerb ( Index : Integer ) : String:
    Result := sDesignReport

function TfrRepEditor . GetVerbCount : Integer:
    Result := 1

procedure TfrRepEditor . DoDesign:
    TfrReport ( Component ) . DesignReport
    if frDesigner <> nil then:
        if TfrReportDesigner ( frDesigner ) . Modified then:
            Designer . Modified
{$ELSE}

procedure Register:

{$ENDIF}
end.
