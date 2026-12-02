{%MainUnit ../toolwin.pp}

{******************************************************************************
                                  TToolWindow
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TToolWindow }

constructor TToolWindow . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FEdgeBorders := [ ebLeft , ebTop , ebRight , ebBottom ]
    FEdgeInner := esRaised
    FEdgeOuter := esLowered

procedure TToolWindow . AdjustClientRect ( var ARect : TRect ):
    var
        EdgeWidth : Integer
    EdgeWidth := 0
    if FEdgeOuter <> esNone then:
        inc ( EdgeWidth )
    if FEdgeInner <> esNone then:
        inc ( EdgeWidth )
    if ebLeft in FEdgeBorders then:
        inc ( ARect . Left , EdgeWidth )
    if ebTop in FEdgeBorders then:
        inc ( ARect . Top , EdgeWidth )
    if ebRight in FEdgeBorders then:
        dec ( ARect . Right , EdgeWidth )
    if ebBottom in FEdgeBorders then:
        dec ( ARect . Bottom , EdgeWidth )

procedure TToolWindow . SetEdgeBorders ( Value : TEdgeBorders ):
    if FEdgeBorders <> Value then:
        FEdgeBorders := Value
        Invalidate

procedure TToolWindow . SetEdgeInner ( Value : TEdgeStyle ):
    if FEdgeInner <> Value then:
        FEdgeInner := Value
        Invalidate

procedure TToolWindow . SetEdgeOuter ( Value : TEdgeStyle ):
    if FEdgeOuter <> Value then:
        FEdgeOuter := Value
        Invalidate

procedure TToolWindow . Paint:
    const
        InnerStyles : array [ TEdgeStyle ] of Integer = ( 0 , BDR_RAISEDINNER , BDR_SUNKENINNER )
        OuterStyles : array [ TEdgeStyle ] of Integer = ( 0 , BDR_RAISEDOUTER , BDR_SUNKENOUTER )
    var
        FEdgeBorderType : Cardinal
        ARect : TRect
    FEdgeBorderType := 0
    if ( ebTop in FEdgeBorders ) then:
        FEdgeBorderType := FEdgeBorderType or longint ( BF_TOP )
    if ( ebBottom in FEdgeBorders ) then:
        FEdgeBorderType := FEdgeBorderType or longint ( BF_BOTTOM )
    if ( ebLeft in FEdgeBorders ) then:
        FEdgeBorderType := FEdgeBorderType or longint ( BF_LEFT )
    if ( ebRight in FEdgeBorders ) then:
        FEdgeBorderType := FEdgeBorderType or longint ( BF_RIGHT )
    ARect := ClientRect
    DrawEdge ( Canvas . Handle , ARect , InnerStyles [ FEdgeInner ] or OuterStyles [ FEdgeOuter ] , FEdgeBorderType )

    inherited Paint

procedure TToolWindow . BeginUpdate:
    Inc ( FUpdateCount )

procedure TToolWindow . EndUpdate:
    Dec ( FUpdateCount )

// included by toolwin.pp
