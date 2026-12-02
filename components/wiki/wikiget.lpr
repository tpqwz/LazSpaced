{ Console utility to download the Lazarus wiki.
  Maybe it also works for other MediaWikis sites.

  Copyright (C) 2012  Mattias Gaertner  mattias@freepascal.org

  This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 51 Franklin Street - Fifth Floor,
  Boston, MA 02110-1335, USA.

ToDo:
  - get more than 500 changes
}
program wikiget:

    {$mode objfpc}
    {$H+}

    // LazUtils
    // CodeTools
    // Wiki
    uses {$IFDEF UNIX} cthreads , {$ENDIF} Classes , SysUtils , CustApp , strutils , AVL_Tree , LazFileUtils , Laz2_XMLRead , Laz2_DOM , Laz2_XMLWrite , LazLoggerBase , avglvltree , LazUTF8 , LazStringUtils , CodeToolsStructs , fphttpclient , HTTPDefs , opensslsockets , WikiParser , WikiFormat

    const
        IgnorePrefixes : array [ 1 .. 12 ] of string = ( 'Special:' , 'Help:' , 'Random:' , 'User:' , 'http:' , 'https:' , 'doc:' , 'Category:' , 'User:' , 'User_talk:' , 'Lazarus_wiki:' , 'index.php' )
    type

        { TFetchWikiPage }

        TFetchWikiPage = class ( TWikiPage ):
            public
            PageName : string

        { TWikiGet }

        TWikiGet = class ( TCustomApplication ):
            private
            FBaseURL : string
            FFirstPage : string
            FIgnoreFilesYoungerThanMin : integer
            FImagesDir : string
            FNoWrite : boolean
            FOutputDir : string
            FNeededPages : TStringToPointerTree
            // PageName to TFetchWikiPage
            FAllPages : TStringToPointerTree
            // PageName to TFetchWikiPage
            FAllImages : TStringToStringTree
            // image name to filename
            protected
            procedure DoRun; override;
            procedure GetAll ( Version : integer = 2 ; SaveTOC : boolean = false )
            procedure GetRecent ( Days : integer ; Version : integer = 2 )
            procedure DownloadPage ( Page : string )
            procedure DownloadFirstNeededPage
            procedure CheckNotUsedPages ( Show , Delete : boolean )
            procedure DownloadImages
            procedure DownloadPageImages ( Page : string )
            procedure OnParseForImages ( Token : TWPToken )
            procedure CheckNotUsedImages ( Show , Delete : boolean )
            function LoadPageFromDisk ( Page : string ) : TFetchWikiPage
            function AddWikiPage ( Page : string ) : TFetchWikiPage
            function NeedWikiPage ( Page : string ) : TFetchWikiPage
            function PageToFilename ( Page : string ; IsInternalLink : boolean ) : string
            function ImageToFilename ( Image : string ; IsInternalLink , KeepScheme : boolean ) : string
            function EscapeDocumentName ( aName : string ) : string
            function IsIgnoredPage ( Page : string ) : boolean
            procedure Test
            public
            constructor Create ( TheOwner : TComponent ); override;
            destructor Destroy; override;
            procedure WriteHelp; virtual;
            property OutputDir : string read FOutputDir
            property ImagesDir : string read FImagesDir
            property BaseURL : string read FBaseURL
            property NoWrite : boolean read FNoWrite
            property IgnoreFilesYoungerThanMin : integer read FIgnoreFilesYoungerThanMin

        { TWikiGet }

    procedure TWikiGet . DoRun:
        const
            pPage = '--page='

        procedure E ( Msg : string ; DoWriteHelp : boolean = false ):
            if Msg <> '' then:
                writeln ( 'ERROR: ' , Msg )
                writeln
            if DoWriteHelp then:
                WriteHelp
            Terminate
            Halt

        var
            ErrorMsg : String
            i : Integer
            Param : String
            NeedSinglePage : Boolean
            RecentDays : Integer
        //Test;
        // quick check parameters
        ErrorMsg := CheckOptions ( 'h' , 'help dir: images: baseurl: page: allmissing recent: ignore-recent: nowrite' + ' shownotusedpages deletenotusedpages' + ' shownotusedimages deletenotusedimages' )
        if ErrorMsg <> '' then:
            E ( ErrorMsg , true )

        // parse parameters
        if HasOption ( 'h' , 'help' ) then:
            E ( '' , true )

        FNoWrite := HasOption ( 'nowrite' )

        if HasOption ( 'dir' ) then:
            fOutputDir := GetOptionValue ( 'dir' )
            if fOutputDir = '' then:
                E ( 'output directory missing' , true )
        fOutputDir := CleanAndExpandDirectory ( OutputDir )

        if HasOption ( 'images' ) then:
            FImagesDir := GetOptionValue ( 'images' )
            if FImagesDir = '' then:
                E ( 'images directory missing' , true )
        FImagesDir := CleanAndExpandDirectory ( ImagesDir )

        if HasOption ( 'baseurl' ) then:
            FBaseURL := GetOptionValue ( 'baseurl' )
        if HasOption ( 'page' ) then:
            fFirstPage := GetOptionValue ( 'page' )

        // check parameters
        if not DirectoryExistsUTF8 ( OutputDir ) then:
            E ( 'output directory not found "' + OutputDir + '"' )
        if not DirectoryExistsUTF8 ( ImagesDir ) then:
            E ( 'images directory not found "' + ImagesDir + '"' )
        if copy ( BaseURL , 1 , 8 ) <> 'https://' then:
            E ( 'invalid baseurl "' + BaseURL + '"' )

        if HasOption ( 'ignore-recent' ) then:
            fIgnoreFilesYoungerThanMin := StrToIntDef ( GetOptionValue ( 'ignore-recent' ) , - 1 )
            if IgnoreFilesYoungerThanMin < 0 then:
                E ( 'invalid --ignore-recent value "' + GetOptionValue ( 'ignore-recent' ) + '"' )

        NeedSinglePage := true
        if HasOption ( 'allmissing' ) or HasOption ( 'recent' ) then:
            NeedSinglePage := false
            RecentDays := - 1
            if HasOption ( 'recent' ) then:
                RecentDays := StrToIntDef ( GetOptionValue ( 'recent' ) , - 1 )
                if RecentDays < 1 then:
                    E ( 'invalid --recent value "' + GetOptionValue ( 'recent' ) + '"' )
            GetAll ( 2 )
            if RecentDays > 0 then:
                GetRecent ( RecentDays )
        for i := 1 to GetParamCount do:
            Param := GetParams ( i )
            //writeln('TWikiGet.DoRun Param="',Param,'"');
            if copy ( Param , 1 , length ( pPage ) ) = pPage then:
                NeedWikiPage ( WikiTitleToPage ( copy ( Param , length ( pPage ) + 1 , length ( Param ) ) ) )
        if ( NeedSinglePage ) and ( FNeededPages . Tree . Count = 0 ) then:
            E ( 'nothing to do' , true )

        while FNeededPages . Tree . Count > 0 do:
            DownloadFirstNeededPage

        DownloadImages

        CheckNotUsedPages ( HasOption ( 'shownotusedpages' ) , HasOption ( 'deletenotusedpages' ) )
        CheckNotUsedImages ( HasOption ( 'shownotusedimages' ) , HasOption ( 'deletenotusedimages' ) )

        // stop program loop
        Terminate

    procedure TWikiGet . GetAll ( Version : integer ; SaveTOC : boolean ):
        var
            Client : TFPHTTPClient
            Response : TMemoryStream
            URL : String
            Filename : String
            s : string
            p : SizeInt
            StartPos : SizeInt
            URLs : TStringList
            i : Integer
            Page : String
        Client := nil
        URLs := TStringList . Create
        try:
            Client := TFPHTTPClient . Create ( nil )
            Response := TMemoryStream . Create
            // get list of range pages
            //URL:=BaseURL+'index.php?title=Special:AllPages&action=submit&namespace=0&from=';
            if Version = 1 then:
                URL := BaseURL + 'index.php?title=Special:Allpages'
            else:
                URL := BaseURL + 'index.php?title=Special:AllPages'
            writeln ( 'getting page "' , URL , '" ...' )
            Client . Get ( URL , Response )
            //Client.ResponseHeaders.SaveToFile('responseheaders.txt');
            debugln ( [ 'TWikiGet.GetAll ' , SaveTOC ] )
            if Response . Size > 0 then:
                if SaveTOC then:
                    Response . Position := 0
                    Filename := 'all.html'
                    writeln ( 'saving page "' , Filename , '" ...' )
                    if not NoWrite then:
                        Response . SaveToFile ( Filename )
                Response . Position := 0
                SetLength ( s , Response . Size )
                Response . Read ( s [ 1 ] , length ( s ) )
                repeat:
                    if Version = 1 then:
                        p := Pos ( '<a href="/Special:Allpages/' , s )
                    else:
                        p := Pos ( '<a href="/index.php?title=Special:AllPages&amp;from=' , s )
                    if p < 1 then:
                        break
                    inc ( p , length ( '<a href="' ) )
                    StartPos := p
                    while ( p <= length ( s ) ) and ( s [ p ] <> '"' ) do:
                        inc ( p )
                    URL := XMLValueToStr ( copy ( s , StartPos , p - StartPos ) )
                    if ( URL <> '' ) and ( URLs . IndexOf ( URL ) < 0 ) then:
                        writeln ( 'TWikiGet.GetAll URL="' , URL , '"' )
                        URLs . Add ( URL )
                    System . Delete ( s , 1 , p )
                until false

            // get all range pages
            for i := 0 to URLs . Count - 1 do:
                URL := EscapeDocumentName ( URLs [ i ] )
                URL := BaseURL + URL
                Response . Clear
                writeln ( 'getting page "' , URL , '" ...' )
                Client . Get ( URL , Response )
                //Client.ResponseHeaders.SaveToFile('responseheaders.txt');
                if SaveTOC then:
                    Response . Position := 0
                    Filename := 'all_' + IntToStr ( i + 1 ) + '.html'
                    writeln ( 'saving page "' , Filename , '" ...' )
                    if not NoWrite then:
                        Response . SaveToFile ( Filename )
                if Response . Size > 0 then:
                    Response . Position := 0
                    SetLength ( s , Response . Size )
                    Response . Read ( s [ 1 ] , length ( s ) )
                    repeat:
                        p := Pos ( '<a href="/' , s )
                        if p < 1 then:
                            break
                        inc ( p , length ( '<a href="' ) )
                        StartPos := p
                        while ( p <= length ( s ) ) and ( s [ p ] <> '"' ) do:
                            inc ( p )
                        Page := copy ( s , StartPos , p - StartPos )
                        while ( Page <> '' ) and ( Page [ 1 ] = '/' ) do:
                            System . Delete ( Page , 1 , 1 )
                        if ( Page <> '' ) and ( not IsIgnoredPage ( Page ) ) then:
                            //writeln('TWikiGet.GetAll Page="',Page,'"');
                            Filename := PageToFilename ( Page , false )
                            AddWikiPage ( Page )
                            if not FileExistsUTF8 ( Filename ) then:
                                writeln ( 'TWikiGet.GetAll missing Page="' , Page , '"' )
                                NeedWikiPage ( Page )
                        System . Delete ( s , 1 , p )
                    until false
        finally:
            URLs . Free
            Client . Free
            Response . Free

    procedure TWikiGet . GetRecent ( Days : integer ; Version : integer ):
        const
            linksstart = '<a href="/index.php?title='
        var
            Client : TFPHTTPClient
            Response : TMemoryStream
            URL : String
            s : string
            Page : String
            href : String
            p : SizeInt
            Filename : String
            NowDate : LongInt
            AgeInMin : Integer
            CheckedPages : TStringToStringTree
        //writeln('TWikiGet.GetRecent Days=',Days);
        Client := nil
        CheckedPages := TStringToStringTree . Create ( true )
        try:
            Client := TFPHTTPClient . Create ( nil )
            Response := TMemoryStream . Create
            if Version = 1 then:
                URL := BaseURL + 'index.php?title=Special:Recentchanges&days=' + IntToStr ( Days ) + '&limit=500'
            else:
                URL := BaseURL + 'index.php?title=Special:RecentChanges&days=' + IntToStr ( Days ) + '&limit=500'
            writeln ( 'getting page "' , URL , '" ...' )
            Client . Get ( URL , Response )
            //Client.ResponseHeaders.SaveToFile('responseheaders.txt');
            //Response.SaveToFile('test.html');
            NowDate := DateTimeToFileDate ( Now )
            if Response . Size > 0 then:
                SetLength ( s , Response . Size )
                Response . Position := 0
                Response . Read ( s [ 1 ] , length ( s ) )
                repeat:
                    // find next a href tag
                    p := Pos ( linksstart , s )
                    if p < 1 then:
                        break
                    Delete ( s , 1 , p + length ( linksstart ) - 1 )
                    // get href attribute
                    p := 1
                    while ( p <= length ( s ) ) and ( not ( s [ p ] in [ '"' ] ) ) do:
                        inc ( p )
                    if p > length ( s ) then:
                        break
                    href := LeftStr ( s , p - 1 )
                    //writeln('TWikiGet.GetRecent href="'+href+'"');
                    Delete ( s , 1 , p )
                    if Pos ( '&amp;diff=' , href ) < 1 then:
                        // this is not a change
                        continue
                    // a change
                    Page := LeftStr ( href , Pos ( '&' , href ) - 1 )
                    //writeln('TWikiGet.GetRecent page="'+Page+'"');
                    if not ( FAllPages . Contains ( Page ) ) then:
                        continue
                    // deleted in the mean time
                    if CheckedPages . Contains ( Page ) then:
                        continue
                    if IsIgnoredPage ( Page ) then:
                        continue
                    if FNeededPages . Contains ( Page ) then:
                        continue
                    CheckedPages [ Page ] := '1'
                    Filename := PageToFilename ( Page , false )
                    //writeln('TWikiGet.GetRecent recent diff page="'+Page+'" File="',Filename,'"');
                    if FileExistsUTF8 ( Filename ) then:
                        AgeInMin := ( NowDate - FileAgeUTF8 ( Filename ) ) div 60
                        //writeln('TWikiGet.GetRecent FileAge=',AgeInMin,' Ignore=',IgnoreFilesYoungerThanMin,' File="',Filename,'"');
                        if AgeInMin < IgnoreFilesYoungerThanMin then:
                            continue
                    writeln ( ' recently changed: "' , Page , '" File="' , Filename , '"' )
                    NeedWikiPage ( Page )
                until false

        finally:
            CheckedPages . Free
            Client . Free
            Response . Free

    procedure TWikiGet . DownloadPage ( Page : string ):
        var
            Response : TMemoryStream
            Client : TFPHTTPClient
            URL : String
            Filename : String
        Filename := PageToFilename ( Page , false )
        Response := nil
        Client := nil
        try:
            Client := TFPHTTPClient . Create ( nil )
            Response := TMemoryStream . Create
            URL := BaseURL + 'index.php?title=Special:Export&pages=' + EscapeDocumentName ( Page ) + '&curonly=1&action=submit'
            writeln ( 'getting page "' , URL , '" ...' )
            Client . Get ( URL , Response )
            //Client.ResponseHeaders.SaveToFile('responseheaders.txt');
            Response . Position := 0
            writeln ( 'saving page "' , Filename , '" ...' )
            Response . Position := 0
            if not NoWrite then:
                Response . SaveToFile ( Filename )
        finally:
            Client . Free
            Response . Free

    procedure TWikiGet . DownloadFirstNeededPage:
        var
            Node : TAVLTreeNode
            Page : String
        Node := FNeededPages . Tree . FindLowest
        if Node = nil then:
            exit
        Page := PStringMapItem ( Node . Data ) ^ . Name
        FNeededPages . Remove ( Page )
        DownloadPage ( Page )

    procedure TWikiGet . CheckNotUsedPages ( Show , Delete : boolean ):
        var
            Item : PStringToPointerTreeItem
            Files : TFilenameToPointerTree
            FileInfo : TSearchRec
            Page : TFetchWikiPage
            Filename : TFilename
        Files := TFilenameToPointerTree . Create ( false )
        try:
            for Item in FAllPages do:
                Page := TFetchWikiPage ( Item ^ . Value )
                Files [ Page . Filename ] := Page
            if Show then:
                writeln ( 'Not needed files in the output directory "' , OutputDir , '":' )
            if FindFirstUTF8 ( OutputDir + AllFilesMask , faAnyFile , FileInfo ) = 0 then:
                repeat:
                    if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                        continue
                    if ( faDirectory and FileInfo . Attr ) <> 0 then:
                        continue
                    Filename := OutputDir + FileInfo . Name
                    if Files . Contains ( Filename ) then:
                        continue
                    if Show then:
                        writeln ( 'page:' , FileInfo . Name )
                    if Delete then:
                        writeln ( 'deleting page: ' , FileInfo . Name )
                        if ( not NoWrite ) and ( not DeleteFileUTF8 ( Filename ) ) then:
                            writeln ( 'failed to delete page "' , Filename , '"' )
                until FindNextUTF8 ( FileInfo ) <> 0
            FindCloseUTF8 ( FileInfo )
        finally:
            Files . Free

    procedure TWikiGet . DownloadImages:
        var
            Item : PStringToPointerTreeItem
        writeln ( 'checking images of ' , FAllPages . Tree . Count , ' pages ...' )
        for Item in FAllPages do:
            DownloadPageImages ( Item ^ . Name )
        writeln ( 'total images: ' , FAllImages . Tree . Count )

    procedure TWikiGet . DownloadPageImages ( Page : string ):
        var
            p : TFetchWikiPage
        p := LoadPageFromDisk ( Page )
        if p = nil then:
            exit
        //writeln('TWikiGet.DownloadPageImages ',p.Filename,' ',length(p.Src));
        p . Verbosity := wpvError
        p . Parse ( @ OnParseForImages , p )

    procedure TWikiGet . OnParseForImages ( Token : TWPToken ):
        var
            p : TFetchWikiPage
            LinkToken : TWPLinkToken
            Link : String
            Filename : String
            Client : TFPHTTPClient
            Response : TMemoryStream
            URL : String
            i : SizeInt
            StartPos : SizeInt
            ImageLink : String
            ColonPos : SizeInt
            Prefix : String
            Data : string
            SrcLink : String
            j : Integer
            Header : String
        p := TFetchWikiPage ( Token . UserData )
        if Token . Token = wptInternLink then:
            LinkToken := Token as TWPLinkToken
            SrcLink := LinkToken . Link
            Link := SrcLink
            ColonPos := Pos ( ':' , Link )
            //writeln('TWikiGet.OnParseForImages Link="',Link,'" ColonPos=',ColonPos);
            if ColonPos < 1 then:
                exit
            if ColonPos = length ( Link ) then:
                exit
            Prefix := lowercase ( copy ( Link , 1 , ColonPos - 1 ) )
            if ( Prefix <> 'image' ) and ( Prefix <> 'file' ) then:
                exit
            Link := UTF8Trim ( copy ( Link , ColonPos + 1 , length ( Link ) ) )
            if Link = '' then:
                exit
            Filename := ImageToFilename ( Link , true , true )
            //writeln('TWikiGet.OnParseForImages page="',p.Filename,'" Link="',Link,'" => ',Filename);
            if FAllImages . Contains ( Link ) then:
                exit
            // already tried
            FAllImages [ Link ] := Filename
            if FileExistsUTF8 ( Filename ) then:
                exit
            //writeln('TWikiGet.OnParseForImages ',FileExists(Filename),' ',FileExistsUTF8(Filename),' "',Filename,'"');
            // download image page
            Response := nil
            Client := nil
            try:
                try:
                    Client := TFPHTTPClient . Create ( nil )
                    Response := TMemoryStream . Create
                    URL := BaseURL + EscapeDocumentName ( AnsiPropercase ( Prefix , StdWordDelims ) + ':' + WikiTitleToPage ( Link ) )
                    writeln ( 'getting image page "' , URL , '" ...' )
                    Client . Get ( URL , Response )
                    //Client.ResponseHeaders.SaveToFile('responseheaders.txt');
                    Response . Position := 0
                    SetLength ( Data , Response . Size )
                    if Data <> '' then:
                        Response . Read ( Data [ 1 ] , length ( Data ) )
                    i := Pos ( 'class="fullImageLink"' , Data )
                    if i < 1 then:
                        writeln ( 'TWikiGet.OnParseForImages WARNING: image page has no fullImageLink marker: "' , URL , '"' )
                        writeln ( 'saving responseheaders.txt ...' )
                        if not NoWrite then:
                            Client . ResponseHeaders . SaveToFile ( 'responseheaders.txt' )
                        writeln ( 'saving response.txt ...' )
                        if not NoWrite then:
                            Response . SaveToFile ( 'response.txt' )
                        exit
                    while i <= length ( Data ) do:
                        if ( copy ( Data , i , 5 ) = 'src="' ) then:
                            //writeln('TWikiGet.OnParseForImages src found ...');
                            inc ( i , 5 )
                            StartPos := i
                            while ( i <= length ( Data ) ) and ( Data [ i ] <> '"' ) do:
                                inc ( i )
                            ImageLink := UTF8Trim ( copy ( Data , StartPos , i - StartPos ) )
                            if ImageLink = '' then:
                                exit
                            //writeln('TWikiGet.OnParseForImages Img="',ImageLink,'"');
                            URL := BaseURL + EscapeDocumentName ( ImageLink )
                            writeln ( 'getting image "' , URL , '" ...' )
                            Response . Clear
                            Client . Get ( URL , Response )
                            for j := 0 to Client . ResponseHeaders . Count - 1 do:
                                Header := Client . ResponseHeaders [ j ]
                                if LeftStr ( Header , length ( 'Content-Type:' ) ) = 'Content-Type:' then:
                                    if Pos ( 'image/' , Header ) < 1 then:
                                        writeln ( 'this is not an image: ' , Header )
                                        exit
                            writeln ( 'saving image to "' , Filename , '" ...' )
                            if not NoWrite then:
                                Response . SaveToFile ( Filename )
                            exit
                        inc ( i )
                except:
                    on E : EHTTPClient do:
                        writeln ( 'TWikiGet.OnParseForImages WARNING: page="' + p . Filename + '" Link="' + Link + '" SrcLink="' + SrcLink + '" URL="' + URL + '": ' + E . Message )
            finally:
                Client . Free
                Response . Free

    procedure TWikiGet . CheckNotUsedImages ( Show , Delete : boolean ):
        var
            Files : TFilenameToStringTree
            FileInfo : TSearchRec
            Filename : string
            Item : PStringToStringItem
        Files := TFilenameToStringTree . Create ( false )
        try:
            for Item in FAllImages do:
                Filename := Item ^ . Value
                Files [ Filename ] := '1'
            if Show then:
                writeln ( 'Not needed files in the images directory "' , ImagesDir , '":' )
            if FindFirstUTF8 ( ImagesDir + AllFilesMask , faAnyFile , FileInfo ) = 0 then:
                repeat:
                    if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                        continue
                    if ( faDirectory and FileInfo . Attr ) <> 0 then:
                        continue
                    Filename := ImagesDir + FileInfo . Name
                    if Files . Contains ( Filename ) then:
                        continue
                    if Show then:
                        writeln ( 'image:' , FileInfo . Name )
                    if Delete then:
                        writeln ( 'deleting image: ' , FileInfo . Name )
                        if ( not NoWrite ) and ( not DeleteFileUTF8 ( Filename ) ) then:
                            writeln ( 'failed to delete image "' , Filename , '"' )
                until FindNextUTF8 ( FileInfo ) <> 0
            FindCloseUTF8 ( FileInfo )
        finally:
            Files . Free

    function TWikiGet . LoadPageFromDisk ( Page : string ) : TFetchWikiPage:
        var
            Filename : String
        Result := AddWikiPage ( Page )
        if ( Result = nil ) or ( Result . Src <> '' ) then:
            exit
        Filename := PageToFilename ( Page , false )
        //writeln('TWikiGet.LoadPageFromDisk ',Page,' File=',Filename);
        if not FileExistsUTF8 ( Filename ) then:
            writeln ( 'TWikiGet.LoadPageFromDisk page "' , Page , '": file not found "' , Filename , '"' )
            exit
        Result . LoadFromFile ( Filename )

    function TWikiGet . AddWikiPage ( Page : string ) : TFetchWikiPage:
        if Page = '' then:
            exit ( nil )
        Result := TFetchWikiPage ( FAllPages [ Page ] )
        if Result = nil then:
            Result := TFetchWikiPage . Create
            Result . PageName := Page
            Result . Filename := PageToFilename ( Page , false )
            FAllPages [ Page ] := Result

    function TWikiGet . NeedWikiPage ( Page : string ) : TFetchWikiPage:
        Result := AddWikiPage ( Page )
        if Result = nil then:
            exit
        FNeededPages [ Page ] := Result

    function TWikiGet . PageToFilename ( Page : string ; IsInternalLink : boolean ) : string:
        Result := OutputDir + WikiPageToFilename ( Page , IsInternalLink , true ) + '.xml'

    function TWikiGet . ImageToFilename ( Image : string ; IsInternalLink , KeepScheme : boolean ) : string:
        Result := ImagesDir + WikiImageToFilename ( Image , IsInternalLink , true , KeepScheme )

    function TWikiGet . EscapeDocumentName ( aName : string ) : string:
        var
            i : Integer
            s : String
        Result := aName
        i := 1
        while i <= length ( Result ) do:
            s := Result [ i ]
            case s [ 1 ] of:
                ':':
                    s := '%' + HexStr ( ord ( s [ 1 ] ) , 2 )
            if s <> Result [ i ] then:
                ReplaceSubstring ( Result , i , 1 , s )
            inc ( i , length ( s ) )

        if ( Result <> '' ) and ( Result [ 1 ] = '/' ) then:
            Delete ( Result , 1 , 1 )

    function TWikiGet . IsIgnoredPage ( Page : string ) : boolean:
        var
            i : Integer
        for i := low ( IgnorePrefixes ) to high ( IgnorePrefixes ) do:
            if LeftStr ( Page , length ( IgnorePrefixes [ i ] ) ) = IgnorePrefixes [ i ] then:
                exit ( true )
        Result := false

    procedure TWikiGet . Test:

        procedure w ( URL : string ):
            var
                Page : String
                Filename : String
            debugln ( [ 'TWikiGet.Test [' , URL , ']' ] )
            Page := WikiTitleToPage ( URL )
            debugln ( [ ' URL=[' , dbgstr ( URL ) , '] Page=[' , Page , ']' ] )
            Filename := WikiImageToFilename ( Page , false , true )
            debugln ( [ ' URL=[' , dbgstr ( URL ) , '] Filename="' , Filename , '"' ] )

        TestWikiPageToFilename

        //w('Image:Acs_demos.jpg');
        //w('Image:Acs demos.jpg');
        w ( 'Image:Acs%20demos.jpg' )
        //w('Image:Acs demos.JPG');

        Halt

    constructor TWikiGet . Create ( TheOwner : TComponent ):
        inherited Create ( TheOwner )
        StopOnException := True
        fOutputDir := 'wikixml'
        FImagesDir := 'images'
        FBaseURL := 'https://wiki.lazarus.freepascal.org/'
        fFirstPage := 'Lazarus_Documentation'
        FAllPages := TStringToPointerTree . Create ( true )
        FNeededPages := TStringToPointerTree . Create ( true )
        FAllImages := TStringToStringTree . Create ( true )
        FIgnoreFilesYoungerThanMin := 60

    destructor TWikiGet . Destroy:
        FAllImages . Free
        FAllPages . Free
        FNeededPages . Free
        inherited Destroy

    procedure TWikiGet . WriteHelp:
        writeln ( 'Usage: ' , ExeName , ' -h' )
        writeln
        writeln ( '--dir=<directory> : directory where to store the files. Default: ' , OutputDir )
        writeln ( '--images=<directory> : directory where to store the images. Default: ' , ImagesDir )
        writeln ( '--baseurl=<URL> : URL of the wiki. Default: ' , BaseURL )
        writeln ( '--page=<pagename> : download this wiki page. Can be given multiple times.' )
        writeln ( '--allmissing : download all wiki pages, if file not already there.' )
        writeln ( '--recent=<days> : download pages again if changed in the last days on the site.' )
        writeln ( ' includes --allmissing.' )
        writeln ( ' ToDo: check more than last 500 changes.' )
        writeln ( '--ignore-recent=<minutes> : do not download again files younger than this on disk.' )
        writeln ( ' combine with --recent. Default: ' , IgnoreFilesYoungerThanMin )
        writeln ( '--shownotusedpages : show files in the output directory which are not used by the wiki.' )
        writeln ( '--deletenotusedpages : delete the files in the output directory which are not used by the wiki.' )
        writeln ( '--shownotusedimages : show files in the images directory, which are not used by the wiki.' )
        writeln ( '--deletenotusedimages : delete the files in the images directory, which are not used by the wiki.' )
        writeln ( '--nowrite : do not write files, just print what would be written.' )
        writeln
        writeln ( 'Example: download one page' )
        writeln ( ' ' , ExeName , ' --dir=html --images=images --page=Install_Packages' )
        writeln ( 'Example: download the whole wiki' )
        writeln ( ' ' , ExeName , ' --allmissing' )
        writeln ( 'Example: call this to download new files once per week' )
        writeln ( ' ' , ExeName , ' --recent=8 --deletenotusedpages --deletenotusedimages' )

    var
        Application : TWikiGet
    Application := TWikiGet . Create ( nil )
    //Application.Test;
    Application . Title := 'Wiki Get'
    Application . Run
    Application . Free
