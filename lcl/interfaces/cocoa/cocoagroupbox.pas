unit CocoaGroupBox

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$include cocoadefines.inc}

interface

uses Classes , SysUtils , MacOSAll , CocoaAll , CocoaPrivate , CocoaUtils

type

    { TCocoaGroupBox }

    TCocoaGroupBox = objcclass ( NSBox ):
        public
        callback : ICommonCallback
        function acceptsFirstResponder : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        function lclClientFrame : TRect; override;
        function lclContentView : NSView; override;
        function lclGetFrameToLayoutDelta : TRect; override;

implementation

{ TCocoaGroupBox }

function TCocoaGroupBox . lclClientFrame : TRect:
    var
        v : NSView
    v := contentView
    if not Assigned ( v ) then:
        Result := inherited lclClientFrame
    else if v . isFlipped then:
        Result := TCocoaTypeUtil . toRect ( v . frame )
    else:
        Result := TCocoaTypeUtil . toRect ( v . frame , self . frame . size . height )

function TCocoaGroupBox . lclContentView : NSView:
    Result := NSView ( contentView )

function TCocoaGroupBox . lclGetFrameToLayoutDelta : TRect:
    Result . Left := 3
    Result . Right := - 3
    Result . Top := 0
    Result . Bottom := - 4

function TCocoaGroupBox . acceptsFirstResponder : LCLObjCBoolean:
    Result := True

function TCocoaGroupBox . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaGroupBox . lclClearCallback:
    callback := nil

end.
