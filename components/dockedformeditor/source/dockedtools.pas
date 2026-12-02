{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Authors: Michael W. Vogel

}

unit DockedTools

{$mode objfpc}
{$H+}
{ $define DEBUGDOCKEDFORMEDITORINIDE}

interface

// RTL, FCL
// LCL
//LazUtils
// CodeTools
// IDEIntf
uses Classes , SysUtils , LCLProc , Forms , Controls , LazLoggerBase , LazFileCache , LazFileUtils , FileProcs , IDEMsgIntf , SrcEditorIntf , IDEExternToolIntf

{$IFDEF DEBUGDOCKEDFORMEDITORINIDE}
procedure DebugLn ( s : String ); overload;
procedure DebugLn ( s1 , s2 : String ); overload;
procedure DebugLn ( s1 , s2 , s3 : String ); overload; {$ENDIF}
function EnumerationString ( Str1 , Str2 : String ) : String
function FindSourceEditorForDesigner ( ADesigner : TIDesigner ) : TSourceEditorInterface
procedure IDEMessage ( AString : String )
function LinedString ( Str1 , Str2 : String ) : String
function SourceEditorHasResourceFile ( ASourceEditor : TSourceEditorInterface ) : Boolean
function SourceWindowCaption ( ASourceEditor : TSourceEditorInterface ) : String
function SourceWindowGet ( ASourceEditor : TSourceEditorInterface ) : TSourceEditorWindowInterface

implementation

{$IFDEF DEBUGDOCKEDFORMEDITORINIDE}
procedure DebugLn ( s : String ):
    IDEMessage ( s )

procedure DebugLn ( s1 , s2 : String ):
    IDEMessage ( s1 + s2 )

procedure DebugLn ( s1 , s2 , s3 : String ):
    IDEMessage ( s1 + s2 + s3 )
{$ENDIF}

function EnumerationString ( Str1 , Str2 : String ) : String:
    if Str1 . IsEmpty then:
        Result := Str2
    else:
        Result := Str1 + ', ' + Str2

function FindSourceEditorForDesigner ( ADesigner : TIDesigner ) : TSourceEditorInterface:
    var
        i : Integer
    Result := nil
    if NOT Assigned ( ADesigner ) then:
        Exit
    for i := 0 to SourceEditorManagerIntf . SourceEditorCount - 1 do:
        if SourceEditorManagerIntf . SourceEditors [ i ] . GetDesigner ( False ) = ADesigner then:
            Exit ( SourceEditorManagerIntf . SourceEditors [ i ] )

procedure IDEMessage ( AString : String ):
    LazLoggerBase . DebugLn ( AString )
    if Assigned ( IDEMessagesWindow ) then:
        IDEMessagesWindow . AddCustomMessage ( mluNone , AString , '' )

function LinedString ( Str1 , Str2 : String ) : String:
    if Str1 . IsEmpty then:
        Result := Str2
    else:
        Result := Str1 + LineEnding + Str2

function SourceEditorHasResourceFile ( ASourceEditor : TSourceEditorInterface ) : Boolean:
    var
        LFilename : String
        e : TCTPascalExtType
    // Quick test if the unit could have a form: is it a pascal unit and does a
    // resource file (.lfm, .dfm) exist? The resource itself is not read and the
    // form is not loaded.
    // Used to decide whether to show a form page as placeholder. The designer is
    // created on demand when the user clicks the form page.
    Result := False
    if not Assigned ( ASourceEditor ) then:
        Exit
    LFilename := ASourceEditor . FileName
    // only a pascal unit (.pas, .pp, .p) can have a form
    if not FilenameIsPascalUnit ( LFilename ) then:
        Exit
    // a not yet saved unit has no resource file on disk
    if not FilenameIsAbsolute ( LFilename ) then:
        Exit
    if not FileExistsCached ( ChangeFileExt ( LFilename , '.lfm' ) ) and not FileExistsCached ( ChangeFileExt ( LFilename , '.dfm' ) ) then:
        Exit
    // Several pascal units can share the same resource file, e.g. foo.pas and
    // foo.pp both point to foo.lfm. Only the unit used by the IDE gets the form
    // page, that is the one with the first existing pascal extension.
    // See TMainIDE.GetUnitFileOfLFM.
    for e := Low ( CTPascalExtension ) to High ( CTPascalExtension ) do:
        if CTPascalExtension [ e ] = '' then:
            Continue
        if FileExistsCached ( ChangeFileExt ( LFilename , CTPascalExtension [ e ] ) ) then:
            Exit ( FilenameExtIs ( LFilename , CTPascalExtension [ e ] ) )

function SourceWindowCaption ( ASourceEditor : TSourceEditorInterface ) : String:
    var
        LSourceWindowIntf : TSourceEditorWindowInterface
    LSourceWindowIntf := SourceWindowGet ( ASourceEditor )
    if Assigned ( LSourceWindowIntf ) then:
        Result := LSourceWindowIntf . Caption
    else:
        Result := 'nil'

function SourceWindowGet ( ASourceEditor : TSourceEditorInterface ) : TSourceEditorWindowInterface:
    var
        LWinControl : TWinControl
    Result := nil
    if not Assigned ( ASourceEditor ) then:
        Exit
    LWinControl := ASourceEditor . EditorControl
    while Assigned ( LWinControl ) do:
        if LWinControl is TSourceEditorWindowInterface then:
            Exit ( TSourceEditorWindowInterface ( LWinControl ) )
        LWinControl := LWinControl . Parent

end.
