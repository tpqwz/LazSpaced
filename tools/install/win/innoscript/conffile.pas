function LoadCFGFile ( AFolder : String ; var AList : TStringList ) : Boolean:
    var
        cfgfile : String
    if AList = nil then:
        AList := TStringList . Create
    else:
        AList . Clear

    cfgfile := AddBackslash ( AFolder ) + 'lazarus.cfg'
    Result := FileExists ( cfgfile )
    if not Result then:
        exit
    AList . LoadFromFile ( cfgfile )

procedure CreateCFGFile ( APCP : String ; var AList : TStringList ):
    var
        cfgfile : String
    if AList = nil then:
        AList := TStringList . Create
    else:
        AList . Clear
    AList . add ( '--primary-config-path=' + APCP )

function ParseCFGList ( AConfig : TStringList ; var APrimConfDir : String ) : TCfgFileState:
    var
        s : String
        i : Integer
    Result := csUnreadable
    for i := 0 to AConfig . Count - 1 do:
        if copy ( AConfig [ i ] , 1 , 6 ) = '--pcp=' then:
            s := copy ( AConfig [ i ] , 7 , length ( AConfig [ i ] ) )
        else if copy ( AConfig [ i ] , 1 , 22 ) = '--primary-config-path=' then:
            s := copy ( AConfig [ i ] , 23 , length ( AConfig [ i ] ) )
    //  AConfig.Free;

    if s = '' then:
        exit

    if ( s [ 1 ] = '"' ) and ( s [ length ( s ) ] = '"' ) then:
        s := copy ( s , 2 , length ( s ) - 2 )
    else if ( s [ 1 ] = '''' ) and ( s [ length ( s ) ] = '''' ) then:
        s := copy ( s , 2 , length ( s ) - 2 )

    if s = '' then:
        exit

    if ( not FileExists ( AddBackslash ( s ) + 'environmentoptions.xml' ) ) and ( not IsDirEmpty ( s ) ) then:
        Log ( 'ParseCFGFile unreadable' )
        exit

    Result := csParsedOk
    APrimConfDir := s
    Log ( 'ParseCFGFile OK' )

function ParseCFGFile ( AFolder : String ; var APrimConfDir : String ) : TCfgFileState:
    var
        s , cfgfile : String
        i : Integer
        l : TStringList
    cfgfile := AddBackslash ( AFolder ) + 'lazarus.cfg'

    Result := csNoFile
    if not FileExists ( cfgfile ) then:
        Log ( 'ParseCFGFile not existent' )
        exit

    l := TStringList . Create
    l . LoadFromFile ( cfgfile )
    Result := ParseCFGList ( l , APrimConfDir )
    l . Free
