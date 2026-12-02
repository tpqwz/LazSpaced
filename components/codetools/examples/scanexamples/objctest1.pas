unit objctest1

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}

interface

uses Classes , SysUtils

type
    NSSomeObject = objcclass ( NSObject ):
        procedure method_ ( params : Integer ); message 'method:';
        // "message 'classmethod:'" not required, compiler will get this from the parent class
        class procedure classmethod_ ( para : char ); override;

type
    ObjCClassName1 = objcclass:
        private

    ObjCClassName2 = objcclass external name 'ExternalClassName' ( ObjCSuperClassName , ProtocolName ):
        private

    ObjCClassName3 = objcclass external ( ObjCSuperClassName ):
        private

    ObjCClassName4 = objcclass external:
        private

    ObjCClassName5 = objcclass ( ObjCSuperClassName ):
        private

    NSDockTilePlugInProtocol = objcprotocol external name 'NSDockTilePlugIn':
        required
        procedure setDockTile ( dockTile : NSDockTile ); message 'setDockTile:';
        optional
        function dockMenu : NSMenu; message 'dockMenu';

implementation

end.
