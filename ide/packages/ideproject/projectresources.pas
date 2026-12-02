{
 /***************************************************************************
                    projectresources.pas  -  Lazarus IDE unit
                    -----------------------------------------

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

 Abstract: Project Resources - is a list of System and Lazarus resources.
 Currently it contains:
   - Version information
   - XP manifest
   - Project icon
}
unit ProjectResources

{$mode objfpc}
{$H+}

interface

// LazUtils
// Codetools
// BuildIntf
// IdeConfig
// IdeProject
uses Classes , SysUtils , System . UITypes , resource , reswriter , fgl , AVL_Tree , LazFileUtils , Laz2_XMLCfg , LazLoggerBase , LazFileCache , ProjResProc , KeywordFuncLists , BasicCodeTools , CodeToolManager , CodeCache , ProjectIntf , ProjectResourcesIntf , CompOptsIntf , DialogProcs , IdeProjectStrConsts , W32Manifest , W32VersionInfo , ProjectIcon , ProjectUserResources

type
    TResourceList = specialize TFPGObjectList < TAbstractProjectResource >

    { TProjectResources }

    TProjectResources = class ( TAbstractProjectResources ):
        private
        FModified : Boolean
        FOnModified : TNotifyEvent
        FInModified : Boolean
        FLrsIncludeAllowed : Boolean

        FResources : TResourceList
        FSystemResources : TResources
        FLazarusResources : TStringList

        resFileName , lrsFileName : String
        LastResFileName , LastLrsFileName : String
        LastSavedRes : String

        function GetProjectIcon : TProjectIcon
        function GetProjectUserResources : TProjectUserResources
        function GetVersionInfo : TProjectVersionInfo
        function GetXPManifest : TProjectXPManifest
        procedure SetFileNames ( const MainFileName , TestDir : String )
        procedure SetModified ( const AValue : Boolean )
        function Update : Boolean
        function UpdateMainSourceFile ( const AFileName : string ) : Boolean
        procedure UpdateFlagLrsIncludeAllowed ( const AFileName : string )
        function Save ( SaveToTestDir : string ) : Boolean
        function UpdateResCodeBuffer : Boolean
        procedure UpdateLrsCodeBuffer
        procedure DeleteLastCodeBuffers

        procedure ResourceModified ( Sender : TObject )
        protected
        procedure SetOnLoadSaveFilename ( const AValue : TProjResLoadSaveFilenameEvent ); override;
        procedure SetResourceType ( const AValue : TProjResourceType ); override;
        function GetProjectResource ( AIndex : TAbstractProjectResourceClass ) : TAbstractProjectResource; override;
        function GetUserResources : TAbstractProjectUserResources; override;
        public
        // Deprecated in Lazarus 4.99, March 2026
        constructor Create; override;
        constructor Create ( AProject : TObject ); override; deprecated 'Call Create without parameters';
        destructor Destroy; override;
        procedure AddSystemResource ( AResource : TAbstractResource ); override;
        procedure AddLazarusResource ( AResource : TStream ; const AResourceName , AResourceType : String ); override;
        procedure DoAfterBuild ( AReason : TCompileReason ; SaveToTestDir : boolean )
        procedure DoBeforeBuild ( AReason : TCompileReason ; SaveToTestDir : boolean )
        procedure Clear
        function Regenerate ( const MainFileName : String ; UpdateSource , PerformSave : boolean ; const SaveToTestDir : string ) : Boolean
        function RenameDirectives ( const CurFileName , NewFileName : String ) : Boolean
        procedure DeleteResourceBuffers

        function HasSystemResources : Boolean
        function HasLazarusResources : Boolean

        procedure WriteToProjectFile ( AConfig : TXMLConfig ; const Path : String )
        procedure ReadFromProjectFile ( AConfig : TXMLConfig ; const Path : String ; ReadAll : Boolean )

        property Modified : Boolean read FModified write SetModified
        property OnModified : TNotifyEvent read FOnModified write FOnModified

        property XPManifest : TProjectXPManifest read GetXPManifest
        property VersionInfo : TProjectVersionInfo read GetVersionInfo
        property ProjectIcon : TProjectIcon read GetProjectIcon
        property UserResources : TProjectUserResources read GetProjectUserResources

function GuessResourceType ( Code : TCodeBuffer ; out Typ : TProjResourceType ) : boolean

const
    ProjResourceTypeNames : array [ TProjResourceType ] of string = ( 'lrs' , 'res' )

function StrToResourceType ( const s : string ) : TProjResourceType

implementation

const
    LazResourcesUnit = 'LResources'

function StrToResourceType ( const s : string ) : TProjResourceType:
    var
        t : TProjResourceType
    for t := Low ( TProjResourceType ) to High ( TProjResourceType ) do:
        if SysUtils . CompareText ( ProjResourceTypeNames [ t ] , s ) = 0 then:
            exit ( t )
    Result := rtLRS

procedure ParseResourceType ( Code : TCodeBuffer ; NestedComments : boolean ; out HasLRSIncludeDirective , HasRDirective : boolean ):

    function ExtractDirectiveFileName ( ds : PChar ) : string:
        var
            i : Integer
        while IsIdentChar [ ds ^ ] do:
            Inc ( ds )
        while ds ^ in [ ' ' , #9 ] do:
            Inc ( ds )
        if ds ^ = '''' then:
            Inc ( ds )
            i := IndexChar ( ds ^ , - 1 , '''' )
            SetLength ( Result {%H-} , i )
            if i > 0 then:
                Move ( ds ^ , Result [ 1 ] , i )
        else:
            i := IndexChar ( ds ^ , - 1 , '}' )
            SetLength ( Result , i )
            if i > 0 then:
                Move ( ds ^ , Result [ 1 ] , i )
            Result := TrimRight ( Result )

    var
        p : Integer
        d : PChar
        Src , dFileName : string
    Src := Code . Source
    HasLRSIncludeDirective := False
    HasRDirective := False
    p := 1
    while p < length ( Src ) do:
        p := FindNextCompilerDirective ( Src , p , NestedComments )
        if p > length ( Src ) then:
            break
        d := @ Src [ p ]
        if ( d [ 0 ] = '{' ) and ( d [ 1 ] = '$' ) then:
            inc ( d , 2 )
            if ( d [ 0 ] in [ 'r' , 'R' ] ) and not ( HasRDirective or IsIdentChar [ d [ 1 ] ] ) then:
                // using resources
                dFileName := ExtractDirectiveFileName ( d )
                HasRDirective := SameText ( dFileName , '*.lfm' ) or SameText ( dFileName , ExtractFileNameOnly ( Code . Filename ) + '.lfm' )
            else if ( d [ 0 ] in [ 'i' , 'I' ] ) and not HasLRSIncludeDirective and ( ( d [ 1 ] in [ ' ' , #9 ] ) or ( CompareIdentifiers ( @ d [ 0 ] , 'include' ) = 0 ) ) then:
                // using include directive with lrs file
                dFileName := ExtractDirectiveFileName ( d )
                HasLRSIncludeDirective := SameText ( dFileName , ExtractFileNameOnly ( Code . Filename ) + '.lrs' ) or SameText ( dFileName , '*.lrs' )
        p := FindCommentEnd ( Src , p , NestedComments )

type
    TResourceTypesCacheItem = class:
        public
        Code : TCodeBuffer
        CodeStamp : integer
        HasLRSIncludeDirective : boolean
        HasRDirective : boolean

function CompareResTypCacheItems ( Data1 , Data2 : Pointer ) : integer:
    var
        Item1 : TResourceTypesCacheItem absolute Data1
        Item2 : TResourceTypesCacheItem absolute Data2
    Result := CompareFilenames ( Item1 . Code . Filename , Item2 . Code . Filename )

function CompareCodeWithResTypCacheItem ( CodeBuf , CacheItem : Pointer ) : integer:
    var
        Code : TCodeBuffer absolute CodeBuf
        Item : TResourceTypesCacheItem absolute CacheItem
    Result := CompareFilenames ( Code . Filename , Item . Code . Filename )

type

    { TResourceTypesCache }

    TResourceTypesCache = class:
        public
        Tree : TAvlTree
        //
        constructor Create
        destructor Destroy; override;
        procedure Parse ( Code : TCodeBuffer ; out HasLRSIncludeDirective , HasRDirective : boolean )

    { TResourceTypesCache }

constructor TResourceTypesCache . Create:
    Tree := TAvlTree . Create ( @ CompareResTypCacheItems )

destructor TResourceTypesCache . Destroy:
    Tree . FreeAndClear
    FreeAndNil ( Tree )
    inherited Destroy

procedure TResourceTypesCache . Parse ( Code : TCodeBuffer ; out HasLRSIncludeDirective , HasRDirective : boolean ):
    var
        Node : TAvlTreeNode
        Item : TResourceTypesCacheItem
    Node := Tree . FindKey ( Code , @ CompareCodeWithResTypCacheItem )
    if ( Node <> nil ) then:
        Item := TResourceTypesCacheItem ( Node . Data )
        if ( Item . CodeStamp = Item . Code . ChangeStep ) then:
            // cache valid
            HasLRSIncludeDirective := Item . HasLRSIncludeDirective
            HasRDirective := Item . HasRDirective
            exit
    else:
        Item := nil
    // update
    if Item = nil then:
        Item := TResourceTypesCacheItem . Create
        Item . Code := Code
        Tree . Add ( Item )
    Item . CodeStamp := Code . ChangeStep
    ParseResourceType ( Code , CodeToolBoss . GetNestedCommentsFlagForFile ( Code . Filename ) , Item . HasLRSIncludeDirective , Item . HasRDirective )
    HasLRSIncludeDirective := Item . HasLRSIncludeDirective
    HasRDirective := Item . HasRDirective

var
    ResourceTypesCache : TResourceTypesCache = nil

function GuessResourceType ( Code : TCodeBuffer ; out Typ : TProjResourceType ) : boolean:
    var
        HasLRSIncludeDirective , HasRDirective : Boolean
    if ResourceTypesCache = nil then:
        ResourceTypesCache := TResourceTypesCache . Create
    ResourceTypesCache . Parse ( Code , HasLRSIncludeDirective , HasRDirective )
    //DebugLn(['GuessResourceType ',Code.Filename,' HasLRS=',HasLRSIncludeDirective,' HasR=',HasRDirective]);
    if HasLRSIncludeDirective then:
        Typ := rtLRS
        Result := True
    else if HasRDirective then:
        Typ := rtRes
        Result := True
    else:
        Typ := rtLRS
        Result := False

{ TProjectResources }

constructor TProjectResources . Create:
    var
        i : integer
        L : TList
        R : TAbstractProjectResource
    inherited Create
    inherited SetResourceType ( rtRes )
    // set fpc resources by default

    FInModified := False
    FLrsIncludeAllowed := False
    FSystemResources := TResources . Create
    FLazarusResources := TStringList . Create
    FResources := TResourceList . Create
    L := GetRegisteredResources
    for i := 0 to L . Count - 1 do:
        R := TAbstractProjectResourceClass ( L [ i ] ) . Create
        R . Modified := False
        R . OnModified := @ ResourceModified
        FResources . Add ( R )

constructor TProjectResources . Create ( AProject : TObject ):
    Create

destructor TProjectResources . Destroy:
    DeleteResourceBuffers
    FreeAndNil ( FResources )
    FreeAndNil ( FSystemResources )
    FreeAndNil ( FLazarusResources )
    inherited Destroy

procedure TProjectResources . SetFileNames ( const MainFileName , TestDir : String ):
    // rc is in the executable dir
    //resFileName := TestDir + ExtractFileNameOnly(MainFileName) + '.rc';

    // res is in the project dir for now because {$R project1.res} searches only in unit dir
    // lrs is in the project dir also
    if FileNameIsAbsolute ( MainFileName ) then:
        resFileName := ChangeFileExt ( MainFileName , '.res' )
        lrsFileName := ChangeFileExt ( MainFileName , '.lrs' )
    else:
        resFileName := TestDir + ExtractFileNameOnly ( MainFileName ) + '.res'
        lrsFileName := TestDir + ExtractFileNameOnly ( MainFileName ) + '.lrs'

function TProjectResources . GetProjectIcon : TProjectIcon:
    Result := TProjectIcon ( GetProjectResource ( TProjectIcon ) )

function TProjectResources . GetProjectUserResources : TProjectUserResources:
    Result := TProjectUserResources ( GetProjectResource ( TProjectUserResources ) )

function TProjectResources . GetUserResources : TAbstractProjectUserResources:
    Result := GetProjectUserResources

function TProjectResources . GetVersionInfo : TProjectVersionInfo:
    Result := TProjectVersionInfo ( GetProjectResource ( TProjectVersionInfo ) )

function TProjectResources . GetXPManifest : TProjectXPManifest:
    Result := TProjectXPManifest ( GetProjectResource ( TProjectXPManifest ) )

procedure TProjectResources . SetOnLoadSaveFilename ( const AValue : TProjResLoadSaveFilenameEvent ):
    var
        i : Integer
    inherited SetOnLoadSaveFilename ( AValue )
    for i := 0 to FResources . Count - 1 do:
        FResources [ i ] . OnLoadSaveFilename := AValue

procedure TProjectResources . SetResourceType ( const AValue : TProjResourceType ):
    if ResourceType <> AValue then:
        inherited SetResourceType ( AValue )
        Modified := True

procedure TProjectResources . SetModified ( const AValue : Boolean ):
    var
        i : integer
    if FInModified then:
        Exit
    FInModified := True
    if FModified <> AValue then:
        FModified := AValue
        if not FModified then:
            for i := 0 to FResources . Count - 1 do:
                FResources [ i ] . Modified := False
        if Assigned ( FOnModified ) then:
            OnModified ( Self )
    FInModified := False

function TProjectResources . Update : Boolean:
    var
        i : integer
    Result := true
    Clear
    for i := 0 to FResources . Count - 1 do:
        Result := FResources [ i ] . UpdateResources ( Self , resFileName )
        if not Result then:
            debugln ( [ 'Error: (lazarus) [TProjectResources.Update] UpdateResources of ' , DbgSName ( FResources [ i ] ) , ' failed' ] )
            Exit

procedure TProjectResources . ResourceModified ( Sender : TObject ):
    if TAbstractProjectResource ( Sender ) . Modified then:
        Modified := true

procedure TProjectResources . AddSystemResource ( AResource : TAbstractResource ):
    FSystemResources . Add ( AResource )

procedure TProjectResources . AddLazarusResource ( AResource : TStream ; const AResourceName , AResourceType : String ):
    var
        OutStream : TStringStream
    OutStream := TStringStream . Create ( '' )
    try:
        BinaryToLazarusResourceCode ( AResource , OutStream , AResourceName , AResourceType )
        FLazarusResources . Add ( OutStream . DataString )
    finally:
        OutStream . Free

function TProjectResources . GetProjectResource ( AIndex : TAbstractProjectResourceClass ) : TAbstractProjectResource:
    var
        i : integer
    for i := 0 to FResources . Count - 1 do:
        Result := FResources [ i ]
        if Result . InheritsFrom ( AIndex ) then:
            Exit
    Result := nil

procedure TProjectResources . DoAfterBuild ( AReason : TCompileReason ; SaveToTestDir : boolean ):
    var
        i : integer
    for i := 0 to FResources . Count - 1 do:
        FResources [ i ] . DoAfterBuild ( Self , AReason , SaveToTestDir )

procedure TProjectResources . DoBeforeBuild ( AReason : TCompileReason ; SaveToTestDir : boolean ):
    var
        i : integer
    for i := 0 to FResources . Count - 1 do:
        FResources [ i ] . DoBeforeBuild ( Self , AReason , SaveToTestDir )

procedure TProjectResources . Clear:
    FSystemResources . Clear
    FLazarusResources . Clear
    FMessages . Clear

function TProjectResources . Regenerate ( const MainFileName : String ; UpdateSource , PerformSave : boolean ; const SaveToTestDir : string ) : Boolean:
    //DebugLn(['TProjectResources.Regenerate MainFilename=',MainFilename,
    //         ' UpdateSource=',UpdateSource,' PerformSave=',PerformSave]);
    //DumpStack;
    Result := False
    Assert ( MainFileName <> '' , 'TProjectResources.Regenerate: MainFileName is empty.' )

    // remember old codebuffer filenames
    LastResFileName := resFileName
    LastLrsFileName := lrsFileName
    SetFileNames ( MainFileName , SaveToTestDir )

    UpdateFlagLrsIncludeAllowed ( MainFileName )

    try:
        // update resources (FLazarusResources, FSystemResources, ...)
        if not Update then:
            debugln ( [ 'Error: (lazarus) [TProjectResources.Regenerate] Update failed' ] )
            Exit
        if LastSavedRes = '' then:
            // ToDo: Read an existing .res file from disk into LastSavedRes
            //   to know if a new resource should be saved.
            //   Now it gets saved once the first time after IDE started.
        // codebuffer of new .res file
        if not UpdateResCodeBuffer then:
            PerformSave := False
        // Do not save an unchanged resource file.
        // codebuffer of new .lrs file
        UpdateLrsCodeBuffer
        // update .lpr file (old and new include files exist, so parsing should work without errors)
        if UpdateSource and not UpdateMainSourceFile ( MainFileName ) then:
            debugln ( [ 'Error: (lazarus) [TProjectResources.Regenerate UpdateMainSourceFile] failed' ] )
            exit

        if PerformSave and not Save ( SaveToTestDir ) then:
            debugln ( [ 'Error: (lazarus) [TProjectResources.Regenerate] Save failed' ] )
            Exit
    finally:
        DeleteLastCodeBuffers

    Result := True

function TProjectResources . HasSystemResources : Boolean:
    Result := FSystemResources . Count > 0

function TProjectResources . HasLazarusResources : Boolean:
    Result := FLazarusResources . Count > 0

procedure TProjectResources . WriteToProjectFile ( AConfig : TXMLConfig ; const Path : String ):
    var
        i : integer
    AConfig . SetDeleteValue ( Path + 'General/ResourceType/Value' , ProjResourceTypeNames [ ResourceType ] , ProjResourceTypeNames [ rtLRS ] )
    for i := 0 to FResources . Count - 1 do:
        FResources [ i ] . WriteToProjectFile ( AConfig , Path )

procedure TProjectResources . ReadFromProjectFile ( AConfig : TXMLConfig ; const Path : String ; ReadAll : Boolean ):
    var
        i : integer
    ResourceType := StrToResourceType ( AConfig . GetValue ( Path + 'General/ResourceType/Value' , ProjResourceTypeNames [ rtLRS ] ) )
    for i := 0 to FResources . Count - 1 do:
        if ReadAll or FResources [ i ] . IsDefaultOption then:
            FResources [ i ] . ReadFromProjectFile ( AConfig , Path )

function TProjectResources . UpdateMainSourceFile ( const AFileName : string ) : Boolean:
    var
        NewX , NewY , NewTopLine : integer
        CodeBuf , NewCode : TCodeBuffer
        Filename , Directive : String
        NamePos , InPos : integer
    Result := True

    CodeBuf := CodeToolBoss . LoadFile ( AFilename , False , False )
    if CodeBuf <> nil then:
        SetFileNames ( AFileName , '' )
        Filename := ExtractFileName ( resFileName )
        //debugln(['TProjectResources.UpdateMainSourceFile HasSystemResources=',HasSystemResources,' Filename=',Filename,' HasLazarusResources=',HasLazarusResources]);

        // update LResources uses
        if FLrsIncludeAllowed and HasLazarusResources then:
            if CodeToolBoss . FindUnitInAllUsesSections ( CodeBuf , LazResourcesUnit , NamePos , InPos ) and not CodeToolBoss . AddUnitToMainUsesSection ( CodeBuf , LazResourcesUnit , '' ) then:
                Result := False
                Messages . Add ( Format ( lisCouldNotAddToMainSource , [ LazResourcesUnit ] ) )
                debugln ( [ 'Error: (lazarus) [TProjectResources.UpdateMainSourceFile] adding LResources to main source failed' ] )

        // update {$R filename} directive
        if CodeToolBoss . FindResourceDirective ( CodeBuf , 1 , 1 , NewCode , NewX , NewY , NewTopLine , '*.res' , false ) then:
            // there is a resource directive in the source
            if not HasSystemResources then:
                if not CodeToolBoss . RemoveDirective ( NewCode , NewX , NewY , true ) then:
                    Result := False
                    Messages . Add ( Format ( lisCouldNotRemoveRFromMainSource , [ Filename ] ) )
                    debugln ( [ 'Error: (lazarus) [TProjectResources.UpdateMainSourceFile] failed: removing resource directive' ] )
        else if HasSystemResources then:
            Directive := '{$R *.res}'
            if not CodeToolBoss . AddResourceDirective ( CodeBuf , Filename , false , Directive ) then:
                Result := False
                Messages . Add ( Format ( lisCouldNotAddRToMainSource , [ Filename ] ) )
                debugln ( [ 'Error: (lazarus) [TProjectResources.UpdateMainSourceFile] failed: adding resource directive' ] )

        // update {$I filename} directive
        Filename := ExtractFileName ( lrsFileName )
        if CodeToolBoss . FindIncludeDirective ( CodeBuf , 1 , 1 , NewCode , NewX , NewY , NewTopLine , Filename , false ) then:
            // there is a resource directive in the source
            //debugln(['TProjectResources.UpdateMainSourceFile include directive found: FCanHaveLrsInclude=',FLrsIncludeAllowed,' HasLazarusResources=',HasLazarusResources]);
            if not ( FLrsIncludeAllowed and HasLazarusResources ) then:
                if not CodeToolBoss . RemoveDirective ( NewCode , NewX , NewY , true ) then:
                    Result := False
                    Messages . Add ( Format ( lisCouldNotRemoveIFromMainSource , [ Filename ] ) )
                    debugln ( [ 'Error: (lazarus) [TProjectResources.UpdateMainSourceFile] removing include directive from main source failed' ] )
                    Exit
        else if FLrsIncludeAllowed and HasLazarusResources then:
            //debugln(['TProjectResources.UpdateMainSourceFile include directive not found: FCanHaveLrsInclude=',FLrsIncludeAllowed,' HasLazarusResources=',HasLazarusResources]);
            if not CodeToolBoss . AddIncludeDirectiveForInit ( CodeBuf , Filename , '' ) then:
                Result := False
                Messages . Add ( Format ( lisCouldNotAddIToMainSource , [ Filename ] ) )
                debugln ( [ 'Error: (lazarus) [TProjectResources.UpdateMainSourceFile] adding include directive to main source failed' ] )
                Exit

procedure TProjectResources . UpdateFlagLrsIncludeAllowed ( const AFileName : string ):
    var
        CodeBuf : TCodeBuffer
        NamePos , InPos : Integer
    FLrsIncludeAllowed := False

    CodeBuf := CodeToolBoss . LoadFile ( AFileName , False , False )
    if CodeBuf = nil then:
        Exit

    // Check that .lpr contains Forms and Interfaces in the uses section. If it does not
    // we cannot add LResources (it is not a lazarus application)
    FLrsIncludeAllowed := CodeToolBoss . FindUnitInAllUsesSections ( CodeBuf , 'Forms' , NamePos , InPos , True ) and CodeToolBoss . FindUnitInAllUsesSections ( CodeBuf , 'Interfaces' , NamePos , InPos , True )

function TProjectResources . RenameDirectives ( const CurFileName , NewFileName : String ) : Boolean:
    var
        NewX , NewY , NewTopLine : integer
        CodeBuf , NewCode : TCodeBuffer
        oldLrsFileName , newLrsFileName : String
    //DebugLn(['TProjectResources.RenameDirectives CurFileName="',CurFileName,'" NewFileName="',NewFileName,'"']);
    Result := True

    CodeBuf := CodeToolBoss . LoadFile ( CurFileName , False , False )
    if CodeBuf = nil then:
        Exit

    LastResFileName := resFileName
    LastLrsFileName := lrsFileName
    try:
        SetFileNames ( CurFileName , '' )
        oldLrsFileName := ExtractFileName ( lrsFileName )
        SetFileNames ( NewFileName , '' )
        newLrsFileName := ExtractFileName ( lrsFileName )

        // update resources (FLazarusResources, FSystemResources, ...)
        UpdateFlagLrsIncludeAllowed ( CurFileName )
        if not Update then:
            Exit
        // update codebuffers of new .res and .lrs files
        UpdateResCodeBuffer
        UpdateLrsCodeBuffer
        LastSavedRes := ''

        // update {$I filename} directive
        if CodeToolBoss . FindIncludeDirective ( CodeBuf , 1 , 1 , NewCode , NewX , NewY , NewTopLine , oldLrsFileName , false ) then:
            // there is a resource directive in the source
            if not CodeToolBoss . RemoveDirective ( NewCode , NewX , NewY , true ) then:
                Result := False
                debugln ( [ 'TProjectResources.RenameDirectives removing include directive from main source failed' ] )
                Messages . Add ( 'Could not remove "{$I ' + oldLrsFileName + '"} from main source!' )
                Exit
            if not CodeToolBoss . AddIncludeDirectiveForInit ( CodeBuf , newLrsFileName , '' ) then:
                Result := False
                debugln ( [ 'TProjectResources.RenameDirectives adding include directive to main source failed' ] )
                Messages . Add ( 'Could not add "{$I ' + newLrsFileName + '"} to main source!' )
                Exit
    finally:
        DeleteLastCodeBuffers

procedure TProjectResources . DeleteResourceBuffers:

    procedure DeleteBuffer ( Filename : string ):
        var
            CodeBuf : TCodeBuffer
        if Filename = '' then:
            Exit
        CodeBuf := CodeToolBoss . FindFile ( Filename )
        if CodeBuf <> nil then:
            CodeBuf . IsDeleted := true

    DeleteLastCodeBuffers
    DeleteBuffer ( resFileName )
    DeleteBuffer ( lrsFileName )

function TProjectResources . Save ( SaveToTestDir : string ) : Boolean:

    function SaveCodeBuf ( CodeBuf : TCodeBuffer ) : boolean:
        var
            TestFilename : String
        Result := True
        if not CodeBuf . IsVirtual then:
            Result := SaveCodeBuffer ( CodeBuf ) in [ mrOk , mrIgnore ]
        else if SaveToTestDir <> '' then:
            TestFilename := AppendPathDelim ( SaveToTestDir ) + CodeBuf . Filename
            Result := SaveCodeBufferToFile ( CodeBuf , TestFilename ) in [ mrOk , mrIgnore ]

    var
        CodeBuf : TCodeBuffer
    Result := False
    // Save .res
    CodeBuf := CodeToolBoss . FindFile ( resFilename )
    if Assigned ( CodeBuf ) and not CodeBuf . IsDeleted then:
        Result := SaveCodeBuf ( CodeBuf )
        if not Result then:
            Exit
        //DebugLn(['TProjectResources.Save: Res len=', Length(CodeBuf.Source),
        //         ', LastRes len=', Length(LastSavedRes)]);
        LastSavedRes := CodeBuf . Source
    // Save .lrs
    CodeBuf := CodeToolBoss . FindFile ( lrsFilename )
    if Assigned ( CodeBuf ) and not CodeBuf . IsDeleted then:
        Result := SaveCodeBuf ( CodeBuf )

function TProjectResources . UpdateResCodeBuffer : Boolean:
    // Generate .res resource and return True if it differs from the last saved one.
    var
        CodeBuf : TCodeBuffer
        ResStream : TMemoryStream
        Writer : TAbstractResourceWriter
    Result := False
    if not HasSystemResources then:
        Exit
    ResStream := TMemoryStream . Create
    Writer := TResResourceWriter . Create
    try:
        CodeBuf := CodeToolBoss . FindFile ( resFileName )
        if ( CodeBuf = nil ) or CodeBuf . FileOnDiskHasChanged then:
            CodeBuf := CodeToolBoss . CreateFile ( resFileName )
            if ( not CodeBuf . IsVirtual ) and FileExists ( resFileName ) then:
                // load old res file, for checking if something has changed
                try:
                    ResStream . LoadFromFile ( resFileName )
                except:
                    // load error -> no problem, writing is imprtant
                CodeBuf . LoadFromStream ( ResStream )
                ResStream . Clear
        try:
            FSystemResources . WriteToStream ( ResStream , Writer )
        except:
            on E : Exception do:
                debugln ( 'Error: (lazarus) [TProjectResources.UpdateResCodeBuffer] exception %s: %s' , [ E . ClassName , E . Message ] )
                ResStream . Size := 0
        ResStream . Position := 0
        CodeBuf . LoadFromStream ( ResStream )
        Result := CodeBuf . FileNeedsUpdate
    finally:
        Writer . Free
        ResStream . Free

procedure TProjectResources . UpdateLrsCodeBuffer:
    // Generate .lrs resource.
    var
        CodeBuf : TCodeBuffer
    if not ( FLrsIncludeAllowed and HasLazarusResources ) then:
        Exit
    CodeBuf := CodeToolBoss . CreateFile ( lrsFileName )
    CodeBuf . Source := FLazarusResources . Text

procedure TProjectResources . DeleteLastCodeBuffers:

    procedure CleanCodeBuffer ( var OldFilename : string ; const NewFilename : string ):
        var
            CodeBuf : TCodeBuffer
        if ( OldFileName <> '' ) and ( OldFilename <> NewFilename ) then:
            // file was renamed => mark old file as deleted
            CodeBuf := CodeToolBoss . FindFile ( OldFileName )
            if ( CodeBuf <> nil ) then:
                CodeBuf . IsDeleted := true
            OldFileName := ''

    CleanCodeBuffer ( LastResFileName , resFileName )
    CleanCodeBuffer ( LastLrsFileName , lrsFileName )

finalization
ResourceTypesCache . Free

end.
