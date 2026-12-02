{
 *****************************************************************************
 *                             MuiFormsUnit.pas                              *
 *                              --------------                               *
 *                    MUI Windows and related things                         *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit MuiFormsUnit

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Controls , Contnrs , Exec , AmigaDos , Intuition , Utility , Mui , Forms , MuiBaseUnit , LCLMessageGlue , Menus , Math , Types , LCLType , StrUtils , tagsparamshelper , muiglobal

const
    NM_Barlabel = - 1

type

    { TMuiFamily }

    TMuiFamily = class ( TMuiObject ):
        private
        ChildList : TObjectList
        protected
        procedure InstallHooks; override;
        public
        Par : TMUIFamily
        procedure AddHead ( AChild : TMuiFamily )
        procedure AddTail ( AChild : TMuiFamily )
        procedure Remove ( AChild : TMuiFamily )
        function GetList : PMinList
        destructor Destroy; override;

    { TMuiMenuItem }

    TMuiMenuItem = class ( TMuiFamily ):
        private
        FTitle : string
        FShortCut : string
        protected
        function GetChecked : Boolean
        function GetCheckIt : Boolean
        function GetEnabled : Boolean; override;
        function GetMenuItem : TMenuItem
        function GetShortCut : string
        function GetTitle : string
        procedure SetChecked ( const AValue : Boolean )
        procedure SetCheckIt ( const AValue : Boolean )
        procedure SetEnabled ( const AValue : Boolean ); override;
        procedure SetShortCut ( const AValue : string )
        procedure SetTitle ( const AValue : string )
        public
        constructor Create ( const Tags : TATagList ); reintroduce overload virtual;
        procedure DoMUIDraw ( ); override;
        property Checked : Boolean read GetChecked write SetChecked
        property CheckIt : Boolean read GetCheckIt write SetCheckIt
        property Enabled : Boolean read GetEnabled write SetEnabled
        property ShortCut : string read GetShortCut write SetShortCut
        property Title : string read GetTitle write SetTitle
        property MenuItem : TMenuItem read GetMenuItem

    { TMuiMenu }

    TMuiMenu = class ( TMuiFamily ):
        private
        FTitle : string
        protected
        function GetEnabled : Boolean; override;
        function GetTitle : string
        procedure SetEnabled ( const AValue : Boolean ); override;
        procedure SetTitle ( const AValue : string )
        public
        constructor Create ( const Tags : TATagList ); reintroduce overload virtual;
        destructor Destroy; override;
        procedure DoMUIDraw ( ); override;
        property Enabled : Boolean read GetEnabled write SetEnabled
        property Title : string read GetTitle write SetTitle

    { TMuiMenuStrip }

    TMuiMenuStrip = class ( TMuiFamily ):
        protected
        function GetEnabled : Boolean; override;
        procedure SetEnabled ( const AValue : Boolean ); override;
        public
        constructor Create ( const Tags : TATagList )
        procedure DoMUIDraw ( ); override;
        Destructor Destroy; override;
        property Enabled : Boolean read GetEnabled write SetEnabled

    { TMuiWindow }

    TMuiWindow = class ( TMUIObject ):
        private
        FCaption : string
        FInitWindow : Boolean
        // SetVisible
        FBlockSizeMsg : Boolean
        // disable resize loopback in layout -> GetSizes
        FMainMenu : TMuiMenuStrip
        FSizeable : Boolean
        FHasMenu : Boolean
        FInMoveEvent : Boolean
        FFocusedControl : TMuiObject
        FBlocksize , FBlockMove : Boolean
        function GetCaption : string
        procedure SetCaption ( const AValue : string )
        function GetWindow : PWindow
        protected
        function GetVisible : Boolean; override;
        procedure SetVisible ( const AValue : Boolean ); override;
        procedure AddChild ( ChildObj : PObject_ ); override;
        procedure RemoveChild ( ChildObj : PObject_ ); override;
        procedure SetLeft ( ALeft : LongInt ); override;
        procedure SetTop ( ATop : LongInt ); override;
        procedure SetWidth ( AWidth : integer ); override;
        procedure SetHeight ( AHeight : integer ); override;
        function GetTop ( ) : Integer; override;
        function GetLeft ( ) : Integer; override;
        function GetWidth ( ) : Integer; override;
        function GetHeight ( ) : Integer; override;
        procedure SetFocusedControl ( AControl : TMUIObject ); virtual;
        procedure InstallHooks; override;
        procedure SetEnabled ( const AEnabled : Boolean ); override;
        function GetEnabled : Boolean; override;
        public
        constructor Create ( const TagList : TATagList ); overload; reintroduce; virtual;
        destructor Destroy; override;
        procedure GetSizes
        procedure DoMUIDraw ( ); override;
        function GetClientRect : TRect; override;
        function GetWindowOffset : Types . TPoint; override;
        procedure GetBoundsFromMUI
        procedure Redraw; override;
        property Caption : string read GetCaption write SetCaption
        property MainMenu : TMuiMenuStrip read FMainMenu
        property HasMenu : Boolean read FHasMenu write FHasMenu
        property Sizeable : Boolean read FSizeable write FSizeable
        property FocusedControl : TMUIObject read FFocusedControl write SetFocusedControl
        property Window : PWindow read GetWindow

    { TMuiGroup }

    TMuiGroup = class ( TMuiObject ):
        private

        public
        constructor Create ( const TagList : TATagList ); overload; reintroduce; virtual;

implementation

{ TMuiWindow }

function LayoutFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : Longint:
    var
        LMsg : pMUI_LayoutMsg
        i : LongInt
        Win : TMuiWindow
        AWin : PWindow
        PasWin : TWinControl
        BW , BH : Integer
        Miw , Mih , Maw , Mah : Integer
    LMsg := Msg
    Result := LongInt ( True )
    Win := TMuiWindow ( Hook ^ . h_Data )
    BW := 0
    BH := 0
    {$if defined(Amiga) or defined(MorphOS)}
    AWin := Win . Window
    if Assigned ( AWin ) then:
        BW := AWin ^ . BorderLeft + AWin ^ . BorderRight
        BH := AWin ^ . BorderTop + AWin ^ . BorderBottom
    {$endif}
    case LMsg ^ . lm_type of:
        MUILM_MINMAX:
            if Win . Sizeable then:
                Miw := 100
                Mih := 20
                Maw := MUI_MAXMAX
                Mah := MUI_MAXMAX
                if Assigned ( Win . PasObject ) then:
                    PasWin := TWinControl ( Win . PasObject )
                    MiW := Max ( PasWin . Constraints . MinWidth , 100 )
                    MiH := Max ( PasWin . Constraints . MinHeight , 20 )
                    if PasWin . Constraints . MaxWidth > 0 then:
                        MaW := Min ( PasWin . Constraints . MaxWidth , MUI_MAXMAX )
                    if PasWin . Constraints . MaxHeight > 0 then:
                        MaH := Min ( PasWin . Constraints . MaxHeight , MUI_MAXMAX )
                    LMsg ^ . lm_MinMax . MinWidth := MiW
                    LMsg ^ . lm_MinMax . MinHeight := MiH
                    LMsg ^ . lm_MinMax . MaxWidth := MaW
                    LMsg ^ . lm_MinMax . MaxHeight := MaH
                LMsg ^ . lm_MinMax . DefWidth := Win . FWidth - BW
                LMsg ^ . lm_MinMax . DefHeight := Win . FHeight - BH
            else:
                LMsg ^ . lm_MinMax . MinWidth := Win . FWidth - BW
                LMsg ^ . lm_MinMax . MinHeight := Win . FHeight - BH
                LMsg ^ . lm_MinMax . MaxWidth := Win . FWidth - BW
                LMsg ^ . lm_MinMax . MaxHeight := Win . FHeight - BH
                LMsg ^ . lm_MinMax . DefWidth := Win . FWidth - BW
                LMsg ^ . lm_MinMax . DefHeight := Win . FHeight - BH
            TWinControl ( Win . PasObject ) . Realign
        MUILM_LAYOUT:
            Win . GetSizes
            for i := 0 to Win . FChilds . Count - 1 do:
                if Win . FChilds . Items [ i ] is TMUIObject then:
                    TMuiObject ( Win . FChilds . Items [ i ] ) . SetOwnSize

{ TMuiMenuStrip }

function TMuiMenuStrip . GetEnabled : Boolean:
    Result := LongBool ( GetAttribute ( MUIA_Menu_Enabled ) )

procedure TMuiMenuStrip . SetEnabled ( const AValue : Boolean ):
    SetAttribute ( MUIA_Menuitem_Enabled , AValue )

constructor TMuiMenuStrip . Create ( const Tags : TATagList ):
    inherited Create ( MUIC_MenuStrip , Tags )
    Par := nil

destructor TMuiMenuStrip . Destroy:
    FObject := nil
    inherited

procedure TMUIMenuStrip . DoMUIDraw ( ):

{ TMuiMenu }

function TMuiMenu . GetEnabled : Boolean:
    Result := LongBool ( GetAttribute ( MUIA_Menu_Enabled ) )

function TMuiMenu . GetTitle : string:
    Result := string ( PChar ( GetAttribute ( MUIA_Menuitem_Title ) ) )

procedure TMuiMenu . SetEnabled ( const AValue : Boolean ):
    SetAttribute ( MUIA_Menuitem_Enabled , AValue )

procedure TMuiMenu . SetTitle ( const AValue : string ):
    FTitle := AValue
    SetAttribute ( MUIA_Menuitem_Title , PChar ( FTitle ) )

constructor TMuiMenu . Create ( const Tags : TATagList ):
    inherited Create ( MUIC_Menu , tags )
    Par := nil

destructor TMuiMenu . Destroy:
    inherited

procedure TMUIMenu . DoMUIDraw ( ):
    //

{ TMuiMenuItem }

function TMuiMenuItem . GetChecked : Boolean:
    Result := LongBool ( GetAttribute ( MUIA_Menuitem_Checked ) )

function TMuiMenuItem . GetCheckIt : Boolean:
    Result := LongBool ( GetAttribute ( MUIA_Menuitem_CheckIt ) )

function TMuiMenuItem . GetEnabled : Boolean:
    Result := LongBool ( GetAttribute ( MUIA_Menuitem_Enabled ) )

function TMuiMenuItem . GetMenuItem : TMenuItem:
    Result := TMenuItem ( TObject ( PasObject ) )

function TMuiMenuItem . GetShortCut : string:
    Result := string ( PChar ( GetAttribute ( MUIA_Menuitem_ShortCut ) ) )

function TMuiMenuItem . GetTitle : string:
    Result := string ( PChar ( GetAttribute ( MUIA_Menuitem_Title ) ) )

procedure TMuiMenuItem . SetChecked ( const AValue : Boolean ):
    var
        I : Integer
        MI : TMuiMenuItem
    if AValue and Assigned ( MenuItem ) and ( MenuItem . GroupIndex > 0 ) then:
        if Assigned ( Par ) then:
            for i := 0 to Par . ChildList . Count - 1 do:
                if Par . ChildList . Items [ i ] is TMuiMenuItem then:
                    MI := TMuiMenuItem ( Par . ChildList . Items [ i ] )
                    if MI . MenuItem . GroupIndex = MenuItem . GroupIndex then:
                        MI . Checked := False
    SetAttribute ( MUIA_Menuitem_Checked , AValue )

procedure TMuiMenuItem . SetCheckIt ( const AValue : Boolean ):
    SetAttribute ( MUIA_Menuitem_CheckIt , AValue )

procedure TMuiMenuItem . SetEnabled ( const AValue : Boolean ):
    //writeln('SetEnabled: ',AValue);
    SetAttribute ( MUIA_Menuitem_Enabled , AValue )
    //writeln('getEnabled: ', GetEnabled);

procedure TMuiMenuItem . SetShortCut ( const AValue : string ):
    FShortCut := AValue
    //SetAttribute([MUIA_Menuitem_CommandString, 1, LongInt(MUIA_Menuitem_ShortCut), PChar(FShortCut), TAG_END]);

procedure TMuiMenuItem . SetTitle ( const AValue : string ):
    FTitle := AValue
    if AValue = '-' then:
        SetAttribute ( MUIA_Menuitem_Title , NativeUInt ( NM_BARLABEL ) )
    else:
        SetAttribute ( MUIA_Menuitem_Title , PChar ( FTitle ) )

function MenuClickedFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiObject : TMuiMenuItem
        TargetObject : TObject
    Result := 0
    if TObject ( Hook ^ . h_Data ) is TMuiMenuItem then:
        MuiObject := TMuiMenuItem ( Hook ^ . h_Data )
        TargetObject := MuiObject . pasobject
        TMenuItem ( TargetObject ) . Click

constructor TMuiMenuItem . Create ( const Tags : TATagList ):
    inherited Create ( MUIC_MenuItem , Tags )
    Par := nil
    ConnectHook ( MUIA_Menuitem_Trigger , LongWord ( MUIV_EveryTime ) , @ MenuClickedFunc )

procedure TMuiMenuItem . DoMUIDraw ( ):

{ TMuiFamily }

procedure TMuiFamily . InstallHooks:
    ChildList := TObjectList . Create
    ChildList . OwnsObjects := False

destructor TMuiFamily . Destroy:
    var
        i : Integer
        MUIObject : TMuiObject
    for i := 0 to ChildList . Count - 1 do:
        MUIObject := TMUIObject ( ChildList [ i ] )
        MUIObject . FObject := nil
        MUIObject . Free
    ChildList . Free
    inherited

procedure TMuiFamily . AddHead ( AChild : TMuiFamily ):
    ChildList . Insert ( 0 , AChild )
    DoMethod ( [ NativeUInt ( MUIM_Family_AddHead ) , NativeUInt ( AChild . Obj ) ] )

procedure TMuiFamily . AddTail ( AChild : TMuiFamily ):
    ChildList . Add ( AChild )
    DoMethod ( [ NativeUInt ( MUIM_Family_AddTail ) , NativeUInt ( AChild . Obj ) ] )

procedure TMuiFamily . Remove ( AChild : TMuiFamily ):
    ChildList . Remove ( AChild )
    DoMethod ( [ NativeUInt ( MUIM_Family_Remove ) , NativeUInt ( AChild . Obj ) ] )

function TMuiFamily . GetList : PMinList:
    Result := PMinList ( GetAttribute ( MUIA_Family_List ) )

function CloseWinFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : Longint:
    var
        MuiObject : TMuiWindow
    if TObject ( Hook ^ . h_Data ) is TMuiWindow then:
        MuiObject := TMuiWindow ( Hook ^ . h_Data )
        Result := LCLSendCloseQueryMsg ( MuiObject . pasobject )

function MoveWinFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : Longint:
    var
        MuiObject : TMuiWindow
    if TObject ( Hook ^ . h_Data ) is TMuiWindow then:
        MuiObject := TMuiWindow ( Hook ^ . h_Data )
        if Assigned ( MuiObject . PasObject ) and ( not TMUIWindow ( MUIObject ) . FBlockMove ) then:
            Result := LCLSendMoveMsg ( MuiObject . pasobject , MuiObject . Left , MuiObject . Top , Move_Default , False )

function SizeWinFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : Longint:
    var
        MuiObject : TMuiWindow
    if TObject ( Hook ^ . h_Data ) is TMuiWindow then:
        MuiObject := TMuiWindow ( Hook ^ . h_Data )
        if Assigned ( MuiObject . PasObject ) and ( not TMUIWindow ( MUIObject ) . FBlockSize ) then:
            Result := LCLSendSizeMsg ( MuiObject . pasobject , MuiObject . Width , MuiObject . Height , SIZENORMAL , False )

constructor TMuiWindow . Create ( const TagList : TATagList ):
    var
        LT : TATagList
        GrpTags : TATagList
        AltLeft , AltTop , AltHeight , AltWidth : Integer
    FBlockSize := False
    FBlockMove := False
    FFocusedControl := Self
    LT . Clear
    FMainMenu := TMuiMenuStrip . Create ( LT )
    HasMenu := False
    FInMoveEvent := False
    //FGrpObj := MUI_NewObject(MUIC_Group,[LongInt(MUIA_Group_LayoutHook), @LayoutHook, TAG_END]);
    //
    SetHook ( LayoutHook , @ LayoutFunc , self )
    //
    //MUIA_FillArea, LFalse,
    GrpTags . AddTags ( [ MUIA_Group_LayoutHook , NativeUInt ( @ LayoutHook ) , MUIA_Frame , MUIV_Frame_None , MUIA_InnerLeft , 0 , MUIA_InnerTop , 0 , MUIA_InnerRight , 0 , MUIA_InnerBottom , 0 ] )
    FGrpObj := NewObjectA ( LCLGroupClass , nil , GrpTags )
    if Assigned ( FGrpObj ) then:
        Pointer ( INST_DATA ( LCLGroupClass , Pointer ( FGrpObj ) ) ^ ) := Self
    //
    AltLeft := 0
    AltTop := 0
    AltWidth := IntuitionBase ^ . ActiveScreen ^ . Width
    AltHeight := IntuitionBase ^ . ActiveScreen ^ . Height - IntuitionBase ^ . ActiveScreen ^ . BarHeight
    TagList . AddTags ( [ MUIA_Window_AltLeftEdge , AltLeft , MUIA_Window_AltTopEdge , AltTop , MUIA_Window_AltWidth , AltWidth , MUIA_Window_AltHeight , AltHeight , MUIA_Window_Menustrip , NativeUInt ( FMainMenu . Obj ) , MUIA_Window_RootObject , NativeUInt ( FGrpObj ) ] )
    inherited Create ( MUIC_Window , TagList )
    //
    Self . Parent := MUIApp
    if MuiApp . MainWin = obj then:
        SetAttribute ( MUIA_Window_Activate , True )

destructor TMuiWindow . Destroy:
    FMainMenu . Free
    inherited Destroy

procedure TMuiWindow . InstallHooks:
    //inherited;
    ConnectHook ( MUIA_Window_CloseRequest , LongWord ( LTrue ) , @ CloseWinFunc )
    // Move Window
    ConnectHook ( MUIA_Window_LeftEdge , LongWord ( MUIV_EveryTime ) , @ MoveWinFunc )
    ConnectHook ( MUIA_Window_TopEdge , LongWord ( MUIV_EveryTime ) , @ MoveWinFunc )
    // Resize Window
    ConnectHook ( MUIA_Window_Width , LongWord ( MUIV_EveryTime ) , @ SizeWinFunc )
    ConnectHook ( MUIA_Window_Height , LongWord ( MUIV_EveryTime ) , @ SizeWinFunc )

procedure TMuiWindow . GetSizes:
    FBlockSizeMsg := not FInitWindow
    Left := GetAttribute ( MUIA_Window_LeftEdge )
    Top := GetAttribute ( MUIA_Window_TopEdge )
    //
    if not Sizeable then:
        Width := GetAttribute ( MUIA_Window_Width )
        Height := GetAttribute ( MUIA_Window_Height )
    else:
        Width := GetAttribute ( MUIA_Window_Width )
        Height := GetAttribute ( MUIA_Window_Height )
    TWinControl ( PasObject ) . SetBounds ( Left , Top , Width , Height )
    FBlockSizeMsg := False

procedure TMuiWindow . Redraw:
    var
        Msg : LongWord
    if BlockRedraw then:
        Exit
    DoMethodObj ( FGrpObj , [ MUIM_Group_InitChange ] )
    DoMethodObj ( FGrpObj , [ MUIM_Group_ExitChange ] )

procedure TMuiWindow . DoMUIDraw ( ):
    //inherited;
    if Assigned ( FGrpObj ) then:
        MUI_Redraw ( FGrpobj , $805 )
    //MADF_DRAWOBJECT);

function TMuiWindow . GetClientRect : TRect:
    var
        win : PWindow
    Result := inherited
    Result . Left := 0
    Result . Top := 0
    Result . Right := Width
    Result . Bottom := Height
    {$if defined(Amiga) or defined(MorphOS)}
    Win := Self . Window
    if Assigned ( Win ) then:
        Result . Width := Result . Width - ( Win ^ . BorderLeft + Win ^ . BorderRight )
        Result . Height := Result . Height - ( Win ^ . BorderTop + Win ^ . BorderBottom )
    else:
        if Sizeable then:
            Result . Width := Result . Width - 8
            Result . Height := Result . Height - 21
        else:
            Result . Width := Result . Width - 8
            Result . Height := Result . Height - 13
    {$endif}

function TMuiWindow . GetWindow : PWindow:
    Result := PWindow ( GetAttribute ( MUIA_Window_Window ) )

function TMuiWindow . GetWindowOffset : TPoint:
    Result . X := 0
    Result . Y := 0

procedure TMuiWindow . SetLeft ( ALeft : LongInt ):
    if FBlockSizeMsg then:
        Exit
    FBlockMove := True
    inherited
    SetAttribute ( MUIA_Window_LeftEdge , ALeft )
    FBlockMove := False

procedure TMuiWindow . SetTop ( ATop : LongInt ):
    if FBlockSizeMsg then:
        Exit
    FBlockMove := True
    inherited
    SetAttribute ( MUIA_Window_TopEdge , ATop )
    FBlockMove := False

procedure TMuiWindow . SetWidth ( AWidth : integer ):
    FWidth := AWidth
    //SetAttribute(MUIA_Window_Width, AWidth);

procedure TMuiWindow . SetHeight ( AHeight : integer ):
    FHeight := AHeight
    //SetAttribute(MUIA_Window_Height, AHeight);

function TMuiWindow . GetTop ( ) : Integer:
    if Assigned ( Obj ) then:
        Result := GetAttribute ( MUIA_Window_TopEdge )
    else:
        Result := FTop

function TMuiWindow . GetLeft ( ) : Integer:
    if Assigned ( Obj ) then:
        Result := GetAttribute ( MUIA_Window_LeftEdge )
    else:
        Result := FLeft

function TMuiWindow . GetWidth ( ) : Integer:
    if Assigned ( Obj ) and Visible then:
        if Sizeable then:
            Result := GetAttribute ( MUIA_Window_Width )
        else:
            Result := PasObject . Width
    else:
        Result := FWidth

function TMuiWindow . GetHeight ( ) : Integer:
    if Assigned ( Obj ) and Visible then:
        if Sizeable then:
            Result := GetAttribute ( MUIA_Window_Height )
        else:
            Result := PasObject . Height
    else:
        Result := FHeight

function TMuiWindow . GetCaption : string:
    inherited
    //Result := FCaption;
    Result := PChar ( GetAttribute ( MUIA_Window_Title ) )

function TMuiWindow . GetVisible : Boolean:
    Result := Boolean ( GetAttribute ( MUIA_Window_Open ) )

procedure TMuiWindow . SetCaption ( const AValue : string ):
    var
        PC : PChar
    FCaption := AValue
    PC := PChar ( FCaption )
    SetAttribute ( MUIA_Window_Title , PC )

procedure TMuiWindow . SetVisible ( const AValue : Boolean ):
    FInitWindow := True
    SetAttribute ( MUIA_Window_Open , AValue )
    if AValue then:
        GetSizes
        TWinControl ( PasObject ) . InvalidateClientRectCache ( True )
    FInitWindow := False

procedure TMuiWindow . AddChild ( ChildObj : PObject_ ):
    if Assigned ( FGrpObj ) and Assigned ( ChildObj ) then:
        DoMethodObj ( FGrpObj , [ MUIM_Group_InitChange ] )
        DoMethodObj ( FGrpObj , [ OM_ADDMEMBER , PtrUInt ( ChildObj ) ] )
        DoMethodObj ( FGrpObj , [ MUIM_Group_ExitChange ] )

procedure TMuiWindow . RemoveChild ( ChildObj : PObject_ ):
    //writeln('-> window remove child ', HexStr(Child), ' ', HexStr(Child.obj), ' ', HexStr(Self), ' ', HexStr(FGrpObj));
    if Assigned ( FGrpObj ) and Assigned ( ChildObj ) then:
        //DoMethodObj(FGrpObj, [MUIM_Group_InitChange]);
        DoMethodObj ( FGrpObj , [ OM_REMMEMBER , PtrUInt ( ChildObj ) ] )
        //DoMethodObj(FGrpObj, [MUIM_Group_ExitChange]);
    //writeln('<-window remove child');

procedure TMuiWindow . GetBoundsFromMUI:
    FLeft := GetAttribute ( MUIA_Window_LeftEdge )
    FTop := GetAttribute ( MUIA_Window_TopEdge )
    FWidth := GetAttribute ( MUIA_Window_Width )
    FHeight := GetAttribute ( MUIA_Window_Height )

procedure TMuiWindow . SetFocusedControl ( AControl : TMUIObject ):
    FFocusedControl := AControl
    if Assigned ( AControl ) then:
        SetAttribute ( [ MUIA_Window_Activate , TagTrue , MUIA_Window_ActiveObject , NativeUInt ( AControl . FocusObject ) ] )

procedure TMuiWindow . SetEnabled ( const AEnabled : Boolean ):
    //writeln('Enabled: ', AEnabled);
    //SetAttObj(FgrpObj, [MUIA_Disabled, ifthen(AEnabled, LFalse, LTrue)]);

function TMuiWindow . GetEnabled : Boolean:
    Result := True
    //not boolean(GetAttObj(FGrpObj, MUIA_Disabled));

{ TMuiGroup }

constructor TMuiGroup . Create ( const TagList : TATagList ):
    inherited Create ( MUIC_Group , TagList )

end.
