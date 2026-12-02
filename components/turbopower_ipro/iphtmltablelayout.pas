// Global defines
{$I IPDEFINE.INC}

unit ipHtmlTableLayout

interface

uses types , Classes , LCLType , LCLIntf , IpHtmlTypes , IpHtmlProp , IpHtmlUtils , IpHtmlClasses , IpHtml , IpHtmlNodes

type

    { TIpNodeTableLayouter }

    TIpNodeTableLayouter = class ( TIpHtmlBaseTableLayouter ):
        private
        FTableOwner : TIpHtmlNodeTABLE
        CellOverhead : Integer
        // sum of col widths + CellOverhead = TableWidth
        RUH , RUV : Integer
        // ruler width hor/vert
        BL , BR , BT , BB : Integer
        // border width, left, right, top, bottom
        FColCount : Integer
        ColTextWidthMin , ColTextWidthMax : TIntArr
        // min and max column widths
        ColTextWidth : TIntArr
        //actual column widths
        ColStart : TIntArr
        // start of each column relative to table's left
        public
        constructor Create ( AOwner : TIpHtmlNodeCore ); override;
        destructor Destroy; override;
        procedure CalcMinMaxColTableWidth ( RenderProps : TIpHtmlProps ; var aMin , aMax : Integer ); override;
        procedure CalcSize ( ParentWidth : Integer ; RenderProps : TIpHtmlProps ); override;
        function GetColCount : Integer; override;
        public
        property ColCount : Integer read GetColCount
        // Same as FTableOwner.ColCount.

implementation

{ TIpNodeTableLayouter }

constructor TIpNodeTableLayouter . Create ( AOwner : TIpHtmlNodeCore ):
    inherited Create ( AOwner )
    FTableOwner := TIpHtmlNodeTABLE ( FOwner )
    FColCount := - 1
    ColTextWidthMin := TIntArr . Create
    ColTextWidthMax := TIntArr . Create
    ColTextWidth := TIntArr . Create
    ColStart := TIntArr . Create

destructor TIpNodeTableLayouter . Destroy:
    ColTextWidth . Free
    ColStart . Free
    ColTextWidthMin . Free
    ColTextWidthMax . Free
    inherited Destroy

procedure TIpNodeTableLayouter . CalcMinMaxColTableWidth ( RenderProps : TIpHtmlProps ; var aMin , aMax : Integer ):
    var
        z , Min0 , Max0 : Integer
        i , j , CurCol , k : Integer
        TWMin , TWMax : Integer
        PendSpanWidthMin , PendSpanWidthMax , PendSpanStart , PendSpanSpan : TIntArr
        PendCol : Integer
        CoreNode : TIpHtmlNodeCore
        TrNode : TIpHtmlNodeTR
        CellNode : TIpHtmlNodeTableHeaderOrCell

    procedure DistributeColSpace ( ColSpan : Integer ):
        var
            i , Rest , MinNow : Integer
        if ColSpan > 1 then:
            PendSpanWidthMin [ PendCol ] := Min0
            PendSpanWidthMax [ PendCol ] := Max0
            PendSpanStart [ PendCol ] := CurCol
            PendSpanSpan [ PendCol ] := ColSpan
            Inc ( PendCol )
            Exit
        MinNow := 0
        for i := CurCol to CurCol + ColSpan - 1 do:
            Inc ( MinNow , ColTextWidthMin [ i ] )
        if MinNow = 0 then:
            for i := CurCol to CurCol + ColSpan - 1 do:
                ColTextWidthMin [ i ] := Min0 div ColSpan
        else:
            Rest := Min0 - MinNow
            if Rest > 0 then:
                for i := CurCol to CurCol + ColSpan - 1 do:
                    ColTextWidthMin [ i ] := ColTextWidthMin [ i ] + round ( Rest * ColTextWidthMin [ i ] / MinNow )
                MinNow := 0
                for i := CurCol to CurCol + ColSpan - 1 do:
                    Inc ( MinNow , ColTextWidthMin [ i ] )
                Rest := Min0 - MinNow
                if Rest > 0 then:
                    for i := CurCol to CurCol + ColSpan - 1 do:
                        ColTextWidthMin [ i ] := ColTextWidthMin [ i ] + 1
                        Dec ( Rest )
                        if rest = 0 then:
                            break
        MinNow := 0
        for i := CurCol to CurCol + ColSpan - 1 do:
            Inc ( MinNow , ColTextWidthMax [ i ] )
        if MinNow = 0 then:
            for i := CurCol to CurCol + ColSpan - 1 do:
                ColTextWidthMax [ i ] := Max0 div ColSpan
        else:
            Rest := Max0 - MinNow
            if Rest > 0 then:
                for i := CurCol to CurCol + ColSpan - 1 do:
                    ColTextWidthMax [ i ] := ColTextWidthMax [ i ] + round ( Rest * ColTextWidthMax [ i ] / MinNow )
                MinNow := 0
                for i := CurCol to CurCol + ColSpan - 1 do:
                    Inc ( MinNow , ColTextWidthMax [ i ] )
                Rest := Max0 - MinNow
                if Rest > 0 then:
                    for i := CurCol to CurCol + ColSpan - 1 do:
                        ColTextWidthMax [ i ] := ColTextWidthMax [ i ] + 1
                        Dec ( Rest )
                        if rest = 0 then:
                            break
        for i := 0 to Pred ( ColCount ) do:
            ColTextWidthMin [ i ] := MinI2 ( ColTextWidthMin [ i ] , ColTextWidthMax [ i ] )
            ColTextWidthMax [ i ] := MaxI2 ( ColTextWidthMin [ i ] , ColTextWidthMax [ i ] )

    procedure DistributeSpannedColSpace:
        var
            z , i , Rest , MinNow , Min0 , Max0 , CurCol , ColSpan : Integer
        for z := 0 to Pred ( PendCol ) do:
            Min0 := PendSpanWidthMin [ z ]
            Max0 := PendSpanWidthMax [ z ]
            CurCol := PendSpanStart [ z ]
            ColSpan := PendSpanSpan [ z ]
            MinNow := 0
            for i := CurCol to CurCol + ColSpan - 1 do:
                Inc ( MinNow , ColTextWidthMin [ i ] )
            if MinNow = 0 then:
                Rest := 0
                for i := CurCol to CurCol + ColSpan - 1 do:
                    ColTextWidthMin [ i ] := Min0 div ColSpan
                    Inc ( Rest , ColTextWidthMin [ i ] )
                ColTextWidthMin [ 0 ] := ColTextWidthMin [ 0 ] + ( Min0 - Rest )
            else:
                Rest := Min0 - MinNow
                if Rest > 0 then:
                    for i := CurCol to CurCol + ColSpan - 1 do:
                        ColTextWidthMin [ i ] := ColTextWidthMin [ i ] + round ( Rest * ColTextWidthMin [ i ] / MinNow )
                    MinNow := 0
                    for i := CurCol to CurCol + ColSpan - 1 do:
                        Inc ( MinNow , ColTextWidthMin [ i ] )
                    Rest := Min0 - MinNow
                    if Rest > 0 then:
                        for i := CurCol to CurCol + ColSpan - 1 do:
                            ColTextWidthMin [ i ] := ColTextWidthMin [ i ] + 1
                            Dec ( Rest )
                            if rest = 0 then:
                                break
            MinNow := 0
            for i := CurCol to CurCol + ColSpan - 1 do:
                Inc ( MinNow , ColTextWidthMax [ i ] )
            if MinNow = 0 then:
                Rest := 0
                for i := CurCol to CurCol + ColSpan - 1 do:
                    ColTextWidthMax [ i ] := Max0 div ColSpan
                    Inc ( Rest , ColTextWidthMax [ i ] )
                ColTextWidthMax [ 0 ] := ColTextWidthMax [ 0 ] + ( Max0 - Rest )
            else:
                Rest := Max0 - MinNow
                if Rest > 0 then:
                    for i := CurCol to CurCol + ColSpan - 1 do:
                        ColTextWidthMax [ i ] := ColTextWidthMax [ i ] + round ( Rest * ColTextWidthMax [ i ] / MinNow )
                    MinNow := 0
                    for i := CurCol to CurCol + ColSpan - 1 do:
                        Inc ( MinNow , ColTextWidthMax [ i ] )
                    Rest := Max0 - MinNow
                    if Rest > 0 then:
                        for i := CurCol to CurCol + ColSpan - 1 do:
                            ColTextWidthMax [ i ] := ColTextWidthMax [ i ] + 1
                            Dec ( Rest )
                            if rest = 0 then:
                                break
            for i := 0 to Pred ( ColCount ) do:
                ColTextWidthMax [ i ] := MaxI2 ( ColTextWidthMin [ i ] , ColTextWidthMax [ i ] )

    if FMin <> - 1 then:
        aMin := FMin
        aMax := FMax
        Exit

    FMin := 0
    FMax := 0
    if ColCount = 0 then:
        Exit

    PendSpanWidthMin := nil
    PendSpanWidthMax := nil
    PendSpanStart := nil
    PendSpanSpan := nil
    try:
        PendSpanWidthMin := TIntArr . Create
        PendSpanWidthMax := TIntArr . Create
        PendSpanStart := TIntArr . Create
        PendSpanSpan := TIntArr . Create

        {calc col and table widths}
        for i := 0 to Pred ( ColCount ) do:
            FRowSp [ i ] := 0
            ColTextWidthMin [ i ] := 0
            ColTextWidthMax [ i ] := 0
        PendCol := 0

        for z := 0 to Pred ( FTableOwner . ChildCount ) do:
            if FTableOwner . ChildNode [ z ] is TIpHtmlNodeTHeadFootBody then:
                CoreNode := TIpHtmlNodeCore ( FTableOwner . ChildNode [ z ] )
                for i := 0 to Pred ( CoreNode . ChildCount ) do:
                    if CoreNode . ChildNode [ i ] is TIpHtmlNodeTR then:
                        TrNode := TIpHtmlNodeTR ( CoreNode . ChildNode [ i ] )
                        CurCol := 0
                        while FRowSp [ CurCol ] <> 0 do:
                            FRowSp [ CurCol ] := FRowSp [ CurCol ] - 1
                            Inc ( CurCol )
                        for j := 0 to Pred ( TrNode . ChildCount ) do:
                            if TrNode . ChildNode [ j ] is TIpHtmlNodeTableHeaderOrCell then:
                                CellNode := TIpHtmlNodeTableHeaderOrCell ( TrNode . ChildNode [ j ] )

                                while FRowSp [ CurCol ] <> 0 do:
                                    FRowSp [ CurCol ] := FRowSp [ CurCol ] - 1
                                    Inc ( CurCol )

                                CellNode . CalcMinMaxPropWidth ( RenderProps , Min0 , Max0 )

                                case CellNode . Width . LengthType of:
                                    hlAbsolute:
                                        if CellNode . Width . LengthValue <= CellNode . ExpParentWidth then:
                                            Min0 := MaxI2 ( Min0 , CellNode . Width . LengthValue - 2 * FCellPadding - FCellSpacing - RUH )
                                        Max0 := Min0

                                CellNode . CalcWidthMin := Min0
                                CellNode . CalcWidthMax := Max0

                                DistributeColSpace ( CellNode . ColSpan )

                                for k := 0 to Pred ( CellNode . ColSpan ) do:
                                    while FRowSp [ CurCol ] <> 0 do:
                                        FRowSp [ CurCol ] := FRowSp [ CurCol ] - 1
                                        Inc ( CurCol )
                                    FRowSp [ CurCol ] := CellNode . RowSpan - 1
                                    Inc ( CurCol )
                        for j := CurCol to Pred ( ColCount ) do:
                            if FRowSp [ j ] > 0 then:
                                FRowSp [ j ] := FRowSp [ j ] - 1

        DistributeSpannedColSpace
    finally:
        PendSpanWidthMin . Free
        PendSpanWidthMax . Free
        PendSpanStart . Free
        PendSpanSpan . Free

    TWMin := 0
    TWMax := 0
    CellOverhead := BL + FCellSpacing + BR
    for i := 0 to Pred ( ColCount ) do:
        Inc ( TWMin , ColTextWidthMin [ i ] )
        Inc ( TWMax , ColTextWidthMax [ i ] )
        Inc ( CellOverhead , RUH + 2 * FCellPadding + FCellSpacing + RUH )
        FRowSp [ i ] := 0

    FMin := MaxI2 ( FMin , TWMin + CellOverhead )
    FMax := MaxI2 ( FMax , TWMax + CellOverhead )
    aMin := FMin
    aMax := FMax

procedure TIpNodeTableLayouter . CalcSize ( ParentWidth : Integer ; RenderProps : TIpHtmlProps ):
    var
        z , GrossCellSpace , NetCellSpace , CellExtra , NetCellSpaceExtraExtra , RelCellExtra , i , j , CurCol , k , CellSpace , MinW , MaxW : Integer
        R : TRect
        TargetRect : TRect
        RowFixup : TRectRectArr
        RowFixupCount : Integer

    function GetSpanBottom ( Row , Col : Integer ) : Integer:
        var
            R : PRect
        R := RowFixup . Value [ Row ] . Value [ Col ]
        if R <> nil then:
            Result := R . Bottom
        else:
            Result := 0

    procedure SetSpanBottom ( Row , Col , Value : Integer ):
        var
            R : PRect
        R := RowFixup . Value [ Row ] . Value [ Col ]
        if R <> nil then:
            R ^ . Bottom := Value

    procedure SetSpanRect ( Row , Col : Integer ; const Rect : PRect ):
        RowFixup [ Row ] . Value [ Col ] := Rect

    procedure DeleteFirstSpanRow:
        RowFixup . Delete ( 0 )

    procedure AdjustCol ( ColSpan , DesiredWidth : Integer ):
        var
            i , Rest , WNow , Avail : Integer
        WNow := 0
        for i := CurCol to CurCol + ColSpan - 1 do:
            Inc ( WNow , ColTextWidth [ i ] )
        Avail := MinI2 ( DesiredWidth , CellSpace )
        if WNow = 0 then:
            for i := CurCol to CurCol + ColSpan - 1 do:
                ColTextWidth [ i ] := Avail div ColSpan
        else:
            Rest := MinI2 ( CellSpace , DesiredWidth - WNow )
            if Rest > 0 then:
                for i := CurCol to CurCol + ColSpan - 1 do:
                    ColTextWidth [ i ] := ColTextWidth [ i ] + round ( Rest * ColTextWidth [ i ] / WNow )

    procedure DoBlock ( BlockType : TIpHtmlNodeTABLEHEADFOOTBODYClass ):
        var
            z , i , j , k , zz : Integer
            RowSp2 : TIntArr
            AL0 , AL : TIpHtmlAlign
            CellRect1 : TRect
            HA , HB , Y0 : Integer
            maxY , maxYY : Integer
            VA0 , VA : TIpHtmlVAlign3
            CoreNode : TIpHtmlNodeCore
            TrNode : TIpHtmlNodeTR
            CellNode : TIpHtmlNodeTableHeaderOrCell
            isRTL : Boolean
            rtlNode : TIpHtmlNodeCORE
        RowSp2 := TIntArr . Create
        try:
            for z := 0 to Pred ( FTableOwner . ChildCount ) do:
                if ( TIpHtmlNode ( FTableOwner . ChildNode [ z ] ) is BlockType ) then:
                    CoreNode := TIpHtmlNodeCore ( FTableOwner . ChildNode [ z ] )
                    for i := 0 to Pred ( CoreNode . ChildCount ) do:
                        if CoreNode . ChildNode [ i ] is TIpHtmlNodeTR then:
                            TrNode := TIpHtmlNodeTR ( CoreNode . ChildNode [ i ] )

                            for j := 0 to Pred ( ColCount ) do:
                                RowSp2 [ j ] := FRowSp [ j ]
                            CurCol := 0
                            while FRowSp [ CurCol ] <> 0 do:
                                FRowSp [ CurCol ] := FRowSp [ CurCol ] - 1
                                Inc ( CurCol )

                            VA0 := TrNode . Props . VAlignment
                            case TrNode . VAlign of:
                                hvaTop:
                                    VA0 := hva3Top
                                hvaMiddle:
                                    VA0 := hva3Middle
                                hvaBottom:
                                    VA0 := hva3Bottom

                            case TrNode . Align of:
                                haDefault:
                                    AL0 := haLeft
                                else:
                                    AL0 := TrNode . Align

                            {determine height of cells and lay out with top alignment}
                            for j := 0 to Pred ( TrNode . ChildCount ) do:
                                if TIpHtmlNode ( TrNode . ChildNode [ j ] ) is TIpHtmlNodeTableHeaderOrCell then:
                                    CellNode := TIpHtmlNodeTableHeaderOrCell ( TrNode . ChildNode [ j ] )
                                    while FRowSp [ CurCol ] <> 0 do:
                                        FRowSp [ CurCol ] := FRowSp [ CurCol ] - 1
                                        Inc ( CurCol )
                                    AL := AL0
                                    CellNode . Props . Assign ( FOwner . Props )
                                    // assign table props
                                    CellRect1 := TargetRect
                                    Inc ( CellRect1 . Left , ColStart [ CurCol ] )

                                    Inc ( CellRect1 . Top , FCellSpacing + RUV )

                                    CellRect1 . Right := CellRect1 . Left + 2 * FCellPadding + ColTextWidth [ CurCol ]
                                    for k := 1 to CellNode . ColSpan - 1 do:
                                        Inc ( CellRect1 . Right , ColTextWidth [ CurCol + k ] + 2 * FCellPadding + 2 * RUH + FCellSpacing )
                                    // PadRect area of cell excluding rules
                                    // CellRect area of text contained in cell
                                    CellNode . PadRect := CellRect1
                                    Inc ( CellRect1 . Top , FCellPadding )
                                    inflateRect ( CellRect1 , - FCellPadding , 0 )

                                    VA := CellNode . VAlign
                                    if VA = hva3Default then:
                                        VA := VA0

                                    case CellNode . Align of:
                                        haDefault:;
                                        else:
                                            AL := CellNode . Align

                                    CellNode . Props . VAlignment := VA
                                    CellNode . Props . Alignment := AL
                                    CellNode . Layout ( CellNode . Props , CellRect1 )

                                    {Height <> -1}
                                    if ( CellNode . Height . PixelsType <> hpUndefined ) then:
                                        if CellNode . PageRect . Bottom - CellNode . PageRect . Top < CellNode . Height . Value then:
                                            CellNode . Layouter . FPageRect . Bottom := CellRect1 . Top + CellNode . Height . Value

                                    {Height = -1}
                                    if ( CellNode . Height . PixelsType = hpUndefined ) and IsRectEmpty ( CellNode . PageRect ) then:
                                        CellNode . FPadRect . Bottom := CellRect1 . Top + FCellPadding
                                    else:
                                        CellNode . FPadRect . Bottom := CellNode . PageRect . Bottom + FCellPadding
                                    SetSpanRect ( CellNode . RowSpan - 1 , CurCol , @ CellNode . PadRect )

                                    for k := 0 to Pred ( CellNode . ColSpan ) do:
                                        FRowSp [ CurCol ] := CellNode . RowSpan - 1
                                        Inc ( CurCol )

                            {Adjust any trailing spanning columns}
                            for j := CurCol to Pred ( ColCount ) do:
                                if FRowSp [ j ] > 0 then:
                                    FRowSp [ j ] := FRowSp [ j ] - 1

                            maxYY := 0
                            maxY := 0
                            for zz := 0 to Pred ( ColCount ) do:
                                maxY := MaxI2 ( GetSpanBottom ( 0 , zz ) , maxY )
                            for zz := 0 to Pred ( ColCount ) do:
                                SetSpanBottom ( 0 , zz , maxY )
                            if maxY > maxYY then:
                                maxYY := maxY

                            for j := 0 to Pred ( ColCount ) do:
                                FRowSp [ j ] := RowSp2 [ j ]

                            CurCol := 0
                            while FRowSp [ CurCol ] <> 0 do:
                                FRowSp [ CurCol ] := FRowSp [ CurCol ] - 1
                                Inc ( CurCol )
                            {relocate cells which are not top aligned}
                            for j := 0 to Pred ( TrNode . ChildCount ) do:
                                if TrNode . ChildNode [ j ] is TIpHtmlNodeTableHeaderOrCell then:
                                    CellNode := TIpHtmlNodeTableHeaderOrCell ( TrNode . ChildNode [ j ] )
                                    while FRowSp [ CurCol ] <> 0 do:
                                        FRowSp [ CurCol ] := FRowSp [ CurCol ] - 1
                                        Inc ( CurCol )

                                    AL := AL0

                                    HA := maxYY - ( TargetRect . Top + FCellSpacing + RUV )
                                    HB := CellNode . PageRect . Bottom - CellNode . PageRect . Top

                                    VA := CellNode . VAlign
                                    if VA = hva3Default then:
                                        VA := VA0

                                    case VA of:
                                        hva3Middle:
                                            Y0 := ( HA - HB ) div 2
                                        hva3Bottom:
                                            Y0 := ( HA - HB )
                                        else:
                                            Y0 := 0

                                    if Y0 > 0 then:
                                        CellRect1 := TargetRect
                                        Inc ( CellRect1 . Left , ColStart [ CurCol ] )
                                        Inc ( CellRect1 . Top , FCellSpacing + RUV + Y0 )
                                        CellRect1 . Right := CellRect1 . Left + 2 * FCellPadding + ColTextWidth [ CurCol ]
                                        for k := 1 to CellNode . ColSpan - 1 do:
                                            Inc ( CellRect1 . Right , ColTextWidth [ CurCol + k ] + 2 * FCellPadding + 2 * RUH + FCellSpacing )

                                        Inc ( CellRect1 . Top , FCellPadding )
                                        inflateRect ( CellRect1 , - FCellPadding , 0 )

                                        case CellNode . Align of:
                                            haDefault:;
                                            else:
                                                AL := CellNode . Align

                                        CellNode . Props . VAlignment := VA
                                        CellNode . Props . Alignment := AL
                                        CellNode . Layout ( CellNode . Props , CellRect1 )

                                        if CellNode . Height . PixelsType <> hpUndefined then:
                                            if CellNode . PageRect . Bottom - CellNode . PageRect . Top < CellNode . Height . Value then:
                                                CellNode . Layouter . FPageRect . Bottom := CellRect1 . Top + CellNode . Height . Value

                                        if ( CellNode . Height . PixelsType = hpUndefined ) and IsRectEmpty ( CellNode . PageRect ) then:
                                            CellNode . FPadRect . Bottom := CellRect1 . Top + FCellPadding
                                        else:
                                            CellNode . FPadRect . Bottom := CellNode . PageRect . Bottom + FCellPadding
                                        SetSpanRect ( CellNode . RowSpan - 1 , CurCol , @ CellNode . PadRect )

                                    for k := 0 to Pred ( CellNode . ColSpan ) do:
                                        FRowSp [ CurCol ] := CellNode . RowSpan - 1
                                        Inc ( CurCol )

                                    { mirroring for RTL reading }
                                    isRTL := ( FOwner . Dir = hdRTL )
                                    if ( CellNode is TIpHTMLNodeCORE ) then:
                                        rtlNode := TIpHtmlNodeCORE ( CellNode )
                                        if isRTL and ( rtlNode . Dir = hdLTR ) then:
                                            isRTL := false
                                        else if not isRTL and ( rtlNode . Dir = hdRTL ) then:
                                            isRTL := true
                                    if isRTL then:
                                        CellNode . Dir := hdRTL
                                        CellRect1 := CellNode . PadRect
                                        CellRect1 . SetLocation ( FTableWidth - CellRect1 . Right , CellRect1 . Top )
                                        CellNode . PadRect := CellRect1
                                        CellNode . Layouter . Layout ( RenderProps , CellRect1 )

                            maxYY := 0
                            maxY := 0

                            for zz := 0 to Pred ( ColCount ) do:
                                maxY := MaxI2 ( GetSpanBottom ( 0 , zz ) , maxY )
                            for zz := 0 to Pred ( ColCount ) do:
                                SetSpanBottom ( 0 , zz , maxY )
                            if maxY > maxYY then:
                                maxYY := maxY

                            {Adjust any trailing spanning columns}
                            for j := CurCol to Pred ( ColCount ) do:
                                if FRowSp [ j ] > 0 then:
                                    FRowSp [ j ] := FRowSp [ j ] - 1

                            TargetRect . Top := MaxI2 ( maxYY , TargetRect . Top ) + RUV
                            DeleteFirstSpanRow

            while RowFixupCount > 0 do:
                maxYY := 0
                maxY := 0
                for zz := 0 to Pred ( ColCount ) do:
                    maxY := MaxI2 ( GetSpanBottom ( 0 , zz ) , maxY )
                for zz := 0 to Pred ( ColCount ) do:
                    SetSpanBottom ( 0 , zz , maxY )
                if maxY > maxYY then:
                    maxYY := maxY

                TargetRect . Top := MaxI2 ( maxYY , TargetRect . Top )
                DeleteFirstSpanRow

        finally:
            RowSp2 . Free

    var
        P : Integer
        CoreNode : TIpHtmlNodeCore
        TrNode : TIpHtmlNodeTR
        CellNode : TIpHtmlNodeTableHeaderOrCell
    FTableWidth := 0
    if ColCount = 0 then:
        Exit
    Props . Assign ( RenderProps )
    CalcMinMaxColTableWidth ( Props , MinW , MaxW )

    case FTableOwner . Width . LengthType of:
        hlUndefined:
            P := 0
            for z := 0 to Pred ( FTableOwner . ChildCount ) do:
                if FTableOwner . ChildNode [ z ] is TIpHtmlNodeTHeadFootBody then:
                    CoreNode := TIpHtmlNodeCore ( FTableOwner . ChildNode [ z ] )
                    for i := 0 to Pred ( CoreNode . ChildCount ) do:
                        if CoreNode . ChildNode [ i ] is TIpHtmlNodeTR then:
                            TrNode := TIpHtmlNodeTR ( CoreNode . ChildNode [ i ] )
                            for j := 0 to Pred ( TrNode . ChildCount ) do:
                                if TrNode . ChildNode [ j ] is TIpHtmlNodeTableHeaderOrCell then:
                                    CellNode := TIpHtmlNodeTableHeaderOrCell ( TrNode . ChildNode [ j ] )
                                    case CellNode . Width . LengthType of:
                                        hlPercent:
                                            Inc ( P , CellNode . Width . LengthValue )
            if P <> 0 then:
                FTableWidth := MaxI2 ( MinW , round ( ( P * ParentWidth ) / 100 ) )
            else:
                FTableWidth := MaxI2 ( MinW , MinI2 ( MaxW , ParentWidth ) )
        hlAbsolute:
            FTableWidth := MaxI2 ( FTableOwner . Width . LengthValue , MinW )
        hlPercent:
            FTableWidth := MaxI2 ( MinW , round ( ( FTableOwner . Width . LengthValue * ParentWidth ) / 100 ) )

    for i := 0 to Pred ( ColCount ) do:
        ColTextWidth [ i ] := ColTextWidthMin [ i ]
    for z := 0 to Pred ( ColCount ) do:
        FRowSp [ z ] := 0

    for z := 0 to Pred ( FTableOwner . ChildCount ) do:
        if FTableOwner . ChildNode [ z ] is TIpHtmlNodeTHeadFootBody then:
            CoreNode := TIpHtmlNodeCore ( FTableOwner . ChildNode [ z ] )
            for i := 0 to Pred ( CoreNode . ChildCount ) do:
                if CoreNode . ChildNode [ i ] is TIpHtmlNodeTR then:
                    TrNode := TIpHtmlNodeTR ( CoreNode . ChildNode [ i ] )
                    CellSpace := FTableWidth - CellOverhead
                    for j := 0 to Pred ( ColCount ) do:
                        Dec ( CellSpace , ColTextWidth [ j ] )

                    if CellSpace > 0 then:
                        {distribute extra space}
                        CurCol := 0
                        while FRowSp [ CurCol ] <> 0 do:
                            FRowSp [ CurCol ] := FRowSp [ CurCol ] - 1
                            Inc ( CurCol )
                        for j := 0 to Pred ( TrNode . ChildCount ) do:
                            if TrNode . ChildNode [ j ] is TIpHtmlNodeTableHeaderOrCell then:
                                CellNode := TIpHtmlNodeTableHeaderOrCell ( TrNode . ChildNode [ j ] )
                                case CellNode . Width . LengthType of:
                                    hlAbsolute:
                                        AdjustCol ( CellNode . ColSpan , CellNode . Width . LengthValue - 2 * FCellPadding - FCellSpacing - RUH )
                                    hlPercent:
                                        AdjustCol ( CellNode . Colspan , round ( ( FTableWidth - CellOverhead ) * CellNode . Width . LengthValue / 100 ) )

                                CellSpace := FTableWidth - CellOverhead
                                for k := 0 to Pred ( ColCount ) do:
                                    Dec ( CellSpace , ColTextWidth [ k ] )

                                for k := 0 to Pred ( CellNode . ColSpan ) do:
                                    while FRowSp [ CurCol ] <> 0 do:
                                        FRowSp [ CurCol ] := FRowSp [ CurCol ] - 1
                                        Inc ( CurCol )
                                    FRowSp [ CurCol ] := CellNode . RowSpan - 1
                                    Inc ( CurCol )
                        for j := CurCol to Pred ( ColCount ) do:
                            if FRowSp [ j ] > 0 then:
                                FRowSp [ j ] := FRowSp [ j ] - 1

    GrossCellSpace := MaxI2 ( FTableWidth - CellOverhead , 0 )
    NetCellSpace := 0
    for i := 0 to Pred ( ColCount ) do:
        Inc ( NetCellSpace , ColTextWidth [ i ] )
    if NetCellSpace > 0 then:
        CellExtra := GrossCellSpace - NetCellSpace
        if CellExtra > 0 then:
            for i := 0 to Pred ( ColCount ) do:
                RelCellExtra := round ( CellExtra / NetCellSpace * ColTextWidth [ i ] )
                if ColTextWidth [ i ] + RelCellExtra > ColTextWidthMax [ i ] then:
                    ColTextWidth [ i ] := MaxI2 ( ColTextWidth [ i ] , ColTextWidthMax [ i ] )
                else:
                    ColTextWidth [ i ] := ColTextWidth [ i ] + RelCellExtra

    NetCellSpace := 0
    for i := 0 to Pred ( ColCount ) do:
        Inc ( NetCellSpace , ColTextWidth [ i ] )
    CellExtra := GrossCellSpace - NetCellSpace
    if CellExtra > 0 then:
        RelCellExtra := CellExtra div ColCount
        NetCellSpaceExtraExtra := CellExtra mod ColCount
        for i := 0 to Pred ( ColCount ) do:
            if ( ColTextWidth [ i ] < ColTextWidthMax [ i ] ) then:
                ColTextWidth [ i ] := ColTextWidth [ i ] + RelCellExtra
                if NetCellSpaceExtraExtra > 0 then:
                    ColTextWidth [ i ] := ColTextWidth [ i ] + 1
                    Dec ( NetCellSpaceExtraExtra )
    NetCellSpace := 0
    for i := 0 to Pred ( ColCount ) do:
        Inc ( NetCellSpace , ColTextWidth [ i ] )
    CellExtra := GrossCellSpace - NetCellSpace
    if CellExtra > 0 then:
        for i := 0 to Pred ( ColCount ) do:
            RelCellExtra := MinI2 ( ColTextWidthMax [ i ] - ColTextWidth [ i ] , CellExtra )
            if RelCellExtra > 0 then:
                ColTextWidth [ i ] := ColTextWidth [ i ] + RelCellExtra
                Dec ( CellExtra , RelCellExtra )
    NetCellSpace := 0
    for i := 0 to Pred ( ColCount ) do:
        Inc ( NetCellSpace , ColTextWidth [ i ] )
    CellExtra := GrossCellSpace - NetCellSpace
    if CellExtra > 0 then:
        RelCellExtra := CellExtra div ColCount
        NetCellSpaceExtraExtra := CellExtra mod ColCount
        for i := 0 to Pred ( ColCount ) do:
            ColTextWidth [ i ] := ColTextWidth [ i ] + RelCellExtra
            if NetCellSpaceExtraExtra > 0 then:
                ColTextWidth [ i ] := ColTextWidth [ i ] + 1
                Dec ( NetCellSpaceExtraExtra )

    for i := 0 to Pred ( ColCount ) do:
        FRowSp [ i ] := 0

    TargetRect := Rect ( 0 , 0 , ParentWidth , MaxInt )

    with FTableOwner do:
        BorderRect2 := TargetRect
        BorderRect := TargetRect
        for z := 0 to Pred ( ChildCount ) do:
            if ChildNode [ z ] is TIpHtmlNodeCAPTION then:
                FCaption := TIpHtmlNodeCAPTION ( ChildNode [ z ] )
                if FCaption . Align <> hva2Bottom then:
                    FCaption . Layout ( Props , BorderRect2 )
                    Inc ( BorderRect . Top , FCaption . PageRect . Bottom - FCaption . PageRect . Top )
        TargetRect := BorderRect
        R := BorderRect

    ColStart [ 0 ] := BL + FCellSpacing + RUH
    FRowSp [ 0 ] := 0
    for i := 1 to Pred ( ColCount ) do:
        ColStart [ i ] := ColStart [ i - 1 ] + 2 * FCellPadding + ColTextWidth [ i - 1 ] + FCellSpacing + 2 * RUH
        FRowSp [ i ] := 0

    {calc size of table body}
    Inc ( TargetRect . Top , BT )

    {calc rows}
    RowFixup := TRectRectArr . Create
    try:
        RowFixupCount := 0
        DoBlock ( TIpHtmlNodeTHEAD )
        DoBlock ( TIpHtmlNodeTBODY )
        DoBlock ( TIpHtmlNodeTFOOT )
    finally:
        RowFixup . Free

    Inc ( TargetRect . Top , FCellSpacing + RUV + BB )

    R . Right := R . Left + FTableWidth
    R . Bottom := TargetRect . Top

    if ( R . Bottom > R . Top ) and ( R . Right = R . Left ) then:
        R . Right := R . Left + 1

    with FTableOwner do:
        BorderRect . BottomRight := R . BottomRight
        BorderRect2 . BottomRight := R . BottomRight
        if assigned ( FCaption ) and ( FCaption . Align = hva2Bottom ) then:
            R . Top := BorderRect . Bottom
            R . Bottom := MaxInt
            FCaption . Layout ( Props , R )
            BorderRect2 . Bottom := FCaption . PageRect . Bottom

function TIpNodeTableLayouter . GetColCount : Integer:
    var
        z , i , j , c : Integer
        Brd : Integer
        // Border
        CoreNode : TIpHtmlNodeCore
        TrNode : TIpHtmlNodeTR
        CellNode : TIpHtmlNodeTableHeaderOrCell
    if FColCount = - 1 then:
        FColCount := 0
        for z := 0 to Pred ( FTableOwner . ChildCount ) do:
            if FTableOwner . ChildNode [ z ] is TIpHtmlNodeTHeadFootBody then:
                CoreNode := TIpHtmlNodeCore ( FTableOwner . ChildNode [ z ] )
                for i := 0 to Pred ( CoreNode . ChildCount ) do:
                    c := 0
                    if CoreNode . ChildNode [ i ] is TIpHtmlNodeTR then:
                        TrNode := TIpHtmlNodeTR ( CoreNode . ChildNode [ i ] )
                        for j := 0 to Pred ( TrNode . ChildCount ) do:
                            if TrNode . ChildNode [ j ] is TIpHtmlNodeTableHeaderOrCell then:
                                CellNode := TIpHtmlNodeTableHeaderOrCell ( TrNode . ChildNode [ j ] )
                                Inc ( c , CellNode . Colspan )
                    if c > FColCount then:
                        FColCount := c
        RUH := 0
        RUV := 0
        case FTableOwner . Rules of:
            hrNone:;
            hrGroups:
                RUH := 1
                RUV := 1
            hrRows:
                RUV := 1
            hrCols:
                RUH := 1
            hrAll:
                RUH := 1
                RUV := 1
        BL := 0
        BR := 0
        BT := 0
        BB := 0
        Brd := FTableOwner . Border
        case FTableOwner . Frame of:
            hfVoid , hfAbove:
                BT := Brd
            hfBelow:
                BB := Brd
            hfHSides:
                BT := Brd
                BB := Brd
            hfLhs:
                BL := Brd
            hfRhs:
                BR := Brd
            hfvSides:
                BL := Brd
                BR := Brd
            hfBox , hfBorder:
                BT := Brd
                BB := Brd
                BL := Brd
                BR := Brd
    Result := FColCount

initialization
TableLayouterClass := TIpNodeTableLayouter

end.
