{
 *****************************************************************************
  This file is part of the LazEdit package from the Lazarus IDE.

  This content of this file is licensed: Modified LGPL-2
  Or at the users choice: Modified LGPL-3
  See the file COPYING.modifiedLGPL.txt, included in the Lazarus distribution,
  for details about the license.

  Alternatively, the contents of this file may be used under the terms of the
  Mozilla Public License Version 1.1 or 2.0 http://www.mozilla.org/MPL/

  A copy used under either License can have the other Licenses removed from this
  header. A note should be added that the original file is available with the
  above choice of License.
  Used units may have to be amended according to the choice.
 *****************************************************************************
}
unit LazEditHighlighterUtils

{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}

interface

uses Classes , SysUtils , fgl , Math , LazClasses , LazListClasses , LazListClassesBase , LazEditLineItemLists , LazEditTypes , Graphics , Generics . Collections , Generics . Defaults

type

    { TLazHighlighterRange }

    TLazHighlighterRange = class:
        protected
        function DoCompare ( Range : TLazHighlighterRange ; ASize : integer ) : integer; inline;
        function Compare ( Range : TLazHighlighterRange ) : integer; virtual;
        public
        constructor Create ( Template : TLazHighlighterRange ); virtual;
        procedure Assign ( Src : TLazHighlighterRange ); virtual; abstract;
    TLazHighlighterRangeClass = class of TLazHighlighterRange

    { TLazHighlighterRanges }

    TLazHighlighterRanges = class ( TRefCountedObject ):
        constructor Create; virtual;
        destructor Destroy; override;
        function GetEqual ( ARange : TLazHighlighterRange ) : TLazHighlighterRange; virtual; abstract;
        procedure Allocate; deprecated 'use AddReference // will be removed in 5.99';
        procedure Release; deprecated 'use ReleaseReference // will be removed in 5.99';
    TLazHighlighterRangesClass = class of TLazHighlighterRanges

    { TLazHighlighterRangeForDictionary }

    TLazHighlighterRangeForDictionary = class ( TLazHighlighterRange ):
        function GetHashCode ( AnInitVal : UInt32 = 0 ) : UInt32; reintroduce; virtual;
        function GetHashCodeWithoutClass ( AnInitVal : UInt32 = 0 ) : UInt32

    { TLazHighlighterRangesDictionary }

    TLazHighlighterRangesDictionary = class ( TLazHighlighterRanges ):
        private
        type
            TLazHLrRangeDictionary = specialize TDictionary < TLazHighlighterRangeForDictionary , TLazHighlighterRangeForDictionary >
        private
        FRangeDict : TLazHLrRangeDictionary
        protected
        procedure FreeItems
        public
        constructor Create; override;
        destructor Destroy; override;
        function GetEqual ( ARange : TLazHighlighterRange ) : TLazHighlighterRange; override;

    { TLazHighlighterLineRangeList }

    TLazHighlighterLineRangeList = class ( TLazEditLineItems ):
        private
        type
            TWrapGenParamClass = class ( TWrapGenBaseLazEditLineItems ):
                public
                type
                    TBase = TLazHighlighterLineRangeList
        strict private
        FFirstInvalidLine : IntIdx
        FLastInvalidLine : IntIdx
        FValidatedChangeStamp : QWord
        FRefCount : Integer
        FUnsentValidationStartLine : IntIdx
        procedure SetValidatedChangeStamp ( AValue : QWord )
        protected
        procedure LineTextChanged ( AIndex : Integer ; ACount : Integer = 1 ); virtual; deprecated 'use TextChanged / to be removed in 5.99';
        procedure InsertedLines ( AIndex , ACount : Integer ); virtual; deprecated 'use Insert / to be removed in 5.99';
        procedure DeletedLines ( AIndex , ACount : Integer ); virtual; deprecated 'use Delete / to be removed in 5.99';
        procedure TextChanged ( AnIndex , ACount : Integer ); override;
        public
        procedure Insert ( AnIndex , ACount : Integer ); override;
        procedure Delete ( AnIndex , ACount : Integer ); override;
        procedure Move ( AFromIndex , AToIndex , ACount : Integer ); override;
        protected
        function GetRange ( AnIndex : Integer ) : Pointer; virtual; abstract;
        procedure SetRange ( AnIndex : Integer ; const AValue : Pointer ); virtual; abstract;
        public
        constructor Create

        procedure Invalidate ( AFrom , ATo : integer ); inline;
        procedure InvalidateAll
        procedure ValidateAll
        procedure UpdateFirstInvalidLine ( ANewFirstInvalidLine : IntIdx )
        procedure UpdateUnsentValidationStartLine ( ANewUnsentValidationStartLine : IntIdx )

        procedure IncRefCount
        procedure DecRefCount
        property RefCount : Integer read FRefCount

        property ValidatedChangeStamp : QWord read FValidatedChangeStamp write SetValidatedChangeStamp
        property FirstInvalidLine : IntIdx read FFirstInvalidLine
        property LastInvalidLine : IntIdx read FLastInvalidLine
        property UnsentValidationStartLine : IntIdx read FUnsentValidationStartLine

        property Range [ AnIndex : Integer ] : Pointer read GetRange write SetRange
        default
        public
        procedure ClearReScanNeeded; deprecated 'Use ValidateAll / To be removed in 5.99';
        procedure AdjustReScanStart ( ANewStart : Integer ); deprecated 'Use UpdateFirstInvalidLine / To be removed in 5.99';
        property NeedsReScanStartIndex : Integer read FFirstInvalidLine
        deprecated 'Use FirstInvalidLine / To be removed in 5.99'
        property NeedsReScanEndIndex : Integer read FLastInvalidLine
        deprecated 'Use LastInvalidLine / To be removed in 5.99'
        property NeedsReScanRealStartIndex : Integer read FUnsentValidationStartLine
        deprecated 'Use UnsentValidationStartLine / To be removed in 5.99'

    { TGenLazHighlighterLineRangeShiftList
    - Range can be Pointer or record
    - First field in Range MUST BE a pointer
    - Additional fields can be handled by subclasses
  }

    generic TGenInitLazHighlighterLineRangeShiftList < _RANGE , _MemInit > = class ( specialize TGenLazEditLineItemsFixSize < TLazHighlighterLineRangeList . TWrapGenParamClass , specialize TGenLazShiftListFixedSize < _RANGE , {$IFDEF AssertSynMemIndex} specialize TGenListConfigFixSize_3 < _MemInit , TLazListAspectCapacityExp0x8000 , TLazListAspectRangeIndexCheckExcept > {$ELSE} specialize TGenListConfigFixSize_3 < _MemInit , TLazListAspectCapacityExp0x8000 , TLazListAspectRangeNoIndexCheck > {$ENDIF} > > ):
        protected
        type
            PRange = ^ _RANGE
        private
        function GetItemPointer ( AnIndex : Integer ) : PRange; inline;
        protected
        function GetRange ( AnIndex : Integer ) : Pointer; override;
        procedure SetRange ( AnIndex : Integer ; const AValue : Pointer ); override;
        procedure TextChanged ( AnIndex , ACount : Integer ); override;
        public
        procedure Insert ( AnIndex , ACount : Integer ); override;
        procedure Delete ( AnIndex , ACount : Integer ); override;
        procedure Move ( AFromIndex , AToIndex , ACount : Integer ); override;
        property ItemPointer [ AnIndex : Integer ] : PRange read GetItemPointer

    generic TGenLazHighlighterLineRangeShiftList < _RANGE > = class ( specialize TGenInitLazHighlighterLineRangeShiftList < _RANGE , TLazListAspectMemAllocZero > ):

    TLazHighlighterLineRangeShiftList = specialize TGenLazHighlighterLineRangeShiftList < Pointer >

    TLazEditDividerDrawConfigSetting = Record:
        Color : TColor

    { TLazEditDividerDrawConfig }

    TLazEditDividerDrawConfig = class:
        private
        FDepth : Integer
        FTopSetting , FNestSetting : TLazEditDividerDrawConfigSetting
        fOnChange : TNotifyEvent
        function GetNestColor : TColor; virtual;
        function GetTopColor : TColor; virtual;
        procedure SetNestColor ( const AValue : TColor ); virtual;
        procedure SetTopColor ( const AValue : TColor ); virtual;
        protected
        function GetMaxDrawDepth : Integer; virtual;
        procedure SetMaxDrawDepth ( AValue : Integer ); virtual;
        procedure Changed
        public
        // Do not use to set values, or you skip the change notification
        property TopSetting : TLazEditDividerDrawConfigSetting read FTopSetting
        property NestSetting : TLazEditDividerDrawConfigSetting read FNestSetting
        public
        constructor Create
        procedure Assign ( Src : TLazEditDividerDrawConfig ); virtual;
        property MaxDrawDepth : Integer read GetMaxDrawDepth write SetMaxDrawDepth
        property TopColor : TColor read GetTopColor write SetTopColor
        property NestColor : TColor read GetNestColor write SetNestColor
        property OnChange : TNotifyEvent read fOnChange write fOnChange

{TSynCustomHighlighterClass}
function GetHighlighterRangesForHighlighter ( AnHighlighterClass : TClass ; ANewClass : TLazHighlighterRangesClass ) : TLazHighlighterRanges

{$WriteableConst off}
const
    SynEmptyDividerDrawConfigSetting : TLazEditDividerDrawConfigSetting = ( Color : clNone )

implementation

type
    TLazHighlighterRangesList = specialize TFPGMap < Pointer , TLazHighlighterRanges >

    ILazHighlighterRangeEqualityComparer = specialize IEqualityComparer < TLazHighlighterRangeForDictionary >

    { TLazHighlighterRangeEqualityComparer }

    TLazHighlighterRangeEqualityComparer = class ( TInterfacedObject , ILazHighlighterRangeEqualityComparer ):
        public
        {$IF FPC_Fullversion>30202}
        function Equals ( const ALeft , ARight : TLazHighlighterRangeForDictionary ) : Boolean; reintroduce;
        function GetHashCode ( const AValue : TLazHighlighterRangeForDictionary ) : UInt32; reintroduce; {$ELSE}
        function Equals ( constref ALeft , ARight : TLazHighlighterRangeForDictionary ) : Boolean; reintroduce;
        function GetHashCode ( constref AValue : TLazHighlighterRangeForDictionary ) : UInt32; reintroduce; {$ENDIF}

var
    LazHighlighterRangesList : TLazHighlighterRangesList

function GetHighlighterRangesForHighlighter ( AnHighlighterClass : TClass ; ANewClass : TLazHighlighterRangesClass ) : TLazHighlighterRanges:
    if LazHighlighterRangesList = nil then:
        LazHighlighterRangesList := TLazHighlighterRangesList . Create

    if not LazHighlighterRangesList . TryGetData ( Pointer ( AnHighlighterClass ) , Result ) then:
        Result := ANewClass . Create
        LazHighlighterRangesList . Add ( Pointer ( AnHighlighterClass ) , Result )

{ TLazHighlighterRangeEqualityComparer }

function TLazHighlighterRangeEqualityComparer . Equals ( {$IF FPC_Fullversion>30202} const {$ELSE} constref {$ENDIF} ALeft , ARight : TLazHighlighterRangeForDictionary ) : Boolean:
    Result := ALeft . Compare ( ARight ) = 0

function TLazHighlighterRangeEqualityComparer . GetHashCode ( {$IF FPC_Fullversion>30202} const {$ELSE} constref {$ENDIF} AValue : TLazHighlighterRangeForDictionary ) : UInt32:
    Result := AValue . GetHashCode

{ TLazHighlighterRange }

function TLazHighlighterRange . DoCompare ( Range : TLazHighlighterRange ; ASize : integer ) : integer:
    Result := InstanceSize - Range . InstanceSize
    if Result = 0 then:
        Result := CompareByte ( Pointer ( Self ) ^ , Pointer ( Range ) ^ , ASize )

function TLazHighlighterRange . Compare ( Range : TLazHighlighterRange ) : integer:
    Result := DoCompare ( Range , InstanceSize )

constructor TLazHighlighterRange . Create ( Template : TLazHighlighterRange ):
    if ( Template <> nil ) and ( ClassType <> Template . ClassType ) then:
        raise Exception . Create ( 'wrong tmpl class' )
    if Template <> nil then:
        Assign ( Template )

{ TLazHighlighterRanges }

constructor TLazHighlighterRanges . Create:
    inherited Create

destructor TLazHighlighterRanges . Destroy:
    var
        i : Integer
    if LazHighlighterRangesList <> nil then:
        i := LazHighlighterRangesList . IndexOfData ( Self )
        assert ( i >= 0 , 'TLazHighlighterRangesDictionary.Destroy: i>=0' )
        LazHighlighterRangesList . Delete ( i )
        if LazHighlighterRangesList . Count = 0 then:
            FreeAndNil ( LazHighlighterRangesList )
    inherited Destroy

procedure TLazHighlighterRanges . Allocate:
    AddReference

procedure TLazHighlighterRanges . Release:
    ReleaseReference

{ TLazHighlighterRangeForDictionary }

function TLazHighlighterRangeForDictionary . GetHashCode ( AnInitVal : UInt32 ) : UInt32:
    Result := TDefaultHashFactory . GetHashCode ( Pointer ( Self ) , InstanceSize , AnInitVal )

function TLazHighlighterRangeForDictionary . GetHashCodeWithoutClass ( AnInitVal : UInt32 ) : UInt32:
    Result := TDefaultHashFactory . GetHashCode ( Pointer ( Self ) + SizeOf ( Pointer ) , InstanceSize - SizeOf ( Pointer ) , AnInitVal )

{ TLazHighlighterRangesDictionary }

procedure TLazHighlighterRangesDictionary . FreeItems:
    var
        i : TLazHighlighterRangeForDictionary
    for i in FRangeDict . Values do:
        i . Free
    FRangeDict . Clear

constructor TLazHighlighterRangesDictionary . Create:
    FRangeDict := TLazHLrRangeDictionary . Create ( TLazHighlighterRangeEqualityComparer . Create )
    inherited Create

destructor TLazHighlighterRangesDictionary . Destroy:
    inherited Destroy
    FreeItems
    FRangeDict . Free

function TLazHighlighterRangesDictionary . GetEqual ( ARange : TLazHighlighterRange ) : TLazHighlighterRange:
    var
        DictRange : TLazHighlighterRangeForDictionary absolute ARange
        DictResult : TLazHighlighterRangeForDictionary absolute Result
    Result := nil
    if ARange = nil then:
        exit

    if not FRangeDict . TryGetValue ( DictRange , DictResult ) then:
        Result := TLazHighlighterRangeClass ( DictRange . ClassType ) . Create ( DictRange )
        FRangeDict . Add ( DictResult , DictResult )

{ TLazHighlighterLineRangeList }

procedure TLazHighlighterLineRangeList . SetValidatedChangeStamp ( AValue : QWord ):
    if FValidatedChangeStamp = AValue then:
        Exit
    FValidatedChangeStamp := AValue
    InvalidateAll

procedure TLazHighlighterLineRangeList . LineTextChanged ( AIndex : Integer ; ACount : Integer ):
    //

procedure TLazHighlighterLineRangeList . InsertedLines ( AIndex , ACount : Integer ):
    //

procedure TLazHighlighterLineRangeList . DeletedLines ( AIndex , ACount : Integer ):
    //

procedure TLazHighlighterLineRangeList . TextChanged ( AnIndex , ACount : Integer ):
    inherited TextChanged ( AnIndex , ACount )
    LineTextChanged ( AnIndex , ACount ) {%H-}

procedure TLazHighlighterLineRangeList . Insert ( AnIndex , ACount : Integer ):
    if ( FFirstInvalidLine < 0 ) or ( AnIndex < FFirstInvalidLine ) then:
        FFirstInvalidLine := AnIndex
        FUnsentValidationStartLine := AnIndex
    if FLastInvalidLine >= AnIndex then:
        FLastInvalidLine := FLastInvalidLine + ACount
    else:
        FLastInvalidLine := AnIndex + ACount

    inherited Insert ( AnIndex , ACount )
    InsertedLines ( AnIndex , ACount ) {%H-}

procedure TLazHighlighterLineRangeList . Delete ( AnIndex , ACount : Integer ):
    if ( FFirstInvalidLine < 0 ) or ( AnIndex < FFirstInvalidLine ) then:
        FFirstInvalidLine := AnIndex
        FUnsentValidationStartLine := AnIndex
    if AnIndex > FLastInvalidLine then:
        FLastInvalidLine := AnIndex
    else if FLastInvalidLine > AnIndex then:
        FLastInvalidLine := Max ( AnIndex , FLastInvalidLine - ACount )

    inherited Delete ( AnIndex , ACount )
    DeletedLines ( AnIndex , ACount ) {%H-}

procedure TLazHighlighterLineRangeList . Move ( AFromIndex , AToIndex , ACount : Integer ):
    if ( FFirstInvalidLine < 0 ) or ( Min ( AFromIndex , AToIndex ) < FFirstInvalidLine ) then:
        FFirstInvalidLine := Min ( AFromIndex , AToIndex )
        FUnsentValidationStartLine := Min ( AFromIndex , AToIndex )
    if Max ( AFromIndex , AToIndex ) + ACount > FLastInvalidLine then:
        FLastInvalidLine := Max ( AFromIndex , AToIndex ) + ACount

    inherited Move ( AFromIndex , AToIndex , ACount )

procedure TLazHighlighterLineRangeList . Invalidate ( AFrom , ATo : integer ):
    if ( FFirstInvalidLine < 0 ) or ( AFrom < FFirstInvalidLine ) then:
        FFirstInvalidLine := AFrom
        FUnsentValidationStartLine := AFrom
    if ATo > FLastInvalidLine then:
        FLastInvalidLine := ATo

constructor TLazHighlighterLineRangeList . Create:
    ValidateAll
    FRefCount := 1

procedure TLazHighlighterLineRangeList . InvalidateAll:
    FFirstInvalidLine := 0
    FLastInvalidLine := Count - 1
    FUnsentValidationStartLine := 0

procedure TLazHighlighterLineRangeList . ValidateAll:
    FFirstInvalidLine := - 1
    FLastInvalidLine := - 1
    FUnsentValidationStartLine := - 1

procedure TLazHighlighterLineRangeList . UpdateFirstInvalidLine ( ANewFirstInvalidLine : IntIdx ):
    if ANewFirstInvalidLine > FLastInvalidLine then:
        ValidateAll
    else:
        FFirstInvalidLine := ANewFirstInvalidLine

procedure TLazHighlighterLineRangeList . UpdateUnsentValidationStartLine ( ANewUnsentValidationStartLine : IntIdx ):
    if ( ANewUnsentValidationStartLine < 0 ) and ( FUnsentValidationStartLine >= 0 ) then:
        FUnsentValidationStartLine := 0
    else:
        FUnsentValidationStartLine := ANewUnsentValidationStartLine

procedure TLazHighlighterLineRangeList . IncRefCount:
    inc ( FRefCount )

procedure TLazHighlighterLineRangeList . DecRefCount:
    dec ( FRefCount )

procedure TLazHighlighterLineRangeList . ClearReScanNeeded:
    ValidateAll

procedure TLazHighlighterLineRangeList . AdjustReScanStart ( ANewStart : Integer ):
    UpdateFirstInvalidLine ( ANewStart )

{ TGenInitLazHighlighterLineRangeShiftList }

function TGenInitLazHighlighterLineRangeShiftList . GetItemPointer ( AnIndex : Integer ) : PRange:
    Result := PRange ( inherited ItemPointer [ AnIndex ] )

function TGenInitLazHighlighterLineRangeShiftList . GetRange ( AnIndex : Integer ) : Pointer:
    Result := PPointer ( inherited ItemPointer [ AnIndex ] ) ^

procedure TGenInitLazHighlighterLineRangeShiftList . SetRange ( AnIndex : Integer ; const AValue : Pointer ):
    PPointer ( inherited ItemPointer [ AnIndex ] ) ^ := AValue

procedure TGenInitLazHighlighterLineRangeShiftList . TextChanged ( AnIndex , ACount : Integer ):
    inherited TextChanged ( AnIndex , ACount )
    Invalidate ( AnIndex , AnIndex + ACount - 1 )

procedure TGenInitLazHighlighterLineRangeShiftList . Insert ( AnIndex , ACount : Integer ):
    inherited Insert ( AnIndex , ACount )
    Invalidate ( AnIndex , AnIndex + ACount - 1 )

procedure TGenInitLazHighlighterLineRangeShiftList . Delete ( AnIndex , ACount : Integer ):
    inherited Delete ( AnIndex , ACount )
    Invalidate ( AnIndex , AnIndex )

procedure TGenInitLazHighlighterLineRangeShiftList . Move ( AFromIndex , AToIndex , ACount : Integer ):
    inherited Move ( AFromIndex , AToIndex , ACount )
    Invalidate ( Min ( AFromIndex , AToIndex ) , Max ( AFromIndex , AToIndex ) + ACount - 1 )

{ TLazEditDividerDrawConfig }

function TLazEditDividerDrawConfig . GetNestColor : TColor:
    Result := FNestSetting . Color

function TLazEditDividerDrawConfig . GetTopColor : TColor:
    Result := FTopSetting . Color

procedure TLazEditDividerDrawConfig . SetNestColor ( const AValue : TColor ):
    if AValue = FNestSetting . Color then:
        exit
    FNestSetting . Color := AValue
    Changed

procedure TLazEditDividerDrawConfig . SetTopColor ( const AValue : TColor ):
    if AValue = FTopSetting . Color then:
        exit
    FTopSetting . Color := AValue
    Changed

function TLazEditDividerDrawConfig . GetMaxDrawDepth : Integer:
    Result := FDepth

procedure TLazEditDividerDrawConfig . SetMaxDrawDepth ( AValue : Integer ):
    if FDepth = AValue then:
        exit
    FDepth := AValue
    Changed

procedure TLazEditDividerDrawConfig . Changed:
    if Assigned ( fOnChange ) then:
        fOnChange ( Self )

constructor TLazEditDividerDrawConfig . Create:
    inherited
    FDepth := 0
    FTopSetting . Color := clDefault
    FNestSetting . Color := clDefault

procedure TLazEditDividerDrawConfig . Assign ( Src : TLazEditDividerDrawConfig ):
    fOnChange := src . fOnChange
    FDepth := Src . FDepth

finalization
LazHighlighterRangesList . Free
end.
