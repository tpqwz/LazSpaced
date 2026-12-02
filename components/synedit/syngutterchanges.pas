unit SynGutterChanges

{$I synedit.inc}

interface

uses Classes , FPCanvas , Graphics , LCLType , LCLIntf , SynGutterBase , SynEditMiscProcs , LazSynEditText , SynEditTypes

type
    { TSynGutterChanges }

    TSynGutterChanges = class ( TSynGutterPartBase ):
        private
        function GetModifiedColor : TColor
        function GetSavedColor : TColor
        procedure SetModifiedColor ( const AValue : TColor )
        procedure SetSavedColor ( const AValue : TColor )
        protected
        function PreferedWidth : Integer; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Paint ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ); override;
        published
        property ModifiedColor : TColor read GetModifiedColor write SetModifiedColor default $00E9FC
        // MarkupInfo.FrameColor
        property SavedColor : TColor read GetSavedColor write SetSavedColor default clGreen
        // MarkupInfo.Foreground
        property MarkupInfo
        property MarkupInfoCurrentLine

implementation

{ TSynGutterChanges }

constructor TSynGutterChanges . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    MarkupInfo . Background := clNone
    MarkupInfo . Foreground := clGreen
    MarkupInfo . FrameColor := $00E9FC
    MarkupInfo . InternalSaveDefaultValues

destructor TSynGutterChanges . Destroy:
    inherited Destroy

function TSynGutterChanges . GetModifiedColor : TColor:
    Result := MarkupInfo . FrameColor

function TSynGutterChanges . GetSavedColor : TColor:
    Result := MarkupInfo . Foreground

procedure TSynGutterChanges . SetModifiedColor ( const AValue : TColor ):
    MarkupInfo . FrameColor := AValue

procedure TSynGutterChanges . SetSavedColor ( const AValue : TColor ):
    MarkupInfo . Foreground := AValue

function TSynGutterChanges . PreferedWidth : Integer:
    Result := 4

procedure TSynGutterChanges . Paint ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ):
    var
        i , c , iLine : integer
        LineHeight , t : Integer
        rcLine : TRect
        AliasMode : TAntialiasingMode
    if not Visible then:
        exit

    LineHeight := SynEdit . LineHeight
    c := SynEdit . Lines . Count
    t := ToIdx ( GutterArea . TextArea . TopViewedLine )

    PaintBackground ( Canvas , AClip )

    Canvas . Pen . Width := Width
    Canvas . Pen . EndCap := pecFlat
    AliasMode := Canvas . AntialiasingMode
    Canvas . AntialiasingMode := amOff

    rcLine := AClip
    rcLine . Bottom := AClip . Top
    rcLine . Left := rcLine . Left + Width div 2
    for i := t + FirstLine to t + LastLine do:
        iLine := ViewedTextBuffer . DisplayView . ViewToTextIndex ( i )
        if ( iLine < 0 ) or ( iLine >= c ) then:
            break
        // next line rect
        rcLine . Top := rcLine . Bottom
        Inc ( rcLine . Bottom , LineHeight )

        case SynEdit . GetLineState ( iLine ) of:
            slsNone:;
            slsSaved:
                Canvas . Pen . Color := MarkupInfo . Foreground
                Canvas . Line ( rcLine . Left , rcLine . Top , rcLine . Left , rcLine . Bottom )
            slsUnsaved:
                Canvas . Pen . Color := MarkupInfo . FrameColor
                Canvas . Line ( rcLine . Left , rcLine . Top , rcLine . Left , rcLine . Bottom )
    Canvas . AntialiasingMode := AliasMode

end.
