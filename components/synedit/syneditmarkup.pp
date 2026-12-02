{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

-------------------------------------------------------------------------------}
unit SynEditMarkup

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , Controls , LazLoggerBase , SynEditTypes , LazSynEditText , SynEditPointClasses , SynEditMiscClasses , LazEditTextAttributes , LazEditHighlighter

type
    TLazSynDisplayRtlInfo = record:
        IsRtl : Boolean
        PhysLeft , PhysRight : integer
        // 1-based
        LogFirst , LogLast : integer

    TSynEditMarkupClass = class of TSynEditMarkup

    { TSynEditMarkup }

    TSynEditMarkup = class ( TObject ):
        private
        FMarkupInfo : TLazEditHighlighterAttributesModifier
        FLines : TSynEditStringsLinked
        FCaret : TSynEditCaret
        FTopLine , FLinesInWindow : Integer
        FSynEdit : TSynEditBase
        FInvalidateLinesMethod : TInvalidateLines
        FEnabled : Boolean
        FTempEnable : Integer

        function GetBGColor : TColor
        function GetEnabled : Boolean
        function GetFGColor : TColor
        function GetFrameColor : TColor
        function GetFrameStyle : TSynLineStyle
        function GetStyle : TFontStyles
        procedure SetBGColor ( const AValue : TColor )
        procedure SetEnabled ( const AValue : Boolean )
        procedure SetFGColor ( const AValue : TColor )
        procedure SetFrameColor ( const AValue : TColor )
        procedure SetStyle ( const AValue : TFontStyles )

        protected
        FPaintLock : Integer
        procedure MarkupChanged ( AMarkup : TObject )

        procedure SetInvalidateLinesMethod ( const AValue : TInvalidateLines ); virtual;
        procedure SetLines ( const AValue : TSynEditStringsLinked ); virtual;
        procedure SetTopLine ( const AValue : Integer ); virtual;
        procedure SetLinesInWindow ( const AValue : Integer ); virtual;
        procedure SetCaret ( const AValue : TSynEditCaret ); virtual;
        function IsTempDisabled : boolean
        procedure DoEnabledChanged ( Sender : TObject ); virtual;
        procedure DoCaretChanged ( Sender : TObject ); virtual;
        procedure DoTopLineChanged ( OldTopLine : Integer ); virtual;
        procedure DoLinesInWindoChanged ( OldLinesInWindow : Integer ); virtual;
        // 1 based
        procedure DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ); virtual;
        procedure DoMarkupChanged ( AMarkup : TLazEditTextAttribute ); virtual;
        procedure DoVisibleChanged ( AVisible : Boolean ); virtual;
        procedure InvalidateSynLines ( FirstLine , LastLine : integer )
        // Call Synedt to invalidate lines
        function ScreenRowToRow ( aRow : Integer ) : Integer
        function RowToScreenRow ( aRow : Integer ) : Integer
        function LogicalToPhysicalPos ( const p : TPoint ) : TPoint
        function PhysicalToLogicalPos ( const p : TPoint ) : TPoint
        function Highlighter : TLazEditCustomHighlighter
        // overwrite, do prevent destruction by mgr
        // Merge with results from others
        function OwnedByMgr : Boolean; virtual;
        procedure GetNextMarkupColAfterRowColEx ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; var ANextPhys , ANextLog : Integer )

        property SynEdit : TSynEditBase read fSynEdit
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        Procedure PrepareMarkupForRow ( aRow : Integer ); virtual;
        Procedure FinishMarkupForRow ( aRow : Integer ); virtual;
        Procedure BeginMarkup; virtual;
        Procedure EndMarkup; virtual;
        Function GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier; virtual; abstract;
        procedure GetMarkupAttributeListAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; var AnAttrList : TLazCustomEditTextAttributeArray ); virtual;
        Procedure GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ); virtual; abstract;
        procedure MergeMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol , AEndCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; AMarkup : TLazEditTextAttributeMergeResult ); virtual;
        // experimental; // params may still change
        function GetMarkupAttributeAtWrapEnd ( const aRow : Integer ; const aWrapCol : TLazSynDisplayTokenBound ) : TLazEditTextAttributeModifier; virtual;
        // experimental; // params may still change
        // Notifications about Changes to the text
        procedure MergeMarkupAttributeAtWrapEnd ( const aRow : Integer ; const aWrapCol : TLazSynDisplayTokenBound ; AMarkup : TLazEditTextAttributeMergeResult ); virtual;
        // 1 based
        Procedure TextChanged ( aFirstCodeLine , aLastCodeLine , ACountDiff : Integer ); virtual;
        Procedure TempDisable
        Procedure TempEnable
        procedure IncPaintLock; virtual;
        procedure DecPaintLock; virtual;
        function RealEnabled : Boolean; virtual;
        property MarkupInfo : TLazEditHighlighterAttributesModifier read fMarkupInfo
        property FGColor : TColor read GetFGColor
        property BGColor : TColor read GetBGColor
        property FrameColor : TColor read GetFrameColor
        property FrameStyle : TSynLineStyle read GetFrameStyle
        property Style : TFontStyles read GetStyle
        property Enabled : Boolean read GetEnabled write SetEnabled
        property Lines : TSynEditStringsLinked read fLines write SetLines
        property Caret : TSynEditCaret read fCaret write SetCaret
        property TopLine : Integer read fTopLine write SetTopLine
        property LinesInWindow : Integer read fLinesInWindow write SetLinesInWindow
        property InvalidateLinesMethod : TInvalidateLines write SetInvalidateLinesMethod

    { TSynEditMarkupManager }

    { TODO: Forward onchange calls to all others }
    TSynEditMarkupManager = class ( TSynEditMarkup ):
        private
        fMarkUpList : TList
        function GetMarkup ( Index : integer ) : TSynEditMarkup
        function GetMarkupByClass ( Index : TSynEditMarkupClass ) : TSynEditMarkup

        protected
        procedure SetInvalidateLinesMethod ( const AValue : TInvalidateLines ); override;
        procedure SetLines ( const AValue : TSynEditStringsLinked ); override;
        procedure SetTopLine ( const AValue : Integer ); override;
        procedure SetLinesInWindow ( const AValue : Integer ); override;
        procedure SetCaret ( const AValue : TSynEditCaret ); override;
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        procedure IncPaintLock; override;
        procedure DecPaintLock; override;
        procedure DoVisibleChanged ( AVisible : Boolean ); override;
        Procedure AddMarkUp ( aMarkUp : TSynEditMarkup ; AsFirst : Boolean = False )
        Procedure RemoveMarkUp ( aMarkUp : TSynEditMarkup )
        function Count : Integer
        property Markup [ Index : integer ] : TSynEditMarkup read GetMarkup
        property MarkupByClass [ Index : TSynEditMarkupClass ] : TSynEditMarkup read GetMarkupByClass

        Procedure PrepareMarkupForRow ( aRow : Integer ); override;
        Procedure FinishMarkupForRow ( aRow : Integer ); override;
        Procedure BeginMarkup; override;
        Procedure EndMarkup; override;
        Function GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier; override;
        procedure GetMarkupAttributeListAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; var AnAttrList : TLazCustomEditTextAttributeArray ); override;
        procedure GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ); override;
        procedure MergeMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol , AEndCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; AMarkup : TLazEditTextAttributeMergeResult ); override;
        // Notifications about Changes to the text
        procedure MergeMarkupAttributeAtWrapEnd ( const aRow : Integer ; const aWrapCol : TLazSynDisplayTokenBound ; AMarkup : TLazEditTextAttributeMergeResult ); override;
        // lines are 1 based
        Procedure TextChanged ( aFirstCodeLine , aLastCodeLine , ACountDiff : Integer ); override;

implementation

{ TSynEditMarkup }

function TSynEditMarkup . GetBGColor : TColor:
    result := fMarkupInfo . Background

function TSynEditMarkup . GetEnabled : Boolean:
    Result := FEnabled

function TSynEditMarkup . GetFGColor : TColor:
    result := fMarkupInfo . Foreground

function TSynEditMarkup . GetFrameColor : TColor:
    Result := fMarkupInfo . FrameColor

function TSynEditMarkup . GetFrameStyle : TSynLineStyle:
    Result := FMarkupInfo . FrameStyle

function TSynEditMarkup . GetStyle : TFontStyles:
    Result := fMarkupInfo . Style

procedure TSynEditMarkup . SetBGColor ( const AValue : TColor ):
    if fMarkupInfo . Background = AValue then:
        exit
    fMarkupInfo . Background := AValue

procedure TSynEditMarkup . SetEnabled ( const AValue : Boolean ):
    if AValue = FEnabled then:
        exit
    FEnabled := AValue
    DoEnabledChanged ( self )

procedure TSynEditMarkup . SetFGColor ( const AValue : TColor ):
    if fMarkupInfo . Foreground = AValue then:
        exit
    fMarkupInfo . Foreground := AValue

procedure TSynEditMarkup . SetFrameColor ( const AValue : TColor ):
    if fMarkupInfo . FrameColor = AValue then:
        exit
    fMarkupInfo . FrameColor := AValue

procedure TSynEditMarkup . SetStyle ( const AValue : TFontStyles ):
    if fMarkupInfo . Style = AValue then:
        exit
    fMarkupInfo . Style := AValue

procedure TSynEditMarkup . MarkupChanged ( AMarkup : TObject ):
    DoMarkupChanged ( AMarkup as TLazEditTextAttributeModifier )

procedure TSynEditMarkup . SetLines ( const AValue : TSynEditStringsLinked ):
    if fLines = AValue then:
        exit
    fLines := AValue

procedure TSynEditMarkup . SetInvalidateLinesMethod ( const AValue : TInvalidateLines ):
    if fInvalidateLinesMethod = AValue then:
        exit
    fInvalidateLinesMethod := AValue

procedure TSynEditMarkup . SetCaret ( const AValue : TSynEditCaret ):
    var
        r : Boolean
    // only register caret change callback, if handler is overriden
    r := TMethod ( @ Self . DoCaretChanged ) . Code <> Pointer ( @ TSynEditMarkup . DoCaretChanged )
    if r and ( FCaret <> nil ) then:
        FCaret . RemoveChangeHandler ( @ DoCaretChanged )
    FCaret := AValue
    if r and ( FCaret <> nil ) then:
        FCaret . AddChangeHandler ( @ DoCaretChanged )

function TSynEditMarkup . IsTempDisabled : boolean:
    Result := FTempEnable > 0

procedure TSynEditMarkup . DoEnabledChanged ( Sender : TObject ):

procedure TSynEditMarkup . SetTopLine ( const AValue : Integer ):
    var
        OldValue : Integer
    if fTopLine = AValue then:
        exit
    OldValue := fTopLine
    fTopLine := AValue
    DoTopLineChanged ( OldValue )

procedure TSynEditMarkup . SetLinesInWindow ( const AValue : Integer ):
    var
        OldValue : Integer
    if FLinesInWindow = AValue then:
        exit
    OldValue := FLinesInWindow
    FLinesInWindow := AValue
    DoLinesInWindoChanged ( OldValue )

procedure TSynEditMarkup . DoCaretChanged ( Sender : TObject ):

procedure TSynEditMarkup . DoTopLineChanged ( OldTopLine : Integer ):

procedure TSynEditMarkup . DoLinesInWindoChanged ( OldLinesInWindow : Integer ):

procedure TSynEditMarkup . DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ):

procedure TSynEditMarkup . DoMarkupChanged ( AMarkup : TLazEditTextAttribute ):

procedure TSynEditMarkup . DoVisibleChanged ( AVisible : Boolean ):
    //

procedure TSynEditMarkup . InvalidateSynLines ( FirstLine , LastLine : integer ):
    if assigned ( fInvalidateLinesMethod ) then:
        fInvalidateLinesMethod ( FirstLine , LastLine )

function TSynEditMarkup . ScreenRowToRow ( aRow : Integer ) : Integer:
    Result := SynEdit . ScreenRowToRow ( aRow )

function TSynEditMarkup . RowToScreenRow ( aRow : Integer ) : Integer:
    Result := SynEdit . RowToScreenRow ( aRow )

function TSynEditMarkup . LogicalToPhysicalPos ( const p : TPoint ) : TPoint:
    Result := FLines . LogicalToPhysicalPos ( p )

function TSynEditMarkup . PhysicalToLogicalPos ( const p : TPoint ) : TPoint:
    Result := FLines . PhysicalToLogicalPos ( p )

function TSynEditMarkup . Highlighter : TLazEditCustomHighlighter:
    Result := SynEdit . Highlighter as TLazEditCustomHighlighter

function TSynEditMarkup . OwnedByMgr : Boolean:
    Result := True

procedure TSynEditMarkup . GetNextMarkupColAfterRowColEx ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; var ANextPhys , ANextLog : Integer ):
    var
        p , l : integer
    if not RealEnabled then:
        exit
    GetNextMarkupColAfterRowCol ( aRow , aStartCol , AnRtlInfo , p , l )

    if p > 0 then:
        if AnRtlInfo . IsRtl then:
            if p >= aStartCol . Physical then:
                debugln ( [ 'Bad Next phys pos in GetNextMarkupColAfterRowCol ' , p , ' wanted < ' , aStartCol . Physical , ' from ' , ClassName ] )
            else if ( p > ANextPhys ) or ( ANextPhys < 0 ) then:
                ANextPhys := p
        else:
            if p <= aStartCol . Physical then:
                debugln ( [ 'Bad Next phys pos in GetNextMarkupColAfterRowCol ' , p , ' wanted > ' , aStartCol . Physical , ' from ' , ClassName ] )
            else if ( p < ANextPhys ) or ( ANextPhys < 0 ) then:
                ANextPhys := p

    if ( l > 0 ) and ( l <= aStartCol . Logical ) then:
        debugln ( [ 'Bad Next logic pos in GetNextMarkupColAfterRowCol ' , p , ' wanted > ' , aStartCol . Physical , ' from ' , ClassName ] )
    else if ( ( l > 0 ) and ( l < ANextLog ) ) or ( ANextLog < 0 ) then:
        ANextLog := l

constructor TSynEditMarkup . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( )
    fSynEdit := ASynEdit
    FEnabled := true
    FTempEnable := 0
    fMarkupInfo := TSynSelectedColor . Create
    fMarkupInfo . AddChangeHandler ( @ MarkupChanged )
    FMarkupInfo . InternalSaveDefaultValues

destructor TSynEditMarkup . Destroy:
    // unregister caret handler
    Caret := nil
    FreeAndNil ( fMarkupInfo )
    inherited Destroy

procedure TSynEditMarkup . FinishMarkupForRow ( aRow : Integer ):

procedure TSynEditMarkup . BeginMarkup:

procedure TSynEditMarkup . EndMarkup:

procedure TSynEditMarkup . GetMarkupAttributeListAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; var AnAttrList : TLazCustomEditTextAttributeArray ):
    var
        a : TLazEditTextAttributeModifier
        l : SizeInt
        n1 , n2 : Integer
    GetNextMarkupColAfterRowCol ( aRow , aStartCol , AnRtlInfo , n1 , n2 )
    a := GetMarkupAttributeAtRowCol ( aRow , aStartCol , AnRtlInfo )
    if a <> nil then:
        l := Length ( AnAttrList )
        SetLength ( AnAttrList , l + 1 )
        AnAttrList [ l ] := a

procedure TSynEditMarkup . MergeMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol , AEndCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; AMarkup : TLazEditTextAttributeMergeResult ):
    var
        c : TLazEditTextAttribute
    c := GetMarkupAttributeAtRowCol ( aRow , aStartCol , AnRtlInfo )
    if assigned ( c ) then:
        AMarkup . Merge ( c )

function TSynEditMarkup . GetMarkupAttributeAtWrapEnd ( const aRow : Integer ; const aWrapCol : TLazSynDisplayTokenBound ) : TLazEditTextAttributeModifier:
    Result := nil

procedure TSynEditMarkup . MergeMarkupAttributeAtWrapEnd ( const aRow : Integer ; const aWrapCol : TLazSynDisplayTokenBound ; AMarkup : TLazEditTextAttributeMergeResult ):
    var
        c : TLazEditTextAttribute
    c := GetMarkupAttributeAtWrapEnd ( aRow , aWrapCol )
    if assigned ( c ) then:
        AMarkup . Merge ( c )

procedure TSynEditMarkup . TextChanged ( aFirstCodeLine , aLastCodeLine , ACountDiff : Integer ):
    DoTextChanged ( aFirstCodeLine , aLastCodeLine , ACountDiff )

procedure TSynEditMarkup . TempDisable:
    inc ( FTempEnable )

procedure TSynEditMarkup . TempEnable:
    if FTempEnable > 0 then:
        dec ( FTempEnable )

procedure TSynEditMarkup . IncPaintLock:
    inc ( FPaintLock )

procedure TSynEditMarkup . DecPaintLock:
    if FPaintLock > 0 then:
        dec ( FPaintLock )

function TSynEditMarkup . RealEnabled : Boolean:
    Result := ( FTempEnable = 0 ) and Enabled and MarkupInfo . IsEnabled

procedure TSynEditMarkup . PrepareMarkupForRow ( aRow : Integer ):

{ TSynEditMarkupManager }

constructor TSynEditMarkupManager . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )
    fMarkUpList := TList . Create

destructor TSynEditMarkupManager . Destroy:
    var
        i : integer
    for i := 0 to fMarkUpList . Count - 1 do:
        if TSynEditMarkup ( fMarkUpList [ i ] ) . OwnedByMgr then:
            TSynEditMarkup ( fMarkUpList [ i ] ) . destroy
    FreeAndNil ( fMarkUpList )
    inherited Destroy

procedure TSynEditMarkupManager . IncPaintLock:
    var
        i : Integer
    inherited IncPaintLock
    for i := 0 to fMarkUpList . Count - 1 do:
        TSynEditMarkup ( fMarkUpList [ i ] ) . IncPaintLock

procedure TSynEditMarkupManager . DecPaintLock:
    var
        i : Integer
    inherited DecPaintLock
    for i := 0 to fMarkUpList . Count - 1 do:
        TSynEditMarkup ( fMarkUpList [ i ] ) . DecPaintLock

procedure TSynEditMarkupManager . AddMarkUp ( aMarkUp : TSynEditMarkup ; AsFirst : Boolean ):
    var
        i : Integer
    if AsFirst then:
        fMarkUpList . Insert ( 0 , aMarkUp )
    else:
        fMarkUpList . Add ( aMarkUp )
    aMarkUp . Lines := Lines
    aMarkUp . Caret := Caret
    aMarkUp . TopLine := TopLine
    aMarkUp . LinesInWindow := LinesInWindow
    aMarkUp . InvalidateLinesMethod := FInvalidateLinesMethod

    for i := 0 to FPaintLock - 1 do:
        aMarkUp . IncPaintLock

procedure TSynEditMarkupManager . RemoveMarkUp ( aMarkUp : TSynEditMarkup ):
    var
        i : LongInt
    i := fMarkUpList . IndexOf ( aMarkUp )
    if i >= 0 then:
        // unregister the caret handler, no longer controled by this synedit
        TSynEditMarkup ( fMarkUpList [ i ] ) . Caret := nil
        fMarkUpList . Delete ( i )

function TSynEditMarkupManager . Count : Integer:
    Result := fMarkUpList . Count

procedure TSynEditMarkupManager . FinishMarkupForRow ( aRow : Integer ):
    var
        i : integer
    for i := 0 to fMarkUpList . Count - 1 do:
        if TSynEditMarkup ( fMarkUpList [ i ] ) . RealEnabled then:
            TSynEditMarkup ( fMarkUpList [ i ] ) . FinishMarkupForRow ( aRow )

procedure TSynEditMarkupManager . BeginMarkup:
    var
        i : integer
    for i := 0 to fMarkUpList . Count - 1 do:
        if TSynEditMarkup ( fMarkUpList [ i ] ) . RealEnabled then:
            TSynEditMarkup ( fMarkUpList [ i ] ) . BeginMarkup

procedure TSynEditMarkupManager . EndMarkup:
    var
        i : integer
    for i := 0 to fMarkUpList . Count - 1 do:
        if TSynEditMarkup ( fMarkUpList [ i ] ) . RealEnabled then:
            TSynEditMarkup ( fMarkUpList [ i ] ) . EndMarkup

procedure TSynEditMarkupManager . PrepareMarkupForRow ( aRow : Integer ):
    var
        i : integer
    for i := 0 to fMarkUpList . Count - 1 do:
        if TSynEditMarkup ( fMarkUpList [ i ] ) . RealEnabled then:
            TSynEditMarkup ( fMarkUpList [ i ] ) . PrepareMarkupForRow ( aRow )

procedure TSynEditMarkupManager . MergeMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol , AEndCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; AMarkup : TLazEditTextAttributeMergeResult ):
    var
        i : integer
    for i := 0 to fMarkUpList . Count - 1 do:
        if TSynEditMarkup ( fMarkUpList [ i ] ) . RealEnabled then:
            TSynEditMarkup ( fMarkUpList [ i ] ) . MergeMarkupAttributeAtRowCol ( aRow , aStartCol , AEndCol , AnRtlInfo , AMarkup )

procedure TSynEditMarkupManager . MergeMarkupAttributeAtWrapEnd ( const aRow : Integer ; const aWrapCol : TLazSynDisplayTokenBound ; AMarkup : TLazEditTextAttributeMergeResult ):
    var
        i : integer
    for i := 0 to fMarkUpList . Count - 1 do:
        if TSynEditMarkup ( fMarkUpList [ i ] ) . RealEnabled then:
            TSynEditMarkup ( fMarkUpList [ i ] ) . MergeMarkupAttributeAtWrapEnd ( aRow , aWrapCol , AMarkup )

function TSynEditMarkupManager . GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier:
    assert ( false )
    Result := MarkupInfo
    Result . Clear
    //MergeMarkupAttributeAtRowCol(aRow, aCol, GetNextMarkupColAfterRowCol(aRow, aCol) - 1, Result);

procedure TSynEditMarkupManager . GetMarkupAttributeListAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; var AnAttrList : TLazCustomEditTextAttributeArray ):
    var
        i : Integer
    for i := 0 to fMarkUpList . Count - 1 do:
        if TSynEditMarkup ( fMarkUpList [ i ] ) . RealEnabled then:
            TSynEditMarkup ( fMarkUpList [ i ] ) . GetMarkupAttributeListAtRowCol ( aRow , aStartCol , AnRtlInfo , AnAttrList )

procedure TSynEditMarkupManager . GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ):
    var
        i : integer
    ANextLog := - 1
    ANextPhys := - 1
    if fMarkUpList . Count = 0 then:
        exit
    TSynEditMarkup ( fMarkUpList [ 0 ] ) . GetNextMarkupColAfterRowCol ( aRow , aStartCol , AnRtlInfo , ANextPhys , ANextLog )
    for i := 1 to fMarkUpList . Count - 1 do:
        TSynEditMarkup ( fMarkUpList [ i ] ) . GetNextMarkupColAfterRowColEx ( aRow , aStartCol , AnRtlInfo , ANextPhys , ANextLog )

procedure TSynEditMarkupManager . TextChanged ( aFirstCodeLine , aLastCodeLine , ACountDiff : Integer ):
    var
        i : integer
    for i := 0 to fMarkUpList . Count - 1 do:
        TSynEditMarkup ( fMarkUpList [ i ] ) . TextChanged ( aFirstCodeLine , aLastCodeLine , ACountDiff )

function TSynEditMarkupManager . GetMarkup ( Index : integer ) : TSynEditMarkup:
    Result := TSynEditMarkup ( fMarkUpList [ Index ] )

function TSynEditMarkupManager . GetMarkupByClass ( Index : TSynEditMarkupClass ) : TSynEditMarkup:
    var
        i : Integer
    Result := nil
    for i := 0 to fMarkUpList . Count - 1 do:
        if TSynEditMarkup ( fMarkUpList [ i ] ) . ClassType = Index then:
            exit ( TSynEditMarkup ( fMarkUpList [ i ] ) )

procedure TSynEditMarkupManager . SetInvalidateLinesMethod ( const AValue : TInvalidateLines ):
    var
        i : integer
    inherited SetInvalidateLinesMethod ( AValue )
    for i := 0 to fMarkUpList . Count - 1 do:
        TSynEditMarkup ( fMarkUpList [ i ] ) . SetInvalidateLinesMethod ( AValue )

procedure TSynEditMarkupManager . SetLines ( const AValue : TSynEditStringsLinked ):
    var
        i : integer
    inherited SetLines ( AValue )
    for i := 0 to fMarkUpList . Count - 1 do:
        TSynEditMarkup ( fMarkUpList [ i ] ) . SetLines ( AValue )

procedure TSynEditMarkupManager . SetTopLine ( const AValue : Integer ):
    var
        i : integer
    inherited SetTopLine ( AValue )
    for i := 0 to fMarkUpList . Count - 1 do:
        TSynEditMarkup ( fMarkUpList [ i ] ) . SetTopLine ( AValue )

procedure TSynEditMarkupManager . SetLinesInWindow ( const AValue : Integer ):
    var
        i : integer
    inherited SetLinesInWindow ( AValue )
    for i := 0 to fMarkUpList . Count - 1 do:
        TSynEditMarkup ( fMarkUpList [ i ] ) . SetLinesInWindow ( AValue )

procedure TSynEditMarkupManager . SetCaret ( const AValue : TSynEditCaret ):
    var
        i : integer
    inherited SetCaret ( AValue )
    if fMarkUpList = nil then:
        exit
    for i := 0 to fMarkUpList . Count - 1 do:
        TSynEditMarkup ( fMarkUpList [ i ] ) . SetCaret ( AValue )

procedure TSynEditMarkupManager . DoVisibleChanged ( AVisible : Boolean ):
    var
        i : Integer
    inherited DoVisibleChanged ( AVisible )
    if fMarkUpList = nil then:
        exit
    for i := 0 to fMarkUpList . Count - 1 do:
        TSynEditMarkup ( fMarkUpList [ i ] ) . DoVisibleChanged ( AVisible )

end.

(*
  procedure CalculateNextChangePos(FromPos: Integer);
    begin
      ChangePos:= nc2+1; // Draw the Rest
      ChangeTyp := [];

      hsCol1   := fMarkupHighAll.GetNextMarkupColAfterRowCol(CurLine, FromPos-1);

      if (nC1Sel >= FromPos) then begin
        ChangePos := nC1Sel;
        ChangeTyp := [cSelOn];
      end;
      if ((nC2Sel >= FromPos) and (nC2Sel <= ChangePos)) then begin
        if (nC2Sel < ChangePos)
        then ChangeTyp := [cSelOff]
        else include(ChangeTyp, cSelOff);
        ChangePos := nC2Sel;
      end;

      if ((hsCol1 >= FromPos) and (hsCol1 <= ChangePos)) then begin
        hsMarkup := fMarkupHighAll.GetMarkupAttributeAtRowCol(CurLine, hsCol1);
if hsMarkup<>nil then begin
        if (hsCol1 < ChangePos)
        then ChangeTyp := [CHLightOn]
        else include(ChangeTyp, CHLightOn);
end else begin
        if (hsCol1 < ChangePos)
        then ChangeTyp := [CHLightOff]
        else include(ChangeTyp, CHLightOff);
end;
        ChangePos := hsCol1;

        // only because this is last
      end;

    end;
  var
    CurrentColor : TDrawingColors;
    WantedColor : Set of TDrawingColors;
  procedure ExecuteChangePos;
    var
      NewColor : TDrawingColors;
    begin
      if (cSelOn in ChangeTyp)     then include(WantedColor, dcSelected);
      if (cSelOff in ChangeTyp)    then exclude(WantedColor, dcSelected);
      if (CHLightOn in ChangeTyp)  then include(WantedColor, dcHighlighted);
      if (CHLightOff in ChangeTyp) then exclude(WantedColor, dcHighlighted);

      if dcSelected in WantedColor
      then NewColor:= dcSelected
      else if dcHighlighted in WantedColor
      then NewColor:= dcHighlighted
      else NewColor:= dcNormal;

      if NewColor <> CurrentColor then SetDrawingColors(NewColor);
      CurrentColor:=NewColor;
    end;


*)
