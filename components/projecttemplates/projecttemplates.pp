unit ProjectTemplates

{$mode objfpc}
{$H+}

interface

// LazUtils
// ProjectTemplates
uses Classes , SysUtils , IniFiles , FileUtil , LazFileUtils , ptstrconst

type

    { TProjectTemplates }

    TProjectTemplate = Class ( TCollectionItem ):
        private
        FAuthor : String
        FDescription : String
        FDirectory : String
        FExclude : String
        FName : String
        FProjectFile : String
        FRecurse : Boolean
        FFiles : TStrings
        FVariables : TStrings
        function DefaultFileSubstitutes ( AFileName : String ) : string
        function GetFileCount : Integer
        function GetFileName ( FileIndex : Integer ) : String
        procedure SetVariables ( const AValue : TStrings )
        procedure GetFileList ( Const Dir : String )
        protected
        Function SpecialFile ( Const AName : String ) : Boolean
        procedure InitFromDir ( Const DirName : String )
        procedure CopyAndSubstituteDir ( Const SrcDir , DestDir : String ; Values : TStrings )
        procedure CopyAndSubstituteFile ( Const SrcFN , DestFN : String ; Values : Tstrings )
        public
        constructor Create ( ACollection : TCollection ); override;
        Destructor Destroy; override;
        Procedure CreateProject ( Const ProjectDir : String ; Values : TStrings )
        Procedure CreateFile ( FileIndex : Integer ; Source , Values : TStrings )
        Procedure CreateFile ( Const FileName : String ; Source , Values : TStrings )
        Procedure CreateProjectDirs ( Const BaseDir : String ; Values : TStrings )
        Function TargetFileName ( FN : String ; Values : TStrings ) : String
        Function TargetFileName ( I : Integer ; Values : TStrings ) : String
        Property FileCount : Integer read GetFileCount
        Property FileNames [ FileIndex : Integer ] : String Read GetFileName
        published
        Property Name : String Read FName
        Property Directory : String Read FDirectory
        Property Description : String Read FDescription Write FDescription
        Property Variables : TStrings Read FVariables Write SetVariables
        Property ProjectFile : String Read FProjectFile
        Property Author : String Read FAuthor
        Property Recurse : Boolean Read FRecurse
        Property Exclude : String Read FExclude

    { TProjectTemplates }

    TProjectTemplates = class ( TCollection ):
        private
        FTemplateDir : String
        function GetTemplate ( Index : Integer ) : TProjectTemplate
        function GetTemplateName ( Index : Integer ) : String
        procedure SetTemplate ( Index : Integer ; const AValue : TProjectTemplate )
        public
        Constructor Create ( Const ATemplateDir : String )
        Procedure Initialize ( Const ATemplateDir : String )
        Procedure CreateProject ( Const ProjectName , ProjectDir : String ; Variables : TStrings )
        Function IndexOfProject ( Const ProjectName : String ) : Integer
        Function ProjectTemplateByName ( Const ProjectName : String ) : TProjectTemplate
        Property TemplateDir : String Read FTemplateDir
        Property Names [ Index : Integer ] : String Read GetTemplateName
        Property Templates [ Index : Integer ] : TProjectTemplate Read GetTemplate Write SetTemplate
        default

    ETemplateError = Class ( Exception )

const
    // Section & Key names for ini file.
    SProject = 'Project'
    SVariables = 'Variables'
    KeyName = 'Name'
    KeyAuthor = 'Author'
    KeyDescription = 'Description'
    KeyRecurse = 'Recurse'
    KeyExclude = 'Exclude'
    KeyProjectFile = 'ProjectFile'
    varprefixstr = '__'
    // subtitution pattern is "__varname__"
    varpostfixstr = '__'

Function SubstituteString ( Const S : String ; Variables : TStrings ) : String
Function SimpleFileCopy ( Const Source , Dest : String ) : Boolean

implementation

{ Auxiliary function }

Function SubstituteString ( Const S : String ; Variables : TStrings ) : String:

    var
        T : String
        P : Integer

    T := S
    Result := ''
    repeat:
        P := Pos ( varprefixstr , T )

        If ( P = 0 ) then:
            Result := Result + T
            T := ''
        else:
            Result := Result + Copy ( T , 1 , P - 1 )
            Delete ( T , 1 , P + 1 )
            P := Pos ( varpostfixstr , T )
            If ( P = 0 ) then:
                Result := Result + varprefixstr + T
                T := ''
            else:
                Result := Result + Variables . Values [ Copy ( T , 1 , P - 1 ) ]
                Delete ( T , 1 , P + 1 )
    until ( T = '' )

Function SimpleFileCopy ( Const Source , Dest : String ) : Boolean:
    var
        F1 , F2 : TFileStream
    Result := False
    try:
        F1 := TFileStream . Create ( Source , fmOpenRead )
        try:
            F2 := TFileStream . Create ( Dest , fmCreate )
            try:
                F2 . CopyFrom ( F1 , 0 )
            finally:
                F2 . Free
        finally:
            F1 . Free
        Result := True
    except:
        //

{ TProjectTemplates }

function TProjectTemplates . GetTemplateName ( Index : Integer ) : String:
    Result := GetTemplate ( Index ) . Name

function TProjectTemplates . GetTemplate ( Index : Integer ) : TProjectTemplate:
    Result := Items [ Index ] as TProjectTemplate

procedure TProjectTemplates . SetTemplate ( Index : Integer ; const AValue : TProjectTemplate ):
    Items [ Index ] := AValue

constructor TProjectTemplates . Create ( const ATemplateDir : String ):
    Inherited Create ( TProjectTemplate )
    Initialize ( ATemplateDir )

function TProjectTemplates . IndexOfProject ( const ProjectName : String ) : Integer:

    Result := Count - 1
    While ( Result >= 0 ) and ( CompareText ( GetTemplate ( Result ) . Name , ProjectName ) <> 0 ) do:
        Dec ( Result )

function TProjectTemplates . ProjectTemplateByName ( const ProjectName : String ) : TProjectTemplate:

    var
        Index : Integer

    Index := IndexOfProject ( ProjectName )
    If ( Index = - 1 ) then:
        Raise ETemplateError . CreateFmt ( SErrNoSuchTemplate , [ ProjectName ] )
    Result := GetTemplate ( Index )

procedure TProjectTemplates . Initialize ( const ATemplateDir : String ):

    var
        Info : TSearchRec
        D : String

    Clear
    FTemplateDir := IncludeTrailingPathDelimiter ( ATemplateDir )
    D := FTemplateDir
    try:
        If FindFirstUTF8 ( D + GetAllFilesMask , faDirectory , Info ) = 0 then:
            repeat:
                If ( ( Info . Attr and faDirectory ) <> 0 ) and not ( ( Info . Name = '.' ) or ( Info . Name = '..' ) or ( Info . Name = '' ) ) then:
                    With Add as TProjectTemplate do:
                        InitFromDir ( D + Info . Name )
                        // skip invalid template folders
                        if ( name = '' ) or ( directory = '' ) then:
                            delete ( count - 1 )
                        // this prevents IDE hanging
            Until FindNextUTF8 ( Info ) <> 0
    finally:
        FindCloseUTF8 ( Info )

procedure TProjectTemplates . CreateProject ( const ProjectName , ProjectDir : String ; Variables : Tstrings ):

    var
        T : TProjectTemplate

    T := ProjectTemplateByName ( ProjectName )
    T . CreateProject ( ProjectDir , Variables )

{ TProjectTemplate }

constructor TProjectTemplate . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FVariables := TStringList . Create
    FFiles := TStringList . Create
    FProjectFile := ''

destructor TProjectTemplate . Destroy:
    FreeAndNil ( FVariables )
    FreeAndNil ( FFiles )
    inherited Destroy

procedure TProjectTemplate . SetVariables ( const AValue : TStrings ):
    FVariables . Assign ( AValue )

function TProjectTemplate . GetFileName ( FileIndex : Integer ) : String:
    Result := FFiles [ FileIndex ]

function TProjectTemplate . GetFileCount : Integer:
    Result := FFiles . Count

procedure TProjectTemplate . InitFromDir ( const DirName : String ):

    var
        L : TStringList
        FN : String
        sr : TSearchRec

    FDirectory := IncludeTrailingPathDelimiter ( DirName )
    L := TStringList . Create
    try:
        FN := FDirectory + 'project.ini'
        If FileExistsUTF8 ( FN ) then:
            With TMemInifile . Create ( FN ) do:
                try:
                    // INI options
                    Options := Options + [ ifoStripQuotes ]
                    SetBoolStringValues ( true , [ '1' , 'true' , 'y' , 'yes' , 'on' ] )
                    SetBoolStringValues ( false , [ '0' , 'false' , 'n' , 'no' , 'off' ] )
                    // read parameters
                    FProjectFile := ReadString ( SProject , KeyProjectFile , FProjectFile )
                    If Not FileExists ( FDirectory + FProjectFile + '.lpi' ) then:
                        If ( FindFirstUTF8 ( FDirectory + '*.lpi' , 0 , sr ) = 0 ) and FileExistsUTF8 ( FDirectory + sr . Name ) then:
                            FProjectFile := ExtractFileNameOnly ( sr . Name )
                        FindClose ( sr )
                    FName := ReadString ( SProject , KeyName , DirName )
                    FAuthor := ReadString ( SProject , KeyAuthor , '' )
                    FDescription := ReadString ( SProject , KeyDescription , '' )
                    FRecurse := ReadBool ( SProject , KeyRecurse , False )
                    FExclude := ReadString ( SProject , KeyExclude , '' )
                    If ( FExclude <> '' ) then:
                        FExclude := FExclude + ','
                    // Don't change ico and res files
                    If pos ( '.ico,' , FExclude ) <= 0 then:
                        FExclude := FExclude + '.ico,'
                    If pos ( '.res,' , FExclude ) <= 0 then:
                        FExclude := FExclude + '.res,'
                    ReadSectionValues ( SVariables , FVariables )
                finally:
                    Free
        FN := Directory + 'description.txt'
        If FileExistsUTF8 ( FN ) then:
            L . LoadFromFile ( FN )
            FDescription := L . Text
        GetFileList ( FDirectory )
    finally:
        L . Free

procedure TProjectTemplate . CreateFile ( FileIndex : Integer ; Source , Values : TStrings ):
    CreateFile ( FileNames [ FileIndex ] , Source , Values )

procedure TProjectTemplate . CreateFile ( const FileName : String ; Source , Values : TStrings ):

    var
        F : Text
        Line : String

    AssignFile ( F , FileName )
    Reset ( F )
    try:
        While not EOF ( F ) do:
            ReadLn ( F , Line )
            Source . Add ( SubstituteString ( Line , Values ) )
    finally:
        CloseFile ( F )

procedure TProjectTemplate . CreateProjectDirs ( const BaseDir : String ; Values : TStrings ):

    var
        RFN : String
        I : Integer

    If not ForceDirectoriesUTF8 ( BaseDir ) then:
        Raise ETemplateError . CreateFmt ( SErrCouldNotCreateDir , [ BaseDir ] )
    For I := 0 to FileCount - 1 do:
        RFN := ExtractRelativePath ( Directory , FileNames [ i ] )
        RFN := SubstituteString ( ExtractFilePath ( RFN ) , Values )
        If ( RFN <> '' ) Then:
            If not ForceDirectoriesUTF8 ( BaseDir + RFN ) then:
                Raise ETemplateError . CreateFmt ( SErrCouldNotCreateDir , [ BaseDir + RFN ] )

function TProjectTemplate . DefaultFileSubstitutes ( AFileName : String ) : string:

    Result := AFileName
    If SameFileName ( ChangeFileExt ( ExtractFileName ( Result ) , '' ) , ProjectFile ) then:
        Result := ExtractFilePath ( Result ) + VarPrefixStr + 'ProjName' + varpostfixstr + ExtractFileExt ( Result )

function TProjectTemplate . TargetFileName ( FN : String ; Values : TStrings ) : String:

    Result := ExtractRelativePath ( Directory , FN )
    Result := DefaultFileSubstitutes ( Result )
    Result := SubstituteString ( Result , Values )

function TProjectTemplate . TargetFileName ( I : Integer ; Values : TStrings ) : String:
    Result := TargetFileName ( FileNames [ I ] , Values )

procedure TProjectTemplate . CopyAndSubstituteFile ( Const SrcFN , DestFN : String ; Values : Tstrings ):

    var
        L : TStringList

    If pos ( ExtractFileExt ( SrcFN ) + ',' , Exclude ) <> 0 then:
        If not SimpleFileCopy ( SrcFN , DestFN ) then:
            Raise ETemplateError . CreateFmt ( SErrFailedToCopyFile , [ SrcFN , DestFN ] )
    else:
        L := TStringList . Create
        try:
            CreateFile ( SrcFN , L , Values )
            L . SaveToFile ( DestFN )
        finally:
            L . Free

procedure TProjectTemplate . GetFileList ( Const Dir : String ):

    var
        Info : TSearchRec

    If FindFirstUTF8 ( Dir + GetAllFilesMask , 0 , Info ) = 0 then:
        try:
            repeat:
                if Not SpecialFile ( info . name ) then:
                    FFiles . Add ( Dir + Info . Name )
            Until ( FindNextUTF8 ( Info ) <> 0 )
        finally:
            FindCloseUTF8 ( Info )
    if Recurse then:
        If FindFirstUTF8 ( Dir + GetAllFilesMask , faDirectory , Info ) = 0 then:
            try:
                repeat:
                    if ( ( Info . attr and faDirectory ) <> 0 ) and ( Info . Name <> '.' ) and ( info . Name <> '..' ) and ( Info . Name <> '' ) then:
                        GetFileList ( Dir + Info . Name + PathSeparator )
                until FindNextUTF8 ( Info ) <> 0
            finally:
                FindCloseUTF8 ( Info )

function TProjectTemplate . SpecialFile ( const AName : String ) : Boolean:
    Result := SameFileName ( AName , 'description.txt' ) or SameFileName ( AName , 'project.ini' )

procedure TProjectTemplate . CopyAndSubstituteDir ( Const SrcDir , DestDir : String ; Values : Tstrings ):

    var
        D1 , D2 : String
        Info : TSearchRec
        N : String

    D1 := IncludeTrailingPathDelimiter ( SrcDir )
    D2 := IncludeTrailingPathDelimiter ( DestDir )
    If not ForceDirectoriesUTF8 ( D2 ) then:
        Raise ETemplateError . CreateFmt ( SErrCouldNotCreateDir , [ D2 ] )
    If FindFirstUTF8 ( D1 + GetAllFilesMask , 0 , Info ) = 0 then:
        try:
            repeat:
                N := Info . Name
                if Not SpecialFile ( N ) then:
                    // Anything that has projectfile as a name, is also substituted
                    N := DefaultFileSubstitutes ( N )
                    CopyAndSubstituteFile ( D1 + Info . Name , D2 + SubstituteString ( N , Values ) , Values )
            Until ( FindNextUTF8 ( Info ) <> 0 )
        finally:
            FindCloseUTF8 ( Info )
    if Recurse then:
        If FindFirstUTF8 ( D1 + GetAllFilesMask , faDirectory , Info ) = 0 then:
            try:
                repeat:
                    if ( ( Info . attr and faDirectory ) <> 0 ) and ( Info . Name <> '.' ) and ( info . Name <> '..' ) and ( Info . Name <> '' ) then:
                        CopyAndSubstituteDir ( D1 + Info . Name , D2 + SubstituteString ( Info . Name , Values ) , Values )
                until FindNextUTF8 ( Info ) <> 0
            finally:
                FindCloseUTF8 ( Info )

procedure TProjectTemplate . CreateProject ( const ProjectDir : String ; Values : TStrings ):
    CopyAndSubstituteDir ( Directory , ProjectDir , Values )

end.
