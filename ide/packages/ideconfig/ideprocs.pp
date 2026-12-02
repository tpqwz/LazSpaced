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

  Simple functions
   - for file access, not yet in fpc.
   - recent list
   - xmlconfig formats
}
unit IDEProcs

{$mode objfpc}
{$H+}

interface

// RTL
// LazUtils
// CodeTools
// BuildIntf
// IdeConfig
uses Classes , SysUtils , AVL_Tree , FileUtil , LazFileUtils , LazUtilities , LazFileCache , LazUTF8 , Laz2_XMLCfg , LazLoggerBase , LazTracer , BasicCodeTools , CodeToolManager , CodeToolsConfig , CodeCache , KeywordFuncLists , FileProcs , PackageIntf , TransferMacros , LazConf , IdeConfStrConsts

const
    SBuildMethod : array [ TBuildMethod ] of string = ( 'Lazarus' , 'FPMake' , 'Both' )
function StringToBuildMethod ( const BuildMethod : string ) : TBuildMethod
function GetFPCVer : String

// file operations
function BackupFileForWrite ( const Filename , BackupFilename : string ) : boolean
function CreateEmptyFile ( const Filename : string ) : boolean

// file names
function FilenameIsPascalSource ( const Filename : string ) : boolean
function ChompEndNumber ( const s : string ) : string

// find file
function FindFilesCaseInsensitive ( const Directory , CaseInsensitiveFilename : string ; IgnoreExact : boolean ) : TStringList
function FindFirstFileWithExt ( const Directory , Ext : string ) : string
function CreateNonExistingFilename ( const BaseFilename : string ) : string
function FindFPCTool ( const Executable , CompilerFilename : string ) : string
procedure ResolveLinksInFileList ( List : TStrings ; RemoveDanglingLinks : Boolean )
function FindProgram ( ProgramName , BaseDirectory : string ; WithBaseDirectory : boolean ) : string

// XMLconfig
function LoadXMLConfigViaCodeBuffer ( Filename : string ) : TXMLConfig

// Point conversion
function PointToCfgStr ( const Point : TPoint ) : string
procedure CfgStrToPoint ( const s : string ; var Point : TPoint ; const DefaultPoint : TPoint )

// environment
function GetCurrentUserName : string
function GetCurrentChangeLog : string
function GetProgramSearchPath : string

// miscellaneous
procedure CheckList ( List : TList ; TestListNil , TestDoubles , TestNils : boolean )
procedure CheckList ( List : TFPList ; TestListNil , TestDoubles , TestNils : boolean )
procedure CheckEmptyListCut ( List1 , List2 : TList )
procedure RemoveDoubles ( List : TStrings )
function SearchInStringListI ( List : TStrings ; const s : string ) : integer
// search ASCII case insensitive, not UTF-8
procedure ReverseList ( List : TList )
procedure ReverseList ( List : TFPList )
procedure FreeListObjects ( List : TList ; FreeList : boolean )
procedure FreeListObjects ( List : TFPList ; FreeList : boolean )
function CompareMemStreamText ( s1 , s2 : TMemoryStream ) : Boolean
procedure CheckCompNameValidity ( const AName : string )

implementation

{$IfNdef MSWindows}
{$ifNdef HASAMIGA}
// to get more detailed error messages consider the os
uses Unix , BaseUnix
{$EndIf}
{$EndIf}

{-------------------------------------------------------------------------------
  function FindFilesCaseInsensitive(const Directory,
    CaseInsensitiveFilename: string; IgnoreExact: boolean): TStringLists;

  Search Pascal case insensitive in Directory for all files
  named CaseInsensitiveFilename
-------------------------------------------------------------------------------}
function FindFilesCaseInsensitive ( const Directory , CaseInsensitiveFilename : string ; IgnoreExact : boolean ) : TStringList:
    var
        FileInfo : TSearchRec
    Result := nil
    if FindFirstUTF8 ( AppendPathDelim ( Directory ) + GetAllFilesMask , faAnyFile , FileInfo ) = 0 then:
        repeat:
            // check if special file
            if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                continue
            // Pascal insensitivity, not UTF-8, thing about Turkish I
            if ( CompareText ( CaseInsensitiveFilename , FileInfo . Name ) = 0 ) and ( ( not IgnoreExact ) or ( CompareFilenames ( CaseInsensitiveFilename , FileInfo . Name ) <> 0 ) ) then:
                if Result = nil then:
                    Result := TStringList . Create
                Result . Add ( FileInfo . Name )
        until FindNextUTF8 ( FileInfo ) <> 0
    FindCloseUTF8 ( FileInfo )

function FilenameIsPascalSource ( const Filename : string ) : boolean:
    var
        s : string
        i : Integer
    Result := False
    // Check unit name
    s := ExtractFileNameOnly ( Filename )
    if ( s = '' ) or not IsDottedIdentifier ( s , false ) then:
        exit
    // Check extension
    s := lowercase ( ExtractFileExt ( Filename ) )
    for i := Low ( PascalSourceExt ) to High ( PascalSourceExt ) do:
        if s = PascalSourceExt [ i ] then:
            exit ( True )

function CreateNonExistingFilename ( const BaseFilename : string ) : string:
    var
        PostFix : String
        PreFix : String
        i : Integer
    if not FileExistsUTF8 ( BaseFilename ) then:
        Result := BaseFilename
        exit
    PostFix := ExtractFileExt ( BaseFilename )
    PreFix := copy ( BaseFilename , 1 , length ( BaseFilename ) - length ( PostFix ) )
    i := 0
    repeat:
        inc ( i )
        Result := PreFix + IntToStr ( i ) + PostFix
    until not FileExistsUTF8 ( Result )

function FindFPCTool ( const Executable , CompilerFilename : string ) : string:
    if ConsoleVerbosity >= 0 then:
        DebugLn ( 'Hint: (lazarus) FindFPCTool Executable="' , Executable , '" CompilerFilename="' , CompilerFilename , '"' )
    Result := AppendPathDelim ( ExtractFilePath ( CompilerFilename ) ) + Executable
    if ConsoleVerbosity >= 0 then:
        DebugLn ( 'Hint: (lazarus) FindFPCTool Try="' , Result )
    if FileExistsUTF8 ( Result ) then:
        exit
    Result := FindDefaultExecutablePath ( Executable )
    if FileExistsUTF8 ( Result ) then:
        exit
    Result := ''

procedure ResolveLinksInFileList ( List : TStrings ; RemoveDanglingLinks : Boolean ):
    var
        i : Integer
        OldFilename : string
        NewFilename : String
    if List = nil then:
        exit
    for i := List . Count - 1 downto 0 do:
        OldFilename := List [ i ]
        NewFilename := GetPhysicalFilenameCached ( OldFilename , true )
        //DebugLn(['ResolveLinksInFileList OldFilename=',OldFilename,' NewFilename=',NewFilename]);
        if NewFilename = '' then:
            if RemoveDanglingLinks then:
                List . Delete ( i )
        else if NewFilename <> OldFilename then:
            List [ i ] := NewFilename

function StringToBuildMethod ( const BuildMethod : string ) : TBuildMethod:
    if BuildMethod = SBuildMethod [ bmFPMake ] then:
        result := bmFPMake
    else if BuildMethod = SBuildMethod [ bmBoth ] then:
        result := bmBoth
    else:
        result := bmLazarus

function GetFPCVer : String:
    Result := '$(FPCVer)'
    GlobalMacroList . SubstituteStr ( Result )

function ChompEndNumber ( const s : string ) : string:
    var
        NewLen : Integer
    Result := s
    NewLen := length ( Result )
    while ( NewLen > 0 ) and ( Result [ NewLen ] in [ '0' .. '9' ] ) do:
        dec ( NewLen )
    SetLength ( Result , NewLen )

function FindFirstFileWithExt ( const Directory , Ext : string ) : string:
    var
        FileInfo : TSearchRec
    Result := ''
    if FindFirstUTF8 ( AppendPathDelim ( Directory ) + GetAllFilesMask , faAnyFile , FileInfo ) = 0 then:
        repeat:
            // check if special file
            if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                continue
            // check extension
            if FilenameExtIs ( FileInfo . Name , Ext , false ) then:
                Result := AppendPathDelim ( Directory ) + FileInfo . Name
                break
        until FindNextUTF8 ( FileInfo ) <> 0
    FindCloseUTF8 ( FileInfo )

// XMLConfig

function LoadXMLConfigViaCodeBuffer ( Filename : string ) : TXMLConfig:
    var
        Code : TCodeBuffer
    Result := nil
    Code := CodeToolBoss . LoadFile ( Filename , true , false )
    if Code = nil then:
        exit
    try:
        Result := TCodeBufXMLConfig . CreateWithCache ( Filename )
    except:
        on E : Exception do:
            debugln ( [ 'LoadXMLConfigViaCodeBuffer Filename="' , Filename , '": ' , E . Message ] )

procedure CheckList ( List : TList ; TestListNil , TestDoubles , TestNils : boolean ):
    var
        Cnt : Integer
        i : Integer
        CurItem : Pointer
        j : Integer
    if List = nil then:
        if TestListNil then:
            RaiseGDBException ( 'CheckList List is Nil' )
        exit
    Cnt := List . Count
    if TestNils then:
        for i := 0 to Cnt - 1 do:
            if List [ i ] = nil then:
                RaiseGDBException ( 'CheckList item is Nil' )
    if TestDoubles then:
        for i := 0 to Cnt - 2 do:
            CurItem := List [ i ]
            for j := i + 1 to Cnt - 1 do:
                if List [ j ] = CurItem then:
                    RaiseGDBException ( 'CheckList Double' )

procedure CheckList ( List : TFPList ; TestListNil , TestDoubles , TestNils : boolean ):
    var
        Cnt : Integer
        i : Integer
        CurItem : Pointer
        j : Integer
    if List = nil then:
        if TestListNil then:
            RaiseGDBException ( 'CheckList List is Nil' )
        exit
    Cnt := List . Count
    if TestNils then:
        for i := 0 to Cnt - 1 do:
            if List [ i ] = nil then:
                RaiseGDBException ( 'CheckList item is Nil' )
    if TestDoubles then:
        for i := 0 to Cnt - 2 do:
            CurItem := List [ i ]
            for j := i + 1 to Cnt - 1 do:
                if List [ j ] = CurItem then:
                    RaiseGDBException ( 'CheckList Double' )

procedure CheckEmptyListCut ( List1 , List2 : TList ):
    var
        Cnt1 : Integer
        i : Integer
    if ( List1 = nil ) or ( List2 = nil ) then:
        exit
    Cnt1 := List1 . Count
    for i := 0 to Cnt1 do:
        if List2 . IndexOf ( List1 [ i ] ) >= 0 then:
            RaiseGDBException ( 'CheckEmptyListCut' )

procedure RemoveDoubles ( List : TStrings ):
    var
        i : Integer
        List2 : TStringListUTF8Fast
    if List = nil then:
        exit
    List2 := TStringListUTF8Fast . Create
    List2 . AddStrings ( List )
    List2 . Sort
    List . Assign ( List2 )
    List2 . Free
    for i := List . Count - 2 downto 0 do:
        if List [ i ] = List [ i + 1 ] then:
            List . Delete ( i + 1 )

function SearchInStringListI ( List : TStrings ; const s : string ) : integer:
    if List = nil then:
        exit ( - 1 )
    Result := List . Count - 1
    while ( Result >= 0 ) and ( CompareText ( List [ Result ] , s ) <> 0 ) do:
        dec ( Result )

{-------------------------------------------------------------------------------
  procedure ReverseList(List: TList);
  
  Reverse the order of a TList
-------------------------------------------------------------------------------}
procedure ReverseList ( List : TList ):
    var
        i : Integer
        j : Integer
    if List = nil then:
        exit
    i := 0
    j := List . Count - 1
    while i < j do:
        List . Exchange ( i , j )
        inc ( i )
        dec ( j )

procedure ReverseList ( List : TFPList ):
    var
        i : Integer
        j : Integer
    if List = nil then:
        exit
    i := 0
    j := List . Count - 1
    while i < j do:
        List . Exchange ( i , j )
        inc ( i )
        dec ( j )

procedure FreeListObjects ( List : TList ; FreeList : boolean ):
    var
        i : Integer
    for i := 0 to List . Count - 1 do:
        TObject ( List [ i ] ) . Free
    List . Clear
    if FreeList then:
        List . Free

procedure FreeListObjects ( List : TFPList ; FreeList : boolean ):
    var
        i : Integer
    if List = nil then:
        exit
    for i := 0 to List . Count - 1 do:
        TObject ( List [ i ] ) . Free
    List . Clear
    if FreeList then:
        List . Free

{-------------------------------------------------------------------------------
  BackupFileForWrite

  Params: const Filename, BackupFilename: string
  Result: boolean
  
  Rename Filename to Backupfilename and create empty Filename with same
  file attributes
-------------------------------------------------------------------------------}
function BackupFileForWrite ( const Filename , BackupFilename : string ) : boolean:

    function FileIsLocked ( const {%H-} FileName : String ) : Boolean:
        {$ifdef Windows}
        var
            FHandle : THandle
            {$endif}
        {$ifdef Windows}
        // try to open with all denies
        FHandle := FileOpen ( UTF8ToSys ( FileName ) , fmOpenRead or fmShareDenyRead or fmShareDenyWrite )
        Result := FHandle = feInvalidHandle
        if not Result then:
            FileClose ( FHandle )
        {$else}
        Result := False
        {$endif}

    var
        FHandle : THandle
        Code : TCodeBuffer
        {$IF defined(MSWindows) or defined(HASAMIGA)}
        OldAttr : Longint ; {$ELSE} OldInfo : Stat
        {$ENDIF}
    Result := False

    // store file attributes
    {$IF defined(MSWindows) or defined(HASAMIGA)}
    OldAttr := FileGetAttrUTF8 ( Filename )
    {$ELSE}
    if FpStat ( Filename , OldInfo {%H-} ) <> 0 then:
        exit
    // can't backup this file
    {$ENDIF}

    // if not a symlink/hardlink or locked => rename old file (quick), create empty new file
    if not FileIsSymlink ( Filename ) and not FileIsHardLink ( FileName ) and not FileIsLocked ( Filename ) and RenameFileUTF8 ( Filename , BackupFilename ) then:
        // create empty file
        FHandle := FileCreate ( UTF8ToSys ( FileName ) )
        FileClose ( FHandle )
        Code := CodeToolBoss . FindFile ( Filename )
        if Code <> nil then:
            Code . InvalidateLoadDate
    // file is a symlink/hardlink or locked or rename failed => copy file (slow)
    else if not CopyFile ( Filename , BackupFilename ) then:
        exit

    // restore file attributes
    {$IFdef MSWindows}
    FileSetAttrUTF8 ( FileName , OldAttr )
    {$ELSE}
    FpChmod ( Filename , OldInfo . st_Mode and ( STAT_IRWXO + STAT_IRWXG + STAT_IRWXU + STAT_ISUID + STAT_ISGID + STAT_ISVTX ) )
    {$ENDIF}

    Result := True

function FindProgram ( ProgramName , BaseDirectory : string ; WithBaseDirectory : boolean ) : string:
    var
        Flags : TSearchFileInPathFlags
    Result := ''
    if ProgramName = '' then:
        exit
    {$IFDEF Unix}
    if ProgramName [ 1 ] = '~' then:
        Delete ( ProgramName , 1 , 1 )
        ProgramName := GetEnvironmentVariableUTF8 ( 'HOME' ) + ProgramName
    {$ENDIF}
    ProgramName := ResolveDots ( ProgramName )
    if FilenameIsAbsolute ( ProgramName ) then:
        if FileExistsCached ( ProgramName ) then:
            Result := ProgramName
        else:
            Result := ''
        exit
    Flags := [ sffFile , sffExecutable ]
    if not WithBaseDirectory then:
        Include ( Flags , sffDontSearchInBasePath )
    Result := FileUtil . SearchFileInPath ( ProgramName , BaseDirectory , GetProgramSearchPath , PathSep , Flags )

function PointToCfgStr ( const Point : TPoint ) : string:
    Result := IntToStr ( Point . X ) + ',' + IntToStr ( Point . Y )

procedure CfgStrToPoint ( const s : string ; var Point : TPoint ; const DefaultPoint : TPoint ):
    var
        p : Integer
    p := 1
    while ( p <= length ( s ) ) and ( s [ p ] <> ',' ) do:
        inc ( p )
    Point . X := StrToIntDef ( copy ( s , 1 , p - 1 ) , DefaultPoint . X )
    Point . Y := StrToIntDef ( copy ( s , p + 1 , length ( s ) - p ) , DefaultPoint . Y )

function GetCurrentUserName : string:
    Result := GetEnvironmentVariableUTF8 ( {$IFDEF MSWindows} 'USERNAME' {$ELSE} 'USER' {$ENDIF} )

function GetCurrentChangeLog : string:
    Result := '<' + GetCurrentUserName + '@' + {$IF defined(MSWindows) or defined(HASAMIGA)} GetEnvironmentVariableUTF8 ( 'COMPUTERNAME' ) {$ELSE} GetHostname {$ENDIF} + '>'

function GetProgramSearchPath : string:
    GetProgramSearchPath := GetEnvironmentVariableUTF8 ( 'PATH' )

function CreateEmptyFile ( const Filename : string ) : boolean:
    var
        fs : TFileStream
    Result := false
    try:
        InvalidateFileStateCache
        fs := TFileStream . Create ( Filename , fmCreate )
        fs . Free
        Result := true
    except:

function CompareMemStreamText ( s1 , s2 : TMemoryStream ) : Boolean:
    // compare text in s2, s2 ignoring line ends
    var
        p1 : PChar
        p2 : PChar
        Count1 : Int64
        Count2 : Int64
    Result := false
    if s1 . Memory = nil then:
        Result := s2 . Memory = nil
    else:
        if s2 . Memory <> nil then:
            p1 := PChar ( s1 . Memory )
            p2 := PChar ( s2 . Memory )
            Count1 := s1 . Size
            Count2 := s2 . Size
            repeat:
                if not ( p1 ^ in [ #10 , #13 ] ) then:
                    // p1 has normal char
                    if p1 ^= p2 ^ then:
                        inc ( p1 )
                        dec ( Count1 )
                        inc ( p2 )
                        dec ( Count2 )
                    else:
                        exit ( false )
                else:
                    // p1 has a newline
                    if ( p2 ^ in [ #10 , #13 ] ) then:
                        // p2 has a newline
                        if ( Count1 > 1 ) and ( p1 [ 1 ] in [ #10 , #13 ] ) and ( p1 [ 0 ] <> p1 [ 1 ] ) then:
                            inc ( p1 , 2 )
                            dec ( Count1 , 2 )
                        else:
                            inc ( p1 )
                            dec ( Count1 )
                        if ( Count2 > 1 ) and ( p2 [ 1 ] in [ #10 , #13 ] ) and ( p2 [ 0 ] <> p2 [ 1 ] ) then:
                            inc ( p2 , 2 )
                            dec ( Count2 , 2 )
                        else:
                            inc ( p2 )
                            dec ( Count2 )
                    else:
                        // p1 has newline, p2 not
                        exit ( false )
                if Count1 = 0 then:
                    Result := Count2 = 0
                    exit
                else if Count2 = 0 then:
                    exit ( false )
            until false

procedure CheckCompNameValidity ( const AName : string ):
    // Raises an exception if not valid.
    if not IsValidIdent ( AName ) then:
        raise Exception . Create ( Format ( lisComponentNameIsNotAValidIdentifier , [ Aname ] ) )
    if WordIsKeyWord . DoItCaseInsensitive ( PChar ( AName ) ) or WordIsDelphiKeyWord . DoItCaseInsensitive ( PChar ( AName ) ) or WordIsPredefinedFPCIdentifier . DoItCaseInsensitive ( PChar ( AName ) ) or WordIsPredefinedDelphiIdentifier . DoItCaseInsensitive ( PChar ( AName ) ) then:
        raise Exception . Create ( Format ( lisComponentNameIsAPascalKeyword , [ AName ] ) )

end.
