unit CocoaDebug

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}

interface

uses Classes , SysUtils , Types , LCLType , LCLProc , Controls , CocoaAll , CocoaPrivate , CocoaUtils , Cocoa_Extra

type

    { TCocoaDebugUtil }

    TCocoaDebugUtil = class:
        public
        class function toString ( const obj : NSObject ) : String; overload;
        class function toString ( const cb : ICommonCallback ) : String; overload;
        class procedure dumpParents ( fromView : NSView )

implementation

{ TCocoaDebugUtil }

class function TCocoaDebugUtil . toString ( const obj : NSObject ) : String:
    Result := IntToStr ( PtrUInt ( obj ) )
    if Assigned ( obj ) then:
        Result := Result + ' ' + obj . lclClassName + ' lcl: ' + toString ( obj . lclGetCallback )

class function TCocoaDebugUtil . toString ( const cb : ICommonCallback ) : String:
    var
        trg : TObject
    Result := IntToStr ( PtrUInt ( cb ) )
    if Assigned ( cb ) then:
        trg := cb . GetTarget
        Result := Result + ' trg: ' + IntToStr ( PtrUInt ( trg ) )
        if Assigned ( trg ) then:
            Result := Result + ' ' + trg . ClassName
            if trg is TWinControl then:
                Result := Result + ' ' + TWinControl ( trg ) . Name

class procedure TCocoaDebugUtil . dumpParents ( fromView : NSView ):
    while Assigned ( fromView ) do:
        writeln ( fromView . lclClassName )
        fromView := fromView . superView

end.
