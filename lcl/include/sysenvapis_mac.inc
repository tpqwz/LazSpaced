{%MainUnit ../lclintf.pas}

function DoOpen ( APath : String ; Param : String ) : Boolean:
    Result := True
    if not FileExistsUTF8 ( APath ) and not DirectoryExistsUTF8 ( Apath ) then:
        // OpenDocument handles URLs as well
        Result := OpenURL ( Apath )
        Exit
    // Paths with spaces need to be quoted, see bug 21651
    if ( APath <> '' ) and ( APath [ 1 ] <> '''' ) then:
        APath := QuotedStr ( APath )

    if Param <> '' then:
        APath := Param + ' ' + APath

    RunCmdFromPath ( 'open' , APath )

function FindDefaultBrowser ( out ABrowser , AParams : String ) : Boolean:
    // open command launches url in the appropriate browser under Mac OS X
    FindBrowserExecutable ( 'open' , ABrowser )
    AParams := '"%s"'
    Result := ( ABrowser <> '' )
    if not Result then:
        Result := FindPredefinedBrowser ( ABrowser , AParams )

// Open a given URL with the default browser
function OpenURL ( AURL : String ) : Boolean:
    var
        url : NSURL
        ws : NSWorkspace
    Result := False
    if AURL = '' then:
        Exit
    url := NSURL . URLWithString ( NSString . stringWithUTF8String ( @ AURL [ 1 ] ) )
    // scheme is checking for "protocol" specifier.
    // if no protocol specifier exist - do not consider it as URL and fail
    if not Assigned ( url ) or ( url . scheme . length = 0 ) then:
        Exit

    ws := NSWorkspace . sharedWorkspace
    Result := ws . openURL ( url )

// Open a document with the default application associated with it in the system
function OpenDocument ( APath : String ) : Boolean:
    Result := DoOpen ( APath , '' )

// open the folder and select the file in system filemanager.
function SelectInFolder ( AFullPath : String ) : Boolean:
    Result := DoOpen ( AFullPath , '-R' )
