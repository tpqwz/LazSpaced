// Global defines
{$I IPDEFINE.INC}

unit ipHtmlBlockLayout

interface

// LCL
// Must be before Types
// RTL, FCL
// LCL
// TurboPower_ipro
uses LCLIntf , LazLoggerBase , Types , Classes , SysUtils , Graphics , IpUtils , IpHtmlTypes , IpHtmlProp , IpHtmlUtils , IpHtml , IpHtmlNodes

type

    { TIpNodeBlockLayouter }

    TIpNodeBlockLayouter = class ( TIpHtmlBaseLayouter ):
        private
        FBlockOwner : TIpHtmlNodeBlock
        FIpHtml : TIpHtml
        FCanvas : TCanvas
        FSizeOfSpace : TSize
        FSizeOfHyphen : TSize
        FLeftQueue , FRightQueue : TFPList
        FVRemainL , FVRemainR : Integer
        FLIdent , FRIdent : Integer
        FTextWidth , FTotWidth : Integer
        FFirstWord , FLastWord : Integer
        FMaxAscent , FMaxDescent , FMaxHeight : Integer
        FBlockAscent , FBlockDescent , FBlockHeight : Integer
        FCurAscent , FCurDescent , FCurHeight : Integer
        iElem , YYY : Integer
        FBaseOffset : Integer
        FLineBreak , FExpBreak , FCanBreak : Boolean
        FIgnoreHardLF : Boolean
        FTempCenter : Boolean
        FLTrim : Boolean
        FLastBreakpoint : Integer
        FHyphenSpace : Integer
        FSoftLF , FSoftBreak : Boolean
        FAl , FSaveAl : TIpHtmlAlign
        FVAL : TIpHtmlVAlign3
        FWordInfo : PWordList
        FWordInfoSize : Integer
        FClear : ( cNone , cLeft , cRight , cBoth )
        FxySize : TSize
        procedure UpdSpaceHyphenSize ( aProps : TIpHtmlProps )
        procedure UpdPropMetrics ( aProps : TIpHtmlProps )
        // Used by LayoutQueue :
        procedure QueueInit ( const TargetRect : TRect )
        procedure InitMetrics
        function QueueLeadingObjects : Integer
        function TrimTrailingBlanks ( aFirstElem : Integer = 0 ) : Integer
        procedure DoQueueAlign ( const TargetRect : TRect ; aExpLIndent : Integer )
        procedure OutputQueueLine
        procedure DoQueueClear
        procedure ApplyQueueProps ( aCurElem : PIpHtmlElement ; var aPrefor : Boolean )
        procedure DoQueueElemWord ( aCurElem : PIpHtmlElement )
        function DoQueueElemObject ( var aCurElem : PIpHtmlElement ) : boolean
        function DoQueueElemSoftLF ( const W : Integer ) : boolean
        function DoQueueElemHardLF : boolean
        function DoQueueElemClear ( aCurElem : PIpHtmlElement ) : boolean
        procedure DoQueueElemIndentOutdent
        procedure DoQueueElemSoftHyphen
        function CalcVRemain ( aVRemain : integer ; var aIdent : integer ) : integer
        procedure SetWordInfoLength ( NewLength : Integer )
        function NextElemIsSoftLF : Boolean
        // RelocateQueue and LayoutQueue
        procedure RelocateQueue ( dx , dy : Integer )
        procedure LayoutQueue ( TargetRect : TRect )
        {$IFDEF IP_LAZARUS_DBG}
        procedure DumpQueue ( bStart : boolean = true )
        {$ENDIF}
        procedure UpdateCurrent ( Start : Integer ; const CurProps : TIpHtmlProps )
        procedure CalcMinMaxQueueWidth ( var aMin , aMax : Integer )
        // Used by RenderQueue :
        procedure DoRenderFont ( var aCurWord : PIpHtmlElement )
        procedure DoRenderElemWord ( aCurWord : PIpHtmlElement ; aCurTabFocus : TIpHtmlNode )
        procedure RenderQueue
        public
        constructor Create ( AOwner : TIpHtmlNodeCore ); override;
        // Used by TIpHtmlNodeBlock descendants: Layout, CalcMinMaxPropWidth, Render
        destructor Destroy; override;
        procedure Layout ( RenderProps : TIpHtmlProps ; TargetRect : TRect ); override;
        procedure CalcMinMaxPropWidth ( RenderProps : TIpHtmlProps ; var aMin , aMax : Integer ); override;
        procedure Render ( RenderProps : TIpHtmlProps ); override;

    { TIpNodeTableElemLayouter }

    TIpNodeTableElemLayouter = class ( TIpNodeBlockLayouter ):
        private
        FTableElemOwner : TIpHtmlNodeTableHeaderOrCell
        public
        constructor Create ( AOwner : TIpHtmlNodeCore ); override;
        // Methods for TIpHtmlNodeTableHeaderOrCell.
        destructor Destroy; override;
        procedure Layout ( RenderProps : TIpHtmlProps ; TargetRect : TRect ); override;
        procedure CalcMinMaxPropWidth ( RenderProps : TIpHtmlProps ; var aMin , aMax : Integer ); override;
        procedure Render ( RenderProps : TIpHtmlProps ); override;

implementation

function SameDimensions ( const R1 , R2 : TRect ) : Boolean:
    Result := ( ( R1 . Bottom - R1 . Top = R2 . Bottom - R2 . Top ) or ( R1 . Top = R2 . Top ) ) and ( R1 . Right - R1 . Left = R2 . Right - R2 . Left )

function MaxI3 ( const I1 , I2 , I3 : Integer ) : Integer:
    if I2 > I1 then:
        if I3 > I2 then:
            Result := I3
        else:
            Result := I2
    else if I3 > I1 then:
        Result := I3
    else:
        Result := I1

{ TIpHtmlLayouter }

constructor TIpNodeBlockLayouter . Create ( AOwner : TIpHtmlNodeCore ):
    inherited Create ( AOwner )
    FIpHtml := FOwner . Owner
    FBlockOwner := TIpHtmlNodeBlock ( FOwner )
    FElementQueue := TFPList . Create

destructor TIpNodeBlockLayouter . Destroy:
    ClearWordList
    FreeAndNil ( FElementQueue )
    inherited Destroy

procedure TIpNodeBlockLayouter . UpdSpaceHyphenSize ( aProps : TIpHtmlProps ):
    if aProps . PropA . SizeOfSpaceKnown then:
        FSizeOfSpace := aProps . PropA . KnownSizeOfSpace
        FSizeOfHyphen := aProps . PropA . KnownSizeOfHyphen
    else:
        Assert ( aProps . PropA . tmHeight = 0 , 'UpdSpaceHyphenSize: PropA.tmHeight > 0' )
        FCanvas . Font . Name := aProps . FontName
        FCanvas . Font . Size := aProps . FontSize
        FCanvas . Font . Style := aProps . FontStyle
        FCanvas . Font . Quality := FOwner . Owner . FontQuality
        FSizeOfSpace := FCanvas . TextExtent ( ' ' )
        {$IFDEF IP_LAZARUS_DBG}
        if FSizeOfSpace . CX = 0 then:
            DebugLn ( 'TIpHtmlNodeBlock.UpdSpaceHyphenSize Font not found "' , FCanvas . Font . Name , '" Size=' , dbgs ( FCanvas . Font . Size ) )
        {$ENDIF}
        FSizeOfHyphen := FCanvas . TextExtent ( '-' )
        aProps . PropA . SetKnownSizeOfSpace ( FSizeOfSpace )
        aProps . PropA . KnownSizeOfHyphen := FSizeOfHyphen

procedure TIpNodeBlockLayouter . UpdPropMetrics ( aProps : TIpHtmlProps ):
    var
        TextMetrics : TLCLTextMetric
        // TTextMetric;
    // Debug: remove assertions later
    Assert ( aProps . PropA . tmHeight = 0 , 'UpdPropMetrics: PropA.tmHeight > 0' )
    Assert ( FCanvas . Font . Name = aProps . FontName , 'UpdPropMetrics: FCanvas.Font.Name <> aProps.FontName' )
    Assert ( FCanvas . Font . Size = aProps . FontSize , 'UpdPropMetrics: FCanvas.Font.Size <> aProps.FontSize' )
    Assert ( FCanvas . Font . Style = aProps . FontStyle , 'UpdPropMetrics: FCanvas.Font.Style <> aProps.FontStyle' )
    FCanvas . GetTextMetrics ( TextMetrics )
    aProps . PropA . tmAscent := TextMetrics . Ascender
    aProps . PropA . tmDescent := TextMetrics . Descender
    aProps . PropA . tmHeight := TextMetrics . Height

procedure TIpNodeBlockLayouter . Layout ( RenderProps : TIpHtmlProps ; TargetRect : TRect ):
    if EqualRect ( TargetRect , FBlockOwner . PageRect ) then:
        exit

    if FBlockOwner is TIpHtmlNodeBody then:
        RemoveLeadingLFs
    ProcessDuplicateLFs

    if not RenderProps . IsEqualTo ( Props ) then:
        Props . Assign ( RenderProps )
        FOwner . LoadAndApplyCSSProps
        FOwner . SetProps ( Props )
    if FElementQueue . Count = 0 then:
        FOwner . Enqueue
    if SameDimensions ( TargetRect , FBlockOwner . PageRect ) then:
        RelocateQueue ( TargetRect . Left - FBlockOwner . PageRect . Left , TargetRect . Top - FBlockOwner . PageRect . Top )
    else:
        LayoutQueue ( TargetRect )

procedure TIpNodeBlockLayouter . RelocateQueue ( dx , dy : Integer ):
    var
        i : Integer
        CurElem : PIpHtmlElement
        R : TRect
    OffsetRect ( FPageRect , dx , dy )
    for i := 0 to FElementQueue . Count - 1 do:
        CurElem := PIpHtmlElement ( FElementQueue [ i ] )
        R := CurElem ^ . WordRect2
        if R . Bottom <> 0 then:
            OffsetRect ( R , dx , dy )
            SetWordRect ( CurElem , R )

procedure TIpNodeBlockLayouter . QueueInit ( const TargetRect : TRect ):
    FWordInfoSize := 0
    FWordInfo := nil
    YYY := TargetRect . Top
    FLeftQueue := TFPList . Create
    FRightQueue := TFPList . Create
    //FSizeOfSpace := Owner.Target.TextExtent(' ');
    //FSizeOfHyphen := Owner.Target.TextExtent('-');
    FCurProps := nil
    FLIdent := 0
    FRIdent := 0
    FVRemainL := 0
    FVRemainR := 0
    FClear := cNone
    FExpBreak := True
    FTempCenter := False
    FSaveAl := haLeft
    FIgnoreHardLF := False
    FLastBreakpoint := 0
    FPageRect := TargetRect
    FMaxHeight := 0
    FMaxAscent := 0
    FMaxDescent := 0
    FLineBreak := False
    FAl := haLeft
    FVAL := hva3Top
    FCurAscent := 0
    FCurDescent := 0
    FCurHeight := 0

procedure TIpNodeBlockLayouter . InitMetrics:
    var
        TextMetrics : TLCLTextMetric
    FCanvas . GetTextMetrics ( TextMetrics )
    FBlockAscent := TextMetrics . Ascender
    FBlockDescent := TextMetrics . Descender
    FBlockHeight := TextMetrics . Height

function TIpNodeBlockLayouter . QueueLeadingObjects : Integer:
    // Returns the first element index.
    var
        CurObj : TIpHtmlNodeAlignInline
        CurElem : PIpHtmlElement
    Result := 0
    while Result <= FElementQueue . Count - 1 do:
        CurElem := PIpHtmlElement ( FElementQueue [ Result ] )
        case CurElem . ElementType of:
            etObject:
                CurObj := TIpHtmlNodeAlignInline ( CurElem . Owner )
                case CurObj . Align of:
                    hiaLeft:
                        FLeftQueue . Add ( CurElem )
                        Inc ( Result )
                    hiaRight:
                        FRightQueue . Add ( CurElem )
                        Inc ( Result )
                    else:
                        break
            else:
                break

function TIpNodeBlockLayouter . TrimTrailingBlanks ( aFirstElem : Integer ) : Integer:
    // Trim trailing blanks. Returns the last element index.
    var
        CurElem : PIpHtmlElement
    Result := FElementQueue . Count - 1
    repeat:
        if ( Result < aFirstElem ) then:
            Break
        CurElem := PIpHtmlElement ( FElementQueue [ Result ] )
        if ( CurElem . ElementType <> etWord ) or ( CurElem . IsBlank = 0 ) then:
            Break
        Dec ( Result )
    until false

procedure TIpNodeBlockLayouter . DoQueueAlign ( const TargetRect : TRect ; aExpLIndent : Integer ):

    procedure DoQueueAlignSub ( aQueue : TFPList ; aRight : Boolean ):
        var
            CurElem : PIpHtmlElement
            CurObj : TIpHtmlNodeAlignInline
            xLeft , xRight , ySize : Integer
            RectWidth : Integer
        if aRight then:
            xLeft := FVRemainR
        else:
            xLeft := FVRemainL
        if ( aQueue . Count > 0 ) and ( xLeft = 0 ) then:
            while aQueue . Count > 0 do:
                CurElem := aQueue [ 0 ]
                CurObj := TIpHtmlNodeAlignInline ( CurElem . Owner )
                RectWidth := TargetRect . Right - TargetRect . Left
                FxySize := CurObj . GetDim ( RectWidth )
                FTotWidth := RectWidth - FLIdent - FRIdent - FxySize . cx - aExpLIndent
                if FTotWidth < 0 then:
                    break
                if aRight then:
                    xRight := TargetRect . Right - FRIdent
                    xLeft := xRight - FxySize . cx
                    Inc ( FRIdent , FxySize . cx )
                    FVRemainR := MaxI2 ( FVRemainR , FxySize . cy )
                else:
                    xLeft := TargetRect . Left + FLIdent
                    xRight := xLeft + FxySize . cx
                    Inc ( FLIdent , FxySize . cx )
                    FVRemainL := MaxI2 ( FVRemainL , FxySize . cy )
                ySize := FxySize . cy
                SetWordRect ( CurElem , Rect ( xLeft , YYY , xRight , YYY + FxySize . cy ) )
                Assert ( ySize = FxySize . cy , 'TIpNodeBlockLayouter.DoQueueAligned: ySize <> FSize.cy' )
                // Can be removed later.
                aQueue . Delete ( 0 )

    DoQueueAlignSub ( FLeftQueue , False )
    // Left
    DoQueueAlignSub ( FRightQueue , True )
    // Right

procedure TIpNodeBlockLayouter . OutputQueueLine:
    const
        NullRect : TRect = ( Left : 0 ; Top : 0 ; Right : 0 ; Bottom : 0 )
    var
        WDelta , WMod : Integer

    function CalcDelta : Integer:
        // Returns dx
        WDelta := 0
        WMod := 0
        Result := 0
        case FAl of:
            haUnknown:
                // by Juha
                Assert ( False , 'TIpNodeBlockLayouter.OutputQueueLine: Align = Unknown.' )
            haDefault , haLeft:;
            haCenter:
                if FTotWidth >= FTextWidth then:
                    Result := ( FTotWidth - FTextWidth ) div 2
            haRight:
                if FTotWidth >= FTextWidth then:
                    Result := FTotWidth - FTextWidth
            haChar:
                if FTotWidth >= FTextWidth then:
                    Result := ( FTotWidth - FTextWidth ) div 2
            {
      else
        //haJustify :
        if iElem < FElementQueue.Count then begin
          m := iElem - FFirstWord - 2;
          if m > 0 then begin
            WDelta := (FTotWidth - FTextWidth) div m;
            WMod := (FTotWidth - FTextWidth) mod m;
          end;
        end;
        }

    var
        j , dx , ph : Integer
        R : TRect
        CurElem : PIpHtmlElement
        CurWordInfo : PWordInfo
        isRTL : Boolean
        rtlNode : TIpHtmlNodeCORE
    dx := CalcDelta
    ph := FIpHtml . PageHeight
    if ph <> 0 then:
        {if we're printing, adjust line's vertical offset to not straddle a page boundary}
        j := YYY mod ph
        {only do this for 'small' objects, like text lines}
        if ( FMaxAscent + FMaxDescent < 200 ) and ( j + FMaxAscent + FMaxDescent > ph ) then:
            Inc ( YYY , ( ( j + FMaxAscent + FMaxDescent ) - ph ) )

    for j := FFirstWord to FLastWord do:
        CurElem := PIpHtmlElement ( FElementQueue [ j ] )
        CurWordInfo := @ FWordInfo [ j - FFirstWord ]
        if CurWordInfo . Sz . cx <> 0 then:
            R . Left := CurWordInfo . BaseX
            R . Right := R . Left + CurWordInfo . Sz . cx
            case CurWordInfo . VA of:
                hva3Top:
                    R . Top := YYY
                    R . Bottom := YYY + CurWordInfo . Sz . cy
                hva3Middle:
                    R . Top := YYY + ( FMaxHeight - CurWordInfo . Sz . cy ) div 2
                    R . Bottom := R . Top + CurWordInfo . Sz . cy
                hva3Bottom:
                    R . Top := YYY + FMaxHeight - CurWordInfo . Sz . cy
                    R . Bottom := R . Top + CurWordInfo . Sz . cy
                hva3Default , hva3Baseline:
                    if CurWordInfo . CurAsc >= 0 then:
                        R . Top := YYY + FMaxAscent - CurWordInfo . CurAsc
                    else:
                        R . Top := YYY
                    R . Bottom := R . Top + CurWordInfo . Sz . cy
            if WMod <> 0 then:
                OffsetRect ( R , dx + WDelta + 1 , 0 )
                Dec ( WMod )
            else:
                OffsetRect ( R , dx + WDelta , 0 )

            { mirroring for RTL reading }
            isRTL := ( FOwner . Dir = hdRTL )
            if ( CurElem . Owner <> nil ) and ( CurElem . Owner . ParentNode <> nil ) and ( CurElem . Owner . ParentNode is TIpHTMLNodeCORE ) then:
                rtlNode := TIpHtmlNodeCORE ( CurElem . Owner . ParentNode )
                if isRTL and ( rtlNode . Dir = hdLTR ) then:
                    isRTL := false
                else if not isRTL and ( rtlNode . Dir = hdRTL ) then:
                    isRTL := true
            if isRTL then:
                R . SetLocation ( FPageRect . Right - R . Right + FPageRect . Left - 1 , R . Top )

            SetWordRect ( CurElem , R )
        else:
            SetWordRect ( CurElem , NullRect )

    if FTempCenter then:
        FAl := FSaveAl
        FTempCenter := False

procedure TIpNodeBlockLayouter . DoQueueClear:
    case FClear of:
        cLeft:
            if FVRemainL > 0 then:
                Inc ( YYY , FVRemainL )
                FVRemainL := 0
                FLIdent := 0
        cRight:
            if FVRemainR > 0 then:
                Inc ( YYY , FVRemainR )
                FVRemainR := 0
                FRIdent := 0
        cBoth:
            Inc ( YYY , MaxI2 ( FVRemainL , FVRemainR ) )
            FVRemainL := 0
            FVRemainR := 0
            FLIdent := 0
            FRIdent := 0
    FClear := cNone

procedure TIpNodeBlockLayouter . ApplyQueueProps ( aCurElem : PIpHtmlElement ; var aPrefor : Boolean ):
    with aCurElem . Props do:
        if ( FCurProps = nil ) or not AIsEqualTo ( FCurProps ) then:
            UpdSpaceHyphenSize ( aCurElem . Props )
            if PropA . tmHeight = 0 then:
                UpdPropMetrics ( aCurElem . Props )
            FBlockHeight := PropA . tmHeight
            FBlockAscent := PropA . tmAscent
            FBlockDescent := PropA . tmDescent
        if ( FCurProps = nil ) or not BIsEqualTo ( FCurProps ) then:
            FAl := self . Props . Alignment
            // was: FAl := Alignment
            // wp: line was changed to "FAl := self.Props.Alignment" in order
            // to fix horizontal text alignment of table cells (r50145).
            // But with this change, something like "<p align="center"> does not work any more!
            // Alignment within cells still seems to work correctly after user to old code.
            FVAL := VAlignment
            FBaseOffset := FontBaseline
            aPrefor := Preformatted
    FCurProps := aCurElem . Props

procedure TIpNodeBlockLayouter . DoQueueElemWord ( aCurElem : PIpHtmlElement ):
    var
        lAlign : TIpHtmlAlign
        node : TIpHtmlNode
    // wp: added to fix Align of <p> and <div> nodes in <tc>
    if Assigned ( aCurElem . Owner ) then:
        lAlign := FAl
        node := aCurElem . Owner . ParentNode
        while Assigned ( node ) do:
            if ( node is TIpHtmlNodeP ) or ( node is TIpHtmlNodeDIV ) or ( node is TIpHtmlNodeTableHeaderOrCell ) then:
                lAlign := TIpHtmlNodeCore ( node ) . Align
            else:
                break
            if lAlign = haDefault then:
                node := node . ParentNode
            else:
                FAl := lAlign
                break

    FIgnoreHardLF := False
    if FLTrim and ( aCurElem . IsBlank <> 0 ) then:
        FxySize := SizeRec ( 0 , 0 )
    else:
        if aCurElem . IsBlank <> 0 then:
            FxySize . cx := FSizeOfSpace . cx * aCurElem . IsBlank
            FxySize . cy := FSizeOfSpace . cy
            FCanBreak := True
        else:
            if ( aCurElem . SizeProp = FCurProps . PropA ) then:
                FxySize := aCurElem . Size
            else:
                FCanvas . Font . Name := FCurProps . FontName
                FCanvas . Font . Size := FCurProps . FontSize
                FCanvas . Font . Style := FCurProps . FontStyle
                FCanvas . Font . Quality := FOwner . Owner . FontQuality
                aCurElem . Size := FCanvas . TextExtent ( NoBreakToSpace ( aCurElem . AnsiWord ) )
                FxySize := aCurElem . Size
                aCurElem . SizeProp := FCurProps . PropA
        FLTrim := False
        FLineBreak := False
        FExpBreak := False
    FCurAscent := FBlockAscent
    FCurDescent := FBlockDescent
    FCurHeight := FBlockHeight

function TIpNodeBlockLayouter . DoQueueElemObject ( var aCurElem : PIpHtmlElement ) : boolean:

    procedure ObjectVertical ( Ascent , Descent : Integer ):
        FExpBreak := False
        FLTrim := False
        FCurAscent := Ascent
        FCurDescent := Descent

    function ObjectHorizontal : boolean:
        aCurElem := nil
        FCurHeight := 0
        FxySize . cx := 0
        Result := FLTrim
        if Result then:
            Inc ( iElem )

    var
        CurObj : TIpHtmlNodeAlignInline
    FIgnoreHardLF := False
    FCurAscent := 0
    FCurDescent := 0
    FCanBreak := True
    FLineBreak := False
    CurObj := TIpHtmlNodeAlignInline ( aCurElem . Owner )
    FxySize := CurObj . GetDim ( FTotWidth )
    FCurHeight := FxySize . cy
    case Curobj . Align of:
        hiaCenter:
            ObjectVertical ( FMaxAscent , FxySize . cy - FMaxAscent )
            FTempCenter := True
            FSaveAl := FAl
            FAl := haCenter
        hiaTop:
            ObjectVertical ( - 1 , FxySize . cy )
        hiaMiddle:
            ObjectVertical ( FxySize . cy div 2 , FxySize . cy div 2 )
        hiaBottom:
            ObjectVertical ( FxySize . cy , 0 )
        hiaLeft:
            FLeftQueue . Add ( aCurElem )
            if ObjectHorizontal then:
                Exit ( False )
        hiaRight:
            FRightQueue . Add ( aCurElem )
            if ObjectHorizontal then:
                Exit ( False )
    Result := True

function TIpNodeBlockLayouter . DoQueueElemSoftLF ( const W : Integer ) : boolean:
    // Returns FIgnoreHardLF
    var
        PendingLineBreak : Boolean
    if FLineBreak or FExpBreak then:
        FMaxAscent := 0
        FMaxDescent := 0
        PendingLineBreak := False
    else:
        if FMaxAscent = 0 then:
            FMaxAscent := MaxI2 ( FMaxAscent , FBlockAscent )
            FMaxDescent := MaxI2 ( FMaxDescent , FBlockDescent )
        PendingLineBreak := True
    FExpBreak := True
    if FLineBreak then:
        FMaxDescent := 0
    Inc ( iElem )
    FLastWord := iElem - 2
    if PendingLineBreak then:
        FLineBreak := True
    Result := FIgnoreHardLF
    if Result then:
        FxySize . cx := W + 1
        FSoftLF := True

function TIpNodeBlockLayouter . DoQueueElemHardLF : boolean:
    // Returns FIgnoreHardLF
    FExpBreak := True
    if FMaxAscent = 0 then:
        FMaxAscent := MaxI2 ( FMaxAscent , FBlockAscent )
        FMaxDescent := MaxI2 ( FMaxDescent , FBlockDescent )
    if FLineBreak then:
        FMaxDescent := 0
    FLastWord := iElem - 1
    Result := FIgnoreHardLF
    if not Result then:
        if FLineBreak then:
            FMaxAscent := Round ( FMaxAscent * FIpHtml . FactBAParag )
            FMaxDescent := Round ( FMaxDescent * FIpHtml . FactBAParag )
        Inc ( iElem )

function TIpNodeBlockLayouter . DoQueueElemClear ( aCurElem : PIpHtmlElement ) : boolean:
    // Returns FIgnoreHardLF
    FExpBreak := True
    case aCurElem . ElementType of:
        etClearLeft:
            FClear := cLeft
        etClearRight:
            FClear := cRight
        etClearBoth:
            FClear := cBoth
    if FLineBreak then:
        FMaxDescent := 0
    Inc ( iElem )
    FLastWord := iElem - 2
    Result := FIgnoreHardLF

procedure TIpNodeBlockLayouter . DoQueueElemIndentOutdent:
    FCurAscent := 1
    FCurDescent := 0
    FCurHeight := 1
    FxySize := SizeRec ( 0 , 0 )
    FCanBreak := True

procedure TIpNodeBlockLayouter . DoQueueElemSoftHyphen:
    FIgnoreHardLF := False
    FxySize := FSizeOfHyphen
    FxySize . cy := FSizeOfSpace . cy
    FHyphenSpace := FxySize . cx
    FCanBreak := True
    FLTrim := False
    FLineBreak := False
    FExpBreak := False
    FCurAscent := FBlockAscent
    FCurDescent := FBlockDescent
    FCurHeight := FBlockHeight

function TIpNodeBlockLayouter . CalcVRemain ( aVRemain : integer ; var aIdent : integer ) : integer:
    if aVRemain > 0 then:
        if FSoftBreak and ( FTextWidth = 0 ) and ( FMaxAscent + FMaxDescent = 0 ) then:
            Inc ( YYY , aVRemain )
            aVRemain := 0
            aIdent := 0
        else:
            Dec ( aVRemain , FMaxAscent + FMaxDescent )
            if aVRemain <= 0 then:
                aVRemain := 0
                aIdent := 0
    Result := aVRemain

procedure TIpNodeBlockLayouter . SetWordInfoLength ( NewLength : Integer ):
    var
        NewWordInfoSize : Integer
    if ( FWordInfo = nil ) or ( NewLength > FWordInfoSize ) then:
        NewWordInfoSize := ( ( NewLength div 256 ) + 1 ) * 256
        //code below does not check if FWordInfo<>nil
        ReallocMem ( FWordInfo , NewWordInfoSize * sizeof ( TWordInfo ) )
        (*
    NewWordInfo := AllocMem(NewWordInfoSize * sizeof(TWordInfo));
    move(WordInfo^, NewWordInfo^, WordInfoSize);
    Freemem(WordInfo);
    WordInfo := NewWordInfo;
    *)
        FWordInfoSize := NewWordInfoSize

function TIpNodeBlockLayouter . NextElemIsSoftLF : Boolean:
    var
        NextElem : PIpHtmlElement
    Result := False
    if iElem < FElementQueue . Count - 1 then:
        NextElem := PIpHtmlElement ( FElementQueue [ iElem + 1 ] )
        Result := NextElem . ElementType = etSoftLF

{$IFDEF IP_LAZARUS_DBG}
procedure TIpNodeBlockLayouter . DumpQueue ( bStart : boolean = true ):
    var
        i : Integer
        CurElem : PIpHtmlElement
    if bStart then:
        WriteLn ( '<<<<<' )
    else:
        WriteLn ( '>>>>>' )
    for i := 0 to FElementQueue . Count - 1 do:
        CurElem := PIpHtmlElement ( FElementQueue [ i ] )
        if CurElem . Owner <> nil then:
            write ( CurElem . Owner . ClassName , ':' )
        with CurElem . WordRect2 do:
            write ( Left , ':' , Top , ':' , Right , ':' , Bottom , ':' )
        case CurElem . ElementType of:
            etWord:
                Write ( ' wrd:' , CurElem . AnsiWord )
            etObject:
                Write ( ' obj' )
            etSoftLF:
                Write ( ' softlf' )
            etHardLF:
                Write ( ' hardlf' )
            etClearLeft:
                Write ( ' clearleft' )
            etClearRight:
                Write ( ' clearright' )
            etClearBoth:
                Write ( ' clearboth' )
            etIndent:
                Write ( ' indent' )
            etOutdent:
                Write ( ' outdent' )
            etSoftHyphen:
                Write ( ' softhyphen' )
        WriteLn
    if bStart then:
        WriteLn ( '<<<<<' )
    else:
        WriteLn ( '>>>>>' )
{$ENDIF}

procedure TIpNodeBlockLayouter . LayoutQueue ( TargetRect : TRect ):
    var
        WW , X0 , ExpLIndent , RectWidth , i : Integer
        FirstElem , LastElem : Integer
        PendingIndent , PendingOutdent : Integer
        Prefor , NeedProps : Boolean
        CurElem , PropsElem : PIpHtmlElement
        wi : PWordInfo
        lfh : Integer

    procedure InitInner:
        if PendingIndent > PendingOutdent then:
            if ExpLIndent < RectWidth - FLIdent - FRIdent then:
                Inc ( ExpLIndent , ( PendingIndent - PendingOutdent ) * StdIndent )
        else if PendingOutdent > PendingIndent then:
            Dec ( ExpLIndent , ( PendingOutdent - PendingIndent ) * StdIndent )
            if ExpLIndent < 0 then:
                ExpLIndent := 0
        PendingIndent := 0
        PendingOutdent := 0
        DoQueueAlign ( TargetRect , ExpLIndent )
        FTotWidth := RectWidth - FLIdent - FRIdent - ExpLIndent
        FLTrim := FLineBreak or ( FExpBreak and not Prefor ) or ( ExpLIndent > 0 )
        WW := FTotWidth
        // total width we have
        X0 := TargetRect . Left + FLIdent + ExpLIndent
        FTextWidth := 0
        FFirstWord := iElem
        FLastWord := iElem - 1
        FBaseOffset := 0
        FSoftBreak := False
        FHyphenSpace := 0
        lfh := 0

    procedure ContinueRow:
        var
            i : Integer
        if FCanBreak then:
            FLastBreakpoint := iElem
        FMaxAscent := MaxI2 ( FMaxAscent , FCurAscent )
        FMaxDescent := MaxI2 ( FMaxDescent , FCurDescent )
        FMaxHeight := MaxI3 ( FMaxHeight , FCurHeight , FMaxAscent + FMaxDescent )
        // if word fits on line update width and height
        if CurElem . ElementType = etIndent then:
            i := StdIndent
            FxySize . cx := MinI2 ( WW , i - ( ( X0 - TargetRect . Left ) mod i ) )
        Dec ( WW , FxySize . cx )
        Inc ( FTextWidth , FxySize . cx )
        if FHyphenSpace > 0 then:
            for i := 0 to iElem - FFirstWord - 1 do:
                Assert ( i < FWordInfoSize )
                wi := @ FWordInfo [ i ]
                if wi ^ . Hs > 0 then:
                    Inc ( WW , wi ^ . Hs )
                    Dec ( FTextWidth , wi ^ . Hs )
                    Dec ( X0 , wi ^ . Hs )
                    wi ^ . Hs := 0
                    wi ^ . Sz . cx := 0
        SetWordInfoLength ( iElem - FFirstWord + 1 )
        wi := @ FWordInfo [ iElem - FFirstWord ]
        wi ^ . Sz := SizeRec ( FxySize . cx , FCurHeight )
        wi ^ . BaseX := X0
        wi ^ . BOff := FBaseOffset
        wi ^ . CurAsc := FCurAscent + FBaseOffset
        wi ^ . VA := FVAL
        wi ^ . Hs := FHyphenSpace
        FHyphenSpace := 0
        Inc ( X0 , FxySize . cx )
        FLastWord := iElem

    procedure EndRow:
        var
            i : Integer
        if FHyphenSpace > 0 then:
            for i := 0 to iElem - FFirstWord - 2 do:
                wi := @ FWordInfo [ i ]
                if wi ^ . Hs > 0 then:
                    Dec ( FTextWidth , wi ^ . Hs )
                    wi ^ . Hs := 0
                    wi ^ . Sz . cx := 0
        if FCanBreak then:
            FLastBreakpoint := iElem - 1
        if ( FLastWord >= 0 ) and ( FLastWord < FElementQueue . Count ) then:
            CurElem := PIpHtmlElement ( FElementQueue [ FLastWord ] )
            if ( CurElem . ElementType = etWord ) and ( CurElem . IsBlank <> 0 ) then:
                FWordInfo [ FLastWord - FFirstWord ] . Sz . cx := 0
                FLastWord := iElem - 2
        FLineBreak := True
        FSoftBreak := not FSoftLF

    FCanvas := FIpHtml . Target
    if FElementQueue . Count = 0 then:
        Exit
    {$IFDEF IP_LAZARUS_DBG}
    DumpQueue
    {debug}
    {$endif}
    try:
        QueueInit ( TargetRect )
        InitMetrics
        FirstElem := QueueLeadingObjects
        LastElem := TrimTrailingBlanks ( FirstElem )
        DoQueueAlign ( TargetRect , 0 )
        Prefor := False
        ExpLIndent := 0
        PendingIndent := 0
        PendingOutdent := 0
        RectWidth := TargetRect . Right - TargetRect . Left
        iElem := FirstElem
        while iElem <= LastElem do:
            InitInner
            NeedProps := true
            while iElem < FElementQueue . Count do:
                FCanBreak := False
                CurElem := PIpHtmlElement ( FElementQueue [ iElem ] )
                PropsElem := CurElem
                if ( PropsElem . Props = nil ) and NeedProps then:
                    // Props exists only for elements with different attributes compared to previous sibling
                    // -> search previous element with Props
                    i := iElem
                    while ( i >= 0 ) and ( PIpHtmlElement ( FElementQueue [ i ] ) . Props = nil ) do:
                        dec ( i )
                    if i >= 0 then:
                        PropsElem := PIpHtmlElement ( FElementQueue [ i ] )
                if PropsElem . Props <> nil then:
                    ApplyQueueProps ( PropsElem , Prefor )
                    NeedProps := false
                FSoftLF := False
                case CurElem . ElementType of:
                    etWord:
                        DoQueueElemWord ( CurElem )
                    etObject:
                        if not DoQueueElemObject ( CurElem ) then:
                            Break
                    etSoftLF:
                        if not DoQueueElemSoftLF ( WW ) then:
                            if CurElem . LFHeight > 0 then:
                                lfh := CurElem . LFHeight
                            Break
                    etHardLF:
                        if not DoQueueElemHardLF then:
                            if CurElem . LFHeight > 0 then:
                                lfh := CurElem . LFHeight
                            //  raise EIpHtmlException.Create('TIpNodeBlockLayouter.LayoutQueue: FIgnoreHardLF is True after all.')
                            //else
                            Break
                    etClearLeft , etClearRight , etClearBoth:
                        if not DoQueueElemClear ( CurElem ) then:
                            Break
                    etIndent:
                        DoQueueElemIndentOutdent
                        if not NextElemIsSoftLF then:
                            FIgnoreHardLF := True
                        Inc ( PendingIndent )
                        FLTrim := True
                    etOutdent:
                        DoQueueElemIndentOutdent
                        FIgnoreHardLF := False
                        Inc ( PendingOutdent )
                    etSoftHyphen:
                        DoQueueElemSoftHyphen
                FCanBreak := FCanBreak and Assigned ( FCurProps ) and not FCurProps . NoBreak
                if ( FxySize . cx <= WW ) then:
                    ContinueRow
                    Inc ( iElem )
                else:
                    EndRow
                    Break

            if FSoftBreak and ( FLastBreakpoint > 0 ) then:
                FLastWord := FLastBreakpoint
                iElem := FLastBreakpoint + 1
            OutputQueueLine
            if ( not FExpBreak ) and ( FTextWidth = 0 ) and ( FVRemainL = 0 ) and ( FVRemainR = 0 ) then:
                break
            Inc ( YYY , FMaxAscent + FMaxDescent + lfh )

            // Calculate VRemainL and VRemainR
            FVRemainL := CalcVRemain ( FVRemainL , FLIdent )
            FVRemainR := CalcVRemain ( FVRemainR , FRIdent )
            FMaxHeight := 0
            FMaxAscent := 0
            FMaxDescent := 0
            // prepare for next line
            DoQueueClear
        Inc ( YYY , MaxI3 ( FMaxAscent div 2 + FMaxDescent , FVRemainL , FVRemainR ) )
        FVRemainL := 0
        FVRemainR := 0
        FLIdent := 0
        FRIdent := 0
        FMaxDescent := 0

        DoQueueAlign ( TargetRect , ExpLIndent )
        Inc ( YYY , MaxI3 ( FMaxAscent + FMaxDescent , FVRemainL , FVRemainR ) )
        FPageRect . Bottom := YYY
    {clean up}
    finally:
        FLeftQueue . Free
        FRightQueue . Free
        if FWordInfo <> nil then:
            FreeMem ( FWordInfo )
        {$IFDEF IP_LAZARUS_DBG}
        DumpQueue ( false )
    {debug}
    {$endif}

procedure TIpNodeBlockLayouter . UpdateCurrent ( Start : Integer ; const CurProps : TIpHtmlProps ):
    {- update other words that use same properties as the one at Start with their lengths.
  Cuts down on the number of time the font properties need to be changed.}
    var
        i : Integer
        CurElem : PIpHtmlElement
    for i := FElementQueue . Count - 1 downto Start + 1 do:
        CurElem := PIpHtmlElement ( FElementQueue [ i ] )
        if ( CurElem . ElementType = etWord ) and ( CurElem . IsBlank = 0 ) and ( ( CurElem . Props = nil ) or CurElem . Props . AIsEqualTo ( CurProps ) ) and ( CurElem . SizeProp <> CurProps . PropA ) then:
            CurElem . Size := FIpHtml . Target . TextExtent ( NoBreakToSpace ( CurElem . AnsiWord ) )
            if CurElem . AnsiWord = NAnchorChar then:
                CurElem . Size . cx := 1
            CurElem . SizeProp := CurProps . PropA

procedure TIpNodeBlockLayouter . CalcMinMaxQueueWidth ( var aMin , aMax : Integer ):
    var
        CurElem : PIpHtmlElement
        CurProps : TIpHtmlProps
        CurFontName : string
        CurFontSize : Integer
        CurFontStyle : TFontStyles
        i : Integer
        MinW , MaxW , IndentW , TextWidth : Integer
        LIndent , LIndentP : Integer
        LastW , LastElement : Integer
        NoBr : Boolean

    procedure ApplyMinMaxProps:
        var
            Changed : Boolean
        if ( CurProps = nil ) or not CurElem . Props . AIsEqualTo ( CurProps ) then:
            Changed := False
            if ( CurProps = nil ) or ( CurFontName <> CurElem . Props . FontName ) or ( CurFontName = '' ) then:
                CurFontName := CurElem . Props . FontName
                FCanvas . Font . Name := CurFontName
                Changed := True
            if ( CurProps = nil ) or ( CurFontSize <> CurElem . Props . FontSize ) or ( CurFontSize = 0 ) then:
                CurFontSize := CurElem . Props . FontSize
                FCanvas . Font . Size := CurFontSize
                Changed := True
            if ( CurProps = nil ) or ( CurFontStyle <> CurElem . Props . FontStyle ) then:
                CurFontStyle := CurElem . Props . FontStyle
                FCanvas . Font . Style := CurFontStyle
                Changed := True
            UpdSpaceHyphenSize ( CurElem . Props )
            if Changed and ( CurElem . Props . PropA . tmHeight = 0 ) then:
                UpdPropMetrics ( CurElem . Props )

    FCanvas := FIpHtml . Target
    aMin := 0
    aMax := 0
    if FElementQueue . Count = 0 then:
        Exit
    LIndent := 0
    LIndentP := 0
    LastElement := TrimTrailingBlanks
    // Trim trailing blanks
    CurProps := nil
    CurFontName := ''
    CurFontSize := 0
    CurFontStyle := [ ]
    FCanvas . Font . Style := CurFontStyle
    FCanvas . Font . Quality := FOwner . Owner . FontQuality
    FSizeOfSpace := FCanvas . TextExtent ( ' ' )
    FSizeOfHyphen := FCanvas . TextExtent ( '-' )
    i := 0
    NoBr := False
    while i <= LastElement do:
        TextWidth := 0
        IndentW := 0
        LastW := 0
        while ( i <= LastElement ) do:
            MinW := 0
            CurElem := PIpHtmlElement ( FElementQueue [ i ] )
            if CurElem . Props <> nil then:
                ApplyMinMaxProps
                NoBr := CurElem . Props . NoBreak
                CurProps := CurElem . Props
            case CurElem . ElementType of:
                etWord:
                    {determine height and width of word}
                    if CurElem . IsBlank <> 0 then:
                        MaxW := FSizeOfSpace . cx * CurElem . IsBlank
                        MinW := MaxW
                        if NoBr then:
                            MinW := MinW + LastW
                    else:
                        if ( CurElem . SizeProp = CurProps . PropA ) then:
                            MaxW := CurElem . Size . cx
                        else:
                            CurElem . Size := FCanvas . TextExtent ( NoBreakToSpace ( CurElem . AnsiWord ) )
                            if CurElem . AnsiWord = NAnchorChar then:
                                CurElem . Size . cx := 1
                            MaxW := CurElem . Size . cx
                            CurElem . SizeProp := CurProps . PropA
                            UpdateCurrent ( i , CurProps )
                        MinW := MaxW + LastW
                    LastW := MinW
                etObject:
                    TIpHtmlNodeAlignInline ( CurElem . Owner ) . CalcMinMaxWidth ( MinW , MaxW )
                    LastW := 0
                    CurProps := nil
                etSoftLF .. etClearBoth:
                    if TextWidth + IndentW > aMax then:
                        aMax := TextWidth + IndentW
                    TextWidth := 0
                    MinW := 0
                    MaxW := 0
                    Inc ( i )
                    break
                etIndent:
                    Inc ( LIndent )
                    LIndentP := LIndent * StdIndent
                    if LIndentP > IndentW then:
                        IndentW := LIndentP
                    MinW := 0
                    MaxW := 0
                etOutdent:
                    if LIndent > 0 then:
                        Dec ( LIndent )
                        LIndentP := LIndent * StdIndent
                    MinW := 0
                    MaxW := 0
                etSoftHyphen:
                    MaxW := FSizeOfHyphen . cx
                    MinW := MaxW + LastW
            Inc ( MinW , LIndentP )
            if MinW > aMin then:
                aMin := MinW
            Inc ( TextWidth , MaxW )
            Inc ( i )

        aMax := MaxI2 ( aMax , TextWidth + IndentW )

procedure TIpNodeBlockLayouter . CalcMinMaxPropWidth ( RenderProps : TIpHtmlProps ; var aMin , aMax : Integer ):
    if RenderProps . IsEqualTo ( Props ) and ( FBlockMin <> - 1 ) and ( FBlockMax <> - 1 ) then:
        aMin := FBlockMin
        aMax := FBlockMax
        Exit
    Props . Assign ( RenderProps )
    FOwner . LoadAndApplyCSSProps
    FOwner . SetProps ( Props )
    if FElementQueue . Count = 0 then:
        FOwner . Enqueue
    CalcMinMaxQueueWidth ( aMin , aMax )
    FBlockMin := aMin
    FBlockMax := aMax

procedure TIpNodeBlockLayouter . DoRenderFont ( var aCurWord : PIpHtmlElement ):
    FCanvas . Font . BeginUpdate
    // for speedup
    if ( FCurProps = nil ) or not FCurProps . AIsEqualTo ( aCurWord . Props ) then:
        with aCurWord . Props do:
            FCanvas . Font . Name := FontName
            if ScaleFonts then:
                FCanvas . Font . Size := round ( FontSize * Aspect )
            else:
                FCanvas . Font . Size := FontSize
            FCanvas . Font . Style := FontStyle
    if ScaleBitmaps and BWPRinter then:
        FIpHtml . Target . Font . Color := clBlack
    else if ( FCurProps = nil ) or not FCurProps . BIsEqualTo ( aCurWord . Props ) then:
        FCanvas . Font . Color := aCurWord . Props . FontColor
    FIpHtml . Target . Font . Quality := FIpHtml . FontQuality
    FIpHtml . Target . Font . EndUpdate
    FCurProps := aCurWord . Props

procedure TIpNodeBlockLayouter . DoRenderElemWord ( aCurWord : PIpHtmlElement ; aCurTabFocus : TIpHtmlNode ):
    var
        P : TPoint
        R : TRect
        TextStyle : TTextStyle
        isRTL : Boolean
        rtlNode : TIpHtmlNodeCORE
        OldBrushcolor : TColor
        OldFontColor : TColor
        OldFontStyle : TFontStyles
        OldBrushStyle : TBrushStyle
        OldFontQuality : TFontQuality
        wordIsInTable : Boolean

    procedure saveCanvasProperties:
        OldBrushColor := FCanvas . Brush . Color
        OldBrushStyle := FCanvas . Brush . Style
        OldFontColor := FCanvas . Font . Color
        OldFontStyle := FCanvas . Font . Style
        OldFontQuality := FCanvas . Font . Quality

    procedure restoreCanvasProperties:
        FCanvas . Font . Color := OldFontColor
        FCanvas . Brush . Color := OldBrushColor
        FCanvas . Brush . Style := OldBrushStyle
        FCanvas . Font . Style := OldFontStyle
        FCanvas . Font . Quality := OldFontQuality

    P := FIpHtml . PagePtToScreen ( aCurWord . WordRect2 . TopLeft )

    // We don't want clipped lines at the top of the preview
    if ( FIpHtml . RenderDevice = rdPreview ) and ( P . Y < 0 ) and ( FIpHtml . PageViewRect . Top = FIpHtml . PageViewTop ) then:
        exit

    //if (LastOwner <> aCurWord.Owner) then LastPoint := P;
    saveCanvasProperties
    TextStyle := FCanvas . TextStyle
    TextStyle . Clipping := false
    wordIsInTable := ( aCurWord . Owner <> nil ) and ( aCurWord . Owner . ParentNode is TIpHtmlNodeTableHeaderOrCell )
    //debugln(['TIpHtmlNodeBlock.RenderQueue ',aCurWord.AnsiWord]);
    FIpHtml . PageRectToScreen ( aCurWord . WordRect2 , R )
    if aCurWord . IsSelected or FIpHtml . AllSelected then:
        FCanvas . Font . Color := clHighlightText
        FCanvas . brush . Style := bsSolid
        FCanvas . brush . Color := clHighLight
        FCanvas . FillRect ( R )
        FCanvas . brush . Style := bsSolid
    else if not wordIsInTable and ( FCurProps . BgColor <> clNone ) then:
        {$IFDEF DisableWordBGColor}
        FCanvas . Brush . Style := bsClear ; {$ELSE} FCanvas . brush . Style := bsSolid ; FCanvas . brush . Color := FCurProps . BgColor ; TextStyle . Opaque := True
        {$ENDIF}
    else:
        TextStyle . Opaque := False
        FCanvas . Brush . Style := bsClear

    isRTL := ( FOwner . Dir = hdRTL )
    if ( aCurWord . Owner . ParentNode <> nil ) and ( aCurWord . Owner . ParentNode is TIpHTMLNodeCORE ) then:
        rtlNode := TIpHtmlNodeCORE ( aCurWord . Owner . ParentNode )
        if isRTL and ( rtlNode . Dir = hdLTR ) then:
            isRTL := false
        else if not isRTL and ( rtlNode . Dir = hdRTL ) then:
            isRTL := true
    TextStyle . RightToLeft := isRTL

    if aCurWord . Owner . ParentNode = aCurTabFocus then:
        FCanvas . DrawFocusRect ( R )
    if FCanvas . Font . Color = clNone then:
        FCanvas . Font . Color := clBlack
    FCanvas . Font . Quality := FOwner . Owner . FontQuality
    if aCurWord . AnsiWord <> NAnchorChar then:
        FCanvas . TextRect ( R , P . x , P . y , NoBreakToSpace ( aCurWord . AnsiWord ) , TextStyle )
    RestoreCanvasProperties

    FIpHtml . AddRect ( aCurWord . WordRect2 , aCurWord , FBlockOwner )

procedure TIpNodeBlockLayouter . RenderQueue:
    var
        CurWord : PIpHtmlElement
        CurTabFocus : TIpHtmlNode
        i : Integer
        R : TRect
        P : TPoint
        L0 : Boolean
        isVisible : Boolean
    L0 := FBlockOwner . Level0
    FCurProps := nil
    FCanvas := FIpHtml . Target
    // to draw focus rect
    i := FIpHtml . TabList . Index
    if ( FIpHtml . TabList . Count > 0 ) and ( i <> - 1 ) then:
        CurTabFocus := TIpHtmlNode ( FIpHtml . TabList [ i ] )
    else:
        CurTabFocus := nil

    for i := 0 to pred ( FElementQueue . Count ) do:
        CurWord := PIpHtmlElement ( FElementQueue [ i ] )
        if ( CurWord . Props <> nil ) and ( CurWord . Props <> FCurProps ) then:
            DoRenderFont ( CurWord )

            {$IFDEF IP_LAZARUS_DBG}
            //DumpTIpHtmlProps(FCurProps);
            {$endif}
        //debugln(['TIpHtmlNodeBlock.RenderQueue ',i,' ',IntersectRect(R, CurWord.WordRect2, Owner.PageViewRect),' CurWord.WordRect2=',dbgs(CurWord.WordRect2),' Owner.PageViewRect=',dbgs(Owner.PageViewRect)]);

        isVisible := ( CurWord . WordRect2 . Top < FIpHtml . PageViewBottom )
        // Make sure that the printer does not duplicate clipped lines.
        if FIpHtml . RenderDevice = rdPrinter then:
            isVisible := isVisible and ( CurWord . WordRect2 . Top >= FIpHtml . PageViewTop )
        isVisible := ( isVisible or ( CurWord . ElementType = etObject ) ) and IntersectRect ( R , CurWord . WordRect2 , FIpHtml . PageViewRect )

        if isVisible then:
            case CurWord . ElementType of:
                etWord:
                    DoRenderElemWord ( CurWord , CurTabFocus )
                etObject:
                    TIpHtmlNodeAlignInline ( CurWord . Owner ) . Draw ( FBlockOwner )
                    //Owner.AddRect(CurWord.WordRect2, CurWord, Self);
                    FCurProps := nil
                etSoftHyphen:
                    P := FIpHtml . PagePtToScreen ( CurWord . WordRect2 . TopLeft )
                    FCanvas . Brush . Style := bsClear
                    FCanvas . TextOut ( P . x , P . y , '-' )
                    FIpHtml . AddRect ( CurWord . WordRect2 , CurWord , FBlockOwner )
        else:
            case CurWord . ElementType of:
                etWord , etObject , etSoftHyphen:
                    if ( CurWord . WordRect2 . Bottom <> 0 ) and ( CurWord . WordRect2 . Top > FIpHtml . PageViewRect . Bottom ) and L0 then:
                        break

procedure TIpNodeBlockLayouter . Render ( RenderProps : TIpHtmlProps ):
    if FOwner . Owner . NeedResize and ( not RenderProps . IsEqualTo ( Props ) ) then:
        Props . Assign ( RenderProps )
        FOwner . LoadAndApplyCSSProps
        FOwner . SetProps ( Props )
    if FElementQueue . Count = 0 then:
        FOwner . Enqueue
    RenderQueue

{ TIpNodeTableElemLayouter }

constructor TIpNodeTableElemLayouter . Create ( AOwner : TIpHtmlNodeCore ):
    inherited Create ( AOwner )
    FTableElemOwner := TIpHtmlNodeTableHeaderOrCell ( FOwner )

destructor TIpNodeTableElemLayouter . Destroy:
    inherited Destroy

procedure GetAlignment ( ANode : TIpHtmlNode ; AProps : TIpHtmlProps ; var Done : Boolean ):
    if ( ANode is TIpHtmlNodeSpan ) then:
        if ( ANode as TIpHtmlNodeSpan ) . Align <> haDefault then:
            AProps . Alignment := ( ANode as TIpHtmlNodeSpan ) . Align
            Done := true
    else if ( ANode is TIpHtmlNodeTableHeaderOrCell ) then:
        if ( ANode as TIpHtmlNodeTableHeaderOrCell ) . Align <> haDefault then:
            AProps . Alignment := ( ANode as TIpHtmlNodeTableHeaderOrCell ) . Align
            Done := true

procedure TIpNodeTableElemLayouter . Layout ( RenderProps : TIpHtmlProps ; TargetRect : TRect ):
    Props . Assign ( RenderProps )

    IterateParents ( @ GetAlignment )
    if ( Props . Alignment = haDefault ) then:
        if ( FOwner is TIpHtmlNodeTD ) then:
            Props . Alignment := haLeft
        else if ( FOwner is TIpHtmlNodeTH ) then:
            Props . Alignment := haCenter

    {
  if FTableElemOwner.Align <> haDefault then
    Props.Alignment := FTableElemOwner.Align
  else
    if FOwner is TIpHtmlNodeTH then
      Props.Alignment := haCenter;
 }

    if FOwner is TIpHtmlNodeTH then:
        Props . FontStyle := Props . FontStyle + [ fsBold ]

    if FTableElemOwner . NoWrap then:
        Props . NoBreak := True

    case FTableElemOwner . VAlign of:
        hva3Default:;
        else:
            Props . VAlignment := FTableElemOwner . VAlign

    if FTableElemOwner . BgColor <> clNone then:
        Props . BgColor := FTableElemOwner . BgColor

    inherited Layout ( Props , TargetRect )

procedure TIpNodeTableElemLayouter . CalcMinMaxPropWidth ( RenderProps : TIpHtmlProps ; var aMin , aMax : Integer ):
    var
        TmpBGColor , TmpFontColor : TColor
    TmpBGColor := Props . BgColor
    TmpFontColor := Props . FontColor
    Props . Assign ( RenderProps )
    Props . BgColor := TmpBGColor
    Props . FontColor := TmpFontColor
    Props . Alignment := FTableElemOwner . Align
    if FOwner is TIpHtmlNodeTH then:
        Props . FontStyle := Props . FontStyle + [ fsBold ]
    Props . VAlignment := FTableElemOwner . VAlign
    if FTableElemOwner . NoWrap then:
        Props . NoBreak := True
    inherited CalcMinMaxPropWidth ( Props , aMin , aMax )
    if FTableElemOwner . NoWrap then:
        aMin := aMax

procedure TIpNodeTableElemLayouter . Render ( RenderProps : TIpHtmlProps ):
    var
        R : TRect
    if FOwner . Owner . NeedResize then:
        Props . Assign ( RenderProps )
        Props . DelayCache := True
        FOwner . LoadAndApplyCSSProps
        //DebugLn('td :', IntToStr(Integer(Props.Alignment)));
        if FTableElemOwner . BgColor <> clNone then:
            Props . BgColor := FTableElemOwner . BgColor
        if FTableElemOwner . Align <> haDefault then:
            Props . Alignment := FTableElemOwner . Align
        else if Props . Alignment = haDefault then:
            if FOwner is TIpHtmlNodeTH then:
                Props . Alignment := haCenter
            else:
                Props . Alignment := haLeft
        if FOwner is TIpHtmlNodeTH then:
            Props . FontStyle := Props . FontStyle + [ fsBold ]
        Props . VAlignment := FTableElemOwner . VAlign
        if FTableElemOwner . NoWrap then:
            Props . NoBreak := True
    {$IFDEF IP_LAZARUS_DBG}
    DebugBox ( Owner . Target , PadRect , clYellow , True )
    {$ENDIF}
    if FOwner . PageRectToScreen ( FTableElemOwner . PadRect , R ) then:
        if ( Props . BgColor <> clNone ) then:
            FIpHtml . Target . Brush . Color := Props . BGColor
            FIpHtml . Target . FillRect ( R )
        else:
            FIpHtml . Target . Brush . Style := bsClear
    if FOwner . Owner . NeedResize then:
        Props . DelayCache := False
    inherited Render ( Props )

initialization
BlockLayouterClass := TIpNodeBlockLayouter
TableElemLayouterClass := TIpNodeTableElemLayouter

end.
