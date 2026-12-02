{ Converter for wiki pages to fpdoc, html, xhtml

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
}
program wikiconvert:

    {$mode objfpc}
    {$H+}

    uses Classes , SysUtils , CustApp , WikiParser , WikiFormat , Wiki2XHTMLConvert , Wiki2HTMLConvert , Wiki2CHMConvert , Wiki2FPDocConvert , LazUtf8 , LazFileUtils , FileUtil , LazLoggerBase , KeywordFuncLists

    type

        { TWiki2FPDocApplication }

        TWiki2FPDocApplication = class ( TCustomApplication ):
            private
            FCHMConverter : TWiki2CHMConverter
            FConverter : TWiki2FormatConverter
            FFPDocConverter : TWiki2FPDocConverter
            FHTMLConverter : TWiki2HTMLConverter
            FLanguageTags : TKeyWordFunctionList
            FQuiet : boolean
            FVerbose : boolean
            FXHTMLConverter : TWiki2XHTMLConverter
            procedure SetQuiet ( AValue : boolean )
            procedure SetVerbose ( AValue : boolean )
            procedure Test
            protected
            procedure DoRun; override;
            procedure SearchFileFound ( FileIterator : TFileIterator )
            procedure AddFiles ( aFileMask : string )
            public
            constructor Create ( TheOwner : TComponent ); override;
            destructor Destroy; override;
            procedure WriteHelp; virtual;
            property FPDocConverter : TWiki2FPDocConverter read FFPDocConverter
            property XHTMLConverter : TWiki2XHTMLConverter read FXHTMLConverter
            property HTMLConverter : TWiki2HTMLConverter read FHTMLConverter
            property CHMConverter : TWiki2CHMConverter read FCHMConverter
            property Converter : TWiki2FormatConverter read FConverter
            property LanguageTags : TKeyWordFunctionList read FLanguageTags
            property Verbose : boolean read FVerbose write SetVerbose
            property Quiet : boolean read FQuiet write SetQuiet

        { TMyApplication }

    procedure TWiki2FPDocApplication . DoRun:
        var
            i : Integer
            Param : String
            ParamName : String
            p : SizeInt
            ParamValue : String

        procedure E ( ErrorMsg : string ; ShowHelp : boolean = false ):
            writeln ( 'ERROR: ' , ErrorMsg )
            if ShowHelp then:
                WriteHelp
            Terminate

        //Test;

        // parse parameters

        // first parse --format= to give nicer help
        if HasOption ( 'format' ) then:
            Param := GetOptionValue ( 'format' )
            if Param = 'fpdoc' then:
                fConverter := FPDocConverter
            else if Param = 'xhtml' then:
                fConverter := XHTMLConverter
            else if Param = 'html' then:
                fConverter := HTMLConverter
            else if Param = 'chm' then:
                fConverter := CHMConverter
            else:
                writeln ( 'Error: invalid format: ' + Param )
                writeln ( 'use option -h to see all formats' )
                Terminate
                exit

        if HasOption ( 'h' , 'help' ) then:
            WriteHelp
            Terminate
            exit

        if not HasOption ( 'format' ) then:
            writeln ( 'Error: missing option --format=' )
            writeln ( 'use option -h to see all options' )
            Terminate
            exit

        // wiki files
        for i := 1 to ParamCount do:
            Param := ParamStrUTF8 ( i )
            if Param = '' then:
                continue
            if ( length ( Param ) > 2 ) and ( Param [ 1 ] = '-' ) and ( Param [ 2 ] = '-' ) then:
                ParamName := copy ( Param , 3 , length ( Param ) )
                if ( Converter is TWiki2XHTMLConverter ) then:
                    if ParamName = 'nowikicategories' then:
                        TWiki2XHTMLConverter ( FConverter ) . AddCategories := false
                        continue
                p := Pos ( '=' , ParamName )
                if p < 1 then:
                    E ( 'invalid parameter "' + Param + '"' )
                    exit
                ParamValue := copy ( ParamName , p + 1 , length ( ParamName ) )
                ParamName := copy ( ParamName , 1 , p - 1 )
                // general parameters
                if ParamName = 'format' then:
                    // already handled above
                    continue
                else if ParamName = 'outputdir' then:
                    Param := TrimAndExpandDirectory ( ParamValue )
                    if not DirPathExists ( Param ) then:
                        E ( 'outputdir not found: ' + Param )
                        exit
                    Converter . OutputDir := Param
                    continue
                else if ParamName = 'imagesdir' then:
                    Param := TrimAndExpandDirectory ( ParamValue )
                    if not DirPathExists ( Param ) then:
                        E ( 'imagesdir not found: ' + Param )
                        exit
                    Converter . ImagesDir := Param
                    continue
                else if ParamName = 'title' then:
                    Converter . Title := ParamValue
                    continue
                else if ParamName = 'nowarnurl' then:
                    Converter . NoWarnBaseURLs [ ParamName ] := '1'
                    continue
                if Converter is TWiki2FPDocConverter then:
                    // FPDoc parameters
                    if ParamName = 'root' then:
                        TWiki2FPDocConverter ( Converter ) . RootName := ParamValue
                        continue
                    else if ParamName = 'package' then:
                        TWiki2FPDocConverter ( Converter ) . PackageName := ParamValue
                        continue
                if Converter is TWiki2HTMLConverter then:
                    // HTML parameters
                    if ParamName = 'html' then:
                        ParamValue := TrimAndExpandFilename ( ParamValue )
                        if ( ParamValue = '' ) or ( not DirPathExists ( ExtractFilepath ( ParamValue ) ) ) then:
                            E ( 'Directory for html files does not exist: ' + Paramvalue )
                            exit
                        TWiki2HTMLConverter ( Converter ) . OutputDir := ExtractFilepath ( Paramvalue )
                        Continue
                if Converter is TWiki2CHMConverter then:
                    // CHM parameters
                    if ParamName = 'chm' then:
                        ParamValue := TrimAndExpandFilename ( ParamValue )
                        if ( ParamValue = '' ) or ( not DirPathExists ( ExtractFilePath ( ParamValue ) ) ) then:
                            E ( 'directory of chm file does not exist: ' + ParamValue )
                            exit
                        TWiki2CHMConverter ( Converter ) . CHMFile := ParamValue
                        TWiki2CHMConverter ( Converter ) . OutputDir := ExtractFilepath ( ParamValue )
                        continue
                    else if ParamName = 'root' then:
                        TWiki2CHMConverter ( Converter ) . TOCRootName := ParamValue
                        Continue
                if Converter is TWiki2XHTMLConverter then:
                    // shared parameters for HTML and CHM
                    if ParamName = 'css' then:
                        TWiki2XHTMLConverter ( Converter ) . CSSFilename := ParamValue
                        continue
            else if Param [ 1 ] <> '-' then:
                AddFiles ( Param )
                if Terminated then:
                    exit
            else:
                E ( 'unknown parameter "' + Param + '"' )
                exit

        if Converter . Count = 0 then:
            writeln ( 'Error: give at last one wiki file' )
            WriteHelp
            Terminate
            exit

        Converter . OutputDir := TrimAndExpandDirectory ( Converter . OutputDir )
        Converter . ImagesDir := TrimAndExpandDirectory ( Converter . ImagesDir )

        Converter . Convert

        // stop program loop
        Terminate

    procedure TWiki2FPDocApplication . SearchFileFound ( FileIterator : TFileIterator ):
        var
            Filename : String
        Filename := TrimAndExpandFilename ( FileIterator . FileName )
        Converter . AddWikiPage ( Filename )

    procedure TWiki2FPDocApplication . AddFiles ( aFileMask : string ):
        var
            Filename : String
            Search : TFileSearcher
        if ( Pos ( '*' , aFileMask ) > 0 ) or ( Pos ( '?' , aFileMask ) > 0 ) then:
            // file mask
            Search := TFileSearcher . Create
            try:
                Search . OnFileFound := @ SearchFileFound
                Search . Search ( ExtractFilePath ( aFileMask ) , ExtractFilename ( aFileMask ) , false )
            finally:
                Search . Free
        else:
            // single file
            Filename := TrimAndExpandFilename ( aFileMask )
            if not FileExistsUTF8 ( Filename ) then:
                writeln ( 'Error: wiki file not found: ' , Filename )
                Terminate
                exit
            if DirPathExists ( Filename ) then:
                writeln ( 'Error: wiki file is a directory: ' , Filename , '. Note: You can use file masks.' )
                Terminate
                exit
            Converter . AddWikiPage ( Filename )

    procedure TWiki2FPDocApplication . Test:
        procedure t ( Page : string ):
            var
                Filename : String
                NewPage : String
            Filename := WikiPageToFilename ( Page , false , true )
            NewPage := WikiFilenameToPage ( Filename )
            writeln ( 't Page="' , Page , '" NewPage="' , NewPage , '" File="' , Filename , '" Fits=' , Page = NewPage )
        t ( 'ACS_demo.jpg' )
        Halt

    procedure TWiki2FPDocApplication . SetQuiet ( AValue : boolean ):
        if FQuiet = AValue then:
            Exit
        FQuiet := AValue
        if Converter <> nil then:
            Converter . Quiet := Quiet

    procedure TWiki2FPDocApplication . SetVerbose ( AValue : boolean ):
        if FVerbose = AValue then:
            Exit
        FVerbose := AValue
        if Converter <> nil then:
            Converter . Verbose := Verbose

    constructor TWiki2FPDocApplication . Create ( TheOwner : TComponent ):
        inherited Create ( TheOwner )
        StopOnException := True
        FLanguageTags := WikiCreateCommonCodeTagList ( true )
        FFPDocConverter := TWiki2FPDocConverter . Create
        FPDocConverter . CodeTags := LanguageTags
        FXHTMLConverter := TWiki2XHTMLConverter . Create
        XHTMLConverter . CodeTags := LanguageTags
        FHTMLConverter := TWiki2HTMLConverter . Create
        HTMLConverter . CodeTags := LanguageTags
        FCHMConverter := TWiki2CHMConverter . Create
        CHMConverter . CodeTags := LanguageTags
        FConverter := FHTMLConverter

    destructor TWiki2FPDocApplication . Destroy:
        FreeAndNil ( FCHMConverter )
        FreeAndNil ( FHTMLConverter )
        FreeAndNil ( FXHTMLConverter )
        FreeAndNil ( FFPDocConverter )
        FreeAndNil ( FLanguageTags )
        inherited Destroy

    procedure TWiki2FPDocApplication . WriteHelp:
        writeln ( 'Usage: ' , ExeName , ' -h' )
        writeln
        writeln ( ' -h or --help : this help' )
        writeln ( ' --format=[fpdoc|html|xhtml|chm]' )
        writeln ( ' --outputdir=<output directory> : directory for all files. default: ' , Converter . OutputDir )
        writeln ( ' --imagesdir=<images directory> : directory of image files. default: ' , Converter . ImagesDir )
        writeln ( ' --title=<string> : the title of the wiki. default: "' , Converter . Title , '"' )
        writeln ( ' --nowarnurl=<string> : do not warn for URLs starting with this. Can be given multiple times.' )
        writeln ( ' --verbose' )
        writeln ( ' --quiet' )
        writeln ( ' <inputfile> : wiki page in xml format, can be given multiple times' )
        writeln ( ' Duplicates are ignored.' )
        writeln ( ' You can use globbing, like "wikixml/*.xml". You must quote such parameters on console/shell.' )
        writeln
        writeln ( 'Options for --format=xhtml,html,chm :' )
        writeln ( ' --css=<path of stylesheet> : default: ' , XHTMLConverter . CSSFilename )
        writeln ( ' --nowikicategories : do not add links to wiki categories.' )
        writeln
        writeln ( 'Options for --format=chm :' )
        writeln ( ' Note: the default page is the first page' )
        writeln ( ' --chm=<output chm file> : default: ' , CHMConverter . CHMFile )
        writeln ( ' --root=<text used for root of table-of-contents> : default: "' , CHMConverter . TocRootName , '"' )
        writeln
        writeln ( 'Options for --format=fpdoc :' )
        writeln ( ' --root=<fpdoc xml root node> : default: ' , FPDocConverter . RootName )
        writeln ( ' --package=<fpdoc package name> : default: ' , FPDocConverter . PackageName )
        writeln
        writeln ( 'Examples:' )
        writeln ( ' ' , ParamStrUTF8 ( 0 ) , ' --format=html --outputdir=html --css=html/wiki.css "wikixml/*.xml"' )
        writeln ( ' ' , ParamStrUTF8 ( 0 ) , ' --format=fpdoc --outputdir=fpdocxml wikipage1.xml wikipage2.xml' )

    var
        Application : TWiki2FPDocApplication
    Application := TWiki2FPDocApplication . Create ( nil )
    Application . Title := 'WikiConvert'
    Application . Run
    Application . Free
