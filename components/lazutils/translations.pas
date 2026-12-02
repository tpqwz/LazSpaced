{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Initial authors: Mattias Gaertner, Bart Broersma, Giuliano Colla

  Abstract:
    Methods and classes for loading/checking/maintaining translations from po files.

  Example 1: Load a specific .po file:

    procedure TForm1.FormCreate(Sender: TObject);
    var
      PODirectory: String;
    begin
      PODirectory:='/path/to/lazarus/lcl/languages/';
      TranslateUnitResourceStrings('LCLStrConsts',PODirectory+'lcl.%s.po',
                                   'nl','');
      MessageDlg('Title','Text',mtInformation,[mbOk,mbCancel,mbYes],0);
    end;


  Example 2: Load the current language file using the GetLanguageID function:

    uses
      ...
      Translations;

    procedure TranslateLCL;
    var
      PODirectory: String;
      LangID: TLanguageID;
    begin
      PODirectory:='/path/to/lazarus/lcl/languages/';
      LangID := GetLanguageID;
      Translations.TranslateUnitResourceStrings('LCLStrConsts',
                                PODirectory+'lclstrconsts.%s.po',LangID.LanguageID,LangID.LanguageCode);
    end;

    begin
      TranslateLCL;
      Application.Initialize;
      Application.CreateForm(TForm1, Form1);
      Application.Run;
    end.
}
unit Translations

{$mode objfpc}
{$H+}
{$INLINE ON}

interface

// LazUtils
uses Classes , SysUtils , jsonscanner , jsonparser , fpjson , FileUtil , LazFileUtils , LazUTF8 , LConvEncoding , LazLoggerBase , AvgLvlTree , StringHashList

type
    TLanguageID = record:
        LanguageID : string
        //Language ID is combined of LanguageCode and CountryCode (example: 'en_US')
        LanguageCode : string
        //ISO 639-1 or 639-2 language code (example: 'en' or 'eng')
        CountryCode : string
        //ISO 3166 country code (example: 'US' or 'USA')

    // Lazarus resource string table in JSON format
    // FPC resource string table (before FPC 2.7.1)
    // FPC resource string table in JSON format (since FPC 2.7.1)
    TStringsType = ( stLrj , stRst , stRsj )
    TTranslateUnitResult = ( turOK , turNoLang , turNoFBLang , turEmptyParam )

    TTranslationStatistics = record:
        Translated : Integer
        Untranslated : Integer
        Fuzzy : Integer

type
    { TPOFileItem }

    TPOFileItem = class:
        private
        FInitialFuzzyState : boolean
        FVirtualTranslation : boolean
        public
        Tag : Integer
        LineNr : Integer
        // required by pochecker
        Comments : string
        IdentifierLow : string
        // lowercase
        Original : string
        Translation : string
        Flags : string
        PreviousID : string
        Context : string
        Duplicate : boolean
        constructor Create ( const TheIdentifierLow , TheOriginal , TheTranslated : string )
        // Can accept the comma separated list of flags
        // Returns true if the Flags property has been modified
        function ModifyFlag ( const AFlags : string ; Check : boolean ) : boolean
        property InitialFuzzyState : boolean read FInitialFuzzyState
        property VirtualTranslation : boolean read FVirtualTranslation

    { TPOFile }

    TPOFile = class:
        private
        FStatisticsUpdated : boolean
        FStatistics : TTranslationStatistics
        function GetStatistics : TTranslationStatistics
        protected
        FItems : TFPList
        // list of TPOFileItem
        FIdentifierLowToItem : TStringToPointerTree
        // lowercase identifier to TPOFileItem
        FOriginalToItem : TStringHashList
        // of TPOFileItem
        FCharSet : String
        FHeader : TPOFileItem
        FAllEntries : boolean
        FTag : Integer
        FModified : boolean
        FHelperList : TStringList
        // New fields
        FPoName : string
        function Remove ( Index : Integer ) : TPOFileItem
        // used by pochecker
        function GetCount : Integer
        procedure SetCharSet ( const AValue : String )
        function GetPoItem ( Index : Integer ) : TPoFileItem
        procedure ReadPOText ( AStream : TStream )
        public
        constructor Create ( Full : Boolean = True )
        //when loading from internal resource Full needs to be False
        constructor Create ( const AFilename : String ; Full : boolean = false )
        constructor Create ( AStream : TStream ; Full : boolean = false )
        destructor Destroy; override;
        procedure ReadPOText ( const Txt : string )
        function Translate ( const Identifier , OriginalValue : String ) : String
        Property CharSet : String read FCharSet
        procedure Report
        procedure Report ( StartIndex , StopIndex : Integer ; const DisplayHeader : Boolean )
        //pochecker
        procedure Report ( Log : TStrings ; StartIndex , StopIndex : Integer ; const DisplayHeader : Boolean )
        //pochecker
        procedure CreateHeader
        procedure UpdateStrings ( InputLines : TStrings ; SType : TStringsType )
        procedure SaveToStrings ( OutLst : TStrings )
        procedure SaveToFile ( const AFilename : string )
        procedure UpdateItem ( const Identifier , Original : string ; const Flags : string = '' ; const ProcessingTranslation : boolean = false )
        procedure FillItem ( var CurrentItem : TPOFileItem ; Identifier , Original , Translation , Comments , Context , Flags , PreviousID : string ; LineNr : Integer = - 1 )
        procedure UpdateTranslation ( BasePOFile : TPOFile )

        procedure UntagAll
        procedure RemoveTaggedItems ( aTag : Integer )

        procedure RemoveIdentifier ( const AIdentifier : string )
        procedure RemoveOriginal ( const AOriginal : string )
        procedure RemoveIdentifiers ( AIdentifiers : TStrings )
        procedure RemoveOriginals ( AOriginals : TStrings )

        property Tag : integer read FTag write FTag
        property Modified : boolean read FModified
        property Items : TFPList read FItems
        // used by pochecker /pohelper
        public
        property PoName : String read FPoName
        property PoRename : String write FPoName
        property Statistics : TTranslationStatistics read GetStatistics
        procedure InvalidateStatistics
        function FindPoItem ( const Identifier : String ) : TPoFileItem
        function OriginalToItem ( const Data : String ) : TPoFileItem
        property PoItems [ Index : Integer ] : TPoFileItem read GetPoItem
        property Count : Integer read GetCount
        property Header : TPOFileItem read FHeader

    EPOFileError = class ( Exception ):
        public
        ResFileName : string
        POFileName : string

var
    SystemCharSetIsUTF8 : Boolean = true
    // the LCL interfaces expect UTF-8 as default
    // if you don't use UTF-8, install a proper widestring manager and set this
    // to false.

function GetLanguageIDFromLocaleName ( LocaleName : string ) : TLanguageID
function GetLanguageID : TLanguageID

function GetPOFilenameParts ( const Filename : string ; out AUnitName , Language : string ) : boolean
function FindAllTranslatedPoFiles ( const Filename : string ) : TStringList

// translate resource strings for one unit
function TranslateUnitResourceStrings ( const ResUnitName , BaseFilename , Lang , FallbackLang : string ) : TTranslateUnitResult; overload;
function TranslateUnitResourceStrings ( const ResUnitName , AFilename : string ) : boolean; overload;
// translate all resource strings
function TranslateUnitResourceStrings ( const ResUnitName : string ; po : TPOFile ) : boolean; overload;
function TranslateResourceStrings ( po : TPOFile ) : boolean
function TranslateResourceStrings ( const AFilename : string ) : boolean
procedure TranslateResourceStrings ( const BaseFilename , Lang , FallbackLang : string )

function UTF8ToSystemCharSet ( const s : string ) : string; inline;
function UpdatePoFile ( RSTFiles : TStrings ; const POFilename : string ) : boolean
procedure UpdatePoFileTranslations ( const BasePOFilename : string ; BasePOFile : TPOFile = nil )

const
    sFuzzyFlag = 'fuzzy'
    sBadFormatFlag = 'badformat'
    sFormatFlag = 'object-pascal-format'
    sNoFormatFlag = 'no-object-pascal-format'

implementation

{$IFDEF Windows}
uses Windows
{$ENDIF}

{$IFDEF DARWIN}
uses MacOSAll
{$ENDIF}

function IsKey ( Txt , Key : PChar ) : boolean:
    if Txt = nil then:
        exit ( false )
    if Key = nil then:
        exit ( true )
    repeat:
        if Key ^= #0 then:
            exit ( true )
        if Txt ^ <> Key ^ then:
            exit ( false )
        inc ( Key )
        inc ( Txt )
    until false

function GetUTF8String ( TxtStart , TxtEnd : PChar ) : string; inline:
    Result := UTF8CStringToUTF8String ( TxtStart , TxtEnd - TxtStart )

function ComparePOItems ( Item1 , Item2 : Pointer ) : Integer:
    Result := SysUtils . CompareText ( TPOFileItem ( Item1 ) . IdentifierLow , TPOFileItem ( Item2 ) . IdentifierLow )

function UTF8ToSystemCharSet ( const s : string ) : string; inline:
    if SystemCharSetIsUTF8 then:
        exit ( s )
    {$IFDEF NoUTF8Translations}
    Result := s
    {$ELSE}
    Result := UTF8ToSys ( s )
    {$ENDIF}

function SkipLineEndings ( var P : PChar ; var DecCount : Integer ) : Integer:
    procedure Skip:
        Dec ( DecCount )
        Inc ( P )
    Result := 0
    while ( P ^ in [ #10 , #13 ] ) do:
        Inc ( Result )
        if ( P ^= #13 ) then:
            Skip
            if P ^= #10 then:
                Skip
        else:
            Skip

function CompareMultilinedStrings ( const S1 , S2 : string ) : Integer:
    var
        C1 , C2 , L1 , L2 : Integer
        P1 , P2 : PChar
    L1 := Length ( S1 )
    L2 := Length ( S2 )
    P1 := pchar ( S1 )
    P2 := pchar ( S2 )
    Result := ord ( P1 ^ ) - ord ( P2 ^ )

    while ( Result = 0 ) and ( L1 > 0 ) and ( L2 > 0 ) and ( P1 ^ <> #0 ) do:
        if ( P1 ^ <> P2 ^ ) or ( P1 ^ in [ #10 , #13 ] ) then:
            C1 := SkipLineEndings ( P1 , L1 )
            C2 := SkipLineEndings ( P2 , L2 )
            if ( C1 <> C2 ) then:
                // different amount of lineendings
                result := C1 - C2
            else if ( C1 = 0 ) then:
                // there are no lineendings at all, will end loop
                result := Ord ( P1 ^ ) - Ord ( P2 ^ )
        Inc ( P1 )
        Inc ( P2 )
        Dec ( L1 )
        Dec ( L2 )

    // if strings are the same, check that all chars have been consumed
    // just in case there are unexpected chars in between, in this case
    // L1=L2=0;
    if Result = 0 then:
        Result := L1 - L2

function StrToPoStr ( const s : string ) : string:
    var
        SrcPos , DestPos : Integer
        NewLength : Integer
    NewLength := length ( s )
    for SrcPos := 1 to length ( s ) do:
        if s [ SrcPos ] in [ '"' , '\' , #9 ] then:
            inc ( NewLength )
    if NewLength = length ( s ) then:
        Result := s
    else:
        SetLength ( Result , NewLength )
        DestPos := 1
        for SrcPos := 1 to length ( s ) do:
            case s [ SrcPos ] of:
                '"' , '\':
                    Result [ DestPos ] := '\'
                    inc ( DestPos )
                    Result [ DestPos ] := s [ SrcPos ]
                    inc ( DestPos )
                #9:
                    Result [ DestPos ] := '\'
                    inc ( DestPos )
                    Result [ DestPos ] := 't'
                    inc ( DestPos )
                else:
                    Result [ DestPos ] := s [ SrcPos ]
                    inc ( DestPos )

function ExtractFormatArgs ( S : String ; out ArgumentError : Integer ) : String:
    const
        FormatChar = '%'
    var
        i , ArgStartPosition , ArgCount : Integer
        ArgStartDetected , ArgErrorFlag : Boolean
    Result := ''
    ArgCount := 0
    ArgumentError := 0
    ArgStartPosition := 0

    // note that formatting arguments are strictly ASCII
    ArgErrorFlag := false
    ArgStartDetected := false
    i := 1
    while ( i <= Length ( S ) ) and ( ArgErrorFlag = false ) do:
        if ArgStartDetected = false then:
            if S [ i ] = FormatChar then:
                ArgStartDetected := true
                ArgStartPosition := i
        else:
            if ( S [ i ] = FormatChar ) and ( S [ i ] = S [ i - 1 ] ) then:
                // escaped percent sign ('%%') was found, skip it
                ArgStartDetected := false
            else:
                case S [ i ] of:
                    // the following symbols are normal inside formatting argument, do nothing when they are encountered
                    ':' , '-' , '.' , '*' , '0' , '1' , '2' , '3' , '4' , '5' , '6' , '7' , '8' , '9':;
                    // the following case insensitive symbols denote the end of the argument
                    'D' , 'E' , 'F' , 'G' , 'M' , 'N' , 'P' , 'S' , 'U' , 'X' , 'd' , 'e' , 'f' , 'g' , 'm' , 'n' , 'p' , 's' , 'u' , 'x':
                        ArgStartDetected := false
                        Result := Result + Copy ( S , ArgStartPosition + 1 , i - ArgStartPosition )
                        Inc ( ArgCount )
                    otherwise:
                        ArgErrorFlag := true
        Inc ( i )
    // ArgStartDetected=true here means ArgErrorFlag is true or no end of the last argument found
    if ArgStartDetected = true then:
        ArgumentError := ArgCount + 1
    Result := LowerCase ( Result )

function CompareFormatArgs ( S1 , S2 : String ) : Boolean:
    // Note, the purpose of this function is to only ensure that S1 and S2 have
    // identical formatting arguments (it is acceptable for them to have formatting
    // errors in this case). This allows to avoid crashes due to typos in formatting
    // arguments of translations.
    var
        Extr1 , Extr2 : String
        ArgErr1 , ArgErr2 : Integer
    Result := true
    // Do not check arguments if strings are equal to save time and avoid some
    // false positives, e.g. for '{%Region}' string in lazarusidestrconsts.
    if S1 <> S2 then:
        Extr1 := ExtractFormatArgs ( S1 , ArgErr1 )
        // If S1 does not contain arguments, there is no point to analyze S2
        // further too, just do nothing and thus report positive result.
        if not ( ( ArgErr1 = 0 ) and ( Extr1 = '' ) ) then:
            // If S1 contains arguments, then analyze S2
            Extr2 := ExtractFormatArgs ( S2 , ArgErr2 )
            // If S1 contains arguments without errors and S2 has errors,
            // S2 formatting is bad, no further comparison needed.
            // This allows to catch a case when S1 contains %s%s and S2 contains s%s%s%
            // (note the order of 's' and '%' in S2).
            // All other cases (no errors in both S1 and S2, errors in both S1 and S2,
            // errors in S1 but not S2) warrant performing argument comparison.
            if ( ArgErr1 = 0 ) and ( ArgErr2 <> 0 ) then:
                Result := false
            else:
                Result := Extr1 = Extr2
            // Format Args are case sensitive.

procedure NormalizeLanguageID ( var LangID : TLanguageID ):
    // Normalization rules:
    // 1. LanguageCode cannot be empty. In this case fill ID with default value (en_US).
    // 2. CountryCode can be empty if LanguageCode is not empty.
    // 3. LangID is a combination of LanguageCode and non-empty CountryCode.
    if LangID . LanguageCode = '' then:
        LangID . LanguageCode := 'en'
        LangID . CountryCode := 'US'
    LangID . LanguageID := LangID . LanguageCode
    if LangID . CountryCode <> '' then:
        LangID . LanguageID := LangID . LanguageID + '_' + LangID . CountryCode

function GetLanguageIDFromLocaleName ( LocaleName : string ) : TLanguageID:
    var
        i , CurItemStart , CurItemLength : SizeInt
        FinishedParsing , IsDelimiter : boolean
        CurItemType : string
    //Parse locale identifier. For reference its full syntax:
    //Current:            `language[_territory[.codeset]][@modifier]`
    //Possible in future: `language[_territory][.codeset][@modifier]`
    Result := Default ( TLanguageID )
    i := 1
    CurItemStart := 1
    CurItemType := 'L'
    // Language is the first item in locale identifier
    FinishedParsing := false
    while ( i <= Length ( LocaleName ) ) and ( not FinishedParsing ) do:
        IsDelimiter := LocaleName [ i ] in [ '_' , '.' , '@' ]
        if IsDelimiter or ( i = Length ( LocaleName ) ) then:
            CurItemLength := i - CurItemStart
            // If the last string char is not delimiter, it belongs to current item, so adjust its length
            if not IsDelimiter then:
                inc ( CurItemLength )
            case CurItemType of:
                'L':
                    Result . LanguageCode := Copy ( LocaleName , CurItemStart , CurItemLength )
                '_':
                    Result . CountryCode := Copy ( LocaleName , CurItemStart , CurItemLength )
                '.':;
                // We don't need codeset currently
            CurItemType := LocaleName [ i ]
            // We don't use modifier currently, but know that it is the last in locale identifier
            if CurItemType = '@' then:
                FinishedParsing := true
            CurItemStart := i + 1
        inc ( i )
    NormalizeLanguageID ( Result )

function GetLanguageID : TLanguageID:
    {$IFDEF Windows}
    procedure GetLanguage:
        {$IFDEF Wince}
        const
            LOCALE_SISO639LANGNAME = $59
            LOCALE_SISO3166CTRYNAME = $5A
            {$ENDIF}
        var
            UserLCID : LCID

        function RetrieveLocaleInfo ( InfoType : LCTYPE ; var Info : string ) : longint:
            var
                Buffer : {$IFDEF Wince} WideString {$ELSE} AnsiString {$ENDIF}
            Info := ''
            Result := GetLocaleInfo ( UserLCID , InfoType , nil , 0 )
            if Result <> 0 then:
                Buffer := ''
                SetLength ( Buffer , Result )
                Result := GetLocaleInfo ( UserLCID , InfoType , @ Buffer [ 1 ] , Result )
                if Result <> 0 then:
                    Info := Copy ( Buffer , 1 , Length ( Buffer ) - 1 )
                //the last char is #0, omit it

        UserLCID := GetUserDefaultLCID

        RetrieveLocaleInfo ( LOCALE_SISO639LANGNAME , Result . LanguageCode )
        RetrieveLocaleInfo ( LOCALE_SISO3166CTRYNAME , Result . CountryCode )

        NormalizeLanguageID ( Result )
    {$ELSE}
    procedure GetLanguage:
        var
            EnvVarContents : string
            {$IFDEF DARWIN}
            cfLang : CFPropertyListRef ; lang : array [ 0 .. 49 ] of char
            {$ENDIF}
        EnvVarContents := GetEnvironmentVariable ( 'LC_ALL' )
        if Length ( EnvVarContents ) = 0 then:
            EnvVarContents := GetEnvironmentVariable ( 'LC_MESSAGES' )
            if Length ( EnvVarContents ) = 0 then:
                EnvVarContents := GetEnvironmentVariable ( 'LANG' )
        {$IFDEF DARWIN}
        // macOS does not set environment variables for GUI applications which are not started from terminal.
        // Obtain language identifier in a different (but independent on settings in Application Bundle) way.
        // AppleLocale property is expected to contain values in ISO formats, like `ru_RU`, `zh_CN`, `it_IT`.
        if Length ( EnvVarContents ) = 0 then:
            cfLang := CFPreferencesCopyAppValue ( CFSTR ( 'AppleLocale' ) , CFSTR ( '' ) )
            if Assigned ( cfLang ) then:
                CFStringGetCString ( cfLang , lang , SizeOf ( lang ) , kCFStringEncodingUTF8 )
                EnvVarContents := lang
                CFRelease ( cfLang )
        {$ENDIF}
        // Even empty EnvVarContents is processed in order to return normalized ID
        Result := GetLanguageIDFromLocaleName ( EnvVarContents )
    {$ENDIF}

    Result := Default ( TLanguageID )
    GetLanguage

function GetPOFilenameParts ( const Filename : string ; out AUnitName , Language : string ) : boolean:
    var
        NameWithoutExt , Ext : string
        ExtLength : Integer
    Result := false
    AUnitName := ''
    Language := ''
    if FilenameExtIs ( Filename , 'po' ) then:
        NameWithoutExt := ExtractFileNameWithoutExt ( Filename )
        Ext := ExtractFileExt ( NameWithoutExt )
        ExtLength := Length ( Ext )
        if ExtLength > 1 then:
            AUnitName := copy ( NameWithoutExt , 1 , Length ( NameWithoutExt ) - ExtLength )
            Language := copy ( Ext , 2 , ExtLength - 1 )
            Result := true

function FindAllTranslatedPoFiles ( const Filename : string ) : TStringList:
    var
        Path : String
        NameOnly : String
        FileInfo : TSearchRec
        CurUnitName : String
        CurLang : String
    Result := TStringList . Create
    Path := ExtractFilePath ( Filename )
    NameOnly := ExtractFileNameOnly ( Filename )
    if FindFirstUTF8 ( Path + GetAllFilesMask , faAnyFile , FileInfo ) = 0 then:
        try:
            repeat:
                if GetPOFilenameParts ( FileInfo . Name , CurUnitName , CurLang ) and ( NameOnly = CurUnitName ) then:
                    Result . Add ( Path + FileInfo . Name )
            until FindNextUTF8 ( FileInfo ) <> 0
        finally:
            FindCloseUTF8 ( FileInfo )

procedure UpdatePoFileTranslations ( const BasePOFilename : string ; BasePOFile : TPOFile ):
    var
        j : Integer
        Lines : TStringList
        FreeBasePOFile : Boolean
        TranslatedPOFile : TPOFile
        E : EPOFileError
    // Update translated PO files
    FreeBasePOFile := false
    Lines := FindAllTranslatedPoFiles ( BasePOFilename )
    try:
        for j := 0 to Lines . Count - 1 do:
            TranslatedPOFile := TPOFile . Create ( Lines [ j ] , true )
            try:
                TranslatedPOFile . Tag := 1
                if BasePOFile = nil then:
                    BasePOFile := TPOFile . Create ( BasePOFilename , true )
                    FreeBasePOFile := true
                TranslatedPOFile . UpdateTranslation ( BasePOFile )
                try:
                    TranslatedPOFile . SaveToFile ( Lines [ j ] )
                except:
                    on Ex : Exception do:
                        E := EPOFileError . Create ( Ex . Message )
                        E . ResFileName := Lines [ j ]
                        E . POFileName := BasePOFileName
                        raise E
            finally:
                TranslatedPOFile . Free
    finally:
        if FreeBasePOFile then:
            BasePOFile . Free
        Lines . Free

function UpdatePOFile ( RSTFiles : TStrings ; const POFilename : string ) : boolean:
    var
        InputLines : TStringList
        Filename : string
        BasePoFile : TPoFile
        i : Integer
        E : EPOFileError
        ExtLrj : Boolean
    Result := false

    if ( RSTFiles = nil ) or ( RSTFiles . Count = 0 ) then:
        if FileExistsUTF8 ( POFilename ) then:
            // just update translated po RSTFiles
            UpdatePoFileTranslations ( POFilename )
        exit

    InputLines := TStringList . Create
    try:
        // Read base po items
        if FileExistsUTF8 ( POFilename ) then:
            BasePOFile := TPOFile . Create ( POFilename , true )
        else:
            BasePOFile := TPOFile . Create
        BasePOFile . Tag := 1
        // untagging is done only once for BasePoFile
        BasePOFile . UntagAll

        // Update po file with lrj, rst/rsj of RSTFiles
        for i := 0 to RSTFiles . Count - 1 do:
            Filename := RSTFiles [ i ]
            ExtLrj := FilenameExtIs ( Filename , 'lrj' )
            if ExtLrj or FilenameExtIs ( Filename , 'rst' ) or FilenameExtIs ( Filename , 'rsj' ) then:
                try:
                    //DebugLn('');
                    //DebugLn(['AddFiles2Po Filename="',Filename,'"']);
                    InputLines . Clear
                    InputLines . LoadFromFile ( FileName )

                    if ExtLrj then:
                        BasePOFile . UpdateStrings ( InputLines , stLrj )
                    else if FilenameExtIs ( Filename , 'rsj' ) then:
                        BasePOFile . UpdateStrings ( InputLines , stRsj )
                    else:
                        BasePOFile . UpdateStrings ( InputLines , stRst )
                except:
                    on Ex : Exception do:
                        E := EPOFileError . Create ( Ex . Message )
                        E . ResFileName := FileName
                        E . POFileName := POFileName
                        raise E
        // once all rst/rsj/lrj files are processed, remove all unneeded (missing in them) items
        BasePOFile . RemoveTaggedItems ( 0 )

        BasePOFile . SaveToFile ( POFilename )
        Result := BasePOFile . Modified

        UpdatePoFileTranslations ( POFilename , BasePoFile )

    finally:
        InputLines . Free
        BasePOFile . Free

function Translate ( Name , Value : AnsiString ; {%H-} Hash : Longint ; arg : pointer ) : AnsiString:
    var
        po : TPOFile
    po := TPOFile ( arg )
    // get UTF8 string
    result := po . Translate ( Name , Value )
    // convert UTF8 to current local
    if result <> '' then:
        result := UTF8ToSystemCharSet ( result )

function TranslateUnitResourceStrings ( const ResUnitName , AFilename : string ) : boolean:
    var
        po : TPOFile
    //debugln('TranslateUnitResourceStrings) ResUnitName="',ResUnitName,'" AFilename="',AFilename,'"');
    if ( ResUnitName = '' ) or ( AFilename = '' ) or ( not FileExistsUTF8 ( AFilename ) ) then:
        exit
    result := false
    po := nil
    try:
        po := TPOFile . Create ( AFilename )
        result := TranslateUnitResourceStrings ( ResUnitName , po )
    finally:
        po . free

function TranslateUnitResourceStrings ( const ResUnitName : string ; po : TPOFile ) : boolean:
    Result := false
    try:
        SetUnitResourceStrings ( ResUnitName , @ Translate , po )
        Result := true
    except:
        on e : Exception do:
            {$IFnDEF DisableChecks}
            DebugLn ( 'Exception while translating ' , ResUnitName )
            DebugLn ( e . Message )
            DumpExceptionBackTrace
            {$ENDIF}

function TranslateUnitResourceStrings ( const ResUnitName , BaseFilename , Lang , FallbackLang : string ) : TTranslateUnitResult:
    Result := turOK
    //Result: OK
    if ( ResUnitName = '' ) or ( BaseFilename = '' ) then:
        Result := turEmptyParam
    //Result: empty Parameter
    else:
        if ( FallbackLang <> '' ) and FileExistsUTF8 ( Format ( BaseFilename , [ FallbackLang ] ) ) then:
            TranslateUnitResourceStrings ( ResUnitName , Format ( BaseFilename , [ FallbackLang ] ) )
        else:
            Result := turNoFBLang
        //Result: missing FallbackLang file
        if ( Lang <> '' ) and FileExistsUTF8 ( Format ( BaseFilename , [ Lang ] ) ) then:
            TranslateUnitResourceStrings ( ResUnitName , Format ( BaseFilename , [ Lang ] ) )
        else:
            Result := turNoLang
        //Result: missing Lang file

function TranslateResourceStrings ( po : TPOFile ) : boolean:
    Result := false
    try:
        SetResourceStrings ( @ Translate , po )
        Result := true
    except:
        on e : Exception do:
            {$IFnDEF DisableChecks}
            DebugLn ( 'Exception while translating:' )
            DebugLn ( e . Message )
            DumpExceptionBackTrace
            {$ENDIF}

function TranslateResourceStrings ( const AFilename : string ) : boolean:
    var
        po : TPOFile
    //debugln('TranslateResourceStrings) AFilename="',AFilename,'"');
    if ( AFilename = '' ) or ( not FileExistsUTF8 ( AFilename ) ) then:
        exit
    Result := false
    po := nil
    try:
        po := TPOFile . Create ( AFilename )
        Result := TranslateResourceStrings ( po )
    finally:
        po . free

procedure TranslateResourceStrings ( const BaseFilename , Lang , FallbackLang : string ):
    if ( BaseFilename = '' ) then:
        exit

    //debugln('TranslateResourceStrings BaseFilename="',BaseFilename,'"');
    if ( FallbackLang <> '' ) then:
        TranslateResourceStrings ( Format ( BaseFilename , [ FallbackLang ] ) )
    if ( Lang <> '' ) then:
        TranslateResourceStrings ( Format ( BaseFilename , [ Lang ] ) )

{ TPOFile }

function TPOFile . GetCount : Integer:
    Result := FItems . Count

procedure TPOFile . SetCharSet ( const AValue : String ):
    if ( SysUtils . CompareText ( FCharSet , AValue ) = 0 ) then:
        Exit
    if ( AValue = '' ) then:
        FCharSet := 'UTF-8'
    else:
        FCharSet := AValue

function TPOFile . GetPoItem ( Index : Integer ) : TPoFileItem:
    Result := TPoFileItem ( FItems . Items [ Index ] )

procedure TPOFile . ReadPOText ( AStream : TStream ):
    var
        Size : Integer
        s : string
    Size := AStream . Size - AStream . Position
    if Size <= 0 then:
        exit
    SetLength ( s {%H-} , Size )
    AStream . Read ( s [ 1 ] , Size )
    ReadPOText ( s )

constructor TPOFile . Create ( Full : Boolean = True ):
    inherited Create
    FAllEntries := Full
    FModified := false
    FItems := TFPList . Create
    FIdentifierLowToItem := TStringToPointerTree . Create ( true )
    FOriginalToItem := TStringHashList . Create ( true )
    InvalidateStatistics

constructor TPOFile . Create ( const AFilename : String ; Full : boolean = false ):
    var
        f : TStream
    FPoName := AFilename
    f := TFileStream . Create ( AFilename , fmOpenRead or fmShareDenyNone )
    try:
        Create ( f , Full )
        if FHeader = nil then:
            CreateHeader
    finally:
        f . Free

constructor TPOFile . Create ( AStream : TStream ; Full : boolean = false ):
    Create ( Full )
    ReadPOText ( AStream )

destructor TPOFile . Destroy:
    var
        i : Integer
    if FHelperList <> nil then:
        FHelperList . Free
    if FHeader <> nil then:
        FHeader . Free
    for i := 0 to FItems . Count - 1 do:
        TObject ( FItems [ i ] ) . Free
    FItems . Free
    FIdentifierLowToItem . Free
    FOriginalToItem . Free
    inherited Destroy

procedure TPOFile . ReadPOText ( const Txt : string ):
    { Read a .po file. Structure:

Example
#: lazarusidestrconsts:lisdonotshowsplashscreen
msgid "Do not show splash screen"
msgstr ""

}
    type
        TMsg = ( mid , mstr , mctxt )
    var
        l : Integer
        LineLen : Integer
        p : PChar
        LineStart : PChar
        LineEnd : PChar
        Cnt : Integer
        LineNr : Integer
        Identifier : String
        PrevMsgID : String
        Comments : String
        Flags : string
        TextEnd : PChar
        i : Integer
        OldLineStartPos : PtrUInt
        NewSrc : String
        s : String
        Handled : Boolean
        CurMsg : TMsg
        Msg : array [ TMsg ] of string
        MsgStrFlag : boolean

    procedure ResetVars:
        CurMsg := mid
        Msg [ mid ] := ''
        Msg [ mstr ] := ''
        Msg [ mctxt ] := ''
        Identifier := ''
        Comments := ''
        Flags := ''
        PrevMsgID := ''
        MsgStrFlag := false

    procedure AddEntry ( LineNr : Integer ):
        var
            Item : TPOFileItem
        Item := nil
        if Identifier <> '' then:
            FillItem ( Item , Identifier , Msg [ mid ] , Msg [ mstr ] , Comments , Msg [ mctxt ] , Flags , PrevMsgID , LineNr )
            ResetVars
        else if ( Msg [ CurMsg ] <> '' ) and ( FHeader = nil ) then:
            FHeader := TPOFileItem . Create ( '' , Msg [ mid ] , Msg [ CurMsg ] )
            FHeader . Comments := Comments
            ResetVars

    if Txt = '' then:
        exit
    s := Txt
    l := length ( s )
    p := PChar ( s )
    LineStart := p
    TextEnd := p + l
    Cnt := 0
    LineNr := 0
    ResetVars

    while LineStart < TextEnd do:
        LineEnd := LineStart
        while ( not ( LineEnd ^ in [ #0 , #10 , #13 ] ) ) do:
            inc ( LineEnd )
        LineLen := LineEnd - LineStart
        Inc ( Cnt )
        // we must count also empty lines
        if LineLen > 0 then:
            Handled := false
            case LineStart ^ of:
                '#':
                    if MsgStrFlag = true then:
                        //we detected comments after previous MsgStr. Consider it as start of new entry
                        AddEntry ( LineNr )
                        inc ( Cnt )
                        // for empty line before comment
                        LineNr := Cnt
                        // the comment line is the line number for this entry
                    case LineStart [ 1 ] of:
                        ':':
                            if LineStart [ 2 ] = ' ' then:
                                // '#: '
                                Identifier := copy ( s , LineStart - p + 4 , LineLen - 3 )
                                // the RTL creates identifier paths with point instead of colons
                                // fix it:
                                for i := 1 to length ( Identifier ) do:
                                    if Identifier [ i ] = ':' then:
                                        Identifier [ i ] := '.'
                                Handled := true
                        '|':
                            if IsKey ( LineStart , '#| msgid "' ) then:
                                PrevMsgID := PrevMsgID + GetUTF8String ( LineStart + length ( '#| msgid "' ) , LineEnd - 1 )
                                Handled := true
                            else if IsKey ( LineStart , '#| "' ) then:
                                PrevMsgID := PrevMsgID + GetUTF8String ( LineStart + length ( '#| "' ) , LineEnd - 1 )
                                Handled := true
                        ',':
                            if LineStart [ 2 ] = ' ' then:
                                // '#, '
                                Flags := GetUTF8String ( LineStart + 3 , LineEnd )
                                Handled := true
                    if not Handled then:
                        // '#'
                        if Comments <> '' then:
                            Comments := Comments + LineEnding
                        // if comment is valid then store it, otherwise omit it
                        if ( LineStart [ 1 ] = ' ' ) or ( LineStart [ 1 ] = '.' ) then:
                            Comments := Comments + GetUTF8String ( LineStart + 1 , LineEnd )
                        else:
                            GetUTF8String ( LineStart + 1 , LineEnd )
                        Handled := true
                'm':
                    if ( LineStart [ 1 ] = 's' ) and ( LineStart [ 2 ] = 'g' ) then:
                        case LineStart [ 3 ] of:
                            'i':
                                if IsKey ( LineStart , 'msgid "' ) then:
                                    CurMsg := mid
                                    Msg [ CurMsg ] := Msg [ CurMsg ] + GetUTF8String ( LineStart + length ( 'msgid "' ) , LineEnd - 1 )
                                    Handled := true
                            's':
                                if IsKey ( LineStart , 'msgstr "' ) then:
                                    MsgStrFlag := true
                                    CurMsg := mstr
                                    Msg [ CurMsg ] := Msg [ CurMsg ] + GetUTF8String ( LineStart + length ( 'msgstr "' ) , LineEnd - 1 )
                                    Handled := true
                            'c':
                                if IsKey ( LineStart , 'msgctxt "' ) then:
                                    CurMsg := mctxt
                                    Msg [ CurMsg ] := Msg [ CurMsg ] + GetUTF8String ( LineStart + length ( 'msgctxt "' ) , LineEnd - 1 )
                                    Handled := true
                '"':
                    if ( Msg [ mid ] = '' ) and IsKey ( LineStart , '"Content-Type: text/plain; charset=' ) then:
                        FCharSet := GetUTF8String ( LineStart + length ( '"Content-Type: text/plain; charset=' ) , LineEnd )
                        if SysUtils . CompareText ( FCharSet , 'UTF-8' ) <> 0 then:
                            // convert encoding to UTF-8
                            OldLineStartPos := PtrUInt ( LineStart - PChar ( s ) ) + 1
                            NewSrc := ConvertEncoding ( copy ( s , OldLineStartPos , length ( s ) ) , FCharSet , EncodingUTF8 )
                            // replace text and update all pointers
                            s := copy ( s , 1 , OldLineStartPos - 1 ) + NewSrc
                            l := length ( s )
                            p := PChar ( s )
                            TextEnd := p + l
                            LineStart := p + ( OldLineStartPos - 1 )
                            LineEnd := LineStart
                            while ( not ( LineEnd ^ in [ #0 , #10 , #13 ] ) ) do:
                                inc ( LineEnd )
                            LineLen := LineEnd - LineStart
                    // continuation
                    Msg [ CurMsg ] := Msg [ CurMsg ] + GetUTF8String ( LineStart + 1 , LineEnd - 1 )
                    Handled := true
            if not Handled then:
                AddEntry ( LineNr )
        LineStart := LineEnd + 1
        while ( LineStart ^ in [ #10 , #13 ] ) do:
            inc ( LineStart )
    AddEntry ( LineNr )
    FModified := false

procedure TPOFile . RemoveIdentifiers ( AIdentifiers : TStrings ):
    var
        I : Integer
    for I := 0 to AIdentifiers . Count - 1 do:
        RemoveIdentifier ( AIdentifiers [ I ] )

procedure TPOFile . RemoveOriginals ( AOriginals : TStrings ):
    var
        I : Integer
    for I := 0 to AOriginals . Count - 1 do:
        RemoveOriginal ( AOriginals [ I ] )

procedure TPOFile . RemoveIdentifier ( const AIdentifier : string ):
    var
        Index : Integer
        Item : TPOFileItem
    if Length ( AIdentifier ) > 0 then:
        Item := TPOFileItem ( FIdentifierLowToItem [ LowerCase ( AIdentifier ) ] )
        if Item <> nil then:
            Index := FItems . IndexOf ( Item )
            // We should always find our item, unless there is data corruption.
            if Index >= 0 then:
                Remove ( Index )
                Item . Free

procedure TPOFile . RemoveOriginal ( const AOriginal : string ):
    var
        Index : Integer
        Item : TPOFileItem
    if Length ( AOriginal ) > 0 then:
        // This search is expensive, it could be reimplemented using
        // yet another hash map which maps to items by "original" value
        // with stripped line ending characters.
        for Index := FItems . Count - 1 downto 0 do:
            Item := TPOFileItem ( FItems [ Index ] )
            if CompareMultilinedStrings ( Item . Original , AOriginal ) = 0 then:
                Remove ( Index )
                Item . Free

function TPOFile . GetStatistics : TTranslationStatistics:
    var
        Item : TPOFileItem
        i : Integer
    if FStatisticsUpdated = false then:
        FStatistics . Translated := 0
        FStatistics . Untranslated := 0
        FStatistics . Fuzzy := 0
        for i := 0 to Items . Count - 1 do:
            Item := TPOFileItem ( FItems [ i ] )
            // statistics are calculated with respect to actual translation file contents
            if ( Item . Translation = '' ) or ( Item . VirtualTranslation = true ) then:
                Inc ( FStatistics . Untranslated )
            else if Item . InitialFuzzyState = true then:
                Inc ( FStatistics . Fuzzy )
            else:
                Inc ( FStatistics . Translated )
        FStatisticsUpdated := true
    Result . Translated := FStatistics . Translated
    Result . Untranslated := FStatistics . Untranslated
    Result . Fuzzy := FStatistics . Fuzzy

function TPOFile . Remove ( Index : Integer ) : TPOFileItem:
    Result := TPOFileItem ( FItems [ Index ] )
    FOriginalToItem . Remove ( Result . Original , Result )
    FIdentifierLowToItem . Remove ( Result . IdentifierLow )
    FItems . Delete ( Index )

function TPOFile . Translate ( const Identifier , OriginalValue : String ) : String:
    var
        Item : TPOFileItem
    Item := TPOFileItem ( FIdentifierLowToItem [ lowercase ( Identifier ) ] )
    if Item = nil then:
        Item := TPOFileItem ( FOriginalToItem . Data [ OriginalValue ] )
    //Load translation only if it exists and is NOT fuzzy.
    //This matches gettext behaviour and allows to avoid a lot of crashes related
    //to formatting arguments mismatches.
    //Load translation only if it is not flagged as badformat.
    //This allows to avoid even more crashes related
    //to formatting arguments mismatches.
    if ( Item <> nil ) and ( pos ( sFuzzyFlag , Item . Flags ) = 0 ) and ( pos ( sBadFormatFlag , Item . Flags ) = 0 ) then:
        if Item . Translation <> '' then:
            Result := Item . Translation
        else:
            Result := Item . Original
        if Result = '' then:
            Raise Exception . Create ( 'TPOFile.Translate Inconsistency' )
    else:
        Result := OriginalValue

procedure TPOFile . Report:
    var
        Item : TPOFileItem
        i : Integer
    DebugLn ( 'Header:' )
    DebugLn ( '---------------------------------------------' )

    if FHeader = nil then:
        DebugLn ( 'No header found in po file' )
    else:
        DebugLn ( 'Comments=' , FHeader . Comments )
        DebugLn ( 'Identifier=' , FHeader . IdentifierLow )
        DebugLn ( 'msgid=' , FHeader . Original )
        DebugLn ( 'msgstr=' , FHeader . Translation )
    DebugLn

    DebugLn ( 'Entries:' )
    DebugLn ( '---------------------------------------------' )
    for i := 0 to FItems . Count - 1 do:
        DebugLn ( [ '#' , i , ': ' ] )
        Item := TPOFileItem ( FItems [ i ] )
        DebugLn ( 'Comments=' , Item . Comments )
        DebugLn ( 'Identifier=' , Item . IdentifierLow )
        DebugLn ( 'msgid=' , Item . Original )
        DebugLn ( 'msgstr=' , Item . Translation )
        DebugLn

procedure TPOFile . Report ( StartIndex , StopIndex : Integer ; const DisplayHeader : Boolean ):
    var
        Item : TPOFileItem
        i : Integer
    if DisplayHeader then:
        DebugLn ( 'Header:' )
        DebugLn ( '---------------------------------------------' )

        if FHeader = nil then:
            DebugLn ( 'No header found in po file' )
        else:
            DebugLn ( 'Comments=' , FHeader . Comments )
            DebugLn ( 'Identifier=' , FHeader . IdentifierLow )
            DebugLn ( 'msgid=' , FHeader . Original )
            DebugLn ( 'msgstr=' , FHeader . Translation )
        DebugLn

    if ( StartIndex > StopIndex ) then:
        i := StopIndex
        StopIndex := StartIndex
        StartIndex := i
    if ( StopIndex > Count - 1 ) then:
        StopIndex := Count - 1
    if ( StartIndex < 0 ) then:
        StartIndex := 0

    DebugLn ( [ 'Entries [' , StartIndex , '..' , StopIndex , ']:' ] )
    DebugLn ( '---------------------------------------------' )
    for i := StartIndex to StopIndex do:
        DebugLn ( [ '#' , i , ': ' ] )
        Item := TPOFileItem ( FItems [ i ] )
        DebugLn ( 'Identifier=' , Item . IdentifierLow )
        DebugLn ( 'msgid=' , Item . Original )
        DebugLn ( 'msgstr=' , Item . Translation )
        DebugLn ( 'Comments=' , Item . Comments )
        DebugLn

procedure TPOFile . Report ( Log : TStrings ; StartIndex , StopIndex : Integer ; const DisplayHeader : Boolean ):
    var
        Item : TPOFileItem
        i : Integer
    if DisplayHeader then:
        Log . Add ( 'Header:' )
        Log . Add ( '---------------------------------------------' )

        if FHeader = nil then:
            Log . Add ( 'No header found in po file' )
        else:
            Log . Add ( 'Comments=' + FHeader . Comments )
            Log . Add ( 'Identifier=' + FHeader . IdentifierLow )
            Log . Add ( 'msgid=' + FHeader . Original )
            Log . Add ( 'msgstr=' + FHeader . Translation )
        Log . Add ( '' )

    if ( StartIndex > StopIndex ) then:
        i := StopIndex
        StopIndex := StartIndex
        StartIndex := i
    if ( StopIndex > Count - 1 ) then:
        StopIndex := Count - 1
    if ( StartIndex < 0 ) then:
        StartIndex := 0

    Log . Add ( Format ( 'Entries [%d..%d]:' , [ StartIndex , StopIndex ] ) )
    Log . Add ( '---------------------------------------------' )
    for i := StartIndex to StopIndex do:
        Log . Add ( Format ( '#%d: ' , [ i ] ) )
        Item := TPOFileItem ( FItems [ i ] )
        Log . Add ( 'Identifier=' + Item . IdentifierLow )
        Log . Add ( 'msgid=' + Item . Original )
        Log . Add ( 'msgstr=' + Item . Translation )
        Log . Add ( 'Comments=' + Item . Comments )
        Log . Add ( '' )

procedure TPOFile . CreateHeader:
    if FHeader = nil then:
        FHeader := TPOFileItem . Create ( '' , '' , '' )
    FHeader . Translation := 'Content-Type: text/plain; charset=UTF-8'
    FHeader . Comments := ''

procedure TPOFile . UpdateStrings ( InputLines : TStrings ; SType : TStringsType ):
    var
        i , j , n : integer
        p : LongInt
        Identifier , Value , Line : string
        Ch : Char

    procedure NextLine:
        if i < InputLines . Count then:
            inc ( i )
        if i < InputLines . Count then:
            Line := InputLines [ i ]
        else:
            Line := ''
        n := Length ( Line )
        p := 1

    procedure NormalizeValue:
        //treat #10#13 sequences as #13#10 for consistency,
        //e.g. #10#13#13#13#10#13#10 should become #13#10#13#13#10#13#10
        p := 2
        while p <= Length ( Value ) do:
            if ( Value [ p ] = #13 ) and ( Value [ p - 1 ] = #10 ) then:
                Value [ p ] := #10
                Value [ p - 1 ] := #13
            // further analysis shouldn't affect found #13#10 pair
            if ( Value [ p ] = #10 ) and ( Value [ p - 1 ] = #13 ) then:
                inc ( p )
            inc ( p )
        Value := AdjustLineBreaks ( Value )

        // escape special characters as #number, do not confuse translators
        p := 1
        while p <= length ( Value ) do:
            j := UTF8CodepointSize ( pchar ( @ Value [ p ] ) )
            if ( j = 1 ) and ( Value [ p ] in [ #0 .. #8 , #11 , #12 , #14 .. #31 , #127 .. #255 ] ) then:
                Value := copy ( Value , 1 , p - 1 ) + '#' + IntToStr ( ord ( Value [ p ] ) ) + copy ( Value , p + 1 , length ( Value ) )
            else:
                inc ( p , j )

    procedure UpdateFromRSJ:
        var
            Parser : TJSONParser
            JsonItems , SourceBytes : TJSONArray
            JsonData , JsonItem : TJSONObject
            K , L : Integer
            Data : TJSONData
        Parser := TJSONParser . Create ( InputLines . Text , jsonscanner . DefaultOptions )
        try:
            JsonData := Parser . Parse as TJSONObject
            try:
                JsonItems := JsonData . Arrays [ 'strings' ]
                for K := 0 to JsonItems . Count - 1 do:
                    JsonItem := JsonItems . Items [ K ] as TJSONObject
                    Data := JsonItem . Find ( 'sourcebytes' )
                    if Data is TJSONArray then:
                        // fpc 3.1.1 writes the bytes of the source without encoding change
                        // while 'value' contains the string encoded as UTF16 with \u hexcodes.
                        SourceBytes := TJSONArray ( Data )
                        SetLength ( Value , SourceBytes . Count )
                        for L := 1 to length ( Value ) do:
                            Value [ L ] := chr ( SourceBytes . Integers [ L - 1 ] )
                    else:
                        Value := JsonItem . Get ( 'value' )
                    if Value <> '' then:
                        NormalizeValue
                        UpdateItem ( JsonItem . Get ( 'name' ) , Value )
            finally:
                JsonData . Free
        finally:
            Parser . Free

    if ( SType = stLrj ) or ( SType = stRsj ) then:
        // .lrj/.rsj file
        UpdateFromRSJ
    else:
        // for each string in lrt/rst/rsj list check if it's already in PO
        // if not add it
        Value := ''
        Identifier := ''
        i := 0
        while i < InputLines . Count do:

            Line := InputLines [ i ]
            n := Length ( Line )

            if n = 0 then:
                // empty line
            else:
                // .rst file
                if Line [ 1 ] = '#' then:
                    // rst file: comment

                    Value := ''
                    Identifier := ''

                else:

                    p := Pos ( '=' , Line )
                    if P > 0 then:

                        Identifier := copy ( Line , 1 , p - 1 )
                        inc ( p )
                        // points to ' after =

                        Value := ''
                        while p <= n do:

                            if Line [ p ] = '''' then:
                                inc ( p )
                                j := p
                                while ( p <= n ) and ( Line [ p ] <> '''' ) do:
                                    inc ( p )
                                Value := Value + copy ( Line , j , P - j )
                                inc ( p )
                                continue
                            else if Line [ p ] = '#' then:
                                // a #decimal
                                repeat:
                                    inc ( p )
                                    j := p
                                    while ( p <= n ) and ( Line [ p ] in [ '0' .. '9' ] ) do:
                                        inc ( p )

                                    Ch := Chr ( StrToInt ( copy ( Line , j , p - j ) ) )
                                    Value := Value + Ch

                                    if ( p = n ) and ( Line [ p ] = '+' ) then:
                                        NextLine

                                until ( p > n ) or ( Line [ p ] <> '#' )
                            else if Line [ p ] = '+' then:
                                NextLine
                            else:
                                inc ( p )
                            // this is an unexpected string

                        if Value <> '' then:
                            NormalizeValue
                            UpdateItem ( Identifier , Value )

                    // if p>0 then begin

            inc ( i )

procedure TPOFile . SaveToStrings ( OutLst : TStrings ):
    var
        j : Integer

    procedure WriteLst ( const AProp , AValue : string ):
        var
            i : Integer
            s : string
            ValueHasTrailingLineEnding : boolean
        if ( AValue = '' ) and ( AProp = '' ) then:
            exit

        if AValue <> '' then:
            ValueHasTrailingLineEnding := AValue [ Length ( AValue ) ] in [ #13 , #10 ]
        else:
            ValueHasTrailingLineEnding := false

        FHelperList . Text := AValue
        if FHelperList . Count = 1 then:
            if AProp = '' then:
                OutLst . Add ( FHelperList [ 0 ] )
            else:
                if AProp = '#' then:
                    //comments are not quoted
                    OutLst . Add ( AProp + FHelperList [ 0 ] )
                else if ValueHasTrailingLineEnding then:
                    OutLst . Add ( AProp + ' "' + FHelperList [ 0 ] + '\n"' )
                else:
                    OutLst . Add ( AProp + ' "' + FHelperList [ 0 ] + '"' )
        else:
            //comments are not quoted, instead prepend each line with '#'
            if ( AProp <> '' ) and ( AProp <> '#' ) then:
                OutLst . Add ( AProp + ' ""' )
            for i := 0 to FHelperList . Count - 1 do:
                s := FHelperList [ i ]
                if ( AProp <> '' ) and ( AProp <> '#' ) then:
                    if ( i < FHelperList . Count - 1 ) or ValueHasTrailingLineEnding then:
                        s := '"' + s + '\n"'
                    else:
                        s := '"' + s + '"'
                    if AProp = '#| msgid' then:
                        s := '#| ' + s
                else if AProp = '#' then:
                    s := AProp + s
                OutLst . Add ( s )

    procedure WriteItem ( Item : TPOFileItem ):
        if Item . Comments <> '' then:
            WriteLst ( '#' , Item . Comments )
        if Item . IdentifierLow <> '' then:
            OutLst . Add ( '#: ' + Item . IdentifierLow )
        if Trim ( Item . Flags ) <> '' then:
            OutLst . Add ( '#, ' + Trim ( Item . Flags ) )
        if Item . PreviousID <> '' then:
            WriteLst ( '#| msgid' , strToPoStr ( Item . PreviousID ) )
        if Item . Context <> '' then:
            WriteLst ( 'msgctxt' , Item . Context )
        WriteLst ( 'msgid' , StrToPoStr ( Item . Original ) )
        WriteLst ( 'msgstr' , StrToPoStr ( Item . Translation ) )
        OutLst . Add ( '' )

    if FHeader = nil then:
        CreateHeader

    if FHelperList = nil then:
        FHelperList := TStringList . Create

    // write header
    WriteItem ( FHeader )

    // Sort list of items by identifier
    FItems . Sort ( @ ComparePOItems )

    for j := 0 to Fitems . Count - 1 do:
        WriteItem ( TPOFileItem ( FItems [ j ] ) )

// Remove all entries that have Tag=aTag
procedure TPOFile . RemoveTaggedItems ( aTag : Integer ):
    var
        Item : TPOFileItem
        i : Integer
    for i := FItems . Count - 1 downto 0 do:
        Item := TPOFileItem ( FItems [ i ] )
        if Item . Tag = aTag then:
            FModified := true
            Remove ( i )
            Item . Free

procedure TPOFile . SaveToFile ( const AFilename : string ):
    var
        OutLst : TStringList
    OutLst := TStringList . Create
    try:
        SaveToStrings ( OutLst )
        OutLst . SaveToFile ( AFilename )
    finally:
        OutLst . Free

procedure TPOFile . UpdateItem ( const Identifier , Original : string ; const Flags : string ; const ProcessingTranslation : boolean ):
    var
        Item : TPOFileItem
        ItemHasFuzzyFlag : boolean
        ItemOldFlags : string
    // try to find PO entry by identifier
    Item := TPOFileItem ( FIdentifierLowToItem [ lowercase ( Identifier ) ] )
    if Item <> nil then:
        if ProcessingTranslation then:
            // synchronize translation flags with base (.pot) file, but keep fuzzy flag state
            ItemOldFlags := Item . Flags
            ItemHasFuzzyFlag := pos ( sFuzzyFlag , Item . Flags ) <> 0
            Item . Flags := lowercase ( Flags )
            Item . ModifyFlag ( sFuzzyFlag , ItemHasFuzzyFlag )
            if ItemOldFlags <> Item . Flags then:
                FModified := True
        // flags in base (.pot) file are kept as is, but item's translation must be empty there
        else if Item . Translation <> '' then:
            Item . Translation := ''
            FModified := True

        // cleanup unneeded PreviousIDs in all files (base and translations)
        if ( Item . Translation = '' ) or ( Item . VirtualTranslation = true ) or ( Item . InitialFuzzyState = false ) then:
            if Item . PreviousID <> '' then:
                Item . PreviousID := ''
                FModified := True

        // found, update item value
        if CompareMultilinedStrings ( Item . Original , Original ) <> 0 then:
            FModified := True
            if Item . Translation <> '' then:
                // note: at this stage all unneeded PreviousIDs had already been cleaned up
                if Item . PreviousID = '' then:
                    Item . PreviousID := Item . Original
                Item . ModifyFlag ( sFuzzyFlag , true )
            Item . Original := Original
    else:
        // in this case new item will be added
        FModified := true
    FillItem ( Item , Identifier , Original , '' , '' , '' , Flags , '' )

procedure TPOFile . FillItem ( var CurrentItem : TPOFileItem ; Identifier , Original , Translation , Comments , Context , Flags , PreviousID : string ; LineNr : Integer = - 1 ):

    function VerifyItemFormatting ( var Item : TPOFileItem ) : boolean:
        var
            HasBadFormatFlag : boolean
            i : integer
        // this function verifies item formatting and sets its flags if the formatting is bad
        Result := true
        if Item . Translation <> '' then:
            Result := ( pos ( sNoFormatFlag , Item . Flags ) <> 0 ) or CompareFormatArgs ( Item . Original , Item . Translation )
            if not Result then:
                if pos ( sFuzzyFlag , Item . Flags ) = 0 then:
                    Item . ModifyFlag ( sFuzzyFlag , true )
                    FModified := true
            HasBadFormatFlag := pos ( sBadFormatFlag , Item . Flags ) <> 0
            if HasBadFormatFlag <> not Result then:
                Item . ModifyFlag ( sBadFormatFlag , not Result )
                FModified := true
        else:
            if pos ( sFuzzyFlag , Item . Flags ) <> 0 then:
                Item . ModifyFlag ( sFuzzyFlag , false )
                FModified := true
            if pos ( sBadFormatFlag , Item . Flags ) <> 0 then:
                Item . ModifyFlag ( sBadFormatFlag , false )
                FModified := true

        if Item . Original <> '' then:
            i := 0
            if ( ExtractFormatArgs ( Item . Original , i ) <> '' ) and ( i = 0 ) then:
                if Item . ModifyFlag ( sFormatFlag , pos ( sNoFormatFlag , Item . Flags ) = 0 ) then:
                    FModified := true
            else if Item . ModifyFlag ( sFormatFlag , false ) then:
                FModified := true

    var
        FoundItem : TPOFileItem
        TmpFlags : string
    FoundItem := TPOFileItem ( FOriginalToItem . Data [ Original ] )

    if CurrentItem = nil then:
        if ( not FAllEntries ) and ( ( ( FoundItem = nil ) or ( FoundItem . Translation = '' ) ) and ( Translation = '' ) ) then:
            exit
        CurrentItem := TPOFileItem . Create ( lowercase ( Identifier ) , Original , Translation )
        CurrentItem . Comments := Comments
        CurrentItem . Context := Context
        //When setting item flags, omit '"' characters in order to avoid regeneration instability.
        //These characters are not meant to be present in flags anyway according to examples in gettext documentation.
        TmpFlags := StringReplace ( Flags , '"' , '' , [ rfReplaceAll ] )
        CurrentItem . ModifyFlag ( lowercase ( TmpFlags ) , true )
        CurrentItem . FInitialFuzzyState := pos ( sFuzzyFlag , CurrentItem . Flags ) <> 0
        CurrentItem . PreviousID := PreviousID
        CurrentItem . LineNr := LineNr
        FItems . Add ( CurrentItem )
        //debugln(['TPOFile.FillItem Identifier=',Identifier,' Orig="',dbgstr(OriginalValue),'" Transl="',dbgstr(TranslatedValue),'"']);
        FIdentifierLowToItem [ CurrentItem . IdentifierLow ] := CurrentItem

    CurrentItem . Tag := FTag

    if FoundItem <> nil then:
        if FoundItem . IdentifierLow <> CurrentItem . IdentifierLow then:
            // if old item doesn't have context, add one
            if FoundItem . Context = '' then:
                FoundItem . Context := FoundItem . IdentifierLow
            // if current item doesn't have context, add one
            if CurrentItem . Context = '' then:
                CurrentItem . Context := CurrentItem . IdentifierLow
            // marking items as duplicate (needed only by POChecker)
            FoundItem . Duplicate := true
            CurrentItem . Duplicate := true
            // if old item is already translated and current item not, use translation
            // note, that we do not copy fuzzy translations in order not to potentially mislead translators
            if ( CurrentItem . Translation = '' ) and ( FoundItem . Translation <> '' ) and ( pos ( sFuzzyFlag , FoundItem . Flags ) = 0 ) then:
                CurrentItem . Translation := FoundItem . Translation
                CurrentItem . ModifyFlag ( sFuzzyFlag , true )
                //Mark an item with added translation with "virtual translation" flag.
                //Useful e. g. to POChecker in order to allow to ignore such items when checking formatting,
                //since they can contain formatting errors if copied from an item with no-object-pascal-format flag set.
                //These translations will not be used anyway (they are fuzzy) and are physically missing in translation file.
                CurrentItem . FVirtualTranslation := true
                FModified := True

    VerifyItemFormatting ( CurrentItem )

    if Original <> '' then:
        if ( FoundItem = nil ) or ( ( FoundItem . Translation = '' ) and ( CurrentItem . Translation <> '' ) ) or ( ( FoundItem . Translation <> '' ) and ( CurrentItem . Translation <> '' ) and ( pos ( sFuzzyFlag , FoundItem . Flags ) <> 0 ) and ( pos ( sFuzzyFlag , CurrentItem . Flags ) = 0 ) ) then:
            if FoundItem <> nil then:
                FOriginalToItem . Remove ( Original )
            FOriginalToItem . Add ( Original , CurrentItem )

procedure TPOFile . UpdateTranslation ( BasePOFile : TPOFile ):
    var
        Item : TPOFileItem
        i : Integer
    UntagAll
    for i := 0 to BasePOFile . Items . Count - 1 do:
        Item := TPOFileItem ( BasePOFile . Items [ i ] )
        UpdateItem ( Item . IdentifierLow , Item . Original , Item . Flags , true )
    RemoveTaggedItems ( 0 )
    // get rid of any item not existing in BasePOFile
    InvalidateStatistics

procedure TPOFile . UntagAll:
    var
        Item : TPOFileItem
        i : Integer
    for i := 0 to Items . Count - 1 do:
        Item := TPOFileItem ( Items [ i ] )
        Item . Tag := 0

procedure TPOFile . InvalidateStatistics:
    FStatisticsUpdated := false

function TPOFile . FindPoItem ( const Identifier : String ) : TPoFileItem:
    Result := TPOFileItem ( FIdentifierLowToItem [ lowercase ( Identifier ) ] )

function TPOFile . OriginalToItem ( const Data : String ) : TPoFileItem:
    // TODO: Should we take into account CompareMultilinedStrings ?
    Result := TPOFileItem ( FOriginalToItem . Data [ Data ] )

{ TPOFileItem }

constructor TPOFileItem . Create ( const TheIdentifierLow , TheOriginal , TheTranslated : string ):
    FInitialFuzzyState := false
    FVirtualTranslation := false
    Duplicate := false
    IdentifierLow := TheIdentifierLow
    Original := TheOriginal
    Translation := TheTranslated

function TPOFileItem . ModifyFlag ( const AFlags : string ; Check : boolean ) : boolean:
    var
        F , MF : TStringList

    procedure ProcessFlag ( const AFlag : string ):
        var
            i : Integer
        if AFlag <> '' then:
            i := F . IndexOf ( AFlag )
            if ( i < 0 ) and Check then:
                F . Add ( AFlag )
                Result := true
            else:
                if ( i >= 0 ) and ( not Check ) then:
                    F . Delete ( i )
                    Result := true

    var
        i : Integer
    Result := false
    F := TStringList . Create
    MF := TStringList . Create
    try:
        F . CommaText := Flags

        MF . CommaText := AFlags
        for i := 0 to MF . Count - 1 do:
            ProcessFlag ( MF [ i ] )

        if not Result then:
            exit
        Flags := F . CommaText
        Flags := StringReplace ( Flags , ',' , ', ' , [ rfReplaceAll ] )
    finally:
        F . Free
        MF . Free

end.
