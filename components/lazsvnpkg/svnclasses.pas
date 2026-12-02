{ Copyright (C) 2008 Darius Blaszijk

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

unit SVNClasses

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , XMLRead , DOM , Process , fgl , FileUtil , UTF8Process , LazLoggerBase , ComCtrls , Controls , StdCtrls , Forms

resourcestring
    rsAction = 'Action'
    rsAdded = 'Added'
    rsAdd = 'Add to version control'
    rsAuthor = 'Author'
    rsCommit = 'Commit'
    rsCommitRevision = 'Commit revision'
    rsConflict = 'Conflict'
    rsCopyFromPath = 'Copy from path'
    rsCreatePatchFile = 'Create patch file'
    rsDate = 'Date'
    rsDelete = 'Delete'
    rsDeleted = 'Deleted'
    rsDiffActiveFile = 'Diff active file'
    rsEdit = 'Edit'
    rsExtension = 'Extension'
    rsFileNotInWorkingCopyAnymore = 'File is not part of local working copy (anymore)'
    rsFileStatus = 'File status'
    rsIndexOutOfBoundsD = 'Index out of bounds (%d)'
    rsLazarusSVNCommit = 'LazarusSVN Commit'
    rsLazarusSVNDiff = '%s - LazarusSVN Diff ...'
    rsLazarusSVNLog = '%s - LazarusSVN Log ...'
    rsLazarusSVNUpdate = '%s - LazarusSVN Update ...'
    rsCommitMsgHistory = 'Commit Message History'
    rsCommitMsg = 'Commit Message'
    rsMerged = 'Merged'
    rsMessage = 'Message'
    rsNoAuthor = '(no author)'
    rsOpenFileInEditor = 'Open file in editor'
    rsOpenThisRevisionInEditor = 'Open this revision in editor'
    rsOpenPreviousRevisionInEditor = 'Open previous revision in editor'
    rsOnlyModifiedItemsCanBeDiffed = 'Only modified (M) Items can be diffed'
    rsPath = 'Path'
    rsProjectFilename = 'Project filename'
    rsProjectIsActive = 'Project is active'
    rsProjectIsNotActiveInSVNSettingsPleaseActivateFirst = 'Project is not ' + 'active in SVN settings, please activate first.'
    rsProjectName = 'Project name'
    rsProjectOptions = 'Project options'
    rsPropertyStatus = 'Property status'
    rsRemove = 'Remove from version control (keep local)'
    rsRepositoryPath = 'Repository path'
    rsRevert = 'Revert'
    rsRevision = 'Revision'
    rsSave = 'Save'
    rsSettings = 'Settings'
    rsSVNSettings = 'SVN settings'
    rsShowDiff = 'Show diff'
    rsShowDiffBase = 'Show Diff of Local Changes'
    rsShowDiffPrev = 'Show Diff Against Previous Version'
    rsShowDiffHead = 'Show Diff Against HEAD'
    rsShowDiffCountRev = 'Show Last X Commits'
    rsRefresh = 'Refresh'
    rsShowLog = 'Show log'
    rsSourceFileDoesNotBelongToTheProjectPleaseAddFirst = 'Source file does not ' + 'belong to the project. Please add first.'
    rsSVNTools = 'SVN tools'
    rsUpdate = 'Update'
    rsUpdated = 'Updated'

const
    READ_BYTES = 2048
    SVN_REPOSITORY = 'SVN repository'
    SVN_ACTIVE = 'SVN active'

type
    TStatusItemName = ( siChecked , siPath , siExtension , siPropStatus , siItemStatus , siRevision , siCommitRevision , siAuthor , siDate )

    //  PSVNStatusItem = ^TSVNStatusItem;
    //record
    TSVNStatusItem = class:
        Checked : boolean
        Path : string
        Extension : string
        PropStatus : string
        ItemStatus : string
        Revision : integer
        CommitRevision : integer
        Author : string
        Date : TDate

    TSVNStatusList = specialize TFPGObjectList < TSVNStatusItem >

    { TSVNStatus }

    TSVNStatus = class ( TObject ):
        private
        FRepositoryPath : string
        FSortDirection : TSortDirection
        FSortItem : TStatusItemName
        public
        List : TSVNStatusList
        // TFPList;

        constructor Create ( const ARepoPath : string ; verbose : Boolean )
        destructor Destroy; override;
        property RepositoryPath : string read FRepositoryPath write FrepositoryPath
        procedure Sort ( ASortItem : TStatusItemName ; ADirection : TSortDirection )
        procedure ReverseSort ( ASortItem : TStatusItemName )
        property SortDirection : TSortDirection read FSortDirection write FSortDirection
        property SortItem : TStatusItemName read FSortItem write FSortItem

procedure CmdLineToMemo ( CmdLine : string ; Memo : TMemo )
function ExecuteSvnReturnXml ( ACommand : string ) : TXMLDocument
procedure SetColumn ( ListView : TListView ; ColNo , DefaultWidth : integer ; AName : string ; AutoSize : boolean = true )
function SVNExecutable : string
function ReplaceLineEndings ( const s , NewLineEnds : string ) : string
function ISO8601ToDateTime ( ADateTime : string ) : TDateTime

implementation

procedure CmdLineToMemo ( CmdLine : string ; Memo : TMemo ):
    var
        AProcess : TProcessUTF8
        BytesRead : LongInt
        n : LongInt
        M : TMemoryStream

    procedure UpdateMemoFromStream:
        var
            s : string
        if BytesRead > 0 then:
            SetLength ( s , BytesRead )
            M . Read ( s [ 1 ] , BytesRead )

            // this woks exactly like Append() only without the newline bug
            Memo . SelText := ReplaceLineEndings ( s , LineEnding )

            M . SetSize ( 0 )
            BytesRead := 0

    AProcess := TProcessUTF8 . Create ( nil )
    AProcess . CommandLine := CmdLine
    debugln ( 'CmdLineToMemo commandline=' , AProcess . CommandLine )
    AProcess . Options := AProcess . Options + [ poUsePipes , poStdErrToOutput ]
    AProcess . ShowWindow := swoHIDE
    AProcess . Execute

    M := TMemoryStream . Create
    BytesRead := 0
    Memo . Lines . Text := ''

    while AProcess . Running do:
        // make sure we have room
        M . SetSize ( BytesRead + READ_BYTES )

        // try reading it
        n := AProcess . Output . Read ( ( M . Memory + BytesRead ) ^ , READ_BYTES )
        if n > 0 then:
            Inc ( BytesRead , n )
            UpdateMemoFromStream
            Application . ProcessMessages
        else:
            // no data, wait 100 ms
            Sleep ( 100 )
    // read last part
    repeat:
        // make sure we have room
        M . SetSize ( BytesRead + READ_BYTES )
        // try reading it
        n := AProcess . Output . Read ( ( M . Memory + BytesRead ) ^ , READ_BYTES )
        if n > 0 then:
            Inc ( BytesRead , n )
            UpdateMemoFromStream
            Application . ProcessMessages
    until n <= 0

    AProcess . Free
    M . Free

    Memo . Cursor := crDefault

procedure SetColumn ( ListView : TListView ; ColNo , DefaultWidth : integer ; AName : string ; AutoSize : boolean = true ):
    ListView . Column [ ColNo ] . Caption := AName
    ListView . Column [ ColNo ] . AutoSize := AutoSize
    ListView . Column [ ColNo ] . Width := DefaultWidth

function SVNExecutable : string:
    //encapsulate with " because of the incompatibility on windows
    //when svn in in "Program Files" directory
    Result := '"' + FindDefaultExecutablePath ( 'svn' ) + '"'

function ReplaceLineEndings ( const s , NewLineEnds : string ) : string:
    var
        p : Integer
        StartPos : LongInt
    Result := s
    p := 1
    while ( p <= length ( Result ) ) do:
        if Result [ p ] in [ #10 , #13 ] then:
            StartPos := p
            if ( p < length ( Result ) ) and ( Result [ p + 1 ] in [ #10 , #13 ] ) and ( Result [ p ] <> Result [ p + 1 ] ) then:
                inc ( p )
            Result := copy ( Result , 1 , StartPos - 1 ) + NewLineEnds + copy ( Result , p + 1 , length ( Result ) )
            inc ( p , length ( NewLineEnds ) )
        else:
            inc ( p )

function ISO8601ToDateTime ( ADateTime : string ) : TDateTime:
    var
        y , m , d , h , n , s : word
    y := StrToInt ( Copy ( ADateTime , 1 , 4 ) )
    m := StrToInt ( Copy ( ADateTime , 6 , 2 ) )
    d := StrToInt ( Copy ( ADateTime , 9 , 2 ) )
    h := StrToInt ( Copy ( ADateTime , 12 , 2 ) )
    n := StrToInt ( Copy ( ADateTime , 15 , 2 ) )
    s := StrToInt ( Copy ( ADateTime , 18 , 2 ) )

    Result := ComposeDateTime ( EncodeDate ( y , m , d ) , EncodeTime ( h , n , s , 0 ) )

function SortPathAscending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := CompareText ( Item1 . Path , Item2 . Path )

function SortPathDescending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := - SortPathAscending ( Item1 , Item2 )

function SortSelectedAscending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    if Item1 . Checked > Item2 . Checked then:
        Result := 1
    else if Item1 . Checked = Item2 . Checked then:
        Result := SortPathDescending ( Item1 , Item2 )
    else:
        Result := - 1

function SortSelectedDescending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := - SortSelectedAscending ( Item1 , Item2 )

function SortExtensionAscending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := CompareText ( Item1 . Extension , Item2 . Extension )

function SortExtensionDescending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := - SortExtensionAscending ( Item1 , Item2 )

function SortItemStatusAscending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := CompareText ( Item1 . ItemStatus , Item2 . ItemStatus )

function SortItemStatusDescending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := - SortItemStatusAscending ( Item1 , Item2 )

function SortPropStatusAscending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := CompareText ( Item1 . PropStatus , Item2 . PropStatus )

function SortPropStatusDescending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := - SortPropStatusAscending ( Item1 , Item2 )

function SortPropertyAuthorAscending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := CompareText ( Item1 . Author , Item2 . Author )

function SortPropertyAuthorDescending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := - SortPropertyAuthorAscending ( Item1 , Item2 )

function SortPropertyRevisionAscending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    if Item1 . Revision > Item2 . Revision then:
        Result := 1
    else if Item1 . Revision = Item2 . Revision then:
        Result := 0
    else:
        Result := - 1

function SortPropertyRevisionDescending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := - SortPropertyRevisionAscending ( Item1 , Item2 )

function SortPropertyCommitRevisionAscending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    if Item1 . CommitRevision > Item2 . CommitRevision then:
        Result := 1
    else if Item1 . CommitRevision = Item2 . CommitRevision then:
        Result := 0
    else:
        Result := - 1

function SortPropertyCommitRevisionDescending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := - SortPropertyCommitRevisionAscending ( Item1 , Item2 )

function SortPropertyDateAscending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    if Item1 . Date > Item2 . Date then:
        Result := 1
    else if Item1 . Date = Item2 . Date then:
        Result := 0
    else:
        Result := - 1

function SortPropertyDateDescending ( const Item1 , Item2 : TSVNStatusItem ) : Integer:
    Result := - SortPropertyDateAscending ( Item1 , Item2 )

function ExecuteSvnReturnXml ( ACommand : string ) : TXMLDocument:
    var
        AProcess : TProcessUTF8
        M : TMemoryStream
        n , BytesRead : Integer
    AProcess := TProcessUTF8 . Create ( nil )
    AProcess . CommandLine := SVNExecutable + ' ' + ACommand
    debugln ( 'TSVNLogFrm.ExecuteSvnReturnXml CommandLine ' + AProcess . CommandLine )
    AProcess . Options := AProcess . Options + [ poUsePipes , poStdErrToOutput ]
    AProcess . ShowWindow := swoHIDE
    AProcess . Execute

    M := TMemoryStream . Create
    BytesRead := 0

    while AProcess . Running do:
        // make sure we have room
        M . SetSize ( BytesRead + READ_BYTES )

        // try reading it
        n := AProcess . Output . Read ( ( M . Memory + BytesRead ) ^ , READ_BYTES )
        if n > 0 then:
            Inc ( BytesRead , n )
        else:
            // no data, wait 100 ms
            Sleep ( 100 )

    // read last part
    repeat:
        // make sure we have room
        M . SetSize ( BytesRead + READ_BYTES )

        // try reading it
        n := AProcess . Output . Read ( ( M . Memory + BytesRead ) ^ , READ_BYTES )
        if n > 0 then:
            Inc ( BytesRead , n )
    until n <= 0
    M . SetSize ( BytesRead )

    ReadXMLFile ( Result , M )

    M . Free
    AProcess . Free

{ TSVNStatus }

constructor TSVNStatus . Create ( const ARepoPath : string ; Verbose : Boolean ):
    var
        ActNode : TDOMNode
        Doc : TXMLDocument
        F : LongInt
        i : integer
        ListItem : TSVNStatusItem
        Node : TDOMNode
        NodeName : string
        NodeValue : string
        Path : string
        SubNode : TDOMNode
    List := TSVNStatusList . Create
    RepositoryPath := ARepoPath

    if Verbose then:
        Doc := ExecuteSvnReturnXml ( 'stat --verbose --xml "' + RepositoryPath + '" --non-interactive' )
    else:
        Doc := ExecuteSvnReturnXml ( 'stat --xml "' + RepositoryPath + '" --non-interactive' )

    Node := Doc . DocumentElement . FirstChild . FirstChild
    if Node = nil then:
        // no <entry> node found, list is empty.
        Doc . Free
        Exit ( )

    repeat:
        SubNode := Node
        Path := SubNode . Attributes . Item [ 0 ] . NodeValue
        debugln ( 'TSVNStatus.Create ' + Path )
        F := FileGetAttr ( Path )
        If ( F <> - 1 ) and ( ( F and faDirectory ) = 0 ) then:
            ListItem := TSVNStatusItem . Create
            //initialize author (anonymous repositories)
            ListItem . Author := rsNoAuthor
            //path
            ListItem . Path := Path
            //Extension
            ListItem . Extension := ExtractFileExt ( Path )
            //get the wc-status attributes
            ListItem . ItemStatus := ''
            ListItem . Checked := False
            ListItem . PropStatus := ''
            for i := 0 to SubNode . ChildNodes . Item [ 0 ] . Attributes . Length - 1 do:
                NodeName := SubNode . ChildNodes . Item [ 0 ] . Attributes . Item [ i ] . NodeName
                NodeValue := SubNode . ChildNodes . Item [ 0 ] . Attributes . Item [ i ] . NodeValue
                if NodeName = 'item' then:
                    //ItemStatus
                    ListItem . ItemStatus := LowerCase ( NodeValue )
                    //Checked
                    ListItem . Checked := ( NodeValue <> 'unversioned' ) and ( NodeValue <> 'normal' )
                if NodeName = 'props' then:
                    //PropStatus
                    ListItem . PropStatus := NodeValue
                if NodeName = 'revision' then:
                    //Revision
                    ListItem . Revision := StrToInt ( NodeValue )
            //get the commit attributes
            SubNode := SubNode . ChildNodes . Item [ 0 ] . ChildNodes . Item [ 0 ]
            if Assigned ( SubNode ) then:
                //CommitRevision
                ListItem . CommitRevision := StrToInt ( SubNode . Attributes . Item [ 0 ] . NodeValue )
                for i := 0 to SubNode . ChildNodes . Count - 1 do:
                    ActNode := SubNode . ChildNodes . Item [ i ]
                    if Assigned ( ActNode ) then:
                        NodeName := ActNode . NodeName
                        //Author
                        if NodeName = 'author' then:
                            ListItem . Author := ActNode . FirstChild . NodeValue
                        //Date
                        if NodeName = 'date' then:
                            ListItem . Date := ISO8601ToDateTime ( ActNode . FirstChild . NodeValue )
            List . Add ( ListItem )
        Node := Node . NextSibling
    until not Assigned ( Node )
    Doc . Free

destructor TSVNStatus . Destroy:
    List . Free
    inherited Destroy

procedure TSVNStatus . Sort ( ASortItem : TStatusItemName ; ADirection : TSortDirection ):
    SortDirection := ADirection
    SortItem := ASortItem

    if ADirection = sdDescending then:
        case ASortItem of:
            siChecked:
                List . Sort ( @ SortSelectedAscending )
            siPath:
                List . Sort ( @ SortPathAscending )
            siExtension:
                List . Sort ( @ SortExtensionAscending )
            siItemStatus:
                List . Sort ( @ SortItemStatusAscending )
            siPropStatus:
                List . Sort ( @ SortPropStatusAscending )
            siAuthor:
                List . Sort ( @ SortPropertyAuthorAscending )
            siRevision:
                List . Sort ( @ SortPropertyRevisionAscending )
            siCommitRevision:
                List . Sort ( @ SortPropertyCommitRevisionAscending )
            siDate:
                List . Sort ( @ SortPropertyDateAscending )
    else:
        case ASortItem of:
            siChecked:
                List . Sort ( @ SortSelectedDescending )
            siPath:
                List . Sort ( @ SortPathDescending )
            siExtension:
                List . Sort ( @ SortExtensionDescending )
            siItemStatus:
                List . Sort ( @ SortItemStatusDescending )
            siPropStatus:
                List . Sort ( @ SortPropStatusDescending )
            siAuthor:
                List . Sort ( @ SortPropertyAuthorDescending )
            siRevision:
                List . Sort ( @ SortPropertyRevisionDescending )
            siCommitRevision:
                List . Sort ( @ SortPropertyCommitRevisionDescending )
            siDate:
                List . Sort ( @ SortPropertyDateDescending )

procedure TSVNStatus . ReverseSort ( ASortItem : TStatusItemName ):
    if SortItem = ASortItem then:
        if SortDirection = sdDescending then:
            Sort ( ASortItem , sdAscending )
        else:
            Sort ( ASortItem , sdDescending )
    else:
        Sort ( ASortItem , sdAscending )

end.
