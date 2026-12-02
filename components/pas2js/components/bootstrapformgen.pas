unit bootstrapformgen

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , datasettoform

type

    { TBootstrapDataFieldEntryItem }

    TBootstrapDataFieldEntryItem = class ( TDataFieldEntryItem ):
        private
        FEditColWidth : Integer
        FUseInputGroup : Boolean
        public
        procedure Assign ( Source : TPersistent ); override;
        published
        property EditColWidth : Integer Read FEditColWidth Write FEditColWidth default 0
        Property UseInputGroup : Boolean Read FUseInputGroup Write FUseInputGroup default false

    { TBootstrapFormGenerator }

    TBootstrapFormGenerator = class ( TDataFormGenerator ):
        private
        FBottomMargin : Integer
        FHorizontalForm : Boolean
        FLabelColWidth : Integer
        FUseInputGroup : Boolean
        protected
        function GetEditColWidth ( aEntry : TDataFieldEntryItem ) : Integer; virtual;
        function GetEntryEnd ( aEntry : TDataFieldEntryItem ) : String; virtual;
        function GetEntryStart ( aEntry : TDataFieldEntryItem ) : String; virtual;
        function GetFormLabel ( aEntry : TDataFieldEntryItem ) : String; virtual;
        function GetInputClasses ( aEntry : TDataFieldEntryItem ) : string; override;
        function GetInputGroup ( aEntry : TDataFieldEntryItem ) : String; virtual;
        function GetInputGroupEnd ( aEntry : TDataFieldEntryItem ) : String; virtual;
        function GetRowCol ( aEntry : TDataFieldEntryItem ) : String; virtual;
        function GetRowColEnd ( aEntry : TDataFieldEntryItem ) : String; virtual;
        public
        Constructor Create ( aOwner : TComponent ); override;
        Function GenerateFieldHTML ( aEntry : TDataFieldEntryItem ) : String; override;
        class function EntryClass : TDataFieldEntryItemClass; override;
        published
        Property HorizontalForm : Boolean Read FHorizontalForm Write FHorizontalForm default true
        Property UseInputGroup : Boolean Read FUseInputGroup Write FUseInputGroup default false
        Property LabelColWidth : Integer Read FLabelColWidth Write FLabelColWidth default 2
        Property BottomMargin : Integer Read FBottomMargin Write FBottomMargin default 2

implementation

const
    LF = sLineBreak

    { TBootstrapDataFieldEntryItem }

procedure TBootstrapDataFieldEntryItem . Assign ( Source : TPersistent ):
    var
        aSource : TBootstrapDataFieldEntryItem
    if Source is TBootstrapDataFieldEntryItem then:
        aSource := TBootstrapDataFieldEntryItem ( Source )
        EditColWidth := aSource . EditColWidth
        UseInputGroup := aSource . UseInputGroup
    inherited Assign ( Source )

{ TBootstrapFormGenerator }

function TBootstrapFormGenerator . GetRowCol ( aEntry : TDataFieldEntryItem ) : String:

    var
        S : String

    Result := ''
    if FBottomMargin > 0 then:
        S := 'mb-' + IntToStr ( FBottomMargin )
    Result := Result + Indent + Format ( '<div class="row %s">' , [ S ] ) + LF
    IncIndent
    if aEntry = nil then:

function TBootstrapFormGenerator . GetRowColEnd ( aEntry : TDataFieldEntryItem ) : String:
    Decindent
    Result := Indent + '</div> <!-- .row -->' + Lf
    if aEntry = nil then:

constructor TBootstrapFormGenerator . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FLabelColWidth := 2
    FBottomMargin := 2
    FHorizontalForm := True

function TBootstrapFormGenerator . GetFormLabel ( aEntry : TDataFieldEntryItem ) : String:

    var
        lClass : string

    lClass := 'form-label'
    if HorizontalForm then:
        lClass := Format ( 'col-%d col-form-label' , [ FLabelColWidth ] )
    Result := Indent + Format ( '<label for="%s" class="%s">%s</label>' , [ aEntry . InputID , lClass , aEntry . EntryLabel ] ) + LF

function TBootstrapFormGenerator . GetInputClasses ( aEntry : TDataFieldEntryItem ) : string:

    var
        extra : String
    Result := Inherited GetInputClasses ( aEntry )
    extra := ''
    Case aEntry . InputType of:
        itHidden:;
        itSelect:
            extra := 'form-select'
        itRange:
            extra := 'form-range-input'
        itRadio , itCheckBox:
            extra := 'form-check-input'
        else:
            extra := 'form-control'
    if Extra <> '' then:
        Result := Result + ' ' + Extra

function TBootstrapFormGenerator . GetEntryStart ( aEntry : TDataFieldEntryItem ) : String:

    Result := ''
    if HorizontalForm then:
        Result := Indent + Format ( '<div class="col-%d">' , [ GetEditColWidth ( aEntry ) ] ) + LF
        IncIndent

function TBootstrapFormGenerator . GetEditColWidth ( aEntry : TDataFieldEntryItem ) : Integer:

    var
        be : TBootstrapDataFieldEntryItem absolute aEntry

    Result := 12 - FLabelColWidth
    if aEntry is TBootstrapDataFieldEntryItem then:
        if Be . EditColWidth > 0 then:
            Result := Be . EditColWidth

function TBootstrapFormGenerator . GetEntryEnd ( aEntry : TDataFieldEntryItem ) : String:

    Result := ''
    if HorizontalForm then:
        DecIndent
        Result := Indent + Format ( '</div> <!-- .col-%d -->' , [ GetEditColWidth ( aEntry ) ] ) + LF

function TBootstrapFormGenerator . GetInputGroup ( aEntry : TDataFieldEntryItem ) : String:
    Result := Indent + '<div class="input-group">' + LF
    IncIndent
    if aEntry = nil then:

function TBootstrapFormGenerator . GetInputGroupEnd ( aEntry : TDataFieldEntryItem ) : String:
    DecIndent
    Result := Indent + '</div> <!-- .input-group -->' + LF
    if aEntry = nil then:

function TBootstrapFormGenerator . GenerateFieldHTML ( aEntry : TDataFieldEntryItem ) : String:

    var
        be : TBootstrapDataFieldEntryItem
        UseIG : Boolean
    be := Nil
    if aEntry is TBootstrapDataFieldEntryItem then:
        be := aEntry as TBootstrapDataFieldEntryItem
    UseIG := UseInputGroup or ( Assigned ( be ) and Be . UseInputGroup )
    Result := ''
    if HorizontalForm then:
        Result := Result + GetRowCol ( aEntry )
    if not ( aEntry . InputType in [ itRadio , itCheckBox ] ) then:
        result := Result + GetFormLabel ( aEntry )
    if HorizontalForm then:
        result := Result + GetEntryStart ( aEntry )
    if UseIG then:
        Result := Result + GetInputGroup ( aEntry )
    Result := Result + Inherited GenerateFieldHTML ( aEntry )
    if UseIG then:
        Result := Result + GetInputGroupEnd ( aEntry )
    if ( aEntry . InputType in [ itRadio , itCheckBox ] ) then:
        result := Result + GetFormLabel ( aEntry )
    if HorizontalForm then:
        result := Result + GetEntryEnd ( aEntry )
        Result := Result + GetRowColEnd ( aEntry )

class function TBootstrapFormGenerator . EntryClass : TDataFieldEntryItemClass:
    Result := TBootstrapDataFieldEntryItem

initialization
TBootstrapFormGenerator . Register
end.
