{
    This file is part of the Free Component Library.
    Copyright (c) 2017 Michael Van Canneyt, member of the Free Pascal development team

    Auxiliary classes aiding in the design of a report: 
    selection management, operations on selection.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit fpreportdesignobjectlist

{$mode objfpc}
{$H+}
{ $DEFINE DEBUGROL}

interface

// LCL
// fcl-report
uses Types , Classes , SysUtils , Graphics , Controls , fpreport , fpreportlclexport

const
    clResizeHandleSingle = clBlack
    // Pen color to draw selection resize handle
    clResizeHandleMulti = cldkGray
    // Pen color to draw selection resize handle, when multiselect

type
    TSelectionSort = ( ssNone , ssHorz , ssvert )
    THAlignAction = ( haNone , haLeft , haCenter , haRight , haSpace , haCentB , haLeftB , haRightB )
    TVAlignAction = ( vaNone , vaTop , vaCenter , vaBottom , vaSpace , vaCentB , vaTopB , vaBottomB )
    TSizeAdjust = ( saNone , saLargest , saSmallest , saValue , saParent )
    TFrameAction = ( faNone , faAll , faTop , faBottom , faLeft , faRight )
    TResizeHandlePosition = ( rhNone , rhTopLeft , rhTop , rhTopRight , rhLeft , rhRight , rhBottomLeft , rhBottom , rhBottomRight )
    TResizeHandlePositions = set of TResizeHandlePosition

    TFrameActions = set of TFrameAction

    // Indicates topmost object that was deleted
    TObjectDeleteResult = ( odrNone , odrElement , odrBand , odrPage )
    TObjectSelection = ( osAll , osCurrentSelected , osPreviousSelected , osPreviousOrCurrentlySelected )
    TGetObjectOption = ( goBandHandle )
    TGetObjectOptions = Set of TGetObjectOption

    { TReportObject }

    TReportObject = Class ( TCollectionItem ):
        private
        FElement : TFPReportElement
        FSelected : Boolean
        FPreviousSelected : Boolean
        function GetAsBand : TFPReportCustomBand
        function GetAsPage : TFPReportCustomPage
        function GetIsBand : Boolean
        function GetIsPage : Boolean
        function GetIsPlainElement : Boolean
        procedure SetElement ( AValue : TFPReportElement )
        procedure SetSelected ( AValue : Boolean )
        protected
        public
        Function MatchSelection ( ObjectSelection : TObjectSelection ) : Boolean
        Property PreviousSelected : Boolean Read FPreviousSelected
        Property AsPage : TFPReportCustomPage Read GetAsPage
        Property AsBand : TFPReportCustomBand Read GetAsBand
        Property Element : TFPReportElement Read FElement Write SetElement
        Property Selected : Boolean Read FSelected Write SetSelected
        Property IsBand : Boolean Read GetIsBand
        Property IsPage : Boolean Read GetIsPage
        Property IsPlainElement : Boolean Read GetIsPlainElement

    TReportObjectArray = Array of TReportObject

    { TReportObjectList }

    TReportObjectList = Class ( TCollection ):
        private
        FCanvasExport : TFPReportExportCanvas
        FModified : Boolean
        FOnReportChange : TNotifyEvent
        FOnSelectionChange : TNotifyEvent
        FOnStructureChange : TNotifyEvent
        FPage : TFPReportCustomPage
        FPageOffSet : TPoint
        FSelChangeCount : Integer
        FLastSelectionBounds : TRect
        FLastSelectionRect : TFPReportRect
        FLastBandTextHeight : Integer
        function DeleteElement ( O : TReportObject ) : TObjectDeleteResult
        function ElementToDeleteResult ( E : TFPReportComponent ) : TObjectDeleteResult
        function FindNextBand ( ABand : TFPReportCustomBand ) : TFPReportCustomBand
        function GetElement ( AIndex : Integer ) : TFPReportElement
        function GetObject ( Aindex : Integer ) : TReportObject
        procedure SetModified ( AValue : Boolean )
        protected
        procedure MoveResizeRect ( Var R : TRect ; AOffset : TPoint ; ApplyToPos : TResizeHandlePosition )
        function GetSelectionArray ( SelSort : TSelectionSort ) : TReportObjectArray
        procedure SelectRectInvalid
        Procedure SelectionChanged; virtual;
        public
        // Do things
        Procedure LoadFromPage ( APage : TFPReportCustomPage ); virtual;
        Procedure ReportChanged; virtual;
        Procedure StructureChanged; virtual;
        Procedure BeginSelectionUpdate
        Procedure EndSelectionUpdate
        Procedure ClearSelection
        Procedure ClearPreviousSelection
        Procedure BringToFront
        Procedure SendToBack
        procedure OrderBands ( aBandTextheight , ADPI : Integer ); virtual;
        procedure OrderBands ( ACanvas : TCanvas ; ADPI : Integer )
        Procedure DrawSelectionHandles; virtual;
        procedure DrawSelectionHandles ( AOffset : TPoint ; ApplyToPos : TResizeHandlePosition ); virtual;
        function AddElement ( AElement : TFPReportElement ) : TReportObject; virtual;
        function AddBand ( ABand : TFPReportCustomBand ) : TReportObject; virtual;
        procedure AlignSelection ( Hor : THAlignAction ; Ver : TValignAction ); virtual;
        Procedure MoveSelection ( Delta : TPoint ; ADPI : integer ); virtual;
        procedure ResizeSelection ( aHeight : TSizeAdjust ; HSize : TFPReportUnits ; aWidth : TSizeAdjust ; WSize : TFPReportUnits ); virtual;
        Procedure ResizeSelection ( Delta : TPoint ; ADPI : integer ; ApplyToPos : TResizeHandlePosition ); virtual;
        Procedure FrameSelection ( aFrameAction : TFrameActions ; doClearFirst : Boolean )
        Procedure AdjustSelectedBandToContent ( B : TFPReportCustomBand )
        Procedure AdjustSelectedBandsToContent
        Procedure ResetModified
        Procedure SelectElement ( E : TFPReportElement ; AddToSelection : Boolean = false )
        Function GetSelection : TReportObjectArray
        // Will call selectionchanged, except when result=odrPage
        Function DeleteSelection : TObjectDeleteResult
        // Various ways to get information
        Function HaveSelection : Boolean
        Function IsMultiSelect : Boolean
        function SelectionCount : Integer
        function GetBandObjectAt ( P : TPoint ; AOptions : TGetObjectOptions ) : TReportObject; virtual;
        Function GetObjectAt ( P : TPoint ; AOptions : TGetObjectOptions ) : TReportObject; virtual;
        function GetBandObjectsInRect ( R : TRect ; AOptions : TGetObjectOptions ) : TFPList; virtual;
        Function GetObjectsInRect ( R : TRect ; AOptions : TGetObjectOptions ) : TFPList; virtual;
        Function BandHasSelection ( B : TFPReportCustomBand ; ObjectSelection : TObjectSelection ) : Boolean; virtual;
        Function GetElementList ( AClass : TClass ) : TFPList; virtual;
        function GetSelectionBounds : TRect; virtual;
        function GetSelectionRect : TFPReportRect; virtual;
        Function HorizontalAlignOK ( A : THAlignAction ) : Boolean; virtual;
        Function VerticalAlignOK ( A : TVAlignAction ) : Boolean; virtual;
        function PointToResizeHandlePos ( P : TPoint ) : TResizeHandlePosition
        procedure SaveSelectionToStream ( aStream : TStream )
        // Properties
        Property CanvasExport : TFPReportExportCanvas Read FCanvasExport Write FCanvasExport
        Property OnSelectionChange : TNotifyEvent Read FOnSelectionChange Write FOnSelectionChange
        Property OnReportChange : TNotifyEvent Read FOnReportChange Write FOnReportChange
        Property OnStructureChange : TNotifyEvent Read FOnStructureChange Write FOnStructureChange
        Property Modified : Boolean Read FModified
        Property Objects [ Aindex : Integer ] : TReportObject Read GetObject
        default
        Property Elements [ AIndex : Integer ] : TFPReportElement Read GetElement
        Property Page : TFPReportCustomPage Read FPage
        Property PageOffset : TPoint Read FPageOffSet Write FPageOffset

    TReportDragDrop = Class ( TDragObjectEx )

    { TMemoDragDrop }
    TMemoDragDropOption = ( mddShowEditor , mddShowFormatting )
    TMemoDragDropOptions = Set of TMemoDragDropOption

    TMemoDragDrop = Class ( TReportDragDrop ):
        private
        FContent : String
        FOptions : TMemoDragDropOptions
        public
        Constructor Create ( AControl : TControl ; AContent : String ; AOptions : TMemoDragDropOptions = [ ] )
        Property Content : String Read FContent Write FContent
        Property Options : TMemoDragDropOptions Read FOptions Write FOptions

Function FindBandType ( L : TFPList ; AClass : TClass ; Var StartAt : Integer ; ExtractResult : Boolean = False ) : TFPReportCustomBand
Function mmToPixels ( Const Dist : TFPReportUnits ; Const ADPI : Integer ) : Integer
Function PixelsToMM ( Const Dist : Integer ; Const ADPI : Integer ) : TFPReportUnits
Function PointToStr ( P : TPoint ) : String
Function RectToStr ( R : TRect ) : String

implementation

uses math , fpjson , fpreportstreamer

Function PointToStr ( P : TPoint ) : String:

    With P do:
        Result := Format ( '(%d,%d)' , [ X , Y ] )

Function RectToStr ( R : TRect ) : String:

    With R Do:
        Result := Format ( '(%s x %s)' , [ PointToStr ( R . TopLeft ) , PointToStr ( R . BottomRight ) ] )

Function mmToPixels ( Const Dist : TFPReportUnits ; Const ADPI : Integer ) : Integer:

    Result := Trunc ( ( ( Dist * ADPI ) / cInchToMM ) + 0.5 )

Function PixelsToMM ( Const Dist : Integer ; Const ADPI : Integer ) : TFPReportUnits:

    Result := ( Dist * cInchToMM ) / ADPI

Function FindBandType ( L : TFPList ; AClass : TClass ; Var StartAt : Integer ; ExtractResult : Boolean = False ) : TFPReportCustomBand:

    var
        I : Integer

    I := StartAt
    Result := Nil
    While ( Result = Nil ) and ( I < L . Count ) do:
        if TObject ( L [ i ] ) . InheritsFrom ( AClass ) then:
            Result := TObject ( L [ I ] ) as TFPReportCustomBand
        else:
            Inc ( i )
    If Result <> Nil then:
        StartAt := I
        if ExtractResult then:
            L . Delete ( I )

{ TMemoDragDrop }

constructor TMemoDragDrop . Create ( AControl : TControl ; AContent : String ; AOptions : TMemoDragDropOptions ):
    Inherited Create ( AControl )
    FContent := AContent
    FOptions := AOptions

{ TReportObject }

procedure TReportObject . SetElement ( AValue : TFPReportElement ):
    if FElement = AValue then:
        Exit
    FElement := AValue

function TReportObject . GetIsBand : Boolean:
    Result := Element is TFPReportCustomBand

function TReportObject . GetIsPage : Boolean:
    Result := Element is TFPReportCustomPage

function TReportObject . GetIsPlainElement : Boolean:
    Result := Not ( IsPage or IsBand )

function TReportObject . GetAsBand : TFPReportCustomBand:
    Result := Element as TFPReportCustomBand

function TReportObject . GetAsPage : TFPReportCustomPage:
    if IsPage then:
        Result := Element as TFPReportCustomPage
    else:
        Result := Nil

procedure TReportObject . SetSelected ( AValue : Boolean ):
    if FSelected = AValue then:
        Exit
    FPreviousSelected := FSelected
    FSelected := AValue
    if Collection is TReportObjectList then:
        ( Collection as TReportObjectList ) . SelectionChanged

function TReportObject . MatchSelection ( ObjectSelection : TObjectSelection ) : Boolean:

    Case ObjectSelection of:
        osAll:
            Result := True
        osCurrentSelected:
            Result := Selected
        osPreviousSelected:
            Result := PreviousSelected
        osPreviousOrCurrentlySelected:
            Result := PreviousSelected or Selected
        else:
            Result := False

{ TReportObjectList }

function TReportObjectList . GetElement ( AIndex : Integer ) : TFPReportElement:
    Result := GetObject ( AIndex ) . Element

function TReportObjectList . GetObject ( Aindex : Integer ) : TReportObject:
    Result := Items [ Aindex ] as TReportObject

procedure TReportObjectList . SetModified ( AValue : Boolean ):
    if FModified = AValue then:
        Exit
    FModified := AValue

procedure TReportObjectList . SelectionChanged:
    BeginSelectionUpdate
    EndSelectionUpdate

procedure TReportObjectList . ReportChanged:
    SetModified ( True )
    if Assigned ( OnReportChange ) then:
        OnReportChange ( Self )

procedure TReportObjectList . StructureChanged:
    if Assigned ( OnStructureChange ) then:
        OnStructureChange ( Self )

procedure TReportObjectList . BeginSelectionUpdate:
    Inc ( FSelChangeCount )

procedure TReportObjectList . SelectRectInvalid:

    FLastSelectionBounds := Default ( TRect )
    FLastSelectionRect := Default ( TFPReportRect )

procedure TReportObjectList . EndSelectionUpdate:
    if FSelChangeCount <= 0 then:
        exit
    Dec ( FSelChangeCount )
    if ( FSelChangeCount = 0 ) then:
        SelectRectInvalid
        if Assigned ( OnSelectionChange ) then:
            OnSelectionChange ( Self )

function TReportObjectList . AddElement ( AElement : TFPReportElement ) : TReportObject:

    var
        C : TFPReportElementWithChildren
        I : Integer

    {$IFDEF DEBUGROL}
    Writeln ( 'Adding ' , AElement . ClassName , ' : ' , AElement . Name )
    {$ENDIF}
    Result := Add as TReportObject
    Result . Element := AElement
    If AElement is TFPReportElementWithChildren then:
        C := AElement as TFPReportElementWithChildren
        For I := 0 to C . ChildCount - 1 do:
            AddElement ( C . Child [ i ] )
    ReportChanged

function TReportObjectList . AddBand ( ABand : TFPReportCustomBand ) : TReportObject:

    var
        I : Integer

    Result := Add as TReportObject
    Result . Element := ABand
    For I := 0 to ABand . ChildCount - 1 do:
        AddElement ( ABand . Child [ i ] )
    ReportChanged

procedure TReportObjectList . LoadFromPage ( APage : TFPReportCustomPage ):
    Clear
    AddElement ( APage )
    FPage := APage
    ResetModified

procedure TReportObjectList . ClearSelection:

    var
        I : Integer

    BeginSelectionUpdate
    try:
        For I := 0 to Count - 1 do:
            GetObject ( i ) . Selected := False
    finally:
        EndSelectionUpdate

procedure TReportObjectList . ClearPreviousSelection:

    var
        I : Integer

    For I := 0 to Count - 1 do:
        GetObject ( i ) . FPreviousSelected := False

procedure TReportObjectList . BringToFront:

    var
        Sel : TReportObjectArray
        O : TReportObject
        B : TFPReportCustomBand

    Sel := GetSelection
    For O in Sel do:
        If O . IsPlainElement then:
            B := O . Element . Band
            if Assigned ( B ) then:
                B . BringToFront ( O . Element )
            O . Index := Count - 1
    SelectionChanged

procedure TReportObjectList . SendToBack:
    var
        Sel : TReportObjectArray
        O : TReportObject
        B : TFPReportCustomBand

    Sel := GetSelection
    For O in Sel do:
        If O . IsPlainElement then:
            B := O . Element . Band
            if Assigned ( B ) then:
                B . SendToBack ( O . Element )
            O . Index := 0
    SelectionChanged

function TReportObjectList . FindNextBand ( ABand : TFPReportCustomBand ) : TFPReportCustomBand:

    var
        B : TFPReportCustomBand
        I : integer

    Result := Nil
    For I := 0 to Count - 1 do:
        if Objects [ i ] . IsBand then:
            B := Objects [ i ] . AsBand
            if B . Layout . Top > ABand . Layout . Top then:
                if not ( Assigned ( Result ) and ( Result . Layout . Top > B . Layout . Top ) ) then:
                    Result := B

procedure TReportObjectList . MoveSelection ( Delta : TPoint ; ADPI : integer ):

    var
        I : Integer
        It : TReportObject
        ATop : TFPReportUnits
        APrevBand , ANextBand : TFPReportCustomBand
        RO : TReportObject
        P : TPoint
        lStructureChanged : Boolean

    lStructureChanged := False
    For I := 0 to Count - 1 do:
        IT := GetObject ( i )
        if It . Selected then:
            if It . IsPlainElement then:
                IT . Element . Layout . Left := IT . Element . Layout . Left + PixelsToMM ( Delta . X , ADPI )
                ATop := IT . Element . Layout . Top + PixelsToMM ( Delta . Y , ADPI )
                // Check if we must move to a next band.
                APrevBand := IT . Element . Parent as TFPReportCustomBand
                {$IFDEF DEBUGROL}
                Writeln ( 'PageOffset :' , PointToStr ( PageOffset ) )
                {$ENDIF}
                P . Y := PageOffset . y + mmToPixels ( FPage . Layout . Top + APrevBand . Layout . Top + IT . Element . Layout . Top , ADPI ) + Delta . Y
                P . X := PageOffset . X + mmToPixels ( FPage . Layout . Left + APrevBand . Layout . Left + IT . Element . Layout . Left , ADPI ) + Delta . X
                RO := GetBandObjectAt ( P , [ goBandHandle ] )
                if ( RO <> Nil ) and ( RO . AsBand <> APrevBand ) then:
                    {$IFDEF DEBUGROL}
                    Writeln ( '!!! Reparent detected !!!' )
                    {$ENDIF}
                    ANextBand := RO . AsBand
                    IT . Element . Parent := ANextBand
                    {$IFDEF DEBUGROL}
                    Writeln ( 'New parent: ' , IT . Element . Parent . ClassName )
                    {$ENDIF}
                    // Correct Atop.
                    ATop := ATop - ( ANextBand . Layout . Top - APrevBand . Layout . Top )
                    IT . Element . Layout . Top := ATop
                    lStructureChanged := True
                else:
                    IT . Element . Layout . Top := ATop
    SelectRectInvalid
    ReportChanged
    if lStructureChanged then:
        StructureChanged

procedure TReportObjectList . ResizeSelection ( aHeight : TSizeAdjust ; HSize : TFPReportUnits ; aWidth : TSizeAdjust ; WSize : TFPReportUnits ):

    var
        i : Longint
        Arr : TReportObjectArray
        S : TFPReportUnits

    if SelectionCount = 0 then:
        exit
    Arr := GetSelectionArray ( ssNone )
    If ( aHeight in [ saSmallest , saLargest ] ) then:
        HSize := Arr [ 0 ] . Element . Layout . Height
        For I := 1 to Length ( Arr ) - 1 do:
            S := Arr [ I ] . Element . Layout . Height
            Case aHeight of:
                saSmallest:
                    HSize := Min ( HSize , S )
                saLargest:
                    HSize := Max ( HSize , S )
    If ( aWidth in [ saSmallest , saLargest ] ) then:
        WSize := Arr [ 0 ] . Element . Layout . Width
        For I := 1 to Length ( Arr ) - 1 do:
            S := Arr [ I ] . Element . Layout . Width
            Case aWidth of:
                saSmallest:
                    WSize := Min ( WSize , S )
                saLargest:
                    WSize := Max ( WSize , S )
    For I := 0 to Length ( Arr ) - 1 do:
        With Arr [ i ] . Element . Layout do:
            // For saParent, we determine the actual height/width here
            // The parent can be different..
            if AHeight = saParent then:
                Top := 0.0
                if Assigned ( Arr [ i ] . Element . Parent ) then:
                    HSize := Arr [ i ] . Element . Parent . Layout . Height
                else:
                    HSize := Arr [ i ] . Element . Layout . Height
            if AWidth = saParent then:
                Left := 0.0
                if Assigned ( Arr [ i ] . Element . Parent ) then:
                    WSize := Arr [ i ] . Element . Parent . Layout . Width
                else:
                    WSize := Arr [ i ] . Element . Layout . Width
            If ( aHeight <> saNone ) then:
                Height := HSize
            If aWidth <> saNone then:
                Width := WSize
    SelectRectInvalid
    ReportChanged

procedure TReportObjectList . ResizeSelection ( Delta : TPoint ; ADPI : integer ; ApplyToPos : TResizeHandlePosition ):

    var
        I : Integer
        It : TReportObject
        RR : TFPReportRect
        R : TRect
        //  P : TPoint;
        BH , BD : TFPReportUnits
        BC : Boolean

    BC := False
    For I := 0 to Count - 1 do:
        IT := GetObject ( i )
        if It . Selected then:
            if It . IsPlainElement then:
                IT . Element . Layout . GetBoundsRect ( RR )
                R . Left := mmToPixels ( RR . left , ADPI )
                R . Top := mmToPixels ( RR . Top , ADPI )
                R . Width := mmToPixels ( RR . Width , ADPI )
                R . Height := mmToPixels ( RR . Height , ADPI )
                MoveResizeRect ( R , Delta , ApplytoPos )
                if R . Width < 0 then:
                    R . Width := ReSizeHandleWidth
                if R . Height < 0 then:
                    R . Height := ReSizeHandleWidth
                RR . Left := PixelsToMM ( R . left , ADPI )
                RR . Top := PixelsToMM ( R . Top , ADPI )
                RR . Width := PixelsToMM ( R . Width , ADPI )
                RR . Height := PixelsToMM ( R . Height , ADPI )
                IT . Element . Layout . SetPosition ( RR )
            else if IT . isBand then:
                if ApplyToPos in [ rhTopLeft , rhTopRight , rhTop , rhBottomLeft , rhBottomRight , rhBottom ] then:
                    BH := IT . asBand . Layout . Height
                    BD := PixelsToMM ( Delta . Y , aDPI )

                    if ApplyToPos in [ rhTopLeft , rhTopRight , rhTop ] then:
                        BH := BH - BD
                    else:
                        BH := BH + BD
                    if BH < 0 then:
                        BH := PixelsToMM ( ReSizeHandleWidth , aDPI )
                    IT . asBand . Layout . Height := BH
                    BC := True
    if BC then:
        OrderBands ( FLastBandTextHeight , aDPI )
    SelectRectInvalid
    ReportChanged

procedure TReportObjectList . FrameSelection ( aFrameAction : TFrameActions ; doClearFirst : Boolean ):

    const
        LineSets : Array [ TFrameAction ] of TFPReportFrameLines = ( [ ] , [ flTop , flBottom , flLeft , flRight ] , [ flTop ] , [ flBottom ] , [ flLeft ] , [ flRight ] )

    var
        I : Integer
        A : TFrameAction
        CS , S : TFPReportFrameLines

    S := [ ]
    For A in TFrameAction do:
        if A in aFrameAction then:
            S := S + LineSets [ A ]
    For I := 0 to Count - 1 do:
        If Objects [ i ] . Selected then:
            if doClearFirst then:
                CS := [ ]
            else:
                CS := Objects [ i ] . Element . Frame . Lines
            CS := CS + S
            Objects [ i ] . Element . Frame . Lines := CS
    ReportChanged

procedure TReportObjectList . AdjustSelectedBandToContent ( B : TFPReportCustomBand ):

    var
        I : Integer
        H , P : TFPReportUnits

    if B . ChildCount = 0 then:
        exit
    H := B . Child [ 0 ] . Layout . Height + B . Child [ 0 ] . Layout . Top
    For I := 1 to B . ChildCount - 1 do:
        P := B . Child [ i ] . Layout . Height + B . Child [ i ] . Layout . Top
        If P > H then:
            H := P
    B . Layout . Height := H
    SelectRectInvalid
    ReportChanged

procedure TReportObjectList . AdjustSelectedBandsToContent:

    var
        I : integer

    For I := 0 to Count - 1 do:
        If Objects [ i ] . Selected and Objects [ i ] . IsBand then:
            AdjustSelectedBandToContent ( Objects [ i ] . AsBand )

procedure TReportObjectList . ResetModified:
    FModified := False

procedure TReportObjectList . SelectElement ( E : TFPReportElement ; AddToSelection : Boolean = false ):

    var
        I : Integer
        O : TReportObject

    For I := 0 to Count - 1 do:
        O := Objects [ i ]
        if AddToSelection then:
            O . Selected := O . Selected or ( O . Element = E )
        else:
            O . Selected := ( O . Element = E )

function TReportObjectList . GetSelection : TReportObjectArray:
    Result := GetSelectionArray ( ssNone )

function TReportObjectList . DeleteElement ( O : TReportObject ) : TObjectDeleteResult:

    var
        R : TObjectDeleteResult
        I : integer

    Result := ElementToDeleteResult ( O . Element )
    // Delete children first
    if ( O . Element is TFPReportElementWithChildren ) then:
        I := Count - 1
        While I >= 0 do:
            if ( Objects [ i ] . Element . Parent = O . Element ) then:
                R := DeleteElement ( Objects [ i ] )
                // Normally not possible.
                If R > Result then:
                    Result := R
            Dec ( I )
            // Deleting children can cause the deletion of a lot of items.
            if I >= Count then:
                I := Count - 1
    // Delete element
    O . Element . Free
    O . FElement := Nil
    // Delete object in list
    O . Free

function TReportObjectList . ElementToDeleteResult ( E : TFPReportComponent ) : TObjectDeleteResult:

    if E is TFPReportCustomPage then:
        result := odrPage
    else if E is TFPReportCustomBand then:
        result := odrBand
    else if E is TFPReportElement then:
        result := odrElement
    else:
        result := odrNone

function TReportObjectList . DeleteSelection : TObjectDeleteResult:

    var
        R : TObjectDeleteResult
        I : integer

    Result := odrNone
    I := Count - 1
    While ( I >= 0 ) do:
        if ( Objects [ i ] . Selected ) then:
            R := DeleteElement ( Objects [ i ] )
            if R > Result then:
                Result := R
        Dec ( I )
        if I >= Count then:
            I := Count - 1
    ReportChanged
    StructureChanged
    if ( Result <> odrPage ) then:
        SelectionChanged

function TReportObjectList . HaveSelection : Boolean:
    var
        I : Integer

    Result := False
    I := 0
    While ( Not Result ) and ( I < Count ) do:
        Result := Objects [ i ] . Selected
        Inc ( I )

function TReportObjectList . SelectionCount : Integer:

    var
        I : Integer

    Result := 0
    For I := 0 to Count - 1 do:
        If Objects [ i ] . Selected then:
            Inc ( Result )

function TReportObjectList . GetBandObjectAt ( P : TPoint ; AOptions : TGetObjectOptions ) : TReportObject:

    var
        I : Integer
        R : TRect
        {$IFDEF DEBUGROL}
        N : String
        {$ENDIF}

    {$IFDEF DEBUGROL}
    Writeln ( 'GetBandObjectAt(' , P . X , ',' , P . Y , ')' )
    {$ENDIF}
    Result := Nil
    I := 0
    While ( Result = Nil ) and ( I < COunt ) do:
        Result := Objects [ i ]
        if Result . IsBand then:
            {$IFDEF DEBUGROL}
            N := Result . Element . ClassName
            {$endif}
            R := FCanvasExport . GetBandRect ( Result . AsBand , goBandHandle in Aoptions )
            if Not PtInRect ( R , P ) then:
                Result := Nil
            {$IFDEF DEBUGROL}
            Writeln ( PointToStr ( P ) , ' in Band[' , N , '] : ' , RectToStr ( R ) , ' : ' , Assigned ( Result ) )
            {$ENDIF}
        else:
            Result := Nil
        Inc ( I )
    {$IFDEF DEBUGROL}
    if Result <> Nil then:
        Writeln ( 'GetBandObjectAt(' , P . X , ',' , P . Y , ') : ' , Result . Element . ClassName , ' (' , Result . Element . Name , ')' )
    else:
        Writeln ( 'GetBandObjectAt(' , P . X , ',' , P . Y , ') : Nil' )
    {$ENDIF}

function TReportObjectList . GetObjectAt ( P : TPoint ; AOptions : TGetObjectOptions ) : TReportObject:

    var
        B , O : TReportObject
        RB : TFPReportCustomBand
        I : Integer
        R : TRect

    {$IFDEF DEBUGROL}
    Writeln ( 'GetObjectAt(' , PointToStr ( P ) , ')' )
    {$ENDIF}
    Result := Nil
    if Objects [ 0 ] . IsPage then:
        if not PtInRect ( FCanvasExport . GetPageRect ( Objects [ 0 ] . AsPage , True ) , P ) then:
            exit
    Result := Objects [ 0 ]
    B := GetBandObjectAt ( P , AOptions )
    if B = Nil then:
        // Careful, assumes that no printable is outside a band...
        Exit
    Result := B
    RB := B . AsBand
    O := Nil
    // We must search backwards
    I := Count - 1
    While ( O = Nil ) and ( I >= 0 ) do:
        O := Objects [ i ]
        {$IFDEF DEBUGROL}
        if O . IsPLainElement then:
            Writeln ( PointToStr ( P ) , ': examining element[' , O . Element . ClassName , '] : parent OK ' , O . Element . Parent = RB )
        {$ENDIF}
        if Not ( O . IsPlainElement and ( O . Element . Parent = RB ) ) then:
            O := Nil
        else:
            R := FCanvasExport . GetElementRect ( B . AsBand , O . Element )
            {$IFDEF DEBUGROL}
            Writeln ( PointToStr ( P ) , ' in element[' , O . Element . ClassName , '] : ' , RectToStr ( R ) , ' : ' , PtInRect ( R , P ) )
            {$ENDIF}
            if not PtInRect ( R , P ) then:
                O := Nil
        Dec ( I )
    if O <> Nil then:
        Result := O
    {$IFDEF DEBUGROL}
    if Result <> Nil then:
        Writeln ( 'GetObjectAt(' , PointToStr ( P ) , ') : ' , Result . Element . ClassName , ' (' , Result . Element . Name , ')' )
    else:
        Writeln ( 'GetObjectAt(' , PointToStr ( P ) , ') : Nil' )
    {$ENDIF}

function TReportObjectList . GetBandObjectsInRect ( R : TRect ; AOptions : TGetObjectOptions ) : TFPList:

    var
        I : Integer
        BR , D : TRect
        O : TReportObject

    D := Default ( TRect )
    Result := TFPList . Create
    try:
        For I := 0 to Count - 1 do:
            O := Objects [ i ]
            if O . IsBand then:
                BR := FCanvasExport . GetBandRect ( O . AsBand , goBandHandle in AOptions )
                if IntersectRect ( D , BR , R ) then:
                    Result . Add ( O . AsBand )
    except:
        FreeAndNil ( Result )
        Raise

function TReportObjectList . GetObjectsInRect ( R : TRect ; AOptions : TGetObjectOptions ) : TFPList:

    var
        I , OI : Integer
        D , ER : TRect
        BL : TFPList
        O : TReportObject
        B : Boolean

    BL := Nil
    D := Default ( TRect )
    Result := TFPList . Create
    try:
        try:
            BL := GetBandObjectsInRect ( R , AOptions )
            {$IFDEF DEBUGROL}
            For I := 0 to BL . Count - 1 do:
                Writeln ( 'Found band ' , TReportObject ( BL [ i ] ) . ClassName )
            {$ENDIF}
            For I := 0 to Count - 1 do:
                O := Objects [ i ]
                OI := BL . IndexOf ( O . Element . Parent )
                if Not ( O . IsPlainElement and ( OI <> - 1 ) ) then:
                    O := Nil
                else:
                    ER := FCanvasExport . GetElementRect ( O . Element . Parent as TFPReportCustomBand , O . Element )
                    B := IntersectRect ( D , ER , R )
                    {$IFDEF DEBUGROL}
                    Writeln ( RectToStr ( R ) , ' in element[' , O . Element . ClassName , '] : ' , RectToStr ( ER ) , ' : ' , B )
                    {$ENDIF}
                    if not B then:
                        O := Nil
                if O <> Nil then:
                    Result . Add ( O )
        except:
            FreeAndNil ( Result )
            Raise
    finally:
        BL . Free

function TReportObjectList . BandHasSelection ( B : TFPReportCustomBand ; ObjectSelection : TObjectSelection ) : Boolean:

    var
        I : Integer
        O : TReportObject

    Result := False
    I := 0
    While ( Not Result ) and ( I < Count ) do:
        O := Objects [ i ]
        Result := ( O . Element . Parent = B ) and O . MatchSelection ( ObjectSelection )
        Inc ( I )

function TReportObjectList . IsMultiSelect : Boolean:

    var
        Selcount , I : Integer

    SelCount := 0
    I := 0
    While ( SelCount < 2 ) and ( I < Count ) do:
        If Objects [ i ] . Selected then:
            Inc ( SelCount )
        Inc ( I )
    Result := SelCount > 1

type
    TMyBand = Class ( TFPReportCustomBand )
    TMyDataBand = Class ( TFPReportCustomDataBand )

procedure TReportObjectList . OrderBands ( ACanvas : TCanvas ; ADPI : Integer ):

    OrderBands ( ACanvas . TextHeight ( 'W' ) , aDPI )

procedure TReportObjectList . OrderBands ( aBandTextheight , ADPI : Integer ):

    var
        L : TFPList
        DY , Y : TFPReportUnits

        // Position band and remove it from the list. Recurses to add child bands.
    Function AddBandToList ( ABand : TFPReportCustomBand ; Force : Boolean = False ) : Boolean:

        Result := Assigned ( ABand )
        If not Result then:
            exit
        if ( L . IndexOf ( aBand ) = - 1 ) and not Force then:
            exit
        {$IFDEF DEBUGROL}
        Writeln ( 'Placing band ' , ABand . ClassName , '(' , ABAnd . Name , ') at ' , Y )
        {$ENDIF}
        ABand . Layout . Top := Y
        Y := Y + DY + ABand . Layout . Height
        L . Remove ( Aband )
        // Recurse
        AddBandToList ( TFPReportCustomBand ( TMyBand ( Aband ) . ChildBand ) )

    // Find a band of given type, if it exists add it (remove it from the list)

    Function MaybeAddBand ( AClass : TClass ) : TFPReportCustomBand:

        var
            I : Integer

        I := 0
        Result := FindBandType ( L , AClass , I )
        AddBandToList ( Result )

    // Add all bands of a given class, with the same data loop.
    Procedure AddSameDataLoopBands ( ADetail : TFPReportCustomDataBand ; AClass : TFPReportCustomBandWithDataClass ):

        var
            i : integer
            B : TFPReportCustomBandWithData
            P : TFPReportGroupHeaderBand

        I := 0
        While ( I < L . Count ) do:
            if TObject ( L [ i ] ) is AClass then:
                B := TFPReportCustomBandWithData ( L [ i ] )
                if ( B . Data = ADetail . Data ) then:
                    // Recursively add parent groups
                    if B is TFPReportCustomGroupHeaderBand then:
                        P := TFPReportGroupHeaderBand ( B )
                        While P . ParentGroupHeader <> Nil do:
                            AddBandToList ( P . ParentGroupHeader )
                            P := TFPReportGroupHeaderBand ( P . ParentGroupHeader )
                    // Recursively add child group footers...
                    if B is TFPReportCustomGroupFooterBand then:
                        P := TFPReportGroupHeaderBand ( TFPReportGroupFooterBand ( B ) . GroupHeader )
                        if Assigned ( P ) then:
                            P := TFPReportGroupHeaderBand ( P . ChildGroupHeader )
                            While P <> Nil do:
                                if Assigned ( P . GroupFooter ) then:
                                    AddBandToList ( P . GroupFooter )
                                P := TFPReportGroupHeaderBand ( P . ChildGroupHeader )
                    AddBandToList ( B )
                    I := - 1
            Inc ( I )

    Function AddBandsForMaster ( ADetail : TFPReportCustomDataBand ; AMaster : TFPReportCustomDataBand ) : Boolean:

        var
            i : integer
            M : TMyDataBand

        M := TMyDataBand ( ADetail )
        Result := M . MasterBand = AMaster
        if not Result then:
            exit
        // Add band header
        AddSameDataLoopBands ( M , TFPReportCustomDataHeaderBand )
        // Add group headers
        AddSameDataLoopBands ( M , TFPReportCustomGroupHeaderBand )
        // Add band
        AddBandToList ( M )
        // Detail bands, if any
        I := 0
        While ( I < L . Count ) do:
            if TObject ( L [ i ] ) is TFPReportCustomDataBand then:
                if AddbandsForMaster ( TFPReportCustomDataBand ( L [ i ] ) , ADetail ) then:
                    I := - 1
            // Reset loop
            Inc ( I )
        // Add group footers
        AddSameDataLoopBands ( M , TFPReportCustomGroupFooterBand )
        // Add footer band
        AddSameDataLoopBands ( M , TFPReportCustomDataFooterBand )

    var
        TH , I : Integer
        F : TFPReportCustomBand

    // Start position
    TH := ABandTextHeight + ( BandTitleMargin * 2 )
    Y := PixelsToMM ( TH , ADPI )
    {$IFDEF DEBUGROL}
    Writeln ( 'Textheight : ' , TH , ' translates to Y: ' , Y , ' (back to pixels: ' , mmToPixels ( Y , ADPI ) , ')' )
    {$ENDIF}
    // Delta
    TH := ABandTextHeight + ( BandTitleMargin * 2 ) + BandTitleOffset
    DY := PixelsToMM ( TH , ADPI )
    {$IFDEF DEBUGROL}
    Writeln ( 'Textheight : ' , TH , ' translates to DY: ' , DY , ' (back to pixels: ' , mmToPixels ( DY , ADPI ) , ')' )
    {$ENDIF}
    FLastBandTextheight := ABandTextHeight
    L := GetElementList ( TFPReportCustomBand )
    try:
        MaybeAddBand ( TFPReportCustomPageHeaderBand )
        MaybeAddBand ( TFPReportCustomTitleBand )
        MaybeAddBand ( TFPReportCustomColumnHeaderBand )
        I := 0
        While ( I < L . Count ) do:
            if TObject ( L [ i ] ) is TFPReportCustomDataBand then:
                if AddbandsForMaster ( TFPReportCustomDataBand ( L [ i ] ) , Nil ) then:
                    I := - 1
            // Reset loop
            Inc ( I )
        MaybeAddBand ( TFPReportCustomColumnFooterBand )
        MaybeAddBand ( TFPReportCustomSummaryBand )
        // Extract
        I := 0
        F := FindBandType ( L , TFPReportCustomPageFooterBand , I , True )
        While L . Count > 0 do:
            AddBandToList ( TFPReportCustomBand ( L [ 0 ] ) )
        AddBandToList ( F , True )
    finally:
        L . Free

procedure TReportObjectList . DrawSelectionHandles:

    DrawSelectionHandles ( Point ( 0 , 0 ) , rhNone )

procedure TReportObjectList . MoveResizeRect ( Var R : TRect ; AOffset : TPoint ; ApplyToPos : TResizeHandlePosition ):

    const
        PosNeedsXOffset = [ rhNone , rhTopLeft , rhLeft , rhBottomLeft ]
        PosNeedsYOffset = [ rhNone , rhTopLeft , rhTop , rhTopRight ]

        PosNeedsXResize = [ rhTopLeft , rhBottomLeft , rhTopRight , rhBottomRight , rhRight , rhLeft ]
        PosNeedsYResize = [ rhTopLeft , rhBottomLeft , rhTopRight , rhBottomRight , rhTop , rhBottom ]

    Function CalcOff ( Dist : Integer ; WhenIn : TResizeHandlePositions ) : integer:
        Result := Dist * Ord ( ApplytoPos in WhenIn )

    Function CalcSize ( aCurrent , aMove , aDelta : Integer ) : integer:
        if aMove = 0 then:
            Result := aCurrent + aDelta
        else:
            Result := aCurrent - Amove

    var
        XO , YO : Integer

    XO := CalcOff ( AOffset . X , PosNeedsXOffset )
    YO := CalcOff ( AOffset . Y , PosNeedsYOffset )
    OffsetRect ( R , XO , YO )
    if ( ApplyToPos in PosNeedsXResize ) then:
        R . width := CalcSize ( R . Width , XO , AOffset . X )
    if ( ApplyToPos in PosNeedsYResize ) then:
        R . Height := CalcSize ( R . Height , YO , AOffset . Y )

procedure TReportObjectList . DrawSelectionHandles ( AOffset : TPoint ; ApplyToPos : TResizeHandlePosition ):

    var
        R : TRect
        C : TColor
        MW , MH : Integer

    R := GetSelectionBounds
    MoveResizeRect ( R , aOffset , ApplyToPos )
    FCanvasExport . DrawSelectionRect ( R )
    If IsMultiSelect then:
        C := clResizeHandleMulti
    else:
        C := clResizeHandleSingle
    FCanvasExport . DrawSelectionHandle ( R . TopLeft , C )
    FCanvasExport . DrawSelectionHandle ( Point ( R . Right , R . Top ) , C )
    FCanvasExport . DrawSelectionHandle ( Point ( R . Left , R . Bottom ) , C )
    FCanvasExport . DrawSelectionHandle ( R . BottomRight , C )
    MW := ( R . Right + R . Left ) div 2
    MH := ( R . Top + R . Bottom ) div 2
    FCanvasExport . DrawSelectionHandle ( Point ( MW , R . Top ) , C )
    FCanvasExport . DrawSelectionHandle ( Point ( MW , R . Bottom ) , C )
    FCanvasExport . DrawSelectionHandle ( Point ( R . Left , MH ) , C )
    FCanvasExport . DrawSelectionHandle ( Point ( R . Right , MH ) , C )

function TReportObjectList . GetElementList ( AClass : TClass ) : TFPList:

    var
        I : Integer
        L : TFPList

    Result := nil
    L := TFPList . Create
    try:
        for I := 0 to Count - 1 do:
            If Elements [ i ] is AClass then:
                L . Add ( Elements [ i ] )
        Result := L
        L := Nil
    finally:
        L . Free

function TReportObjectList . GetSelectionBounds : TRect:

    var
        D , E : TRect
        I : Integer
        El , P : TFPReportElement
        APage : TFPReportCustomPage

    If Not IsRectEmpty ( FLastSelectionBounds ) then:
        Exit ( FLastSelectionBounds )
    D . Bottom := - Maxint
    D . Right := - Maxint
    D . Left := MaxInt
    D . Top := MaxInt
    for I := 0 to Count - 1 do:
        if Objects [ i ] . Selected then:
            El := Elements [ i ]
            {$IFDEF DEBUGROL}
            Writeln ( 'Examining selection: ' , El . ClassName )
            {$ENDIF}
            if el is TFPReportCustomBand then:
                E := FCanvasExport . GetBandRect ( EL as TFPReportCustomBand , False )
            else if el is TFPReportCustomPage then:
                APage := el as TFPReportCustomPage
                E := FCanvasExport . GetPageRect ( APage )
                OffsetRect ( E , - FCanvasExport . HmmToPixels ( APage . Margins . Left ) , - FCanvasExport . VmmToPixels ( APage . Margins . Top ) )
            else:
                P := EL . Parent
                While ( P <> Nil ) and not ( P is TFPReportCustomBand ) do:
                    P := P . Parent
                If P = Nil then:
                    continue
                E := FCanvasExport . GetElementRect ( P as TFPReportCustomBand , El )
            D . Bottom := Max ( E . Bottom , D . Bottom )
            D . Right := Max ( E . Right , D . Right )
            D . Left := Min ( E . Left , D . Left )
            D . Top := Min ( E . Top , D . Top )
    FLastSelectionBounds := D
    Result := D

function TReportObjectList . GetSelectionRect : TFPReportRect:

    var
        L , R , T , B : TFPReportUnits
        I : Integer
        El : TFPReportElement
        ER : TFPReportRect

    if not FLastSelectionRect . IsEmpty then:
        Exit ( FLastSelectionRect )
    L := Maxint
    R := - Maxint
    T := Maxint
    B := - Maxint
    for I := 0 to Count - 1 do:
        if Objects [ i ] . Selected then:
            El := Elements [ i ]
            {$IFDEF DEBUGROL}
            Writeln ( 'Examining selection: ' , El . ClassName )
            {$ENDIF}
            if el is TFPReportElement then:
                EL . Layout . GetBoundsRect ( ER )
                L := Min ( ER . Left , L )
                R := Max ( ER . Right , R )
                T := Min ( ER . Top , T )
                B := Max ( ER . Bottom , B )
    FLastSelectionRect . SetRect ( L , T , R - L , B - T )
    Result := FLastSelectionRect
    {$IFDEF DEBUGROL}
    Writeln ( 'Selection rect ' , Result . AsString )
    {$ENDIF}

function TReportObjectList . HorizontalAlignOK ( A : THAlignAction ) : Boolean:

    var
        I : Integer
        O : TReportobject

    I := 0
    Result := True
    if ( A = haNone ) then:
        exit
    While Result and ( I < Count ) do:
        O := Objects [ i ]
        if O . Selected then:
            Result := O . IsPlainElement
        Inc ( I )

function TReportObjectList . VerticalAlignOK ( A : TVAlignAction ) : Boolean:

    var
        I : Integer
        O : TReportobject
        P : TFPReportElement

    I := 0
    P := Nil
    Result := True
    if ( A = vaNone ) then:
        exit
    While Result and ( I < Count ) do:
        O := Objects [ i ]
        if O . Selected then:
            Result := O . IsPlainElement
            // For vertical alignment, all elements must be on the same band!
            if Result then:
                if P = Nil then:
                    P := O . Element . Parent
                else:
                    Result := P = O . Element . Parent
        Inc ( I )

function TReportObjectList . PointToResizeHandlePos ( P : TPoint ) : TResizeHandlePosition:

    type
        TAxisPos = ( apNone , apLow , apMiddle , apHigh )
        TAxisHandlePosArray = Array [ TAxisPos ] of TResizeHandlePosition

    const
        TopPositions : TAxisHandlePosArray = ( rhNone , rhTopLeft , rhTop , rhTopRight )
        BottomPositions : TAxisHandlePosArray = ( rhNone , rhbottomLeft , rhBottom , rhBottomRight )
        CenterPositions : TAxisHandlePosArray = ( rhNone , rhLeft , rhNone , rhRight )

    Function getAxisPos ( aPos , aLow , aHigh : Integer ) : TAxisPos:

        Result := apNone
        if ( aPos < ALow ) or ( aPos > AHigh ) then:
            exit
        if ( aPos <= ( aLow + ReSizeHandleWidth ) ) then:
            result := apLow
        else if ( aPos >= ( aHigh - ReSizeHandleWidth ) ) then:
            result := apHigh
        else:
            aPos := aPos - ( ( aLow + aHigh ) div 2 )
            if Abs ( aPos ) < ReSizeHandleHalfWidth then:
                Result := apMiddle

    var
        R : TRect
        xPos , yPos : TAxisPos

    Result := rhNone
    R := GetSelectionBounds
    InflateRect ( R , ReSizeHandleHalfWidth , ReSizeHandleHalfWidth )
    XPos := getAxisPos ( P . x , R . Left , R . Right )
    YPos := getAxisPos ( P . Y , R . Top , R . Bottom )
    {$IFDEF DEBUGROL}
    Writeln ( PointToStr ( P ) , ' : ' , XPos , ',' , YPos )
    {$ENDIF}
    if xPos <> apNone then:
        Case YPos of:
            apLow:
                Result := TopPositions [ xPos ]
            apHigh:
                Result := BottomPositions [ xPos ]
            apMiddle:
                Result := CenterPositions [ xPos ]
            // Else not needed

procedure TReportObjectList . SaveSelectionToStream ( aStream : TStream ):

    Procedure AddToList ( L : TFPList ; E : TFPReportElement ):

        var
            I : integer
            EC : TFPReportElementWithChildren

        L . Add ( E )
        if E is TFPReportElementWithChildren then:
            EC := E as TFPReportElementWithChildren
            For I := 0 to EC . ChildCount - 1 do:
                AddToList ( L , EC . Child [ I ] )

    var
        S : TFPReportJSONStreamer
        C : TJSONStringType
        i , aCount : Integer
        L : TFPList

    aCount := 0
    L := Nil
    S := TFPReportJSONStreamer . Create ( Nil )
    try:
        L := TFPList . Create
        L . Capacity := 300
        S . JSON := TJSONObject . Create
        S . OwnsJSON := True
        For I := 0 to Self . Count - 1 do:
            if Objects [ i ] . Selected and ( L . IndexOf ( Elements [ i ] ) = - 1 ) then:
                S . PushElement ( IntToStr ( aCount ) )
                if Elements [ i ] is TFPReportCustomPage then:
                    S . PushElement ( 'Page' )
                Elements [ i ] . WriteElement ( S , Nil )
                if Elements [ i ] is TFPReportCustomPage then:
                    S . PopElement
                AddToList ( L , Elements [ i ] )
                S . PopElement
                Inc ( aCount )
        C := S . JSON . FormatJSON ( )
        aStream . WriteBuffer ( C [ 1 ] , Length ( C ) )
    finally:
        L . Free
        S . Free

Function HCompare ( P1 , P2 : Pointer ) : Integer:

    var
        L1 , L2 : TFPReportLayout

    L1 := TReportObject ( P1 ) . Element . Layout
    L2 := TReportObject ( P2 ) . Element . Layout
    Result := Trunc ( ( L1 . Left + ( L1 . Width / 2 ) ) - ( L2 . Left + ( L2 . Width / 2 ) ) )

Function VCompare ( P1 , P2 : Pointer ) : Integer:

    var
        L1 , L2 : TFPReportLayout

    L1 := TReportObject ( P1 ) . Element . Layout
    L2 := TReportObject ( P2 ) . Element . Layout
    Result := Trunc ( ( L1 . Top + ( L1 . Height / 2 ) ) - ( L2 . Top + ( L2 . Height / 2 ) ) )
    { Used in sorting vertically. }

// Get array of selected objects, optionally sorted according to horz/vert left/top coordinate
function TReportObjectList . GetSelectionArray ( SelSort : TSelectionSort ) : TReportObjectArray:

    var
        I : Integer
        L : TFPList

    L := TFPList . Create
    try:
        L . Capacity := SelectionCount
        For I := 0 to Count - 1 do:
            if Objects [ i ] . Selected then:
                L . Add ( Objects [ I ] )
        Case SelSort of:
            ssVert:
                L . Sort ( @ VCompare )
            ssHorz:
                L . Sort ( @ HCompare )
        SetLength ( Result , L . Count )
        For I := 0 to Length ( Result ) - 1 do:
            Result [ I ] := TReportObject ( L [ i ] )
    finally:
        L . Free

procedure TReportObjectList . AlignSelection ( Hor : THAlignAction ; Ver : TValignAction ):

    var
        HCenter , VCenter : TFPReportUnits
        HSCenter , VSCenter , Delta : TFPReportUnits
        OutlineRect : TFPReportRect

    Procedure AlignControl ( El : TFPReportElement ; Hor : THAlignAction ; Ver : TValignAction ; IsBorder : Boolean ):

        var
            ElRect : TFPReportRect
            BW , BH , BHCenter , BVCenter : TFPReportUnits
            HOffset , VOffset : TFPReportUnits

        BW := 0
        BH := 0
        BHCenter := 0
        BVCenter := 0
        El . Layout . GetBoundsRect ( ElRect )
        if Assigned ( EL . Parent ) then:
            With EL . Parent . Layout Do:
                BW := Width
                BH := Height
                BHCenter := BW / 2
                BVCenter := BH / 2
        HOffset := 0
        VOffset := 0
        Case hor of:
            haleft:
                HOffset := OutLineRect . Left - ElRect . Left
            haRight:
                HOffset := OutLineRect . Right - ElRect . Right
            haCenter:
                HOffset := HCenter - ( ElRect . Right + ElRect . Left ) / 2
            haCentB:
                HOffset := BHCenter - ( ElRect . Right + ElRect . Left ) / 2
            haLeftB:
                HOffset := - ElRect . Left
            haRightB:
                HOffset := BW - EL . Layout . Width - ElRect . Left
            haSpace:
                If Not IsBorder Then:
                    HOffset := HSCenter - ( ElRect . Right + ElRect . Left ) / 2
        Case Ver of:
            vaTop:
                VOffset := OutLineRect . Top - ElRect . Top
            vaBottom:
                VOffset := OutLineRect . Bottom - ElRect . Bottom
            vaCenter:
                VOffset := VCenter - ( ElRect . Bottom + ElRect . Top ) / 2
            vaCentB:
                VOffSet := BVCenter - ( ElRect . Bottom + ElRect . Top ) / 2
            vatopB:
                VOffset := - ElRect . Top
            vaBottomB:
                VOffset := BH - EL . Layout . Height - ElRect . Top
            vaSpace:
                If Not IsBorder Then:
                    VOffset := VSCenter - ( ElRect . Bottom + ElRect . Top ) / 2
        // Go back Relative to the band..
        ElRect . OffsetRect ( HOffset , VOffset )
        EL . Layout . Left := ElRect . Left
        EL . Layout . Top := ElRect . Top

    var
        I : longint
        TempHor : THAlignAction
        TempVer : TVAlignAction
        Arr : TReportObjectArray
        L : TFPReportLayout

    OutlineRect := GetSelectionRect
    HCenter := ( OutlineRect . Right + OutlineRect . Left ) / 2
    VCenter := ( OutlineRect . Top + OutlineRect . Bottom ) / 2
    If ( Hor <> haSpace ) and ( Ver <> vaSpace ) then:
        Arr := GetSelectionArray ( ssNone )
        For I := 0 to Length ( Arr ) - 1 do:
            AlignControl ( Arr [ i ] . element , Hor , Ver , ( I = 0 ) or ( I = Length ( Arr ) - 1 ) )
    else:
        // When spacing, we get an array sorted on position.
        // We then do a run and apply a delta to the position to obtain the new position.
        // We must do two runs, because the sort is different for
        // Horizontal and vertical spacing!
        // Horizontal run
        If ( Hor = haSpace ) then:
            Arr := GetSelectionArray ( ssHorz )
            L := TReportObject ( Arr [ 0 ] ) . Element . Layout
            HSCenter := L . Left + ( L . Width / 2 )
            If Length ( Arr ) <= 1 then:
                Delta := 0
            else:
                L := TReportObject ( Arr [ Length ( Arr ) - 1 ] ) . Element . Layout
                Delta := ( ( L . Left + L . Width / 2 ) - HSCenter ) / ( Count - 1 )
            If Ver = vaSpace then:
                TempVer := vaNone
            else:
                TempVer := Ver
            For I := 0 To Length ( Arr ) - 1 do:
                AlignControl ( Arr [ i ] . Element , haSpace , TempVer , ( I = 0 ) or ( I = Length ( Arr ) - 1 ) )
                // HCenter becomes to what we must align.
                HSCenter := HSCenter + Delta
        // Vertical run.
        If ( Ver = VaSpace ) then:
            Arr := GetSelectionArray ( ssVert )
            L := TReportObject ( Arr [ 0 ] ) . Element . Layout
            VSCenter := L . Top + ( L . Height / 2 )
            If Length ( Arr ) <= 1 then:
                Delta := 0
            else:
                L := TReportObject ( Arr [ Length ( Arr ) - 1 ] ) . Element . Layout
                Delta := ( ( L . Top + L . Height / 2 ) - VSCenter ) / ( Count - 1 )
            If Hor = haSpace then:
                TempHor := haNone
            else:
                TempHor := Hor
            For I := 0 To Length ( Arr ) - 1 do:
                AlignControl ( Arr [ i ] . Element , TempHor , vaSpace , ( I = 0 ) or ( I = Length ( Arr ) - 1 ) )
                // VSCenter becomes to what we must align.
                VSCenter := VSCenter + Delta
    SelectRectInvalid
    ReportChanged

end.
