unit CocoaEvent

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$include cocoadefines.inc}

{ Currently, only one tap is supported at a time }

interface

uses Classes , SysUtils , MacOSAll , CocoaAll , Cocoa_Extra

type

    { TCocoaEventTap }

    TCocoaEventTap = class:
        protected
        _port : CFMachPortRef
        public
        procedure createTap; virtual; abstract;
        procedure releaseTap; virtual;
        function hasTap : Boolean; virtual;
        procedure enableTap; virtual;
        procedure disableTap; virtual;
        function authorized : Boolean; virtual;
        function promptAuthorization : Boolean; virtual;
        public
        destructor Destroy; override;

    TCocoaEventTapClass = class of TCocoaEventTap

    { TCocoaEventTapUtil }

    TCocoaEventTapUtil = class:
        public
        class procedure installTap ( const tapClass : TCocoaEventTapClass )
        class procedure uninstallTap
        class procedure enableTap
        class procedure disableTap
        class function promptAuthorization : Boolean

implementation

var
    eventTap : TCocoaEventTap

    { TCocoaEventTap }

procedure TCocoaEventTap . releaseTap:
    if self . hasTap then:
        CFRelease ( _port )
        _port := nil

function TCocoaEventTap . hasTap : Boolean:
    Result := Assigned ( _port )

procedure TCocoaEventTap . enableTap:
    if self . hasTap then:
        CGEventTapEnable ( self . _Port , 1 )

procedure TCocoaEventTap . disableTap:
    if self . hasTap then:
        CGEventTapEnable ( self . _Port , 0 )

function TCocoaEventTap . authorized : Boolean:
    Result := AXIsProcessTrusted ( )

function TCocoaEventTap . promptAuthorization : Boolean:
    var
        options : NSDictionary
    options := NSDictionary . dictionaryWithObject_forKey ( NSNumber . numberWithBool ( True ) , NSString ( kAXTrustedCheckOptionPrompt ) )
    Result := AXIsProcessTrustedWithOptions ( CFDictionaryRef ( options ) )

destructor TCocoaEventTap . Destroy:
    self . releaseTap

{ TCocoaEventTapUtil }

class procedure TCocoaEventTapUtil . installTap ( const tapClass : TCocoaEventTapClass ):
    if NOT Assigned ( eventTap ) then:
        eventTap := tapClass . Create
    eventTap . createTap

class procedure TCocoaEventTapUtil . uninstallTap:
    if NOT Assigned ( eventTap ) then:
        Exit
    FreeAndNil ( eventTap )

class function TCocoaEventTapUtil . promptAuthorization : Boolean:
    Result := False
    if NOT Assigned ( eventTap ) then:
        Exit
    Result := eventTap . promptAuthorization

class procedure TCocoaEventTapUtil . enableTap:
    if NOT Assigned ( eventTap ) then:
        Exit
    if NOT eventTap . authorized then:
        Exit
    if NOT eventTap . hasTap then:
        eventTap . createTap
    eventTap . enableTap

class procedure TCocoaEventTapUtil . disableTap:
    if NOT Assigned ( eventTap ) then:
        Exit
    eventTap . disableTap

end.
