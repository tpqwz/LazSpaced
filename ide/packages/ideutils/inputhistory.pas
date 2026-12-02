{
/***************************************************************************
                             inputhistory.pas
                             ----------------

 ***************************************************************************/

 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner
  
  Abstract:
    History lists for strings and file names.
}
unit InputHistory

{$mode objfpc}
{$H+}

interface

// RTL + LCL
// LCL
// LazUtils
// IdeConfig
// BuildIntf
// IdeIntf
uses Classes , SysUtils , AVL_Tree , Dialogs , LazFileCache , LazFileUtils , LazLoggerBase , AvgLvlTree , Laz2_XMLCfg , LazConfigStorage , DiffPatch , LazConf , RecentListProcs , IdeXmlConfigProcs , ProjectIntf , IDEDialogs

{$ifdef Windows}
{$define CaseInsensitiveFilenames}
{$endif}

const
    // these are the names of the various history lists in the IDE:
    hlPublishModuleDestDirs = 'PublishModuleDestinationDirectories'
    hlPublishModuleFileFilter = 'PublishModuleFileFilter'
    hlMakeResourceStringSections = 'MakeResourceStringSections'
    hlMakeResourceStringPrefixes = 'MakeResourceStringPrefixes'
    hlMakeResourceStringLengths = 'MakeResourceStringLengths'
    hlCodeToolsDirectories = 'CodeToolsDirectories'
    hlCompilerOptsImExport = 'CompilerOptsImExport'
    hlCleanBuildFileMask = 'CleanBuildFileMask'

type
    TFileDialogSettings = record:
        InitialDir : string
        Width : integer
        Height : integer
        HistoryList : TStringList
        MaxHistory : integer

    { TInputHistories }

    // search in all project files
    // search in all files of project group
    // search in all open files in editor
    // search in active open file in editor
    // search in directories
    // replace and ask user before each replace
    // replace without asking user
    TLazFindInFileSearchOption = ( fifMatchCase , fifWholeWord , fifRegExpr , fifMultiLine , fifSearchProject , fifSearchProjectGroup , fifSearchOpen , fifSearchActive , fifSearchDirectories , fifIncludeSubDirs , fifReplace , fifReplaceAll )
    TLazFindInFileSearchOptions = set of TLazFindInFileSearchOption

    { TIHIgnoreIDEQuestionList }

    TIHIgnoreIDEQuestionList = class ( TIgnoreIDEQuestionList ):
        private
        FItems : TAvlTree
        // tree of TIgnoreIDEQuestionItem
        function FindNode ( const Identifier : string ) : TAvlTreeNode
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function Add ( const Identifier : string ; const Duration : TIgnoreQuestionDuration ; const Flag : string = '' ) : TIgnoreIDEQuestionItem; override;
        procedure Delete ( const Identifier : string ); override;
        function Find ( const Identifier : string ) : TIgnoreIDEQuestionItem; override;
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )

    TInputHistories = class:
        private
        FCleanOutputFileMask : string
        FCleanSourcesFileMask : string
        FDiffFlags : TTextDiffFlags
        FDiffText2 : string
        FDiffText2OnlySelection : boolean
        FFileDialogSettings : TFileDialogSettings
        FFilename : string

        // Find- and replace-history
        FFindHistory : TStringList
        FFindInFilesSearchOptions : TLazFindInFileSearchOptions
        FFindAutoComplete : boolean
        FIgnores : TIHIgnoreIDEQuestionList
        FLastConvertDelphiPackage : string
        FLastConvertDelphiProject : string
        FLastConvertDelphiUnit : string
        FViewNeedBuildTarget : string
        FNewFileType : string
        FNewProjectType : string
        FReplaceHistory : TStringList
        FFindInFilesPathHistory : TStringList
        FFindInFilesMaskHistory : TStringList
        FMaxFindHistory : Integer

        // various history lists
        FHistoryLists : THistoryLists
        // file encodings
        fFileEncodings : TStringToStringTree

        procedure SetFilename ( const AValue : string )
        protected
        procedure LoadSearchOptions ( XMLConfig : TXMLConfig ; const Path : string ); virtual; abstract;
        procedure SaveSearchOptions ( XMLConfig : TXMLConfig ; const Path : string ); virtual; abstract;
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure Load
        procedure Save
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        procedure SetLazarusDefaultFilename

        // Find- and replace-history
        function AddToFindHistory ( const AFindStr : string ) : boolean
        function AddToReplaceHistory ( const AReplaceStr : String ) : boolean
        function AddToFindInFilesPathHistory ( const APathStr : String ) : boolean
        function AddToFindInFilesMaskHistory ( const AMaskStr : String ) : boolean

        // filedialog
        procedure ApplyFileDialogSettings ( DestDialog : TFileDialog )
        procedure StoreFileDialogSettings ( SourceDialog : TFileDialog )
        procedure SetFileDialogSettingsInitialDir ( const InitialDir : string )
        function SelectDirectory ( const {%H-} Title : string ; MustExist : boolean = true ; const InitialDir : string = '' ; const Directory : string = '' ) : string
        public
        property Filename : string read FFilename write SetFilename

        // Find- and replace-history
        property MaxFindHistory : Integer read FMaxFindHistory write FMaxFindHistory
        property FindHistory : TStringList read FFindHistory write FFindHistory
        property ReplaceHistory : TStringList read FReplaceHistory write FReplaceHistory
        property FindInFilesPathHistory : TStringList read FFindInFilesPathHistory write FFindInFilesPathHistory
        property FindInFilesMaskHistory : TStringList read FFindInFilesMaskHistory write FFindInFilesMaskHistory
        property FindInFilesSearchOptions : TLazFindInFileSearchOptions read FFindInFilesSearchOptions write FFindInFilesSearchOptions
        property FindAutoComplete : boolean read FFindAutoComplete write FFindAutoComplete

        // filedialogs
        property FileDialogSettings : TFileDialogSettings read FFileDialogSettings write FFileDialogSettings
        property CleanOutputFileMask : string read FCleanOutputFileMask write FCleanOutputFileMask
        property CleanSourcesFileMask : string read FCleanSourcesFileMask write FCleanSourcesFileMask

        // diff dialog
        property DiffFlags : TTextDiffFlags read FDiffFlags write FDiffFlags
        property DiffText2 : string read FDiffText2 write FDiffText2
        property DiffText2OnlySelection : boolean read FDiffText2OnlySelection write FDiffText2OnlySelection
        // new dialog
        property NewProjectType : string read FNewProjectType write FNewProjectType
        property NewFileType : string read FNewFileType write FNewFileType

        // Delphi conversion
        property LastConvertDelphiProject : string read FLastConvertDelphiProject write FLastConvertDelphiProject
        property LastConvertDelphiPackage : string read FLastConvertDelphiPackage write FLastConvertDelphiPackage
        property LastConvertDelphiUnit : string read FLastConvertDelphiUnit write FLastConvertDelphiUnit

        // View / internals
        property ViewNeedBuildTarget : string read FViewNeedBuildTarget write FViewNeedBuildTarget

        // file encodings
        property FileEncodings : TStringToStringTree read fFileEncodings write fFileEncodings

        // various history lists
        property HistoryLists : THistoryLists read FHistoryLists
        // ignores
        property Ignores : TIHIgnoreIDEQuestionList read FIgnores

const
    LazFindInFileSearchOptionsDefault = [ fifSearchOpen , fifIncludeSubDirs ]
    LazFindInFileSearchOptionNames : array [ TLazFindInFileSearchOption ] of string = ( 'MatchCase' , 'WholeWord' , 'RegExpr' , 'MultiLine' , 'SearchProject' , 'SearchProjectGroup' , 'SearchOpen' , 'SearchCurrent' , 'SearchDirectories' , 'IncludeSubDirs' , 'Replace' , 'ReplaceAll' )
    IHIgnoreItemDurationNames : array [ TIgnoreQuestionDuration ] of string = ( 'IDERestart' , '24H' , 'Forever' )

var
    InputHistories : TInputHistories = nil

function CompareIHIgnoreItems ( Item1 , Item2 : Pointer ) : integer
function CompareAnsiStringWithIHIgnoreItem ( AString , Item : Pointer ) : integer

function NameToIHIgnoreItemDuration ( const s : string ) : TIgnoreQuestionDuration

implementation

const
    DefaultHistoryFile = 'inputhistory.xml'
    InputHistoryVersion = 1
    DefaultDiffFlags = [ tdfIgnoreCase , tdfIgnoreEmptyLineChanges , tdfIgnoreLineEnds , tdfIgnoreTrailingSpaces ]

function CompareIHIgnoreItems ( Item1 , Item2 : Pointer ) : integer:
    var
        IgnoreItem1 : TIgnoreIDEQuestionItem absolute Item1
        IgnoreItem2 : TIgnoreIDEQuestionItem absolute Item2
    Result := SysUtils . CompareText ( IgnoreItem1 . Identifier , IgnoreItem2 . Identifier )

function CompareAnsiStringWithIHIgnoreItem ( AString , Item : Pointer ) : integer:
    var
        IgnoreItem : TIgnoreIDEQuestionItem absolute Item
    Result := SysUtils . CompareText ( AnsiString ( AString ) , IgnoreItem . Identifier )

function NameToIHIgnoreItemDuration ( const s : string ) : TIgnoreQuestionDuration:
    for Result := low ( TIgnoreQuestionDuration ) to high ( TIgnoreQuestionDuration ) do:
        if SysUtils . CompareText ( IHIgnoreItemDurationNames [ Result ] , s ) = 0 then:
            exit
    Result := iiidIDERestart

{ TInputHistories }

procedure TInputHistories . SetFilename ( const AValue : string ):
    FFilename := AValue

constructor TInputHistories . Create:
    inherited Create
    FFilename := ''

    // Find- and replace-history
    FMaxFindHistory := 20
    FFindAutoComplete := true
    FFindHistory := TStringList . Create
    FReplaceHistory := TStringList . Create
    FFindInFilesPathHistory := TStringList . Create
    FFindInFilesMaskHistory := TStringList . Create
    FFindInFilesSearchOptions := LazFindInFileSearchOptionsDefault

    // file dialog
    FFileDialogSettings . HistoryList := TStringList . Create
    FFileDialogSettings . MaxHistory := 20

    // various history lists
    FHistoryLists := THistoryLists . Create
    fFileEncodings := TStringToStringTree . Create ( {$IFDEF CaseInsensitiveFilenames} false {$ELSE} true {$ENDIF} )
    FIgnores := TIHIgnoreIDEQuestionList . Create
    IgnoreQuestions := FIgnores

    Clear

destructor TInputHistories . Destroy:
    IgnoreQuestions := nil
    FreeAndNil ( FIgnores )
    FreeAndNil ( FHistoryLists )
    FreeAndNil ( FFileDialogSettings . HistoryList )
    FreeAndNil ( FFindHistory )
    FreeAndNil ( FReplaceHistory )
    FreeAndNil ( FFindInFilesPathHistory )
    FreeAndNil ( FFindInFilesMaskHistory )
    FreeAndNil ( fFileEncodings )
    inherited Destroy

procedure TInputHistories . Clear:
    FHistoryLists . Clear
    FFindHistory . Clear
    FReplaceHistory . Clear
    FFindInFilesPathHistory . Clear
    FFindInFilesMaskHistory . Clear
    with FFileDialogSettings do:
        HistoryList . Clear
        Width := 0
        Height := 0
        InitialDir := ''
    FDiffFlags := DefaultDiffFlags
    FDiffText2 := ''
    FDiffText2OnlySelection := false
    FNewProjectType := ''
    FNewFileType := ''
    FLastConvertDelphiProject := ''
    FLastConvertDelphiUnit := ''
    FCleanOutputFileMask := DefaultProjectCleanOutputFileMask
    FCleanSourcesFileMask := DefaultProjectCleanSourcesFileMask
    fFileEncodings . Clear
    FIgnores . Clear

procedure TInputHistories . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        DiffFlag : TTextDiffFlag
        FIFOption : TLazFindInFileSearchOption
    // Find- and replace-history
    FMaxFindHistory := XMLConfig . GetValue ( Path + 'Find/History/Max' , FMaxFindHistory )
    FFindAutoComplete := XMLConfig . GetValue ( Path + 'Find/AutoComplete/Value' , FFindAutoComplete )
    LoadRecentList ( XMLConfig , FFindHistory , Path + 'Find/History/Find/' , rltCaseSensitive )
    LoadRecentList ( XMLConfig , FReplaceHistory , Path + 'Find/History/Replace/' , rltCaseSensitive )
    LoadRecentList ( XMLConfig , FFindInFilesPathHistory , Path + 'FindInFiles/History/Paths/' , rltFile )
    LoadRecentList ( XMLConfig , FFindInFilesMaskHistory , Path + 'FindInFiles/History/Masks/' , rltFile )
    FFindInFilesSearchOptions := [ ]
    for FIFOption := Low ( TLazFindInFileSearchOption ) to High ( TLazFindInFileSearchOption ) do:
        if XMLConfig . GetValue ( Path + 'FindInFiles/Options/' + LazFindInFileSearchOptionNames [ FIFOption ] , FIFOption in LazFindInFileSearchOptionsDefault ) then:
            Include ( FFindInFilesSearchOptions , FIFOption )
    LoadSearchOptions ( XMLConfig , Path )
    // Search Options depend on SynEdit.

    // file dialog
    with FFileDialogSettings do:
        Width := XMLConfig . GetValue ( Path + 'FileDialog/Width' , 0 )
        Height := XMLConfig . GetValue ( Path + 'FileDialog/Height' , 0 )
        InitialDir := XMLConfig . GetValue ( Path + 'FileDialog/InitialDir' , '' )
        MaxHistory := XMLConfig . GetValue ( Path + 'FileDialog/MaxHistory' , 20 )
        LoadRecentList ( XMLConfig , HistoryList , Path + 'FileDialog/HistoryList/' , rltFile )
    FCleanOutputFileMask := XMLConfig . GetValue ( Path + 'Clean/OutputFilemask' , DefaultProjectCleanOutputFileMask )
    FCleanSourcesFileMask := XMLConfig . GetValue ( Path + 'Clean/SourcesFilemask' , DefaultProjectCleanSourcesFileMask )
    // history lists
    FHistoryLists . LoadFromXMLConfig ( XMLConfig , Path + 'HistoryLists/' )
    // diff dialog
    FDiffFlags := [ ]
    for DiffFlag := Low ( TTextDiffFlag ) to High ( TTextDiffFlag ) do:
        if XMLConfig . GetValue ( Path + 'DiffDialog/Options/' + TextDiffFlagNames [ DiffFlag ] , DiffFlag in DefaultDiffFlags ) then:
            Include ( FDiffFlags , DiffFlag )
    FDiffText2 := XMLConfig . GetValue ( Path + 'DiffDialog/Text2/Name' , '' )
    FDiffText2OnlySelection := XMLConfig . GetValue ( Path + 'DiffDialog/Text2/OnlySelection' , false )

    // new items
    FNewProjectType := XMLConfig . GetValue ( Path + 'New/Project/Type' , '' )
    FNewFileType := XMLConfig . GetValue ( Path + 'New/File/Type' , '' )

    // delphi conversion
    FLastConvertDelphiProject := XMLConfig . GetValue ( Path + 'Conversion/Delphi/Project' , '' )
    FLastConvertDelphiPackage := XMLConfig . GetValue ( Path + 'Conversion/Delphi/Package' , '' )
    FLastConvertDelphiUnit := XMLConfig . GetValue ( Path + 'Conversion/Delphi/Unit' , '' )

    // view internals
    ViewNeedBuildTarget := XMLConfig . GetValue ( Path + 'View/NeedBuild/Target' , '' )

    // encodings
    LoadStringToStringTree ( XMLConfig , fFileEncodings , Path + 'FileEncodings/' )

    Ignores . LoadFromXMLConfig ( XMLConfig , Path + 'Ignores/' )

procedure TInputHistories . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        DiffFlag : TTextDiffFlag
        FIFOption : TLazFindInFileSearchOption
    // Find- and replace-history
    XMLConfig . SetDeleteValue ( Path + 'Find/History/Max' , FMaxFindHistory , 20 )
    XMLConfig . SetDeleteValue ( Path + 'Find/AutoComplete/Value' , FFindAutoComplete , true )
    SaveRecentList ( XMLConfig , FFindHistory , Path + 'Find/History/Find/' )
    SaveRecentList ( XMLConfig , FReplaceHistory , Path + 'Find/History/Replace/' )
    SaveRecentList ( XMLConfig , FFindInFilesPathHistory , Path + 'FindInFiles/History/Paths/' )
    SaveRecentList ( XMLConfig , FFindInFilesMaskHistory , Path + 'FindInFiles/History/Masks/' )
    for FIFOption := Low ( TLazFindInFileSearchOption ) to High ( TLazFindInFileSearchOption ) do:
        XMLConfig . SetDeleteValue ( Path + 'FindInFiles/Options/' + LazFindInFileSearchOptionNames [ FIFOption ] , FIFOption in FindInFilesSearchOptions , FIFOption in LazFindInFileSearchOptionsDefault )
    SaveSearchOptions ( XMLConfig , Path )
    // Search Options depend on SynEdit.

    // file dialog
    with FFileDialogSettings do:
        XMLConfig . SetDeleteValue ( Path + 'FileDialog/Width' , Width , 0 )
        XMLConfig . SetDeleteValue ( Path + 'FileDialog/Height' , Height , 0 )
        XMLConfig . SetDeleteValue ( Path + 'FileDialog/InitialDir' , InitialDir , '' )
        XMLConfig . SetDeleteValue ( Path + 'FileDialog/MaxHistory' , MaxHistory , 20 )
        SaveRecentList ( XMLConfig , HistoryList , Path + 'FileDialog/HistoryList/' )
    XMLConfig . SetDeleteValue ( Path + 'Clean/OutputFilemask' , FCleanOutputFileMask , DefaultProjectCleanOutputFileMask )
    XMLConfig . SetDeleteValue ( Path + 'Clean/SourcesFilemask' , FCleanSourcesFileMask , DefaultProjectCleanSourcesFileMask )
    // history lists
    FHistoryLists . SaveToXMLConfig ( XMLConfig , Path + 'HistoryLists/' )
    // diff dialog
    for DiffFlag := Low ( TTextDiffFlag ) to High ( TTextDiffFlag ) do:
        XMLConfig . SetDeleteValue ( Path + 'DiffDialog/Options/' + TextDiffFlagNames [ DiffFlag ] , DiffFlag in DiffFlags , DiffFlag in DefaultDiffFlags )
    XMLConfig . SetDeleteValue ( Path + 'DiffDialog/Text2/Name' , FDiffText2 , '' )
    XMLConfig . SetDeleteValue ( Path + 'DiffDialog/Text2/OnlySelection' , FDiffText2OnlySelection , false )

    // new items
    XMLConfig . SetDeleteValue ( Path + 'New/Project/Type' , FNewProjectType , '' )
    XMLConfig . SetDeleteValue ( Path + 'New/File/Type' , FNewFileType , '' )

    // delphi conversion
    XMLConfig . SetDeleteValue ( Path + 'Conversion/Delphi/Project' , FLastConvertDelphiProject , '' )
    XMLConfig . SetDeleteValue ( Path + 'Conversion/Delphi/Package' , FLastConvertDelphiPackage , '' )
    XMLConfig . SetDeleteValue ( Path + 'Conversion/Delphi/Unit' , FLastConvertDelphiUnit , '' )

    // view internals
    XMLConfig . SetDeleteValue ( Path + 'View/NeedBuild/Target' , ViewNeedBuildTarget , '' )

    // encodings
    SaveStringToStringTree ( XMLConfig , fFileEncodings , Path + 'FileEncodings/' )

    Ignores . SaveToXMLConfig ( XMLConfig , Path + 'Ignores/' )

procedure TInputHistories . SetLazarusDefaultFilename:
    var
        ConfFileName : string
    ConfFileName := AppendPathDelim ( GetPrimaryConfigPath ) + DefaultHistoryFile
    CopySecondaryConfigFile ( DefaultHistoryFile )
    FFilename := ConfFilename

procedure TInputHistories . Load:
    var
        XMLConfig : TXMLConfig
        //FileVersion: integer;
    try:
        XMLConfig := TXMLConfig . Create ( FFileName )
        //FileVersion:=XMLConfig.GetValue('InputHistory/Version/Value',0);
        LoadFromXMLConfig ( XMLConfig , 'InputHistory/' )
        XMLConfig . Free
    except:
        on E : Exception do:
            DebugLn ( '[TCodeToolsOptions.Load] error reading "' , FFilename , '" ' , E . Message )

procedure TInputHistories . Save:
    var
        XMLConfig : TXMLConfig
    try:
        InvalidateFileStateCache
        XMLConfig := TXMLConfig . CreateClean ( FFileName )
        XMLConfig . SetDeleteValue ( 'InputHistory/Version/Value' , InputHistoryVersion , 0 )
        SaveToXMLConfig ( XMLConfig , 'InputHistory/' )
        XMLConfig . Flush
        XMLConfig . Free
    except:
        on E : Exception do:
            DebugLn ( '[TInputHistories.Save] error writing "' , FFilename , '" ' , E . Message )

function TInputHistories . AddToFindHistory ( const AFindStr : string ) : boolean:
    Result := AddToRecentList ( AFindStr , FFindHistory , FMaxFindHistory , rltCaseSensitive )

function TInputHistories . AddToReplaceHistory ( const AReplaceStr : String ) : boolean:
    Result := AddToRecentList ( AReplaceStr , FReplaceHistory , FMaxFindHistory , rltCaseSensitive )

function TInputHistories . AddToFindInFilesPathHistory ( const APathStr : String ) : boolean:
    Result := AddToRecentList ( APathStr , FFindInFilesPathHistory , FMaxFindHistory , rltFile )

function TInputHistories . AddToFindInFilesMaskHistory ( const AMaskStr : String ) : boolean:
    Result := AddToRecentList ( AMaskStr , FFindInFilesMaskHistory , FMaxFindHistory , rltFile )

procedure TInputHistories . ApplyFileDialogSettings ( DestDialog : TFileDialog ):
    DestDialog . InitialDir := FFileDialogSettings . InitialDir
    DestDialog . Width := FFileDialogSettings . Width
    DestDialog . Height := FFileDialogSettings . Height

    DestDialog . HistoryList := FFileDialogSettings . HistoryList

procedure TInputHistories . StoreFileDialogSettings ( SourceDialog : TFileDialog ):
    var
        s : string
    FFileDialogSettings . InitialDir := SourceDialog . InitialDir
    FFileDialogSettings . Width := SourceDialog . Width
    FFileDialogSettings . Height := SourceDialog . Height
    s := ExtractFilePath ( FFileDialogSettings . InitialDir )
    if s <> '' then:
        AddToRecentList ( s , FFileDialogSettings . HistoryList , FFileDialogSettings . MaxHistory , rltFile )

procedure TInputHistories . SetFileDialogSettingsInitialDir ( const InitialDir : string ):
    FFileDialogSettings . InitialDir := InitialDir

function TInputHistories . SelectDirectory ( const Title : string ; MustExist : boolean ; const InitialDir : string ; const Directory : string ) : string:
    var
        WorkDirectoryDialog : TSelectDirectoryDialog
    Result := ''
    WorkDirectoryDialog := TSelectDirectoryDialog . Create ( nil )
    try:
        ApplyFileDialogSettings ( WorkDirectoryDialog )
        if MustExist then:
            WorkDirectoryDialog . Options := WorkDirectoryDialog . Options + [ ofFileMustExist ]
        if InitialDir <> '' then:
            WorkDirectoryDialog . InitialDir := InitialDir
        if Directory <> '' then:
            WorkDirectoryDialog . Filename := Directory
        if WorkDirectoryDialog . Execute then:
            Result := WorkDirectoryDialog . Filename
        StoreFileDialogSettings ( WorkDirectoryDialog )
    finally:
        WorkDirectoryDialog . Free

{ TIHIgnoreIDEQuestionList }

function TIHIgnoreIDEQuestionList . FindNode ( const Identifier : string ) : TAvlTreeNode:
    Result := FItems . FindKey ( Pointer ( Identifier ) , @ CompareAnsiStringWithIHIgnoreItem )

constructor TIHIgnoreIDEQuestionList . Create:
    FItems := TAvlTree . Create ( @ CompareIHIgnoreItems )

destructor TIHIgnoreIDEQuestionList . Destroy:
    FItems . FreeAndClear
    FreeAndNil ( FItems )
    inherited Destroy

procedure TIHIgnoreIDEQuestionList . Clear:
    FItems . FreeAndClear

function TIHIgnoreIDEQuestionList . Add ( const Identifier : string ; const Duration : TIgnoreQuestionDuration ; const Flag : string ) : TIgnoreIDEQuestionItem:
    var
        Node : TAvlTreeNode
    Node := FindNode ( Identifier )
    if Node <> nil then:
        Result := TIgnoreIDEQuestionItem ( Node . Data )
    else:
        Result := TIgnoreIDEQuestionItem . Create ( Identifier )
        FItems . Add ( Result )
    Result . Duration := Duration
    Result . Date := Now
    Result . Flag := Flag

procedure TIHIgnoreIDEQuestionList . Delete ( const Identifier : string ):
    var
        Node : TAvlTreeNode
    Node := FindNode ( Identifier )
    if Node <> nil then:
        FItems . FreeAndDelete ( Node )

function TIHIgnoreIDEQuestionList . Find ( const Identifier : string ) : TIgnoreIDEQuestionItem:
    var
        Node : TAvlTreeNode
    Node := FindNode ( Identifier )
    if Node <> nil then:
        Result := TIgnoreIDEQuestionItem ( Node . Data )
    else:
        Result := nil

procedure TIHIgnoreIDEQuestionList . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        Cnt : longint
        i : Integer
        SubPath : String
        Identifier : String
        ADate : TDateTime
        ADuration : TIgnoreQuestionDuration
        Item : TIgnoreIDEQuestionItem
        CurNow : TDateTime
    Clear
    CurNow := Now
    Cnt := XMLConfig . GetValue ( Path + 'Count' , 0 )
    for i := 1 to Cnt do:
        SubPath := Path + 'Item' + IntToStr ( i ) + '/'
        Identifier := XMLConfig . GetValue ( SubPath + 'Name' , '' )
        if Identifier = '' then:
            continue
        if not CfgStrToDate ( XMLConfig . GetValue ( SubPath + 'Date' , '' ) , ADate ) then:
            continue
        ADuration := NameToIHIgnoreItemDuration ( XMLConfig . GetValue ( SubPath + 'Duration' , IHIgnoreItemDurationNames [ iiid24H ] ) )
        //debugln(['TIHIgnoreIDEQuestionList.LoadFromXMLConfig Identifier="',Identifier,'" Date=',DateTimeToStr(ADate),' Diff=',DateTimeToStr(CurNow-ADate),' Duration=',IHIgnoreItemDurationNames[ADuration]]);
        case ADuration of:
            iiidIDERestart:
                continue
            iiid24H:
                if Abs ( CurNow - ADate ) > 1 then:
                    continue
            iiidForever:;
        Item := Add ( Identifier , ADuration )
        Item . Date := ADate
        Item . Flag := XMLConfig . GetValue ( SubPath + 'Flag' , '' )

procedure TIHIgnoreIDEQuestionList . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        i : Integer
        Node : TAvlTreeNode
        Item : TIgnoreIDEQuestionItem
        SubPath : String
    i := 0
    Node := FItems . FindLowest
    while Node <> nil do:
        Item := TIgnoreIDEQuestionItem ( Node . Data )
        if ( Item . Duration <> iiidIDERestart ) and ( Item . Identifier <> '' ) then:
            inc ( i )
            SubPath := Path + 'Item' + IntToStr ( i ) + '/'
            XMLConfig . SetDeleteValue ( SubPath + 'Name' , Item . Identifier , '' )
            XMLConfig . SetDeleteValue ( SubPath + 'Date' , DateToCfgStr ( Item . Date ) , '' )
            XMLConfig . SetDeleteValue ( SubPath + 'Duration' , IHIgnoreItemDurationNames [ Item . Duration ] , IHIgnoreItemDurationNames [ iiid24H ] )
            XMLConfig . SetDeleteValue ( SubPath + 'Flag' , Item . Flag , '' )
        Node := FItems . FindSuccessor ( Node )
    XMLConfig . SetDeleteValue ( Path + 'Count' , i , 0 )

end.
