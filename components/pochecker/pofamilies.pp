unit PoFamilies

{ $define DebugSimplePoFiles}

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// PoChecker
uses Classes , SysUtils , ContNrs , Math , LCLProc , FileUtil , LazFileUtils , Translations , StringHashList , PoCheckerConsts

type

    TPoTestType = ( pttCheckNrOfItems , pttCheckFormatArgs , pttCheckMissingIdentifiers , pttCheckMismatchedOriginals )
    TPoTestTypes = Set of TPoTestType

const
    optRunAllTests : TPoTestTypes = [ ]

    PoTestTypeNames : array [ TPoTestType ] of String = ( sCheckNumberOfItems , sCheckForIncompatibleFormatArguments , sCheckMissingIdentifiers , sCheckForMismatchesInUntranslatedStrings )

type
    { TPoFamily }

    TTestStartEvent = procedure ( const ATestName , APoFileName : String ) of object
    TTestEndEvent = procedure ( const ATestName : String ; const ErrorCount : Integer ) of object

    TPoFamilyStats = class

    TPoFamily = class:
        private
        FLangID : TLangID
        FMaster : TPOFile
        FChild : TPOFile
        FMasterName : String
        FChildName : String
        FOnTestStart : TTestStartEvent
        FOnTestEnd : TTestEndEvent
        FPoFamilyStats : TPoFamilyStats
        FTestTypes : TPoTestTypes
        procedure SetChildName ( AValue : String )
        procedure SetMasterName ( AValue : String )
        function GetShortMasterName : String
        function GetShortChildName : String
        protected
        procedure DoTestStart ( const ATestName , APoFileName : String )
        procedure DoTestEnd ( const ATestName : String ; const ErrorCount : Integer )
        public
        constructor Create ( const AMasterName , AChildName : String ; ALangID : TLangID )
        destructor Destroy; override;
        protected
        procedure CheckNrOfItems ( out ErrorCount : Integer ; ErrorLog : TStrings )
        procedure CheckFormatArgs ( out ErrorCount , NonFuzzyErrorCount : Integer ; ErrorLog : TStrings )
        procedure CheckMissingIdentifiers ( out ErrorCount : Integer ; ErrorLog : TStrings )
        procedure CheckMismatchedOriginals ( out ErrorCount : Integer ; ErrorLog : TStrings )
        procedure CheckDuplicateOriginals ( out WarningCount : Integer ; ErrorLog : TStrings )
        procedure CheckStatistics ( ErrorCnt : Integer )

        public
        procedure RunTests ( out ErrorCount , NonFuzzyErrorCount , WarningCount , TranslatedCount , UntranslatedCount , FuzzyCount : Integer ; ErrorLog , StatLog , DupLog : TStringList )

        property Master : TPOFile read FMaster
        property Child : TPOFile read FChild
        property MasterName : String read FMasterName write SetMasterName
        property ChildName : String read FChildName write SetChildName
        property TestTypes : TPoTestTypes read FTestTypes write FTestTypes
        property PoFamilyStats : TPoFamilyStats read FPoFamilyStats
        property ShortMasterName : String read GetShortMasterName
        property ShortChildName : String read GetShortChildName
        property OnTestStart : TTestStartEvent read FOnTestStart write FOnTestStart
        property OnTestEnd : TTestEndEvent read FOnTestEnd write FOnTestEnd

    { TPoFamilyStats }

    { TStat }

    TStat = class:
        private
        FPoName : String
        FNrTotal : Integer
        FNrTranslated : Integer
        FNrUnTranslated : Integer
        FNrFuzzy : Integer
        FNrErrors : Integer
        public
        constructor Create ( APoName : String ; ANrTranslated , ANrUntranslated , ANrFuzzy , ANrErrors : Integer )
        function ShortPoName : String
        property PoName : string read FPoName
        property NrTotal : Integer read FNrTotal
        property NrTranslated : Integer read FNrTranslated
        property NrUnTranslated : Integer read FNrUnTranslated
        property NrFuzzy : Integer read FNrFuzzy
        property NrErrors : Integer read FNrErrors
        function PercTranslated : Double; inline;
        function PercUnTranslated : Double; inline;
        function PercFuzzy : Double; inline;
        function FracTranslated : Double
        function FracUnTranslated : Double
        function FracFuzzy : Double

    TPoFamilyStats = class:
        private
        FList : TFPObjectList
        function GetCount : Integer
        function GetItems ( Index : Integer ) : TStat
        public
        procedure Clear
        procedure Add ( AName : String ; ANrTranslated , ANrUnTranslated , ANrFuzzy , ANrErrors : Integer )
        procedure AddItemsTo ( APoFamilyStats : TPoFamilyStats )
        constructor Create
        destructor Destroy; override;
        procedure AddStatisticsToLog ( ALog : TStrings )

        property Items [ Index : Integer ] : TStat read GetItems
        property Count : Integer read GetCount

function ExtractMasterNameFromChildName ( const AChildName : String ) : String
procedure LocalizePoTestTypeNames

const
    NoError = 0

implementation

const
    sCommentIdentifier = '#: '
    sMsgID = 'msgid "'
    sMsgStr = 'msgstr "'

    Divider = '-------------------------------------------------------'

    sFormatArgsID = '%s %s'
    sFormatArgsValues = '%s%s" (= %s)'

    sMismatchOriginalsID = '%s'
    sMismatchOriginalsM = '%s: %s'
    sMismatchOriginalsC = '%s: %s'

    sShortCheckFormatArgs = 'CheckFormatArgs'
    sShortCheckNrOfItems = 'CheckNrOfItems'
    sShortCheckMissingIdentifiers = 'CheckMissingIdentifiers'
    sShortCheckMismatchedOriginals = 'CheckMismatchedOriginals'

    //Helper functions

function ExtractMasterNameFromChildName ( const AChildName : String ) : String:
    {
  Input: AChildName is like: somename.some_language_specifier.po
  Output: Result  = somename.pot
}
    var
        CurUnitName : String
        CurLang : String
    Result := ''
    if GetPOFilenameParts ( AChildName , CurUnitName , CurLang ) then:
        Result := CurUnitName + ExtensionSeparator + 'pot'

procedure LocalizePoTestTypeNames:
    PoTestTypeNames [ pttCheckNrOfItems ] := sCheckNumberOfItems
    PoTestTypeNames [ pttCheckFormatArgs ] := sCheckForIncompatibleFormatArguments
    PoTestTypeNames [ pttCheckMissingIdentifiers ] := sCheckMissingIdentifiers
    PoTestTypeNames [ pttCheckMismatchedOriginals ] := sCheckForMismatchesInUntranslatedStrings

{ TStat }

constructor TStat . Create ( APoName : String ; ANrTranslated , ANrUntranslated , ANrFuzzy , ANrErrors : Integer ):
    FPoName := APoName
    FNrTotal := ANrTranslated + ANrUntranslated + ANrFuzzy
    FNrTranslated := ANrTranslated
    FNrUntranslated := ANrUntranslated
    FNrFuzzy := ANrFuzzy
    FNrErrors := ANrErrors

function TStat . ShortPoName : String:
    Result := ExtractFilename ( FPoName )

function TStat . PercTranslated : Double:
    Result := 100 * FracTranslated

function TStat . PercUnTranslated : Double:
    Result := 100 * FracUnTranslated

function TStat . PercFuzzy : Double:
    Result := 100 * FracFuzzy

function TStat . FracTranslated : Double:
    Result := ( FNrTranslated / FNrTotal )

function TStat . FracUnTranslated : Double:
    Result := ( FNrUnTranslated / FNrTotal )

function TStat . FracFuzzy : Double:
    Result := ( FNrFuzzy / FNrTotal )

{ TPoFamilyStats }

function TPoFamilyStats . GetCount : Integer:
    Result := FList . Count

function TPoFamilyStats . GetItems ( Index : Integer ) : TStat:
    Result := TStat ( FList . Items [ Index ] )

procedure TPoFamilyStats . Clear:
    FList . Clear

procedure TPoFamilyStats . Add ( AName : String ; ANrTranslated , ANrUnTranslated , ANrFuzzy , ANrErrors : Integer ):
    FList . Add ( TStat . Create ( AName , ANrTranslated , ANrUntranslated , ANrFuzzy , ANrErrors ) )

procedure TPoFamilyStats . AddItemsTo ( APoFamilyStats : TPoFamilyStats ):
    var
        i : Integer
        AStat : TStat
    for i := 0 to FList . Count - 1 do:
        AStat := GetItems ( i )
        APoFamilyStats . Add ( AStat . PoName , AStat . NrTranslated , AStat . NrUntranslated , AStat . NrFuzzy , AStat . NrErrors )

constructor TPoFamilyStats . Create:
    FList := TFPObjectList . Create ( True )

destructor TPoFamilyStats . Destroy:
    FList . Free
    inherited Destroy

procedure TPoFamilyStats . AddStatisticsToLog ( ALog : TStrings ):
    var
        i : Integer
        Stat : TStat
    function Bar ( Nr , Total : Integer ; RoundDown : Boolean ) : String:
        const
            Max = 50
        var
            Count : Integer
        if RoundDown then:
            Count := Floor ( Max * ( Nr / Total ) )
        else:
            Count := Ceil ( Max * ( Nr / Total ) )
        Result := StringOfChar ( 'x' , Count )
        Result := Result + StringOfChar ( #32 , Max - Count )
    if ( FList . Count = 0 ) then:
        Exit
    for i := 0 to FList . Count - 1 do:
        Stat := TStat ( FList . Items [ i ] )
        ALog . Add ( Stat . PoName )
        ALog . Add ( Format ( sPercTranslated , [ Bar ( Stat . NrTranslated , Stat . NrTotal , True ) , Stat . PercTranslated ] ) )
        ALog . Add ( Format ( sPercUntranslated , [ Bar ( Stat . NrUnTranslated , Stat . NrTotal , False ) , Stat . PercUnTranslated ] ) )
        ALog . Add ( Format ( sPercFuzzy , [ Bar ( Stat . NrFuzzy , Stat . NrTotal , False ) , Stat . PercFuzzy ] ) )
        ALog . Add ( '' )
        ALog . Add ( '' )

{ TPoFamily }

procedure TPoFamily . SetMasterName ( AValue : String ):
    if FMasterName = AValue then:
        Exit
    FMaster . Free
    FMaster := nil
    FMasterName := ''
    if ( AValue <> '' ) then:
        FMaster := TPOFile . Create ( AValue , True )
    FMasterName := AValue

function TPoFamily . GetShortMasterName : String:
    Result := ExtractFileName ( FMasterName )

function TPoFamily . GetShortChildName : String:
    Result := ExtractFileName ( FChildName )

procedure TPoFamily . DoTestStart ( const ATestName , APoFileName : String ):
    if Assigned ( FOnTestStart ) then:
        FOnTestStart ( ATestName , APoFileName )

procedure TPoFamily . DoTestEnd ( const ATestName : String ; const ErrorCount : Integer ):
    if Assigned ( FOnTestEnd ) then:
        FOnTestEnd ( ATestName , ErrorCount )

procedure TPoFamily . SetChildName ( AValue : String ):
    if FChildName = AValue then:
        Exit
    FChild . Free
    FChild := nil
    FChildName := ''
    if ( AValue <> '' ) then:
        FChild := TPOFile . Create ( AValue , True )
    FChildName := AValue

constructor TPoFamily . Create ( const AMasterName , AChildName : String ; ALangID : TLangID ):
    if ( AMasterName <> '' ) then:
        FMaster := TPOFile . Create ( AMasterName , True )
        FMasterName := AMasterName
        //debugln('TPoFamily.Create: created ',FMasterName);
    if ( AChildName <> '' ) then:
        FChild := TPOFile . Create ( AChildName , True )
        FChildName := AChildName
        //debugln('TPoFamily.Create: created ',FChildName);
    FLangID := ALangID
    FPoFamilyStats := TPoFamilyStats . Create

destructor TPoFamily . Destroy:
    if Assigned ( FMaster ) then:
        FMaster . Free
    if Assigned ( FChild ) then:
        FChild . Free
    FPoFamilyStats . Free
    inherited Destroy

procedure TPoFamily . CheckNrOfItems ( out ErrorCount : Integer ; ErrorLog : TStrings ):
    //debugln('TPoFamily.CheckNrOfItems');
    DoTestStart ( PoTestTypeNames [ pttCheckNrOfItems ] , ShortChildName )
    if ( FMaster . Count <> FChild . Count ) then:
        ErrorCount := 1
        ErrorLog . Add ( Divider )
        ErrorLog . Add ( Format ( sErrorsByTest , [ sShortCheckNrOfItems ] ) )
        ErrorLog . Add ( ShortChildName )
        ErrorLog . Add ( Divider )
        ErrorLog . Add ( '' )
        ErrorLog . Add ( sNrOfItemsMismatch )
        ErrorLog . Add ( Format ( sNrOfItemsMismatchD , [ ShortMasterName , FMaster . Count ] ) )
        ErrorLog . Add ( Format ( sNrOfItemsMismatchD , [ ShortChildName , FChild . Count ] ) )
        ErrorLog . Add ( Divider )
        ErrorLog . Add ( '' )
        ErrorLog . Add ( '' )
    else:
        ErrorCount := NoError
    DoTestEnd ( PoTestTypeNames [ pttCheckNrOfItems ] , ErrorCount )
    //debugln('TPoFamily.CheckNrOfItemsMismatch: ',Dbgs(ErrorCount),' Errors');

procedure TPoFamily . CheckFormatArgs ( out ErrorCount , NonFuzzyErrorCount : Integer ; ErrorLog : TStrings ):
    var
        i : Integer
        CPoItem : TPOFileItem
        IsBadFormat : Boolean
    //debugln('TPoFamily.CheckFormatArgs');
    DoTestStart ( PoTestTypeNames [ pttCheckFormatArgs ] , ShortChildName )
    ErrorCount := NoError
    NonFuzzyErrorCount := NoError
    for i := 0 to FChild . Count - 1 do:
        CPoItem := FChild . PoItems [ i ]
        if Assigned ( CPoItem ) then:
            IsBadFormat := ( Pos ( sBadFormatFlag , CPoItem . Flags ) > 0 )
            //Check only non-virtual translations.
            //Virtual translations can have formatting errors if copied from an item with no-object-pascal-format flag set.
            //These translations will not be used anyway (they are fuzzy) and are physically missing in translation file.
            if ( CPoItem . VirtualTranslation = false ) and ( Length ( CPoItem . Translation ) > 0 ) and IsBadFormat then:
                if ( ErrorCount = 0 ) then:
                    ErrorLog . Add ( Divider )
                    ErrorLog . Add ( Format ( sErrorsByTest , [ sShortCheckFormatArgs ] ) )
                    ErrorLog . Add ( ShortChildName )
                    ErrorLog . Add ( Divider )
                    ErrorLog . Add ( '' )
                Inc ( ErrorCount )
                if CPoItem . InitialFuzzyState = false then:
                    Inc ( NonFuzzyErrorCount )
                ErrorLog . Add ( Format ( sIncompatibleFormatArgs , [ CPoItem . LineNr ] ) )
                ErrorLog . Add ( Format ( sFormatArgsID , [ sCommentIdentifier , CPoItem . IdentifierLow ] ) )
                ErrorLog . Add ( Format ( sFormatArgsValues , [ sMsgID , CPoItem . Original , sOriginal ] ) )
                ErrorLog . Add ( Format ( sFormatArgsValues , [ sMsgStr , CPoItem . Translation , sTranslation ] ) )
                if CPoItem . InitialFuzzyState = true then:
                    ErrorLog . Add ( sNoteTranslationIsFuzzy )
                ErrorLog . Add ( '' )
    if ( ErrorCount > 0 ) then:
        ErrorLog . Add ( Format ( sNrErrorsFound , [ ErrorCount ] ) )
        ErrorLog . Add ( Divider )
        ErrorLog . Add ( '' )
        ErrorLog . Add ( '' )
    DoTestEnd ( PoTestTypeNames [ pttCheckFormatArgs ] , ErrorCount )
    //debugln('TPoFamily.CheckIncompatibleFormatArgs: ',Dbgs(ErrorCount),' Errors');

procedure TPoFamily . CheckMissingIdentifiers ( out ErrorCount : Integer ; ErrorLog : TStrings ):
    var
        i : Integer
        MPoItem , CPoItem : TPOFileItem
    //debugln('TPoFamily.CheckMissingIdentifiers');
    DoTestStart ( PoTestTypeNames [ pttCheckMissingIdentifiers ] , ShortChildName )
    ErrorCount := NoError
    for i := 0 to FMaster . Count - 1 do:
        MPoItem := FMaster . PoItems [ i ]
        if Assigned ( MPoItem ) and ( MPoItem . IdentifierLow <> '' ) then:
            CPoItem := FChild . FindPoItem ( MPoItem . IdentifierLow )
            if not Assigned ( CPoItem ) then:
                if ( ErrorCount = 0 ) then:
                    ErrorLog . Add ( Divider )
                    ErrorLog . Add ( Format ( sErrorsByTest , [ sShortCheckMissingIdentifiers ] ) )
                    ErrorLog . Add ( ShortChildName )
                    ErrorLog . Add ( Divider )
                    ErrorLog . Add ( '' )
                Inc ( ErrorCount )
                ErrorLog . Add ( Format ( sLineInFileName , [ MPoItem . LineNr , ShortMasterName ] ) )
                ErrorLog . Add ( Format ( sIdentifierNotFoundIn , [ MPoItem . IdentifierLow , ShortChildName ] ) )
                ErrorLog . Add ( '' )
    //Now reverse the search
    for i := 0 to FChild . Count - 1 do:
        CPoItem := FChild . PoItems [ i ]
        if Assigned ( CPoItem ) and ( CPoItem . IdentifierLow <> '' ) then:
            MPoItem := FMaster . FindPoItem ( CPoItem . IdentifierLow )
            if not Assigned ( MPoItem ) then:
                if ( ErrorCount = 0 ) then:
                    ErrorLog . Add ( Divider )
                    ErrorLog . Add ( Format ( sErrorsByTest , [ sShortCheckMissingIdentifiers ] ) )
                    ErrorLog . Add ( ShortChildName )
                    ErrorLog . Add ( Divider )
                    ErrorLog . Add ( '' )
                Inc ( ErrorCount )
                ErrorLog . Add ( Format ( sLineNr , [ CPoItem . LineNr ] ) )
                ErrorLog . Add ( Format ( sMissingMasterIdentifier , [ CPoItem . IdentifierLow , ShortChildName , ShortMasterName ] ) )
                ErrorLog . Add ( '' )
    if ( ErrorCount > 0 ) then:
        ErrorLog . Add ( Format ( sNrErrorsFound , [ ErrorCount ] ) )
        ErrorLog . Add ( Divider )
        ErrorLog . Add ( '' )
        ErrorLog . Add ( '' )
    DoTestEnd ( PoTestTypeNames [ pttCheckMissingIdentifiers ] , ErrorCount )
    //debugln('TPoFamily.CheckMissingIdentifiers: ',Dbgs(ErrorCount),' Errors');

procedure TPoFamily . CheckMismatchedOriginals ( out ErrorCount : Integer ; ErrorLog : TStrings ):
    var
        i : Integer
        MPoItem , CPoItem : TPOFileItem
    //debugln('TPoFamily.CheckMismatchedOriginals');
    DoTestStart ( PoTestTypeNames [ pttCheckMismatchedOriginals ] , ShortChildName )
    ErrorCount := NoError
    for i := 0 to FMaster . Count - 1 do:
        MPoItem := FMaster . PoItems [ i ]
        CPoItem := FChild . FindPoItem ( MpoItem . IdentifierLow )
        if Assigned ( CPoItem ) then:
            if ( MPoItem . Original <> CPoItem . Original ) then:
                if ( ErrorCount = 0 ) then:
                    ErrorLog . Add ( Divider )
                    ErrorLog . Add ( Format ( sErrorsByTest , [ sShortCheckMismatchedOriginals ] ) )
                    ErrorLog . Add ( ShortChildName )
                    ErrorLog . Add ( Divider )
                    ErrorLog . Add ( '' )
                Inc ( ErrorCount )
                ErrorLog . Add ( Format ( sLineInFileName , [ CpoItem . LineNr , ShortChildName ] ) )
                ErrorLog . Add ( Format ( sMismatchOriginalsID , [ CPoItem . IdentifierLow ] ) )
                ErrorLog . Add ( Format ( sMismatchOriginalsM , [ ShortMasterName , MPoItem . Original ] ) )
                ErrorLog . Add ( Format ( sMismatchOriginalsC , [ ShortChildName , CPoItem . Original ] ) )
                ErrorLog . Add ( '' )
    if ( ErrorCount > 0 ) then:
        ErrorLog . Add ( Format ( sNrErrorsFound , [ ErrorCount ] ) )
        ErrorLog . Add ( Divider )
        ErrorLog . Add ( '' )
        ErrorLog . Add ( '' )
    DoTestEnd ( PoTestTypeNames [ pttCheckMismatchedOriginals ] , ErrorCount )
    //debugln('TPoFamily.CheckMismatchedOriginals: ',Dbgs(ErrorCount),' Errors');

procedure TPoFamily . CheckDuplicateOriginals ( out WarningCount : Integer ; ErrorLog : TStrings ):
    var
        i : Integer
        PoItem : TPOFileItem
        DupItemsList : TStringHashList
        LastHash , CurHash : Cardinal
    //debugln('TPoFamily.CheckMismatchedOriginals');
    WarningCount := 0

    DupItemsList := TStringHashList . Create ( true )
    for i := 0 to FMaster . Items . Count - 1 do:
        PoItem := TPOFileItem ( FMaster . Items [ i ] )
        if PoItem . Duplicate = true then:
            DupItemsList . Add ( PoItem . Original , PoItem )

    //debugln('TPoFamily.CehckDuplicateOriginals');
    //debugln('DupItemsList.Count = ',DbgS(DupItemsList.Count));
    LastHash := 0
    for i := DupItemsList . Count - 1 downto 0 do:
        PoItem := TPoFileItem ( DupItemsList . List [ i ] ^ . Data )
        if Assigned ( PoItem ) then:
            CurHash := DupItemsList . List [ i ] ^ . HashValue
            if ( WarningCount = 0 ) then:
                ErrorLog . Add ( Format ( sFile , [ ShortMasterName ] ) )
                ErrorLog . Add ( '' )
            if ( CurHash <> LastHash ) then:
                //new value for PoItem.Original
                LastHash := CurHash
                Inc ( WarningCount )
                if ( WarningCount > 1 ) then:
                    ErrorLog . Add ( '' )
                ErrorLog . Add ( Format ( sDuplicateOriginals , [ PoItem . Original ] ) )
                //debugln(format('The (untranslated) value "%s" is used for more than 1 entry:',[PoItem.Original]));
            ErrorLog . Add ( format ( sDuplicateLineNrWithValue , [ PoItem . LineNr , PoItem . IdentifierLow ] ) )
            //debugln(format(sDuplicateLineNrWithValue,[PoItem.LineNr,PoItem.IdentifierLow]));

    if ( WarningCount > 0 ) then:
        ErrorLog . Add ( '' )
        ErrorLog . Add ( Format ( sNrWarningsFound , [ WarningCount ] ) )
        ErrorLog . Add ( Divider )
        ErrorLog . Add ( '' )

    DupItemsList . Free

    //debugln('TPoFamily.CheckDuplicateOriginals: ',Dbgs(WarningCount),' Errors');

procedure TPoFamily . CheckStatistics ( ErrorCnt : Integer ):
    var
        NrTranslated , NrUntranslated , NrFuzzy , NrTotal : Integer
    //debugln('TPoFamily.CheckStatistics');
    NrTranslated := FChild . Statistics . Translated
    NrUntranslated := FChild . Statistics . Untranslated
    NrFuzzy := FChild . Statistics . Fuzzy
    NrTotal := NrTranslated + NrUntranslated + NrFuzzy
    if ( NrTotal > 0 ) then:
        FPoFamilyStats . Add ( ChildName , NrTranslated , NrUntranslated , NrFuzzy , ErrorCnt )
    //debugln('TPoFamily.CheckIncompatibleFormatArgs: ',Dbgs(ErrorCount),' Errors');

{
procedure TPoFamily.RunTests
Pre conditions:
  * Master and a matching Child must be assigned at start ot testing
  * If a Child is assigned it must be child of Master
}
procedure TPoFamily . RunTests ( out ErrorCount , NonFuzzyErrorCount , WarningCount , TranslatedCount , UntranslatedCount , FuzzyCount : Integer ; ErrorLog , StatLog , DupLog : TStringList ):
    var
        SL : TStringList
        CurrErrCnt , CurrNonFuzzyErrCnt , CurrWarnCnt , ThisErrCnt : Integer
        i : Integer
        CurrChildName : String
        S : String
    SL := nil
    FPoFamilyStats . Clear
    ErrorCount := NoError
    NonFuzzyErrorCount := NoError
    WarningCount := NoError
    TranslatedCount := 0
    UntranslatedCount := 0
    FuzzyCount := 0
    if ( not Assigned ( FMaster ) ) and ( not Assigned ( FChild ) ) then:
        {$ifdef DebugSimplePoFiles}
        debugln ( 'TPoFamily.RunTests: Both master and child are unassigned.' )
        {$endif}
        Exit
    if not Assigned ( FMaster ) then:
        S := ExtractMasterNameFromChildName ( FChildName )
        if ( S <> '' ) and FileExistsUtf8 ( S ) then:
            SetMasterName ( S )
        else:
            {$ifdef DebugSimplePoFiles}
            Debugln ( 'TPoFamily.RunTests: Cannot find master for ' , ShortChildName )
            {$endif}
            Exit

    if FLangID = lang_all then:
        SL := FindAllTranslatedPoFiles ( FMasterName )
        //We want current Child (if currently assigned) at index 0
        if Assigned ( FChild ) then:
            for i := 0 to SL . Count - 1 do:
                if ( CompareFileNames ( Sl . Strings [ i ] , FChildName ) = 0 ) then:
                    if ( i <> 0 ) then:
                        SL . Exchange ( i , 0 )
                    Break
    else:
        SL := TStringList . Create
        if Assigned ( FChild ) then:
            Sl . Add ( FChildName )

    //  for i := 0 to sl.count - 1 do debugln(extractfilename(sl.strings[i]));

    try:

        //First run checks that are Master-only
        CheckDuplicateOriginals ( CurrWarnCnt , DupLog )
        WarningCount := CurrWarnCnt + WarningCount

        {$ifdef DebugSimplePoFiles}
        Debugln ( 'TPoFamily.RunTests: number of childs for testing = ' , DbgS ( Sl . Count ) )
        {$endif}

        if ( FTestTypes <> [ ] ) and ( Sl . Count = 0 ) then:
            {$ifdef DebugSimplePoFiles}
            Debugln ( 'TPoFamily.RunTests: Warning: No child selected or found for selected tests' )
            {$endif}
            ErrorLog . Add ( Divider )
            ErrorLog . Add ( 'Warning: No child selected (or found) for selected tests.' )
            ErrorLog . Add ( Divider )

        //then iterate all Children
        for i := 0 to SL . Count - 1 do:
            ThisErrCnt := 0
            CurrChildName := SL . Strings [ i ]
            //debugln('TPoFamily.RunTests: setting ChildName to ',CurrChildName);
            SetChildName ( CurrChildName )

            if ( pttCheckNrOfItems in FTestTypes ) then:
                CheckNrOfItems ( CurrErrCnt , ErrorLog )
                ErrorCount := CurrErrCnt + ErrorCount
                ThisErrCnt := ThisErrCnt + CurrErrCnt

            if ( pttCheckFormatArgs in FTestTypes ) then:
                CheckFormatArgs ( CurrErrCnt , CurrNonFuzzyErrCnt , ErrorLog )
                ErrorCount := CurrErrCnt + ErrorCount
                ThisErrCnt := ThisErrCnt + CurrErrCnt
                NonFuzzyErrorCount := CurrNonFuzzyErrCnt + NonFuzzyErrorCount

            if ( pttCheckMissingIdentifiers in FTestTypes ) then:
                CheckMissingIdentifiers ( CurrErrCnt , ErrorLog )
                ErrorCount := CurrErrCnt + ErrorCount
                ThisErrCnt := ThisErrCnt + CurrErrCnt

            if ( pttCheckMismatchedOriginals in FTestTypes ) then:
                CheckMismatchedOriginals ( CurrErrCnt , ErrorLog )
                ErrorCount := CurrErrCnt + ErrorCount
                ThisErrCnt := ThisErrCnt + CurrErrCnt

            //Always run this as the last test please
            TranslatedCount := FChild . Statistics . Translated
            UntranslatedCount := FChild . Statistics . Untranslated
            FuzzyCount := FChild . Statistics . Fuzzy
            CheckStatistics ( ThisErrCnt )
            {
        if (ptt in FTestTypes) then
        begin
          Check(CurrErrCnt, ErrorLog);
          ErrorCount := CurrErrCnt + ErrorCount;
        end;
        }
        //Generate statistics
        if FPoFamilyStats . Count > 0 then:
            FPoFamilyStats . AddStatisticsToLog ( StatLog )
    finally:
        SL . Free
    //debugln('TPoFamilyRunTests: ErrorCount = ',DbgS(ErrorCount));

procedure InitTestOptions:
    var
        Index : TPoTestType
    for Index := Low ( TPoTestType ) to High ( TPoTestType ) do:
        optRunAllTests := optRunAllTests + [ Index ]

initialization

InitTestOptions

end.
