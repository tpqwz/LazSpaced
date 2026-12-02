{
 *****************************************************************************
 *                             MUIBaseUnit.pas                               *
 *                              --------------                               *
 *                Base MUI objects and application object                    *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit MUIBaseUnit

{$mode objfpc}
{$H+}
interface

uses Classes , dos , SysUtils , Controls , Contnrs , Types , graphics , Math , {$ifdef HASAMIGA} Exec , AmigaDos , agraphics , Intuition , Utility , Mui , inputevent , KeyMap , diskfont , layers , {$if defined(MorphOS) or defined(Amiga68k)} AmigaLib , {$endif} {$endif} muiglobal , tagsparamshelper , Forms , LCLMessageGlue , lcltype , LMessages , interfacebase , muidrawing

{.$define CHECKOBJECTS}
// reports not freed MUIObjects on exit

type
    TMUICaret = class:
        Shown : Boolean
        Left : Integer
        Top : Integer
        Width : Integer
        Height : Integer

    { TMUIObject }

    TMUIObject = class:
        private
        //Parent
        FParent : TMUIObject
        // AWinControl lcl-Object
        FPasObject : TControl
        FOnDraw : TNotifyEvent
        FMuiCanvas : TMUICanvas
        HookList : array of PHook
        protected
        //Position
        FLeft , FTop , FWidth , FHeight : longint
        //
        FVisible : Boolean
        LayoutHook : THook

        FGrpObj : pObject_
        procedure ConnectHook ( MUIField : PtrUInt ; TriggerValue : PtrUInt ; HookFunc : THookFunc )
        procedure ConnectHookObject ( Obj : PObject_ ; MUIField : PtrUInt ; TriggerValue : PtrUInt ; HookFunc : THookFunc )
        procedure SetAttribute ( const Tags : array of NativeUInt ); overload;
        procedure SetAttribute ( Tag : LongWord ; Data : NativeUInt ); overload;
        procedure SetAttribute ( Tag : LongWord ; Data : Boolean ); overload;
        procedure SetAttribute ( Tag : LongWord ; Data : Pointer ); overload;
        function GetAttribute ( Tag : longword ) : NativeUInt
        procedure SetAttObj ( obje : pObject_ ; const Tags : array of NativeUInt )
        function GetAttObj ( obje : pObject_ ; Tag : longword ) : NativeUInt
        // DoMethod(Params = [MethodID, Parameter for Method ...])
        function DoMethod ( const Params : array of NativeUInt ) : longint

        procedure SetParent ( const AValue : TMUIObject ); virtual;
        procedure AddChild ( ChildObj : PObject_ ); virtual;
        procedure RemoveChild ( ChildObj : PObject_ ); virtual;
        procedure SetVisible ( const AValue : boolean ); virtual;
        function GetVisible : boolean; virtual;
        function GetEnabled : boolean; virtual;
        procedure SetEnabled ( const AValue : boolean ); virtual;
        procedure SetLeft ( ALeft : integer ); virtual;
        procedure SetTop ( ATop : integer ); virtual;
        procedure SetWidth ( AWidth : integer ); virtual;
        procedure SetHeight ( AHeight : integer ); virtual;
        function GetTop ( ) : Integer; virtual;
        function GetLeft ( ) : Integer; virtual;
        function GetWidth ( ) : integer; virtual;
        function GetHeight ( ) : integer; virtual;
        procedure InstallHooks; virtual;
        procedure DoReDraw ( ); virtual;
        //
        procedure DoChildRedraw ( ); virtual;
        procedure BasicInitOnCreate ( ); virtual;
        procedure SetScrollbarPos
        function GetParentWindow : TMUIObject; virtual;
        function GetFocusObject : PObject_; virtual;
        public
        FirstPaint : Boolean
        EHNode : PMUI_EventHandlerNode
        FChilds : TObjectList
        FObject : pObject_
        BlockRedraw : boolean
        MUIDrawing : Boolean
        Caret : TMUICaret
        LastClick : Int64
        // time of the last click -> for double click events
        NumMoves : Integer
        // max 3 movements before lastclick is deleted;
        VScroll , HScroll : TMUIObject
        VScrollPos , HScrollPos : Integer
        constructor Create ( ObjType : longint ; const Params : TAParamList ); overload; reintroduce; virtual;
        constructor Create ( AClassName : PChar ; const Tags : TATagList ); overload; reintroduce; virtual;
        constructor Create ( AClassType : PIClass ; const Tags : TATagList ); overload; reintroduce; virtual;
        destructor Destroy; override;
        procedure SetOwnSize; virtual;
        procedure Redraw; virtual;
        procedure DoMUIDraw; virtual;
        function GetClientRect : TRect; virtual;
        // scrollbars
        function GetWindowOffset : Types . TPoint; virtual;
        procedure CreateScrollbars

        class function DoMethodObj ( Obje : pObject_ ; const Params : array of NativeUInt ) : longint

        property Parent : TMUIObject read FParent write SetParent
        property Left : longint read GetLeft write SetLeft
        property Top : longint read GetTop write SetTop
        property Width : longint read GetWidth write SetWidth
        property Height : longint read GetHeight write SetHeight
        property Obj : pObject_ read FObject write FObject
        property GrpObj : pObject_ read FGrpObj
        property PasObject : TControl read FPasObject write FPasObject
        property Visible : boolean read GetVisible write SetVisible
        property Enabled : boolean read GetEnabled write SetEnabled
        property MUICanvas : TMUICanvas read FMUICanvas
        property FocusObject : PObject_ read GetFocusObject

        property OnDraw : TNotifyEvent read FOnDraw write FOnDraw

    TMUIWinControl = class:
        PasObject : TWinControl
        Parent : TMUIObject

    { TMuiArea }

    TMuiArea = class ( TMUIObject ):
        private
        FCaption : string
        protected
        FColor : TColor
        function GetChecked : Boolean; virtual;
        procedure SetChecked ( const AValue : Boolean ); virtual;
        function GetCaption : string; virtual;
        function GetDragable : boolean; virtual;
        function GetDropable : boolean; virtual;
        function GetEnabled : boolean; override;
        function GetHint : string; virtual;
        function GetTabStop : boolean; virtual;
        procedure SetCaption ( const AValue : string ); virtual;
        procedure SetDragable ( const AValue : boolean ); virtual;
        procedure SetDropable ( const AValue : boolean ); virtual;
        procedure SetEnabled ( const AValue : boolean ); override;
        procedure SetHint ( const AValue : string ); virtual;
        procedure SetTabStop ( const AValue : boolean ); virtual;
        procedure SetColor ( const AValue : TColor ); virtual;
        public
        FBlockChecked : Boolean
        property Caption : string read GetCaption write SetCaption
        property Enabled : boolean read GetEnabled write SetEnabled
        property Dragable : boolean read GetDragable write SetDragable
        property Dropable : boolean read GetDropable write SetDropable
        property Hint : string read GetHint write SetHint
        property Checked : Boolean read GetChecked write SetChecked
        property TabStop : boolean read GetTabStop write SetTabStop
        property Color : TColor read FColor write SetColor

    TMUIGroup = class ( TMUIArea ):

    { TMUITimer }

    TMUITimer = class:
        Func : TWSTimerProc
        StartTime : Int64
        InterVal : Int64
        Handle : TLCLHandle
        function CheckTimer : Boolean

    { TMuiApplication }

    TRexxMsgEvent = function ( Msg : string ; out ReturnMsg : string ) : LongInt of object

    TMuiApplication = class ( TMUIObject ):
        private
        FOnRexxMsg : TRexxMsgEvent
        FThreadID : TThreadID
        FTerminated : boolean
        FSignals : longword
        FMainWin : pObject_
        FTimers : TObjectList
        FInvalidatedObjects : TObjectList
        FInsidePaint : Boolean
        InRedrawList : Boolean
        FRexxHook : THook
        FObjectsToDestroy : Classes . TList
        function GetIconified : boolean
        procedure SetIconified ( const AValue : boolean )
        procedure CheckTimer
        function GotRexxMsg ( Param : string ; out ReturnText : string ) : LongInt
        protected
        procedure AddChild ( ChildObj : PObject_ ); override;
        procedure RemoveChild ( ChildObj : PObject_ ); override;
        procedure InstallHooks; override;
        public
        constructor Create ( const Tags : TATagList ); overload; reintroduce; virtual;
        destructor Destroy; override;
        procedure DoMUIDraw; override;
        function NewInput ( Signals : PLongword ) : longword
        procedure ProcessMessages
        procedure WaitMessages
        function CreateTimer ( Interval : integer ; TimerFunc : TWSTimerProc ) : TLCLHandle
        function DestroyTimer ( TimerHandle : TLCLHandle ) : boolean
        procedure AddInvalidatedObject ( AObj : TMUIObject )
        procedure RemInvalidatedObject ( AObj : TMUIObject )
        procedure RedrawList
        procedure AddDestroyObj ( DestroyObj : PObject_ )
        procedure DestroyPendingObjs
        //
        property MainWin : pObject_ read FMainWin
        property Terminated : boolean read FTerminated write FTerminated
        property Iconified : boolean read GetIconified write SetIconified
        property InsidePaint : Boolean read FInsidePaint write FInsidePaint
        property OnRexxMsg : TRexxMsgEvent read FOnRexxMsg write FOnRexxMsg

function TColorToImageSpec ( ACol : TColor ) : string

var
    MUIApp : TMuiApplication
    UseAmigaAlpha : Boolean = True
    LCLGroupClass : PIClass
    LCLClass : PMUI_CustomClass
    KeyState : Integer = 0
    CaptureObj : TMUIObject = nil
    {$ifdef CHECKOBJECTS}
    AllItems : Classes . TList
    {$endif}
    BlockLayout : Boolean = False
implementation

uses muiformsunit , muistdctrls , muiint

procedure TMUIObject . ConnectHook ( MUIField : PtrUInt ; TriggerValue : PtrUInt ; HookFunc : THookFunc ):
    var
        Idx : Integer
    Idx := Length ( HookList )
    SetLength ( HookList , Idx + 1 )
    New ( HookList [ Idx ] )
    ConnectHookFunction ( MUIField , TriggerValue , FObject , Self , HookList [ Idx ] , HookFunc )

procedure TMUIObject . ConnectHookObject ( Obj : PObject_ ; MUIField : PtrUInt ; TriggerValue : PtrUInt ; HookFunc : THookFunc ):
    var
        Idx : Integer
    Idx := Length ( HookList )
    SetLength ( HookList , Idx + 1 )
    New ( HookList [ Idx ] )
    ConnectHookFunction ( MUIField , TriggerValue , Obj , Self , HookList [ Idx ] , HookFunc )

function BtnDownFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiObject : TMuiObject
    Result := 0
    //writeln('-->btndown');
    if TObject ( Hook ^ . h_Data ) is TMuiObject then:
        MuiObject := TMuiObject ( Hook ^ . h_Data )
        Result := LCLSendMouseDownMsg ( TControl ( MuiObject . PasObject ) , 0 , 0 , mbLeft , [ ] )
    //writeln('<--btndown');

function BtnUpFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiObject : TMuiObject
    //writeln('-->btnup');
    if TObject ( Hook ^ . h_Data ) is TMuiObject then:
        MuiObject := TMuiObject ( Hook ^ . h_Data )
        LCLSendMouseUpMsg ( TControl ( MuiObject . PasObject ) , 0 , 0 , mbLeft , [ ] )
        Result := LCLSendClickedMsg ( TControl ( MuiObject . PasObject ) )
    //writeln('<--btnup');

{ TMUITimer }

function TMUITimer . CheckTimer : Boolean:
    var
        t : Int64
    Result := False
    t := GetLCLTime
    if t - StartTime >= Interval then:
        if Assigned ( Func ) then:
            Func
        StartTime := t
        Result := True

{ TMUIObject }

// search for the parent window (can be many Parent relations)
// or nil if it is not connected to a Window
function TMUIObject . GetParentWindow : TMUIObject:
    Result := Self
    while Assigned ( Result ) and ( not ( Result is TMUIWindow ) ) do:
        Result := Result . Parent

// Object which should get the focus on Set Focus (for combined things)
function TMUIObject . GetFocusObject : PObject_:
    Result := FObject

procedure TMUIObject . SetParent ( const AValue : TMUIObject ):
    var
        Win : TMUIObject
    //Writeln(self.classname, 'Set Parent: ', HexStr(AValue));
    if FParent = AValue then:
        //writeln('same');
        Exit
    // Unlink the old Parent
    if Assigned ( FParent ) then:
        // if the Widget is the Focused Control, we have to remove it
        // or we will earn a crash after it gets destroyed or so
        // destroy always make an SetParent(nil)
        Win := GetParentWindow
        if Win is TMUIWindow then:
            if TMUIWindow ( Win ) . FocusedControl = self then:
                TMUIWindow ( Win ) . FocusedControl := nil
        if Assigned ( Self . Obj ) then:
            FParent . RemoveChild ( Self . obj )
        FParent . FChilds . Remove ( Self )
        FParent := nil
    // Link the new Parent
    if Assigned ( AValue ) then:
        //write('  New: ', AValue.Classname, ' assigned: ', Assigned(AValue.FChilds));
        AValue . FChilds . Add ( Self )
        if Assigned ( Self . Obj ) then:
            AValue . AddChild ( Self . Obj )
        FParent := AValue
    //writeln('  done.');

function TMUIObject . GetVisible : boolean:
    //writeln('getvis');
    // Seems ShowMe is Buggy, always returns true
    {$ifdef AROS}
    Result := boolean ( GetAttribute ( MUIA_ShowMe ) )
    {$else}
    Result := FVisible
    {$endif}

procedure TMUIObject . SetVisible ( const AValue : boolean ):
    if not AValue then:
        FirstPaint := True
    SetAttribute ( MUIA_ShowMe , AValue )
    FVisible := AValue

procedure TMUIObject . SetLeft ( ALeft : integer ):
    FLeft := ALeft
    SetScrollbarPos ( )
    if Assigned ( Parent ) then:
        MUIApp . AddInvalidatedObject ( Parent )

procedure TMUIObject . SetTop ( ATop : integer ):
    FTop := ATop
    SetScrollbarPos ( )
    if Assigned ( Parent ) then:
        MUIApp . AddInvalidatedObject ( Parent )

procedure TMUIObject . SetWidth ( AWidth : integer ):
    FWidth := AWidth
    SetScrollbarPos ( )
    if Assigned ( Parent ) then:
        MUIApp . AddInvalidatedObject ( Parent )

procedure TMUIObject . SetHeight ( AHeight : integer ):
    FHeight := AHeight
    SetScrollbarPos ( )
    if Assigned ( Parent ) then:
        MUIApp . AddInvalidatedObject ( Parent )

function TMUIObject . GetTop ( ) : Integer:
    Result := FTop

function TMUIObject . GetLeft ( ) : Integer:
    Result := FLeft

function TMUIObject . GetWidth ( ) : integer:
    Result := FWidth

function TMUIObject . GetHeight ( ) : integer:
    Result := FHeight

procedure TMUIObject . DoReDraw ( ):
    var
        PS : PPaintStruct

    FMUICanvas . InitCanvas
    if Assigned ( PasObject ) then:
        new ( PS )
        FillChar ( PS ^ , SizeOf ( TPaintStruct ) , 0 )
        PS ^ . hdc := TLCLHandle ( Pointer ( FMuiCanvas ) )
        PS ^ . rcPaint := FMuiCanvas . DrawRect
        //writeln(self.classname, ' Send paintmessage to ', pasobject.classname);
        MUIApp . InsidePaint := True
        try:
            if not MUIDrawing then:
                LCLSendEraseBackgroundMsg ( TWinControl ( PasObject ) , PS ^ . hdc )
            LCLSendPaintMsg ( TControl ( PasObject ) , PS ^ . hdc , PS )
        finally:
            MUIApp . InsidePaint := False
        Dispose ( PS )
    FMUICanvas . DeInitCanvas

procedure TMUIObject . DoChildRedraw ( ):
    var
        i : integer
    for i := 0 to FChilds . Count - 1 do:
        if FChilds . Items [ i ] is TMUIObject then:
            if TMuiObject ( FChilds . Items [ i ] ) . Visible then:
                //SysDebugln(IntToStr(i) + '. -->'+ FChilds[i].classname+ ' MUI Paint');
                TMuiObject ( FChilds [ i ] ) . DoMuiDraw
                //SysDebugln(IntToStr(i) + '. <--'+ FChilds[i].classname + ' MUI Paint');

procedure TMUIObject . DoMUIDraw ( ):
    if Assigned ( FObject ) and ( not BlockRedraw ) and Visible then:
        //MUI_Redraw(FObject, MADF_DRAWOBJECT);
        // Hacky, not documented feature :-P Let MUI redraw everything
        //SysDebugln('--> '+ classname+ ' MUI Paint');
        MUI_Redraw ( FObject , $805 )
        //SysDebugln('<-- '+ classname+ ' MUI Paint');

function TMUIObject . GetClientRect : TRect:
    Result . Left := GetAttribute ( MUIA_InnerLeft )
    Result . Top := GetAttribute ( MUIA_InnerTop )
    Result . Right := FWidth - GetAttribute ( MUIA_InnerRight )
    Result . Bottom := FHeight - GetAttribute ( MUIA_InnerBottom )
    if Assigned ( VSCroll ) and Assigned ( VScroll ) then:
        if VScroll . Visible then:
            Result . Right := Result . Right - VScroll . Width
        if HScroll . Visible then:
            Result . Bottom := Result . Bottom - HScroll . Height

function TMUIObject . GetWindowOffset : Types . TPoint:
    var
        P : Types . TPoint
    Result . X := Left
    Result . Y := Top
    if Assigned ( Parent ) then:
        P := Parent . GetWindowOffset
        Result . X := Result . X + P . X
        Result . Y := Result . Y + P . Y

procedure TMUIObject . SetAttObj ( obje : pObject_ ; const Tags : array of NativeUInt ):
    var
        TagList : TATagList
    if Assigned ( Obje ) then:
        TagList . AddTags ( Tags )
        SetAttrsA ( obje , TagList )

function TMUIObject . GetAttObj ( obje : pObject_ ; tag : LongWord ) : NativeUInt:
    var
        Res : NativeUInt
    Res := 0
    if Assigned ( Obje ) then:
        GetAttr ( tag , obje , @ Res )
        Result := Res

class function TMUIObject . DoMethodObj ( Obje : pObject_ ; const Params : array of NativeUInt ) : longint:
    if Assigned ( Obje ) then:
        Result := DoMethodA ( Obje , @ Params )

function TMUIObject . GetEnabled : boolean:
    Result := not boolean ( GetAttribute ( MUIA_Disabled ) )

procedure TMUIObject . SetEnabled ( const AValue : boolean ):
    SetAttribute ( MUIA_Disabled , not AValue )

procedure TMUIObject . SetAttribute ( const Tags : array of NativeUInt ):
    var
        TagList : TATagList
    if Assigned ( FObject ) then:
        TagList . AddTags ( Tags )
        SetAttrsA ( FObject , TagList )

procedure TMUIObject . SetAttribute ( Tag : LongWord ; Data : NativeUInt ):
    var
        Tags : TATagList
    if Assigned ( FObject ) then:
        Tags . AddTag ( Tag , Data )
        SetAttrsA ( FObject , Tags )

procedure TMUIObject . SetAttribute ( Tag : LongWord ; Data : Boolean ):
    var
        TagList : TATagList
    if Assigned ( FObject ) then:
        TagList . AddTag ( Tag , IfThen ( Data , TagTrue , TagFalse ) )
        SetAttrsA ( FObject , TagList )

procedure TMUIObject . SetAttribute ( Tag : LongWord ; Data : Pointer ):
    var
        TagList : TATagList
    if Assigned ( FObject ) then:
        TagList . AddTag ( Tag , NativeUInt ( Data ) )
        SetAttrsA ( FObject , TagList )

function TMUIObject . GetAttribute ( tag : longword ) : NativeUInt:
    var
        Res : NativeUInt
    Res := 0
    if Assigned ( FObject ) then:
        GetAttr ( tag , FObject , @ Res )
    Result := Res

function TMUIObject . DoMethod ( const Params : array of NativeUInt ) : longint:
    if Assigned ( FObject ) then:
        Result := DoMethodA ( FObject , @ Params )

procedure TMUIObject . AddChild ( ChildObj : PObject_ ):
    if Assigned ( ChildObj ) then:
        DoMethod ( [ NativeUInt ( MUIM_Group_InitChange ) ] )
        DoMethod ( [ NativeUInt ( OM_ADDMEMBER ) , NativeUInt ( ChildObj ) ] )
        DoMethod ( [ NativeUInt ( MUIM_Group_ExitChange ) ] )

procedure TMUIObject . RemoveChild ( ChildObj : PObject_ ):
    if Assigned ( ChildObj ) then:
        //sysdebugln('Remove Child: ' + self.classname +' addr:' + HexStr(FObject));
        //DoMethod([NativeUInt(MUIM_Group_InitChange)]);
        DoMethod ( [ NativeUInt ( OM_REMMEMBER ) , NativeUInt ( ChildObj ) ] )
        //DoMethod([NativeUInt(MUIM_Group_ExitChange)]);

function PanelLayoutFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : Longint:
    var
        LMsg : pMUI_LayoutMsg
        i : LongInt
        MUIObj : TMuiObject
        Miw , Mih : Integer
    LMsg := Msg
    Result := LongInt ( True )
    MUIObj := TMuiObject ( Hook ^ . h_Data )
    case LMsg ^ . lm_type of:
        MUILM_MINMAX:
            begin:
                MiW := MUIObj . Width
                MiH := MUIObj . Height
                LMsg ^ . lm_MinMax . MinWidth := 1
                LMsg ^ . lm_MinMax . MinHeight := 1
                LMsg ^ . lm_MinMax . MaxWidth := MUI_MAXMAX
                LMsg ^ . lm_MinMax . MaxHeight := MUI_MAXMAX
                LMsg ^ . lm_MinMax . DefWidth := MiW
                LMsg ^ . lm_MinMax . DefHeight := MiH
            TWinControl ( MUIObj . PasObject ) . Realign
        MUILM_LAYOUT:
            for i := 0 to MUIObj . FChilds . Count - 1 do:
                if MUIObj . FChilds . Items [ i ] is TMUIObject then:
                    TMuiObject ( MUIObj . FChilds . Items [ i ] ) . SetOwnSize

procedure TMUIObject . InstallHooks:
    //writeln(self.classname, ' create obj ', HexStr(FObject));
    ConnectHook ( MUIA_Pressed , TagTrue , @ BtnDownFunc )
    ConnectHook ( MUIA_Pressed , TagFalse , @ BtnUpFunc )

procedure TMUIObject . BasicInitOnCreate ( ):
    {$ifdef CHECKOBJECTS}
    AllItems . Add ( Self )
    {$endif}
    Caret := nil
    EHNode := nil
    MUIDrawing := False
    FMUICanvas := TMUICanvas . Create
    FMUICanvas . MUIObject := self
    BlockRedraw := False
    FChilds := TObjectList . Create ( False )
    FParent := nil
    VScroll := nil
    HSCroll := nil
    FirstPaint := True

constructor TMUIObject . Create ( ObjType : LongInt ; const Params : TAParamList ):
    inherited Create
    BasicInitOnCreate
    //SysDebugln(self.classname + 'create Type '+  IntToStr(ObjType));
    //writeln(self.classname, ' create obj ', ObjType);
    FObject := MUI_MakeObjectA ( ObjType , Params . GetParamPointer )
    if not Assigned ( FObject ) then:
        raise EInvalidOperation . Create ( Self . Classname + ': Unable to Create Object Type: ' + IntToStr ( ObjType ) )
    InstallHooks
    //writeln('create obj: ',self.classname,' addr:', inttoHex(Cardinal(FObject),8));

constructor TMUIObject . Create ( AClassName : PChar ; const Tags : TATagList ):
    inherited Create
    BasicInitOnCreate ( )
    //writeln(self.classname, ' create obj class ', AClassName);
    //SysDebugln(self.classname + 'create class ' + AClassName);
    //Tags.DebugPrint;
    FObject := MUI_NewObjectA ( AClassName , Tags . GetTagPointer )
    if not Assigned ( FObject ) then:
        raise EInvalidOperation . Create ( Self . Classname + ': Unable to Create Object Class: ' + AClassName )
    //writeln('    ----- ');
    InstallHooks
    //writeln('create class: ',self.classname,' addr:', inttoHex(Cardinal(FObject),8));

constructor TMUIObject . Create ( AClassType : PIClass ; const Tags : TATagList ):
    inherited Create
    BasicInitOnCreate ( )
    SetHook ( LayoutHook , @ PanelLayoutFunc , self )
    Tags . AddTag ( MUIA_Group_LayoutHook , NativeUInt ( @ LayoutHook ) )
    //SysDebugln(self.classname + 'create Class Type $' + HexStr(AClassType));
    //writeln(self.classname, ' create type');
    FObject := NewObjectA ( AClassType , nil , Tags . GetTagPointer )
    if not Assigned ( FObject ) then:
        raise EInvalidOperation . Create ( Self . Classname + ': Unable to own Create Object Class' )
    if Assigned ( FObject ) then:
        Pointer ( INST_DATA ( AClassType , Pointer ( FObject ) ) ^ ) := Self
    InstallHooks
    //writeln('create classtype: ',self.classname,' addr:', inttoHex(Cardinal(FObject),8));

destructor TMUIObject . Destroy:
    var
        i : Integer
        DestroyObj : PObject_
        OldParent : TMuiObject
    {$ifdef CHECKOBJECTS}
    AllItems . Remove ( Self )
    {$endif}
    //writeln('destroy ', HexStr(PasObject));
    if FocusWidget = HWnd ( PasObject ) then:
        FocusWidget := 0
    BlockRedraw := True
    BlockLayout := True
    //writeln(self.classname, '--> destroy');
    if Assigned ( HScroll ) then:
        HScroll . Free
    if Assigned ( VScroll ) then:
        VScroll . Free
    HScroll := nil
    VScroll := nil
    //
    DestroyObj := FObject
    OldParent := FParent
    FObject := nil
    //
    //writeln(self.classname, ' 1');
    if Assigned ( OldParent ) then:
        OldParent . RemoveChild ( DestroyObj )
    SetParent ( nil )
    //writeln(self.classname , ' 2 --- Destroy object ', HexStr(DestroyObj));
    MuiApp . AddDestroyObj ( DestroyObj )
    DestroyObj := nil
    //if Assigned(DestroyObj) then
    //  MUI_DisposeObject(DestroyObj);
    //writeln(self.classname, ' 3 ');
    FChilds . Free
    FMUICanvas . Free
    if not ( self is TMUIApplication ) then:
        MUIApp . RemInvalidatedObject ( Self )
    for i := 0 to High ( HookList ) do:
        if Assigned ( HookList [ i ] ) then:
            Dispose ( HookList [ i ] )
        HookList [ i ] := nil
    SetLength ( HookList , 0 )
    inherited
    BlockLayout := False
    //writeln(self.classname, '<-- muiobject destroy');

procedure TMUIObject . CreateScrollbars:
    var
        Tags1 , Tags2 : TATagList
    if not Assigned ( VScroll ) then:
        Tags1 . Clear
        Tags1 . AddTags ( [ MUIA_Group_Horiz , TagFalse ] )
        VScroll := TMUIScrollBar . Create ( Tags1 )
        VScroll . PasObject := Self . PasObject
        VScroll . Parent := self
        {$ifdef Amiga}
        VScroll . Visible := True ; {$else} VScroll . Visible := False
        {$endif}
    //
    if not Assigned ( HScroll ) then:
        Tags2 . Clear
        Tags2 . AddTags ( [ MUIA_Group_Horiz , TagTrue ] )
        HScroll := TMUIScrollBar . Create ( Tags2 )
        HScroll . PasObject := Self . PasObject
        HScroll . Parent := Self
        HScroll . Visible := False
    if PasObject is TWinControl then:
        TWinControl ( pasobject ) . InvalidateClientRectCache ( True )
    SetScrollbarPos

procedure TMUIObject . SetScrollbarPos:
    if Assigned ( VScroll ) then:
        VScroll . Width := 16
        VScroll . Left := FWidth - VScroll . Width
        VScroll . Top := 0
        VScroll . Height := FHeight
    if Assigned ( HScroll ) then:
        HScroll . Height := 18
        HScroll . Top := FHeight - HScroll . Height
        HScroll . Left := 0
        HScroll . Width := FWidth - 16

procedure TMUIObject . SetOwnSize:
    var
        i : longint
        w , h : LongInt
    //writeln(self.classname, '-->setownsize ', pasobject.classname);
    if not Assigned ( FObject ) then:
        Exit
    if BlockRedraw or BlockLayout then:
        Exit
    w := Min ( FWidth , OBJ_MaxWidth ( FObject ) )
    w := Max ( w , OBJ_MinWidth ( FObject ) )
    h := Min ( FHeight , OBJ_MaxHeight ( FObject ) )
    h := Max ( h , OBJ_MinHeight ( FObject ) )
    //writeln(self.classname,' setsize ', FLeft, ', ', FTop, ' - ', FWidth, ', ', FHeight,' count: ', Fchilds.Count, ' obj ', pasobject.classname);
    MUI_Layout ( FObject , FLeft , FTop , w , h , 0 )
    //writeln(self.classname, '  setsize done');
    for i := 0 to FChilds . Count - 1 do:
        //writeln(self.classname, '  Child ', i);
        if FChilds . Items [ i ] is TMUIObject then:
            TMuiObject ( FChilds . Items [ i ] ) . SetOwnSize
    //writeln(self.classname, '<--setownsize');

procedure TMUIObject . Redraw:
    if BlockRedraw then:
        Exit
    DoMethod ( [ NativeUInt ( MUIM_Group_InitChange ) ] )
    DoMethod ( [ NativeUInt ( MUIM_Group_ExitChange ) ] )

{ TMuiApplication }

function TMuiApplication . GetIconified : boolean:
    Result := boolean ( GetAttribute ( MUIA_Application_Iconified ) )

procedure TMuiApplication . SetIconified ( const AValue : boolean ):
    SetAttribute ( MUIA_Application_Iconified , AValue )

procedure TMuiApplication . CheckTimer:
    var
        i : Integer
        Num : Integer
    i := 0
    Num := FTimers . Count
    while i < FTimers . Count do:
        TMUITimer ( FTimers . items [ i ] ) . CheckTimer
        if Num = FTimers . Count then:
            Inc ( i )
        else:
            Num := FTimers . Count

procedure TMuiApplication . AddChild ( ChildObj : PObject_ ):
    inherited AddChild ( ChildObj )
    if FMainWin = nil then:
        FMainWin := ChildObj
        //SetAttribute(MUIA_Application_Window, ChildObj);
        //CallHook(PHook(OCLASS(FMainWin)), FMainWin,
        //  [PtrInt(MUIM_Notify), PtrInt(MUIA_Window_CloseRequest), TagTrue,
        //  PtrInt(FObject), 2, PtrInt(MUIM_Application_ReturnID),
        //  PtrInt(MUIV_Application_ReturnID_Quit)]);

procedure TMuiApplication . RemoveChild ( ChildObj : PObject_ ):
    inherited RemoveChild ( ChildObj )
    if ChildObj = FMainWin then:
        FMainWin := nil
        //SetAttribute(MUIA_Application_Window, nil);

type
    TRexxMsg = record:
        rm_Node : TMessage
        rm_TaskBlock : APTR
        rm_LibBase : APTR
        rm_Action : LongInt
        rm_Result1 : LongInt
        rm_Result2 : PtrInt
        rm_Args : array [ 0 .. 15 ] of STRPTR
        rm_MsgPort : PMsgPort
        rm_CommAddr : STRPTR
        rm_FileExt : STRPTR
        rm_Stdin : BPTR
        rm_Stdout : BPTR
        rm_Avail : LongInt
    PRexxMsg = ^ TRexxMsg

function RexxHookEvent ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        RexxMsg : PRexxMsg
        Txt : string
    Result := 20
    if Assigned ( Msg ) then:
        RexxMsg := Msg
        Txt := ''
        Result := MuiApp . GotRexxMsg ( RexxMsg ^ . rm_Args [ 0 ] , Txt )
        if Txt <> '' then:
            Txt := Txt + #13#10
            doswrite ( RexxMsg ^ . rm_Stdout , PChar ( Txt ) , Length ( Txt ) )

function TMuiApplication . GotRexxMsg ( Param : string ; out ReturnText : string ) : LongInt:
    Result := 20
    ReturnText := 'Rexx not supported'
    if Assigned ( FOnRexxMsg ) then:
        ReturnText := ''
        Result := FOnRexxMsg ( Param , ReturnText )

procedure TMuiApplication . InstallHooks:
    SetHook ( FRexxHook , @ RexxHookEvent , Self )
    SetAttribute ( MUIA_Application_RexxHook , PtrUInt ( @ FRexxHook ) )

constructor TMuiApplication . Create ( const Tags : TATagList ):
    FObjectsToDestroy := Classes . TList . Create
    //
    inherited Create ( MUIC_Application , Tags )
    FThreadID := GetThreadId
    FSignals := 0
    FTimers := TObjectList . Create
    FTimers . OwnsObjects := True
    FInvalidatedObjects := TObjectList . Create
    FInvalidatedObjects . OwnsObjects := False
    InRedrawList := False

destructor TMuiApplication . Destroy:
    FTimers . Free
    FInvalidatedObjects . Free
    inherited Destroy
    DestroyPendingObjs
    FObjectsToDestroy . Free

procedure TMuiApplication . DestroyPendingObjs:
    var
        i : Integer
    for i := 0 to FObjectsToDestroy . Count - 1 do:
        MUI_DisposeObject ( FObjectsToDestroy [ i ] )
    FObjectsToDestroy . Clear

procedure TMuiApplication . AddDestroyObj ( DestroyObj : PObject_ ):
    if Assigned ( DestroyObj ) then:
        FObjectsToDestroy . Add ( DestroyObj )

function TMuiApplication . NewInput ( Signals : PLongword ) : longword:
    Result := DoMethod ( [ NativeUInt ( Signals ) ] )

procedure TMuiApplication . DoMUIDraw:
    //writeln('MUI Draw for application called');

procedure TMuiApplication . ProcessMessages:
    if GetThreadId <> FThreadID then:
        SysDebugln ( 'ProcessMessages called inside a Thread' )
    RedrawList
    CheckTimer
    if PtrInt ( DoMethod ( [ MUIM_Application_NewInput , PtrUInt ( @ FSignals ) ] ) ) = MUIV_Application_ReturnID_Quit then:
        //writeln('got terminate1'); // no need to terminate self, LCL will do it for us
        //Application.Terminate;
        Exit

procedure TMuiApplication . WaitMessages:
    if GetThreadId <> FThreadID then:
        SysDebugln ( 'ProcessMessages called inside a Thread' )
    RedrawList
    CheckTimer
    if DoMethod ( [ MUIM_Application_NewInput , PtrUInt ( @ FSignals ) ] ) = MUIV_Application_ReturnID_Quit then:
        //writeln('got terminate2');
        //Application.Terminate;
        Exit
    if ( FSignals <> 0 ) then:
        FSignals := CheckSignal ( FSignals or SIGBREAKF_CTRL_C )
        if FTerminated or ( ( FSignals and SIGBREAKF_CTRL_C ) <> 0 ) then:
            //writeln('got terminate3');
            Application . Terminate
            Exit
        Sleep ( 25 )
    CheckTimer

function TMuiApplication . CreateTimer ( Interval : integer ; TimerFunc : TWSTimerProc ) : TLCLHandle:
    var
        NewTimer : TMUITimer
    NewTimer := TMUITimer . create
    NewTimer . StartTime := GetLCLTime
    NewTimer . Interval := Interval
    NewTimer . Func := TimerFunc
    NewTimer . Handle := TLCLHandle ( NewTimer )
    FTimers . Add ( NewTimer )
    Result := NewTimer . Handle

function TMuiApplication . DestroyTimer ( TimerHandle : TLCLHandle ) : boolean:
    Result := True
    if TimerHandle <> 0 then:
        FTimers . Remove ( TObject ( TimerHandle ) )

procedure TMuiApplication . AddInvalidatedObject ( AObj : TMUIObject ):
    var
        Index : Integer
        PObj : TMUIObject
    if not Assigned ( AObj ) then:
        Exit
    PObj := AObj
    while Assigned ( PObj ) do:
        Index := FInvalidatedObjects . IndexOf ( AObj )
        if Index >= 0 then:
            Exit
        PObj := PObj . Parent
    FInvalidatedObjects . Add ( AObj )

procedure TMuiApplication . RemInvalidatedObject ( AObj : TMUIObject ):
    var
        Index : Integer
    if not Assigned ( AObj ) then:
        Exit
    Index := FInvalidatedObjects . IndexOf ( AObj )
    if Index < 0 then:
        Exit
    FInvalidatedObjects . Delete ( Index )

procedure TMuiApplication . RedrawList:
    var
        ActObj : TMUIObject
    if InRedrawList then:
        Exit
    InRedrawList := True
    try:
        while FInvalidatedObjects . Count > 0 do:
            ActObj := TMUIObject ( FInvalidatedObjects . Items [ 0 ] )
            FInvalidatedObjects . Delete ( 0 )
            ActObj . DoMUIDraw
    finally:
        InRedrawList := False

{ TMuiArea }

function TMuiArea . GetChecked : Boolean:
    Result := boolean ( GetAttribute ( MUIA_Selected ) )

procedure TMuiArea . SetChecked ( const AValue : Boolean ):
    if Checked = AValue then:
        Exit
    FBlockChecked := True
    SetAttribute ( MUIA_Selected , AValue )
    FBlockChecked := False

function TMuiArea . GetCaption : string:
    var
        Pc : PChar
    // removed as long MorphOS Crashes at this point
    //Result := '';
    //Pc := PChar(GetAttribute(MUIA_Text_Contents));
    //if Assigned(PC) then
    Result := FCaption
    //string(Pc);

function TMuiArea . GetDragable : boolean:
    Result := boolean ( GetAttribute ( MUIA_Draggable ) )

function TMuiArea . GetDropable : boolean:
    Result := boolean ( GetAttribute ( MUIA_Dropable ) )

function TMuiArea . GetEnabled : boolean:
    Result := not boolean ( GetAttribute ( MUIA_Disabled ) )

function TMuiArea . GetHint : string:
    Result := string ( PChar ( GetAttribute ( MUIA_ShortHelp ) ) )

procedure TMuiArea . SetCaption ( const AValue : string ):
    FCaption := AValue
    SetAttribute ( MUIA_Text_Contents , PChar ( FCaption ) )

procedure TMuiArea . SetDragable ( const AValue : boolean ):
    SetAttribute ( MUIA_Draggable , AValue )

procedure TMuiArea . SetDropable ( const AValue : boolean ):
    SetAttribute ( MUIA_Dropable , AValue )

procedure TMuiArea . SetEnabled ( const AValue : boolean ):
    SetAttribute ( MUIA_Disabled , not AValue )

procedure TMuiArea . SetHint ( const AValue : string ):
    SetAttribute ( MUIA_ShortHelp , PChar ( AValue ) )

function TMuiArea . GetTabStop : boolean:
    Result := GetAttribute ( NativeUInt ( MUIA_CycleChain ) ) <> 0

procedure TMuiArea . SetTabStop ( const AValue : boolean ):
    SetAttribute ( MUIA_CycleChain , AValue )

function TColorToImageSpec ( ACol : TColor ) : string:
    var
        r , g , b : Byte
    if ACol and $FF000000 <> 0 then:
        ACol := Widgetset . GetSysColor ( ( ACol and $1F ) )
    r := Red ( ACol )
    g := Green ( ACol )
    b := Blue ( ACol )
    Result := '2:' + IntToHex ( r , 2 ) + IntToHex ( r , 2 ) + IntToHex ( r , 2 ) + IntToHex ( r , 2 ) + ',' + IntToHex ( g , 2 ) + IntToHex ( g , 2 ) + IntToHex ( g , 2 ) + IntToHex ( g , 2 ) + ',' + IntToHex ( b , 2 ) + IntToHex ( b , 2 ) + IntToHex ( b , 2 ) + IntToHex ( b , 2 )

procedure TMUIArea . SetColor ( const AValue : TColor ):
    var
        ColSet : string
    FColor := AValue
    if AValue = clNone then:
        exit
    if FColor = clDefault then:
        FColor := clBtnFace
    if FColor <> clNone then:
        ColSet := TColorToImageSpec ( FColor )
        SetAttribute ( MUIA_Background , PChar ( ColSet ) )

{$PACKRECORDS 4}
type
    TehNode = record:
        ehn_Node : TNode
        ehn_Flags : Word
        ehn_Object : PObject_
        ehn_Class : PIClass
        ehn_Events : ULONG
        ehn_Priority : Byte

function RawKeyToKeycode ( RawKey : Byte ) : Word:
    const
        // $00
        // $01  1
        // $02  2
        // $03  3
        // $04  4
        // $05  5
        // $06  6
        // $07  7
        // $08  8
        // $09  9
        // $0a  0
        // $0b
        // $0c  //VK_CLEAR?
        // $0d
        // $0e
        // $0f
        // $10
        // $11
        // $12  e
        // $13
        // $14
        // $15
        // $16
        // $17
        // $18
        // $19
        // $1a
        // $1b
        // $1c
        // $1d
        // $1e
        //keyModeSwitch,    // $1f
        // $20  a
        //keyPrior,      // $21
        // $22  d
        // $23
        // $24
        // $25
        // $26
        // $27
        // $28
        // $29
        //keyPrintScreen,   // $2a
        //keyExecute,      // $2b
        //keyPrintScreen,  // $2c
        // $2d
        // $2e
        // $2f
        // $30
        // $31
        // $32
        // $33  c
        // $34
        // $35  b
        // $36
        // $37
        // $38
        // $39
        // $3a
        // $3b
        // $3c
        // $3d
        // $3e
        // $3f
        // $40
        // $41
        // $42
        // $43
        // $44
        // $45
        // $46
        // $47
        // $48
        // $49
        // $4a
        // $4b  'K'
        // $4c  'L'
        // $4d  'M'
        // $4e  'N'
        // $4f  'O'
        // $50  'P'
        // $51  'Q'
        // $52  'R'
        // $53  'S'
        // $54  'T'
        // $55  'U'
        // $56  'V'
        // $57  'W'
        // $58  'X'
        // $59  'Y'
        // $5a  'Z'
        // $5b  VK_LWIN
        // $5c  VK_RWIN
        // $5d  VK_APPS
        // $5e
        // $5f  VK_SLEEP
        // $60
        // $61
        // $62
        // $63
        // $64
        //VK_RMENU,         // $65
        // $66
        //VK_P7,       // $67
        //VK_P8,        // $68
        //VK_P9,        // $69
        //VK_PAsterisk, // $6a
        //VK_PPlus,     // $6b
        //VK_PSeparator,    // $6c
        //VK_PMinus,        // $6d
        //VK_PDecimal,  // $6eL
        // $6f
        // $70  VK_F1
        // $71  VK_F2
        // $72  VK_F3
        // $73  VK_F4
        // $74  VK_F5
        // $75  VK_F6
        // $76  VK_F7
        // $77  VK_F8
        // $78  VK_F9
        // $79  VK_F10
        // $7a  VK_F11
        // $7b  VK_F12
        // $7c  VK_F13
        // $7d  VK_F14
        // $7e  VK_F15
        // $7f  VK_F16
        // $80  VK_F17
        // $81  VK_F18
        // $82  VK_F19
        // $83  VK_F20
        // $84  VK_F21
        // $85  VK_F22
        // $86  VK_F23
        // $87  VK_F24
        // $88
        // $89
        // $8a
        // $8b
        // $8c
        // $8d
        // $8e
        // $8f
        // $90  VK_NUMLOCK
        // $91  VK_SCROLL
        // $92  VK_OEM_NEC_EQUAL
        // $93  VK_OEM_FJ_MASSHOU
        // $94  VK_OEM_FJ_TOUROKU
        // $95  VK_OEM_FJ_LOYA
        // $96  VK_OEM_FJ_ROYA
        // $97
        // $98
        // $99
        // $9a
        // $9b
        // $9c
        // $9d
        // $9e
        // $9f
        //VK_ShiftL,        // $a0  VK_LSHIFT
        //VK_ShiftR,        // $a1  VK_RSHIFT
        //VK_CtrlL,     // $a2  VK_LCONTROL
        //VK_CtrlR,     // $a3  VK_RCONTROL
        // $a4  VK_LMENU
        // $a5  VK_RMENU
        // $a6  VK_BROWSER_BACK
        // $a7  VK_BROWSER_FORWARD
        // $a8  VK_BROWSER_REFRESH
        // $a9  VK_BROWSER_STOP
        // $aa  VK_BROWSER_SEARCH
        // $ab  VK_BROWSER_FAVORITES
        // $ac  VK_BROWSER_HOME
        // $ad  VK_VOLUME_MUTE
        // $ae  VK_VOLUME_DOWN
        // $af  VK_VOLUME_UP
        // $b0  VK_MEDIA_NEXT_TRACK
        // $b1  VK_MEDIA_PREV_TRACK
        // $b2  VK_MEDIA_STOP
        // $b3  VK_MEDIA_PLAY_PAUSE
        // $b4  VK_LAUNCH_MAIL
        // $b5  VK_LAUNCH_MEDIA_SELECT
        // $b6  VK_LAUNCH_APP1
        // $b7  VK_LAUNCH_APP2
        // $b8
        // $b9
        {U Umlaut}
        // $ba  VK_OEM_1
        {+ char}
        // $bb  VK_OEM_PLUS
        {, char}
        // $bc  VK_OEM_COMMA
        {- char}
        // $bd  VK_OEM_MINUS
        {. char}
        // $be  VK_OEM_PERIOD
        {# char}
        // $bf  VK_OEM_2
        {O Umlaut}
        // $c0  VK_OEM_3
        // $c1
        // $c2
        // $c3
        // $c4
        // $c5
        // $c6
        // $c7
        // $c8
        // $c9
        // $ca
        // $cb
        // $cc
        // $cd
        // $ce
        // $cf
        // $d0
        // $d1
        // $d2
        // $d3
        // $d4
        // $d5
        // $d6
        // $d7
        // $d8
        // $d9
        // $da
        // $db  VK_OEM_4
        //VK_DeadCircumflex,    // $dc  VK_OEM_5
        //VK_DeadAcute, // $dd  VK_OEM_6
        {A Umlaut}
        // $de  VK_OEM_7
        // $df  VK_OEM_8
        // $e0
        // $e1  VK_OEM_AX
        {< char}
        // $e2  VK_OEM_102
        // $e3  VK_ICO_HELP
        //VK_P5,        // $e4  VK_ICO_00
        // $e5  VK_PROCESSKEY
        // $e6  VK_ICO_CLEAR
        // $e7  VK_PACKET
        // $e8
        // $e9  VK_OEM_RESET
        // $ea  VK_OEM_JUMP
        // $eb  VK_OEM_PA1
        // $ec  VK_OEM_PA2
        // $ed  VK_OEM_PA3
        // $ee  VK_OEM_WSCTRL
        // $ef  VK_OEM_CUSEL
        // $f0  VK_OEM_ATTN
        // $f1  VK_OEM_FINISH
        // $f2  VK_OEM_COPY
        // $f3  VK_OEM_AUTO
        // $f4  VK_OEM_ENLW
        // $f5  VK_OEM_BACKTAB
        // $f6  VK_ATTN
        // $f7  VK_CRSEL
        // $f8  VK_EXSEL
        // $f9  VK_EREOF
        // $fa  VK_PLAY
        // $fb  VK_ZOOM
        // $fc  VK_NONAME
        // $fd  VK_PA1
        // $fe  VK_OEM_CLEAR
        // $ff
        TranslTable : array [ Byte ] of Integer = ( - 1 , 49 , 50 , 51 , 52 , 53 , 54 , 55 , 56 , 57 , 58 , 59 , 187 , VK_Return , - 1 , VK_NUMPAD0 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , VK_NUMPAD1 , VK_NUMPAD2 , VK_NUMPAD3 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , VK_Select , 145 , 146 , 147 , VK_NUMPAD4 , VK_NUMPAD5 , VK_NUMPAD6 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , 188 , 190 , 189 , - 1 , $6c , VK_NUMPAD7 , VK_NUMPAD8 , VK_NUMPAD9 , $20 , VK_BACK , VK_TAB , - 1 , - 1 , - 1 , VK_DELETE , VK_INSERT , VK_PRIOR , VK_NEXT , - 1 , VK_F11 , VK_Up , VK_Down , VK_Right , VK_Left , VK_F1 , VK_F2 , VK_F3 , VK_F4 , VK_F5 , VK_F6 , VK_F7 , VK_F8 , VK_F9 , VK_F10 , VK_NumLock , VK_DIVIDE , VK_MULTIPLY , VK_SUBTRACT , VK_ADD , VK_Pause , VK_LShift , VK_LShift , VK_CAPITAL , VK_CONTROL , VK_MENU , $e6 , VK_LWIN , VK_RWIN , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , VK_F12 , VK_Home , VK_End , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , VK_F12 , VK_F13 , VK_F14 , VK_F15 , VK_F16 , VK_F17 , VK_F18 , VK_F19 , VK_F20 , VK_F21 , VK_F22 , VK_F23 , VK_F24 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , VK_NumLock , VK_Scroll , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 , - 1 )
    Result := 0
    if TranslTable [ RawKey ] = - 1 then:
        Result := 0
    else:
        Result := TranslTable [ RawKey ]
    //writeln('tranbslate Key ', RawKey, ' $',IntToHex(RawKey, 2),' -> ', Result);

function KeyboardShiftState ( State : Word ) : PtrInt:
    Result := 0
    if State and IEQUALIFIER_LALT <> 0 then:
        Result := Result or MK_ALT
    //if State and IEQUALIFIER_RALT <> 0 then
    //  Result := Result or MK_ALT;
    //writeln('ShiftState AROS: ', HexStr(Pointer(State)), ' and ', HexStr(Pointer(IEQUALIFIER_LALT)),' -> ', HexStr(Pointer(Result)));

{ ######################################################################
  DRAW Event for Dispatcher}
function DrawEvent ( cl : PIClass ; Obj : PObject_ ; Msg : intuition . PMsg ) : longword:
    var
        MUIB : TMUIObject
        Buffered : Boolean
        ri : PMUI_RenderInfo
        rp : PRastPort
        li : pLayer_Info
        clip : Pointer
        WithScrollbars : Boolean
        PaintX , PaintY : Integer
        PaintH , PaintW : Integer
    MUIB := TMUIObject ( INST_DATA ( cl , Pointer ( obj ) ) ^ )
    //sysdebugln('->>DRAW');
    //if (PMUIP_Draw(msg)^.Flags and MADF_DRAWOBJECT = 0) then
    // Exit;
    Buffered := True
    rp := nil
    ri := MUIRenderInfo ( Obj )
    if Assigned ( ri ) then:
        rp := ri ^ . mri_RastPort
    if Assigned ( rp ) then:
        MUIB := TMUIObject ( INST_DATA ( cl , Pointer ( obj ) ) ^ )
        clip := MUI_AddClipping ( ri , Obj_Left ( obj ) , Obj_top ( Obj ) , Obj_Width ( Obj ) , Obj_Height ( Obj ) )
        try:
            if Assigned ( MUIB ) then:
                if MUIB . FirstPaint and ( MUIB is TMUIGroupBox ) then:
                    MUIB . FirstPaint := False
                    TWinControl ( MUIB . pasobject ) . InvalidateClientRectCache ( True )
                //writeln('-->Draw ', muib.classname, ' ', HexStr(MUIB.FMUICanvas));
                //if MUIB.MUIDrawing then
                WithScrollbars := Assigned ( MUIB . VScroll ) and Assigned ( MUIB . HScroll )
                //
                if ( MUIB . FChilds . Count = 0 ) or ( ( MUIB . FChilds . Count = 2 ) and WithScrollbars ) then:
                    //PMUIP_Draw(msg)^.Flags := MADF_DRAWOBJECT;
                    //Result := DoSuperMethodA(cl, obj, msg);
                    if MUIB . MUIDrawing then:
                        Result := DoSuperMethodA ( cl , obj , msg )
                else:
                    {.$ifndef MorphOS}
                    // makes strong flicker on MorphOS
                    if MUIB is TMuiGroup then:
                        Result := DoSuperMethodA ( cl , obj , msg )
                    {.$endif}
                //Result := DoSuperMethodA(cl, obj, msg);
                Buffered := True
                //not MUIB.MUIDrawing;//(MUIB.FChilds.Count = 0) or ((MUIB.FChilds.Count = 2) and WithScrollbars);
                if MUIB is TMUIWindow then:
                    PaintX := Obj_Left ( Obj )
                    PaintY := Obj_Top ( Obj )
                    PaintW := Obj_Width ( Obj )
                    PaintH := Obj_Height ( Obj )
                else:
                    PaintX := Obj_MLeft ( Obj )
                    PaintY := Obj_MTop ( Obj )
                    PaintW := Obj_MWidth ( Obj )
                    PaintH := Obj_MHeight ( Obj )
                // make sure we stay inside the window (MOS/Amiga need this)
                PaintW := Min ( PaintW , ( ri ^ . mri_Window ^ . Width - PaintX ) - ri ^ . mri_Window ^ . BorderRight )
                PaintH := Min ( PaintH , ( ri ^ . mri_Window ^ . Height - PaintY ) - ri ^ . mri_Window ^ . BorderBottom )
                //
                if WithScrollbars then:
                    if MUIB . VScroll . Visible then:
                        PaintW := PaintW - MUIB . VScroll . Width
                    If MUIB . HScroll . Visible then:
                        PaintH := PaintH - MUIB . HScroll . Height
                    //writeln('-->Draw ', muib.classname, ' ', HexStr(MUIB.FMUICanvas));
                if Buffered then:
                    MUIB . FMUICanvas . DrawRect := Rect ( 0 , 0 , PaintW , PaintH )
                    MUIB . FMUICanvas . RastPort := CreateRastPortA
                    li := NewLayerInfo ( )
                    MUIB . FMUICanvas . RastPort ^ . Bitmap := AllocBitMap ( PaintW , PaintH , rp ^ . Bitmap ^ . Depth , {$ifdef AROS} 0 {$else} BMF_MINPLANES {$endif} , rp ^ . Bitmap )
                    MUIB . FMUICanvas . RastPort ^ . Layer := CreateUpFrontHookLayer ( li , MUIB . FMUICanvas . RastPort ^ . Bitmap , 0 , 0 , PaintW - 1 , PaintH - 1 , LAYERSIMPLE , nil , nil )
                    ClipBlit ( rp , PaintX , PaintY , MUIB . FMUICanvas . RastPort , 0 , 0 , PaintW , PaintH , $00C0 )
                else:
                    MUIB . FMUICanvas . RastPort := rp
                    MUIB . FMUICanvas . DrawRect := Rect ( PaintX , PaintY , PaintW , PaintH )
                MUIB . FMUICanvas . Offset . X := 0
                MUIB . FMUICanvas . Offset . Y := 0
                MUIB . FMUICanvas . Position . X := 0
                MUIB . FMUICanvas . Position . Y := 0
                MUIB . FMUICanvas . RenderInfo := ri
                MUIB . FMUICanvas . DeInitCanvas
                MUIB . FMUICanvas . InitCanvas
                //writeln('-->Draw ', MUIB.FMUICanvas.DrawRect.Top, ', ', MUIB.FMUICanvas.DrawRect.Bottom);
                MUIB . DoRedraw
                if Assigned ( MUIB . FOnDraw ) then:
                    MUIB . FOnDraw ( MUIB )
                MUIB . FMUICanvas . DeInitCanvas
                if Buffered and Assigned ( MUIB . FMUICanvas . RastPort ) then:
                    ClipBlit ( MUIB . FMUICanvas . RastPort , 0 , 0 , rp , PaintX , PaintY , PaintW , PaintH , $00C0 )
                    DeleteLayer ( 0 , MUIB . FMUICanvas . RastPort ^ . layer )
                    DisposeLayerInfo ( li )
                    MUIB . FMUICanvas . RastPort ^ . layer := nil
                    FreeBitmap ( MUIB . FMUICanvas . RastPort ^ . Bitmap )
                    FreeRastPortA ( MUIB . FMUICanvas . RastPort )
                MUIB . FMUICanvas . RastPort := nil
                //writeln('<--Draw ', muib.classname);
        finally:
            MUI_RemoveClipRegion ( ri , clip )
            MUIB . FMUICanvas . RastPort := nil
        MUIB . DoChildRedraw ( )
    Result := 0
{END Draw event
########################################################################}

const
    MUI_EHF_GUIMODE = 1 shl 1

function Dispatcher ( cl : PIClass ; Obj : PObject_ ; Msg : intuition . PMsg ) : longword:
    var
        MUIB : TMUIObject
        MUIParent : TMUIObject
        p : TMUIObject
        HEMsg : PMUIP_HandleEvent
        ri : PMUI_RenderInfo
        iMsg : PIntuiMessage
        winObj : PObject_
        relX , relY : Integer
        Buff : array [ 0 .. 19 ] of Char
        Ret : Integer
        CharCode : Word
        KeyData : PtrInt
        KeyUp : Boolean
        ie : TInputEvent
        Win : PWindow
        CurTime : Int64
        MUIWin : TMUIWindow
        IsSysKey : Boolean
        EatEvent : Boolean
        Key : Char
        i : Integer
        {$ifdef AmigaOS4}
        data : PIntuiWheelData
        {$endif}
    Result := 0
    MUIB := nil
    MUIWin := nil
    //write('Enter Dispatcher with: ', Msg^.MethodID);
    case Msg ^ . MethodID of:
        // ################# Setup EVENT #######################################
        MUIM_SETUP:
            //writeln(' setup');
            Result := DoSuperMethodA ( cl , obj , msg )
            MUIB := TMUIObject ( INST_DATA ( cl , Pointer ( obj ) ) ^ )
            if Assigned ( MUIB ) then:
                New ( MUIB . EHNode )
                FillChar ( MUIB . EHNode ^ , SizeOf ( MUIB . EHNode ^ ) , 0 )
                P := MUIB
                MUIB . EHNode ^ . ehn_Priority := Byte ( - 100 )
                repeat:
                    Inc ( MUIB . EHNode ^ . ehn_Priority )
                    p := p . Parent
                until P = nil

                MUIB . EHNode ^ . ehn_Flags := MUI_EHF_GUIMODE
                MUIB . EHNode ^ . ehn_Object := obj
                MUIB . EHNode ^ . ehn_Class := cl
                MUIB . EHNode ^ . ehn_Events := IDCMP_MOUSEBUTTONS or IDCMP_MOUSEMOVE or IDCMP_RAWKEY
                {$ifdef AmigaOS4}
                MUIB . EHNode ^ . ehn_Events := MUIB . EHNode ^ . ehn_Events or IDCMP_EXTENDEDMOUSE
                {$endif}
                winObj := OBJ_win ( obj )
                ri := MUIRenderInfo ( Obj )
                WinObj := ri ^ . mri_WindowObject
                DoMethod ( WinObj , [ MUIM_Window_AddEventHandler , NativeUInt ( MUIB . EHNode ) ] )

                //MUIB.SetAttObj(Obj, [MUIA_FillArea, LFalse]);
            //MUI_RequestIDCMP(Obj, IDCMP_MOUSEBUTTONS);
        // ################# Cleanup EVENT #####################################
        MUIM_CLEANUP:
            //write(' cleanup');
            MUIB := TMUIObject ( INST_DATA ( cl , Pointer ( obj ) ) ^ )
            if Assigned ( MUIB ) then:
                DoMethod ( OBJ_win ( obj ) , [ MUIM_Window_RemEventHandler , NativeUInt ( MUIB . EHNode ) ] )
                Dispose ( MUIB . EHNode )
                MUIB . EHNode := nil
            Result := DoSuperMethodA ( cl , obj , msg )
            //MUI_RejectIDCMP(Obj, IDCMP_MOUSEBUTTONS);
        // ################# DRAW EVENT ########################################
        MUIM_Draw:
            Result := DrawEvent ( cl , obj , Msg )
        // ################# Handle EVENT ######################################
        MUIM_HANDLEEVENT:
            Result := 0
            MUIB := TMUIObject ( INST_DATA ( cl , Pointer ( obj ) ) ^ )
            Win := nil
            ri := MUIRenderInfo ( Obj )
            if Assigned ( ri ) then:
                Win := ri ^ . mri_Window
            if Assigned ( MUIB ) and Assigned ( MUIB . PasObject ) and Assigned ( MUIB . Parent ) then:
                HEMsg := Pointer ( Msg )
                iMsg := HeMsg ^ . imsg
                // save Keystate for Winapi.GetKeyState
                KeyState := IMsg ^ . Qualifier
                // Eat this Event if it is inside our border
                // but not inside of any of my Childs
                EatEvent := OBJ_IsInObject ( Imsg ^ . MouseX , Imsg ^ . MouseY , obj )
                if EatEvent and ( not MUIB . Enabled or not MUIB . pasobject . Visible ) then:
                    Result := 0
                    //MUI_EventHandlerRC_Eat;
                    Exit
                //writeln('Imsg^.MouseX: ', Imsg^.MouseX, ' Imsg^.MouseY: ', Imsg^.MouseY, ' Name:', MUIB.pasobject.classname, ' ', MUIB.Visible);
                for i := 0 to MUIB . FChilds . Count - 1 do:
                    //writeln(i, '. child ', obj_left(TMUIObject(MUIB.FCHilds[i]).Obj), ',', obj_top(TMUIObject(MUIB.FCHilds[i]).Obj), ' name ', TMUIObject(MUIB.FCHilds[i]).pasobject.classname, ' visible ', TMUIObject(MUIB.FCHilds[i]).Visible);
                    if OBJ_IsInObject ( Imsg ^ . MouseX , Imsg ^ . MouseY , TMUIObject ( MUIB . FCHilds [ i ] ) . Obj ) and TMUIObject ( MUIB . FCHilds [ i ] ) . Visible then:
                        EatEvent := False
                    // the mouse is inside of one of my Childs! so do not eat it
                MUIParent := MUIB . GetParentWindow
                MUIWin := nil
                if MUIParent is TMuiWindow then:
                    MUIWin := MUIParent as TMuiWindow
                if Assigned ( Win ) and EatEvent then:
                    // Activate the RMBTrap if no menu -> we can use the Right mousekey
                    // get parent window
                    if Assigned ( MUIWin ) then:
                        // if Window has a MainMenu do not catch Right MB
                        //if (Win^.Flags and WFLG_RMBTrap) <> 0 then
                        //  writeln('before RMB TRAP ACTIVE');
                        if MUIWin . HasMenu then:
                            //writeln('NO RMB TRAP');
                            Win ^ . Flags := Win ^ . Flags and not WFLG_RMBTrap
                        else:
                            //writeln('YES RMB TRAP');
                            Win ^ . Flags := Win ^ . Flags or WFLG_RMBTrap
                        //if (Win^.Flags and WFLG_RMBTrap) <> 0 then
                        //   writeln('after RMB TRAP ACTIVE');
                if True then:
                    //writeln(MUIB.classname,' obj Event ', Imsg^.MouseX, ' ', Imsg^.MouseY);
                    // Calc relative mouse coordinates for this Item
                    RelX := Imsg ^ . MouseX - obj_Left ( obj )
                    RelY := Imsg ^ . MouseY - obj_Top ( obj )
                    // Check the EventClass
                    case IMsg ^ . IClass of:
                        // Mouse MOVE  #############################################
                        IDCMP_MOUSEMOVE:
                            LCLSendMouseMoveMsg ( MUIB . PasObject , RelX , RelY , [ ] )
                            if MUIB . LastClick > 0 then:
                                if MUIB . NumMoves > 0 then:
                                    Dec ( MUIB . NumMoves )
                                else:
                                    MUIB . LastClick := - 1
                        // MOUSE BUTTON ############################################
                        IDCMP_MOUSEBUTTONS:
                            // Check the Mouse Status
                            case iMsg ^ . Code of:
                                SELECTDOWN:
                                    // Left Button down
                                    if not EatEvent then:
                                        //writeln('handleevent Exit');
                                        Exit
                                        // Mouse buttons only send if the mouse is inside the Widget
                                    // Check if we have to switch the Focus to the clicked one
                                    if MUIWin . FocusedControl <> MUIB then:
                                        if Assigned ( MUIWin . FocusedControl ) then:
                                            LCLSendKillFocusMsg ( MUIWin . FocusedControl . PasObject )
                                        // send 'Unfocus' message
                                        LCLSendSetFocusMsg ( MUIB . PasObject )
                                        // send 'Focus' message
                                        FocusWidget := HWND ( MUIB . PasObject )
                                    MUIWin . FocusedControl := MUIB
                                    LCLSendMouseDownMsg ( MUIB . PasObject , RelX , RelY , mbLeft , [ ] )
                                    // Check if it is an Double click < 250 ms and less than 3 move events between
                                    CurTime := GetLCLTime
                                    //sysdebugln('mouse down Moved:' + IntToStr(MUIB.NumMoves));
                                    if ( CurTime - MUIB . LastClick <= 750 ) and ( MUIB . NumMoves > 0 ) then:
                                        LCLSendMouseMultiClickMsg ( MUIB . PasObject , RelX , RelY , mbLeft , 2 , [ ] )
                                        // its a double click
                                        MUIB . LastClick := - 1
                                    else:
                                        MUIB . NumMoves := 3
                                        // first click, maybe later as Double Click ;)
                                        MUIB . LastClick := CurTime
                                // Left Mouse UP
                                SELECTUP:
                                    LCLSendMouseUpMsg ( MUIB . PasObject , RelX , RelY , mbLeft , [ ] )
                                // Middle Mouse Down
                                MIDDLEDOWN:
                                    if not EatEvent then:
                                        Exit
                                    // Mouse buttons only send if the mouse is inside the Widget
                                    LCLSendMouseDownMsg ( MUIB . PasObject , RelX , RelY , mbMiddle , [ ] )
                                // Middle Mouse Up
                                MIDDLEUP:
                                    LCLSendMouseUpMsg ( MUIB . PasObject , RelX , RelY , mbMiddle , [ ] )
                                // Right Mouse Down;
                                MENUDOWN:
                                    //if not EatEvent then
                                    //  Exit;  // Mouse buttons only send if the mouse is inside the Widget
                                    if EatEvent then:
                                        LCLSendMouseDownMsg ( MUIB . PasObject , RelX , RelY , mbRight , [ ] )
                                // Right Mouse Up
                                MENUUP:
                                    LCLSendMouseUpMsg ( MUIB . PasObject , RelX , RelY , mbRight , [ ] )
                        {$ifdef AmigaOS4}
                        IDCMP_EXTENDEDMOUSE:
                            if iMsg ^ . Code = IMSGCODE_INTUIWHEELDATA then:
                                data := PIntuiWheelData ( IMsg ^ . IAddress )
                                if not EatEvent then:
                                    Exit
                                RelX := Imsg ^ . MouseX - obj_Left ( obj )
                                RelY := Imsg ^ . MouseY - obj_Top ( obj )
                                // Mouse wheel with Value 120 (from the other interfaces)
                                if Data ^ . WheelY = 1 then:
                                    LCLSendMouseWheelMsg ( MUIB . PasObject , RelX , RelY , - 120 , [ ] )
                                if Data ^ . WheelY = - 1 then:
                                    LCLSendMouseWheelMsg ( MUIB . PasObject , RelX , RelY , + 120 , [ ] )
                        {$endif}
                        // KEYS ####################################################
                        IDCMP_RAWKEY:
                            // Mouse scroll wheel produce a up/down message
                            if ( iMsg ^ . Code = $7A ) or ( iMsg ^ . Code = $7B ) then:
                                if not EatEvent then:
                                    Exit
                                RelX := Imsg ^ . MouseX - obj_Left ( obj )
                                RelY := Imsg ^ . MouseY - obj_Top ( obj )
                                // Mouse wheel with Value 120 (from the other interfaces)
                                if iMsg ^ . Code = $7B then:
                                    LCLSendMouseWheelMsg ( MUIB . PasObject , RelX , RelY , - 120 , [ ] )
                                else:
                                    LCLSendMouseWheelMsg ( MUIB . PasObject , RelX , RelY , + 120 , [ ] )
                            else:
                                // Get the Keyboard Focus (see Mouse Buttons Left Down)
                                if Assigned ( MUIWin ) then:
                                    if Assigned ( MUIWin . FocusedControl ) then:
                                        MUIB := MUIWin . FocusedControl
                                // Keyboard events always get eaten -> focussed Control
                                EatEvent := True
                                // Extrace some data and let MapRawKey do the job
                                KeyUp := ( IMsg ^ . Code and IECODE_UP_PREFIX ) <> 0
                                IMsg ^ . Code := IMsg ^ . Code and not IECODE_UP_PREFIX
                                ie . ie_Class := IECLASS_RAWKEY
                                ie . ie_SubClass := 0
                                ie . ie_Code := IMsg ^ . Code
                                ie . ie_Qualifier := IMsg ^ . Qualifier and ( not ( IEQUALIFIER_CONTROL or IEQUALIFIER_LALT ) )
                                ie . ie_position . ie_addr := PPointer ( iMsg ^ . IAddress ) ^
                                ie . ie_NextEvent := nil
                                Buff [ 0 ] := #0
                                Ret := MapRawKey ( @ ie , @ Buff [ 0 ] , 1 , nil )
                                //writeln('Key: ', MUIB.PasObject.Classname, ' got Key "',Buff[0],'" #', KeyData, ' Ret: ', Ret);
                                Key := Buff [ 0 ]
                                // Shiftstate mainly for ALT
                                // TODO: still not working!!!! ssALT is never set
                                KeyData := KeyboardShiftState ( IMsg ^ . Qualifier )
                                // save KeyState for Winapi.GetKeyState
                                KeyState := IMsg ^ . Qualifier
                                IsSysKey := KeyData <> 0
                                //writeln(' send key: $', IntToHex(KeyData,8) );
                                if Ret = 1 then:
                                    CharCode := RawKeyToKeycode ( IMsg ^ . Code )
                                    if CharCode = 0 then:
                                        CharCode := Ord ( uppercase ( Key ) [ 1 ] )
                                    if KeyUp then:
                                        LCLSendKeyUpEvent ( MUIB . PasObject , CharCode , KeyData , True , False )
                                    else:
                                        //writeln('Down ', Char(CharCode), ' ', Charcode, ' ', Ord(''''));
                                        LCLSendKeyDownEvent ( MUIB . PasObject , CharCode , KeyData , True , False )
                                        if ( IMsg ^ . Qualifier and ( IEQUALIFIER_CONTROL or IEQUALIFIER_LALT ) = 0 ) then:
                                            CharCode := Ord ( Key )
                                            //writeln('Press ', Char(CharCode), '  ', Key,' ' ,charcode);
                                            LCLSendCharEvent ( MUIB . PasObject , CharCode , KeyData , True , False , True )
                                else:
                                    CharCode := RawKeyToKeycode ( IMsg ^ . Code )
                                    if KeyUp then:
                                        LCLSendKeyUpEvent ( MUIB . PasObject , CharCode , KeyData , True , IsSysKey )
                                    else:
                                        LCLSendKeyDownEvent ( MUIB . PasObject , CharCode , KeyData , True , IsSysKey )
                        else:
                            //writeln('IDCMP: ', HexStr(Pointer(IMsg^.IClass)));
                    Result := 0
                    if EatEvent then:
                        Result := MUI_EventHandlerRC_Eat
                else:
                    Result := 0
        else:
            //writeln(Dos.GetLCLTime, ' unknown messageID $', HexStr(Pointer(Msg^.MethodID)));
            Result := DoSuperMethodA ( cl , obj , msg )

procedure DestroyClasses:
    if Assigned ( LCLClass ) then:
        MUI_DeleteCustomClass ( LCLClass )

procedure SetDispatcher ( var Hook : THook ; Func : Pointer ):
    SetHook ( Hook , THookFunc ( Func ) , nil )

procedure CreateClasses:
    LCLClass := MUI_CreateCustomClass ( nil , MUIC_Group , nil , sizeOf ( Pointer ) , nil )
    if not Assigned ( LCLClass ) then:
        writeln ( 'Cannot make class.' )
        DestroyClasses
        halt ( 5 )
    LCLGroupClass := LCLClass ^ . mcc_Class
    SetDispatcher ( LCLGroupClass ^ . cl_Dispatcher , @ Dispatcher )

{$ifdef CHECKOBJECTS}
procedure NotDestroyed:
    var
        i : Integer
    SysDebugLn ( 'not destroyed : ' + IntToStr ( AllItems . Count ) )
    for i := 0 to AllItems . Count - 1 do:
        SysDebugln ( TMuiObject ( AllItems [ i ] ) . Classname )
{$endif}

{$ifdef MorphOS}
procedure InitMorphOS:
    //InitMUIMasterLibrary;
    //InitIntuitionLibrary;
    //InitGraphicsLibrary;
    InitKeymapLibrary
    //InitDiskFontLibrary;
{$endif}

initialization
{$ifdef MorphOS}
InitMorphOS
{$endif}
CreateClasses
{$ifdef CHECKOBJECTS}
AllItems := classes . TList . create
{$endif}
finalization
MUIApp . Free
DestroyClasses
{$ifdef CHECKOBJECTS}
NotDestroyed ; AllItems . Free
{$endif}
end.
