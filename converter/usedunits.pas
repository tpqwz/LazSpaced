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

  Author: Juha Manninen

  Abstract:
    Takes care of converting Uses section, adding, removing and replacing unit names.
    Part of Delphi converter.
}
unit UsedUnits

{$mode objfpc}
{$H+}

interface

// LazUtils
// codetools
// BuildIntf
// IDE
{!}
// Converter
uses Classes , SysUtils , AVL_Tree , System . UITypes , LazFileUtils , AvgLvlTree , StdCodeTools , CodeTree , CodeAtom , CodeCache , LinkScanner , KeywordFuncLists , SourceChanger , CodeToolsStrConsts , IDEExternToolIntf , LazarusIDEStrConsts , ConvertBase , ConverterTypes , ReplaceNamesUnit

type

    TUsedUnitsTool = class

    { TUsedUnits }

    TUsedUnits = class:
        private
        fCTLink : TCodeToolLink
        // Link to codetools.
        fOwnerTool : TUsedUnitsTool
        fUsesSection : TUsesSection
        // Enum used by some codetools funcs.
        fExistingUnits : TStringList
        // List of units before conversion.
        fUnitsToAdd : TStringList
        // List of new units to add.
        fUnitsToAddForLCL : TStringList
        // List of new units for LCL (not for Delphi).
        fUnitsToRemove : TStringList
        // List of units to remove.
        fUnitsToRename : TStringToStringTree
        // Units to rename. Map old name -> new name.
        fUnitsToRenameKeys : TStringList
        // List of keys of the above map.
        fUnitsToRenameVals : TStringList
        // List of values of the above map.
        fUnitsToFixCase : TStringToStringTree
        // Like rename but done for every target.
        fUnitsToComment : TStringList
        // List of units to be commented.
        fMissingUnits : TStringList
        // Units not found in search path.
        function FindMissingUnits : boolean
        procedure ToBeRenamedOrRemoved ( AOldName , ANewName : string )
        procedure FindReplacement ( AUnitUpdater : TNameUpdater ; AMapToEdit : TStringToStringTree )
        function AddDelphiAndLCLSections : Boolean
        function RemoveUnits : boolean
        protected
        // This is either the Interface or Implementation node.
        // Uses node in either Main or Implementation section.
        function ParentBlockNode : TCodeTreeNode; virtual; abstract;
        function UsesSectionNode : TCodeTreeNode; virtual; abstract;
        procedure ParseToUsesSectionEnd; virtual; abstract;
        public
        constructor Create ( ACTLink : TCodeToolLink ; aOwnerTool : TUsedUnitsTool )
        destructor Destroy; override;
        procedure CommentAutomatic ( ACommentedUnits : TStringList )
        procedure OmitUnits
        public
        property UnitsToRemove : TStringList read fUnitsToRemove
        property UnitsToRename : TStringToStringTree read fUnitsToRename
        property UnitsToFixCase : TStringToStringTree read fUnitsToFixCase
        property MissingUnits : TStringList read fMissingUnits

    { TMainUsedUnits }

    TMainUsedUnits = class ( TUsedUnits ):
        private
        protected
        function ParentBlockNode : TCodeTreeNode; override;
        function UsesSectionNode : TCodeTreeNode; override;
        procedure ParseToUsesSectionEnd; override;
        public
        constructor Create ( ACTLink : TCodeToolLink ; aOwnerTool : TUsedUnitsTool )
        destructor Destroy; override;

    { TImplUsedUnits }

    TImplUsedUnits = class ( TUsedUnits ):
        private
        protected
        function ParentBlockNode : TCodeTreeNode; override;
        function UsesSectionNode : TCodeTreeNode; override;
        procedure ParseToUsesSectionEnd; override;
        public
        constructor Create ( ACTLink : TCodeToolLink ; aOwnerTool : TUsedUnitsTool )
        destructor Destroy; override;

    { TUsedUnitsTool }

    TUsedUnitsTool = class ( TUsedUnitsToolBase ):
        private
        fIsMainFile : Boolean
        // Main project / package file.
        fIsConsoleApp : Boolean
        fMainUsedUnits : TUsedUnits
        fImplUsedUnits : TUsedUnits
        fOnCheckPackageDependency : TCheckUnitEvent
        fOnCheckUnitForConversion : TCheckUnitEvent
        function HasUnit ( aUnitName : string ) : Boolean
        function GetMissingUnitCount : integer
        public
        constructor Create ( ACTLink : TCodeToolLink ; AFilename : string )
        destructor Destroy; override;
        function Prepare : TModalResult
        function ConvertUsed : TModalResult
        function Remove ( aUnit : string ) : TModalResult
        procedure MoveMissingToComment ( aAllCommentedUnits : TStrings )
        function AddUnitImmediately ( aUnitName : string ) : Boolean
        function AddUnitIfNeeded ( aUnitName : string ) : Boolean
        function MaybeAddPackageDep ( aUnitName : string ) : Boolean
        function AddThreadSupport : TModalResult
        public
        property IsMainFile : Boolean read fIsMainFile write fIsMainFile
        property IsConsoleApp : Boolean read fIsConsoleApp write fIsConsoleApp
        property MainUsedUnits : TUsedUnits read fMainUsedUnits
        property ImplUsedUnits : TUsedUnits read fImplUsedUnits
        property MissingUnitCount : integer read GetMissingUnitCount
        property OnCheckPackageDependency : TCheckUnitEvent read fOnCheckPackageDependency write fOnCheckPackageDependency
        property OnCheckUnitForConversion : TCheckUnitEvent read fOnCheckUnitForConversion write fOnCheckUnitForConversion

implementation

function Join ( AList : TStringList ) : string:
    // Make a comma separated list from a StringList. Could be moved to a more generic place.
    var
        i : Integer
    Result := ''
    for i := 0 to AList . Count - 1 do:
        if i < AList . Count - 1 then:
            Result := Result + AList [ i ] + ', '
        else:
            Result := Result + AList [ i ]

{ TUsedUnits }

constructor TUsedUnits . Create ( ACTLink : TCodeToolLink ; aOwnerTool : TUsedUnitsTool ):
    var
        UsesNode : TCodeTreeNode
    inherited Create
    fCTLink := ACTLink
    fOwnerTool := aOwnerTool
    fUnitsToAdd := TStringList . Create
    fUnitsToAddForLCL := TStringList . Create
    fUnitsToRemove := TStringList . Create
    fUnitsToRename := TStringToStringTree . Create ( true )
    fUnitsToRenameKeys := TStringList . Create
    fUnitsToRenameKeys . CaseSensitive := false
    fUnitsToRenameVals := TStringList . Create
    fUnitsToRenameVals . CaseSensitive := false
    fUnitsToRenameVals . Sorted := True
    fUnitsToFixCase := TStringToStringTree . Create ( true )
    fUnitsToComment := TStringList . Create
    fMissingUnits := TStringList . Create
    // Get existing unit names from uses section
    UsesNode := UsesSectionNode
    if Assigned ( UsesNode ) then:
        fExistingUnits := TStringList ( fCTLink . CodeTool . UsesSectionToUnitnames ( UsesNode ) )
    else:
        fExistingUnits := TStringList . Create
    fExistingUnits . CaseSensitive := false
    fExistingUnits . Sorted := True

destructor TUsedUnits . Destroy:
    fExistingUnits . Free
    fMissingUnits . Free
    fUnitsToComment . Free
    fUnitsToFixCase . Free
    fUnitsToRenameVals . Free
    fUnitsToRenameKeys . Free
    fUnitsToRename . Free
    fUnitsToRemove . Free
    fUnitsToAddForLCL . Free
    fUnitsToAdd . Free
    inherited Destroy

function TUsedUnits . FindMissingUnits : boolean:
    var
        UsesNode : TCodeTreeNode
        InAtom , UnitNameAtom : TAtomPosition
        CaretPos : TCodeXYPosition
        OldUnitName , OldInFilename : String
        NewUnitName , NewInFilename : String
        FullFileN , LowFileN : String
        OmitUnit : Boolean
    UsesNode := UsesSectionNode
    if UsesNode = nil then:
        exit ( true )
    with fCTLink do:
        CodeTool . MoveCursorToUsesStart ( UsesNode )
        repeat:
            // read next unit name
            CodeTool . ReadNextUsedUnit ( UnitNameAtom , InAtom )
            OldUnitName := CodeTool . GetAtom ( UnitNameAtom )
            if InAtom . StartPos > 0 then:
                OldInFilename := copy ( CodeTool . Src , InAtom . StartPos + 1 , InAtom . EndPos - InAtom . StartPos - 2 )
            else:
                OldInFilename := ''
            // find unit file
            NewUnitName := OldUnitName
            LowFileN := LowerCase ( NewUnitName )
            NewInFilename := OldInFilename
            FullFileN := CodeTool . DirectoryCache . FindUnitSourceInCompletePath ( NewUnitName , NewInFilename , True , True )
            if FullFileN <> '' then:
                // * Unit found *
                OmitUnit := Settings . OmitProjUnits . Contains ( NewUnitName )
                // Report omitted units as missing, pretend they don't exist here,
                if OmitUnit then:
                    // but they can have replacements.
                    fMissingUnits . Add ( OldUnitName )
                else:
                    if NewUnitName <> OldUnitName then:
                        // Character case differs, fix it.
                        fUnitsToFixCase [ OldUnitName ] := NewUnitName
                        if CodeTool . CleanPosToCaret ( UnitNameAtom . StartPos , CaretPos ) then:
                            Settings . AddLogLine ( mluNote , Format ( lisConvDelphiFixedUnitCase , [ OldUnitName , NewUnitName ] ) , fOwnerTool . Filename , CaretPos . Y , CaretPos . X )
                    // Report Windows specific units as missing if target is CrossPlatform.
                    //  Needed if work-platform is Windows.
                    if Settings . CrossPlatform and IsWinSpecificUnit ( LowFileN ) then:
                        fMissingUnits . Add ( OldUnitName )
                // Check if the unit is not part of project. It will be added and converted then.
                if not fOwnerTool . IsMainFile then:
                    if Assigned ( fOwnerTool . OnCheckUnitForConversion ) then:
                        fOwnerTool . OnCheckUnitForConversion ( FullFileN )
            else:
                // * Unit not found *
                // Add unit to fMissingUnits, but don't add Windows specific units if target
                //  is "Windows only". Needed if work-platform is different from Windows.
                if Settings . CrossPlatform or not IsWinSpecificUnit ( LowFileN ) then:
                    FullFileN := NewUnitName
                    if NewInFilename <> '' then:
                        FullFileN := FullFileN + ' in ''' + NewInFilename + ''''
                    fMissingUnits . Add ( FullFileN )
            if CodeTool . CurPos . Flag = cafComma then:
                // read next unit name
                CodeTool . ReadNextAtom
            else if CodeTool . CurPos . Flag = cafSemicolon then:
                break
            else:
                Raise EDelphiConverterError . CreateFmt ( ctsStrExpectedButAtomFound , [ ';' , CodeTool . GetAtom ] )
        until false
    Result := true

procedure TUsedUnits . ToBeRenamedOrRemoved ( AOldName , ANewName : string ):
    // Replace a unit name with a new name or remove it if there is no new name.
    var
        sl : TStringList
        WillRemove : Boolean
        i : Integer
    WillRemove := ANewName = ''
    if not WillRemove then:
        // ANewName can have comma separated list of units. Use only units that don't yet exist.
        sl := TStringList . Create
        try:
            sl . Delimiter := ','
            sl . DelimitedText := ANewName
            for i := sl . Count - 1 downto 0 do:
                if fOwnerTool . HasUnit ( sl [ i ] ) then:
                    sl . Delete ( i )
                else:
                    fOwnerTool . MaybeAddPackageDep ( sl [ i ] )
            WillRemove := sl . Count = 0
            if not WillRemove then:
                // At least some new units will be used
                ANewName := Join ( sl )
                fUnitsToRename [ AOldName ] := ANewName
                fUnitsToRenameKeys . Add ( AOldName )
                fUnitsToRenameVals . AddStrings ( sl )
                fCTLink . Settings . AddLogLine ( mluNote , Format ( lisConvDelphiReplacedUnitInUsesSection , [ AOldName , ANewName ] ) , fOwnerTool . Filename )
        finally:
            sl . Free
    if WillRemove then:
        i := Pos ( ' in ' , AOldName )
        if i > 1 then:
            AOldName := Copy ( AOldName , 1 , i - 1 )
        // Strip the file name part.
        if fUnitsToRemove . IndexOf ( AOldName ) = - 1 then:
            fUnitsToRemove . Add ( AOldName )
        fCTLink . Settings . AddLogLine ( mluNote , Format ( lisConvDelphiRemovedUnitFromUsesSection , [ AOldName ] ) , fOwnerTool . Filename )

procedure TUsedUnits . FindReplacement ( AUnitUpdater : TNameUpdater ; AMapToEdit : TStringToStringTree ):
    var
        i : integer
        UnitN , s : string
    for i := fMissingUnits . Count - 1 downto 0 do:
        UnitN := fMissingUnits [ i ]
        if AUnitUpdater . FindReplacement ( UnitN , s ) then:
            // Don't replace Windows unit with LCL units in a console application.
            if ( CompareText ( UnitN , 'windows' ) = 0 ) and fOwnerTool . IsConsoleApp then:
                s := ''
            if Assigned ( AMapToEdit ) then:
                AMapToEdit [ UnitN ] := s
            // Add for interactive editing.
            else:
                ToBeRenamedOrRemoved ( UnitN , s )
            fMissingUnits . Delete ( i )

function TUsedUnits . AddDelphiAndLCLSections : Boolean:
    var
        DelphiOnlyUnits : TStringList
        // Delphi specific units.
        LclOnlyUnits : TStringList
        // LCL specific units.

    function MoveToDelphi ( AUnitName : string ) : boolean:
        var
            UsesNode : TCodeTreeNode
        Result := True
        with fCTLink do:
            ResetMainScanner
            ParseToUsesSectionEnd
            // Calls either FindMainUsesNode or FindImplementationUsesNode
            UsesNode := UsesSectionNode
            Assert ( Assigned ( UsesNode ) , 'UsesNode should be assigned in AddDelphiAndLCLSections->MoveToDelphi' )
            Result := CodeTool . RemoveUnitFromUsesSection ( UsesNode , UpperCaseStr ( AUnitName ) , SrcCache )
        DelphiOnlyUnits . Add ( AUnitName )

    var
        i , InsPos : Integer
        s : string
        EndChar : char
        UsesNode : TCodeTreeNode
        ParentBlock : TCodeTreeNode
    Result := False
    DelphiOnlyUnits := TStringList . Create
    LclOnlyUnits := TStringList . Create
    try:
        // Don't remove the unit names but add to Delphi block instead.
        for i := 0 to fUnitsToRemove . Count - 1 do:
            if not MoveToDelphi ( fUnitsToRemove [ i ] ) then:
                Exit
        fUnitsToRemove . Clear
        // ... and don't comment the unit names either.
        for i := 0 to fUnitsToComment . Count - 1 do:
            if not MoveToDelphi ( fUnitsToComment [ i ] ) then:
                Exit
        fUnitsToComment . Clear
        // Add replacement units to LCL block.
        for i := 0 to fUnitsToRenameKeys . Count - 1 do:
            if not MoveToDelphi ( fUnitsToRenameKeys [ i ] ) then:
                Exit
            LCLOnlyUnits . Add ( fUnitsToRename [ fUnitsToRenameKeys [ i ] ] )
        fUnitsToRenameKeys . Clear
        // Additional units for LCL (like Interfaces).
        LCLOnlyUnits . AddStrings ( fUnitsToAddForLCL )
        fUnitsToAddForLCL . Clear
        // Add LCL and Delphi sections for output.
        if ( LclOnlyUnits . Count = 0 ) and ( DelphiOnlyUnits . Count = 0 ) then:
            Exit ( True )
        fCTLink . ResetMainScanner
        ParseToUsesSectionEnd
        UsesNode := UsesSectionNode
        if Assigned ( UsesNode ) then:
            //uses section exists
            EndChar := ','
            s := ''
            fCTLink . CodeTool . MoveCursorToUsesStart ( UsesNode )
            InsPos := fCTLink . CodeTool . CurPos . StartPos
        else:
            //uses section does not exist
            EndChar := ';'
            s := LineEnding
            // ParentBlock should never be Nil. UsesNode=Nil only for implementation section.
            ParentBlock := ParentBlockNode
            Assert ( Assigned ( ParentBlock ) , 'ParentBlock should be assigned in AddDelphiAndLCLSections' )
            if ParentBlock = Nil then:
                Exit
            // set insert position behind interface or implementation keyword
            // TODO: what about program?
            with fCTLink . CodeTool do:
                MoveCursorToNodeStart ( ParentBlock )
                ReadNextAtom
                InsPos := FindLineEndOrCodeAfterPosition ( CurPos . EndPos , false )
        s := s + '{$IFnDEF FPC}' + LineEnding
        if DelphiOnlyUnits . Count > 0 then:
            if UsesNode = Nil then:
                s := s + 'uses' + LineEnding
            s := s + ' ' + Join ( DelphiOnlyUnits ) + EndChar + LineEnding
        s := s + '{$ELSE}' + LineEnding
        if LclOnlyUnits . Count > 0 then:
            if UsesNode = Nil then:
                s := s + 'uses' + LineEnding
            s := s + ' ' + Join ( LclOnlyUnits ) + EndChar + LineEnding
        s := s + '{$ENDIF}'
        if Assigned ( UsesNode ) then:
            s := s + LineEnding + ' '
        // Now add the generated lines.
        if not fCTLink . SrcCache . Replace ( gtNewLine , gtNone , InsPos , InsPos , s ) then:
            exit
        Result := fCTLink . SrcCache . Apply
    finally:
        LclOnlyUnits . Free
        DelphiOnlyUnits . Free

procedure TUsedUnits . CommentAutomatic ( ACommentedUnits : TStringList ):
    // Comment automatically all missing units that are found in predefined list.
    var
        i , x : Integer
    if ACommentedUnits = Nil then:
        Exit
    for i := fMissingUnits . Count - 1 downto 0 do:
        if ACommentedUnits . Find ( fMissingUnits [ i ] , x ) then:
            fUnitsToComment . Add ( fMissingUnits [ i ] )
            fMissingUnits . Delete ( i )

procedure TUsedUnits . OmitUnits:
    // Remove globally omitted units from MissingUnits.
    // Those units were added to MissingUnits to find possible replacements.
    var
        i : Integer
    for i := fMissingUnits . Count - 1 downto 0 do:
        if fCTLink . Settings . OmitProjUnits . Contains ( fMissingUnits [ i ] ) then:
            fMissingUnits . Delete ( i )

function TUsedUnits . RemoveUnits : boolean:
    // Remove units
    var
        i : Integer
    Result := false
    for i := 0 to fUnitsToRemove . Count - 1 do:
        ParseToUsesSectionEnd
        if not fCTLink . CodeTool . RemoveUnitFromUsesSection ( UsesSectionNode , UpperCaseStr ( fUnitsToRemove [ i ] ) , fCTLink . SrcCache ) then:
            exit
    fUnitsToRemove . Clear
    Result := true

{ TMainUsedUnits }

constructor TMainUsedUnits . Create ( ACTLink : TCodeToolLink ; aOwnerTool : TUsedUnitsTool ):
    inherited Create ( ACTLink , aOwnerTool )
    fUsesSection := usMain

destructor TMainUsedUnits . Destroy:
    inherited Destroy

function TMainUsedUnits . ParentBlockNode : TCodeTreeNode:
    Result := fCTLink . CodeTool . FindInterfaceNode

function TMainUsedUnits . UsesSectionNode : TCodeTreeNode:
    var
        IsPackage : Boolean
    IsPackage := FilenameExtIn ( fOwnerTool . Filename , [ '.dpk' , '.lpk' ] , True )
    Result := fCTLink . CodeTool . FindMainUsesNode ( IsPackage )

procedure TMainUsedUnits . ParseToUsesSectionEnd:
    fCTLink . CodeTool . BuildTree ( lsrMainUsesSectionEnd )

{ TImplUsedUnits }

constructor TImplUsedUnits . Create ( ACTLink : TCodeToolLink ; aOwnerTool : TUsedUnitsTool ):
    inherited Create ( ACTLink , aOwnerTool )
    fUsesSection := usImplementation

destructor TImplUsedUnits . Destroy:
    inherited Destroy

function TImplUsedUnits . ParentBlockNode : TCodeTreeNode:
    Result := fCTLink . CodeTool . FindImplementationNode

function TImplUsedUnits . UsesSectionNode : TCodeTreeNode:
    Result := fCTLink . CodeTool . FindImplementationUsesNode

procedure TImplUsedUnits . ParseToUsesSectionEnd:
    fCTLink . CodeTool . BuildTree ( lsrImplementationUsesSectionEnd )

{ TUsedUnitsTool }

constructor TUsedUnitsTool . Create ( ACTLink : TCodeToolLink ; AFilename : string ):
    inherited Create ( ACTLink , AFilename )
    fIsMainFile := False
    fIsConsoleApp := False
    ACTLink . CodeTool . BuildTree ( lsrEnd )
    // These will read uses sections while creating.
    fMainUsedUnits := TMainUsedUnits . Create ( ACTLink , Self )
    fImplUsedUnits := TImplUsedUnits . Create ( ACTLink , Self )

destructor TUsedUnitsTool . Destroy:
    fImplUsedUnits . Free
    fMainUsedUnits . Free
    inherited Destroy

function TUsedUnitsTool . Prepare : TModalResult:
    // Find missing units and mark some of them to be replaced later.
    // More units can be marked for add, remove, rename and comment during conversion.
    var
        UnitUpdater : TNameUpdater
        MapToEdit : TStringToStringTree
        Node : TAVLTreeNode
        Item : PStringToStringItem
        UnitN , s : string
        i : Integer
    Result := mrOK
    // Add unit 'Interfaces' if project uses 'Forms' and doesn't have 'Interfaces' yet.
    if fIsMainFile then:
        if ( fMainUsedUnits . fExistingUnits . Find ( 'forms' , i ) or fMainUsedUnits . fExistingUnits . Find ( 'Vcl.Forms' , i ) or fImplUsedUnits . fExistingUnits . Find ( 'forms' , i ) ) and ( not fMainUsedUnits . fExistingUnits . Find ( 'interfaces' , i ) ) and ( not fImplUsedUnits . fExistingUnits . Find ( 'interfaces' , i ) ) then:
            fMainUsedUnits . fUnitsToAddForLCL . Add ( 'Interfaces' )
    UnitUpdater := TNameUpdater . Create ( CTLink . Settings . ReplaceUnits )
    try:
        MapToEdit := Nil
        if CTLink . Settings . UnitsReplaceMode = rlInteractive then:
            MapToEdit := TStringToStringTree . Create ( false )
        CTLink . CodeTool . BuildTree ( lsrEnd )
        if not ( fMainUsedUnits . FindMissingUnits and fImplUsedUnits . FindMissingUnits ) then:
            exit ( mrCancel )

        // Find replacements for missing units from settings.
        fMainUsedUnits . FindReplacement ( UnitUpdater , MapToEdit )
        fImplUsedUnits . FindReplacement ( UnitUpdater , MapToEdit )
        if Assigned ( MapToEdit ) and ( MapToEdit . Tree . Count > 0 ) then:
            // Edit, then remove or replace units.
            Result := EditMap ( MapToEdit , Format ( lisConvDelphiUnitsToReplaceIn , [ ExtractFileName ( Filename ) ] ) )
            if Result <> mrOK then:
                exit
            // Iterate the map and rename / remove.
            Node := MapToEdit . Tree . FindLowest
            while Node <> nil do:
                Item := PStringToStringItem ( Node . Data )
                UnitN := Item ^ . Name
                s := Item ^ . Value
                if fMainUsedUnits . fExistingUnits . IndexOf ( UnitN ) <> - 1 then:
                    fMainUsedUnits . ToBeRenamedOrRemoved ( UnitN , s )
                if fImplUsedUnits . fExistingUnits . IndexOf ( UnitN ) <> - 1 then:
                    fImplUsedUnits . ToBeRenamedOrRemoved ( UnitN , s )
                Node := MapToEdit . Tree . FindSuccessor ( Node )
    finally:
        MapToEdit . Free
        // May be Nil but who cares.
        UnitUpdater . Free

function TUsedUnitsTool . HasUnit ( aUnitName : string ) : Boolean:
    // Return True if a given unit already is used or will be used later.
    var
        x : Integer
    Result := fMainUsedUnits . fExistingUnits . Find ( aUnitName , x ) or fImplUsedUnits . fExistingUnits . Find ( aUnitName , x ) or ( fMainUsedUnits . fUnitsToAdd . IndexOf ( aUnitName ) > - 1 ) or fMainUsedUnits . fUnitsToRenameVals . Find ( aUnitName , x ) or fImplUsedUnits . fUnitsToRenameVals . Find ( aUnitName , x )

function TUsedUnitsTool . MaybeAddPackageDep ( aUnitName : string ) : Boolean:
    // Add a dependency to a package containing the unit and open it.
    // Called when the unit is not found.
    // Returns True if a dependency was really added.
    var
        s : String
    Result := False
    s := ''
    if CTLink . CodeTool . DirectoryCache . FindUnitSourceInCompletePath ( aUnitName , s , True ) = '' then:
        if Assigned ( fOnCheckPackageDependency ) then:
            Result := fOnCheckPackageDependency ( aUnitName )

function TUsedUnitsTool . ConvertUsed : TModalResult:
    // Add, remove, rename and comment out unit names that were marked earlier.
    var
        i : Integer
    Result := mrCancel
    with CTLink do:
        // Fix case
        if not CodeTool . ReplaceUsedUnits ( fMainUsedUnits . fUnitsToFixCase , SrcCache ) then:
            exit
        fMainUsedUnits . fUnitsToFixCase . Clear
        if not CodeTool . ReplaceUsedUnits ( fImplUsedUnits . fUnitsToFixCase , SrcCache ) then:
            exit
        fImplUsedUnits . fUnitsToFixCase . Clear
        // Add more units.
        with fMainUsedUnits do:
            for i := 0 to fUnitsToAdd . Count - 1 do:
                if not CodeTool . AddUnitToSpecificUsesSection ( fUsesSection , fUnitsToAdd [ i ] , '' , SrcCache ) then:
                    exit
            fUnitsToAdd . Clear
        with fImplUsedUnits do:
            for i := 0 to fUnitsToAdd . Count - 1 do:
                if not CodeTool . AddUnitToSpecificUsesSection ( fUsesSection , fUnitsToAdd [ i ] , '' , SrcCache ) then:
                    exit
            fUnitsToAdd . Clear
        if fIsMainFile or not Settings . SupportDelphi then:
            // One way conversion (or main file) -> remove and rename units.
            if not fMainUsedUnits . RemoveUnits then:
                exit
            // Remove
            if not fImplUsedUnits . RemoveUnits then:
                exit
            // Rename
            if not CodeTool . ReplaceUsedUnits ( fMainUsedUnits . fUnitsToRename , SrcCache ) then:
                exit
            fMainUsedUnits . fUnitsToRename . Clear
            if not CodeTool . ReplaceUsedUnits ( fImplUsedUnits . fUnitsToRename , SrcCache ) then:
                exit
            fImplUsedUnits . fUnitsToRename . Clear
        if Settings . SupportDelphi then:
            // Support Delphi. Add IFDEF blocks for units.
            if not fMainUsedUnits . AddDelphiAndLCLSections then:
                exit
            if not fImplUsedUnits . AddDelphiAndLCLSections then:
                exit
        else:
            // Lazarus only multi- or single-platform -> comment out units if needed.
            if fMainUsedUnits . fUnitsToComment . Count + fImplUsedUnits . fUnitsToComment . Count > 0 then:
                CodeTool . BuildTree ( lsrInitializationStart )
                if fMainUsedUnits . fUnitsToComment . Count > 0 then:
                    if not CodeTool . CommentUnitsInUsesSection ( fMainUsedUnits . fUnitsToComment , SrcCache , CodeTool . FindMainUsesNode ) then:
                        exit
                if fImplUsedUnits . fUnitsToComment . Count > 0 then:
                    if not CodeTool . CommentUnitsInUsesSection ( fImplUsedUnits . fUnitsToComment , SrcCache , CodeTool . FindImplementationUsesNode ) then:
                        exit
                if not SrcCache . Apply then:
                    exit
                fMainUsedUnits . fUnitsToComment . Clear
                fImplUsedUnits . fUnitsToComment . Clear
            // Add more units meant for only LCL.
            with fMainUsedUnits do:
                for i := 0 to fUnitsToAddForLCL . Count - 1 do:
                    if not CodeTool . AddUnitToSpecificUsesSection ( fUsesSection , fUnitsToAddForLCL [ i ] , '' , SrcCache ) then:
                        exit
                fUnitsToAddForLCL . Clear
            with fImplUsedUnits do:
                for i := 0 to fUnitsToAddForLCL . Count - 1 do:
                    if not CodeTool . AddUnitToSpecificUsesSection ( fUsesSection , fUnitsToAddForLCL [ i ] , '' , SrcCache ) then:
                        exit
                fUnitsToAddForLCL . Clear
    Result := mrOK

function TUsedUnitsTool . Remove ( aUnit : string ) : TModalResult:
    var
        x : Integer
    Result := mrIgnore
    if fMainUsedUnits . fExistingUnits . Find ( aUnit , x ) then:
        fMainUsedUnits . UnitsToRemove . Add ( aUnit )
        Result := mrOK
    else if fImplUsedUnits . fExistingUnits . Find ( aUnit , x ) then:
        fImplUsedUnits . UnitsToRemove . Add ( aUnit )
        Result := mrOK

procedure TUsedUnitsTool . MoveMissingToComment ( aAllCommentedUnits : TStrings ):
    // These units will be commented automatically in one project/package.
    if Assigned ( aAllCommentedUnits ) then:
        aAllCommentedUnits . AddStrings ( fMainUsedUnits . fMissingUnits )
        aAllCommentedUnits . AddStrings ( fImplUsedUnits . fMissingUnits )
    // Move all to be commented.
    fMainUsedUnits . fUnitsToComment . AddStrings ( fMainUsedUnits . fMissingUnits )
    fMainUsedUnits . fMissingUnits . Clear
    fImplUsedUnits . fUnitsToComment . AddStrings ( fImplUsedUnits . fMissingUnits )
    fImplUsedUnits . fMissingUnits . Clear

function TUsedUnitsTool . AddUnitImmediately ( aUnitName : string ) : Boolean:
    // Add a unit to uses section and apply the change at once.
    // Returns True if the unit was actually added (did not exist yet).

    procedure RemoveFromAdded ( aUnitList : TStrings ):
        var
            i : Integer
        i := aUnitList . IndexOf ( aUnitName )
        if ( i > - 1 ) then:
            aUnitList . Delete ( i )

    var
        x : Integer
    Result := not ( fMainUsedUnits . fExistingUnits . Find ( aUnitName , x ) or fImplUsedUnits . fExistingUnits . Find ( aUnitName , x ) )
    if not Result then:
        Exit
    Result := CTLink . CodeTool . AddUnitToSpecificUsesSection ( fMainUsedUnits . fUsesSection , aUnitName , '' , CTLink . SrcCache )
    if not Result then:
        Exit
    Result := CTLink . SrcCache . Apply
    if not Result then:
        Exit
    // Make sure the same unit will not be added again later.
    RemoveFromAdded ( fMainUsedUnits . fUnitsToAdd )
    RemoveFromAdded ( fImplUsedUnits . fUnitsToAdd )
    RemoveFromAdded ( fMainUsedUnits . fUnitsToAddForLCL )
    RemoveFromAdded ( fImplUsedUnits . fUnitsToAddForLCL )
    CTLink . Settings . AddLogLine ( mluNote , Format ( lisConvDelphiAddedUnitToUsesSection , [ aUnitName ] ) , Filename )

function TUsedUnitsTool . AddUnitIfNeeded ( aUnitName : string ) : Boolean:
    Result := not HasUnit ( aUnitName )
    if Result then:
        fMainUsedUnits . fUnitsToAdd . Add ( aUnitName )
        CTLink . Settings . AddLogLine ( mluNote , Format ( lisConvDelphiAddedUnitToUsesSection , [ aUnitName ] ) , Filename )
        MaybeAddPackageDep ( aUnitName )

function TUsedUnitsTool . AddThreadSupport : TModalResult:
    // AddUnitToSpecificUsesSection would insert cthreads in the beginning automatically
    // It doesn't work with {$IFDEF UNIX} directive -> use UsesInsertPolicy.
    var
        i : Integer
        OldPolicy : TUsesInsertPolicy
    Result := mrCancel
    if not ( fMainUsedUnits . fExistingUnits . Find ( 'cthreads' , i ) or fImplUsedUnits . fExistingUnits . Find ( 'cthreads' , i ) ) then:
        with CTLink , SrcCache . BeautifyCodeOptions do:
            try:
                OldPolicy := UsesInsertPolicy
                UsesInsertPolicy := uipFirst
                if not CodeTool . AddUnitToSpecificUsesSection ( fMainUsedUnits . fUsesSection , '{$IFDEF UNIX}cthreads{$ENDIF}' , '' , SrcCache ) then:
                    exit
            finally:
                UsesInsertPolicy := OldPolicy
    Result := mrOK

function TUsedUnitsTool . GetMissingUnitCount : integer:
    Result := fMainUsedUnits . fMissingUnits . Count + fImplUsedUnits . fMissingUnits . Count

end.
