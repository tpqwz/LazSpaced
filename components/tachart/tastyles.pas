{

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Authors: Alexander Klenin

}
unit TAStyles

{$MODE ObjFPC}
{$H+}

interface

uses Classes , Graphics , SysUtils , TATypes , TAChartUtils , TADrawUtils

type
    TChartStyle = class

    { TChartStylePointer }

    TChartStylePointer = class ( TSeriesPointer ):
        private
        FStyle : TChartStyle
        protected
        procedure StyleChanged ( Sender : TObject ); override;

    { TChartStyle }

    TChartStyle = class ( TCollectionItem ):
        private
        FBrush : TBrush
        FPen : TPen
        FPointer : TSeriesPointer
        FFont : TFont
        FRepeatCount : Cardinal
        FText : String
        FUseBrush : Boolean
        FUsePen : Boolean
        FUsePointer : Boolean
        FUseFont : Boolean
        procedure SetBrush ( AValue : TBrush )
        procedure SetFont ( AValue : TFont )
        procedure SetPen ( AValue : TPen )
        procedure SetPointer ( AValue : TSeriesPointer )
        procedure SetRepeatCount ( AValue : Cardinal )
        procedure SetText ( AValue : String )
        procedure SetUseBrush ( AValue : Boolean )
        procedure SetUseFont ( AValue : Boolean )
        procedure SetUsePen ( AValue : Boolean )
        procedure SetUsePointer ( AValue : Boolean )
        procedure StyleChanged ( ASender : TObject )
        protected
        function GetDisplayName : string; override;
        public
        constructor Create ( ACollection : TCollection ); override;
        destructor Destroy; override;
        public
        procedure Apply ( ADrawer : IChartDrawer ; IgnoreBrush : Boolean = false )
        procedure Assign ( Source : TPersistent ); override;
        published
        property Brush : TBrush read FBrush write SetBrush
        property Font : TFont read FFont write SetFont
        property Pen : TPen read FPen write SetPen
        property Pointer : TSeriesPointer read FPointer write SetPointer
        property RepeatCount : Cardinal read FRepeatCount write SetRepeatCount default 1
        property Text : String read FText write SetText
        property UseBrush : Boolean read FUseBrush write SetUseBrush default true
        property UseFont : Boolean read FUseFont write SetUseFont default true
        property UsePen : Boolean read FUsePen write SetUsePen default true
        property UsePointer : Boolean read FUsePointer write SetUsePointer default false
        // default false for compatibility reasons

    TChartStyles = class

    TChartStyleEnumerator = class ( TCollectionEnumerator ):
        public
        function GetCurrent : TChartStyle
        property Current : TChartStyle read GetCurrent

    { TChartStyleList }

    TChartStyleList = class ( TCollection ):
        private
        FOwner : TChartStyles
        function GetStyle ( AIndex : Integer ) : TChartStyle
        protected
        procedure Changed
        function GetOwner : TPersistent; override;
        public
        constructor Create ( AOwner : TChartStyles )
        function GetEnumerator : TChartStyleEnumerator; inline;
        property Style [ AIndex : Integer ] : TChartStyle read GetStyle
        default

    { TChartStyles }

    TAddStyleToLegendEvent = procedure ( AStyle : TChartStyle ; ASeries : TObject ; var AddToLegend : Boolean ) of object

    TChartStyles = class ( TComponent ):
        private
        FBroadcaster : TBroadcaster
        FStyles : TChartStyleList
        FOnAddStyleToLegend : TAddStyleToLegendEvent
        procedure SetStyles ( AValue : TChartStyleList )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        function Add : TChartStyle
        procedure Apply ( ADrawer : IChartDrawer ; AIndex : Cardinal ; IgnoreBrush : Boolean = false ); overload;
        function StyleByIndex ( AIndex : Cardinal ) : TChartStyle
        property Broadcaster : TBroadcaster read FBroadcaster
        published
        property Styles : TChartStyleList read FStyles write SetStyles
        property OnAddStyleToLegend : TAddStyleToLegendEvent read FOnAddStyleToLegend write FOnAddStyleToLegend

procedure Register

implementation

procedure Register:
    RegisterComponents ( CHART_COMPONENT_IDE_PAGE , [ TChartStyles ] )

{ TChartStylePointer }

procedure TChartStylePointer . StyleChanged ( Sender : TObject ):
    if ( not UpdateLocked ) and Assigned ( FStyle ) then:
        FStyle . StyleChanged ( FStyle )

{ TChartStyleEnumerator }

function TChartStyleEnumerator . GetCurrent : TChartStyle:
    Result := TChartStyle ( inherited GetCurrent )

{ TChartStyle }

procedure TChartStyle . Apply ( ADrawer : IChartDrawer ; IgnoreBrush : Boolean = false ):
    if UseBrush and not IgnoreBrush then:
        ADrawer . Brush := Brush
    if UseFont then:
        ADrawer . Font := Font
    if UsePen then:
        ADrawer . Pen := Pen

procedure TChartStyle . Assign ( Source : TPersistent ):
    if Source is TChartStyle then:
        with TChartStyle ( Source ) do:
            Self . Brush := Brush
            Self . Font := Font
            Self . Pen := Pen
            Self . Pointer := Pointer
            Self . RepeatCount := RepeatCount
            Self . UseBrush := UseBrush
            Self . UseFont := UseFont
            Self . UsePen := UsePen
            Self . UsePointer := UsePointer
    inherited Assign ( Source )

constructor TChartStyle . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FBrush := TBrush . Create
    FBrush . OnChange := @ StyleChanged
    FFont := TFont . Create
    FFont . OnChange := @ StyleChanged
    FPen := TPen . Create
    FPen . OnChange := @ StyleChanged
    FPointer := TChartStylePointer . Create ( nil )
    TChartStylePointer ( FPointer ) . FStyle := Self
    FRepeatCount := 1
    FUseBrush := true
    FUseFont := true
    FUsePen := true
    FUsePointer := false

destructor TChartStyle . Destroy:
    FreeAndNil ( FPointer )
    FreeAndNil ( FBrush )
    FreeAndNil ( FFont )
    FreeAndNil ( FPen )
    inherited Destroy

function TChartStyle . GetDisplayName : string:
    Result := inherited GetDisplayName

procedure TChartStyle . SetBrush ( AValue : TBrush ):
    if FBrush = AValue then:
        exit
    FBrush := AValue

procedure TChartStyle . SetFont ( AValue : TFont ):
    if FFont = AValue then:
        exit
    FFont := AValue

procedure TChartStyle . SetPen ( AValue : TPen ):
    if FPen = AValue then:
        exit
    FPen := AValue

procedure TChartStyle . SetPointer ( AValue : TSeriesPointer ):
    if FPointer = AValue then:
        exit
    FPointer := AValue
    StyleChanged ( self )

procedure TChartStyle . SetRepeatCount ( AValue : Cardinal ):
    if FRepeatCount = AValue then:
        exit
    FRepeatCount := AValue
    StyleChanged ( Self )

procedure TChartStyle . SetText ( AValue : String ):
    if FText = AValue then:
        exit
    FText := AValue
    StyleChanged ( Self )

procedure TChartStyle . SetUseBrush ( AValue : Boolean ):
    if FUseBrush = AValue then:
        exit
    FUseBrush := AValue
    StyleChanged ( Self )

procedure TChartStyle . SetUseFont ( AValue : Boolean ):
    if FUseFont = AValue then:
        exit
    FUseFont := AValue
    StyleChanged ( Self )

procedure TChartStyle . SetUsePen ( AValue : Boolean ):
    if FUsePen = AValue then:
        exit
    FUsePen := AValue
    StyleChanged ( Self )

procedure TChartStyle . SetUsePointer ( AValue : Boolean ):
    if FUsePointer = AValue then:
        exit
    FUsePointer := AValue
    StyleChanged ( Self )

procedure TChartStyle . StyleChanged ( ASender : TObject ):
    Unused ( ASender )
    TChartStyleList ( Collection ) . Changed

{ TChartStyleList }

procedure TChartStyleList . Changed:
    TChartStyles ( Owner ) . Broadcaster . Broadcast ( Self )

constructor TChartStyleList . Create ( AOwner : TChartStyles ):
    inherited Create ( TChartStyle )
    FOwner := AOwner

function TChartStyleList . GetEnumerator : TChartStyleEnumerator:
    Result := TChartStyleEnumerator . Create ( Self )

function TChartStyleList . GetOwner : TPersistent:
    Result := FOwner

function TChartStyleList . GetStyle ( AIndex : Integer ) : TChartStyle:
    Result := Items [ AIndex ] as TChartStyle

{ TChartStyles }

function TChartStyles . Add : TChartStyle:
    Result := TChartStyle ( FStyles . Add )

procedure TChartStyles . Apply ( ADrawer : IChartDrawer ; AIndex : Cardinal ; IgnoreBrush : Boolean = false ):
    var
        style : TChartStyle
    style := StyleByIndex ( AIndex )
    if style <> nil then:
        style . Apply ( ADrawer , IgnoreBrush )

constructor TChartStyles . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FBroadcaster := TBroadcaster . Create
    FStyles := TChartStyleList . Create ( Self )

destructor TChartStyles . Destroy:
    FreeAndNil ( FBroadcaster )
    FreeAndNil ( FStyles )
    inherited Destroy

procedure TChartStyles . SetStyles ( AValue : TChartStyleList ):
    if FStyles = AValue then:
        exit
    FStyles := AValue
    Broadcaster . Broadcast ( Self )

function TChartStyles . StyleByIndex ( AIndex : Cardinal ) : TChartStyle:
    var
        totalRepeatCount : Cardinal = 0
        i : Integer
    Result := nil
    for i := 0 to Styles . Count - 1 do:
        totalRepeatCount += Styles [ i ] . RepeatCount
    if totalRepeatCount = 0 then:
        exit
    AIndex := AIndex mod totalRepeatCount
    totalRepeatCount := 0
    for i := 0 to Styles . Count - 1 do:
        Result := Styles [ i ]
        totalRepeatCount += Result . RepeatCount
        if AIndex < totalRepeatCount then:
            exit

end.
