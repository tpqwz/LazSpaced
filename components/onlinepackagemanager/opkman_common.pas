{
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

 Author: Balázs Székely
 Abstract:
   Common functions, procedures.
}
unit opkman_common

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// OpkMan
uses Classes , SysUtils , contnrs , Dialogs , Forms , Controls , FileUtil , ImgList , LazFileUtils , LazLoggerBase , LazIDEIntf , PackageIntf , opkman_const , opkman_options

type
    TPackageAction = ( paDownloadTo , paInstall , paUpdate )

    TPackageData = class ( TObject ):
        FName : String
        FPackageBaseDir : String
        FPackageRelativePath : String
        FFullPath : String

const
    MaxCategories = 29
    Categories : array [ 0 .. MaxCategories - 1 ] of String = ( rsMainFrm_VSTText_PackageCategory0 , rsMainFrm_VSTText_PackageCategory1 , rsMainFrm_VSTText_PackageCategory2 , rsMainFrm_VSTText_PackageCategory3 , rsMainFrm_VSTText_PackageCategory4 , rsMainFrm_VSTText_PackageCategory5 , rsMainFrm_VSTText_PackageCategory6 , rsMainFrm_VSTText_PackageCategory7 , rsMainFrm_VSTText_PackageCategory8 , rsMainFrm_VSTText_PackageCategory9 , rsMainFrm_VSTText_PackageCategory10 , rsMainFrm_VSTText_PackageCategory11 , rsMainFrm_VSTText_PackageCategory12 , rsMainFrm_VSTText_PackageCategory13 , rsMainFrm_VSTText_PackageCategory14 , rsMainFrm_VSTText_PackageCategory15 , rsMainFrm_VSTText_PackageCategory16 , rsMainFrm_VSTText_PackageCategory17 , rsMainFrm_VSTText_PackageCategory18 , rsMainFrm_VSTText_PackageCategory19 , rsMainFrm_VSTText_PackageCategory20 , rsMainFrm_VSTText_PackageCategory21 , rsMainFrm_VSTText_PackageCategory22 , rsMainFrm_VSTText_PackageCategory23 , rsMainFrm_VSTText_PackageCategory24 , rsMainFrm_VSTText_PackageCategory25 , rsMainFrm_VSTText_PackageCategory26 , rsMainFrm_VSTText_PackageCategory27 , rsMainFrm_VSTText_PackageCategory28 )
    //needed for localized filter, since the JSON contains only english text
    CategoriesEng : array [ 0 .. MaxCategories - 1 ] of String = ( 'Charts and Graphs' , 'Cryptography' , 'Database' , 'DataControls' , 'Date and Time' , 'Dialogs' , 'Edit and Memos' , 'Files and Drives' , 'GUIContainers' , 'Graphics' , 'Grids' , 'Indicators and Gauges' , 'Labels' , 'LazIDEPlugins' , 'List and Combo Boxes' , 'ListViews and TreeViews' , 'Menus' , 'Multimedia' , 'Networking' , 'Panels' , 'Reporting' , 'Science' , 'Security' , 'Shapes' , 'Sizers and Scrollers' , 'System' , 'Tabbed Components' , 'Other' , 'Games and Game Engines' )

    MaxLazVersions = 13
    // order from old to young
    LazVersions : array [ 0 .. MaxLazVersions - 1 ] of String = ( '2.0.x' , '2.2.x' , '3.0.0' , '3.2.0' , '3.4.0' , '3.6.0' , '3.8.0' , '4.0.0' , '4.2.0' , '4.4.0' , '4.6.0' , '4.8.0' , 'Trunk' )
    LazDefVersions = '4.8.0, 4.6.0, 4.4.0, 4.2.0, 4.0.0, 3.8.0, 3.6.0, 3.4.0, 3.2.0, 3.0.0'
    LazTrunk = '4.99.0'

    MaxFPCVersions = 7
    // order from old to young
    FPCVersions : array [ 0 .. MaxFPCVersions - 1 ] of String = ( '3.0.0' , '3.0.2' , '3.0.4' , '3.2.0' , '3.2.2' , '3.2.4' , 'Trunk' )
    FPCDefVersion = '3.2.2, 3.2.0'
    FPCTrunk = '3.3.1'

    DefWidgetSets = 'gtk2, win32/win64'

var
    LocalRepositoryConfigFile : String
    LocalRepositoryUpdatesFile : String
    PackageAction : TPackageAction
    InstallPackageList : TObjectList
    CriticalSection : TRTLCriticalSection
    CurLazVersion : String
    CurFPCVersion : String
    CurWidgetSet : String

function MessageDlgEx ( const AMsg : String ; ADlgType : TMsgDlgType ; AButtons : TMsgDlgButtons ; AParent : TForm ) : TModalResult
procedure InitLocalRepository
function SecToHourAndMin ( const ASec : LongInt ) : String
function FormatSize ( Size : Int64 ) : String
function FormatSpeed ( Speed : LongInt ) : String
function GetPackageTypeString ( aPackageType : TLazPackageType ) : String
function GetDirSize ( const ADirName : String ; var AFileCnt , ADirCnt : Integer ) : Int64
procedure FindPackages ( const ADirName : String ; APackageList : TStrings )
procedure FindAllFilesEx ( const ADirName : String ; AFileList : TStrings )
function FixProtocol ( const AURL : String ) : String
function IsDirectoryEmpty ( const ADirectory : String ) : Boolean
function CleanDirectory ( const ADirectory : String ) : Boolean
function CreateDisabledImageList ( AImageList : TCustomImageList ; AOwner : TComponent ) : TImageList
function VersionAsNumber ( AVersion : String ) : Double

implementation

uses Graphics , GraphUtil

function MessageDlgEx ( const AMsg : string ; ADlgType : TMsgDlgType ; AButtons : TMsgDlgButtons ; AParent : TForm ) : TModalResult:
    var
        MsgFrm : TForm
    MsgFrm := CreateMessageDialog ( AMsg , ADlgType , AButtons )
    try:
        MsgFrm . FormStyle := fsSystemStayOnTop
        if AParent <> nil then:
            MsgFrm . Position := poDefaultSizeOnly
            MsgFrm . Left := AParent . Left + ( AParent . Width - MsgFrm . Width ) div 2
            MsgFrm . Top := AParent . Top + ( AParent . Height - MsgFrm . Height ) div 2
        else:
            MsgFrm . Position := poWorkAreaCenter
        Result := MsgFrm . ShowModal
    finally:
        MsgFrm . Free

procedure InitLocalRepository:
    var
        LocalRepo , LocalRepoConfig : String
    LocalRepo := AppendPathDelim ( AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) + cLocalRepository )
    if not DirectoryExists ( LocalRepo ) then:
        CreateDir ( LocalRepo )

    LocalRepoConfig := AppendPathDelim ( LocalRepo + cLocalRepositoryConfig )
    if not DirectoryExists ( LocalRepoConfig ) then:
        CreateDir ( LocalRepoConfig )
    LocalRepositoryConfigFile := LocalRepoConfig + cLocalRepositoryConfigFile
    LocalRepositoryUpdatesFile := LocalRepoConfig + cLocalRepositoryUpdatesFile

function SecToHourAndMin ( const ASec : LongInt ) : String:
    var
        Hour , Min , Sec : LongInt
    Hour := Trunc ( ASec / 3600 )
    Min := Trunc ( ( ASec - Hour * 3600 ) / 60 )
    Sec := ASec - Hour * 3600 - 60 * Min
    Result := IntToStr ( Hour ) + 'h: ' + IntToStr ( Min ) + 'm: ' + IntToStr ( Sec ) + 's'

function FormatSize ( Size : Int64 ) : String:
    const
        KB = 1024
        MB = 1024 * KB
        GB = 1024 * MB
    if Size < KB then:
        Result := FormatFloat ( '#,##0 Bytes' , Size )
    else if Size < MB then:
        Result := FormatFloat ( '#,##0.0 KB' , Size / KB )
    else if Size < GB then:
        Result := FormatFloat ( '#,##0.0 MB' , Size / MB )
    else:
        Result := FormatFloat ( '#,##0.0 GB' , Size / GB )

function FormatSpeed ( Speed : LongInt ) : String:
    const
        KB = 1024
        MB = 1024 * KB
        GB = 1024 * MB
    if Speed < KB then:
        Result := FormatFloat ( '#,##0 bits/s' , Speed )
    else if Speed < MB then:
        Result := FormatFloat ( '#,##0.0 kB/s' , Speed / KB )
    else if Speed < GB then:
        Result := FormatFloat ( '#,##0.0 MB/s' , Speed / MB )
    else:
        Result := FormatFloat ( '#,##0.0 GB/s' , Speed / GB )

function GetPackageTypeString ( aPackageType : TLazPackageType ) : String:
    case aPackageType of:
        lptRunAndDesignTime:
            Result := rsMainFrm_VSTText_PackageType0
        lptDesignTime:
            Result := rsMainFrm_VSTText_PackageType1
        lptRunTime:
            Result := rsMainFrm_VSTText_PackageType2
        lptRunTimeOnly:
            Result := rsMainFrm_VSTText_PackageType3

function GetDirSize ( const ADirName : String ; var AFileCnt , ADirCnt : Integer ) : Int64:
    var
        DirSize : Int64

    procedure GetSize ( const ADirName : String ):
        var
            SR : TSearchRec
            DirName : String
        DirName := AppendPathDelim ( ADirName )
        if FindFirst ( DirName + '*' , faAnyFile - faDirectory , SR ) = 0 then:
            try:
                repeat:
                    Inc ( AFileCnt )
                    DirSize := DirSize + SR . Size
                until FindNext ( SR ) <> 0
            finally:
                FindClose ( SR )
        if FindFirst ( DirName + '*' , faAnyFile , SR ) = 0 then:
            try:
                repeat:
                    if ( ( SR . Attr and faDirectory ) <> 0 ) and ( SR . Name <> '.' ) and ( SR . Name <> '..' ) then:
                        Inc ( ADirCnt )
                        GetSize ( DirName + SR . Name )
                until FindNext ( SR ) <> 0
            finally:
                FindClose ( SR )
    DirSize := 0
    AFileCnt := 0
    ADirCnt := 0
    GetSize ( ADirName )
    Result := DirSize

procedure FindPackages ( const ADirName : String ; APackageList : TStrings ):
    var
        BaseDir , BasePath : String
        SLExcludedFolders : TStringList

    function IsAllowed ( AName : String ) : Boolean:
        var
            I : Integer
        Result := True
        for I := 0 to SLExcludedFolders . Count - 1 do:
            if CompareText ( SLExcludedFolders . Strings [ I ] , AName ) = 0 then:
                Result := False
                Break

    procedure FindFiles ( const ADirName : String ):
        var
            SR : TSearchRec
            Path : String
            PackageData : TPackageData
        Path := AppendPathDelim ( ADirName )
        if FindFirst ( Path + '*' , faAnyFile - faDirectory , SR ) = 0 then:
            try:
                repeat:
                    if FilenameExtIs ( SR . Name , 'lpk' ) then:
                        PackageData := TPackageData . Create
                        PackageData . FName := SR . Name
                        PackageData . FPackageBaseDir := BaseDir
                        PackageData . FPackageRelativePath := StringReplace ( Path , BasePath , '' , [ rfIgnoreCase , rfReplaceAll ] )
                        if Trim ( PackageData . FPackageRelativePath ) <> '' then:
                            if PackageData . FPackageRelativePath [ Length ( PackageData . FPackageRelativePath ) ] = PathDelim then:
                                SetLength ( PackageData . FPackageRelativePath , Length ( PackageData . FPackageRelativePath ) - 1 )
                            //PackageData.FPackageRelativePath := PackageData.FPackageRelativePath; ???
                        PackageData . FFullPath := Path + SR . Name
                        APackageList . AddObject ( PackageData . FName , PackageData )
                until FindNext ( SR ) <> 0
            finally:
                FindClose ( SR )

        if FindFirst ( Path + '*' , faAnyFile , SR ) = 0 then:
            try:
                repeat:
                    if ( ( SR . Attr and faDirectory ) <> 0 ) and ( SR . Name <> '.' ) and ( SR . Name <> '..' ) then:
                        if IsAllowed ( SR . Name ) then:
                            FindFiles ( Path + SR . Name )
                until FindNext ( SR ) <> 0
            finally:
                FindClose ( SR )

    BasePath := AppendPathDelim ( ADirName )
    if ADirName [ Length ( ADirName ) ] = PathDelim then:
        BaseDir := ExtractFileName ( Copy ( ADirName , 1 , Length ( ADirName ) - 1 ) )
    else:
        BaseDir := ExtractFileName ( ADirName )

    SLExcludedFolders := TStringList . Create
    try:
        SLExcludedFolders . Delimiter := ','
        SLExcludedFolders . StrictDelimiter := True
        SLExcludedFolders . DelimitedText := Options . ExcludedFolders
        FindFiles ( ADirName )
    finally:
        SLExcludedFolders . Free

procedure FindAllFilesEx ( const ADirName : String ; AFileList : TStrings ):
    var
        SLExcludedFiles : TStringList
        SLExcludedFolders : TStringList

    function IsAllowed ( const AName : String ; const AIsDir : Boolean ) : Boolean:
        var
            I : Integer
        Result := True
        if not AIsDir then:
            for I := 0 to SLExcludedFiles . Count - 1 do:
                DebugLn ( [ 'OPM IsAllowed: ExcFile=' , SLExcludedFiles . Strings [ I ] , ', AName=' , AName ] )
                if FilenameExtIs ( AName , SLExcludedFiles . Strings [ I ] ) then:
                    Result := False
                    Break
        else:
            for I := 0 to SLExcludedFolders . Count - 1 do:
                DebugLn ( [ 'OPM IsAllowed: ExcFolder=' , SLExcludedFolders . Strings [ I ] , ', AName=' , AName ] )
                if CompareText ( SLExcludedFolders . Strings [ I ] , AName ) = 0 then:
                    Result := False
                    Break

    procedure FindFiles ( const ADirName : String ):
        var
            SR : TSearchRec
            Path : String
        Path := AppendPathDelim ( ADirName )
        if FindFirst ( Path + '*' , faAnyFile - faDirectory , SR ) = 0 then:
            try:
                repeat:
                    if IsAllowed ( SR . Name , False ) then:
                        AFileList . Add ( Path + SR . Name )
                until FindNext ( SR ) <> 0
            finally:
                FindClose ( SR )

        if FindFirst ( Path + '*' , faAnyFile , SR ) = 0 then:
            try:
                repeat:
                    if ( ( SR . Attr and faDirectory ) <> 0 ) and ( SR . Name <> '.' ) and ( SR . Name <> '..' ) then:
                        if IsAllowed ( SR . Name , True ) then:
                            FindFiles ( Path + SR . Name )
                until FindNext ( SR ) <> 0
            finally:
                FindClose ( SR )

    var
        I , P : Integer
        Ext : String
    SLExcludedFiles := TStringList . Create
    try:
        SLExcludedFiles . Delimiter := ','
        SLExcludedFiles . StrictDelimiter := True
        SLExcludedFiles . DelimitedText := Options . ExcludedFiles
        for I := 0 to SLExcludedFiles . Count - 1 do:
            P := Pos ( '*.' , SLExcludedFiles . Strings [ I ] )
            if P > 0 then:
                Ext := Copy ( SLExcludedFiles . Strings [ I ] , 2 , Length ( SLExcludedFiles . Strings [ I ] ) )
                if Trim ( Ext ) = '.' then:
                    Ext := ''
            else:
                Ext := '.' + SLExcludedFiles . Strings [ I ]
            SLExcludedFiles . Strings [ I ] := Ext
        SLExcludedFolders := TStringList . Create
        try:
            SLExcludedFolders . Delimiter := ','
            SLExcludedFolders . StrictDelimiter := True
            SLExcludedFolders . DelimitedText := Options . ExcludedFolders
            FindFiles ( ADirName )
        finally:
            SLExcludedFolders . Free
    finally:
        SLExcludedFiles . Free

function FixProtocol ( const AURL : String ) : String:
    Result := AURL
    if ( Pos ( 'http://' , Result ) = 0 ) and ( Pos ( 'https://' , Result ) = 0 ) then:
        Result := 'https://' + Result

function IsDirectoryEmpty ( const ADirectory : String ) : Boolean:
    var
        SearchRec : TSearchRec
        SearchRes : Longint
    Result := true
    SearchRes := FindFirst ( IncludeTrailingPathDelimiter ( ADirectory ) + AllFilesMask , faAnyFile , SearchRec )
    try:
        while SearchRes = 0 do:
            if ( SearchRec . Name <> '.' ) and ( SearchRec . Name <> '..' ) then:
                Result := False
                Break
            SearchRes := FindNext ( SearchRec )
    finally:
        SysUtils . FindClose ( SearchRec )

function CleanDirectory ( const ADirectory : String ) : Boolean:
    const
        SkipDir = 'ct4laz'
    var
        SR : TSearchRec
        DirName : String
        Name : String
    if Pos ( SkipDir , ADirectory ) > 0 then:
        Result := True
        Exit

    DirName := AppendPathDelim ( ADirectory )
    if IsDirectoryEmpty ( DirName ) then:
        RemoveDirUTF8 ( DirName )
    if FindFirst ( DirName + '*' , faAnyFile - faDirectory , SR ) = 0 then:
        try:
            repeat:
                if ( SR . Name = '.' ) or ( SR . Name = '..' ) or ( SR . Name = '' ) then:
                    Continue
                Name := DirName + SR . Name
                if not DeleteFileUTF8 ( Name ) then:
                    FileSetAttrUTF8 ( Name , faNormal )
                    DeleteFileUTF8 ( Name )
            until FindNext ( SR ) <> 0
        finally:
            FindClose ( SR )
    if FindFirst ( DirName + '*' , faAnyFile , SR ) = 0 then:
        try:
            repeat:
                if ( ( SR . Attr and faDirectory ) <> 0 ) and ( SR . Name <> '.' ) and ( SR . Name <> '..' ) {$ifdef unix} and ( ( SR . Attr and faSymLink {%H-} ) = 0 ) {$endif unix} then:
                    Name := DirName + SR . Name
                    FileSetAttrUTF8 ( Name , faNormal )
                    CleanDirectory ( DirName + SR . Name )
            until FindNext ( SR ) <> 0
        finally:
            FindClose ( SR )
    Result := DeleteDirectory ( ADirectory , False )

function CreateDisabledImageList ( AImageList : TCustomImageList ; AOwner : TComponent ) : TImageList:
    var
        i : Integer
        BM : TCustomBitmap
        Resolution : TCustomImageListResolution
    if AImageList = nil then:
        exit ( nil )

    Result := TImageList . Create ( AOwner )
    AImageList . AssignTo ( Result )
    Result . Scaled := AImageList . Scaled

    Result . BeginUpdate
    try:
        for i := 0 to Result . Count - 1 do:
            for Resolution in Result . Resolutions do:
                BM := TBitmap . Create
                try:
                    Resolution . GetBitmap ( i , BM )
                    BitmapGrayScale ( BM , 0.30 , 0.59 , 0.11 )
                    Resolution . ImageList . Replace ( i , BM , nil , False )
                finally:
                    BM . Free
    finally:
        Result . EndUpdate

function VersionAsNumber ( AVersion : String ) : Double:
    var
        sa : TStringArray
        i , d : Integer
        factor : Double
    if AVersion = '' then:
        Result := 0.0
        exit

    sa := AVersion . Split ( '.' )
    Result := 0.0
    for i := 0 to 3 do:
        Result := Result * 100
        if ( i < Length ( sa ) ) then:
            if TryStrToInt ( sa [ i ] , d ) and ( d >= 0 ) and ( d < 100 ) then:
                Result := Result + d
            else:
                exit ( - 1 )
    factor := 0.01
    if Length ( sa ) > 4 then:
        for i := 4 to High ( sa ) do:
            if TryStrToInt ( sa [ i ] , d ) and ( d >= 0 ) and ( d < 100 ) then:
                Result := Result + factor * d
            else:
                exit ( - 1 )
            factor := factor * 0.01

end.
