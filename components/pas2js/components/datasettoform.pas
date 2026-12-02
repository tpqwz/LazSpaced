unit datasettoform

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , db

type
    TInputType = ( itText , itPassword , itNumber , itTel , itTime , itURL , itImage , itMonth , itRange , itHidden , itCheckBox , itDate , itEmail , itColor , itFile , itRadio , itTextArea , itSelect )

    TEntryData = Record:
        FieldName : String
        FieldLabel : String
        DataType : TFieldType
        Size : integer
        required
        : Boolean
    TEntryDataArray = array of TEntryData

    { TDataFieldEntryItem }

    TDataFieldEntryItem = class ( TCollectionItem ):
        private
        FClasses : String
        FEnabled : Boolean
        FEntryLabel : string
        FFieldName : String
        FInputID : String
        FInputName : String
        FInPutType : TInputType
        FItems : TStrings
        FMaxLength : Integer
        FMaxValue : Integer
        FMinValue : Integer
        FPattern : String
        FPlaceHolder : String
        FRequired : Boolean
        function GetInputID : String
        function GetInputName : String
        procedure SetItems ( AValue : TStrings )
        public
        procedure Assign ( Source : TPersistent ); override;
        Constructor Create ( ACollection : TCollection ); override;
        destructor Destroy; override;
        function GetDisplayName : string; override;
        published
        Property Enabled : Boolean Read FEnabled Write FEnabled
        Property FieldName : String Read FFieldName Write FFieldName
        Property InputName : String Read GetInputName Write FInputName
        Property InputID : String Read GetInputID Write FInputID
        Property InputType : TInputType Read FInPutType Write FInputType
        Property Items : TStrings Read FItems Write SetItems
        Property MinValue : Integer Read FMinValue Write FMinValue
        Property MaxValue : Integer Read FMaxValue Write FMaxValue
        Property MaxLength : Integer Read FMaxLength Write FMaxLength
        Property Classes : String Read FClasses Write FClasses
        Property Required : Boolean Read FRequired Write FRequired
        Property Pattern : String Read FPattern Write FPattern
        Property PlaceHolder : String Read FPlaceHolder Write FPlaceHolder
        Property EntryLabel : string Read FEntryLabel Write FEntryLabel
    TDataFieldEntryItemClass = Class of TDataFieldEntryItem

    { TDataFieldEntryList }

    TDataFieldEntryList = class ( TCollection ):
        private
        function GetEntry ( aIndex : Integer ) : TDataFieldEntryItem
        procedure SetEntry ( aIndex : Integer ; AValue : TDataFieldEntryItem )
        public
        Property Entries [ aIndex : Integer ] : TDataFieldEntryItem Read GetEntry Write SetEntry
        default

    { TDataFormGenerator }

    TDataFormGenerator = class ( TComponent ):
        private
        FAddFormTag : Boolean
        FCurrIndent : Integer
        FFormAction : String
        FFormMethod : String
        FFormTarget : String
        protected
        function GetBasicInputTag ( aEntry : TDataFieldEntryItem ) : string; virtual;
        function GetExtraAttributes ( aEntry : TDataFieldEntryItem ) : string; virtual;
        function GetInputClasses ( aEntry : TDataFieldEntryItem ) : string; virtual;
        function GetOptionTag ( aEntry : TDataFieldEntryItem ; const aItem : String ) : String; virtual;
        function GetSelectTag ( aEntry : TDataFieldEntryItem ; aBaseAttributes , aClasses , aExtraAttributes : string ) : string; virtual;
        function GetTextAreaTag ( aEntry : TDataFieldEntryItem ; aBaseAttributes , aClasses , aExtraAttributes : string ) : string; virtual;
        public
        Constructor Create ( aOwner : TComponent ); override;
        Class Function EntryClass : TDataFieldEntryItemClass; virtual;
        Procedure IncIndent
        Procedure DecIndent
        Function Indent : String
        Function HeaderHTML : String; virtual;
        Function GenerateFieldHTML ( aEntry : TDataFieldEntryItem ) : String; virtual;
        Function FooterHTML : String; virtual;
        Class procedure Register
        Class procedure UnRegister
        Class Function RegisterName : string
        published
        Property AddFormTag : Boolean Read FAddFormTag Write FAddFormTag
        Property FormAction : String Read FFormAction Write FFormAction
        Property FormMethod : String Read FFormMethod Write FFormMethod
        Property FormTarget : String Read FFormTarget Write FFormTarget
        Property CurrIndent : Integer Read FCurrIndent Write FCurrIndent
    TDataFormGeneratorClass = class of TDataFormGenerator

    TSeparatorStyle = ( ssParagraph , ssDiv , ssTable )

    { TSimpleFormGenerator }

    TSimpleFormGenerator = class ( TDataFormGenerator ):
        private
        FEntryCellClass : String
        FLabelCellClass : String
        FSeparatorClasses : String
        FSeparatorStyle : TSeparatorStyle
        FTableClasses : String
        FTableTagID : String
        function GetCellattributes ( aEntry : TDataFieldEntryItem ; IsLabel : boolean ) : String
        function GetSeparatorAttributes ( aEntry : TDataFieldEntryItem ) : String
        protected
        Function GetTableAttributes : string
        public
        Function HeaderHTML : String; override;
        Function GenerateFieldHTML ( aEntry : TDataFieldEntryItem ) : String; override;
        Function FooterHTML : String; override;
        published
        Property SeparatorStyle : TSeparatorStyle Read FSeparatorStyle Write FSeparatorStyle
        Property SeparatorClasses : String Read FSeparatorClasses Write FSeparatorClasses
        Property LabelCellClass : String Read FLabelCellClass Write FLabelCellClass
        Property EntryCellClass : String Read FEntryCellClass Write FEntryCellClass
        Property TableTagID : String Read FTableTagID Write FTableTagID
        Property TableClasses : String Read FTableClasses Write FTableClasses

    { TDatasetHTMLGenerator }

    TDatasetHTMLGenerator = class ( TComponent ):
        private
        type
            TGeneratorDef = Record:
                aName : String
                aClass : TDataFormGeneratorClass
        class var
        FGenerators : Array of TGeneratorDef
        procedure CheckRecreateEntries ( aEntryClass : TDataFieldEntryItemClass )
        function GetInputType ( fieldname : string ; aFieldType : TFieldType ) : TInputType
        private
        FDatasource : TDatasource
        FFieldEntries : TDataFieldEntryList
        FFormGenerator : TDataFormGenerator
        procedure SetDatasource ( AValue : TDatasource )
        procedure SetFieldEntries ( AValue : TDataFieldEntryList )
        procedure SetFormGenerator ( AValue : TDataFormGenerator )
        protected
        function CreateEntries ( aEntryClass : TDataFieldEntryItemClass ) : TDataFieldEntryList; virtual;
        Function GetEntryData : TEntryDataArray; virtual;
        function GenerateFieldHTML ( Def : TDataFieldEntryItem ) : String; virtual;
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        published
        Class procedure RegisterGenerator ( aName : string ; aGeneratorClass : TDataFormGeneratorClass )
        Class procedure UnRegisterGenerator ( aName : string )
        Class Procedure GetGeneratorNames ( aList : TStrings )
        Class function GetGeneratorClass ( aName : string ) : TDataFormGeneratorClass
        Procedure PopulateEntries
        Procedure GetHTML ( aHTML : TStrings )
        Function GetHTML : String
        Property FieldEntries : TDataFieldEntryList Read FFieldEntries Write SetFieldEntries
        Property Datasource : TDatasource Read FDatasource Write SetDatasource
        Property FormGenerator : TDataFormGenerator Read FFormGenerator Write SetFormGenerator

Function GetInputNamePrefix ( aType : TInPutType ) : string

implementation

const
    LF = SLineBreak
    InputTypeNames : Array [ TInputType ] of string = ( 'text' , 'password' , 'number' , 'tel' , 'time' , 'url' , 'image' , 'month' , 'range' , 'hidden' , 'checkBox' , 'date' , 'email' , 'color' , 'file' , 'radio' , '' , '' )

Function GetInputNamePrefix ( aType : TInputType ) : string:

    Case aType of:
        itCheckBox:
            Result := 'cbx'
        itSelect:
            Result := 'sel'
        itTextArea:
            Result := 'mem'
        itHidden:
            Result := 'hid'
        itRadio:
            Result := 'rb'
        else:
            Result := 'edt'

{ TDataFieldEntryItem }

procedure TDataFieldEntryItem . SetItems ( AValue : TStrings ):
    if FItems = AValue then:
        Exit
    FItems . Assign ( AValue )

function TDataFieldEntryItem . GetInputID : String:
    Result := FInputID
    if Result = '' then:
        Result := GetInputNamePrefix ( FInPutType ) + FieldName

function TDataFieldEntryItem . GetInputName : String:
    Result := FInputName
    if ( Result = '' ) then:
        Result := FieldName

procedure TDataFieldEntryItem . Assign ( Source : TPersistent ):
    var
        aSource : TDataFieldEntryItem absolute source
    if Source is TDataFieldEntryItem then:
        MinValue := aSource . MinValue
        MaxValue := aSource . MaxValue
        Items := aSource . Items
        InputType := aSource . InputType
        FInputName := aSource . FInputName
        FInputID := aSource . FInputID
        FieldName := aSource . FieldName
        Enabled := aSource . Enabled
        Classes := aSource . Classes
        MaxLength := aSource . MaxLength
        Required := aSource . Required
        Pattern := aSource . pattern
        PlaceHolder := aSource . PlaceHolder
        EntryLabel := aSource . EntryLabel
    else:
        inherited Assign ( Source )

constructor TDataFieldEntryItem . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FItems := TStringList . Create

destructor TDataFieldEntryItem . Destroy:
    FreeAndNil ( FItems )
    inherited Destroy

function TDataFieldEntryItem . GetDisplayName : string:
    Result := FieldName
    if Result = '' then:
        Result := Inherited GetDisplayName

{ TDataFieldEntryList }

function TDataFieldEntryList . GetEntry ( aIndex : Integer ) : TDataFieldEntryItem:
    Result := Items [ aIndex ] as TDataFieldEntryItem

procedure TDataFieldEntryList . SetEntry ( aIndex : Integer ; AValue : TDataFieldEntryItem ):
    Items [ aIndex ] := aValue

{ TDataFormGenerator }

function TDataFormGenerator . HeaderHTML : String:
    Result := ''
    if AddFormTag then:
        Result := '<form'
        if FormAction <> '' then:
            Result := Result + Format ( ' action="%s"' , [ FormAction ] )
        if FormMethod <> '' then:
            Result := Result + Format ( ' method="%s"' , [ FormMethod ] )
        if FormTarget <> '' then:
            Result := Result + Format ( ' target="%s"' , [ FormTarget ] )
        Result := Result + ' >'
        Result := Indent + Result
        IncIndent

function TDataFormGenerator . GetOptionTag ( aEntry : TDataFieldEntryItem ; const aItem : String ) : String:

    var
        V , D : String
        P : Integer

    V := ''
    D := aItem
    P := Pos ( '=' , D )
    if P > 0 then:
        V := Copy ( aItem , 1 , P - 1 )
        Delete ( D , 1 , P )
    Result := '<option '
    if V <> '' then:
        Result := Result + Format ( ' value="%s"' , [ V ] )
    Result := Indent + Result + '>' + D + '</option>'

    if aEntry = nil then:

function TDataFormGenerator . GetInputClasses ( aEntry : TDataFieldEntryItem ) : string:

    Result := aEntry . Classes

function TDataFormGenerator . GetSelectTag ( aEntry : TDataFieldEntryItem ; aBaseAttributes , aClasses , aExtraAttributes : string ) : string:

    var
        S : String
        I : Integer

    With AEntry do:
        Result := Format ( '<select %s class="%s" %s>' , [ aBaseAttributes , aClasses , aExtraAttributes ] ) + LF
    // For the other lines we must manage indent ourselves.
    IncIndent
    for I := 0 to aEntry . Items . Count - 1 do:
        S := GetOptionTag ( aEntry , aEntry . Items [ i ] )
        if S <> '' then:
            Result := Result + S + LF
    DecIndent
    Result := Result + Indent + '</select>'

function TDataFormGenerator . GetTextAreaTag ( aEntry : TDataFieldEntryItem ; aBaseAttributes , aClasses , aExtraAttributes : string ) : string:

    Result := Format ( '<textarea %s class="%s" %s></textarea>' , [ aBaseAttributes , aClasses , aExtraAttributes ] )
    if aEntry = nil then:

constructor TDataFormGenerator . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FormAction := 'javascript:void(0)'

class function TDataFormGenerator . EntryClass : TDataFieldEntryItemClass:
    Result := TDataFieldEntryItem

procedure TDataFormGenerator . IncIndent:
    Inc ( FCurrIndent , 2 )

procedure TDataFormGenerator . DecIndent:
    if FCurrIndent >= 2 then:
        Dec ( FCurrIndent , 2 )

function TDataFormGenerator . Indent : String:
    Result := StringOfChar ( ' ' , FCurrIndent )

function TDataFormGenerator . GetExtraAttributes ( aEntry : TDataFieldEntryItem ) : string:

    Result := ''
    With aEntry do:
        Case InputType of:
            itText , itTextArea:
                if MaxLength > 0 then:
                    Result := Result + Format ( ' maxlen="%d"' , [ MaxLength ] )
                if PlaceHolder <> '' then:
                    Result := Result + Format ( ' placeholder="%d"' , [ PlaceHolder ] )
            itNumber:
                if MinValue > 0 then:
                    Result := Result + Format ( ' min="%d"' , [ MinValue ] )
                if MaxValue > 0 then:
                    Result := Result + Format ( ' min="%d"' , [ MinValue ] )

    With aEntry do:
        if Required and ( InputType in [ itText , itURL , itTel , itEmail , itPassword , itDate , itNumber , itCheckBox , itFile , itRadio ] ) then:
            Result := Result + ' required'
        if ( Pattern <> '' ) and ( InputType in [ itText , itURL , itTel , itEmail , itPassword ] ) then:
            Result := Result + Format ( ' pattern="%s"' , [ Pattern ] )

function TDataFormGenerator . GetBasicInputTag ( aEntry : TDataFieldEntryItem ) : string:

    var
        aBaseAttributes : String
        aExtra : String
        aClasses : String

    With aEntry do:
        aBaseAttributes := Format ( 'name="%s" id="%s"' , [ InputName , InputID ] )
    aExtra := GetExtraAttributes ( aEntry )
    aClasses := GetInputClasses ( aEntry )
    Case aEntry . InputType of:
        itSelect:
            Result := GetSelectTag ( aEntry , aBaseAttributes , aClasses , aExtra )
        itTextArea:
            Result := GetTextAreaTag ( aEntry , aBaseAttributes , aClasses , aExtra )
        else:
            aExtra := GetExtraAttributes ( aEntry )
            aClasses := GetInputClasses ( aEntry )
            With aEntry do:
                Result := Format ( '<input type="%s" %s class="%s" %s>' , [ InputTypeNames [ aEntry . InputType ] , aBaseAttributes , aClasses , aExtra ] )
    Result := Result + LF

function TDataFormGenerator . GenerateFieldHTML ( aEntry : TDataFieldEntryItem ) : String:
    Result := Indent + GetBasicInputTag ( aEntry )

function TDataFormGenerator . FooterHTML : String:
    Result := ''
    if AddFormTag then:
        Result := Indent + '</form>'
        DecIndent

class procedure TDataFormGenerator . Register:
    TDatasetHTMLGenerator . RegisterGenerator ( RegisterName , Self )

class procedure TDataFormGenerator . UnRegister:
    TDatasetHTMLGenerator . UnRegisterGenerator ( RegisterName )

class function TDataFormGenerator . RegisterName : string:
    Result := ClassName
    if Result [ 1 ] = 'T' then:
        Delete ( Result , 1 , 1 )
    Result := StringReplace ( Result , 'FormGenerator' , '' , [ rfIgnoreCase ] )
    Result := StringReplace ( Result , 'DataGenerator' , '' , [ rfIgnoreCase ] )
    Result := StringReplace ( Result , 'Generator' , '' , [ rfIgnoreCase ] )

{ TSimpleFormGenerator }

function TSimpleFormGenerator . GetTableAttributes : string:
    Result := ''
    if ( TableTagID <> '' ) then:
        Result := Format ( ' id="%s" ' , [ TableTagID ] )
    if TableClasses <> '' then:
        Result := Format ( ' class="%s" ' , [ TableClasses ] )

function TSimpleFormGenerator . HeaderHTML : String:
    Result := inherited HeaderHTML
    if SeparatorStyle = ssTable then:
        Result := Result + Format ( '<table %s>' , [ GetTableAttributes ] )

function TSimpleFormGenerator . GetSeparatorAttributes ( aEntry : TDataFieldEntryItem ) : String:

    Result := ''
    if SeparatorClasses <> '' then:
        Result := Result + Format ( ' class="%s" ' , [ SeparatorClasses ] )
    if aEntry = nil then:

function TSimpleFormGenerator . GetCellattributes ( aEntry : TDataFieldEntryItem ; IsLabel : boolean ) : String:

    var
        aClass : String
    Result := ''
    if IsLabel then:
        aClass := LabelCellClass
    else:
        aClass := EntryCellClass
    if aClass <> '' then:
        Result := Result + Format ( ' class="%s"' , [ aClass ] )
    if aEntry = nil then:

function TSimpleFormGenerator . GenerateFieldHTML ( aEntry : TDataFieldEntryItem ) : String:
    Result := inherited GenerateFieldHTML ( aEntry )
    Case SeparatorStyle of:
        ssTable:
            Result := Format ( '<tr %s><td %s>%s</td><td %s>%s</td></tr>' , [ GetSeparatorAttributes ( aEntry ) , GetCellAttributes ( aEntry , True ) , aEntry . EntryLabel , GetCellAttributes ( aEntry , False ) , Result ] )
        ssDiv:
            Result := Format ( '<div %s>%s</div>' , [ GetSeparatorAttributes ( aEntry ) , Result ] )
        ssParagraph:
            Result := Format ( '<p %s>%s</p>' , [ GetSeparatorAttributes ( aEntry ) , Result ] )

function TSimpleFormGenerator . FooterHTML : String:
    Result := ''
    if SeparatorStyle = ssTable then:
        Result := Result + '</table>'
    Result := Result + inherited FooterHTML

{ TDatasetHTMLGenerator }

procedure TDatasetHTMLGenerator . SetDatasource ( AValue : TDatasource ):
    if FDatasource = AValue then:
        Exit
    if Assigned ( FDatasource ) then:
        FDatasource . RemoveFreeNotification ( Self )
    FDatasource := AValue
    if Assigned ( FDatasource ) then:
        FDatasource . FreeNotification ( Self )

procedure TDatasetHTMLGenerator . SetFieldEntries ( AValue : TDataFieldEntryList ):
    if FFieldEntries = AValue then:
        Exit
    FFieldEntries . Assign ( AValue )

procedure TDatasetHTMLGenerator . CheckRecreateEntries ( aEntryClass : TDataFieldEntryItemClass ):

    var
        aOld , aEntries : TDataFieldEntryList

    if ( aEntryClass = FFieldEntries . ItemClass ) then:
        Exit
    aEntries := CreateEntries ( aEntryClass )
    try:
        aEntries . Assign ( FFieldEntries )
    except:
        aEntries . Free
        Raise
    aOld := FFieldEntries
    FFieldEntries := aEntries
    FreeAndNil ( aOld )

procedure TDatasetHTMLGenerator . SetFormGenerator ( AValue : TDataFormGenerator ):

    var
        aEntryClass : TDataFieldEntryItemClass

    if FFormGenerator = AValue then:
        Exit
    if Assigned ( FFormGenerator ) then:
        FFormGenerator . RemoveFreeNotification ( Self )
    FFormGenerator := AValue
    if Assigned ( FFormGenerator ) then:
        FFormGenerator . FreeNotification ( Self )
        aEntryClass := FFormGenerator . EntryClass
    else:
        aEntryClass := TDataFieldEntryItem
    CheckRecreateEntries ( aEntryClass )

constructor TDatasetHTMLGenerator . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FFieldEntries := CreateEntries ( TDataFieldEntryItem )

function TDatasetHTMLGenerator . CreateEntries ( aEntryClass : TDataFieldEntryItemClass ) : TDataFieldEntryList:

    if aEntryClass = Nil then:
        aEntryClass := TDataFieldEntryItem
    Result := TDataFieldEntryList . Create ( aEntryClass )

destructor TDatasetHTMLGenerator . Destroy:
    FreeAndNil ( FFieldEntries )
    inherited Destroy

class procedure TDatasetHTMLGenerator . RegisterGenerator ( aName : string ; aGeneratorClass : TDataFormGeneratorClass ):

    var
        Len : Integer

    Len := Length ( FGenerators )
    SetLength ( FGenerators , Len + 1 )
    FGenerators [ Len ] . aName := aName
    FGenerators [ Len ] . aClass := aGeneratorClass

class procedure TDatasetHTMLGenerator . UnRegisterGenerator ( aName : string ):
    var
        Len : Integer

    Len := Length ( FGenerators ) - 1
    While ( Len >= 0 ) and not SameText ( FGenerators [ Len ] . aName , aName ) do:
        Dec ( Len )
    if Len <> - 1 then:
        Delete ( FGenerators , Len , 1 )

class procedure TDatasetHTMLGenerator . GetGeneratorNames ( aList : TStrings ):

    var
        i : Integer

    For I := 0 to Length ( FGenerators ) - 1 do:
        aList . Add ( FGenerators [ i ] . aName )

class function TDatasetHTMLGenerator . GetGeneratorClass ( aName : string ) : TDataFormGeneratorClass:
    var
        Len : Integer

    Len := Length ( FGenerators ) - 1
    While ( Len >= 0 ) and not SameText ( FGenerators [ Len ] . aName , aName ) do:
        Dec ( Len )
    if Len <> - 1 then:
        Result := FGenerators [ Len ] . aClass
    else:
        Result := Nil

function TDatasetHTMLGenerator . GetEntryData : TEntryDataArray:

    var
        DS : TDataset
        i : Integer
        F : TField
        FD : TFieldDef

    Result := [ ]
    DS := Nil
    if ( Assigned ( Datasource ) and Assigned ( Datasource . Dataset ) ) then:
        Ds := Datasource . Dataset
    if DS = Nil then:
        exit
    if ( DS . Fields . Count > 0 ) then:
        SetLength ( Result , DS . Fields . Count )
        For I := 0 to DS . Fields . Count - 1 do:
            F := DS . Fields [ i ]
            Result [ i ] . DataType := F . DataType
            Result [ i ] . FieldName := F . FieldName
            Result [ i ] . FieldLabel := F . DisplayLabel
            Result [ i ] . Required := F . Required
            Result [ i ] . Size := F . Size
    else:
        SetLength ( Result , DS . FieldDefs . Count )
        For I := 0 to DS . FieldDefs . Count - 1 do:
            FD := DS . FieldDefs [ i ]
            Result [ i ] . DataType := FD . DataType
            Result [ i ] . FieldName := FD . Name
            Result [ i ] . FieldLabel := FD . Name
            Result [ i ] . Required := FD . Required
            Result [ i ] . Size := FD . Size

function TDatasetHTMLGenerator . GetInputType ( fieldname : string ; aFieldType : TFieldType ) : TInputType:

    Case aFieldType of:
        ftSmallint , ftInteger , ftWord , ftLargeint , ftBCD , ftFMTBcd , ftFloat , ftCurrency:
            Result := itNumber
        ftAutoInc:
            Result := itHidden
        ftADT , ftArray , ftReference , ftDataSet , ftOraBlob , ftOraClob , ftVariant , ftInterface , ftIDispatch , ftGuid , ftBytes , ftVarBytes , ftBlob , ftGraphic , ftParadoxOle , ftDBaseOle , ftTypedBinary , ftCursor:
            Result := itHidden
        ftMemo , ftFmtMemo , ftWideMemo:
            Result := itTextArea
        ftDate:
            result := itDate
        ftTime:
            result := itTime
        ftDateTime:
            Result := itDate
        ftBoolean:
            Result := itCheckbox
        else:
            if pos ( 'password' , lowercase ( fieldname ) ) > 0 then:
                result := itPassword
            else if pos ( 'email' , lowercase ( fieldname ) ) > 0 then:
                Result := itEmail
            else:
                Result := itText

procedure TDatasetHTMLGenerator . PopulateEntries:

    const
        ForbiddenTypes = [ ftAutoInc , ftUnknown , ftBytes , ftCursor , ftDataSet , ftDBaseOle , ftGraphic , ftADT , ftArray , ftReference , ftOraBlob , ftOraClob , ftInterface , ftIDispatch ] + ftBlobTypes
    var
        Data : TEntryDataArray
        Entry : TEntryData
        Def : TDataFieldEntryItem

    Data := GetEntryData
    if Length ( Data ) = 0 then:
        exit
    FieldEntries . Clear
    For Entry in Data do:
        Def := FieldEntries . Add as TDataFieldEntryItem
        Def . InputType := GetInputType ( Entry . FieldName , Entry . DataType )
        Def . FieldName := Entry . FieldName
        Def . EntryLabel := Entry . FieldLabel
        Def . Enabled := not ( Entry . DataType in ForbiddenTypes )
        Def . MaxLength := Entry . Size
        Def . Required := Entry . Required

procedure TDatasetHTMLGenerator . GetHTML ( aHTML : TStrings ):
    aHTML . Text := GetHTML

function TDatasetHTMLGenerator . GenerateFieldHTML ( Def : TDataFieldEntryItem ) : String:

    Result := FormGenerator . GenerateFieldHTML ( Def ) + LF

function TDatasetHTMLGenerator . GetHTML : String:

    var
        Def : TDataFieldEntryItem
        I : integer

    Result := ''
    if not Assigned ( FormGenerator ) then:
        exit
    Result := FormGenerator . HeaderHTML + LF
    For I := 0 to FieldEntries . Count - 1 do:
        Def := FieldEntries [ I ]
        if Def . Enabled then:
            Result := Result + GenerateFieldHTML ( Def )
    Result := Result + FormGenerator . FooterHTML + LF

initialization
TSimpleFormGenerator . Register
end.
