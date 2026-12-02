{ LazReport dialogs control

  Copyright (C) 2012-2014 alexs alexs75.at.yandex.ru

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}

unit LRDialogControls

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , DB , LR_Class , Controls , StdCtrls , CheckLst , LMessages , LCLType , LCLIntf , Buttons , EditBtn , Themes , ButtonPanel , ExtCtrls

type
    TLRDialogControls = class ( TComponent ):

    { TlrVisualControl }

    TlrVisualControl = class ( TfrControl ):
        private
        function GetAutoSize : Boolean
        function GetCaption : string
        function GetColor : TColor
        function GetEnabled : boolean
        function GetFont : TFont
        function GetHint : string
        function GetOnClick : TfrScriptStrings
        procedure SetAutoSize ( AValue : Boolean )
        procedure SetCaption ( AValue : string )
        procedure SetColor ( AValue : TColor )
        procedure SetEnabled ( AValue : boolean )
        procedure SetFont ( AValue : TFont )
        procedure OnClickHandle ( Sender : TObject )
        procedure SetHint ( AValue : string )
        procedure SetOnClick ( AValue : TfrScriptStrings )
        protected
        FControl : TControl
        procedure SetVisible ( AValue : Boolean ); override;
        procedure PaintDesignControl; override;
        procedure SetName ( const AValue : string ); override;
        procedure AfterCreate; override;
        function CreateControl : TControl; virtual; abstract;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        destructor Destroy; override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure UpdateControlPosition; override;
        procedure AttachToParent; override;
        procedure Assign ( Source : TPersistent ); override;
        property Control : TControl read FControl write FControl
        property AutoSize : Boolean read GetAutoSize write SetAutoSize
        property Color : TColor read GetColor write SetColor
        property Caption : string read GetCaption write SetCaption
        property Text : string read GetCaption write SetCaption
        property Font : TFont read GetFont write SetFont
        property Hint : string read GetHint write SetHint
        property OnClick : TfrScriptStrings read GetOnClick write SetOnClick
        published
        property Enabled : boolean read GetEnabled write SetEnabled
    TlrVisualControlClass = class of TlrVisualControl

    { TlrLabel }

    TlrLabel = class ( TlrVisualControl ):
        private
        function GetAlignment : TAlignment
        function GetWordWrap : boolean
        procedure SetAlignment ( AValue : TAlignment )
        procedure SetWordWrap ( AValue : boolean )
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property Alignment : TAlignment read GetAlignment write SetAlignment
        property WordWrap : boolean read GetWordWrap write SetWordWrap
        property AutoSize
        property Color
        property Caption
        property Font
        property Hint
        property OnClick

    { TlrEdit }

    TlrEdit = class ( TlrVisualControl ):
        private
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        published
        property Color
        property Enabled
        property Text
        property Hint
        property OnClick

    { TlrMemo }

    TlrMemo = class ( TlrVisualControl ):
        private
        procedure MemoChange ( Sender : TObject )
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        function GetText : string; override;
        procedure SetText ( AValue : string ); override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        published
        property Color
        property Enabled
        property Memo
        property Hint
        property OnClick

    { TlrButton }

    TlrButton = class ( TlrVisualControl ):
        private
        function GetKind : TBitBtnKind
        procedure SetKind ( AValue : TBitBtnKind )
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property AutoSize
        property Color
        property Enabled
        property Caption
        property Hint
        property Kind : TBitBtnKind read GetKind write SetKind
        property OnClick

    { TlrCheckBox }

    TlrCheckBox = class ( TlrVisualControl ):
        private
        function GetChecked : boolean
        procedure SetChecked ( AValue : boolean )
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        function GetCheckStyle ( ACheck : boolean ) : TThemedButton; virtual;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property AutoSize
        property Color
        property Enabled
        property Caption
        property Hint
        property Checked : boolean read GetChecked write SetChecked
        property OnClick

    { TlrRadioButton }

    TlrRadioButton = class ( TlrCheckBox ):
        protected
        function CreateControl : TControl; override;
        function GetCheckStyle ( ACheck : boolean ) : TThemedButton; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;

    { TlrListBox }

    TlrListBox = class ( TlrVisualControl ):
        private
        function GetItemIndex : integer
        function GetItems : TStrings
        procedure SetItemIndex ( AValue : integer )
        procedure SetItems ( AValue : TStrings )
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property Color
        property Enabled
        property Items : TStrings read GetItems write SetItems
        property ItemIndex : integer read GetItemIndex write SetItemIndex
        property Hint
        property OnClick

    { TlrComboBox }

    TlrComboBox = class ( TlrVisualControl ):
        private
        function GetDropDownCount : integer
        function GetItemIndex : integer
        function GetItems : TStrings
        function GetStyle : TComboBoxStyle
        procedure SetDropDownCount ( AValue : integer )
        procedure SetItemIndex ( AValue : integer )
        procedure SetItems ( AValue : TStrings )
        procedure SetStyle ( AValue : TComboBoxStyle )
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property Color
        property Enabled
        property Text
        property AutoSize
        property Hint
        property Style : TComboBoxStyle read GetStyle write SetStyle
        property Items : TStrings read GetItems write SetItems
        property ItemIndex : integer read GetItemIndex write SetItemIndex
        property DropDownCount : integer read GetDropDownCount write SetDropDownCount
        property OnClick

    { TlrDateEdit }

    TlrDateEdit = class ( TlrVisualControl ):
        private
        function GetDate : TDateTime
        procedure SetDate ( AValue : TDateTime )
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property Color
        property Enabled
        property Hint
        property Date : TDateTime read GetDate write SetDate
        property OnClick

    { TlrButtonPanel }

    TlrButtonPanel = class ( TlrVisualControl ):
        private
        function GetButtonOrder : TButtonOrder
        function GetShowButtons : TPanelButtons
        procedure SetButtonOrder ( AValue : TButtonOrder )
        procedure SetShowButtons ( AValue : TPanelButtons )
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        procedure AfterCreate; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure UpdateControlPosition; override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property ButtonOrder : TButtonOrder read GetButtonOrder write SetButtonOrder default boDefault
        property ShowButtons : TPanelButtons read GetShowButtons write SetShowButtons default DefShowButtons
        property Color
        property Enabled
        property Text
        property Hint
        property OnClick

    { TlrCheckListBox }

    TlrCheckListBox = class ( TlrVisualControl ):
        private
        function GetItemIndex : integer
        function GetItems : TStrings
        function GetItemsCount : integer
        procedure SetItemIndex ( AValue : integer )
        procedure SetItems ( AValue : TStrings )
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        function ExecMetod ( const AName : String ; p1 , p2 , p3 : Variant ; var Val : Variant ) : boolean; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property Color
        property Enabled
        property Items : TStrings read GetItems write SetItems
        property ItemIndex : integer read GetItemIndex write SetItemIndex
        property ItemsCount : integer read GetItemsCount
        property Hint
        property OnClick

    { TlrRadioGroup }

    TlrRadioGroup = class ( TlrVisualControl ):
        private
        function GetItemIndex : integer
        function GetItems : TStrings
        function GetItemsCount : integer
        procedure SetItemIndex ( AValue : integer )
        procedure SetItems ( AValue : TStrings )
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure Assign ( Source : TPersistent ); override;
        published
        property Color
        property Enabled
        property Items : TStrings read GetItems write SetItems
        property ItemIndex : integer read GetItemIndex write SetItemIndex
        property ItemsCount : integer read GetItemsCount
        property Hint
        property OnClick
        property Caption

procedure Register

procedure DoRegsiterControl ( var cmpBMP : TBitmap ; lrClass : TlrVisualControlClass )
implementation

uses typinfo , types , lrDBDialogControls , math , lrFormStorage

{$R lrdialogcontrols_img.res}

procedure Register:
    RegisterComponents ( 'LazReport' , [ TLRDialogControls ] )

var
    lrBMP_LRLabel : TBitmap = nil
    lrBMP_LREdit : TBitmap = nil
    lrBMP_LRButton : TBitmap = nil
    lrBMP_LRCheckBox : TBitmap = nil
    lrBMP_LRComboBox : TBitmap = nil
    lrBMP_LRRadioButton : TBitmap = nil
    lrBMP_LRMemo : TBitmap = nil
    lrBMP_LRListBox : TBitmap = nil
    lrBMP_LRDateEdit : TBitmap = nil
    lrBMP_LRButtonPanel : TBitmap = nil
    lrBMP_LRCheckListBox : TBitmap = nil
    lrBMP_LRRadioGroupBox : TBitmap = nil

procedure DoRegsiterControl ( var cmpBMP : TBitmap ; lrClass : TlrVisualControlClass ):
    if not assigned ( cmpBMP ) then:
        cmpBMP := TBitmap . Create
        cmpBMP . LoadFromResourceName ( HInstance , lrClass . ClassName )
        frRegisterObject ( lrClass , cmpBMP , lrClass . ClassName , nil , otlUIControl , nil )

procedure InitLRComp:
    DoRegsiterControl ( lrBMP_LRLabel , TlrLabel )
    DoRegsiterControl ( lrBMP_LREdit , TlrEdit )
    DoRegsiterControl ( lrBMP_LRMemo , TlrMemo )
    DoRegsiterControl ( lrBMP_LRButton , TlrButton )
    DoRegsiterControl ( lrBMP_LRCheckBox , TlrCheckBox )
    DoRegsiterControl ( lrBMP_LRComboBox , TlrComboBox )
    DoRegsiterControl ( lrBMP_LRRadioButton , TlrRadioButton )
    DoRegsiterControl ( lrBMP_LRListBox , TlrListBox )
    DoRegsiterControl ( lrBMP_LRDateEdit , TlrDateEdit )
    DoRegsiterControl ( lrBMP_LRButtonPanel , TlrButtonPanel )
    DoRegsiterControl ( lrBMP_LRCheckListBox , TlrCheckListBox )
    DoRegsiterControl ( lrBMP_LRRadioGroupBox , TlrRadioGroup )

procedure DoneLRComp:
    if Assigned ( lrBMP_LRLabel ) then:
        FreeAndNil ( lrBMP_LRLabel )
    if Assigned ( lrBMP_LREdit ) then:
        FreeAndNil ( lrBMP_LREdit )
    if Assigned ( lrBMP_LRButton ) then:
        FreeAndNil ( lrBMP_LRButton )
    if Assigned ( lrBMP_LRCheckBox ) then:
        FreeAndNil ( lrBMP_LRCheckBox )
    if Assigned ( lrBMP_LRComboBox ) then:
        FreeAndNil ( lrBMP_LRComboBox )
    if Assigned ( lrBMP_LRRadioButton ) then:
        FreeAndNil ( lrBMP_LRRadioButton )
    if Assigned ( lrBMP_LRMemo ) then:
        FreeAndNil ( lrBMP_LRMemo )
    if Assigned ( lrBMP_LRListBox ) then:
        FreeAndNil ( lrBMP_LRListBox )
    if Assigned ( lrBMP_LRDateEdit ) then:
        FreeAndNil ( lrBMP_LRDateEdit )
    if Assigned ( lrBMP_LRButtonPanel ) then:
        FreeAndNil ( lrBMP_LRButtonPanel )
    if Assigned ( lrBMP_LRCheckListBox ) then:
        FreeAndNil ( lrBMP_LRCheckListBox )
    if Assigned ( lrBMP_LRRadioGroupBox ) then:
        FreeAndNil ( lrBMP_LRRadioGroupBox )

{ TlrRadioGroup }

function TlrRadioGroup . GetItemIndex : integer:
    Result := TRadioGroup ( FControl ) . ItemIndex

function TlrRadioGroup . GetItems : TStrings:
    Result := TRadioGroup ( FControl ) . Items

function TlrRadioGroup . GetItemsCount : integer:
    Result := TRadioGroup ( FControl ) . Items . Count

procedure TlrRadioGroup . SetItemIndex ( AValue : integer ):
    TRadioGroup ( FControl ) . ItemIndex := AValue

procedure TlrRadioGroup . SetItems ( AValue : TStrings ):
    TRadioGroup ( FControl ) . Items := AValue
    if Assigned ( frDesigner ) then:
        frDesigner . Modified := true

procedure TlrRadioGroup . PaintDesignControl:
    var
        AY , aH , i : integer
        S : string

    var
        details , details_chek : TThemedElementDetails
        PaintRect : TRect
        CSize : TSize
    Canvas . Frame3d ( DRect , 1 , bvLowered )
    Canvas . Brush . Color := Color
    // FControl.Color;
    Canvas . FillRect ( DRect )
    Canvas . Font := FControl . Font

    AY := DRect . Top + 3
    aH := Canvas . TextHeight ( 'Wg' )

    if Text <> '' then:
        Canvas . TextRect ( DRect , DRect . Left + 3 , AY , Text )
        inc ( AY , aH + 3 )
    i := 0

    Details := ThemeServices . GetElementDetails ( tbRadioButtonUncheckedNormal )
    details_chek := ThemeServices . GetElementDetails ( tbRadioButtonCheckedNormal )
    // Maybe: CSize := ThemeServices.GetDetailSizeForPPI(Details, Font.PixelsPerInch);
    CSize := ThemeServices . GetDetailSize ( Details )

    while ( AY < DRect . Bottom ) and ( i < TRadioGroup ( FControl ) . Items . Count ) do:
        PaintRect := Bounds ( DRect . Left , AY , CSize . cx , CSize . cy )
        if ItemIndex = i then:
            ThemeServices . DrawElement ( Canvas . Handle , details_chek , PaintRect , nil )
        else:
            ThemeServices . DrawElement ( Canvas . Handle , Details , PaintRect , nil )

        S := TRadioGroup ( FControl ) . Items [ i ]
        Canvas . TextRect ( DRect , DRect . Left + 3 + CSize . cx , AY , S )
        inc ( AY , aH + 3 )
        inc ( i )

function TlrRadioGroup . CreateControl : TControl:
    Result := TRadioGroup . Create ( nil )
    TRadioGroup ( Result ) . OnClick := @ OnClickHandle

constructor TlrRadioGroup . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrRadioGroup'
    AutoSize := false

procedure TlrRadioGroup . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    Items . Text := XML . GetValue ( Path + 'Items/Text/Value' {%H-} , '' )
    ItemIndex := XML . GetValue ( Path + 'ItemIndex/Value' {%H-} , - 1 )

procedure TlrRadioGroup . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'Items/Text/Value' {%H-} , Items . Text )
    XML . SetValue ( Path + 'ItemIndex/Value' {%H-} , ItemIndex )

procedure TlrRadioGroup . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TlrRadioGroup then:
        Items . Assign ( TlrRadioGroup ( Source ) . Items )
        ItemIndex := TlrRadioGroup ( Source ) . ItemIndex

{ TlrCheckListBox }

function TlrCheckListBox . GetItemIndex : integer:
    Result := TCheckListBox ( FControl ) . ItemIndex

function TlrCheckListBox . GetItems : TStrings:
    Result := TCheckListBox ( FControl ) . Items

function TlrCheckListBox . GetItemsCount : integer:
    Result := TCheckListBox ( FControl ) . Items . Count

procedure TlrCheckListBox . SetItemIndex ( AValue : integer ):
    TCheckListBox ( FControl ) . ItemIndex := AValue

procedure TlrCheckListBox . SetItems ( AValue : TStrings ):
    TCheckListBox ( FControl ) . Items := AValue
    if Assigned ( frDesigner ) then:
        frDesigner . Modified := true

procedure TlrCheckListBox . PaintDesignControl:
    var
        AY , aH , i : integer
        S : string

    var
        //  ChkBitmap: TBitmap;
        //  XPos,YPos: Integer;
        details : TThemedElementDetails
        PaintRect : TRect
        CSize : TSize
        //  bmpAlign: TAlignment;
    Canvas . Frame3d ( DRect , 1 , bvLowered )
    Canvas . Brush . Color := FControl . Color
    Canvas . FillRect ( DRect )
    Canvas . Font := FControl . Font
    AY := DRect . Top + 1
    i := 0

    Details := ThemeServices . GetElementDetails ( tbCheckBoxUncheckedNormal )
    // Maybe: CSize := ThemeServices.GetDetailSizeForPPI(Details, Font.PixelsPerInch);
    CSize := ThemeServices . GetDetailSize ( Details )

    aH := Max ( Canvas . TextHeight ( Text ) div 2 , CSize . cy )

    while ( AY < DRect . Bottom ) and ( i < TListBox ( FControl ) . Items . Count ) do:
        PaintRect := Bounds ( DRect . Left , AY , CSize . cx , CSize . cy )
        ThemeServices . DrawElement ( Canvas . Handle , Details , PaintRect , nil )

        S := TCheckListBox ( FControl ) . Items [ i ]
        Canvas . TextRect ( DRect , DRect . Left + 3 + CSize . cx , AY , S )
        inc ( AY , aH + 3 )
        inc ( i )

function TlrCheckListBox . CreateControl : TControl:
    Result := TCheckListBox . Create ( nil )

function TlrCheckListBox . ExecMetod ( const AName : String ; p1 , p2 , p3 : Variant ; var Val : Variant ) : boolean:
    if AName = 'SETINDEXPROPERTY' then:
        if p1 = 'CHECKED' then:
            TCheckListBox ( FControl ) . Checked [ p2 ] := p3
        else if p1 = 'ITEMS' then:
            TCheckListBox ( FControl ) . Items [ p2 ] := p3
    else if AName = 'GETINDEXPROPERTY' then:
        if p1 = 'CHECKED' then:
            Val := TCheckListBox ( FControl ) . Checked [ p2 ]
        else if p1 = 'ITEMS' then:
            Val := TCheckListBox ( FControl ) . Items [ p2 ]
    else if AName = 'ITEMS.ADD' then:
        Val := TCheckListBox ( FControl ) . Items . Add ( frParser . Calc ( P1 ) )
    else if AName = 'ITEMS.DELETE' then:
        TCheckListBox ( FControl ) . Items . Delete ( frParser . Calc ( P1 ) )
    else if AName = 'ITEMS.CLEAR' then:
        TCheckListBox ( FControl ) . Items . Clear
    else if AName = 'ITEMS.INDEXOF' then:
        Val := TCheckListBox ( FControl ) . Items . IndexOf ( frParser . Calc ( P1 ) )

constructor TlrCheckListBox . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrCheckListBox'
    AutoSize := true

procedure TlrCheckListBox . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    Items . Text := XML . GetValue ( Path + 'Items/Text/Value' {%H-} , '' )
    ItemIndex := XML . GetValue ( Path + 'ItemIndex/Value' {%H-} , - 1 )

procedure TlrCheckListBox . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'Items/Text/Value' {%H-} , Items . Text )
    XML . SetValue ( Path + 'ItemIndex/Value' {%H-} , ItemIndex )

procedure TlrCheckListBox . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TlrCheckListBox then:
        Items . Assign ( TlrCheckListBox ( Source ) . Items )
        ItemIndex := TlrCheckListBox ( Source ) . ItemIndex

{ TlrButtonPanel }

function TlrButtonPanel . GetButtonOrder : TButtonOrder:
    Result := TButtonPanel ( FControl ) . ButtonOrder

function TlrButtonPanel . GetShowButtons : TPanelButtons:
    Result := TButtonPanel ( FControl ) . ShowButtons

procedure TlrButtonPanel . SetButtonOrder ( AValue : TButtonOrder ):
    TButtonPanel ( FControl ) . ButtonOrder := AValue

procedure TlrButtonPanel . SetShowButtons ( AValue : TPanelButtons ):
    TButtonPanel ( FControl ) . ShowButtons := AValue

procedure TlrButtonPanel . PaintDesignControl:
    var
        AY , AX , aH , aW , W1 : integer
        R1 : TRect
        i : TPanelButton

        B : TPanelBitBtn
        TR : TTextStyle
    AY := ( DRect . Top + DRect . Bottom ) div 2
    aH := Canvas . TextHeight ( Text ) div 2
    Canvas . Frame3d ( DRect , 1 , bvLowered )
    Canvas . Brush . Color := FControl . Color
    Canvas . FillRect ( DRect )

    R1 := DRect
    R1 . Right := R1 . Right - 6
    R1 . Top := R1 . Top + 6
    R1 . Bottom := R1 . Bottom - 6

    for i := Low ( TPanelButton ) to High ( TPanelButton ) do:
        if i in ShowButtons then:

            case i of:
                pbOK:
                    B := TButtonPanel ( FControl ) . OKButton
                pbCancel:
                    B := TButtonPanel ( FControl ) . CancelButton
                pbClose:
                    B := TButtonPanel ( FControl ) . CloseButton
                pbHelp:
                    B := TButtonPanel ( FControl ) . HelpButton
                else:
                    b := nil
            if Assigned ( B ) then:
                if B . Width <= 0 then:
                    W1 := 75
                else:
                    W1 := B . Width

                R1 . Left := R1 . Right - W1

                DrawFrameControl ( Canvas . Handle , R1 , DFC_BUTTON , DFCS_BUTTONPUSH )

                AX := ( R1 . Left + R1 . Right ) div 2
                AY := ( R1 . Top + R1 . Bottom ) div 2
                aW := Canvas . TextWidth ( B . Caption )
                aH := Canvas . TextHeight ( B . Caption ) div 2

                FillChar ( TR , SizeOf ( TR ) , 0 )
                TR . ShowPrefix := true

                if aW > W1 then:
                    Canvas . TextRect ( R1 , 0 , AY - aH , B . Caption , TR )
                else:
                    Canvas . TextRect ( R1 , AX - ( aW div 2 ) , AY - aH , B . Caption , TR )
            R1 . Right := R1 . Left - 6

function TlrButtonPanel . CreateControl : TControl:
    Result := TButtonPanel . Create ( nil )

procedure TlrButtonPanel . AfterCreate:
    inherited AfterCreate
    FControl . OnClick := nil
    TButtonPanel ( FControl ) . OKButton . OnClick := @ OnClickHandle

constructor TlrButtonPanel . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrButtonPanel'
    AutoSize := true
    UpdateControlPosition

procedure TlrButtonPanel . UpdateControlPosition:
    X := 2
    if Assigned ( OwnerPage ) then:
        Y := OwnerPage . Height - FControl . Height - 4
        Dx := OwnerPage . Width - 8
    else:
        Y := 2
        DX := FControl . Width
    Dy := FControl . Height

procedure TlrButtonPanel . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    RestoreProperty ( 'ButtonOrder' , XML . GetValue ( Path + 'ButtonOrder' , 'boDefault' ) )
    RestoreProperty ( 'ShowButtons' , XML . GetValue ( Path + 'ShowButtons' , 'pbOK, pbCancel, pbClose, pbHelp' ) )
    UpdateControlPosition

procedure TlrButtonPanel . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'ButtonOrder' , GetSaveProperty ( 'ButtonOrder' ) )
    XML . SetValue ( Path + 'ShowButtons' , GetSaveProperty ( 'ShowButtons' ) )

procedure TlrButtonPanel . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TlrButtonPanel then:
        ButtonOrder := TlrButtonPanel ( Source ) . ButtonOrder
        ShowButtons := TlrButtonPanel ( Source ) . ShowButtons

{ TlrDateEdit }

function TlrDateEdit . GetDate : TDateTime:
    Result := TDateEdit ( FControl ) . Date

procedure TlrDateEdit . SetDate ( AValue : TDateTime ):
    TDateEdit ( FControl ) . Date := AValue

procedure TlrDateEdit . PaintDesignControl:
    var
        AY , aH : integer
        R1 : TRect
    AY := ( DRect . Top + DRect . Bottom ) div 2
    aH := Canvas . TextHeight ( Text ) div 2
    Canvas . Frame3d ( DRect , 1 , bvLowered )
    Canvas . Brush . Color := FControl . Color
    Canvas . FillRect ( DRect )
    Canvas . Font := FControl . Font
    Canvas . TextRect ( DRect , DRect . Left + 3 , AY - aH , Text )

    R1 := DRect
    R1 . Left := R1 . Right - 16
    DrawFrameControl ( Canvas . Handle , R1 , DFC_BUTTON , DFCS_BUTTONPUSH )

function TlrDateEdit . CreateControl : TControl:
    Result := TDateEdit . Create ( nil )

constructor TlrDateEdit . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrDateEdit'
    AutoSize := true

procedure TlrDateEdit . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )

procedure TlrDateEdit . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )

procedure TlrDateEdit . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TlrDateEdit then:
        Date := TlrDateEdit ( Source ) . Date

{ TlrListBox }

function TlrListBox . GetItemIndex : integer:
    Result := TListBox ( FControl ) . ItemIndex

function TlrListBox . GetItems : TStrings:
    Result := TListBox ( FControl ) . Items

procedure TlrListBox . SetItemIndex ( AValue : integer ):
    TListBox ( FControl ) . ItemIndex := AValue

procedure TlrListBox . SetItems ( AValue : TStrings ):
    TListBox ( FControl ) . Items := AValue
    if Assigned ( frDesigner ) then:
        frDesigner . Modified := true

procedure TlrListBox . PaintDesignControl:
    var
        AY , aH , i : integer
        S : string
    aH := Canvas . TextHeight ( Text ) div 2
    Canvas . Frame3d ( DRect , 1 , bvLowered )
    Canvas . Brush . Color := FControl . Color
    Canvas . FillRect ( DRect )
    Canvas . Font := FControl . Font
    AY := DRect . Top + 1
    i := 0
    while ( AY < DRect . Bottom ) and ( i < TListBox ( FControl ) . Items . Count ) do:
        S := TListBox ( FControl ) . Items [ i ]
        Canvas . TextRect ( DRect , DRect . Left + 3 , AY , S )
        inc ( AY , aH + 3 )
        inc ( i )

function TlrListBox . CreateControl : TControl:
    Result := TListBox . Create ( nil )

constructor TlrListBox . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrListBox'
    AutoSize := true

procedure TlrListBox . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    Items . Text := XML . GetValue ( Path + 'Items/Text/Value' {%H-} , '' )
    ItemIndex := XML . GetValue ( Path + 'ItemIndex/Value' {%H-} , - 1 )

procedure TlrListBox . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'Items/Text/Value' {%H-} , Items . Text )
    XML . SetValue ( Path + 'ItemIndex/Value' {%H-} , ItemIndex )

procedure TlrListBox . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TlrListBox then:
        Items . Assign ( TlrListBox ( Source ) . Items )
        ItemIndex := TlrListBox ( Source ) . ItemIndex

{ TlrMemo }

procedure TlrMemo . MemoChange ( Sender : TObject ):
    if Assigned ( FControl ) then:
        TMemo ( FControl ) . Lines . Assign ( Memo )

procedure TlrMemo . PaintDesignControl:
    var
        AY , aH , i : integer
        S : string
    aH := Canvas . TextHeight ( Text ) div 2
    Canvas . Frame3d ( DRect , 1 , bvLowered )
    Canvas . Brush . Color := FControl . Color
    Canvas . FillRect ( DRect )
    Canvas . Font := FControl . Font
    AY := DRect . Top + 1
    i := 0
    while ( AY < DRect . Bottom ) and ( i < TMemo ( FControl ) . Lines . Count ) do:
        S := TMemo ( FControl ) . Lines [ i ]
        Canvas . TextRect ( DRect , DRect . Left + 3 , AY , S )
        inc ( AY , aH + 3 )
        inc ( i )

function TlrMemo . CreateControl : TControl:
    Result := TMemo . Create ( nil )

function TlrMemo . GetText : string:
    Result := TMemo ( FControl ) . Lines . Text

procedure TlrMemo . SetText ( AValue : string ):
    TMemo ( FControl ) . Lines . Text := AValue

constructor TlrMemo . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrMemo'
    Memo . OnChange := @ MemoChange

procedure TlrMemo . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )

procedure TlrMemo . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )

{ TlrRadioButton }

function TlrRadioButton . CreateControl : TControl:
    Result := TRadioButton . Create ( nil )

function TlrRadioButton . GetCheckStyle ( ACheck : boolean ) : TThemedButton:
    if ACheck then:
        Result := tbRadioButtonCheckedNormal
    else:
        Result := tbRadioButtonUncheckedNormal

constructor TlrRadioButton . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrRadioButton'

{ TlrComboBox }

function TlrComboBox . GetDropDownCount : integer:
    Result := TComboBox ( FControl ) . DropDownCount

function TlrComboBox . GetItemIndex : integer:
    Result := TComboBox ( FControl ) . ItemIndex

function TlrComboBox . GetItems : TStrings:
    Result := TComboBox ( FControl ) . Items

function TlrComboBox . GetStyle : TComboBoxStyle:
    Result := TComboBox ( FControl ) . Style

procedure TlrComboBox . SetDropDownCount ( AValue : integer ):
    TComboBox ( FControl ) . DropDownCount := AValue

procedure TlrComboBox . SetItemIndex ( AValue : integer ):
    TComboBox ( FControl ) . ItemIndex := AValue

procedure TlrComboBox . SetItems ( AValue : TStrings ):
    TComboBox ( FControl ) . Items := AValue
    if Assigned ( frDesigner ) then:
        frDesigner . Modified := true

procedure TlrComboBox . SetStyle ( AValue : TComboBoxStyle ):
    TComboBox ( FControl ) . Style := AValue

procedure TlrComboBox . PaintDesignControl:
    var
        AY , aH : integer
        R1 : TRect
    AY := ( DRect . Top + DRect . Bottom ) div 2
    aH := Canvas . TextHeight ( Text ) div 2
    Canvas . Frame3d ( DRect , 1 , bvLowered )
    Canvas . Brush . Color := FControl . Color
    Canvas . FillRect ( DRect )
    Canvas . Font := FControl . Font
    Canvas . TextRect ( DRect , DRect . Left + 3 , AY - aH , Text )

    R1 := DRect
    R1 . Left := R1 . Right - 16
    DrawFrameControl ( Canvas . Handle , R1 , DFC_BUTTON , DFCS_BUTTONPUSH )

function TlrComboBox . CreateControl : TControl:
    Result := TComboBox . Create ( nil )

constructor TlrComboBox . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrComboBox'
    AutoSize := true

procedure TlrComboBox . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    Items . Text := XML . GetValue ( Path + 'Items/Text/Value' {%H-} , '' )
    RestoreProperty ( 'Style' , XML . GetValue ( Path + 'Style/Value' , 'csDropDown' ) )
    ItemIndex := XML . GetValue ( Path + 'ItemIndex/Value' {%H-} , - 1 )
    DropDownCount := XML . GetValue ( Path + 'DropDownCount/Value' {%H-} , DropDownCount )

procedure TlrComboBox . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'Items/Text/Value' {%H-} , Items . Text )
    XML . SetValue ( Path + 'Style/Value' , GetSaveProperty ( 'Style' ) )
    XML . SetValue ( Path + 'ItemIndex/Value' {%H-} , ItemIndex )
    XML . SetValue ( Path + 'DropDownCount/Value' {%H-} , DropDownCount )

procedure TlrComboBox . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TlrComboBox then:
        Style := TlrComboBox ( Source ) . Style
        Items . Assign ( TlrComboBox ( Source ) . Items )
        ItemIndex := TlrComboBox ( Source ) . ItemIndex
        DropDownCount := TlrComboBox ( Source ) . DropDownCount

{ TlrCheckBox }

type
    THackChekBox = class ( TCustomCheckBox )

function TlrCheckBox . GetChecked : boolean:
    Result := THackChekBox ( FControl ) . Checked

procedure TlrCheckBox . SetChecked ( AValue : boolean ):
    THackChekBox ( FControl ) . Checked := AValue

procedure TlrCheckBox . PaintDesignControl:
    var
        AX , AY , aW , aH : integer
        CSize : TSize
        PaintRect : TRect
        details : TThemedElementDetails
    Details := ThemeServices . GetElementDetails ( GetCheckStyle ( Checked ) )
    // Maybe: CSize := ThemeServices.GetDetailSizeForPPI(Details, Font.PixelsPerInch);
    CSize := ThemeServices . GetDetailSize ( Details )
    PaintRect . Left := DRect . Left
    PaintRect . Top := ( DRect . Top + DRect . Bottom - CSize . cy ) div 2
    PaintRect := Bounds ( PaintRect . Left , PaintRect . Top , CSize . cx , CSize . cy )
    ThemeServices . DrawElement ( Canvas . Handle , Details , PaintRect , nil )

    AX := DRect . Left + CSize . cx + 2
    AY := ( DRect . Top + DRect . Bottom ) div 2
    //  aW:=Canvas.TextWidth(Caption);
    aH := Canvas . TextHeight ( Caption ) div 2
    Canvas . TextRect ( DRect , AX , AY - aH , Caption )

function TlrCheckBox . CreateControl : TControl:
    Result := TCheckBox . Create ( nil )

function TlrCheckBox . GetCheckStyle ( ACheck : boolean ) : TThemedButton:
    if ACheck then:
        Result := tbCheckBoxCheckedNormal
    else:
        Result := tbCheckBoxUncheckedNormal

constructor TlrCheckBox . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrCheckBox'
    AutoSize := true

procedure TlrCheckBox . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    Checked := XML . GetValue ( Path + 'Checked/Value' {%H-} , false )

procedure TlrCheckBox . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'Checked/Value' {%H-} , Checked )

procedure TlrCheckBox . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TlrCheckBox then:
        Checked := TlrCheckBox ( Source ) . Checked

{ TlrButton }

function TlrButton . GetKind : TBitBtnKind:
    Result := TBitBtn ( FControl ) . Kind

procedure TlrButton . SetKind ( AValue : TBitBtnKind ):
    TBitBtn ( FControl ) . Kind := AValue

procedure TlrButton . PaintDesignControl:
    var
        AX , AY , aW , aH : integer
    DrawFrameControl ( Canvas . Handle , DRect , DFC_BUTTON , DFCS_BUTTONPUSH )
    AX := ( DRect . Left + DRect . Right ) div 2
    AY := ( DRect . Top + DRect . Bottom ) div 2
    aW := Canvas . TextWidth ( Caption )
    aH := Canvas . TextHeight ( Caption ) div 2
    if aW > Width then:
        Canvas . TextRect ( DRect , 0 , AY - aH , Caption )
    else:
        Canvas . TextRect ( DRect , AX - ( aW div 2 ) , AY - aH , Caption )

function TlrButton . CreateControl : TControl:
    Result := TBitBtn . Create ( nil )
    Result . AutoSize := true

constructor TlrButton . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrButton'

procedure TlrButton . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    RestoreProperty ( 'Kind' , XML . GetValue ( Path + 'Kind/Value' , 'bkCustom' ) )

procedure TlrButton . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'Kind/Value' , GetSaveProperty ( 'Kind' ) )

procedure TlrButton . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TlrButton then:
        Kind := TlrButton ( Source ) . Kind

{ TlrEdit }

procedure TlrEdit . PaintDesignControl:
    var
        AY , aH : integer
    AY := ( DRect . Top + DRect . Bottom ) div 2
    aH := Canvas . TextHeight ( Text ) div 2
    Canvas . Frame3d ( DRect , 1 , bvLowered )
    Canvas . Brush . Color := FControl . Color
    Canvas . FillRect ( DRect )
    Canvas . Font := FControl . Font
    Canvas . TextRect ( DRect , DRect . Left + 3 , AY - aH , Text )

function TlrEdit . CreateControl : TControl:
    Result := TEdit . Create ( nil )

constructor TlrEdit . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrEdit'

procedure TlrEdit . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    Text := XML . GetValue ( Path + 'Text/Value' {%H-} , '' )

procedure TlrEdit . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'Text/Value' {%H-} , Text )

{ TlrLabel }

function TlrLabel . GetAlignment : TAlignment:
    Result := TLabel ( FControl ) . Alignment

function TlrLabel . GetWordWrap : boolean:
    Result := TLabel ( FControl ) . WordWrap

procedure TlrLabel . SetAlignment ( AValue : TAlignment ):
    TLabel ( FControl ) . Alignment := AValue

procedure TlrLabel . SetWordWrap ( AValue : boolean ):
    TLabel ( FControl ) . WordWrap := AValue

procedure TlrLabel . PaintDesignControl:
    var
        AY , aH : integer
    AY := ( DRect . Top + DRect . Bottom ) div 2
    aH := Canvas . TextHeight ( Text ) div 2
    Canvas . Brush . Color := FControl . Color
    Canvas . FillRect ( DRect )
    Canvas . Font := FControl . Font
    Canvas . TextRect ( DRect , DRect . Left + 3 , AY - aH , Text )

function TlrLabel . CreateControl : TControl:
    Result := TLabel . Create ( nil )

constructor TlrLabel . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrLabel'

procedure TlrLabel . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    WordWrap := XML . GetValue ( Path + 'WordWrap/Value' {%H-} , false )
    RestoreProperty ( 'Alignment' , XML . GetValue ( Path + 'Alignment/Value' , '' ) )

procedure TlrLabel . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'WordWrap/Value' {%H-} , WordWrap )
    XML . SetValue ( Path + 'Alignment/Value' , GetSaveProperty ( 'Alignment' ) )

procedure TlrLabel . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TlrLabel then:
        Alignment := TlrLabel ( Source ) . Alignment
        WordWrap := TlrLabel ( Source ) . WordWrap

{ TlrVisualControl }

procedure TlrVisualControl . SetColor ( AValue : TColor ):
    FControl . Color := AValue
    Invalidate

function TlrVisualControl . GetAutoSize : Boolean:
    Result := FControl . AutoSize

function TlrVisualControl . GetCaption : string:
    Result := FControl . Caption

function TlrVisualControl . GetColor : TColor:
    Result := FControl . Color

function TlrVisualControl . GetEnabled : boolean:
    Result := FControl . Enabled

function TlrVisualControl . GetFont : TFont:
    Result := FControl . Font

function TlrVisualControl . GetHint : string:
    Result := FControl . Hint

function TlrVisualControl . GetOnClick : TfrScriptStrings:
    Result := Script

procedure TlrVisualControl . SetAutoSize ( AValue : Boolean ):
    FControl . AutoSize := AValue

procedure TlrVisualControl . SetCaption ( AValue : string ):
    FControl . Caption := AValue
    {  DX:=FControl.Width;
  DY:=FControl.Height;}
    Invalidate

procedure TlrVisualControl . SetEnabled ( AValue : boolean ):
    FControl . Enabled := AValue
    Invalidate

procedure TlrVisualControl . SetFont ( AValue : TFont ):
    FControl . Font := AValue
    Invalidate

procedure TlrVisualControl . OnClickHandle ( Sender : TObject ):
    var
        FSaveView : TfrView
        FSavePage : TfrPage
        CmdList , ErrorList : TStringList
        FSaveBand : TfrBand
    if ( DocMode = dmPrinting ) and ( Script . Count > 0 ) and ( Trim ( Script . Text ) <> '' ) and ( Assigned ( CurReport ) ) then:
        FSaveView := CurView
        FSavePage := CurPage
        FSaveBand := CurBand

        CmdList := TStringList . Create
        ErrorList := TStringList . Create
        try:
            CurView := Self
            CurPage := OwnerPage
            CurBand := nil
            frInterpretator . PrepareScript ( Script , CmdList , ErrorList )
            frInterpretator . DoScript ( CmdList )
        finally:
            CurPage := FSavePage
            CurView := FSaveView
            CurBand := FSaveBand
            FreeAndNil ( CmdList )
            FreeAndNil ( ErrorList )

procedure TlrVisualControl . SetHint ( AValue : string ):
    FControl . Hint := AValue

procedure TlrVisualControl . SetOnClick ( AValue : TfrScriptStrings ):
    Script := AValue

procedure TlrVisualControl . SetVisible ( AValue : Boolean ):
    inherited SetVisible ( AValue )
    FControl . Visible := AValue

procedure TlrVisualControl . PaintDesignControl:
    var
        AY , aH : integer
        S : string
    AY := ( DRect . Top + DRect . Bottom ) div 2
    aH := Canvas . TextHeight ( Text ) div 2
    Canvas . Brush . Color := clRed
    Canvas . FillRect ( DRect )
    Canvas . Font := FControl . Font
    Canvas . TextRect ( DRect , DRect . Left + 3 , AY - aH , Name )

procedure TlrVisualControl . SetName ( const AValue : string ):
    inherited SetName ( AValue )
    FControl . Name := Name

procedure TlrVisualControl . UpdateControlPosition:
    FControl . Left := round ( Left )
    FControl . Top := round ( Top ) - 20
    //Header width
    FControl . Width := round ( Width )
    FControl . Height := round ( Height )

procedure TlrVisualControl . AttachToParent:
    FControl . Parent := OwnerForm

procedure TlrVisualControl . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TlrVisualControl then:
        AutoSize := TlrVisualControl ( Source ) . AutoSize
        Color := TlrVisualControl ( Source ) . Color
        Caption := TlrVisualControl ( Source ) . Caption
        Text := TlrVisualControl ( Source ) . Text
        Font := TlrVisualControl ( Source ) . Font
        Hint := TlrVisualControl ( Source ) . Hint
        OnClick := TlrVisualControl ( Source ) . OnClick

procedure TlrVisualControl . AfterCreate:
    inherited AfterCreate
    if Assigned ( FControl ) then:
        FControl . OnClick := @ OnClickHandle

constructor TlrVisualControl . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    FControl := CreateControl
    if Assigned ( FControl ) then:
        x := FControl . Left
        Y := FControl . Top
        DX := FControl . Width
        DY := FControl . Height

destructor TlrVisualControl . Destroy:
    FControl . Free
    FControl := nil
    inherited Destroy

procedure TlrVisualControl . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    Enabled := XML . GetValue ( Path + 'Enabled/Value' {%H-} , true )
    Font . Name := XML . GetValue ( Path + 'Font/Name/Value' , 'Arial' )
    // todo chk
    Font . Size := XML . GetValue ( Path + 'Font/Size/Value' {%H-} , 10 )
    // todo chk
    RestoreProperty ( 'CharSet' , XML . GetValue ( Path + 'Font/Charset/Value' , '' ) , Font )
    RestoreProperty ( 'Style' , XML . GetValue ( Path + 'Font/Style/Value' , '' ) , Font )
    Font . Color := StringToColor ( XML . GetValue ( Path + 'Font/Color/Value' , 'clBlack' ) )
    // todo chk
    Caption := XML . GetValue ( Path + 'Caption/Value' {%H-} , '' )
    AutoSize := XML . GetValue ( Path + 'AutoSize/Value' {%H-} , true )
    Color := StringToColor ( XML . GetValue ( Path + 'Color/Value' , 'clNone' ) )
    Hint := XML . GetValue ( Path + 'Hint/Value' {%H-} , '' )
    if StreamMode = smDesigning then:
        OnClick . Text := XML . GetValue ( Path + 'Event/OnClick/Value' , '' )

procedure TlrVisualControl . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'Enabled/Value' {%H-} , Enabled )
    XML . SetValue ( Path + 'Font/Name/Value' , Font . Name )
    XML . SetValue ( Path + 'Font/Size/Value' {%H-} , Font . Size )
    XML . SetValue ( Path + 'Font/Color/Value' , ColorToString ( Font . Color ) )
    XML . SetValue ( Path + 'Font/Charset/Value' , GetSaveProperty ( 'CharSet' , Font ) )
    XML . SetValue ( Path + 'Font/Style/Value' , GetSaveProperty ( 'Style' , Font ) )
    XML . SetValue ( Path + 'Caption/Value' {%H-} , Caption )
    XML . SetValue ( Path + 'AutoSize/Value' {%H-} , AutoSize )
    XML . SetValue ( Path + 'Color/Value' , ColorToString ( Color ) )
    XML . SetValue ( Path + 'Hint/Value' {%H-} , Hint )

    if StreamMode = smDesigning then:
        if IsPublishedProp ( self , 'OnClick' ) then:
            XML . SetValue ( Path + 'Event/OnClick/Value' , OnClick . Text )

initialization
InitLRComp

finalization
DoneLRComp
end.
