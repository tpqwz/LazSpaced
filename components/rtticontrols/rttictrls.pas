{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
   Provides LCL controls that access properties of TPersistent objects via RTTI
   - the FreePascal Run Time Type Information.
   Every published property can be edited in the Object Inspector. There you
   have a TOIPropertyGrid working with TEdit, TComboBox and TButton.
   These controls extends the possibilities to edit single properties and the
   developer can choose how to represent the property.

  ToDo:
    - ploReadOnly
}
unit RTTICtrls

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
uses Classes , SysUtils , TypInfo , LCLType , LCLIntf , Forms , Controls , Graphics , MaskEdit , Calendar , Spin , Dialogs , CheckLst , ComCtrls , StdCtrls , Buttons , ExtCtrls , LazUtilities , GraphPropEdits , PropEdits

type
    { TAliasStrings }
    { Maps strings to alias strings.
    Some RTTI controls uses this to map RTTI values to shown values.
    Eventually accelerate search for Names and Values }

    TAliasStrings = class ( TStringList ):
        public
        function IndexOfValue ( const AValue : string ) : integer; virtual;
        function ValueAt ( Index : integer ) : string; virtual;
        function ValueToAlias ( const AValue : string ) : string; virtual;
        function AliasToValue ( const Alias : string ) : string; virtual;

    { TPropertyLinkNotifier }

    TCustomPropertyLink = class

    TPropertyLinkNotifier = class ( TComponent ):
        private
        FLink : TCustomPropertyLink
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( TheLink : TCustomPropertyLink ); reintroduce;
        property Link : TCustomPropertyLink read FLink

    { TCustomPropertyLink
    The connection between an RTTI control and a property editor }

    // auto save on EditingDone
    //ToDo: ploDisableOnNil // disable control, if link not connected
    //ToDo: ploReadOnly
    TPropertyLinkOption = ( ploReadOnIdle , ploAutoSave )
    TPropertyLinkOptions = set of TPropertyLinkOption

const
    DefaultLinkOptions = [ ploReadOnIdle , ploAutoSave ]

type

    TTestEditing = function ( Sender : TObject ) : boolean of object
    TBeforeWriteProperty = procedure ( Sender : TObject ; var AllowWrite : boolean ) of object

    { TCustomPropertyLink }

    TCustomPropertyLink = class ( TPersistent ):
        private
        FAliasValues : TAliasStrings
        FCollectedValues : TStrings
        FCollectValues : boolean
        FEditor : TPropertyEditor
        FFilter : TTypeKinds
        FHook : TPropertyEditorHook
        FIdleHandlerConnected : boolean
        FLinkNotifier : TPropertyLinkNotifier
        FOnAfterWrite : TNotifyEvent
        FOnBeforeWrite : TBeforeWriteProperty
        FOnEditorChanged : TNotifyEvent
        FOnLoadFromProperty : TNotifyEvent
        FOnSaveToProperty : TNotifyEvent
        FOnTestEditing : TTestEditing
        FOnTestEditor : TPropertyEditorFilterFunc
        FOptions : TPropertyLinkOptions
        FOwner : TComponent
        FPropertyLoaded : boolean
        FSaveEnabled : boolean
        FTIElementName : string
        FTIObject : TPersistent
        FTIPropertyName : string
        procedure SetCollectValues ( const AValue : boolean )
        procedure SetEditor ( const AValue : TPropertyEditor )
        procedure SetFilter ( const AValue : TTypeKinds )
        procedure SetOptions ( const NewOptions : TPropertyLinkOptions )
        procedure SetTIElementName ( const AValue : string )
        procedure SetTIObject ( const AValue : TPersistent )
        procedure SetTIPropertyName ( const AValue : string )
        protected
        function GetCanModify : boolean; virtual;
        procedure EditorChanged; virtual;
        procedure SetPropertyEditor ( APropertyEditor : TPropertyEditor ); virtual;
        function CheckPropInfo ( const APropInfo : PPropInfo ) : boolean; virtual;
        procedure CreateHook; virtual;
        procedure UpdateIdleHandler; virtual;
        procedure OnApplicationIdle ( Sender : TObject ; var Done : Boolean ); virtual;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); virtual;
        procedure GetEditorValues ( const NewValue : string ); virtual;
        public
        constructor Create
        constructor Create ( TheOwner : TComponent )
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        procedure SetObjectAndProperty ( NewPersistent : TPersistent ; const NewPropertyName : string )
        procedure SetObjectAndProperty ( NewPersistent : TPersistent ; const NewPropertyName , NewElementName : string )
        procedure InvalidateEditor; virtual;
        procedure CreateEditor; virtual;
        procedure FetchValues; virtual;
        procedure LoadFromProperty; virtual;
        procedure SaveToProperty; virtual;
        procedure EditingDone; virtual;
        procedure SetAsText ( const NewText : string )
        function GetAsText : string
        procedure SetAsInt ( const NewInt : integer )
        function GetAsInt : integer
        function CheckBeforeWrite : boolean
        procedure CheckAfterWrite
        procedure DoError ( Writing : boolean ; E : Exception ); virtual;
        public
        // alias values
        procedure MapValues ( Values , AliasStrings : TStrings ; var MappedValues : TStrings ; UseAllExistingAlias , AddValuesWithoutAlias , IfNoValuesAvailableAddAllAlias : boolean )
        procedure MapCollectedValues ( AliasStrings : TStrings ; var MappedValues : TStrings ; UseAllExistingAlias , AddValuesWithoutAlias , IfNoValuesAvailableAddAllAlias : boolean )
        procedure AssignCollectedAliasValuesTo ( DestList : TStrings ; KeepIfNoneCollected : boolean = true )
        function HasAliasValues : boolean
        procedure BuildEnumAliasValues ( AStringArray : PString )
        public
        // for Set property editors
        procedure AssignSetEnumsAliasTo ( DestList : TStrings )
        function GetSetElementValue ( const AliasName : string ) : boolean
        procedure SetSetElementValue ( const AliasName : string ; NewValue : boolean )
        function GetIndexOfSetElement ( const AliasName : string ) : integer
        function GetSetTypeData ( out CompData : PTypeInfo ; out TypeData : PTypeData ) : boolean
        public
        property AliasValues : TAliasStrings read FAliasValues
        property CanModify : boolean read GetCanModify
        property CollectedValues : TStrings read FCollectedValues write FCollectedValues
        property CollectValues : boolean read FCollectValues write SetCollectValues
        property Editor : TPropertyEditor read FEditor write SetEditor
        property Filter : TTypeKinds read FFilter write SetFilter default AllTypeKinds
        property Hook : TPropertyEditorHook read FHook
        property LinkNotifier : TPropertyLinkNotifier read FLinkNotifier
        property OnEditorChanged : TNotifyEvent read FOnEditorChanged write FOnEditorChanged
        property OnLoadFromProperty : TNotifyEvent read FOnLoadFromProperty write FOnLoadFromProperty
        // do not publish, it is used by the TTI controls
        property OnSaveToProperty : TNotifyEvent read FOnSaveToProperty write FOnSaveToProperty
        // do not publish, it is used by the TTI controls
        property OnBeforeWrite : TBeforeWriteProperty read FOnBeforeWrite write FOnBeforeWrite
        property OnAfterWrite : TNotifyEvent read FOnAfterWrite write FOnAfterWrite
        property OnTestEditing : TTestEditing read FOnTestEditing write FOnTestEditing
        property OnTestEditor : TPropertyEditorFilterFunc read FOnTestEditor write FOnTestEditor
        property Options : TPropertyLinkOptions read FOptions write SetOptions default DefaultLinkOptions
        property Owner : TComponent read FOwner
        property SaveEnabled : boolean read FSaveEnabled write FSaveEnabled
        property PropertyLoaded : boolean read FPropertyLoaded write FPropertyLoaded
        property TIObject : TPersistent read FTIObject write SetTIObject
        property TIPropertyName : string read FTIPropertyName write SetTIPropertyName
        property TIElementName : string read FTIElementName write SetTIElementName

    { TPropertyLink }

    TPropertyLink = class ( TCustomPropertyLink ):
        private
        procedure ReadAliasValuesData ( Reader : TReader )
        procedure WriteAliasValuesData ( Writer : TWriter )
        protected
        procedure DefineProperties ( Filer : TFiler ); override;
        published
        property AliasValues
        property OnBeforeWrite
        property OnAfterWrite
        property Options
        property TIObject
        property TIPropertyName
        property TIElementName

    { TPropertyLinkPropertyEditor }

    TPropertyLinkPropertyEditor = class ( TClassPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;

    { TTIObjectPropertyEditor }

    TTIObjectPropertyEditor = class ( TPersistentPropertyEditor ):

    { TPropertyNamePropertyEditor
    Property editor for TCustomPropertyLink.TIPropertyName, showing
    all compatible properties. }

    TPropertyNamePropertyEditor = class ( TStringPropertyEditor ):
        protected
        FPropEdits : TList
        // list of TPropertyEditor
        procedure GetCompatiblePropEdits ( Prop : TPropertyEditor )
        function TestEditor ( const Prop : TPropertyEditor ) : boolean
        public
        function GetAttributes : TPropertyAttributes; override;
        function GetEditLimit : Integer; override;
        procedure GetValues ( Proc : TGetStringProc ); override;

    { TTIElementNamePropertyEditor
    Property editor for TCustomPropertyLink.TIElementName, showing
    all elements. }

    TTIElementNamePropertyEditor = class ( TStringPropertyEditor ):
        protected
        FPropEdits : TList
        // list of TPropertyEditor for TIPropertyName
        FElementPropEdits : TList
        // list of TPropertyEditor for TIElementName
        procedure GetCompatiblePropEdits ( Prop : TPropertyEditor )
        procedure GetElementPropEdits ( Prop : TPropertyEditor )
        function TestEditor ( const Prop : TPropertyEditor ) : boolean
        public
        function GetAttributes : TPropertyAttributes; override;
        function GetEditLimit : Integer; override;
        procedure GetValues ( Proc : TGetStringProc ); override;

    { TAliasStringsPropEditorDlg }

    TAliasStringsPropEditorDlg = class ( TStringsPropEditorDlg ):
        GetDefaultValuesButton : TButton
        procedure GetDefaultValuesButtonClick ( Sender : TObject )
        protected
        FCollectedValues : TAliasStrings
        procedure AddValue ( const s : string ); virtual;
        public
        procedure AddButtons; override;

    { TPropLinkAliasPropertyEditor
    Property Editor for TCustomPropertyLink.AliasValues, providing a dialog
    to edit }

    TPropLinkAliasPropertyEditor = class ( TStringsPropertyEditor ):
        public
        function CreateDlg ( s : TStrings ) : TStringsPropEditorDlg; override;

    { TMultiPropertyLink
    A component to switch the TIObjects of multiple RTTI controls at once. }

    TMultiPropertyLink = class ( TComponent ):
        private
        FTIObject : TPersistent
        FMaintainGrandChilds : boolean
        FMaintainSiblings : boolean
        FOnSetTIObject : TNotifyEvent
        FParentControl : TWinControl
        FRootComponent : TComponent
        procedure SetTIObject ( const AValue : TPersistent )
        procedure SetMaintainGrandChilds ( const AValue : boolean )
        procedure SetMaintainSiblings ( const AValue : boolean )
        procedure SetParentControl ( const AValue : TWinControl )
        procedure SetRootComponent ( const AValue : TComponent )
        public
        constructor Create ( TheOwner : TComponent ); override;
        procedure SetLinks
        procedure SetLinksForChildControls ( AParent : TWinControl ; WithGrandChilds : boolean )
        procedure SetLinksForChildComponents ( AComponent : TComponent )
        procedure Loaded; override;
        published
        property TIObject : TPersistent read FTIObject write SetTIObject
        property OnSetTIObject : TNotifyEvent Read FOnSetTIObject Write FOnSetTIObject
        property ParentControl : TWinControl read FParentControl write SetParentControl
        property RootComponent : TComponent read FRootComponent write SetRootComponent
        property MaintainGrandChilds : boolean read FMaintainGrandChilds write SetMaintainGrandChilds
        property MaintainSiblings : boolean read FMaintainSiblings write SetMaintainSiblings default true

    { TTICustomEdit }

    TTICustomEdit = class ( TCustomEdit ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTIEdit }

    TTIEdit = class ( TTICustomEdit ):
        published
        property Action
        property Align
        property Anchors
        property AutoSize
        property BorderSpacing
        property Constraints
        property CharCase
        property DragMode
        property EchoMode
        property Enabled
        property Link
        property MaxLength
        property OnChange
        property OnChangeBounds
        property OnClick
        property OnEditingDone
        property OnEnter
        property OnExit
        Property OnKeyDown
        property OnKeyPress
        Property OnKeyUp
        Property OnMouseDown
        Property OnMouseMove
        property OnMouseUp
        property OnResize
        property ParentFont
        property ParentShowHint
        property PasswordChar
        property PopupMenu
        property ReadOnly
        property ShowHint
        property TabStop
        property TabOrder
        property Visible

    { TTICustomMaskEdit }

    TTICustomMaskEdit = class ( TCustomMaskEdit ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTIMaskEdit }

    TTIMaskEdit = class ( TTICustomMaskEdit ):
        published
        property Align
        property Anchors
        property AutoSize
        property BorderSpacing
        property CharCase
        property Color
        property Constraints
        property DragCursor
        property DragKind
        property DragMode
        property Enabled
        property EditMask
        property Font
        property Link
        property MaxLength
        property ParentColor
        property ParentFont
        property ParentShowHint
        property PasswordChar
        property PopupMenu
        property ReadOnly
        property ShowHint
        property TabOrder
        property TabStop
        property Visible
        property OnChange
        property OnClick
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnEditingDone
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnStartDrag

    { TTICustomComboBox }

    TTICustomComboBox = class ( TCustomComboBox ):
        private
        FHistoryCaseSensitive : boolean
        FLink : TPropertyLink
        FMaxHistoryCount : integer
        procedure SetLink ( const AValue : TPropertyLink )
        procedure SetMaxHistoryCount ( const AValue : integer )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        procedure LinkEditorChanged ( Sender : TObject ); virtual;
        function LinkTestEditing ( Sender : TObject ) : boolean
        procedure GetItems; override;
        procedure DrawItem ( Index : Integer ; ARect : TRect ; State : TOwnerDrawState ); override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink
        property MaxHistoryCount : integer read FMaxHistoryCount write SetMaxHistoryCount
        // set this to a value > 0 to enable history
        property HistoryCaseSensitive : boolean read FHistoryCaseSensitive write FHistoryCaseSensitive

    { TTIComboBox }

    TTIComboBox = class ( TTICustomComboBox ):
        public
        property ItemIndex
        published
        property Align
        property Anchors
        property ArrowKeysTraverseList
        property AutoComplete
        property AutoCompleteText
        property AutoDropDown
        property BorderSpacing
        property DropDownCount
        property Enabled
        property Font
        property HistoryCaseSensitive
        property Link
        property MaxHistoryCount
        property MaxLength
        property OnChange
        property OnChangeBounds
        property OnClick
        property OnCloseUp
        property OnDrawItem
        property OnDropDown
        property OnEditingDone
        property OnEnter
        property OnExit
        property OnGetItems
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnSelect
        property ParentFont
        property ParentShowHint
        property ShowHint
        property Sorted
        property Style
        property TabOrder
        property TabStop
        property Visible

    { TTICustomRadioGroup }

    TTICustomRadioGroup = class ( TCustomRadioGroup ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        procedure LinkEditorChanged ( Sender : TObject ); virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTIRadioGroup }

    TTIRadioGroup = class ( TTICustomRadioGroup ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property Caption
        property ChildSizing
        property Color
        property ColumnLayout
        property Columns
        property Constraints
        property Enabled
        property ItemIndex
        property Link
        property OnChangeBounds
        property OnClick
        property OnDblClick
        property OnEditingDone
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property ParentColor
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property Visible

    { TTICustomCheckGroup }

    TTICustomCheckGroup = class ( TCustomCheckGroup ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        procedure LinkEditorChanged ( Sender : TObject ); virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTICheckGroup }

    TTICheckGroup = class ( TTICustomCheckGroup ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property Caption
        property Color
        property ColumnLayout
        property Columns
        property Constraints
        property Enabled
        property Items
        property Link
        property OnChangeBounds
        property OnClick
        property OnDblClick
        property OnEditingDone
        property OnEnter
        property OnExit
        property OnItemClick
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property ParentColor
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property Visible

    { TTICustomCheckListBox }

    TTICustomCheckListBox = class ( TCustomCheckListBox ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        procedure LinkEditorChanged ( Sender : TObject ); virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTICheckListBox }

    TTICheckListBox = class ( TTICustomCheckListBox ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property BorderStyle
        property Constraints
        property ExtendedSelect
        property Items
        property ItemHeight
        property Link
        property MultiSelect
        property OnClick
        property OnDblClick
        property OnDrawItem
        property OnEditingDone
        property OnEnter
        property OnExit
        property OnKeyPress
        property OnKeyDown
        property OnKeyUp
        property OnMouseMove
        property OnMouseDown
        property OnMouseUp
        property OnResize
        property ParentShowHint
        property ShowHint
        property Sorted
        property Style
        property TabOrder
        property TabStop
        property TopIndex
        property Visible

    { TTICustomListBox }

    TTICustomListBox = class ( TCustomListBox ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        procedure LinkEditorChanged ( Sender : TObject ); virtual;
        procedure DrawItem ( Index : Integer ; ARect : TRect ; State : TOwnerDrawState ); override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTIListBox }

    TTIListBox = class ( TTICustomListBox ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property BorderStyle
        property ClickOnSelChange
        property Constraints
        property ExtendedSelect
        property Font
        property IntegralHeight
        property ItemHeight
        property MultiSelect
        property Link
        property OnChangeBounds
        property OnClick
        property OnDblClick
        property OnDrawItem
        property OnEditingDone
        property OnEnter
        property OnExit
        property OnKeyPress
        property OnKeyDown
        property OnKeyUp
        property OnMouseMove
        property OnMouseDown
        property OnMouseUp
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnResize
        property OnSelectionChange
        property ParentShowHint
        property ParentFont
        property PopupMenu
        property ShowHint
        property Sorted
        property Style
        property TabOrder
        property TabStop
        property TopIndex
        property Visible

    { TTICustomCheckBox }

    TTICustomCheckBox = class ( TCustomCheckBox ):
        private
        FLink : TPropertyLink
        FLinkValueFalse : string
        FLinkValueTrue : string
        FPropertyNameAsCaption : boolean
        procedure SetLink ( const AValue : TPropertyLink )
        procedure SetPropertyNameAsCaption ( const AValue : boolean )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        procedure LinkEditorChanged ( Sender : TObject ); virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property LinkValueTrue : string read FLinkValueTrue
        property LinkValueFalse : string read FLinkValueFalse
        property Link : TPropertyLink read FLink write SetLink
        property PropertyNameAsCaption : boolean read FPropertyNameAsCaption write SetPropertyNameAsCaption

    { TTICheckBox }

    TTICheckBox = class ( TTICustomCheckBox ):
        published
        property Action
        property Align
        property AllowGrayed
        property Anchors
        property AutoSize
        property BorderSpacing
        property Caption
        property Constraints
        property DragCursor
        property DragKind
        property DragMode
        property Enabled
        property Hint
        property Link
        property OnChange
        property OnChangeBounds
        property OnClick
        property OnDragDrop
        property OnDragOver
        property OnEditingDone
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property OnStartDrag
        property ParentShowHint
        property PopupMenu
        property PropertyNameAsCaption
        property ShowHint
        property State
        property TabOrder
        property TabStop
        property Visible

    { TTICustomButton }

    TTICustomButton = class ( TCustomButton ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        function LinkTestEditor ( const ATestEditor : TPropertyEditor ) : Boolean; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Click; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTIButton }

    TTIButton = class ( TTICustomButton ):
        published
        property Action
        property Align
        property Anchors
        property BorderSpacing
        property Cancel
        property Caption
        property Constraints
        property Default
        property Enabled
        property Font
        property Link
        property ModalResult
        property OnClick
        property OnEditingDone
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabOrder
        property TabStop
        property Visible

    { TTICustomLabel }

    TTICustomLabel = class ( TCustomLabel ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        function GetLabelText : string; override;
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTILabel }

    TTILabel = class ( TTICustomLabel ):
        published
        property Align
        property Alignment
        property Anchors
        property AutoSize
        property BorderSpacing
        property Color
        property Constraints
        property FocusControl
        property Font
        property Layout
        property Link
        property OnChangeBounds
        property OnClick
        property OnDblClick
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property ParentFont
        property ShowAccelChar
        property Visible
        property WordWrap

    { TTICustomGroupbox }

    TTICustomGroupbox = class ( TCustomGroupBox ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTIGroupBox }

    TTIGroupBox = class ( TTICustomGroupbox ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property ChildSizing
        property ClientHeight
        property ClientWidth
        property Color
        property Constraints
        property Enabled
        property Font
        property Link
        property OnChangeBounds
        property OnClick
        property OnDblClick
        property OnEditingDone
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property ParentColor
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabOrder
        property TabStop
        property Visible

    { TTICustomMemo }

    TTICustomMemo = class ( TCustomMemo ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        function LinkTestEditor ( const ATestEditor : TPropertyEditor ) : Boolean; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTIMemo }

    TTIMemo = class ( TTICustomMemo ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property Color
        property Constraints
        property Font
        property Lines
        property Link
        property MaxLength
        property OnChange
        property OnEditingDone
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseUp
        property OnMouseMove
        property OnMouseEnter
        property OnMouseLeave
        property ParentFont
        property PopupMenu
        property ReadOnly
        property ScrollBars
        property Tabstop
        property Visible
        property WordWrap

    { TTICustomCalendar }

    TTICustomCalendar = class ( TCustomCalendar ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        function LinkTestEditor ( const ATestEditor : TPropertyEditor ) : Boolean
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTICalendar }

    TTICalendar = class ( TTICustomCalendar ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property Constraints
        property DisplaySettings
        property Link
        property OnChange
        property OnChangeBounds
        property OnClick
        property OnDayChanged
        property OnEditingDone
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMonthChanged
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property OnYearChanged
        property PopupMenu
        property Tabstop
        property Visible

    { TTICustomImage }

    TTICustomImage = class ( TCustomImage ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        function LinkTestEditor ( const ATestEditor : TPropertyEditor ) : Boolean
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTIImage }

    TTIImage = class ( TTICustomImage ):
        published
        property Align
        property Anchors
        property AutoSize
        property BorderSpacing
        property Center
        property Constraints
        property Link
        property OnChangeBounds
        property OnClick
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnPaint
        property OnResize
        property Proportional
        property Stretch
        property Transparent
        property Visible

    { TTICustomFloatSpinEdit }

    TTICustomFloatSpinEdit = class ( TCustomFloatSpinEdit ):
        private
        FLink : TPropertyLink
        FUseRTTIMinMax : boolean
        procedure SetLink ( const AValue : TPropertyLink )
        procedure SetUseRTTIMinMax ( const AValue : boolean )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        procedure LinkEditorChanged ( Sender : TObject ); virtual;
        procedure GetRTTIMinMax; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink
        property UseRTTIMinMax : boolean read FUseRTTIMinMax write SetUseRTTIMinMax default true

    { TTIFloatSpinEdit }

    TTIFloatSpinEdit = class ( TTICustomFloatSpinEdit ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property Constraints
        property DecimalPlaces
        property Enabled
        property Increment
        property Link
        property MaxValue
        property MinValue
        property OnChange
        property OnChangeBounds
        property OnClick
        property OnEditingDone
        property OnEnter
        property OnExit
        Property OnKeyDown
        property OnKeyPress
        Property OnKeyUp
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabStop
        property TabOrder
        property UseRTTIMinMax
        property Visible

    { TTICustomSpinEdit }

    TTICustomSpinEdit = class ( TCustomSpinEdit ):
        private
        FLink : TPropertyLink
        FUseRTTIMinMax : boolean
        procedure SetLink ( const AValue : TPropertyLink )
        procedure SetUseRTTIMinMax ( const AValue : boolean )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        procedure LinkEditorChanged ( Sender : TObject ); virtual;
        procedure GetRTTIMinMax; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink
        property UseRTTIMinMax : boolean read FUseRTTIMinMax write SetUseRTTIMinMax default true

    { TTISpinEdit }

    TTISpinEdit = class ( TTICustomSpinEdit ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property Constraints
        property Enabled
        property Increment
        property Link
        property MaxValue
        property MinValue
        property OnChange
        property OnChangeBounds
        property OnClick
        property OnEditingDone
        property OnEnter
        property OnExit
        Property OnKeyDown
        property OnKeyPress
        Property OnKeyUp
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnResize
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabStop
        property TabOrder
        property UseRTTIMinMax
        property Visible

    { TTICustomTrackBar }

    TTICustomTrackBar = class ( TCustomTrackBar ):
        private
        FLink : TPropertyLink
        FUseRTTIMinMax : boolean
        procedure SetLink ( const AValue : TPropertyLink )
        procedure SetUseRTTIMinMax ( const AValue : boolean )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        procedure LinkEditorChanged ( Sender : TObject ); virtual;
        procedure GetRTTIMinMax; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink
        property UseRTTIMinMax : boolean read FUseRTTIMinMax write SetUseRTTIMinMax default true

    { TTITrackBar }

    TTITrackBar = class ( TTICustomTrackBar ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property Constraints
        property DragCursor
        property DragMode
        property Enabled
        property Frequency
        property Hint
        property LineSize
        property Link
        property Max
        property Min
        property OnChange
        property OnChangeBounds
        property OnClick
        property OnDragDrop
        property OnDragOver
        property OnEditingDone
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnResize
        property OnStartDrag
        property Orientation
        property PageSize
        property ParentShowHint
        property PopupMenu
        property ScalePos
        property ShowHint
        property TabOrder
        property TabStop
        property TickMarks
        property TickStyle
        property UseRTTIMinMax
        property Visible

    { TTICustomProgressBar }

    TTICustomProgressBar = class ( TCustomProgressBar ):
        private
        FLink : TPropertyLink
        FUseRTTIMinMax : boolean
        procedure SetLink ( const AValue : TPropertyLink )
        procedure SetUseRTTIMinMax ( const AValue : boolean )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        procedure LinkEditorChanged ( Sender : TObject ); virtual;
        procedure GetRTTIMinMax; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink
        property UseRTTIMinMax : boolean read FUseRTTIMinMax write SetUseRTTIMinMax default true

    { TTIProgressBar }

    TTIProgressBar = class ( TTICustomProgressBar ):
        published
        property Align
        property Anchors
        property BarShowText
        property BorderSpacing
        property BorderWidth
        property Constraints
        property DragCursor
        property DragKind
        property DragMode
        property Enabled
        property Hint
        property Link
        property Max
        property Min
        property OnDragDrop
        property OnDragOver
        property OnEditingDone
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnStartDock
        property OnStartDrag
        property Orientation
        property ParentShowHint
        property PopupMenu
        property Position
        property ShowHint
        property Smooth
        property Step
        property TabOrder
        property TabStop
        property UseRTTIMinMax
        property Visible

    { TTICustomColorButton }

    TTICustomColorButton = class ( TColorButton ):
        private
        FLink : TPropertyLink
        procedure SetLink ( const AValue : TPropertyLink )
        protected
        procedure LinkLoadFromProperty ( Sender : TObject ); virtual;
        procedure LinkSaveToProperty ( Sender : TObject ); virtual;
        function LinkTestEditor ( const ATestEditor : TPropertyEditor ) : Boolean
        procedure ShowColorDialog; override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Loaded; override;
        procedure EditingDone; override;
        property Link : TPropertyLink read FLink write SetLink

    { TTIColorButton }

    TTIColorButton = class ( TTICustomColorButton ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property BorderWidth
        property ButtonColor
        property Hint
        property Link
        property OnChangeBounds
        property OnColorChanged
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnPaint
        property OnResize
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property Visible

function GetPropertyLinkOfComponent ( AComponent : TComponent ) : TCustomPropertyLink
procedure SaveActivePropertyLink ( AForm : TCustomForm )
procedure CreateEnumAliasValues ( EnumType : PTypeInfo ; List : TStrings ; AStringArray : PString )

procedure Register

implementation

{$R rttictrls.res}

uses ComponentEditors , MaskPropEdit

procedure SaveActivePropertyLink ( AForm : TCustomForm ):
    var
        CurControl : TWinControl
        Link : TCustomPropertyLink
    CurControl := AForm . ActiveControl
    if CurControl <> nil then:
        Link := GetPropertyLinkOfComponent ( CurControl )
        if Link <> nil then:
            Link . SaveToProperty

procedure CreateEnumAliasValues ( EnumType : PTypeInfo ; List : TStrings ; AStringArray : PString ):
    var
        AName : String
        AnAliasName : String
        i : LongInt
    List . BeginUpdate
    List . Clear
    //debugln('CreateEnumAliasValues ',EnumType^.Name);
    with GetTypeData ( EnumType ) ^ do:
        for i := MinValue to MaxValue do:
            AName := GetEnumName ( EnumType , i )
            AnAliasName := AStringArray [ i ]
            //debugln('CreateEnumAliasValues ',AName+'='+AnAliasName);
            List . Add ( AName + '=' + AnAliasName )
    List . EndUpdate

function GetPropertyLinkOfComponent ( AComponent : TComponent ) : TCustomPropertyLink:
    Result := nil
    if AComponent = nil then:
        exit
    try:
        Result := TCustomPropertyLink ( GetObjectProp ( AComponent , 'Link' , TCustomPropertyLink ) )
    except:
        on E : EPropertyError do
    // ignore exception on not found

procedure Register:
    RegisterComponents ( 'RTTI' , [ TTIEdit , TTIComboBox , TTIButton , TTICheckBox , TTILabel , TTIGroupBox , TTIRadioGroup , TTICheckGroup , TTICheckListBox , TTIListBox , TTIMemo , TTICalendar , TTIImage , TTIFloatSpinEdit , TTISpinEdit , TTITrackBar , TTIProgressBar , TTIMaskEdit , TTIColorButton , TMultiPropertyLink ] )

{ TAliasStrings }

function TAliasStrings . IndexOfValue ( const AValue : string ) : integer:
    var
        S : String
        Start : Integer
    Result := Count - 1
    while ( Result >= 0 ) do:
        S := Strings [ Result ]
        Start := pos ( '=' , S ) + 1
        if ( Start > 0 ) and ( CompareText ( AValue , Copy ( S , Start , length ( S ) ) ) = 0 ) then:
            exit
        dec ( Result )

function TAliasStrings . ValueAt ( Index : integer ) : string:
    var
        S : string
        Start : Integer
    S := Strings [ Index ]
    Start := pos ( '=' , S ) + 1
    if ( Start > 0 ) then:
        Result := Copy ( S , Start , length ( S ) )
    else:
        Result := ''

function TAliasStrings . ValueToAlias ( const AValue : string ) : string:
    Result := Values [ AValue ]
    if Result = '' then:
        Result := AValue

function TAliasStrings . AliasToValue ( const Alias : string ) : string:
    var
        i : LongInt
    i := IndexOfValue ( Alias )
    if i >= 0 then:
        Result := Names [ i ]
    else:
        Result := Alias

{ TCustomPropertyLink }

procedure TCustomPropertyLink . SetEditor ( const AValue : TPropertyEditor ):
    if FEditor = AValue then:
        exit
    FEditor := AValue
    EditorChanged

procedure TCustomPropertyLink . SetCollectValues ( const AValue : boolean ):
    if FCollectValues = AValue then:
        exit
    FCollectValues := AValue
    if FCollectValues then:
        FetchValues

procedure TCustomPropertyLink . SetFilter ( const AValue : TTypeKinds ):
    if FFilter = AValue then:
        exit
    FFilter := AValue
    InvalidateEditor

procedure TCustomPropertyLink . SetOptions ( const NewOptions : TPropertyLinkOptions ):
    var
        ChangedOptions : TPropertyLinkOptions
    if FOptions = NewOptions then:
        exit
    ChangedOptions := ( FOptions - NewOptions ) + ( NewOptions - FOptions )
    //debugln('TCustomPropertyLink.SetOptions Old=',dbgs(ploReadOnIdle in FOptions),
    //  ' New=',dbgs(ploReadOnIdle in NewOptions),' Changed=',dbgs(ploReadOnIdle in ChangedOptions));
    FOptions := NewOptions
    if ( ploReadOnIdle in ChangedOptions ) then:
        UpdateIdleHandler

procedure TCustomPropertyLink . SetTIElementName ( const AValue : string ):
    if FTIElementName = AValue then:
        exit
    SetObjectAndProperty ( TIObject , TIPropertyName , AValue )

function TCustomPropertyLink . GetCanModify : boolean:
    Result := ( FEditor <> nil ) and ( not FEditor . IsReadOnly )

procedure TCustomPropertyLink . SetTIObject ( const AValue : TPersistent ):
    if FTIObject = AValue then:
        exit
    SetObjectAndProperty ( AValue , TIPropertyName , TIElementName )

procedure TCustomPropertyLink . SetTIPropertyName ( const AValue : string ):
    if FTIPropertyName = AValue then:
        exit
    SetObjectAndProperty ( TIObject , AValue , TIElementName )

procedure TCustomPropertyLink . EditorChanged:
    if FEditor = nil then:
        FTIObject := nil
        FTIPropertyName := ''
    else:
        FTIObject := FEditor . GetComponent ( 0 )
        FTIPropertyName := FEditor . GetName

procedure TCustomPropertyLink . InvalidateEditor:
    FreeThenNil ( FEditor )

procedure TCustomPropertyLink . SetPropertyEditor ( APropertyEditor : TPropertyEditor ):
    if FEditor = nil then:
        FEditor := APropertyEditor

function TCustomPropertyLink . CheckPropInfo ( const APropInfo : PPropInfo ) : boolean:
    Result := CompareText ( APropInfo ^ . Name , FTIPropertyName ) = 0

destructor TCustomPropertyLink . Destroy:
    InvalidateEditor
    if ( Application <> nil ) and FIdleHandlerConnected then:
        Application . RemoveOnIdleHandler ( @ OnApplicationIdle )
    FreeThenNil ( FLinkNotifier )
    FreeThenNil ( FAliasValues )
    FreeThenNil ( FHook )
    FreeThenNil ( FCollectedValues )
    inherited Destroy

procedure TCustomPropertyLink . Assign ( Source : TPersistent ):
    var
        SrcLink : TCustomPropertyLink
    if Source is TCustomPropertyLink then:
        SrcLink := TCustomPropertyLink ( Source )
        SetObjectAndProperty ( SrcLink . TIObject , SrcLink . TIPropertyName , SrcLink . TIElementName )
    else:
        inherited Assign ( Source )

procedure TCustomPropertyLink . SetObjectAndProperty ( NewPersistent : TPersistent ; const NewPropertyName : string ):
    SetObjectAndProperty ( NewPersistent , NewPropertyName , '' )

procedure TCustomPropertyLink . SetObjectAndProperty ( NewPersistent : TPersistent ; const NewPropertyName , NewElementName : string ):
    var
        AComponent : TComponent
    // Note: checking for IsValidIdent is not needed, because an identifier
    // is only needed for streaming. So every string as Name is allowed.
    if ( NewPersistent <> TIObject ) or ( NewPropertyName <> TIPropertyName ) then:
        FPropertyLoaded := false
        if ( FTIObject is TComponent ) then:
            AComponent := TComponent ( FTIObject )
            AComponent . RemoveFreeNotification ( FLinkNotifier )
        FTIObject := NewPersistent
        if FTIObject is TComponent then:
            AComponent := TComponent ( FTIObject )
            if not ( csDestroying in AComponent . ComponentState ) then:
                AComponent . FreeNotification ( FLinkNotifier )
            else:
                FTIObject := nil
        FTIPropertyName := NewPropertyName
    else if FTIElementName = NewElementName then:
        // no change
        exit
    FTIElementName := NewElementName
    InvalidateEditor
    LoadFromProperty

procedure TCustomPropertyLink . CreateEditor:
    var
        Selection : TPersistentSelectionList
        OldEditorExisted : Boolean
    if ( FEditor <> nil ) or ( FTIObject = nil ) or ( FTIPropertyName = '' ) then:
        exit
    FPropertyLoaded := false
    //debugln('TCustomPropertyLink.CreateEditor A ',FTIObject.ClassName+':'+FTIPropertyName);
    OldEditorExisted := FEditor <> nil
    CreateHook
    Selection := TPersistentSelectionList . Create
    try:
        Selection . Add ( FTIObject )
        GetPersistentProperties ( Selection , Filter , Hook , @ SetPropertyEditor , @ CheckPropInfo , OnTestEditor )
    finally:
        Selection . Free
    //debugln('TCustomPropertyLink.CreateEditor B ',dbgsName(FEditor));
    {if FEditor=nil then begin
    raise Exception.Create('Unable to create property editor for '
                           +FTIObject.ClassName+':'+FTIPropertyName);
  end;}

    //debugln('TCustomPropertyLink.CreateEditor C ',FTIObject.ClassName+':'+FTIPropertyName,' ',dbgs(FCollectValues),' ',dbgsName(FEditor));
    if CollectValues then:
        FetchValues
    if ( ( FEditor <> nil ) or OldEditorExisted ) and Assigned ( OnEditorChanged ) then:
        OnEditorChanged ( Self )
    UpdateIdleHandler

procedure TCustomPropertyLink . FetchValues:
    FreeThenNil ( FCollectedValues )
    //debugln('TCustomPropertyLink.FetchValues A ',dbgsName(Editor));
    if Editor <> nil then:
        Editor . GetValues ( @ GetEditorValues )

procedure TCustomPropertyLink . CreateHook:
    if FHook = nil then:
        FHook := TPropertyEditorHook . Create ( nil )
    FHook . LookupRoot := TIObject

procedure TCustomPropertyLink . UpdateIdleHandler:
    if ( Application <> nil ) and ( ( ploReadOnIdle in Options ) <> FIdleHandlerConnected ) then:
        if ploReadOnIdle in Options then:
            FIdleHandlerConnected := true
            Application . AddOnIdleHandler ( @ OnApplicationIdle , true )
        else:
            FIdleHandlerConnected := false
            Application . RemoveOnIdleHandler ( @ OnApplicationIdle )
        //debugln('TCustomPropertyLink.UpdateIdleHandler ploReadOnIdle=',dbgs(ploReadOnIdle in Options));

procedure TCustomPropertyLink . OnApplicationIdle ( Sender : TObject ; var Done : Boolean ):
    if Sender = nil then:
    if Done then:
    if ( ploReadOnIdle in FOptions ) then:
        // only update if not editing
        // => check for editing
        if Assigned ( OnTestEditing ) then:
            // custom check
            if ( OnTestEditing ( Self ) ) then:
                exit
        else:
            // default checks
            if ( Owner is TWinControl ) and ( TWinControl ( Owner ) . Focused ) then:
                exit
        LoadFromProperty

procedure TCustomPropertyLink . Notification ( AComponent : TComponent ; Operation : TOperation ):
    if ( Operation = opRemove ) then:
        if ( AComponent = FTIObject ) then:
            SetObjectAndProperty ( nil , FTIPropertyName , TIElementName )

procedure TCustomPropertyLink . GetEditorValues ( const NewValue : string ):
    if FCollectedValues = nil then:
        FCollectedValues := TStringList . Create
    FCollectedValues . Add ( NewValue )

constructor TCustomPropertyLink . Create ( TheOwner : TComponent ):
    inherited Create
    FOwner := TheOwner
    FSaveEnabled := true
    FFilter := AllTypeKinds
    FAliasValues := TAliasStrings . Create
    FLinkNotifier := TPropertyLinkNotifier . Create ( Self )
    FOptions := DefaultLinkOptions

procedure TCustomPropertyLink . SaveToProperty:
    if Self = nil then:
        exit
    if ( not SaveEnabled ) then:
        exit
    if ( Owner <> nil ) and ( [ csDesigning , csDestroying , csLoading ] * Owner . ComponentState <> [ ] ) then:
        exit
    CreateEditor
    if Assigned ( OnSaveToProperty ) then:
        OnSaveToProperty ( Self )

procedure TCustomPropertyLink . EditingDone:
    if Self = nil then:
        exit
    if ( ploAutoSave in Options ) and PropertyLoaded then:
        SaveToProperty

procedure TCustomPropertyLink . SetAsText ( const NewText : string ):
    try:
        if not CheckBeforeWrite then:
            exit
        if ( FTIElementName = '' ) then:
            FEditor . SetValue ( AliasValues . AliasToValue ( NewText ) )
        else:
            SetSetElementValue ( FTIElementName , CompareText ( NewText , 'True' ) = 0 )
        CheckAfterWrite
    except:
        on E : Exception do DoError ( true , E )

function TCustomPropertyLink . GetAsText : string:
    Result := ''
    try:
        if ( FTIElementName = '' ) then:
            Result := AliasValues . ValueToAlias ( FEditor . GetVisualValue )
        else:
            if GetSetElementValue ( FTIElementName ) then:
                Result := 'True'
            else:
                Result := 'False'
    except:
        on E : Exception do DoError ( false , E )

procedure TCustomPropertyLink . SetAsInt ( const NewInt : integer ):
    try:
        if not CheckBeforeWrite then:
            exit
        FEditor . SetValue ( IntToStr ( NewInt ) )
        CheckAfterWrite
    except:
        on E : Exception do DoError ( true , E )

function TCustomPropertyLink . GetAsInt : integer:
    Result := 0
    try:
        Result := FEditor . GetOrdValue
    except:
        on E : Exception do DoError ( false , E )

function TCustomPropertyLink . CheckBeforeWrite : boolean:
    Result := true
    if Assigned ( OnBeforeWrite ) then:
        OnBeforeWrite ( Self , Result )

procedure TCustomPropertyLink . CheckAfterWrite:
    if Assigned ( OnAfterWrite ) then:
        OnAfterWrite ( Self )

procedure TCustomPropertyLink . DoError ( Writing : boolean ; E : Exception ):
    var
        ACaption : String
        AText : String
    ACaption := 'Error'
    if Writing then:
        AText := 'Error while writing property'#13 + E . Message
    else:
        AText := 'Error while reading property'#13 + E . Message
    MessageDlg ( ACaption , AText , mtError , [ mbCancel ] , 0 )
    if Writing then:
        LoadFromProperty

constructor TCustomPropertyLink . create:
    Create ( nil )

procedure TCustomPropertyLink . MapValues ( Values , AliasStrings : TStrings ; var MappedValues : TStrings ; UseAllExistingAlias , AddValuesWithoutAlias , IfNoValuesAvailableAddAllAlias : boolean ):
    var
        AValue : string
        MappedValue : string
        i : Integer
    if ( Values = nil ) or ( Values . Count = 0 ) then:
        // no values provided by current property editor
        if IfNoValuesAvailableAddAllAlias and ( AliasStrings <> nil ) then:
            MappedValues := TStringList . Create
            for i := 0 to AliasStrings . Count - 1 do:
                MappedValues . Add ( AliasStrings . Values [ AliasStrings . Names [ i ] ] )
        else:
            MappedValues := nil
    else if AliasStrings <> nil then:
        // current property editor has provided values
        // => map values via AliasStrings
        MappedValues := TStringList . Create
        if UseAllExistingAlias then:
            // add all existing alias
            for i := 0 to AliasStrings . Count - 1 do:
                AValue := AliasStrings . Names [ i ]
                MappedValue := AliasStrings . Values [ AValue ]
                //writeln('TCustomPropertyLink.MapValues MappedValue=',MappedValue,' AValue=',AValue,' ',Values.IndexOf(AValue));
                if Values . IndexOf ( AValue ) >= 0 then:
                    MappedValues . Add ( MappedValue )
            // add all values without alias
            if AddValuesWithoutAlias then:
                for i := 0 to Values . Count - 1 do:
                    AValue := Values [ i ]
                    MappedValue := AliasStrings . Values [ AValue ]
                    if MappedValue = '' then:
                        // value has no alias
                        MappedValues . Add ( AValue )
        else:
            // add all values mapped
            for i := 0 to Values . Count - 1 do:
                AValue := Values [ i ]
                MappedValue := AliasStrings . Values [ AValue ]
                if MappedValue <> '' then:
                    // value has alias
                    AValue := MappedValue
                MappedValues . Add ( AValue )
    else:
        // no alias => simply return a copy of the values
        MappedValues := TStringList . Create
        MappedValues . Assign ( Values )

procedure TCustomPropertyLink . MapCollectedValues ( AliasStrings : TStrings ; var MappedValues : TStrings ; UseAllExistingAlias , AddValuesWithoutAlias , IfNoValuesAvailableAddAllAlias : boolean ):
    MapValues ( FCollectedValues , AliasStrings , MappedValues , UseAllExistingAlias , AddValuesWithoutAlias , IfNoValuesAvailableAddAllAlias )

procedure TCustomPropertyLink . AssignCollectedAliasValuesTo ( DestList : TStrings ; KeepIfNoneCollected : boolean ):
    var
        MappedValues : TStrings
    MappedValues := nil
    MapCollectedValues ( AliasValues , MappedValues , true , true , true )
    try:
        if ( MappedValues . Count > 0 ) or ( not KeepIfNoneCollected ) then:
            DestList . Assign ( MappedValues )
    finally:
        MappedValues . Free

function TCustomPropertyLink . HasAliasValues : boolean:
    Result := ( AliasValues <> nil ) and ( AliasValues . Count > 0 )

procedure TCustomPropertyLink . BuildEnumAliasValues ( AStringArray : PString ):
    { Example:

  type
    TMyEnum = (enum1,enum2);
  const
    MyEnumNamesArray: array[TMyEnum] of string = ('Enum1','Enum2');

  MyTIComboBox.Link.BuildEnumAliasValues(@MyEnumNamesArray[TMyEnum(0)]);
}
    CreateEditor
    if ( Editor = nil ) or ( not ( Editor is TEnumPropertyEditor ) ) then:
        exit
    CreateEnumAliasValues ( Editor . GetPropType , AliasValues , AStringArray )
    if Assigned ( OnEditorChanged ) then:
        OnEditorChanged ( Self )
    LoadFromProperty

procedure TCustomPropertyLink . AssignSetEnumsAliasTo ( DestList : TStrings ):
    var
        Enums : TStringList
        CompData : PTypeInfo
        TypeData : PTypeData
        MappedValues : TStrings
        i : LongInt
    Enums := nil
    MappedValues := nil
    try:
        // retrieve all set enums
        if GetSetTypeData ( CompData , TypeData ) then:
            Enums := TStringList . Create
            for i := TypeData ^ . MinValue to TypeData ^ . MaxValue do:
                Enums . Add ( GetEnumName ( CompData , i ) )
            // map values
            MapValues ( Enums , AliasValues , MappedValues , true , true , true )
        // assign values
        if MappedValues <> nil then:
            DestList . Assign ( MappedValues )
        else:
            DestList . Clear
    finally:
        Enums . Free
        MappedValues . Free

function TCustomPropertyLink . GetSetElementValue ( const AliasName : string ) : boolean:
    var
        CompData : PTypeInfo
        TypeData : PTypeData
        i : LongInt
        IntegerSet : TIntegerSet
    Result := false
    if not GetSetTypeData ( CompData , TypeData ) then:
        exit
    if ( CompData = nil ) or ( TypeData = nil ) then:
    i := GetIndexOfSetElement ( AliasName )
    if i >= 0 then:
        Integer ( IntegerSet ) := Editor . GetOrdValue
        Result := byte ( i ) in IntegerSet

procedure TCustomPropertyLink . SetSetElementValue ( const AliasName : string ; NewValue : boolean ):
    var
        CompData : PTypeInfo
        TypeData : PTypeData
        i : LongInt
        IntegerSet : TIntegerSet
    if not GetSetTypeData ( CompData , TypeData ) then:
        exit
    if ( CompData = nil ) or ( TypeData = nil ) then:
    i := GetIndexOfSetElement ( AliasName )
    if i >= 0 then:
        Integer ( IntegerSet ) := Editor . GetOrdValue
        if NewValue then:
            Include ( IntegerSet , i )
        else:
            Exclude ( IntegerSet , i )
        Editor . SetOrdValue ( Integer ( IntegerSet ) )

function TCustomPropertyLink . GetIndexOfSetElement ( const AliasName : string ) : integer:
    var
        CompData : PTypeInfo
        TypeData : PTypeData
    if not GetSetTypeData ( CompData , TypeData ) then:
        exit
    for Result := TypeData ^ . MinValue to TypeData ^ . MaxValue do:
        if CompareText ( AliasName , AliasValues . ValueToAlias ( GetEnumName ( CompData , Result ) ) ) = 0 then:
            exit
    Result := - 1

function TCustomPropertyLink . GetSetTypeData ( out CompData : PTypeInfo ; out TypeData : PTypeData ) : boolean:
    Result := false
    CompData := nil
    TypeData := nil
    CreateEditor
    if ( Editor = nil ) or ( not ( Editor is TSetPropertyEditor ) ) then:
        exit
    CompData := GetTypeData ( Editor . GetPropType ) ^ . CompType
    TypeData := GetTypeData ( CompData )
    Result := ( CompData <> nil ) and ( TypeData <> nil )

procedure TCustomPropertyLink . LoadFromProperty:
    if Self = nil then:
        exit
    if ( Owner <> nil ) and ( csDestroying in Owner . ComponentState ) then:
        exit
    CreateEditor
    FPropertyLoaded := true
    if Assigned ( OnLoadFromProperty ) then:
        OnLoadFromProperty ( Self )

{ TPropertyLinkPropertyEditor }

function TPropertyLinkPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paSubProperties , paReadOnly ]

{ TPropertyNamePropertyEditor }

procedure TPropertyNamePropertyEditor . GetCompatiblePropEdits ( Prop : TPropertyEditor ):
    if FPropEdits = nil then:
        FPropEdits := TList . Create
    FPropEdits . Add ( Prop )

function TPropertyNamePropertyEditor . TestEditor ( const Prop : TPropertyEditor ) : boolean:
    var
        i : Integer
        CurPersistent : TPersistent
        ALink : TCustomPropertyLink
    Result := false
    for i := 0 to PropCount - 1 do:
        CurPersistent := GetComponent ( i )
        if ( CurPersistent is TCustomPropertyLink ) then:
            ALink := TCustomPropertyLink ( CurPersistent )
            if Assigned ( ALink . OnTestEditor ) and ( not ALink . OnTestEditor ( Prop ) ) then:
                exit
    Result := true

function TPropertyNamePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paValueList , paSortList , paRevertable ]

function TPropertyNamePropertyEditor . GetEditLimit : Integer:
    Result := 255

procedure TPropertyNamePropertyEditor . GetValues ( Proc : TGetStringProc ):
    var
        ALink : TCustomPropertyLink
        ASelection : TPersistentSelectionList
        i : Integer
        CurPersistent : TPersistent
        CurTIObject : TPersistent
        Filter : TTypeKinds
    ASelection := TPersistentSelectionList . Create
    try:
        // get every TIObject of every TCustomPropertyLink in the selection
        Filter := AllTypeKinds
        for i := 0 to PropCount - 1 do:
            CurPersistent := GetComponent ( i )
            if ( CurPersistent is TCustomPropertyLink ) then:
                ALink := TCustomPropertyLink ( CurPersistent )
                CurTIObject := ALink . TIObject
                if CurTIObject <> nil then:
                    ASelection . Add ( CurTIObject )
                    Filter := Filter * ALink . Filter
        if ASelection . Count = 0 then:
            exit
        // get properties of TIObjects
        GetPersistentProperties ( ASelection , Filter , PropertyHook , @ GetCompatiblePropEdits , nil , @ TestEditor )
        if FPropEdits <> nil then:
            for i := 0 to FPropEdits . Count - 1 do:
                Proc ( TPropertyEditor ( FPropEdits [ i ] ) . GetName )
    finally:
        ASelection . Free
        if FPropEdits <> nil then:
            for i := 0 to FPropEdits . Count - 1 do:
                TPropertyEditor ( FPropEdits [ i ] ) . Free
            FreeThenNil ( FPropEdits )

{ TAliasStringsPropEditorDlg }

procedure TAliasStringsPropEditorDlg . GetDefaultValuesButtonClick ( Sender : TObject ):
    var
        ALink : TCustomPropertyLink
        i : Integer
        CurPersistent : TPersistent
    if Sender = nil then:
    try:
        // get every TIObject of every TCustomPropertyLink in the selection
        FCollectedValues := TAliasStrings . Create
        FCollectedValues . Text := Memo . Text
        for i := 0 to Editor . PropCount - 1 do:
            CurPersistent := Editor . GetComponent ( i )
            if ( CurPersistent is TCustomPropertyLink ) then:
                ALink := TCustomPropertyLink ( CurPersistent )
                ALink . CreateEditor
                if ALink . Editor <> nil then:
                    ALink . Editor . GetValues ( @ AddValue )
        Memo . Text := FCollectedValues . Text
    finally:
        FreeThenNil ( FCollectedValues )

procedure TAliasStringsPropEditorDlg . AddValue ( const s : string ):
    if FCollectedValues . IndexOfName ( s ) < 0 then:
        FCollectedValues . Values [ s ] := s

procedure TAliasStringsPropEditorDlg . AddButtons:
    inherited AddButtons

    GetDefaultValuesButton := TButton . Create ( Self )
    with GetDefaultValuesButton do:
        Parent := SortButton . Parent
        Caption := 'Get Defaults'
        OnClick := @ GetDefaultValuesButtonClick
        AutoSize := true
        AnchorToCompanion ( akTop , 6 , SortButton )

{ TPropLinkAliasPropertyEditor }

function TPropLinkAliasPropertyEditor . CreateDlg ( s : TStrings ) : TStringsPropEditorDlg:
    if s = nil then:
    Result := TAliasStringsPropEditorDlg . Create ( Application )
    Result . Editor := Self
    Result . Memo . Text := s . Text

{ TTICustomEdit }

procedure TTICustomEdit . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    //writeln('TTICustomEdit.LinkLoadFromProperty A ',Name,
    //  ' FLink.GetAsText=',FLink.GetAsText,' Text=',Text,
    //  ' PropName=',FLink.TIPropertyName);
    Text := FLink . GetAsText

procedure TTICustomEdit . LinkSaveToProperty ( Sender : TObject ):
    if Sender = nil then:
    if FLink . Editor = nil then:
        exit
    //writeln('TTICustomEdit.LinkSaveToProperty A ',Name,
    //  ' FLink.GetAsText=',FLink.GetAsText,' Text=',Text,
    //  ' PropName=',FLink.TIPropertyName);
    FLink . SetAsText ( Text )

procedure TTICustomEdit . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

constructor TTICustomEdit . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {tkSet,tkMethod,}
    {tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,}
    {tkDynArray,tkInterfaceRaw,tkProcVar,}
    {tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkInteger , tkChar , tkEnumeration , tkFloat , tkSString , tkLString , tkAString , tkWString , tkVariant , tkWChar , tkBool , tkInt64 , tkQWord , tkUString , tkUChar ]

    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty

destructor TTICustomEdit . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomEdit . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomEdit . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomComboBox }

procedure TTICustomComboBox . LinkEditorChanged ( Sender : TObject ):
    if Sender = nil then:
    if Link = nil then:
        exit
    FLink . AssignCollectedAliasValuesTo ( Items )

procedure TTICustomComboBox . GetItems:
    var
        MaxItemWidth : LongInt
        Cnt : LongInt
        i : Integer
        ItemValue : string
        CurItemWidth : LongInt
    if ( Link . Editor <> nil ) and ( not Link . HasAliasValues ) then:
        MaxItemWidth := Width
        Cnt := Items . Count
        for i := 0 to Cnt - 1 do:
            ItemValue := Items [ i ]
            CurItemWidth := Canvas . TextWidth ( ItemValue )
            Link . Editor . ListMeasureWidth ( ItemValue , i , Canvas , CurItemWidth )
            if MaxItemWidth < CurItemWidth then:
                MaxItemWidth := CurItemWidth
        ItemWidth := MaxItemWidth
    inherited GetItems

procedure TTICustomComboBox . DrawItem ( Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        AState : TPropEditDrawState
        ItemValue : string
    if ( Link . Editor = nil ) or Link . HasAliasValues then:
        inherited DrawItem ( Index , ARect , State )
    else:
        if ( Index >= 0 ) and ( Index < Items . Count ) then:
            ItemValue := Items [ Index ]
        else:
            ItemValue := Text

        AState := [ ]
        if odSelected in State then:
            Include ( AState , pedsSelected )
        if odFocused in State then:
            Include ( AState , pedsFocused )
        if odComboBoxEdit in State then:
            Include ( AState , pedsInEdit )
        else:
            Include ( AState , pedsInComboList )

        // clear background
        with Canvas do:
            Brush . Color := clWhite
            Pen . Color := clBlack
            Font . Color := Pen . Color
            FillRect ( ARect )

        Link . Editor . ListDrawValue ( ItemValue , Index , Canvas , ARect , AState )

        // custom draw
        if Assigned ( OnDrawItem ) then:
            OnDrawItem ( Self , Index , ARect , State )

function TTICustomComboBox . LinkTestEditing ( Sender : TObject ) : boolean:
    if Sender = nil then:
    Result := Focused or DroppedDown
    //DebugLn(['TTICustomComboBox.LinkTestEditing ',dbgsName(Self),' Result=',Result,' CanTab=',CanTab,' Handle=',HandleAllocated,' ',dbgsname(FindOwnerControl(GetFocus))]);

procedure TTICustomComboBox . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomComboBox . SetMaxHistoryCount ( const AValue : integer ):
    if FMaxHistoryCount = AValue then:
        exit
    FMaxHistoryCount := AValue

procedure TTICustomComboBox . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    //writeln('TTICustomComboBox.LinkLoadFromProperty A FLink.GetAsText=',FLink.GetAsText,' Text=',Text);
    if ( FLink . Editor = nil ) then:
        exit
    //debugln('TTICustomComboBox.LinkLoadFromProperty B ',dbgsName(Self),' FLink.Editor=',FLink.Editor.ClassName,' FLink.GetAsText=',FLink.GetAsText);
    Text := FLink . GetAsText

procedure TTICustomComboBox . LinkSaveToProperty ( Sender : TObject ):
    var
        i : Integer
        s : String
    if Sender = nil then:
    //debugln('TTICustomComboBox.LinkSaveToProperty ',dbgsName(Self),' FLink.GetAsText=',FLink.GetAsText,' Text=',Text);
    if ( FLink . Editor = nil ) then:
        exit
    s := Text
    FLink . SetAsText ( s )

    // update history
    if ( MaxHistoryCount > 0 ) and ( ( Items . Count = 0 ) or ( Items [ 0 ] <> s ) ) then:
        Items . BeginUpdate
        Items . Insert ( 0 , s )
        for i := Items . Count - 1 downto 1 do:
            if ( i >= MaxHistoryCount ) or ( Items [ i ] = s ) or ( ( not HistoryCaseSensitive ) and ( AnsiCompareText ( Items [ i ] , s ) = 0 ) ) then:
                Items . Delete ( i )
        Items . EndUpdate

constructor TTICustomComboBox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {tkSet,}
    {tkArray,tkRecord,tkInterface,}
    {tkDynArray,tkInterfaceRaw,}
    FLink . Filter := [ tkInteger , tkChar , tkEnumeration , tkFloat , tkMethod , tkSString , tkLString , tkAString , tkWString , tkVariant , tkClass , tkObject , tkWChar , tkBool , tkInt64 , tkQWord , tkProcVar , tkUString , tkUChar , tkHelper , tkFile , tkClassRef , tkPointer ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . OnEditorChanged := @ LinkEditorChanged
    FLink . CollectValues := true
    FLink . OnTestEditing := @ LinkTestEditing

destructor TTICustomComboBox . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomComboBox . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomComboBox . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomCheckBox }

procedure TTICustomCheckBox . LinkEditorChanged ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink <> nil ) and ( FLink . Editor <> nil ) then:
        if ( FLink . Editor is TBoolPropertyEditor ) or ( FLink . Editor is TSetPropertyEditor ) then:
            FLinkValueFalse := 'False'
            FLinkValueTrue := 'True'
        else if FLink . Editor is TOrdinalPropertyEditor then:
            FLinkValueFalse := '0'
            FLinkValueTrue := '-1'
        else:
            FLinkValueFalse := ''
            FLinkValueTrue := 'True'

procedure TTICustomCheckBox . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomCheckBox . SetPropertyNameAsCaption ( const AValue : boolean ):
    if FPropertyNameAsCaption = AValue then:
        exit
    FPropertyNameAsCaption := AValue
    if FPropertyNameAsCaption and ( FLink . Editor <> nil ) then:
        Caption := FLink . Editor . GetName

procedure TTICustomCheckBox . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    Checked := FLink . GetAsText <> FLinkValueFalse
    if FPropertyNameAsCaption then:
        Caption := FLink . Editor . GetName

procedure TTICustomCheckBox . LinkSaveToProperty ( Sender : TObject ):
    if Sender = nil then:
    if FLink . Editor = nil then:
        exit
    if Checked then:
        FLink . SetAsText ( FLinkValueTrue )
    else:
        FLink . SetAsText ( FLinkValueFalse )

constructor TTICustomCheckBox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLinkValueFalse := 'False'
    FLinkValueTrue := 'True'
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {tkChar,}
    {tkFloat,}
    {tkMethod,}
    {tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,}
    {tkDynArray,tkInterfaceRaw,tkProcVar,}
    {tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkInteger , tkEnumeration , tkSet , tkSString , tkLString , tkAString , tkWString , tkVariant , tkWChar , tkBool , tkInt64 , tkQWord , tkUString , tkUChar ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . OnEditorChanged := @ LinkEditorChanged

destructor TTICustomCheckBox . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomCheckBox . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomCheckBox . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomLabel }

procedure TTICustomLabel . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

function TTICustomLabel . GetLabelText : string:
    Result := inherited GetLabelText
    if csDesigning in ComponentState then:
        // At design-time show PropertyName or Name in caption,
        // otherwise it would stay empty when TIObject is not set.
        if Result = '' then:
            Result := FLink . TIPropertyName
            // FLink.GetAsText gives an error
            if Result = '' then:
                Result := Name

procedure TTICustomLabel . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    Caption := FLink . GetAsText

constructor TTICustomLabel . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {tkSet,tkMethod,}
    {tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,}
    {tkDynArray,tkInterfaceRaw,tkProcVar,}
    {tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkInteger , tkChar , tkEnumeration , tkFloat , tkSString , tkLString , tkAString , tkWString , tkVariant , tkWChar , tkBool , tkInt64 , tkQWord , tkUString , tkUChar ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty

destructor TTICustomLabel . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomLabel . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

{ TTICustomGroupbox }

procedure TTICustomGroupbox . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomGroupbox . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    Caption := FLink . GetAsText

constructor TTICustomGroupbox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {tkSet,tkMethod,}
    {tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,}
    {tkDynArray,tkInterfaceRaw,tkProcVar,}
    {tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkInteger , tkChar , tkEnumeration , tkFloat , tkSString , tkLString , tkAString , tkWString , tkVariant , tkWChar , tkBool , tkInt64 , tkQWord , tkUString , tkUChar ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty

destructor TTICustomGroupbox . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomGroupbox . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

{ TTICustomRadioGroup }

procedure TTICustomRadioGroup . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomRadioGroup . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    ItemIndex := Items . IndexOf ( FLink . GetAsText )

procedure TTICustomRadioGroup . LinkSaveToProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    if ItemIndex >= 0 then:
        FLink . SetAsText ( Items [ ItemIndex ] )

procedure TTICustomRadioGroup . LinkEditorChanged ( Sender : TObject ):
    if Sender = nil then:
    if Link = nil then:
        exit
    FLink . AssignCollectedAliasValuesTo ( Items )

constructor TTICustomRadioGroup . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {tkChar,}
    {tkFloat,}
    {tkSet,tkMethod,}
    {tkVariant,tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,tkWChar,}
    {tkInt64,tkQWord,
                 tkDynArray,tkInterfaceRaw,tkProcVar,}
    {,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkInteger , tkEnumeration , tkSString , tkLString , tkAString , tkWString , tkBool , tkUString ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . CollectValues := true
    FLink . OnEditorChanged := @ LinkEditorChanged

destructor TTICustomRadioGroup . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomRadioGroup . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomRadioGroup . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomCheckGroup }

procedure TTICustomCheckGroup . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomCheckGroup . LinkLoadFromProperty ( Sender : TObject ):
    var
        i : Integer
    if Sender = nil then:
    if Link . Editor = nil then:
        exit
    for i := 0 to Items . Count - 1 do:
        Checked [ i ] := Link . GetSetElementValue ( Items [ i ] )

procedure TTICustomCheckGroup . LinkSaveToProperty ( Sender : TObject ):
    var
        i : Integer
    if Sender = nil then:
    if Link . Editor = nil then:
        exit
    for i := 0 to Items . Count - 1 do:
        Link . SetSetElementValue ( Items [ i ] , Checked [ i ] )

procedure TTICustomCheckGroup . LinkEditorChanged ( Sender : TObject ):
    if Sender = nil then:
    if Link = nil then:
        exit
    Link . AssignSetEnumsAliasTo ( Items )

constructor TTICustomCheckGroup . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,tkInteger,tkChar,tkEnumeration,tkFloat,}
    {,tkMethod,tkSString,tkLString,tkAString,
                 tkWString,tkVariant,tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,tkWChar,tkBool,tkInt64,tkQWord,
                 tkDynArray,tkInterfaceRaw,tkProcVar,tkUString,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkSet ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . CollectValues := true
    FLink . OnEditorChanged := @ LinkEditorChanged

destructor TTICustomCheckGroup . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomCheckGroup . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomCheckGroup . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomMemo }

function TTICustomMemo . LinkTestEditor ( const ATestEditor : TPropertyEditor ) : Boolean:
    Result := ( ATestEditor is TStringPropertyEditor ) or ( ATestEditor is TStringsPropertyEditor )

procedure TTICustomMemo . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomMemo . LinkLoadFromProperty ( Sender : TObject ):
    var
        PropKind : TTypeKind
        CurObject : TObject
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    PropKind := FLink . Editor . GetPropType ^ . Kind
    if PropKind = tkClass then:
        CurObject := FLink . Editor . GetObjectValue
        if CurObject is TStrings then:
            Lines . Assign ( TStrings ( CurObject ) )
        else:
            Lines . Clear
    else if PropKind in [ tkSString , tkLString , tkAString , tkWString ] then:
        Lines . Text := FLink . GetAsText
    else:
        Lines . Clear

procedure TTICustomMemo . LinkSaveToProperty ( Sender : TObject ):
    var
        PropKind : TTypeKind
        CurObject : TObject
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    PropKind := FLink . Editor . GetPropType ^ . Kind
    if PropKind = tkClass then:
        CurObject := FLink . Editor . GetObjectValue
        if CurObject is TStrings then:
            TStrings ( CurObject ) . Assign ( Lines )
    else if PropKind in [ tkSString , tkLString , tkAString , tkWString ] then:
        FLink . SetAsText ( Lines . Text )

constructor TTICustomMemo . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,tkInteger,tkChar,tkEnumeration,tkFloat,
                 tkSet,tkMethod,}
    {tkVariant,tkArray,tkRecord,tkInterface,}
    {tkObject,tkWChar,tkBool,tkInt64,tkQWord,
                 tkDynArray,tkInterfaceRaw,tkProcVar,}
    {,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkSString , tkLString , tkAString , tkWString , tkClass , tkUString ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . OnTestEditor := @ LinkTestEditor

destructor TTICustomMemo . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomMemo . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomMemo . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomCalendar }

function TTICustomCalendar . LinkTestEditor ( const ATestEditor : TPropertyEditor ) : Boolean:
    Result := ( ATestEditor is TDatePropertyEditor ) or ( ATestEditor is TDateTimePropertyEditor ) or ( ATestEditor is TStringPropertyEditor )

procedure TTICustomCalendar . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomCalendar . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    try:
        Date := FLink . GetAsText
    except:
        // ignore invalid dates
        on E : EInvalidDate do

procedure TTICustomCalendar . LinkSaveToProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    FLink . SetAsText ( Date )

constructor TTICustomCalendar . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,tkInteger,tkChar,tkEnumeration,}
    {tkSet,tkMethod,}
    {tkVariant,tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,tkWChar,tkBool,tkInt64,tkQWord,
                 tkDynArray,tkInterfaceRaw,tkProcVar,}
    {,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkFloat , tkSString , tkLString , tkAString , tkWString , tkUString ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . OnTestEditor := @ LinkTestEditor

destructor TTICustomCalendar . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomCalendar . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomCalendar . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomFloatSpinEdit }

procedure TTICustomFloatSpinEdit . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomFloatSpinEdit . SetUseRTTIMinMax ( const AValue : boolean ):
    if FUseRTTIMinMax = AValue then:
        exit
    FUseRTTIMinMax := AValue
    if UseRTTIMinMax then:
        GetRTTIMinMax

procedure TTICustomFloatSpinEdit . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    try:
        Value := Single ( StrToFloat ( FLink . GetAsText ) )
    except:

procedure TTICustomFloatSpinEdit . LinkSaveToProperty ( Sender : TObject ):
    if Sender = nil then:
    if FLink . Editor = nil then:
        exit
    FLink . SetAsText ( FloatToStr ( Value ) )

procedure TTICustomFloatSpinEdit . LinkEditorChanged ( Sender : TObject ):
    var
        TypeData : PTypeData
        PropKind : TTypeKind
        OldLinkSaveEnabled : Boolean
        f : Extended
    if Sender = nil then:
    if FLink . Editor = nil then:
        exit
    OldLinkSaveEnabled := FLink . SaveEnabled
    FLink . SaveEnabled := false
    try:
        PropKind := FLink . Editor . GetPropType ^ . Kind
        case PropKind of:

            tkInteger , tkChar , tkEnumeration , tkWChar:
                TypeData := GetTypeData ( FLink . Editor . GetPropType )
                MinValue := TypeData ^ . MinValue
                MaxValue := TypeData ^ . MaxValue
                Increment := 1
                DecimalPlaces := 0

            tkInt64:
                TypeData := GetTypeData ( FLink . Editor . GetPropType )
                MinValue := single ( TypeData ^ . MinInt64Value )
                MaxValue := single ( TypeData ^ . MaxInt64Value )
                Increment := 1
                DecimalPlaces := 0

            tkQWord:
                TypeData := GetTypeData ( FLink . Editor . GetPropType )
                MinValue := single ( TypeData ^ . MinQWordValue )
                MaxValue := single ( TypeData ^ . MaxQWordValue )
                Increment := 1
                DecimalPlaces := 0

            else:
                try:
                    f := StrToFloat ( FLink . GetAsText )
                except:
                if f < MinValue then:
                    MinValue := Single ( f )
                if f > MaxValue then:
                    MaxValue := Single ( f )

    finally:
        FLink . SaveEnabled := OldLinkSaveEnabled

procedure TTICustomFloatSpinEdit . GetRTTIMinMax:
    if UseRTTIMinMax then:
        GetRTTIMinMax

constructor TTICustomFloatSpinEdit . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FUseRTTIMinMax := true
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {tkChar,tkEnumeration,}
    {tkSet,tkMethod,}
    {tkVariant,tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,tkWChar,tkBool,}
    {tkDynArray,tkInterfaceRaw,tkProcVar,}
    {,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkInteger , tkFloat , tkSString , tkLString , tkAString , tkWString , tkInt64 , tkQWord , tkUString ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . OnEditorChanged := @ LinkEditorChanged

destructor TTICustomFloatSpinEdit . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomFloatSpinEdit . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomFloatSpinEdit . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomSpinEdit }

procedure TTICustomSpinEdit . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomSpinEdit . SetUseRTTIMinMax ( const AValue : boolean ):
    if FUseRTTIMinMax = AValue then:
        exit
    FUseRTTIMinMax := AValue
    if UseRTTIMinMax then:
        GetRTTIMinMax

procedure TTICustomSpinEdit . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    try:
        Value := StrToInt ( FLink . GetAsText )
    except:

procedure TTICustomSpinEdit . LinkSaveToProperty ( Sender : TObject ):
    if Sender = nil then:
    if FLink . Editor = nil then:
        exit
    FLink . SetAsText ( IntToStr ( Value ) )

procedure TTICustomSpinEdit . LinkEditorChanged ( Sender : TObject ):
    var
        TypeData : PTypeData
        PropKind : TTypeKind
        OldLinkSaveEnabled : Boolean
        f : integer
    if Sender = nil then:
    if FLink . Editor = nil then:
        exit
    OldLinkSaveEnabled := FLink . SaveEnabled
    FLink . SaveEnabled := false
    try:
        PropKind := FLink . Editor . GetPropType ^ . Kind
        case PropKind of:

            tkInteger , tkChar , tkEnumeration , tkWChar:
                TypeData := GetTypeData ( FLink . Editor . GetPropType )
                MinValue := TypeData ^ . MinValue
                MaxValue := TypeData ^ . MaxValue
                Increment := 1
                DecimalPlaces := 0

            tkInt64:
                TypeData := GetTypeData ( FLink . Editor . GetPropType )
                MinValue := integer ( TypeData ^ . MinInt64Value )
                MaxValue := integer ( TypeData ^ . MaxInt64Value )
                Increment := 1
                DecimalPlaces := 0

            tkQWord:
                TypeData := GetTypeData ( FLink . Editor . GetPropType )
                MinValue := integer ( TypeData ^ . MinQWordValue )
                MaxValue := integer ( TypeData ^ . MaxQWordValue )
                Increment := 1
                DecimalPlaces := 0

            else:
                try:
                    f := StrToInt ( FLink . GetAsText )
                except:
                if f < MinValue then:
                    MinValue := f
                if f > MaxValue then:
                    MaxValue := f

    finally:
        FLink . SaveEnabled := OldLinkSaveEnabled

procedure TTICustomSpinEdit . GetRTTIMinMax:
    if UseRTTIMinMax then:
        GetRTTIMinMax

constructor TTICustomSpinEdit . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FUseRTTIMinMax := true
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {tkChar,tkEnumeration,}
    {tkSet,tkMethod,}
    {tkVariant,tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,tkWChar,tkBool,}
    {tkDynArray,tkInterfaceRaw,tkProcVar,}
    {,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkInteger , tkFloat , tkSString , tkLString , tkAString , tkWString , tkInt64 , tkQWord , tkUString ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . OnEditorChanged := @ LinkEditorChanged

destructor TTICustomSpinEdit . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomSpinEdit . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomSpinEdit . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomImage }

function TTICustomImage . LinkTestEditor ( const ATestEditor : TPropertyEditor ) : Boolean:
    Result := ( ATestEditor is TGraphicPropertyEditor )

procedure TTICustomImage . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomImage . LinkLoadFromProperty ( Sender : TObject ):
    var
        AnObject : TObject
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    if FLink . Editor is TClassPropertyEditor then:
        AnObject := FLink . Editor . GetObjectValue
        if AnObject is TImage then:
            Picture . Assign ( TImage ( AnObject ) . Picture )
        else if AnObject is TPicture then:
            Picture . Assign ( TPicture ( AnObject ) )
        else if AnObject is TGraphic then:
            Picture . Assign ( TGraphic ( AnObject ) )

constructor TTICustomImage . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,tkInteger,tkChar,tkEnumeration,tkFloat,
                 tkSet,tkMethod,tkSString,tkLString,tkAString,
                 tkWString,tkVariant,tkArray,tkRecord,tkInterface,}
    {,tkObject,tkWChar,tkBool,tkInt64,tkQWord,
                 tkDynArray,tkInterfaceRaw,tkProcVar,tkUString,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkClass ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnTestEditor := @ LinkTestEditor

destructor TTICustomImage . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomImage . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

{ TTICustomTrackBar }

procedure TTICustomTrackBar . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomTrackBar . SetUseRTTIMinMax ( const AValue : boolean ):
    if FUseRTTIMinMax = AValue then:
        exit
    FUseRTTIMinMax := AValue
    if UseRTTIMinMax then:
        GetRTTIMinMax

procedure TTICustomTrackBar . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    try:
        Position := StrToInt ( FLink . GetAsText )
    except:

procedure TTICustomTrackBar . LinkSaveToProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    FLink . SetAsText ( IntToStr ( Position ) )

procedure TTICustomTrackBar . LinkEditorChanged ( Sender : TObject ):
    if Sender = nil then:
    if UseRTTIMinMax then:
        GetRTTIMinMax

procedure TTICustomTrackBar . GetRTTIMinMax:
    var
        TypeData : PTypeData
        PropKind : TTypeKind
        OldLinkSaveEnabled : Boolean
        i : Integer
    if FLink . Editor = nil then:
        exit
    OldLinkSaveEnabled := FLink . SaveEnabled
    FLink . SaveEnabled := false
    try:
        PropKind := FLink . Editor . GetPropType ^ . Kind
        case PropKind of:

            tkInteger , tkChar , tkEnumeration , tkWChar:
                TypeData := GetTypeData ( FLink . Editor . GetPropType )
                Min := TypeData ^ . MinValue
                Max := TypeData ^ . MaxValue

            else:
                try:
                    i := StrToInt ( FLink . GetAsText )
                except:
                if i < Min then:
                    Min := i
                if i > Max then:
                    Max := i

    finally:
        FLink . SaveEnabled := OldLinkSaveEnabled

constructor TTICustomTrackBar . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FUseRTTIMinMax := true
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {tkChar,tkEnumeration,}
    {tkSet,tkMethod,}
    {tkVariant,tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,tkWChar,tkBool,tkInt64,tkQWord,
                 tkDynArray,tkInterfaceRaw,tkProcVar,}
    {,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkInteger , tkFloat , tkSString , tkLString , tkAString , tkWString , tkUString ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . OnEditorChanged := @ LinkEditorChanged

destructor TTICustomTrackBar . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomTrackBar . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomTrackBar . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomMaskEdit }

procedure TTICustomMaskEdit . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    Text := FLink . GetAsText

procedure TTICustomMaskEdit . LinkSaveToProperty ( Sender : TObject ):
    if Sender = nil then:
    if FLink . Editor = nil then:
        exit
    FLink . SetAsText ( Text )

procedure TTICustomMaskEdit . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

constructor TTICustomMaskEdit . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {tkSet,tkMethod,}
    {tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,}
    {tkDynArray,tkInterfaceRaw,tkProcVar,}
    {tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkInteger , tkChar , tkEnumeration , tkFloat , tkSString , tkLString , tkAString , tkWString , tkVariant , tkWChar , tkBool , tkInt64 , tkQWord , tkUString , tkUChar ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty

destructor TTICustomMaskEdit . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomMaskEdit . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomMaskEdit . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomButton }

function TTICustomButton . LinkTestEditor ( const ATestEditor : TPropertyEditor ) : Boolean:
    Result := paDialog in ATestEditor . GetAttributes

procedure TTICustomButton . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomButton . Click:
    inherited Click
    if Link . Editor <> nil then:
        Link . Editor . Edit

constructor TTICustomButton . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    FLink . Filter := AllTypeKinds
    FLink . OnTestEditor := @ LinkTestEditor

destructor TTICustomButton . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

{ TTICustomCheckListBox }

procedure TTICustomCheckListBox . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomCheckListBox . LinkLoadFromProperty ( Sender : TObject ):
    var
        i : Integer
    if Sender = nil then:
    if Link . Editor = nil then:
        exit
    for i := 0 to Items . Count - 1 do:
        Checked [ i ] := Link . GetSetElementValue ( Items [ i ] )

procedure TTICustomCheckListBox . LinkSaveToProperty ( Sender : TObject ):
    var
        i : Integer
    if Sender = nil then:
    if Link . Editor = nil then:
        exit
    for i := 0 to Items . Count - 1 do:
        Link . SetSetElementValue ( Items [ i ] , Checked [ i ] )

procedure TTICustomCheckListBox . LinkEditorChanged ( Sender : TObject ):
    if Sender = nil then:
    if Link = nil then:
        exit
    Link . AssignSetEnumsAliasTo ( Items )

constructor TTICustomCheckListBox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,tkInteger,tkChar,tkEnumeration,tkFloat,}
    {,tkMethod,tkSString,tkLString,tkAString,
                 tkWString,tkVariant,tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,tkWChar,tkBool,tkInt64,tkQWord,
                 tkDynArray,tkInterfaceRaw,tkProcVar,tkUString,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkSet ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . CollectValues := true
    FLink . OnEditorChanged := @ LinkEditorChanged

destructor TTICustomCheckListBox . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomCheckListBox . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomCheckListBox . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TTICustomListBox }

procedure TTICustomListBox . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomListBox . LinkLoadFromProperty ( Sender : TObject ):
    var
        i : Integer
    if Sender = nil then:
    if Link . Editor = nil then:
        exit
    if Link . Editor is TSetPropertyEditor then:
        for i := 0 to Items . Count - 1 do:
            Selected [ i ] := Link . GetSetElementValue ( Items [ i ] )
    else:
        ItemIndex := Items . IndexOf ( Link . GetAsText )

procedure TTICustomListBox . LinkSaveToProperty ( Sender : TObject ):
    var
        i : Integer
    if Sender = nil then:
    if Link . Editor = nil then:
        exit
    if Link . Editor is TSetPropertyEditor then:
        for i := 0 to Items . Count - 1 do:
            Link . SetSetElementValue ( Items [ i ] , Selected [ i ] )
    else:
        if ItemIndex >= 0 then:
            Link . SetAsText ( Items [ ItemIndex ] )

procedure TTICustomListBox . LinkEditorChanged ( Sender : TObject ):
    if Sender = nil then:
    if Link = nil then:
        exit
    if Link . Editor is TSetPropertyEditor then:
        MultiSelect := true
        Link . AssignSetEnumsAliasTo ( Items )
    else:
        Link . AssignCollectedAliasValuesTo ( Items )

procedure TTICustomListBox . DrawItem ( Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        AState : TPropEditDrawState
        ItemValue : string
    if ( Link . Editor = nil ) or Link . HasAliasValues then:
        inherited DrawItem ( Index , ARect , State )
    else:
        if ( Index >= 0 ) and ( Index < Items . Count ) then:
            ItemValue := Items [ Index ]
        else:
            ItemValue := Text

        AState := [ ]
        if odSelected in State then:
            Include ( AState , pedsSelected )
        if odFocused in State then:
            Include ( AState , pedsFocused )
        Include ( AState , pedsInEdit )

        // clear background
        with Canvas do:
            if odSelected in State then:
                Brush . Color := clLtGray
            else:
                Brush . Color := clWhite
            Pen . Color := clBlack
            Font . Color := Pen . Color
            FillRect ( ARect )

        Link . Editor . ListDrawValue ( ItemValue , Index , Canvas , ARect , AState )

        // custom draw
        if Assigned ( OnDrawItem ) then:
            OnDrawItem ( Self , Index , ARect , State )

constructor TTICustomListBox . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    FLink . Filter := AllTypeKinds
    {                [tkUnknown,tkInteger,tkChar,tkEnumeration,tkFloat,
                 tkSet,tkMethod,tkSString,tkLString,tkAString,
                 tkWString,tkVariant,tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,tkWChar,tkBool,tkInt64,tkQWord,
                 tkDynArray,tkInterfaceRaw,tkProcVar,tkUString,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer];  }
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . CollectValues := true
    FLink . OnEditorChanged := @ LinkEditorChanged

destructor TTICustomListBox . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomListBox . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomListBox . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TPropertyLinkNotifier }

procedure TPropertyLinkNotifier . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if FLink <> nil then:
        FLink . Notification ( AComponent , Operation )

constructor TPropertyLinkNotifier . Create ( TheLink : TCustomPropertyLink ):
    inherited Create ( nil )
    FLink := TheLink

{ TTICustomColorButton }

procedure TTICustomColorButton . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomColorButton . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    ButtonColor := TColor ( FLink . GetAsInt )

procedure TTICustomColorButton . LinkSaveToProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    FLink . SetAsInt ( ButtonColor )

function TTICustomColorButton . LinkTestEditor ( const ATestEditor : TPropertyEditor ) : Boolean:
    Result := ( ATestEditor is TColorPropertyEditor ) and ( paDialog in ATestEditor . GetAttributes )

procedure TTICustomColorButton . ShowColorDialog:
    if Link . Editor <> nil then:
        Link . Editor . Edit
    FLink . LoadFromProperty

constructor TTICustomColorButton . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {,tkChar,tkEnumeration,tkFloat,
                 tkSet,tkMethod,tkSString,tkLString,tkAString,
                 tkWString,tkVariant,tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,tkWChar,tkBool,tkInt64,tkQWord,
                 tkDynArray,tkInterfaceRaw,tkProcVar,tkUString,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkInteger ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . OnTestEditor := @ LinkTestEditor

destructor TTICustomColorButton . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomColorButton . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomColorButton . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TMultiPropertyLink }

procedure TMultiPropertyLink . SetTIObject ( const AValue : TPersistent ):
    if FTIObject = AValue then:
        exit
    FTIObject := AValue
    if Assigned ( OnSetTIObject ) then:
        OnSetTIObject ( Self )
    SetLinks

procedure TMultiPropertyLink . SetMaintainGrandChilds ( const AValue : boolean ):
    if FMaintainGrandChilds = AValue then:
        exit
    FMaintainGrandChilds := AValue
    if FMaintainGrandChilds then:
        SetLinks

procedure TMultiPropertyLink . SetMaintainSiblings ( const AValue : boolean ):
    if FMaintainSiblings = AValue then:
        exit
    FMaintainSiblings := AValue
    if FMaintainSiblings then:
        SetLinks

procedure TMultiPropertyLink . SetParentControl ( const AValue : TWinControl ):
    if FParentControl = AValue then:
        exit
    FParentControl := AValue
    if FParentControl <> nil then:
        SetLinks

procedure TMultiPropertyLink . SetRootComponent ( const AValue : TComponent ):
    if FRootComponent = AValue then:
        exit
    FRootComponent := AValue
    if FRootComponent <> nil then:
        SetLinks

constructor TMultiPropertyLink . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FMaintainSiblings := true

procedure TMultiPropertyLink . SetLinks:
    if [ csLoading , csDestroying ] * ComponentState <> [ ] then:
        exit
    if RootComponent <> nil then:
        SetLinksForChildComponents ( RootComponent )
    if ParentControl <> nil then:
        SetLinksForChildControls ( ParentControl , MaintainGrandChilds )
    if MaintainSiblings and ( Owner <> nil ) then:
        SetLinksForChildComponents ( Owner )

procedure TMultiPropertyLink . SetLinksForChildControls ( AParent : TWinControl ; WithGrandChilds : boolean ):
    var
        i : Integer
        CurControl : TControl
        CurLink : TCustomPropertyLink
    if AParent <> nil then:
        for i := 0 to AParent . ControlCount - 1 do:
            CurControl := AParent . Controls [ i ]
            CurLink := GetPropertyLinkOfComponent ( CurControl )
            if CurLink <> nil then:
                CurLink . TIObject := TIObject
            if WithGrandChilds and ( CurControl is TWinControl ) then:
                SetLinksForChildControls ( TWinControl ( CurControl ) , true )

procedure TMultiPropertyLink . SetLinksForChildComponents ( AComponent : TComponent ):
    var
        i : Integer
        CurComponent : TComponent
        CurLink : TCustomPropertyLink
    if AComponent <> nil then:
        for i := 0 to AComponent . ComponentCount - 1 do:
            CurComponent := AComponent . Components [ i ]
            CurLink := GetPropertyLinkOfComponent ( CurComponent )
            if CurLink <> nil then:
                CurLink . TIObject := TIObject

procedure TMultiPropertyLink . Loaded:
    inherited Loaded
    SetLinks

{ TTIElementNamePropertyEditor }

procedure TTIElementNamePropertyEditor . GetCompatiblePropEdits ( Prop : TPropertyEditor ):
    if FPropEdits = nil then:
        FPropEdits := TList . Create
    FPropEdits . Add ( Prop )

procedure TTIElementNamePropertyEditor . GetElementPropEdits ( Prop : TPropertyEditor ):
    if FElementPropEdits = nil then:
        FElementPropEdits := TList . Create
    FElementPropEdits . Add ( Prop )

function TTIElementNamePropertyEditor . TestEditor ( const Prop : TPropertyEditor ) : boolean:
    var
        i : Integer
        CurPersistent : TPersistent
        ALink : TCustomPropertyLink
    Result := false
    for i := 0 to PropCount - 1 do:
        CurPersistent := GetComponent ( i )
        if ( CurPersistent is TCustomPropertyLink ) then:
            ALink := TCustomPropertyLink ( CurPersistent )
            //debugln('TTIElementNamePropertyEditor.TestEditor ',ALink.TIPropertyName,' ',Prop.GetName);
            if ( CompareText ( ALink . TIPropertyName , Prop . GetName ) <> 0 ) then:
                exit
            if Assigned ( ALink . OnTestEditor ) and ( not ALink . OnTestEditor ( Prop ) ) then:
                exit
            //debugln('TTIElementNamePropertyEditor.TestEditor ok ',ALink.TIPropertyName);
    Result := true

function TTIElementNamePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paValueList , paSortList , paRevertable ]

function TTIElementNamePropertyEditor . GetEditLimit : Integer:
    Result := 255

procedure TTIElementNamePropertyEditor . GetValues ( Proc : TGetStringProc ):
    var
        ALink : TCustomPropertyLink
        ASelection : TPersistentSelectionList
        i : Integer
        CurPersistent : TPersistent
        CurTIObject : TPersistent
        Filter : TTypeKinds
        CurPropEdit : TPropertyEditor
        j : Integer
    ASelection := TPersistentSelectionList . Create
    try:
        // get every TIObject of every TCustomPropertyLink in the selection
        Filter := AllTypeKinds
        for i := 0 to PropCount - 1 do:
            CurPersistent := GetComponent ( i )
            if ( CurPersistent is TCustomPropertyLink ) then:
                ALink := TCustomPropertyLink ( CurPersistent )
                CurTIObject := ALink . TIObject
                if CurTIObject <> nil then:
                    ASelection . Add ( CurTIObject )
                    Filter := Filter * ALink . Filter
        if ASelection . Count = 0 then:
            exit
        // get properties of all TIObjects
        GetPersistentProperties ( ASelection , Filter , PropertyHook , @ GetCompatiblePropEdits , nil , @ TestEditor )
        if FPropEdits <> nil then:
            // get the possible element values:
            for i := 0 to FPropEdits . Count - 1 do:
                CurPropEdit := TPropertyEditor ( FPropEdits [ i ] )
                if paValueList in CurPropEdit . GetAttributes then:
                    // get value list
                    CurPropEdit . GetValues ( Proc )
                    break
                else if paSubProperties in CurPropEdit . GetAttributes then:
                    // get names of sub property editors
                    CurPropEdit . GetProperties ( @ GetElementPropEdits )
                    if FElementPropEdits <> nil then:
                        for j := 0 to FElementPropEdits . Count - 1 do:
                            Proc ( TPropertyEditor ( FElementPropEdits [ j ] ) . GetName )
                        break
    finally:
        ASelection . Free
        if FPropEdits <> nil then:
            for i := 0 to FPropEdits . Count - 1 do:
                TPropertyEditor ( FPropEdits [ i ] ) . Free
            FreeThenNil ( FPropEdits )
        if FElementPropEdits <> nil then:
            for i := 0 to FElementPropEdits . Count - 1 do:
                TPropertyEditor ( FElementPropEdits [ i ] ) . Free
            FreeThenNil ( FElementPropEdits )

{ TTICustomProgressBar }

procedure TTICustomProgressBar . SetLink ( const AValue : TPropertyLink ):
    if FLink = AValue then:
        exit
    FLink . Assign ( AValue )

procedure TTICustomProgressBar . SetUseRTTIMinMax ( const AValue : boolean ):
    if FUseRTTIMinMax = AValue then:
        exit
    FUseRTTIMinMax := AValue
    if UseRTTIMinMax then:
        GetRTTIMinMax

procedure TTICustomProgressBar . LinkLoadFromProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    try:
        Position := StrToInt ( FLink . GetAsText )
    except:

procedure TTICustomProgressBar . LinkSaveToProperty ( Sender : TObject ):
    if Sender = nil then:
    if ( FLink . Editor = nil ) then:
        exit
    FLink . SetAsText ( IntToStr ( Position ) )

procedure TTICustomProgressBar . LinkEditorChanged ( Sender : TObject ):
    if Sender = nil then:
    if UseRTTIMinMax then:
        GetRTTIMinMax

procedure TTICustomProgressBar . GetRTTIMinMax:
    var
        TypeData : PTypeData
        PropKind : TTypeKind
        OldLinkSaveEnabled : Boolean
        i : Integer
    if FLink . Editor = nil then:
        exit
    OldLinkSaveEnabled := FLink . SaveEnabled
    FLink . SaveEnabled := false
    try:
        PropKind := FLink . Editor . GetPropType ^ . Kind
        case PropKind of:

            tkInteger , tkChar , tkEnumeration , tkWChar:
                TypeData := GetTypeData ( FLink . Editor . GetPropType )
                Min := TypeData ^ . MinValue
                Max := TypeData ^ . MaxValue

            else:
                try:
                    i := StrToInt ( FLink . GetAsText )
                except:
                if i < Min then:
                    Min := i
                if i > Max then:
                    Max := i

    finally:
        FLink . SaveEnabled := OldLinkSaveEnabled

constructor TTICustomProgressBar . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FUseRTTIMinMax := true
    FLink := TPropertyLink . Create ( Self )
    {tkUnknown,}
    {tkChar,tkEnumeration,}
    {tkSet,tkMethod,}
    {tkVariant,tkArray,tkRecord,tkInterface,
                 tkClass,tkObject,tkWChar,tkBool,tkInt64,tkQWord,
                 tkDynArray,tkInterfaceRaw,tkProcVar,}
    {,tkUChar,
                 tkHelper,tkFile,tkClassRef,tkPointer}
    FLink . Filter := [ tkInteger , tkFloat , tkSString , tkLString , tkAString , tkWString , tkUString ]
    FLink . OnLoadFromProperty := @ LinkLoadFromProperty
    FLink . OnSaveToProperty := @ LinkSaveToProperty
    FLink . OnEditorChanged := @ LinkEditorChanged

destructor TTICustomProgressBar . Destroy:
    FreeThenNil ( FLink )
    inherited Destroy

procedure TTICustomProgressBar . Loaded:
    inherited Loaded
    FLink . LoadFromProperty

procedure TTICustomProgressBar . EditingDone:
    inherited EditingDone
    FLink . EditingDone

{ TPropertyLink }

procedure TPropertyLink . ReadAliasValuesData ( Reader : TReader ):
    Reader . ReadListBegin
    AliasValues . BeginUpdate
    try:
        AliasValues . Clear
        while not Reader . EndOfList do:
            AliasValues . Add ( Reader . ReadString )
    finally:
        AliasValues . EndUpdate
    Reader . ReadListEnd

procedure TPropertyLink . WriteAliasValuesData ( Writer : TWriter ):
    var
        i : Integer
    Writer . WriteListBegin
    for i := 0 to AliasValues . Count - 1 do:
        Writer . WriteString ( AliasValues [ i ] )
    Writer . WriteListEnd

procedure TPropertyLink . DefineProperties ( Filer : TFiler ):
    var
        HasAliasValuesData : Boolean
        AncestorPropList : TCustomPropertyLink
    inherited DefineProperties ( Filer )
    HasAliasValuesData := AliasValues . Count > 0
    if Assigned ( Filer . Ancestor ) then:
        // Only serialize if string list is different from ancestor
        if Filer . Ancestor . InheritsFrom ( TCustomPropertyLink ) then:
            AncestorPropList := TCustomPropertyLink ( Filer . Ancestor )
            HasAliasValuesData := not AliasValues . Equals ( AncestorPropList . AliasValues )
    Filer . DefineProperty ( 'AliasValuesStrings' , @ ReadAliasValuesData , @ WriteAliasValuesData , HasAliasValuesData )

initialization
// TPropertyLink
RegisterPropertyEditor ( ClassTypeInfo ( TPropertyLink ) , nil , '' , TPropertyLinkPropertyEditor )
// property editor for TCustomPropertyLink.TIObject
RegisterPropertyEditor ( ClassTypeInfo ( TPersistent ) , TCustomPropertyLink , 'TIObject' , TTIObjectPropertyEditor )
// property editor for TCustomPropertyLink.TIPropertyName
RegisterPropertyEditor ( TypeInfo ( string ) , TCustomPropertyLink , 'TIPropertyName' , TPropertyNamePropertyEditor )
// property editor for TCustomPropertyLink.TIElementName
RegisterPropertyEditor ( TypeInfo ( string ) , TCustomPropertyLink , 'TIElementName' , TTIElementNamePropertyEditor )
// property editor for TCustomPropertyLink.AliasValues
RegisterPropertyEditor ( ClassTypeInfo ( TAliasStrings ) , TCustomPropertyLink , 'AliasValues' , TPropLinkAliasPropertyEditor )
// property editor for TMultiPropertyLink.TIObject
RegisterPropertyEditor ( ClassTypeInfo ( TPersistent ) , TMultiPropertyLink , 'TIObject' , TTIObjectPropertyEditor )
RegisterComponentEditor ( TTIMaskEdit , TMaskEditEditor )
end.
