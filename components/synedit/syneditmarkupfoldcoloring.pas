{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynEditMarkupFoldColoring.pas, released 2015-12-07.
Copyleft (c) 2015-2016 x2nie - Fathony Luth.

The Original SynEdit Project is based on mwCustomEdit.pas by Martin Waldenburg,
part of the mwEdit component suite.
Portions created by Martin Waldenburg are Copyright (C) 1998 Martin Waldenburg.
All Rights Reserved.

Contributors to the SynEdit and mwEdit projects are listed in the
Contributors.txt file.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.



Features:
  - paint keywords in multiple colors, depends on fold block level or by config
  - paint vertical line between paired open~close fold
  - vertical line and/or keyword can be disabled
  - independent, can be used for any SynHighlighter
  - many features are well tested for PasSynPas.pas
  - only active when SynEdit.Highlighter is TSynCustomFoldHighlighter

-------------------------------------------------------------------------------}
unit SynEditMarkupFoldColoring

{$mode objfpc}
{$H+}
{ $define SynEditMarkupFoldColoringDebug}
{ $define WithSynMarkupFoldColorDebugGutter}

interface

uses Classes , SysUtils , Graphics , Controls , SynEditMarkup , SynEditMiscClasses , SynEditHighlighterFoldBase , LazSynEditText , SynEditTextBase , SynEditTypes , {$IFDEF WithSynMarkupFoldColorDebugGutter} SynGutterBase , SynTextDrawer , {$ENDIF} SynEditMiscProcs , LazEditMiscProcs , LazEditTextAttributes , LazEditHighlighter , LazEditFoldHighlighter , LazEditHighlighterFoldNodeHighlighter , {$IFDEF SynEditMarkupFoldColoringDebug} SynHighlighterPas , strutils , {$endif} Dialogs

type

    {$IFDEF WithSynMarkupFoldColorDebugGutter}
    TSynEditMarkupFoldColors = class

    { TIDESynMarkupFoldColorDebugGutter }

    TIDESynMarkupFoldColorDebugGutter = class ( TSynGutterPartBase ):
        protected
        FOwner : TSynEditMarkupFoldColors
        function PreferedWidth : Integer; override;
        public
        procedure Paint ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ); override;
    {$ENDIF}

    PMarkupFoldColorInfo = ^ TMarkupFoldColorInfo
    TMarkupFoldColorInfo = record:
        PhysX , PhysX2 , PhysCol : Integer
        ColorIdx : Integer
        Border : Boolean
        Ignore : Boolean
        //no color no line
        SrcNode : TLazEditFoldNodeInfo
        Level , LevelAfter : integer
        //needed by non nest nodes

    TMarkupFoldColorInfos = array of TMarkupFoldColorInfo
    TSynFoldNodeInfos = array of TLazEditFoldNodeInfo
    //for quick compare detection

    TColumnCacheEntry = Integer
    PColumnCacheEntry = ^ TColumnCacheEntry

    { TMarkupFoldColorsLineColor }

    TMarkupFoldColorsLineColor = class:
        private
        FAlpha : Byte
        FColor : TColor
        FOnChange : TNotifyEvent
        FOnChanged : TNotifyEvent
        FPriority : Integer
        FStyle : TSynLineStyle
        procedure SetAlpha ( AValue : Byte )
        procedure SetColor ( AValue : TColor )
        procedure SetPriority ( AValue : Integer )
        procedure SetStyle ( AValue : TSynLineStyle )
        procedure Changed
        public
        constructor Create
        property Color : TColor read FColor write SetColor
        // clDefault will take Color[].Frame or Color[].Foreground
        property Style : TSynLineStyle read FStyle write SetStyle
        property Alpha : Byte read FAlpha write SetAlpha
        property Priority : Integer read FPriority write SetPriority
        property OnChange : TNotifyEvent read FOnChanged write FOnChanged

    { TSynEditMarkupFoldColorsColumnCache }

    TSynEditMarkupFoldColorsColumnCache = class ( TSynManagedStorageMem ):
        private
        function GetColumnData ( Index : Integer ) : TColumnCacheEntry
        function GetIsValidForLine ( Index : Integer ) : Boolean
        procedure SetColumnData ( Index : Integer ; AValue : TColumnCacheEntry )
        protected
        procedure LineTextChanged ( AIndex : Integer ; ACount : Integer = 1 ); override;
        //procedure DeletedLines(AIndex, ACount: Integer); override;
        procedure InsertedLines ( AIndex , ACount : Integer ); override;
        procedure Invalidate
        public
        constructor Create
        property ColumnData [ Index : Integer ] : TColumnCacheEntry read GetColumnData write SetColumnData
        default
        property IsValidForLine [ Index : Integer ] : Boolean read GetIsValidForLine

    { TSynEditMarkupFoldColors }

    TSynEditMarkupFoldColors = class ( TSynEditMarkup ):
        private
        {$IFDEF WithSynMarkupFoldColorDebugGutter}
        FDebugGutter : TIDESynMarkupFoldColorDebugGutter
        {$ENDIF}
        function GetFirstCharacterColumn ( pIndex : Integer ) : TColumnCacheEntry
        procedure TextBufferChanged ( pSender : TObject )
        private
        FColorCount : Integer
        fHighlighter : TSynCustomFoldHighlighter
        fMarkupColors : array of TLazEditHighlighterAttributesModifier
        fLineColors : array of TMarkupFoldColorsLineColor
        fNestList , fNestList2 : TLazEditNestedFoldsList

        // cache
        FColumnCache : TSynEditMarkupFoldColorsColumnCache
        fFoldColorInfosCount , fFoldColorInfosCapacity : Integer

        fDefaultGroup : integer
        fFoldColorInfos : TMarkupFoldColorInfos

        fPreparedRow : integer
        fLastOpenNode : TLazEditFoldNodeInfo
        fLastIndex , fLastOpenIndex : Integer
        fLastEnabled : Boolean

        procedure DoMarkupParentFoldAtRow ( pRow : Integer )
        procedure DoMarkupParentCloseFoldAtRow ( pRow : Integer )
        function GetColor ( pIndex : Integer ) : TLazEditHighlighterAttributesModifier
        function GetLineColor ( pIndex : Integer ) : TMarkupFoldColorsLineColor
        procedure SetColorCount ( AValue : Integer )
        procedure SetDefaultGroup ( pValue : integer )
        procedure SetFoldColorInfosCount ( pNewCount : Integer )
        procedure InitNestList
        property FirstCharacterColumn [ pIindex : Integer ] : TColumnCacheEntry read GetFirstCharacterColumn
        protected
        // Notifications about Changes to the text
        // 1 based
        procedure DoTextChanged ( {%H-} pStartLine , pEndLine , {%H-} pCountDiff : Integer ); override;
        procedure SetLines ( const pValue : TSynEditStringsLinked ); override;
        procedure HighlightChanged ( pSender : TSynEditStrings ; pIndex , pCount : Integer )
        procedure DoEnabledChanged ( pSender : TObject ); override;
        procedure ColorChanged ( pMarkup : TObject )
        public
        constructor Create ( pSynEdit : TSynEditBase )
        destructor Destroy; override;
        function RealEnabled : Boolean; override;
        procedure BeginMarkup; override;
        function GetMarkupAttributeAtRowCol ( const pRow : Integer ; const pStartCol : TLazSynDisplayTokenBound ; const {%H-} pRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier; override;
        procedure GetNextMarkupColAfterRowCol ( const pRow : Integer ; const pStartCol : TLazSynDisplayTokenBound ; const {%H-} pRtlInfo : TLazSynDisplayRtlInfo ; out pNextPhys , pNextLog : Integer ); override;
        procedure PrepareMarkupForRow ( pRow : Integer ); override;
        property DefaultGroup : integer read fDefaultGroup write SetDefaultGroup
        property ColorCount : Integer read FColorCount write SetColorCount
        property Color [ pIndex : Integer ] : TLazEditHighlighterAttributesModifier read GetColor
        property LineColor [ pIndex : Integer ] : TMarkupFoldColorsLineColor read GetLineColor

implementation

{ TMarkupFoldColorsLineColor }

procedure TMarkupFoldColorsLineColor . SetColor ( AValue : TColor ):
    if FColor = AValue then:
        Exit
    FColor := AValue
    Changed

procedure TMarkupFoldColorsLineColor . SetAlpha ( AValue : Byte ):
    if FAlpha = AValue then:
        Exit
    FAlpha := AValue
    Changed

procedure TMarkupFoldColorsLineColor . SetPriority ( AValue : Integer ):
    if FPriority = AValue then:
        Exit
    FPriority := AValue
    Changed

procedure TMarkupFoldColorsLineColor . SetStyle ( AValue : TSynLineStyle ):
    if FStyle = AValue then:
        Exit
    FStyle := AValue
    Changed

procedure TMarkupFoldColorsLineColor . Changed:
    if FOnChange <> nil then:
        FOnChange ( Self )

constructor TMarkupFoldColorsLineColor . Create:
    FStyle := slsSolid
    FColor := clDefault
    FPriority := 0
    inherited

{ TSynEditMarkupFoldColorsColumnCache }

function TSynEditMarkupFoldColorsColumnCache . GetColumnData ( Index : Integer ) : TColumnCacheEntry:
    Result := PColumnCacheEntry ( ItemPointer [ Index ] ) ^

function TSynEditMarkupFoldColorsColumnCache . GetIsValidForLine ( Index : Integer ) : Boolean:
    Result := PColumnCacheEntry ( ItemPointer [ Index ] ) ^ > 0

procedure TSynEditMarkupFoldColorsColumnCache . SetColumnData ( Index : Integer ; AValue : TColumnCacheEntry ):
    PColumnCacheEntry ( ItemPointer [ Index ] ) ^ := AValue

procedure TSynEditMarkupFoldColorsColumnCache . LineTextChanged ( AIndex : Integer ; ACount : Integer ):
    var
        i : Integer
    for i := AIndex to AIndex + ACount - 1 do:
        ColumnData [ i ] := 0

procedure TSynEditMarkupFoldColorsColumnCache . InsertedLines ( AIndex , ACount : Integer ):
    var
        i : Integer
    for i := AIndex to AIndex + ACount - 1 do:
        ColumnData [ i ] := 0

procedure TSynEditMarkupFoldColorsColumnCache . Invalidate:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        ColumnData [ i ] := 0

constructor TSynEditMarkupFoldColorsColumnCache . Create:
    inherited
    ItemSize := SizeOf ( TColumnCacheEntry )

{$IFDEF WithSynMarkupFoldColorDebugGutter}
{ TIDESynMarkupFoldColorDebugGutter }

function TIDESynMarkupFoldColorDebugGutter . PreferedWidth : Integer:
    Result := 600

procedure TIDESynMarkupFoldColorDebugGutter . Paint ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ):
    var
        TextDrawer : TLazEditTextGridPainter
        dc : HDC
        rcLine : TRect
        LineHeight , c , i , j : Integer
        iLine : LongInt
        s , fc : string
    TextDrawer := Gutter . TextDrawer
    dc := Canvas . Handle
    TextDrawer . BeginDrawing ( dc )
    try:
        TextDrawer . SetBackColor ( Gutter . Color )
        TextDrawer . SetForeColor ( SynEdit . Font . Color )
        TextDrawer . SetFrameColor ( clNone )
        with AClip do:
            TextDrawer . ExtTextOut ( Left , Top , ETO_OPAQUE , AClip , nil , 0 )

        rcLine := AClip
        rcLine . Bottom := AClip . Top
        LineHeight := SynEdit . LineHeight
        c := SynEdit . Lines . Count
        for i := FirstLine to LastLine do:
            iLine := ToPos ( FoldView . DisplayView . ViewToTextIndex ( i ) )
            if ( iLine <= 0 ) or ( iLine > c ) then:
                break
            // next line rect
            rcLine . Top := rcLine . Bottom
            rcLine . Bottom := rcLine . Bottom + LineHeight

            FOwner . PrepareMarkupForRow ( iLine )
            s := ''
            for j := 0 to FOwner . fFoldColorInfosCount - 1 do:
                with FOwner . fFoldColorInfos [ j ] do:
                    s := s + '(' + IntToStr ( PhysX ) + ',' + IntToStr ( PhysX2 ) + ',' + IntToStr ( PhysCol ) + '/' + IntToStr ( ColorIdx ) + '/' + BoolToStr ( Border , True ) [ 1 ] + BoolToStr ( Ignore , True ) [ 1 ] + '/' + IntToStr ( Level ) + ',' + IntToStr ( LevelAfter ) + ') '
                while length ( s ) < 21 * ( j + 1 ) do:
                    s := s + ' '
            s := IntToStr ( FOwner . fFoldColorInfosCount ) + s
            if iLine < FOwner . FColumnCache . Count then:
                s := s + ', ' + IntToStr ( FOwner . FColumnCache [ ToIdx ( iLine ) ] )

            TextDrawer . ExtTextOut ( rcLine . Left , rcLine . Top , ETO_OPAQUE or ETO_CLIPPED , rcLine , PChar ( Pointer ( S ) ) , Length ( S ) )

    finally:
        TextDrawer . EndDrawing
{$ENDIF}

{$IFDEF SynEditMarkupFoldColoringDebug}
function FoldTypeToStr ( p_FoldType : Pointer ) : String:
    WriteStr ( Result , TPascalCodeFoldBlockType ( PtrUInt ( p_FoldType ) ) )
    while length ( Result ) < 17 do:
        Result := Result + ' '
{$ENDIF}

{ TSynEditMarkupFoldColors }

constructor TSynEditMarkupFoldColors . Create ( pSynEdit : TSynEditBase ):
    inherited Create ( pSynEdit )

    {$IFDEF WithSynMarkupFoldColorDebugGutter}
    FDebugGutter := TIDESynMarkupFoldColorDebugGutter . Create ( pSynEdit . RightGutter . Parts ) ; FDebugGutter . FOwner := Self
    {$ENDIF}

    FColumnCache := TSynEditMarkupFoldColorsColumnCache . Create

    fHighlighter := TSynCustomFoldHighlighter ( SynEdit . Highlighter )
    if Assigned ( fHighlighter ) and not ( fHighlighter is TSynCustomFoldHighlighter ) then:
        fHighlighter := nil

    fDefaultGroup := 0
    fFoldColorInfosCount := 0
    SetLength ( fFoldColorInfos , 50 )
    fFoldColorInfosCapacity := 50

    fNestList := TLazEditNestedFoldsList . Create ( Lines , fHighlighter )
    fNestList . ResetFilter
    fNestList . FoldGroup := fDefaultGroup
    fNestList . FoldFlags := [ sfbIncludeDisabled ]
    fNestList . IncludeOpeningOnLine := True

    // for scanning the "if" of a "then" to find the indent
    fNestList2 := TLazEditNestedFoldsList . Create ( Lines , fHighlighter )
    fNestList2 . ResetFilter
    fNestList2 . FoldGroup := fDefaultGroup
    fNestList2 . FoldFlags := [ sfbIncludeDisabled ]
    fNestList2 . IncludeOpeningOnLine := False

    MarkupInfo . Foreground := clGreen
    MarkupInfo . Background := clNone
    MarkupInfo . Style := [ ]
    MarkupInfo . StyleMask := [ ]
    MarkupInfo . FrameEdges := sfeLeft

    SetColorCount ( 6 )
    fMarkupColors [ 0 ] . Foreground := clRed
    fMarkupColors [ 1 ] . Foreground := $000098F7
    //orange
    fMarkupColors [ 2 ] . Foreground := $0022CC40
    //green
    fMarkupColors [ 3 ] . Foreground := $00CCCC00
    //cyan
    fMarkupColors [ 4 ] . Foreground := $00FF682A
    //blue
    fMarkupColors [ 5 ] . Foreground := $00CF00C4
    //purple

destructor TSynEditMarkupFoldColors . Destroy:
    if Lines <> nil then:
        Lines . Ranges [ Self ] := nil
    FColumnCache . Free

    ColorCount := 0
    if Assigned ( Lines ) then:
        Lines . RemoveChangeHandler ( senrHighlightChanged , @ HighlightChanged )
        Lines . RemoveNotifyHandler ( senrTextBufferChanged , @ TextBufferChanged )
    FreeAndNil ( fNestList )
    FreeAndNil ( fNestList2 )
    inherited Destroy

function TSynEditMarkupFoldColors . RealEnabled : Boolean:
    Result := ( not IsTempDisabled ) and Enabled and ( FColorCount > 0 )

procedure TSynEditMarkupFoldColors . BeginMarkup:
    {$IFDEF SynEditMarkupFoldColoringDebug}
    //DebugLn('BeginMarkup');
    {$ENDIF}
    inherited BeginMarkup
    if not Assigned ( fHighlighter ) then:
        exit
    fNestList . Clear
    // for next markup start
    fNestList2 . Clear

function TSynEditMarkupFoldColors . GetMarkupAttributeAtRowCol ( const pRow : Integer ; const pStartCol : TLazSynDisplayTokenBound ; const pRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier:
    var
        i , x2both : integer
    Result := nil
    if not Assigned ( fHighlighter ) then:
        exit
    if ( fPreparedRow = pRow ) then:
        {$IFDEF SynEditMarkupFoldColoringDebug}
        //DebugLn('   GetMarkupAttributeAtRowCol %d/%d', [aRow, aStartCol.Logical]);
        {$ENDIF}

        x2both := 0
        for i := 0 to fFoldColorInfosCount - 1 do:
            with fFoldColorInfos [ i ] do:
                if not Ignore and ( PhysX < PhysX2 ) and ( ColorIdx >= 0 ) and ( pStartCol . Physical >= PhysX ) and ( pStartCol . Physical < PhysX2 ) then:
                    {$IFDEF SynEditMarkupFoldColoringDebug}
                    //DebugLn('      X=%d X2=%d Y=%d, C=%d B=%s I=%s', [X, X2, Y, ColorIdx, IfThen(Border, 'X', '-'), IfThen(Ignore, 'X', '-')]);
                    {$ENDIF}

                    Result := MarkupInfo
                    x2both := max ( x2both , PhysX2 )
                    if Border then:
                        MarkupInfo . Clear
                        MarkupInfo . SetFrameBoundsPhys ( PhysX , x2both )
                        MarkupInfo . FrameAlpha := fLineColors [ ColorIdx ] . Alpha
                        MarkupInfo . FramePriority := fLineColors [ ColorIdx ] . Priority
                        MarkupInfo . FrameColor := fLineColors [ ColorIdx ] . Color
                        if MarkupInfo . FrameColor = clDefault then:
                            if ( fMarkupColors [ ColorIdx ] . FrameColor <> clNone ) and ( fMarkupColors [ ColorIdx ] . FrameColor <> clDefault ) then:
                                MarkupInfo . FrameColor := fMarkupColors [ ColorIdx ] . FrameColor
                            else:
                                MarkupInfo . FrameColor := fMarkupColors [ ColorIdx ] . Foreground
                        MarkupInfo . FrameStyle := fLineColors [ ColorIdx ] . Style
                        MarkupInfo . FrameEdges := sfeLeft
                    else:
                        MarkupInfo . Assign ( fMarkupColors [ ColorIdx ] )
                        MarkupInfo . SetFrameBoundsPhys ( PhysX , PhysX2 )

procedure TSynEditMarkupFoldColors . GetNextMarkupColAfterRowCol ( const pRow : Integer ; const pStartCol : TLazSynDisplayTokenBound ; const pRtlInfo : TLazSynDisplayRtlInfo ; out pNextPhys , pNextLog : Integer ):
    var
        i : integer
    {$IFDEF SynEditMarkupFoldColoringDebug}
    //DebugLn('GetNextMarkupColAfterRowCol %d/%d', [aRow, aStartCol.Logical]);
    {$ENDIF}
    if not Assigned ( fHighlighter ) or ( fPreparedRow <> pRow ) then:
        exit

    pNextLog := - 1
    pNextPhys := - 1
    for i := 0 to fFoldColorInfosCount - 1 do:
        with fFoldColorInfos [ i ] do:
            if not Ignore and ( ColorIdx >= 0 ) and ( ( ( not Border ) and fMarkupColors [ ColorIdx ] . IsEnabled ) or ( Border and ( fLineColors [ ColorIdx ] . Color <> clNone ) ) ) and ( PhysX < PhysX2 ) and ( pStartCol . Physical < PhysX ) and ( pStartCol . Physical <= PhysX2 ) then:
                pNextPhys := fFoldColorInfos [ i ] . PhysX
                break

function TSynEditMarkupFoldColors . GetFirstCharacterColumn ( pIndex : Integer ) : TColumnCacheEntry:
    var
        l : String
        p : Integer
    l := SynEdit . Lines [ pIndex ]
    p := CountLeadWhiteSpace ( PChar ( l ) ) + 1
    if p > length ( l ) then:
        exit ( high ( Result ) )
    Result := SynEdit . LogicalToPhysicalPos ( Point ( p , toPos ( pIndex ) ) ) . x

procedure TSynEditMarkupFoldColors . TextBufferChanged ( pSender : TObject ):
    if pSender <> nil then:
        TSynEditStrings ( pSender ) . Ranges [ Self ] := nil

    if not Enabled then:
        exit
    InitNestList

    FColumnCache . Capacity := SynEdit . Lines . Capacity
    FColumnCache . Count := SynEdit . Lines . Count
    Lines . Ranges [ Self ] := FColumnCache

    FColumnCache . Invalidate

procedure TSynEditMarkupFoldColors . DoMarkupParentFoldAtRow ( pRow : Integer ):
    var
        lNodeCol : TColumnCacheEntry
        i , lLvl , lLineIdx , lCurIndex : Integer
        lCurNode : TLazEditFoldNodeInfo

    procedure AddVerticalLine:
        with fFoldColorInfos [ lCurIndex ] do:
            SrcNode := lCurNode
            //needed by close node
            PhysCol := lNodeCol
            PhysX := lNodeCol
            PhysX2 := PhysX + 1
            Border := PhysX < GetFirstCharacterColumn ( lLineIdx )
            // use real one here not cache
            Ignore := not Border
            Level := lLvl
            ColorIdx := Max ( 0 , lLvl ) mod FColorCount
            {$IFDEF SynEditMarkupFoldColoringDebug}
            //DebugLn('  %.5d %.2d %.2d-%.2d: %d - %s %.5d:%s', [Row, PhysCol, PhysX, PhysX2, Level, IfThen(sfaClose in SrcNode.FoldAction, 'C ', IfThen(sfaOpen in SrcNode.FoldAction, 'O ', '??')),ToPos(SrcNode.LineIndex),FoldTypeToStr(SrcNode.FoldType)]);
            {$ENDIF}

    procedure InitColumnForKeepLvl ( LineIdx , FoldGroup : Integer ):
        var
            LevelOpenNode : TLazEditFoldNodeInfo
            i , ONodeFirstCol : integer
        ONodeFirstCol := FirstCharacterColumn [ LineIdx ]
        FColumnCache [ LineIdx ] := ONodeFirstCol

        fNestList2 . Line := LineIdx
        fNestList2 . FoldGroup := FoldGroup
        if fNestList2 . Count = 0 then:
            exit
        LevelOpenNode := fNestList2 . HLNode [ fNestList2 . Count - 1 ]
        if sfaInvalid in LevelOpenNode . FoldAction then:
            exit
        // try node before ??

        if not FColumnCache . IsValidForLine [ LevelOpenNode . LineIndex ] then:
            if ( LevelOpenNode . NestLvlStart < fHighlighter . FoldBlockEndLevel ( LevelOpenNode . LineIndex - 1 , lCurNode . FoldGroup , [ sfbIncludeDisabled ] ) ) and ( sfaCloseAndOpen in LevelOpenNode . FoldAction ) then:
                InitColumnForKeepLvl ( LevelOpenNode . LineIndex , FoldGroup )
            else:
                FColumnCache [ LevelOpenNode . LineIndex ] := FirstCharacterColumn [ LevelOpenNode . LineIndex ]
            if not FColumnCache . IsValidForLine [ LevelOpenNode . LineIndex ] then:
                exit
        i := FColumnCache [ LevelOpenNode . LineIndex ]
        FColumnCache [ LineIdx ] := min ( i , ONodeFirstCol )

    var
        lKeepLevel : Boolean
        LastNode : TLazEditFoldNodeInfo
        cnf : TSynCustomFoldConfig
        cnfCnt , fType : Integer
    lLineIdx := ToIdx ( pRow )
    fNestList . Line := lLineIdx
    fHighlighter . CurrentLines := Lines
    LastNode . LineIndex := - 1

    // get first character for current line
    if not FColumnCache . IsValidForLine [ lLineIdx ] then:
        FColumnCache [ lLineIdx ] := FirstCharacterColumn [ lLineIdx ]

    lLvl := 0
    cnfCnt := TSynCustomFoldHighlighter ( Highlighter ) . FoldConfigCount
    i := 0
    // starting at the node with the lowest line number
    while i < fNestList . Count do:
        fType := PtrInt ( fNestList . NodeFoldType [ i ] )
        if fType >= cnfCnt then:
            inc ( i )
            continue
        cnf := TSynCustomFoldHighlighter ( Highlighter ) . FoldConfig [ fType ]
        if ( not cnf . Enabled ) or not ( fmOutline in cnf . Modes ) then:
            inc ( i )
            continue
        lCurNode := fNestList . HLNode [ i ]
        lKeepLevel := False
        // sanity check
        Assert ( sfaOpen in lCurNode . FoldAction , 'no sfaOpen in lCurNode.FoldAction' )
        {$IFDEF SynEditMarkupFoldColoringDebug}
        //DebugLn('  O: %s %s %s', [IfThen(sfaOutline in lCurNode.FoldAction, 'X', '-'), IfThen(sfaClose in lCurNode.FoldAction, 'C ', IfThen(sfaOpen in lCurNode.FoldAction, 'O ', '??')),FoldTypeToStr(lCurNode.FoldType)]);
        {$ENDIF}
        if ( sfaOutline in lCurNode . FoldAction ) and not ( sfaInvalid in lCurNode . FoldAction ) and ( lCurNode . LineIndex <> lLineIdx ) then:

            if ( sfaOutlineForceIndent in lCurNode . FoldAction ) then:
                inc ( lLvl )
            else if ( sfaOutlineMergeParent in lCurNode . FoldAction ) then:
                dec ( lLvl )

            // new FoldColorInfo
            SetFoldColorInfosCount ( fFoldColorInfosCount + 1 )
            lCurIndex := fFoldColorInfosCount - 1

            {$IFDEF SynEditMarkupFoldColoringDebug}
            //if (fLastOpenNode.LineIndex >= 0) then
            //  DebugLn('   %s %s - %s %s', [FoldTypeToStr(fLastOpenNode.FoldType), IfThen(sfaOutlineKeepLevel in fLastOpenNode.FoldAction, '(Keep)', ''), FoldTypeToStr(lCurNode.FoldType), IfThen(sfaOutlineKeepLevel in lCurNode.FoldAction, '(Keep)', '')]);
            {$ENDIF}

            // find lastnode // first opening node on this line, that is = hl.line[-1].endnestlevel (-1)
            // // TODO: check that this is the FIRST sfaCloseAndOpen on this line
            if ( lCurNode . NestLvlStart < fHighlighter . FoldBlockEndLevel ( lCurNode . LineIndex - 1 , lCurNode . FoldGroup , [ sfbIncludeDisabled ] ) ) and ( sfaCloseAndOpen in lCurNode . FoldAction ) then:
                InitColumnForKeepLvl ( lCurNode . LineIndex , lCurNode . FoldGroup )

            if not FColumnCache . IsValidForLine [ lCurNode . LineIndex ] then:
                FColumnCache [ lCurNode . LineIndex ] := FirstCharacterColumn [ lCurNode . LineIndex ]
            lNodeCol := FColumnCache [ lCurNode . LineIndex ]

            { do not keep level if two consecutive sfaOutlineKeepLevel nodes are
        on different lines and start on different columns                  }
            if ( LastNode . LineIndex >= 0 ) and ( sfaOutlineKeepLevel in LastNode . FoldAction ) then:
                {$IFDEF SynEditMarkupFoldColoringDebug}
                //DebugLn('   %.5d/%.5d %.2d/%.2d', [LastNode.LineIndex+1,lCurNode.LineIndex+1, FFoldColorInfos[fLastIndex].PhysCol, lNodeCol]);
                //DbgOut('    keep');
                {$ENDIF}
                lKeepLevel := True
                if ( sfaOutlineKeepLevel in lCurNode . FoldAction ) and not ( LastNode . LineIndex = lCurNode . LineIndex ) and not ( fFoldColorInfos [ fLastIndex ] . PhysCol = lNodeCol ) then:
                    {$IFDEF SynEditMarkupFoldColoringDebug}
                    //DbgOut(' not');
                    {$ENDIF}
                    inc ( lLvl )
                    lKeepLevel := False
                {$IFDEF SynEditMarkupFoldColoringDebug}
                //DebugLn('');
                {$ENDIF}
            else:
                lKeepLevel := False

            AddVerticalLine
            // if sfaOutlineMergeParent, then don't add an extra (further indented) line
            if ( lCurIndex > 0 ) and ( sfaOutlineMergeParent in lCurNode . FoldAction ) and ( lNodeCol > fFoldColorInfos [ lCurIndex - 1 ] . PhysCol ) then:
                fFoldColorInfos [ lCurIndex ] . Border := False
                fFoldColorInfos [ lCurIndex ] . Ignore := True

            if lKeepLevel then:
                // keep level for none sfaOutlineKeepLevel after sfaOutlineKeepLevel
                lLvl := fFoldColorInfos [ fLastIndex ] . Level
                if fFoldColorInfos [ fLastIndex ] . PhysX < fFoldColorInfos [ lCurIndex ] . PhysX then:
                    fFoldColorInfos [ lCurIndex ] . PhysX := fFoldColorInfos [ fLastIndex ] . PhysX
                fFoldColorInfos [ lCurIndex ] . Level := lLvl
                fFoldColorInfos [ lCurIndex ] . ColorIdx := Max ( 0 , lLvl ) mod FColorCount
                // overwrite first character column with new value
                if fFoldColorInfos [ fLastIndex ] . PhysX < FColumnCache [ fFoldColorInfos [ lCurIndex ] . SrcNode . LineIndex ] then:
                    FColumnCache [ fFoldColorInfos [ lCurIndex ] . SrcNode . LineIndex ] := fFoldColorInfos [ fLastIndex ] . PhysX
                    {$IFDEF SynEditMarkupFoldColoringDebug}
                    //with FFoldColorInfos[lCurIndex] do
                    //  DebugLn('  > > > %.2d %.2d-%.2d: %d - %s %.5d:%s', [PhysCol, PhysX, PhysX2, Level, IfThen(sfaClose in SrcNode.FoldAction, 'C ', IfThen(sfaOpen in SrcNode.FoldAction, 'O ', '??')),ToPos(SrcNode.LineIndex),FoldTypeToStr(SrcNode.FoldType)]);
                    {$ENDIF}

            if not ( sfaOutlineKeepLevel in lCurNode . FoldAction ) then:
                inc ( lLvl )

            LastNode := lCurNode
            fLastIndex := lCurIndex
            fLastOpenNode := lCurNode
            fLastOpenIndex := lCurIndex

            with fFoldColorInfos [ fFoldColorInfosCount - 1 ] do:
                LevelAfter := lLvl
                // used in DoMarkupParentCloseFoldAtRow
        inc ( i )

procedure TSynEditMarkupFoldColors . DoMarkupParentCloseFoldAtRow ( pRow : Integer ):
    var
        lMaxLevel , lvl , lCurIndex : Integer
        lCurNode : TLazEditFoldNodeInfo
        lKeepLevel : Boolean
        lNodeCol : TColumnCacheEntry

    function AddHighlight : Boolean:
        var
            lPhysX , lPhysX2 , j : Integer
        Result := False
        // ignore implicit close nodes at end of line, especially if line is empty
        // or at least has less characters as vertical line is on
        if not ( sfaCloseForNextLine in lCurNode . FoldAction ) then:
            Result := True
            lPhysX := SynEdit . LogicalToPhysicalPos ( Point ( ToPos ( lCurNode . LogXStart ) , ToPos ( lCurNode . LineIndex ) ) ) . x
            lPhysX2 := SynEdit . LogicalToPhysicalPos ( Point ( ToPos ( lCurNode . LogXEnd ) , ToPos ( lCurNode . LineIndex ) ) ) . x
            if lCurNode . LogXStart < lCurNode . LogXEnd then:
                {$IFDEF SynEditMarkupFoldColoringDebug}
                //DebugLn('    %d < %d', [lCurNode.LogXStart, lCurNode.LogXEnd]);
                {$ENDIF}
                for j := 0 to fFoldColorInfosCount - 1 do:
                    if ( fFoldColorInfos [ j ] . PhysX = lPhysX ) and ( fFoldColorInfos [ j ] . Border ) and ( fFoldColorInfos [ j ] . SrcNode . FoldType = lCurNode . FoldType ) and ( fFoldColorInfos [ j ] . SrcNode . FoldLvlEnd = lCurNode . FoldLvlStart ) then:
                        {$IFDEF SynEditMarkupFoldColoringDebug}
                        //DebugLn('      X2: %d->%d', [FFoldColorInfos[j].X2, lCurNode.LogXEnd + 1]);
                        {$ENDIF}
                        fFoldColorInfos [ j ] . PhysX2 := lPhysX2
                        fFoldColorInfos [ j ] . Border := False

            SetFoldColorInfosCount ( fFoldColorInfosCount + 1 )
            lCurIndex := fFoldColorInfosCount - 1
            with fFoldColorInfos [ lCurIndex ] do:
                Ignore := False
                Border := False
                SrcNode := lCurNode
                //needed by close node
                PhysX := lPhysX
                //if not FColumnCache.IsValidForLine[lCurNode.LineIndex] then
                //  FColumnCache[lCurNode.LineIndex] := FirstCharacterColumn[lCurNode.LineIndex];
                PhysCol := lNodeCol
                //FColumnCache[lCurNode.LineIndex];
                PhysX2 := lPhysX2
                Level := lvl
                lMaxLevel := Max ( lMaxLevel , lvl )
                ColorIdx := Max ( 0 , lvl ) mod FColorCount

                {$IFDEF SynEditMarkupFoldColoringDebug}
                //DebugLn('  %.5d %.2d %.2d-%.2d: %d - %s %.5d:%s - %s', [Row, PhysCol, PhysX, PhysX2, Level, IfThen(sfaClose in SrcNode.FoldAction, 'C ', IfThen(sfaOpen in SrcNode.FoldAction, 'O ', '??')),ToPos(SrcNode.LineIndex),FoldTypeToStr(SrcNode.FoldType), IfThen(lKeepLevel, 'Keep', '')]);
                {$ENDIF}

    var
        lLineIdx , i , j , lvlA , k : integer
        lNodeList : TLazEditFoldNodeInfoList

    lLineIdx := ToIdx ( pRow )

    // as all nodes will be on pRow we can set lNodeCol here already
    if not FColumnCache . IsValidForLine [ lLineIdx ] then:
        FColumnCache [ lLineIdx ] := FirstCharacterColumn [ lLineIdx ]
    lNodeCol := FColumnCache [ lLineIdx ]

    fHighlighter . CurrentLines := Lines

    lNodeList := fHighlighter . FoldNodeInfo [ lLineIdx ]
    lNodeList . ClearFilter
    // only needed once, in case the line was already used
    lNodeList . AddReference
    try:
        lNodeList . ActionFilter := [ sfaOutline ]
        lvl := 0
        J := fFoldColorInfosCount - 1
        if J >= 0 then:
            lvl := max ( 0 , fFoldColorInfos [ J ] . LevelAfter )
        lMaxLevel := lvl
        i := 0
        repeat:
            lCurNode := lNodeList [ i ]
            lCurIndex := fFoldColorInfosCount - 1
            // sanity check
            Assert ( lCurNode . LineIndex = lLineIdx , 'Node not on aRow' )

            {$IFDEF SynEditMarkupFoldColoringDebug}
            //if not (sfaInvalid in lCurNode.FoldAction) then
            //  DebugLn('  C: %s %s %s', [IfThen(sfaOutline in lCurNode.FoldAction, 'X', '-'), IfThen(sfaClose in lCurNode.FoldAction, 'C ', IfThen(sfaOpen in lCurNode.FoldAction, 'O ', '??')),FoldTypeToStr(lCurNode.FoldType)]);
            {$ENDIF}

            if not ( sfaInvalid in lCurNode . FoldAction ) and ( sfaOutline in lCurNode . FoldAction ) then:
                if sfaOpen in lCurNode . FoldAction then:

                    if ( sfaOutlineForceIndent in lCurNode . FoldAction ) then:
                        inc ( lvl )
                    else if ( sfaOutlineMergeParent in lCurNode . FoldAction ) then:
                        dec ( lvl )

                        {$IFDEF SynEditMarkupFoldColoringDebug}
                        //if (fLastOpenNode.LineIndex >= 0) then
                        //  DebugLn('   %s %s - %s %s', [FoldTypeToStr(fLastOpenNode.FoldType), IfThen(sfaOutlineKeepLevel in fLastOpenNode.FoldAction, '(Keep)', ''), FoldTypeToStr(lCurNode.FoldType), IfThen(sfaOutlineKeepLevel in lCurNode.FoldAction, '(Keep)', '')]);
                        {$ENDIF}

                    { do not keep level if two consecutive sfaOutlineKeepLevel nodes are
            on different lines and start on different columns                  }
                    if ( fLastOpenNode . LineIndex >= 0 ) and ( sfaOutlineKeepLevel in fLastOpenNode . FoldAction ) then:
                        {$IFDEF SynEditMarkupFoldColoringDebug}
                        //DebugLn('    keep');
                        {$ENDIF}
                        lKeepLevel := True
                        if ( sfaOutlineKeepLevel in lCurNode . FoldAction ) and not ( fLastOpenNode . LineIndex = lLineIdx ) and not ( fFoldColorInfos [ fLastIndex ] . PhysCol = lNodeCol ) then:
                            inc ( lvl )
                            lKeepLevel := False

                    else:
                        lKeepLevel := False

                    if AddHighlight then:
                        if lKeepLevel then:
                            // overwrite first character column with new value
                            if fFoldColorInfos [ fLastOpenIndex ] . PhysX < FColumnCache [ fFoldColorInfos [ lCurIndex ] . SrcNode . LineIndex ] then:
                                FColumnCache [ fFoldColorInfos [ lCurIndex ] . SrcNode . LineIndex ] := fFoldColorInfos [ fLastOpenIndex ] . PhysX
                                Assert ( fFoldColorInfos [ lCurIndex ] . SrcNode . LineIndex = lLineIdx , 'fFoldColorInfos[lCurIndex].SrcNode.LineIndex <> lLineIdx' )
                                lNodeCol := FColumnCache [ lLineIdx ]
                            {$IFDEF SynEditMarkupFoldColoringDebug}
                            //with FFoldColorInfos[lCurIndex] do
                            //  DebugLn('  > > > %.2d %.2d-%.2d: %d - %s %.5d:%s', [PhysCol, PhysX, PhysX2, Level, IfThen(sfaClose in SrcNode.FoldAction, 'C ', IfThen(sfaOpen in SrcNode.FoldAction, 'O ', '??')),ToPos(SrcNode.LineIndex),FoldTypeToStr(SrcNode.FoldType)]);
                            {$ENDIF}

                        if not ( sfaOutlineKeepLevel in lCurNode . FoldAction ) then:
                            inc ( lvl )

                        lvlA := lvl
                        fLastIndex := lCurIndex
                        fLastOpenNode := lCurNode
                        fLastOpenIndex := lCurIndex

                        with fFoldColorInfos [ fFoldColorInfosCount - 1 ] do:
                            LevelAfter := lvlA
                else if sfaClose in lCurNode . FoldAction then:
                    lKeepLevel := False
                    for j := fFoldColorInfosCount - 1 downto 0 do:
                        with fFoldColorInfos [ j ] . SrcNode do:
                            if ( FoldType = lCurNode . FoldType ) and ( FoldGroup = lCurNode . FoldGroup ) and ( sfaOpen in FoldAction ) and ( NestLvlEnd = lCurNode . NestLvlStart ) then:
                                lvl := fFoldColorInfos [ j ] . Level
                                lvlA := fFoldColorInfos [ j ] . LevelAfter
                                if AddHighlight then:
                                    fLastIndex := lCurIndex

                                    with fFoldColorInfos [ fFoldColorInfosCount - 1 ] do:
                                        LevelAfter := lvlA
                                    // if found opening position is behind closing position:
                                    // delete this as it does not have to be drawn
                                    if fFoldColorInfos [ j ] . PhysX > fFoldColorInfos [ fFoldColorInfosCount - 1 ] . PhysX then:
                                        for k := j to fFoldColorInfosCount - 1 - 1 do:
                                            fFoldColorInfos [ k ] := fFoldColorInfos [ k + 1 ]
                                        dec ( fFoldColorInfosCount )
                                break
            inc ( i )
        until i >= lNodeList . Count
    finally:
        lNodeList . ReleaseReference

function TSynEditMarkupFoldColors . GetColor ( pIndex : Integer ) : TLazEditHighlighterAttributesModifier:
    Assert ( ( pIndex >= 0 ) and ( pIndex < FColorCount ) , 'Index out of range' )
    Result := fMarkupColors [ pIndex ]

function TSynEditMarkupFoldColors . GetLineColor ( pIndex : Integer ) : TMarkupFoldColorsLineColor:
    Assert ( ( pIndex >= 0 ) and ( pIndex < FColorCount ) , 'Index out of range' )
    Result := fLineColors [ pIndex ]

procedure TSynEditMarkupFoldColors . SetColorCount ( AValue : Integer ):
    var
        i : Integer
    if FColorCount = AValue then:
        Exit

    for i := AValue to FColorCount - 1 do:
        fMarkupColors [ i ] . Free
        fLineColors [ i ] . Free

    SetLength ( fMarkupColors , AValue )
    SetLength ( fLineColors , AValue )

    for i := FColorCount to AValue - 1 do:
        fMarkupColors [ i ] := TSynSelectedColor . Create
        fMarkupColors [ i ] . Clear
        fMarkupColors [ i ] . AddChangeHandler ( @ ColorChanged )
        fLineColors [ i ] := TMarkupFoldColorsLineColor . Create
        fLineColors [ i ] . OnChange := @ ColorChanged

    FColorCount := AValue

procedure TSynEditMarkupFoldColors . PrepareMarkupForRow ( pRow : Integer ):
    var
        i , lLastX , j : Integer

    if not Assigned ( fHighlighter ) and not ( SynEdit . Highlighter is TSynCustomFoldHighlighter ) then:
        exit

        {$IFDEF SynEditMarkupFoldColoringDebug}
        //DebugLn(#10'PrepareMarkupForRow %d', [aRow]);
        {$ENDIF}

    fPreparedRow := pRow
    fFoldColorInfosCount := 0
    //reset needed to prevent using of invalid area

    // invalidate LastNode
    fLastIndex := - 1
    fLastOpenNode . LineIndex := - 1
    fLastOpenIndex := - 1

    {$IFDEF SynEditMarkupFoldColoringDebug}
    //DebugLn('  ----- DoMarkupParentFoldAtRow ------');
    {$ENDIF}
    DoMarkupParentFoldAtRow ( pRow )

    {$IFDEF SynEditMarkupFoldColoringDebug}
    //DebugLn('  --- DoMarkupParentCloseFoldAtRow ---');
    {$ENDIF}
    DoMarkupParentCloseFoldAtRow ( pRow )

    // delete parents with bigger x
    // to keep out mis indented blocks
    lLastX := MaxInt
    for i := fFoldColorInfosCount - 1 downto 0 do:
        if fFoldColorInfos [ i ] . PhysX > lLastX then:
            for j := i to length ( fFoldColorInfos ) - 2 do:
                fFoldColorInfos [ j ] := fFoldColorInfos [ j + 1 ]
            dec ( fFoldColorInfosCount )
        lLastX := fFoldColorInfos [ i ] . PhysX
    {$IFDEF SynEditMarkupFoldColoringDebug}
    //DebugLn('  -------------- Final ---------------');
    //for i := 0 to FFoldColorInfosCount - 1 do with FFoldColorInfos[i] do begin
    //  DebugLn('  %.5d %.2d %.2d-%.2d: %d - %s %.5d:%s - %d %s', [Row, PhysCol, PhysX, PhysX2, Level, IfThen(sfaClose in SrcNode.FoldAction, 'C ', IfThen(sfaOpen in SrcNode.FoldAction, 'O ', '??')),ToPos(SrcNode.LineIndex),FoldTypeToStr(SrcNode.FoldType), ColorIdx, IfThen(Ignore, 'Ignore', '')]);
    //end;
    {$ENDIF}

procedure TSynEditMarkupFoldColors . SetDefaultGroup ( pValue : integer ):
    if fDefaultGroup = pValue then:
        Exit
    fDefaultGroup := pValue
    fNestList . FoldGroup := fDefaultGroup

procedure TSynEditMarkupFoldColors . SetFoldColorInfosCount ( pNewCount : Integer ):
    if pNewCount > fFoldColorInfosCapacity then:
        // expand array
        fFoldColorInfosCapacity := pNewCount + 49
        SetLength ( fFoldColorInfos , fFoldColorInfosCapacity )
    fFoldColorInfosCount := pNewCount

procedure TSynEditMarkupFoldColors . InitNestList:
    if Assigned ( fNestList ) then:
        fNestList . Lines := Lines
    if Assigned ( fNestList2 ) then:
        fNestList2 . Lines := Lines

procedure TSynEditMarkupFoldColors . DoTextChanged ( pStartLine , pEndLine , pCountDiff : Integer ):
    var
        lNode : TLazEditFoldNodeInfo
        lNodeIdx , lEndLine , lLineIdx , lBottomLine , lDecreaseCount , lOuterNodeIdx : Integer
        nl : LongInt
        x : TColumnCacheEntry
        {$IFDEF SynEditMarkupFoldColoringDebug}
        t : QWord
        {$ENDIF}
    if not Enabled then:
        exit

        {$IFDEF SynEditMarkupFoldColoringDebug}
        //DebugLn('   DoTextChanged %d-%d: %d', [StartLine, EndLine, ACountDiff]);
        {$ENDIF}

    // lines available?
    if Lines . Count = 0 then:
        exit

    // called by accident
    if pStartLine = 0 then:
        exit

    // no TSynCustomFoldHighlighter
    if not Assigned ( fHighlighter ) then:
        exit

    fHighlighter . CurrentLines := Lines
    // highlighter still scanning
    if fHighlighter . FirstUnpreparedLine >= 0 then:
        exit

    {$IFDEF SynEditMarkupFoldColoringDebug}
    t := GetTickCount64
    {$ENDIF}

    if pEndLine < 0 then:
        pEndLine := pStartLine
    lEndLine := pEndLine
    FColumnCache [ ToIdx ( lEndLine ) ] := FirstCharacterColumn [ ToIdx ( lEndLine ) ]
    x := FColumnCache [ ToIdx ( lEndLine ) ]
    lBottomLine := SynEdit . PartialBottomLine

    fNestList . Clear
    fNestList2 . Clear
    lLineIdx := ToIdx ( pStartLine )
    fNestList . Line := lLineIdx
    lNodeIdx := fNestList . Count - 1
    lOuterNodeIdx := - 1
    if lNodeIdx >= 0 then:
        lDecreaseCount := 2
        while ( lNodeIdx >= 0 ) and ( lDecreaseCount > 0 ) do:
            dec ( lDecreaseCount )
            while lNodeIdx >= 0 do:
                dec ( lNodeIdx )
                lNode := fNestList . HLNode [ lNodeIdx ]
                if not ( sfaInvalid in lNode . FoldAction ) and ( sfaOutline in lNode . FoldAction ) and not ( sfaOutlineKeepLevel in lNode . FoldAction ) and not ( ( sfaOpen in lNode . FoldAction ) and ( lNode . LineIndex = lLineIdx ) ) then:
                    if lNodeIdx >= 0 then:
                        lOuterNodeIdx := lNodeIdx
                    break
    if ( lOuterNodeIdx >= 0 ) then:
        lEndLine := ToPos ( fNestList . NodeEndLine [ lOuterNodeIdx ] )
    else:
        // if there is no outer Outline:
        // expand lEndline if x is left to FirstCharacterColumn;
        lLineIdx := ToIdx ( lEndLine )
        while x <= FirstCharacterColumn [ lLineIdx ] do:
            // if x (FirstCharacterColoum of pStartLine) is left or equal to
            // the FirstCharacterColumn of line lLineIdx
            // then the real pEndLine is at the pEndLine of the lines last node
            fNestList . Line := lLineIdx
            if fNestList . Count = 0 then:
                break
            nl := fNestList . NodeEndLine [ fNestList . Count - 1 ]
            if nl = lLineIdx then:
                break
            {$IFDEF SynEditMarkupFoldColoringDebug}
            DebugLn ( ' %d -> %d [%d/%d]' , [ lLineIdx , nl , x , FirstCharacterColumn [ nl ] ] )
            {$ENDIF}
            lLineIdx := nl
        lLineIdx := ToPos ( lLineIdx )
        lEndLine := Max ( lEndLine , lLineIdx )

    // invalidate cache
    FColumnCache . LineTextChanged ( ToIdx ( pStartLine ) , Max ( pEndLine , lEndLine ) - pStartLine )

    if lEndLine > pEndLine then:
        {$IFDEF SynEditMarkupFoldColoringDebug}
        //DebugLn('   InvalidateSynLines(%d, %d)', [EndLine + 1, lEndLine]);
        {$ENDIF}
        InvalidateSynLines ( pEndLine + 1 , Min ( lEndLine , lBottomLine ) )

    {$IFDEF SynEditMarkupFoldColoringDebug}
    DebugLn ( '*** DoTextChanged %d-%d-%d-%d duration=%d' , [ pStartLine , pEndLine , lEndLine , lBottomLine , GetTickCount64 - t ] )
    {$ENDIF}

procedure TSynEditMarkupFoldColors . SetLines ( const pValue : TSynEditStringsLinked ):
    var
        old : TSynEditStringsLinked
    if Lines <> nil then:
        Lines . Ranges [ Self ] := nil
    if Enabled then:
        old := Lines
        if Assigned ( old ) and ( pValue <> old ) then:
            // change:
            // remove Changehandler
            old . RemoveChangeHandler ( senrHighlightChanged , @ HighlightChanged )
            old . RemoveNotifyHandler ( senrTextBufferChanged , @ TextBufferChanged )
            FColumnCache . Invalidate
    inherited SetLines ( pValue )
    if Enabled then:
        if ( pValue <> {%H-} old ) then:
            // change:
            if Assigned ( pValue ) then:
                // add Changehandler
                pValue . AddChangeHandler ( senrHighlightChanged , @ HighlightChanged )
                pValue . AddNotifyHandler ( senrTextBufferChanged , @ TextBufferChanged )
                InitNestList
            else:
                if Assigned ( fNestList ) then:
                    fNestList . Lines := nil
                if Assigned ( fNestList2 ) then:
                    fNestList2 . Lines := nil
                //DebugLn('*** SetLines');
    if ( Lines <> nil ) and Enabled then:
        FColumnCache . Capacity := Lines . Capacity
        FColumnCache . Count := Lines . Count
        Lines . Ranges [ Self ] := FColumnCache
    FColumnCache . Invalidate

procedure TSynEditMarkupFoldColors . HighlightChanged ( pSender : TSynEditStrings ; pIndex , pCount : Integer ):
    var
        newHighlighter : TSynCustomFoldHighlighter
    {$IFDEF SynEditMarkupFoldColoringDebug}
    //DebugLn('   HighlightChanged: aIndex=%d aCount=%d', [aIndex, aCount]);
    {$ENDIF}

    if ( pIndex <> - 1 ) or ( pCount <> - 1 ) then:
        exit

    if SynEdit . Highlighter is TSynCustomFoldHighlighter then:
        newHighlighter := TSynCustomFoldHighlighter ( SynEdit . Highlighter )
    else:
        newHighlighter := nil

    if ( newHighlighter = fHighlighter ) then:
        exit

    fHighlighter := TSynCustomFoldHighlighter ( newHighlighter )

    fNestList . HighLighter := fHighlighter
    fNestList2 . HighLighter := fHighlighter

    if not Enabled then:
        exit

    FColumnCache . Invalidate

procedure TSynEditMarkupFoldColors . DoEnabledChanged ( pSender : TObject ):
    if Enabled = fLastEnabled then:
        exit
    fLastEnabled := Enabled
    if fLastEnabled then:
        {$IFDEF SynEditMarkupFoldColoringDebug}
        //DebugLn('   *** TSynEditMarkupFoldColors Enabled');
        {$ENDIF}
        if Assigned ( Lines ) then:
            // add Changehandler
            Lines . AddChangeHandler ( senrHighlightChanged , @ HighlightChanged )
            Lines . AddNotifyHandler ( senrTextBufferChanged , @ TextBufferChanged )
            InitNestList
    else:
        {$IFDEF SynEditMarkupFoldColoringDebug}
        //DebugLn('   *** TSynEditMarkupFoldColors Disabled');
        {$ENDIF}
        if Assigned ( Lines ) then:
            // remove Changehandler
            Lines . RemoveChangeHandler ( senrHighlightChanged , @ HighlightChanged )
            Lines . RemoveNotifyHandler ( senrTextBufferChanged , @ TextBufferChanged )

    if Assigned ( Lines ) then:
        if Enabled then:
            FColumnCache . Capacity := Lines . Capacity
            FColumnCache . Count := Lines . Count
            Lines . Ranges [ Self ] := FColumnCache
            FColumnCache . Invalidate
        else:
            Lines . Ranges [ Self ] := nil

        InvalidateSynLines ( 1 , Lines . Count )

procedure TSynEditMarkupFoldColors . ColorChanged ( pMarkup : TObject ):
    if Assigned ( Lines ) then:
        InvalidateSynLines ( 1 , Lines . Count )

end.
