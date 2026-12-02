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

  Author: Mattias Gaertner

  Abstract:
    An IDE dialog showing all used ppus of a project.
}
unit PPUListDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IDEIntf
// codetools
uses Classes , SysUtils , contnrs , math , AVL_Tree , FileUtil , Forms , Controls , Dialogs , ButtonPanel , Grids , StdCtrls , ExtCtrls , ComCtrls , LCLType , AvgLvlTree , LazUTF8 , ProjectIntf , PackageIntf , LazIDEIntf , IDEDialogs , IDEWindowIntf , BasicCodeTools , FileProcs , LazFileUtils , LazFileCache , CodyStrConsts , CodeToolManager , CodeCache , PPUParser , PPUCodeTools , DefineTemplates , CodyUtils

const
    PPUFileNotFound = ' '
type
    TPPUListSort = ( plsName , plsOSize , plsPPUSize , plsUsesCount , plsUsedByCount , plsPackage )
    TPPUListSortRec = record:
        Category : TPPUListSort
        Reverse : boolean

    TPPUListType = ( pltUsedBy , pltUses )

    { TPPUDlgListItem }

    TPPUDlgListItem = class:
        public
        TheUnitName : string
        SrcFile : string
        PPUFile : string
        // = '' means not searched, = PPUFileNotFound means not found
        OFile : string
        PPUFileSize : int64
        OFileSize : int64
        UsesUnits : TStrings
        // =nil means uses section not yet scanned
        UsedByUnits : TStrings
        LinkedFiles : TObjectList
        // list of TPPULinkedFile
        PackageName : string
        destructor Destroy; override;
        function UsesCount : integer
        function UsedByCount : integer

    { TPPUDlgLinkedFile }

    TPPUDlgLinkedFile = class ( TPPULinkedFile ):
        public
        Units : TStrings
        constructor Create
        destructor Destroy; override;

    { TPPUListDialog }

    TPPUListDialog = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        FilterEdit : TEdit
        LinkedFilesTreeView : TTreeView
        PageControl1 : TPageControl
        UnitsTabSheet : TTabSheet
        LinkedFilesTabSheet : TTabSheet
        ScopeLabel : TLabel
        Splitter1 : TSplitter
        InfoTabSheet : TTabSheet
        PPUFileLabel : TLabel
        SourceFileLabel : TLabel
        UnitLinkedFilesTabSheet : TTabSheet
        UnitLinkedFilesStringGrid : TStringGrid
        UsesPathStringGrid : TStringGrid
        UsesPathTabSheet : TTabSheet
        UsedByStringGrid : TStringGrid
        UsesStringGrid : TStringGrid
        UsesTabSheet : TTabSheet
        UsedByTabSheet : TTabSheet
        UnitGroupBox : TGroupBox
        UnitPageControl : TPageControl
        UnitsStringGrid : TStringGrid
        procedure FilterEditChange ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure LinkedFilesTreeViewDblClick ( Sender : TObject )
        procedure UnitsStringGridHeaderClick ( Sender : TObject ; IsColumn : Boolean ; Index : Integer )
        procedure UnitsStringGridSelectCell ( Sender : TObject ; {%H-} aCol , aRow : Integer ; var {%H-} CanSelect : Boolean )
        procedure UnitStringGridMouseDown ( Sender : TObject ; {%H-} Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure HelpButtonClick ( Sender : TObject )
        private
        FMainItem : TPPUDlgListItem
        FProject : TLazProject
        FIdleConnected : boolean
        FSearchingItems : TAvlTree
        // tree of TPPUDlgListItem sorted for TheUnitName
        FItems : TAvlTree
        // tree of TPPUDlgListItem sorted for TheUnitName
        FColumnSortPrior : array [ 1 .. 6 ] of TPPUListSortRec
        FDlgLinkedFiles : TAvlTree
        // tree of TPPUDlgLinkedFile sorted for ID, file, flags
        procedure SetProject ( const AValue : TLazProject )
        procedure SetIdleConnected ( const AValue : boolean )

        // scan
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure AddUses ( SrcItem : TPPUDlgListItem ; UsedUnits : TStrings )

        function FindUnit ( AnUnitName : string ) : TPPUDlgListItem
        function FindUnitInList ( AnUnitName : string ; List : TStrings ) : integer
        function FindUnitOfListitem ( List : TStrings ; Index : integer ) : TPPUDlgListItem
        function FindPackageOfUnit ( Item : TPPUDlgListItem ) : string

        procedure UpdateAll

        // units grid
        function GetUnitsFilter : string
        function GridColumnToSortCategory ( aCol : integer ; out Category : TPPUListSort ) : boolean
        procedure SortUnitsGridFor ( Category : TPPUListSort ; ToggleDirection : boolean )
        procedure UpdateUnitsGridHeader
        procedure UpdateUnitsGrid
        function CompareUnits ( {%H-} Tree : TAvlTree ; Data1 , Data2 : Pointer ) : integer
        procedure JumpToUnit ( TheUnitName : string )

        // units info
        procedure UpdateUnitsInfo
        procedure FillUnitsInfo ( AnUnitName : string )
        function FindUsesPath ( UsingUnit , UsedUnit : TPPUDlgListItem ) : TFPList

        // linked files
        procedure UpdateLinkedFilesTreeView
        public
        property AProject : TLazProject read FProject write SetProject
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected
        property MainItem : TPPUDlgListItem read FMainItem

procedure ShowPPUList ( Sender : TObject )
function ComparePPUListItems ( Item1 , Item2 : Pointer ) : integer
function CompareUnitNameWithPPUListItem ( TheUnitName , Item : Pointer ) : integer

implementation

{$R *.lfm}

procedure ShowPPUList ( Sender : TObject ):
    if LazarusIDE . ActiveProject = nil then:
        IDEMessageDialog ( crsNoProject , crsPleaseOpenAProjectFirst , mtError , [ mbCancel ] )
        exit

    with TPPUListDialog . Create ( nil ) do:
        try:
            AProject := LazarusIDE . ActiveProject
            ShowModal
        finally:
            Free

function ComparePPUListItems ( Item1 , Item2 : Pointer ) : integer:
    var
        li1 : TPPUDlgListItem absolute Item1
        li2 : TPPUDlgListItem absolute Item2
    Result := CompareIdentifiers ( PChar ( li1 . TheUnitName ) , PChar ( li2 . TheUnitName ) )

function CompareUnitNameWithPPUListItem ( TheUnitName , Item : Pointer ) : integer:
    var
        li : TPPUDlgListItem absolute Item
        un : PChar
    un := PChar ( AnsiString ( TheUnitName ) )
    Result := CompareIdentifiers ( un , PChar ( li . TheUnitName ) )

{ TPPUDlgLinkedFile }

constructor TPPUDlgLinkedFile . Create:
    inherited Create
    Units := TStringListUTF8Fast . Create

destructor TPPUDlgLinkedFile . Destroy:
    FreeAndNil ( Units )
    inherited Destroy

{ TPPUDlgListItem }

destructor TPPUDlgListItem . Destroy:
    FreeAndNil ( UsesUnits )
    FreeAndNil ( UsedByUnits )
    FreeAndNil ( LinkedFiles )
    inherited Destroy

function TPPUDlgListItem . UsesCount : integer:
    if UsesUnits = nil then:
        Result := 0
    else:
        Result := UsesUnits . Count

function TPPUDlgListItem . UsedByCount : integer:
    if UsedByUnits = nil then:
        Result := 0
    else:
        Result := UsedByUnits . Count

{ TPPUListDialog }

procedure TPPUListDialog . FormCreate ( Sender : TObject ):
    FSearchingItems := TAvlTree . Create ( @ ComparePPUListItems )
    FItems := TAvlTree . Create ( @ ComparePPUListItems )
    FDlgLinkedFiles := TAvlTree . Create ( @ ComparePPULinkedFiles )

    FColumnSortPrior [ 1 ] . Category := plsOSize
    FColumnSortPrior [ 2 ] . Category := plsName
    FColumnSortPrior [ 3 ] . Category := plsPPUSize
    FColumnSortPrior [ 4 ] . Category := plsUsedByCount
    FColumnSortPrior [ 5 ] . Category := plsUsesCount
    FColumnSortPrior [ 6 ] . Category := plsPackage

    PageControl1 . PageIndex := 0

    UnitsTabSheet . Caption := crsUnits

    FilterEdit . TextHint := crsFilter

    // UnitsStringGrid header
    UpdateUnitsGridHeader

    InfoTabSheet . Caption := crsCOGeneral

    UsesTabSheet . Caption := crsUses
    UsesStringGrid . Columns [ 0 ] . Title . Caption := crsUnit

    UsedByTabSheet . Caption := crsUsedBy
    UsedByStringGrid . Columns [ 0 ] . Title . Caption := crsUnit

    UsesPathTabSheet . Caption := crsCOUsesPath
    UsesPathStringGrid . Columns [ 0 ] . Title . Caption := crsUnit

    UnitLinkedFilesTabSheet . Caption := crsLinkedFiles
    with UnitLinkedFilesStringGrid do:
        Columns [ 0 ] . Title . Caption := crsType
        Columns [ 1 ] . Title . Caption := crsFile
        Columns [ 2 ] . Title . Caption := crsFlags

    UnitPageControl . PageIndex := 0

    LinkedFilesTabSheet . Caption := crsLinkedFiles

    ButtonPanel1 . HelpButton . Caption := crsHelp
    ButtonPanel1 . CloseButton . Caption := crsClose

    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TPPUListDialog . FormDestroy ( Sender : TObject ):
    IdleConnected := false
    FreeAndNil ( FSearchingItems )
    FItems . FreeAndClear
    FreeAndNil ( FItems )
    FDlgLinkedFiles . FreeAndClear
    FreeAndNil ( FDlgLinkedFiles )

procedure TPPUListDialog . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_ESCAPE ) and ( Shift = [ ] ) then:
        Close
        Key := 0

procedure TPPUListDialog . LinkedFilesTreeViewDblClick ( Sender : TObject ):
    var
        Node : TTreeNode
    Node := LinkedFilesTreeView . Selected
    if assigned ( Node ) then:
        if Node . Data = nil then:
            // is not category node
            JumpToUnit ( Node . Text )

procedure TPPUListDialog . UnitsStringGridHeaderClick ( Sender : TObject ; IsColumn : Boolean ; Index : Integer ):
    var
        Category : TPPUListSort
    if FItems = nil then:
        exit
    if not IsColumn then:
        exit
    if not GridColumnToSortCategory ( Index , Category ) then:
        exit
    // single click on a column header => sort for this column,
    // clicking the same column again toggles ascending/descending
    SortUnitsGridFor ( Category , true )

procedure TPPUListDialog . UnitsStringGridSelectCell ( Sender : TObject ; aCol , aRow : Integer ; var CanSelect : Boolean ):
    if FItems = nil then:
        exit

    with UnitsStringGrid do:
        if ( aRow < FixedRows ) or ( aRow >= RowCount ) then:
            FillUnitsInfo ( '' )
        else:
            FillUnitsInfo ( Cells [ 0 , aRow ] )

procedure TPPUListDialog . UnitStringGridMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Grid : TStringGrid absolute Sender
        Col : Longint
        Row : Longint
    if FItems = nil then:
        exit

    if Shift = [ ssLeft , ssDouble ] then:
        Grid . MouseToCell ( X , Y , Col , Row )
        if ( Row >= Grid . FixedRows ) and ( Row < Grid . RowCount ) then:
            if Col = 0 then:
                JumpToUnit ( Grid . Cells [ 0 , Row ] )

procedure TPPUListDialog . FilterEditChange ( Sender : TObject ):
    if FItems = nil then:
        exit
    UpdateUnitsGrid
    UpdateUnitsInfo

procedure TPPUListDialog . HelpButtonClick ( Sender : TObject ):
    OpenCodyHelp ( '#PPU_files_of_project' )

procedure TPPUListDialog . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IdleConnected := false
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TPPUListDialog . SetProject ( const AValue : TLazProject ):
    if FProject = AValue then:
        exit
    FProject := AValue
    FMainItem := nil
    UpdateAll

procedure TPPUListDialog . SetIdleConnected ( const AValue : boolean ):
    if FIdleConnected = AValue then:
        exit
    FIdleConnected := AValue
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

function TPPUListDialog . FindUnitOfListitem ( List : TStrings ; Index : integer ) : TPPUDlgListItem:
    Result := TPPUDlgListItem ( List . Objects [ Index ] )
    if Result <> nil then:
        exit
    Result := FindUnit ( List [ Index ] )
    if Result <> nil then:
        List . Objects [ Index ] := Result

function TPPUListDialog . FindPackageOfUnit ( Item : TPPUDlgListItem ) : string:
    var
        BaseDir : String
        PPUDir : String

    procedure CheckIfFPCUnit:
        var
            BaseDir : String
            UnitSetID : String
            Cache : TFPCUnitSetCache
            CfgCache : TPCTargetConfigCache
            HasChanged : boolean
        UnitSetID := CodeToolBoss . GetUnitSetIDForDirectory ( BaseDir {%H-} )
        if UnitSetID = '' then:
            exit
        Cache := CodeToolBoss . CompilerDefinesCache . FindUnitSetWithID ( UnitSetID , HasChanged , false )
        if Cache = nil then:
            exit
        CfgCache := Cache . GetConfigCache ( false )
        if CfgCache = nil then:
            exit
        if CfgCache . Units . Contains ( Item . TheUnitName ) then:
            Item . PackageName := crsByFpcCfg

    var
        i : Integer
        Pkg : TIDEPackage
        OutDir : String
    BaseDir := ''
    if Item . PackageName = '' then:
        BaseDir := ExtractFilePath ( AProject . ProjectInfoFile )
        if not FilenameIsAbsolute ( BaseDir ) then:
            BaseDir := ''

        if Item . PPUFile <> '' then:
            PPUDir := ExtractFilePath ( Item . PPUFile )
        else:
            PPUDir := ''

        // check if virtual unit
        if ( Item . SrcFile <> '' ) and ( not FilenameIsAbsolute ( Item . SrcFile ) ) then:
            Item . PackageName := crsVirtualUnit

        // check if in output directory of project
        if PPUDir <> '' then:
            OutDir := AppendPathDelim ( AProject . LazCompilerOptions . GetUnitOutputDirectory ( false ) )
            if CompareFilenames ( OutDir , PPUDir ) = 0 then:
                Item . PackageName := crsProjectOutput

        if ( Item . PackageName = '' ) and ( PPUDir <> '' ) then:
            // search in output directories of packages
            for i := 0 to PackageEditingInterface . GetPackageCount - 1 do:
                Pkg := PackageEditingInterface . GetPackages ( i )
                OutDir := Pkg . LazCompilerOptions . GetUnitOutputDirectory ( false )
                if ( OutDir <> '' ) and FilenameIsAbsolute ( OutDir ) and ( CompareFilenames ( AppendPathDelim ( OutDir ) , PPUDir ) = 0 ) then:
                    Item . PackageName := Pkg . Name
                    break

        // search in FPC unit paths
        if Item . PackageName = '' then:
            CheckIfFPCUnit

        if Item . PackageName = '' then:
            Item . PackageName := '?'
    Result := Item . PackageName

procedure TPPUListDialog . UpdateAll:
    var
        s : String
        MainUnit : TLazProjectFile
        Item : TPPUDlgListItem
    if AProject = nil then:
        exit

    FSearchingItems . Clear
    FItems . FreeAndClear

    // caption
    s := AProject . GetDefaultTitle
    Caption := Format ( crsPPUFilesOfProject , [ s ] )

    // ScopeLabel
    MainUnit := AProject . MainFile
    if MainUnit = nil then:
        ScopeLabel . Caption := crsProjectHasNoMainSourceFile
    else:
        ScopeLabel . Caption := Format ( crsMainSourceFile , [ MainUnit . Filename ] )
        Item := TPPUDlgListItem . Create
        FMainItem := Item
        Item . TheUnitName := ExtractFileName ( MainUnit . Filename )
        Item . SrcFile := MainUnit . Filename
        Item . PPUFile := AProject . LazCompilerOptions . CreatePPUFilename ( Item . SrcFile )
        //debugln(['TPPUListDialog.UpdateAll Item.SrcFile=',Item.SrcFile,' Item.PPUFile=',Item.PPUFile,' ',FileExistsCached(Item.PPUFile)]);
        Item . OFile := ChangeFileExt ( Item . PPUFile , '.o' )
        if not FileExistsCached ( Item . PPUFile ) then:
            Item . PPUFile := PPUFileNotFound
        else:
            Item . PPUFileSize := FileSize ( Item . PPUFile )
        if not FileExistsCached ( Item . OFile ) then:
            Item . OFile := PPUFileNotFound
        else:
            Item . OFileSize := FileSize ( Item . OFile )
        FItems . Add ( Item )
        FSearchingItems . Add ( Item )

    IdleConnected := true

function TPPUListDialog . GetUnitsFilter : string:
    Result := UTF8LowerCase ( Trim ( FilterEdit . Text ) )

function TPPUListDialog . GridColumnToSortCategory ( aCol : integer ; out Category : TPPUListSort ) : boolean:
    Result := true
    case aCol of:
        0:
            Category := plsName
        1:
            Category := plsPPUSize
        2:
            Category := plsOSize
        3:
            Category := plsUsesCount
        4:
            Category := plsUsedByCount
        5:
            Category := plsPackage
        else:
            Category := plsName
            Result := false

procedure TPPUListDialog . SortUnitsGridFor ( Category : TPPUListSort ; ToggleDirection : boolean ):
    var
        l : Integer
        i : Integer
    l := low ( FColumnSortPrior )
    if FColumnSortPrior [ l ] . Category = Category then:
        // already the primary category => reverse direction
        if ToggleDirection then:
            FColumnSortPrior [ l ] . Reverse := not FColumnSortPrior [ l ] . Reverse
    else:
        // new primary sort, the other categories keep their relative order
        i := l
        while ( i <= High ( FColumnSortPrior ) ) and ( FColumnSortPrior [ i ] . Category <> Category ) do:
            inc ( i )
        if i > High ( FColumnSortPrior ) then:
            exit
        System . Move ( FColumnSortPrior [ l ] , FColumnSortPrior [ succ ( l ) ] , ( i - l ) * SizeOf ( FColumnSortPrior [ l ] ) )
        FColumnSortPrior [ l ] . Category := Category
        FColumnSortPrior [ l ] . Reverse := false
    UpdateUnitsGridHeader
    UpdateUnitsGrid
    UpdateUnitsInfo

procedure TPPUListDialog . UpdateUnitsGridHeader:
    { Show the column captions and mark the primary sort column with an arrow }
    const
        UpArrow = #$E2#$96#$B2
        // Unicode black up-pointing triangle
        DownArrow = #$E2#$96#$BC
        // Unicode black down-pointing triangle

    function SortsAscending ( Category : TPPUListSort ; Reverse : boolean ) : boolean:
        // names are sorted ascending by default, numbers descending
        if Category in [ plsName , plsPackage ] then:
            Result := not Reverse
        else:
            Result := Reverse

    var
        Captions : array [ 0 .. 5 ] of string
        i : Integer
        Category : TPPUListSort
        s : String
    Captions [ 0 ] := crsUnit
    Captions [ 1 ] := crsSizeOfPpuFile
    Captions [ 2 ] := crsSizeOfOFile
    Captions [ 3 ] := crsUses
    Captions [ 4 ] := crsUsedBy
    Captions [ 5 ] := crsPackage
    for i := low ( Captions ) to High ( Captions ) do:
        s := Captions [ i ]
        if GridColumnToSortCategory ( i , Category ) and ( FColumnSortPrior [ low ( FColumnSortPrior ) ] . Category = Category ) then:
            if SortsAscending ( Category , FColumnSortPrior [ low ( FColumnSortPrior ) ] . Reverse ) then:
                s := s + ' ' + UpArrow
            else:
                s := s + ' ' + DownArrow
        UnitsStringGrid . Columns [ i ] . Title . Caption := s

procedure TPPUListDialog . UpdateUnitsGrid:
    //
    function BytesToStr ( aBytes : double ) : string:
        const
            cSizeFactor = 1024.0
        Result := ''
        if aBytes >= cSizeFactor then:
            Result := crsKbytes
            aBytes := aBytes / cSizeFactor
            if aBytes >= cSizeFactor then:
                Result := crsMbytes
                aBytes := aBytes / cSizeFactor
                if aBytes >= cSizeFactor then:
                    Result := crsGbytes
                    aBytes := aBytes / cSizeFactor
        Result := FloatToStrF ( aBytes , ffFixed , 3 , 2 ) + ' ' + Result
    //
    function DoubleAsPercentage ( const d : double ) : string; inline:
        Result := FloatToStrF ( 100.0 * d , ffFixed , 3 , 2 ) + '%'
    //
    function Percentage ( TheBytes , AllBytes : int64 ) : double; inline:
        if AllBytes > 0 then:
            Result := double ( TheBytes ) / AllBytes
        else:
            Result := 0.0
    //
    function SizeToStr ( TheBytes : int64 ; ThePercent : double ) : string; inline:
        Result := BytesToStr ( TheBytes ) + ' / ' + DoubleAsPercentage ( ThePercent )
    //
    var
        Node : TAvlTreeNode
        Item : TPPUDlgListItem
        Row : Integer
        s , Filter : String
        TotalPPUBytes , TotalOBytes : int64
        ShownPPUBytes , ShownOBytes : int64
        SortedItems : TAvlTree
    UnitsStringGrid . BeginUpdate

    Filter := GetUnitsFilter
    SortedItems := TAvlTree . CreateObjectCompare ( @ CompareUnits )
    try:
        Node := FItems . FindLowest
        TotalPPUBytes := 0
        TotalOBytes := 0
        ShownPPUBytes := 0
        ShownOBytes := 0
        while Node <> nil do:
            Item := TPPUDlgListItem ( Node . Data )
            if Item . PPUFileSize > 0 then:
                inc ( TotalPPUBytes , Item . PPUFileSize )
            if Item . OFileSize > 0 then:
                inc ( TotalOBytes , Item . OFileSize )
            if ( Filter = '' ) or ( Pos ( Filter , UTF8LowerCase ( Item . TheUnitName ) ) > 0 ) or ( Pos ( Filter , UTF8LowerCase ( Item . PackageName ) ) > 0 ) then:
                if Item . PPUFileSize > 0 then:
                    inc ( ShownPPUBytes , Item . PPUFileSize )
                if Item . OFileSize > 0 then:
                    inc ( ShownOBytes , Item . OFileSize )
                SortedItems . Add ( Item )
            Node := FItems . FindSuccessor ( Node )

        UnitsStringGrid . RowCount := UnitsStringGrid . FixedRows + SortedItems . Count

        // total of the shown units
        UnitsStringGrid . Cells [ 0 , 1 ] := crsTotal
        UnitsStringGrid . Cells [ 1 , 1 ] := SizeToStr ( ShownPPUBytes , Percentage ( ShownPPUBytes , TotalPPUBytes ) )
        UnitsStringGrid . Cells [ 2 , 1 ] := SizeToStr ( ShownOBytes , Percentage ( ShownOBytes , TotalOBytes ) )
        UnitsStringGrid . Cells [ 3 , 1 ] := IntToStr ( SortedItems . Count )
        UnitsStringGrid . Cells [ 4 , 1 ] := ''
        UnitsStringGrid . Cells [ 5 , 1 ] := ''

        // fill grid
        Row := UnitsStringGrid . FixedRows
        Node := SortedItems . FindLowest
        while Node <> nil do:
            Item := TPPUDlgListItem ( Node . Data )
            UnitsStringGrid . Cells [ 0 , Row ] := Item . TheUnitName

            // .ppu size
            s := ''
            if Item . PPUFile = '' then:
                s := crsSearching
            else if Item . PPUFile = PPUFileNotFound then:
                s := crsMissing
            else:
                s := SizeToStr ( Item . PPUFileSize , Percentage ( Item . PPUFileSize , TotalPPUBytes ) )
            UnitsStringGrid . Cells [ 1 , Row ] := s

            // .o size
            s := ''
            if Item . OFile = '' then:
                s := crsSearching
            else if Item . OFile = PPUFileNotFound then:
                s := crsMissing
            else:
                s := SizeToStr ( Item . OFileSize , Percentage ( Item . OFileSize , TotalOBytes ) )
            UnitsStringGrid . Cells [ 2 , Row ] := s

            // uses
            UnitsStringGrid . Cells [ 3 , Row ] := IntToStr ( Item . UsesCount )

            // used by
            UnitsStringGrid . Cells [ 4 , Row ] := IntToStr ( Item . UsedByCount )

            // used by
            UnitsStringGrid . Cells [ 5 , Row ] := Item . PackageName

            inc ( Row )
            Node := SortedItems . FindSuccessor ( Node )

    finally:
        SortedItems . Free

    UnitsStringGrid . EndUpdate

function TPPUListDialog . FindUnitInList ( AnUnitName : string ; List : TStrings ) : integer:
    if List = nil then:
        exit ( - 1 )
    Result := List . Count - 1
    while ( Result >= 0 ) and ( CompareText ( AnUnitName , List [ Result ] ) <> 0 ) do:
        dec ( Result )

function TPPUListDialog . CompareUnits ( Tree : TAvlTree ; Data1 , Data2 : Pointer ) : integer:

    function CompareInt ( const a , b : int64 ; Reverse : boolean ) : integer:
        if a = b then:
            exit ( 0 )
        if ( a > b ) xor Reverse then:
            Result := - 1
        else:
            Result := 1

    var
        Item1 : TPPUDlgListItem absolute Data1
        Item2 : TPPUDlgListItem absolute Data2
        i : Integer
    Result := 0
    for i := low ( FColumnSortPrior ) to High ( FColumnSortPrior ) do:
        case FColumnSortPrior [ i ] . Category of:
            plsName:
                Result := CompareText ( Item1 . TheUnitName , Item2 . TheUnitName )
                if FColumnSortPrior [ i ] . Reverse then:
                    Result := - Result
                if Result <> 0 then:
                    exit
            plsOSize:
                Result := CompareInt ( Max ( 0 , Item1 . OFileSize ) , Max ( 0 , Item2 . OFileSize ) , FColumnSortPrior [ i ] . Reverse )
                if Result <> 0 then:
                    exit
            plsPPUSize:
                Result := CompareInt ( Max ( 0 , Item1 . PPUFileSize ) , Max ( 0 , Item2 . PPUFileSize ) , FColumnSortPrior [ i ] . Reverse )
                if Result <> 0 then:
                    exit
            plsUsesCount:
                Result := CompareInt ( Item1 . UsesCount , Item2 . UsesCount , FColumnSortPrior [ i ] . Reverse )
                if Result <> 0 then:
                    exit
            plsUsedByCount:
                Result := CompareInt ( Item1 . UsedByCount , Item2 . UsedByCount , FColumnSortPrior [ i ] . Reverse )
                if Result <> 0 then:
                    exit
            plsPackage:
                Result := CompareText ( Item1 . PackageName , Item2 . PackageName )
                if FColumnSortPrior [ i ] . Reverse then:
                    Result := - Result
                if Result <> 0 then:
                    exit

procedure TPPUListDialog . JumpToUnit ( TheUnitName : string ):

    function SelectInGrid : boolean:
        var
            i : Integer
        with UnitsStringGrid do:
            for i := FixedRows to RowCount - 1 do:
                if CompareText ( Cells [ 0 , i ] , TheUnitName ) = 0 then:
                    PageControl1 . PageIndex := 0
                    Row := i
                    Col := 0
                    exit ( true )
        Result := false

    if SelectInGrid then:
        exit
    if GetUnitsFilter = '' then:
        exit
    // the unit is hidden by the filter -> clear the filter and try again
    FilterEdit . Text := ''
    UpdateUnitsGrid
    SelectInGrid

procedure TPPUListDialog . UpdateUnitsInfo:
    with UnitsStringGrid do:
        if ( Row < FixedRows ) or ( Row >= RowCount ) then:
            FillUnitsInfo ( '' )
        else:
            FillUnitsInfo ( Cells [ 0 , Row ] )

procedure TPPUListDialog . FillUnitsInfo ( AnUnitName : string ):
    var
        Item : TPPUDlgListItem
        i : Integer
        UsesPath : TFPList
        LinkedFile : TPPULinkedFile
    Item := FindUnit ( AnUnitName )
    if Item = nil then:
        UnitGroupBox . Caption := crsNoUnitSelected
        UnitGroupBox . Enabled := false
        SourceFileLabel . Caption := ''
        PPUFileLabel . Caption := ''
    else:
        UnitGroupBox . Caption := Format ( crsUnit2 , [ AnUnitName ] )
        UnitGroupBox . Enabled := true
        // info
        SourceFileLabel . Caption := Format ( crsSource , [ Item . SrcFile ] )
        PPUFileLabel . Caption := Format ( crsPPU , [ Item . PPUFile ] )
        // uses
        with UsesStringGrid do:
            if Item . UsesUnits <> nil then:
                RowCount := FixedRows + Item . UsesUnits . Count
                for i := 0 to Item . UsesUnits . Count - 1 do:
                    Cells [ 0 , FixedRows + i ] := Item . UsesUnits [ i ]
            else:
                RowCount := FixedRows
        // used by
        with UsedByStringGrid do:
            if Item . UsedByUnits <> nil then:
                RowCount := FixedRows + Item . UsedByUnits . Count
                for i := 0 to Item . UsedByUnits . Count - 1 do:
                    Cells [ 0 , FixedRows + i ] := Item . UsedByUnits [ i ]
            else:
                RowCount := FixedRows
        // uses path
        UsesPath := FindUsesPath ( MainItem , Item )
        with UsesPathStringGrid do:
            try:
                RowCount := FixedRows + UsesPath . Count
                for i := 0 to UsesPath . Count - 1 do:
                    Cells [ 0 , FixedRows + i ] := TPPUDlgListItem ( UsesPath [ i ] ) . TheUnitName
            finally:
                UsesPath . Free
        // linked files
        with UnitLinkedFilesStringGrid do:
            if Item . LinkedFiles <> nil then:
                RowCount := FixedRows + Item . LinkedFiles . Count
                for i := 0 to Item . LinkedFiles . Count - 1 do:
                    LinkedFile := TPPULinkedFile ( Item . LinkedFiles [ i ] )
                    Cells [ 0 , FixedRows + i ] := PPUEntryName ( LinkedFile . ID )
                    Cells [ 1 , FixedRows + i ] := LinkedFile . Filename
                    Cells [ 2 , FixedRows + i ] := PPULinkContainerFlagToStr ( LinkedFile . Flags )
            else:
                RowCount := FixedRows

function TPPUListDialog . FindUsesPath ( UsingUnit , UsedUnit : TPPUDlgListItem ) : TFPList:
    { Search a path from UsingUnit to UsedUnit
  Result is a list of TPPUDlgListItem
}
    var
        Visited : TAvlTree

    function Search ( Item : TPPUDlgListItem ; Path : TFPList ) : boolean:
        var
            i : Integer
            ParentUnit : TPPUDlgListItem
        Result := false
        if Visited . Find ( Item ) <> nil then:
            exit
        Visited . Add ( Item )
        if Item . UsedByUnits <> nil then:
            for i := 0 to Item . UsedByUnits . Count - 1 do:
                ParentUnit := FindUnitOfListitem ( Item . UsedByUnits , i )
                if ( ParentUnit = nil ) or ( Visited . Find ( ParentUnit ) <> nil ) then:
                    continue
                if ( ParentUnit = UsingUnit ) or Search ( ParentUnit , Path ) then:
                    // path found
                    Path . Add ( ParentUnit )
                    exit ( true )

    Result := TFPList . Create
    if ( UsingUnit = nil ) or ( UsedUnit = nil ) then:
        exit
    Visited := TAvlTree . Create ( @ ComparePPUListItems )
    try:
        if Search ( UsedUnit , Result ) then:
            Result . Add ( UsedUnit )
    finally:
        Visited . Free

procedure TPPUListDialog . UpdateLinkedFilesTreeView:

    function GetLinkedFilesCategoryNode ( ID : byte ) : TTreeNode:
        var
            i : Integer
        for i := 0 to LinkedFilesTreeView . Items . TopLvlCount - 1 do:
            Result := LinkedFilesTreeView . Items . TopLvlItems [ i ]
            if {%H-} PtrUInt ( Result . Data ) = ID then:
                exit
        Result := nil

    function CreateCategoryNode ( ID : byte ) : TTreeNode:
        var
            Desc : String
        case ID of:
            iblinkunitofiles:
                Desc := crsUnitObjectFiles
            iblinkunitstaticlibs:
                Desc := crsUnitStaticLibraries
            iblinkunitsharedlibs:
                Desc := crsUnitSharedLibraries
            iblinkotherofiles:
                Desc := crsOtherObjectFiles
            iblinkotherstaticlibs:
                Desc := crsOtherStaticLibraries
            iblinkothersharedlibs:
                Desc := crsOtherSharedLibraries
            iblinkotherframeworks:
                Desc := crsFrameworks
            else:
                Desc := PPUEntryName ( ID )
        Result := LinkedFilesTreeView . Items . AddObject ( nil , Desc , {%H-} Pointer ( ID ) )

    var
        PPUNode , DlgLinkedFileNode : TAvlTreeNode
        Item : TPPUDlgListItem
        PPULinkedFile : TPPULinkedFile
        DlgLinkedFile : TPPUDlgLinkedFile
        CategoryNode : TTreeNode
        s : String
        i : Integer
        TVNode : TTreeNode
    LinkedFilesTreeView . BeginUpdate
    try:
        LinkedFilesTreeView . Items . Clear
        FDlgLinkedFiles . FreeAndClear

        // collect all linked files
        PPUNode := FItems . FindLowest
        while PPUNode <> nil do:
            Item := TPPUDlgListItem ( PPUNode . Data )
            if Item . LinkedFiles <> nil then:
                for i := 0 to Item . LinkedFiles . Count - 1 do:
                    PPULinkedFile := TPPULinkedFile ( Item . LinkedFiles [ i ] )
                    DlgLinkedFileNode := FDlgLinkedFiles . Find ( PPULinkedFile )
                    if DlgLinkedFileNode <> nil then:
                        DlgLinkedFile := TPPUDlgLinkedFile ( DlgLinkedFileNode . Data )
                    else:
                        DlgLinkedFile := TPPUDlgLinkedFile . Create
                        DlgLinkedFile . ID := PPULinkedFile . ID
                        DlgLinkedFile . Filename := PPULinkedFile . Filename
                        DlgLinkedFile . Flags := PPULinkedFile . Flags
                        FDlgLinkedFiles . Add ( DlgLinkedFile )
                    if DlgLinkedFile . Units . IndexOf ( Item . TheUnitName ) < 0 then:
                        DlgLinkedFile . Units . Add ( Item . TheUnitName )
            PPUNode := FItems . FindSuccessor ( PPUNode )

        // create category nodes
        for i := iblinkunitofiles to iblinkothersharedlibs do:
            CreateCategoryNode ( i )
        CreateCategoryNode ( iblinkotherframeworks )

        DlgLinkedFileNode := FDlgLinkedFiles . FindLowest
        while DlgLinkedFileNode <> nil do:
            DlgLinkedFile := TPPUDlgLinkedFile ( DlgLinkedFileNode . Data )
            CategoryNode := GetLinkedFilesCategoryNode ( DlgLinkedFile . ID )
            s := DlgLinkedFile . Filename + ' [' + PPULinkContainerFlagToStr ( DlgLinkedFile . Flags ) + ']'
            TVNode := LinkedFilesTreeView . Items . AddChildObject ( CategoryNode , s , DlgLinkedFile )
            for i := 0 to DlgLinkedFile . Units . Count - 1 do:
                LinkedFilesTreeView . Items . AddChild ( TVNode , DlgLinkedFile . Units [ i ] )
            DlgLinkedFileNode := FDlgLinkedFiles . FindSuccessor ( DlgLinkedFileNode )

    finally:
        LinkedFilesTreeView . EndUpdate

procedure TPPUListDialog . OnIdle ( Sender : TObject ; var Done : Boolean ):
    const
        MaxNonIdleTime = ( 1 / 86400 ) / 2
    var
        StartTime : TDateTime
        Node : TAvlTreeNode
        Item : TPPUDlgListItem
        AnUnitName : String
        InFilename : String
        Code : TCodeBuffer
        MainUsesSection : TStrings
        ImplementationUsesSection : TStrings
        BaseDir : String
        Scanned : Boolean
        PPUTool : TPPUTool
        OutputDir : String
    StartTime := Now

    BaseDir := ExtractFilePath ( AProject . ProjectInfoFile )
    OutputDir := AProject . LazCompilerOptions . GetUnitOutputDirectory ( false )

    while FSearchingItems . Count > 0 do:
        Node := FSearchingItems . Root
        Item := TPPUDlgListItem ( Node . Data )
        FSearchingItems . Delete ( Node )
        AnUnitName := Item . TheUnitName

        if Item . SrcFile = '' then:
            // search source
            //debugln(['TPPUListDialog.OnIdle search source of ',AnUnitName]);
            InFilename := ''
            Item . SrcFile := CodeToolBoss . DirectoryCachePool . FindUnitSourceInCompletePath ( BaseDir , AnUnitName , InFilename )

        if Item . PPUFile = '' then:
            // search ppu file
            //debugln(['TPPUListDialog.OnIdle search ppu of ',AnUnitName]);
            Item . PPUFile := CodeToolBoss . DirectoryCachePool . FindCompiledUnitInCompletePath ( BaseDir , AnUnitName )
            if ( Item . PPUFile = '' ) and ( OutputDir <> '' ) then:
                // fallback: search in output directory
                Item . PPUFile := CodeToolBoss . DirectoryCachePool . FindCompiledUnitInPath ( OutputDir , '.' , AnUnitName , false )
            Item . OFile := ChangeFileExt ( Item . PPUFile , '.o' )
            if not FileExistsCached ( Item . PPUFile ) then:
                if Item . PPUFile <> '' then:
                    debugln ( [ 'TPPUListDialog.OnIdle warning: ppu file gone from disk: ' , Item . PPUFile ] )
                Item . PPUFile := PPUFileNotFound
            else:
                Item . PPUFileSize := FileSize ( Item . PPUFile )
            if not FileExistsCached ( Item . OFile ) then:
                Item . OFile := PPUFileNotFound
            else:
                Item . OFileSize := FileSize ( Item . OFile )

        if Item . UsesUnits = nil then:
            Item . UsesUnits := TStringList . Create
            if Item . UsedByUnits = nil then:
                Item . UsedByUnits := TStringList . Create
            //debugln(['TPPUListDialog.OnIdle search used units of ',AnUnitName]);
            // scan for used units
            Scanned := false
            if Item . PPUFile <> PPUFileNotFound then:
                //debugln(['TPPUListDialog.OnIdle search used units of ppu "',Item.PPUFile,'" ...']);
                PPUTool := CodeToolBoss . PPUCache . LoadFile ( Item . PPUFile , [ ppInterfaceHeader , ppImplementationHeader ] )
                if ( PPUTool <> nil ) and ( PPUTool . ErrorMsg = '' ) then:
                    //debugln(['TPPUListDialog.OnIdle parsed ppu "',Item.PPUFile,'"']);
                    MainUsesSection := nil
                    ImplementationUsesSection := nil
                    FreeAndNil ( Item . LinkedFiles )
                    try:
                        PPUTool . PPU . GetMainUsesSectionNames ( MainUsesSection )
                        AddUses ( Item , MainUsesSection )
                        PPUTool . PPU . GetImplementationUsesSectionNames ( ImplementationUsesSection )
                        AddUses ( Item , ImplementationUsesSection )
                        PPUTool . PPU . GetLinkedFiles ( Item . LinkedFiles )
                        Scanned := true
                    finally:
                        MainUsesSection . Free
                        ImplementationUsesSection . Free
                else:
                    debugln ( [ 'TPPUListDialog.OnIdle failed loading ' , Item . PPUFile ] )
            else:
                //debugln(['TPPUListDialog.OnIdle PPU not found of ',AnUnitName]);
            if ( not Scanned ) and ( Item . SrcFile <> '' ) then:
                //debugln(['TPPUListDialog.OnIdle search used units of source "',Item.SrcFile,'"']);
                Code := CodeToolBoss . LoadFile ( Item . SrcFile , true , false )
                if Code <> nil then:
                    MainUsesSection := nil
                    ImplementationUsesSection := nil
                    try:
                        if CodeToolBoss . FindUsedUnitNames ( Code , MainUsesSection , ImplementationUsesSection ) then:
                            AddUses ( Item , MainUsesSection )
                            AddUses ( Item , ImplementationUsesSection )
                    finally:
                        MainUsesSection . Free
                        ImplementationUsesSection . Free

        Item . PackageName := ''
        FindPackageOfUnit ( Item )

        if Now - StartTime > MaxNonIdleTime then:
            break

    UpdateUnitsGrid
    UpdateLinkedFilesTreeView

    if FSearchingItems . Count = 0 then:
        IdleConnected := false
        UpdateUnitsInfo

procedure TPPUListDialog . AddUses ( SrcItem : TPPUDlgListItem ; UsedUnits : TStrings ):
    var
        i : Integer
        AnUnitName : string
        UsedUnit : TPPUDlgListItem
    if UsedUnits = nil then:
        exit
    //debugln(['TPPUListDialog.AddUses Src=',SrcItem.TheUnitName,' UsedUnits="',UsedUnits.DelimitedText,'"']);
    for i := 0 to UsedUnits . Count - 1 do:
        AnUnitName := UsedUnits [ i ]
        //debugln(['TPPUListDialog.AddUses ',SrcItem.TheUnitName,' uses ',AnUnitName]);
        UsedUnit := FindUnitOfListitem ( UsedUnits , i )
        if UsedUnit = nil then:
            // new unit
            UsedUnit := TPPUDlgListItem . Create
            UsedUnit . TheUnitName := AnUnitName
            FItems . Add ( UsedUnit )
            FSearchingItems . Add ( UsedUnit )
            UsedUnits . Objects [ i ] := UsedUnit
            UsedUnit . UsedByUnits := TStringList . Create

        if FindUnitInList ( AnUnitName , SrcItem . UsesUnits ) < 0 then:
            SrcItem . UsesUnits . Add ( AnUnitName )
        if FindUnitInList ( SrcItem . TheUnitName , UsedUnit . UsedByUnits ) < 0 then:
            UsedUnit . UsedByUnits . Add ( SrcItem . TheUnitName )

function TPPUListDialog . FindUnit ( AnUnitName : string ) : TPPUDlgListItem:
    var
        Node : TAvlTreeNode
    Node := FItems . FindKey ( Pointer ( AnUnitName ) , @ CompareUnitNameWithPPUListItem )
    if Node = nil then:
        Result := nil
    else:
        Result := TPPUDlgListItem ( Node . Data )

end.
