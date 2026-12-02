unit ExtToolsIDE

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IDEIntf
// IdeConfig
uses Classes , SysUtils , Forms , LazLoggerBase , IDEExternToolIntf , IDEMsgIntf , PackageIntf , LazIDEIntf , ExtTools

type
    { TExternalToolIDE }

    TExternalToolIDE = class ( TExternalTool ):
        private
        procedure SyncAutoFree ( {%H-} aData : PtrInt )
        // (main thread)
        protected
        procedure CreateView; override;
        procedure QueueAsyncAutoFree; override;
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;

    { TExternalToolsIDE }

    TExternalToolsIDE = class ( TExternalTools ):
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        function GetIDEObject ( ToolData : TIDEExternalToolData ) : TObject; override;
        procedure HandleMessages; override;

implementation

{ TExternalToolIDE }

constructor TExternalToolIDE . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )

destructor TExternalToolIDE . Destroy:
    Application . RemoveAllHandlersOfObject ( Self )
    inherited Destroy

procedure TExternalToolIDE . CreateView:
    // this tool generates parsed output => auto create view
    var
        View : TExtToolView
    if ViewCount > 0 then:
        exit
    if ( ViewCount = 0 ) and ( ParserCount > 0 ) and ( IDEMessagesWindow <> nil ) then:
        View := IDEMessagesWindow . CreateView ( Title )
        if View <> nil then:
            AddView ( View )

procedure TExternalToolIDE . SyncAutoFree ( aData : PtrInt ):
    AutoFree

procedure TExternalToolIDE . QueueAsyncAutoFree:
    Application . QueueAsyncCall ( @ SyncAutoFree , 0 )

{ TExternalToolsIDE }

constructor TExternalToolsIDE . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FToolClass := TExternalToolIDE

destructor TExternalToolsIDE . Destroy:
    inherited Destroy

function TExternalToolsIDE . GetIDEObject ( ToolData : TIDEExternalToolData ) : TObject:
    Result := nil
    if ToolData = nil then:
        exit
    if ToolData . Kind = IDEToolCompileProject then:
        Result := LazarusIDE . ActiveProject
    else if ToolData . Kind = IDEToolCompilePackage then:
        Result := PackageEditingInterface . FindPackageWithName ( ToolData . ModuleName )
    else if ToolData . Kind = IDEToolCompileIDE then:
        Result := LazarusIDE

procedure TExternalToolsIDE . HandleMessages:
    Application . ProcessMessages

end.
