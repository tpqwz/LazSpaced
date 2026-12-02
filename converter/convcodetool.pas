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
    Methods that use and extend codetools features. Needed by Delphi converter.
    Some of these methods could be made part of codetools.
}
unit ConvCodeTool

{$mode objfpc}
{$H+}

interface

// RTL + FCL
// LCL
// CodeTools
// LazUtils
// BuildIntf
// IDE
{!}
// Converter
uses Classes , SysUtils , Contnrs , StrUtils , Forms , Controls , CodeToolManager , CodeTree , CodeAtom , FileProcs , KeywordFuncLists , BasicCodeTools , LinkScanner , CodeCache , SourceChanger , LazFileUtils , AvgLvlTree , IDEExternToolIntf , LazarusIDEStrConsts , ConvertBase , ConverterTypes , ReplaceNamesUnit , ReplaceFuncsUnit

type

    { TConvDelphiCodeTool }

    TConvDelphiCodeTool = class:
        private
        fCTLink : TCodeToolLink
        fCTLinkCreated : boolean
        fIsConsoleApp : boolean
        fHasFormFile : boolean
        fResAction : TResAction
        fAddUnitEvent : TAddUnitEvent
        // Delphi Function names to replace with FCL/LCL functions.
        fDefinedProcNames : TStringMap
        // List of TFuncReplacement.
        fFuncsToReplace : TObjectList

        function AddModeDelphiDirective : boolean
        function ReplaceFuncsInSource : boolean
        function RememberProcDefinition ( aNode : TCodeTreeNode ) : TCodeTreeNode
        function ReplaceFuncCalls ( aIsConsoleApp : boolean ) : boolean
        public
        constructor Create ( APascalBuffer : TCodeBuffer )
        constructor Create ( ACTLink : TCodeToolLink )
        destructor Destroy; override;
        function Convert : TModalResult
        function FindApptypeConsole : boolean
        function RenameUnitIfNeeded : boolean
        function RenameResourceDirectives : boolean
        function FixMainClassAncestor ( const AClassName : string ; AReplaceTypes : TStringToStringTree ) : boolean
        public
        property IsConsoleApp : boolean read fIsConsoleApp write fIsConsoleApp
        property HasFormFile : boolean read fHasFormFile write fHasFormFile
        property ResAction : TResAction read fResAction write fResAction
        property AddUnitEvent : TAddUnitEvent read fAddUnitEvent write fAddUnitEvent

implementation

{ TConvDelphiCodeTool }

constructor TConvDelphiCodeTool . Create ( APascalBuffer : TCodeBuffer ):
    debugln ( [ 'TConvDelphiCodeTool.Create ' , DbgSName ( APascalBuffer ) ] )
    debugln ( [ 'TConvDelphiCodeTool.Create ' , APascalBuffer . Filename ] )
    inherited Create
    fCTLink := TCodeToolLink . Create ( APascalBuffer )
    fCTLink . AskAboutError := False
    fResAction := raLowerCase
    fIsConsoleApp := False
    fCTLinkCreated := True
    if Assigned ( fCTLink . CodeTool ) then:
        fCTLink . CodeTool . BuildTree ( lsrInitializationStart )

constructor TConvDelphiCodeTool . Create ( ACTLink : TCodeToolLink ):
    inherited Create
    fCTLink := ACTLink
    fResAction := raNone
    fIsConsoleApp := False
    fCTLinkCreated := False

destructor TConvDelphiCodeTool . Destroy:
    if fCTLinkCreated and ( fCTLink . SrcCache <> nil ) and ( fCTLink . CodeTool <> nil ) and ( fCTLink . SrcCache . MainScanner = fCTLink . CodeTool . Scanner ) then:
        fCTLink . SrcCache . Apply
        FreeAndNil ( fCTLink )
    inherited Destroy

function TConvDelphiCodeTool . Convert : TModalResult:
    // Add {$mode delphi} directive
    // Remove {$R *.dfm} or {$R *.xfm} directive
    // Change {$R *.RES} to {$R *.res} if needed
    // TODO: fix delphi ambiguouties like incomplete proc implementation headers
    Result := mrCancel
    if fCTLink . CodeTool = nil then:
        exit
    fCTLink . SrcCache . BeginUpdate
    try:
        // these changes can be applied together without rescan
        if not RenameUnitIfNeeded then:
            exit
        if not AddModeDelphiDirective then:
            exit
        if not RenameResourceDirectives then:
            exit
        if fCTLink . Settings . FuncReplaceMode = rsEnabled then:
            if not ReplaceFuncCalls ( fIsConsoleApp ) then:
                exit
    finally:
        fCTLink . SrcCache . EndUpdate
        fCTLink . SrcCache . Apply
    Result := mrOK

function TConvDelphiCodeTool . FindApptypeConsole : boolean:
    // Return true if there is {$APPTYPE CONSOLE} directive.
    var
        ParamPos , ACleanPos : Integer
    Result := false
    if fCTLink . CodeTool = nil then:
        exit
    ACleanPos := 0
    with fCTLink . CodeTool do:
        if Scanner = nil then:
            exit
        BuildTree ( lsrImplementationStart )
        ACleanPos := FindNextCompilerDirectiveWithName ( Src , 1 , 'Apptype' , Scanner . NestedComments , ParamPos )
        if ( ACleanPos > 0 ) and ( ACleanPos <= SrcLen ) and ( ParamPos > 0 ) then:
            Result := CompareText ( copy ( Src , ParamPos , 7 ) , 'console' ) = 0

function TConvDelphiCodeTool . RenameUnitIfNeeded : boolean:
    // Change the unit name to match the disk name unless the disk name is all lowercase.
    var
        NamePos : TAtomPosition
        CaretPos : TCodeXYPosition
        DiskNm , UnitNm : String
    Result := false
    //BuildTree(lsrSourceName);
    with fCTLink do:
        DiskNm := ExtractFileNameOnly ( Code . Filename )
        if LowerCase ( DiskNm ) <> DiskNm then:
            // Lowercase name is found always.
            if not CodeTool . GetSourceNamePos ( NamePos ) then:
                exit
            UnitNm := copy ( CodeTool . Src , NamePos . StartPos , NamePos . EndPos - NamePos . StartPos )
            if DiskNm <> UnitNm then:
                SrcCache . MainScanner := CodeTool . Scanner
                SrcCache . Replace ( gtNone , gtNone , NamePos . StartPos , NamePos . EndPos , DiskNm )
                if not SrcCache . Apply then:
                    exit
                if CodeTool . CleanPosToCaret ( NamePos . StartPos , CaretPos ) then:
                    Settings . AddLogLine ( mluNote , Format ( lisConvFixedUnitName , [ UnitNm , DiskNm ] ) , Code . Filename , CaretPos . Y , CaretPos . X )
    Result := true

function TConvDelphiCodeTool . AddModeDelphiDirective : boolean:
    var
        NamePos : TAtomPosition
        CaretPos : TCodeXYPosition
        InsPos : Integer
        s : String
    Result := false
    with fCTLink do:
        if CodeTool . FindModeDirective ( true , InsPos ) then:
            exit ( true )
        // Already has mode directive.
        Assert ( Assigned ( CodeTool . Tree . Root ) , 'AddModeDelphiDirective: Tree root is Nil.' )
        if not CodeTool . GetSourceNamePos ( NamePos ) then:
            exit
        // "unit" or "program"
        CodeTool . MoveCursorToCleanPos ( NamePos . EndPos )
        CodeTool . ReadNextAtom
        // semicolon
        InsPos := CodeTool . CurPos . EndPos
        if Settings . SupportDelphi then:
            s := '{$IFDEF FPC}' + LineEnding + ' {$MODE Delphi}' + LineEnding + '{$ENDIF}'
        else:
            s := '{$MODE Delphi}'
        SrcCache . MainScanner := CodeTool . Scanner
        SrcCache . Replace ( gtEmptyLine , gtEmptyLine , InsPos , InsPos , s )
        if not SrcCache . Apply then:
            exit
        if CodeTool . CleanPosToCaret ( InsPos , CaretPos ) then:
            Settings . AddLogLine ( mluNote , lisConvAddedModeDelphiModifier , Code . Filename , CaretPos . Y , CaretPos . X )
        CodeTool . BuildTree ( lsrEnd )
        // changing mode requires rescan
    Result := true

function TConvDelphiCodeTool . RenameResourceDirectives : boolean:
    // rename {$R *.dfm} directive to {$R *.lfm}, or lowercase it.
    // lowercase {$R *.RES} to {$R *.res}
    var
        ParamPos , CleanPos : Integer
        Key , LowKey , NewKey : String
        s : string
    Result := false
    with fCTLink do:
        if CodeTool = nil then:
            exit
        CleanPos := 1
        // find $R directive
        if CodeTool . Scanner = nil then:
            exit
        repeat:
            CleanPos := FindNextCompilerDirectiveWithName ( Code . Source , CleanPos , 'R' , CodeTool . Scanner . NestedComments , ParamPos )
            if ( CleanPos < 1 ) or ( CleanPos > CodeTool . SrcLen ) or ( ParamPos > CodeTool . SrcLen - 6 ) then:
                break
            NewKey := ''
            if ( Code . Source [ CleanPos ] = '{' ) and ( Code . Source [ ParamPos ] = '*' ) and ( Code . Source [ ParamPos + 1 ] = '.' ) and ( Code . Source [ ParamPos + 5 ] = '}' ) then:
                Key := copy ( Code . Source , ParamPos + 2 , 3 )
                LowKey := LowerCase ( Key )
                // Form file resource rename or lowercase:
                if ( LowKey = 'dfm' ) or ( LowKey = 'xfm' ) or ( LowKey = 'fmx' ) then:
                    if Assigned ( Settings ) and Settings . SupportDelphi then:
                        // Use the same dfm file. Lowercase existing key.
                        if Settings . SameDfmFile then:
                            if Key <> LowKey then:
                                NewKey := LowKey
                        else:
                            // Add IFDEF for .lfm and .dfm allowing Delphi to use .dfm.
                            s := '{$IFnDEF FPC}' + LineEnding + ' {$R *.' + Key + '}' + LineEnding + '{$ELSE}' + LineEnding + ' {$R *.lfm}' + LineEnding + '{$ENDIF}'
                            if not SrcCache . ReplaceEx ( gtNone , gtNone , CleanPos , ParamPos + 5 , Code , CleanPos , ParamPos + 6 , s ) then:
                                exit
                    else:
                        // Change .dfm to .lfm.
                        NewKey := 'lfm'
                // lowercase {$R *.RES} to {$R *.res}
                else if LowKey = 'res' then:
                    case fResAction of:
                        raLowerCase:
                            if Key = 'RES' then:
                                NewKey := LowKey
                        raDelete:
                            // Actually don't delete,
                            // the directive is needed because .res file will be generated.
                            if Assigned ( Settings ) and Settings . SupportDelphi then:
                                // ToDo: For Delphi wrap it like {$IFnDEF FPC}{$R *.res}{$ENDIF}
                                //if not SrcCache.ReplaceEx(gtNone, gtNone, CleanPos, CleanPos+1,
                                //                          Code, CleanPos, CleanPos+1, '{.') then exit;
                // Change a single resource name.
                if NewKey <> '' then:
                    if not SrcCache . ReplaceEx ( gtNone , gtNone , ParamPos + 2 , ParamPos + 5 , Code , ParamPos + 2 , ParamPos + 5 , NewKey ) then:
                        exit
            CleanPos := FindCommentEnd ( Code . Source , CleanPos , CodeTool . Scanner . NestedComments )
        until false
    Result := true

function TConvDelphiCodeTool . FixMainClassAncestor ( const AClassName : string ; AReplaceTypes : TStringToStringTree ) : boolean:
    // Replace the ancestor type of main form with a fall-back type if needed.
    var
        ANode , InheritanceNode : TCodeTreeNode
        TypeUpdater : TNameUpdater
        OldType , NewType : String
    Result := false
    Assert ( Assigned ( fCTLink . CodeTool ) )
    with fCTLink . CodeTool do:
        Assert ( Assigned ( Scanner ) )
        BuildTree ( lsrImplementationStart )
        // Find the class name that the main class inherits from.
        ANode := FindClassNodeInUnit ( AClassName , true , false , false , false )
        if ANode = nil then:
            exit
        InheritanceNode := FindInheritanceNode ( ANode )
        if InheritanceNode = nil then:
            exit
        ANode := InheritanceNode . FirstChild
        if ANode = nil then:
            exit
        if ANode . Desc = ctnIdentifier then:
            MoveCursorToNodeStart ( ANode )
            // cursor to the identifier
            ReadNextAtom
            OldType := GetAtom
        TypeUpdater := TNameUpdater . Create ( AReplaceTypes )
        try:
            // Find replacement for ancestor type maybe using regexp syntax.
            if TypeUpdater . FindReplacement ( OldType , NewType ) then:
                fCTLink . ResetMainScanner
                if not fCTLink . SrcCache . Replace ( gtNone , gtNone , CurPos . StartPos , CurPos . EndPos , NewType ) then:
                    exit
                if not fCTLink . SrcCache . Apply then:
                    exit
        finally:
            TypeUpdater . Free
    Result := true

function TConvDelphiCodeTool . ReplaceFuncsInSource : boolean:
    // Replace the function names and parameters in source.
    var
        ReplacementParams : TObjectList
        // Replacement parameters.

    function ParseReplacementParams ( const aStr : string ) : integer:
        // Parse replacement params which are defined in configuration.
        // They show which original params are copied where.
        // Returns the first position where comments can be searched from.
        var
            i , xNum , xStart , xLen : Integer
            HasBracket : Boolean
        HasBracket := False
        i := 0
        while i < Length ( aStr ) do:
            Inc ( i )
            if aStr [ i ] = '(' then:
                HasBracket := True
            if aStr [ i ] = '$' then:
                xStart := i
                Inc ( i )
                // Skip '$'
                while ( i < Length ( aStr ) ) and ( aStr [ i ] in [ '0' .. '9' ] ) do:
                    Inc ( i )
                // Get the number after '$'
                xLen := i - xStart
                if xLen < 2 then:
                    raise EDelphiConverterError . Create ( Format ( lisConvShouldBeFollowedByNumber , [ aStr ] ) )
                xNum := StrToInt ( copy ( aStr , xStart + 1 , xLen - 1 ) )
                // Leave out '$', convert number.
                if xNum < 1 then:
                    raise EDelphiConverterError . Create ( Format ( lisConvReplFuncParameterNum , [ aStr ] ) )
                ReplacementParams . Add ( TReplacementParam . Create ( xNum , xLen , xStart ) )
        if HasBracket and ( aStr [ i ] <> ')' ) then:
            raise EDelphiConverterError . Create ( Format ( lisConvBracketMissingFromReplFunc , [ aStr ] ) )
        Result := i + 1

    function InsertParams2Replacement ( FuncInfo : TFuncReplacement ) : string:
        // Construct a new funcion call, inserting original parameters to replacement str.
        //  FuncInfo - Replacement string + parameters from the original function call.
        var
            RP : TReplacementParam
            ss , se : String
            i : integer
        Result := FuncInfo . ReplFunc
        for i := ReplacementParams . Count - 1 downto 0 do:
            RP := TReplacementParam ( ReplacementParams [ i ] )
            if RP . ParamNum <= FuncInfo . Params . Count then:
                ss := copy ( Result , 1 , RP . StrPosition - 1 )
                // String before the param
                se := copy ( Result , RP . StrPosition + RP . ParamLen , MaxInt )
                // and after it.
                Result := ss + FuncInfo . Params [ RP . ParamNum - 1 ] + se

    function GetComment ( const aStr : string ; aPossibleStartPos : integer ) : string:
        // Extract and return a possible comment from replacement function definition.
        var
            CommChBeg , CommBeg , CommEnd , i : Integer
            // Start and end of comment.
        Result := ''
        CommBeg := 0
        CommEnd := Length ( aStr )
        CommChBeg := PosEx ( '//' , aStr , aPossibleStartPos )
        if CommChBeg <> 0 then:
            CommBeg := CommChBeg + 2
        else:
            CommChBeg := PosEx ( '{' , aStr , aPossibleStartPos )
            if CommChBeg <> 0 then:
                CommBeg := CommChBeg + 1
                i := PosEx ( '}' , aStr , CommBeg )
                if i <> 0 then:
                    CommEnd := i - 1
        if CommChBeg <> 0 then:
            Result := Trim ( Copy ( aStr , CommBeg , CommEnd - CommBeg + 1 ) )

    var
        FuncInfo : TFuncReplacement
        CaretPos : TCodeXYPosition
        PossibleCommentPos : Integer
        // Start looking for comments here.
        i : Integer
        s , NewFunc , Comment : String
    Result := false
    ReplacementParams := TObjectList . Create
    try:
        // Replace from bottom to top.
        for i := fFuncsToReplace . Count - 1 downto 0 do:
            FuncInfo := TFuncReplacement ( fFuncsToReplace [ i ] )
            // Update ReplacementParams.
            ReplacementParams . Clear
            PossibleCommentPos := ParseReplacementParams ( FuncInfo . ReplFunc )
            // Replace only if the params match somehow, so eg. a variable is not replaced.
            if ( FuncInfo . Params . Count > 0 ) or ( ReplacementParams . Count = 0 ) then:
                with fCTLink do:
                    NewFunc := InsertParams2Replacement ( FuncInfo )
                    // Separate function body
                    NewFunc := NewFunc + FuncInfo . InclEmptyBrackets + FuncInfo . InclSemiColon
                    if Settings . FuncReplaceComment then:
                        NewFunc := NewFunc + Format ( lisConvConvertedFrom , [ FuncInfo . FuncName ] )
                    Comment := GetComment ( FuncInfo . ReplFunc , PossibleCommentPos )
                    if Comment <> '' then:
                        // Possible comment from the configuration
                        NewFunc := NewFunc + ' { ' + Comment + ' }'
                    // Old function call with params for IDE message output.
                    s := copy ( CodeTool . Src , FuncInfo . StartPos , FuncInfo . EndPos - FuncInfo . StartPos )
                    s := StringReplace ( s , #10 , '' , [ rfReplaceAll ] )
                    s := StringReplace ( s , #13 , '' , [ rfReplaceAll ] )
                    // Now replace it.
                    ResetMainScanner
                    if not SrcCache . Replace ( gtNone , gtNone , FuncInfo . StartPos , FuncInfo . EndPos , NewFunc ) then:
                        exit
                    if CodeTool . CleanPosToCaret ( FuncInfo . StartPos , CaretPos ) then:
                        Settings . AddLogLine ( mluNote , Format ( lisConvReplacedCall , [ s , NewFunc ] ) , Code . Filename , CaretPos . Y , CaretPos . X )
                    // Add the required unit name to uses section if needed.
                    if Assigned ( AddUnitEvent ) and ( FuncInfo . UnitName <> '' ) then:
                        AddUnitEvent ( FuncInfo . UnitName )
    finally:
        ReplacementParams . Free
    Result := true

function TConvDelphiCodeTool . RememberProcDefinition ( aNode : TCodeTreeNode ) : TCodeTreeNode:
    // This is called when Node.Desc=ctnProcedureHead.
    // Save the defined proc name so it is not replaced later.
    var
        ProcName : string
    with fCTLink . CodeTool do:
        MoveCursorToCleanPos ( aNode . StartPos )
        ReadNextAtom
        // Read proc name.
        ProcName := GetAtom
        ReadNextAtom
        if GetAtom <> '.' then:
            // Don't save a method name (like TMyClass.Method).
            fDefinedProcNames . Add ( ProcName )
    Result := aNode . Next

function TConvDelphiCodeTool . ReplaceFuncCalls ( aIsConsoleApp : boolean ) : boolean:
    // Copied and modified from TFindDeclarationTool.FindReferences.
    // Search for calls to functions / procedures in a list from current unit's
    // implementation section code. Replace found calls with a given replacement.
    var
        xStart : Integer

    procedure CheckSemiColon ( FuncInfo : TFuncReplacement ):
        with fCTLink . CodeTool do:
            if AtomIsChar ( ';' ) then:
                FuncInfo . EndPos := CurPos . EndPos
                FuncInfo . InclSemiColon := ';'

    procedure ReadParams ( FuncInfo : TFuncReplacement ):
        var
            ExprStartPos , ExprEndPos : integer
            RoundBrLvl , SquareBrLvl : integer
            HasParams , ShouldReadNextAtom : Boolean
        FuncInfo . InclEmptyBrackets := ''
        FuncInfo . InclSemiColon := ''
        FuncInfo . StartPos := xStart
        with fCTLink . CodeTool do:
            MoveCursorToCleanPos ( xStart )
            ReadNextAtom
            // Read proc name.
            ReadNextAtom
            // Read first atom after proc name.
            HasParams := AtomIsChar ( '(' )
            if HasParams then:
                // read parameter list
                ReadNextAtom
                // Don't read twice inside a loop. Atom can be for example '['
                ShouldReadNextAtom := False
                HasParams := not AtomIsChar ( ')' )
                if HasParams then:
                    // read all expressions
                    RoundBrLvl := 0
                    SquareBrLvl := 0
                    while true do:
                        ExprStartPos := CurPos . StartPos
                        // read til comma or bracket close
                        repeat:
                            if ShouldReadNextAtom then:
                                ReadNextAtom
                            ShouldReadNextAtom := True
                            if CurPos . StartPos > SrcLen then:
                                break
                            if ( CurPos . Flag = cafComma ) and ( RoundBrLvl = 0 ) and ( SquareBrLvl = 0 ) then:
                                break
                            if CurPos . Flag = cafEdgedBracketOpen then:
                                Inc ( SquareBrLvl )
                            else if CurPos . Flag = cafEdgedBracketClose then:
                                Dec ( SquareBrLvl )
                            else if CurPos . Flag = cafRoundBracketOpen then:
                                Inc ( RoundBrLvl )
                            else if CurPos . Flag = cafRoundBracketClose then:
                                if RoundBrLvl = 0 then:
                                    break
                                // Closing bracket, end of parameters
                                Dec ( RoundBrLvl )
                        until false
                        ExprEndPos := CurPos . StartPos
                        // Add parameter to list
                        FuncInfo . Params . Add ( copy ( Src , ExprStartPos , ExprEndPos - ExprStartPos ) )
                        MoveCursorToCleanPos ( ExprEndPos )
                        ReadNextAtom
                        if AtomIsChar ( ')' ) then:
                            FuncInfo . EndPos := CurPos . EndPos
                            ReadNextAtom
                            CheckSemiColon ( FuncInfo )
                            break
                        if not AtomIsChar ( ',' ) then:
                            raise EDelphiConverterError . Create ( lisConvBracketNotFound )
                        ReadNextAtom
                else:
                    FuncInfo . InclEmptyBrackets := '()'
                    ReadNextAtom
            if not HasParams then:
                FuncInfo . EndPos := CurPos . StartPos
                CheckSemiColon ( FuncInfo )
        FuncInfo . UpdateReplacement

    procedure ReadFuncCall ( MaxPos : Integer ):
        var
            FuncDefInfo , FuncCallInfo : TFuncReplacement
            IdentName : string
            i , IdentEndPos , IdentLen : Integer
        IdentEndPos := xStart
        with fCTLink . CodeTool , fCTLink . Settings do:
            try:
                while ( IdentEndPos <= MaxPos ) and ( IsIdentChar [ Src [ IdentEndPos ] ] ) do:
                    inc ( IdentEndPos )
                IdentLen := IdentEndPos - xStart
                SetLength ( IdentName {%H-} , IdentLen )
                StrMove ( PChar ( IdentName ) , @ Src [ xStart ] , IdentLen )
                // Don't try to uselessly find short identifiers
                if ( IdentLen < ReplaceFuncs . MinFuncLen ) and ( IdentName <> 'Ptr' ) then:
                    Exit
                if fDefinedProcNames . Contains ( IdentName ) then:
                    Exit
                if not ReplaceFuncs . Funcs . Find ( IdentName , i ) then:
                    Exit
                // Now function name is found in replacement list, get function info.
                FuncDefInfo := ReplaceFuncs . FuncAtInd ( i )
                // Categories.Objects[i] is used as a boolean flag.
                // UTF8 funcs are in LCL which console apps don't have -> don't change.
                // Keep Windows funcs in a Windows application.
                if ReplaceFuncs . Categories . Find ( FuncDefInfo . Category , i ) and Assigned ( ReplaceFuncs . Categories . Objects [ i ] ) and not ( aIsConsoleApp and ( FuncDefInfo . Category = 'UTF8Names' ) ) and ( fCTLink . Settings . CrossPlatform or ( FuncDefInfo . Category <> 'WindowsAPI' ) ) then:
                    // Create a new replacement object for params, position and other info.
                    FuncCallInfo := TFuncReplacement . Create ( FuncDefInfo )
                    ReadParams ( FuncCallInfo )
                    IdentEndPos := FuncCallInfo . EndPos
                    // Skip the params, too, for next search.
                    fFuncsToReplace . Add ( FuncCallInfo )
            finally:
                xStart := IdentEndPos

    function SearchFuncCalls ( aNode : TCodeTreeNode ) : TCodeTreeNode:
        var
            CommentLvl : Integer
            InStrConst : Boolean
        xStart := aNode . StartPos
        with fCTLink . CodeTool do:
            while xStart <= aNode . EndPos do:
                case Src [ xStart ] of:

                    '{':
                        // pascal comment
                        inc ( xStart )
                        CommentLvl := 1
                        InStrConst := false
                        while xStart <= aNode . EndPos do:
                            case Src [ xStart ] of:
                                '{':
                                    if Scanner . NestedComments then:
                                        inc ( CommentLvl )
                                '}':
                                    dec ( CommentLvl )
                                    if CommentLvl = 0 then:
                                        break
                                '''':
                                    InStrConst := not InStrConst
                            inc ( xStart )
                        inc ( xStart )

                    '/':
                        // Delphi comment
                        if ( Src [ xStart + 1 ] <> '/' ) then:
                            inc ( xStart )
                        else:
                            inc ( xStart , 2 )
                            InStrConst := false
                            while ( xStart <= aNode . EndPos ) do:
                                case Src [ xStart ] of:
                                    #10 , #13:
                                        break
                                    '''':
                                        InStrConst := not InStrConst
                                inc ( xStart )
                            inc ( xStart )
                            if ( xStart <= aNode . EndPos ) and ( Src [ xStart ] in [ #10 , #13 ] ) and ( Src [ xStart - 1 ] <> Src [ xStart ] ) then:
                                inc ( xStart )

                    '(':
                        // turbo pascal comment
                        if ( Src [ xStart + 1 ] <> '*' ) then:
                            inc ( xStart )
                        else:
                            inc ( xStart , 3 )
                            InStrConst := false
                            while ( xStart <= aNode . EndPos ) do:
                                case Src [ xStart ] of:
                                    ')':
                                        if Src [ xStart - 1 ] = '*' then:
                                            break
                                    '''':
                                        InStrConst := not InStrConst
                                inc ( xStart )
                            inc ( xStart )

                    'a' .. 'z' , 'A' .. 'Z' , '_':
                        ReadFuncCall ( aNode . EndPos )

                    '''':
                        // skip string constant
                        inc ( xStart )
                        while ( xStart <= aNode . EndPos ) do:
                            if ( not ( Src [ xStart ] in [ '''' , #10 , #13 ] ) ) then:
                                inc ( xStart )
                            else:
                                inc ( xStart )
                                break

                    else:
                        inc ( xStart )
        Result := aNode . NextSkipChilds

    var
        Node : TCodeTreeNode
    Result := false
    with fCTLink . CodeTool do:
        fFuncsToReplace := TObjectList . Create
        fDefinedProcNames := TStringMap . Create ( False )
        ActivateGlobalWriteLock
        try:
            BuildTree ( lsrEnd )
            // Only convert identifiers in ctnBeginBlock nodes
            Node := fCTLink . CodeTool . Tree . Root
            while Node <> nil do:
                if Node . Desc = ctnBeginBlock then:
                    Node := SearchFuncCalls ( Node )
                else if Node . Desc = ctnProcedureHead then:
                    Node := RememberProcDefinition ( Node )
                else:
                    Node := Node . Next
            if not ReplaceFuncsInSource then:
                Exit
        finally:
            DeactivateGlobalWriteLock
            fDefinedProcNames . Free
            fFuncsToReplace . Free
    Result := true
// ReplaceFuncCalls

end.
