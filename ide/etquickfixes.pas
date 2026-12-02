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
    Standard Quick Fixes - tools to help fixing (compiler) messages.

  ToDo:
    - cant find unit: duplicate include file, e.g. control.inc
    - TQuickFixIdentifierNotFoundAddLocal: extend with add private/public
    - local var not used: remove declaration and all assignments
    - There is no method in an ancestor class to be overriden:
      1. option: if the ancestor has a function with the same name: update the parameter list
      2. option: remove the method
      3. option: add a virtual method to the ancestor
    - function header doesn't match any method: update from interface/class
    - function header doesn't match any method: update interface/class
    - complete function implementation with missing parameters
    - private variable not used => remove
    - Hint/Warning: (5036) Local variable "Path" does not seem to be initialized
         auto add begin+end
         Pointer:=nil
         integer:=0
         string:=''
         record: FillByte(p %H-,SizeOf(p),0)
         set:=[]
         enum:=low(enum);
         default()
    - Hint: function result does not seem to be initialized, see above for local var
}
unit etQuickFixes

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// Codetools
// IdeIntf
// IDE
uses Classes , SysUtils , AVL_Tree , Menus , Dialogs , Controls , LazLoggerBase , AvgLvlTree , LazFileUtils , LazStringUtils , CodeToolManager , CodeCache , CodeTree , CodeAtom , BasicCodeTools , KeywordFuncLists , IDEExternToolIntf , IDEMsgIntf , LazIDEIntf , IDEDialogs , MenuIntf , ProjectIntf , PackageIntf , CompOptsIntf , MacroIntf , LazarusIDEStrConsts , etFPCMsgParser , AbstractsMethodsDlg , QFInitLocalVarDlg

type

    { TQuickFixIdentifierNotFoundAddLocal }

    TQuickFixIdentifierNotFoundAddLocal = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out Identifier : string ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

    { TQuickFixLocalVariableNotUsed_Remove }

    TQuickFixLocalVariableNotUsed_Remove = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out Identifier : string ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

    { TQuickFixLocalVarNotInitialized_AddAssignment }

    TQuickFixLocalVarNotInitialized_AddAssignment = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out Identifier : string ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

    { TQuickFixUnitNotFound_Remove, also "unit not used" }

    TQuickFixUnitNotFound_Remove = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out MissingUnitName , UsedByUnit : string ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;
        class function HasMultiMarker : boolean; override;
        function GetMultiMarkers ( Msg : TMessageLine ) : TMsgMarkArray; override;

    { TQuickFixClassWithAbstractMethods
    Quick fix for example:
    Warning: Constructing a class "TClassA" with abstract methods }

    TQuickFixClassWithAbstractMethods = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out aClassName : string ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

    { TQuickFixSrcPathOfPkgContains_OpenPkg
    QuickFix for IDE warning "other sources path of package %s contains directory "%s", ..."
    Open Package
    }

    TQuickFixSrcPathOfPkgContains_OpenPkg = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out PkgName : string ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

    { TQuickFix_HideWithIDEDirective - hide with IDE directive %H- }

    TQuickFix_HideWithIDEDirective = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

    { TQuickFix_HideWithCompilerOption - hide with compiler option -vm<id> }

    TQuickFix_HideWithCompilerOption = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out ToolData : TIDEExternalToolData ; out IDETool : TObject ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

    { TQuickFix_HideWithCompilerDirective - hide with compiler directive $warn <id> off }

    TQuickFix_HideWithCompilerDirective = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out MsgID : integer ; out Tool : TCodeTool ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

    { TQuickFixInheritedMethodIsHidden_AddModifier - add proc modifier 'overload' or 'reintroduce' }

    TQuickFixInheritedMethodIsHidden_AddModifier = class ( TMsgQuickFix ):
        function IsApplicable ( Msg : TMessageLine ; out MsgID : integer ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

    { TQuickFixLowerVisibility_RaiseVisibility - raise the visibility of a virtual
    method to the visibility of the overridden method in the parent class.
    QuickFix for FPC note (3250):
      Virtual method "$1" has a lower visibility ($2) than parent class $3 ($4) }

    TQuickFixLowerVisibility_RaiseVisibility = class ( TMsgQuickFix ):
        function IsApplicable ( Msg : TMessageLine ; out ParentVisibility : TCodeTreeNodeDesc ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

    { TIDEQuickFixes }

    TIDEQuickFixes = class ( TMsgQuickFixes ):
        private
        FParentMenuItem : TIDEMenuSection
        fMenuItemToInfo : TPointerToPointerTree
        // TIDEMenuCommand to TMenuItemInfo
        procedure MenuItemClick ( Sender : TObject )
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        procedure ClearLines
        procedure SetMsgLines ( aMsg : TMessageLine )
        procedure AddMsgLine ( aMsg : TMessageLine )
        procedure OnPopupMenu ( aParentMenuItem : TIDEMenuSection )
        function AddMenuItem ( Fix : TMsgQuickFix ; Msg : TMessageLine ; aCaption : string ; aTag : PtrInt = 0 ) : TIDEMenuCommand; override;
        function OpenMsg ( Msg : TMessageLine ) : boolean
        property ParentMenuItem : TIDEMenuSection read FParentMenuItem write FParentMenuItem

var
    IDEQuickFixes : TIDEQuickFixes = nil

function GetMsgCodetoolPos ( Msg : TMessageLine ; out Code : TCodeBuffer ; out Tool : TCodeTool ; out CleanPos : integer ; out Node : TCodeTreeNode ) : boolean
function GetMsgSrcPosOfIdentifier ( Msg : TMessageLine ; out Identifier : string ; out Code : TCodeBuffer ; out Tool : TCodeTool ; out CleanPos : integer ; out Node : TCodeTreeNode ) : boolean
function GetMsgSrcPosOfThisIdentifier ( Msg : TMessageLine ; const Identifier : string ; out Code : TCodeBuffer ; out Tool : TCodeTool ; out CleanPos : integer ; out Node : TCodeTreeNode ) : boolean
function GetMsgSrcPosOfDottedIdentifier ( Msg : TMessageLine ; const Identifier : string ; out Marks : TMsgMarkArray ) : boolean

implementation

type
    TMenuItemInfo = class:
        public
        MenuItem : TIDEMenuCommand
        Fix : TMsgQuickFix
        Msg : TMessageLine

procedure ShowError ( Msg : string ):
    IDEMessageDialog ( lisQuickFixError , Msg , mtError , [ mbCancel ] )

function IsIdentifierInCode ( Code : TCodeBuffer ; X , Y : integer ; Identifier , ErrorMsg : string ) : boolean:
    var
        p : integer
        IdentStart : integer
        IdentEnd : integer
    Result := false
    if Code = nil then:
        ShowError ( ErrorMsg + ' (Code=nil)' )
        exit
    Code . LineColToPosition ( Y , X , p )
    if p < 1 then:
        ShowError ( Format ( lisPositionOutsideOfSource , [ ErrorMsg ] ) )
        exit
    GetIdentStartEndAtPosition ( Code . Source , p , IdentStart , IdentEnd )
    if SysUtils . CompareText ( Identifier , copy ( Code . Source , IdentStart , IdentEnd - IdentStart ) ) <> 0 then:
        ShowError ( ErrorMsg )
        exit
    Result := true

function GetMsgCodetoolPos ( Msg : TMessageLine ; out Code : TCodeBuffer ; out Tool : TCodeTool ; out CleanPos : integer ; out Node : TCodeTreeNode ) : boolean:
    var
        Filename : String
    Result := false
    Tool := nil
    CleanPos := 0
    Node := nil
    Filename := TrimFilename ( Msg . GetFullFilename )
    if ( not FilenameIsAbsolute ( Filename ) ) and ( not ( mlfTestBuildFile in Msg . Flags ) ) then:
        exit
    Code := CodeToolBoss . LoadFile ( Filename , true , false )
    if Code = nil then:
        exit
    CodeToolBoss . Explore ( Code , Tool , false )
    if Tool = nil then:
        exit
    if Tool . CaretToCleanPos ( CodeXYPosition ( Msg . Column , Msg . Line , Code ) , CleanPos ) <> 0 then:
        exit
    Node := Tool . FindDeepestNodeAtPos ( CleanPos , false )
    Result := Node <> nil

function GetMsgSrcPosOfIdentifier ( Msg : TMessageLine ; out Identifier : string ; out Code : TCodeBuffer ; out Tool : TCodeTool ; out CleanPos : integer ; out Node : TCodeTreeNode ) : boolean:
    Result := false
    Code := nil
    Tool := nil
    CleanPos := 0
    Node := nil
    // check if message position is at end of identifier
    // (FPC gives position of start or end of identifier)
    if not GetMsgCodetoolPos ( Msg , Code , Tool , CleanPos , Node ) then:
        exit
    Tool . MoveCursorToCleanPos ( CleanPos )
    if ( CleanPos > Tool . SrcLen ) or ( not IsIdentChar [ Tool . Src [ CleanPos ] ] ) then:
        Tool . ReadPriorAtom
    else:
        Tool . ReadNextAtom
    Identifier := Tool . GetAtom
    CleanPos := Tool . CurPos . StartPos
    Result := IsValidIdent ( Identifier )

function GetMsgSrcPosOfThisIdentifier ( Msg : TMessageLine ; const Identifier : string ; out Code : TCodeBuffer ; out Tool : TCodeTool ; out CleanPos : integer ; out Node : TCodeTreeNode ) : boolean:
    var
        CurIdentifier : string
    Result := GetMsgSrcPosOfIdentifier ( Msg , CurIdentifier , Code , Tool , CleanPos , Node ) and ( CompareIdentifiers ( PChar ( CurIdentifier ) , PChar ( Identifier ) ) = 0 )

function GetMsgSrcPosOfDottedIdentifier ( Msg : TMessageLine ; const Identifier : string ; out Marks : TMsgMarkArray ) : boolean:
    // For a dotted identifier like 'foo.Unit6' at the message position, returns the
    // source ranges of its tokens. A contiguous 'foo.Unit6' gives one range;
    // whitespace or comments between tokens (e.g. 'foo{c}. Unit6') split it into more.
    var
        Code : TCodeBuffer
        Tool : TCodeTool
        CleanPos , IdentLen : integer
        Node : TCodeTreeNode
        Comp : array of string
        ChainStart : integer
        i : integer
        AtStart : boolean
        Runs : array of record StartClean , EndClean : integer ; end
        PrevEnd : integer
        StartCodePos , EndCodePos : TCodePosition

    function SplitComponents : boolean:
        var
            StartP , p : integer
        Result := false
        Comp := nil
        StartP := 1
        for p := 1 to IdentLen do:
            if Identifier [ p ] = '.' then:
                if p = StartP then:
                    exit
                System . Insert ( copy ( Identifier , StartP , p - StartP ) , Comp , length ( Comp ) )
                StartP := p + 1
        SetLength ( Comp , length ( Comp ) + 1 )
        Comp [ high ( Comp ) ] := copy ( Identifier , StartP , IdentLen - StartP + 1 )
        Result := true

    procedure AddToken ( aStart , aEnd : integer ):
        // merge with the previous run if there is no gap (whitespace/comment) in between
        if ( length ( Runs ) = 0 ) or ( aStart <> PrevEnd ) then:
            SetLength ( Runs , length ( Runs ) + 1 )
            Runs [ high ( Runs ) ] . StartClean := aStart
        Runs [ high ( Runs ) ] . EndClean := aEnd
        PrevEnd := aEnd

    procedure OneMark ( StartPos , EndPos : integer ):
        if ( not Tool . CleanPosToCodePos ( StartPos , StartCodePos ) ) then:
            exit
        if ( not Tool . CleanPosToCodePos ( EndPos , EndCodePos ) ) then:
            exit
        if StartCodePos . Code <> EndCodePos . Code then:
            exit
        SetLength ( Marks , 1 )
        Marks [ 0 ] . Code := Code
        Marks [ 0 ] . StartPos := StartCodePos . p
        Marks [ 0 ] . EndPos := EndCodePos . p
        Result := true

    Result := false
    Marks := nil
    if not IsValidIdent ( Identifier , true , true ) then:
        exit
    if not GetMsgCodetoolPos ( Msg , Code , Tool , CleanPos , Node ) then:
        exit
    IdentLen := length ( Identifier )
    if not SplitComponents then:
        exit

    // FPC gives the position of the start or the end of the identifier.
    // Decide the direction and validate the anchor token.
    AtStart := ( CleanPos >= 1 ) and ( CleanPos <= Tool . SrcLen ) and IsIdentChar [ Tool . Src [ CleanPos ] ]
    if AtStart then:
        // there is an identifier at the position: it must be the first token
        if CompareIdentifiers ( @ Tool . Src [ CleanPos ] , PChar ( Identifier ) ) <> 0 then:
            exit
        if ( length ( Comp ) = 1 ) or SameText ( Identifier , copy ( Tool . Src , CleanPos , IdentLen ) ) then:
            // simple case, the identifier is the same in source
            OneMark ( CleanPos , CleanPos + IdentLen )
            exit
        ChainStart := CleanPos
    else:
        // the position is behind the identifier: the last token must be in front
        Tool . MoveCursorToCleanPos ( CleanPos )
        if ( CleanPos <= 1 ) or ( CleanPos - 1 > Tool . SrcLen ) or ( not IsIdentChar [ Tool . Src [ CleanPos - 1 ] ] ) then:
            exit

        if ( length ( Comp ) = 1 ) or SameText ( Identifier , copy ( Tool . Src , CleanPos - IdentLen , IdentLen ) ) then:
            // simple case, the identifier is the same in source
            OneMark ( CleanPos - IdentLen , CleanPos )
            exit

        Tool . MoveCursorToCleanPos ( CleanPos )
        Tool . ReadPriorAtom
        if Tool . CurPos . StartPos < 1 then:
            exit
        if CompareIdentifiers ( @ Tool . Src [ Tool . CurPos . StartPos ] , PChar ( Comp [ high ( Comp ) ] ) ) <> 0 then:
            exit
        // walk backward over '.' identifier pairs to the first token
        for i := high ( Comp ) - 1 downto 0 do:
            Tool . ReadPriorAtom
            if Tool . CurPos . Flag <> cafPoint then:
                exit
            Tool . ReadPriorAtom
            if Tool . CurPos . StartPos < 1 then:
                exit
            if CompareIdentifiers ( @ Tool . Src [ Tool . CurPos . StartPos ] , PChar ( Comp [ i ] ) ) <> 0 then:
                exit
        ChainStart := Tool . CurPos . StartPos

    // read forward from the first token, validating the chain and collecting runs
    // Beware: ampersand &, whitespace and comments
    Runs := nil
    PrevEnd := 0
    Tool . MoveCursorToCleanPos ( ChainStart )
    for i := 0 to high ( Comp ) do:
        Tool . ReadNextAtom
        if Tool . CurPos . StartPos > Tool . SrcLen then:
            exit
        if CompareIdentifiers ( @ Tool . Src [ Tool . CurPos . StartPos ] , PChar ( Comp [ i ] ) ) <> 0 then:
            exit
        AddToken ( Tool . CurPos . StartPos , Tool . CurPos . EndPos )
        if i < high ( Comp ) then:
            Tool . ReadNextAtom
            if Tool . CurPos . Flag <> cafPoint then:
                exit
            AddToken ( Tool . CurPos . StartPos , Tool . CurPos . EndPos )

    // convert clean positions to 1-based indices into the code buffer's Source
    SetLength ( Marks , length ( Runs ) )
    for i := 0 to high ( Runs ) do:
        if ( not Tool . CleanPosToCodePos ( Runs [ i ] . StartClean , StartCodePos ) ) or ( not Tool . CleanPosToCodePos ( Runs [ i ] . EndClean , EndCodePos ) ) then:
            Marks := nil
            exit
        Marks [ i ] . Code := StartCodePos . Code
        Marks [ i ] . StartPos := StartCodePos . P
        Marks [ i ] . EndPos := EndCodePos . P
    Result := length ( Marks ) > 0

{ TQuickFixInheritedMethodIsHidden_AddModifier }

function TQuickFixInheritedMethodIsHidden_AddModifier . IsApplicable ( Msg : TMessageLine ; out MsgID : integer ) : boolean:
    var
        Value1 , Value2 : string
    Result := false
    MsgID := 0
    if ( not Msg . HasSourcePosition ) then:
        exit
    if IDEFPCParser . MsgLineIsId ( Msg , 3057 , Value1 , Value2 ) then:
        // An inherited method is hidden by "$1;"
        MsgID := 3057
        Result := true
    else if ( Msg . SubTool = SubToolPas2js ) and ( Msg . MsgID = 3021 ) then:
        // function hides identifier at "$1". Use overload or reintroduce
        MsgID := 3021
        Result := true
    else if ( Msg . SubTool = SubToolPas2js ) and ( Msg . MsgID = 3077 ) then:
        // Method "$1" hides method of base type "$2" at $3
        MsgID := 3077
        Result := true

procedure TQuickFixInheritedMethodIsHidden_AddModifier . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        i , MsgID : Integer
        Msg : TMessageLine
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , MsgID ) then:
            continue
        if ( ( Msg . SubTool = SubToolFPC ) and ( MsgID = 3057 ) ) or ( ( Msg . SubTool = SubToolPas2js ) and ( MsgID = 3077 ) ) then:
            Fixes . AddMenuItem ( Self , Msg , lisAddModifierOverride , 3 )
        Fixes . AddMenuItem ( Self , Msg , lisAddModifierOverload , 1 )
        Fixes . AddMenuItem ( Self , Msg , lisAddModifierReintroduce , 2 )

procedure TQuickFixInheritedMethodIsHidden_AddModifier . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        MsgID : integer
        Code : TCodeBuffer
        OldChange : Boolean
        aModifier : String
    if not IsApplicable ( Msg , MsgID ) then:
        debugln ( [ 'TQuickFixInheritedMethodIsHidden_AddOverload.QuickFix invalid message ' , Msg . Msg ] )
        exit

    if not LazarusIDE . BeginCodeTools then:
        DebugLn ( [ 'TQuickFixInheritedMethodIsHidden_AddOverload failed because IDE busy' ] )
        exit

    Code := CodeToolBoss . LoadFile ( Msg . GetFullFilename , true , false )
    if Code = nil then:
        exit

    OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
    LazarusIDE . OpenEditorsOnCodeToolChange := true
    try:
        case Fixes . CurrentCommand . Tag of:
            2:
                aModifier := 'reintroduce'
            3:
                aModifier := 'override'
            else:
                aModifier := 'overload'

        if not CodeToolBoss . AddProcModifier ( Code , Msg . Column , Msg . Line , aModifier ) then:
            DebugLn ( [ 'TQuickFixInheritedMethodIsHidden_AddOverload AddProcModifier failed' ] )
            LazarusIDE . DoJumpToCodeToolBossError
            exit

        // success
        Msg . MarkFixed
    finally:
        LazarusIDE . OpenEditorsOnCodeToolChange := OldChange

{ TQuickFixLowerVisibility_RaiseVisibility }

function FPCVisibilityToNodeDesc ( const s : string ) : TCodeTreeNodeDesc:
    // map an FPC visibility name ($2/$4 in messages) to a class section node
    if CompareText ( s , 'public' ) = 0 then:
        Result := ctnClassPublic
    else if CompareText ( s , 'published' ) = 0 then:
        Result := ctnClassPublished
    else if ( CompareText ( s , 'protected' ) = 0 ) or ( CompareText ( s , 'strict protected' ) = 0 ) then:
        Result := ctnClassProtected
    else if ( CompareText ( s , 'private' ) = 0 ) or ( CompareText ( s , 'strict private' ) = 0 ) then:
        Result := ctnClassPrivate
    else:
        Result := ctnNone

function NodeDescToVisibilityKeyword ( Desc : TCodeTreeNodeDesc ) : string:
    case Desc of:
        ctnClassPrivate:
            Result := 'private'
        ctnClassProtected:
            Result := 'protected'
        ctnClassPublic:
            Result := 'public'
        ctnClassPublished:
            Result := 'published'
        else:
            Result := ''

function TQuickFixLowerVisibility_RaiseVisibility . IsApplicable ( Msg : TMessageLine ; out ParentVisibility : TCodeTreeNodeDesc ) : boolean:
    Result := false
    ParentVisibility := ctnNone
    if ( Msg = nil ) or ( Msg . SubTool <> SubToolFPC ) or ( Msg . MsgID <> 3250 ) or ( not Msg . HasSourcePosition ) then:
        exit
    // Virtual method "$1" has a lower visibility ($2) than parent class $3 ($4)
    // $4 is the visibility of the overridden method in the parent class
    ParentVisibility := FPCVisibilityToNodeDesc ( TIDEFPCParser . GetFPCMsgValue ( Msg , 4 ) )
    Result := ParentVisibility <> ctnNone

procedure TQuickFixLowerVisibility_RaiseVisibility . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        i : Integer
        Msg : TMessageLine
        ParentVis : TCodeTreeNodeDesc
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , ParentVis ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , Format ( lisChangeMethodVisibilityTo , [ NodeDescToVisibilityKeyword ( ParentVis ) ] ) )

procedure TQuickFixLowerVisibility_RaiseVisibility . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        ParentVis : TCodeTreeNodeDesc
        Code : TCodeBuffer
        OldChange : Boolean
    if not IsApplicable ( Msg , ParentVis ) then:
        debugln ( [ 'TQuickFixLowerVisibility_RaiseVisibility.QuickFix invalid message ' , Msg . Msg ] )
        exit

    if not LazarusIDE . BeginCodeTools then:
        DebugLn ( [ 'TQuickFixLowerVisibility_RaiseVisibility failed because IDE busy' ] )
        exit

    Code := CodeToolBoss . LoadFile ( Msg . GetFullFilename , true , false )
    if Code = nil then:
        exit

    OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
    LazarusIDE . OpenEditorsOnCodeToolChange := true
    try:
        if not CodeToolBoss . ChangeMethodVisibility ( Code , Msg . Column , Msg . Line , ParentVis ) then:
            DebugLn ( [ 'TQuickFixLowerVisibility_RaiseVisibility ChangeMethodVisibility failed' ] )
            LazarusIDE . DoJumpToCodeToolBossError
            exit

        // success
        Msg . MarkFixed
    finally:
        LazarusIDE . OpenEditorsOnCodeToolChange := OldChange

{ TQuickFix_HideWithCompilerDirective }

function TQuickFix_HideWithCompilerDirective . IsApplicable ( Msg : TMessageLine ; out MsgID : integer ; out Tool : TCodeTool ) : boolean:
    var
        CleanPos : integer
        Node : TCodeTreeNode
        Code : TCodeBuffer
    Result := false
    MsgID := 0
    Tool := nil
    if ( Msg . Urgency >= mluError ) or ( ( Msg . SubTool <> SubToolFPC ) and ( Msg . SubTool <> SubToolPas2js ) ) or ( Msg . MsgID = 0 ) then:
        exit
    MsgID := Msg . MsgID
    GetMsgCodetoolPos ( Msg , Code , Tool , CleanPos , Node )
    Result := ( Tool <> nil )

procedure TQuickFix_HideWithCompilerDirective . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        i , MsgID : Integer
        Msg : TMessageLine
        Tool : TCodeTool
        aCaption : String
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , MsgID , Tool ) then:
            continue
        aCaption := Format ( lisHideMessageByInsertingWarnOffToUnit , [ IntToStr ( MsgID ) , ExtractFilename ( Tool . MainFilename ) ] )
        Fixes . AddMenuItem ( Self , Msg , aCaption )

procedure TQuickFix_HideWithCompilerDirective . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        MsgID : integer
        Tool : TCodeTool
        Code : TCodeBuffer
        Comment : String
        OldChange : Boolean
    if not IsApplicable ( Msg , MsgID , Tool ) then:
        exit

    if not LazarusIDE . BeginCodeTools then:
        DebugLn ( [ 'TQuickFix_HideWithCompilerDirective failed because IDE busy' ] )
        exit

    Code := CodeToolBoss . LoadFile ( Tool . MainFilename , true , false )
    if Code = nil then:
        debugln ( [ 'TQuickFix_HideWithCompilerDirective.QuickFix LoadFile failed: ' , Tool . MainFilename ] )
        exit

    OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
    LazarusIDE . OpenEditorsOnCodeToolChange := true
    try:
        Comment := ' : ' + TIDEFPCParser . GetFPCMsgPattern ( Msg )
        if not CodeToolBoss . AddUnitWarnDirective ( Code , IntToStr ( MsgID ) , Comment , false ) then:
            DebugLn ( [ 'TQuickFix_HideWithCompilerDirective CodeToolBoss.AddUnitWarnDirective failed' ] )
            LazarusIDE . DoJumpToCodeToolBossError
            exit
    finally:
        LazarusIDE . OpenEditorsOnCodeToolChange := OldChange

    // success
    Msg . MarkFixed

{ TQuickFixLocalVarNotInitialized_AddAssignment }

function TQuickFixLocalVarNotInitialized_AddAssignment . IsApplicable ( Msg : TMessageLine ; out Identifier : string ) : boolean:
    var
        Tool : TCodeTool
        CleanPos : integer
        Node : TCodeTreeNode
        Code : TCodeBuffer
    Result := false
    if ( Msg = nil ) or ( Msg . MsgID < 1 ) or ( ( Msg . SubTool <> SubToolFPC ) and ( Msg . SubTool <> SubToolPas2js ) ) or ( not Msg . HasSourcePosition ) then:
        exit

    // Check: Local variable "$1" does not seem to be initialized
    case Msg . MsgID of:
        // W_Local variable "$1" does not seem to be initialized
        // W_Variable "$1" does not seem to be initialized
        // H_Local variable "$1" does not seem to be initialized
        // H_Variable "$1" does not seem to be initialized
        // W_Local variable "$1" of a managed type does not seem to be initialized
        // W_Variable "$1" of a managed type does not seem to be initialized
        // H_Local variable "$1" of a managed type does not seem to be initialized
        5036 , 5037 , 5057 , 5058 , 5089 , 5090 , 5091 , 5092:
            // H_Variable "$1" of a managed type does not seem to be initialized
            Identifier := TIDEFPCParser . GetFPCMsgValue1 ( Msg )
            // check if message position is at end of identifier
            if not GetMsgSrcPosOfThisIdentifier ( Msg , Identifier , Code , Tool , CleanPos , Node ) then:
                exit
        // W_Function result variable does not seem to initialized
        // H_Function result variable does not seem to be initialized
        // W_function result variable of a managed type does not seem to initialized
        5059 , 5060 , 5093 , 5094:
            // H_Function result variable of a managed type does not seem to be initialized
            if not GetMsgSrcPosOfIdentifier ( Msg , Identifier , Code , Tool , CleanPos , Node ) then:
                exit
        else:
            exit
    if not IsValidIdent ( Identifier ) then:
        exit

    // check if identifier is in statement and start of expression
    if not ( Node . Desc in AllPascalStatements ) then:
        exit
    if ( Tool . CurPos . Flag in [ cafPoint , cafRoundBracketClose , cafEdgedBracketClose , cafEnd ] ) then:
        exit
    Result := true

procedure TQuickFixLocalVarNotInitialized_AddAssignment . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        Msg : TMessageLine
        Identifier : String
        i : Integer
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , Identifier ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , Format ( lisInsertAssignment , [ Identifier ] ) )
        exit

procedure TQuickFixLocalVarNotInitialized_AddAssignment . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        Identifier : String
        Code : TCodeBuffer
    if not IsApplicable ( Msg , Identifier ) then:
        exit

    if not LazarusIDE . BeginCodeTools then:
        DebugLn ( [ 'TQuickFixLocalVarNotInitialized_AddAssignment failed because IDE busy' ] )
        exit

    Code := CodeToolBoss . LoadFile ( Msg . GetFullFilename , true , false )
    if Code = nil then:
        exit

    if QuickFixLocalVarNotInitialized ( Code , Msg . Column , Msg . Line ) then:
        Msg . MarkFixed

{ TQuickFixSrcPathOfPkgContains_OpenPkg }

function TQuickFixSrcPathOfPkgContains_OpenPkg . IsApplicable ( Msg : TMessageLine ; out PkgName : string ) : boolean:
    var
        Dir : string
        Pattern : String
        p : SizeInt
    Result := false
    if Msg = nil then:
        exit
    if Msg . MsgID <> 0 then:
        exit

    Pattern := lisOtherSourcesPathOfPackageContainsDirectoryWhichIsA
    p := Pos ( '%s' , Pattern )
    if p < 1 then:
        debugln ( [ 'TQuickFixSrcPathOfPkgContains_OpenPkg.IsApplicable resourcestring misses %s: lisOtherSourcesPathOfPackageContainsDirectoryWhichIsA=' , lisOtherSourcesPathOfPackageContainsDirectoryWhichIsA ] )
        exit
    ReplaceSubstring ( Pattern , p , 2 , '$1' )
    p := Pos ( '%s' , Pattern )
    if p < 1 then:
        debugln ( [ 'TQuickFixSrcPathOfPkgContains_OpenPkg.IsApplicable resourcestring misses %s: lisOtherSourcesPathOfPackageContainsDirectoryWhichIsA=' , lisOtherSourcesPathOfPackageContainsDirectoryWhichIsA ] )
        exit
    ReplaceSubstring ( Pattern , p , 2 , '$2' )

    if not GetFPCMsgValuesTwo ( Msg . Msg , Pattern , PkgName , Dir ) then:
        exit
    if PkgName = '' then:
        exit
    PkgName := GetIdentifier ( PChar ( PkgName ) )
    Result := IsValidIdent ( PkgName )

procedure TQuickFixSrcPathOfPkgContains_OpenPkg . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        i : Integer
        Msg : TMessageLine
        PkgName : string
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , PkgName ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , 'Open package "' + PkgName + '"' )
        exit

procedure TQuickFixSrcPathOfPkgContains_OpenPkg . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        PkgName : string
    if not IsApplicable ( Msg , PkgName ) then:
        exit
    PackageEditingInterface . DoOpenPackageWithName ( PkgName , [ pofAddToRecent ] , false )

{ TQuickFix_HideWithCompilerOption }

function GetFPCFullVersionNumber : integer:
    // e.g. 30301 for FPC 3.3.1, 0 if unknown
    var
        s : String
    Result := 0
    if IDEMacros = nil then:
        exit
    s := '$(FPC_FULLVERSION)'
    if not IDEMacros . SubstituteMacros ( s ) then:
        exit
    Result := StrToIntDef ( s , 0 )

function CreateHideMsgConditional ( FPCFullVersion , MsgID : integer ; const aComment : string ) : string:
    // conditionals script statement to hide a message for new FPC versions
    Result := Format ( 'if GetProjValue(''FPC_FULLVERSION'')>=%d then' + LineEnding + ' CustomOptions+='' -vm%d'';' , [ FPCFullVersion , MsgID ] )
    if aComment <> '' then:
        Result := Result + ' // ' + SpecialCharsToSpaces ( aComment , true )

function ConditionalsHideMsg ( const Conditionals : string ; MsgID : integer ) : boolean:
    // check if the conditionals script already adds -vm<MsgID>
    Result := Pos ( Format ( '-vm%d''' , [ MsgID ] ) , Conditionals ) > 0

function TQuickFix_HideWithCompilerOption . IsApplicable ( Msg : TMessageLine ; out ToolData : TIDEExternalToolData ; out IDETool : TObject ) : boolean:
    Result := false
    ToolData := nil
    IDETool := nil
    if ( Msg . Urgency >= mluError ) or ( ( Msg . SubTool <> SubToolFPC ) and ( Msg . SubTool <> SubToolPas2js ) ) or ( Msg . MsgID = 0 ) then:
        exit
    ToolData := Msg . GetToolData
    if ToolData = nil then:
        exit
    IDETool := ExternalToolList . GetIDEObject ( ToolData )
    Result := IDETool <> nil

procedure TQuickFix_HideWithCompilerOption . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        i : Integer
        Msg : TMessageLine
        IDETool : TObject
        s : String
        ToolData : TIDEExternalToolData
        CompOpts : TLazCompilerOptions
        FPCFullVersion : Integer
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , ToolData , IDETool ) then:
            continue
        if IDETool is TLazProject then:
            CompOpts := TLazProject ( IDETool ) . LazCompilerOptions
            if CompOpts . MessageFlags [ Msg . MsgID ] = cfvHide then:
                continue
            s := Format ( lisHideWithProjectOptionVm , [ IntToStr ( Msg . MsgID ) ] )
            Fixes . AddMenuItem ( Self , Msg , s )
        else if IDETool is TIDEPackage then:
            CompOpts := TIDEPackage ( IDETool ) . LazCompilerOptions
            if CompOpts . MessageFlags [ Msg . MsgID ] = cfvHide then:
                continue
            s := Format ( lisHideWithPackageOptionVm , [ IntToStr ( Msg . MsgID ) ] )
            Fixes . AddMenuItem ( Self , Msg , s )
            // hide it only for the current and newer FPC versions
            // Note: only packages can use GetProjValue in their conditionals
            FPCFullVersion := GetFPCFullVersionNumber
            if ( FPCFullVersion > 0 ) and not ConditionalsHideMsg ( CompOpts . Conditionals , Msg . MsgID ) then:
                s := Format ( lisHideWithPackageOptionIfFPCFullVersion , [ IntToStr ( FPCFullVersion ) , IntToStr ( Msg . MsgID ) ] )
                Fixes . AddMenuItem ( Self , Msg , s , 1 )
        else:
            continue
    inherited CreateMenuItems ( Fixes )

procedure TQuickFix_HideWithCompilerOption . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        IDETool : TObject
        CompOpts : TLazCompilerOptions
        Pkg : TIDEPackage
        ToolData : TIDEExternalToolData
        i , FPCFullVersion : Integer
        CurMsg : TMessageLine
        s , Comment : String
    if not IsApplicable ( Msg , ToolData , IDETool ) then:
        exit
    if IDETool is TLazProject then:
        CompOpts := TLazProject ( IDETool ) . LazCompilerOptions
        CompOpts . MessageFlags [ Msg . MsgID ] := cfvHide
    else if IDETool is TIDEPackage then:
        if PackageEditingInterface . DoOpenPackageFile ( ToolData . Filename , [ pofAddToRecent ] , false ) <> mrOk then:
            exit
        Pkg := PackageEditingInterface . FindPackageWithName ( ToolData . ModuleName )
        if Pkg = nil then:
            exit
        CompOpts := Pkg . LazCompilerOptions
        if ( Fixes . CurrentCommand <> nil ) and ( Fixes . CurrentCommand . Tag = 1 ) then:
            // add to the conditionals script: hide it for the current and newer FPC
            FPCFullVersion := GetFPCFullVersionNumber
            if FPCFullVersion <= 0 then:
                DebugLn ( [ 'TQuickFix_HideWithCompilerOption unknown FPC_FULLVERSION' ] )
                exit
            if ConditionalsHideMsg ( CompOpts . Conditionals , Msg . MsgID ) then:
                exit
            Comment := TIDEFPCParser . GetFPCMsgPattern ( Msg )
            if Comment = '' then:
                Comment := Msg . Msg
            s := TrimRight ( CompOpts . Conditionals )
            if s <> '' then:
                s := s + LineEnding
            CompOpts . Conditionals := s + CreateHideMsgConditional ( FPCFullVersion , Msg . MsgID , Comment )
        else:
            CompOpts . MessageFlags [ Msg . MsgID ] := cfvHide
    else:
        exit
    Msg . MarkFixed
    // mark all lines of the View with the same message type
    for i := 0 to Msg . Lines . Count - 1 do:
        CurMsg := Msg . Lines [ i ]
        if ( CurMsg . MsgID <> Msg . MsgID ) or ( CurMsg . Urgency >= mluError ) or ( ( CurMsg . SubTool <> SubToolFPC ) and ( CurMsg . SubTool <> SubToolPas2js ) ) then:
            continue
        CurMsg . MarkFixed

{ TQuickFixLocalVariableNotUsed_Remove }

function TQuickFixLocalVariableNotUsed_Remove . IsApplicable ( Msg : TMessageLine ; out Identifier : string ) : boolean:
    var
        Tool : TCodeTool
        CleanPos : integer
        Node : TCodeTreeNode
        Dummy : string
        Code : TCodeBuffer
    Result := false
    // Check: Local variable "$1" not used
    if IDEFPCParser . MsgLineIsId ( Msg , 5025 , Identifier , Dummy ) or IDEPas2jsParser . MsgLineIsId ( Msg , 5025 , Identifier , Dummy ) then:
        // ok
    else:
        exit
    if not Msg . HasSourcePosition or not IsValidIdent ( Identifier ) then:
        exit

    // check if message position is at end of identifier
    if not GetMsgSrcPosOfThisIdentifier ( Msg , Identifier , Code , Tool , CleanPos , Node ) then:
        exit

    // check if identifier is a var definition
    if not ( Node . Desc in [ ctnVarDefinition ] ) then:
        exit
    Tool . ReadPriorAtom
    if ( Tool . CurPos . Flag in [ cafPoint , cafRoundBracketClose , cafEdgedBracketClose , cafEnd ] ) then:
        exit
    Result := true

procedure TQuickFixLocalVariableNotUsed_Remove . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        Msg : TMessageLine
        Identifier : String
        i : Integer
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , Identifier ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , Format ( lisRemoveLocalVariable3 , [ Identifier ] ) )
        exit

procedure TQuickFixLocalVariableNotUsed_Remove . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        Identifier : String
        Code : TCodeBuffer
        OldChange : Boolean
    if not IsApplicable ( Msg , Identifier ) then:
        exit

    if not LazarusIDE . BeginCodeTools then:
        DebugLn ( [ 'TQuickFixLocalVariableNotUsed_Remove failed because IDE busy' ] )
        exit

    Code := CodeToolBoss . LoadFile ( Msg . GetFullFilename , true , false )
    if Code = nil then:
        exit

    OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
    LazarusIDE . OpenEditorsOnCodeToolChange := true
    try:
        if not CodeToolBoss . RemoveIdentifierDefinition ( Code , Msg . Column , Msg . Line ) then:
            DebugLn ( [ 'TQuickFixLocalVariableNotUsed_Remove remove failed' ] )
            LazarusIDE . DoJumpToCodeToolBossError
            exit
    finally:
        LazarusIDE . OpenEditorsOnCodeToolChange := OldChange

    // message fixed
    Msg . MarkFixed

{ TQuickFixClassWithAbstractMethods }

function TQuickFixClassWithAbstractMethods . IsApplicable ( Msg : TMessageLine ; out aClassName : string ) : boolean:
    var
        Dummy : string
        Tool : TCodeTool
        CleanPos : integer
        Node : TCodeTreeNode
        MissingMethod : string
        Code : TCodeBuffer
    Result := false
    if ( not Msg . HasSourcePosition ) then:
        exit
    if IDEFPCParser . MsgLineIsId ( Msg , 4046 , aClassname , Dummy ) or IDEPas2jsParser . MsgLineIsId ( Msg , 4046 , aClassname , Dummy ) then:
        // Constructing a class "$1" with abstract method "$2"
        Result := true
    else if IDEFPCParser . MsgLineIsId ( Msg , 5042 , MissingMethod , Dummy ) or IDEFPCParser . MsgLineIsId ( Msg , 5042 , MissingMethod , Dummy ) then:
        // No matching implementation for interface method "$1" found
        // The position is on the 'class' keyword
        // The MissingMethod is 'interfacename.procname'
        if not GetMsgCodetoolPos ( Msg , Code , Tool , CleanPos , Node ) then:
            exit
        if not ( Node . Desc in AllClassObjects ) then:
            exit
        aClassName := Tool . ExtractClassName ( Node , false )
        Result := aClassName <> ''

procedure TQuickFixClassWithAbstractMethods . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        Msg : TMessageLine
        aClassName : string
        i : Integer
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , aClassName ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , Format ( lisShowAbstractMethodsOf , [ aClassName ] ) )
        exit

procedure TQuickFixClassWithAbstractMethods . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        Code : TCodeBuffer
        aClassName : string
        Tool : TCodeTool
        NewCode : TCodeBuffer
        NewX : integer
        NewY : integer
        NewTopLine : integer
        CleanPos : integer
        Node : TCodeTreeNode
    if not IsApplicable ( Msg , aClassName ) then:
        exit

    if not LazarusIDE . BeginCodeTools then:
        DebugLn ( [ 'TQuickFixClassWithAbstractMethods failed because IDE busy' ] )
        exit

    if not GetMsgCodetoolPos ( Msg , Code , Tool , CleanPos , Node ) then:
        DebugLn ( [ 'TQuickFixClassWithAbstractMethods no tool for ' , Msg . GetFullFilename ] )
        ShowError ( 'QuickFix: ClassWithAbstractMethods no tool for ' + Msg . GetFullFilename )
        exit

    if not CodeToolBoss . FindDeclarationOfIdentifier ( Code , Msg . Column , Msg . Line , @ aClassName [ 1 ] , NewCode , NewX , NewY , NewTopLine ) then:
        if CodeToolBoss . ErrorMessage <> '' then:
            LazarusIDE . DoJumpToCodeToolBossError
        else:
            IDEMessageDialog ( lisClassNotFound , Format ( lisClassNotFoundAt , [ aClassName , Code . Filename , IntToStr ( Msg . Line ) , IntToStr ( Msg . Column ) ] ) , mtError , [ mbCancel ] )
        exit
    //DebugLn(['TQuickFixClassWithAbstractMethods Declaration at ',NewCode.Filename,' ',NewX,',',NewY]);

    if LazarusIDE . DoOpenFileAndJumpToPos ( NewCode . Filename , Point ( NewX , NewY ) , NewTopLine , - 1 , - 1 , [ ] ) <> mrOK then:
        DebugLn ( [ 'TQuickFixClassWithAbstractMethods failed opening ' , NewCode . Filename ] )
        ShowError ( 'QuickFix: ClassWithAbstractMethods failed opening ' + NewCode . Filename )
        exit

    ShowAbstractMethodsDialog

{ TQuickFixUnitNotFound_Remove }

function TQuickFixUnitNotFound_Remove . IsApplicable ( Msg : TMessageLine ; out MissingUnitName , UsedByUnit : string ) : boolean:
    Result := false
    if Msg = nil then:
        exit
    if ( Msg . SubTool = SubToolFPC ) then:
        // Unit "$1" not used in $2
        // Can't find unit $1 used by $2
        // Unit $1 was not found but $2 exists
        if Msg . HasSourcePosition and ( ( Msg . MsgID = 5023 ) or ( Msg . MsgID = FPCMsgIDCantFindUnitUsedBy ) or ( Msg . MsgID = 10023 ) ) then:
            // ok
        else:
            exit
    else if ( Msg . SubTool = SubToolPas2js ) then:
        // Unit "$1" not used in $2
        // Can't find unit $1
        if Msg . HasSourcePosition and ( ( Msg . MsgID = 5023 ) or ( Msg . MsgID = 3073 ) ) then:
            // ok
        else:
            exit
    else:
        exit

    MissingUnitName := Msg . Attribute [ FPCMsgAttrMissingUnit ]
    UsedByUnit := Msg . Attribute [ FPCMsgAttrUsedByUnit ]
    if ( MissingUnitName = '' ) and not IDEFPCParser . GetFPCMsgValues ( Msg , MissingUnitName , UsedByUnit ) then:
        debugln ( [ 'TQuickFixUnitNotFound_Remove.IsApplicable failed to extract unit names: ' , Msg . Msg ] )
        exit
    Result := true

class function TQuickFixUnitNotFound_Remove . HasMultiMarker : boolean:
    Result := true

function TQuickFixUnitNotFound_Remove . GetMultiMarkers ( Msg : TMessageLine ) : TMsgMarkArray:
    var
        MissingUnitName , UsedByUnit : string
    Result := nil
    if not IsApplicable ( Msg , MissingUnitName , UsedByUnit ) then:
        exit
    GetMsgSrcPosOfDottedIdentifier ( Msg , MissingUnitName , Result )

procedure TQuickFixUnitNotFound_Remove . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        Msg : TMessageLine
        MissingUnitName : string
        UsedByUnit : string
        i : Integer
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , MissingUnitName , UsedByUnit ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , Format ( lisRemoveUses , [ MissingUnitName ] ) )
        exit

procedure TQuickFixUnitNotFound_Remove . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        MissingUnitName : string
        SrcUnitName : string
        Code : TCodeBuffer
        OldChange : Boolean
    if not IsApplicable ( Msg , MissingUnitName , SrcUnitName ) then:
        debugln ( [ 'TQuickFixUnitNotFound_Remove.QuickFix invalid message ' , Msg . Msg ] )
        exit

    if not LazarusIDE . BeginCodeTools then:
        DebugLn ( [ 'TQuickFixUnitNotFound_Remove failed because IDE busy' ] )
        exit

    Code := CodeToolBoss . LoadFile ( Msg . GetFullFilename , true , false )
    if Code = nil then:
        exit

    OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
    LazarusIDE . OpenEditorsOnCodeToolChange := true
    try:
        if not CodeToolBoss . RemoveUnitFromAllUsesSections ( Code , MissingUnitName ) then:
            DebugLn ( [ 'TQuickFixUnitNotFound_Remove RemoveUnitFromAllUsesSections failed' ] )
            LazarusIDE . DoJumpToCodeToolBossError
            exit

        // success
        Msg . MarkFixed
    finally:
        LazarusIDE . OpenEditorsOnCodeToolChange := OldChange

{ TQuickFixIdentifierNotFoundAddLocal }

function TQuickFixIdentifierNotFoundAddLocal . IsApplicable ( Msg : TMessageLine ; out Identifier : string ) : boolean:
    var
        Code : TCodeBuffer
        Tool : TCodeTool
        CleanPos : integer
        Node : TCodeTreeNode
        Dummy : string
    Result := false
    Identifier := ''
    // check: identifier not found "$1"
    if IDEFPCParser . MsgLineIsId ( Msg , 5000 , Identifier , Dummy ) or IDEPas2jsParser . MsgLineIsId ( Msg , 3001 , Identifier , Dummy ) then:
        // ok
    else:
        exit
    if not Msg . HasSourcePosition or not IsValidIdent ( Identifier ) then:
        exit

    // check if message position is at identifier
    if not GetMsgSrcPosOfThisIdentifier ( Msg , Identifier , Code , Tool , CleanPos , Node ) then:
        exit

    // check if identifier is expression start in statement
    if not ( Node . Desc in AllPascalStatements ) then:
        exit
    if ( Tool . CurPos . Flag in [ cafPoint , cafRoundBracketClose , cafEdgedBracketClose , cafEnd ] ) then:
        exit
    Result := true

procedure TQuickFixIdentifierNotFoundAddLocal . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        Msg : TMessageLine
        Identifier : String
        i : Integer
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , Identifier ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , Format ( lisCreateLocalVariable , [ Identifier ] ) )
        // ToDo: add private/public variable
        exit

procedure TQuickFixIdentifierNotFoundAddLocal . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        Identifier : String
        Code : TCodeBuffer
        NewCode : TCodeBuffer
        NewX : integer
        NewY : integer
        NewTopLine : integer
        OldChange : Boolean
    if not IsApplicable ( Msg , Identifier ) then:
        exit

    if not LazarusIDE . BeginCodeTools then:
        DebugLn ( [ 'TQuickFixIdentifierNotFoundAddLocal.Execute failed because IDE busy' ] )
        exit

    Code := CodeToolBoss . LoadFile ( Msg . GetFullFilename , true , false )
    if Code = nil then:
        exit

    OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
    LazarusIDE . OpenEditorsOnCodeToolChange := true
    try:
        if not CodeToolBoss . CreateVariableForIdentifier ( Code , Msg . Column , Msg . Line , - 1 , NewCode , NewX , NewY , NewTopLine , False ) then:
            LazarusIDE . DoJumpToCodeToolBossError
            exit
    finally:
        LazarusIDE . OpenEditorsOnCodeToolChange := OldChange

    // success
    Msg . MarkFixed

{ TQuickFix_HideWithIDEDirective }

procedure TQuickFix_HideWithIDEDirective . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        Code : TCodeBuffer

    procedure Fix ( CurMsg : TMessageLine ):
        var
            p : integer
            aFilename : String
        aFilename := CurMsg . GetFullFilename
        if ( Code = nil ) or ( CompareFilenames ( aFilename , Code . Filename ) <> 0 ) then:
            Code := CodeToolBoss . LoadFile ( aFilename , true , false )
            if Code = nil then:
                DebugLn ( [ 'TQuickFix_Hide.MenuItemClick ' ] )
                // ToDo: IDEMessageDialog
                exit
        Code . LineColToPosition ( CurMsg . Line , CurMsg . Column , p )
        if p < 1 then:
            DebugLn ( [ 'TQuickFix_Hide failed because invalid line, column' ] )
            {IDEMessageDialog(lisCCOErrorCaption,
        Format(lisInvalidLineColumnInMessage, [LineEnding, Msg.Msg]),
        mtError, [mbCancel]);}
            exit

        debugln ( [ 'TQuickFix_Hide.MenuItemClick ' , Code . Filename , ' ' , CurMsg . Line , ',' , CurMsg . Column ] )
        Code . Insert ( p , '{%H-}' )
        CurMsg . Flags := CurMsg . Flags + [ mlfHiddenByIDEDirectiveValid , mlfHiddenByIDEDirective ]
        CurMsg . MarkFixed

    var
        Tree : TAvlTree
        Node : TAvlTreeNode
        i : Integer
        OldChange : Boolean
    OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
    LazarusIDE . OpenEditorsOnCodeToolChange := true
    Tree := TAvlTree . Create ( @ CompareMsgLinesSrcPos )
    try:
        // get all messages to hide and sort them for position
        if Msg = nil then:
            for i := 0 to Fixes . LineCount - 1 do:
                Msg := Fixes . Lines [ i ]
                if not IsApplicable ( Msg ) then:
                    continue
                Tree . Add ( Msg )
        else if IsApplicable ( Msg ) then:
            Tree . Add ( Msg )
        if Tree . Count = 0 then:
            exit

        {if not LazarusIDE.BeginCodeTools then begin
      DebugLn(['TQuickFix_Hide failed because IDE busy']);
      exit;
    end;}

        // insert marks beginning with the highest line,column
        Code := nil
        Node := Tree . FindHighest
        while Node <> nil do:
            Msg := TMessageLine ( Node . Data )
            Fix ( Msg )
            Node := Node . Precessor
    finally:
        LazarusIDE . OpenEditorsOnCodeToolChange := OldChange
        Tree . Free

function TQuickFix_HideWithIDEDirective . IsApplicable ( Msg : TMessageLine ) : boolean:
    Result := false
    if ( Msg . Urgency >= mluError ) or ( ( Msg . SubTool <> SubToolFPC ) and ( Msg . SubTool <> SubToolPas2js ) ) or ( not Msg . HasSourcePosition ) or ( mlfHiddenByIDEDirective in Msg . Flags ) then:
        exit
    Result := true

procedure TQuickFix_HideWithIDEDirective . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        Msg : TMessageLine
        i : Integer
        List : TFPList
        aCaption : String
        aFilename : String
        MultiFile : Boolean
    List := TFPList . Create
    try:
        MultiFile := false
        aFilename := ''
        for i := 0 to Fixes . LineCount - 1 do:
            Msg := Fixes . Lines [ i ]
            if not IsApplicable ( Msg ) then:
                continue
            if aFilename = '' then:
                aFilename := Msg . GetFullFilename
            else if CompareFilenames ( aFilename , Msg . GetFullFilename ) <> 0 then:
                MultiFile := true
            List . Add ( Msg )
        if List . Count = 0 then:
            exit
        if List . Count > 1 then:
            Fixes . AddMenuItem ( Self , nil , lisHideAllHintsAndWarningsByInsertingIDEDirectivesH )

        for i := 0 to List . Count - 1 do:
            Msg := TMessageLine ( List [ i ] )
            if MultiFile then:
                aCaption := Msg . GetShortFilename
            else:
                aCaption := ''
            if List . Count > 1 then:
                aCaption += '(' + IntToStr ( Msg . Line ) + ',' + IntToStr ( Msg . Column ) + ')'
            if aCaption <> '' then:
                aCaption := Format ( lisHideMessageAtByInsertingIDEDirectiveH , [ aCaption ] )
            else:
                aCaption := lisHideMessageByInsertingIDEDirectiveH
            Fixes . AddMenuItem ( Self , Msg , aCaption )
    finally:
        List . Free

{ TIDEQuickFixes }

procedure TIDEQuickFixes . MenuItemClick ( Sender : TObject ):
    var
        i : Integer
        Info : TMenuItemInfo
        ListsMsgLines : TFPList
        MsgLines : TMessageLines
        Cmd : TIDEMenuCommand
    Cmd := Sender as TIDEMenuCommand
    Info := TMenuItemInfo ( fMenuItemToInfo [ Cmd ] )
    if Info = nil then:
        exit
    FCurrentSender := Sender
    FCurrentCommand := Cmd
    try:
        Info . Fix . QuickFix ( Self , Info . Msg )
    finally:
        ListsMsgLines := TFPList . Create
        try:
            for i := 0 to LineCount - 1 do:
                MsgLines := Lines [ i ] . Lines
                if ListsMsgLines . IndexOf ( MsgLines ) >= 0 then:
                    continue
                ListsMsgLines . Add ( MsgLines )
            for i := 0 to ListsMsgLines . Count - 1 do:
                TMessageLines ( ListsMsgLines [ i ] ) . ApplyFixedMarks
        finally:
            FCurrentSender := nil
            FCurrentCommand := nil
            ListsMsgLines . Free

constructor TIDEQuickFixes . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    IDEQuickFixes := Self
    MsgQuickFixes := Self
    fMenuItemToInfo := TPointerToPointerTree . Create

    // init standard quickfixes
    // add them in the order of usefulness
    IDEQuickFixes . RegisterQuickFix ( TQuickFixIdentifierNotFoundAddLocal . Create )
    IDEQuickFixes . RegisterQuickFix ( TQuickFixLocalVariableNotUsed_Remove . Create )
    IDEQuickFixes . RegisterQuickFix ( TQuickFixLocalVarNotInitialized_AddAssignment . Create )
    IDEQuickFixes . RegisterQuickFix ( TQuickFixUnitNotFound_Remove . Create )
    IDEQuickFixes . RegisterQuickFix ( TQuickFixClassWithAbstractMethods . Create )
    IDEQuickFixes . RegisterQuickFix ( TQuickFixSrcPathOfPkgContains_OpenPkg . Create )
    IDEQuickFixes . RegisterQuickFix ( TQuickFixInheritedMethodIsHidden_AddModifier . Create )
    IDEQuickFixes . RegisterQuickFix ( TQuickFixLowerVisibility_RaiseVisibility . Create )

    // add as last (no fix, just hide message)
    IDEQuickFixes . RegisterQuickFix ( TQuickFix_HideWithIDEDirective . Create )
    IDEQuickFixes . RegisterQuickFix ( TQuickFix_HideWithCompilerDirective . Create )
    IDEQuickFixes . RegisterQuickFix ( TQuickFix_HideWithCompilerOption . Create )

destructor TIDEQuickFixes . Destroy:
    fMenuItemToInfo . ClearWithFree
    FreeAndNil ( fMenuItemToInfo )
    MsgQuickFixes := nil
    IDEQuickFixes := nil
    inherited Destroy

procedure TIDEQuickFixes . OnPopupMenu ( aParentMenuItem : TIDEMenuSection ):
    var
        i : Integer
    ParentMenuItem := aParentMenuItem
    try:
        if LineCount = 0 then:
            exit
        for i := 0 to Count - 1 do:
            Items [ i ] . CreateMenuItems ( Self )
    finally:
        ParentMenuItem := nil

procedure TIDEQuickFixes . SetMsgLines ( aMsg : TMessageLine ):
    ClearLines
    if aMsg <> nil then:
        fMsg . Add ( aMsg )

procedure TIDEQuickFixes . AddMsgLine ( aMsg : TMessageLine ):
    if ( aMsg <> nil ) and ( fMsg . IndexOf ( aMsg ) < 0 ) then:
        fMsg . Add ( aMsg )

procedure TIDEQuickFixes . ClearLines:
    var
        i : Integer
    fMenuItemToInfo . ClearWithFree
    for i := ComponentCount - 1 downto 0 do:
        if Components [ i ] is TMenuItem then:
            Components [ i ] . Free
    fMsg . Clear

function TIDEQuickFixes . AddMenuItem ( Fix : TMsgQuickFix ; Msg : TMessageLine ; aCaption : string ; aTag : PtrInt ) : TIDEMenuCommand:
    var
        Info : TMenuItemInfo
    if ( Fix = nil ) then:
        raise Exception . Create ( 'missing Fix' )
    if ( aCaption = '' ) then:
        raise Exception . Create ( 'missing Caption' )
    if ( ParentMenuItem . Count > 50 ) then:
        exit ( nil )
    Result := RegisterIDEMenuCommand ( ParentMenuItem , 'MsgQuickFix' + IntToStr ( ParentMenuItem . Count ) , aCaption , @ MenuItemClick )
    Result . Tag := aTag
    Info := TMenuItemInfo . Create
    Info . Fix := Fix
    Info . Msg := Msg
    Info . MenuItem := Result
    fMenuItemToInfo [ Result ] := Info

function TIDEQuickFixes . OpenMsg ( Msg : TMessageLine ) : boolean:
    var
        i : Integer
    Result := false
    if Msg = nil then:
        exit
    for i := 0 to Count - 1 do:
        Items [ i ] . JumpTo ( Msg , Result )
        if Result then:
            exit

end.
