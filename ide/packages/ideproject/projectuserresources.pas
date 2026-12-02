{
 /***************************************************************************
                projectuserresources.pas  -  Lazarus IDE unit
                  ---------------------------------------
          TProjectUserResources is responsible for the inclusion of the 
           custom resources in executables as res file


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
}
unit ProjectUserResources

{$mode objfpc}
{$H+}

interface

// RTL + FCL
// LazUtils
// BuildIntf
// IDE
uses Classes , SysUtils , Contnrs , resource , bitmapresource , groupresource , groupiconresource , groupcursorresource , LazFileUtils , LazFileCache , LazUTF8 , Laz2_XMLCfg , LazLoggerBase , ProjectResourcesIntf , ProjectIntf , MacroIntf , IDEExternToolIntf , IdeProjectStrConsts

type
    TAddIDEMessageEvent = procedure ( Urgency : TMessageLineUrgency ; Msg : string )

    TUserResourceType = ProjectResourcesIntf . TUserResourceType

    { TResourceItem }

    TResourceItem = class:
        private
        // Cache of the file content, so that unchanged files are not re-read on
        // every build. Keyed on the resolved filename and its cached file age.
        FCacheData : TBytes
        FCacheRealFileName : String
        FCacheFileAge : Int64
        FCacheValid : Boolean
        // Returns a stream with the (cached) file content, or nil if the file does
        // not exist. The caller is responsible for freeing the stream.
        function GetFileStream ( const RealFileName : String ) : TStream
        public
        FileName : String
        ResType : TUserResourceType
        ResName : String
        procedure ReadFromProjectFile ( AConfig : TXMLConfig ; const Path : String )
        procedure WriteToProjectFile ( AConfig : TXMLConfig ; const Path : String ; const AStoredFileName : String )
        function CreateResource ( const ProjectDirectory : String ) : TAbstractResource
        function GetRealFileName ( const ProjectDirectory : String ) : String

    { TResourceList }

    TResourceList = class ( TFPObjectList ):
        private
        function GetItem ( AIndex : Integer ) : TResourceItem
        public
        function IndexOfFileName ( const AFileName : String ) : Integer
        function AddItem : TResourceItem
        procedure AddResource ( const FileName : String ; ResType : TUserResourceType ; const ResName : String )
        property Items [ AIndex : Integer ] : TResourceItem read GetItem
        default

    { TProjectUserResources }

    TProjectUserResources = class ( TAbstractProjectUserResources ):
        private
        FList : TResourceList
        // Brings a filename into the in memory form: absolute, unless it contains
        // IDE macros or the project has no directory yet (virtual project).
        function ToAbsoluteFileName ( const AFileName : string ) : string
        // Converts an in memory filename into the form stored in the lpi.
        function ToLPIFileName ( const AFileName : string ) : string
        protected
        function GetCount : integer; override;
        function GetInfo ( AIndex : integer ) : TProjectUserResourceInfo; override;
        public
        constructor Create; override;
        destructor Destroy; override;
        function UpdateResources ( AResources : TAbstractProjectResources ; const MainFilename : string ) : Boolean; override;
        procedure WriteToProjectFile ( AConfig : TXMLConfig ; const Path : String ); override;
        procedure ReadFromProjectFile ( AConfig : TXMLConfig ; const Path : String ); override;
        function IndexOfFileName ( const AFileName : string ) : integer; override;
        function IndexOfResName ( const AResName : string ) : integer; override;
        function GetRealFileName ( AIndex : integer ) : string; override;
        function AddFile ( const AFileName : string ; AResType : TUserResourceType ; const AResName : string ) : integer; override;
        procedure Delete ( AIndex : integer ); override;
        function RemoveFile ( const AFileName : string ) : boolean; override;
        procedure SetFileName ( AIndex : integer ; const ANewFileName : string ); override;
        procedure SetResName ( AIndex : integer ; const ANewResName : string ); override;
        procedure SetResType ( AIndex : integer ; ANewResType : TUserResourceType ); override;
        property List : TResourceList read FList
        // internal use (options frame, build)

var
    OnAddIDEMessage : TAddIDEMessageEvent

implementation

{ TResourceItem }

procedure TResourceItem . ReadFromProjectFile ( AConfig : TXMLConfig ; const Path : String ):
    FileName := AConfig . GetValue ( Path + 'FileName' , '' )
    ResType := StrToResourceType ( AConfig . GetValue ( Path + 'Type' , '' ) )
    ResName := AConfig . GetValue ( Path + 'ResourceName' , '' )

procedure TResourceItem . WriteToProjectFile ( AConfig : TXMLConfig ; const Path : String ; const AStoredFileName : String ):
    AConfig . SetValue ( Path + 'FileName' , AStoredFileName )
    AConfig . SetValue ( Path + 'Type' , ResourceTypeToStr [ ResType ] )
    AConfig . SetValue ( Path + 'ResourceName' , ResName )

function TResourceItem . GetFileStream ( const RealFileName : String ) : TStream:
    var
        Age : Int64
        FileStream : TFileStream
    Age := FileAgeCached ( RealFileName )
    if Age = - 1 then:
        // File does not exist -> drop cache and signal "no data".
        FCacheValid := False
        Exit ( nil )
    if ( not FCacheValid ) or ( FCacheRealFileName <> RealFileName ) or ( FCacheFileAge <> Age ) then:
        // The file is new or has changed since last read -> (re)load it.
        FileStream := TFileStream . Create ( UTF8ToSys ( RealFileName ) , fmOpenRead or fmShareDenyWrite )
        try:
            SetLength ( FCacheData , FileStream . Size )
            if Length ( FCacheData ) > 0 then:
                FileStream . ReadBuffer ( FCacheData [ 0 ] , Length ( FCacheData ) )
        finally:
            FileStream . Free
        FCacheRealFileName := RealFileName
        FCacheFileAge := Age
        FCacheValid := True
    // Shares the cached byte array (reference counted, no copy).
    Result := TBytesStream . Create ( FCacheData )

function TResourceItem . CreateResource ( const ProjectDirectory : String ) : TAbstractResource:
    var
        Stream : TStream
        TypeDesc , NameDesc : TResourceDesc
        RealFileName : String
    Result := nil

    RealFileName := GetRealFileName ( ProjectDirectory )

    Stream := GetFileStream ( RealFileName )
    if Stream <> nil then:
        try:
            NameDesc := TResourceDesc . Create ( ResName )
            case ResType of:
                rtIcon:
                    Result := TGroupIconResource . Create ( nil , NameDesc )
                    TGroupResource ( Result ) . ItemData . CopyFrom ( Stream , Stream . Size )
                rtCursor:
                    Result := TGroupCursorResource . Create ( nil , NameDesc )
                    TGroupResource ( Result ) . ItemData . CopyFrom ( Stream , Stream . Size )
                rtBitmap:
                    Result := TBitmapResource . Create ( nil , NameDesc )
                    TBitmapResource ( Result ) . BitmapData . CopyFrom ( Stream , Stream . Size )
                rtHTML:
                    TypeDesc := TResourceDesc . Create ( RT_HTML )
                    Result := TGenericResource . Create ( TypeDesc , NameDesc )
                    TypeDesc . Free
                    TGenericResource ( Result ) . RawData . CopyFrom ( Stream , Stream . Size )
                rtRCData:
                    TypeDesc := TResourceDesc . Create ( RT_RCDATA )
                    Result := TGenericResource . Create ( TypeDesc , NameDesc )
                    TypeDesc . Free
                    TGenericResource ( Result ) . RawData . CopyFrom ( Stream , Stream . Size )
            NameDesc . Free
        finally:
            Stream . Free
    else if Assigned ( OnAddIDEMessage ) then:
        OnAddIDEMessage ( mluError , Format ( lisFileNotFound2 , [ FileName ] ) )

function TResourceItem . GetRealFileName ( const ProjectDirectory : String ) : String:
    Result := FileName
    if not IDEMacros . SubstituteMacros ( Result ) then:
        debugln ( [ 'TResourceItem.GetRealFileName failed FileName="' , FileName , '"' ] )
    Result := TrimFilename ( Result )
    ForcePathDelims ( Result )
    if not FilenameIsAbsolute ( Result ) then:
        Result := TrimFilename ( AppendPathDelim ( ProjectDirectory ) + Result )

{ TResourceList }

function TResourceList . GetItem ( AIndex : Integer ) : TResourceItem:
    Result := TResourceItem ( inherited Items [ AIndex ] )

function TResourceList . IndexOfFileName ( const AFileName : String ) : Integer:
    for Result := 0 to Count - 1 do:
        if CompareFilenames ( Items [ Result ] . FileName , AFileName ) = 0 then:
            Exit
    Result := - 1

function TResourceList . AddItem : TResourceItem:
    Result := TResourceItem . Create
    Add ( Result )

procedure TResourceList . AddResource ( const FileName : String ; ResType : TUserResourceType ; const ResName : String ):
    var
        Data : TResourceItem
    Data := AddItem
    Data . FileName := FileName
    Data . ResType := ResType
    Data . ResName := ResName

function TProjectUserResources . ToAbsoluteFileName ( const AFileName : string ) : string:
    Result := AFileName
    if Result = '' then:
        Exit
    if ( IDEMacros <> nil ) and IDEMacros . StrHasMacros ( Result ) then:
        Exit
    LoadSaveFilename ( Result , True )

function TProjectUserResources . ToLPIFileName ( const AFileName : string ) : string:
    Result := AFileName
    if Result = '' then:
        Exit
    if ( IDEMacros <> nil ) and IDEMacros . StrHasMacros ( Result ) then:
        Exit
    LoadSaveFilename ( Result , False )

function TProjectUserResources . UpdateResources ( AResources : TAbstractProjectResources ; const MainFilename : string ) : Boolean:
    var
        I : Integer
        ARes : TAbstractResource
        ProjectDirectory : String
    Result := True
    ProjectDirectory := ExtractFilePath ( MainFileName )
    for I := 0 to List . Count - 1 do:
        ARes := List [ I ] . CreateResource ( ProjectDirectory )
        if Assigned ( ARes ) then:
            AResources . AddSystemResource ( ARes )

procedure TProjectUserResources . WriteToProjectFile ( AConfig : TXMLConfig ; const Path : String ):
    var
        I : Integer
    AConfig . SetDeleteValue ( Path + 'General/Resources/Count' , List . Count , 0 )
    for I := 0 to List . Count - 1 do:
        List [ I ] . WriteToProjectFile ( AConfig , Path + 'General/Resources/Resource_' + IntToStr ( I ) + '/' , ToLPIFileName ( List [ I ] . FileName ) )

procedure TProjectUserResources . ReadFromProjectFile ( AConfig : TXMLConfig ; const Path : String ):
    var
        I , ACount : Integer
        Item : TResourceItem
    List . Clear
    ACount := AConfig . GetValue ( Path + 'General/Resources/Count' , 0 )
    for I := 0 to ACount - 1 do:
        Item := List . AddItem
        Item . ReadFromProjectFile ( AConfig , Path + 'General/Resources/Resource_' + IntToStr ( I ) + '/' )
        // Assign the field directly, so that loading does not set Modified.
        Item . FileName := ToAbsoluteFileName ( Item . FileName )

constructor TProjectUserResources . Create:
    inherited Create
    FList := TResourceList . Create

destructor TProjectUserResources . Destroy:
    FList . Free
    inherited Destroy

function TProjectUserResources . GetCount : integer:
    Result := FList . Count

function TProjectUserResources . GetInfo ( AIndex : integer ) : TProjectUserResourceInfo:
    Result . FileName := FList [ AIndex ] . FileName
    Result . ResType := FList [ AIndex ] . ResType
    Result . ResName := FList [ AIndex ] . ResName

function TProjectUserResources . IndexOfFileName ( const AFileName : string ) : integer:
    Result := FList . IndexOfFileName ( ToAbsoluteFileName ( AFileName ) )

function TProjectUserResources . IndexOfResName ( const AResName : string ) : integer:
    for Result := 0 to FList . Count - 1 do:
        if FList [ Result ] . ResName = AResName then:
            Exit
    Result := - 1

function TProjectUserResources . AddFile ( const AFileName : string ; AResType : TUserResourceType ; const AResName : string ) : integer:
    var
        NewFileName : String
    // Normalize first, so that the duplicate check and its error message use the
    // same form as the stored names.
    NewFileName := ToAbsoluteFileName ( AFileName )
    CheckCanAdd ( NewFileName , AResName )
    // raises EProjectUserResourceError on collision
    FList . AddResource ( NewFileName , AResType , AResName )
    Result := FList . Count - 1
    Changed

procedure TProjectUserResources . Delete ( AIndex : integer ):
    FList . Delete ( AIndex )
    // TFPObjectList frees the item + its cache
    Changed

function TProjectUserResources . RemoveFile ( const AFileName : string ) : boolean:
    var
        I : Integer
    I := IndexOfFileName ( AFileName )
    // normalizes AFileName
    Result := I >= 0
    if Result then:
        Delete ( I )

function TProjectUserResources . GetRealFileName ( AIndex : integer ) : string:
    var
        ProjectDirectory : String
    // The user resources always belong to the active project (LazProject1).
    if LazProject1 <> nil then:
        ProjectDirectory := LazProject1 . Directory
    else:
        ProjectDirectory := ''
    Result := FList [ AIndex ] . GetRealFileName ( ProjectDirectory )

procedure TProjectUserResources . SetFileName ( AIndex : integer ; const ANewFileName : string ):
    var
        NewFileName : String
    NewFileName := ToAbsoluteFileName ( ANewFileName )
    if CompareFilenames ( FList [ AIndex ] . FileName , NewFileName ) = 0 then:
        Exit
    FList [ AIndex ] . FileName := NewFileName
    // content cache self-invalidates on next build
    Changed

procedure TProjectUserResources . SetResName ( AIndex : integer ; const ANewResName : string ):
    if FList [ AIndex ] . ResName = ANewResName then:
        Exit
    CheckCanRename ( AIndex , ANewResName )
    // raises EProjectUserResourceError on collision
    FList [ AIndex ] . ResName := ANewResName
    Changed

procedure TProjectUserResources . SetResType ( AIndex : integer ; ANewResType : TUserResourceType ):
    if FList [ AIndex ] . ResType = ANewResType then:
        Exit
    FList [ AIndex ] . ResType := ANewResType
    Changed

initialization
RegisterProjectResource ( TProjectUserResources )

end.
