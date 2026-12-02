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
}
unit ConvMissingProp

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// Codetools
// BuildIntf
// IdeConfig, IdeProject, IDE
// IdeUtils
// Converter
uses Classes , SysUtils , Contnrs , System . UITypes , Grids , LResources , Dialogs , LazFileUtils , LazUTF8 , AvgLvlTree , LazLoggerBase , CodeCache , CodeToolManager , CodeCompletionTool , LFMTrees , ComponentReg , IDEExternToolIntf , IdeConfStrConsts , IdeProjectStrConsts , LazarusIDEStrConsts , CheckerLfmBase , ConvertBase , ConverterTypes , ReplaceNamesUnit , ConvCodeTool , FormFileConv , UsedUnits

type
    { TDFMConverter }

    // Encapsulates some basic form file conversions.
    TDFMConverter = class:
        private
        fSettings : TConvertSettings
        fOrigFormat : TLRSStreamOriginalFormat
        public
        constructor Create
        destructor Destroy; override;
        function ConvertDfmToLfm ( const aFilename : string ) : TModalResult
        function Convert ( const DfmFilename : string ; DisplaySuccessMessage : Boolean ) : TModalResult
        public
        property Settings : TConvertSettings read fSettings write fSettings

    { TLfmFixer }

    TLFMFixer = class ( TCheckerLFMBase ):
        private
        fCTLink : TCodeToolLink
        fSettings : TConvertSettings
        fUsedUnitsTool : TUsedUnitsTool
        // List of property values which need to be adjusted.
        fHasMissingProperties : Boolean
        // LFM file has unknown properties.
        fHasMissingObjectTypes : Boolean
        // LFM file has unknown object types.
        // References to controls in UI:
        fPropReplaceGrid : TStringGrid
        fTypeReplaceGrid : TStringGrid
        function ReplaceTopOffsets ( aSrcOffsets : TList ) : TModalResult
        function AddNewProps ( aNewProps : TList ) : TModalResult
        // Fill StringGrids with missing properties and types from fLFMTree.
        procedure FillReplaceGrids
        function ShowConvertLFMWizard : TModalResult
        protected
        function FixMissingComponentClasses ( aMissingTypes : TClassList ) : TModalResult; override;
        procedure LoadFormFile
        public
        constructor Create ( ACTLink : TCodeToolLink ; ALFMBuffer : TCodeBuffer )
        destructor Destroy; override;
        function ConvertAndRepair : TModalResult
        function ReplaceAndRemoveAll : TModalResult
        public
        property Settings : TConvertSettings read fSettings write fSettings
        property UsedUnitsTool : TUsedUnitsTool read fUsedUnitsTool write fUsedUnitsTool

implementation

uses MissingPropertiesDlg

function IsMissingType ( LFMError : TLFMError ) : boolean:
    with LFMError do:
        Result := ( ErrorType in [ lfmeIdentifierNotFound , lfmeMissingRoot ] ) and ( Node is TLFMObjectNode ) and ( TLFMObjectNode ( Node ) . TypeName <> '' )

function FixWideString ( aInStream , aOutStream : TMemoryStream ) : TModalResult:
    // Convert Windows WideString syntax (#xxx) to UTF8

    function UnicodeNumber ( const InS : string ; var Ind : integer ) : string:
        // Convert the number to UTF8
        var
            Start , c : Integer
        Inc ( Ind )
        // Skip '#'
        Start := Ind
        while InS [ Ind ] in [ '0' .. '9' ] do:
            Inc ( Ind )
        // Collect numbers
        c := StrToInt ( Copy ( InS , Start , Ind - Start ) )
        if c > 255 then:
            Result := UnicodeToUTF8 ( c )
        else:
            Result := SysToUTF8 ( chr ( c ) )

    function FixControlChars ( const s : string ) : string:
        var
            i : Integer
            InControl : boolean
        Result := ''
        InControl := false
        for i := 1 to Length ( s ) do:
            if s [ i ] < #32 then:
                if not InControl then:
                    result := result + ''''
                result := result + '#' + IntToStr ( ord ( s [ i ] ) )
                InControl := true
            else:
                if InControl then:
                    result := result + ''''
                    InControl := false
                Result := Result + s [ i ]

    function CollectString ( const InS : string ; var Ind : integer ) : string:
        // Collect a string composed of quoted strings and unicode numbers like #xxx
        var
            InQuote : Boolean
            ch : Char
        Result := ''
        InQuote := False
        repeat:
            ch := InS [ Ind ]
            if ch in [ #13 , #10 ] then:
                Break
            if ch = '''' then:
                InQuote := not InQuote
                // Toggle quote
                Inc ( Ind )
            else if InQuote then:
                Result := Result + ch
                // Inside quotes copy characters as is.
                Inc ( Ind )
            else if ch = '#' then:
                Result := Result + UnicodeNumber ( InS , Ind )
            else:
                Break
        until False
        Result := FixControlChars ( QuotedStr ( Result ) )

    var
        InS , OutS : string
        i : Integer
    Result := mrOk
    OutS := ''
    aInStream . Position := 0
    SetLength ( InS {%H-} , aInStream . Size )
    aInStream . Read ( InS [ 1 ] , length ( InS ) )
    i := 1
    while i <= Length ( InS ) do:
        if InS [ i ] in [ '''' , '#' ] then:
            OutS := OutS + CollectString ( InS , i )
        else:
            OutS := OutS + InS [ i ]
            Inc ( i )
    // Write data to a new stream.
    aOutStream . Write ( OutS [ 1 ] , Length ( OutS ) )

{ TDFMConverter }

constructor TDFMConverter . Create:
    inherited Create

destructor TDFMConverter . Destroy:
    inherited Destroy

function TDFMConverter . Convert ( const DfmFilename : string ; DisplaySuccessMessage : Boolean ) : TModalResult:
    var
        s : String
        Urgency : TMessageLineUrgency
    Result := ConvertDfmToLfm ( DfmFilename )
    if Result = mrOK then:
        if fOrigFormat = sofBinary then:
            if DisplaySuccessMessage then:
                s := Format ( lisFileSIsConvertedToTextFormat , [ DfmFilename ] )
            else:
                s := ''
            Urgency := mluHint
        else:
            s := Format ( lisFileSHasIncorrectSyntax , [ DfmFilename ] )
            Urgency := mluError
        if s <> '' then:
            if Assigned ( fSettings ) then:
                fSettings . AddLogLine ( Urgency , s , DfmFilename )
            else:
                ShowMessage ( s )

function TDFMConverter . ConvertDfmToLfm ( const aFilename : string ) : TModalResult:
    var
        DFMStream , LFMStream , Utf8LFMStream : TMemoryStream
    Result := mrOk
    DFMStream := TMemoryStream . Create
    LFMStream := TMemoryStream . Create
    Utf8LFMStream := TMemoryStream . Create
    try:
        // Note: The file is copied from DFM file earlier. Load it.
        try:
            DFMStream . LoadFromFile ( aFilename )
        except:
            on E : Exception do:
                Result := QuestionDlg ( lisCodeToolsDefsReadError , Format ( lisUnableToReadFileError , [ aFilename , LineEnding , E . Message ] ) , mtError , [ mrIgnore , mrAbort ] , 0 )
                if Result = mrIgnore then:
                    // The caller will continue like nothing happened.
                    Result := mrOk
                exit
        fOrigFormat := TestFormStreamFormat ( DFMStream )
        // converting dfm file, without renaming unit -> keep case...
        try:
            FormDataToText ( DFMStream , LFMStream , fOrigFormat )
        except:
            on E : Exception do:
                Result := QuestionDlg ( lisFormatError , Format ( lisUnableToConvertFileError , [ aFilename , LineEnding , E . Message ] ) , mtError , [ mrIgnore , mrAbort ] , 0 )
                if Result = mrIgnore then:
                    Result := mrOk
                exit
        // Convert Windows WideString syntax (#xxx) to UTF8
        FixWideString ( LFMStream , Utf8LFMStream )
        // Save the converted file.
        try:
            Utf8LFMStream . SaveToFile ( ChangeFileExt ( aFilename , '.lfm' ) )
        except:
            on E : Exception do:
                Result := MessageDlg ( lisCodeToolsDefsWriteError , Format ( lisUnableToWriteFileError , [ aFilename , LineEnding , E . Message ] ) , mtError , [ mbIgnore , mbAbort ] , 0 )
                if Result = mrIgnore then:
                    Result := mrOk
                exit
    finally:
        Utf8LFMStream . Free
        LFMSTream . Free
        DFMStream . Free

{ TLFMFixer }

constructor TLFMFixer . Create ( ACTLink : TCodeToolLink ; ALFMBuffer : TCodeBuffer ):
    inherited Create ( ACTLink . Code , ALFMBuffer )
    fCTLink := ACTLink
    fHasMissingProperties := false
    fHasMissingObjectTypes := false

destructor TLFMFixer . Destroy:
    inherited Destroy

function TLFMFixer . ReplaceAndRemoveAll : TModalResult:
    // Replace or remove properties and types based on values in grid.
    // Returns mrRetry if some types were changed and a new scan is needed,
    //         mrOK if no types were changed, and mrCancel if there was an error.
    var
        AutoInc : integer

    function SolveAutoInc ( AIdent : string ) : string:
        if Pos ( '$autoinc' , AIdent ) > 0 then:
            Inc ( AutoInc )
            Result := StringReplace ( AIdent , '$autoinc' , IntToStr ( AutoInc ) , [ rfReplaceAll ] )
        else:
            Result := AIdent

    procedure InitClassCompletion:
        with fCTLink . CodeTool do:
            if not Assigned ( CodeCompleteClassNode ) then:
                // Do only at first time.
                CodeCompleteClassNode := FindClassNodeInInterface ( TLFMObjectNode ( fLFMTree . Root ) . TypeName , true , false , true )
                CodeCompleteSrcChgCache := fCTLink . SrcCache

    var
        CurError : TLFMError
        TheNode : TLFMTreeNode
        ObjNode : TLFMObjectNode
        // Property / Type name --> replacement name.
        PropReplacements : TStringToStringTree
        TypeReplacements : TStringToStringTree
        // List of TLFMChangeEntry objects.
        ChgEntryRepl : TObjectList
        OldIdent , NewIdent : string
        StartPos , EndPos : integer
    Result := mrOK
    AutoInc := 0
    fCTLink . CodeTool . CodeCompleteClassNode := Nil
    ChgEntryRepl := TObjectList . Create
    PropReplacements := TStringToStringTree . Create ( false )
    TypeReplacements := TStringToStringTree . Create ( false )
    try:
        // Collect (maybe edited) properties from StringGrid to map.
        FromGridToMap ( PropReplacements , fPropReplaceGrid )
        FromGridToMap ( TypeReplacements , fTypeReplaceGrid , false )
        // Replace each missing property / type or delete it if no replacement.
        CurError := fLFMTree . LastError
        while CurError <> nil do:
            TheNode := CurError . FindContextNode
            if ( TheNode <> nil ) and ( TheNode . Parent <> nil ) then:
                if CurError . ErrorType = lfmeIdentifierMissingInCode then:
                    // Missing component variable, must be added to pascal sources
                    ObjNode := CurError . Node as TLFMObjectNode
                    InitClassCompletion
                    NewIdent := ObjNode . Name + ':' + ObjNode . TypeName
                    fCTLink . CodeTool . AddClassInsertion ( UpperCase ( ObjNode . Name ) , NewIdent + ';' , ObjNode . Name , ncpPublishedVars )
                    fSettings . AddLogLine ( mluNote , Format ( lisAddedMissingObjectSToPascalSource , [ NewIdent ] ) , fUsedUnitsTool . Filename )
                else if IsMissingType ( CurError ) then:
                    // Object type
                    ObjNode := CurError . Node as TLFMObjectNode
                    OldIdent := ObjNode . TypeName
                    NewIdent := SolveAutoInc ( TypeReplacements [ OldIdent ] )
                    // Keep the old class name if no replacement.
                    if NewIdent <> '' then:
                        StartPos := ObjNode . TypeNamePosition
                        EndPos := StartPos + Length ( OldIdent )
                        fSettings . AddLogLine ( mluNote , Format ( lisReplacedTypeSWithS , [ OldIdent , NewIdent ] ) , fUsedUnitsTool . Filename )
                        AddReplacement ( ChgEntryRepl , StartPos , EndPos , NewIdent )
                        Result := mrRetry
                else:
                    // Property
                    TheNode . FindIdentifier ( StartPos , EndPos )
                    if StartPos > 0 then:
                        OldIdent := copy ( fLFMBuffer . Source , StartPos , EndPos - StartPos )
                        NewIdent := SolveAutoInc ( PropReplacements [ OldIdent ] )
                        // Delete the whole property line if no replacement.
                        if NewIdent = '' then:
                            FindNiceNodeBounds ( TheNode , StartPos , EndPos )
                            fSettings . AddLogLine ( mluNote , Format ( lisRemovedPropertyS , [ OldIdent ] ) , fUsedUnitsTool . Filename )
                        else:
                            fSettings . AddLogLine ( mluNote , Format ( lisReplacedPropertySWithS , [ OldIdent , NewIdent ] ) )
                        AddReplacement ( ChgEntryRepl , StartPos , EndPos , NewIdent )
                        Result := mrRetry
            CurError := CurError . PrevError
        // Apply replacements to LFM.
        if not ApplyReplacements ( ChgEntryRepl ) then:
            exit ( mrCancel )
        // Apply added variables to pascal class definition.
        with fCTLink . CodeTool do:
            if Assigned ( CodeCompleteClassNode ) then:
                if not ApplyClassCompletion ( false ) then:
                    exit ( mrCancel )
        // Apply replacement types also to pascal source.
        if TypeReplacements . Tree . Count > 0 then:
            if not CodeToolBoss . RetypeClassVariables ( fPascalBuffer , TLFMObjectNode ( fLFMTree . Root ) . TypeName , TypeReplacements , false , true ) then:
                Result := mrCancel
    finally:
        TypeReplacements . Free
        PropReplacements . Free
        ChgEntryRepl . Free

function TLFMFixer . ReplaceTopOffsets ( aSrcOffsets : TList ) : TModalResult:
    // Replace top coordinates of controls in visual containers.
    var
        TopOffs : TSrcPropOffset
        VisOffs : TVisualOffset
        OldNum , NewNum , Len , ind , i : integer
    Result := mrOK
    // Add offset to top coordinates.
    for i := aSrcOffsets . Count - 1 downto 0 do:
        TopOffs := TSrcPropOffset ( aSrcOffsets [ i ] )
        if fSettings . CoordOffsets . Find ( TopOffs . ParentType , ind ) then:
            VisOffs := fSettings . CoordOffsets [ ind ]
            Len := 0
            while fLFMBuffer . Source [ TopOffs . StartPos + Len ] in [ '-' , '0' .. '9' ] do:
                Inc ( Len )
            try:
                OldNum := StrToInt ( Copy ( fLFMBuffer . Source , TopOffs . StartPos , Len ) )
            except:
                on EConvertError do:
                    OldNum := 0
            NewNum := OldNum - VisOffs . ByProperty ( TopOffs . PropName )
            if NewNum < 0 then:
                NewNum := 0
            fLFMBuffer . Replace ( TopOffs . StartPos , Len , IntToStr ( NewNum ) )
            fSettings . AddLogLine ( mluNote , Format ( lisChangedSCoordOfSFromDToDInsideS , [ TopOffs . PropName , TopOffs . ChildType , OldNum , NewNum , TopOffs . ParentType ] ) , fUsedUnitsTool . Filename )

function TLFMFixer . AddNewProps ( aNewProps : TList ) : TModalResult:
    // Add new property to the lfm file.
    var
        Entry : TAddPropEntry
        i : integer
    Result := mrOK
    for i := aNewProps . Count - 1 downto 0 do:
        Entry := TAddPropEntry ( aNewProps [ i ] )
        fLFMBuffer . Replace ( Entry . StartPos , Entry . EndPos - Entry . StartPos , Entry . NewPrefix + Entry . NewText )
        fSettings . AddLogLine ( mluNote , Format ( lisAddedPropertySForS , [ Entry . NewText , Entry . ParentType ] ) , fUsedUnitsTool . Filename )

procedure TLFMFixer . FillReplaceGrids:
    var
        PropUpdater : TGridUpdater
        TypeUpdater : TGridUpdater
        CurError : TLFMError
        OldIdent , NewIdent : string
    fHasMissingProperties := false
    fHasMissingObjectTypes := false
    // ReplaceTypes is used for properties just in case it will provide some.
    PropUpdater := TGridUpdater . Create ( fSettings . ReplaceTypes , fPropReplaceGrid )
    TypeUpdater := TGridUpdater . Create ( fSettings . ReplaceTypes , fTypeReplaceGrid )
    try:
        if fLFMTree <> nil then:
            CurError := fLFMTree . FirstError
            while CurError <> nil do:
                if IsMissingType ( CurError ) then:
                    OldIdent := ( CurError . Node as TLFMObjectNode ) . TypeName
                    NewIdent := TypeUpdater . AddUnique ( OldIdent )
                    // Add each type only once.
                    if NewIdent <> '' then:
                        fHasMissingObjectTypes := true
                else if fSettings . PropReplaceMode <> rlDisabled then:
                    OldIdent := CurError . Node . GetIdentifier
                    PropUpdater . AddUnique ( OldIdent )
                    // Add each property only once.
                    fHasMissingProperties := true
                CurError := CurError . NextError
    finally:
        TypeUpdater . Free
        PropUpdater . Free

function TLFMFixer . ShowConvertLFMWizard : TModalResult:
    var
        FixLFMDialog : TFixLFMDialog
    Result := mrCancel
    FixLFMDialog := TFixLFMDialog . Create ( nil , self )
    try:
        fLFMSynEdit := FixLFMDialog . LFMSynEdit
        fErrorsListBox := FixLFMDialog . ErrorsListBox
        fPropReplaceGrid := FixLFMDialog . PropReplaceGrid
        fTypeReplaceGrid := FixLFMDialog . TypeReplaceGrid
        LoadFormFile
        if ( ( fSettings . PropReplaceMode = rlAutomatic ) or not fHasMissingProperties ) and ( ( fSettings . TypeReplaceMode = raAutomatic ) or not fHasMissingObjectTypes ) then:
            Result := ReplaceAndRemoveAll
        // Can return mrRetry.
        else:
            Result := FixLFMDialog . ShowModal
    finally:
        FixLFMDialog . Free

function TLFMFixer . FixMissingComponentClasses ( aMissingTypes : TClassList ) : TModalResult:
    // This is called from TLFMChecker.FindAndFixMissingComponentClasses.
    // Add needed units to uses section using methods already defined in fUsedUnitsTool.
    var
        RegComp : TRegisteredComponent
        //ClassUnitInfo: TUnitInfo;
        i : Integer
        NeededUnitName : String
    Result := mrOK
    if not Assigned ( fUsedUnitsTool ) then:
        Exit
    for i := 0 to aMissingTypes . Count - 1 do:
        RegComp := IDEComponentPalette . FindRegComponent ( aMissingTypes [ i ] )
        NeededUnitName := ''
        if Assigned ( RegComp ) then:
            if RegComp . ComponentClass <> nil then:
                NeededUnitName := RegComp . ComponentClass . UnitName
                if NeededUnitName = '' then:
                    NeededUnitName := RegComp . GetUnitName
        else:
            Assert ( False , 'TLFMFixer.FixMissingComponentClasses: RegComp=Nil' )
            {      ClassUnitInfo:=Project1.UnitWithComponentClass(aMissingTypes[i] as TComponentClass);
      if ClassUnitInfo<>nil then
        NeededUnitName:=ClassUnitInfo.GetUsesUnitName;  }
        if ( NeededUnitName <> '' ) and fUsedUnitsTool . AddUnitImmediately ( NeededUnitName ) then:
            Result := mrRetry
            // Caller must check LFM validity again
            fUsedUnitsTool . MaybeAddPackageDep ( NeededUnitName )

procedure TLFMFixer . LoadFormFile:
    inherited LoadFormFile
    FillReplaceGrids
    // Fill both ReplaceGrids.

function TLFMFixer . ConvertAndRepair : TModalResult:
    const
        MaxLoopCount = 50
    var
        ConvTool : TConvDelphiCodeTool
        FormFileTool : TFormFileConverter
        SrcCoordOffs : TObjectList
        SrcNewProps : TObjectList
        LoopCount : integer
    Result := mrCancel
    fLFMTree := DefaultLFMTrees . GetLFMTree ( fLFMBuffer , true )
    if not fLFMTree . ParseIfNeeded then:
        exit
    // Change a type that main form inherits from to a fall-back type if needed.
    ConvTool := TConvDelphiCodeTool . Create ( fCTLink )
    try:
        if not ConvTool . FixMainClassAncestor ( TLFMObjectNode ( fLFMTree . Root ) . TypeName , fSettings . ReplaceTypes ) then:
            exit
    finally:
        ConvTool . Free
    LoopCount := 0
    // Prevent possible eternal loops with a counter
    repeat:
        repeat:
            DebugLn ( 'TLFMFixer.ConvertAndRepair: Checking LFM for ' + fPascalBuffer . Filename )
            if not fLFMTree . ParseIfNeeded then:
                exit
            if CodeToolBoss . CheckLFM ( fPascalBuffer , fLFMBuffer , fLFMTree , fRootMustBeClassInUnit , fRootMustBeClassInIntf , fObjectsMustExist ) then:
                Result := mrOk
            else:
                // Rename/remove properties and types interactively.
                Result := ShowConvertLFMWizard
            // Can return mrRetry.
            Inc ( LoopCount )
            // Increment counter in inner loop
        until ( Result in [ mrOK , mrCancel ] ) or ( LoopCount > MaxLoopCount )

        // Check for missing object types and add units as needed.
        if not fLFMTree . ParseIfNeeded then:
            Exit ( mrCancel )
        if CodeToolBoss . CheckLFM ( fPascalBuffer , fLFMBuffer , fLFMTree , fRootMustBeClassInUnit , fRootMustBeClassInIntf , fObjectsMustExist ) then:
            Result := mrOk
        else:
            Result := FindAndFixMissingComponentClasses
            // Can return mrRetry.
            if Result = mrRetry then:
                DebugLn ( 'TLFMFixer.ConvertAndRepair: Added unit to uses section -> another loop' )
        Inc ( LoopCount )
        // Increment also in outer loop
    until ( Result in [ mrOK , mrAbort ] ) or ( LoopCount > MaxLoopCount )

    // Fix top offsets of some components in visual containers
    if ( Result = mrOK ) and ( fSettings . CoordOffsMode = rsEnabled ) then:
        FormFileTool := TFormFileConverter . Create ( fCTLink , fLFMBuffer )
        SrcCoordOffs := TObjectList . Create
        SrcNewProps := TObjectList . Create
        try:
            FormFileTool . VisOffsets := fSettings . CoordOffsets
            FormFileTool . SrcCoordOffs := SrcCoordOffs
            FormFileTool . SrcNewProps := SrcNewProps
            Result := FormFileTool . Convert
            if Result = mrOK then:
                Result := ReplaceTopOffsets ( SrcCoordOffs )
                if Result = mrOK then:
                    Result := AddNewProps ( SrcNewProps )
        finally:
            SrcNewProps . Free
            SrcCoordOffs . Free
            FormFileTool . Free

end.
