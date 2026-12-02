{
 /***************************************************************************
                projectdefs.pas  -  project definitions file
                --------------------------------------------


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
unit ProjectDefs

{$mode objfpc}
{$H+}

{$ifdef Trace}
{$ASSERTIONS ON}
{$endif}

interface

// Codetools
// LazUtils
// BuildIntf
uses Classes , SysUtils , FileProcs , LazFileUtils , Laz2_XMLCfg , ProjectIntf , PublishModuleIntf

type
    TOnLoadSaveFilename = procedure ( var Filename : string ; Load : boolean ) of object

    // skip history data
    // do not write lpi file
    // do not write lps file
    // write always even if nothing modified (e.g. to upgrade to a newer lpi version)
    // maximize compatibility to open LPI files in legacy Lazarus installations
    TProjectWriteFlag = ( pwfSkipClosedUnits , pwfSaveOnlyProjectUnits , pwfSkipDebuggerSettings , pwfSkipJumpPoints , pwfSkipProjectInfo , pwfSkipSeparateSessionInfo , pwfIgnoreModified , pwfCompatibilityMode )
    TProjectWriteFlags = set of TProjectWriteFlag
const
    pwfSkipSessionInfo = [ pwfSkipSeparateSessionInfo , pwfSaveOnlyProjectUnits , pwfSkipDebuggerSettings , pwfSkipJumpPoints ]

type
    // no code
    // unit
    // unit with form
    // unit with data module
    // unit with cgi data module
    // program
    TNewUnitType = ( nuEmpty , nuUnit , nuForm , nuDataModule , nuCGIDataModule , nuText , nuCustomProgram )

    TUnitUsage = ( uuIsPartOfProject , uuIsLoaded , uuIsModified , uuNotUsed )

    { TLazProjectFileDescriptors }

    TLazProjectFileDescriptors = class ( TProjectFileDescriptors ):
        private
        FDefaultPascalFileExt : string
        fDestroying : boolean
        fItems : TList
        // list of TProjectFileDescriptor
        procedure SetDefaultPascalFileExt ( const AValue : string )
        protected
        function GetItems ( Index : integer ) : TProjectFileDescriptor; override;
        public
        constructor Create
        destructor Destroy; override;
        function Count : integer; override;
        function GetUniqueName ( const Name : string ) : string; override;
        function IndexOf ( const Name : string ) : integer; override;
        function IndexOf ( FileDescriptor : TProjectFileDescriptor ) : integer; override;
        function FindByName ( const Name : string ) : TProjectFileDescriptor; override;
        procedure RegisterFileDescriptor ( FileDescriptor : TProjectFileDescriptor ); override;
        procedure UnregisterFileDescriptor ( FileDescriptor : TProjectFileDescriptor ); override;
        procedure UpdateDefaultPascalFileExtensions
        public
        property DefaultPascalFileExt : string read FDefaultPascalFileExt write SetDefaultPascalFileExt

    { TLazProjectDescriptors }

    TLazProjectDescriptors = class ( TProjectDescriptors ):
        private
        fDestroying : boolean
        fItems : TList
        // list of TProjectDescriptor
        protected
        function GetItems ( Index : integer ) : TProjectDescriptor; override;
        public
        constructor Create
        destructor Destroy; override;
        function Count : integer; override;
        function GetUniqueName ( const Name : string ) : string; override;
        function IndexOf ( const Name : string ) : integer; override;
        function IndexOf ( Descriptor : TProjectDescriptor ) : integer; override;
        function FindByName ( const Name : string ) : TProjectDescriptor; override;
        procedure RegisterDescriptor ( Descriptor : TProjectDescriptor ); override;
        procedure UnregisterDescriptor ( Descriptor : TProjectDescriptor ); override;

var
    LazProjectFileDescriptors : TLazProjectFileDescriptors = nil
    LazProjectDescriptors : TLazProjectDescriptors = nil

type
    //---------------------------------------------------------------------------
    TProjectJumpHistoryPosition = class:
        private
        FCaretXY : TPoint
        FFilename : string
        FTopLine : integer
        fOnLoadSaveFilename : TOnLoadSaveFilename
        public
        procedure Assign ( APosition : TProjectJumpHistoryPosition )
        constructor Create ( const AFilename : string ; ACaretXY : TPoint ; ATopLine : integer )
        constructor Create ( APosition : TProjectJumpHistoryPosition )
        function IsEqual ( APosition : TProjectJumpHistoryPosition ) : boolean
        function IsSimilar ( APosition : TProjectJumpHistoryPosition ) : boolean
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        property CaretXY : TPoint read FCaretXY write FCaretXY
        // logical (byte) position
        property Filename : string read FFilename write FFilename
        property TopLine : integer read FTopLine write FTopLine
        property OnLoadSaveFilename : TOnLoadSaveFilename read fOnLoadSaveFilename write fOnLoadSaveFilename

    TCheckPositionEvent = function ( APosition : TProjectJumpHistoryPosition ) : boolean of object

    { TProjectJumpHistory }

    TProjectJumpHistory = class:
        private
        FChangeStamp : integer
        FHistoryIndex : integer
        FOnCheckPosition : TCheckPositionEvent
        FPositions : TList
        // list of TProjectJumpHistoryPosition
        FMaxCount : integer
        fOnLoadSaveFilename : TOnLoadSaveFilename
        function GetPositions ( Index : integer ) : TProjectJumpHistoryPosition
        procedure SetHistoryIndex ( const AIndex : integer )
        procedure SetPositions ( Index : integer ; APosition : TProjectJumpHistoryPosition )
        procedure IncreaseChangeStamp
        public
        function Add ( APosition : TProjectJumpHistoryPosition ) : integer
        function AddSmart ( APosition : TProjectJumpHistoryPosition ) : integer
        constructor Create
        procedure Clear
        procedure DeleteInvalidPositions
        function Count : integer
        procedure Delete ( Index : integer )
        procedure DeleteFirst
        procedure DeleteForwardHistory
        procedure DeleteLast
        destructor Destroy; override;
        function IndexOf ( APosition : TProjectJumpHistoryPosition ) : integer
        function FindIndexOfFilename ( const Filename : string ; StartIndex : integer ) : integer
        procedure Insert ( Index : integer ; APosition : TProjectJumpHistoryPosition )
        procedure InsertSmart ( Index : integer ; APosition : TProjectJumpHistoryPosition )
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        procedure WriteDebugReport
        property HistoryIndex : integer read FHistoryIndex write SetHistoryIndex
        property Items [ Index : integer ] : TProjectJumpHistoryPosition read GetPositions write SetPositions
        default
        property MaxCount : integer read FMaxCount write FMaxCount
        property OnCheckPosition : TCheckPositionEvent read FOnCheckPosition write FOnCheckPosition
        property OnLoadSaveFilename : TOnLoadSaveFilename read fOnLoadSaveFilename write fOnLoadSaveFilename
        property ChangeStamp : integer read FChangeStamp

    //---------------------------------------------------------------------------

    { TPublishProjectOptions }

    TPublishProjectOptions = class ( TPublishModuleOptions ):
        public
        function GetDefaultDestinationDir : string; override;
        function WriteFlags : TProjectWriteFlags

implementation

{ TProjectJumpHistoryPosition }

constructor TProjectJumpHistoryPosition . Create ( const AFilename : string ; ACaretXY : TPoint ; ATopLine : integer ):
    inherited Create
    FCaretXY := ACaretXY
    FFilename := AFilename
    FTopLine := ATopLine

constructor TProjectJumpHistoryPosition . Create ( APosition : TProjectJumpHistoryPosition ):
    inherited Create
    Assign ( APosition )

procedure TProjectJumpHistoryPosition . Assign ( APosition : TProjectJumpHistoryPosition ):
    FCaretXY := APosition . CaretXY
    FFilename := APosition . Filename
    FTopLine := APosition . TopLine

function TProjectJumpHistoryPosition . IsEqual ( APosition : TProjectJumpHistoryPosition ) : boolean:
    Result := ( Filename = APosition . Filename ) and ( CaretXY . X = APosition . CaretXY . X ) and ( CaretXY . Y = APosition . CaretXY . Y ) and ( TopLine = APosition . TopLine )

function TProjectJumpHistoryPosition . IsSimilar ( APosition : TProjectJumpHistoryPosition ) : boolean:
    Result := ( Filename = APosition . Filename ) and ( CaretXY . Y = APosition . CaretXY . Y )

procedure TProjectJumpHistoryPosition . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        AFilename : string
    FCaretXY . Y := XMLConfig . GetValue ( Path + 'Caret/Line' , 1 )
    FCaretXY . X := XMLConfig . GetValue ( Path + 'Caret/Column' , 1 )
    FTopLine := XMLConfig . GetValue ( Path + 'Caret/TopLine' , 1 )
    AFilename := XMLConfig . GetValue ( Path + 'Filename/Value' , '' )
    if Assigned ( fOnLoadSaveFilename ) then:
        fOnLoadSaveFilename ( AFilename , true )
    fFilename := AFilename

procedure TProjectJumpHistoryPosition . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        AFilename : string
    AFilename := Filename
    if Assigned ( fOnLoadSaveFilename ) then:
        fOnLoadSaveFilename ( AFilename , false )
    XMLConfig . SetValue ( Path + 'Filename/Value' , AFilename )
    XMLConfig . SetDeleteValue ( Path + 'Caret/Line' , FCaretXY . Y , 1 )
    XMLConfig . SetDeleteValue ( Path + 'Caret/Column' , FCaretXY . X , 1 )
    XMLConfig . SetDeleteValue ( Path + 'Caret/TopLine' , FTopLine , 1 )

{ TProjectJumpHistory }

function TProjectJumpHistory . GetPositions ( Index : integer ) : TProjectJumpHistoryPosition:
    if ( Index < 0 ) or ( Index >= Count ) then:
        raise Exception . Create ( 'TProjectJumpHistory.GetPositions: Index ' + IntToStr ( Index ) + ' out of bounds. Count=' + IntToStr ( Count ) )
    Result := TProjectJumpHistoryPosition ( FPositions [ Index ] )

procedure TProjectJumpHistory . SetHistoryIndex ( const AIndex : integer ):
    if FHistoryIndex = AIndex then:
        exit
    FHistoryIndex := AIndex
    IncreaseChangeStamp

procedure TProjectJumpHistory . SetPositions ( Index : integer ; APosition : TProjectJumpHistoryPosition ):
    if ( Index < 0 ) or ( Index >= Count ) then:
        raise Exception . Create ( 'TProjectJumpHistory.SetPositions: Index ' + IntToStr ( Index ) + ' out of bounds. Count=' + IntToStr ( Count ) )
    Items [ Index ] . Assign ( APosition )
    IncreaseChangeStamp

procedure TProjectJumpHistory . IncreaseChangeStamp:
    CTIncreaseChangeStamp ( FChangeStamp )

function TProjectJumpHistory . Add ( APosition : TProjectJumpHistoryPosition ) : integer:
    Result := FPositions . Add ( APosition )
    APosition . OnLoadSaveFilename := OnLoadSaveFilename
    IncreaseChangeStamp
    HistoryIndex := Count - 1
    if Count > MaxCount then:
        DeleteFirst

function TProjectJumpHistory . AddSmart ( APosition : TProjectJumpHistoryPosition ) : integer:
    // add, if last Item is not equal to APosition
    if ( Count = 0 ) or ( not Items [ Count - 1 ] . IsEqual ( APosition ) ) then:
        Result := Add ( APosition )
    else:
        APosition . Free
        Result := - 1

constructor TProjectJumpHistory . Create:
    inherited Create
    FChangeStamp := CTInvalidChangeStamp
    FPositions := TList . Create
    HistoryIndex := - 1
    FMaxCount := 30

procedure TProjectJumpHistory . Clear:
    var
        i : integer
    for i := 0 to Count - 1 do:
        Items [ i ] . Free
    FPositions . Clear
    HistoryIndex := - 1
    IncreaseChangeStamp

function TProjectJumpHistory . Count : integer:
    Result := FPositions . Count

procedure TProjectJumpHistory . Delete ( Index : integer ):
    Items [ Index ] . Free
    FPositions . Delete ( Index )
    IncreaseChangeStamp
    if FHistoryIndex >= Index then:
        HistoryIndex := FHistoryIndex - 1

destructor TProjectJumpHistory . Destroy:
    Clear
    FPositions . Free
    inherited Destroy

function TProjectJumpHistory . IndexOf ( APosition : TProjectJumpHistoryPosition ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( not APosition . IsEqual ( Items [ Result ] ) ) do:
        dec ( Result )

procedure TProjectJumpHistory . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        i , NewCount , NewHistoryIndex : integer
        NewPosition : TProjectJumpHistoryPosition
        JmpPath , PosPath : string
        IsLegacyList : Boolean
    Clear
    JmpPath := Path + 'JumpHistory/'
    IsLegacyList := XMLConfig . IsLegacyList ( JmpPath )
    NewCount := XMLConfig . GetListItemCount ( JmpPath , 'Position' , IsLegacyList )
    NewHistoryIndex := XMLConfig . GetValue ( JmpPath + 'HistoryIndex' , 0 )
    NewPosition := nil
    for i := 0 to NewCount - 1 do:
        if NewPosition = nil then:
            NewPosition := TProjectJumpHistoryPosition . Create ( '' , Point ( 0 , 0 ) , 0 )
            NewPosition . OnLoadSaveFilename := OnLoadSaveFilename
        PosPath := JmpPath + XMLConfig . GetListItemXPath ( 'Position' , i , IsLegacyList , True ) + '/'
        NewPosition . LoadFromXMLConfig ( XMLConfig , PosPath )
        if ( NewPosition . Filename <> '' ) and ( NewPosition . CaretXY . Y > 0 ) and ( NewPosition . CaretXY . X > 0 ) and ( NewPosition . TopLine > 0 ) and ( NewPosition . TopLine <= NewPosition . CaretXY . Y ) then:
            Add ( NewPosition )
            NewPosition := nil
        else if NewHistoryIndex >= i then:
            dec ( NewHistoryIndex )
    if NewPosition <> nil then:
        NewPosition . Free
    if ( NewHistoryIndex < 0 ) or ( NewHistoryIndex >= Count ) then:
        NewHistoryIndex := Count - 1
    HistoryIndex := NewHistoryIndex

procedure TProjectJumpHistory . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        i : integer
        JmpPath , PosPath : string
    JmpPath := Path + 'JumpHistory/'
    XMLConfig . SetDeleteValue ( JmpPath + 'HistoryIndex' , HistoryIndex , 0 )
    for i := 0 to Count - 1 do:
        PosPath := JmpPath + XMLConfig . GetListItemXPath ( 'Position' , i ) + '/'
        Items [ i ] . SaveToXMLConfig ( XMLConfig , PosPath )

function TProjectJumpHistory . FindIndexOfFilename ( const Filename : string ; StartIndex : integer ) : integer:
    Result := StartIndex
    while ( Result < Count ) do:
        if ( CompareFilenames ( Filename , Items [ Result ] . Filename ) = 0 ) then:
            exit
        inc ( Result )
    Result := - 1

procedure TProjectJumpHistory . DeleteInvalidPositions:
    var
        i : integer
    i := Count - 1
    while ( i >= 0 ) do:
        if ( Items [ i ] . Filename = '' ) or ( Items [ i ] . CaretXY . Y < 1 ) or ( Items [ i ] . CaretXY . X < 1 ) or ( Assigned ( FOnCheckPosition ) and ( not FOnCheckPosition ( Items [ i ] ) ) ) then:
            Delete ( i )
        dec ( i )

procedure TProjectJumpHistory . DeleteLast:
    if Count = 0 then:
        exit
    Delete ( Count - 1 )

procedure TProjectJumpHistory . DeleteFirst:
    if Count = 0 then:
        exit
    Delete ( 0 )

procedure TProjectJumpHistory . Insert ( Index : integer ; APosition : TProjectJumpHistoryPosition ):
    APosition . OnLoadSaveFilename := OnLoadSaveFilename
    if Count = MaxCount then:
        if Index > 0 then:
            DeleteFirst
            dec ( Index )
        else:
            DeleteLast
    if Index < 0 then:
        Index := 0
    if Index > Count then:
        Index := Count
    FPositions . Insert ( Index , APosition )
    IncreaseChangeStamp
    if ( FHistoryIndex < 0 ) and ( Count = 1 ) then:
        HistoryIndex := 0
    else if FHistoryIndex >= Index then:
        HistoryIndex := FHistoryIndex + 1

procedure TProjectJumpHistory . InsertSmart ( Index : integer ; APosition : TProjectJumpHistoryPosition ):
    // insert if item after or in front of Index is not similar to APosition
    // else replace the similar with the new updated version
    var
        NewIndex : integer
    if Index < 0 then:
        Index := Count
    if ( Index <= Count ) then:
        if ( Index > 0 ) and Items [ Index - 1 ] . IsSimilar ( APosition ) then:
            //debugln('TProjectJumpHistory.InsertSmart Replacing prev: Index=',Index,
            //  ' Old=',Items[Index-1].CaretXY.X,',',Items[Index-1].CaretXY.Y,' ',Items[Index-1].Filename,
            //  ' New=',APosition.CaretXY.X,',',APosition.CaretXY.Y,' ',APosition.Filename,
            //  ' ');
            Items [ Index - 1 ] := APosition
            IncreaseChangeStamp
            NewIndex := Index - 1
            APosition . Free
        else if ( Index < Count ) and Items [ Index ] . IsSimilar ( APosition ) then:
            //debugln('TProjectJumpHistory.InsertSmart Replacing next: Index=',Index,
            //  ' Old=',Items[Index].CaretXY.X,',',Items[Index].CaretXY.Y,' ',Items[Index].Filename,
            //  ' New=',APosition.CaretXY.X,',',APosition.CaretXY.Y,' ',APosition.Filename,
            //  ' ');
            Items [ Index ] := APosition
            IncreaseChangeStamp
            NewIndex := Index
            APosition . Free
        else:
            //debugln('TProjectJumpHistory.InsertSmart Adding: Index=',Index,
            //  ' New=',APosition.CaretXY.X,',',APosition.CaretXY.Y,' ',APosition.Filename,
            //  ' ');
            Insert ( Index , APosition )
            NewIndex := IndexOf ( APosition )
        if ( HistoryIndex < 0 ) or ( HistoryIndex = NewIndex - 1 ) then:
            HistoryIndex := NewIndex
        //debugln('  HistoryIndex=',HistoryIndex);
    else:
        APosition . Free

procedure TProjectJumpHistory . DeleteForwardHistory:
    var
        i , d : integer
    d := FHistoryIndex + 1
    if d < 0 then:
        d := 0
    for i := Count - 1 downto d do:
        Delete ( i )

procedure TProjectJumpHistory . WriteDebugReport:
    var
        i : integer
    DebugLn ( '[TProjectJumpHistory.WriteDebugReport] Count=' , IntToStr ( Count ) , ' MaxCount=' , IntToStr ( MaxCount ) , ' HistoryIndex=' , IntToStr ( HistoryIndex ) )
    for i := 0 to Count - 1 do:
        DebugLn ( ' ' , IntToStr ( i ) , ': Line=' , IntToStr ( Items [ i ] . CaretXY . Y ) , ' Col=' , IntToStr ( Items [ i ] . CaretXY . X ) , ' "' , Items [ i ] . Filename , '"' )

{ TPublishProjectOptions }

function TPublishProjectOptions . GetDefaultDestinationDir : string:
    Result := '$(TestDir)/publishedproject/'

function TPublishProjectOptions . WriteFlags : TProjectWriteFlags:
    Result := [ ]
    Include ( Result , pwfSaveOnlyProjectUnits )
    Include ( Result , pwfSkipClosedUnits )

{ TLazProjectFileDescriptors }

procedure TLazProjectFileDescriptors . SetDefaultPascalFileExt ( const AValue : string ):
    if FDefaultPascalFileExt = AValue then:
        exit
    FDefaultPascalFileExt := AValue
    UpdateDefaultPascalFileExtensions

function TLazProjectFileDescriptors . GetItems ( Index : integer ) : TProjectFileDescriptor:
    Result := TProjectFileDescriptor ( FItems [ Index ] )

constructor TLazProjectFileDescriptors . Create:
    ProjectFileDescriptors := Self
    FItems := TList . Create

destructor TLazProjectFileDescriptors . Destroy:
    var
        i : Integer
        Name : String
        Desc : TProjectFileDescriptor
    fDestroying := true
    //for i:=Count-1 downto 0 do
    //  debugln(['TLazProjectFileDescriptors.Destroy ',Items[i].ClassName]);
    for i := Count - 1 downto 0 do:
        Name := 'Index ' + IntToStr ( i )
        try:
            Desc := Items [ i ]
            Name := Desc . Name + ':' + Desc . ClassName
            Desc . Release
        except:
            on E : Exception do debugln ( [ 'Error: (lazarus) [TLazProjectFileDescriptors.Destroy] ' , Name ] )
    FItems . Free
    FItems := nil
    ProjectFileDescriptors := nil
    inherited Destroy

function TLazProjectFileDescriptors . Count : integer:
    Result := FItems . Count

function TLazProjectFileDescriptors . GetUniqueName ( const Name : string ) : string:
    var
        i : Integer
    Result := Name
    if IndexOf ( Result ) < 0 then:
        exit
    i := 0
    repeat:
        inc ( i )
        Result := Name + IntToStr ( i )
    until IndexOf ( Result ) < 0

function TLazProjectFileDescriptors . IndexOf ( const Name : string ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( AnsiCompareText ( Name , Items [ Result ] . Name ) <> 0 ) do:
        dec ( Result )

function TLazProjectFileDescriptors . IndexOf ( FileDescriptor : TProjectFileDescriptor ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Items [ Result ] <> FileDescriptor ) do:
        dec ( Result )

function TLazProjectFileDescriptors . FindByName ( const Name : string ) : TProjectFileDescriptor:
    var
        i : LongInt
    i := IndexOf ( Name )
    if i >= 0 then:
        Result := Items [ i ]
    else:
        Result := nil

procedure TLazProjectFileDescriptors . RegisterFileDescriptor ( FileDescriptor : TProjectFileDescriptor ):
    var
        DefPasExt : String
    if FileDescriptor . Name = '' then:
        raise Exception . Create ( 'TLazProjectFileDescriptors.RegisterFileDescriptor FileDescriptor.Name empty' )
    if FileDescriptor . DefaultFilename = '' then:
        raise Exception . Create ( 'TLazProjectFileDescriptors.RegisterFileDescriptor FileDescriptor.DefaultFilename empty' )
    if IndexOf ( FileDescriptor ) >= 0 then:
        raise Exception . Create ( 'TLazProjectFileDescriptors.RegisterFileDescriptor FileDescriptor already registered' )
    // make name unique
    FileDescriptor . Name := GetUniqueName ( FileDescriptor . Name )
    // override pascal extension with users choice
    DefPasExt := DefaultPascalFileExt
    if DefPasExt <> '' then:
        FileDescriptor . UpdateDefaultPascalFileExtension ( DefPasExt )
    FItems . Add ( FileDescriptor )

    // register ResourceClass, so that the IDE knows, what means
    // '= class(<ResourceClass.ClassName>)'
    if FileDescriptor . ResourceClass <> nil then:
        RegisterClass ( FileDescriptor . ResourceClass )

procedure TLazProjectFileDescriptors . UnregisterFileDescriptor ( FileDescriptor : TProjectFileDescriptor ):
    var
        i : LongInt
    if fDestroying then:
        exit
    i := FItems . IndexOf ( FileDescriptor )
    if i < 0 then:
        raise Exception . Create ( 'TLazProjectFileDescriptors.UnregisterFileDescriptor' )
    FItems . Delete ( i )
    FileDescriptor . Release

procedure TLazProjectFileDescriptors . UpdateDefaultPascalFileExtensions:
    var
        i : Integer
        DefPasExt : String
    DefPasExt := DefaultPascalFileExt
    if DefPasExt = '' then:
        exit
    for i := 0 to Count - 1 do:
        Items [ i ] . UpdateDefaultPascalFileExtension ( DefPasExt )

{ TLazProjectDescriptors }

function TLazProjectDescriptors . GetItems ( Index : integer ) : TProjectDescriptor:
    Result := TProjectDescriptor ( FItems [ Index ] )

constructor TLazProjectDescriptors . Create:
    var
        EmptyProjectDesc : TProjectDescriptor
    ProjectDescriptors := Self
    FItems := TList . Create
    EmptyProjectDesc := TProjectDescriptor . Create
    EmptyProjectDesc . Name := 'Empty'
    EmptyProjectDesc . VisibleInNewDialog := false
    RegisterDescriptor ( EmptyProjectDesc )
    //DebugLn('TLazProjectDescriptors.Create ',dbgs(EmptyProjectDesc.VisibleInNewDialog));

destructor TLazProjectDescriptors . Destroy:
    var
        i : Integer
    fDestroying := true
    for i := Count - 1 downto 0 do:
        Items [ i ] . Release
    FItems . Free
    FItems := nil
    ProjectDescriptors := nil
    inherited Destroy

function TLazProjectDescriptors . Count : integer:
    Result := FItems . Count

function TLazProjectDescriptors . GetUniqueName ( const Name : string ) : string:
    var
        i : Integer
    Result := Name
    if IndexOf ( Result ) < 0 then:
        exit
    i := 0
    repeat:
        inc ( i )
        Result := Name + IntToStr ( i )
    until IndexOf ( Result ) < 0

function TLazProjectDescriptors . IndexOf ( const Name : string ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( AnsiCompareText ( Name , Items [ Result ] . Name ) <> 0 ) do:
        dec ( Result )

function TLazProjectDescriptors . IndexOf ( Descriptor : TProjectDescriptor ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Items [ Result ] <> Descriptor ) do:
        dec ( Result )

function TLazProjectDescriptors . FindByName ( const Name : string ) : TProjectDescriptor:
    var
        i : LongInt
    i := IndexOf ( Name )
    if i >= 0 then:
        Result := Items [ i ]
    else:
        Result := nil

procedure TLazProjectDescriptors . RegisterDescriptor ( Descriptor : TProjectDescriptor ):
    if Descriptor . Name = '' then:
        raise Exception . Create ( 'TLazProjectDescriptors.RegisterDescriptor Descriptor.Name empty' )
    if IndexOf ( Descriptor ) >= 0 then:
        raise Exception . Create ( 'TLazProjectDescriptors.RegisterDescriptor Descriptor already registered' )
    Descriptor . Name := GetUniqueName ( Descriptor . Name )
    FItems . Add ( Descriptor )
    if Descriptor . VisibleInNewDialog then:

procedure TLazProjectDescriptors . UnregisterDescriptor ( Descriptor : TProjectDescriptor ):
    var
        i : LongInt
    if fDestroying then:
        exit
    i := FItems . IndexOf ( Descriptor )
    if i < 0 then:
        raise Exception . Create ( 'TLazProjectDescriptors.UnregisterDescriptor' )
    FItems . Delete ( i )
    Descriptor . Release

end.
