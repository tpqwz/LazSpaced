{ /***************************************************************************
                               checklst.pas
                               ------------

                   Initial Revision  : Thu Jun 19 CST 2003

 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit CheckLst

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
uses Classes , SysUtils , Math , LCLType , LCLIntf , Graphics , LMessages , LResources , Controls , StdCtrls , GraphType , ProjResProc

type
    TCheckListClicked = procedure ( Sender : TObject ; Index : integer ) of object

    { TCustomCheckListBox }

    TCustomCheckListBox = class ( TCustomListBox ):
        private
        FAllowGrayed : Boolean
        FHeaderBackgroundColor : TColor
        FHeaderColor : TColor
        FItemDataOffset : Integer
        FOnClickCheck : TNotifyEvent
        FOnItemClick : TCheckListClicked
        // deprecated in v3.99
        function GetChecked ( const AIndex : Integer ) : Boolean
        function GetHeader ( AIndex : Integer ) : Boolean
        function GetItemEnabled ( AIndex : Integer ) : Boolean
        function GetState ( AIndex : Integer ) : TCheckBoxState
        procedure SetChecked ( const AIndex : Integer ; const AValue : Boolean )
        procedure SendItemState ( const AIndex : Integer ; const AState : TCheckBoxState )
        procedure SendItemEnabled ( const AIndex : Integer ; const AEnabled : Boolean )
        procedure SendItemHeader ( const AIndex : Integer ; const AHeader : Boolean )
        procedure DoChange ( var Msg : TLMessage ); message LM_CHANGED;
        procedure SetHeader ( AIndex : Integer ; const AValue : Boolean )
        procedure SetHeaderBackgroundColor ( AValue : TColor )
        procedure SetHeaderColor ( AValue : TColor )
        procedure SetItemEnabled ( AIndex : Integer ; const AValue : Boolean )
        procedure SetState ( AIndex : Integer ; const AValue : TCheckBoxState )
        protected
        class procedure WSRegisterClass; override;
        procedure AssignItemDataToCache ( const AIndex : Integer ; const AData : Pointer ); override;
        procedure AssignCacheToItemData ( const AIndex : Integer ; const AData : Pointer ); override;
        procedure DrawItem ( AIndex : Integer ; ARect : TRect ; State : TOwnerDrawState ); override;
        function GetCachedDataSize : Integer; override;
        function GetCheckWidth : Integer
        procedure DefineProperties ( Filer : TFiler ); override;
        procedure ReadData ( Stream : TStream )
        procedure WriteData ( Stream : TStream )
        procedure ClickCheck; virtual;
        // deprecated in V3.99
        procedure ItemClick ( const AIndex : Integer ); virtual; deprecated 'Use ClickCheck instead';
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure FontChanged ( Sender : TObject ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        function CalculateStandardItemHeight : Integer; override;
        procedure Toggle ( AIndex : Integer )
        procedure CheckAll ( AState : TCheckBoxState ; aAllowGrayed : Boolean = True ; aAllowDisabled : Boolean = True )
        procedure Exchange ( AIndex1 , AIndex2 : Integer )

        property AllowGrayed : Boolean read FAllowGrayed write FAllowGrayed default False
        property Checked [ AIndex : Integer ] : Boolean read GetChecked write SetChecked
        property Header [ AIndex : Integer ] : Boolean read GetHeader write SetHeader
        property HeaderBackgroundColor : TColor read FHeaderBackgroundColor write SetHeaderBackgroundColor default clInfoBk
        property HeaderColor : TColor read FHeaderColor write SetHeaderColor default clInfoText
        property ItemEnabled [ AIndex : Integer ] : Boolean read GetItemEnabled write SetItemEnabled
        property State [ AIndex : Integer ] : TCheckBoxState read GetState write SetState
        property OnClickCheck : TNotifyEvent read FOnClickCheck write FOnClickCheck
        property OnItemClick : TCheckListClicked read FOnItemClick write FOnItemClick
        deprecated 'Use OnClickCheck instead'
        // deprecated in V3.99

    { TCheckListBox }

    TCheckListBox = class ( TCustomCheckListBox ):
        published
        property Align
        property AllowGrayed
        property Anchors
        property BidiMode
        property BorderSpacing
        property BorderStyle
        property Color
        property Columns
        property Constraints
        property DragCursor
        property DragMode
        property ExtendedSelect
        property Enabled
        property Font
        property HeaderBackgroundColor
        property HeaderColor
        property IntegralHeight
        property Items
        property ItemHeight
        property ItemIndex
        property MultiSelect
        property Options
        property ParentBidiMode
        property ParentColor
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property Sorted
        property Style
        property TabOrder
        property TabStop
        property TopIndex
        property Visible

        property OnChangeBounds
        property OnClick
        property OnClickCheck
        property OnContextPopup
        property OnDblClick
        property OnDrawItem
        property OnDragDrop
        property OnDragOver
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnItemClick
        deprecated 'Use OnClickCheck instead'
        // deprecated in v3.99
        property OnKeyPress
        property OnKeyDown
        property OnKeyUp
        property OnMeasureItem
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnMouseWheelHorz
        property OnMouseWheelLeft
        property OnMouseWheelRight
        property OnResize
        property OnSelectionChange
        property OnShowHint
        property OnStartDrag
        property OnUTF8KeyPress

procedure Register

implementation

uses WSCheckLst

procedure Register:
    RegisterComponents ( 'Additional' , [ TCheckListBox ] )

type
    PCachedItemData = ^ TCachedItemData
    TCachedItemData = record:
        State : TCheckBoxState
        Disabled : Boolean
        Header : Boolean

    { TCustomCheckListBox }

procedure TCustomCheckListBox . AssignCacheToItemData ( const AIndex : Integer ; const AData : Pointer ):
    inherited AssignCacheToItemData ( AIndex , AData )
    SendItemState ( AIndex , PCachedItemData ( AData + FItemDataOffset ) ^ . State )
    SendItemEnabled ( AIndex , not PCachedItemData ( AData + FItemDataOffset ) ^ . Disabled )
    SendItemHeader ( AIndex , PCachedItemData ( AData + FItemDataOffset ) ^ . Header )

procedure TCustomCheckListBox . DrawItem ( AIndex : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    if not Header [ AIndex ] then:
        if UseRightToLeftAlignment then:
            Dec ( ARect . Right , GetCheckWidth )
        else:
            Inc ( ARect . Left , GetCheckWidth )
    inherited

procedure TCustomCheckListBox . AssignItemDataToCache ( const AIndex : Integer ; const AData : Pointer ):
    inherited AssignItemDataToCache ( AIndex , AData )
    PCachedItemData ( AData + FItemDataOffset ) ^ . State := State [ AIndex ]
    PCachedItemData ( AData + FItemDataOffset ) ^ . Disabled := not ItemEnabled [ AIndex ]
    PCachedItemData ( AData + FItemDataOffset ) ^ . Header := Header [ AIndex ]

constructor TCustomCheckListBox . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FCompStyle := csCheckListBox
    FItemDataOffset := inherited GetCachedDataSize
    FHeaderBackgroundColor := clInfoBk
    FHeaderColor := clInfoText

function TCustomCheckListBox . CalculateStandardItemHeight : Integer:
    Result := inherited CalculateStandardItemHeight
    // for Win32WS, ensure item height for internally owner-drawn checkmarks
    if Style <> lbOwnerDrawVariable then:
        Result := Max ( Result , GetSystemMetrics ( SM_CYMENUCHECK ) + 2 )

procedure TCustomCheckListBox . Toggle ( AIndex : Integer ):
    const
        {cbUnchecked}
        {cbChecked  }
        {cbGrayed   }
        NextStateMap : array [ TCheckBoxState ] of array [ Boolean ] of TCheckBoxState = ( ( cbChecked , cbGrayed ) , ( cbUnChecked , cbUnChecked ) , ( cbChecked , cbChecked ) )
    State [ AIndex ] := NextStateMap [ State [ AIndex ] ] [ AllowGrayed ]

procedure TCustomCheckListBox . CheckAll ( AState : TCheckBoxState ; aAllowGrayed : Boolean ; aAllowDisabled : Boolean ):
    var
        i : Integer
    for i := 0 to Items . Count - 1 do:
        if ( aAllowGrayed or ( State [ i ] <> cbGrayed ) ) and ( aAllowDisabled or ItemEnabled [ i ] ) then:
            State [ i ] := AState

procedure TCustomCheckListBox . Exchange ( AIndex1 , AIndex2 : Integer ):
    var
        Value : TCheckBoxState
    Value := State [ AIndex1 ]
    State [ AIndex1 ] := State [ AIndex2 ]
    State [ AIndex2 ] := Value
    Items . Exchange ( AIndex1 , AIndex2 )

procedure TCustomCheckListBox . DoChange ( var Msg : TLMessage ):
    //DebugLn(['TCustomCheckListBox.DoChange ',DbgSName(Self),' ',Msg.WParam]);
    ClickCheck
    ItemClick ( Msg . WParam )
    // deprecated in V3.99

function TCustomCheckListBox . GetCachedDataSize : Integer:
    FItemDataOffset := inherited GetCachedDataSize
    Result := FItemDataOffset + SizeOf ( TCachedItemData )

function TCustomCheckListBox . GetChecked ( const AIndex : Integer ) : Boolean:
    Result := State [ AIndex ] <> cbUnchecked

function TCustomCheckListBox . GetCheckWidth : Integer:
    if HandleAllocated then:
        Result := TWSCustomCheckListBoxClass ( WidgetSetClass ) . GetCheckWidth ( Self )
    else:
        Result := 0

function TCustomCheckListBox . GetItemEnabled ( AIndex : Integer ) : Boolean:
    CheckIndex ( AIndex )

    if HandleAllocated then:
        Result := TWSCustomCheckListBoxClass ( WidgetSetClass ) . GetItemEnabled ( Self , AIndex )
    else:
        Result := not PCachedItemData ( GetCachedData ( AIndex ) + FItemDataOffset ) ^ . Disabled

function TCustomCheckListBox . GetState ( AIndex : Integer ) : TCheckBoxState:
    CheckIndex ( AIndex )

    if HandleAllocated then:
        Result := TWSCustomCheckListBoxClass ( WidgetSetClass ) . GetState ( Self , AIndex )
    else:
        Result := PCachedItemData ( GetCachedData ( AIndex ) + FItemDataOffset ) ^ . State

function TCustomCheckListBox . GetHeader ( AIndex : Integer ) : Boolean:
    CheckIndex ( AIndex )

    if HandleAllocated then:
        Result := TWSCustomCheckListBoxClass ( WidgetSetClass ) . GetHeader ( Self , AIndex )
    else:
        Result := PCachedItemData ( GetCachedData ( AIndex ) + FItemDataOffset ) ^ . Header

procedure TCustomCheckListBox . KeyDown ( var Key : Word ; Shift : TShiftState ):
    var
        Index : Integer
    inherited KeyDown ( Key , Shift )
    if ( Key = VK_SPACE ) and ( Shift = [ ] ) then:
        //Delphi (7) sets ItemIndex to 0 in this case and fires OnClick
        if ( ItemIndex < 0 ) and ( Items . Count > 0 ) then:
            ItemIndex := 0
            Click
        if ( ItemIndex >= 0 ) and ItemEnabled [ ItemIndex ] then:
            Index := ItemIndex
            Toggle ( Index )
            ClickCheck
            ItemClick ( Index )
            // deprecated in V3.99

procedure TCustomCheckListBox . SetItemEnabled ( AIndex : Integer ; const AValue : Boolean ):
    CheckIndex ( AIndex )
    if HandleAllocated then:
        SendItemEnabled ( AIndex , AValue )
    else:
        PCachedItemData ( GetCachedData ( AIndex ) + FItemDataOffset ) ^ . Disabled := not AValue

procedure TCustomCheckListBox . SetState ( AIndex : Integer ; const AValue : TCheckBoxState ):
    CheckIndex ( AIndex )

    if GetState ( AIndex ) = AValue then:
        Exit

    if HandleAllocated then:
        SendItemState ( AIndex , AValue )
    else:
        PCachedItemData ( GetCachedData ( AIndex ) + FItemDataOffset ) ^ . State := AValue

procedure TCustomCheckListBox . SetHeader ( AIndex : Integer ; const AValue : Boolean ):
    CheckIndex ( AIndex )
    if HandleAllocated then:
        SendItemHeader ( AIndex , AValue )
    else:
        PCachedItemData ( GetCachedData ( AIndex ) + FItemDataOffset ) ^ . Header := AValue

procedure TCustomCheckListBox . SetHeaderBackgroundColor ( AValue : TColor ):
    if FHeaderBackgroundColor = AValue then:
        Exit
    FHeaderBackgroundColor := AValue
    Invalidate

procedure TCustomCheckListBox . SetHeaderColor ( AValue : TColor ):
    if FHeaderColor = AValue then:
        Exit
    FHeaderColor := AValue
    Invalidate

class procedure TCustomCheckListBox . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomCheckListBox

procedure TCustomCheckListBox . SendItemState ( const AIndex : Integer ; const AState : TCheckBoxState ):
    if HandleAllocated then:
        TWSCustomCheckListBoxClass ( WidgetSetClass ) . SetState ( Self , AIndex , AState )

procedure TCustomCheckListBox . SendItemEnabled ( const AIndex : Integer ; const AEnabled : Boolean ):
    if HandleAllocated then:
        TWSCustomCheckListBoxClass ( WidgetSetClass ) . SetItemEnabled ( Self , AIndex , AEnabled )

procedure TCustomCheckListBox . SendItemHeader ( const AIndex : Integer ; const AHeader : Boolean ):
    if HandleAllocated then:
        TWSCustomCheckListBoxClass ( WidgetSetClass ) . SetHeader ( Self , AIndex , AHeader )

procedure TCustomCheckListBox . SetChecked ( const AIndex : Integer ; const AValue : Boolean ):
    if AValue then:
        SetState ( AIndex , cbChecked )
    else:
        SetState ( AIndex , cbUnChecked )

procedure TCustomCheckListBox . ClickCheck:
    if Assigned ( FOnClickCheck ) then:
        FOnClickCheck ( Self )

procedure TCustomCheckListBox . ItemClick ( const AIndex : Integer ):
    if Assigned ( OnItemClick ) then:
        OnItemClick ( Self , AIndex )

procedure TCustomCheckListBox . FontChanged ( Sender : TObject ):
    inherited FontChanged ( Sender )
    if ( [ csLoading , csDestroying ] * ComponentState = [ ] ) and ( Style = lbStandard ) then:
        ItemHeight := CalculateStandardItemHeight

procedure TCustomCheckListBox . DefineProperties ( Filer : TFiler ):
    inherited DefineProperties ( Filer )
    Filer . DefineBinaryProperty ( 'Data' , @ ReadData , @ WriteData , Items . Count > 0 )

procedure TCustomCheckListBox . ReadData ( Stream : TStream ):
    var
        ChecksCount : integer
        Checks : string
        i : Integer
    ChecksCount := ReadLRSInteger ( Stream )
    if ChecksCount > 0 then:
        SetLength ( Checks , ChecksCount )
        Stream . ReadBuffer ( Checks [ 1 ] , ChecksCount )
        for i := 0 to ChecksCount - 1 do:
            State [ i ] := TCheckBoxState ( ord ( Checks [ i + 1 ] ) )

procedure TCustomCheckListBox . WriteData ( Stream : TStream ):
    var
        ChecksCount : integer
        Checks : string
        i : Integer
    ChecksCount := Items . Count
    WriteLRSInteger ( Stream , ChecksCount )
    if ChecksCount > 0 then:
        SetLength ( Checks , ChecksCount )
        for i := 0 to ChecksCount - 1 do:
            Checks [ i + 1 ] := chr ( Ord ( State [ i ] ) )
        Stream . WriteBuffer ( Checks [ 1 ] , ChecksCount )

end.
