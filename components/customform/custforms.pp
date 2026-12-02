unit custforms

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
uses Classes , SysUtils , contnrs , Forms , LazUTF8 , ProjectIntf , NewItemIntf , FormEditingIntf

type

    { TCustomFormDescr }

    TCustomFormDescr = Class:
        private
        FAuthor : String
        FCaption : String
        FCategory : String
        FDescription : String
        FFormClass : TFormClass
        FLazPackage : String
        FUnitName : String
        public
        Constructor Create ( AFormClass : TFormClass ; const APackage : string )
        Constructor Create ( AFormClass : TFormClass ; Const ACaption , ADescription , AUnit , APackage : String )
        Property FormClass : TFormClass Read FFormClass Write FFormClass
        Property Caption : String Read FCaption Write FCaption
        Property Description : String Read FDescription Write FDescription
        Property UnitName : String Read FUnitName Write FUnitName
        Property Category : String Read FCategory Write FCategory
        Property Author : String Read FAuthor Write FAuthor
        Property LazPackage : String Read FLazPackage Write FLazPackage

Procedure RegisterCustomForm ( Descr : TCustomFormDescr )
Procedure RegisterCustomForm ( AFormClass : TFormClass ; const APackage : string )
Procedure RegisterCustomForm ( AFormClass : TFormClass ; Const AUnitName , APackage : String )

Procedure Register

implementation

const
    SAppFrameWork = 'Custom forms'
    SInstanceOf = 'Create a new instance of %s'

    { TCustomFormDescr }

constructor TCustomFormDescr . Create ( AFormClass : TFormClass ; const APackage : string ):

    var
        N , U : String

    N := AFormClass . ClassName
    U := N
    If ( Upcase ( U [ 1 ] ) = 'T' ) then:
        Delete ( U , 1 , 1 )
    Create ( AFormClass , N , Format ( SInstanceOf , [ N ] ) , U , APackage )

constructor TCustomFormDescr . Create ( AFormClass : TFormClass ; const ACaption , ADescription , AUnit , APackage : String ):
    FFormClass := AFormClass
    FCaption := ACaption
    FDescription := ADescription
    FUnitName := AUnit
    FCategory := SAppFrameWork
    FLazPackage := APackage

// Registration code.

type
    { TCustomFormFileDescriptor }
    TCustomFormFileDescriptor = Class ( TFileDescPascalUnitWithResource ):
        private
        FFormDescr : TCustomFormDescr
        public
        Constructor Create ( ADescr : TCustomFormDescr ); overload;
        Property FormDescr : TCustomFormDescr Read FFormDescr
        Function GetLocalizedName : String; override;
        Function GetLocalizedDescription : String; override;
        Function GetInterfaceUsesSection : String; override;

    { TCustomFormFileDescriptor }

constructor TCustomFormFileDescriptor . Create ( ADescr : TCustomFormDescr ):
    Inherited Create
    FFormDescr := ADescr
    ResourceClass := FFormDescr . FFormClass
    FormEditingHook . RegisterDesignerBaseClass ( FFormDescr . FFormClass )
    Name := FFormDescr . Caption
    RequiredPackages := ADescr . LazPackage
    //Writeln('TCustomFormFileDescriptor.Create RequiredPackages=',RequiredPackages);

function TCustomFormFileDescriptor . GetLocalizedName : String:
    Result := FFormDescr . Caption

function TCustomFormFileDescriptor . GetLocalizedDescription : String:
    Result := FFormDescr . Description
    If ( FFormDescr . Author <> '' ) then:
        Result := Result + LineEnding + 'By ' + FFormDescr . Author

function TCustomFormFileDescriptor . GetInterfaceUsesSection : String:
    Result := inherited GetInterfaceUsesSection
    Result := Result + ',Forms,' + FFormDescr . UnitName

var
    CustomFormList : TObjectList

Procedure RegisterCustomForm ( Descr : TCustomFormDescr ):

    CustomFormList . Add ( Descr )

Procedure RegisterCustomForm ( AFormClass : TFormClass ; const APackage : string ):

    RegisterCustomForm ( TCustomFormDescr . Create ( AFormClass , APackage ) )

Procedure RegisterCustomForm ( AFormClass : TFormClass ; Const AUnitName , APackage : String ):

    var
        D : TCustomFormDescr

    D := TCustomFormDescr . Create ( AFormClass , APackage )
    D . UnitName := AUnitName
    RegisterCustomForm ( D )

Procedure Register:

    var
        L : TStringList
        I : Integer
        D : TCustomFormDescr

    L := TStringListUTF8Fast . Create
    try:
        L . Sorted := True
        L . Duplicates := dupIgnore
        For I := 0 to CustomFormList . Count - 1 do:
            L . Add ( TCustomFormDescr ( CustomFormList [ i ] ) . Category )
        For I := 0 to L . Count - 1 do:
            RegisterNewItemCategory ( TNewIDEItemCategory . Create ( L [ i ] ) )
    finally:
        L . Free
    For I := 0 to CustomFormList . Count - 1 do:
        D := TCustomFormDescr ( CustomFormList [ i ] )
        RegisterProjectFileDescriptor ( TCustomFormFileDescriptor . Create ( D ) , D . Category )
        FormEditingHook . RegisterDesignerBaseClass ( D . FFormClass )

Procedure InitCustomForms:

    CustomFormList := TObjectList . Create

Procedure DoneCustomForms:

    FreeAndNil ( CustomFormList )

initialization
InitCustomForms
finalization
DoneCustomForms
end.
