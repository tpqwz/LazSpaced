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
unit SynEditMarkupCtrlMouseLink

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , Controls , SynEditMarkup , SynEditMiscClasses , SynEditMouseCmds , LazSynEditText , SynEditTypes , LazEditTextAttributes , LazEditMiscProcs

type

    //
    // same as setting StartPos to negative Y / quick way to return "no link"
    TSynMarkupLinkInfoResult = ( liValid , liNoData )

    TSynMarkupLinkInfo = record:
        StartPos : TLogPoint
        EndPos : TLogPoint
        IsLinkable : boolean
        // should be set to true en the event to enable the link.

    TSynMarkupLinkGetBoundsEvent = procedure ( ASender : TObject ; ALogXY : TLogPoint ; var AnInfoState : TSynMarkupLinkInfoResult ; var ALinkData : TSynMarkupLinkInfo ) of object
    TSynMarkupLinkGetShiftStateInfoEvent = procedure ( ASender : TObject ; AShift : TShiftState ; out AShouldShow , ACanClick : boolean ) of object

    { TSynEditMarkupMouseLink }

    TSynEditMarkupMouseLink = class ( TSynEditMarkup ):
        private
        type

            { TShiftStateCache }

            TShiftStateCache = object:
                private
                const CACHE_MAX = 3
                private
                FCache : array [ 0 .. CACHE_MAX - 1 ] of record State : TShiftState ; ShowLink , ClickLink : boolean ; end
                FCount : integer
                public
                function GetShowLink ( AState : TShiftState ; out AShouldShow , ACanClick : Boolean ) : boolean
                procedure SetShowLink ( AState : TShiftState ; AShouldShow , ACanClick : Boolean )
                procedure Clear

        private
        FCurrentLink : TSynMarkupLinkInfo
        FCursor : TCursor

        FControlIsPressed : boolean
        FShiftStatCache : TShiftStateCache
        FLastMouseCaret : TPoint
        FLastMouseCaretLogical : TPoint

        FOnGetLinkInfo : TSynMarkupLinkGetBoundsEvent
        FOnGetShiftStateInfo : TSynMarkupLinkGetShiftStateInfoEvent

        function GetIsMouseOverLink : Boolean
        procedure SetCursor ( AValue : TCursor )
        procedure SetLastMouseCaret ( const AValue : TPoint )
        Procedure LinesChanged ( Sender : TSynEditStrings ; AIndex , ANewCount , AOldCount : Integer )
        function IsCtrlMouseShiftState ( AShift : TShiftState ; ACheckForShowLinkOnly : Boolean ) : Boolean; virtual;
        procedure UpdateBoundsInfo ( ANewBoundsInfo : TSynMarkupLinkInfo )
        procedure InternalUpdateCtrlMouse
        procedure UpdateMouseCursor
        procedure UpdateSynCursor ( Sender : TObject ; const AMouseLocation : TSynMouseLocationInfo ; var AnCursor : TCursor ; var APriority : Integer ; var AChangedBy : TObject )
        procedure LastCaretChanged ( Sender : TObject ; ACaret : TPoint )
        procedure KeyUpDownEvent ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        protected
        procedure SetLines ( const AValue : TSynEditStringsLinked ); override;
        procedure DoMarkupChanged ( AMarkup : TLazEditTextAttribute ); override;
        procedure DoEnabledChanged ( Sender : TObject ); override;
        public
        procedure UpdateCtrlState ( aShift : TShiftState )
        procedure UpdateCtrlMouse
        property LastMouseCaret : TPoint read FLastMouseCaret write SetLastMouseCaret
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        procedure SetLinkBounds ( ANewStartPos , ANewEndPos : TLogPoint ; ANewIsLinkAble : Boolean ; AnUpdateMouseCursor : Boolean = False )

        function GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier; override;
        procedure GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ); override;
        procedure ClearShiftStateCache
        property CtrlMouseLine : Integer read FCurrentLink . StartPos . Y write FCurrentLink . StartPos . Y
        deprecated 'use LinkStartPos or LinkEndPos / to be removed in 5.99'
        property CtrlMouseX1 : Integer read FCurrentLink . StartPos . X write FCurrentLink . StartPos . X
        deprecated 'use LinkStartPos / to be removed in 5.99'
        property CtrlMouseX2 : Integer read FCurrentLink . EndPos . X write FCurrentLink . EndPos . X
        deprecated 'use LinkEndPos / to be removed in 5.99'
        property LinkStartPos : TLogPoint read FCurrentLink . StartPos
        property LinkEndPos : TLogPoint read FCurrentLink . EndPos
        property IsMouseOverLink : Boolean read GetIsMouseOverLink
        property Cursor : TCursor read FCursor
        property OnGetLinkInfo : TSynMarkupLinkGetBoundsEvent read FOnGetLinkInfo write FOnGetLinkInfo
        property OnGetShiftStateInfo : TSynMarkupLinkGetShiftStateInfoEvent read FOnGetShiftStateInfo write FOnGetShiftStateInfo

    { TSynEditMarkupCtrlMouseLink }
    (* TSynEditMarkupCtrlMouseLink
     Old class - searches synedits mouse action for shift state
  *)

    TSynEditMarkupCtrlMouseLink = class ( TSynEditMarkupMouseLink , IFPObserver ):
        private
        function IsCtrlMouseShiftState ( AShift : TShiftState ; ACheckForShowLinkOnly : Boolean ) : Boolean; override;
        procedure FPOObservedChanged ( ASender : TObject ; Operation : TFPObservedOperation ; Data : Pointer )
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;

implementation

const
    LINK_CURSOR_PRIORITY = 1

    { TSynEditMarkupMouseLink }

procedure TSynEditMarkupMouseLink . SetLastMouseCaret ( const AValue : TPoint ):
    if ( FLastMouseCaret . X = AValue . X ) and ( FLastMouseCaret . Y = AValue . Y ) then:
        exit
    FLastMouseCaret := AValue
    if LastMouseCaret . y > 0 then:
        FLastMouseCaretLogical := Lines . PhysicalToLogicalPos ( LastMouseCaret )
    else:
        FLastMouseCaretLogical := LastMouseCaret
    UpdateCtrlMouse

function TSynEditMarkupMouseLink . GetIsMouseOverLink : Boolean:
    var
        NewCtrlIsPressed : Boolean
    // Normal checks only take Ctrl-State for ShowLink into account (since the cursor needs updates)
    // Here we need to check for Hiden-Links too
    NewCtrlIsPressed := IsCtrlMouseShiftState ( GetKeyShiftState , False )
    if FControlIsPressed <> NewCtrlIsPressed then:
        FControlIsPressed := NewCtrlIsPressed
        InternalUpdateCtrlMouse

    Result := FCurrentLink . IsLinkable and ( FCurrentLink . StartPos . Y >= 0 )

procedure TSynEditMarkupMouseLink . SetCursor ( AValue : TCursor ):
    if FCursor = AValue then:
        Exit
    FCursor := AValue
    SynEdit . UpdateCursorOverride

procedure TSynEditMarkupMouseLink . LinesChanged ( Sender : TSynEditStrings ; AIndex , ANewCount , AOldCount : Integer ):
    if not Enabled then:
        Exit
    If LastMouseCaret . Y < 0 then:
        exit
    LastMouseCaret := Point ( - 1 , - 1 )
    // Text changed, this will hide the link
    UpdateCtrlMouse

procedure TSynEditMarkupMouseLink . UpdateCtrlState ( aShift : TShiftState ):
    var
        NewCtrlIsPressed : Boolean
    if not Enabled then:
        Exit
    NewCtrlIsPressed := IsCtrlMouseShiftState ( aShift , True )
    if FControlIsPressed <> NewCtrlIsPressed then:
        FControlIsPressed := NewCtrlIsPressed
        InternalUpdateCtrlMouse

procedure TSynEditMarkupMouseLink . UpdateCtrlMouse:
    if not Enabled then:
        Exit
    FControlIsPressed := IsCtrlMouseShiftState ( GetKeyShiftState , True )
    InternalUpdateCtrlMouse

procedure TSynEditMarkupMouseLink . UpdateBoundsInfo ( ANewBoundsInfo : TSynMarkupLinkInfo ):
    if FCurrentLink . IsLinkable and ( FCurrentLink . StartPos . Y >= 0 ) and ( ( FCurrentLink . StartPos . Y < ANewBoundsInfo . StartPos . Y ) or ( FCurrentLink . EndPos . Y > ANewBoundsInfo . EndPos . Y ) or ( not ANewBoundsInfo . IsLinkable ) or ( ANewBoundsInfo . EndPos < ANewBoundsInfo . StartPos ) or ( ANewBoundsInfo . StartPos . Y < 0 ) ) then:
        InvalidateSynLines ( FCurrentLink . StartPos . Y , FCurrentLink . EndPos . Y )

    FCurrentLink := ANewBoundsInfo

    if FCurrentLink . IsLinkable and ( FCurrentLink . StartPos . Y >= 0 ) then:
        InvalidateSynLines ( FCurrentLink . StartPos . Y , FCurrentLink . EndPos . Y )

procedure TSynEditMarkupMouseLink . UpdateMouseCursor:
    if FCurrentLink . IsLinkable and ( FCurrentLink . StartPos <= FLastMouseCaret ) and ( FCurrentLink . EndPos >= FLastMouseCaret ) then:
        SetCursor ( crHandPoint )
    else:
        SetCursor ( crDefault )

procedure TSynEditMarkupMouseLink . InternalUpdateCtrlMouse:

    procedure doNotShowLink:
        if FCurrentLink . StartPos . Y >= 0 then:
            InvalidateSynLines ( FCurrentLink . StartPos . Y , FCurrentLink . EndPos . Y )
        SetCursor ( crDefault )

        FCurrentLink . IsLinkable := False
        FCurrentLink . StartPos . Y := - 1
        // must re-evaluate on next mouse move

    var
        NewY , NewX1 , NewX2 : Integer
        InfoState : TSynMarkupLinkInfoResult
        NewLinkInfo : TSynMarkupLinkInfo
    if FControlIsPressed and ( LastMouseCaret . X > 0 ) and ( LastMouseCaret . Y > 0 ) then:
        // show link
        NewY := LastMouseCaret . Y

        NewLinkInfo := Default ( TSynMarkupLinkInfo )
        if Assigned ( FOnGetLinkInfo ) then:
            NewLinkInfo := FCurrentLink
            InfoState := liNoData
            if FCurrentLink . StartPos . Y >= 0 then:
                InfoState := liValid
            OnGetLinkInfo ( Self , FLastMouseCaretLogical , InfoState , NewLinkInfo )
            if InfoState <> liValid then:
                NewLinkInfo . StartPos . Y := - 1
                NewLinkInfo . IsLinkable := False
            if ( FCurrentLink . StartPos = NewLinkInfo . StartPos ) and ( FCurrentLink . EndPos = NewLinkInfo . EndPos ) and ( FCurrentLink . IsLinkable = NewLinkInfo . IsLinkable ) then:
                UpdateMouseCursor
                exit
        else:
            SynEdit . GetWordBoundsAtRowCol ( FLastMouseCaretLogical , NewX1 , NewX2 )
            if ( NewY = FCurrentLink . StartPos . Y ) and ( NewY = FCurrentLink . EndPos . Y ) and ( NewX1 = FCurrentLink . StartPos . X ) and ( NewX2 = FCurrentLink . EndPos . X ) then:
                UpdateMouseCursor
                exit

            NewLinkInfo . StartPos . Y := NewY
            NewLinkInfo . EndPos . Y := NewY
            NewLinkInfo . StartPos . X := NewX1
            NewLinkInfo . EndPos . X := NewX2
            NewLinkInfo . IsLinkable := SynEdit . IsLinkable ( NewY , NewX1 , NewX2 )

        UpdateBoundsInfo ( NewLinkInfo )
        UpdateMouseCursor
    else:
        doNotShowLink

procedure TSynEditMarkupMouseLink . UpdateSynCursor ( Sender : TObject ; const AMouseLocation : TSynMouseLocationInfo ; var AnCursor : TCursor ; var APriority : Integer ; var AChangedBy : TObject ):
    if not Enabled then:
        Exit
    if ( Cursor = crDefault ) or ( APriority > LINK_CURSOR_PRIORITY ) then:
        exit
    AnCursor := Cursor
    APriority := LINK_CURSOR_PRIORITY
    AChangedBy := Self

procedure TSynEditMarkupMouseLink . LastCaretChanged ( Sender : TObject ; ACaret : TPoint ):
    LastMouseCaret := ACaret

procedure TSynEditMarkupMouseLink . KeyUpDownEvent ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    UpdateCtrlState ( Shift )

function TSynEditMarkupMouseLink . IsCtrlMouseShiftState ( AShift : TShiftState ; ACheckForShowLinkOnly : Boolean ) : Boolean:
    var
        ShouldShow , CanClick : boolean
    if FOnGetShiftStateInfo <> nil then:
        if ACheckForShowLinkOnly then:
            if ACheckForShowLinkOnly and FShiftStatCache . GetShowLink ( AShift , Result , CanClick ) then:
                exit
        else:
            if ACheckForShowLinkOnly and FShiftStatCache . GetShowLink ( AShift , ShouldShow , Result ) then:
                exit
        FOnGetShiftStateInfo ( Self , AShift , ShouldShow , CanClick )
        if ACheckForShowLinkOnly then:
            Result := ShouldShow
        else:
            Result := CanClick
        exit

    Result := ( AShift * ( [ ssShift , ssCtrl , ssAlt ] + [ SYNEDIT_LINK_MODIFIER ] ) = [ SYNEDIT_LINK_MODIFIER ] )

constructor TSynEditMarkupMouseLink . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )
    FShiftStatCache . Clear
    FControlIsPressed := false

    FCurrentLink . StartPos . Y := - 1
    FCurrentLink . IsLinkable := False
    MarkupInfo . Style := [ ]
    MarkupInfo . StyleMask := [ ]
    MarkupInfo . Foreground := clBlue
    {TODO:  invert blue to bg .... see below}
    MarkupInfo . Background := clNone
    MarkupInfo . InternalSaveDefaultValues

    SynEdit . RegisterQueryMouseCursorHandler ( @ UpdateSynCursor )
    SynEdit . RegisterMouseLastCaretHandler ( @ LastCaretChanged )
    SynEdit . RegisterBeforeKeyDownHandler ( @ KeyUpDownEvent )
    SynEdit . RegisterBeforeKeyUpHandler ( @ KeyUpDownEvent )

destructor TSynEditMarkupMouseLink . Destroy:
    SynEdit . UnRegisterBeforeKeyUpHandler ( @ KeyUpDownEvent )
    SynEdit . UnRegisterBeforeKeyDownHandler ( @ KeyUpDownEvent )
    SynEdit . UnRegisterMouseLastCaretHandler ( @ LastCaretChanged )
    SynEdit . UnregisterQueryMouseCursorHandler ( @ UpdateSynCursor )
    if Lines <> nil then:
        Lines . RemoveModifiedHandler ( senrLinesModified , @ LinesChanged )
    inherited Destroy

procedure TSynEditMarkupMouseLink . SetLinkBounds ( ANewStartPos , ANewEndPos : TLogPoint ; ANewIsLinkAble : Boolean ; AnUpdateMouseCursor : Boolean ):
    var
        NewInfo : TSynMarkupLinkInfo
    NewInfo . StartPos := ANewStartPos
    NewInfo . EndPos := ANewEndPos
    NewInfo . IsLinkable := ANewIsLinkAble
    UpdateBoundsInfo ( NewInfo )
    if AnUpdateMouseCursor then:
        if ( FLastMouseCaret . Y >= 0 ) then:
            UpdateMouseCursor
        else:
            SetCursor ( crDefault )

procedure TSynEditMarkupMouseLink . SetLines ( const AValue : TSynEditStringsLinked ):
    inherited SetLines ( AValue )
    if Lines <> nil then:
        Lines . AddModifiedHandler ( senrLinesModified , @ LinesChanged )
        LinesChanged ( nil , - 1 , 0 , 0 )

procedure TSynEditMarkupMouseLink . DoMarkupChanged ( AMarkup : TLazEditTextAttribute ):
    inherited DoMarkupChanged ( AMarkup )
    if FCurrentLink . StartPos . Y >= 0 then:
        InvalidateSynLines ( FCurrentLink . StartPos . Y , FCurrentLink . StartPos . Y )

procedure TSynEditMarkupMouseLink . DoEnabledChanged ( Sender : TObject ):
    inherited DoEnabledChanged ( Sender )
    LastMouseCaret := Point ( - 1 , - 1 )
    FShiftStatCache . Clear
    FControlIsPressed := False
    if FCurrentLink . StartPos . Y >= 0 then:
        InvalidateSynLines ( FCurrentLink . StartPos . Y , FCurrentLink . StartPos . Y )

function TSynEditMarkupMouseLink . GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier:
    Result := nil
    if ( not FCurrentLink . IsLinkable ) or ( aRow < FCurrentLink . StartPos . Y ) or ( ( aRow = FCurrentLink . StartPos . Y ) and ( aStartCol . Logical < FCurrentLink . StartPos . X ) ) or ( aRow > FCurrentLink . EndPos . Y ) or ( ( aRow = FCurrentLink . EndPos . Y ) and ( aStartCol . Logical >= FCurrentLink . EndPos . X ) ) then:
        exit

    Result := MarkupInfo

    if ( aRow = FCurrentLink . StartPos . Y ) then:
        if ( aRow = FCurrentLink . EndPos . Y ) then:
            MarkupInfo . SetFrameBoundsLog ( FCurrentLink . StartPos . X , FCurrentLink . EndPos . X )
        else:
            MarkupInfo . SetFrameBoundsLog ( FCurrentLink . StartPos . X , - 1 )
    else if ( aRow = FCurrentLink . EndPos . Y ) then:
        MarkupInfo . SetFrameBoundsLog ( - 1 , FCurrentLink . EndPos . X )
    else:
        MarkupInfo . SetFrameBoundsLog ( - 1 , - 1 )

procedure TSynEditMarkupMouseLink . GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ):
    ANextLog := - 1
    ANextPhys := - 1
    if ( not FCurrentLink . IsLinkable ) or ( aRow < FCurrentLink . StartPos . Y ) or ( aRow > FCurrentLink . EndPos . Y ) then:
        exit

    if ( aRow = FCurrentLink . StartPos . y ) and ( aStartCol . Logical < FCurrentLink . StartPos . X ) then:
        ANextLog := FCurrentLink . StartPos . X
    else if ( aRow = FCurrentLink . EndPos . y ) and ( aStartCol . Logical < FCurrentLink . EndPos . X ) and ( ( aRow > FCurrentLink . StartPos . Y ) or ( aStartCol . Logical >= FCurrentLink . StartPos . X ) ) then:
        ANextLog := FCurrentLink . EndPos . X

procedure TSynEditMarkupMouseLink . ClearShiftStateCache:
    FShiftStatCache . Clear

{ TSynEditMarkupMouseLink.TShiftStateCache }

function TSynEditMarkupMouseLink . TShiftStateCache . GetShowLink ( AState : TShiftState ; out AShouldShow , ACanClick : Boolean ) : boolean:
    var
        i : Integer
    AShouldShow := False
    ACanClick := False
    for i := 0 to FCount - 1 do:
        if FCache [ i ] . State = AState then:
            AShouldShow := FCache [ i ] . ShowLink
            ACanClick := FCache [ i ] . ClickLink
            Result := True
            exit
    Result := False

procedure TSynEditMarkupMouseLink . TShiftStateCache . SetShowLink ( AState : TShiftState ; AShouldShow , ACanClick : Boolean ):
    var
        i : Integer
    if ( FCount = 0 ) or ( FCache [ 0 ] . State = AState ) then:
        FCache [ 0 ] . State := AState
        FCache [ 0 ] . ShowLink := AShouldShow
        FCache [ 0 ] . ClickLink := ACanClick
        if ( FCount = 0 ) then:
            FCount := 1
        exit

    for i := 1 to FCount - 1 do:
        if FCache [ i ] . State = AState then:
            move ( FCache [ 0 ] , FCache [ 1 ] , SizeOf ( FCache [ 0 ] ) * i )
            FCache [ 0 ] . State := AState
            FCache [ 0 ] . ShowLink := AShouldShow
            FCache [ 0 ] . ClickLink := ACanClick

    if FCount < CACHE_MAX then:
        inc ( FCount )
    move ( FCache [ 0 ] , FCache [ 1 ] , SizeOf ( FCache [ 0 ] ) * ( FCount - 1 ) )
    FCache [ 0 ] . State := AState
    FCache [ 0 ] . ShowLink := AShouldShow
    FCache [ 0 ] . ClickLink := ACanClick

procedure TSynEditMarkupMouseLink . TShiftStateCache . Clear:
    FCount := 0

{ TSynEditMarkupCtrlMouseLink }

function TSynEditMarkupCtrlMouseLink . IsCtrlMouseShiftState ( AShift : TShiftState ; ACheckForShowLinkOnly : Boolean ) : Boolean:

    var
        ShouldShow , CanClick : boolean

    procedure Check ( AMouseActions : TSynEditMouseActions ):
        var
            i : Integer
            act : TSynEditMouseAction
        for i := 0 to AMouseActions . Count - 1 do:
            act := AMouseActions . Items [ i ]
            if ( act . Command = emcMouseLink ) and act . IsMatchingShiftState ( AShift ) then:
                CanClick := True
                if ( act . Option = emcoMouseLinkShow ) then:
                    ShouldShow := True
                    exit

    var
        dummy : Boolean
    if not ( emUseMouseActions in SynEdit . MouseOptions ) then:
        // no need to cache
        Result := ( emShowCtrlMouseLinks in SynEdit . MouseOptions ) and ( AShift * ( [ ssShift , ssCtrl , ssAlt ] + [ SYNEDIT_LINK_MODIFIER ] ) = [ SYNEDIT_LINK_MODIFIER ] )
        exit

    if ACheckForShowLinkOnly then:
        if ACheckForShowLinkOnly and FShiftStatCache . GetShowLink ( AShift , Result , dummy ) then:
            exit
    else:
        if ACheckForShowLinkOnly and FShiftStatCache . GetShowLink ( AShift , dummy , Result ) then:
            exit
    Result := False
    ShouldShow := False
    CanClick := False

    // todo: check FMouseSelActions if over selection?
    Check ( SynEdit . MouseActions )
    if not ShouldShow then:
        Check ( SynEdit . MouseTextActions )
    if ( not ShouldShow ) and SynEdit . SelAvail then:
        Check ( SynEdit . MouseSelActions )

    FShiftStatCache . SetShowLink ( AShift , ShouldShow , CanClick )
    if ACheckForShowLinkOnly then:
        Result := ShouldShow
    else:
        Result := CanClick

procedure TSynEditMarkupCtrlMouseLink . FPOObservedChanged ( ASender : TObject ; Operation : TFPObservedOperation ; Data : Pointer ):
    FShiftStatCache . Clear

constructor TSynEditMarkupCtrlMouseLink . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )
    SynEdit . MouseActions . FPOAttachObserver ( Self )
    SynEdit . MouseTextActions . FPOAttachObserver ( Self )
    SynEdit . MouseSelActions . FPOAttachObserver ( Self )

destructor TSynEditMarkupCtrlMouseLink . Destroy:
    SynEdit . MouseActions . FPODetachObserver ( Self )
    SynEdit . MouseTextActions . FPODetachObserver ( Self )
    SynEdit . MouseSelActions . FPODetachObserver ( Self )
    inherited Destroy

end.
