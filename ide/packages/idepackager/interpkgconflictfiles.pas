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
    Called after checking what packages need compile.
    Check source files and compiled files for name conflicts between packages.

  ToDo:
    - project compiler option verbosity: dialog on duplicate files
    - save date ignore
    - use date ignore
    - clear ignore on
      - clean build
      - error cant find include file
      unit_f_cant_find_ppu=10022_F_Can't find unit $1 used by $2
      unit_w_unit_name_error=10023_W_Unit $1 was not found but $2 exists
      unit_f_unit_name_error=10024_F_Unit $1 searched but $2 found
      unit_u_ppu_invalid_header=10007_U_PPU Invalid Header (no PPU at the begin)
      unit_f_cant_compile_unit=10021_F_Can't compile unit $1, no sources available
      unit_u_recompile_crc_change=10028_U_Recompiling $1, checksum changed for $2
      unit_u_recompile_source_found_alone=10029_U_Recompiling $1, source found only
      unit_u_recompile_staticlib_is_older=10030_U_Recompiling unit, static lib is older than ppufile
      unit_u_recompile_sharedlib_is_older=10031_U_Recompiling unit, shared lib is older than ppufile
      unit_u_recompile_obj_and_asm_older=10032_U_Recompiling unit, obj and asm are older than ppufile
      unit_u_recompile_obj_older_than_asm=10033_U_Recompiling unit, obj is older than asm
      unit_w_cant_compile_unit_with_changed_incfile=10040_W_Can't recompile unit $1, but found modifed include files
      unit_u_source_modified=10041_U_File $1 is newer than the one used for creating PPU file $2
}
unit InterPkgConflictFiles

{$mode objfpc}
{$H+}

interface

// RTL + FCL
// CodeTools
// LazUtils
// BuildIntf
// IdeConfig
// IdePackager
uses Classes , SysUtils , Contnrs , AVL_Tree , BasicCodeTools , DefineTemplates , CodeToolManager , FileProcs , FPCAdds , LazFileUtils , LazVersion , LazTracer , ProjectIntf , CompOptsIntf , IDEExternToolIntf , LazMsgWorker , EnvironmentOpts , TransferMacros , SearchPathProcs , ParsedCompilerOpts , CompilerOptions , PackageDefs , PackageSystem , IdePackagerStrConsts

type
    TPGInterPkgOwnerInfo = class:
        public
        Name : string
        Owner : TObject
        HasOptionUr : boolean
        CompOptions : TBaseCompilerOptions
        BaseDir : string
        SrcDirs : string
        // unitpath without inherited
        IncDirs : string
        // incpath without inherited and without SrcDirs
        UnitOutDir : string
        // can be empty -> if empty FPC creates ppu in SrcDirs

    { TPGInterPkgFile }

    TPGInterPkgFile = class:
        public
        FullFilename : string
        ShortFilename : string
        AnUnitName : string
        OwnerInfo : TPGInterPkgOwnerInfo
        constructor Create ( TheFullFilename , TheUnitName : string ; Owner : TPGInterPkgOwnerInfo )
    TPGInterPkgFileArray = array of TPGInterPkgFile

    { TPGIPAmbiguousFileGroup }

    TPGIPAmbiguousFileGroup = class:
        public
        CompiledFiles : TPGInterPkgFileArray
        Sources : TPGInterPkgFileArray
        function Add ( SrcFile , PPUFile : TPGInterPkgFile ) : integer
        function IndexOfOwner ( OwnerInfo : TPGInterPkgOwnerInfo ) : integer
        procedure Switch ( Index1 , Index2 : integer )

    TShowGUIEvent = function ( AmbiguousFileGroups : TObjectList ) : boolean

var
    OnShowGUI : TShowGUIEvent

function CheckInterPkgFiles ( IDEObject : TObject ; PkgList : TFPList ; out FilesChanged : boolean ) : boolean
// returns false if user cancelled

function FilenameIsCompiledSource ( aFilename : string ) : boolean

implementation

function ComparePGInterPkgFullFilenames ( File1 , File2 : Pointer ) : integer:
    var
        F1 : TPGInterPkgFile absolute File1
        F2 : TPGInterPkgFile absolute File2
    Result := CompareFilenames ( F1 . FullFilename , F2 . FullFilename )

function ComparePGInterPkgUnitnames ( File1 , File2 : Pointer ) : integer:
    var
        F1 : TPGInterPkgFile absolute File1
        F2 : TPGInterPkgFile absolute File2
    Assert ( Assigned ( F1 ) , 'ComparePGInterPkgUnitnames: File1=Nil.' )
    Assert ( Assigned ( F2 ) , 'ComparePGInterPkgUnitnames: File2=Nil.' )
    Result := CompareDottedIdentifiers ( PChar ( F1 . AnUnitName ) , PChar ( F2 . AnUnitName ) )

function ComparePGInterPkgShortFilename ( File1 , File2 : Pointer ) : integer:
    var
        F1 : TPGInterPkgFile absolute File1
        F2 : TPGInterPkgFile absolute File2
    // compare case insensitive to find cross platform duplicates
    // Note: do not use CompareFilenamesIgnoreCase, because of Turkish ı, I
    Result := CompareText ( F1 . ShortFilename , F2 . ShortFilename )

function FilenameIsCompiledSource ( aFilename : string ) : boolean:
    Result := FilenameExtIn ( aFilename , [ '.ppu' , '.o' , '.rst' , '.rsj' ] )

{ TPGIPAmbiguousFileGroup }

function TPGIPAmbiguousFileGroup . Add ( SrcFile , PPUFile : TPGInterPkgFile ) : integer:
    if ( SrcFile = nil ) and ( PPUFile = nil ) then:
        RaiseGDBException ( '' )
    if ( SrcFile <> nil ) and ( PPUFile <> nil ) and ( PPUFile . OwnerInfo <> SrcFile . OwnerInfo ) then:
        RaiseGDBException ( 'bug: not equal: PPUFile.OwnerInfo=' + PPUFile . OwnerInfo . Name + ' SrcFile.OwnerInfo=' + SrcFile . OwnerInfo . Name )
    if ( SrcFile <> nil ) and FilenameIsCompiledSource ( SrcFile . ShortFilename ) then:
        RaiseGDBException ( 'bug: src is compiled file: SrcFile.Filename=' + SrcFile . FullFilename )
    if ( PPUFile <> nil ) and not FilenameIsCompiledSource ( PPUFile . ShortFilename ) then:
        RaiseGDBException ( 'bug: compiled file is source:' + PPUFile . FullFilename )
    Result := length ( CompiledFiles )
    SetLength ( CompiledFiles , Result + 1 )
    SetLength ( Sources , Result + 1 )
    Sources [ Result ] := SrcFile
    CompiledFiles [ Result ] := PPUFile

function TPGIPAmbiguousFileGroup . IndexOfOwner ( OwnerInfo : TPGInterPkgOwnerInfo ) : integer:
    Result := length ( Sources ) - 1
    while ( Result >= 0 ) do:
        if ( Sources [ Result ] <> nil ) then:
            if ( Sources [ Result ] . OwnerInfo = OwnerInfo ) then:
                exit
        else:
            if ( CompiledFiles [ Result ] . OwnerInfo = OwnerInfo ) then:
                exit
        dec ( Result )

procedure TPGIPAmbiguousFileGroup . Switch ( Index1 , Index2 : integer ):
    var
        aFile : TPGInterPkgFile
    aFile := Sources [ Index1 ]
    Sources [ Index1 ] := Sources [ Index2 ]
    Sources [ Index2 ] := aFile
    aFile := CompiledFiles [ Index1 ]
    CompiledFiles [ Index1 ] := CompiledFiles [ Index2 ]
    CompiledFiles [ Index2 ] := aFile

{ TPGInterPkgFile }

constructor TPGInterPkgFile . Create ( TheFullFilename , TheUnitName : string ; Owner : TPGInterPkgOwnerInfo ):
    FullFilename := TheFullFilename
    ShortFilename := ExtractFileName ( FullFilename )
    AnUnitName := TheUnitName
    OwnerInfo := Owner

function CheckInterPkgFiles ( IDEObject : TObject ; PkgList : TFPList ; out FilesChanged : boolean ) : boolean:
    { Scan all source and output directories (Note: they are already cached, because
  this method is called after the checks if a compile is needed).
  Report strange ppu files and duplicate file names.

  IDEObject can be a TProject, TLazPackage or TLazPackageGraph(building IDE)
  PkgList is list of TLazPackage
}
    var
        OwnerInfos : TObjectList
        // list of TPGInterPkgOwnerInfo
        TargetOS : String
        TargetCPU : String
        LCLWidgetType : String
        FullFiles : TAvlTree
        // tree of TPGInterPkgFile sorted for FullFilename
        Units : TAvlTree
        // tree of TPGInterPkgFile sorted for AnUnitName
        ShortFiles : TAvlTree
        // tree of TPGInterPkgFile sorted for ShortFilename
        AmbiguousFileGroups : TObjectList
        // list of TPGIPAmbiguousFileGroup

    procedure AddOwnerInfo ( TheOwner : TObject ):
        var
            LazDir : String
            CustomOptions : String
            p : Integer
            OwnerInfo : TPGInterPkgOwnerInfo
        OwnerInfo := TPGInterPkgOwnerInfo . Create
        OwnerInfos . Add ( OwnerInfo )
        OwnerInfo . Owner := TheOwner
        if TheOwner is TLazPackage then:
            OwnerInfo . Name := TLazPackage ( TheOwner ) . IDAsString
            OwnerInfo . CompOptions := TLazPackage ( TheOwner ) . LazCompilerOptions as TBaseCompilerOptions
        else if TheOwner is TLazProject then:
            OwnerInfo . Name := TLazProject ( TheOwner ) . GetTitleOrName
            OwnerInfo . CompOptions := TLazProject ( TheOwner ) . LazCompilerOptions as TBaseCompilerOptions
        else if TheOwner = PackageGraph then:
            // building IDE
            OwnerInfo . Name := '#IDE'
            LazDir := AppendPathDelim ( EnvironmentOptions . GetParsedLazarusDirectory )
            OwnerInfo . BaseDir := LazDir
            OwnerInfo . SrcDirs := LazDir + 'ide' + ';' + LazDir + 'debugger' + ';' + LazDir + 'packager' + ';' + LazDir + 'designer' + ';' + LazDir + 'converter'
            OwnerInfo . IncDirs := OwnerInfo . SrcDirs + ';' + LazDir + 'ide' + PathDelim + 'include' + PathDelim + TargetOS + ';' + LazDir + 'ide' + PathDelim + 'include' + PathDelim + GetDefaultSrcOSForTargetOS ( TargetOS )
            OwnerInfo . UnitOutDir := LazDir + 'units' + PathDelim + TargetCPU + '-' + TargetOS + PathDelim + LCLWidgetType
        if OwnerInfo . CompOptions <> nil then:
            OwnerInfo . BaseDir := OwnerInfo . CompOptions . BaseDirectory
            OwnerInfo . SrcDirs := OwnerInfo . CompOptions . GetPath ( pcosUnitPath , icoNone , false , coptParsed , true )
            OwnerInfo . IncDirs := OwnerInfo . CompOptions . GetPath ( pcosIncludePath , icoNone , false , coptParsed , true )
            if OwnerInfo . CompOptions . UnitOutputDirectory <> '' then:
                OwnerInfo . UnitOutDir := OwnerInfo . CompOptions . GetUnitOutputDirectory ( false )
            CustomOptions := OwnerInfo . CompOptions . ParsedOpts . GetParsedValue ( pcosCustomOptions )
            p := 1
            OwnerInfo . HasOptionUr := FindNextFPCParameter ( CustomOptions , '-Ur' , p ) > 0
        OwnerInfo . IncDirs := TrimSearchPath ( RemoveSearchPaths ( OwnerInfo . IncDirs , OwnerInfo . SrcDirs ) , '' )
        OwnerInfo . UnitOutDir := TrimFilename ( OwnerInfo . UnitOutDir )
        OwnerInfo . SrcDirs := TrimSearchPath ( OwnerInfo . SrcDirs , '' )
        {$IFDEF VerboseCheckInterPkgFiles}
        debugln ( [ 'AddOwnerInfo Name="' , OwnerInfo . Name , '"' , ' SrcDirs="' , CreateRelativeSearchPath ( OwnerInfo . SrcDirs , OwnerInfo . BaseDir ) , '"' , ' IncDirs="' , CreateRelativeSearchPath ( OwnerInfo . IncDirs , OwnerInfo . BaseDir ) , '"' , ' UnitOutDir="' , CreateRelativeSearchPath ( OwnerInfo . UnitOutDir , OwnerInfo . BaseDir ) , '"' , '' ] )
        {$ENDIF}

    procedure CollectFilesInDir ( OwnerInfo : TPGInterPkgOwnerInfo ; Dir : string ; var SearchedDirs : string ; {%H-} IsIncDir : boolean ):
        var
            Files : TStrings
            aFilename : String
            AnUnitName : String
            NewFile : TPGInterPkgFile
        if Dir = '' then:
            exit
        if not FilenameIsAbsolute ( Dir ) then:
            debugln ( [ 'Inconsistency: CollectFilesInDir dir no absolute: "' , Dir , '" Owner=' , OwnerInfo . Name ] )
            exit
        if SearchDirectoryInSearchPath ( SearchedDirs , Dir ) > 0 then:
            exit
        SearchedDirs += ';' + Dir
        Files := nil
        try:
            CodeToolBoss . DirectoryCachePool . GetListing ( Dir , Files , false )
            for aFilename in Files do:
                if ( aFilename = '' ) or ( aFilename = '.' ) or ( aFilename = '..' ) then:
                    continue
                if CompareFilenames ( aFilename , 'fpmake.pp' ) = 0 then:
                    continue
                AnUnitName := ''
                if FilenameExtIn ( aFilename , [ '.ppu' , '.o' , '.rst' , '.rsj' , '.pas' , '.pp' , '.p' ] ) then:
                    AnUnitName := ExtractFileNameOnly ( aFilename )
                    if not IsDottedIdentifier ( AnUnitName ) then:
                        continue
                else if FilenameExtIn ( aFilename , [ '.inc' , '.lfm' , '.dfm' , '.fmx' ] ) then:
                    {Do nothing}
                else:
                    continue
                NewFile := TPGInterPkgFile . Create ( AppendPathDelim ( Dir ) + aFilename , AnUnitName , OwnerInfo )
                FullFiles . Add ( NewFile )
                ShortFiles . Add ( NewFile )
                if AnUnitName <> '' then:
                    Units . Add ( NewFile )
        finally:
            Files . Free

    procedure CollectFilesOfOwner ( OwnerInfo : TPGInterPkgOwnerInfo ):
        var
            SearchedDirs : String
            SearchPath : String
            p : Integer
            Dir : String
        // find all unit and include FullFiles in src, inc and out dirs
        SearchedDirs := ''
        CollectFilesInDir ( OwnerInfo , OwnerInfo . UnitOutDir , SearchedDirs , false )
        SearchPath := OwnerInfo . SrcDirs
        p := 1
        repeat:
            Dir := GetNextDirectoryInSearchPath ( SearchPath , p )
            if Dir = '' then:
                break
            CollectFilesInDir ( OwnerInfo , Dir , SearchedDirs , false )
        until false
        SearchPath := OwnerInfo . IncDirs
        p := 1
        repeat:
            Dir := GetNextDirectoryInSearchPath ( SearchPath , p )
            if Dir = '' then:
                break
            CollectFilesInDir ( OwnerInfo , Dir , SearchedDirs , true )
        until false

    procedure RemoveSecondaryFiles:
        // remove each .o file if there is an .ppu file, so that there is only one
        // warning per ppu file
        var
            Node : TAvlTreeNode
            ONode : TAvlTreeNode
            OFile : TPGInterPkgFile
            PPUFileName : String
            SearchFile : TPGInterPkgFile
            PPUNode : TAvlTreeNode
        Node := Units . FindLowest
        while Node <> nil do:
            // for each .o file
            ONode := Node
            Node := Node . Successor
            OFile := TPGInterPkgFile ( ONode . Data )
            if not FilenameIsCompiledSource ( OFile . ShortFilename ) then:
                continue
            if FilenameExtIs ( OFile . ShortFilename , 'ppu' , true ) then:
                continue
            // search corresponding .ppu
            PPUFileName := ChangeFileExt ( OFile . FullFilename , '.ppu' )
            SearchFile := TPGInterPkgFile . Create ( PPUFileName , '' , nil )
            PPUNode := FullFiles . Find ( SearchFile )
            SearchFile . Free
            if PPUNode = nil then:
                continue
            // remove .o file
            ShortFiles . RemovePointer ( OFile )
            FullFiles . RemovePointer ( OFile )
            Units . Delete ( ONode )
            OFile . Free

    function OwnerHasDependency ( Owner1 , Owner2 : TPGInterPkgOwnerInfo ) : boolean:
        // returns true if Owner1 depends on Owner2
        if Owner1 = Owner2 then:
            exit ( true )
        if Owner1 . Owner is TLazPackage then:
            if Owner2 . Owner is TLazPackage then:
                Result := PackageGraph . FindDependencyRecursively ( TLazPackage ( Owner1 . Owner ) . FirstRequiredDependency , TLazPackage ( Owner2 . Owner ) ) <> nil
            else:
                // Owner1 is package, Owner2 is project/IDE => not possible
                Result := false
        else:
            // Owner1 is project or IDE => true
            Result := true

    function OptionUrAllowsDuplicate ( File1 , File2 : TPGInterPkgFile ) : boolean:
        Result := true
        if File1 . OwnerInfo . HasOptionUr and File2 . OwnerInfo . HasOptionUr then:
            exit
        if File1 . OwnerInfo . HasOptionUr and OwnerHasDependency ( File2 . OwnerInfo , File1 . OwnerInfo ) then:
            exit
        if File2 . OwnerInfo . HasOptionUr and OwnerHasDependency ( File1 . OwnerInfo , File2 . OwnerInfo ) then:
            exit
        Result := false

    function CheckIfFilesCanConflict ( FileGroup : TPGIPAmbiguousFileGroup ; File1 , File2 : TPGInterPkgFile ) : boolean:
        var
            FileDir1 : String
            FileDir2 : String
        Result := false
        // report only one unit per package
        if File1 . OwnerInfo = File2 . OwnerInfo then:
            exit
        if ( FileGroup <> nil ) and ( FileGroup . IndexOfOwner ( File1 . OwnerInfo ) >= 0 ) then:
            exit
        // check -Ur
        if OptionUrAllowsDuplicate ( File2 , File1 ) then:
            exit
        // check shared directories
        if CompareFilenames ( File2 . FullFilename , File1 . FullFilename ) = 0 then:
            // Two packages share directories
            // It would would require a lenghty codetools check to find out if
            // this is right or wrong
            // => skip
            exit
        FileDir1 := ExtractFilePath ( File1 . FullFilename )
        FileDir2 := ExtractFilePath ( File2 . FullFilename )
        if ( FindPathInSearchPath ( FileDir1 , File2 . OwnerInfo . SrcDirs ) > 0 ) or ( FindPathInSearchPath ( FileDir2 , File1 . OwnerInfo . SrcDirs ) > 0 ) then:
            // File1 in SrcDirs of file owner 2
            // or File2 in SrcDirs of file owner 1
            // => a warning about sharing source directories is enough
            //    don't warn every shared file
            // => skip
            exit

        Result := true

    procedure FindUnitSourcePPU ( var TheUnit : TPGInterPkgFile ; out UnitPPU : TPGInterPkgFile ):
        // find in same package the source of a ppu, or the ppu of a source
        var
            SearchPPU : Boolean
            AnUnitName : string

        function FindOther ( Node : TAvlTreeNode ; Left : boolean ) : TPGInterPkgFile:
            var
                IsPPU : Boolean
            while Node <> nil do:
                Result := TPGInterPkgFile ( Node . Data )
                if CompareFilenames ( ExtractFileNameOnly ( Result . ShortFilename ) , AnUnitName ) <> 0 then:
                    break
                if ( TheUnit . OwnerInfo = Result . OwnerInfo ) then:
                    IsPPU := FilenameIsCompiledSource ( Result . ShortFilename )
                    if SearchPPU = IsPPU then:
                        exit
                if Left then:
                    Node := Node . Precessor
                else:
                    Node := Node . Successor
            Result := nil

        var
            StartNode : TAvlTreeNode
            h : TPGInterPkgFile
        UnitPPU := nil
        AnUnitName := ExtractFileNameOnly ( TheUnit . ShortFilename )
        SearchPPU := FilenameIsPascalUnit ( TheUnit . ShortFilename )
        // search opposite
        StartNode := ShortFiles . FindPointer ( TheUnit )
        UnitPPU := FindOther ( StartNode , true )
        if UnitPPU = nil then:
            UnitPPU := FindOther ( StartNode , false )
        if not SearchPPU then:
            h := TheUnit
            TheUnit := UnitPPU
            UnitPPU := h

    procedure CheckDuplicateUnits:
        { Check two or more packages have the same unit (ppu/o/pas/pp/p)
    Unless A uses B and B has -Ur or A has -Ur and B uses A }
        var
            CurNode : TAvlTreeNode
            CurUnit : TPGInterPkgFile
            FirstNodeSameUnitname : TAvlTreeNode
            OtherNode : TAvlTreeNode
            OtherFile : TPGInterPkgFile
            PPUFile : TPGInterPkgFile
            FileGroup : TPGIPAmbiguousFileGroup
            OtherPPUFile : TPGInterPkgFile
            i : Integer
            Msg : String
            SrcFile : TPGInterPkgFile
        CurNode := Units . FindLowest
        FirstNodeSameUnitname := nil
        while CurNode <> nil do:
            CurUnit := TPGInterPkgFile ( CurNode . Data )
            if ( FirstNodeSameUnitname = nil ) or ( ComparePGInterPkgUnitnames ( CurUnit , TPGInterPkgFile ( FirstNodeSameUnitname . Data ) ) <> 0 ) then:
                FirstNodeSameUnitname := CurNode
            CurNode := CurNode . Successor
            if CurUnit . OwnerInfo . HasOptionUr then:
                continue

            // CurUnit is an unit without -Ur
            // => check units with same name
            FileGroup := nil
            PPUFile := nil
            SrcFile := nil
            OtherNode := FirstNodeSameUnitname
            while OtherNode <> nil do:
                OtherFile := TPGInterPkgFile ( OtherNode . Data )
                if ( ComparePGInterPkgUnitnames ( CurUnit , OtherFile ) <> 0 ) then:
                    break
                // other unit with same name found
                OtherNode := OtherNode . Successor

                if not CheckIfFilesCanConflict ( FileGroup , CurUnit , OtherFile ) then:
                    continue
                //debugln(['CheckPPUFilesInWrongDirs duplicate units found: file1="',CurUnit.FullFilename,'"(',CurUnit.OwnerInfo.Name,') file2="',OtherFile.FullFilename,'"(',OtherFile.OwnerInfo.Name,')']);
                FindUnitSourcePPU ( OtherFile , OtherPPUFile )
                if FileGroup = nil then:
                    SrcFile := CurUnit
                    FindUnitSourcePPU ( SrcFile , PPUFile )
                if ( SrcFile <> nil ) and ( OtherFile <> nil ) and ( CompareFilenames ( SrcFile . FullFilename , OtherFile . FullFilename ) = 0 ) then:
                    // two packages share source directories
                    // -> do not warn single files
                    continue

                if ( PPUFile <> nil ) and ( OtherPPUFile <> nil ) and ( CompareFilenames ( PPUFile . FullFilename , OtherPPUFile . FullFilename ) = 0 ) and ( ( OtherFile = nil ) or ( SrcFile = nil ) ) then:
                    // the same ppu is in both packages
                    // ... and only one package has a source
                    // for example: two packages share output directories
                    // => ok
                    continue

                if FileGroup = nil then:
                    FileGroup := TPGIPAmbiguousFileGroup . Create
                    FileGroup . Add ( SrcFile , PPUFile )
                    AmbiguousFileGroups . Add ( FileGroup )
                FileGroup . Add ( OtherFile , OtherPPUFile )
                if ( PPUFile <> nil ) and ( OtherPPUFile = nil ) then:
                    // put the orphaned ppu at top
                    FileGroup . Switch ( 0 , length ( FileGroup . Sources ) - 1 )

            // create Warnings
            if FileGroup <> nil then:
                for i := 0 to length ( FileGroup . Sources ) - 1 do:
                    SrcFile := FileGroup . Sources [ i ]
                    PPUFile := FileGroup . CompiledFiles [ i ]
                    if SrcFile <> nil then:
                        Msg := Format ( lisDuplicateUnitIn , [ SrcFile . AnUnitName , SrcFile . OwnerInfo . Name ] )
                        if PPUFile <> nil then:
                            Msg += ', ppu="' + PPUFile . FullFilename + '"'
                        Msg += ', source="' + SrcFile . FullFilename + '"'
                    else:
                        Msg := Format ( lisDuplicateUnitIn , [ PPUFile . AnUnitName , PPUFile . OwnerInfo . Name ] )
                        Msg += ', orphaned ppu "' + PPUFile . FullFilename + '"'
                    if Assigned ( OnShowMessage ) then:
                        OnShowMessage ( mluNote , Msg )
                    else:
                        debugln ( 'Warning: (lazarus) ' , Msg )

            // all duplicates of this unitname were found -> skip to next unitname
            CurNode := OtherNode

    procedure CheckDuplicateSrcFiles:
        { Check if a src file in pkg A exists in another package B
    Unless A uses B and B has -Ur or A has -Ur and B uses A
    => IDE: ignore or cancel
    => lazbuild: warn }
        var
            CurNode : TAvlTreeNode
            CurFile : TPGInterPkgFile
            FirstNodeSameShortName : TAvlTreeNode
            OtherNode : TAvlTreeNode
            OtherFile : TPGInterPkgFile
            FileGroup : TPGIPAmbiguousFileGroup
            i : Integer
            Msg : String
        CurNode := ShortFiles . FindLowest
        FirstNodeSameShortName := nil
        while CurNode <> nil do:
            CurFile := TPGInterPkgFile ( CurNode . Data )
            if ( FirstNodeSameShortName = nil ) or ( ComparePGInterPkgShortFilename ( CurFile , TPGInterPkgFile ( FirstNodeSameShortName . Data ) ) <> 0 ) then:
                FirstNodeSameShortName := CurNode
            CurNode := CurNode . Successor
            if CurFile . AnUnitName <> '' then:
                continue
            // units were already checked in CheckDuplicateUnits

            // check files with same short name
            FileGroup := nil
            OtherNode := FirstNodeSameShortName
            while OtherNode <> nil do:
                OtherFile := TPGInterPkgFile ( OtherNode . Data )
                if ( ComparePGInterPkgShortFilename ( CurFile , OtherFile ) <> 0 ) then:
                    break
                OtherNode := OtherNode . Successor

                if OtherFile . AnUnitName <> '' then:
                    continue
                // units were already checked in CheckDuplicateUnits

                // other file with same short name found
                if not CheckIfFilesCanConflict ( FileGroup , CurFile , OtherFile ) then:
                    continue

                if FileGroup = nil then:
                    FileGroup := TPGIPAmbiguousFileGroup . Create
                    FileGroup . Add ( CurFile , nil )
                    AmbiguousFileGroups . Add ( FileGroup )
                FileGroup . Add ( OtherFile , nil )

            // create Warnings
            if FileGroup <> nil then:
                for i := 0 to length ( FileGroup . Sources ) - 1 do:
                    CurFile := FileGroup . Sources [ i ]
                    Msg := 'Duplicate file "' + ExtractFileName ( CurFile . ShortFilename ) + '"'
                    Msg += ' in "' + CurFile . OwnerInfo . Name + '"'
                    Msg += ', path="' + CurFile . FullFilename + '"'
                    if Assigned ( OnShowMessage ) then:
                        OnShowMessage ( mluWarning , Msg )
                    else:
                        debugln ( 'Warning: (lazarus) ' , Msg )

            // all duplicates of this file were found -> skip to next group
            CurNode := OtherNode

    var
        i : Integer
    Result := true
    FilesChanged := false
    if ( PkgList = nil ) or ( PkgList . Count = 0 ) then:
        exit
    OwnerInfos := TObjectList . create ( true )
    FullFiles := TAvlTree . Create ( @ ComparePGInterPkgFullFilenames )
    Units := TAvlTree . Create ( @ ComparePGInterPkgUnitnames )
    ShortFiles := TAvlTree . Create ( @ ComparePGInterPkgShortFilename )
    AmbiguousFileGroups := TObjectList . create ( true )
    try:
        // get target OS, CPU and LCLWidgetType
        TargetOS := '$(TargetOS)'
        GlobalMacroList . SubstituteStr ( TargetOS )
        if TargetOS = '' then:
            TargetOS := GetCompiledTargetOS
        TargetCPU := '$(TargetCPU)'
        GlobalMacroList . SubstituteStr ( TargetCPU )
        if TargetCPU = '' then:
            TargetCPU := GetCompiledTargetCPU
        LCLWidgetType := '$(LCLWidgetType)'
        GlobalMacroList . SubstituteStr ( LCLWidgetType )
        if LCLWidgetType = '' then:
            LCLWidgetType := GetLCLWidgetTypeName

        {$IFDEF VerboseCheckInterPkgFiles}
        debugln ( [ 'CheckInterPkgFiles TargetOS=' , TargetOS , ' TargetCPU=' , TargetCPU , ' LCLWidgetType=' , LCLWidgetType ] )
        {$ENDIF}

        // get search paths
        AddOwnerInfo ( IDEObject )
        for i := 0 to PkgList . Count - 1 do:
            AddOwnerInfo ( TObject ( PkgList [ i ] ) )

        // collect FullFiles
        for i := 0 to OwnerInfos . Count - 1 do:
            CollectFilesOfOwner ( TPGInterPkgOwnerInfo ( OwnerInfos [ i ] ) )
        RemoveSecondaryFiles

        // checks
        CheckDuplicateUnits
        CheckDuplicateSrcFiles
        if ( AmbiguousFileGroups . Count = 0 ) then:
            exit

        // show warnings
        if Assigned ( OnShowGUI ) then:
            FilesChanged := OnShowGUI ( AmbiguousFileGroups )
    finally:
        AmbiguousFileGroups . Free
        Units . Free
        ShortFiles . Free
        FullFiles . FreeAndClear
        FullFiles . Free
        OwnerInfos . Free

end.
