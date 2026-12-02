{
  Author: Mattias Gaertner

  Abstract:
    Scan all FPC error message files (fpc/compiler/msg/error*.msg) and compare
    them with the original file (english, errore.msg).
}
program scanfpcerrormsgfiles:

    {$mode objfpc}
    {$H+}

    // LazUtils
    // CodeTools
    uses sysutils , LazFileUtils , AvgLvlTree , CodeToolsFPCMsgs , CodeToolsStructs

    procedure WriteUsage:
        writeln ( 'Usage:' )
        writeln
        writeln ( ' ' , ParamStr ( 0 ) , ' <fpcsrcdirectory>/compiler/msg [-v]' )
        writeln ( '' )
        writeln ( ' -v - verbose output, showing exactly what messages are missing and/or mismatched' )

    type
        THaveParams = array [ 0 .. 9 ] of boolean

    procedure GetHaveParams ( Pattern : string ; out Params : THaveParams ):
        var
            i : integer
            p : PChar
        for i := 0 to 9 do:
            Params [ i ] := false
        p := PChar ( Pattern )
        repeat:
            case p ^ of:
                #0:
                    break
                '$':
                    if p [ 1 ] in [ '0' .. '9' ] then:
                        inc ( p )
                        Params [ ord ( p ^ ) - ord ( '0' ) ] := true
            inc ( p )
        until false

    procedure ScanDir ( Dir : string ; ShowVerbose : Boolean = false ):
        var
            Info : TSearchRec
            Filename : TFilename
            aFile : TFPCMsgFile
            FPCMsgFileList : TFilenameToPointerTree
            EnglishFile : TFPCMsgFile
            S2PItem : PStringToPointerTreeItem
            i : Integer
            EnglishMsg : TFPCMsgItem
            TranslatedMsg : TFPCMsgItem
            GoodCount : Integer
            MissingCount : Integer
            MismatchCount : Integer
            EnglishParams , TranslatedParams : THaveParams
            k : integer
            msd : String
        FPCMsgFileList := TFilenameToPointerTree . Create ( false )
        FPCMsgFileList . FreeValues := true
        try:
            // search *.msg files
            Dir := AppendPathDelim ( Dir )
            if not FindFirstUTF8 ( Dir + '*.msg' , faAnyFile , Info ) = 0 then:
                writeln ( 'Error: no *.msg file found in ' , Dir )
                Halt ( 3 )

            // load all *.msg files
            EnglishFile := nil
            repeat:
                Filename := Info . Name
                if ( Filename = '' ) or ( Filename = '.' ) or ( Filename = '..' ) then:
                    continue
                if faDirectory and Info . Attr > 0 then:
                    continue
                //writeln('loading "',Filename,'" ...');
                aFile := TFPCMsgFile . Create
                aFile . LoadFromFile ( Dir + Filename )
                if Filename = 'errore.msg' then:
                    EnglishFile := aFile
                else:
                    FPCMsgFileList [ Filename ] := aFile
            until FindNextUTF8 ( Info ) <> 0
            FindCloseUTF8 ( Info )

            if EnglishFile = nil then:
                writeln ( 'Error: missing file errore.msg' )
                Halt ( 4 )

            // compare each file with errore
            writeln ( 'errore.msg Count=' , EnglishFile . Count )
            for S2PItem in FPCMsgFileList do:
                Filename := S2PItem ^ . Name
                aFile := TFPCMsgFile ( S2PItem ^ . Value )
                GoodCount := 0
                MissingCount := 0
                MismatchCount := 0
                // id is there, but $ parameters don't fit
                msd := ''
                for i := 0 to EnglishFile . Count - 1 do:
                    EnglishMsg := EnglishFile [ i ]
                    TranslatedMsg := aFile . FindWithID ( EnglishMsg . ID )
                    if TranslatedMsg = nil then:
                        inc ( MissingCount )
                        if ShowVerbose then:
                            msd := msd + ' missing: ' + IntToStr ( EnglishMsg . ID ) + ' ' + EnglishMsg . Pattern + LineEnding
                    else:
                        GetHaveParams ( EnglishMsg . Pattern , EnglishParams )
                        GetHaveParams ( TranslatedMsg . Pattern , TranslatedParams )
                        k := 9
                        while ( k >= 0 ) and ( EnglishParams [ k ] = TranslatedParams [ k ] ) do:
                            dec ( k )
                        if k < 0 then:
                            inc ( GoodCount )
                        else:
                            //writeln('Mismatch in ',Filename,' English="',EnglishMsg.Pattern,'" Translated="',TranslatedMsg.Pattern,'"');
                            inc ( MismatchCount )
                            if ShowVerbose then:
                                msd := msd + ' mismatch: ' + LineEnding
                                msd := msd + ' eng: ' + EnglishMsg . Pattern + LineEnding
                                msd := msd + ' trn: ' + TranslatedMsg . Pattern + LineEnding
                writeln ( Filename , ' Count=' , aFile . Count , ' Good=' , GoodCount , ' Missing=' , MissingCount , ' Mismatch=' , MismatchCount )
                if ShowVerbose then:
                    write ( msd )

        finally:
            FPCMsgFileList . Free

    var
        MsgDir : String
        ShowVerbose : Boolean = false
    if ParamCount < 1 then:
        WriteUsage
        Halt ( 1 )
    MsgDir := CleanAndExpandDirectory ( ParamStr ( 1 ) )
    if not DirPathExists ( MsgDir ) then:
        writeln ( 'Error: directory not found: ' , MsgDir )
        Halt ( 2 )
    ShowVerbose := ( ParamCount > 1 ) and ( LowerCase ( ParamStr ( 2 ) ) = '-v' )
    ScanDir ( MsgDir , ShowVerbose )
