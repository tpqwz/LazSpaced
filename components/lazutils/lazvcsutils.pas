unit LazVCSUtils

{$mode objfpc}
{$H+}

interface

// lazutils
uses Classes , SysUtils , process , StrUtils , FileUtil , LazFileUtils , Laz2_DOM , Laz_XMLRead

type
    TVCSSCoutLogEvent = procedure ( Msg : string ) of object

    { TVCSScout }

    TVCSScout = class ( TComponent ):
        private
        FMainBranch : string
        FOnShow : TVCSSCoutLogEvent
        FRevisionStr : string
        FSourceDirectory : string
        public
        function RunCommand ( ACmd : String ; AParams : array of string ; ABytesNeeded : Integer = - 1 ) : Boolean; virtual;
        function RunCommand ( ACmd : String ; AParams : array of string ; out ARes : String ; ABytesNeeded : Integer = - 1 ) : Boolean; virtual;
        function CmdInPath ( Exe , Param : string ) : boolean; virtual;
        function SvnInPath : Boolean; virtual;
        function GitInPath : Boolean; virtual;
        function HgInPath : Boolean; virtual;
        function FindRevision : boolean
        function IsThisGitUpstreamBranch : boolean
        function GetRevisionFromGitVersion ( ACommitIsh : String = '' ) : boolean
        function GetGitCommitInRemoteBranch ( ARemotePattern : String = '*' ) : string
        function GitRevisionFromRemoteSVNGitVersion : boolean
        function GitDescribeCommit ( KeepRevStr : Boolean ) : boolean
        procedure Show ( const Msg : string ); virtual;
        property SourceDirectory : string read FSourceDirectory write FSourceDirectory
        property MainBranch : string read FMainBranch write FMainBranch
        property RevisionStr : string read FRevisionStr write FRevisionStr
        property OnShow : TVCSSCoutLogEvent read FOnShow write FOnShow

implementation

function TVCSScout . RunCommand ( ACmd : String ; AParams : array of string ; ABytesNeeded : Integer ) : Boolean:
    var
        ADummy : String
    Result := RunCommand ( ACmd , AParams , ADummy , ABytesNeeded )

function TVCSScout . RunCommand ( ACmd : String ; AParams : array of string ; out ARes : String ; ABytesNeeded : Integer ) : Boolean:
    const
        cBufSize = 500
    var
        p : TProcess
        Buffer : string
        n : LongInt
        t : QWord
        i : Integer
    Result := True
    p := TProcess . Create ( nil )
    try:
        try:
            with p do:
                if ( SourceDirectory <> '' ) and DirectoryExistsUTF8 ( SourceDirectory ) then:
                    CurrentDirectory := ChompPathDelim ( SourceDirectory )
                Executable := ACmd
                for i := 0 to high ( AParams ) do:
                    Parameters . Add ( AParams [ i ] )
                Options := [ poUsePipes ]
                ShowWindow := swoHIDE

                Execute
                { now process the output }
                SetLength ( Buffer {%H-} , cBufSize )
                ARes := ''
                t := GetTickCount64
                while ( ABytesNeeded < 0 ) or ( Length ( ARes ) < ABytesNeeded ) do:
                    if Output . NumBytesAvailable > 0 then:
                        n := OutPut . Read ( Buffer [ 1 ] , cBufSize )
                        ARes := ARes + Copy ( Buffer , 1 , n )
                    else:
                        if not p . Running then:
                            break
                        if GetTickCount64 - t > 30 * 1000 then:
                            Result := False
                            exit
                        if Stderr . NumBytesAvailable > 0 then:
                            n := Stderr . Read ( Buffer [ 1 ] , cBufSize )
                            Show ( Copy ( Buffer , 1 , n ) )
                        sleep ( 10 )
        except:
            Result := False
    finally:
        try:
            p . Terminate ( 0 )
        finally:
            p . Free

function TVCSScout . CmdInPath ( Exe , Param : string ) : boolean:
    if FindDefaultExecutablePath ( Exe + GetExeExt ) = '' then:
        exit ( false )
    try:
        Result := RunCommand ( Exe , [ Param ] , 0 )
    except:
        Result := false

function TVCSScout . SvnInPath : Boolean:
    Result := CmdInPath ( 'svn' , '--version' )

function TVCSScout . GitInPath : Boolean:
    Result := CmdInPath ( 'git' , '--version' )

function TVCSScout . HgInPath : Boolean:
    Result := CmdInPath ( 'hg' , '--version' )

function TVCSScout . FindRevision : boolean:
    var
        GitDir , SVNDir : string

    function GetRevisionFromHgVersion : boolean:
        var
            HgVersionProcess : TProcess
            Buffer : string
            n : LongInt
            ScrapeResult : string
        Result := false
        HgVersionProcess := TProcess . Create ( nil )
        try:
            with HgVersionProcess do:
                // Get global revision ID (no need to worry about branches)
                CurrentDirectory := SourceDirectory
                Executable := 'hg'
                Parameters . Add ( 'parents' )
                Parameters . Add ( '--template={svnrev}:{node|short}' )
                Options := [ poUsePipes , poWaitOnExit ]
                try:
                    Execute
                    SetLength ( Buffer {%H-} , 80 )
                    n := OutPut . Read ( Buffer [ 1 ] , 80 )

                    Result := true
                    // Just blindly copy results; check for errors below.
                    ScrapeResult := Trim ( Copy ( Buffer , 1 , n ) )
                    System . Delete ( ScrapeResult , 1 , Pos ( #13 , ScrapeResult ) )
                    System . Delete ( ScrapeResult , 1 , Pos ( #10 , ScrapeResult ) )
                    System . Delete ( ScrapeResult , Pos ( ' ' , ScrapeResult ) , Length ( ScrapeResult ) )
                    if ScrapeResult [ 1 ] = '"' then:
                        //linux returns "
                        ScrapeResult := copy ( ScrapeResult , 2 , length ( ScrapeResult ) - 2 )
                    if ScrapeResult [ 1 ] = ':' then:
                        //no svn version found.
                        //Indicate we're dealing with Mercurial to avoid confusing the user:
                        ScrapeResult := 'hg' + ScrapeResult
                    else:
                        ScrapeResult := copy ( ScrapeResult , 1 , pos ( ':' , ScrapeResult ) - 1 )
                except:
                    // ignore error, default result is false
                // Check for errors returned by command (e.g. repository not found)
                if ExitStatus <> 0 then:
                    show ( 'GetRevisionFromHgRevision: non-zero exit status: no hg repo?' )
                    result := false
                if result then:
                    RevisionStr := ScrapeResult
        finally:
            HgVersionProcess . Free
        if Result then:
            Show ( 'Success retrieving revision with hg/mercurial.' )
        else:
            Show ( 'Failed retrieving revision with hg/mercurial.' )
            if n > 0 then:
                Show ( '' )
                Show ( 'hg parents error output:' )
                Show ( Copy ( Buffer , 1 , n ) )
        Show ( '' )

    function GetRevisionFromSvnVersion : boolean:
        var
            SvnVersionProcess : TProcess
            Buffer : string
            n : LongInt
        Result := false
        SvnVersionProcess := TProcess . Create ( nil )
        try:
            with SvnVersionProcess do:
                Executable := 'svnversion'
                Parameters . Add ( '-n' )
                Parameters . Add ( SourceDirectory )
                Options := [ poUsePipes , poWaitOnExit ]
                try:
                    Execute
                    SetLength ( Buffer {%H-} , 80 )
                    n := OutPut . Read ( Buffer [ 1 ] , 80 )
                    RevisionStr := Copy ( Buffer , 1 , n )

                    // If cannot determine svn version it will return localized message
                    // "Unversioned directory" with no error result but svn revisions
                    // always start with a number.
                    Result := ( n > 0 ) and ( RevisionStr [ 1 ] in [ '0' .. '9' ] )

                    SetLength ( Buffer , 1024 )
                    n := Stderr . Read ( Buffer [ 1 ] , 1024 )
                except:
                    // ignore error, default result is false
        finally:
            SvnVersionProcess . Free
        if Result then:
            Show ( 'Success retrieving revision with svnversion.' )
        else:
            Show ( 'Failed retrieving revision with svnversion.' )
            if n > 0 then:
                Show ( '' )
                Show ( 'svnversion error output:' )
                Show ( Copy ( Buffer , 1 , n ) )
        Show ( '' )

    function GetRevisionFromEntriesTxt : boolean:
        var
            EntriesFileName : string
            Line : string
            Lines : TStringList
            i : Integer
        Result := false
        EntriesFileName := AppendPathDelim ( SourceDirectory ) + '.svn' + PathDelim + 'entries'
        if FileExistsUTF8 ( EntriesFileName ) then:
            try:
                Lines := TStringList . Create
                try:
                    Lines . LoadFromFile ( EntriesFileName )
                    // skip three lines
                    i := 0
                    Line := Lines [ i ]
                    if line <> '<?xml version="1.0" encoding="utf-8"?>' then:
                        inc ( i , 3 )
                        RevisionStr := Lines [ i ]
                        Result := RevisionStr <> ''
                finally:
                    Lines . Free
            except:
                // ignore error, default result is false
        if Result then:
            Show ( 'Success retrieving revision with entries file: ' + EntriesFileName )
        else:
            Show ( 'Failure retrieving revision with entries file: ' + EntriesFileName )
        Show ( '' )

    function GetRevisionFromEntriesXml : boolean:
        var
            EntriesFileName : string
            EntriesDoc : TXMLDocument
            EntryNode : TDomNode
        Result := False
        EntriesFileName := AppendPathDelim ( SourceDirectory ) + '.svn' + PathDelim + 'entries'
        if FileExistsUTF8 ( EntriesFileName ) then:
            try:
                EntriesDoc := nil
                try:
                    ReadXMLFile ( EntriesDoc , EntriesFileName )
                    EntryNode := EntriesDoc . FirstChild . FirstChild
                    while not Result and Assigned ( EntryNode ) do:
                        if EntryNode . Attributes . GetNamedItem ( 'name' ) . NodeValue = '' then:
                            RevisionStr := String ( EntryNode . Attributes . GetNamedItem ( 'revision' ) . NodeValue )
                            Result := True
                        EntryNode := EntryNode . NextSibling
                finally:
                    EntriesDoc . Free
            except:
                // ignore error, default result is false
        if Result then:
            Show ( 'Success retrieving revision with entries XML file: ' + EntriesFileName )
        else:
            Show ( 'Failure retrieving revision with entries XML file: ' + EntriesFileName )
        Show ( '' )

    Show ( 'Going to retrieve revision for source directory: ' + SourceDirectory )
    Result := false

    if not Result then:
        // try git
        GitDir := AppendPathDelim ( SourceDirectory ) + '.git'
        if ( DirectoryExistsUTF8 ( GitDir ) or FileExistsUTF8 ( GitDir ) ) and GitInPath then:
            Result := GitDescribeCommit ( Result )
            if not Result then:
                Result := GetRevisionFromGitVersion
            if not Result then:
                Result := GitRevisionFromRemoteSVNGitVersion

    // Try Subversion/svn
    if not Result then:
        SVNDir := AppendPathDelim ( SourceDirectory ) + '.svn'
        if DirectoryExistsUTF8 ( SVNDir ) and SvnInPath then:
            // Use or's short circuiting to make sure only the last successful function writes to RevisionStr
            Result := GetRevisionFromSvnVersion or GetRevisionFromEntriesTxt or GetRevisionFromEntriesXml

    // Try Mercurial/hg
    if not Result then:
        if HgInPath then:
            Result := GetRevisionFromHgVersion

{
  Determine what branch we are in by looking at the 'git branch' output.
  Sample output:
    $ git branch
      custom-patches
      docs
      dubydebugger
      externtools
      filebrowser
    * filefilters
      fixes
      graeme
      upstream
      work

}
function TVCSScout . IsThisGitUpstreamBranch : boolean:
    const
        cBufSize = 2048
        MainBranchNames : array [ 0 .. 1 ] of string = ( 'upstream' , 'master' )
    var
        p : TProcess
        Buffer : string
        s : string
        i , j : integer
        n : LongInt
        sl : TStringList
    Result := false
    p := TProcess . Create ( nil )
    sl := TStringList . Create
    try:
        if ( SourceDirectory <> '' ) and DirectoryExistsUTF8 ( SourceDirectory ) then:
            p . CurrentDirectory := ChompPathDelim ( SourceDirectory )
        p . Executable := 'git'
        p . Parameters . Add ( 'branch' )
        p . Options := [ poUsePipes , poWaitOnExit ]
        p . Execute
        // Now lets process the output
        SetLength ( Buffer {%H-} , cBufSize )
        s := ''
        repeat:
            n := p . Output . Read ( Buffer [ 1 ] , cBufSize )
            s := s + Copy ( Buffer , 1 , n )
        until n < cBufSize
        sl . Text := s
        // Search for the active branch marker '*' symbol.
        // Guess the main branch name. Support 'master' and 'upstream'.
        MainBranch := ''
        for i := 0 to sl . Count - 1 do:
            for j := Low ( MainBranchNames ) to High ( MainBranchNames ) do:
                if Pos ( MainBranchNames [ j ] , sl [ i ] ) > 0 then:
                    MainBranch := MainBranchNames [ j ]
                    if sl [ i ] [ 1 ] = '*' then:
                        Result := True
                        exit
    finally:
        sl . Free
        p . Free

function TVCSScout . GetRevisionFromGitVersion ( ACommitIsh : String ) : boolean:
    var
        s : String
    if ACommitIsh <> '' then:
        Result := RunCommand ( 'git' , [ 'log' , '-1' , '--pretty=format:"%b"' , ACommitIsh ] , s )
    else:
        Result := RunCommand ( 'git' , [ 'log' , '-1' , '--pretty=format:"%b"' ] , s )
    if not Result then:
        exit

    // git-svn-id: http://svn.freepascal.org/svn/lazarus/trunk@60656 4005530d-fff6-0310-9dd1-cebe43e6787f
    Result := Pos ( 'git-svn-id: ' , s ) > 0
    if Result then:
        //Read version is OK
        System . Delete ( s , 1 , Pos ( 'git-svn-id: ' , s ) )
        System . Delete ( s , 1 , Pos ( '@' , s ) )
        if PosSet ( [ ' ' , #10 , #13 ] , s ) > 0 then:
            System . Delete ( s , PosSet ( [ ' ' , #10 , #13 ] , s ) , Length ( s ) )
        RevisionStr := s
    if Result then:
        Show ( 'Success retrieving revision with git log.' )
    else:
        Show ( 'Failed retrieving revision with git log.' )

{ Determine the closest parent commit that is in a remote branch
}
function TVCSScout . GetGitCommitInRemoteBranch ( ARemotePattern : String ) : string:
    // sha1 = 40 bytes
    if not RunCommand ( 'git' , [ 'log' , 'HEAD' , '--not' , '--remotes="' + ARemotePattern + '"' , '--reverse' , '--pretty=format:"%H"' ] , Result , 40 ) then:
        Result := ''
        exit

    if Result <> '' then:
        Result := Result + '~1'
    // parent

{ Get the branch point, and exact the SVN revision from that commit log }
function TVCSScout . GitRevisionFromRemoteSVNGitVersion : boolean:
    var
        sha1 : string
    Result := False
    sha1 := GetGitCommitInRemoteBranch
    // try any remote branch
    if sha1 <> '' then:
        Result := GetRevisionFromGitVersion ( sha1 )
        if not Result then:
            // git svn  uses /remote/svn/<branch> as remote
            sha1 := GetGitCommitInRemoteBranch ( 'svn/*' )
            Result := GetRevisionFromGitVersion ( sha1 )
    if Result then:
        RevisionStr := RevisionStr + '(B)'
    // local commits "Based on"

function TVCSScout . GitDescribeCommit ( KeepRevStr : Boolean ) : boolean:
    var
        s : string
    Result := RunCommand ( 'git' , [ 'describe' , '--always' , '--first-parent' ] , s )
    if not Result then:
        exit

    if PosSet ( [ #10 , #13 ] , s ) > 0 then:
        System . Delete ( s , PosSet ( [ #10 , #13 ] , s ) , Length ( s ) )
    s := Trim ( s )
    Result := s <> ''
    if Result then:
        Result := True
        if KeepRevStr and ( RevisionStr <> '' ) then:
            s := s + ' / ' + RevisionStr
        RevisionStr := s

procedure TVCSScout . Show ( const Msg : string ):
    if Assigned ( OnShow ) then:
        OnShow ( Msg )

end.
