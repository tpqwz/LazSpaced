{
 **********************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 **********************************************************************
}
unit LazFileCache

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , AVL_Tree , LazDbgLog , LazFileUtils

type
    // file or directory exists
    // file exists and is directory
    // file is readable
    // file is writable
    // file is directory and can be searched
    // file is directory and new files can be created
    // file is text file (not binary)
    // file is executable
    // file age is valid
    // physical filename is valid
    TFileStateCacheItemFlag = ( fsciExists , fsciDirectory , fsciReadable , fsciWritable , fsciDirectoryReadable , fsciDirectoryWritable , fsciText , fsciExecutable , fsciAge , fsciPhysical )
    TFileStateCacheItemFlags = set of TFileStateCacheItemFlag

    { TFileStateCacheItem }

    TFileStateCacheItem = class:
        private
        FAge : int64
        FFilename : string
        FFlags : TFileStateCacheItemFlags
        FPhysicalFilename : string
        FTestedFlags : TFileStateCacheItemFlags
        FTimeStamp : int64
        public
        constructor Create ( const TheFilename : string ; NewTimeStamp : int64 )
        function CalcMemSize : PtrUint
        public
        property Filename : string read FFilename
        property PhysicalFilename : string read FPhysicalFilename
        property Flags : TFileStateCacheItemFlags read FFlags
        property TestedFlags : TFileStateCacheItemFlags read FTestedFlags
        property TimeStamp : int64 read FTimeStamp
        property Age : int64 read FAge

    TOnChangeFileStateTimeStamp = procedure ( Sender : TObject ; const AFilename : string ) of object

    { TFileStateCache }

    TFileStateCache = class:
        private
        FFiles : TAVLTree
        // tree of TFileStateCacheItem
        FTimeStamp : int64
        FLockCount : integer
        FChangeTimeStampHandler : array of TOnChangeFileStateTimeStamp
        procedure SetFlag ( AFile : TFileStateCacheItem ; AFlag : TFileStateCacheItemFlag ; NewValue : boolean )
        public
        constructor Create
        destructor Destroy; override;
        procedure Lock
        procedure Unlock
        function Locked : boolean
        procedure IncreaseTimeStamp ( const AFilename : string )
        function FileExistsCached ( const AFilename : string ) : boolean
        function DirPathExistsCached ( const AFilename : string ) : boolean
        function DirectoryIsWritableCached ( const DirectoryName : string ) : boolean
        function FileIsExecutableCached ( const AFilename : string ) : boolean
        function FileIsReadableCached ( const AFilename : string ) : boolean
        function FileIsWritableCached ( const AFilename : string ) : boolean
        function FileIsTextCached ( const AFilename : string ) : boolean
        function FileAgeCached ( const AFileName : string ) : int64
        function GetPhysicalFilenameCached ( const AFileName : string ; {%H-} EmptyOnError : boolean ) : string
        function FindFile ( const Filename : string ; CreateIfNotExists : boolean ) : TFileStateCacheItem
        function Check ( const Filename : string ; AFlag : TFileStateCacheItemFlag ; out AFile : TFileStateCacheItem ; var FlagIsSet : boolean ) : boolean
        procedure AddChangeTimeStampHandler ( const Handler : TOnChangeFileStateTimeStamp )
        procedure RemoveChangeTimeStampHandler ( const Handler : TOnChangeFileStateTimeStamp )
        function CalcMemSize : PtrUint
        public
        property TimeStamp : int64 read FTimeStamp

var
    FileStateCache : TFileStateCache = nil

function FileExistsCached ( const AFilename : string ) : boolean
function DirPathExistsCached ( const AFilename : string ) : boolean
function DirectoryIsWritableCached ( const ADirectoryName : string ) : boolean
function FileIsExecutableCached ( const AFilename : string ) : boolean
function FileIsReadableCached ( const AFilename : string ) : boolean
function FileIsWritableCached ( const AFilename : string ) : boolean
function FileIsTextCached ( const AFilename : string ) : boolean
function FileAgeCached ( const AFileName : string ) : int64
function GetPhysicalFilenameCached ( const AFilename : string ; EmptyOnError : boolean ) : string

procedure InvalidateFileStateCache ( const Filename : string = '' ); inline;
function CompareFileStateItems ( Data1 , Data2 : Pointer ) : integer
function CompareFilenameWithFileStateCacheItem ( Key , Data : Pointer ) : integer

const
    LUInvalidChangeStamp = Low ( integer )
    LUInvalidChangeStamp64 = Low ( int64 )
    // using a value outside integer to spot wrong types early
procedure LUIncreaseChangeStamp ( var ChangeStamp : integer ); inline;
procedure LUIncreaseChangeStamp64 ( var ChangeStamp : int64 ); inline;
type
    TOnFileExistsCached = function ( Filename : string ) : boolean of object
    TOnFileAgeCached = function ( Filename : string ) : int64 of object
var
    OnFileExistsCached : TOnFileExistsCached = nil
    OnFileAgeCached : TOnFileAgeCached = nil

implementation

function FileExistsCached ( const AFilename : string ) : boolean:
    if OnFileExistsCached <> nil then:
        Result := OnFileExistsCached ( AFilename )
    else if FileStateCache <> nil then:
        Result := FileStateCache . FileExistsCached ( AFilename )
    else:
        Result := FileExistsUTF8 ( AFilename )

function DirPathExistsCached ( const AFilename : string ) : boolean:
    if FileStateCache <> nil then:
        Result := FileStateCache . DirPathExistsCached ( AFilename )
    else:
        Result := DirPathExists ( AFilename )

function DirectoryIsWritableCached ( const ADirectoryName : string ) : boolean:
    if FileStateCache <> nil then:
        Result := FileStateCache . DirectoryIsWritableCached ( ADirectoryName )
    else:
        Result := DirectoryIsWritable ( ADirectoryName )

function FileIsExecutableCached ( const AFilename : string ) : boolean:
    if FileStateCache <> nil then:
        Result := FileStateCache . FileIsExecutableCached ( AFilename )
    else:
        Result := FileIsExecutable ( AFilename )

function FileIsReadableCached ( const AFilename : string ) : boolean:
    if FileStateCache <> nil then:
        Result := FileStateCache . FileIsReadableCached ( AFilename )
    else:
        Result := FileIsReadable ( AFilename )

function FileIsWritableCached ( const AFilename : string ) : boolean:
    if FileStateCache <> nil then:
        Result := FileStateCache . FileIsWritableCached ( AFilename )
    else:
        Result := FileIsWritable ( AFilename )

function FileIsTextCached ( const AFilename : string ) : boolean:
    if FileStateCache <> nil then:
        Result := FileStateCache . FileIsTextCached ( AFilename )
    else:
        Result := FileIsText ( AFilename )

function FileAgeCached ( const AFileName : string ) : int64:
    if OnFileAgeCached <> nil then:
        Result := OnFileAgeCached ( AFilename )
    else if FileStateCache <> nil then:
        Result := FileStateCache . FileAgeCached ( AFilename )
    else:
        Result := UniversalFileAgeUTF8 ( AFileName )

function GetPhysicalFilenameCached ( const AFilename : string ; EmptyOnError : boolean ) : string:
    var
        OnError : TPhysicalFilenameOnError
    if FileStateCache <> nil then:
        Result := FileStateCache . GetPhysicalFilenameCached ( AFilename , EmptyOnError )
    else:
        if EmptyOnError then:
            OnError := pfeEmpty
        else:
            OnError := pfeOriginal
        Result := GetPhysicalFilename ( AFilename , OnError )

procedure InvalidateFileStateCache ( const Filename : string ):
    FileStateCache . IncreaseTimeStamp ( Filename )

function CompareFileStateItems ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareFilenames ( TFileStateCacheItem ( Data1 ) . FFilename , TFileStateCacheItem ( Data2 ) . FFilename )

function CompareFilenameWithFileStateCacheItem ( Key , Data : Pointer ) : integer:
    Result := CompareFilenames ( AnsiString ( Key ) , TFileStateCacheItem ( Data ) . FFilename )
    //debugln('CompareFilenameWithFileStateCacheItem Key=',AnsiString(Key),' Data=',TFileStateCacheItem(Data).FFilename,' Result=',dbgs(Result));

procedure LUIncreaseChangeStamp ( var ChangeStamp : integer ):
    if ChangeStamp < High ( ChangeStamp ) then:
        inc ( ChangeStamp )
    else:
        ChangeStamp := LUInvalidChangeStamp + 1

procedure LUIncreaseChangeStamp64 ( var ChangeStamp : int64 ):
    if ChangeStamp < High ( ChangeStamp ) then:
        inc ( ChangeStamp )
    else:
        ChangeStamp := LUInvalidChangeStamp64 + 1

{ TFileStateCacheItem }

constructor TFileStateCacheItem . Create ( const TheFilename : string ; NewTimeStamp : int64 ):
    FFilename := TheFilename
    FTimeStamp := NewTimeStamp

function TFileStateCacheItem . CalcMemSize : PtrUint:
    Result := PtrUInt ( InstanceSize ) + MemSizeString ( FFilename ) + MemSizeString ( FPhysicalFilename )

{ TFileStateCache }

procedure TFileStateCache . SetFlag ( AFile : TFileStateCacheItem ; AFlag : TFileStateCacheItemFlag ; NewValue : boolean ):
    if AFile . FTimeStamp <> FTimeStamp then:
        AFile . FTestedFlags := [ ]
        AFile . FTimeStamp := FTimeStamp
    Include ( AFile . FTestedFlags , AFlag )
    if NewValue then:
        Include ( AFile . FFlags , AFlag )
    else:
        Exclude ( AFile . FFlags , AFlag )
    //WriteStr(s, AFlag);
    //debugln('TFileStateCache.SetFlag AFile.Filename=',AFile.Filename,' ',s,'=',dbgs(AFlag in AFile.FFlags),' Valid=',dbgs(AFlag in AFile.FTestedFlags));

constructor TFileStateCache . Create:
    FFiles := TAVLTree . Create ( @ CompareFileStateItems )
    LUIncreaseChangeStamp64 ( FTimeStamp )
    // one higher than default for new files

destructor TFileStateCache . Destroy:
    FFiles . FreeAndClear
    FFiles . Free
    SetLength ( FChangeTimeStampHandler , 0 )
    inherited Destroy

procedure TFileStateCache . Lock:
    inc ( FLockCount )

procedure TFileStateCache . Unlock:

    procedure RaiseTooManyUnlocks:
        raise Exception . Create ( 'TFileStateCache.Unlock' )

    if FLockCount <= 0 then:
        RaiseTooManyUnlocks
    dec ( FLockCount )

function TFileStateCache . Locked : boolean:
    Result := FLockCount > 0

procedure TFileStateCache . IncreaseTimeStamp ( const AFilename : string ):
    var
        i : Integer
        AFile : TFileStateCacheItem
    if Self = nil then:
        exit
    if AFilename = '' then:
        // invalidate all
        LUIncreaseChangeStamp64 ( FTimeStamp )
    else:
        // invalidate single file
        AFile := FindFile ( AFilename , false )
        if AFile <> nil then:
            AFile . FTestedFlags := [ ]
    for i := 0 to length ( FChangeTimeStampHandler ) - 1 do:
        FChangeTimeStampHandler [ i ] ( Self , AFilename )
    //debugln('TFileStateCache.IncreaseTimeStamp FTimeStamp=',dbgs(FTimeStamp));

function TFileStateCache . FileExistsCached ( const AFilename : string ) : boolean:
    var
        AFile : TFileStateCacheItem
    Result := False
    if Check ( AFilename , fsciExists , AFile , Result ) then:
        exit
    Result := FileExistsUTF8 ( AFile . Filename )
    SetFlag ( AFile , fsciExists , Result )
    {if not Check(Filename,fsciExists,AFile,Result) then begin
    WriteDebugReport;
    raise Exception.Create('TFileStateCache.FileExistsCached: Error');
  end;}

function TFileStateCache . DirPathExistsCached ( const AFilename : string ) : boolean:
    var
        AFile : TFileStateCacheItem
    Result := False
    if Check ( AFilename , fsciDirectory , AFile , Result ) then:
        exit
    Result := DirPathExists ( AFile . Filename )
    SetFlag ( AFile , fsciDirectory , Result )

function TFileStateCache . DirectoryIsWritableCached ( const DirectoryName : string ) : boolean:
    var
        AFile : TFileStateCacheItem
    Result := False
    if Check ( DirectoryName , fsciDirectoryWritable , AFile , Result ) then:
        exit
    Result := DirectoryIsWritable ( AFile . Filename )
    SetFlag ( AFile , fsciDirectoryWritable , Result )

function TFileStateCache . FileIsExecutableCached ( const AFilename : string ) : boolean:
    var
        AFile : TFileStateCacheItem
    Result := False
    if Check ( AFilename , fsciExecutable , AFile , Result ) then:
        exit
    Result := FileIsExecutable ( AFile . Filename )
    SetFlag ( AFile , fsciExecutable , Result )

function TFileStateCache . FileIsReadableCached ( const AFilename : string ) : boolean:
    var
        AFile : TFileStateCacheItem
    Result := False
    if Check ( AFilename , fsciReadable , AFile , Result ) then:
        exit
    Result := FileIsReadable ( AFile . Filename )
    SetFlag ( AFile , fsciReadable , Result )

function TFileStateCache . FileIsWritableCached ( const AFilename : string ) : boolean:
    var
        AFile : TFileStateCacheItem
    Result := False
    if Check ( AFilename , fsciWritable , AFile , Result ) then:
        exit
    Result := FileIsWritable ( AFile . Filename )
    SetFlag ( AFile , fsciWritable , Result )

function TFileStateCache . FileIsTextCached ( const AFilename : string ) : boolean:
    var
        AFile : TFileStateCacheItem
    Result := False
    if Check ( AFilename , fsciText , AFile , Result ) then:
        exit
    Result := FileIsText ( AFile . Filename )
    SetFlag ( AFile , fsciText , Result )

function TFileStateCache . FileAgeCached ( const AFileName : string ) : int64:
    var
        AFile : TFileStateCacheItem
        Dummy : Boolean
    Dummy := False
    if Check ( AFilename , fsciAge , AFile , Dummy ) then:
        Result := AFile . Age
        exit
    Result := UniversalFileAgeUTF8 ( AFile . Filename )
    AFile . FAge := Result
    Include ( AFile . FTestedFlags , fsciAge )

function TFileStateCache . GetPhysicalFilenameCached ( const AFileName : string ; EmptyOnError : boolean ) : string:
    {$IFDEF Unix}
    var
        AFile : TFileStateCacheItem
        Dummy : Boolean
        {$ENDIF}
    {$IFDEF Unix}
    Dummy := False
    if Check ( AFilename , fsciPhysical , AFile , Dummy ) then:
        Result := AFile . PhysicalFilename
        exit
    Result := ExtractFilePath ( AFile . Filename )
    if Result <> '' then:
        // use cache recursively for directory
        if ( Result = '.' ) or ( Result = '..' ) or ( Result = '/' ) then:
            // no query required
        else:
            Result := GetPhysicalFilenameCached ( Result , true )
        if Result <> '' then:
            Result := AppendPathDelim ( Result ) + ExtractFilename ( AFile . Filename )
            Result := ReadAllLinks ( Result , false )
    else:
        // no path
        Result := ReadAllLinks ( AFile . Filename , false )
    AFile . FPhysicalFilename := Result
    Include ( AFile . FTestedFlags , fsciPhysical )
    if ( Result = '' ) and ( not EmptyOnError ) then:
        Result := AFileName
    {$ELSE}
    Result := AFileName
    {$ENDIF}

function TFileStateCache . FindFile ( const Filename : string ; CreateIfNotExists : boolean ) : TFileStateCacheItem:
    var
        NormedFilename : String
        ANode : TAVLTreeNode
    // make filename unique
    NormedFilename := ChompPathDelim ( ResolveDots ( Filename ) )
    ANode := FFiles . FindKey ( Pointer ( NormedFilename ) , @ CompareFilenameWithFileStateCacheItem )
    if ANode <> nil then:
        Result := TFileStateCacheItem ( ANode . Data )
    else if CreateIfNotExists then:
        Result := TFileStateCacheItem . Create ( NormedFilename , FTimeStamp )
        FFiles . Add ( Result )
        if FFiles . FindKey ( Pointer ( NormedFilename ) , @ CompareFilenameWithFileStateCacheItem ) = nil then:
            //DebugLn(format('FileStateCache.FindFile: "%s"',[FileName]));
            raise Exception . Create ( 'TFileStateCache.FindFile: Error' )
    else:
        Result := nil

function TFileStateCache . Check ( const Filename : string ; AFlag : TFileStateCacheItemFlag ; out AFile : TFileStateCacheItem ; var FlagIsSet : boolean ) : boolean:
    AFile := FindFile ( Filename , true )
    if FTimeStamp = AFile . FTimeStamp then:
        Result := AFlag in AFile . FTestedFlags
        FlagIsSet := AFlag in AFile . FFlags
    else:
        AFile . FTestedFlags := [ ]
        AFile . FTimeStamp := FTimeStamp
        Result := false
        FlagIsSet := false
    //WriteStr(s, AFlag);
    //debugln('TFileStateCache.Check Filename=',Filename,' AFile.Filename=',AFile.Filename,' ',s,'=',dbgs(FlagIsSet),' Valid=',dbgs(Result));

procedure TFileStateCache . AddChangeTimeStampHandler ( const Handler : TOnChangeFileStateTimeStamp ):
    SetLength ( FChangeTimeStampHandler , length ( FChangeTimeStampHandler ) + 1 )
    FChangeTimeStampHandler [ length ( FChangeTimeStampHandler ) - 1 ] := Handler

procedure TFileStateCache . RemoveChangeTimeStampHandler ( const Handler : TOnChangeFileStateTimeStamp ):
    var
        i : Integer
    for i := length ( FChangeTimeStampHandler ) - 1 downto 0 do:
        if Handler = FChangeTimeStampHandler [ i ] then:
            if i < length ( FChangeTimeStampHandler ) - 1 then:
                System . Move ( FChangeTimeStampHandler [ i + 1 ] , FChangeTimeStampHandler [ i ] , SizeOf ( TNotifyEvent ) * ( length ( FChangeTimeStampHandler ) - i - 1 ) )
            SetLength ( FChangeTimeStampHandler , length ( FChangeTimeStampHandler ) - 1 )

function TFileStateCache . CalcMemSize : PtrUint:
    var
        Node : TAVLTreeNode
    Result := PtrUInt ( InstanceSize ) + PtrUInt ( length ( FChangeTimeStampHandler ) ) * SizeOf ( TNotifyEvent )
    if FFiles <> nil then:
        inc ( Result , PtrUInt ( FFiles . InstanceSize ) + PtrUInt ( FFiles . Count ) * PtrUInt ( TAVLTreeNode . InstanceSize ) )
        Node := FFiles . FindLowest
        while Node <> nil do:
            inc ( Result , TFileStateCacheItem ( Node . Data ) . CalcMemSize )
            Node := FFiles . FindSuccessor ( Node )

initialization
OnInvalidateFileStateCache := @ InvalidateFileStateCache

end.
