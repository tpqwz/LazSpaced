{
 ***************************************************************************
                              groupededit.pas
                              ---------------

 Provied a base class where a TCustomMaskedit (derived) control is
 grouped inside a TCustomControl with a TControl derived class.

 The objective of this baseclass is to forward all relevant methods and
 properties of TCustomMaskEdit.
 Grouping the controls inside a TCustomControl is done, so that the
 resulting control will properly align and anchor.

 Initial implementation 2016 by Bart Broersma


               Component Library Extended dialogs Controls


 ***************************************************************************

 *****************************************************************************
 *                                                                           *
 *  This file is part of the Lazarus Component Library (LCL)                 *
 *  See the file COPYING.modifiedLGPL.txt, included in this distribution,    *
 *  for details about the copyright.                                         *
 *                                                                           *
 *  This program is distributed in the hope that it will be useful,          *
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of           *
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.                     *
 *                                                                           *
 *****************************************************************************


}
unit GroupedEdit

{$mode objfpc}
{$H+}

//{$I lcl_defines.inc}

interface

uses Classes , SysUtils , Types , LResources , LCLStrConsts , LCLType , LMessages , Graphics , Controls , Forms , Dialogs , StdCtrls , Buttons , Menus , MaskEdit

type

    { TGEEdit }

    TGEEdit = class ( TCustomMaskedit ):
        public
        function PerformTab ( ForwardTab : boolean ) : boolean; override;

    TGEEditClass = class of TGEEdit

    { TCustomAbstractGroupedEdit }

    TCustomAbstractGroupedEdit = class ( TCustomControl ):
        private
        FAutoSizeHeightIsEditHeight : Boolean
        FBuddy : TControl
        FDirectInput : Boolean
        FEdit : TGEEdit
        FFocusOnBuddyClick : Boolean
        FInitialColor : TColor
        FIsReadOnly : Boolean
        FLayout : TLeftRight
        FSpacing : Integer
        //Forwarded events from FBuddy
        FOnBuddyClick : TNotifyEvent
        //Forwarded events from FEdit
        FOnEditClick : TNotifyEvent
        FOnEditChange : TNotifyEvent
        FOnEditContextPopup : TContextPopupEvent
        FOnEditDblClick : TNotifyEvent
        FOnEditDragDrop : TDragDropEvent
        FOnEditDragOver : TDragOverEvent
        FOnEditEditingDone : TNotifyEvent
        FOnEditEndDrag : TEndDragEvent
        FOnEditExit : TNotifyEvent
        FOnEditKeyDown : TKeyEvent
        FOnEditKeyPress : TKeyPressEvent
        FOnEditEnter : TNotifyEvent
        FOnEditKeyUp : TKeyEvent
        FOnEditMouseDown : TMouseEvent
        FOnEditMouseUp : TMouseEvent
        FOnEditMouseEnter : TNotifyEvent
        FOnEditMouseLeave : TNotifyEvent
        FOnEditMouseMove : TMouseMoveEvent
        FOnEditMouseWheel : TMouseWheelEvent
        FOnEditMouseWheelUp : TMouseWheelUpDownEvent
        FOnEditMouseWheelDown : TMouseWheelUpDownEvent
        FOnEditStartDrag : TStartDragEvent
        FOnEditUtf8KeyPress : TUtf8KeyPressEvent

        function GetAlignment : TAlignment
        function GetAutoSelect : Boolean
        function GetAutoSelected : Boolean
        function GetCanUndo : Boolean
        function GetCaretPos : TPoint
        function GetCharCase : TEditCharCase
        function GetColor : TColor
        function GetDirectInput : Boolean
        function GetEchoMode : TEchoMode
        function GetEditMask : String
        function GetEditText : string
        function GetHideSelection : Boolean
        function GetIsMasked : Boolean
        function GetMaxLength : Integer
        function GetModified : Boolean
        function GetNumbersOnly : Boolean
        function GetParentColor : Boolean
        function GetPasswordChar : char
        function GetReadOnly : Boolean
        function GetSelLength : Integer
        function GetSelStart : Integer
        function GetSelText : String
        function GetTabStop : Boolean
        function GetTextHint : TTranslateString

        procedure InternalOnBuddyClick ( Sender : TObject )
        procedure InternalOnEditClick ( Sender : TObject )
        procedure InternalOnEditDblClick ( Sender : TObject )
        procedure InternalOnEditChange ( Sender : TObject )
        procedure InternalOnEditContextPopup ( Sender : TObject ; MousePos : TPoint ; var Handled : Boolean )
        procedure InternalOnEditDragDrop ( Sender , Source : TObject ; X , Y : Integer )
        procedure InternalOnEditDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean )
        procedure InternalOnEditEditingDone ( Sender : TObject )
        procedure InternalOnEditEnter ( Sender : TObject )
        procedure InternalOnEditExit ( Sender : TObject )
        procedure InternalOnEditEndDrag ( Sender , Target : TObject ; X , Y : Integer )
        procedure InternalOnEditKeyDown ( Sender : TObject ; var Key : word ; Shift : TShiftState )
        procedure InternalOnEditKeyPress ( Sender : TObject ; var Key : char )
        procedure InternalOnEditKeyUp ( Sender : TObject ; var Key : word ; Shift : TShiftState )
        procedure InternalOnEditMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure InternalOnEditMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure InternalOnEditMouseEnter ( Sender : TObject )
        procedure InternalOnEditMouseLeave ( Sender : TObject )
        procedure InternalOnEditMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer )
        procedure InternalOnEditMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean )
        procedure InternalOnEditMouseWheelUp ( Sender : TObject ; Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean )
        procedure InternalOnEditMouseWheelDown ( Sender : TObject ; Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean )
        procedure InternalOnEditUtf8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char )
        procedure InternalOnEditStartDrag ( Sender : TObject ; var DragObject : TDragObject )

        procedure SetAlignment ( AValue : TAlignment )
        procedure SetAutoSelect ( AValue : Boolean )
        procedure SetAutoSelected ( AValue : Boolean )
        procedure SetCaretPos ( AValue : TPoint )
        procedure SetCharCase ( AValue : TEditCharCase )
        procedure SetEchoMode ( AValue : TEchoMode )
        procedure SetEditMask ( AValue : String )
        procedure SetEditText ( AValue : string )
        procedure SetHideSelection ( AValue : Boolean )
        procedure SetLayout ( AValue : TLeftRight )
        procedure SetMaxLength ( AValue : Integer )
        procedure SetModified ( AValue : Boolean )
        procedure SetNumbersOnly ( AValue : Boolean )
        procedure SetParentColor ( AValue : Boolean )
        procedure SetPasswordChar ( AValue : char )
        procedure SetPopupMenu ( AValue : TPopupMenu )
        procedure SetReadOnly ( AValue : Boolean )
        procedure SetSelLength ( AValue : Integer )
        procedure SetSelStart ( AValue : Integer )
        procedure SetSelText ( AValue : String )
        procedure SetSpacing ( const Value : integer )
        procedure SetTabStop ( AValue : Boolean )
        procedure SetTextHint ( AValue : TTranslateString )
        protected
        class procedure WSRegisterClass; override;
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        function CreateBuddy : TControl; virtual;
        function CreateEditor : TGEEdit; virtual;
        procedure FocusAndMaybeSelectAll
        function GetEditorClassType : TGEEditClass; virtual;
        function GetBuddyClassType : TControlClass; virtual; abstract;
        class function GetControlClassDefaultSize : TSize; override;
        procedure SetDirectInput ( AValue : Boolean ); virtual;
        function RealGetText : TCaption; override;
        procedure RealSetText ( const AValue : TCaption ); override;
        function GetEditPopupMenu : TPopupMenu
        function GetBuddyCaption : TCaption
        function GetBuddyCursor : TCursor
        function GetBuddyHint : TTranslateString
        function GetBuddyWidth : Integer
        function GetBuddyVisible : Boolean
        procedure SetBuddyCaption ( AValue : TCaption )
        procedure SetBuddyCursor ( AValue : TCursor )
        procedure SetBuddyHint ( AValue : TTranslateString )
        procedure SetBuddyWidth ( AValue : Integer )
        procedure SetBuddyVisible ( AValue : Boolean )

        procedure BuddyClick; virtual;
        procedure DoEnter; override;
        procedure EditChange; virtual;
        procedure EditClick; virtual;
        procedure EditContextPopup ( MousePos : TPoint ; var Handled : Boolean ); virtual;
        procedure EditDblClick; virtual;
        procedure EditDragDrop ( Source : TObject ; X , Y : Integer ); virtual;
        procedure EditDragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ); virtual;
        procedure EditEditingDone; virtual;
        procedure EditEndDrag ( Target : TObject ; X , Y : Integer ); virtual;
        procedure EditEnter; virtual;
        procedure EditExit; virtual;
        procedure EditKeyDown ( var Key : word ; Shift : TShiftState ); virtual;
        procedure EditKeyPress ( var Key : char ); virtual;
        procedure EditKeyUp ( var Key : word ; Shift : TShiftState ); virtual;
        procedure EditMouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); virtual;
        procedure EditMouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); virtual;
        procedure EditMouseEnter; virtual;
        procedure EditMouseLeave; virtual;
        procedure EditMouseMove ( Shift : TShiftState ; X , Y : Integer ); virtual;
        procedure EditMouseWheel ( Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean )
        procedure EditMouseWheelUp ( Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean ); virtual;
        procedure EditMouseWheelDown ( Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean ); virtual;
        procedure EditUtf8KeyPress ( var UTF8Key : TUTF8Char ); virtual;
        procedure EditStartDrag ( var DragObject : TDragObject ); virtual;
        procedure UpdateSpacing
        procedure CheckCursor
        procedure CMParentColorChanged ( var Message : TLMessage ); message CM_PARENTCOLORCHANGED;
        function EditCanModify : Boolean; virtual;
        procedure GetSel ( out _SelStart : Integer ; out _SelStop : Integer )
        function GetSpacing : Integer; virtual;
        procedure SetSel ( const _SelStart : Integer ; _SelStop : Integer )
        procedure Loaded; override;
        procedure Reset; virtual;
        procedure SetAutoSize ( AValue : Boolean ); override;
        procedure SetColor ( AValue : TColor ); reintroduce;
        procedure SetCursor ( AValue : TCursor ); override;
        procedure ShouldAutoAdjust ( var AWidth , AHeight : Boolean ); override;
        property AutoSelect : Boolean read GetAutoSelect write SetAutoSelect default True
        property AutoSelected : Boolean read GetAutoSelected write SetAutoSelected
        property Buddy : TControl read FBuddy
        property BuddyCaption : TCaption read GetBuddyCaption write SetBuddyCaption
        property BuddyCursor : TCursor read GetBuddyCursor write SetBuddyCursor default crDefault
        property BuddyHint : TTranslateString read GetBuddyHint write SetBuddyHint
        property BuddyWidth : Integer read GetBuddyWidth write SetBuddyWidth
        property DirectInput : Boolean read GetDirectInput write SetDirectInput default True
        property BaseEditor : TGEEdit read FEdit
        property EditMask : String read GetEditMask write SetEditMask
        property EditText : string read GetEditText write SetEditText
        property FocusOnBuddyClick : Boolean read FFocusOnBuddyClick write FFocusOnBuddyClick default False
        property IsMasked : Boolean read GetIsMasked
        property Layout : TLeftRight read FLayout write SetLayout default taLeftJustify
        property Spacing : Integer read GetSpacing write SetSpacing default 0

        //Derived classes should implement there own (readonly) Edit property, so that it will have the correct classtype
        //Derived classes should implement a (readonly) property that returns the buddy with the correct classtype (e.g. TSpeedButton)

        property OnBuddyClick : TNotifyEvent read FOnBuddyClick write FOnBuddyClick
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure SetFocus; override;
        function Focused : Boolean; override;
        procedure Clear
        procedure ClearSelection; virtual;
        procedure CopyToClipboard; virtual;
        procedure CutToClipboard; virtual;
        procedure PasteFromClipboard; virtual;
        procedure SelectAll
        procedure Undo; virtual;
        procedure ValidateEdit; virtual;
        property Autosize default True
        property AutoSizeHeightIsEditHeight : Boolean read FAutoSizeHeightIsEditHeight write FAutoSizeHeightIsEditHeight default True
        property Alignment : TAlignment read GetAlignment write SetAlignment default taLeftJustify
        property CanUndo : Boolean read GetCanUndo
        property CaretPos : TPoint read GetCaretPos write SetCaretPos
        property CharCase : TEditCharCase read GetCharCase write SetCharCase default ecNormal
        property Color : TColor read GetColor write SetColor stored True default {$ifdef UseCLDefault} clDefault {$else} clWindow {$endif}
        property ParentColor : Boolean read GetParentColor write SetParentColor default False
        property EchoMode : TEchoMode read GetEchoMode write SetEchoMode default emNormal
        property HideSelection : Boolean read GetHideSelection write SetHideSelection default False
        property MaxLength : Integer read GetMaxLength write SetMaxLength
        property Modified : Boolean read GetModified write SetModified
        property NumbersOnly : Boolean read GetNumbersOnly write SetNumbersOnly default False
        property PasswordChar : char read GetPasswordChar write SetPasswordChar
        property PopupMenu : TPopupMenu read GetEditPopupMenu write SetPopupMenu
        property ReadOnly : Boolean read GetReadOnly write SetReadOnly default False
        property SelLength : Integer read GetSelLength write SetSelLength
        property SelStart : Integer read GetSelStart write SetSelStart
        property SelText : String read GetSelText write SetSelText
        property TabStop : Boolean read GetTabStop write SetTabStop default True
        property Text
        property TextHint : TTranslateString read GetTextHint write SetTextHint

        property OnChange : TNotifyEvent read FOnEditChange write FOnEditChange
        property OnClick : TNotifyEvent read FOnEditClick write FOnEditClick
        property OnContextPopup : TContextPopupEvent read FOnEditContextPopup write FOnEditContextPopup
        property OnDblClick : TNotifyEvent read FOnEditDblClick write FOnEditDblClick
        property OnDragDrop : TDragDropEvent read FOnEditDragDrop write FOnEditDragDrop
        property OnDragOver : TDragOverEvent read FOnEditDragOver write FOnEditDragOver
        property OnEditingDone : TNotifyEvent read FOnEditEditingDone write FOnEditEditingDone
        property OnEndDrag : TEndDragEvent read FOnEditEndDrag write FOnEditEndDrag
        property OnEnter : TNotifyEvent read FOnEditEnter write FOnEditEnter
        property OnExit : TNotifyEvent read FOnEditExit write FOnEditExit
        property OnMouseDown : TMouseEvent read FOnEditMouseDown write FOnEditMouseDown
        property OnKeyPress : TKeyPressEvent read FOnEditKeyPress write FOnEditKeyPress
        property OnKeyDown : TKeyEvent read FOnEditKeyDown write FOnEditKeyDown
        property OnKeyUp : TKeyEvent read FOnEditKeyUp write FOnEditKeyUp
        property OnMouseEnter : TNotifyEvent read FOnEditMouseEnter write FOnEditMouseEnter
        property OnMouseLeave : TNotifyEvent read FOnEditMouseLeave write FOnEditMouseLeave
        property OnMouseMove : TMouseMoveEvent read FOnEditMouseMove write FOnEditMouseMove
        property OnMouseWheel : TMouseWheelEvent read FOnEditMouseWheel write FOnEditMouseWheel
        property OnMouseWheelUp : TMouseWheelUpDownEvent read FOnEditMouseWheelUp write FOnEditMouseWheelUp
        property OnMouseWheelDown : TMouseWheelUpDownEvent read FOnEditMouseWheelDown write FOnEditMouseWheelDown
        property OnMouseUp : TMouseEvent read FOnEditMouseUp write FOnEditMouseUp
        property OnStartDrag : TStartDragEvent read FOnEditStartDrag write FOnEditStartDrag
        property OnUtf8KeyPress : TUtf8KeyPressEvent read FOnEditUtf8KeyPress write FOnEditUtf8KeyPress

    { TAbstractGroupedEdit }

    TAbstractGroupedEdit = class ( TCustomAbstractGroupedEdit ):
        public
        property AutoSelected
        published
        property NumbersOnly
        property Action
        property AutoSelect
        property AutoSizeHeightIsEditHeight
        property AutoSize default True
        property Align
        property Alignment
        property Anchors
        property BiDiMode
        property BorderSpacing
        property BorderStyle default bsNone
        property BuddyCaption
        property BuddyCursor
        property BuddyHint
        property BuddyWidth
        property CharCase
        property Color
        property Constraints
        property Cursor
        property DirectInput
        property EchoMode
        property Enabled
        property FocusOnBuddyClick
        property Font
        //    property HideSelection;
        property Hint
        property Layout
        property MaxLength
        property ParentBiDiMode
        property ParentColor
        property ParentFont
        property ParentShowHint
        property PasswordChar
        property PopupMenu
        property ReadOnly
        property ShowHint
        property Spacing
        property TabOrder
        property TabStop
        property Text
        property TextHint
        property Visible
        {events }
        //property OnBuddyClick;
        property OnChange
        property OnClick
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnContextPopup
        property OnEditingDone
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnStartDrag
        property OnUTF8KeyPress

implementation

{ TGEEdit }

function TGEEdit . PerformTab ( ForwardTab : boolean ) : boolean:
    //if not Forward then inherited PerFormTab will set focus to the owning
    //TCustomAbstractGroupedEdit, which immediately transfers the focus back to the TGEEdit
    //so let TCustomAbstractGroupedEdit do the Performtab in this case
    if ForwardTab then:
        Result := inherited PerformTab ( ForwardTab )
    else:
        if Owner is TCustomAbstractGroupedEdit then:
            Result := TCustomAbstractGroupedEdit ( Owner ) . PerformTab ( ForwardTab )
        else:
            Result := False

{ TCustomAbstractGroupedEdit }

procedure TCustomAbstractGroupedEdit . InternalOnBuddyClick ( Sender : TObject ):
    BuddyClick

procedure TCustomAbstractGroupedEdit . InternalOnEditChange ( Sender : TObject ):
    if not ( csLoading in ComponentState ) then:
        EditChange

procedure TCustomAbstractGroupedEdit . InternalOnEditContextPopup ( Sender : TObject ; MousePos : TPoint ; var Handled : Boolean ):
    EditContextPopup ( MousePos , Handled )

procedure TCustomAbstractGroupedEdit . InternalOnEditClick ( Sender : TObject ):
    EditClick

procedure TCustomAbstractGroupedEdit . InternalOnEditDblClick ( Sender : TObject ):
    EditDblClick

procedure TCustomAbstractGroupedEdit . InternalOnEditDragDrop ( Sender , Source : TObject ; X , Y : Integer ):
    EditDragDrop ( Source , X , Y )

procedure TCustomAbstractGroupedEdit . InternalOnEditDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    EditDragOver ( Source , X , Y , State , Accept )

procedure TCustomAbstractGroupedEdit . InternalOnEditEditingDone ( Sender : TObject ):
    EditEditingDone

procedure TCustomAbstractGroupedEdit . InternalOnEditEndDrag ( Sender , Target : TObject ; X , Y : Integer ):
    EditEndDrag ( Target , X , Y )

procedure TCustomAbstractGroupedEdit . InternalOnEditEnter ( Sender : TObject ):
    EditEnter

procedure TCustomAbstractGroupedEdit . InternalOnEditExit ( Sender : TObject ):
    EditExit

procedure TCustomAbstractGroupedEdit . InternalOnEditKeyDown ( Sender : TObject ; var Key : word ; Shift : TShiftState ):
    EditKeyDown ( Key , Shift )

procedure TCustomAbstractGroupedEdit . InternalOnEditKeyPress ( Sender : TObject ; var Key : char ):
    EditKeyPress ( Key )

procedure TCustomAbstractGroupedEdit . InternalOnEditKeyUp ( Sender : TObject ; var Key : word ; Shift : TShiftState ):
    EditKeyUp ( Key , Shift )

procedure TCustomAbstractGroupedEdit . InternalOnEditMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    EditMouseDown ( Button , Shift , X , Y )

procedure TCustomAbstractGroupedEdit . InternalOnEditMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    EditMouseUp ( Button , Shift , X , Y )

procedure TCustomAbstractGroupedEdit . InternalOnEditMouseEnter ( Sender : TObject ):
    EditMouseEnter

procedure TCustomAbstractGroupedEdit . InternalOnEditMouseLeave ( Sender : TObject ):
    EditMouseLeave

procedure TCustomAbstractGroupedEdit . InternalOnEditMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
    EditMouseMove ( Shift , X , Y )

procedure TCustomAbstractGroupedEdit . InternalOnEditMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean ):
    EditMouseWheel ( Shift , WheelDelta , MousePos , Handled )

procedure TCustomAbstractGroupedEdit . InternalOnEditMouseWheelUp ( Sender : TObject ; Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean ):
    EditMouseWheelUp ( Shift , MousePos , Handled )

procedure TCustomAbstractGroupedEdit . InternalOnEditMouseWheelDown ( Sender : TObject ; Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean ):
    EditMouseWheelDown ( Shift , MousePos , Handled )

procedure TCustomAbstractGroupedEdit . InternalOnEditUtf8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char ):
    EditUtf8KeyPress ( UTF8Key )

procedure TCustomAbstractGroupedEdit . InternalOnEditStartDrag ( Sender : TObject ; var DragObject : TDragObject ):
    EditStartDrag ( DragObject )

function TCustomAbstractGroupedEdit . GetCanUndo : Boolean:
    Result := FEdit . CanUndo

function TCustomAbstractGroupedEdit . GetCaretPos : TPoint:
    Result := FEdit . CaretPos

function TCustomAbstractGroupedEdit . GetEditPopupMenu : TPopupMenu:
    Result := FEdit . PopupMenu

procedure TCustomAbstractGroupedEdit . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        EditPreferredHeight : integer
    EditPreferredHeight := 0
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )
    FEdit . CalculatePreferredSize ( PreferredWidth , EditPreferredHeight , WithThemeSpace )

    if FAutoSizeHeightIsEditHeight then:
        PreferredHeight := EditPreferredHeight
    PreferredWidth := 0

function TCustomAbstractGroupedEdit . GetReadOnly : Boolean:
    Result := FIsReadOnly

function TCustomAbstractGroupedEdit . GetSelLength : Integer:
    Result := FEdit . SelLength

function TCustomAbstractGroupedEdit . GetSelStart : Integer:
    Result := FEdit . SelStart

function TCustomAbstractGroupedEdit . GetSelText : String:
    Result := FEdit . SelText

function TCustomAbstractGroupedEdit . GetSpacing : Integer:
    Result := FSpacing

function TCustomAbstractGroupedEdit . GetTabStop : Boolean:
    Result := FEdit . TabStop

function TCustomAbstractGroupedEdit . RealGetText : TCaption:
    Result := FEdit . Text

function TCustomAbstractGroupedEdit . GetTextHint : TTranslateString:
    Result := FEdit . TextHint

procedure TCustomAbstractGroupedEdit . FocusAndMaybeSelectAll:
    FEdit . SetFocus
    if AutoSelect then:
        FEdit . SelectAll
    else:
        FEdit . SelStart := MaxInt

function TCustomAbstractGroupedEdit . GetAlignment : TAlignment:
    Result := FEdit . Alignment

function TCustomAbstractGroupedEdit . GetAutoSelect : Boolean:
    Result := FEdit . AutoSelect

function TCustomAbstractGroupedEdit . GetAutoSelected : Boolean:
    Result := FEdit . AutoSelected

function TCustomAbstractGroupedEdit . GetBuddyCaption : TCaption:
    Result := FBuddy . Caption

function TCustomAbstractGroupedEdit . GetBuddyCursor : TCursor:
    Result := FBuddy . Cursor

function TCustomAbstractGroupedEdit . GetBuddyHint : TTranslateString:
    Result := FBuddy . Hint

function TCustomAbstractGroupedEdit . GetBuddyWidth : Integer:
    Result := FBuddy . Width

function TCustomAbstractGroupedEdit . GetBuddyVisible : Boolean:
    Result := FBuddy . Visible

procedure TCustomAbstractGroupedEdit . SetBuddyHint ( AValue : TTranslateString ):
    FBuddy . Hint := AValue

procedure TCustomAbstractGroupedEdit . SetBuddyWidth ( AValue : Integer ):
    FBuddy . Width := AValue

procedure TCustomAbstractGroupedEdit . SetBuddyVisible ( AValue : Boolean ):
    FBuddy . Visible := AValue

procedure TCustomAbstractGroupedEdit . SetCaretPos ( AValue : TPoint ):
    FEdit . CaretPos := AValue

function TCustomAbstractGroupedEdit . GetCharCase : TEditCharCase:
    Result := FEdit . CharCase

function TCustomAbstractGroupedEdit . GetDirectInput : Boolean:
    Result := FDirectInput

function TCustomAbstractGroupedEdit . GetEchoMode : TEchoMode:
    Result := FEdit . EchoMode

function TCustomAbstractGroupedEdit . GetEditMask : String:
    Result := FEdit . EditMask

function TCustomAbstractGroupedEdit . GetEditText : string:
    Result := FEdit . EditText

function TCustomAbstractGroupedEdit . GetColor : TColor:
    Result := FEdit . Color

function TCustomAbstractGroupedEdit . GetHideSelection : Boolean:
    Result := FEdit . HideSelection

function TCustomAbstractGroupedEdit . GetIsMasked : Boolean:
    Result := FEdit . IsMasked

function TCustomAbstractGroupedEdit . GetMaxLength : Integer:
    Result := FEdit . MaxLength

function TCustomAbstractGroupedEdit . GetModified : Boolean:
    Result := FEdit . Modified

function TCustomAbstractGroupedEdit . GetNumbersOnly : Boolean:
    Result := FEdit . NumbersOnly

function TCustomAbstractGroupedEdit . GetParentColor : Boolean:
    Result := FEdit . ParentColor

function TCustomAbstractGroupedEdit . GetPasswordChar : char:
    Result := FEdit . PasswordChar

procedure TCustomAbstractGroupedEdit . SetAlignment ( AValue : TAlignment ):
    FEdit . Alignment := AValue

procedure TCustomAbstractGroupedEdit . SetAutoSelect ( AValue : Boolean ):
    FEdit . AutoSelect := AValue

procedure TCustomAbstractGroupedEdit . SetAutoSelected ( AValue : Boolean ):
    FEdit . AutoSelected := AValue

procedure TCustomAbstractGroupedEdit . SetAutoSize ( AValue : Boolean ):
    if AutoSize = AValue then:
        Exit
    inherited SetAutosize ( AValue )
    //FButton.AutoSize := AValue;
    FEdit . AutoSize := AValue

procedure TCustomAbstractGroupedEdit . SetBuddyCaption ( AValue : TCaption ):
    FBuddy . Caption := AValue

procedure TCustomAbstractGroupedEdit . SetBuddyCursor ( AValue : TCursor ):
    FBuddy . Cursor := AValue

class function TCustomAbstractGroupedEdit . GetControlClassDefaultSize : TSize:
    Result . CX := 80 + 23
    //as TCustomEdit + TCustomSpeedButton
    Result . CY := 23
    //as TCustomEdit

procedure TCustomAbstractGroupedEdit . SetCharCase ( AValue : TEditCharCase ):
    FEdit . CharCase := AValue

procedure TCustomAbstractGroupedEdit . SetDirectInput ( AValue : Boolean ):
    FDirectInput := AValue
    FEdit . ReadOnly := ( ( not FDirectInput ) or ( FIsReadOnly ) )

procedure TCustomAbstractGroupedEdit . SetEchoMode ( AValue : TEchoMode ):
    FEdit . EchoMode := AValue

procedure TCustomAbstractGroupedEdit . SetEditMask ( AValue : String ):
    FEdit . EditMask := AValue

procedure TCustomAbstractGroupedEdit . SetEditText ( AValue : string ):
    FEdit . EditText := AValue

procedure TCustomAbstractGroupedEdit . SetColor ( AValue : TColor ):
    if ( csLoading in ComponentState ) then:
        FInitialColor := AValue
    else:
        FEdit . Color := AValue

procedure TCustomAbstractGroupedEdit . SetCursor ( AValue : TCursor ):
    if Cursor = AValue then:
        Exit
    inherited SetCursor ( AValue )
    FEdit . Cursor := AValue

procedure TCustomAbstractGroupedEdit . ShouldAutoAdjust ( var AWidth , AHeight : Boolean ):
    AWidth := True
    AHeight := not AutoSize

procedure TCustomAbstractGroupedEdit . SetFocus:
    FEdit . SetFocus

procedure TCustomAbstractGroupedEdit . SetHideSelection ( AValue : Boolean ):
    FEdit . HideSelection := AValue

procedure TCustomAbstractGroupedEdit . SetLayout ( AValue : TLeftRight ):
    if ( FLayout = AValue ) then:
        Exit
    FLayout := AValue
    DisableAlign
    UpdateSpacing
    case FLayout of:
        taLeftJustify:
            FBuddy . Align := alRight
        taRightJustify:
            FBuddy . Align := alLeft
    EnableAlign

procedure TCustomAbstractGroupedEdit . SetMaxLength ( AValue : Integer ):
    FEdit . MaxLength := AValue

procedure TCustomAbstractGroupedEdit . SetModified ( AValue : Boolean ):
    FEdit . Modified := AValue

procedure TCustomAbstractGroupedEdit . SetNumbersOnly ( AValue : Boolean ):
    FEdit . NumbersOnly := AValue

procedure TCustomAbstractGroupedEdit . SetParentColor ( AValue : Boolean ):
    FEdit . ParentColor := AValue

procedure TCustomAbstractGroupedEdit . SetPasswordChar ( AValue : char ):
    FEdit . PasswordChar := AValue

procedure TCustomAbstractGroupedEdit . SetPopupMenu ( AValue : TPopupMenu ):
    var
        OldPopupMenu : TPopupMenu
    OldPopupMenu := FEdit . PopupMenu
    FEdit . PopupMenu := AValue
    //users can assign a different popupmenu to the buddy if so desired, if that is the case, don't touch it
    if ( FBuddy . PopupMenu = OldPopupMenu ) then:
        FBuddy . PopupMenu := AValue

procedure TCustomAbstractGroupedEdit . RealSetText ( const AValue : TCaption ):
    FEdit . Text := AValue

procedure TCustomAbstractGroupedEdit . BuddyClick:
    //debugln(['TCustomAbstractGroupedEdit.BuddyClick: Assigned(FOnBuddyClick)=',Assigned(FOnBuddyClick)]);
    if ReadOnly then:
        Exit
    if Assigned ( FOnBuddyClick ) then:
        FOnBuddyClick ( Self )
    //derived controls that override BuddyClick typically run a dialog after calling inherited,
    //in that case selecting the text now does not make sense at all (and looks silly)
    //it's up to the derived control to implement this focus and select if wanted
    if TMethod ( @ Self . BuddyClick ) . Code = Pointer ( @ TCustomAbstractGroupedEdit . BuddyClick ) then:
        if FocusOnBuddyClick then:
            FocusAndMaybeSelectAll

procedure TCustomAbstractGroupedEdit . DoEnter:
    inherited DoEnter
    if not ( csDesigning in ComponentState ) then:
        FEdit . SetFocus

procedure TCustomAbstractGroupedEdit . EditChange:
    if Assigned ( FOnEditChange ) then:
        FOnEditChange ( Self )

procedure TCustomAbstractGroupedEdit . EditClick:
    if Assigned ( FOnEditClick ) then:
        FOnEditClick ( Self )

procedure TCustomAbstractGroupedEdit . EditContextPopup ( MousePos : TPoint ; var Handled : Boolean ):
    if Assigned ( FOnEditContextPopup ) then:
        FOnEditContextPopup ( Self , MousePos , Handled )

procedure TCustomAbstractGroupedEdit . EditDblClick:
    if Assigned ( FOnEditDblClick ) then:
        FOnEditDblClick ( Self )

procedure TCustomAbstractGroupedEdit . EditDragDrop ( Source : TObject ; X , Y : Integer ):
    if Assigned ( FOnEditDragDrop ) then:
        FOnEditDragDrop ( Self , Source , X , Y )

procedure TCustomAbstractGroupedEdit . EditDragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    Accept := Assigned ( FOnEditDragOver )
    if Accept then:
        FOnEditDragOver ( Self , Source , X , Y , State , Accept )

procedure TCustomAbstractGroupedEdit . EditEditingDone:
    if Assigned ( FOnEditEditingDone ) then:
        FOnEditEditingDone ( Self )

procedure TCustomAbstractGroupedEdit . EditEndDrag ( Target : TObject ; X , Y : Integer ):
    if Assigned ( FOnEditEndDrag ) then:
        FOnEditEndDrag ( Self , Target , X , Y )

procedure TCustomAbstractGroupedEdit . EditEnter:
    if Assigned ( FOnEditEnter ) then:
        FOnEditEnter ( Self )

procedure TCustomAbstractGroupedEdit . EditExit:
    if Assigned ( FOnEditExit ) then:
        FOnEditExit ( Self )

procedure TCustomAbstractGroupedEdit . EditKeyDown ( var Key : word ; Shift : TShiftState ):
    if Assigned ( FOnEditKeyDown ) then:
        FOnEditKeyDown ( Self , Key , Shift )

procedure TCustomAbstractGroupedEdit . EditKeyPress ( var Key : char ):
    if Assigned ( FOnEditKeyPress ) then:
        FOnEditKeyPress ( Self , Key )

procedure TCustomAbstractGroupedEdit . EditKeyUp ( var Key : word ; Shift : TShiftState ):
    if Assigned ( FOnEditKeyUp ) then:
        FOnEditKeyUp ( Self , Key , Shift )

procedure TCustomAbstractGroupedEdit . EditMouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if Assigned ( FOnEditMouseDown ) then:
        FOnEditMouseDown ( Self , Button , Shift , X , Y )

procedure TCustomAbstractGroupedEdit . EditMouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if Assigned ( FOnEditMouseUp ) then:
        FOnEditMouseUp ( Self , Button , Shift , X , Y )

procedure TCustomAbstractGroupedEdit . EditMouseEnter:
    if Assigned ( FOnEditMouseEnter ) then:
        FOnEditMouseEnter ( Self )

procedure TCustomAbstractGroupedEdit . EditMouseLeave:
    if Assigned ( FOnEditMouseLeave ) then:
        FOnEditMouseLeave ( Self )

procedure TCustomAbstractGroupedEdit . EditMouseMove ( Shift : TShiftState ; X , Y : Integer ):
    if Assigned ( FOnEditMouseMove ) then:
        FOnEditMouseMove ( Self , Shift , X , Y )

procedure TCustomAbstractGroupedEdit . EditMouseWheel ( Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean ):
    if Assigned ( FOnEditMouseWheel ) then:
        FOnEditMouseWheel ( Self , Shift , WheelDelta , MousePos , Handled )

procedure TCustomAbstractGroupedEdit . EditMouseWheelUp ( Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean ):
    if Assigned ( FOnEditMouseWheelUp ) then:
        FOnEditMouseWheelUp ( Self , Shift , MousePos , Handled )

procedure TCustomAbstractGroupedEdit . EditMouseWheelDown ( Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean ):
    if Assigned ( FOnEditMouseWheelDown ) then:
        FOnEditMouseWheelDown ( Self , Shift , MousePos , Handled )

procedure TCustomAbstractGroupedEdit . EditUtf8KeyPress ( var UTF8Key : TUTF8Char ):
    if Assigned ( FOnEditUtf8KeyPress ) then:
        FOnEditUtf8KeyPress ( Self , Utf8Key )

procedure TCustomAbstractGroupedEdit . EditStartDrag ( var DragObject : TDragObject ):
    if Assigned ( FOnEditStartDrag ) then:
        FOnEditStartDrag ( Self , DragObject )

procedure TCustomAbstractGroupedEdit . CheckCursor:
    FEdit . CheckCursor

procedure TCustomAbstractGroupedEdit . CMParentColorChanged ( var Message : TLMessage ):
    if inherited ParentColor then:
        inherited SetColor ( Parent . Color )
        inherited ParentColor := True

function TCustomAbstractGroupedEdit . EditCanModify : Boolean:
    Result := FEdit . EditCanModify

procedure TCustomAbstractGroupedEdit . GetSel ( out _SelStart : Integer ; out _SelStop : Integer ):
    FEdit . GetSel ( _SelStart , _SelStop )

procedure TCustomAbstractGroupedEdit . SetSel ( const _SelStart : Integer ; _SelStop : Integer ):
    FEdit . SetSel ( _SelStart , _SelStop )

procedure TCustomAbstractGroupedEdit . Loaded:
    inherited Loaded
    {
    inherited Loaded sends a CM_PARENTFONTCHANGED message, which then
    also sets FEdit's color, which is undesired.
  }
    UpdateSpacing
    if GetColor <> FInitialColor then:
        SetColor ( FInitialColor )

procedure TCustomAbstractGroupedEdit . Reset:
    FEdit . Reset

procedure TCustomAbstractGroupedEdit . SetReadOnly ( AValue : Boolean ):
    FIsReadOnly := AValue
    FEdit . ReadOnly := AValue or ( not DirectInput )
    FBuddy . Enabled := not FIsReadOnly and Enabled

procedure TCustomAbstractGroupedEdit . SetSelLength ( AValue : Integer ):
    FEdit . SelLength := AValue

procedure TCustomAbstractGroupedEdit . SetSelStart ( AValue : Integer ):
    FEdit . SelStart := AValue

procedure TCustomAbstractGroupedEdit . SetSelText ( AValue : String ):
    FEdit . SelText := AValue

procedure TCustomAbstractGroupedEdit . SetSpacing ( const Value : integer ):
    if ( Value = FSpacing ) then:
        Exit
    FSpacing := Value
    if not ( csLoading in ComponentState ) then:
        UpdateSpacing

procedure TCustomAbstractGroupedEdit . SetTabStop ( AValue : Boolean ):
    FEdit . TabStop := AValue

procedure TCustomAbstractGroupedEdit . SetTextHint ( AValue : TTranslateString ):
    FEdit . TextHint := AValue

class procedure TCustomAbstractGroupedEdit . WSRegisterClass:
    inherited WSRegisterClass
    RegisterPropertyToSkip ( TCustomAbstractGroupedEdit , 'TextHintFontColor' , 'Used in a previous version of Lazarus' , '' )
    RegisterPropertyToSkip ( TCustomAbstractGroupedEdit , 'TextHintFontStyle' , 'Used in a previous version of Lazarus' , '' )

procedure TCustomAbstractGroupedEdit . UpdateSpacing:
    if ( FBuddy = nil ) or not FBuddy . Visible then:
        FEdit . BorderSpacing . Right := 0
        FEdit . BorderSpacing . Left := 0
    else if ( FLayout = taLeftJustify ) then:
        FEdit . BorderSpacing . Right := FSpacing
        FEdit . BorderSpacing . Left := 0
    else:
        FEdit . BorderSpacing . Right := 0
        FEdit . BorderSpacing . Left := FSpacing

function TCustomAbstractGroupedEdit . CreateBuddy : TControl:
    Result := GetBuddyClassType . Create ( Self )

function TCustomAbstractGroupedEdit . CreateEditor : TGEEdit:
    Result := GetEditorClassType . Create ( Self )

function TCustomAbstractGroupedEdit . GetEditorClassType : TGEEditClass:
    Result := TGEEdit

constructor TCustomAbstractGroupedEdit . Create ( AOwner : TComponent ):
    var
        B : TBitmap
    AutoSizeHeightIsEditHeight := True
    FEdit := CreateEditor
    FBuddy := CreateBuddy
    inherited Create ( AOwner )
    ControlStyle := ControlStyle + [ csNoFocus ]
    FEdit . ParentColor := False
    FInitialColor := {$ifdef UseCLDefault} clDefault {$else} clWindow {$endif}
    BorderStyle := bsNone
    FLayout := taLeftjustify
    FDirectInput := True
    FIsReadOnly := False
    TabStop := True
    inherited TabStop := False
    FocusOnBuddyClick := False
    FSpacing := 0
    SetInitialBounds ( 0 , 0 , GetControlClassDefaultSize . CX , GetControlClassDefaultSize . CY )

    FBuddy . Align := alRight
    FBuddy . OnClick := @ InternalOnBuddyClick
    FBuddy . Parent := Self

    with FEdit do:
        Align := alClient
        ParentColor := False
        ParentFont := True

        AutoSelect := True
        Alignment := taLeftJustify
        ReadOnly := False

        OnChange := @ InternalOnEditChange
        OnClick := @ InternalOnEditClick
        OnContextPopup := @ InternalOnEditContextPopup
        OnDblClick := @ InternalOnEditDblClick
        OnDragDrop := @ InternalOnEditDragDrop
        OnDragOver := @ InternalOnEditDragOver
        OnEditingDone := @ InternalOnEditEditingDone
        OnEndDrag := @ InternalOnEditEndDrag
        OnExit := @ InternalOnEditExit
        OnEnter := @ InternalOnEditEnter
        OnKeyDown := @ InternalOnEditKeyDown
        OnKeyPress := @ InternalOnEditKeyPress
        OnKeyUp := @ InternalOnEditKeyUp
        OnMouseDown := @ InternalOnEditMouseDown
        OnMouseUp := @ InternalOnEditMouseUp
        OnMouseEnter := @ InternalOnEditMouseEnter
        OnMouseLeave := @ InternalOnEditMouseLeave
        OnMouseMove := @ InternalOnEditMouseMove
        OnMouseWheel := @ InternalOnEditMouseWheel
        OnMouseWheelUp := @ InternalOnEditMouseWheelUp
        OnMouseWheelDown := @ InternalOnEditMouseWheelDown
        OnStartDrag := @ InternalOnEditStartDrag
        OnUtf8KeyPress := @ InternalOnEditUtf8KeyPress
    FEdit . Parent := Self
    AutoSize := True
    Color := {$ifdef UseCLDefault} clDefault {$else} clWindow {$endif}
    inherited ParentColor := True
    //don't want to see the container if Parent's color changes

destructor TCustomAbstractGroupedEdit . Destroy:
    inherited Destroy

function TCustomAbstractGroupedEdit . Focused : Boolean:
    Result := FEdit . Focused

procedure TCustomAbstractGroupedEdit . Clear:
    FEdit . Clear

procedure TCustomAbstractGroupedEdit . ClearSelection:
    FEdit . ClearSelection

procedure TCustomAbstractGroupedEdit . CopyToClipboard:
    FEdit . CopyToClipboard

procedure TCustomAbstractGroupedEdit . CutToClipboard:
    FEdit . CutToClipBoard

procedure TCustomAbstractGroupedEdit . PasteFromClipboard:
    FEdit . PasteFromClipBoard

procedure TCustomAbstractGroupedEdit . SelectAll:
    FEdit . SelectAll

procedure TCustomAbstractGroupedEdit . Undo:
    FEdit . Undo

procedure TCustomAbstractGroupedEdit . ValidateEdit:
    FEdit . ValidateEdit

end.
