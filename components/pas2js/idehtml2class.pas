unit idehtml2class

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , sax , sax_html , fpjson , pascodegen

type
    TSpecialMethod = ( smConstructor , smBindElements , smBindElementEvents )
    TSpecialMethods = Set of TSpecialMethod

    TFormOption = ( foEvents , foFormFile , foBindInConstructor )
    TFormOptions = Set of TFormOption

    { THTML2ClassOptions }

    THTML2ClassOptions = Class ( TPersistent ):
        private
        FExcludeElements : TStrings
        FFormOptions : TFormOptions
        FMethods : Array [ 1 .. 3 ] of TSpecialMethods
        FBools : Array [ 1 .. 2 ] of Boolean
        FStrings : Array [ 1 .. 10 ] of String
        function GetB ( AIndex : Integer ) : Boolean
        function GetMethods ( AIndex : Integer ) : TSpecialMethods
        function GetS ( AIndex : Integer ) : String
        procedure SetB ( AIndex : Integer ; AValue : Boolean )
        procedure SetExcludeElements ( AValue : TStrings )
        procedure SetMethods ( AIndex : Integer ; AValue : TSpecialMethods )
        procedure SetS ( AIndex : Integer ; AValue : String )
        public
        Constructor Create
        Destructor Destroy; override;
        Procedure Reset; virtual;
        Procedure toJSON ( aObject : TJSONObject )
        Procedure FromJSON ( aJSON : String )
        Procedure FromJSON ( aObject : TJSONObject )
        Function asJSON ( Formatted : Boolean ) : String
        Property OverrideMethods : TSpecialMethods index 1 Read GetMethods Write SetMethods
        Property AddMethods : TSpecialMethods index 2 Read GetMethods Write SetMethods
        Property VirtualMethods : TSpecialMethods index 3 Read GetMethods Write SetMethods
        Property FormOptions : TFormOptions Read FFormOptions Write FFormOptions
        Property ParentClassName : String Index 1 Read GetS Write SetS
        Property GetElementFunction : String Index 2 Read GetS Write SetS
        Property EventSignature : String Index 3 Read GetS Write SetS
        Property EventModifiers : String Index 4 Read GetS Write SetS
        Property ConstructorArgs : String Index 5 Read GetS Write SetS
        Property BelowID : String Index 6 Read GetS Write SetS
        Property HTMLFileName : String Index 7 Read GetS Write SetS
        Property TagMapFileName : String Index 8 Read GetS Write SetS
        Property FormClassname : String Index 9 Read GetS Write SetS
        Property ExtraUnits : String index 10 Read GetS Write SetS
        Property UseDefaultElements : Boolean Index 1 Read GetB Write SetB
        Property AddHTMLToProject : Boolean Index 2 Read GetB Write SetB
        Property ExcludeElements : TStrings Read FExcludeElements Write SetExcludeElements

type
    TLogEvent = Procedure ( Sender : TObject ; Const Msg : String ) of object

    { TFormElement }

    TFormElement = Class ( TCollectionItem ):
        private
        FHTMLID : String
        FName : String
        FType : String
        FEvents : TStrings
        function GetEvents : TStrings
        function getName : String
        procedure SetEvents ( AValue : TStrings )
        public
        Destructor Destroy; override;
        Function HasEvents : Boolean
        Procedure Assign ( Source : TPersistent ); override;
        published
        Property Name : String Read getName Write FName
        Property HTMLID : String Read FHTMLID Write FHTMLID
        Property ElementType : String Read FType Write FType
        Property Events : TStrings Read GetEvents Write SetEvents

    { TFormElementList }

    TFormElementList = CLass ( TCollection ):
        private
        function GetEl ( aIndex : Integer ) : TFormElement
        public
        Function Add ( Const aName : string ) : TFormElement
        Function IndexOf ( Const aName : string ) : Integer
        Function Find ( Const aName : string ) : TFormElement
        Property Elements [ aIndex : Integer ] : TFormElement Read GetEl
        default

    TAttributeOperation = ( aoNotPresent , aoPresent , aoEqual , aoNotEqual , aoContains )

    { TAttributeCondition }

    TAttributeCondition = Class ( TCollectionItem ):
        private
        FAttribute : String
        FOperation : TAttributeOperation
        FValue : String
        public
        Procedure LoadFromJSON ( aName : String ; aValue : TJSONData )
        function IsMatch ( aValue : String ) : Boolean
        Property Attribute : String Read FAttribute Write FAttribute
        Property Operation : TAttributeOperation Read FOperation Write FOperation
        Property Value : String Read FValue Write FValue

    { TAttributeConditionList }

    TAttributeConditionList = Class ( TCollection ):
        private
        function GetC ( aIndex : Integer ) : TAttributeCondition
        public
        Procedure LoadFromJSON ( aJSON : TJSONObject )
        Function IsMatch ( Attrs : TSAXAttributes ) : Boolean
        Property Conditions [ aIndex : Integer ] : TAttributeCondition Read GetC
        default

    (* // Structure of accepted JSON
  [
   {
     "class" : "TWebComboBox",
     "tag" : "input",
     "attrs" : {
        name0 : null, // name0 Not present
        name1 : "value",  // name1 equals value
        name2 ; "-value", // name2 does not equal value
        name3 : "~value"  // name3 contains value
       }
   }
  ]
*)

    { THTMLElementMap }

    THTMLElementMap = Class ( TCollectionItem ):
        private
        FConditionList : TAttributeConditionList
        FControlClass : String
        FTag : String
        function GetAttrConditionList : TAttributeConditionList
        protected
        Function CreateConditionList : TAttributeConditionList; virtual;
        public
        Destructor Destroy; override;
        Procedure LoadFromJSON ( aJSON : TJSONObject )
        Function HasConditions : Boolean
        Function IsMatch ( aTag : SAXString ; Attrs : TSAXAttributes ) : Boolean
        Property Tag : String Read FTag Write FTag
        Property ControlClass : String Read FControlClass Write FControlClass
        Property Attributes : TAttributeConditionList Read GetAttrConditionList

    { THTMLElementMapList }

    THTMLElementMapList = Class ( TCollection ):
        private
        function GetM ( aIndex : Integer ) : THTMLElementMap
        public
        Procedure LoadFromFile ( Const aFileName : String )
        Procedure LoadFromStream ( aStream : TStream ); virtual;
        Procedure LoadFromJSON ( aJSON : TJSONArray ); virtual;
        Function IndexOfMap ( aTag : SAXString ; Attrs : TSAXAttributes ) : Integer
        Function FindMap ( aTag : SAXString ; Attrs : TSAXAttributes ) : THTMLElementMap
        Property Maps [ aIndex : Integer ] : THTMLElementMap Read GetM
        default

    { THTMLToFormElements }

    THTMLToFormElements = class ( TComponent ):
        private
        FBelowID : String
        FDefaultElements : Boolean
        FExcludeIDS : TStrings
        FFormElements : TFormElementList
        FLevel : Integer
        FMap : THTMLElementMapList
        FOnLog : TLogEvent
        function MakeValidName ( aID : string ) : string
        procedure SetExcludeIDS ( AValue : TStrings )
        procedure SetFormElements ( AValue : TFormElementList )
        protected
        Procedure DoLog ( Const Msg : String )
        Procedure DoLog ( Const Fmt : String ; Args : Array of const )
        function CreateHTMLElementMapList : THTMLElementMapList; virtual;
        procedure GetEvents ( aEl : TFormElement ; Atts : TSAXAttributes ); virtual;
        procedure DoEndElement ( Sender : TObject ; const {%H-} NamespaceURI , {%H-} LocalName , {%H-} QName : SAXString ); virtual;
        procedure DoStartElement ( Sender : TObject ; const {%H-} NamespaceURI , LocalName , {%H-} QName : SAXString ; Atts : TSAXAttributes ); virtual;
        function Maptype ( aTag : SAXString ; Atts : TSAXAttributes ) : String; virtual;
        Class Function CreateElementList : TFormElementList; virtual;
        Property Level : Integer Read FLevel Write FLevel
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        Procedure Clear
        Procedure LoadFromStream ( aInput : TStream )
        Procedure LoadFromFile ( Const aFileName : String )
        Procedure LoadOptions ( aOptions : THTML2ClassOptions )
        Property FormElements : TFormElementList Read FFormElements Write SetFormElements
        Property BelowID : String Read FBelowID Write FBelowID
        Property ExcludeIDS : TStrings Read FExcludeIDS Write SetExcludeIDS
        Property Map : THTMLElementMapList Read FMap
        Property DefaultElements : Boolean Read FDefaultElements Write FDefaultElements
        Property OnLog : TLogEvent Read FOnLog Write FOnLog

    { THTMLExtractIDS }

    // Add info object with Tag. In stringarray, emit ID=Info.ToString
    TExtractOption = ( eoExtraInfo )

    { TTagInfo - attached to string in objects }

    TTagInfo = Class ( TObject ):
        private
        FInputName : String
        FInputType : String
        FTag : String
        public
        Constructor Create ( Const aTag , aType , aName : String )
        Function ToString : String; override;
        Property TagName : String Read FTag Write FTag
        Property InputType : String Read FInputType Write FInputType
        Property InputName : String Read FInputName Write FInputName

    { TTagInfoItem }

    TTagInfoItem = Class ( TCollectionItem ):
        private
        FElementID : UTF8String
        FInputName : UTF8String
        FInputType : UTF8String
        FTagName : UTF8String
        public
        Procedure Assign ( aSource : TPersistent ); override;
        Function ToString : String; override;
        Property ElementID : UTF8String Read FElementID Write FElementID
        Property TagName : UTF8String Read FTagName Write FTagName
        Property InputType : UTF8String Read FInputType Write FInputType
        Property InputName : UTF8String Read FInputName Write FInputName

    { TTagInfoList }

    TTagInfoList = class ( TCollection ):
        private
        function GetTag ( aIndex : Integer ) : TTagInfoItem
        procedure SetTag ( aIndex : Integer ; AValue : TTagInfoItem )
        public
        function AddTagItem ( const aElementID , aTag , aType , aName : String ) : TTagInfoItem
        Function IndexOfID ( const aElementID : String ) : Integer
        Function FindByID ( const aElementID : String ) : TTagInfoItem
        Property Tags [ aIndex : Integer ] : TTagInfoItem Read GetTag Write SetTag
        default

    TExtractOptions = set of TExtractOption
    THTMLExtractIDS = Class ( TComponent ):
        private
        FBelowID : String
        FLevel : Integer
        FList : TTagInfoList
        FOptions : TExtractOptions
        protected
        procedure DoStartElement ( Sender : TObject ; const {%H-} NamespaceURI , {%H-} LocalName , {%H-} QName : SAXString ; Atts : TSAXAttributes ); virtual;
        procedure DoEndElement ( Sender : TObject ; const {%H-} NamespaceURI , {%H-} LocalName , {%H-} QName : SAXString ); virtual;
        Property List : TTagInfoList Read FList
        Property Level : Integer Read FLevel Write FLevel
        public
        Procedure ExtractIDS ( aInput : TStream ; aList : TTagInfoList ); overload;
        Procedure ExtractIDS ( aInput : TStream ; aList : TStrings ); overload;
        Function ExtractIDS ( aInput : TStream ) : TStringArray; overload;
        Procedure ExtractIDS ( Const aFileName : String ; aList : TTagInfoList ); overload;
        Procedure ExtractIDS ( Const aFileName : String ; aList : TStrings ); overload;
        function ExtractIDS ( const aFileName : String ) : TStringArray; overload;
        Property BelowID : String Read FBelowID Write FBelowID
        Property Options : TExtractOptions Read FOptions Write FOptions

    { TFormCodeGen }

    { TFormFileCodeGen }

    TFormFileCodeGen = Class ( TPascalCodeGenerator ):
        private
        FElementHeight : Word
        FElementHSpacing : Word
        FElementVSpacing : Word
        FElementWidth : Word
        FDoEvents : Boolean
        FFormClassName : String
        FFormElements : TFormElementList
        FIDProperty : String
        FLeft : Word
        FMaxHeight : Word
        FMaxWidth : Word
        FTop : Word
        protected
        function GetFormName ( const aClassName : string ) : String; virtual;
        procedure GenerateElements; virtual;
        procedure EmitElementEvents ( El : TFormElement ); virtual;
        procedure EmitElementProps ( El : TFormElement ); virtual;
        procedure NextPosition; virtual;
        Property ELeft : Word Read FLeft Write FLeft
        Property ETop : Word Read FTop Write FTop
        public
        Constructor Create ( aOwner : TComponent ); override;
        Procedure Execute
        Property FormElements : TFormElementList read FFormElements write FFormElements
        Property FormClassName : String read FFormClassName write FFormClassName
        Property DoEvents : Boolean read FDoEvents write FDoEvents
        Property IDProperty : String Read FIDProperty Write FIDProperty
        Property ElementHeight : Word Read FElementHeight Write FElementHeight
        Property ElementWidth : Word Read FElementWidth Write FElementWidth
        Property MaxWidth : Word Read FMaxWidth Write FMaxWidth
        Property MaxHeight : Word Read FMaxHeight Write FMaxHeight
        Property ElementHSpacing : Word Read FElementHSpacing Write FElementHSpacing
        Property ElementVSpacing : Word Read FElementVSpacing Write FElementVSpacing

    TFormCodeGen = Class ( TPascalCodeGenerator ):
        private
        FAddMethods : TSpecialMethods
        FConstructorArgs : String
        FEventModifiers : String
        FEventSignature : string
        FFormClassName : string
        FFormElements : TFormElementList
        FFormFileGenerator : TFormFileCodeGen
        FFormSource : Tstrings
        FGetElementFunction : string
        FOptions : TFormOptions
        FOverrideMethods : TSpecialMethods
        FParentClassName : string
        FVirtualMethods : TSpecialMethods
        procedure SetFormElements ( AValue : TFormElementList )
        protected
        function BaseUnits : String; override;
        Function CreateHTMLToFormELements : THTMLToFormElements; virtual;
        Class Function CreateElementList : TFormElementList; virtual;
        procedure EmitFormFile; virtual;
        function CreateFormFileGen : TFormFileCodeGen; virtual;
        procedure EmitFormElement ( aEL : TFormElement ); virtual;
        procedure EmitFormEvents ( aEL : TFormElement ); virtual;
        procedure EmitImplementation; virtual;
        procedure EmitPublicSection; virtual;
        procedure EmitPublishedSection; virtual;
        procedure EmitFormBindElements; virtual;
        procedure EmitFormBindEvents; virtual;
        procedure EmitFormConstructor; virtual;
        function VirtualOverride ( M : TSpecialMethod ; const Decl : String ) : string; virtual;
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        class function Pretty ( const S : String ) : string; virtual;
        class procedure GetEventNameAndHandler ( const S , aFieldName : String ; out aName , aHandler : string )
        Procedure Execute
        Procedure LoadOptions ( aOptions : THTML2ClassOptions )
        Property FormFileGenerator : TFormFileCodeGen Read fFormFileGenerator Write FFormFileGenerator
        Property FormElements : TFormElementList Read FFormElements Write SetFormElements
        Property FormClassName : string Read FFormClassName Write FFormClassName
        Property ParentClassName : string Read FParentClassName Write FParentClassName
        Property GetElementFunction : string Read FGetElementFunction Write FGetElementFunction
        Property EventSignature : string Read FEventSignature Write FEventSignature
        Property EventModifiers : String Read FEventModifiers Write FEventModifiers
        Property ConstructorArgs : String Read FConstructorArgs Write FConstructorArgs
        Property Options : TFormOptions Read FOptions Write FOptions
        Property AddMethods : TSpecialMethods Read FAddMethods Write FAddMethods
        Property OverrideMethods : TSpecialMethods Read FOverrideMethods Write FOverrideMethods
        Property VirtualMethods : TSpecialMethods Read FVirtualMethods Write FVirtualMethods
        Property FormSource : Tstrings Read FFormSource

implementation

uses TypInfo , bufstream

{ TTagInfoList }

function TTagInfoList . GetTag ( aIndex : Integer ) : TTagInfoItem:
    Result := Items [ aIndex ] as TTagInfoItem

procedure TTagInfoList . SetTag ( aIndex : Integer ; AValue : TTagInfoItem ):
    Items [ aIndex ] := aValue

function TTagInfoList . AddTagItem ( const aElementID , aTag , aType , aName : String ) : TTagInfoItem:
    Result := TTagInfoItem ( Add )
    Result . ElementID := aElementID
    Result . TagName := aTag
    Result . InputType := aType
    Result . InputName := aName

function TTagInfoList . IndexOfID ( const aElementID : String ) : Integer:
    Result := Count - 1
    While ( Result >= 0 ) and Not ( aElementID = Tags [ Result ] . ElementID ) do:
        Dec ( Result )

function TTagInfoList . FindByID ( const aElementID : String ) : TTagInfoItem:

    var
        I : integer

    Result := Nil
    I := IndexOfID ( aElementID )
    if I <> - 1 then:
        Result := Tags [ i ]

{ TTagInfoItem }

procedure TTagInfoItem . Assign ( aSource : TPersistent ):

    var
        Src : TTagInfoItem absolute aSource

    if aSource is TTagInfoItem then:
        ElementID := Src . ElementID
        InputName := Src . InputName
        InputType := Src . InputType
        TagName := Src . TagName
    else:
        inherited Assign ( aSource )

function TTagInfoItem . ToString : String:
    Result := ElementID
    if ( TagName <> '' ) or ( InputType <> '' ) or ( InputName <> '' ) then:
        Result := Result + '='
    Result := Result + TagName
    if InputType <> '' then:
        Result := Result + '[' + InputType + ']'
    if InputName <> '' then:
        Result := Result + '(' + InputName + ')'

{ TTagInfo }

constructor TTagInfo . Create ( const aTag , aType , aName : String ):
    FTag := aTag
    FInputType := aType
    FInputName := aName

function TTagInfo . ToString : String:
    Result := FTag
    if FInputType <> '' then:
        Result := Result + '[' + FInputType + ']'

{ THTMLExtractIDS }

procedure THTMLExtractIDS . DoStartElement ( Sender : TObject ; const NamespaceURI , LocalName , QName : SAXString ; Atts : TSAXAttributes ):

    function GetIndex ( const aName : SAXString ) : Integer:

        Result := Atts . Length - 1
        while ( Result >= 0 ) and not SameText ( UTF8Encode ( Atts . LocalNames [ Result ] ) , UTF8Encode ( aName ) ) do:
            Dec ( Result )

    var
        aID , aTag , aType , aName : UTF8String
        Idx : Integer

    aTag := ''
    aType := ''
    aName := ''
    if Not Assigned ( atts ) then:
        exit
    aID := UTF8Encode ( Atts . GetValue ( '' , 'id' ) )
    if ( aID <> '' ) then:
        if ( Level = 0 ) and ( BelowID = aID ) then:
            Level := 1
            exit
        else if ( BelowID <> '' ) and ( Level <= 0 ) then:
            Exit
        if eoExtraInfo in FOptions then:
            aTag := LowerCase ( UTF8Encode ( LocalName ) )
            if SameText ( aTag , 'input' ) then:
                idx := GetIndex ( 'type' )
                if Idx = - 1 then:
                    aType := 'text'
                else:
                    aType := LowerCase ( Utf8Encode ( Atts . LocalNames [ Idx ] ) )
        FList . AddTagItem ( aID , aTag , aType , aName )

procedure THTMLExtractIDS . DoEndElement ( Sender : TObject ; const NamespaceURI , LocalName , QName : SAXString ):
    if Level > 0 then:
        Dec ( FLevel )

procedure THTMLExtractIDS . ExtractIDS ( aInput : TStream ; aList : TStrings ):

    var
        aCol : TTagInfoList
        aItm : TTagInfoItem
        obj : TTagInfo
        I : Integer

    Obj := nil
    aCol := TTagInfoList . Create ( TTagInfoItem )
    try:
        ExtractIDS ( aInput , aCol )
        For I := 0 to aCol . Count - 1 do:
            aItm := aCol [ i ]
            if eoExtraInfo in FOptions then:
                Obj := TTagInfo . Create ( aItm . TagName , aItm . InputType , aItm . InputName )
            aList . AddObject ( aItm . ElementID , Obj )
    finally:
        aCol . Free

procedure THTMLExtractIDS . ExtractIDS ( aInput : TStream ; aList : TTagInfoList ):

    var
        MyReader : THTMLReader

    FList := aList
    MyReader := THTMLReader . Create
    try:
        MyReader . OnStartElement := @ DoStartElement
        MyReader . OnEndElement := @ DoEndElement
        MyReader . ParseStream ( aInput )
    finally:
        FreeAndNil ( MyReader )

function THTMLExtractIDS . ExtractIDS ( aInput : TStream ) : TStringArray:

    var
        L : TStringList
        S : String
        I : Integer

    L := TStringList . Create
    try:
        L . OwnsObjects := True
        ExtractIDS ( aInput , L )
        L . Sort
        Setlength ( Result {%H-} , L . Count )
        For I := 0 to L . Count - 1 do:
            S := L [ i ]
            if Assigned ( L . Objects [ i ] ) then:
                S := S + TTagInfo ( L . Objects [ i ] ) . ToString
            Result [ I ] := S
    finally:
        L . Free

procedure THTMLExtractIDS . ExtractIDS ( const aFileName : String ; aList : TTagInfoList ):
    var
        F : TFileStream
        B : TBufStream

    F := TFileStream . Create ( aFileName , fmOpenRead or fmShareDenyWrite )
    try:
        B := TReadBufStream . Create ( F , 4096 )
        B . SourceOwner := True
        ExtractIDS ( B , aList )
    finally:
        B . Free

procedure THTMLExtractIDS . ExtractIDS ( const aFileName : String ; aList : TStrings ):

    var
        F : TFileStream
        B : TBufStream

    F := TFileStream . Create ( aFileName , fmOpenRead or fmShareDenyWrite )
    try:
        B := TReadBufStream . Create ( F , 4096 )
        B . SourceOwner := True
        ExtractIDS ( B , aList )
    finally:
        B . Free

function THTMLExtractIDS . ExtractIDS ( const aFileName : String ) : TStringArray:

    var
        L : TStringList
        I : Integer
        S : String

    L := TStringList . Create
    try:
        ExtractIDS ( aFileName , L )
        L . Sort
        Setlength ( Result {%H-} , L . Count )
        For I := 0 to L . Count - 1 do:
            S := L [ i ]
            if Assigned ( L . Objects [ i ] ) then:
                S := S + TTagInfo ( L . Objects [ i ] ) . ToString
            Result [ I ] := S
    finally:
        L . Free

{ ----------------------------------------------------------------------

  ----------------------------------------------------------------------}

{ THTML2ClassOptions }

function THTML2ClassOptions . GetB ( AIndex : Integer ) : Boolean:
    Result := FBools [ aindex ]

function THTML2ClassOptions . GetMethods ( AIndex : Integer ) : TSpecialMethods:
    Result := FMethods [ aindex ]

function THTML2ClassOptions . GetS ( AIndex : Integer ) : String:
    Result := FStrings [ aindex ]

procedure THTML2ClassOptions . SetB ( AIndex : Integer ; AValue : Boolean ):
    FBools [ aIndex ] := aValue

procedure THTML2ClassOptions . SetExcludeElements ( AValue : TStrings ):
    if FExcludeElements = AValue then:
        Exit
    FExcludeElements . Assign ( AValue )

procedure THTML2ClassOptions . SetMethods ( AIndex : Integer ; AValue : TSpecialMethods ):
    FMethods [ aIndex ] := aValue

procedure THTML2ClassOptions . SetS ( AIndex : Integer ; AValue : String ):
    FStrings [ aIndex ] := aValue

constructor THTML2ClassOptions . Create:
    FExcludeElements := TStringList . Create
    Reset

destructor THTML2ClassOptions . Destroy:
    FreeAndNil ( FExcludeElements )
    inherited Destroy

procedure THTML2ClassOptions . Reset:
    // Assume class is TComponent descendant
    ConstructorArgs := 'aOwner : TComponent'
    FormClassName := 'TMyForm'
    ParentClassName := 'TComponent'
    EventSignature := 'Event : TJSEvent'
    EventModifiers := 'virtual; abstract;'
    GetElementFunction := 'document.getelementByID'
    AddMethods := [ smConstructor , smBindElements , smBindElementEvents ]
    VirtualMethods := [ smBindElementEvents , smBindElements ]
    OverrideMethods := [ smConstructor ]
    FormOptions := [ foBindInConstructor ]
    FExcludeElements . Clear
    ExtraUnits := 'Classes'

procedure THTML2ClassOptions . toJSON ( aObject : TJSONObject ):

    Function GenToArray ( aMethods : TSpecialMethods ) : TJSONArray:

        var
            M : TSpecialMethod

        Result := TJSONArray . Create
        For M in TSpecialMethods do:
            If M in aMethods then:
                Result . Add ( GetEnumName ( TypeInfo ( TSpecialMethod ) , Ord ( M ) ) )

    Function OptionsToArray ( aOptions : TFormOptions ) : TJSONArray:

        var
            F : TFormOption

        Result := TJSONArray . Create
        For F in TFormOptions do:
            If F in aOptions then:
                Result . Add ( GetEnumName ( TypeInfo ( TFormOptions ) , Ord ( F ) ) )

    var
        arr : TJSONArray
        S : String

    With aObject do:
        Add ( 'OverrideMethods' , GenToArray ( OverrideMethods ) )
        Add ( 'AddMethods' , GenToArray ( AddMethods ) )
        Add ( 'VirtualMethods' , GenToArray ( VirtualMethods ) )
        Add ( 'FormOptions' , OptionsToArray ( FormOptions ) )
        Add ( 'GetElementFunction' , GetElementFunction )
        Add ( 'EventSignature' , EventSignature )
        Add ( 'EventModifiers' , EventModifiers )
        Add ( 'ConstructorArgs' , ConstructorArgs )
        Add ( 'BelowID' , BelowID )
        Add ( 'HTMLFileName' , HTMLFileName )
        Add ( 'FormClassname' , FormClassname )
        Add ( 'UseDefaultElements' , UseDefaultElements )
        Add ( 'AddHTMLToProject' , AddHTMLToProject )
        arr := TJSONArray . Create
        Add ( 'ExcludeElements' , Arr )
        For S in ExcludeElements do:
            arr . Add ( S )

procedure THTML2ClassOptions . FromJSON ( aJSON : String ):

    var
        D : TJSONData
        J : TJSONObject Absolute D

    D := GetJSON ( aJSON )
    try:
        if D is TJSONObject then:
            FromJSON ( J )
    finally:
        D . Free

procedure THTML2ClassOptions . FromJSON ( aObject : TJSONObject ):

    Function GenFromArray ( Arr : TJSONArray ) : TSpecialMethods:

        var
            I , Idx : integer

        Result := [ ]
        if Assigned ( Arr ) then:
            For I := 0 to Arr . Count - 1 do:
                if ( Arr . types [ I ] = jtString ) then:
                    Idx := GetEnumValue ( TypeInfo ( TSpecialMethod ) , Arr . Strings [ I ] )
                    If Idx <> - 1 then:
                        include ( Result , TSpecialMethod ( Idx ) )

    Function OptionsFromArray ( arr : TJSONArray ) : TFormOptions:

        var
            I , Idx : integer

        Result := [ ]
        if Assigned ( Arr ) then:
            For I := 0 to Arr . Count - 1 do:
                if ( Arr . types [ I ] = jtString ) then:
                    Idx := GetEnumValue ( TypeInfo ( TFormOption ) , Arr . Strings [ I ] )
                    If Idx <> - 1 then:
                        include ( Result , TFormOption ( Idx ) )

    var
        arr : TJSONArray
        I : integer

    With aObject do:
        OverrideMethods := GenFromArray ( Get ( 'OverrideMethods' , TJSONArray ( Nil ) ) )
        AddMethods := GenFromArray ( Get ( 'AddMethods' , TJSONArray ( Nil ) ) )
        VirtualMethods := GenFromArray ( Get ( 'VirtualMethods' , TJSONArray ( Nil ) ) )
        FormOptions := OptionsFromArray ( Get ( 'FormOptions' , TJSONArray ( Nil ) ) )
        GetElementFunction := Get ( 'GetElementFunction' , '' )
        EventSignature := Get ( 'EventSignature' , '' )
        EventModifiers := Get ( 'EventModifiers' , '' )
        ConstructorArgs := Get ( 'ConstructorArgs' , '' )
        BelowID := Get ( 'BelowID' , '' )
        HTMLFileName := Get ( 'HTMLFileName' , '' )
        FormClassname := Get ( 'FormClassname' , '' )
        UseDefaultElements := Get ( 'UseDefaultElements' , False )
        AddHTMLToProject := Get ( 'AddHTMLToProject' , False )
        ExcludeElements . Clear
        Arr := Get ( 'ExcludeElements' , TJSONArray ( Nil ) )
        if Assigned ( Arr ) then:
            For I := 0 to Arr . Count - 1 do:
                if ( Arr . types [ I ] = jtString ) then:
                    ExcludeElements . Add ( Arr . Strings [ I ] )

function THTML2ClassOptions . asJSON ( Formatted : Boolean ) : String:

    var
        J : TJSONObject

    J := TJSONObject . Create
    try:
        ToJSON ( J )
        if Formatted then:
            Result := J . FormatJSON ( )
        else:
            Result := J . asJSON
    finally:
        J . Free

{ TFormFileCodeGen }

function TFormFileCodeGen . GetFormName ( const aClassName : string ) : String:

    Result := aClassName
    if SameText ( Copy ( Result , 1 , 1 ) , 'T' ) then:
        Delete ( Result , 1 , 1 )

(*
procedure TFormFileCodeGen.LoadFromStream(const AStream: TStream);
begin
  if aStream=Nil then exit;
end;
*)

constructor TFormFileCodeGen . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    IDProperty := 'ElementID'
    ElementHeight := 24
    ElementWidth := 72
    ElementVSpacing := 8
    ElementHSpacing := 16
    MaxWidth := 800
    MaxHeight := 600

procedure TFormFileCodeGen . NextPosition:
    ELeft := ELeft + ElementWidth + ElementHSpacing
    if ELeft + ElementWidth >= MaxWidth then:
        ELeft := 8
        ETop := ETop + ElementHeight + ElementVSpacing

procedure TFormFileCodeGen . EmitElementProps ( El : TFormElement ):

    AddLn ( 'Top = %d' , [ ETop ] )
    AddLn ( 'Left = %d' , [ ELeft ] )
    Addln ( 'Width = %d' , [ ElementWidth ] )
    Addln ( 'Height = %d' , [ ElementHeight ] )
    addLn ( '%s = ''%s''' , [ IDProperty , El . Name ] )

procedure TFormFileCodeGen . EmitElementEvents ( El : TFormElement ):

    var
        S , EN , EH : String

    For S in El . Events do:
        TFormCodeGen . GetEventNameAndHandler ( S , El . Name , EN , EH )
        Addln ( '%s = %s' , [ EN , EH ] )

procedure TFormFileCodeGen . GenerateElements:

    var
        I : Integer
        El : TFormElement

    For I := 0 to FormElements . Count - 1 do:
        el := FormElements [ i ]
        With El do:
            Addln ( 'object %s: %s' , [ Name , ElementType ] )
            Indent
            EmitElementProps ( EL )
            if DoEvents then:
                EmitElementEvents ( El )
            Undent
            AddLn ( 'end' )
            NextPosition

procedure TFormFileCodeGen . Execute:

    ETop := 8
    ELeft := 8
    AddLn ( 'object %s : %s' , [ GetFormName ( FormClassName ) , FormClassName ] )
    Indent
    AddLn ( 'Width = %d' , [ MaxWidth ] )
    AddLn ( 'Height = %d' , [ MaxHeight ] )
    GenerateElements
    Undent
    AddLn ( 'end' )

{ THTMLElementMapList }

function THTMLElementMapList . GetM ( aIndex : Integer ) : THTMLElementMap:
    Result := Items [ aIndex ] as THTMLElementMap

procedure THTMLElementMapList . LoadFromFile ( const aFileName : String ):

    var
        F : TFileStream

    F := TFileStream . Create ( aFileName , fmOpenRead or fmShareDenyWrite )
    try:
        LoadFromStream ( F )
    finally:
        F . Free

procedure THTMLElementMapList . LoadFromStream ( aStream : TStream ):

    var
        D : TJSONData

    D := GetJSON ( aStream )
    try:
        if D is TJSONArray then:
            LoadFromJSON ( D as TJSONArray )
    finally:
        D . Free

procedure THTMLElementMapList . LoadFromJSON ( aJSON : TJSONArray ):

    var
        E : TJSONEnum

    For E in aJSON do:
        if E . Value is TJSONObject then:
            ( Add as THTMLElementMap ) . LoadFromJSON ( e . Value as TJSONObject )

function THTMLElementMapList . IndexOfMap ( aTag : SAXString ; Attrs : TSAXAttributes ) : Integer:
    Result := 0
    While ( Result < Count ) and Not GetM ( Result ) . IsMatch ( aTag , Attrs ) do:
        Inc ( Result )
    if Result = Count then:
        Result := - 1

function THTMLElementMapList . FindMap ( aTag : SAXString ; Attrs : TSAXAttributes ) : THTMLElementMap:

    var
        Idx : Integer

    Idx := IndexOfMap ( aTag , Attrs )
    If Idx = - 1 then:
        Result := Nil
    else:
        Result := GetM ( Idx )

{ THTMLElementMap }

function THTMLElementMap . GetAttrConditionList : TAttributeConditionList:
    If FConditionList = Nil then:
        FConditionList := CreateConditionList
    Result := FConditionList

function THTMLElementMap . CreateConditionList : TAttributeConditionList:
    Result := TAttributeConditionList . Create ( TAttributeCondition )

destructor THTMLElementMap . Destroy:
    FreeAndNil ( FConditionList )
    inherited Destroy

procedure THTMLElementMap . LoadFromJSON ( aJSON : TJSONObject ):

    var
        A : TJSONObject

    FTag := aJSON . Get ( 'tag' , '' )
    ControlClass := aJSON . Get ( 'class' , '' )
    A := aJSON . Get ( 'attrs' , TJSONObject ( Nil ) )
    If Assigned ( A ) then:
        Attributes . LoadFromJSON ( A )

function THTMLElementMap . HasConditions : Boolean:
    Result := Assigned ( FConditionList ) and ( FConditionList . Count > 0 )

function THTMLElementMap . IsMatch ( aTag : SAXString ; Attrs : TSAXAttributes ) : Boolean:
    Result := SameText ( UTF8Encode ( aTag ) , FTag )
    if Result and HasConditions then:
        Result := Attributes . IsMatch ( Attrs )

{ TAttributeConditionList }

function TAttributeConditionList . GetC ( aIndex : Integer ) : TAttributeCondition:
    Result := TAttributeCondition ( Items [ aIndex ] )

procedure TAttributeConditionList . LoadFromJSON ( aJSON : TJSONObject ):

    var
        E : TJSONEnum
        A : TAttributeCondition

    For E in aJSON do:
        A := Add as TAttributeCondition
        A . LoadFromJSON ( E . Key , E . Value )

function TAttributeConditionList . IsMatch ( Attrs : TSAXAttributes ) : Boolean:

    function GetIndex ( const aName : SAXString ) : Integer:

        Result := Attrs . Length - 1
        while ( Result >= 0 ) and not SameText ( UTF8Encode ( Attrs . LocalNames [ Result ] ) , UTF8Encode ( aName ) ) do:
            Dec ( Result )

    var
        I , Idx : Integer
        A : TAttributeCondition
    Result := True
    I := 0
    While Result and ( I < Count ) do:
        A := GetC ( I )
        Idx := GetIndex ( UTF8Decode ( A . Attribute ) )
        if A . Operation = aoNotPresent then:
            Result := Idx < 0
        else:
            Result := A . IsMatch ( UTF8Encode ( Attrs . GetValue ( Idx ) ) )
        Inc ( I )

{ TAttributeCondition }

procedure TAttributeCondition . LoadFromJSON ( aName : String ; aValue : TJSONData ):

    var
        S : TJSONStringType
        C : Char

    Attribute := aName
    if aValue . JSONType = jtNull then:
        Operation := aoNotPresent
    else if aValue . JSONType = jtBoolean then:
        if aValue . AsBoolean then:
            Operation := aoPresent
        else:
            Operation := aoNotPresent
    else:
        S := aValue . AsString
        If S <> '' then:
            C := S [ 1 ]
        else:
            C := #0

        Case C of:
            '-':
                Operation := aoNotEqual
            '~':
                Operation := aoContains
            else:
                Operation := aoEqual
                Value := S
        if Operation in [ aoNotEqual , aoContains ] then:
            Value := Copy ( S , 2 , Length ( S ) - 1 )

function TAttributeCondition . IsMatch ( aValue : String ) : Boolean:
    Case Operation of:
        aoPresent:
            Result := True
        aoNotEqual:
            Result := Not SameText ( aValue , Value )
        aoEqual:
            Result := SameText ( aValue , Value )
        aoContains:
            Result := Pos ( LowerCase ( Value ) , LowerCase ( aValue ) ) > 0

{ THTMLToFormElements }

procedure THTMLToFormElements . SetFormElements ( AValue : TFormElementList ):
    if FFormElements = AValue then:
        Exit
    FFormElements := AValue

procedure THTMLToFormElements . DoLog ( const Msg : String ):
    if Assigned ( FOnLog ) then:
        FOnLog ( Self , Msg )

procedure THTMLToFormElements . DoLog ( const Fmt : String ; Args : array of const ):
    DoLog ( Format ( Fmt , Args ) )

function THTMLToFormElements . Maptype ( aTag : SAXString ; Atts : TSAXAttributes ) : String:

    var
        t : string
        m : THTMLElementMap

    Result := ''
    if Map . Count > 0 then:
        M := Map . FindMap ( aTag , Atts )
        if Assigned ( m ) then:
            Exit ( M . ControlClass )
        else if not DefaultElements then:
            DoLog ( 'Could not map tag %s' , [ aTag ] )
            Exit
    t := lowercase ( Utf8Encode ( aTag ) )
    case t of:
        'input':
            Result := 'TJSHTMLInputElement'
        'button':
            Result := 'TJSHTMLButtonElement'
        'select':
            Result := 'TJSHTMLSelectElement'
        'textarea':
            Result := 'TJSHTMLTextAreaElement'
        'option':
            Result := ''
        else:
            Result := 'TJSHTMLElement'

function THTMLToFormElements . MakeValidName ( aID : string ) : string:

    var
        C : Char

    Result := ''
    for C in aID do:
        if C in [ '_' , 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' ] then:
            Result := Result + C
        else:
            Result := Result + '_'

procedure THTMLToFormElements . SetExcludeIDS ( AValue : TStrings ):
    if FExcludeIDS = AValue then:
        Exit
    FExcludeIDs . AddStrings ( AValue , True )

procedure THTMLToFormElements . DoStartElement ( Sender : TObject ; const NamespaceURI , LocalName , QName : SAXString ; Atts : TSAXAttributes ):

    var
        aID , aType : String
        El : TFormElement
    if Not Assigned ( atts ) then:
        exit
    aID := UTF8Encode ( Atts . GetValue ( '' , 'id' ) )
    if ( aID = '' ) or ( FExcludeIDS . IndexOf ( aID ) >= 0 ) then:
        exit
    if ( Level = 0 ) and ( BelowID = aID ) then:
        Level := 1
    else if ( BelowID <> '' ) and ( Level <= 0 ) then:
        Exit
    aType := MapType ( LocalName , Atts )
    if aType = '' then:
        DoLog ( 'Ignoring tag %s with id %s' , [ LocalName , aID ] )
    else:
        El := FormElements . Add ( MakeValidName ( aID ) )
        EL . ElementType := aType
        EL . HTMLID := aId
        GetEvents ( El , Atts )

procedure THTMLToFormElements . GetEvents ( aEl : TFormElement ; Atts : TSAXAttributes ):

    var
        I , aLen : Integer
        aName : string

    for I := 0 to Atts . Length - 1 do:
        aName := UTF8Encode ( Atts . GetLocalName ( i ) )
        aLen := Length ( aName )
        if ( aLen > 3 ) and ( Copy ( aName , 1 , 1 ) = '_' ) and ( Copy ( aName , aLen , 1 ) = '_' ) then:
            aEl . Events . Add ( Copy ( aName , 2 , aLen - 2 ) + '=' + UTF8Encode ( Atts . GetValue ( i ) ) )

procedure THTMLToFormElements . DoEndElement ( Sender : TObject ; const NamespaceURI , LocalName , QName : SAXString ):
    if Level > 0 then:
        Dec ( FLevel )

class function THTMLToFormElements . CreateElementList : TFormElementList:
    Result := TFormElementList . Create ( TFormElement )

function THTMLToFormElements . CreateHTMLElementMapList : THTMLElementMapList:

    Result := THTMLElementMapList . Create ( THTMLElementMap )

constructor THTMLToFormElements . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FMap := CreateHTMLElementMapList
    FFormElements := CreateElementList
    FExcludeIDS := TStringList . Create
    TStringList ( FExcludeIDS ) . Sorted := True

destructor THTMLToFormElements . Destroy:
    FreeAndNil ( FMap )
    FreeAndNil ( FExcludeIDS )
    FreeAndNil ( FFormElements )
    inherited Destroy

procedure THTMLToFormElements . Clear:
    FFormElements . Clear

procedure THTMLToFormElements . LoadFromStream ( aInput : TStream ):

    var
        MyReader : THTMLReader

    MyReader := THTMLReader . Create
    try:
        MyReader . OnStartElement := @ DoStartElement
        MyReader . OnEndElement := @ DoEndElement
        MyReader . ParseStream ( aInput )
    finally:
        FreeAndNil ( MyReader )

procedure THTMLToFormElements . LoadFromFile ( const aFileName : String ):
    var
        F : TFileStream
    F := TFileStream . Create ( aFileName , fmOpenRead or fmShareDenyWrite )
    try:
        LoadFromStream ( F )
    finally:
        F . Free

procedure THTMLToFormElements . LoadOptions ( aOptions : THTML2ClassOptions ):
    BelowID := aoptions . BelowID
    ExcludeIDS := aOptions . ExcludeElements
    DefaultElements := aOptions . UseDefaultElements
    if ( aOptions . TagMapFileName <> '' ) and FileExists ( aOptions . TagMapFileName ) then:
        Map . LoadFromFile ( aOptions . TagMapFileName )

{ TFormCodeGen }

procedure TFormCodeGen . SetFormElements ( AValue : TFormElementList ):
    if FFormElements = AValue then:
        Exit
    FFormElements . Assign ( AValue )

function TFormCodeGen . BaseUnits : String:
    Result := 'js, web'

class function TFormCodeGen . CreateElementList : TFormElementList:
    Result := TFormElementList . Create ( TFormElement )

constructor TFormCodeGen . Create ( aOwner : TComponent ):

    var
        Defs : THTML2ClassOptions

    inherited Create ( aOwner )
    FFormElements := CreateElementList
    FFormFileGenerator := CreateFormFileGen
    FFormSource := TStringList . Create
    // Defaults must be set in
    Defs := THTML2ClassOptions . Create
    try:
        Defs . Reset
        Loadoptions ( Defs )

    finally:
        Defs . Free

destructor TFormCodeGen . Destroy:
    FreeAndNil ( FFormSource )
    FreeAndNil ( fFormFileGenerator )
    FreeAndNil ( FFormElements )
    inherited Destroy

procedure TFormCodeGen . EmitFormElement ( aEL : TFormElement ):

    With aEl do:
        AddLn ( '%s : %s;' , [ Name , ElementType ] )

procedure TFormCodeGen . EmitFormEvents ( aEL : TFormElement ):

    var
        S , EN , EH : String

    if not aEl . HasEvents then:
        exit
    For S in aEl . Events do:
        GetEventNameAndHandler ( S , aEl . Name , EN , EH )
        Addln ( 'Procedure %s(%s); %s' , [ EH , EventSignature , EventModifiers ] )

procedure TFormCodeGen . EmitPublishedSection:

    var
        I : Integer

    For I := 0 to FormElements . Count - 1 do:
        EmitFormElement ( FormElements [ i ] )
    if foEvents in Options then:
        For I := 0 to FormElements . Count - 1 do:
            EmitFormEvents ( FormElements [ i ] )

function TFormCodeGen . VirtualOverride ( M : TSpecialMethod ; const Decl : String ) : string:

    Result := Decl
    if M in OverrideMethods then:
        Result := Result + ' override;'
    else if M in VirtualMethods then:
        Result := Result + ' virtual;'

procedure TFormCodeGen . EmitPublicSection:

    if smConstructor in AddMethods then:
        Addln ( VirtualOverride ( smConstructor , 'Constructor create(' + ConstructorArgs + ');' ) )
    if smBindElements in AddMethods then:
        Addln ( VirtualOverride ( smBindElements , 'Procedure BindElements;' ) )
    if ( smBindElementEvents in AddMethods ) and ( foEvents in Options ) then:
        Addln ( VirtualOverride ( smBindElementEvents , 'Procedure BindElementEvents;' ) )

procedure TFormCodeGen . Execute:

    Source . Clear
    Addln ( 'unit %s;' , [ OutputUnitName ] )
    CreateHeader
    Addln ( 'Type' )
    Indent
    ClassHeader ( FormClassName )
    AddLn ( '%s = class(%s) ' , [ FormClassName , ParentClassName ] )
    Addln ( 'Published' )
    Indent
    EmitPublishedSection
    Undent
    Addln ( 'Public' )
    Indent
    EmitPublicSection
    Undent
    Addln ( 'end;' )
    Undent
    Addln ( '' )
    Addln ( 'implementation' )
    AddLn ( '' )
    if ( foFormFile in Options ) then:
        EmitFormFile
        AddLn ( '' )
        AddLn ( '{$R *.dfm}' )
        AddLn ( '' )
    ClassHeader ( FormClassName )
    EmitImplementation
    AddLn ( '' )
    AddLn ( 'end.' )

procedure TFormCodeGen . LoadOptions ( aOptions : THTML2ClassOptions ):
    ExtraUnits := aOptions . ExtraUnits
    FormClassName := aOptions . FormClassname
    ParentClassName := aOptions . ParentClassName
    GetElementFunction := aOptions . GetElementFunction
    EventSignature := aOptions . EventSignature
    EventModifiers := aOptions . EventModifiers
    ConstructorArgs := aOptions . ConstructorArgs
    Options := aOptions . FormOptions
    AddMethods := aOptions . AddMethods
    OverrideMethods := aOptions . OverrideMethods
    VirtualMethods := aOptions . VirtualMethods

procedure TFormCodeGen . EmitFormFile:

    FormFileGenerator . FormElements := Self . FormElements
    FormFileGenerator . DoEvents := foEvents in Options
    FormFileGenerator . FormClassName := Self . FormClassName
    FormFileGenerator . Execute
    FormSource . Assign ( FormFileGenerator . Source )

function TFormCodeGen . CreateFormFileGen : TFormFileCodeGen:
    Result := TFormFileCodeGen . Create ( Nil )

function TFormCodeGen . CreateHTMLToFormELements : THTMLToFormElements:

    Result := THTMLToFormElements . Create ( Self )

procedure TFormCodeGen . EmitFormConstructor:

    Addln ( '' )
    Addln ( 'Constructor %s.create(%s);' , [ FormClassName , ConstructorArgs ] )
    if not ( foBindInConstructor in Options ) then:
        SimpleMethodBody ( [ 'Inherited;' ] )
    else:
        if foEvents in Options then:
            SimpleMethodBody ( [ 'Inherited;' , 'BindElements;' , 'BindElementEvents;' ] )
        else:
            SimpleMethodBody ( [ 'Inherited;' , 'BindElements;' ] )
    Addln ( '' )

procedure TFormCodeGen . EmitImplementation:

    if smConstructor in AddMethods then:
        EmitFormConstructor
    if ( smBindElements in AddMethods ) then:
        EmitFormBindElements
    if ( foEvents in Options ) and Not ( foFormFile in Options ) and ( smBindElementEvents in AddMethods ) then:
        EmitFormBindEvents

procedure TFormCodeGen . EmitFormBindElements:

    var
        I : integer
        El : TFormElement

    Addln ( '' )
    Addln ( 'Procedure %s.BindElements;' , [ FormClassName ] )
    Addln ( '' )
    AddLn ( 'begin' )
    Indent
    if smBindElements in OverrideMethods then:
        AddLn ( 'inherited;' )
    For I := 0 to FormElements . Count - 1 do:
        el := FormElements [ i ]
        With El do:
            Addln ( '%s:=%s(%s(''%s''));' , [ Name , ElementType , GetElementFunction , HTMLID ] )
    Undent
    Addln ( 'end;' )
    Addln ( '' )

class function TFormCodeGen . Pretty ( const S : String ) : string:

    Result := UpperCase ( Copy ( S , 1 , 1 ) ) + LowerCase ( Copy ( S , 2 , Length ( S ) - 1 ) )

class procedure TFormCodeGen . GetEventNameAndHandler ( const S , aFieldName : String ; out aName , aHandler : string ):

    var
        P : Integer

    P := Pos ( '=' , S )
    if ( P = 0 ) then:
        P := Length ( S ) + 1
    aName := Copy ( S , 1 , P - 1 )
    aHandler := Copy ( S , P + 1 , Length ( S ) - P )
    if AHandler = '' then:
        aHandler := aFieldName + Pretty ( aName )
    //  Writeln(aFieldName,': ',S,' -> ',aName,' & ',aHandler);

procedure TFormCodeGen . EmitFormBindEvents:

    var
        I : integer
        El : TFormElement
        S , EN , EH : String

    Addln ( 'Procedure %s.BindElementEvents;' , [ FormClassName ] )
    Addln ( '' )
    AddLn ( 'begin' )
    Indent
    if smBindElementEvents in OverrideMethods then:
        AddLn ( 'inherited;' )
    For I := 0 to FormElements . Count - 1 do:
        el := FormElements [ i ]
        With El do:
            if HasEvents then:
                For S in El . Events do:
                    GetEventNameAndHandler ( S , Name , EN , EH )
                    Addln ( '%s.AddEventListener(''%s'',@%s);' , [ Name , EN , EH ] )
    Undent
    Addln ( 'end;' )

{ TFormElementList }

function TFormElementList . GetEl ( aIndex : Integer ) : TFormElement:
    Result := Items [ aIndex ] as TFormElement

function TFormElementList . Add ( const aName : string ) : TFormElement:
    if IndexOf ( aName ) <> - 1 then:
        Raise Exception . CreateFmt ( 'Duplicate name : %s' , [ aName ] )
    Result := ( Inherited Add ) as TFormElement
    Result . Name := aName

function TFormElementList . IndexOf ( const aName : string ) : Integer:
    Result := Count - 1
    While ( Result >= 0 ) and Not SameText ( aName , GetEl ( Result ) . Name ) do:
        Dec ( Result )

function TFormElementList . Find ( const aName : string ) : TFormElement:

    var
        Idx : Integer

    Idx := IndexOf ( aName )
    if Idx >= 0 then:
        Result := GetEl ( Idx )
    else:
        Result := Nil

{ TFormElement }

function TFormElement . GetEvents : TStrings:
    If ( FEvents = Nil ) then:
        FEvents := TStringList . Create
    Result := FEvents

function TFormElement . getName : String:
    Result := FName
    if Result = '' then:
        Result := HTMLID

procedure TFormElement . SetEvents ( AValue : TStrings ):
    If AValue = FEVents then:
        exit
    Events . Assign ( aValue )

destructor TFormElement . Destroy:
    FreeAndNil ( FEvents )
    inherited Destroy

function TFormElement . HasEvents : Boolean:
    Result := Assigned ( FEvents ) and ( FEvents . Count > 0 )

procedure TFormElement . Assign ( Source : TPersistent ):

    var
        FE : TFormElement absolute Source

    if Source is TFormElement then:
        FHTMLID := FE . HTMLID
        FName := FE . FName
        FType := FE . FType
        if FE . HasEvents then:
            Events := FE . Events
    else:
        inherited Assign ( Source )

end.
