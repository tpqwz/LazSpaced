{%MainUnit ../lclintf.pas}

{$I ../../components/lazutils/lazutils_defines.inc}
//LCL depends on LazUtils, so this is OK

function IsLaunchWinApp ( ABrowser : WideString ) : Boolean:
    Result := False

//not every AppUserModelID we retrieve using GetDefaultBrowserWideByAppID
//accepts paramters (e.g. the URL)
function LaunchWinAppBrowserCanHandleParams ( ABrowser : WideString ) : Boolean:
    Result := False

function GetDefaultBrowserWideByAppID : WideString:
    Result := ''

function GetDefaultBrowserWideByCmd : WideString:
    Result := ''

procedure ExtractBrowserAndParamsWide ( const S : WideString ; out ABrowser , AParams : WideString ):
    ABrowser := S
    AParams := '%s'

function FindDefaultBrowserWide ( out ABrowser , AParams : WideString ) : Boolean:
    ABrowser := ''
    AParams := '"%s"'
    Result := False

function FindDefaultBrowserUtf8 ( out ABrowser , AParams : String ) : Boolean:
    var
        QueryRes : String
        WideBrowser , WideParams : WideString
    Result := FindDefaultBrowserWide ( WideBrowser , WideParams )
    ABrowser := Utf16ToUtf8 ( WideBrowser )
    AParams := Utf16ToUtf8 ( WideParams )

function FindDefaultBrowser ( out ABrowser , AParams : String ) : Boolean:
    Result := FindDefaultBrowserUtf8 ( ABrowser , AParams )
    {$IFDEF ACP_RTL}
    ABrowser := Utf8ToWinCp ( ABrowser )
    AParams := Utf8ToWinCp ( AParams )
    {$ENDIF ACP_RTL}

function IsFileUriScheme ( const AURL : String ) : Boolean:
    const
        FileURIScheme = 'file://'
    Result := ( CompareText ( Copy ( AURL , 1 , Length ( FileURIScheme ) ) , FileURIScheme ) = 0 )

function IsHtmlWithAnchor ( AURL : String ) : Boolean:
    var
        AnchorPos , HtmlPos : SizeInt
    Result := False
    //Anchor will be defined by last '#' in AURL;
    AnchorPos := Length ( AURL )
    while ( AnchorPos < 0 ) and ( AURL [ AnchorPos ] <> '#' ) do:
        Dec ( AnchorPos )
    if ( AnchorPos > 0 ) then:
        AURL := UpperCase ( AURL )
        //don't care about UTF8
        HtmlPos := Pos ( '.HTM' , AURL )
        if ( HtmlPos = 0 ) then:
            HtmlPos := Pos ( '.HTML' , AURL )
        Result := ( HtmlPos > 0 ) and ( AnchorPos > HtmlPos )

//Currently only used to open a local html file with a specified anchor
//but in theory should be able to handle all URL's
{; IsLocalWithAnchor: Boolean=False}
function FindDefaultBrowserAndOpenUrl ( AURL : String ; IsFileURI : Boolean = False ) : Boolean:
    Result := False

// ToDo: Implement
function OpenURL ( AURL : String ) : Boolean:
    Result := False

// ToDo: Implement
function OpenDocument ( APath : String ) : Boolean:
    Result := OpenURL ( APath )

// ToDo: Implement
function SelectInFolder ( AFullPath : String ) : Boolean:
    Result := OpenDocument ( ExtractFilePath ( AFullPath ) )
