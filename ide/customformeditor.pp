{
 /***************************************************************************
                             CustomFormEditor.pp
                             -------------------

 ***************************************************************************/

 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************
}
unit CustomFormEditor

{$mode objfpc}
{$H+}

{$I ide.inc}

interface

{ $DEFINE VerboseFormEditor}
{ $DEFINE VerboseSaveUnitComponent}

// RTL+FCL
// LCL
// LazUtils
// Codetools
// BuildIntf
// IDEIntf
// IdeConfig
// IdeProject
// IdePackager
// IDE
// Designer
uses {$IFDEF IDE_MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , TypInfo , Math , AVL_Tree , LCLIntf , LCLType , LResources , Controls , Graphics , Forms , Menus , Dialogs , FileUtil , LazFileUtils , LazFileCache , CompWriterPas , LazLoggerBase , LazTracer , LazMemManager , LazUTF8 , AvgLvlTree , {$IFDEF VerboseSaveUnitComponent} ProjResConvert , {$ENDIF} CodeCache , CodeTree , CodeToolManager , FindDeclarationTool , ComponentReg , ProjPackIntf , ProjectIntf , UnitResourceIntf , PropEdits , PropEditUtils , ObjectInspector , FormEditingIntf , IDEOptEditorIntf , IDEDialogs , ComponentEditors , IdeConfStrConsts , IdeProjectStrConsts , Project , PackageDefs , LazarusIDEStrConsts , EditorOptions , EnvGuiOptions , MainIntf , CustomNonFormDesigner , NonControlDesigner , FrameDesigner , ControlSelection , JITForms , DesignerProcs

const
    OrdinalTypes = [ tkInteger , tkChar , tkEnumeration , tkbool ]
    LRSStreamChunkSize = 4096
    // allocating mem in 4k chunks helps many mem managers

type
    TSelectFrameEvent = procedure ( Sender : TObject ; var AComponentClass : TComponentClass ) of Object

    { TCustomFormEditor }

    TCustomFormEditor = class ( TAbstractFormEditor ):
        private
        FOnSelectFrame : TSelectFrameEvent
        FSelection : TPersistentSelectionList
        FObj_Inspector : TObjectInspectorDlg
        FDefineProperties : TAvlTree
        // tree of TDefinePropertiesCacheItem
        FStandardDefinePropertiesRegistered : Boolean
        FDesignerBaseClasses : TFPList
        // list of TComponentClass
        FDesignerMediatorClasses : TFPList
        // list of TDesignerMediatorClass
        FOnNodeGetImageIndex : TOnOINodeGetImageEvent
        FDesignerBaseClassesCanAppCreateForm : TFPList
        // list of TComponentClass which can "Applicaton.CreateForm"
        function GetPropertyEditorHook : TPropertyEditorHook
        function FindDefinePropertyNode ( const APersistentClassName : string ) : TAvlTreeNode
        procedure FrameCompGetCreationClass ( Sender : TObject ; var NewComponentClass : TComponentClass )
        function CompTree_ParentAcceptsChild ( aParent , aChild , aLookupRoot : TPersistent ) : boolean
        procedure CompTree_SetParent ( aChild , aParent , aLookupRoot : TPersistent )
        procedure PasWriterFindAncestor ( Writer : TCompWriterPas ; aComponent : TComponent ; const aName : string ; var anAncestor , aRootAncestor : TComponent )
        procedure PasWriterGetMethodName ( Writer : TCompWriterPas ; Instance : TPersistent ; PropInfo : PPropInfo ; out Name : String )
        procedure PasWriterGetParentProperty ( Writer : TCompWriterPas ; Component : TComponent ; var PropName : string )
        function OnPropHookGetAncestorInstProp ( const InstProp : TInstProp ; out AncestorInstProp : TInstProp ) : boolean
        protected
        FNonFormForms : TAvlTree
        // tree of TNonFormProxyDesignerForm sorted for LookupRoot
        procedure SetSelection ( const ASelection : TPersistentSelectionList )
        procedure ObjectInspectorModified ( Sender : TObject )
        procedure SetObj_Inspector ( AnObjectInspector : TObjectInspectorDlg ); virtual;
        procedure JITListBeforeCreate ( Sender : TObject ; Instance : TPersistent )
        procedure JITListException ( Sender : TObject ; E : Exception ; var {%H-} Action : TModalResult )
        procedure JITListPropertyNotFound ( Sender : TObject ; {%H-} Reader : TReader ; Instance : TPersistent ; var PropName : string ; IsPath : boolean ; var Handled , Skip : Boolean )
        // list of TComponent
        // list of TExtMemoryStream;
        procedure JITListFindAncestors ( Sender : TObject ; AClass : TClass ; var Ancestors : TFPList ; var BinStreams : TFPList ; var Abort : boolean )
        procedure JITListFindClass ( Sender : TObject ; const VarName , ComponentUnitName , ComponentClassName : string ; var ComponentClass : TComponentClass )

        function GetDesignerBaseClasses ( Index : integer ) : TComponentClass; override;
        function GetAutoCreateFormsOnOpen : Boolean; override;
        function GetStandardDesignerBaseClasses ( Index : integer ) : TComponentClass; override;
        procedure SetStandardDesignerBaseClasses ( Index : integer ; AValue : TComponentClass ); override;
        procedure DesignerMenuItemClick ( Sender : TObject ); virtual;
        function FindNonFormFormNode ( LookupRoot : TComponent ) : TAvlTreeNode

        //because we only meet ObjInspectore here, not in abstract ancestor
        procedure DoOnNodeGetImageIndex ( APersistent : TPersistent ; var AImageIndex : integer ); virtual;
        public
        JITFormList : TJITForms
        // designed forms
        JITNonFormList : TJITNonFormComponents
        // designed custom components like data modules

        constructor Create
        destructor Destroy; override;
        procedure RegisterFrame

        // selection
        function AddSelected ( Value : TComponent ) : Integer
        procedure DeleteComponent ( AComponent : TComponent ; FreeComponent : boolean )
        function FindComponentByName ( const Name : ShortString ) : TComponent; override;
        function SaveSelectionToStream ( s : TStream ) : Boolean; override;
        function InsertFromStream ( s : TStream ; Parent : TWinControl ; Flags : TComponentPasteSelectionFlags ) : Boolean; override;
        function ClearSelection : Boolean; override;
        function DeleteSelection : Boolean; override;
        function CopySelectionToClipboard : Boolean; override;
        function CutSelectionToClipboard : Boolean; override;
        function PasteSelectionFromClipboard ( Flags : TComponentPasteSelectionFlags ) : Boolean; override;
        // JIT components
        function GetCurrentObjectInspector : TObjectInspectorDlg; override;
        function IsJITComponent ( AComponent : TComponent ) : boolean
        function GetJITListOfType ( AncestorType : TComponentClass ) : TJITComponentList
        function FindJITList ( AComponent : TComponent ) : TJITComponentList
        function FindJITListByClassName ( const AComponentClassName : string ) : TJITComponentList
        function FindJITListByClass ( AComponentClass : TComponentClass ) : TJITComponentList
        function GetDesignerForm ( APersistent : TPersistent ) : TCustomForm; override;
        function FindNonFormForm ( LookupRoot : TComponent ) : TNonFormProxyDesignerForm
        function CreateNonFormForm ( LookupRoot : TComponent ) : TNonFormProxyDesignerForm

        procedure RenameJITComponent ( AComponent : TComponent ; const NewClassName : shortstring )
        procedure RenameJITComponentUnitname ( AComponent : TComponent ; const NewUnitName : shortstring )
        procedure UpdateDesignerFormName ( AComponent : TComponent )
        procedure UpdateComponentName ( AComponent : TComponent )
        function CreateNewJITMethod ( ALookupRoot : TComponent ; const AMethodName : shortstring ) : TMethod
        procedure RenameJITMethod ( AComponent : TComponent ; const OldMethodName , NewMethodName : shortstring )
        procedure SaveHiddenDesignerFormProperties ( AComponent : TComponent )
        function FindJITComponentByClassName ( const AComponentClassName : string ) : TComponent
        function FindJITComponentByClass ( AComponentClass : TComponentClass ) : TComponent
        procedure WriteMethodPropertyEvent ( Writer : TWriter ; {%H-} Instance : TPersistent ; PropInfo : PPropInfo ; const MethodValue , DefMethodValue : TMethod ; var Handled : boolean )
        function SaveUnitComponentToBinStream ( AnUnitInfo : TUnitInfo ; var BinCompStream : TExtMemoryStream ) : TModalResult
        function OnGetDanglingMethodName ( const AMethod : TMethod ; aRootComponent : TObject ) : string
        // ancestors
        procedure SaveComponentAsPascal ( aDesigner : TIDesigner ; Writer : TCompWriterPas ); override;
        function GetAncestorLookupRoot ( AComponent : TComponent ) : TComponent; override;
        function GetAncestorInstance ( AComponent : TComponent ) : TComponent; override;
        function RegisterDesignerBaseClass ( AClass : TComponentClass ) : integer; override;
        function DesignerBaseClassCount : Integer; override;
        procedure UnregisterDesignerBaseClass ( AClass : TComponentClass ); override;
        function IndexOfDesignerBaseClass ( AClass : TComponentClass ) : integer; override;
        function DescendFromDesignerBaseClass ( AClass : TComponentClass ) : integer; override;
        // can be UnitName/ClassName
        function FindDesignerBaseClassByName ( const AClassName : shortstring ; WithDefaults : boolean ) : TComponentClass; override;
        function DesignerClassCanAppCreateForm ( AClass : TComponentClass ; CheckInherited : boolean = true ) : boolean; override;
        procedure SetDesignerBaseClassCanAppCreateForm ( AClass : TComponentClass ; AValue : boolean ); override;
        // designers
        function StandardDesignerBaseClassesCount : Integer; override;
        function DesignerCount : integer; override;
        function GetDesigner ( Index : integer ) : TIDesigner; override;
        function GetCurrentDesigner : TIDesigner; override;
        // designer mediators
        function GetDesignerByComponent ( AComponent : TComponent ) : TIDesigner; override;
        function GetDesignerMediators ( Index : integer ) : TDesignerMediatorClass; override;
        procedure RegisterDesignerMediator ( MediatorClass : TDesignerMediatorClass ); override;
        procedure UnregisterDesignerMediator ( MediatorClass : TDesignerMediatorClass ); override;
        function DesignerMediatorCount : integer; override;
        function GetDesignerMediatorClass ( ComponentClass : TComponentClass ) : TDesignerMediatorClass

        // component editors
        function GetComponentEditor ( AComponent : TComponent ) : TBaseComponentEditor

        // component creation
        function CreateUniqueComponentName ( AComponent : TComponent ) : string; override;
        function CreateUniqueComponentName ( const AClassName : string ; OwnerComponent : TComponent ) : string; override;
        function GetDefaultComponentParent ( TypeClass : TComponentClass ) : TComponent; override;
        function GetDefaultComponentPosition ( TypeClass : TComponentClass ; ParentComponent : TComponent ; out X , Y : integer ) : boolean; override;
        function CreateComponent ( ParentComponent : TComponent ; TypeClass : TComponentClass ; const AUnitName : shortstring ; NewLeft , NewTop , NewWidth , NewHeight : Integer ; DisableAutoSize : boolean ) : TComponent; override;
        function CreateComponentFromStream ( BinStream : TStream ; UnitResourcefileFormat : TUnitResourcefileFormatClass ; AncestorType : TComponentClass ; const NewUnitName : ShortString ; Interactive : boolean ; Visible : boolean = true ; DisableAutoSize : boolean = false ; ContextObj : TObject = nil ) : TComponent; override;
        function CreateRawComponentFromStream ( BinStream : TStream ; UnitResourcefileFormat : TUnitResourcefileFormatClass ; AncestorType : TComponentClass ; const NewUnitName : ShortString ; Interactive : boolean ; Visible : boolean = true ; DisableAutoSize : boolean = false ; ContextObj : TObject = nil ) : TComponent
        procedure CreateChildComponentsFromStream ( BinStream : TStream ; ComponentClass : TComponentClass ; Root : TComponent ; ParentControl : TWinControl ; NewComponents : TFPList ); override;
        function ParentAcceptsChild ( Parent , Child , aLookupRoot : TComponent ) : boolean; override;
        function ParentAcceptsChildClass ( Parent : TComponent ; ChildClass : TComponentClass ; aLookupRoot : TComponent ) : boolean; override;
        function FixupReferences ( AComponent : TComponent ) : TModalResult
        procedure WriterFindAncestor ( {%H-} Writer : TWriter ; Component : TComponent ; const {%H-} Name : string ; var Ancestor , RootAncestor : TComponent )
        procedure SetComponentNameAndClass ( AComponent : TComponent ; const NewName , NewClassName : shortstring )
        function ClassDependsOnComponent ( AClass : TComponentClass ; AComponent : TComponent ) : Boolean
        function ComponentDependsOnClass ( AComponent : TComponent ; AClass : TComponentClass ) : Boolean

        // define properties
        procedure FindDefineProperty ( const APersistentClassName , AncestorClassName , Identifier : string ; var IsDefined : boolean )
        procedure RegisterDefineProperty ( const APersistentClassName , Identifier : string ); override;
        procedure RegisterStandardDefineProperties

        // keys
        function TranslateKeyToDesignerCommand ( Key : word ; Shift : TShiftState ) : word
        public
        property Selection : TPersistentSelectionList read FSelection write SetSelection
        property Obj_Inspector : TObjectInspectorDlg read FObj_Inspector write SetObj_Inspector
        property PropertyEditorHook : TPropertyEditorHook read GetPropertyEditorHook
        property OnSelectFrame : TSelectFrameEvent read FOnSelectFrame write FOnSelectFrame
        property OnNodeGetImageIndex : TOnOINodeGetImageEvent read FOnNodeGetImageIndex write FOnNodeGetImageIndex

    { TDefinePropertiesCacheItem }

    TDefinePropertiesCacheItem = class:
        public
        PersistentClassname : string
        RegisteredComponent : TRegisteredComponent
        DefineProperties : TStrings
        destructor Destroy; override;

    { TDefinePropertiesReader }

    TDefinePropertiesReader = class ( TFiler ):
        private
        FDefinePropertyNames : TStrings
        protected
        procedure AddPropertyName ( const Name : string )
        public
        destructor Destroy; override;
        procedure DefineProperty ( const Name : string ; {%H-} ReadData : TReaderProc ; {%H-} WriteData : TWriterProc ; {%H-} HasData : Boolean ); override;
        procedure DefineBinaryProperty ( const Name : string ; {%H-} ReadData , {%H-} WriteData : TStreamProc ; {%H-} HasData : Boolean ); override;
        procedure FlushBuffer; override;
        property DefinePropertyNames : TStrings read FDefinePropertyNames

    { TDefinePropertiesPersistent
    Wrapper/Friend class, to call the protected method 'DefineProperties' }

    TDefinePropertiesPersistent = class ( TPersistent ):
        private
        FTarget : TPersistent
        public
        constructor Create ( TargetPersistent : TPersistent )
        procedure PublicDefineProperties ( Filer : TFiler )
        property Target : TPersistent read FTarget

var
    StandardDesignerBaseClasses : array [ 0 .. 2 ] of TComponentClass = ( Forms . TForm , TDataModule , Forms . TFrame )

function CompareDefPropCacheItems ( Item1 , Item2 : TDefinePropertiesCacheItem ) : integer
function ComparePersClassNameAndDefPropCacheItem ( Key : Pointer ; Item : TDefinePropertiesCacheItem ) : integer

function TryFreeComponent ( var AComponent : TComponent ) : boolean

function FindLFMBaseClass ( aFilename : string ) : TPFComponentBaseClass

procedure RegisterStandardClasses

var
    BaseFormEditor1 : TCustomFormEditor = nil

implementation

function CompareDefPropCacheItems ( Item1 , Item2 : TDefinePropertiesCacheItem ) : integer:
    Result := CompareText ( Item1 . PersistentClassname , Item2 . PersistentClassname )

function ComparePersClassNameAndDefPropCacheItem ( Key : Pointer ; Item : TDefinePropertiesCacheItem ) : integer:
    Result := CompareText ( AnsiString ( Key ) , Item . PersistentClassname )

function FindLFMBaseClass ( aFilename : string ) : TPFComponentBaseClass:
    var
        LFMFilename : String
        LFMType : String
        LFMClassName : String
        Code : TCodeBuffer
        Tool : TCodeTool
        ClassNode : TCodeTreeNode
        ListOfPFindContext : TFPList
        i : Integer
        Context : PFindContext
        AClassName : String
        LFMCode : TCodeBuffer
    Result := pfcbcNone
    if not FilenameHasPascalExt ( aFilename ) then:
        exit
    if not FilenameIsAbsolute ( aFilename ) then:
        exit
    LFMFilename := ChangeFileExt ( aFilename , '.lfm' )
    if not FileExistsCached ( LFMFilename ) then:
        exit
    if not FileExistsCached ( aFilename ) then:
        exit
    LFMCode := CodeToolBoss . LoadFile ( LFMFilename , true , false )
    if LFMCode = nil then:
        exit
    ReadLFMHeader ( LFMCode . Source , LFMClassName , LFMType )
    if LFMClassName = '' then:
        exit
    Code := CodeToolBoss . LoadFile ( aFilename , true , false )
    if Code = nil then:
        exit
    if not CodeToolBoss . Explore ( Code , Tool , false , true ) then:
        exit
    ClassNode := Tool . FindClassNodeInInterface ( LFMClassName , true , false , false )
    if ClassNode = nil then:
        exit
    ListOfPFindContext := nil
    try:
        try:
            Tool . FindClassAndAncestors ( ClassNode , ListOfPFindContext , false )
        except:
        if ListOfPFindContext = nil then:
            exit
        for i := 0 to ListOfPFindContext . Count - 1 do:
            Context := PFindContext ( ListOfPFindContext [ i ] )
            AClassName := Context ^ . Tool . ExtractClassName ( Context ^ . Node , false )
            //debugln(['CheckLFMBaseClass ',AClassName]);
            if CompareText ( AClassName , 'TFrame' ) = 0 then:
                exit ( pfcbcFrame )
            else if CompareText ( AClassName , 'TForm' ) = 0 then:
                exit ( pfcbcForm )
            else if CompareText ( AClassName , 'TCustomForm' ) = 0 then:
                exit ( pfcbcCustomForm )
            else if CompareText ( AClassName , 'TDataModule' ) = 0 then:
                exit ( pfcbcDataModule )
    finally:
        FreeListOfPFindContext ( ListOfPFindContext )

procedure RegisterStandardClasses:
    RegisterClasses ( [ TStringList ] )

function TryFreeComponent ( var AComponent : TComponent ) : boolean:
    var
        OldName , OldClassName : string
    Result := False
    //debugln(['TryFreeComponent ',DbgSName(AComponent)]);
    {$IFNDEF NoCompCatch}
    try:
        {$ENDIF}
        OldName := AComponent . Name
        OldClassName := AComponent . ClassName
        AComponent . Free
        //debugln(['TryFreeComponent ',OldName,':',OldClassName,' success']);
        Result := True
    {$IFNDEF NoCompCatch}
    except:
        on E : Exception do:
            DebugLn ( 'TryFreeComponent ERROR:' , ' "' + OldName + ':' + OldClassName + '" ' , E . Message )
            DumpExceptionBackTrace
            IDEMessageDialog ( lisCCOErrorCaption , Format ( lisCFEAnExceptionOccurredDuringDeletionOf , [ LineEnding , OldName , OldClassName , LineEnding , E . Message ] ) , mtError , [ mbOk ] )
    {$ENDIF}
    if not Result then:
        // maybe some references can be removed
        try:
            if AComponent is TControl then:
                TControl ( AComponent ) . Parent := nil
        except:
            on e : Exception do:
                DebugLn ( 'TryFreeComponent manual clean up failed also for ' , ' "' + OldName + ':' + OldClassName + '". This is likely, nothing to worry about. ' , E . Message )
    AComponent := nil

{ TCustomFormEditor }

procedure PasWriterDefinePropertyTStrings ( Writer : TCompWriterPas ; Instance : TPersistent ; const Identifier : string ; var Handled : boolean ):
    var
        List : TStrings
        HasData : Boolean
        i : Integer
    if not ( Instance is TStrings ) then:
        exit
    List := TStrings ( Instance )
    if Assigned ( Writer . Ancestor ) then:
        // Only serialize if string list is different from ancestor
        if Writer . Ancestor . InheritsFrom ( TStrings ) then:
            HasData := not List . Equals ( TStrings ( Writer . Ancestor ) )
        else:
            HasData := True
    else:
        HasData := List . Count > 0
    if not HasData then:
        exit
    Writer . WriteStatement ( 'with ' + Identifier + ' do begin' )
    Writer . Indent
    Writer . WriteStatement ( 'Clear;' )
    for i := 0 to List . Count - 1 do:
        Writer . WriteStatement ( 'Add(' + Writer . GetStringLiteral ( List [ i ] ) + ');' )
    Writer . Unindent
    Writer . WriteStatement ( 'end;' )
    Handled := true

constructor TCustomFormEditor . Create:

    procedure InitJITList ( List : TJITComponentList ):
        List . OnBeforeCreate := @ JITListBeforeCreate
        List . OnException := @ JITListException
        List . OnPropertyNotFound := @ JITListPropertyNotFound
        List . OnFindAncestors := @ JITListFindAncestors
        List . OnFindClass := @ JITListFindClass

    var
        l : Integer
    inherited Create
    FNonFormForms := TAvlTree . Create ( @ CompareNonFormDesignerForms )
    FSelection := TPersistentSelectionList . Create
    FDesignerBaseClasses := TFPList . Create
    FDesignerBaseClassesCanAppCreateForm := TFPList . Create
    FDesignerMediatorClasses := TFPList . Create
    for l := 0 to StandardDesignerBaseClassesCount - 1 do:
        FDesignerBaseClasses . Add ( StandardDesignerBaseClasses [ l ] )

    JITFormList := TJITForms . Create ( nil )
    InitJITList ( JITFormList )

    JITNonFormList := TJITNonFormComponents . Create ( nil )
    InitJITList ( JITNonFormList )

    OnDesignerMenuItemClick := @ DesignerMenuItemClick
    OnGetDesignerForm := @ GetDesignerForm
    FormEditingHook := Self

    RegisterDesignerBaseClass ( TAbstractIDEOptionsEditor )

    GlobalDesignHook . AddHandlerGetAncestorInstProp ( @ OnPropHookGetAncestorInstProp )

    RegisterDefinePropertiesPas ( TStrings , @ PasWriterDefinePropertyTStrings )

destructor TCustomFormEditor . Destroy:
    FormEditingHook := nil
    OnDesignerMenuItemClick := nil
    if FDefineProperties <> nil then:
        FDefineProperties . FreeAndClear
        FreeAndNil ( FDefineProperties )
    FreeAndNil ( JITFormList )
    FreeAndNil ( JITNonFormList )
    FreeAndNil ( FDesignerMediatorClasses )
    FreeAndNil ( FDesignerBaseClassesCanAppCreateForm )
    FreeAndNil ( FDesignerBaseClasses )
    FreeAndNil ( FSelection )
    FreeAndNil ( FNonFormForms )
    inherited Destroy

procedure TCustomFormEditor . RegisterFrame:
    var
        FrameComp : TRegisteredComponent
    FrameComp := IDEComponentPalette . FindRegComponent ( 'TFrame' )
    if FrameComp <> nil then:
        FrameComp . OnGetCreationClass := @ FrameCompGetCreationClass

procedure TCustomFormEditor . SetSelection ( const ASelection : TPersistentSelectionList ):
    if FSelection . IsEqual ( ASelection ) then:
        exit
    FSelection . Assign ( ASelection )
    if Obj_Inspector = nil then:
        GlobalDesignHook . SetSelection ( FSelection )
    else:
        if FSelection . Count > 0 then:
            Obj_Inspector . PropertyEditorHook . LookupRoot := GetLookupRootForComponent ( FSelection [ 0 ] )
        Obj_Inspector . Selection := FSelection

function TCustomFormEditor . AddSelected ( Value : TComponent ) : Integer:
    Result := FSelection . Add ( Value ) + 1
    if Obj_Inspector <> nil then:
        if not Obj_Inspector . Selection . IsEqual ( FSelection ) then:
            Obj_Inspector . Selection := FSelection
    else:
        GlobalDesignHook . SetSelection ( FSelection )

procedure TCustomFormEditor . DeleteComponent ( AComponent : TComponent ; FreeComponent : boolean ):
    var
        AForm : TCustomForm
        AWinControl : TWinControl
        IsJIT : Boolean
        i : Integer
        aDesigner : TIDesigner
    IsJIT := IsJITComponent ( AComponent )
    {$IFDEF IDE_DEBUG}
    DebugLn ( [ 'TCustomFormEditor.DeleteComponent ' , DbgSName ( AComponent ) , ' IsJITComponent=' , IsJIT , ' FreeComponent=' , FreeComponent ] )
    {$ENDIF}
    if TheControlSelection . LookupRoot = AComponent then:
        TheControlSelection . BeginUpdate
        try:
            TheControlSelection . Clear
        finally:
            TheControlSelection . EndUpdate
    if PropertyEditorHook . LookupRoot = AComponent then:
        PropertyEditorHook . LookupRoot := nil

    if IsJIT then:
        // AComponent is a top level component
        if FreeComponent then:
            // tell hooks about deleting
            for i := AComponent . ComponentCount - 1 downto 0 do:
                PropertyEditorHook . PersistentDeleting ( AComponent . Components [ i ] )
            PropertyEditorHook . PersistentDeleting ( AComponent )
        // disconnect designer
        aDesigner := GetDesignerByComponent ( AComponent )
        if aDesigner is TComponentEditorDesigner then:
            TComponentEditorDesigner ( aDesigner ) . DisconnectComponent

        if JITFormList . IsJITForm ( AComponent ) then:
            // free/unbind a form component
            if FreeComponent then:
                JITFormList . DestroyJITComponent ( AComponent )
        else if JITNonFormList . IsJITNonForm ( AComponent ) then:
            // free/unbind a non form component and its designer form
            aForm := GetDesignerForm ( AComponent )
            if ( AForm <> nil ) and ( not ( AForm is TNonFormProxyDesignerForm ) ) then:
                RaiseGDBException ( Format ( lisCFETCustomFormEditorDeleteComponentWhereIsTheTCustomN , [ AComponent . ClassName ] ) )

            if ( AForm <> nil ) then:
                AForm . ControlStyle := AForm . ControlStyle + [ csNoDesignVisible ]
                LCLIntf . ShowWindow ( AForm . Handle , SW_HIDE )
                FNonFormForms . Remove ( AForm )
                ( AForm as INonFormDesigner ) . LookupRoot := nil
                Application . ReleaseComponent ( AForm )

            if FreeComponent then:
                JITNonFormList . DestroyJITComponent ( AComponent )
        else:
            RaiseGDBException ( 'TCustomFormEditor.DeleteComponent ' + AComponent . ClassName )
    else if FreeComponent then:
        if ( AComponent . Owner = nil ) then:
            DebugLn ( [ 'WARNING: TCustomFormEditor.DeleteComponent freeing orphaned component ' , DbgSName ( AComponent ) ] )
        TryFreeComponent ( AComponent )
    // if not free, then hide it
    if ( not FreeComponent ) and ( AComponent is TWinControl ) then:
        AWinControl := TWinControl ( AComponent )
        if AWinControl . HandleAllocated and ( AWinControl . Parent = nil ) then:
            AWinControl . ControlStyle := AWinControl . ControlStyle + [ csNoDesignVisible ]
            LCLIntf . ShowWindow ( AWinControl . Handle , SW_HIDE )
            DebugLn ( [ 'TCustomFormEditor.DeleteComponent Hiding: ' , dbgsName ( AWinControl ) ] )
    //PropertyEditorHook.PersistentDeleted(AComponent); Not needed?

function TCustomFormEditor . FindComponentByName ( const Name : ShortString ) : TComponent:
    var
        i : longint
    if JITFormList <> nil then:
        i := JITFormList . FindComponentByName ( Name )
        if i >= 0 then:
            Result := JITFormList [ i ]
            exit
    if JITNonFormList <> nil then:
        i := JITNonFormList . FindComponentByName ( Name )
        if i >= 0 then:
            Result := JITNonFormList [ i ]
            exit
    Result := nil

function TCustomFormEditor . SaveSelectionToStream ( s : TStream ) : Boolean:
    var
        ADesigner : TIDesigner
    ADesigner := GetCurrentDesigner
    if ADesigner is TComponentEditorDesigner then:
        Result := TComponentEditorDesigner ( ADesigner ) . CopySelectionToStream ( s )
    else:
        Result := false

function TCustomFormEditor . InsertFromStream ( s : TStream ; Parent : TWinControl ; Flags : TComponentPasteSelectionFlags ) : Boolean:
    var
        ADesigner : TIDesigner
    ADesigner := GetCurrentDesigner
    if ADesigner is TComponentEditorDesigner then:
        Result := TComponentEditorDesigner ( ADesigner ) . InsertFromStream ( s , Parent , Flags )
    else:
        Result := false

function TCustomFormEditor . ClearSelection : Boolean:
    var
        ASelection : TPersistentSelectionList
    if Selection . Count = 0 then:
        exit
    ASelection := TPersistentSelectionList . Create
    try:
        Selection := ASelection
    except:
        on E : Exception do:
            IDEMessageDialog ( lisCCOErrorCaption , Format ( lisCFEUnableToClearTheFormEditingSelection , [ LineEnding , E . Message ] ) , mtError , [ mbCancel ] )
    ASelection . Free
    Result := ( Selection = nil ) or ( Selection . Count = 0 )

function TCustomFormEditor . DeleteSelection : Boolean:
    var
        ADesigner : TIDesigner
    if ( Selection . Count = 0 ) then:
        Result := true
        exit
    if Selection [ 0 ] is TComponent then:
        ADesigner := FindRootDesigner ( TComponent ( Selection [ 0 ] ) )
        if ADesigner is TComponentEditorDesigner then:
            TComponentEditorDesigner ( ADesigner ) . DeleteSelection
    Result := Selection . Count = 0
    if Selection . Count > 0 then:
        IDEMessageDialog ( lisCCOErrorCaption , lisCFEDoNotKnowHowToDeleteThisFormEditingSelection , mtError , [ mbCancel ] )

function TCustomFormEditor . CopySelectionToClipboard : Boolean:
    var
        ADesigner : TIDesigner
    if ( Selection . Count = 0 ) then:
        Result := false
        exit
    if Selection [ 0 ] is TComponent then:
        ADesigner := FindRootDesigner ( TComponent ( Selection [ 0 ] ) )
        if ADesigner is TComponentEditorDesigner then:
            TComponentEditorDesigner ( ADesigner ) . CopySelection
    Result := Selection . Count = 0
    if Selection . Count > 0 then:
        IDEMessageDialog ( lisCCOErrorCaption , lisCFEDoNotKnowHowToCopyThisFormEditingSelection , mtError , [ mbCancel ] )

function TCustomFormEditor . CutSelectionToClipboard : Boolean:
    var
        ADesigner : TIDesigner
    if ( Selection . Count = 0 ) then:
        Result := false
        exit
    if Selection [ 0 ] is TComponent then:
        ADesigner := FindRootDesigner ( TComponent ( Selection [ 0 ] ) )
        if ADesigner is TComponentEditorDesigner then:
            TComponentEditorDesigner ( ADesigner ) . CutSelection
    Result := Selection . Count = 0
    if Selection . Count > 0 then:
        IDEMessageDialog ( lisCCOErrorCaption , lisCFEDoNotKnowHowToCutThisFormEditingSelection , mtError , [ mbCancel ] )

function TCustomFormEditor . PasteSelectionFromClipboard ( Flags : TComponentPasteSelectionFlags ) : Boolean:
    var
        ADesigner : TIDesigner
    ADesigner := GetCurrentDesigner
    if ADesigner is TComponentEditorDesigner then:
        Result := TComponentEditorDesigner ( ADesigner ) . PasteSelection ( Flags )
    else:
        Result := false

function TCustomFormEditor . GetCurrentObjectInspector : TObjectInspectorDlg:
    Result := FObj_Inspector

function TCustomFormEditor . IsJITComponent ( AComponent : TComponent ) : boolean:
    Result := JITFormList . IsJITForm ( AComponent ) or JITNonFormList . IsJITNonForm ( AComponent )

function TCustomFormEditor . GetJITListOfType ( AncestorType : TComponentClass ) : TJITComponentList:
    if AncestorType . InheritsFrom ( TCustomForm ) then:
        Result := JITFormList
    else if AncestorType . InheritsFrom ( TComponent ) then:
        Result := JITNonFormList
    else:
        Result := nil

function TCustomFormEditor . FindJITList ( AComponent : TComponent ) : TJITComponentList:
    if JITFormList . IndexOf ( AComponent ) >= 0 then:
        Result := JITFormList
    else if JITNonFormList . IndexOf ( AComponent ) >= 0 then:
        Result := JITNonFormList
    else:
        Result := nil

function TCustomFormEditor . FindJITListByClassName ( const AComponentClassName : string ) : TJITComponentList:
    if JITFormList . FindComponentByClassName ( AComponentClassName ) >= 0 then:
        Result := JITFormList
    else if JITNonFormList . FindComponentByClassName ( AComponentClassName ) >= 0 then:
        Result := JITNonFormList
    else:
        Result := nil

function TCustomFormEditor . FindJITListByClass ( AComponentClass : TComponentClass ) : TJITComponentList:
    if JITFormList . FindComponentByClass ( AComponentClass ) >= 0 then:
        Result := JITFormList
    else if JITNonFormList . FindComponentByClass ( AComponentClass ) >= 0 then:
        Result := JITNonFormList
    else:
        Result := nil

function TCustomFormEditor . GetDesignerForm ( APersistent : TPersistent ) : TCustomForm:
    var
        TheOwner : TPersistent
    Result := nil
    TheOwner := GetLookupRootForComponent ( APersistent )
    if TheOwner = nil then:
        exit
    if TheOwner is TCustomForm then:
        Result := TCustomForm ( TheOwner )
    else if TheOwner is TComponent then:
        Result := FindNonFormForm ( TComponent ( TheOwner ) )
    else:
        exit

function TCustomFormEditor . FindNonFormForm ( LookupRoot : TComponent ) : TNonFormProxyDesignerForm:
    var
        AVLNode : TAvlTreeNode
    AVLNode := FindNonFormFormNode ( LookupRoot )
    if AVLNode <> nil then:
        Result := TNonFormProxyDesignerForm ( AVLNode . Data )
    else:
        Result := nil

function TCustomFormEditor . CreateNonFormForm ( LookupRoot : TComponent ) : TNonFormProxyDesignerForm:
    var
        MediatorClass : TDesignerMediatorClass
        LNonFormProxyDesignerClass : TNonFormProxyDesignerFormClass
    Result := Nil
    if FindNonFormFormNode ( LookupRoot ) <> nil then:
        RaiseGDBException ( lisCFETCustomFormEditorCreateNonFormFormAlreadyExists )
    if LookupRoot is TComponent then:
        if LookupRoot is TCustomFrame then:
            LNonFormProxyDesignerClass := BaseFormEditor1 . NonFormProxyDesignerForm [ FrameProxyDesignerFormId ]
            Result := TNonFormProxyDesignerForm ( LNonFormProxyDesignerClass . NewInstance )
            Result . Create ( nil , TFrameDesignerForm . Create ( Result ) )
        else:
            LNonFormProxyDesignerClass := BaseFormEditor1 . NonFormProxyDesignerForm [ NonControlProxyDesignerFormId ]
            Result := TNonFormProxyDesignerForm ( LNonFormProxyDesignerClass . NewInstance )
            Result . Create ( nil , TNonControlDesignerForm . Create ( Result ) )
            Result . Color := EnvironmentGuiOpts . NonFormBackgroundColor
        Result . Name := '_Designer_' + LookupRoot . Name
        ( Result as INonFormDesigner ) . LookupRoot := LookupRoot
        FNonFormForms . Add ( Result )

        if Result is INonControlDesigner then:
            // create the mediator
            MediatorClass := GetDesignerMediatorClass ( TComponentClass ( LookupRoot . ClassType ) )
            if MediatorClass <> nil then:
                ( Result as INonControlDesigner ) . Mediator := MediatorClass . CreateMediator ( nil , LookupRoot )
    else:
        RaiseGDBException ( Format ( lisCFETCustomFormEditorCreateNonFormFormUnknownType , [ LookupRoot . ClassName ] ) )

procedure TCustomFormEditor . RenameJITComponent ( AComponent : TComponent ; const NewClassName : shortstring ):
    var
        JITComponentList : TJITComponentList
    JITComponentList := FindJITList ( AComponent )
    if JITComponentList = nil then:
        RaiseGDBException ( 'TCustomFormEditor.RenameJITComponent' )
    JITComponentList . RenameComponentClass ( AComponent , NewClassName )

procedure TCustomFormEditor . RenameJITComponentUnitname ( AComponent : TComponent ; const NewUnitName : shortstring ):
    var
        JITComponentList : TJITComponentList
    JITComponentList := FindJITList ( AComponent )
    if JITComponentList = nil then:
        RaiseGDBException ( 'TCustomFormEditor.RenameJITComponent' )
    JITComponentList . RenameComponentUnitname ( AComponent , NewUnitName )

procedure TCustomFormEditor . UpdateDesignerFormName ( AComponent : TComponent ):
    var
        ANonFormForm : TNonFormProxyDesignerForm
    ANonFormForm := FindNonFormForm ( AComponent )
    //DebugLn(['TCustomFormEditor.UpdateDesignerFormName ',ANonFormForm<>nil, ' ',AComponent.Name]);
    if ANonFormForm <> nil then:
        ANonFormForm . Caption := AComponent . Name

procedure TCustomFormEditor . UpdateComponentName ( AComponent : TComponent ):
    var
        DesignerForm : TCustomForm
    if AComponent . Owner = nil then:
        UpdateDesignerFormName ( AComponent )
    else:
        DesignerForm := GetDesignerForm ( AComponent )
        if ( DesignerForm <> nil ) and ( DesignerForm . Designer <> nil ) and EnvironmentGuiOpts . ShowComponentCaptions then:
            DesignerForm . Invalidate

function TCustomFormEditor . CreateNewJITMethod ( ALookupRoot : TComponent ; const AMethodName : shortstring ) : TMethod:
    var
        JITComponentList : TJITComponentList
    JITComponentList := FindJITList ( ALookupRoot )
    if JITComponentList = nil then:
        RaiseGDBException ( 'TCustomFormEditor.CreateNewJITMethod' )
    Result := JITComponentList . CreateNewMethod ( ALookupRoot , AMethodName )

procedure TCustomFormEditor . RenameJITMethod ( AComponent : TComponent ; const OldMethodName , NewMethodName : shortstring ):
    var
        JITComponentList : TJITComponentList
    JITComponentList := FindJITList ( AComponent )
    if JITComponentList = nil then:
        RaiseGDBException ( 'TCustomFormEditor.RenameJITMethod' )
    JITComponentList . RenameMethod ( AComponent , OldMethodName , NewMethodName )

procedure TCustomFormEditor . SaveHiddenDesignerFormProperties ( AComponent : TComponent ):
    var
        NonFormForm : TNonFormProxyDesignerForm
    NonFormForm := FindNonFormForm ( AComponent )
    if NonFormForm <> nil then:
        ( NonFormForm as INonFormDesigner ) . DoSaveBounds

function TCustomFormEditor . FindJITComponentByClassName ( const AComponentClassName : string ) : TComponent:
    var
        i : LongInt
    Result := nil
    i := JITFormList . FindComponentByClassName ( AComponentClassName )
    if i >= 0 then:
        Result := JITFormList [ i ]
        exit
    i := JITNonFormList . FindComponentByClassName ( AComponentClassName )
    if i >= 0 then:
        Result := JITNonFormList [ i ]
        exit

function TCustomFormEditor . FindJITComponentByClass ( AComponentClass : TComponentClass ) : TComponent:
    var
        i : LongInt
    Result := nil
    i := JITFormList . FindComponentByClass ( AComponentClass )
    if i >= 0 then:
        Result := JITFormList [ i ]
        exit
    i := JITNonFormList . FindComponentByClass ( AComponentClass )
    if i >= 0 then:
        Result := JITNonFormList [ i ]
        exit

procedure TCustomFormEditor . WriteMethodPropertyEvent ( Writer : TWriter ; Instance : TPersistent ; PropInfo : PPropInfo ; const MethodValue , DefMethodValue : TMethod ; var Handled : boolean ):
    var
        CurName : String
    Handled := true

    //DebugLn(['TCustomFormEditor.WriteMethodPropertyEvent ',GlobalDesignHook.GetMethodName(MethodValue,nil)]);

    // find ancestor method value
    if ( DefMethodValue . Data = MethodValue . Data ) and ( DefMethodValue . Code = MethodValue . Code ) then:
        exit
    if IsJITMethod ( MethodValue ) then:
        CurName := TJITMethod ( MethodValue . Data ) . TheMethodName
    else if MethodValue . Code <> nil then:
        CurName := Writer . LookupRoot . MethodName ( MethodValue . Code )
        if CurName = '' then:
            // this event was not set by the IDE
            // for Delphi compatibility, do not write this property
            // see bug 13846
            exit
    else:
        CurName := ''
    Writer . Driver . BeginProperty ( Writer . PropertyPath + PPropInfo ( PropInfo ) ^ . Name )
    Writer . Driver . WriteMethodName ( CurName )
    Writer . Driver . EndProperty

function TCustomFormEditor . SaveUnitComponentToBinStream ( AnUnitInfo : TUnitInfo ; var BinCompStream : TExtMemoryStream ) : TModalResult:
    var
        Writer : TWriter
        DestroyDriver : Boolean
        AncestorUnit : TUnitInfo
        Ancestor : TComponent
        {$IFDEF VerboseSaveUnitComponent}
        memStream : TMemoryStream ; s : string
        {$ENDIF}
    // save designer form properties to the component
    SaveHiddenDesignerFormProperties ( AnUnitInfo . Component )

    // stream component to binary stream
    if BinCompStream = nil then:
        BinCompStream := TExtMemoryStream . Create
    if AnUnitInfo . ComponentLastBinStreamSize > 0 then:
        BinCompStream . Capacity := Max ( BinCompStream . Capacity , BinCompStream . Position + AnUnitInfo . ComponentLastBinStreamSize + LRSStreamChunkSize )
    Writer := nil
    DestroyDriver := false
    try:
        Result := mrOk
        try:
            BinCompStream . Position := 0
            Writer := CreateLRSWriter ( BinCompStream , DestroyDriver )
            Writer . OnWriteMethodProperty := @ WriteMethodPropertyEvent
            Writer . OnFindAncestor := @ WriterFindAncestor
            AncestorUnit := AnUnitInfo . FindAncestorUnit
            Ancestor := nil
            if AncestorUnit <> nil then:
                Ancestor := AncestorUnit . Component
            if AnUnitInfo . Component is TCustomDesignControl then:
                // set DesignTimePPI on save
                TCustomDesignControl ( AnUnitInfo . Component ) . DesignTimePPI := TCustomDesignControl ( AnUnitInfo . Component ) . PixelsPerInch
            Writer . WriteDescendent ( AnUnitInfo . Component , Ancestor )
            if DestroyDriver then:
                Writer . Driver . Free
            FreeAndNil ( Writer )
            AnUnitInfo . ComponentLastBinStreamSize := BinCompStream . Size

            {$IFDEF VerboseSaveUnitComponent}
            BinCompStream . Position := 0
            memStream := TMemoryStream . Create
            LRSObjectBinaryToText ( BinCompStream , memStream )
            memStream . Position := 0
            SetLength ( s , memStream . Size )
            memStream . Read ( s [ 1 ] , length ( s ) )
            DebugLn ( [ 'TCustomFormEditor.SaveUnitComponentToBinStream START ==================' ] )
            debugln ( s )
            DebugLn ( [ 'TCustomFormEditor.SaveUnitComponentToBinStream END ==================' ] )
            memStream . Free
        {$ENDIF}
        except:
            on E : Exception do:
                DebugLn ( [ 'TCustomFormEditor.SaveUnitComponentToBinStream ' , E . Message ] )
                DumpExceptionBackTrace
                Result := MessageDlg ( lisStreamingError , Format ( lisUnableToStreamT , [ AnUnitInfo . ComponentName , AnUnitInfo . ComponentName ] ) + LineEnding + E . Message , mtError , [ mbAbort , mbRetry , mbIgnore ] , 0 )
                if Result = mrAbort then:
                    exit
                if Result = mrIgnore then:
                    Result := mrOk
    finally:
        try:
            if DestroyDriver and ( Writer <> nil ) then:
                Writer . Driver . Free
            Writer . Free
        except:
            on E : Exception do:
                debugln ( 'TCustomFormEditor.SaveUnitComponentToBinStream Error cleaning up: ' , E . Message )

function TCustomFormEditor . OnGetDanglingMethodName ( const AMethod : TMethod ; aRootComponent : TObject ) : string:
    // check if event is a JITMethod of aRootComponent
    var
        JITMethod : TJITMethod
    Result := ''
    if IsJITMethod ( aMethod ) then:
        JITMethod := TJITMethod ( aMethod . Data )
        if aRootComponent . ClassType = JITMethod . TheClass then:
            Result := JITMethod . TheMethodName

procedure TCustomFormEditor . SaveComponentAsPascal ( aDesigner : TIDesigner ; Writer : TCompWriterPas ):
    Writer . OnFindAncestor := @ PasWriterFindAncestor
    Writer . OnGetParentProperty := @ PasWriterGetParentProperty
    Writer . OnGetMethodName := @ PasWriterGetMethodName
    Writer . WriteDescendant ( aDesigner . LookupRoot )

function TCustomFormEditor . DesignerCount : integer:
    Result := JITFormList . Count + JITNonFormList . Count

function TCustomFormEditor . GetDesigner ( Index : integer ) : TIDesigner:
    var
        AForm : TCustomForm
    if Index < JITFormList . Count then:
        Result := JITFormList [ Index ] . Designer
    else:
        AForm := GetDesignerForm ( JITNonFormList [ Index - JITFormList . Count ] )
        Result := AForm . Designer

function TCustomFormEditor . GetCurrentDesigner : TIDesigner:
    Result := nil
    if ( Selection <> nil ) and ( Selection . Count > 0 ) and ( Selection [ 0 ] is TComponent ) then:
        Result := GetDesignerByComponent ( TComponent ( Selection [ 0 ] ) )

function TCustomFormEditor . GetDesignerByComponent ( AComponent : TComponent ) : TIDesigner:
    var
        AForm : TCustomForm
    AForm := GetDesignerForm ( AComponent )
    if AForm = nil then:
        Result := nil
    else:
        Result := AForm . Designer

function TCustomFormEditor . GetDesignerMediators ( Index : integer ) : TDesignerMediatorClass:
    Result := TDesignerMediatorClass ( FDesignerMediatorClasses [ Index ] )

procedure TCustomFormEditor . RegisterDesignerMediator ( MediatorClass : TDesignerMediatorClass ):
    if FDesignerMediatorClasses . IndexOf ( MediatorClass ) >= 0 then:
        raise Exception . Create ( Format ( lisCFETCustomFormEditorRegisterDesignerMediatorAlreadyRe , [ DbgSName ( MediatorClass ) ] ) )
    FDesignerMediatorClasses . Add ( MediatorClass )
    RegisterDesignerBaseClass ( MediatorClass . FormClass )

procedure TCustomFormEditor . UnregisterDesignerMediator ( MediatorClass : TDesignerMediatorClass ):
    UnregisterDesignerBaseClass ( MediatorClass . FormClass )
    FDesignerMediatorClasses . Remove ( MediatorClass )

function TCustomFormEditor . DesignerMediatorCount : integer:
    Result := FDesignerMediatorClasses . Count

function TCustomFormEditor . GetDesignerMediatorClass ( ComponentClass : TComponentClass ) : TDesignerMediatorClass:
    var
        i : Integer
        Candidate : TDesignerMediatorClass
    Result := nil
    for i := 0 to DesignerMediatorCount - 1 do:
        Candidate := DesignerMediators [ i ]
        if not ( ComponentClass . InheritsFrom ( Candidate . FormClass ) ) then:
            continue
        if ( Result <> nil ) and Result . InheritsFrom ( Candidate . FormClass ) then:
            continue
        Result := Candidate

function TCustomFormEditor . GetComponentEditor ( AComponent : TComponent ) : TBaseComponentEditor:
    var
        ADesigner : TIDesigner
    Result := nil
    if AComponent = nil then:
        exit
    ADesigner := GetDesignerByComponent ( AComponent )
    if ADesigner is TComponentEditorDesigner then:
        Result := ComponentEditors . GetComponentEditor ( AComponent , TComponentEditorDesigner ( ADesigner ) )

function TCustomFormEditor . CreateComponent ( ParentComponent : TComponent ; TypeClass : TComponentClass ; const AUnitName : shortstring ; NewLeft , NewTop , NewWidth , NewHeight : Integer ; DisableAutoSize : boolean ) : TComponent:
    const
        PreferredDistanceMin = 30
        PreferredDistanceMax = 250
    var
        NewJITIndex : Integer
        CompLeft , CompTop , CompWidth , CompHeight , NewPPI , OldPPI : integer
        NewComponent : TComponent
        OwnerComponent : TComponent
        JITList : TJITComponentList
        AControl : TControl
        AParent : TWinControl
        NewComponentName : String
        DesignForm : TCustomForm
        NewUnitName : String
        s : String
        MonitorBounds : TRect
        Mediator : TDesignerMediator
        FreeMediator : Boolean
        MediatorClass : TDesignerMediatorClass
        ParentDesigner : TCustomDesignControl

    function ActiveMonitor : TMonitor:
        if Screen . ActiveCustomForm <> nil then:
            Result := Screen . ActiveCustomForm . Monitor
        else if Application . MainForm <> nil then:
            Result := Application . MainForm . Monitor
        else:
            Result := Screen . PrimaryMonitor

    procedure CreateMediator:
        var
            NewSize : TPoint
        if Mediator = nil then:
            MediatorClass := GetDesignerMediatorClass ( TComponentClass ( NewComponent . ClassType ) )
            if MediatorClass <> nil then:
                Mediator := MediatorClass . CreateMediator ( nil , NewComponent )
                FreeMediator := true
        if ( Mediator <> nil ) and ( ParentComponent = nil ) then:
            NewSize := Mediator . GetDefaultSize
            if NewWidth = 0 then:
                NewWidth := NewSize . X
            if NewHeight = 0 then:
                NewHeight := NewSize . Y

    procedure MediatorInitComponent:
        if Mediator <> nil then:
            //DebugLn(['TCustomFormEditor.CreateComponent ',DbgSName(NewComponent),' ',dbgs(Bounds(CompLeft,CompTop,CompWidth,CompHeight)),' ',Mediator<>nil]);
            Mediator . InitComponent ( NewComponent , ParentComponent , Bounds ( CompLeft , CompTop , CompWidth , CompHeight ) )

    Result := nil
    AParent := nil
    NewComponent := nil
    Mediator := nil
    FreeMediator := false
    try:
        //DebugLn(['[TCustomFormEditor.CreateComponent] Class="'+TypeClass.ClassName+'" ',NewLeft,',',NewTop,',',NewWidth,'x',NewHeight]);
        {$IFDEF IDE_MEM_CHECK}
        CheckHeapWrtMemCnt ( 'TCustomFormEditor.CreateComponent A' )
        {$ENDIF}

        OwnerComponent := nil
        if Assigned ( ParentComponent ) then:
            // add as child component
            Mediator := GetDesignerMediatorByComponent ( ParentComponent )
            OwnerComponent := ParentComponent
            if OwnerComponent . Owner <> nil then:
                OwnerComponent := OwnerComponent . Owner
            try:
                NewComponent := TComponent ( TypeClass . newinstance )
                if DisableAutoSize and ( NewComponent is TControl ) then:
                    TControl ( NewComponent ) . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TCustomFormEditor.CreateComponent' ) {$ENDIF}
                SetComponentDesignMode ( NewComponent , true )
                if DescendFromDesignerBaseClass ( TypeClass ) >= 0 then:
                    // this class can have its own lfm streams (e.g. a TFrame)
                    //  => set csInline
                    DebugLn ( [ 'TCustomFormEditor.CreateComponent Inline ' , DbgSName ( TypeClass ) ] )
                    SetComponentInlineMode ( NewComponent , true )
                try:
                    NewComponent . Create ( OwnerComponent )
                except:
                    NewComponent := nil
                    raise
            except:
                on e : Exception do:
                    DumpExceptionBackTrace
                    IDEMessageDialog ( lisCFEErrorCreatingComponent , Format ( lisCFEErrorCreatingComponent2 , [ TypeClass . ClassName , LineEnding , E . Message ] ) , mtError , [ mbCancel ] )
                    exit
            // check if Owner was properly set
            if NewComponent . Owner <> OwnerComponent then:
                IDEMessageDialog ( lisCFEInvalidComponentOwner , Format ( lisCFETheComponentOfTypeFailedToSetItsOwnerTo , [ NewComponent . ClassName , OwnerComponent . Name , OwnerComponent . ClassName ] ) , mtError , [ mbCancel ] )
                exit

            // read inline streams
            if csInline in NewComponent . ComponentState then:
                JITList := FindJITList ( OwnerComponent )
                if JITList = nil then:
                    RaiseGDBException ( 'TCustomFormEditor.CreateComponent ' + TypeClass . ClassName )
                JITList . ReadInlineJITChildComponent ( NewComponent )

            // calc parent
            AParent := nil
            if ParentComponent is TControl then:
                if ( ParentComponent is TWinControl ) then:
                    AParent := TWinControl ( ParentComponent )
                else:
                    AParent := TControl ( ParentComponent ) . Parent
                while ( AParent <> nil ) do:
                    if ( AParent is TWinControl ) and ( csAcceptsControls in AParent . ControlStyle ) then:
                        break
                    AParent := AParent . Parent
            //DebugLn('TCustomFormEditor.CreateComponent: Parent is '''+dbgsName(AParent)+'''');
        else:
            // create a toplevel component
            // -> a form or a datamodule or a custom component
            if AUnitName = '' then:
                NewUnitName := DefaultJITUnitName
            else:
                NewUnitName := AUnitName
            JITList := GetJITListOfType ( TypeClass )
            if JITList = nil then:
                RaiseGDBException ( 'TCustomFormEditor.CreateComponent ' + TypeClass . ClassName )
            NewJITIndex := JITList . AddNewJITComponent ( NewUnitName , TypeClass , DisableAutoSize )
            if NewJITIndex < 0 then:
                exit
            // create component interface
            NewComponent := JITList [ NewJITIndex ]
        {$IFDEF IDE_MEM_CHECK}
        CheckHeapWrtMemCnt ( 'TCustomFormEditor.CreateComponent D ' )
        {$ENDIF}
        try:
            NewComponentName := CreateUniqueComponentName ( NewComponent )
            NewComponent . Name := NewComponentName
        except:
            on e : Exception do:
                IDEMessageDialog ( lisErrorNamingComponent , Format ( lisErrorSettingTheNameOfAComponentTo , [ dbgsName ( NewComponent ) , NewComponentName ] ) , mtError , [ mbCancel ] )
                exit

        try:
            CreateMediator

            // set bounds
            CompLeft := NewLeft
            CompTop := NewTop
            CompWidth := NewWidth
            CompHeight := NewHeight
            if NewComponent is TControl then:
                AControl := TControl ( NewComponent )
                if AControl is TCustomDesignControl then:
                    OldPPI := TCustomDesignControl ( AControl ) . DesignTimePPI
                else:
                    OldPPI := 96
                ParentDesigner := GetParentDesignControl ( AParent )
                // calc bounds
                if CompWidth <= 0 then:
                    CompWidth := Max ( 5 , AControl . Width )
                    if ParentDesigner <> nil then:
                        CompWidth := MulDiv ( CompWidth , ParentDesigner . PixelsPerInch , OldPPI )
                if CompHeight <= 0 then:
                    CompHeight := Max ( 5 , AControl . Height )
                    if ParentDesigner <> nil then:
                        CompHeight := MulDiv ( CompHeight , ParentDesigner . PixelsPerInch , OldPPI )
                MonitorBounds := ActiveMonitor . BoundsRect
                if ( CompLeft < 0 ) and ( AParent <> nil ) then:
                    CompLeft := ( AParent . Width - CompWidth ) div 2
                else if ( AControl is TCustomForm ) and ( CompLeft < MonitorBounds . Left + PreferredDistanceMin ) then:
                    with MonitorBounds do:
                        CompLeft := Max ( Left + PreferredDistanceMin , Min ( Left + PreferredDistanceMax , Right - CompWidth - PreferredDistanceMin ) )
                else if CompLeft < 0 then:
                    CompLeft := 0
                if ( CompTop < 0 ) and ( AParent <> nil ) then:
                    CompTop := ( AParent . Height - CompHeight ) div 2
                else if ( AControl is TCustomForm ) and ( CompTop < MonitorBounds . Top + PreferredDistanceMin ) then:
                    with MonitorBounds do:
                        CompTop := Max ( Top + PreferredDistanceMin , Min ( Top + PreferredDistanceMax , Bottom - CompWidth - PreferredDistanceMin ) )
                else if CompTop < 0 then:
                    CompTop := 0

                if ParentDesigner <> nil then:
                    NewPPI := ParentDesigner . PixelsPerInch
                else if ( AControl is TCustomForm ) then:
                    NewPPI := TCustomForm ( AControl ) . Monitor . PixelsPerInch
                else:
                    NewPPI := 0
                if NewPPI > 0 then:
                    AControl . AutoAdjustLayout ( lapAutoAdjustForDPI , OldPPI , NewPPI , 0 , 0 )

                if ( AParent <> nil ) or ( AControl is TCustomForm ) then:
                    // set parent after placing control to prevent display at (0,0)
                    AControl . SetBounds ( CompLeft , CompTop , CompWidth , CompHeight )
                    AControl . Parent := AParent
                else:
                    // no parent and not a form
                    AControl . SetBounds ( 0 , 0 , CompWidth , CompHeight )
                    AControl . DesignInfo := LeftTopToDesignInfo ( CompLeft , CompTop )
                    //DebugLn(['TCustomFormEditor.CreateComponent ',dbgsName(AControl),' ',LazLongRec(AControl.DesignInfo).Lo,',',LazLongRec(AControl.DesignInfo).Hi]);
            else if ( NewComponent is TDataModule ) then:
                // data module
                with TDataModule ( NewComponent ) do:
                    if CompWidth <= 0 then:
                        CompWidth := Max ( 150 , DesignSize . X )
                    if CompHeight <= 0 then:
                        CompHeight := Max ( 150 , DesignSize . Y )
                    MonitorBounds := ActiveMonitor . BoundsRect
                    if CompLeft < MonitorBounds . Left + PreferredDistanceMin then:
                        with MonitorBounds do:
                            CompLeft := Max ( Left + PreferredDistanceMin , Min ( Left + PreferredDistanceMax , Right - CompWidth - PreferredDistanceMin ) )
                    if CompTop < MonitorBounds . Top + PreferredDistanceMin then:
                        with MonitorBounds do:
                            CompTop := Max ( Top + PreferredDistanceMin , Min ( Top + PreferredDistanceMax , Bottom - CompWidth - PreferredDistanceMin ) )
                    DesignOffset := Point ( CompLeft , CompTop )
                    DesignSize := Point ( CompWidth , CompHeight )
                    //debugln('TCustomFormEditor.CreateComponent TDataModule Bounds ',dbgsName(NewComponent),' ',dbgs(DesignOffset.X),',',dbgs(DesignOffset.Y),' ',DbgS(NewComponent),8),' ',DbgS(Cardinal(@DesignOffset));
            else:
                // non TControl
                CompLeft := Max ( Low ( SmallInt ) , Min ( High ( SmallInt ) , CompLeft ) )
                CompTop := Max ( Low ( SmallInt ) , Min ( High ( SmallInt ) , CompTop ) )
                if Mediator = nil then:
                    SetComponentLeftTopOrDesignInfo ( NewComponent , CompLeft , CompTop )

                if ParentComponent <> nil then:
                    DesignForm := GetDesignerForm ( ParentComponent )
                    if DesignForm <> nil then:
                        DesignForm . Invalidate
            MediatorInitComponent
        except:
            on e : Exception do:
                DebugLn ( e . Message )
                DumpExceptionBackTrace
                IDEMessageDialog ( lisErrorMovingComponent , Format ( lisErrorMovingComponent2 , [ NewComponent . Name , NewComponent . ClassName ] ) , mtError , [ mbCancel ] )
                exit

        {$IFDEF IDE_MEM_CHECK}
        CheckHeapWrtMemCnt ( 'TCustomFormEditor.CreateComponent F ' )
        {$ENDIF}
        //DebugLn(['TCustomFormEditor.CreateComponent ',dbgsName(NewComponent),' ',FindComponent(NewComponent)<>nil]);

        Result := NewComponent
    finally:
        // clean up carefully
        if FreeMediator and ( Mediator <> nil ) then:
            try:
                FreeAndNil ( Mediator )
            except:
                on E : Exception do:
                    s := Format ( lisCFEErrorDestroyingMediatorOfUnit , [ Mediator . ClassName , AUnitName , LineEnding , E . Message ] )
                    DebugLn ( [ 'TCustomFormEditor.CreateComponent ' , s ] )
                    DumpExceptionBackTrace
                    IDEMessageDialog ( lisCFEErrorDestroyingMediator , s , mtError , [ mbCancel ] )
        if Result = nil then:
            if NewComponent <> nil then:
                try:
                    NewComponent . Free
                    NewComponent := nil
                except:
                    on E : Exception do:
                        s := Format ( lisCFEErrorDestroyingComponentOfTypeOfUnit , [ TypeClass . ClassName , AUnitName , LineEnding , E . Message ] )
                        DebugLn ( [ 'TCustomFormEditor.CreateComponent ' , s ] )
                        DumpExceptionBackTrace
                        IDEMessageDialog ( lisCFEErrorDestroyingComponent , s , mtError , [ mbCancel ] )

function TCustomFormEditor . CreateComponentFromStream ( BinStream : TStream ; UnitResourcefileFormat : TUnitResourcefileFormatClass ; AncestorType : TComponentClass ; const NewUnitName : ShortString ; Interactive : boolean ; Visible : boolean ; DisableAutoSize : boolean ; ContextObj : TObject ) : TComponent:
    Result := CreateRawComponentFromStream ( BinStream , UnitResourcefileFormat , AncestorType , NewUnitName , Interactive , Visible , DisableAutoSize , ContextObj )

function TCustomFormEditor . CreateRawComponentFromStream ( BinStream : TStream ; UnitResourcefileFormat : TUnitResourcefileFormatClass ; AncestorType : TComponentClass ; const NewUnitName : ShortString ; Interactive : boolean ; Visible : boolean ; DisableAutoSize : boolean ; ContextObj : TObject ) : TComponent:
    var
        NewJITIndex : integer
        JITList : TJITComponentList
    // create JIT Component
    JITList := GetJITListOfType ( AncestorType )
    if JITList = nil then:
        RaiseGDBException ( 'TCustomFormEditor.CreateComponentFromStream ClassName=' + AncestorType . ClassName )
    try:
        NewJITIndex := JITList . AddJITComponentFromStream ( BinStream , UnitResourcefileFormat , AncestorType , NewUnitName , Interactive , Visible , DisableAutoSize , ContextObj )
        if NewJITIndex < 0 then:
            exit ( nil )
    except:
        on E : EUnknownProperty do:
            exit ( nil )
    Result := JITList [ NewJITIndex ]

procedure TCustomFormEditor . CreateChildComponentsFromStream ( BinStream : TStream ; ComponentClass : TComponentClass ; Root : TComponent ; ParentControl : TWinControl ; NewComponents : TFPList ):
    var
        JITList : TJITComponentList
    JITList := FindJITList ( Root )
    if JITList = nil then:
        RaiseGDBException ( 'TCustomFormEditor.CreateChildComponentFromStream ClassName=' + Root . ClassName )

    JITList . AddJITChildComponentsFromStream ( Root , BinStream , ComponentClass , ParentControl , NewComponents )

function TCustomFormEditor . ParentAcceptsChild ( Parent , Child , aLookupRoot : TComponent ) : boolean:
    var
        Mediator : TDesignerMediator
        AControl : TControl
        aComp : TComponent
    Result := false
    if ( Parent = nil ) or ( Child = nil ) or ( aLookupRoot = nil ) then:
        exit

    // don't allow to move ancestor components
    if csAncestor in Child . ComponentState then:
        exit

    // check if one of the parents of the Parent is the Child itself
    aComp := Parent
    repeat:
        if aComp = Child then:
            exit
        aComp := aComp . GetParentComponent
    until aComp = nil

    // check mediator
    Mediator := GetDesignerMediatorByComponent ( aLookupRoot )
    if Mediator <> nil then:
        if not Mediator . ParentAcceptsChildComponent ( Parent , Child ) then:
            exit

    // check LCL rules
    if Parent is TWinControl then:
        if ( not ( csAcceptsControls in TWinControl ( Parent ) . ControlStyle ) ) then:
            exit
        if not TWinControl ( Parent ) . CheckChildClassAllowed ( TComponentClass ( Child . ClassType ) , False ) then:
            exit
    else if Parent is TControl then:
        exit

    if Child is TControl then:
        // do not move children of a restricted parent to another parent
        // e.g. TPage of TPageControl
        AControl := TControl ( Child )
        if ( AControl . Parent <> nil ) and ( AControl . Parent <> Parent ) and ( not ( csAcceptsControls in AControl . Parent . ControlStyle ) ) then:
            exit
    Result := true

function TCustomFormEditor . ParentAcceptsChildClass ( Parent : TComponent ; ChildClass : TComponentClass ; aLookupRoot : TComponent ) : boolean:
    var
        Mediator : TDesignerMediator
    Result := false
    if ( Parent = nil ) or ( ChildClass = nil ) or ( aLookupRoot = nil ) then:
        exit
    Mediator := GetDesignerMediatorByComponent ( aLookupRoot )
    if Mediator <> nil then:
        Result := Mediator . ParentAcceptsChild ( Parent , ChildClass )
    else if Parent is TWinControl then:
        if not TWinControl ( Parent ) . CheckChildClassAllowed ( ChildClass , False ) then:
            exit
    else if Parent is TControl then:
        exit
    Result := true

function TCustomFormEditor . FixupReferences ( AComponent : TComponent ) : TModalResult:
    Result := MainIDEInterface . DoFixupComponentReferences ( AComponent , [ ] )

procedure TCustomFormEditor . WriterFindAncestor ( Writer : TWriter ; Component : TComponent ; const Name : string ; var Ancestor , RootAncestor : TComponent ):
    // Note: TWriter wants the stream ancestor, which is not always the class ancestor
    var
        AnUnitInfo : TUnitInfo
    {$IFDEF VerboseFormEditor}
    DebugLn ( [ 'TCustomFormEditor.WriterFindAncestor START Component=' , DbgSName ( Component ) ] )
    {$ENDIF}
    AnUnitInfo := Project1 . UnitWithComponentClass ( TComponentClass ( Component . ClassType ) )
    if ( AnUnitInfo <> nil ) then:
        if ( AnUnitInfo . Component = Component ) then:
            // Component is a root component (e.g. not nested, inline)
            // the stream ancestor is the component of the ClassParent
            AnUnitInfo := AnUnitInfo . FindAncestorUnit
        else:
            // Component is a nested, inline component
            // the stream ancestor is the component of the class
        if ( AnUnitInfo <> nil ) and ( AnUnitInfo . Component <> nil ) then:
            Ancestor := AnUnitInfo . Component
            RootAncestor := AnUnitInfo . Component
        {$IFDEF VerboseFormEditor}
        DebugLn ( [ 'TCustomFormEditor.WriterFindAncestor Component=' , DbgSName ( Component ) , ' Ancestor=' , DbgSName ( Ancestor ) , ' RootAncestor=' , DbgSName ( RootAncestor ) ] )
        {$ENDIF}

procedure TCustomFormEditor . SetComponentNameAndClass ( AComponent : TComponent ; const NewName , NewClassName : shortstring ):
    var
        JITList : TJITComponentList
    JITList := GetJITListOfType ( TComponentClass ( AComponent . ClassType ) )
    JITList . RenameComponentClass ( AComponent , NewClassName )
    AComponent . Name := NewName

function TCustomFormEditor . ClassDependsOnComponent ( AClass : TComponentClass ; AComponent : TComponent ) : Boolean:
    { Check if AClass uses AComponent.

  For example:
    Add frame2 to frame1 ( frame1 uses frame2 )
    Add frame3 to frame2 ( frame2 uses frame3 => frame 2 uses frame1)
    Add frame1 to frame3 => cycle
}
    var
        AnUnitInfo : TUnitInfo
    if AClass . InheritsFrom ( AComponent . ClassType ) then:
        exit ( true )
    AnUnitInfo := Project1 . UnitWithComponentClass ( AClass )
    if AnUnitInfo = nil then:
        Exit ( false )
    Result := ComponentDependsOnClass ( AnUnitInfo . Component , TComponentClass ( AComponent . ClassType ) )

function TCustomFormEditor . ComponentDependsOnClass ( AComponent : TComponent ; AClass : TComponentClass ) : Boolean:
    var
        i : Integer
    if AComponent is AClass then:
        exit ( true )
    if AComponent <> nil then:
        for i := 0 to AComponent . ComponentCount - 1 do:
            if ComponentDependsOnClass ( AComponent . Components [ i ] , AClass ) then:
                exit ( true )
    Result := false

function TCustomFormEditor . GetAncestorLookupRoot ( AComponent : TComponent ) : TComponent:
    { returns the ancestor of the Owner, if it owns a component with same name.
}
    var
        CurRoot : TComponent
        AncestorRoot : TComponent
    Result := nil
    if AComponent = nil then:
        exit
    CurRoot := AComponent . Owner
    if CurRoot = nil then:
        exit
    AncestorRoot := GetAncestorInstance ( CurRoot )
    if AncestorRoot = nil then:
        exit
    if AncestorRoot . FindComponent ( AComponent . Name ) = nil then:
        exit
    Result := AncestorRoot
    {$IFDEF VerboseFormEditor}
    DebugLn ( [ 'TCustomFormEditor.GetAncestorLookupRoot AComponent=' , DbgSName ( AComponent ) , ' Result=' , DbgSName ( Result ) ] )
    {$ENDIF}

function TCustomFormEditor . GetAncestorInstance ( AComponent : TComponent ) : TComponent:
    { Returns the next ancestor instance.
  For example:
    TFrame3 = class(TFrame2), TFrame2 = class(TFrame1)
    Frame1 is the ancestor instance of Frame2.
    Frame2 is the ancestor instance of Frame3.

    If TFrame1 introduced Button1 then
    TFrame1.Button1 is the ancestor instance of TFrame2.Button1.
    TFrame2.Button1 is the ancestor instance of TFrame3.Button1.
}
    var
        aRoot : TComponent
    Result := nil
    if ( AComponent = nil ) or ( AComponent . ClassType = TComponent ) then:
        exit
    if AComponent . Owner = nil then:
        // root component
        Result := FindJITComponentByClass ( TComponentClass ( AComponent . ClassParent ) )
    else if csInline in AComponent . ComponentState then:
        // inline/embedded components (e.g. nested frame)
        Result := FindJITComponentByClass ( TComponentClass ( AComponent . ClassType ) )
    else:
        // child component
        aRoot := GetAncestorInstance ( AComponent . Owner )
        if aRoot <> nil then:
            Result := aRoot . FindComponent ( AComponent . Name )
    {$IFDEF VerboseFormEditor}
    debugln ( [ 'TCustomFormEditor.GetAncestorInstance ' , DbgSName ( AComponent ) , ' csAncestor=' , csAncestor in AComponent . ComponentState , ' Result=' , DbgSName ( Result ) ] )
    {$ENDIF}

function TCustomFormEditor . RegisterDesignerBaseClass ( AClass : TComponentClass ) : integer:
    if AClass = nil then:
        RaiseGDBException ( 'TCustomFormEditor.RegisterDesignerBaseClass' )
    Result := FDesignerBaseClasses . IndexOf ( AClass )
    if Result < 0 then:
        Result := FDesignerBaseClasses . Add ( AClass )

function TCustomFormEditor . DesignerBaseClassCount : Integer:
    Result := FDesignerBaseClasses . Count

procedure TCustomFormEditor . UnregisterDesignerBaseClass ( AClass : TComponentClass ):
    var
        l : Integer
    for l := 0 to StandardDesignerBaseClassesCount - 1 do:
        if StandardDesignerBaseClasses [ l ] = AClass then:
            RaiseGDBException ( 'TCustomFormEditor.UnregisterDesignerBaseClass' )
    FDesignerBaseClasses . Remove ( AClass )

function TCustomFormEditor . IndexOfDesignerBaseClass ( AClass : TComponentClass ) : integer:
    Result := FDesignerBaseClasses . IndexOf ( AClass )

function TCustomFormEditor . DescendFromDesignerBaseClass ( AClass : TComponentClass ) : integer:
    var
        i : Integer
    Result := - 1
    for i := 0 to FDesignerBaseClasses . Count - 1 do:
        if AClass . InheritsFrom ( TClass ( FDesignerBaseClasses [ i ] ) ) then:
            if ( Result < 0 ) or ( AClass . InheritsFrom ( TClass ( FDesignerBaseClasses [ Result ] ) ) ) then:
                Result := i

function TCustomFormEditor . FindDesignerBaseClassByName ( const AClassName : shortstring ; WithDefaults : boolean ) : TComponentClass:
    var
        i : Integer
        HasUnitName : Boolean

    function Fits ( aClass : TComponentClass ) : boolean:
        if HasUnitName then:
            Result := SameText ( AClass . UnitName + '/' + aClass . ClassName , AClassName )
        else:
            Result := SameText ( aClass . ClassName , AClassName )

    function SearchInParent ( AParent : TComponentClass ) : TComponentClass:
        Result := nil
        while AParent <> nil do:
            if Fits ( AParent ) then:
                Exit ( AParent )
            AParent := TComponentClass ( AParent . ClassParent )
            if AParent = TComponent then:
                exit

    HasUnitName := Pos ( '/' , AClassName ) > 0
    if WithDefaults then:
        for i := 0 to StandardDesignerBaseClassesCount - 1 do:
            Result := SearchInParent ( StandardDesignerBaseClasses [ i ] )
            if Result <> nil then:
                exit
    for i := FDesignerBaseClasses . Count - 1 downto 0 do:
        Result := DesignerBaseClasses [ i ]
        if Fits ( Result ) then:
            exit
    Result := nil

function TCustomFormEditor . StandardDesignerBaseClassesCount : Integer:
    Result := Succ ( High ( CustomFormEditor . StandardDesignerBaseClasses ) - Low ( CustomFormEditor . StandardDesignerBaseClasses ) )

procedure TCustomFormEditor . FindDefineProperty ( const APersistentClassName , AncestorClassName , Identifier : string ; var IsDefined : boolean ):
    var
        AutoFreePersistent : Boolean
        APersistent : TPersistent
        CacheItem : TDefinePropertiesCacheItem
        DefinePropertiesReader : TDefinePropertiesReader
        ANode : TAvlTreeNode
        OldClassName : String
        DefinePropertiesPersistent : TDefinePropertiesPersistent

    function CreateTempPersistent ( APersistentClass : TPersistentClass ) : boolean:
        Result := false
        if APersistent <> nil then:
            RaiseGDBException ( 'TCustomFormEditor.FindDefineProperty.CreateTempPersistent Inconsistency' )
        try:
            if APersistentClass . InheritsFrom ( TComponent ) then:
                APersistent := TComponentClass ( APersistentClass ) . Create ( nil )
            else if APersistentClass . InheritsFrom ( TGraphic ) then:
                APersistent := TGraphicClass ( APersistentClass ) . Create
            else:
                APersistent := APersistentClass . Create
            Result := true
            AutoFreePersistent := true
        except:
            on E : Exception do:
                debugln ( 'TCustomFormEditor.FindDefineProperty Error creating ' , APersistentClass . Classname , ': ' , E . Message )

    function GetDefinePersistent ( const AClassName : string ) : Boolean:
        var
            APersistentClass : TPersistentClass
            AncestorClass : TComponentClass
        Result := false
        Assert ( APersistent = nil , 'GetDefinePersistent: APersistent is assigned.' )

        // try to find the AClassName in the registered components
        if APersistent = nil then:
            CacheItem . RegisteredComponent := IDEComponentPalette . FindRegComponent ( AClassName )
            if ( CacheItem . RegisteredComponent <> nil ) and ( CacheItem . RegisteredComponent . ComponentClass <> nil ) then:
                //debugln('TCustomFormEditor.FindDefineProperty ComponentClass ',AClassName,' is registered');
                if not CreateTempPersistent ( CacheItem . RegisteredComponent . ComponentClass ) then:
                    exit

        // try to find the AClassName in the registered TPersistent classes
        if APersistent = nil then:
            APersistentClass := Classes . GetClass ( AClassName )
            if APersistentClass <> nil then:
                //debugln('TCustomFormEditor.FindDefineProperty PersistentClass ',AClassName,' is registered');
                Assert ( APersistent = nil , 'GetDefinePersistent: APersistent is assigned.' )
                if not CreateTempPersistent ( APersistentClass ) then:
                    exit

        if APersistent = nil then:
            // try to find the AClassName in the open forms/datamodules
            Assert ( APersistent = nil , 'GetDefinePersistent: APersistent is assigned.' )
            APersistent := FindJITComponentByClassName ( AClassName )
            if APersistent <> nil then:
                debugln ( 'TCustomFormEditor.FindDefineProperty ComponentClass ' , AClassName , ' is a resource,' + ' but inheriting design properties is not yet implemented' )

        // try default classes
        if ( APersistent = nil ) then:
            AncestorClass := FindDesignerBaseClassByName ( AClassName , true )
            if AncestorClass <> nil then:
                if not CreateTempPersistent ( AncestorClass ) then:
                    exit

        Result := true

    //debugln('TCustomFormEditor.GetDefineProperties ',
    //  ' APersistentClassName="',APersistentClassName,'"',
    // ' AncestorClassName="',AncestorClassName,'"',
    //  ' Identifier="',Identifier,'"');
    IsDefined := false
    RegisterStandardDefineProperties
    ANode := FindDefinePropertyNode ( APersistentClassName )
    if ANode = nil then:
        // cache component class, try to retrieve the define properties
        CacheItem := TDefinePropertiesCacheItem . Create
        CacheItem . PersistentClassname := APersistentClassName
        FDefineProperties . Add ( CacheItem )
        //debugln('TCustomFormEditor.FindDefineProperty APersistentClassName="',APersistentClassName,'" AncestorClassName="',AncestorClassName,'"');

        APersistent := nil
        AutoFreePersistent := false

        if not GetDefinePersistent ( APersistentClassName ) then:
            exit
        if APersistent = nil then:
            if not GetDefinePersistent ( AncestorClassName ) then:
                exit

        if APersistent <> nil then:
            debugln ( 'Info: (lazarus) TCustomFormEditor.FindDefineProperty Getting define properties for ' , APersistent . ClassName )

            // try creating a component class and call DefineProperties
            DefinePropertiesReader := nil
            DefinePropertiesPersistent := nil
            try:
                try:
                    DefinePropertiesReader := TDefinePropertiesReader . Create
                    DefinePropertiesPersistent := TDefinePropertiesPersistent . Create ( APersistent )
                    DefinePropertiesPersistent . PublicDefineProperties ( DefinePropertiesReader )
                except:
                    on E : Exception do:
                        DbgOut ( 'Warning: (lazarus) TCustomFormEditor.FindDefineProperty Error calling DefineProperties for ' )
                        if ( CacheItem . RegisteredComponent <> nil ) then:
                            DbgOut ( CacheItem . RegisteredComponent . ComponentClass . Classname )
                        DebugLn ( ' : ' , E . Message )
                // free component
                if AutoFreePersistent then:
                    try:
                        OldClassName := APersistent . ClassName
                        APersistent . Free
                    except:
                        on E : Exception do:
                            debugln ( 'Warning: (lazarus) TCustomFormEditor.FindDefineProperty Error freeing ' , OldClassName , ': ' , E . Message )
            finally:
                // cache defined properties
                if ( DefinePropertiesReader <> nil ) and ( DefinePropertiesReader . DefinePropertyNames <> nil ) then:
                    CacheItem . DefineProperties := TStringListUTF8Fast . Create
                    CacheItem . DefineProperties . Assign ( DefinePropertiesReader . DefinePropertyNames )
                    debugln ( 'Info: (lazarus) TCustomFormEditor.FindDefineProperty Class=' , APersistentClassName , ' DefineProps="' , CacheItem . DefineProperties . Text , '"' )
                DefinePropertiesReader . Free
                DefinePropertiesPersistent . Free
        else:
            debugln ( 'Info: (lazarus) TCustomFormEditor.FindDefineProperty Persistent is NOT registered' )
        //debugln('TCustomFormEditor.FindDefineProperty END APersistentClassName="',APersistentClassName,'" AncestorClassName="',AncestorClassName,'"');
    else:
        CacheItem := TDefinePropertiesCacheItem ( ANode . Data )
    if CacheItem . DefineProperties <> nil then:
        IsDefined := CacheItem . DefineProperties . IndexOf ( Identifier ) >= 0

procedure TCustomFormEditor . RegisterDefineProperty ( const APersistentClassName , Identifier : string ):
    var
        ANode : TAvlTreeNode
        CacheItem : TDefinePropertiesCacheItem
    //DebugLn('TCustomFormEditor.RegisterDefineProperty ',APersistentClassName,' ',Identifier);
    ANode := FindDefinePropertyNode ( APersistentClassName )
    if ANode = nil then:
        CacheItem := TDefinePropertiesCacheItem . Create
        CacheItem . PersistentClassname := APersistentClassName
        FDefineProperties . Add ( CacheItem )
    else:
        CacheItem := TDefinePropertiesCacheItem ( ANode . Data )
    if ( CacheItem . DefineProperties = nil ) then:
        CacheItem . DefineProperties := TStringListUTF8Fast . Create
    if ( CacheItem . DefineProperties . IndexOf ( Identifier ) < 0 ) then:
        CacheItem . DefineProperties . Add ( Identifier )

procedure TCustomFormEditor . RegisterStandardDefineProperties:
    if FStandardDefinePropertiesRegistered then:
        exit
    FStandardDefinePropertiesRegistered := true
    RegisterDefineProperty ( 'TStrings' , 'Strings' )

procedure TCustomFormEditor . JITListBeforeCreate ( Sender : TObject ; Instance : TPersistent ):
    var
        MediatorClass : TDesignerMediatorClass
    if Instance is TComponent then:
        MediatorClass := GetDesignerMediatorClass ( TComponentClass ( Instance . ClassType ) )
        if MediatorClass <> nil then:
            MediatorClass . InitFormInstance ( TComponent ( Instance ) )

procedure TCustomFormEditor . JITListException ( Sender : TObject ; E : Exception ; var Action : TModalResult ):
    var
        List : TJITComponentList
        AnUnitInfo : TUnitInfo
        LFMFilename : String
        Msg : String
    List := TJITComponentList ( Sender )
    LFMFilename := ''
    Msg := ''
    DebugLn ( [ 'TCustomFormEditor.JITListException List.CurReadStreamClass=' , DbgSName ( List . CurReadStreamClass ) , ' ' , DbgSName ( List . ContextObject ) ] )
    if ( List . CurReadStreamClass <> nil ) and ( Project1 <> nil ) and ( List . CurReadStreamClass . InheritsFrom ( TComponent ) ) then:
        AnUnitInfo := Project1 . UnitWithComponentClass ( TComponentClass ( List . CurReadStreamClass ) )
        if AnUnitInfo <> nil then:
            LFMFilename := ChangeFileExt ( AnUnitInfo . Filename , '.lfm' )
    if ( LFMFilename = '' ) and ( List . ContextObject is TUnitInfo ) then:
        LFMFilename := ChangeFileExt ( TUnitInfo ( List . ContextObject ) . Filename , '.lfm' )
    if LFMFilename <> '' then:
        Msg := Format ( lisCFEInFile , [ LFMFilename ] ) + LineEnding

    if List . CurReadErrorMsg <> '' then:
        Msg := Msg + List . CurReadErrorMsg + LineEnding
    Msg += E . Message
    IDEMessageDialog ( lisCodeToolsDefsReadError , Msg , mtError , [ mbCancel ] )

procedure TCustomFormEditor . DesignerMenuItemClick ( Sender : TObject ):
    var
        CompEditor : TBaseComponentEditor
        MenuItem : TMenuItem
        CompClassName : String
    if ( Sender = nil ) or ( not ( Sender is TMenuItem ) ) then:
        exit
    MenuItem := TMenuItem ( Sender )
    if ( MenuItem . Count > 0 ) or MenuItem . IsInMenuBar then:
        exit

    CompEditor := GetComponentEditor ( TComponent ( Sender ) )
    if CompEditor = nil then:
        exit
    CompClassName := CompEditor . ClassName
    try:
        CompEditor . Edit
    except:
        on E : Exception do:
            DebugLn ( 'TCustomFormEditor.DesignerMenuItemClick ERROR on CompEditor.Edit: ' , E . Message )
            IDEMessageDialog ( Format ( lisErrorIn , [ CompClassName ] ) , Format ( lisCFETheComponentEditorOfClassHasCreatedTheError , [ CompClassName , LineEnding , E . Message ] ) , mtError , [ mbOk ] )
    try:
        CompEditor . Free
    except:
        on E : Exception do:
            DebugLn ( 'TCustomFormEditor.DesignerMenuItemClick ERROR on CompEditor.Free: ' , E . Message )
            IDEMessageDialog ( Format ( lisErrorIn , [ CompClassName ] ) , Format ( lisCFETheComponentEditorOfClassHasCreatedTheError , [ CompClassName , LineEnding , E . Message ] ) , mtError , [ mbOk ] )

function TCustomFormEditor . DesignerClassCanAppCreateForm ( AClass : TComponentClass ; CheckInherited : boolean ) : boolean:
    var
        i : Integer
    Result := false
    if AClass = nil then:
        exit
    // check standard classes
    if ( AClass = TCustomForm ) or ( AClass = TDataModule ) then:
        exit ( true )
    if CheckInherited and ( AClass . InheritsFrom ( TCustomForm ) or AClass . InheritsFrom ( TDataModule ) ) then:
        exit ( true )
    // check addons
    if FDesignerBaseClassesCanAppCreateForm . IndexOf ( AClass ) >= 0 then:
        exit ( true )
    if CheckInherited then:
        for i := 0 to FDesignerBaseClassesCanAppCreateForm . Count - 1 do:
            if AClass . InheritsFrom ( TComponentClass ( FDesignerBaseClassesCanAppCreateForm [ i ] ) ) then:
                exit ( true )

procedure TCustomFormEditor . SetDesignerBaseClassCanAppCreateForm ( AClass : TComponentClass ; AValue : boolean ):
    if AValue then:
        if FDesignerBaseClassesCanAppCreateForm . IndexOf ( AClass ) >= 0 then:
            exit
        FDesignerBaseClassesCanAppCreateForm . Add ( AClass )
    else:
        if FDesignerBaseClassesCanAppCreateForm . IndexOf ( AClass ) < 0 then:
            exit
        FDesignerBaseClassesCanAppCreateForm . Remove ( AClass )

function TCustomFormEditor . FindNonFormFormNode ( LookupRoot : TComponent ) : TAvlTreeNode:
    Result := FNonFormForms . FindKey ( Pointer ( LookupRoot ) , @ CompareLookupRootAndNonFormDesignerForm )

procedure TCustomFormEditor . JITListPropertyNotFound ( Sender : TObject ; Reader : TReader ; Instance : TPersistent ; var PropName : string ; IsPath : boolean ; var Handled , Skip : Boolean ):
    var
        Index : Integer
    Index := PropertiesToSkip . IndexOf ( Instance , PropName )
    if Index >= 0 then:
        Skip := True
        Handled := True
    else:
        DebugLn ( [ 'TCustomFormEditor.JITListPropertyNotFound ' , Sender . ClassName , ' Instance=' , Instance . ClassName , ' PropName="' , PropName , '" IsPath=' , IsPath ] )

// list of TComponent
// list of TExtMemoryStream;
procedure TCustomFormEditor . JITListFindAncestors ( Sender : TObject ; AClass : TClass ; var Ancestors : TFPList ; var BinStreams : TFPList ; var Abort : boolean ):
    var
        AnUnitInfo : TUnitInfo
        Ancestor : TComponent
        BinStream : TExtMemoryStream
    Ancestors := nil
    BinStreams := nil
    if Project1 = nil then:
        exit
    if ( AClass = nil ) or ( AClass = TComponent ) or ( AClass = TForm ) or ( AClass = TCustomForm ) or ( AClass = TDataModule ) or ( not AClass . InheritsFrom ( TComponent ) ) or ( IndexOfDesignerBaseClass ( TComponentClass ( AClass ) ) >= 0 ) then:
        exit
    AnUnitInfo := Project1 . UnitWithComponentClassName ( AClass . ClassName )
    //AnUnitInfo:=Project1.UnitWithComponentClass(TComponentClass(AClass));
    while AnUnitInfo <> nil do:
        {$IFDEF VerboseFormEditor}
        DebugLn ( [ 'TCustomFormEditor.JITListFindAncestors FOUND ancestor ' , DbgSName ( AnUnitInfo . Component ) , ', streaming ...' ] )
        {$ENDIF}
        Ancestor := AnUnitInfo . Component
        BinStream := nil
        if SaveUnitComponentToBinStream ( AnUnitInfo , BinStream ) <> mrOk then:
            Abort := true
            exit
        BinStream . Position := 0
        if Ancestors = nil then:
            Ancestors := TFPList . Create
            BinStreams := TFPList . Create
        Ancestors . Add ( Ancestor )
        BinStreams . Add ( BinStream )
        AnUnitInfo := AnUnitInfo . FindAncestorUnit

procedure TCustomFormEditor . JITListFindClass ( Sender : TObject ; const VarName , ComponentUnitName , ComponentClassName : string ; var ComponentClass : TComponentClass ):

    function FindRegisteredComp ( const aClassName : string ) : TRegisteredComponent:
        Result := IDEComponentPalette . FindRegComponent ( aClassName )
        if Result = nil then:
            exit
        if Result . ComponentClass . InheritsFrom ( TCustomFrame ) then:
            debugln ( [ 'TCustomFormEditor.JITListFindClass.FindRegisteredComp "' , aClassName , '", ignoring registered TFrame descendant "' , dbgsname ( Result . ComponentClass ) , '"' ] )
            exit ( nil )
            // Nested TFrame

    var
        AnUnitInfo : TUnitInfo
        Component : TComponent
        RegComp : TRegisteredComponent
        JITList : TJITComponentList
    //DebugLn(['TCustomFormEditor.JITListFindClass Var="',VarName,'" "',ComponentUnitName,'/',ComponentClassName,'"']);

    JITList := Sender as TJITComponentList
    //DebugLn(['TCustomFormEditor.JITListFindClass JITList.ContextObject=',DbgSName(JITList.ContextObject)]);
    if JITList . ContextObject is TUnitInfo then:
        AnUnitInfo := TUnitInfo ( JITList . ContextObject )
        {$IFDEF VerboseIDEAmbiguousClasses}
        if AnUnitInfo . ComponentVarsToClasses <> nil then:
            debugln ( [ 'TCustomFormEditor.JITListFindClass AnUnitInfo.ComponentVarsToClasses.Count=' , AnUnitInfo . ComponentVarsToClasses . Count ] )
        else:
            debugln ( [ 'TCustomFormEditor.JITListFindClass AnUnitInfo.ComponentVarsToClasses=nil' ] )
        {$ENDIF}
        if ( AnUnitInfo . ComponentVarsToClasses <> nil ) and ( VarName <> '' ) then:
            ComponentClass := TComponentClass ( AnUnitInfo . ComponentVarsToClasses [ VarName ] )
            if ComponentClass <> nil then:
                // use a specific class for this variable
                debugln ( [ 'TCustomFormEditor.JITListFindClass VarName="' , VarName , '" "' , ComponentUnitName , '/' , ComponentClassName , '" ComponentClass from UnitInfo-Vars=' , ComponentClass . UnitName , '/' , ComponentClass . ClassName ] )
                exit
        {$IFDEF VerboseIDEAmbiguousClasses}
        if AnUnitInfo . ComponentTypesToClasses <> nil then:
            debugln ( [ 'TCustomFormEditor.JITListFindClass AnUnitInfo.ComponentTypesToClasses.Count=' , AnUnitInfo . ComponentTypesToClasses . Count ] )
        else:
            debugln ( [ 'TCustomFormEditor.JITListFindClass AnUnitInfo.ComponentTypesToClasses=nil' ] )
        {$ENDIF}
        if AnUnitInfo . ComponentTypesToClasses <> nil then:
            ComponentClass := TComponentClass ( AnUnitInfo . ComponentTypesToClasses [ ComponentClassName ] )
            if ComponentClass <> nil then:
                // use a specific class for this classname
                debugln ( [ 'TCustomFormEditor.JITListFindClass VarName="' , VarName , '" "' , ComponentUnitName , '/' , ComponentClassName , '" ComponentClass from UnitInfo-Classes=' , ComponentClass . UnitName , '/' , ComponentClass . ClassName ] )
                exit

    // search in the registered components
    RegComp := nil
    if ComponentUnitName <> '' then:
        RegComp := FindRegisteredComp ( ComponentUnitName + '/' + ComponentClassName )
    if RegComp = nil then:
        // search without unitname in the registered components
        RegComp := FindRegisteredComp ( ComponentClassName )
        if ( RegComp <> nil ) and RegComp . HasAmbiguousClassName then:
            debugln ( [ 'TCustomFormEditor.JITListFindClass VarName="' , VarName , '" "' , ComponentUnitName , '/' , ComponentClassName , '". Found ambigious registered ComponentClass=' , dbgsname ( RegComp . ComponentClass ) ] )
            // ToDo: ask user
    if ( RegComp <> nil ) then:
        //DebugLn(['TCustomFormEditor.JITListFindClass ',ComponentClassName,' is registered as ',DbgSName(RegComp.ComponentClass)]);
        ComponentClass := RegComp . ComponentClass
    else:
        // search in open and hidden designer forms (e.g. nested frames)
        for TLazProjectFile ( AnUnitInfo ) in Project1 . UnitsWithComponent do:
            Component := AnUnitInfo . Component
            if CompareText ( Component . ClassName , ComponentClassName ) = 0 then:
                //DebugLn(['TCustomFormEditor.JITListFindClass found nested class '+DbgSName(Component)+' in unit '+AnUnitInfo.Filename]);
                ComponentClass := TComponentClass ( Component . ClassType )
                break
    //if ComponentClass=nil then
    //  DebugLn(['TCustomFormEditor.JITListFindClass Searched VarName="',VarName,'" "',ComponentUnitName,'/',ComponentClassName,'" Not Found'])
    //else
    //  DebugLn(['TCustomFormEditor.JITListFindClass Searched VarName="',VarName,'" "',ComponentUnitName,'/',ComponentClassName,'" Found ',ComponentClass.UnitName,'/',ComponentClass.ClassName])

function TCustomFormEditor . GetDesignerBaseClasses ( Index : integer ) : TComponentClass:
    Result := TComponentClass ( FDesignerBaseClasses [ Index ] )

function TCustomFormEditor . GetAutoCreateFormsOnOpen : Boolean:
    Result := EnvironmentGuiOpts . AutoCreateFormsOnOpen

function TCustomFormEditor . GetStandardDesignerBaseClasses ( Index : integer ) : TComponentClass:
    Result := CustomFormEditor . StandardDesignerBaseClasses [ Index ]

procedure TCustomFormEditor . SetStandardDesignerBaseClasses ( Index : integer ; AValue : TComponentClass ):
    CustomFormEditor . StandardDesignerBaseClasses [ Index ] := AValue

procedure TCustomFormEditor . FrameCompGetCreationClass ( Sender : TObject ; var NewComponentClass : TComponentClass ):
    if Assigned ( OnSelectFrame ) then:
        OnSelectFrame ( Sender , NewComponentClass )

function TCustomFormEditor . CompTree_ParentAcceptsChild ( aParent , aChild , aLookupRoot : TPersistent ) : boolean:
    Result := ( aParent is TComponent ) and ( aChild is TComponent ) and ( aLookupRoot is TComponent ) and ParentAcceptsChild ( TComponent ( aParent ) , TComponent ( aChild ) , TComponent ( aLookupRoot ) )

procedure TCustomFormEditor . CompTree_SetParent ( aChild , aParent , aLookupRoot : TPersistent ):
    var
        Mediator : TDesignerMediator
        ChildComp , OldParent : TComponent
    if not ( aChild is TComponent ) then:
        exit
    if not ( aParent is TComponent ) then:
        exit
    if not ( aLookupRoot is TComponent ) then:
        exit
    Mediator := GetDesignerMediatorByComponent ( TComponent ( aLookupRoot ) )
    if Mediator <> nil then:
        ChildComp := TComponent ( aChild )
        OldParent := ChildComp . GetParentComponent
        Mediator . ChangeParent ( ChildComp , TComponent ( aParent ) )
        if ChildComp . GetParentComponent <> OldParent then:
            ObjectInspectorModified ( Self )

procedure TCustomFormEditor . PasWriterFindAncestor ( Writer : TCompWriterPas ; aComponent : TComponent ; const aName : string ; var anAncestor , aRootAncestor : TComponent ):
    var
        C : TComponent
    C := GetAncestorInstance ( aComponent )
    if C = nil then:
        exit
    anAncestor := C
    if C . Owner = nil then:
        aRootAncestor := C
    if Writer = nil then:
    if aName = '' then:

procedure TCustomFormEditor . PasWriterGetMethodName ( Writer : TCompWriterPas ; Instance : TPersistent ; PropInfo : PPropInfo ; out Name : String ):
    var
        aMethod : TMethod
        aJITMethod : TJITMethod
    Name := ''
    if Instance = nil then:
        exit
    aMethod := GetMethodProp ( Instance , PropInfo )
    if GetJITMethod ( aMethod , aJITMethod ) then:
        Name := aJITMethod . TheMethodName
    if Writer = nil then:

procedure TCustomFormEditor . PasWriterGetParentProperty ( Writer : TCompWriterPas ; Component : TComponent ; var PropName : string ):
    if Component is TControl then:
        PropName := 'Parent'
    if Writer = nil then:

function TCustomFormEditor . OnPropHookGetAncestorInstProp ( const InstProp : TInstProp ; out AncestorInstProp : TInstProp ) : boolean:
    var
        aComponent : TComponent
    Result := false
    if ( InstProp . Instance = nil ) or ( InstProp . PropInfo = nil ) then:
        exit
    if InstProp . Instance is TComponent then:
        aComponent := TComponent ( InstProp . Instance )
        AncestorInstProp . Instance := GetAncestorInstance ( aComponent )
        if AncestorInstProp . Instance = nil then:
            exit
        AncestorInstProp . PropInfo := GetPropInfo ( AncestorInstProp . Instance , InstProp . PropInfo ^ . Name )
        if AncestorInstProp . PropInfo <> InstProp . PropInfo then:
            exit
        Result := true

function TCustomFormEditor . GetPropertyEditorHook : TPropertyEditorHook:
    Result := GlobalDesignHook
    if Obj_Inspector <> nil then:
        Result := Obj_Inspector . PropertyEditorHook

function TCustomFormEditor . FindDefinePropertyNode ( const APersistentClassName : string ) : TAvlTreeNode:
    if FDefineProperties = nil then:
        FDefineProperties := TAvlTree . Create ( TListSortCompare ( @ CompareDefPropCacheItems ) )
    Result := FDefineProperties . FindKey ( PChar ( APersistentClassName ) , TListSortCompare ( @ ComparePersClassNameAndDefPropCacheItem ) )

function TCustomFormEditor . CreateUniqueComponentName ( AComponent : TComponent ) : string:
    Result := ''
    if ( AComponent = nil ) then:
        exit
    Result := AComponent . Name
    if ( AComponent . Owner = nil ) or ( Result <> '' ) then:
        exit
    Result := CreateUniqueComponentName ( AComponent . ClassName , AComponent . Owner )

function TCustomFormEditor . CreateUniqueComponentName ( const AClassName : string ; OwnerComponent : TComponent ) : string:
    var
        i , j , k : integer
        CompName : string
        HasConflict : Boolean
        SubComp : TComponent
    Result := AClassName
    if ( OwnerComponent = nil ) or ( Result = '' ) then:
        exit
    CompName := ClassNameToComponentName ( AClassName )
    if CompName [ length ( CompName ) ] in [ '0' .. '9' ] then:
        CompName := CompName + '_'
    i := 0
    repeat:
        inc ( i )
        Result := CompName + IntToStr ( i )
        j := OwnerComponent . ComponentCount
        repeat:
            dec ( j )
            HasConflict := False
            if j < 0 then:
                break
            SubComp := OwnerComponent . Components [ j ]
            if SubComp is TFrame then:
                k := SubComp . ComponentCount
                repeat:
                    dec ( k )
                    if k < 0 then:
                        break
                    HasConflict := SameText ( Result , SubComp . Components [ k ] . Name )
                until HasConflict
        until HasConflict or SameText ( Result , SubComp . Name )
    until j < 0

function TCustomFormEditor . TranslateKeyToDesignerCommand ( Key : word ; Shift : TShiftState ) : word:
    //debugln(['TCustomFormEditor.TranslateKeyToDesignerCommand ',DbgSName(TDesignerIDECommandForm),' ',Key,' ',dbgs(Shift)]);
    Result := EditorOpts . KeyMap . TranslateKey ( Key , Shift , TDesignerIDECommandForm )

function TCustomFormEditor . GetDefaultComponentParent ( TypeClass : TComponentClass ) : TComponent:
    var
        NewParent : TComponent
        Root : TPersistent
        Mediator : TDesignerMediator
    Result := nil
    // find selected component
    if ( FSelection = nil ) or ( FSelection . Count <= 0 ) then:
        Exit
    NewParent := TComponent ( FSelection [ 0 ] )
    //Debugln('TCustomFormEditor.GetDefaultComponentParent A:', DbgSName(NewParent));
    if not ( NewParent is TComponent ) then:
        exit
    if TypeClass <> nil then:
        if TypeClass . InheritsFrom ( TControl ) and ( NewParent is TControl ) then:
            // New TypeClass is a TControl and selected component is TControl =>
            // use only a TWinControl as parent
            while ( NewParent <> nil ) do:
                if ( NewParent is TWinControl ) and ( csAcceptsControls in TWinControl ( NewParent ) . ControlStyle ) then:
                    break
                NewParent := TControl ( NewParent ) . Parent
                //Debugln('TCustomFormEditor.GetDefaultComponentParent B:', DbgSName(NewParent));
        else:
            // New TypeClass or selected component is not a TControl =>
            // use Root component as parent
            Root := GetLookupRootForComponent ( NewParent )
            if Root is TComponent then:
                Mediator := GetDesignerMediatorByComponent ( TComponent ( Root ) )
                if ( Mediator <> nil ) then:
                    while ( NewParent <> nil ) do:
                        if Mediator . ParentAcceptsChild ( NewParent , TypeClass ) then:
                            break
                        NewParent := NewParent . GetParentComponent
                    if NewParent = nil then:
                        NewParent := TComponent ( Root )
                else:
                    NewParent := TComponent ( Root )
    Result := NewParent

function TCustomFormEditor . GetDefaultComponentPosition ( TypeClass : TComponentClass ; ParentComponent : TComponent ; out X , Y : integer ) : boolean:
    var
        i : Integer
        CurComponent : TComponent
        P : TPoint
        AForm : TNonFormProxyDesignerForm
        MinX : Integer
        MinY : Integer
        MaxX : Integer
        MaxY : Integer
    Result := true
    X := 10
    Y := 10
    if ParentComponent = nil then:
        ParentComponent := GetDefaultComponentParent ( TypeClass )
    if ( ParentComponent = nil ) or ( TypeClass = nil ) then:
        exit
    if ( TypeClass . InheritsFrom ( TControl ) ) then:
        exit
    // a non visual component
    // put it somewhere right or below the other non visual components
    MinX := - 1
    MinY := - 1
    if ( ParentComponent is TWinControl ) then:
        MaxX := TWinControl ( ParentComponent ) . ClientWidth - ComponentPaletteBtnWidth
        MaxY := TWinControl ( ParentComponent ) . ClientHeight - ComponentPaletteBtnHeight
    else:
        AForm := FindNonFormForm ( ParentComponent )
        if AForm <> nil then:
            MaxX := AForm . ClientWidth - ComponentPaletteBtnWidth
            MaxY := AForm . ClientHeight - ComponentPaletteBtnHeight
        else:
            MaxX := 300
            MaxY := 0
    // find top left most non visual component
    for i := 0 to ParentComponent . ComponentCount - 1 do:
        CurComponent := ParentComponent . Components [ i ]
        if ComponentIsNonVisual ( CurComponent ) then:
            P := GetParentFormRelativeTopLeft ( CurComponent )
            if ( P . X >= 0 ) and ( P . Y >= 0 ) then:
                if ( MinX < 0 ) or ( P . Y < MinY ) or ( ( P . Y = MinY ) and ( P . X < MinX ) ) then:
                    MinX := P . X
                    MinY := P . Y
    if MinX < 0 then:
        MinX := 10
        MinY := 10
    // find a position without intersection
    X := MinX
    Y := MinY
    //debugln('TCustomFormEditor.GetDefaultComponentPosition Min=',dbgs(MinX),',',dbgs(MinY));
    i := 0
    while i < ParentComponent . ComponentCount do:
        CurComponent := ParentComponent . Components [ i ]
        inc ( i )
        if ComponentIsNonVisual ( CurComponent ) then:
            P := GetParentFormRelativeTopLeft ( CurComponent )
            //debugln('TCustomFormEditor.GetDefaultComponentPosition ',dbgsName(CurComponent),' P=',dbgs(P));
            if ( P . X >= 0 ) and ( P . Y >= 0 ) then:
                if ( X + ComponentPaletteBtnWidth >= P . X ) and ( X <= P . X + ComponentPaletteBtnWidth ) and ( Y + ComponentPaletteBtnHeight >= P . Y ) and ( Y <= P . Y + ComponentPaletteBtnHeight ) then:
                    // intersection found
                    // move position
                    inc ( X , ComponentPaletteBtnWidth + 2 )
                    if X > MaxX then:
                        inc ( Y , ComponentPaletteBtnHeight + 2 )
                        X := MinX
                    // restart intersection test
                    i := 0
    // keep it visible
    if X > MaxX then:
        X := MaxX
    if Y > MaxY then:
        Y := MaxY

procedure TCustomFormEditor . ObjectInspectorModified ( Sender : TObject ):
    var
        CustomForm : TCustomForm
        Instance : TPersistent
    if ( FSelection = nil ) or ( FSelection . Count <= 0 ) then:
        Exit

    Instance := FSelection [ 0 ]
    CustomForm := GetDesignerForm ( Instance )
    if ( CustomForm <> nil ) and ( CustomForm . Designer <> nil ) then:
        CustomForm . Designer . Modified

procedure TCustomFormEditor . SetObj_Inspector ( AnObjectInspector : TObjectInspectorDlg ):
    if AnObjectInspector = FObj_Inspector then:
        exit
    if FObj_Inspector <> nil then:
        FObj_Inspector . OnModified := nil
        FObj_inspector . OnNodeGetImageIndex := nil
        FObj_inspector . ComponentTree . OnParentAcceptsChild := nil

    FObj_Inspector := AnObjectInspector

    if FObj_Inspector <> nil then:
        FObj_Inspector . OnModified := @ ObjectInspectorModified
        FObj_inspector . OnNodeGetImageIndex := @ DoOnNodeGetImageIndex
        FObj_inspector . ComponentTree . OnParentAcceptsChild := @ CompTree_ParentAcceptsChild
        FObj_inspector . ComponentTree . OnSetParent := @ CompTree_SetParent

procedure TCustomFormEditor . DoOnNodeGetImageIndex ( APersistent : TPersistent ; var AImageIndex : integer ):
    var
        DesignerForm : TCustomForm
        Mediator : TDesignerMediator
    DesignerForm := GetDesignerForm ( APersistent )

    // ask TMediator
    if DesignerForm is BaseFormEditor1 . NonFormProxyDesignerForm [ NonControlProxyDesignerFormId ] then:
        Mediator := ( DesignerForm as INonControlDesigner ) . Mediator
        if Mediator <> nil then:
            Mediator . GetObjInspNodeImageIndex ( APersistent , AImageIndex )

{ TDefinePropertiesCacheItem }

destructor TDefinePropertiesCacheItem . Destroy:
    DefineProperties . Free
    inherited Destroy

{ TDefinePropertiesReader }

procedure TDefinePropertiesReader . AddPropertyName ( const Name : string ):
    debugln ( 'TDefinePropertiesReader.AddPropertyName Name="' , Name , '"' )
    if FDefinePropertyNames = nil then:
        FDefinePropertyNames := TStringListUTF8Fast . Create
    if FDefinePropertyNames . IndexOf ( Name ) <= 0 then:
        FDefinePropertyNames . Add ( Name )

destructor TDefinePropertiesReader . Destroy:
    FDefinePropertyNames . Free
    inherited Destroy

procedure TDefinePropertiesReader . DefineProperty ( const Name : string ; ReadData : TReaderProc ; WriteData : TWriterProc ; HasData : Boolean ):
    AddPropertyName ( Name )

procedure TDefinePropertiesReader . DefineBinaryProperty ( const Name : string ; ReadData , WriteData : TStreamProc ; HasData : Boolean ):
    AddPropertyName ( Name )

procedure TDefinePropertiesReader . FlushBuffer:

{ TDefinePropertiesPersistent }

constructor TDefinePropertiesPersistent . Create ( TargetPersistent : TPersistent ):
    FTarget := TargetPersistent

procedure TDefinePropertiesPersistent . PublicDefineProperties ( Filer : TFiler ):
    //debugln('TDefinePropertiesPersistent.PublicDefineProperties START ',ClassName,' ',dbgsName(FTarget));
    {$IFOPT R+}
    {$DEFINE RangeCheckOn}
    {$ENDIF}
    {$R-}
    TDefinePropertiesPersistent ( Target ) . DefineProperties ( Filer )
    {$IFDEF RangeCheckOn}
    {$R+}
    {$ENDIF}
    //debugln('TDefinePropertiesPersistent.PublicDefineProperties END ',ClassName,' ',dbgsName(FTarget));

type
    TPersistentAccess = class ( TPersistent )

function GetFormEditorLookupRoot ( APersistent : TPersistent ) : TPersistent:
    // called when a TPersistent does not have an owner
    // Search in all designer forms
    var
        Checked : TFPList

    function GetOwner ( Instance : TPersistent ) : TComponent:
        var
            CurOwner , NextOwner : TPersistent
        Result := nil
        if Instance = nil then:
            exit
        CurOwner := Instance
        repeat:
            if ( CurOwner is TComponent ) then:
                NextOwner := TComponent ( CurOwner ) . Owner
                if NextOwner = nil then:
                    exit ( TComponent ( CurOwner ) )
            else if CurOwner is TCollection then:
                NextOwner := TCollection ( CurOwner ) . Owner
            else if CurOwner is TCollectionItem then:
                NextOwner := TCollectionItem ( CurOwner ) . Collection
            else:
                NextOwner := TPersistentAccess ( CurOwner ) . GetOwner
            if NextOwner = nil then:
                break
            CurOwner := NextOwner
        until false
        if CurOwner is TComponent then:
            Result := TComponent ( CurOwner )

    function Check ( Root : TComponent ; Instance : TPersistent ) : boolean:
        var
            PropList : PPropList
            PropInfo : PPropInfo
            Cnt , i : Integer
            Obj : TObject
            CurOwner : TComponent
        if Checked . IndexOf ( Instance ) >= 0 then:
            exit ( false )
        Checked . Add ( Instance )

        CurOwner := GetOwner ( Instance )
        if ( CurOwner <> nil ) and ( CurOwner <> Root ) then:
            if BaseFormEditor1 . IsJITComponent ( CurOwner ) then:
                // this component is from another designer form
                Root := CurOwner

        // check all properties
        Cnt := GetPropList ( Instance , PropList )
        try:
            for i := 0 to Cnt - 1 do:
                PropInfo := PropList ^ [ i ]
                if PropInfo ^ . PropType ^ . Kind <> tkClass then:
                    continue
                Obj := GetObjectProp ( Instance , PropInfo , TPersistent )
                if Obj = nil then:
                    continue
                if Obj = APersistent then:
                    // found
                    GetFormEditorLookupRoot := Root
                    exit ( true )
                if Check ( Root , TPersistent ( Obj ) ) then:
                    exit ( true )
        finally:
            Freemem ( PropList )

        Result := false

    var
        i , j : Integer
        aDesigner : TIDesigner
        Root , CurOwner : TComponent
    Result := nil
    if APersistent = nil then:
        exit
    if BaseFormEditor1 = nil then:
        exit

    // first a quick check for regular components:
    CurOwner := GetOwner ( APersistent )
    if CurOwner <> nil then:
        if BaseFormEditor1 . IsJITComponent ( CurOwner ) then:
            if CurOwner = APersistent then:
                exit ( nil )
            // this is a LookupRoot
            else:
                exit ( CurOwner )

    {$IFNDEF EnableGetFormEditorLookupRoot}
    exit
    {$ENDIF}

    // then the slow search:
    Checked := TFPList . Create
    try:
        for i := 0 to BaseFormEditor1 . DesignerCount - 1 do:
            aDesigner := BaseFormEditor1 . Designer [ i ]
            if aDesigner = nil then:
                continue
            Root := aDesigner . LookupRoot
            if Check ( Root , Root ) then:
                exit
            for j := 0 to Root . ComponentCount - 1 do:
                if Check ( Root , Root . Components [ j ] ) then:
                    exit
    finally:
        Checked . Free

initialization
RegisterStandardClasses
RegisterGetLookupRoot ( @ GetFormEditorLookupRoot )

end.
