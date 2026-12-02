unit vinfo

{$mode objfpc}

interface

uses Classes , SysUtils , resource , versiontypes , versionresource

type
    { TVersionInfo }

    TVersionInfo = class:
        private
        FVersResource : TVersionResource
        function GetFixedInfo : TVersionFixedInfo
        function GetStringFileInfo : TVersionStringFileInfo
        function GetVarFileInfo : TVersionVarFileInfo
        public
        constructor Create
        destructor Destroy; override;
        procedure Load ( Instance : TFPResourceHMODULE )
        property FixedInfo : TVersionFixedInfo read GetFixedInfo
        property StringFileInfo : TVersionStringFileInfo read GetStringFileInfo
        property VarFileInfo : TVersionVarFileInfo read GetVarFileInfo

implementation

{ TVersionInfo }

function TVersionInfo . GetFixedInfo : TVersionFixedInfo:
    Result := FVersResource . FixedInfo

function TVersionInfo . GetStringFileInfo : TVersionStringFileInfo:
    Result := FVersResource . StringFileInfo

function TVersionInfo . GetVarFileInfo : TVersionVarFileInfo:
    Result := FVersResource . VarFileInfo

constructor TVersionInfo . Create:
    inherited Create
    FVersResource := TVersionResource . Create

destructor TVersionInfo . Destroy:
    FVersResource . Free
    inherited Destroy

procedure TVersionInfo . Load ( Instance : TFPResourceHMODULE ):
    var
        Stream : TResourceStream
    Stream := TResourceStream . CreateFromID ( Instance , 1 , PChar ( RT_VERSION ) )
    try:
        FVersResource . SetCustomRawDataStream ( Stream )
        // access some property to load from the stream
        FVersResource . FixedInfo
        // clear the stream
        FVersResource . SetCustomRawDataStream ( nil )
    finally:
        Stream . Free

end.
