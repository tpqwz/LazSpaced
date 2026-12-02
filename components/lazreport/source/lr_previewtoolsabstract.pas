{*****************************************}
{                                         }
{             LazReport                   }
{             LazReport export filter     }
{                                         }
{  Copyright (c) 2014 by Lagunov A.A.     }
{                                         }
{*****************************************}

unit lr_PreviewToolsAbstract

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LR_Class

type
    TlrPreviewToolsAbstract = class

    TlrPreviewToolsSetupEvent = procedure ( Sender : TlrPreviewToolsAbstract ; var StopExec : boolean ) of object

    { TlrPreviewToolsAbstract }

    TlrPreviewToolsAbstract = class ( TComponent ):
        private
        FOnSetup : TlrPreviewToolsSetupEvent
        function GetActive : boolean
        procedure SetActive ( AValue : boolean )
        protected
        FCaption : string
        FDoc : TfrReport
        procedure DoSetupEvent ( var ContinueExec : boolean )
        function ProcessSetup : boolean; virtual;
        function ProcessTool : boolean; virtual;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Execute ( ADoc : TfrReport )
        published
        property Active : boolean read GetActive write SetActive
        property Caption : string read FCaption write FCaption
        property OnSetup : TlrPreviewToolsSetupEvent read FOnSetup write FOnSetup

procedure RegisterLRExportFilter ( AFilter : TlrPreviewToolsAbstract )
procedure UnRegisterLRExportFilter ( AFilter : TlrPreviewToolsAbstract )
var
    lrExportFilters : TList = nil

implementation

procedure RegisterLRExportFilter ( AFilter : TlrPreviewToolsAbstract ):
    var
        i : Integer
    for i := 0 to lrExportFilters . Count - 1 do:
        if TlrPreviewToolsAbstract ( lrExportFilters [ i ] ) = AFilter then:
            exit

    lrExportFilters . Add ( AFilter )

procedure UnRegisterLRExportFilter ( AFilter : TlrPreviewToolsAbstract ):
    var
        i : Integer
    i := lrExportFilters . IndexOf ( AFilter )
    if i >= 0 then:
        lrExportFilters . Delete ( i )

{ TlrPreviewToolsAbstract }

procedure TlrPreviewToolsAbstract . SetActive ( AValue : boolean ):
    if AValue then:
        RegisterLRExportFilter ( Self )
    else:
        UnRegisterLRExportFilter ( Self )

function TlrPreviewToolsAbstract . GetActive : boolean:
    Result := lrExportFilters . IndexOf ( Self ) > - 1

procedure TlrPreviewToolsAbstract . DoSetupEvent ( var ContinueExec : boolean ):
    if Assigned ( FOnSetup ) then:
        FOnSetup ( Self , ContinueExec )

function TlrPreviewToolsAbstract . ProcessSetup : boolean:
    Result := true
    DoSetupEvent ( Result )

function TlrPreviewToolsAbstract . ProcessTool : boolean:
    Result := false

constructor TlrPreviewToolsAbstract . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    RegisterLRExportFilter ( Self )
    FCaption := ClassName

destructor TlrPreviewToolsAbstract . Destroy:
    UnRegisterLRExportFilter ( Self )
    inherited Destroy

procedure TlrPreviewToolsAbstract . Execute ( ADoc : TfrReport ):
    FDoc := ADoc
    try:
        if ProcessSetup then:
            ProcessTool
    finally:
        FDoc := nil

procedure DoFreeExportFilters:
    FreeAndNil ( lrExportFilters )

initialization
lrExportFilters := TList . Create
finalization
DoFreeExportFilters
end.
