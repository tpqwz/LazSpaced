{

 Axis transformations.

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Authors: Alexander Klenin

}
unit TATransformations

{$MODE ObjFPC}
{$H+}

interface

uses Classes , SysUtils , TAChartUtils

type

    TChartAxisTransformations = class

    { TAxisTransform }

    TAxisTransform = class ( TIndexedComponent ):
        strict private
        FEnabled : Boolean
        FTransformations : TChartAxisTransformations
        procedure SetEnabled ( AValue : Boolean )
        procedure SetTransformations ( AValue : TChartAxisTransformations )
        protected
        procedure ReadState ( Reader : TReader ); override;
        procedure SetParentComponent ( AParent : TComponent ); override;
        protected
        procedure Changed
        function GetIndex : Integer; override;
        procedure SetIndex ( AValue : Integer ); override;
        protected
        FDrawData : TDrawDataItem
        procedure ClearBounds; virtual;
        function GetDrawDataClass : TDrawDataItemClass; virtual;
        procedure SetChart ( AChart : TObject )
        procedure UpdateBounds ( var AMin , AMax : Double ); virtual;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        function GetParentComponent : TComponent; override;
        function HasParent : Boolean; override;
        public
        function AxisToGraph ( AX : Double ) : Double; virtual;
        function GraphToAxis ( AX : Double ) : Double; virtual;
        property Transformations : TChartAxisTransformations read FTransformations write SetTransformations
        published
        property Enabled : Boolean read FEnabled write SetEnabled default true

    TAxisTransformClass = class of TAxisTransform

    {$IFNDEF fpdoc}
    // Workaround for issue #18549.
    TAxisTransformEnumerator = specialize TTypedFPListEnumerator < TAxisTransform >
    {$ENDIF}

    TAxisTransformList = class ( TIndexedComponentList ):
        public
        function GetEnumerator : TAxisTransformEnumerator

    { TChartAxisTransformations }

    TChartAxisTransformations = class ( TComponent ):
        strict private
        FBroadcaster : TBroadcaster
        FList : TAxisTransformList
        protected
        procedure SetName ( const AValue : TComponentName ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        procedure GetChildren ( Proc : TGetChildProc ; Root : TComponent ); override;
        procedure SetChildOrder ( Child : TComponent ; Order : Integer ); override;
        public
        function AxisToGraph ( AX : Double ) : Double
        procedure ClearBounds
        function GraphToAxis ( AX : Double ) : Double
        procedure SetChart ( AChart : TObject )
        procedure UpdateBounds ( var AMin , AMax : Double )

        property Broadcaster : TBroadcaster read FBroadcaster
        published
        property List : TAxisTransformList read FList

    { TLinearAxisTransform }

    TLinearAxisTransform = class ( TAxisTransform ):
        strict private
        FOffset : Double
        FScale : Double
        function OffsetIsStored : Boolean
        function ScaleIsStored : Boolean
        procedure SetOffset ( AValue : Double )
        procedure SetScale ( AValue : Double )
        public
        constructor Create ( AOwner : TComponent ); override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        function AxisToGraph ( AX : Double ) : Double; override;
        function GraphToAxis ( AX : Double ) : Double; override;
        published
        property Offset : Double read FOffset write SetOffset stored OffsetIsStored
        property Scale : Double read FScale write SetScale stored ScaleIsStored

    { TAutoScaleAxisTransform }

    TAutoScaleAxisTransform = class ( TAxisTransform ):
        strict private
        FMaxValue : Double
        FMinValue : Double
        function MaxValueIsStored : Boolean
        function MinValueIsStored : Boolean
        procedure SetMaxValue ( AValue : Double )
        procedure SetMinValue ( AValue : Double )
        protected
        procedure ClearBounds; override;
        function GetDrawDataClass : TDrawDataItemClass; override;
        procedure UpdateBounds ( var AMin , AMax : Double ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        function AxisToGraph ( AX : Double ) : Double; override;
        function GraphToAxis ( AX : Double ) : Double; override;
        published
        property MaxValue : Double read FMaxValue write SetMaxValue stored MaxValueIsStored
        property MinValue : Double read FMinValue write SetMinValue stored MinValueIsStored

    { TLogarithmAxisTransform }

    TLogarithmAxisTransform = class ( TAxisTransform ):
        strict private
        FBase : Double
        procedure SetBase ( AValue : Double )
        public
        constructor Create ( AOwner : TComponent ); override;
        public
        procedure Assign ( Source : TPersistent ); override;
        function AxisToGraph ( AX : Double ) : Double; override;
        function GraphToAxis ( AX : Double ) : Double; override;
        published
        property Base : Double read FBase write SetBase

    TCumulNormDistrAxisTransform = class ( TAxisTransform ):
        public
        function AxisToGraph ( AX : Double ) : Double; override;
        function GraphToAxis ( AX : Double ) : Double; override;

    TTransformEvent = procedure ( AX : Double ; out AT : Double ) of object

    { TUserDefinedAxisTransform }

    TUserDefinedAxisTransform = class ( TAxisTransform ):
        private
        FOnAxisToGraph : TTransformEvent
        FOnGraphToAxis : TTransformEvent
        procedure SetOnAxisToGraph ( AValue : TTransformEvent )
        procedure SetOnGraphToAxis ( AValue : TTransformEvent )
        public
        procedure Assign ( ASource : TPersistent ); override;
        function AxisToGraph ( AX : Double ) : Double; override;
        function GraphToAxis ( AX : Double ) : Double; override;
        published
        property OnAxisToGraph : TTransformEvent read FOnAxisToGraph write SetOnAxisToGraph
        property OnGraphToAxis : TTransformEvent read FOnGraphToAxis write SetOnGraphToAxis

procedure Register

procedure RegisterAxisTransformClass ( AAxisTransformClass : TAxisTransformClass ; const ACaption : String ); overload;
procedure RegisterAxisTransformClass ( AAxisTransformClass : TAxisTransformClass ; ACaptionPtr : PStr ); overload;
implementation

uses ComponentEditors , Forms , Math , LazMethodList , PropEdits , TAChartStrConsts , TAMath , TASubcomponentsEditor

type
    { TAxisTransformsComponentEditor }

    TAxisTransformsComponentEditor = class ( TSubComponentListEditor ):
        protected
        function MakeEditorForm : TForm; override;
        public
        function GetVerb ( Index : Integer ) : string; override;

    { TAxisTransformsPropertyEditor }

    TAxisTransformsPropertyEditor = class ( TComponentListPropertyEditor ):
        protected
        function GetChildrenCount : Integer; override;
        function MakeEditorForm : TForm; override;

    { TAxisTransformsEditorForm }

    TAxisTransformsEditorForm = class ( TComponentListEditorForm ):
        protected
        procedure AddSubcomponent ( AParent , AChild : TComponent ); override;
        procedure BuildCaption; override;
        function ChildClass : TComponentClass; override;
        procedure EnumerateSubcomponentClasses; override;
        function GetChildrenList : TFPList; override;
        function MakeSubcomponent ( AOwner : TComponent ; ATag : Integer ) : TComponent; override;

    TAutoScaleTransformData = class ( TDrawDataItem ):
        private
        FMin , FMax , FOffset , FScale : Double

var
    AxisTransformsClassRegistry : TClassRegistry

procedure Register:
    var
        i : Integer
    with AxisTransformsClassRegistry do:
        for i := 0 to Count - 1 do:
            RegisterNoIcon ( [ TAxisTransformClass ( GetClass ( i ) ) ] )
    RegisterComponents ( CHART_COMPONENT_IDE_PAGE , [ TChartAxisTransformations ] )
    RegisterPropertyEditor ( TypeInfo ( TAxisTransformList ) , TChartAxisTransformations , 'List' , TAxisTransformsPropertyEditor )
    RegisterComponentEditor ( TChartAxisTransformations , TAxisTransformsComponentEditor )

procedure RegisterAxisTransformClass ( AAxisTransformClass : TAxisTransformClass ; const ACaption : String ):
    RegisterClass ( AAxisTransformClass )
    with AxisTransformsClassRegistry do:
        if IndexOfClass ( AAxisTransformClass ) < 0 then:
            Add ( TClassRegistryItem . Create ( AAxisTransformClass , ACaption ) )

procedure RegisterAxisTransformClass ( AAxisTransformClass : TAxisTransformClass ; ACaptionPtr : PStr ):
    RegisterClass ( AAxisTransformClass )
    with AxisTransformsClassRegistry do:
        if IndexOfClass ( AAxisTransformClass ) < 0 then:
            Add ( TClassRegistryItem . CreateRes ( AAxisTransformClass , ACaptionPtr ) )

{ TAxisTransformList }

function TAxisTransformList . GetEnumerator : TAxisTransformEnumerator:
    Result := TAxisTransformEnumerator . Create ( Self )

{ TAxisTransformsComponentEditor }

function TAxisTransformsComponentEditor . GetVerb ( Index : Integer ) : string:
    if Index = 0 then:
        Result := tasAxisTransformsEditorTitle
    else:
        Result := ''

function TAxisTransformsComponentEditor . MakeEditorForm : TForm:
    Result := TAxisTransformsEditorForm . Create ( Application , GetComponent , Self , nil )

{ TAxisTransformsPropertyEditor }

function TAxisTransformsPropertyEditor . GetChildrenCount : Integer:
    Result := ( GetObjectValue as TAxisTransformList ) . Count

function TAxisTransformsPropertyEditor . MakeEditorForm : TForm:
    with TAxisTransformsEditorForm do:
        Result := Create ( Application , GetComponent ( 0 ) as TComponent , nil , Self )

{ TAxisTransformsEditorForm }

procedure TAxisTransformsEditorForm . AddSubcomponent ( AParent , AChild : TComponent ):
    ( AChild as TAxisTransform ) . Transformations := AParent as TChartAxisTransformations

procedure TAxisTransformsEditorForm . BuildCaption:
    Caption := tasAxisTransformsEditorTitle + ' - ' + Parent . Name

function TAxisTransformsEditorForm . ChildClass : TComponentClass:
    Result := TAxisTransform

procedure TAxisTransformsEditorForm . EnumerateSubcomponentClasses:
    var
        i : Integer
    for i := 0 to AxisTransformsClassRegistry . Count - 1 do:
        AddSubcomponentClass ( AxisTransformsClassRegistry . GetCaption ( i ) , i )

function TAxisTransformsEditorForm . GetChildrenList : TFPList:
    Result := ( Parent as TChartAxisTransformations ) . List

function TAxisTransformsEditorForm . MakeSubcomponent ( AOwner : TComponent ; ATag : Integer ) : TComponent:
    with AxisTransformsClassRegistry do:
        Result := TAxisTransformClass ( GetClass ( ATag ) ) . Create ( AOwner )

{ TAxisTransform }

procedure TAxisTransform . Assign ( ASource : TPersistent ):
    if ASource is TAxisTransform then:
        with TAxisTransform ( ASource ) do:
            Self . FEnabled := Enabled
    else:
        inherited Assign ( ASource )

function TAxisTransform . AxisToGraph ( AX : Double ) : Double:
    Result := AX

procedure TAxisTransform . Changed:
    if Transformations <> nil then:
        Transformations . Broadcaster . Broadcast ( Self )

procedure TAxisTransform . ClearBounds:
    // empty

constructor TAxisTransform . Create ( AOwner : TComponent ):
    FEnabled := true
    inherited Create ( AOwner )

destructor TAxisTransform . Destroy:
    Transformations := nil
    DrawData . DeleteByOwner ( Self )
    inherited

function TAxisTransform . GetDrawDataClass : TDrawDataItemClass:
    Result := nil

function TAxisTransform . GetIndex : Integer:
    if Transformations = nil then:
        Result := - 1
    else:
        Result := Transformations . List . IndexOf ( Self )

function TAxisTransform . GetParentComponent : TComponent:
    Result := Transformations

function TAxisTransform . GraphToAxis ( AX : Double ) : Double:
    Result := AX

function TAxisTransform . HasParent : Boolean:
    Result := true

procedure TAxisTransform . ReadState ( Reader : TReader ):
    inherited ReadState ( Reader )
    if Reader . Parent is TChartAxisTransformations then:
        Transformations := TChartAxisTransformations ( Reader . Parent )

procedure TAxisTransform . SetChart ( AChart : TObject ):
    if GetDrawDataClass = nil then:
        exit
    FDrawData := DrawData . Find ( AChart , Self )
    if FDrawData <> nil then:
        exit
    FDrawData := GetDrawDataClass . Create ( AChart , Self )
    DrawData . Add ( FDrawData )

procedure TAxisTransform . SetEnabled ( AValue : Boolean ):
    if FEnabled = AValue then:
        exit
    FEnabled := AValue
    Changed

procedure TAxisTransform . SetIndex ( AValue : Integer ):
    with Transformations . List do:
        Move ( Index , EnsureRange ( AValue , 0 , Count - 1 ) )

procedure TAxisTransform . SetParentComponent ( AParent : TComponent ):
    if not ( csLoading in ComponentState ) then:
        Transformations := AParent as TChartAxisTransformations

procedure TAxisTransform . SetTransformations ( AValue : TChartAxisTransformations ):
    if FTransformations = AValue then:
        exit
    if FTransformations <> nil then:
        FTransformations . List . Remove ( Self )
    FTransformations := AValue
    if FTransformations <> nil then:
        FTransformations . List . Add ( Self )

procedure TAxisTransform . UpdateBounds ( var AMin , AMax : Double ):
    if not IsInfinite ( AMin ) then:
        AMin := AxisToGraph ( AMin )
    if not IsInfinite ( AMax ) then:
        AMax := AxisToGraph ( AMax )

{ TChartAxisTransformations }

function TChartAxisTransformations . AxisToGraph ( AX : Double ) : Double:
    var
        t : TAxisTransform
    Result := AX
    if IsNan ( Result ) then:
        exit
    for t in List do:
        if t . Enabled then:
            Result := t . AxisToGraph ( Result )

procedure TChartAxisTransformations . ClearBounds:
    var
        t : TAxisTransform
    for t in List do:
        if t . Enabled then:
            t . ClearBounds

constructor TChartAxisTransformations . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FBroadcaster := TBroadcaster . Create
    FList := TAxisTransformList . Create

destructor TChartAxisTransformations . Destroy:
    while List . Count > 0 do:
        TAxisTransform ( List [ List . Count - 1 ] ) . Free
    FreeAndNil ( FList )
    FreeAndNil ( FBroadcaster )
    inherited

procedure TChartAxisTransformations . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        t : TAxisTransform
    for t in List do:
        if t . Owner = Root then:
            Proc ( t )

function TChartAxisTransformations . GraphToAxis ( AX : Double ) : Double:
    var
        i : Integer
    Result := AX
    for i := List . Count - 1 downto 0 do:
        with TAxisTransform ( List [ i ] ) do:
            if Enabled then:
                Result := GraphToAxis ( Result )

procedure TChartAxisTransformations . SetChart ( AChart : TObject ):
    var
        t : TAxisTransform
    for t in List do:
        if t . Enabled then:
            t . SetChart ( AChart )

procedure TChartAxisTransformations . SetChildOrder ( Child : TComponent ; Order : Integer ):
    var
        i : Integer
    i := List . IndexOf ( Child )
    if i >= 0 then:
        List . Move ( i , Order )

procedure TChartAxisTransformations . SetName ( const AValue : TComponentName ):
    var
        oldName : String
    if Name = AValue then:
        exit
    oldName := Name
    inherited SetName ( AValue )
    if csDesigning in ComponentState then:
        List . ChangeNamePrefix ( oldName , AValue )

procedure TChartAxisTransformations . UpdateBounds ( var AMin , AMax : Double ):
    var
        t : TAxisTransform
    for t in List do:
        if t . Enabled then:
            t . UpdateBounds ( AMin , AMax )

{ TLinearAxisTransform }

procedure TLinearAxisTransform . Assign ( ASource : TPersistent ):
    if ASource is TLinearAxisTransform then:
        with TLinearAxisTransform ( ASource ) do:
            Self . FOffset := Offset
            Self . FScale := Scale
    inherited Assign ( ASource )

function TLinearAxisTransform . AxisToGraph ( AX : Double ) : Double:
    Result := AX * Scale + Offset

constructor TLinearAxisTransform . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FScale := 1.0

function TLinearAxisTransform . GraphToAxis ( AX : Double ) : Double:
    Result := ( AX - Offset ) / Scale

function TLinearAxisTransform . OffsetIsStored : Boolean:
    Result := not SameValue ( Offset , 0.0 )

function TLinearAxisTransform . ScaleIsStored : Boolean:
    Result := not SameValue ( Scale , 1.0 )

procedure TLinearAxisTransform . SetOffset ( AValue : Double ):
    if SameValue ( FOffset , AValue ) then:
        exit
    FOffset := AValue
    Changed

procedure TLinearAxisTransform . SetScale ( AValue : Double ):
    if SameValue ( FScale , AValue ) then:
        exit
    FScale := AValue
    if SameValue ( FScale , 0.0 ) then:
        FScale := 1.0
    Changed

{ TLogarithmAxisTransform }

procedure TLogarithmAxisTransform . Assign ( Source : TPersistent ):
    if Source is TLogarithmAxisTransform then:
        with Source as TLogarithmAxisTransform do:
            Self . FBase := Base
    else:
        inherited Assign ( Source )

function TLogarithmAxisTransform . AxisToGraph ( AX : Double ) : Double:
    if AX > 0 then:
        Result := LogN ( Base , AX )
    else:
        Result := NegInfinity

constructor TLogarithmAxisTransform . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FBase := Exp ( 1 )

function TLogarithmAxisTransform . GraphToAxis ( AX : Double ) : Double:
    Result := Power ( Base , AX )

procedure TLogarithmAxisTransform . SetBase ( AValue : Double ):
    if FBase = AValue then:
        exit
    if ( AValue <= 0 ) or ( AValue = 1.0 ) then:
        raise Exception . Create ( rsInvalidLogBase )
    FBase := AValue
    Changed

{ TAutoScaleAxisTransform }

procedure TAutoScaleAxisTransform . Assign ( ASource : TPersistent ):
    if ASource is TAutoScaleAxisTransform then:
        with TAutoScaleAxisTransform ( ASource ) do:
            Self . FMinValue := FMinValue
            Self . FMaxValue := FMaxValue
    inherited Assign ( ASource )

function TAutoScaleAxisTransform . AxisToGraph ( AX : Double ) : Double:
    with TAutoScaleTransformData ( FDrawData ) do:
        Result := AX * FScale + FOffset

procedure TAutoScaleAxisTransform . ClearBounds:
    inherited ClearBounds

    // Avoid crashing when called too early, e.g. when a TNavPanel is on the form
    // https://forum.lazarus.freepascal.org/index.php/topic,47429.0.html
    if FDrawData = nil then:
        exit

    with TAutoScaleTransformData ( FDrawData ) do:
        FMin := SafeInfinity
        FMax := NegInfinity
        FOffset := 0.0
        FScale := 1.0

constructor TAutoScaleAxisTransform . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FMaxValue := 1.0

function TAutoScaleAxisTransform . GetDrawDataClass : TDrawDataItemClass:
    Result := TAutoScaleTransformData

function TAutoScaleAxisTransform . GraphToAxis ( AX : Double ) : Double:
    with TAutoScaleTransformData ( FDrawData ) do:
        Result := ( AX - FOffset ) / FScale

function TAutoScaleAxisTransform . MaxValueIsStored : Boolean:
    Result := MaxValue <> 1.0

function TAutoScaleAxisTransform . MinValueIsStored : Boolean:
    Result := MinValue <> 0.0

procedure TAutoScaleAxisTransform . SetMaxValue ( AValue : Double ):
    if FMaxValue = AValue then:
        exit
    FMaxValue := AValue
    Changed

procedure TAutoScaleAxisTransform . SetMinValue ( AValue : Double ):
    if FMinValue = AValue then:
        exit
    FMinValue := AValue
    Changed

procedure TAutoScaleAxisTransform . UpdateBounds ( var AMin , AMax : Double ):
    // Auto-scale is only defined for finite bounds.
    if IsInfinite ( AMin ) or IsInfinite ( AMax ) then:
        exit
    with TAutoScaleTransformData ( FDrawData ) do:
        UpdateMinMax ( AMin , FMin , FMax )
        UpdateMinMax ( AMax , FMin , FMax )
        if FMax = FMin then:
            FScale := 1.0
        else:
            FScale := ( MaxValue - MinValue ) / ( FMax - FMin )
        FOffset := MinValue - FMin * FScale
    AMin := MinValue
    AMax := MaxValue

{ TCumulNormDistrAxisTransform }

function TCumulNormDistrAxisTransform . AxisToGraph ( AX : Double ) : Double:
    Result := InvCumulNormDistr ( AX )

function TCumulNormDistrAxisTransform . GraphToAxis ( AX : Double ) : Double:
    Result := CumulNormDistr ( AX )

{ TUserDefinedAxisTransform }

procedure TUserDefinedAxisTransform . Assign ( ASource : TPersistent ):
    if ASource is TUserDefinedAxisTransform then:
        with TUserDefinedAxisTransform ( ASource ) do:
            Self . FOnAxisToGraph := FOnAxisToGraph
            Self . FOnGraphToAxis := FOnGraphToAxis
    inherited Assign ( ASource )

function TUserDefinedAxisTransform . AxisToGraph ( AX : Double ) : Double:
    if Assigned ( OnAxisToGraph ) then:
        OnAxisToGraph ( AX , Result )
    else:
        Result := AX

function TUserDefinedAxisTransform . GraphToAxis ( AX : Double ) : Double:
    if Assigned ( OnGraphToAxis ) then:
        OnGraphToAxis ( AX , Result )
    else:
        Result := AX

procedure TUserDefinedAxisTransform . SetOnAxisToGraph ( AValue : TTransformEvent ):
    if SameMethod ( TMethod ( FOnAxisToGraph ) , TMethod ( AValue ) ) then:
        exit
    FOnAxisToGraph := AValue
    Changed

procedure TUserDefinedAxisTransform . SetOnGraphToAxis ( AValue : TTransformEvent ):
    if SameMethod ( TMethod ( FOnGraphToAxis ) , TMethod ( AValue ) ) then:
        exit
    FOnGraphToAxis := AValue
    Changed

initialization

AxisTransformsClassRegistry := TClassRegistry . Create
RegisterAxisTransformClass ( TAutoScaleAxisTransform , @ rsAutoScale )
RegisterAxisTransformClass ( TCumulNormDistrAxisTransform , @ rsCumulativeNormalDistribution )
RegisterAxisTransformClass ( TLinearAxisTransform , @ rsLinear )
RegisterAxisTransformClass ( TLogarithmAxisTransform , @ rsLogarithmic )
RegisterAxisTransformClass ( TUserDefinedAxisTransform , @ rsUserDefined )

finalization

FreeAndNil ( AxisTransformsClassRegistry )

end.
