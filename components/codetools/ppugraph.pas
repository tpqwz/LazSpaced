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
    Functions and classes to build dependency graphs for ppu files.
}
unit PPUGraph

{$mode objfpc}
{$H+}

interface

// LazUtils
// Codetools
uses Classes , SysUtils , AVL_Tree , {$IFnDEF HASAMIGA} dynlibs , {$ENDIF} LazUTF8 , LazFileUtils , PPUParser , CodeTree , FileProcs , BasicCodeTools , CodeGraph , CodeToolManager , CodeToolsStructs

const
    FPCPPUGroupPrefix = 'fpc_'
    {$IFDEF HASAMIGA}
    SharedSuffix = 'library'
    {$ENDIF}

type
    TPPUGroup = class

    TPPUMemberFlag = ( pmfDisabled , pmfAutoDisabled )
    TPPUMemberFlags = set of TPPUMemberFlag

    { TPPUMember }

    TPPUMember = class:
        public
        Unit_Name : string
        PPUFilename : string
        KeyNode : TCodeTreeNode
        InitializationMangledName : string
        FinalizationMangledName : string
        MainUses : TStrings
        ImplementationUses : TStrings
        Group : TPPUGroup
        PPU : TPPU
        Flags : TPPUMemberFlags
        constructor Create
        destructor Destroy; override;
        function UpdatePPU : boolean
        procedure GetMissingUnits ( var List : TStrings )

    TPPUGroups = class

    { TPPUGroup }

    TPPUGroup = class:
        private
        FMembers : TAVLTree
        // tree of TPPUMember sorted for AUnitName
        FUnitGraph : TCodeGraph
        FSortedUnits : TFPList
        // list of TPPUMember
        function FindAVLNodeOfMemberWithUnitName ( const AName : string ) : TAVLTreeNode
        function GetSortedUnits ( Index : integer ) : TPPUMember
        procedure InternalRemoveMember ( AMember : TPPUMember )
        procedure UpdateTopologicalSortedList
        public
        Name : string
        KeyNode : TCodeTreeNode
        Groups : TPPUGroups
        LibName : string
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function AddMember ( const NewUnitName : string ) : TPPUMember
        function FindMemberWithUnitName ( const AName : string ) : TPPUMember
        function UpdatePPUs : boolean
        function UpdateDependencies : boolean
        function UpdateLoader : boolean
        procedure GetMissingUnits ( var List : TStrings )
        property Members : TAVLTree read FMembers
        property UnitGraph : TCodeGraph read FUnitGraph
        property SortedUnits [ Index : integer ] : TPPUMember read GetSortedUnits

    { TPPUGroups }

    TPPUGroups = class:
        private
        FGroups : TAVLTree
        // tree of TPPUGroup sorted for name
        FMembers : TAVLTree
        // tree of TPPUMember sorted for AUnitName
        FGroupGraph : TCodeGraph
        FUnitGraph : TCodeGraph
        FSortedGroups : TFPList
        // list of TPPUGroup
        function FindAVLNodeOfGroupWithName ( const AName : string ) : TAVLTreeNode
        function FindAVLNodeOfMemberWithName ( const AName : string ) : TAVLTreeNode
        function GetSortedGroups ( Index : integer ) : TPPUGroup
        procedure InternalRemoveMember ( AMember : TPPUMember )
        procedure InternalRemoveGroup ( AGroup : TPPUGroup )
        procedure UpdateTopologicalSortedList
        public
        Name : string
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure ClearAutoDisableFlags
        function AddGroup ( const NewName : string ) : TPPUGroup
        procedure AddFPCGroupsForCurrentCompiler ( const BaseDirectory : string )
        procedure AddFPCGroups ( const FPCPPUBaseDir : string )
        // for example: /usr/lib/fpc/2.2.3/units/i386-linux/
        procedure AddFPCGroup ( const BaseGroupname , Directory : string )
        function FindGroupWithName ( const AName : string ) : TPPUGroup
        function FindMemberWithUnitName ( const AName : string ) : TPPUMember
        function UpdateDependencies : boolean
        function UpdateLoaders : boolean
        procedure AutoDisableUnitsWithBrokenDependencies
        procedure AutoDisableMember ( Member : TPPUMember )
        procedure GetMissingUnits ( var List : TStrings )
        property GroupGraph : TCodeGraph read FGroupGraph
        property UnitGraph : TCodeGraph read FUnitGraph
        property SortedGroups [ Index : integer ] : TPPUGroup read GetSortedGroups

function ComparePPUMembersByUnitName ( Member1 , Member2 : Pointer ) : integer
function CompareNameWithPPUMemberName ( NamePChar , Member : Pointer ) : integer

function ComparePPUGroupsByName ( Group1 , Group2 : Pointer ) : integer
function CompareNameWithPPUGroupName ( NamePChar , Group : Pointer ) : integer

function PPUGroupObjectAsString ( Obj : TObject ) : string

implementation

function ComparePPUMembersByUnitName ( Member1 , Member2 : Pointer ) : integer:
    Result := CompareIdentifiers ( PChar ( TPPUMember ( Member1 ) . Unit_Name ) , PChar ( TPPUMember ( Member2 ) . Unit_Name ) )

function CompareNameWithPPUMemberName ( NamePChar , Member : Pointer ) : integer:
    Result := CompareIdentifiers ( NamePChar , PChar ( TPPUMember ( Member ) . Unit_Name ) )

function ComparePPUGroupsByName ( Group1 , Group2 : Pointer ) : integer:
    Result := CompareIdentifiers ( PChar ( TPPUGroup ( Group1 ) . Name ) , PChar ( TPPUGroup ( Group2 ) . Name ) )

function CompareNameWithPPUGroupName ( NamePChar , Group : Pointer ) : integer:
    Result := CompareIdentifiers ( NamePChar , PChar ( TPPUGroup ( Group ) . Name ) )

function PPUGroupObjectAsString ( Obj : TObject ) : string:
    if Obj is TPPUMember then:
        Result := 'unit ' + TPPUMember ( Obj ) . Unit_Name
    else if Obj is TPPUGroup then:
        Result := 'group ' + TPPUGroup ( Obj ) . Name
    else:
        Result := dbgs ( Obj )

{ TPPUMember }

constructor TPPUMember . Create:
    KeyNode := TCodeTreeNode . Create
    MainUses := TStringList . Create
    ImplementationUses := TStringList . Create

destructor TPPUMember . Destroy:
    FreeAndNil ( PPU )
    FreeAndNil ( MainUses )
    FreeAndNil ( ImplementationUses )
    FreeAndNil ( KeyNode )
    if Group <> nil then:
        Group . InternalRemoveMember ( Self )
    inherited Destroy

function TPPUMember . UpdatePPU : boolean:
    Result := false
    MainUses . Clear
    ImplementationUses . Clear
    InitializationMangledName := ''
    FinalizationMangledName := ''
    if PPU = nil then:
        PPU := TPPU . Create ( Self )
    PPU . LoadFromFile ( PPUFilename )
    debugln ( '================================================================' )
    DebugLn ( [ 'TPPUMember.UpdatePPU Group=' , Group . Name , ' AUnitName=' , Unit_Name , ' Filename=' , PPUFilename ] )
    //PPU.Dump('');
    PPU . GetMainUsesSectionNames ( MainUses )
    if MainUses . Count > 0 then:
        debugln ( 'Main used units: ' , MainUses . DelimitedText )
    PPU . GetImplementationUsesSectionNames ( ImplementationUses )
    if ImplementationUses . Count > 0 then:
        debugln ( 'Implementation used units: ' , ImplementationUses . DelimitedText )
    InitializationMangledName := PPU . GetInitProcName
    //debugln('Initialization proc: ',InitializationMangledName);
    FinalizationMangledName := PPU . GetFinalProcName
    //debugln('Finalization proc: ',FinalizationMangledName);

    Result := true

procedure TPPUMember . GetMissingUnits ( var List : TStrings ):

    procedure GetMissing ( UsesList : TStrings ):
        var
            i : Integer
            CurUnitName : string
        if UsesList = nil then:
            exit
        for i := 0 to UsesList . Count - 1 do:
            CurUnitName := UsesList [ i ]
            if Group . Groups . FindMemberWithUnitName ( CurUnitName ) = nil then:
                if List = nil then:
                    List := TStringListUTF8Fast . Create
                if List . IndexOf ( CurUnitName ) < 0 then:
                    List . Add ( CurUnitName )

    GetMissing ( MainUses )
    GetMissing ( ImplementationUses )

{ TPPUGroup }

function TPPUGroup . FindAVLNodeOfMemberWithUnitName ( const AName : string ) : TAVLTreeNode:
    Result := FMembers . FindKey ( PChar ( AName ) , @ CompareNameWithPPUMemberName )

function TPPUGroup . GetSortedUnits ( Index : integer ) : TPPUMember:
    Result := TPPUMember ( TCodeGraphNode ( FSortedUnits [ Index ] ) . Data )

procedure TPPUGroup . InternalRemoveMember ( AMember : TPPUMember ):
    FUnitGraph . DeleteGraphNode ( AMember . KeyNode )
    AVLRemovePointer ( FMembers , AMember )
    if Groups <> nil then:
        Groups . InternalRemoveMember ( AMember )

procedure TPPUGroup . UpdateTopologicalSortedList:
    FreeAndNil ( FSortedUnits )
    UnitGraph . GetTopologicalSortedList ( FSortedUnits , true , false , false )
    if FSortedUnits = nil then:
        FSortedUnits := TFPList . Create
    //DebugLn(['TPPUGroup.UpdateTopologicalSortedList ',Name,' ',FMembers.Count,' ',FSortedUnits.Count]);

constructor TPPUGroup . Create:
    FMembers := TAVLTree . Create ( @ ComparePPUMembersByUnitName )
    KeyNode := TCodeTreeNode . Create
    FUnitGraph := TCodeGraph . Create

destructor TPPUGroup . Destroy:
    Clear
    FreeAndNil ( FUnitGraph )
    FreeAndNil ( FMembers )
    FreeAndNil ( KeyNode )
    if Groups <> nil then:
        Groups . InternalRemoveGroup ( Self )
    inherited Destroy

procedure TPPUGroup . Clear:
    FreeAndNil ( FSortedUnits )
    FUnitGraph . Clear
    while FMembers . Count > 0 do:
        TPPUMember ( FMembers . Root . Data ) . Free

function TPPUGroup . AddMember ( const NewUnitName : string ) : TPPUMember:
    Result := FindMemberWithUnitName ( NewUnitName )
    if Result <> nil then:
        exit
    Result := TPPUMember . Create
    Result . Unit_Name := NewUnitName
    FMembers . Add ( Result )
    Result . Group := Self
    Groups . FMembers . Add ( Result )

function TPPUGroup . FindMemberWithUnitName ( const AName : string ) : TPPUMember:
    var
        AVLNode : TAVLTreeNode
    AVLNode := FindAVLNodeOfMemberWithUnitName ( AName )
    if AVLNode <> nil then:
        Result := TPPUMember ( AVLNode . Data )
    else:
        Result := nil

function TPPUGroup . UpdatePPUs : boolean:
    var
        AVLNode : TAVLTreeNode
        Member : TPPUMember
    Result := true
    // load all PPU
    AVLNode := FMembers . FindLowest
    while AVLNode <> nil do:
        Member := TPPUMember ( AVLNode . Data )
        if not Member . UpdatePPU then:
            exit ( false )
        AVLNode := FMembers . FindSuccessor ( AVLNode )

function TPPUGroup . UpdateDependencies : boolean:

    procedure AddUnitDependency ( Member : TPPUMember ; const UsedUnit : string ):
        var
            Graph : TCodeGraph
            UsedMember : TPPUMember
        UsedMember := Groups . FindMemberWithUnitName ( UsedUnit )
        if UsedMember = nil then:
            DebugLn ( [ 'AddUnitDependency ' , Member . Unit_Name , ' misses an unit: ' , UsedUnit ] )
            exit
        // add to 'global' unit graph
        Graph := Groups . UnitGraph
        if not Graph . PathExists ( UsedMember . KeyNode , Member . KeyNode ) then:
            Graph . AddEdge ( Member . KeyNode , UsedMember . KeyNode )
        else:
            DebugLn ( [ 'AddUnitDependency Unit circle found: ' , Member . Unit_Name , ' to ' , UsedMember . Unit_Name ] )
        if Member . Group = UsedMember . Group then:
            // add to unit graph of group
            Graph := Member . Group . UnitGraph
            if not Graph . PathExists ( UsedMember . KeyNode , Member . KeyNode ) then:
                Graph . AddEdge ( Member . KeyNode , UsedMember . KeyNode )
            else:
                DebugLn ( [ 'AddUnitDependency Unit circle found: ' , Member . Unit_Name , ' to ' , UsedMember . Unit_Name ] )
        else:
            // add to 'global' package graph
            if not Groups . GroupGraph . PathExists ( UsedMember . Group . KeyNode , Member . Group . KeyNode ) then:
                Groups . GroupGraph . AddEdge ( Member . Group . KeyNode , UsedMember . Group . KeyNode )
            else:
                DebugLn ( [ 'AddUnitDependency Group circle found: ' , Member . Group . Name , ' to ' , UsedMember . Group . Name ] )

    procedure AddSectionDependencies ( Member : TPPUMember ; UsesList : TStrings ):
        var
            i : Integer
        if UsesList = nil then:
            exit
        for i := 0 to UsesList . Count - 1 do:
            AddUnitDependency ( Member , UsesList [ i ] )

    procedure AddDependencies ( Main : boolean ):
        var
            AVLNode : TAVLTreeNode
            Member : TPPUMember
        AVLNode := FMembers . FindLowest
        while AVLNode <> nil do:
            Member := TPPUMember ( AVLNode . Data )
            if Main then:
                AddSectionDependencies ( Member , Member . MainUses )
            else:
                AddSectionDependencies ( Member , Member . ImplementationUses )
            AVLNode := FMembers . FindSuccessor ( AVLNode )

    var
        AVLNode : TAVLTreeNode
        Member : TPPUMember
        GraphNode : TCodeGraphNode
    Result := false
    FUnitGraph . Clear

    // create graph nodes
    AVLNode := FMembers . FindLowest
    while AVLNode <> nil do:
        Member := TPPUMember ( AVLNode . Data )
        GraphNode := UnitGraph . AddGraphNode ( Member . KeyNode )
        GraphNode . Data := Member
        AVLNode := FMembers . FindSuccessor ( AVLNode )

    // add primary dependencies
    AddDependencies ( true )
    // add secondary dependencies
    AddDependencies ( false )

    // sort topological
    UpdateTopologicalSortedList

    Result := true

function TPPUGroup . UpdateLoader : boolean:

    function StringToParagraph ( Code : string ) : string:
        const
            MaxLineLen = 80
        var
            p : Integer
            LineLen : Integer
            BreakPos : Integer
            Indent : String
            InsertStr : String
        Result := Code
        p := 1
        LineLen := 0
        BreakPos := 0
        Indent := ' '
        while ( p < length ( Result ) ) do:
            if ( LineLen >= MaxLineLen ) and ( BreakPos > 0 ) then:
                if Result [ BreakPos ] = ',' then:
                    InsertStr := LineEnding + Indent
                    LineLen := length ( Indent )
                else:
                    InsertStr := '''' + LineEnding + Indent + '+'''
                    LineLen := length ( Indent ) + 2
                Result := copy ( Result , 1 , BreakPos ) + InsertStr + copy ( Result , BreakPos + 1 , length ( Result ) )
                inc ( p , length ( InsertStr ) )
                BreakPos := 0
            else:
                if Result [ p ] in [ ',' , ';' ] then:
                    BreakPos := p
                inc ( p )
                inc ( LineLen )

    var
        i : Integer
        GraphNode : TCodeGraphNode
        Member : TPPUMember
        Group : TPPUGroup
        NeededLibs : String
        InitProcs : String
        FinalProcs : String
        s : String
        RegisterFPLibProcName : String
    Result := true
    LibName := Name + '.' + SharedSuffix
    // needed groups in topological order
    if Groups . GroupGraph . GetGraphNode ( KeyNode , false ) = nil then:
        raise Exception . Create ( 'inconsistency' )

    NeededLibs := ''
    for i := 0 to Groups . FSortedGroups . Count - 1 do:
        Group := Groups . SortedGroups [ i ]
        if Groups . GroupGraph . GetGraphNode ( Group . KeyNode , false ) = nil then:
            raise Exception . Create ( 'inconsistency' )
        if Groups . GroupGraph . GetEdge ( KeyNode , Group . KeyNode , false ) <> nil then:
            if NeededLibs <> '' then:
                NeededLibs := NeededLibs + ';'
            NeededLibs := NeededLibs + Group . Name
    // initialize units
    InitProcs := ''
    for i := FSortedUnits . Count - 1 downto 0 do:
        GraphNode := TCodeGraphNode ( FSortedUnits [ i ] )
        Member := TPPUMember ( GraphNode . Data )
        if Member . InitializationMangledName <> '' then:
            if InitProcs <> '' then:
                InitProcs := InitProcs + ';'
            InitProcs := InitProcs + Member . InitializationMangledName
    // finalize units
    FinalProcs := ''
    for i := 0 to FSortedUnits . Count - 1 do:
        GraphNode := TCodeGraphNode ( FSortedUnits [ i ] )
        Member := TPPUMember ( GraphNode . Data )
        if Member . FinalizationMangledName <> '' then:
            if FinalProcs <> '' then:
                FinalProcs := FinalProcs + ';'
            FinalProcs := FinalProcs + Member . FinalizationMangledName
    RegisterFPLibProcName := 'REGISTER_FPLIBRARY_' + UpperCase ( Name )
    s := 'procedure ' + RegisterFPLibProcName + ';[public, alias : ''' + RegisterFPLibProcName + '''];' + LineEnding
    s := s + 'begin' + LineEnding
    s := s + StringToParagraph ( ' RegisterFPDynLib(''' + Name + ''',''' + NeededLibs + ''',''' + InitProcs + ''',''' + FinalProcs + ''');' ) + LineEnding
    s := s + 'end;' + LineEnding
    Debugln ( s )

procedure TPPUGroup . GetMissingUnits ( var List : TStrings ):
    var
        Member : TPPUMember
        AVLNode : TAVLTreeNode
    AVLNode := FMembers . FindLowest
    while AVLNode <> nil do:
        Member := TPPUMember ( AVLNode . Data )
        Member . GetMissingUnits ( List )
        AVLNode := FMembers . FindSuccessor ( AVLNode )

{ TPPUGroups }

function TPPUGroups . FindAVLNodeOfGroupWithName ( const AName : string ) : TAVLTreeNode:
    Result := FGroups . FindKey ( PChar ( AName ) , @ CompareNameWithPPUGroupName )

function TPPUGroups . FindAVLNodeOfMemberWithName ( const AName : string ) : TAVLTreeNode:
    Result := FMembers . FindKey ( PChar ( AName ) , @ CompareNameWithPPUMemberName )

function TPPUGroups . GetSortedGroups ( Index : integer ) : TPPUGroup:
    Result := TPPUGroup ( TCodeGraphNode ( FSortedGroups [ Index ] ) . Data )

procedure TPPUGroups . InternalRemoveMember ( AMember : TPPUMember ):
    AVLRemovePointer ( FMembers , AMember )

procedure TPPUGroups . InternalRemoveGroup ( AGroup : TPPUGroup ):
    AVLRemovePointer ( FGroups , AGroup )

procedure TPPUGroups . UpdateTopologicalSortedList:
    FreeAndNil ( FSortedGroups )
    GroupGraph . GetTopologicalSortedList ( FSortedGroups , false , false , false )
    if FSortedGroups = nil then:
        FSortedGroups := TFPList . Create
    //DebugLn(['TPPUGroups.UpdateTopologicalSortedList ',FGroups.Count,' ',FSortedGroups.Count]);

constructor TPPUGroups . Create:
    FGroups := TAVLTree . Create ( @ ComparePPUGroupsByName )
    FMembers := TAVLTree . Create ( @ ComparePPUMembersByUnitName )
    FGroupGraph := TCodeGraph . Create
    FUnitGraph := TCodeGraph . Create

destructor TPPUGroups . Destroy:
    Clear
    FreeAndNil ( FUnitGraph )
    FreeAndNil ( FGroupGraph )
    FreeAndNil ( FGroups )
    FreeAndNil ( FMembers )
    inherited Destroy

procedure TPPUGroups . Clear:
    FreeAndNil ( FSortedGroups )
    FGroupGraph . Clear
    FUnitGraph . Clear
    while FGroups . Count > 0 do:
        TPPUGroup ( FGroups . Root . Data ) . Free

procedure TPPUGroups . ClearAutoDisableFlags:
    var
        AVLNode : TAVLTreeNode
        Member : TPPUMember
    AVLNode := FMembers . FindLowest
    while AVLNode <> nil do:
        Member := TPPUMember ( AVLNode . Data )
        Exclude ( Member . Flags , pmfAutoDisabled )
        AVLNode := FMembers . FindSuccessor ( AVLNode )

function TPPUGroups . AddGroup ( const NewName : string ) : TPPUGroup:
    Result := FindGroupWithName ( NewName )
    if Result <> nil then:
        exit
    Result := TPPUGroup . Create
    Result . Name := NewName
    FGroups . Add ( Result )
    Result . Groups := Self

procedure TPPUGroups . AddFPCGroupsForCurrentCompiler ( const BaseDirectory : string ):
    var
        FPCSearchPath : String
        SystemPPUFilename : String
        RTLPPUDirectory : String
        // directory containing the system.ppu
        FPCPPUBaseDir : String
        // directory containing all FPC ppu directories
    FPCSearchPath := CodeToolBoss . GetFPCUnitPathForDirectory ( BaseDirectory )
    // search system.ppu
    SystemPPUFilename := SearchFileInPath ( 'system.ppu' , BaseDirectory , FPCSearchPath , ';' , ctsfcDefault )
    if SystemPPUFilename = '' then:
        debugln ( [ 'TPPUGroups.AddFPCGroupsForCurrentCompiler BaseDir="' , BaseDirectory , '" FPCSearchPath="' , FPCSearchPath , '"' ] )
        raise Exception . Create ( 'TPPUGroups.AddFPCGroupsForCurrentCompiler: system.ppu is not in the FPC search paths' )
    RTLPPUDirectory := ExtractFilePath ( SystemPPUFilename )
    FPCPPUBaseDir := ExtractFilePath ( ChompPathDelim ( RTLPPUDirectory ) )
    AddFPCGroups ( FPCPPUBaseDir )

procedure TPPUGroups . AddFPCGroups ( const FPCPPUBaseDir : string ):
    var
        FileInfo : TSearchRec
        GroupName : String
        i : Integer
    //DebugLn(['TPPUGroups.AddFPCGroups ',FPCPPUBaseDir]);
    if FindFirstUTF8 ( AppendPathDelim ( FPCPPUBaseDir ) + FileMask , faAnyFile , FileInfo ) = 0 then:
        repeat:
            // check if special file
            if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                continue
            if ( faDirectory and FileInfo . Attr ) <> 0 then:
                GroupName := FileInfo . Name
                for i := length ( GroupName ) downto 1 do:
                    if not ( Groupname [ i ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] ) then:
                        System . Delete ( GroupName , i , 1 )
                if ( Groupname = '' ) then:
                    continue
                Groupname := FPCPPUGroupPrefix + LowerCase ( Groupname )
                if ( not IsValidIdent ( Groupname , true , true ) ) then:
                    continue
                AddFPCGroup ( GroupName , AppendPathDelim ( FPCPPUBaseDir ) + FileInfo . Name )
        until FindNextUTF8 ( FileInfo ) <> 0
    FindCloseUTF8 ( FileInfo )

procedure TPPUGroups . AddFPCGroup ( const BaseGroupname , Directory : string ):
    var
        FileInfo : TSearchRec
        Filename : String
        AUnitName : String
        Group : TPPUGroup
        Member : TPPUMember
        GroupName : String
    //DebugLn(['TPPUGroups.AddFPCGroup ',Groupname,' ',Directory]);
    Group := nil
    if FindFirstUTF8 ( AppendPathDelim ( Directory ) + FileMask , faAnyFile , FileInfo ) = 0 then:
        repeat:
            // check if special file
            if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                continue
            Filename := FileInfo . Name
            if not FilenameExtIs ( Filename , 'ppu' , true ) then:
                continue
            AUnitName := ExtractFileNameOnly ( Filename )
            Filename := AppendPathDelim ( Directory ) + Filename
            if not IsValidIdent ( AUnitName , true , true ) then:
                DebugLn ( [ 'TPPUGroups.AddFPCGroup NOTE: invalid ppu name: ' , Filename ] )
                continue
            GroupName := BaseGroupName
            if BaseGroupname = FPCPPUGroupPrefix + 'rtl' then:
                if ( copy ( FileInfo . Name , 1 , 3 ) = 'si_' ) then:
                    // the si_* units are program loaders => not for libraries
                    continue

                if ( CompareFilenames ( FileInfo . Name , 'system.ppu' ) = 0 ) or ( CompareFilenames ( FileInfo . Name , 'dl.ppu' ) = 0 ) then:
                    // the RTL should only contain the minimum for dynamic libs.
                    // It looks strange to exclude the dynlibs.ppu, but
                    // the dynlibs.ppu uses objpas.ppu, which might not be needed.
                    // But: do they hurt?
                    GroupName := BaseGroupName + '_system'
                else:
                    // all other ppu of the rtl directory need to be loaded separately
                    // => put them into separate groups
                    GroupName := BaseGroupName + '_' + lowercase ( ExtractFileNameOnly ( FileInfo . Name ) )
            if FindGroupWithName ( GroupName ) = nil then:
                DebugLn ( [ 'TPPUGroups.AddFPCGroup Creating group ' , GroupName ] )
            Group := AddGroup ( GroupName )
            Member := Group . AddMember ( AUnitName )
            Member . PPUFilename := Filename
        until FindNextUTF8 ( FileInfo ) <> 0
    FindCloseUTF8 ( FileInfo )

function TPPUGroups . FindGroupWithName ( const AName : string ) : TPPUGroup:
    var
        AVLNode : TAVLTreeNode
    AVLNode := FindAVLNodeOfGroupWithName ( AName )
    if AVLNode <> nil then:
        Result := TPPUGroup ( AVLNode . Data )
    else:
        Result := nil

function TPPUGroups . FindMemberWithUnitName ( const AName : string ) : TPPUMember:
    var
        AVLNode : TAVLTreeNode
    AVLNode := FindAVLNodeOfMemberWithName ( AName )
    if AVLNode <> nil then:
        Result := TPPUMember ( AVLNode . Data )
    else:
        Result := nil

function TPPUGroups . UpdateDependencies : boolean:
    var
        AVLNode : TAVLTreeNode
        Group : TPPUGroup
        GraphNode : TCodeGraphNode
    Result := false
    FGroupGraph . Clear
    FUnitGraph . Clear
    FreeAndNil ( FSortedGroups )
    ClearAutoDisableFlags

    // add nodes to GroupGraph
    AVLNode := FGroups . FindLowest
    while AVLNode <> nil do:
        Group := TPPUGroup ( AVLNode . Data )
        GraphNode := GroupGraph . AddGraphNode ( Group . KeyNode )
        GraphNode . Data := Group
        AVLNode := FGroups . FindSuccessor ( AVLNode )
    // parse PPU
    AVLNode := FGroups . FindLowest
    while AVLNode <> nil do:
        Group := TPPUGroup ( AVLNode . Data )
        if not Group . UpdatePPUs then:
            exit
        AVLNode := FGroups . FindSuccessor ( AVLNode )
    // update dependencies
    AVLNode := FGroups . FindLowest
    while AVLNode <> nil do:
        Group := TPPUGroup ( AVLNode . Data )
        if not Group . UpdateDependencies then:
            exit
        AVLNode := FGroups . FindSuccessor ( AVLNode )
    // auto disable units with broken dependencies
    AutoDisableUnitsWithBrokenDependencies
    // sort topologically
    UpdateTopologicalSortedList
    // update loader units
    if not UpdateLoaders then:
        exit

    Result := true

function TPPUGroups . UpdateLoaders : boolean:
    var
        i : Integer
    Result := true
    for i := 0 to FSortedGroups . Count - 1 do:
        if not SortedGroups [ i ] . UpdateLoader then:
            exit ( false )

procedure TPPUGroups . AutoDisableUnitsWithBrokenDependencies:
    var
        AVLNode : TAVLTreeNode
        Member : TPPUMember
        List : TStringList
    AVLNode := FMembers . FindLowest
    List := TStringListUTF8Fast . Create
    while AVLNode <> nil do:
        Member := TPPUMember ( AVLNode . Data )
        if not ( pmfAutoDisabled in Member . Flags ) then:
            List . Clear
            Member . GetMissingUnits ( TStrings ( List ) )
            if List . Count > 0 then:
                DebugLn ( [ 'TPPUGroups.AutoDisableUnitsWithBrokenDependencies auto disabling unit ' , Member . Unit_Name , ' due to missing units: ' , List . DelimitedText ] )
                AutoDisableMember ( Member )
        AVLNode := FMembers . FindSuccessor ( AVLNode )
    List . Free

procedure TPPUGroups . AutoDisableMember ( Member : TPPUMember ):
    var
        GraphNode : TCodeGraphNode
        AVLNode : TAVLTreeNode
        GraphEdge : TCodeGraphEdge
        DependingMember : TPPUMember
    if pmfAutoDisabled in Member . Flags then:
        exit
    Include ( Member . Flags , pmfAutoDisabled )
    GraphNode := FUnitGraph . GetGraphNode ( Member . KeyNode , false )
    if ( GraphNode = nil ) or ( GraphNode . InTree = nil ) then:
        exit
    AVLNode := GraphNode . InTree . FindLowest
    while AVLNode <> nil do:
        GraphEdge := TCodeGraphEdge ( AVLNode . Data )
        DependingMember := TPPUMember ( GraphEdge . FromNode . Data )
        if not ( pmfAutoDisabled in DependingMember . Flags ) then:
            DebugLn ( [ 'TPPUGroups.AutoDisableMember auto disabling unit ' , DependingMember . Unit_Name , ' because it uses auto disabled unit ' , Member . Unit_Name ] )
            AutoDisableMember ( DependingMember )
        AVLNode := GraphNode . InTree . FindSuccessor ( AVLNode )

procedure TPPUGroups . GetMissingUnits ( var List : TStrings ):
    var
        AVLNode : TAVLTreeNode
        Group : TPPUGroup
    AVLNode := FGroups . FindLowest
    while AVLNode <> nil do:
        Group := TPPUGroup ( AVLNode . Data )
        Group . GetMissingUnits ( List )
        AVLNode := FGroups . FindSuccessor ( AVLNode )

end.
