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
unit LazEditTextAttributes

{$mode objfpc}
{$H+}
{$ModeSwitch advancedrecords}

interface

uses Classes , SysUtils , Math , fgl , Graphics , LazMethodList

type
    // TODO: TLazEditDisplayTokenBound is not yet supporting wrapped text - The Physical value may change

    { TLazEditDisplayTokenBound }

    TLazEditDisplayTokenBound = record:
        Physical : Integer
        // 1 based - May be in middle of char
        Logical : Integer
        // 1 based
        Offset : Integer
        // default 0. MultiWidth (e.g. Tab), if token starts in the middle of char

        function HasValue : boolean; inline;
        procedure Init ( APhys , ALog : Integer ; AnOffs : Integer = 0 ); inline;

    // force enabled to return true, even if no colors are set
    // color extends past eol
    TLazTextAttributeFeature = ( lafAlwaysEnabled , lafPastEOL )
    TLazTextAttributeFeatures = set of TLazTextAttributeFeature

    // PS_SOLID pen
    // PS_DASH pen
    // PS_DOT
    // solid wave
    TLazTextAttrLineStyle = ( slsSolid , slsDashed , slsDotted , slsWaved )

    // frame around
    // bottom part of the frame
    // left part of the frame
    TLazTextAttrFrameEdges = ( sfeNone , sfeAround , sfeBottom , sfeLeft )

    TLazTextAttrBorderSide = ( bsLeft , bsTop , bsRight , bsBottom )
    TLazTextAttrBorderSides = set of TLazTextAttrBorderSide

const
    // sfeNone
    // sfeAround
    // sfeBottom
    // sfeLeft
    LazTextFrameEdgeToSides : array [ TLazTextAttrFrameEdges ] of TLazTextAttrBorderSides = ( [ ] , [ bsLeft , bsTop , bsRight , bsBottom ] , [ bsBottom ] , [ bsLeft ] )

    // sfeNone
    // sfeAround
    // sfeBottom
    // sfeLeft
    LazTextFrameEdgePriorities : array [ TLazTextAttrFrameEdges ] of integer = ( 0 , 1 , 2 , 2 )

type

    { TLazCustomEditTextAttribute }

    TLazCustomEditTextAttribute = class ( TPersistent ):
        protected
        type
            TLazTextAttributeColor = ( lacForeColor , lacBackColor , lacFrameColor )
        strict private
        FSupportedFeatures : TLazTextAttributeFeatures
        private
        // 0 or -1 start/end before/after line // 1 first char
        FStartX , FEndX : TLazEditDisplayTokenBound

        FColors : array [ TLazTextAttributeColor ] of TColor
        FFrameEdges : TLazTextAttrFrameEdges
        FFrameStyle : TLazTextAttrLineStyle
        FStyle : TFontStyles
        FFeatures : TLazTextAttributeFeatures

        FUpdateCount : integer
        FHasUpdates : Boolean
        protected
        function GetColor ( AnIndex : TLazTextAttributeColor ) : TColor; inline;
        function GetAlpha ( {%H-} AnIndex : TLazTextAttributeColor ) : byte; virtual;
        function GetPriority ( {%H-} AnIndex : TLazTextAttributeColor ) : integer; virtual;
        function GetFrameStyle : TLazTextAttrLineStyle; inline;
        function GetFrameEdges : TLazTextAttrFrameEdges; virtual;
        function GetFrameSideColors ( {%H-} Side : TLazTextAttrBorderSide ) : TColor; virtual;
        function GetFrameSideAlpha ( {%H-} Side : TLazTextAttrBorderSide ) : Byte; virtual;
        function GetFrameSidePriority ( {%H-} Side : TLazTextAttrBorderSide ) : integer; virtual;
        function GetFrameSideStyles ( {%H-} Side : TLazTextAttrBorderSide ) : TLazTextAttrLineStyle; virtual;
        function GetStyle : TFontStyles; inline;
        function GetStyleMask : TFontStyles; virtual;
        function GetStylePriority ( {%H-} AnIndex : TFontStyle ) : integer; virtual;
        function GetFeature ( {%H-} AnIndex : TLazTextAttributeFeature ) : Boolean
        procedure SetColor ( AnIndex : TLazTextAttributeColor ; AValue : TColor )
        procedure SetAlpha ( {%H-} AnIndex : TLazTextAttributeColor ; {%H-} AValue : byte ); virtual;
        procedure SetPriority ( {%H-} AnIndex : TLazTextAttributeColor ; {%H-} AValue : integer ); virtual;
        procedure SetFrameStyle ( AValue : TLazTextAttrLineStyle )
        procedure SetFrameEdges ( AValue : TLazTextAttrFrameEdges )
        procedure SetEndX ( AValue : TLazEditDisplayTokenBound ); virtual;
        procedure SetStartX ( AValue : TLazEditDisplayTokenBound ); virtual;
        procedure SetStyle ( AValue : TFontStyles )
        procedure SetStyleMask ( {%H-} AValue : TFontStyles ); virtual;
        procedure SetStylePriority ( {%H-} AnIndex : TFontStyle ; {%H-} AValue : integer ); virtual;
        procedure SetFeature ( AnIndex : TLazTextAttributeFeature ; AValue : Boolean )
        procedure SetFeatures ( AValue : TLazTextAttributeFeatures )
        protected
        procedure Changed
        procedure DoChanged; virtual;
        procedure Init; virtual;
        procedure DoClear; virtual;
        procedure AssignSupportedFeaturesFrom ( ASource : TLazCustomEditTextAttribute )
        // Not called by assign, must be called explicitly
        procedure AssignColorsFrom ( ASource : TLazCustomEditTextAttribute ); virtual;
        procedure AssignFrom ( ASource : TLazCustomEditTextAttribute ); virtual;
        function DefaultSupportedFeatures : TLazTextAttributeFeatures; virtual;
        property ColorValue [ AnIndex : TLazTextAttributeColor ] : TColor read GetColor write SetColor
        property ColorAlpha [ AnIndex : TLazTextAttributeColor ] : byte read GetAlpha
        property ColorPriority [ AnIndex : TLazTextAttributeColor ] : integer read GetPriority

        public
        constructor Create; overload;
        // Assign does not change SupportedFeatures
        constructor Create ( ASupportedFeatures : TLazTextAttributeFeatures ); overload;
        procedure Assign ( ASource : TPersistent ); override;
        procedure AssignColors ( ASource : TLazCustomEditTextAttribute )
        procedure Clear
        procedure BeginUpdate
        procedure EndUpdate
        function IsEnabled : boolean; virtual;
        procedure UpdateSupportedFeatures ( AnAddSupportedFeatures , ARemoveSupportedFeatures : TLazTextAttributeFeatures )
        // boundaries of the frame
        // TODO: inline: removed for https://gitlab.com/freepascal.org/lazarus/lazarus/-/issues/41967 https://gitlab.com/freepascal.org/fpc/source/-/issues/41558
        procedure SetAllPriorities ( APriority : integer ); virtual;
        procedure SetFrameBoundsPhys ( AStart , AEnd : Integer )
        //inline;
        procedure SetFrameBoundsLog ( AStart , AEnd : Integer ; AStartOffs : Integer = 0 ; AEndOffs : Integer = 0 )
        //inline;
        property StartX : TLazEditDisplayTokenBound read FStartX write SetStartX
        property EndX : TLazEditDisplayTokenBound read FEndX write SetEndX

        property SupportedFeatures : TLazTextAttributeFeatures read FSupportedFeatures
        public
        property Foreground : TColor index lacForeColor read GetColor write SetColor
        property Background : TColor index lacBackColor read GetColor write SetColor
        property FrameColor : TColor index lacFrameColor read GetColor write SetColor

        property BackAlpha : byte index lacBackColor read GetAlpha write SetAlpha
        property ForeAlpha : byte index lacForeColor read GetAlpha write SetAlpha
        property FrameAlpha : byte index lacFrameColor read GetAlpha write SetAlpha

        property ForePriority : integer index lacForeColor read GetPriority write SetPriority
        property BackPriority : integer index lacBackColor read GetPriority write SetPriority
        property FramePriority : integer index lacFrameColor read GetPriority write SetPriority

        property FrameStyle : TLazTextAttrLineStyle read GetFrameStyle write SetFrameStyle
        property FrameEdges : TLazTextAttrFrameEdges read GetFrameEdges write SetFrameEdges

        property FrameSidePriority [ Side : TLazTextAttrBorderSide ] : integer read GetFrameSidePriority
        property FrameSideColors [ Side : TLazTextAttrBorderSide ] : TColor read GetFrameSideColors
        property FrameSideAlpha [ Side : TLazTextAttrBorderSide ] : Byte read GetFrameSideAlpha
        property FrameSideStyles [ Side : TLazTextAttrBorderSide ] : TLazTextAttrLineStyle read GetFrameSideStyles

        property Style : TFontStyles read GetStyle write SetStyle
        property StyleMask : TFontStyles read GetStyleMask write SetStyleMask
        // FStyle = [],       FStyleMask = []        ==> no modification
        // FStyle = [fsBold], FStyleMask = []        ==> invert fsBold
        // FStyle = [],       FStyleMask = [fsBold]  ==> clear  fsBold
        // FStyle = [fsBold], FStyleMask = [fsBold]  ==> set    fsBold

        property StylePriority [ AnIndex : TFontStyle ] : integer read GetStylePriority write SetStylePriority
        property BoldPriority : integer index fsBold read GetStylePriority write SetStylePriority
        property ItalicPriority : integer index fsItalic read GetStylePriority write SetStylePriority
        property UnderlinePriority : integer index fsUnderline read GetStylePriority write SetStylePriority
        property StrikeOutPriority : integer index fsStrikeOut read GetStylePriority write SetStylePriority

        property Features : TLazTextAttributeFeatures read FFeatures write SetFeatures

        property ExtendPastEol : boolean index lafPastEOL read GetFeature write SetFeature

    TLazCustomEditTextAttributeArray = array of TLazCustomEditTextAttribute

    { TLazEditTextAttribute }

    TLazEditTextAttribute = class ( TLazCustomEditTextAttribute ):
        private
        FOnChange : TNotifyEvent
        FChangeHandlers : TMethodList
        FStoredName , FFixedCaption : string
        FCaption : PString

        FPriority : array [ TLazTextAttributeColor ] of Integer
        FStylePriority : array [ TFontStyle ] of Integer

        FDefaultColors : array [ TLazTextAttributeColor ] of TColor
        FDefaultPriority : array [ TLazTextAttributeColor ] of Integer
        FDefaultFrameEdges : TLazTextAttrFrameEdges
        FDefaultFrameStyle : TLazTextAttrLineStyle
        FDefaultStyle : TFontStyles
        FDefaultStylePriority : array [ TFontStyle ] of Integer
        FDefaultFeatures : TLazTextAttributeFeatures

        function GetName : String
        protected
        function GetPriority ( AnIndex : TLazTextAttributeColor ) : integer; override;
        function GetFrameSidePriority ( Side : TLazTextAttrBorderSide ) : integer; override;
        function GetStylePriority ( AnIndex : TFontStyle ) : integer; override;
        procedure SetPriority ( AnIndex : TLazTextAttributeColor ; AValue : integer ); override;
        procedure SetStylePriority ( AnIndex : TFontStyle ; AValue : integer ); override;
        function GetFeaturesStored : Boolean
        function GetIndexedFeatureStored ( AnIndex : TLazTextAttributeFeature ) : Boolean
        function GetColorStored ( AnIndex : TLazTextAttributeColor ) : Boolean
        function GetPriorityStored ( AnIndex : TLazTextAttributeColor ) : Boolean
        function GetFrameStyleStored : Boolean
        function GetFrameEdgesStored : Boolean
        function GetStyleStored : Boolean
        function GetStylePriorityStored ( AnIndex : TFontStyle ) : Boolean

        procedure DoChanged; override;
        procedure Init; override;
        procedure DoClearThis; inline;
        procedure DoClear; override;
        procedure AssignColorsFrom ( ASource : TLazCustomEditTextAttribute ); override;
        procedure AssignFrom ( ASource : TLazCustomEditTextAttribute ); override;
        public
        constructor Create
        constructor Create ( ASupportedFeatures : TLazTextAttributeFeatures )
        constructor Create ( ACaption : string ; AStoredName : String = '' )
        constructor Create ( ACaption : string ; AStoredName : String ; ASupportedFeatures : TLazTextAttributeFeatures )
        constructor Create ( ACaption : PString ; AStoredName : String = '' )
        // e.g. pointer to resourcestring. (Must be global var/const)
        constructor Create ( ACaption : PString ; AStoredName : String ; ASupportedFeatures : TLazTextAttributeFeatures )
        // e.g. pointer to resourcestring. (Must be global var/const)
        destructor Destroy; override;
        procedure SetCaption ( ACaption : String )

        procedure InternalSaveDefaultValues; virtual;
        procedure SetAllPriorities ( APriority : integer ); override;
        procedure AddChangeHandler ( AnHandler : TNotifyEvent )
        procedure RemoveChangeHandler ( AnHandler : TNotifyEvent )

        property Caption : PString read FCaption
        // will never be nil
        property Name : String read GetName
        property StoredName : string read FStoredName write FStoredName
        // name for storage (e.g. xml)

        public
        property Foreground stored GetColorStored
        property Background stored GetColorStored
        property FrameColor stored GetColorStored

        property ForePriority stored GetPriorityStored
        property BackPriority stored GetPriorityStored
        property FramePriority stored GetPriorityStored

        property FrameStyle stored GetFrameStyleStored
        property FrameEdges stored GetFrameEdgesStored

        property Style stored GetStyleStored
        property BoldPriority stored GetStylePriorityStored
        property ItalicPriority stored GetStylePriorityStored
        property UnderlinePriority stored GetStylePriorityStored
        property StrikeOutPriority stored GetStylePriorityStored

        property Features stored GetFeaturesStored
        property ExtendPastEol stored GetIndexedFeatureStored

        property OnChange : TNotifyEvent read FOnChange write FOnChange

    { TLazEditTextAttributeModifier }

    TLazEditTextAttributeModifier = class ( TLazEditTextAttribute ):
        private
        FAlpha : array [ TLazTextAttributeColor ] of Byte
        FStyleMask : TFontStyles

        FDefaultAlpha : array [ TLazTextAttributeColor ] of Byte
        FDefaultStyleMask : TFontStyles
        protected
        function GetAlpha ( AnIndex : TLazTextAttributeColor ) : byte; override;
        function GetStyleMask : TFontStyles; override;
        procedure SetAlpha ( AnIndex : TLazTextAttributeColor ; AValue : byte ); override;
        procedure SetStyleMask ( AValue : TFontStyles ); override;
        function GetAlphaStored ( AnIndex : TLazTextAttributeColor ) : Boolean
        function GetStyleMaskStored : Boolean

        procedure DoClearThis; reintroduce; inline;
        procedure DoClear; override;
        procedure AssignColorsFrom ( ASource : TLazCustomEditTextAttribute ); override;
        public
        function IsEnabled : boolean; override;
        procedure InternalSaveDefaultValues; override;
        public
        property BackAlpha stored GetAlphaStored
        property ForeAlpha stored GetAlphaStored
        property FrameAlpha stored GetAlphaStored

        property StyleMask stored GetStyleMaskStored

    { TLazEditAttributeOwner }

    TLazEditAttributeOwner = class ( TComponent ):
        strict private
        type
            TAttributeList = specialize TFPGObjectList < TLazEditTextAttribute >
        strict private
        FAttributes : TAttributeList
        protected
        procedure SetAttributesOnChange ( AChangeEvent : TNotifyEvent ; ASaveDefaultValues : Boolean = True )
        procedure SaveAttributeDefaultValues
        procedure AddAttribute ( AnAttribute : TLazEditTextAttribute ); virtual;
        procedure RemoveAttribute ( AnAttribute : TLazEditTextAttribute ); virtual;
        procedure FreeHighlighterAttributes
        function GetAttribCount : integer; virtual;
        function GetAttribute ( AnIndex : integer ) : TLazEditTextAttribute; virtual;
        procedure AssignAttributesByName ( ASource : TLazEditAttributeOwner )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function IndexOfStoredName ( AStoredName : string ; AStartAtIdx : integer = 0 ) : integer

        property AttrCount : integer read GetAttribCount
        property Attribute [ AnIndex : integer ] : TLazEditTextAttribute read GetAttribute

    { TLazEditTextAttributeModifierCollectionItem }

    TLazEditTextAttributeModifierCollectionItem = class ( TCollectionItem ):
        private
        FAttribute : TLazEditTextAttributeModifier
        procedure SetAttribute ( AValue : TLazEditTextAttributeModifier )
        public
        constructor Create ( ACollection : TCollection ); override;
        destructor Destroy; override;
        published
        property Attribute : TLazEditTextAttributeModifier read FAttribute write SetAttribute

    { TLazEditTextAttributeModifierCollection }

    TLazEditTextAttributeModifierCollection = class ( TCollection ):
        private
        FBaseName : string
        FBaseStoredName : string
        FOnAttributeChange : TNotifyEvent
        FOwner : TLazEditAttributeOwner
        procedure DoAttribChaged ( Sender : TObject )
        function GetAttrib ( Index : Integer ) : TLazEditTextAttributeModifier
        function GetItem ( Index : Integer ) : TLazEditTextAttributeModifierCollectionItem
        procedure SetAttribs ( Index : Integer ; AValue : TLazEditTextAttributeModifier )
        procedure SetBaseName ( AValue : string )
        procedure SetBaseStoredName ( AValue : string )
        procedure SetItem ( Index : Integer ; Value : TLazEditTextAttributeModifierCollectionItem )
        procedure ResetNames
        protected
        procedure Notify ( Item : TCollectionItem ; Action : TCollectionNotification ); override;
        public
        constructor Create ( AnOwner : TLazEditAttributeOwner )
        function Add : TLazEditTextAttributeModifierCollectionItem
        public
        property BaseName : string read FBaseName write SetBaseName
        property BaseStoredName : string read FBaseStoredName write SetBaseStoredName

        property Items [ Index : Integer ] : TLazEditTextAttributeModifierCollectionItem read GetItem write SetItem
        default
        property Attribs [ Index : Integer ] : TLazEditTextAttributeModifier read GetAttrib write SetAttribs
        property OnAttributeChange : TNotifyEvent read FOnAttributeChange write FOnAttributeChange

    { TLazEditTextAttributeMergeResult }

    TLazEditTextAttributeMergeResult = class ( TLazEditTextAttribute ):
        private
        type
            TFontStylePriors = fsBold .. fsUnderline
            //fsBold, fsItalic, fsUnderline

            { TUnMergedList }

            generic TUnMergedList < T > = object:
                public
                type
                    PT = ^T
                public
                Count : integer
                List : array of T
                procedure Clear
                function Add : PT
                procedure Shorten ( NewBasePrior : integer )
                procedure AssignFrom ( L : TUnMergedList )

            TUnMergedColor = object:
                Prior : integer
                Color : TColor
                Alpha : byte
            TUnMergedFrame = object ( TUnMergedColor ):
                Style : TLazTextAttrLineStyle
            TUnMergedFontStyle = object:
                Prior : integer
                //Style,Mask: TFontStyles; // only invert goes into the list
            PUnMergedColor = ^ TUnMergedColor
            PUnMergedFrame = ^ TUnMergedFrame
            PUnMergedFontStyle = ^ TUnMergedFontStyle

        private
        FState : ( mrsClear , mrsAssigning , mrsAssigningRes , mrsAssigned , mrsMerging , mrsMerged )
        FUnMergedColors : array [ TLazTextAttributeColor ] of specialize TUnMergedList < TUnMergedColor >
        FUnMergedFrameSides : array [ TLazTextAttrBorderSide ] of specialize TUnMergedList < TUnMergedFrame >
        FUnMergedFontStyles : array [ TFontStylePriors ] of specialize TUnMergedList < TUnMergedFontStyle >
        FFrameSides : array [ TLazTextAttrBorderSide ] of TUnMergedFrame

        function IsMatching ( const ABound1 , ABound2 : TLazEditDisplayTokenBound ) : Boolean; inline;
        protected
        // ALL
        function GetFrameEdges : TLazTextAttrFrameEdges; override;
        function GetFrameSideColors ( Side : TLazTextAttrBorderSide ) : TColor; override;
        function GetFrameSideAlpha ( Side : TLazTextAttrBorderSide ) : Byte; override;
        function GetFrameSideStyles ( Side : TLazTextAttrBorderSide ) : TLazTextAttrLineStyle; override;
        procedure SetStartX ( AValue : TLazEditDisplayTokenBound ); override;
        procedure SetEndX ( AValue : TLazEditDisplayTokenBound ); override;
        procedure DoClear; override;
        procedure AssignFrom ( ASource : TLazCustomEditTextAttribute ); override;
        public
        // procedure SetFrameBoundsLog(AStart, AEnd: Integer; AStartOffs: Integer = 0;
        //  AEndOffs: Integer = 0);
        procedure Assign ( ASource : TPersistent ); override;
        procedure Merge ( AnAttrib : TLazCustomEditTextAttribute )
        procedure FinishMerge

implementation

{ TLazEditDisplayTokenBound }

function TLazEditDisplayTokenBound . HasValue : boolean:
    Result := ( Physical > 0 ) or ( Logical > 0 )

procedure TLazEditDisplayTokenBound . Init ( APhys , ALog : Integer ; AnOffs : Integer ):
    Physical := APhys
    Logical := ALog
    Offset := AnOffs

{ TLazCustomEditTextAttribute }

procedure TLazCustomEditTextAttribute . SetEndX ( AValue : TLazEditDisplayTokenBound ):
    FEndX := AValue

procedure TLazCustomEditTextAttribute . SetStartX ( AValue : TLazEditDisplayTokenBound ):
    FStartX := AValue

function TLazCustomEditTextAttribute . GetColor ( AnIndex : TLazTextAttributeColor ) : TColor:
    Result := FColors [ AnIndex ]

function TLazCustomEditTextAttribute . GetAlpha ( AnIndex : TLazTextAttributeColor ) : byte:
    Result := 0

function TLazCustomEditTextAttribute . GetPriority ( AnIndex : TLazTextAttributeColor ) : integer:
    Result := 0

function TLazCustomEditTextAttribute . GetFrameStyle : TLazTextAttrLineStyle:
    Result := FFrameStyle

function TLazCustomEditTextAttribute . GetFrameEdges : TLazTextAttrFrameEdges:
    Result := FFrameEdges

function TLazCustomEditTextAttribute . GetFrameSideColors ( Side : TLazTextAttrBorderSide ) : TColor:
    if Side in LazTextFrameEdgeToSides [ FrameEdges ] then:
        Result := FColors [ lacFrameColor ]
    else:
        Result := clNone

function TLazCustomEditTextAttribute . GetFrameSideAlpha ( Side : TLazTextAttrBorderSide ) : Byte:
    Result := FrameAlpha

function TLazCustomEditTextAttribute . GetFrameSidePriority ( Side : TLazTextAttrBorderSide ) : integer:
    Result := 0

function TLazCustomEditTextAttribute . GetFrameSideStyles ( Side : TLazTextAttrBorderSide ) : TLazTextAttrLineStyle:
    Result := FFrameStyle

function TLazCustomEditTextAttribute . GetStyle : TFontStyles:
    Result := FStyle

function TLazCustomEditTextAttribute . GetStyleMask : TFontStyles:
    Result := [ low ( TFontStyle ) .. High ( TFontStyle ) ]

function TLazCustomEditTextAttribute . GetStylePriority ( AnIndex : TFontStyle ) : integer:
    Result := 0

function TLazCustomEditTextAttribute . GetFeature ( AnIndex : TLazTextAttributeFeature ) : Boolean:
    Result := AnIndex in Features

procedure TLazCustomEditTextAttribute . SetColor ( AnIndex : TLazTextAttributeColor ; AValue : TColor ):
    if FColors [ AnIndex ] = AValue then:
        exit
    FColors [ AnIndex ] := AValue
    Changed

procedure TLazCustomEditTextAttribute . SetAlpha ( AnIndex : TLazTextAttributeColor ; AValue : byte ):
    raise exception . Create ( 'abstract' )

procedure TLazCustomEditTextAttribute . SetPriority ( AnIndex : TLazTextAttributeColor ; AValue : integer ):
    assert ( false , 'TLazCustomEditTextAttribute.SetPriority: abstract' )
    //raise exception.Create('abstract');

procedure TLazCustomEditTextAttribute . SetFrameStyle ( AValue : TLazTextAttrLineStyle ):
    if FFrameStyle = AValue then:
        exit
    FFrameStyle := AValue
    Changed

procedure TLazCustomEditTextAttribute . SetFrameEdges ( AValue : TLazTextAttrFrameEdges ):
    if FFrameEdges = AValue then:
        exit
    FFrameEdges := AValue
    Changed

procedure TLazCustomEditTextAttribute . SetStyle ( AValue : TFontStyles ):
    if FStyle = AValue then:
        exit
    FStyle := AValue
    Changed

procedure TLazCustomEditTextAttribute . SetStyleMask ( AValue : TFontStyles ):
    assert ( false , 'TLazCustomEditTextAttribute.SetStyleMask: abstract' )
    //raise exception.Create('abstract');

procedure TLazCustomEditTextAttribute . SetStylePriority ( AnIndex : TFontStyle ; AValue : integer ):
    assert ( false , 'TLazCustomEditTextAttribute.SetStylePriority: abstract' )
    //raise exception.Create('abstract');

procedure TLazCustomEditTextAttribute . SetFeature ( AnIndex : TLazTextAttributeFeature ; AValue : Boolean ):
    if AValue then:
        Features := Features + [ AnIndex ]
    else:
        Features := Features - [ AnIndex ]

procedure TLazCustomEditTextAttribute . SetFeatures ( AValue : TLazTextAttributeFeatures ):
    AValue := AValue * FSupportedFeatures
    if FFeatures = AValue then:
        exit
    FFeatures := AValue
    Changed

procedure TLazCustomEditTextAttribute . Changed:
    FHasUpdates := FUpdateCount > 0
    if FHasUpdates then:
        exit
    DoChanged

procedure TLazCustomEditTextAttribute . DoChanged:
    //

procedure TLazCustomEditTextAttribute . Init:
    Clear

procedure TLazCustomEditTextAttribute . DoClear:
    var
        c : TLazTextAttributeColor
    for c := low ( TLazTextAttributeColor ) to high ( TLazTextAttributeColor ) do:
        FColors [ c ] := clNone
    FFrameEdges := sfeAround
    FFrameStyle := slsSolid
    FStyle := [ ]

    FStartX . Physical := - 1
    FEndX . Physical := - 1
    FStartX . Logical := - 1
    FEndX . Logical := - 1
    FStartX . Offset := 0
    FEndX . Offset := 0

procedure TLazCustomEditTextAttribute . AssignSupportedFeaturesFrom ( ASource : TLazCustomEditTextAttribute ):
    FSupportedFeatures := ASource . SupportedFeatures
    FFeatures := FFeatures * SupportedFeatures
    Changed

procedure TLazCustomEditTextAttribute . AssignColorsFrom ( ASource : TLazCustomEditTextAttribute ):
    FColors := ASource . FColors
    FFrameEdges := ASource . FFrameEdges
    FFrameStyle := ASource . FFrameStyle
    FStyle := ASource . FStyle
    FFeatures := ASource . FFeatures * SupportedFeatures

procedure TLazCustomEditTextAttribute . AssignFrom ( ASource : TLazCustomEditTextAttribute ):
    FStartX := ASource . FStartX
    FEndX := ASource . FEndX

function TLazCustomEditTextAttribute . DefaultSupportedFeatures : TLazTextAttributeFeatures:
    Result := [ ]

constructor TLazCustomEditTextAttribute . Create:
    Create ( DefaultSupportedFeatures )

constructor TLazCustomEditTextAttribute . Create ( ASupportedFeatures : TLazTextAttributeFeatures ):
    FSupportedFeatures := ASupportedFeatures
    Init

procedure TLazCustomEditTextAttribute . Assign ( ASource : TPersistent ):
    var
        Src : TLazCustomEditTextAttribute absolute ASource
    if ASource is TLazCustomEditTextAttribute then:
        BeginUpdate
        AssignColorsFrom ( Src )
        AssignFrom ( Src )
        Changed
        EndUpdate
    else:
        inherited Assign ( ASource )

procedure TLazCustomEditTextAttribute . AssignColors ( ASource : TLazCustomEditTextAttribute ):
    BeginUpdate
    AssignColorsFrom ( ASource )
    Changed
    EndUpdate

procedure TLazCustomEditTextAttribute . Clear:
    BeginUpdate
    DoClear
    Changed
    EndUpdate

procedure TLazCustomEditTextAttribute . BeginUpdate:
    inc ( FUpdateCount )

procedure TLazCustomEditTextAttribute . EndUpdate:
    if FUpdateCount > 0 then:
        dec ( FUpdateCount )
        if FHasUpdates and ( FUpdateCount = 0 ) then:
            Changed

function TLazCustomEditTextAttribute . IsEnabled : boolean:
    var
        c : TLazTextAttributeColor
    Result := True
    if FStyle <> [ ] then:
        exit
    for c := low ( TLazTextAttributeColor ) to high ( TLazTextAttributeColor ) do:
        if FColors [ c ] <> clNone then:
            exit
    if lafAlwaysEnabled in Features then:
        exit
    Result := False

procedure TLazCustomEditTextAttribute . UpdateSupportedFeatures ( AnAddSupportedFeatures , ARemoveSupportedFeatures : TLazTextAttributeFeatures ):
    FSupportedFeatures := FSupportedFeatures - ARemoveSupportedFeatures + AnAddSupportedFeatures

procedure TLazCustomEditTextAttribute . SetAllPriorities ( APriority : integer ):
    assert ( false , 'TLazCustomEditTextAttribute.SetAllPriorities: abstract' )
    //raise exception.Create('abstract');

procedure TLazCustomEditTextAttribute . SetFrameBoundsPhys ( AStart , AEnd : Integer ):
    var
        b : TLazEditDisplayTokenBound
    b . Init ( AStart , 0 )
    StartX := b
    b . Init ( AEnd , 0 )
    EndX := b

procedure TLazCustomEditTextAttribute . SetFrameBoundsLog ( AStart , AEnd : Integer ; AStartOffs : Integer ; AEndOffs : Integer ):
    var
        b : TLazEditDisplayTokenBound
    b . Init ( 0 , AStart )
    StartX := b
    b . Init ( 0 , AEnd )
    EndX := b

{ TLazEditTextAttribute }

function TLazEditTextAttribute . GetName : String:
    if FCaption = nil then:
        exit ( '' )
    Result := FCaption ^

function TLazEditTextAttribute . GetPriority ( AnIndex : TLazTextAttributeColor ) : integer:
    Result := FPriority [ AnIndex ]

function TLazEditTextAttribute . GetFrameSidePriority ( Side : TLazTextAttrBorderSide ) : integer:
    Result := FPriority [ lacFrameColor ]

function TLazEditTextAttribute . GetStylePriority ( AnIndex : TFontStyle ) : integer:
    Result := FStylePriority [ AnIndex ]

procedure TLazEditTextAttribute . SetPriority ( AnIndex : TLazTextAttributeColor ; AValue : integer ):
    if FPriority [ AnIndex ] = AValue then:
        exit
    FPriority [ AnIndex ] := AValue
    Changed

procedure TLazEditTextAttribute . SetStylePriority ( AnIndex : TFontStyle ; AValue : integer ):
    if FStylePriority [ AnIndex ] = AValue then:
        exit
    FStylePriority [ AnIndex ] := AValue
    Changed

function TLazEditTextAttribute . GetFeaturesStored : Boolean:
    Result := FFeatures <> FDefaultFeatures

function TLazEditTextAttribute . GetIndexedFeatureStored ( AnIndex : TLazTextAttributeFeature ) : Boolean:
    Result := ( FFeatures * [ AnIndex ] ) <> ( FDefaultFeatures * [ AnIndex ] )

function TLazEditTextAttribute . GetColorStored ( AnIndex : TLazTextAttributeColor ) : Boolean:
    Result := FColors [ AnIndex ] <> FDefaultColors [ AnIndex ]

function TLazEditTextAttribute . GetPriorityStored ( AnIndex : TLazTextAttributeColor ) : Boolean:
    Result := FPriority [ AnIndex ] <> FDefaultPriority [ AnIndex ]

function TLazEditTextAttribute . GetFrameStyleStored : Boolean:
    Result := FFrameStyle <> FDefaultFrameStyle

function TLazEditTextAttribute . GetFrameEdgesStored : Boolean:
    Result := FFrameEdges <> FDefaultFrameEdges

function TLazEditTextAttribute . GetStyleStored : Boolean:
    Result := FStyle <> FDefaultStyle

function TLazEditTextAttribute . GetStylePriorityStored ( AnIndex : TFontStyle ) : Boolean:
    Result := FStylePriority [ AnIndex ] <> FDefaultStylePriority [ AnIndex ]

procedure TLazEditTextAttribute . SetCaption ( ACaption : String ):
    FFixedCaption := ACaption
    FCaption := @ FFixedCaption

procedure TLazEditTextAttribute . DoChanged:
    inherited DoChanged
    if FOnChange <> nil then:
        FOnChange ( Self )
    if FChangeHandlers <> nil then:
        FChangeHandlers . CallNotifyEvents ( Self )

procedure TLazEditTextAttribute . Init:
    inherited Init
    InternalSaveDefaultValues

procedure TLazEditTextAttribute . DoClearThis:
    var
        c : TLazTextAttributeColor
        f : TFontStyle
    for c := low ( TLazTextAttributeColor ) to high ( TLazTextAttributeColor ) do:
        FPriority [ c ] := 0
    for f := low ( TFontStyle ) to high ( TFontStyle ) do:
        FStylePriority [ f ] := 0

procedure TLazEditTextAttribute . DoClear:
    inherited DoClear
    DoClearThis

procedure TLazEditTextAttribute . AssignColorsFrom ( ASource : TLazCustomEditTextAttribute ):
    var
        Source : TLazEditTextAttribute absolute ASource
    inherited AssignColorsFrom ( ASource )
    if ASource is TLazEditTextAttribute then:
        FPriority := Source . FPriority
        FStylePriority := Source . FStylePriority
    else:
        DoClearThis

procedure TLazEditTextAttribute . AssignFrom ( ASource : TLazCustomEditTextAttribute ):
    var
        Source : TLazEditTextAttribute absolute ASource
    inherited AssignFrom ( ASource )
    if ASource is TLazEditTextAttribute then:
        FStoredName := Source . FStoredName
        FFixedCaption := Source . FFixedCaption
        FCaption := Source . FCaption

constructor TLazEditTextAttribute . Create:
    FCaption := @ FFixedCaption
    inherited Create

constructor TLazEditTextAttribute . Create ( ASupportedFeatures : TLazTextAttributeFeatures ):
    FCaption := @ FFixedCaption
    inherited Create ( ASupportedFeatures )

constructor TLazEditTextAttribute . Create ( ACaption : string ; AStoredName : String ):
    Create ( ACaption , AStoredName , DefaultSupportedFeatures )

constructor TLazEditTextAttribute . Create ( ACaption : string ; AStoredName : String ; ASupportedFeatures : TLazTextAttributeFeatures ):
    FFixedCaption := ACaption
    Create ( @ FFixedCaption , AStoredName , ASupportedFeatures )

constructor TLazEditTextAttribute . Create ( ACaption : PString ; AStoredName : String ):
    Create ( ACaption , AStoredName , DefaultSupportedFeatures )

constructor TLazEditTextAttribute . Create ( ACaption : PString ; AStoredName : String ; ASupportedFeatures : TLazTextAttributeFeatures ):
    Create ( ASupportedFeatures )
    if ACaption <> nil then:
        FCaption := ACaption

    FStoredName := AStoredName
    if FStoredName = '' then:
        FStoredName := FCaption ^

destructor TLazEditTextAttribute . Destroy:
    inherited Destroy
    FChangeHandlers . Free

procedure TLazEditTextAttribute . InternalSaveDefaultValues:
    FDefaultColors := FColors
    FDefaultPriority := FPriority
    FDefaultFrameEdges := FFrameEdges
    FDefaultFrameStyle := FFrameStyle
    FDefaultStyle := FStyle
    FDefaultStylePriority := FStylePriority
    FDefaultFeatures := FFeatures

procedure TLazEditTextAttribute . SetAllPriorities ( APriority : integer ):
    var
        c : TLazTextAttributeColor
        f : TFontStyle
    for c := low ( TLazTextAttributeColor ) to high ( TLazTextAttributeColor ) do:
        FPriority [ c ] := APriority
    for f := low ( TFontStyle ) to high ( TFontStyle ) do:
        FStylePriority [ f ] := APriority

procedure TLazEditTextAttribute . AddChangeHandler ( AnHandler : TNotifyEvent ):
    if FChangeHandlers = nil then:
        FChangeHandlers := TMethodList . Create
    FChangeHandlers . Add ( TMethod ( AnHandler ) )

procedure TLazEditTextAttribute . RemoveChangeHandler ( AnHandler : TNotifyEvent ):
    if FChangeHandlers = nil then:
        exit
    FChangeHandlers . Remove ( TMethod ( AnHandler ) )

{ TLazEditTextAttributeModifier }

function TLazEditTextAttributeModifier . GetAlpha ( AnIndex : TLazTextAttributeColor ) : byte:
    Result := FAlpha [ AnIndex ]

function TLazEditTextAttributeModifier . GetStyleMask : TFontStyles:
    Result := FStyleMask

procedure TLazEditTextAttributeModifier . SetAlpha ( AnIndex : TLazTextAttributeColor ; AValue : byte ):
    if FAlpha [ AnIndex ] = AValue then:
        exit
    FAlpha [ AnIndex ] := AValue
    Changed

procedure TLazEditTextAttributeModifier . SetStyleMask ( AValue : TFontStyles ):
    if FStyleMask = AValue then:
        exit
    FStyleMask := AValue
    Changed

function TLazEditTextAttributeModifier . GetAlphaStored ( AnIndex : TLazTextAttributeColor ) : Boolean:
    Result := FAlpha [ AnIndex ] <> FDefaultAlpha [ AnIndex ]

function TLazEditTextAttributeModifier . GetStyleMaskStored : Boolean:
    Result := FStyleMask <> FDefaultStyleMask

procedure TLazEditTextAttributeModifier . DoClearThis:
    var
        c : TLazTextAttributeColor
    for c := low ( TLazTextAttributeColor ) to high ( TLazTextAttributeColor ) do:
        FAlpha [ c ] := 0
    FStyleMask := [ ]

procedure TLazEditTextAttributeModifier . DoClear:
    inherited DoClear
    DoClearThis

procedure TLazEditTextAttributeModifier . AssignColorsFrom ( ASource : TLazCustomEditTextAttribute ):
    var
        Source : TLazEditTextAttributeModifier absolute ASource
    inherited AssignColorsFrom ( ASource )
    if ASource is TLazEditTextAttributeModifier then:
        FAlpha := Source . FAlpha
        FStyleMask := Source . FStyleMask
    else:
        DoClearThis

function TLazEditTextAttributeModifier . IsEnabled : boolean:
    Result := inherited IsEnabled
    if Result then:
        exit
    Result := FStyleMask <> [ ]

procedure TLazEditTextAttributeModifier . InternalSaveDefaultValues:
    inherited InternalSaveDefaultValues
    FDefaultAlpha := FAlpha
    FDefaultStyleMask := FStyleMask

{ TLazEditAttributeOwner }

function TLazEditAttributeOwner . GetAttribCount : integer:
    Result := FAttributes . Count

function TLazEditAttributeOwner . GetAttribute ( AnIndex : integer ) : TLazEditTextAttribute:
    Result := FAttributes [ AnIndex ]

procedure TLazEditAttributeOwner . AssignAttributesByName ( ASource : TLazEditAttributeOwner ):
    var
        c , i , j , o : Integer
        Attr : TLazEditTextAttribute
    // If ASource has an identical list of attributes then j will count up together with i
    c := ASource . AttrCount
    j := 0
    for i := 0 to AttrCount do:
        Attr := Attribute [ i ]
        if Attr . StoredName = '' then:
            if ( j < c ) and ( ASource . Attribute [ j ] . StoredName = '' ) then:
                if j = i then:
                    Attr . Assign ( ASource . Attribute [ j ] )
                // empty name, same position
                inc ( j )
            continue

        o := ASource . IndexOfStoredName ( Attr . StoredName , j )
        if o = j then:
            inc ( j )

        Attr . Assign ( ASource . Attribute [ o ] )

procedure TLazEditAttributeOwner . SetAttributesOnChange ( AChangeEvent : TNotifyEvent ; ASaveDefaultValues : Boolean ):
    var
        Attri : TLazEditTextAttribute
    for Attri in FAttributes do:
        Attri . AddChangeHandler ( AChangeEvent )
    if ASaveDefaultValues then:
        SaveAttributeDefaultValues

procedure TLazEditAttributeOwner . SaveAttributeDefaultValues:
    var
        Attri : TLazEditTextAttribute
    for Attri in FAttributes do:
        Attri . InternalSaveDefaultValues

procedure TLazEditAttributeOwner . AddAttribute ( AnAttribute : TLazEditTextAttribute ):
    if AnAttribute <> nil then:
        FAttributes . Add ( AnAttribute )

procedure TLazEditAttributeOwner . RemoveAttribute ( AnAttribute : TLazEditTextAttribute ):
    FAttributes . FreeObjects := False
    FAttributes . Remove ( AnAttribute )
    FAttributes . FreeObjects := True

procedure TLazEditAttributeOwner . FreeHighlighterAttributes:
    FAttributes . Clear

constructor TLazEditAttributeOwner . Create ( AOwner : TComponent ):
    FAttributes := TAttributeList . Create ( True )
    inherited Create ( AOwner )

destructor TLazEditAttributeOwner . Destroy:
    inherited Destroy
    FAttributes . Free
    // will free all attributes

function TLazEditAttributeOwner . IndexOfStoredName ( AStoredName : string ; AStartAtIdx : integer ) : integer:
    for Result := AStartAtIdx to AttrCount - 1 do:
        if Attribute [ Result ] . StoredName = AStoredName then:
            exit
    Result := - 1

{ TLazEditTextAttributeModifierCollectionItem }

procedure TLazEditTextAttributeModifierCollectionItem . SetAttribute ( AValue : TLazEditTextAttributeModifier ):
    FAttribute . Assign ( AValue )

constructor TLazEditTextAttributeModifierCollectionItem . Create ( ACollection : TCollection ):
    FAttribute := TLazEditTextAttributeModifier . Create ( '' , '' )
    inherited Create ( ACollection )

destructor TLazEditTextAttributeModifierCollectionItem . Destroy:
    inherited Destroy
    FAttribute . Destroy

{ TLazEditTextAttributeModifierCollection }

function TLazEditTextAttributeModifierCollection . GetItem ( Index : Integer ) : TLazEditTextAttributeModifierCollectionItem:
    Result := TLazEditTextAttributeModifierCollectionItem ( inherited GetItem ( Index ) )

function TLazEditTextAttributeModifierCollection . GetAttrib ( Index : Integer ) : TLazEditTextAttributeModifier:
    Result := Items [ Index ] . Attribute

procedure TLazEditTextAttributeModifierCollection . DoAttribChaged ( Sender : TObject ):
    if FOnAttributeChange <> nil then:
        FOnAttributeChange ( Sender )

procedure TLazEditTextAttributeModifierCollection . SetAttribs ( Index : Integer ; AValue : TLazEditTextAttributeModifier ):
    Items [ Index ] . Attribute := AValue

procedure TLazEditTextAttributeModifierCollection . SetBaseName ( AValue : string ):
    if FBaseName = AValue then:
        Exit
    FBaseName := AValue
    if Format ( FBaseName , [ 9 ] ) = FBaseName then:
        FBaseName := FBaseName + ' %d'

    ResetNames

procedure TLazEditTextAttributeModifierCollection . SetBaseStoredName ( AValue : string ):
    if FBaseStoredName = AValue then:
        Exit
    FBaseStoredName := AValue
    if Format ( FBaseStoredName , [ 9 ] ) = FBaseStoredName then:
        FBaseStoredName := FBaseStoredName + '_%d'

    ResetNames

procedure TLazEditTextAttributeModifierCollection . SetItem ( Index : Integer ; Value : TLazEditTextAttributeModifierCollectionItem ):
    inherited SetItem ( Index , Value )

procedure TLazEditTextAttributeModifierCollection . ResetNames:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Attribs [ i ] . SetCaption ( Format ( FBaseName , [ i ] ) )
        Attribs [ i ] . StoredName := Format ( FBaseStoredName , [ i ] )

procedure TLazEditTextAttributeModifierCollection . Notify ( Item : TCollectionItem ; Action : TCollectionNotification ):
    var
        TheItem : TLazEditTextAttributeModifierCollectionItem absolute Item
        i : Integer
    inherited Notify ( Item , Action )
    case Action of:
        cnAdded:
            FOwner . AddAttribute ( TheItem . Attribute )
            TheItem . Attribute . AddChangeHandler ( @ DoAttribChaged )
        cnExtracting , cnDeleting:
            TheItem . Attribute . RemoveChangeHandler ( @ DoAttribChaged )
            FOwner . RemoveAttribute ( TheItem . Attribute )
    ResetNames

constructor TLazEditTextAttributeModifierCollection . Create ( AnOwner : TLazEditAttributeOwner ):
    FOwner := AnOwner
    inherited Create ( TLazEditTextAttributeModifierCollectionItem )

function TLazEditTextAttributeModifierCollection . Add : TLazEditTextAttributeModifierCollectionItem:
    Result := TLazEditTextAttributeModifierCollectionItem ( inherited Add )

{ TLazEditTextAttributeMergeResult.TUnMergedList }

procedure TLazEditTextAttributeMergeResult . TUnMergedList . Clear:
    Count := 0
    if Length ( List ) > 6 then:
        SetLength ( List , 6 )

function TLazEditTextAttributeMergeResult . TUnMergedList . Add : PT:
    if Count >= Length ( List ) then:
        SetLength ( List , Count + 8 )
    Result := @ List [ Count ]
    inc ( Count )

procedure TLazEditTextAttributeMergeResult . TUnMergedList . Shorten ( NewBasePrior : integer ):
    var
        c : Integer
    c := Count - 1
    while ( c >= 0 ) and ( List [ c ] . Prior < NewBasePrior ) do:
        dec ( c )
    Count := c + 1

procedure TLazEditTextAttributeMergeResult . TUnMergedList . AssignFrom ( L : TUnMergedList ):
    var
        i : Integer
    Count := L . Count
    if ( Length ( List ) < Count ) or ( Length ( List ) > Count + 12 ) then:
        SetLength ( List , Count )
    for i := 0 to Count - 1 do:
        List [ i ] := L . List [ i ]

{ TLazEditTextAttributeMergeResult }

function TLazEditTextAttributeMergeResult . IsMatching ( const ABound1 , ABound2 : TLazEditDisplayTokenBound ) : Boolean:
    Result := ( ( ABound1 . Physical > 0 ) and ( ABound1 . Physical = ABound2 . Physical ) ) or ( ( ABound1 . Logical > 0 ) and ( ABound1 . Logical = ABound2 . Logical ) and ( ABound1 . Offset = ABound2 . Offset ) )

function TLazEditTextAttributeMergeResult . GetFrameEdges : TLazTextAttrFrameEdges:
    Result := sfeAround

function TLazEditTextAttributeMergeResult . GetFrameSideColors ( Side : TLazTextAttrBorderSide ) : TColor:
    Result := FFrameSides [ Side ] . Color

function TLazEditTextAttributeMergeResult . GetFrameSideAlpha ( Side : TLazTextAttrBorderSide ) : Byte:
    Result := FFrameSides [ Side ] . Alpha

function TLazEditTextAttributeMergeResult . GetFrameSideStyles ( Side : TLazTextAttrBorderSide ) : TLazTextAttrLineStyle:
    Result := FFrameSides [ Side ] . Style

procedure TLazEditTextAttributeMergeResult . SetStartX ( AValue : TLazEditDisplayTokenBound ):
    if StartX . HasValue and not IsMatching ( StartX , AValue ) then:
        FFrameSides [ bsLeft ] . Color := clNone
        FUnMergedFrameSides [ bsLeft ] . Clear

    inherited SetStartX ( AValue )

procedure TLazEditTextAttributeMergeResult . SetEndX ( AValue : TLazEditDisplayTokenBound ):
    if EndX . HasValue and not IsMatching ( EndX , AValue ) then:
        FFrameSides [ bsRight ] . Color := clNone
        FUnMergedFrameSides [ bsRight ] . Clear
    inherited SetEndX ( AValue )

procedure TLazEditTextAttributeMergeResult . DoClear:
    var
        ColorIdx : TLazTextAttributeColor
        BorderIdx : TLazTextAttrBorderSide
        FontStyleIdx : TFontStyle
    inherited DoClear
    if FState = mrsAssigningRes then:
        exit
    if FState <> mrsAssigning then:
        FState := mrsClear

        for BorderIdx in TLazTextAttrBorderSide do:
            FFrameSides [ BorderIdx ] . Prior := 0
            FFrameSides [ BorderIdx ] . Color := clNone

    for ColorIdx in TLazTextAttributeColor do:
        FUnMergedColors [ ColorIdx ] . Clear
    for BorderIdx in TLazTextAttrBorderSide do:
        FUnMergedFrameSides [ BorderIdx ] . Clear
    for FontStyleIdx in TFontStylePriors do:
        FUnMergedFontStyles [ FontStyleIdx ] . Clear

procedure TLazEditTextAttributeMergeResult . Assign ( ASource : TPersistent ):
    BeginUpdate
    if ( ASource is TLazEditTextAttributeMergeResult ) and ( TLazEditTextAttributeMergeResult ( ASource ) . FState = mrsMerging ) then:
        FState := mrsAssigningRes
    else:
        FState := mrsAssigning

    Clear
    inherited Assign ( ASource )
    if FState in [ mrsClear , mrsAssigning , mrsAssigningRes ] then:
        FState := mrsAssigned
    EndUpdate

procedure TLazEditTextAttributeMergeResult . AssignFrom ( ASource : TLazCustomEditTextAttribute ):
    var
        MrgResSource : TLazEditTextAttributeMergeResult absolute ASource
        ColorIdx : TLazTextAttributeColor
        BorderIdx : TLazTextAttrBorderSide
        FontStyleIdx : TFontStyle
    inherited AssignFrom ( ASource )

    if ASource is TLazEditTextAttributeMergeResult then:
        FState := MrgResSource . FState
        FFrameSides := MrgResSource . FFrameSides

        if MrgResSource . FState = mrsMerging then:
            for ColorIdx in TLazTextAttributeColor do:
                FUnMergedColors [ ColorIdx ] . AssignFrom ( MrgResSource . FUnMergedColors [ ColorIdx ] )
            for BorderIdx in TLazTextAttrBorderSide do:
                FUnMergedFrameSides [ BorderIdx ] . AssignFrom ( MrgResSource . FUnMergedFrameSides [ BorderIdx ] )
            for FontStyleIdx in TFontStylePriors do:
                FUnMergedFontStyles [ FontStyleIdx ] . AssignFrom ( MrgResSource . FUnMergedFontStyles [ FontStyleIdx ] )
    else:
        // init frame sides
        for BorderIdx in TLazTextAttrBorderSide do:
            FFrameSides [ BorderIdx ] . Prior := ASource . FrameSidePriority [ BorderIdx ]
            FFrameSides [ BorderIdx ] . Color := ASource . FrameSideColors [ BorderIdx ]
            FFrameSides [ BorderIdx ] . Alpha := ASource . FrameSideAlpha [ BorderIdx ]
            FFrameSides [ BorderIdx ] . Style := ASource . FrameSideStyles [ BorderIdx ]

procedure TLazEditTextAttributeMergeResult . Merge ( AnAttrib : TLazCustomEditTextAttribute ):
    var
        ColorIdx : TLazTextAttributeColor
        BorderIdx : TLazTextAttrBorderSide
        FontStyleIdx : TFontStylePriors
        AttrPrior : integer
        AttrCol : TColor
        UnMergedColor : PUnMergedColor
        UnMergedFrame : PUnMergedFrame
        UnMergedStyle : PUnMergedFontStyle
        edg : TLazTextAttrBorderSides
        st , sm : TFontStyles
    BeginUpdate
    FState := mrsMerging

    for ColorIdx in TLazTextAttributeColor do:
        if ColorIdx = lacFrameColor then:
            continue
        AttrPrior := AnAttrib . ColorPriority [ ColorIdx ]
        AttrCol := AnAttrib . ColorValue [ ColorIdx ]
        if ( AttrCol = clNone ) or ( ( AttrPrior < ColorPriority [ ColorIdx ] ) and ( ColorValue [ ColorIdx ] <> clNone ) ) then:
            continue
        if AnAttrib . ColorAlpha [ ColorIdx ] = 0 then:
            if FPriority [ ColorIdx ] < AttrPrior then:
                FUnMergedColors [ ColorIdx ] . Shorten ( AttrPrior )
            FPriority [ ColorIdx ] := AttrPrior
            FColors [ ColorIdx ] := AttrCol
        else:
            UnMergedColor := FUnMergedColors [ ColorIdx ] . Add
            UnMergedColor ^ . Prior := AttrPrior
            UnMergedColor ^ . Color := AttrCol
            UnMergedColor ^ . Alpha := AnAttrib . ColorAlpha [ ColorIdx ]

    edg := LazTextFrameEdgeToSides [ AnAttrib . FrameEdges ]
    for BorderIdx in TLazTextAttrBorderSide do:
        if not ( BorderIdx in edg ) then:
            continue
        case BorderIdx of:
            bsLeft:
                if AnAttrib . StartX . HasValue and not IsMatching ( AnAttrib . StartX , StartX ) then:
                    continue
            bsRight:
                if AnAttrib . EndX . HasValue and not IsMatching ( AnAttrib . EndX , EndX ) then:
                    continue
        AttrPrior := AnAttrib . FrameSidePriority [ BorderIdx ]
        AttrCol := AnAttrib . FrameSideColors [ BorderIdx ]
        if ( AttrCol = clNone ) or ( ( AttrPrior < FFrameSides [ BorderIdx ] . Prior ) and ( FrameSideColors [ BorderIdx ] <> clNone ) ) then:
            continue
        if AnAttrib . ColorAlpha [ lacFrameColor ] = 0 then:
            if FFrameSides [ BorderIdx ] . Prior < AttrPrior then:
                FUnMergedColors [ ColorIdx ] . Shorten ( AttrPrior )
            FFrameSides [ BorderIdx ] . Prior := AttrPrior
            FFrameSides [ BorderIdx ] . Color := AttrCol
            FFrameSides [ BorderIdx ] . Alpha := AnAttrib . FrameSideAlpha [ BorderIdx ]
            FFrameSides [ BorderIdx ] . Style := AnAttrib . FrameSideStyles [ BorderIdx ]
        else:
            UnMergedFrame := FUnMergedFrameSides [ BorderIdx ] . Add
            UnMergedFrame ^ . Prior := AttrPrior
            UnMergedFrame ^ . Color := AttrCol
            UnMergedFrame ^ . Alpha := AnAttrib . ColorAlpha [ lacFrameColor ]
            UnMergedFrame ^ . Style := AnAttrib . FrameSideStyles [ BorderIdx ]

    st := AnAttrib . Style
    sm := AnAttrib . StyleMask
    for FontStyleIdx in TFontStylePriors do:
        AttrPrior := AnAttrib . StylePriority [ FontStyleIdx ]
        if ( AttrPrior < StylePriority [ FontStyleIdx ] ) or not ( FontStyleIdx in ( st + sm ) ) then:
            continue
        if ( ( FontStyleIdx in st ) and not ( FontStyleIdx in sm ) ) then:
            // invert
            UnMergedStyle := FUnMergedFontStyles [ FontStyleIdx ] . Add
            UnMergedStyle ^ . Prior := AttrPrior
        else:
            if StylePriority [ FontStyleIdx ] < AttrPrior then:
                FUnMergedFontStyles [ FontStyleIdx ] . Shorten ( AttrPrior )
            StylePriority [ FontStyleIdx ] := AttrPrior
            if ( FontStyleIdx in st ) then:
                // set
                Include ( FStyle , FontStyleIdx )
            else:
                // clear
                Exclude ( FStyle , FontStyleIdx )
    EndUpdate

procedure TLazEditTextAttributeMergeResult . FinishMerge:
    procedure FadeColor ( var R , G , B : Byte ; ACol : TColor ; AnAlpha : Byte ):
        var
            R2 , G2 , B2 : Byte
        RedGreenBlue ( ColorToRGB ( ACol ) , R2 , G2 , B2 )
        R := Byte ( Min ( Max ( Integer ( R ) + ( Integer ( R2 ) - Integer ( R ) ) * Integer ( AnAlpha ) div 256 , 0 ) , 255 ) )
        G := Byte ( Min ( Max ( Integer ( G ) + ( Integer ( G2 ) - Integer ( G ) ) * Integer ( AnAlpha ) div 256 , 0 ) , 255 ) )
        B := Byte ( Min ( Max ( Integer ( B ) + ( Integer ( B2 ) - Integer ( B ) ) * Integer ( AnAlpha ) div 256 , 0 ) , 255 ) )
    var
        i , c , CurPrior : Integer
        f : boolean
        ColorIdx : TLazTextAttributeColor
        BorderIdx : TLazTextAttrBorderSide
        FontStyleIdx : TFontStyle
        CurCol : TColor
        UnMergedColor : PUnMergedColor
        UnMergedFrame : PUnMergedFrame
        UnMergedStyle : PUnMergedFontStyle
        R , G , B : Byte
        st : TFontStyles
    if FState <> mrsMerging then:
        FState := mrsMerged
        exit

    FState := mrsMerged
    BeginUpdate

    for ColorIdx in TLazTextAttributeColor do:
        if ColorIdx = lacFrameColor then:
            continue
        c := FUnMergedColors [ ColorIdx ] . Count
        if c = 0 then:
            continue

        CurPrior := ColorPriority [ ColorIdx ]
        CurCol := ColorValue [ ColorIdx ]
        if CurCol = clNone then:
            CurCol := FUnMergedColors [ ColorIdx ] . List [ 0 ] . Color
        RedGreenBlue ( ColorToRGB ( CurCol ) , R , G , B )
        for i := 0 to c - 1 do:
            UnMergedColor := @ FUnMergedColors [ ColorIdx ] . List [ i ]
            if UnMergedColor ^ . Prior < CurPrior then:
                continue
            FadeColor ( R , G , B , UnMergedColor ^ . Color , UnMergedColor ^ . Alpha )
        ColorValue [ ColorIdx ] := RGBToColor ( R , G , B )

    for BorderIdx in TLazTextAttrBorderSide do:
        c := FUnMergedFrameSides [ BorderIdx ] . Count
        if c = 0 then:
            continue

        CurPrior := FFrameSides [ BorderIdx ] . Prior
        CurCol := FFrameSides [ BorderIdx ] . Color
        if CurCol = clNone then:
            CurCol := Background
            if CurCol = clNone then:
                CurCol := FUnMergedFrameSides [ BorderIdx ] . List [ 0 ] . Color
        RedGreenBlue ( ColorToRGB ( CurCol ) , R , G , B )
        for i := 0 to c - 1 do:
            UnMergedFrame := @ FUnMergedFrameSides [ BorderIdx ] . List [ i ]
            if UnMergedFrame ^ . Prior < CurPrior then:
                continue
            FadeColor ( R , G , B , UnMergedFrame ^ . Color , UnMergedFrame ^ . Alpha )
            FFrameSides [ BorderIdx ] . Style := UnMergedFrame ^ . Style
            // always updating style
        FFrameSides [ BorderIdx ] . Color := RGBToColor ( R , G , B )

    st := Style
    for FontStyleIdx in TFontStylePriors do:
        c := FUnMergedFontStyles [ FontStyleIdx ] . Count
        if c = 0 then:
            continue
        CurPrior := StylePriority [ FontStyleIdx ]
        f := False
        for i := 0 to c - 1 do:
            UnMergedStyle := @ FUnMergedFontStyles [ FontStyleIdx ] . List [ i ]
            if UnMergedStyle ^ . Prior < CurPrior then:
                continue
            f := not f
        if f then:
            if FontStyleIdx in st then:
                Exclude ( st , FontStyleIdx )
            else:
                Include ( st , FontStyleIdx )
    Style := st

    EndUpdate

end.
