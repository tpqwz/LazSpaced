unit customdrawn_androidproc

{$mode objfpc}
{$H+}

interface

// rtl+ftl
// Android headers
// Custom Drawn Canvas
//
uses Types , Classes , SysUtils , fpimage , fpcanvas , ctypes , jni , IntfGraphics , lazcanvas , GraphType , Controls , Graphics , LCLMessageGlue , WSControls , LCLType , LCLProc , customdrawnproc

function FPColorToAndroidColor ( AValue : TFPColor ) : jint

implementation

// Android color is in the format: Alpha-Red-Green-Blue
// It uses 8-bits per channel. $FF means alpha opaque
// See http://developer.android.com/reference/android/graphics/Color.html
function FPColorToAndroidColor ( AValue : TFPColor ) : jint:
    Result := $FF000000 or ( ( AValue . Blue shr 8 ) and $ff ) or ( AValue . Green and $ff00 ) or ( ( AValue . Red shl 8 ) and $ff0000 )

end.
