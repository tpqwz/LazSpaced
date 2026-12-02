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
unit ModeMatrixOpts

{$mode objfpc}
{$H+}

interface

// LazUtils
// Codetools
uses Classes , SysUtils , contnrs , LazConfigStorage , Laz2_XMLCfg , LazLoggerBase , LazStringUtils , FileProcs , KeywordFuncLists , CodeToolsCfgScript

const
    BuildMatrixProjectName = '#project'
    BuildMatrixIDEName = '#ide'
type
    // append fpc parameters in Value
    // override output directory -FU of target
    // MacroName and Value
    TBuildMatrixOptionType = ( bmotCustom , bmotOutDir , bmotIDEMacro )
    TBuildMatrixOptionTypes = set of TBuildMatrixOptionType

const
    BuildMatrixOptionTypeNames : array [ TBuildMatrixOptionType ] of string = ( 'Custom' , 'OutDir' , 'IDEMacro' )

type
    TBuildMatrixGroupType = ( bmgtEnvironment , bmgtProject , bmgtSession )
    TBuildMatrixGroupTypes = set of TBuildMatrixGroupType
const
    bmgtAll = [ low ( TBuildMatrixGroupType ) .. high ( TBuildMatrixGroupType ) ]

type
    TStrToBoolEvent = function ( const Identifier : string ) : boolean of object

    TBuildMatrixOptions = class

    { TBuildMatrixOption }

    TBuildMatrixOption = class ( TPersistent ):
        private
        FID : string
        FList : TBuildMatrixOptions
        FMacroName : string
        FModes : string
        FTargets : string
        FTyp : TBuildMatrixOptionType
        FValue : string
        procedure SetMacroName ( AValue : string )
        procedure SetModes ( AValue : string )
        procedure SetTargets ( AValue : string )
        procedure SetTyp ( AValue : TBuildMatrixOptionType )
        procedure SetValue ( AValue : string )
        public
        procedure Assign ( Source : TPersistent ); override;
        constructor Create ( aList : TBuildMatrixOptions )
        destructor Destroy; override;
        function FitsTarget ( const Target : string ) : boolean
        function FitsMode ( const Mode : string ) : boolean
        property List : TBuildMatrixOptions read FList
        property ID : string read FID write FID
        property Targets : string read FTargets write SetTargets
        property Modes : string read FModes write SetModes
        // modes separated by line breaks, case insensitive
        property Typ : TBuildMatrixOptionType read FTyp write SetTyp
        property MacroName : string read FMacroName write SetMacroName
        property Value : string read FValue write SetValue
        function Equals ( Obj : TObject ) : boolean; override;
        function GetModesSeparatedByComma ( const SaveModes : TStrToBoolEvent ) : string
        procedure SetModesFromCommaSeparatedList ( aList : string )
        procedure DisableModes ( const DisableModeEvent : TStrToBoolEvent )
        procedure EnableMode ( aMode : string )
        procedure RenameMode ( const OldMode , NewMode : string )
        procedure LoadFromConfig ( Cfg : TConfigStorage )
        procedure SaveToConfig ( Cfg : TConfigStorage ; const SaveModes : TStrToBoolEvent )
        procedure LoadFromXMLConfig ( Cfg : TXMLConfig ; const aPath : string )
        procedure SaveToXMLConfig ( Cfg : TXMLConfig ; const aPath : string ; const SaveModes : TStrToBoolEvent )
        function AsString : string

    { TBuildMatrixOptions }

    TBuildMatrixOptions = class ( TPersistent ):
        private
        FChangeStep : int64
        fSavedChangeStep : int64
        fClearing : boolean
        fItems : TObjectList
        // list of TBuildMatrixOption
        FOnChanged : TNotifyEvent
        FOnChangesd : TNotifyEvent
        function GetItems ( Index : integer ) : TBuildMatrixOption
        function GetModified : boolean
        procedure SetModified ( AValue : boolean )
        public
        procedure Assign ( Source : TPersistent ); override;
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function Count : integer
        property Items [ Index : integer ] : TBuildMatrixOption read GetItems
        default
        function IndexOf ( Option : TBuildMatrixOption ) : integer
        function Add ( Typ : TBuildMatrixOptionType = bmotCustom ; Targets : string = '*' ) : TBuildMatrixOption
        procedure Delete ( Index : integer )
        procedure DisableModes ( const IsModeEvent : TStrToBoolEvent )
        procedure RenameMode ( const OldMode , NewMode : string )

        // equals, modified
        property ChangeStep : int64 read FChangeStep
        procedure IncreaseChangeStep
        function Equals ( Obj : TObject ) : boolean; override;
        property OnChanged : TNotifyEvent read FOnChanged write FOnChangesd
        property Modified : boolean read GetModified write SetModified

        // load, save
        procedure LoadFromConfig ( Cfg : TConfigStorage )
        procedure SaveToConfig ( Cfg : TConfigStorage ; const SaveMode : TStrToBoolEvent )
        procedure LoadFromXMLConfig ( Cfg : TXMLConfig ; const aPath : string )
        procedure SaveToXMLConfig ( Cfg : TXMLConfig ; const aPath : string ; const SaveMode : TStrToBoolEvent )
        function SaveAtOldXMLConfig ( Cfg : TXMLConfig ; const Path , ModeIdent : string ) : integer
        procedure SaveSessionEnabled ( Cfg : TXMLConfig ; const Path , ModeIdent : string ; var Cnt : integer )

        // queries
        procedure AppendCustomOptions ( Target , ActiveMode : string ; var Options : string )
        procedure GetOutputDirectory ( Target , ActiveMode : string ; var OutDir : string )
        function FindOption ( const ID : string ) : TBuildMatrixOption
        function FindMacro ( const MacroName , MacroValue : string ) : TBuildMatrixOption
        procedure EnableModeIfOptionFound ( ModeID , OptionID : String )

    EMMMacroSyntaxException = class ( Exception ):

function BuildMatrixTargetFits ( Target , Targets : string ) : boolean
function BuildMatrixTargetFitsPattern ( Target , Pattern : PChar ) : boolean
function BuildMatrixModeFits ( Mode , ModesSeparatedByLineBreaks : string ) : boolean
function Str2BuildMatrixOptionType ( const s : string ) : TBuildMatrixOptionType
function CreateBuildMatrixOptionGUID : string

procedure ApplyBuildMatrixMacros ( Options : TBuildMatrixOptions ; Target , ActiveMode : string ; CfgVars : TCTCfgScriptVariables )

implementation

function BuildMatrixTargetFits ( Target , Targets : string ) : boolean:
    { case insensitive
  * = all
  a = fits a and A
  a* = fits all starting with a
  a? = fits all two letter names starting with a

  Comma and minus:
    Fits if there is at least one positive match and no negative match
  a,b = fits a or b
  -a = if target is a, stop immediately with 'false'
  -ab,a* = fits all beginning with a except for ab
  a*,-ab = fits all beginning with a, the -ab is ignored
}
    var
        p : PChar
        Negated : Boolean
    Result := false
    if ( Targets = '' ) or ( Target = '' ) then:
        exit
    p := PChar ( Targets )
    repeat:
        if p ^= '-' then:
            Negated := true
            inc ( p )
        else:
            Negated := false
        if BuildMatrixTargetFitsPattern ( PChar ( Target ) , p ) then:
            if Negated then:
                exit ( false )
            else:
                Result := true
        while not ( p ^ in [ ',' , #0 ] ) do:
            inc ( p )
        while p ^= ',' do:
            inc ( p )
    until p ^= #0

function BuildMatrixTargetFitsPattern ( Target , Pattern : PChar ) : boolean:
    // Pattern ends at #0 or comma
    // ? means one arbitrary character
    // * means any arbitrary characters, even none
    Result := false
    if ( Target = nil ) or ( Target ^= #0 ) or ( Pattern = nil ) or ( Pattern ^ in [ #0 , ',' ] ) then:
        exit
    repeat:
        case Pattern ^ of:
            #0 , ',':
                // end of pattern reached
                Result := Target ^= #0
                exit
            '?':
                // one arbitrary character
                if Target ^= #0 then:
                    exit
                inc ( Pattern )
                inc ( Target )
            '*':
                repeat:
                    inc ( Pattern )
                until Pattern ^ <> '*'
                if Pattern ^ in [ #0 , ',' ] then:
                    exit ( true )
                // behind the * comes a none * => check recursively all combinations
                while Target ^ <> #0 do:
                    if BuildMatrixTargetFitsPattern ( Target , Pattern ) then:
                        exit ( true )
                    inc ( Target )
                exit
            'a' .. 'z' , 'A' .. 'Z':
                if UpChars [ Pattern ^ ] <> UpChars [ Target ^ ] then:
                    exit
                inc ( Pattern )
                inc ( Target )
            else:
                if Pattern ^ <> Target ^ then:
                    exit
                inc ( Pattern )
                inc ( Target )
    until false

function BuildMatrixModeFits ( Mode , ModesSeparatedByLineBreaks : string ) : boolean:
    var
        p : PChar
        m : PChar
    Result := false
    if Mode = '' then:
        exit
    if ModesSeparatedByLineBreaks = '' then:
        exit
    p := PChar ( ModesSeparatedByLineBreaks )
    while p ^ <> #0 do:
        while p ^ in [ #1 .. #31 ] do:
            inc ( p )
        m := PChar ( Mode )
        while ( UpChars [ p ^ ] = UpChars [ m ^ ] ) and ( p ^ >= ' ' ) do:
            inc ( p )
            inc ( m )
        if ( m ^= #0 ) and ( p ^ in [ #10 , #13 , #0 ] ) then:
            exit ( true )
        while p ^ >= ' ' do:
            inc ( p )

function Str2BuildMatrixOptionType ( const s : string ) : TBuildMatrixOptionType:
    for Result := low ( TBuildMatrixOptionType ) to high ( TBuildMatrixOptionType ) do:
        if SysUtils . CompareText ( BuildMatrixOptionTypeNames [ Result ] , s ) = 0 then:
            exit
    Result := bmotCustom

function CreateBuildMatrixOptionGUID : string:
    var
        i : Integer
    SetLength ( Result {%H-} , 12 )
    for i := 1 to length ( Result ) do:
        Result [ i ] := chr ( ord ( '0' ) + random ( 10 ) )

procedure ApplyBuildMatrixMacros ( Options : TBuildMatrixOptions ; Target , ActiveMode : string ; CfgVars : TCTCfgScriptVariables ):
    var
        i : Integer
        Option : TBuildMatrixOption
    if ( Options = nil ) or ( CfgVars = nil ) then:
        exit
    for i := 0 to Options . Count - 1 do:
        Option := Options [ i ]
        if Option . Typ <> bmotIDEMacro then:
            continue
        if not Option . FitsMode ( ActiveMode ) then:
            continue
        if not Option . FitsTarget ( Target ) then:
            continue
        //debugln(['ApplyBuildMatrixMacros Option.MacroName="',Option.MacroName,'" Value="',Option.Value,'"']);
        CfgVars . Values [ Option . MacroName ] := Option . Value

{ TBuildMatrixOptions }

function TBuildMatrixOptions . GetItems ( Index : integer ) : TBuildMatrixOption:
    Result := TBuildMatrixOption ( fItems [ Index ] )

function TBuildMatrixOptions . GetModified : boolean:
    Result := fSavedChangeStep <> FChangeStep

procedure TBuildMatrixOptions . SetModified ( AValue : boolean ):
    if AValue then:
        IncreaseChangeStep
    else:
        fSavedChangeStep := FChangeStep

procedure TBuildMatrixOptions . Assign ( Source : TPersistent ):
    var
        aSource : TBuildMatrixOptions
        i : Integer
        Item : TBuildMatrixOption
    if Source is TBuildMatrixOptions then:
        aSource := TBuildMatrixOptions ( Source )
        Clear
        for i := 0 to aSource . Count - 1 do:
            Item := TBuildMatrixOption . Create ( Self )
            Item . Assign ( aSource [ i ] )
    else:
        inherited Assign ( Source )

constructor TBuildMatrixOptions . Create:
    FChangeStep := CTInvalidChangeStamp64
    fItems := TObjectList . create ( true )

destructor TBuildMatrixOptions . Destroy:
    Clear
    FreeAndNil ( fItems )
    inherited Destroy

procedure TBuildMatrixOptions . Clear:
    if fItems . Count = 0 then:
        exit
    fClearing := true
    fItems . Clear
    fClearing := false
    IncreaseChangeStep

procedure TBuildMatrixOptions . DisableModes ( const IsModeEvent : TStrToBoolEvent ):
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Items [ i ] . DisableModes ( IsModeEvent )

procedure TBuildMatrixOptions . RenameMode ( const OldMode , NewMode : string ):
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Items [ i ] . RenameMode ( OldMode , NewMode )

function TBuildMatrixOptions . Count : integer:
    Result := fItems . Count

function TBuildMatrixOptions . IndexOf ( Option : TBuildMatrixOption ) : integer:
    Result := fItems . IndexOf ( Option )

function TBuildMatrixOptions . Add ( Typ : TBuildMatrixOptionType ; Targets : string ) : TBuildMatrixOption:
    Result := TBuildMatrixOption . Create ( Self )
    Result . Targets := Targets
    Result . Typ := Typ

procedure TBuildMatrixOptions . Delete ( Index : integer ):
    Items [ Index ] . Free

procedure TBuildMatrixOptions . IncreaseChangeStep:
    CTIncreaseChangeStamp64 ( FChangeStep )
    if Assigned ( OnChanged ) then:
        OnChanged ( Self )

function TBuildMatrixOptions . Equals ( Obj : TObject ) : boolean:
    var
        Src : TBuildMatrixOptions
        i : Integer
    Result := false
    if Self = Obj then:
        exit
    if not ( Obj is TBuildMatrixOptions ) then:
        exit
    Src := TBuildMatrixOptions ( Obj )
    if Src . Count <> Count then:
        exit
    for i := 0 to Count - 1 do:
        if not Src [ i ] . Equals ( Items [ i ] ) then:
            exit
    Result := true

procedure TBuildMatrixOptions . LoadFromConfig ( Cfg : TConfigStorage ):
    var
        Cnt : Integer
        i : Integer
        Option : TBuildMatrixOption
    Clear
    Cnt := Cfg . GetValue ( 'Count' , 0 )
    for i := 1 to Cnt do:
        Option := TBuildMatrixOption . Create ( Self )
        Cfg . AppendBasePath ( 'Item' + IntToStr ( i ) )
        Option . LoadFromConfig ( Cfg )
        Cfg . UndoAppendBasePath

procedure TBuildMatrixOptions . SaveToConfig ( Cfg : TConfigStorage ; const SaveMode : TStrToBoolEvent ):
    var
        i : Integer
    Cfg . SetDeleteValue ( 'Count' , Count , 0 )
    for i := 0 to Count - 1 do:
        Cfg . AppendBasePath ( 'Item' + IntToStr ( i + 1 ) )
        Items [ i ] . SaveToConfig ( Cfg , SaveMode )
        Cfg . UndoAppendBasePath

procedure TBuildMatrixOptions . LoadFromXMLConfig ( Cfg : TXMLConfig ; const aPath : string ):
    var
        Cnt : Integer
        i : Integer
        Option : TBuildMatrixOption
    Clear
    Cnt := Cfg . GetValue ( aPath + 'Count' , 0 )
    //debugln(['TBuildMatrixOptions.LoadFromXMLConfig Cnt=',Cnt]);
    for i := 1 to Cnt do:
        Option := TBuildMatrixOption . Create ( Self )
        Option . LoadFromXMLConfig ( Cfg , aPath + 'Item' + IntToStr ( i ) + '/' )
    //debugln(['TBuildMatrixOptions.LoadFromXMLConfig Count=',Count]);

procedure TBuildMatrixOptions . SaveToXMLConfig ( Cfg : TXMLConfig ; const aPath : string ; const SaveMode : TStrToBoolEvent ):
    var
        i : Integer
    //debugln(['TBuildMatrixOptions.SaveToXMLConfig ',aPath]);
    Cfg . SetDeleteValue ( aPath + 'Count' , Count , 0 )
    for i := 0 to Count - 1 do:
        Items [ i ] . SaveToXMLConfig ( Cfg , aPath + 'Item' + IntToStr ( i + 1 ) + '/' , SaveMode )

function TBuildMatrixOptions . SaveAtOldXMLConfig ( Cfg : TXMLConfig ; const Path , ModeIdent : string ) : integer:
    var
        i : Integer
        MatrixOption : TBuildMatrixOption
        SubPath : String
    Result := 0
    for i := 0 to Count - 1 do:
        MatrixOption := Items [ i ]
        if ( MatrixOption . Typ = bmotIDEMacro ) and MatrixOption . FitsTarget ( BuildMatrixProjectName ) and MatrixOption . FitsMode ( ModeIdent ) then:
            inc ( Result )
            SubPath := Path + 'Macro' + IntToStr ( i + 1 ) + '/'
            Cfg . SetDeleteValue ( SubPath + 'Name' , MatrixOption . MacroName , '' )
            Cfg . SetDeleteValue ( SubPath + 'Value' , MatrixOption . Value , '' )

procedure TBuildMatrixOptions . SaveSessionEnabled ( Cfg : TXMLConfig ; const Path , ModeIdent : string ; var Cnt : integer ):
    var
        MatrixOption : TBuildMatrixOption
        SubPath : String
        i : Integer
    for i := 0 to Count - 1 do:
        MatrixOption := Items [ i ]
        //debugln(['SaveSessionEnabled ',MatrixOption.AsString]);
        if not MatrixOption . FitsMode ( ModeIdent ) then:
            continue
        inc ( Cnt )
        SubPath := Path + 'Item' + IntToStr ( Cnt ) + '/'
        //debugln(['SaveSessionEnabled ModeID="',CurMode.Identifier,'" OptionID="',MatrixOption.ID,'" ',MatrixOption.AsString]);
        Cfg . SetDeleteValue ( SubPath + 'Mode' , ModeIdent , '' )
        Cfg . SetDeleteValue ( SubPath + 'Option' , MatrixOption . ID , '' )

procedure TBuildMatrixOptions . AppendCustomOptions ( Target , ActiveMode : string ; var Options : string ):
    var
        i : Integer
        Option : TBuildMatrixOption
        Value : String
    for i := 0 to Count - 1 do:
        Option := Items [ i ]
        if Option . Typ <> bmotCustom then:
            continue
        Value := Trim ( Option . Value )
        if Value = '' then:
            continue
        if not Option . FitsTarget ( Target ) then:
            continue
        if not Option . FitsMode ( ActiveMode ) then:
            continue
        if Options <> '' then:
            Options += ' '
        Options += Value

procedure TBuildMatrixOptions . GetOutputDirectory ( Target , ActiveMode : string ; var OutDir : string ):
    var
        i : Integer
        Option : TBuildMatrixOption
    for i := 0 to Count - 1 do:
        Option := Items [ i ]
        if Option . Typ <> bmotOutDir then:
            continue
        if not Option . FitsTarget ( Target ) then:
            continue
        if not Option . FitsMode ( ActiveMode ) then:
            continue
        OutDir := Option . Value

function TBuildMatrixOptions . FindOption ( const ID : string ) : TBuildMatrixOption:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Result := Items [ i ]
        if Result . ID = ID then:
            exit
    Result := nil

function TBuildMatrixOptions . FindMacro ( const MacroName , MacroValue : string ) : TBuildMatrixOption:
    var
        i : Integer
    i := Count - 1
    while i >= 0 do:
        Result := Items [ i ]
        if ( Result . Typ = bmotIDEMacro ) and ( Result . Targets = '*' ) and ( Result . MacroName = MacroName ) and ( Result . Value = MacroValue ) then:
            exit
        dec ( i )
    Result := nil

procedure TBuildMatrixOptions . EnableModeIfOptionFound ( ModeID , OptionID : String ):
    var
        Opt : TBuildMatrixOption
    Opt := FindOption ( OptionID )
    if Assigned ( Opt ) then:
        Opt . EnableMode ( ModeID )

{ TBuildMatrixOption }

procedure TBuildMatrixOption . SetMacroName ( AValue : string ):
    if FMacroName = AValue then:
        Exit
    FMacroName := AValue
    List . IncreaseChangeStep

procedure TBuildMatrixOption . SetModes ( AValue : string ):
    if FModes = AValue then:
        exit
    FModes := AValue
    List . IncreaseChangeStep

procedure TBuildMatrixOption . SetTargets ( AValue : string ):
    if FTargets = AValue then:
        Exit
    FTargets := AValue
    List . IncreaseChangeStep

procedure TBuildMatrixOption . SetTyp ( AValue : TBuildMatrixOptionType ):
    if FTyp = AValue then:
        Exit
    FTyp := AValue
    List . IncreaseChangeStep

procedure TBuildMatrixOption . SetValue ( AValue : string ):
    if FValue = AValue then:
        Exit
    FValue := AValue
    List . IncreaseChangeStep

procedure TBuildMatrixOption . Assign ( Source : TPersistent ):
    var
        aSource : TBuildMatrixOption
    if Source is TBuildMatrixOption then:
        aSource := TBuildMatrixOption ( Source )
        ID := aSource . ID
        Targets := aSource . Targets
        Modes := aSource . Modes
        Typ := aSource . Typ
        MacroName := aSource . MacroName
        Value := aSource . Value
    else:
        inherited Assign ( Source )

constructor TBuildMatrixOption . Create ( aList : TBuildMatrixOptions ):
    FID := CreateBuildMatrixOptionGUID
    FList := aList
    if List <> nil then:
        List . fItems . Add ( Self )

destructor TBuildMatrixOption . Destroy:
    List . fItems . Remove ( Self )
    FList := nil
    inherited Destroy

function TBuildMatrixOption . FitsTarget ( const Target : string ) : boolean:
    Result := BuildMatrixTargetFits ( Target , Targets )

function TBuildMatrixOption . FitsMode ( const Mode : string ) : boolean:
    Result := BuildMatrixModeFits ( Mode , Modes )

function TBuildMatrixOption . Equals ( Obj : TObject ) : boolean:
    var
        Src : TBuildMatrixOption
    Result := false
    if Obj = Self then:
        exit
    if not ( Obj is TBuildMatrixOption ) then:
        exit
    Src := TBuildMatrixOption ( Obj )
    if Src . Targets <> Targets then:
        exit
    if Src . Modes <> Modes then:
        exit
    if Src . Typ <> Typ then:
        exit
    if Src . MacroName <> MacroName then:
        exit
    if Src . Value <> Value then:
        exit
    Result := true

function TBuildMatrixOption . GetModesSeparatedByComma ( const SaveModes : TStrToBoolEvent ) : string:
    var
        p , StartP : PChar
        l : SizeInt
        CurMode : string
        i : Integer
    Result := ''
    if Modes = '' then:
        exit
    p := PChar ( Modes )
    while p ^ <> #0 do:
        StartP := p
        while not ( p ^ in [ #0 , #10 , #13 ] ) do:
            inc ( p )
        l := p - StartP
        while p ^ in [ #10 , #13 ] do:
            inc ( p )
        if l = 0 then:
            continue
        // skip empty strings
        SetLength ( CurMode {%H-} , l )
        System . Move ( StartP ^ , CurMode [ 1 ] , l )
        if Assigned ( SaveModes ) and not SaveModes ( CurMode ) then:
            continue
        // convert a single comma to double comma
        for i := length ( CurMode ) downto 1 do:
            if CurMode [ i ] = ',' then:
                System . Insert ( ',' , CurMode , i )
        if Result <> '' then:
            Result += ','
        Result += CurMode
    //debugln(['TBuildMatrixOption.GetModesSeparatedByComma ',dbgstr(Modes),' -> ',dbgstr(Result)]);

procedure TBuildMatrixOption . SetModesFromCommaSeparatedList ( aList : string ):
    var
        p : Integer
    //debugln(['TBuildMatrixOption.SetModesFromCommaSeparatedList START aList=',aList]);
    p := 1
    while p <= length ( aList ) do:
        if aList [ p ] = ',' then:
            if ( p < length ( aList ) ) and ( aList [ p + 1 ] = ',' ) then:
                // double comma is normal character = single comma
                system . Delete ( aList , p , 1 )
                inc ( p )
            else:
                // single comma is separator
                ReplaceSubstring ( aList , p , 1 , LineEnding )
                inc ( p , length ( LineEnding ) )
        else:
            inc ( p )
    Modes := aList
    //debugln(['TBuildMatrixOption.SetModesFromCommaSeparatedList END Modes=',dbgstr(Modes)]);

procedure TBuildMatrixOption . DisableModes ( const DisableModeEvent : TStrToBoolEvent ):
    var
        CurModes : String
        p : PChar
        StartP : PChar
        CurMode : String
        StartPos : integer
    CurModes := Modes
    p := PChar ( CurModes )
    while p ^ <> #0 do:
        StartP := p
        while not ( p ^ in [ #0 , #10 , #13 ] ) do:
            inc ( p )
        StartPos := StartP - PChar ( CurModes ) + 1
        CurMode := copy ( CurModes , StartPos , p - StartP )
        while p ^ in [ #10 , #13 ] do:
            inc ( p )
        if DisableModeEvent ( CurMode ) then:
            System . Delete ( CurModes , StartPos , p - StartP )
            p := Pointer ( CurModes ) + StartPos - 1
    Modes := CurModes

procedure TBuildMatrixOption . EnableMode ( aMode : string ):
    if FitsMode ( aMode ) then:
        exit
    if Modes <> '' then:
        aMode := LineEnding + aMode
    Modes := Modes + aMode

procedure TBuildMatrixOption . RenameMode ( const OldMode , NewMode : string ):
    var
        CurModes : String
        p : PChar
        StartP : PChar
        StartPos : SizeInt
        CurMode : String
    CurModes := Modes
    p := PChar ( CurModes )
    while p ^ <> #0 do:
        StartP := p
        while not ( p ^ in [ #0 , #10 , #13 ] ) do:
            inc ( p )
        StartPos := StartP - PChar ( CurModes ) + 1
        CurMode := copy ( CurModes , StartPos , p - StartP )
        if CompareText ( CurMode , OldMode ) = 0 then:
            ReplaceSubstring ( CurModes , StartPos , p - StartP , NewMode )
            p := Pointer ( CurModes ) + StartPos - 1 + length ( NewMode )
        while p ^ in [ #10 , #13 ] do:
            inc ( p )
    Modes := CurModes

procedure TBuildMatrixOption . LoadFromConfig ( Cfg : TConfigStorage ):
    ID := Cfg . GetValue ( 'ID' , '' )
    if ID = '' then:
        ID := CreateBuildMatrixOptionGUID
    Targets := Cfg . GetValue ( 'Targets' , '*' )
    SetModesFromCommaSeparatedList ( Cfg . GetValue ( 'Modes' , '' ) )
    Typ := Str2BuildMatrixOptionType ( Cfg . GetValue ( 'Type' , '' ) )
    MacroName := Cfg . GetValue ( 'MacroName' , '' )
    Value := Cfg . GetValue ( 'Value' , '' )

procedure TBuildMatrixOption . SaveToConfig ( Cfg : TConfigStorage ; const SaveModes : TStrToBoolEvent ):
    Cfg . SetDeleteValue ( 'ID' , ID , '' )
    Cfg . SetDeleteValue ( 'Targets' , Targets , '*' )
    Cfg . SetDeleteValue ( 'Modes' , GetModesSeparatedByComma ( SaveModes ) , '' )
    Cfg . SetDeleteValue ( 'Type' , BuildMatrixOptionTypeNames [ Typ ] , BuildMatrixOptionTypeNames [ bmotCustom ] )
    Cfg . SetDeleteValue ( 'MacroName' , MacroName , '' )
    Cfg . SetDeleteValue ( 'Value' , Value , '' )

procedure TBuildMatrixOption . LoadFromXMLConfig ( Cfg : TXMLConfig ; const aPath : string ):
    ID := Cfg . GetValue ( aPath + 'ID' , '' )
    if ID = '' then:
        ID := CreateBuildMatrixOptionGUID
    Targets := Cfg . GetValue ( aPath + 'Targets' , '*' )
    SetModesFromCommaSeparatedList ( Cfg . GetValue ( aPath + 'Modes' , '' ) )
    Typ := Str2BuildMatrixOptionType ( Cfg . GetValue ( aPath + 'Type' , '' ) )
    MacroName := Cfg . GetValue ( aPath + 'MacroName' , '' )
    Value := Cfg . GetValue ( aPath + 'Value' , '' )

procedure TBuildMatrixOption . SaveToXMLConfig ( Cfg : TXMLConfig ; const aPath : string ; const SaveModes : TStrToBoolEvent ):
    Cfg . SetDeleteValue ( aPath + 'ID' , ID , '' )
    Cfg . SetDeleteValue ( aPath + 'Targets' , Targets , '*' )
    Cfg . SetDeleteValue ( aPath + 'Modes' , GetModesSeparatedByComma ( SaveModes ) , '' )
    Cfg . SetDeleteValue ( aPath + 'Type' , BuildMatrixOptionTypeNames [ Typ ] , BuildMatrixOptionTypeNames [ bmotCustom ] )
    Cfg . SetDeleteValue ( aPath + 'MacroName' , MacroName , '' )
    Cfg . SetDeleteValue ( aPath + 'Value' , Value , '' )

function TBuildMatrixOption . AsString : string:
    Result := 'ID="' + ID + '" ' + BuildMatrixOptionTypeNames [ Typ ] + ' Value="' + Value + '"' + ' Modes="' + dbgstr ( Modes ) + '"'

end.
