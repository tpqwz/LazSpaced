unit MuiStdCtrls

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Controls , Contnrs , Exec , AmigaDos , Intuition , Utility , Mui , Forms , muidrawing , buttons , Math , Graphics , {$ifdef HASAMIGA} agraphics , cybergraphics , {$ifdef MorphOS} amigalib , {$endif} {$endif} MuiBaseUnit , tagsparamshelper , muiglobal , StdCtrls , muistringsunit , LCLMessageGlue , LMessages

{ TMuiButton }
type

    TMuiButton = class ( TMuiArea ):
        public
        constructor Create ( const Params : TAParamList ); overload; reintroduce; virtual;

    TMuiBitBtn = class ( TMuiArea ):
        private
        FCaption : string
        protected
        procedure SetCaption ( const AValue : string ); override;
        function GetCaption : string; override;
        procedure DoReDraw ( ); override;
        public
        FLayout : TButtonLayout
        FMargin : Integer
        FSpacing : Integer
        FBitmap : TMUIBitmap

    { TMuiText }

    TMuiText = class ( TMuiArea ):
        public
        constructor Create ( const Tags : TATagList ); overload; reintroduce; virtual;

    { TMuiCheckMark }

    TMuiCheckMark = class ( TMuiArea ):
        protected
        FCheckWidth : Integer
        FullWidth : Integer
        CheckLabel : TMuiText
        procedure SetParent ( const AValue : TMUIObject ); override;
        function GetCaption : string; override;
        procedure SetCaption ( const AValue : string ); override;
        procedure SetLeft ( ALeft : Integer ); override;
        procedure SetTop ( ATop : Integer ); override;
        procedure SetWidth ( AWidth : Integer ); override;
        procedure SetHeight ( AHeight : Integer ); override;
        function GetWidth ( ) : Integer; override;
        procedure SetVisible ( const AValue : Boolean ); override;
        procedure SetColor ( const AValue : TColor ); override;
        procedure InstallHooks; override;
        public
        constructor Create ( const Params : TAParamList ); overload; reintroduce; virtual;
        destructor Destroy; override;
        procedure SetOwnSize; override;

    { TMuiRadioButton }

    TMuiRadioButton = class ( TMuiCheckMark ):
        protected
        procedure SetChecked ( const AValue : Boolean ); override;
        public
        procedure MakeOneChecked
        procedure RemoveCheck

    { TMuiToggleButton }

    TMuiToggleButton = class ( TMuiArea ):
        protected
        procedure InstallHooks; override;
        public
        constructor Create ( ObjType : LongInt ; const Params : TAParamList ); override;

    { TMuiStringEdit }

    TMuiStringEdit = class ( TMuiArea ):
        private
        EditHook : THook
        FNumbersOnly : Boolean
        FText : PChar
        function GetText : string
        procedure SetText ( const AValue : string )
        function GetNumbersOnly : Boolean
        procedure SetNumbersOnly ( const AValue : Boolean )
        protected
        procedure InstallHooks; override;
        public
        constructor Create ( const Tags : TATagList ); overload; reintroduce; virtual;
        destructor Destroy; override;
        property Text : string read GetText write SetText
        property NumbersOnly : Boolean read GetNumbersOnly write SetNumbersOnly

    { TMuiSpinEdit }

    TMuiSpinEdit = class ( TMuiArea ):
        private
        FMinValue : Double
        FMaxValue : Double
        FDecimals : Integer
        FIncrement : Double
        //
        FText : PChar
        BtnUp : PObject_
        BtnDown : PObject_
        UpDownPanel : PObject_
        Edit : PObject_
        protected
        function GetNumValue : Double
        procedure SetNumValue ( const AValue : Double )
        //
        procedure SetMinValue ( const AValue : Double )
        procedure SetMaxValue ( const AValue : Double )
        procedure SetIncrement ( const AValue : Double )
        procedure SetDecimals ( const AValue : Integer )
        function GetTabStop : boolean; override;
        procedure SetTabStop ( const AValue : boolean ); override;
        function GetFocusObject : PObject_; override;
        procedure InstallHooks; override;
        public
        constructor Create ( const Tags : TATagList ); overload; reintroduce; virtual;
        destructor Destroy; override;
        property CurValue : Double read GetNumValue write SetNumValue
        property MinValue : Double read FMinValue write SetMinValue
        property MaxValue : Double read FMaxValue write SetMaxValue
        property Increment : Double read FIncrement write SetIncrement
        property Decimals : Integer read FDecimals write SetDecimals

    { TMuiCycle }

    TMuiCycle = class ( TMuiArea ):
        private
        FEditable : Boolean
        StrObj : PObject_
        BtnObj : PObject_
        FStrings : TMuiStrings
        StringPtrs : TStringPtrs
        function GetActive : LongInt
        procedure SetActive ( const AValue : LongInt )
        function GetText : string
        procedure SetText ( const AText : string )
        procedure ChangedItems ( Sender : TObject )
        protected
        procedure InstallHooks; override;
        public
        constructor Create ( ACaption : PChar ; AStrings : TStrings ; AEditable : Boolean ); overload; reintroduce; virtual;
        //
        Destructor Destroy; override;
        property Strings : TMuiStrings read FStrings write FStrings
        property Active : LongInt read GetActive write SetActive
        property Editable : Boolean read FEditable
        property Text : string read GetText write SetText

    { TMuiTextEdit }

    TMuiTextEdit = class

    { TFlowString }

    TFlowString = class ( TStrings ):
        private
        SL : TStringList
        function GetMUIText : string
        public
        FMuiObject : TMuiTextEdit
        constructor Create
        destructor Destroy; override;
        function GetCount : Integer; override;
        function Add ( const S : String ) : Integer; override;
        procedure Clear; override;
        procedure Delete ( Index : Integer ); override;
        procedure Exchange ( Index1 : Integer ; Index2 : Integer ); override;
        function Get ( Index : Integer ) : string; override;
        procedure Put ( Index : Integer ; const S : string ); override;
        procedure Insert ( Index : Integer ; const S : String ); override;
        procedure LoadFromFile ( const FileName : String ); override;

    TMuiTextEdit = class ( TMuiObject ):
        private
        FText : PChar
        FStrings : TFlowString
        FTextObj : pObject_
        procedure SetReadOnly ( AReadOnly : Boolean )
        function GetReadOnly : Boolean
        public
        constructor Create ( AStrings : TStrings ; const Tags : TATagList ); overload; reintroduce; virtual;
        Destructor Destroy; override;
        property Strings : TFlowString read FStrings write FStrings
        property TextObj : pObject_ read FTextObj write FTextObj
        property ReadOnly : Boolean read GetReadOnly write SetReadOnly

    { TMuiListView }

    TMuiListView = class ( TMuiArea ):
        private
        StrObj : PObject_
        Texts : array of PChar
        FStrings : TStringList
        function GetActive : LongInt
        procedure SetActive ( const AValue : LongInt )
        procedure TextChanged ( Sender : TObject )
        protected
        procedure InstallHooks; override;
        public
        constructor Create ( AStrings : TStrings ; const Tags : TATagList ); overload; reintroduce; virtual;
        destructor Destroy; override;
        procedure SetOwnSize; override;
        property Strings : TStringList read FStrings
        property Active : LongInt read GetActive write SetActive

    { TMUIScrollbar }

    TMUIScrollBar = class ( TMuiGroup ):
        private
        FMinValue : Integer
        FMaxValue : Integer
        FPageSize : Integer
        //FPosition: Integer;
        BlockScrollEvent : Boolean
        function GetHoriz : Boolean
        function GetMaxValue : Integer
        function GetMinValue : Integer
        function GetPageSize : Integer
        function GetPosition : Integer
        procedure SetHoriz ( AValue : Boolean )
        procedure SetMaxValue ( AValue : Integer )
        procedure SetMinValue ( AValue : Integer )
        procedure SetPageSize ( AValue : Integer )
        procedure SetPosition ( AValue : Integer )
        protected
        procedure InstallHooks; override;
        public
        constructor Create ( const Tags : TATagList ); overload; reintroduce; virtual;
        property Horizontal : Boolean read GetHoriz write SetHoriz
        property MinValue : Integer read GetMinValue write SetMinValue
        property MaxValue : Integer read GetMaxValue write SetMaxValue
        property Position : Integer read GetPosition write SetPosition
        property PageSize : Integer read GetPageSize write SetPageSize

    {TMUIGroupBox}

    TMUIGroupBox = class ( TMUIGroup ):
        protected
        function GetCaption : string; override;
        procedure SetCaption ( const AValue : string ); override;
        public
        FText : PChar
        function GetClientRect : TRect; override;
        constructor Create ( const Tags : TATagList ); overload; reintroduce; virtual;
        destructor Destroy; override;

implementation

uses LCLType

{ TMUIScrollBar }

function TMUIScrollBar . GetHoriz : Boolean:
    Result := Boolean ( GetAttribute ( MUIA_Group_Horiz ) )

function TMUIScrollBar . GetMaxValue : Integer:
    Result := FMaxValue

function TMUIScrollBar . GetMinValue : Integer:
    Result := FMinValue

function TMUIScrollBar . GetPageSize : Integer:
    Result := GetAttribute ( MUIA_Prop_Visible )

function TMUIScrollBar . GetPosition : Integer:
    Result := GetAttribute ( MUIA_Prop_First ) + FMinValue
    //SysDebugLn('LCL: GetPosition: ' + IntToStr(Result) + ' MinValue: ' + IntToStr(FMinValue));

procedure TMUIScrollBar . SetHoriz ( AValue : Boolean ):
    SetAttribute ( MUIA_Group_Horiz , AValue )

procedure TMUIScrollBar . SetMaxValue ( AValue : Integer ):
    var
        Pos : Integer
    //sysdebugln('set MaxValue ' + IntToStr(AValue));
    if ( AValue = FMaxValue ) or ( AValue <= FMinValue ) then:
        Exit
    Pos := Position
    FMaxValue := AValue
    SetAttribute ( MUIA_Prop_Entries , FMaxValue - FMinValue )
    SetAttribute ( MUIA_Prop_Visible , FPageSize )
    Position := Pos

procedure TMUIScrollBar . SetMinValue ( AValue : Integer ):
    var
        Pos : Integer
    if AValue = FMinValue then:
        Exit
    //sysdebugln('set MinValue ' + IntToStr(AValue));
    Pos := Position
    FMinValue := AValue
    SetAttribute ( MUIA_Prop_Entries , FMaxValue - FMinValue )
    SetAttribute ( MUIA_Prop_Visible , FPageSize )
    Position := Pos

procedure TMUIScrollBar . SetPageSize ( AValue : Integer ):
    var
        Pos : Integer
    if AValue = FPageSize then:
        Exit
    //sysdebugln('set page size ' + IntToStr(AValue));
    Pos := Position
    FPageSize := AValue
    SetAttribute ( MUIA_Prop_Entries , FMaxValue - FMinValue )
    SetAttribute ( MUIA_Prop_Visible , FPageSize )
    Position := Pos

procedure TMUIScrollBar . SetPosition ( AValue : Integer ):
    //sysDebugLn('LCL: set to '+ IntToStr(AValue) + ' Position is ' + IntToStr(Position) + ' MinValue: ' + IntToStr(FMinValue)+ ' MaxValue: ' + IntToStr(FMaxValue));
    if AValue <> Position then:
        SetAttribute ( MUIA_Prop_First , AValue - FMinValue )

function ChangeScroll ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        Parent , MuiObject : TMuiObject
        ScrollMsg : TLMVScroll
        SendMsg : Boolean
    //debugln('--> Scroll hook');
    //Exit;
    Result := 0
    if TObject ( Hook ^ . h_Data ) is TMuiObject then:
        MuiObject := TMuiObject ( Hook ^ . h_Data )
        if TMUIScrollbar ( MUIObject ) . Horizontal then:
            ScrollMsg . Msg := LM_HSCROLL
        else:
            ScrollMsg . Msg := LM_VScroll
        ScrollMsg . Pos := TMUIScrollBar ( MUIObject ) . Position
        ScrollMsg . ScrollBar := PtrUInt ( MuiObject )
        ScrollMsg . ScrollCode := SB_THUMBPOSITION
        //SB_ENDSCROLL;
        if MuiObject . PasObject is TScrollbar then:
            if TScrollbar ( MuiObject . PasObject ) . Position <> ScrollMsg . Pos then:
                TScrollbar ( MuiObject . PasObject ) . Position := ScrollMsg . Pos
                DeliverMessage ( TControl ( MuiObject . PasObject ) , ScrollMsg )
        else:
            Parent := MUIObject . Parent
            SendMsg := False
            ScrollMsg . Pos := TMUIScrollBar ( MUIObject ) . Position
            if ( Parent . VScroll = MUIObject ) then:
                ScrollMsg . Msg := LM_VScroll
                if ScrollMsg . Pos <> Parent . VScrollPos then:
                    Parent . VScrollPos := Scrollmsg . Pos
                    SendMsg := True
            if ( Parent . HScroll = MUIObject ) then:
                ScrollMsg . Msg := LM_HScroll
                if ScrollMsg . Pos <> Parent . HScrollPos then:
                    Parent . HSCrollPos := Scrollmsg . Pos
                    SendMsg := True
            if SendMsg then:
                DeliverMessage ( TControl ( MuiObject . PasObject ) , ScrollMsg )
    //debugln('<-- Scroll hook');

procedure TMUIScrollBar . InstallHooks:
    inherited InstallHooks
    ConnectHook ( MUIA_Prop_First , LongWord ( MUIV_EveryTime ) , @ ChangeScroll )

constructor TMUIScrollBar . Create ( const Tags : TATagList ):
    FMinValue := 0
    FMaxValue := 100
    FPageSize := 10
    BlockScrollEvent := False
    inherited Create ( MUIC_Scrollbar , Tags )

{ TMuiRadioButton }

procedure TMuiRadioButton . SetChecked ( const AValue : Boolean ):
    var
        i : Integer
        RB : TMUIObject
    if AValue and Assigned ( Parent ) then:
        for i := 0 to Parent . FChilds . Count - 1 do:
            RB := TMUIObject ( Parent . FChilds . Items [ i ] )
            if ( RB is TMuiRadioButton ) and ( RB . obj <> Self . obj ) then:
                if TMuiRadioButton ( RB ) . checked then:
                    TMuiRadioButton ( RB ) . RemoveCheck
    inherited SetChecked ( AValue )

procedure TMuiRadioButton . MakeOneChecked:
    var
        i : Integer
        RB : TObject
    if Assigned ( Parent ) then:
        for i := 0 to Parent . FChilds . Count - 1 do:
            RB := TMUIObject ( Parent . FChilds . Items [ i ] )
            if ( RB is TMuiRadioButton ) then:
                if TMuiRadioButton ( RB ) . checked then:
                    Exit
        Self . Checked := True

procedure TMuiRadioButton . RemoveCheck:
    inherited SetChecked ( False )

procedure TMuiBitBtn . DoReDraw ( ):
    var
        GlyphPos : TPoint
        TextPos : TPoint
        Len , Hi : Integer
        TextLength : Integer
        GLeft , GWidth : Integer
        GTop , GHeight : Integer
        DHeight , DWidth : Integer
        Ma , Spa : Integer

    procedure GlyphLeft:
        var
            GlyTextWi : Integer
        GWidth := Min ( FBitmap . FWidth , DWidth - ( ( Ma * 2 ) + Len + Spa ) )
        GHeight := Min ( FBitmap . FHeight , DHeight - ( ( Ma * 2 ) + Spa ) )
        GLeft := Max ( 0 , ( FBitmap . FWidth - GWidth ) div 2 )
        GTop := Max ( 0 , ( FBitmap . FHeight - GHeight ) div 2 )

        if FMargin < 0 then:
            GlyphPos . Y := DHeight div 2 - ( GHeight div 2 )
            TextPos . Y := ( ( DHeight - Hi ) div 2 ) + 2
            GlyTextWi := GWidth + FSpacing + Len
            // Width of Glyph + Text + spacing
            GlyphPos . X := ( DWidth - GlyTextWi ) div 2
            TextPos . X := GlyphPos . X + GWidth + FSpacing
        else:
            GlyphPos . Y := DHeight div 2 - ( GHeight div 2 )
            GlyphPos . X := FMargin
            TextPos . Y := DHeight div 2 - ( ( Hi div 2 ) - 2 )
            if FSpacing < 0 then:
                TextPos . X := ( DWidth - Len ) div 2
            else:
                TextPos . X := GlyphPos . X + GWidth + FSpacing

    procedure GlyphRight:
        var
            GlyTextWi : Integer
        GWidth := Min ( FBitmap . FWidth , DWidth - ( ( Ma * 2 ) + Len + Spa ) )
        GHeight := Min ( FBitmap . FHeight , DHeight - ( ( Ma * 2 ) + Spa ) )
        GLeft := Max ( 0 , ( FBitmap . FWidth - GWidth ) div 2 )
        GTop := Max ( 0 , ( FBitmap . FHeight - GHeight ) div 2 )

        if FMargin < 0 then:
            GlyphPos . Y := DHeight div 2 - ( GHeight div 2 )
            TextPos . Y := ( ( DHeight - Hi ) div 2 ) + 2
            GlyTextWi := GWidth + FSpacing + Len
            // Width of Glyph + Text + spacing
            TextPos . X := ( DWidth - GlyTextWi ) div 2
            GlyphPos . X := TextPos . X + FSpacing + Len
        else:
            GlyphPos . Y := DHeight div 2 - ( GHeight div 2 )
            TextPos . X := FMargin
            TextPos . Y := DHeight div 2 - ( ( Hi div 2 ) - 2 )
            if FSpacing < 0 then:
                GlyphPos . X := ( DWidth - GWidth ) div 2
            else:
                GlyphPos . X := TextPos . X + Len + FSpacing

    procedure GlyphTop:
        var
            GlyTextHi : Integer
        GWidth := Min ( FBitmap . FWidth , DWidth - ( ( Ma * 2 ) + Spa ) )
        GHeight := Min ( FBitmap . FHeight , DHeight - ( ( Ma * 2 ) + Hi + Spa ) )
        GLeft := Max ( 0 , ( FBitmap . FWidth - GWidth ) div 2 )
        GTop := Max ( 0 , ( FBitmap . FHeight - GHeight ) div 2 )
        if FMargin < 0 then:
            GlyphPos . X := DWidth div 2 - ( GWidth div 2 )
            TextPos . X := ( ( DWidth - Len ) div 2 ) + 2
            GlyTextHi := GHeight + FSpacing + Hi
            // Width of Glyph + Text + spacing
            GlyphPos . Y := ( DHeight - GlyTextHi ) div 2
            TextPos . Y := GlyphPos . Y + GHeight + FSpacing + 2
        else:
            GlyphPos . X := DWidth div 2 - ( GWidth div 2 )
            GlyphPos . Y := FMargin
            TextPos . X := DWidth div 2 - ( Len div 2 )
            if FSpacing < 0 then:
                TextPos . Y := ( ( DHeight - Hi ) div 2 ) + 2
            else:
                TextPos . Y := GlyphPos . Y + GHeight + FSpacing + 2

    procedure GlyphBottom:
        var
            GlyTextHi : Integer
        GWidth := Min ( FBitmap . FWidth , DWidth - ( ( Ma * 2 ) + Spa ) )
        GHeight := Min ( FBitmap . FHeight , DHeight - ( ( Ma * 2 ) + Hi + Spa ) )
        GLeft := Max ( 0 , ( FBitmap . FWidth - GWidth ) div 2 )
        GTop := Max ( 0 , ( FBitmap . FHeight - GHeight ) div 2 )
        if FMargin < 0 then:
            GlyphPos . X := DWidth div 2 - ( GWidth div 2 )
            TextPos . X := ( ( DWidth - Len ) div 2 )
            GlyTextHi := GHeight + FSpacing + Hi
            // Width of Glyph + Text + spacing
            TextPos . Y := ( ( DHeight - GlyTextHi ) div 2 ) + ( Hi div 2 ) + 2
            GlyphPos . Y := TextPos . Y + FSpacing + Hi div 2
        else:
            GlyphPos . X := DWidth div 2 - ( GWidth div 2 )
            TextPos . Y := FMargin + 2
            TextPos . X := DWidth div 2 - ( Len div 2 )
            if FSpacing < 0 then:
                GlyphPos . Y := ( DHeight - GHeight ) div 2
            else:
                GlyphPos . Y := TextPos . Y + Hi + FSpacing

    inherited
    if Assigned ( MUICanvas ) then:
        Ma := Max ( 4 , FMargin )
        Spa := Max ( 4 , FSpacing )
        DHeight := MUICanvas . DrawRect . Bottom - MUICanvas . DrawRect . Top
        DWidth := MUICanvas . DrawRect . Right - MUICanvas . DrawRect . Left
        SetDrMd ( MUICanvas . RastPort , JAM1 )
        TextLength := Length ( FCaption )
        Hi := MUICanvas . TextHeight ( PChar ( FCaption ) , TextLength )
        Len := MUICanvas . TextWidth ( PChar ( FCaption ) , TextLength )
        TextPos . Y := ( MUICanvas . DrawRect . Bottom - MUICanvas . DrawRect . Top ) div 2 - ( ( Hi div 2 ) - 2 )
        TextPos . X := ( ( MUICanvas . DrawRect . Right - MUICanvas . DrawRect . Left ) - Len ) div 2
        if Assigned ( FBitmap ) then:
            case FLayout of:
                blGlyphLeft:
                    GlyphLeft
                blGlyphRight:
                    GlyphRight
                blGlyphTop:
                    GlyphTop
                blGlyphBottom:
                    GlyphBottom
            {$ifndef AMIGA}
            WritePixelArrayAlpha ( FBitmap . FImage , GLeft , GTop , FBitmap . FWidth * SizeOf ( LongWord ) , MUICanvas . RastPort , MUICanvas . GetOffset . X + GlyphPos . X , MUICanvas . GetOffset . Y + GlyphPos . Y , GWidth , GHeight , $FFFFFFFF )
            {$endif}
        MUICanvas . MoveTo ( TextPos . X , TextPos . Y )
        MUICanvas . WriteText ( PChar ( FCaption ) , TextLength )

procedure TMuiBitBtn . SetCaption ( const AValue : string ):
    FCaption := AValue

function TMuiBitBtn . GetCaption : string:
    Result := FCaption

function ListChangeFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiObject : TMuiListView
        Idx : Integer
    Result := 0
    if TObject ( Hook ^ . h_Data ) is TMuiListView then:
        MuiObject := TMuiListView ( Hook ^ . h_Data )
        Idx := MuiObject . Active
        // LCLSendMouseDownMsg(TControl(MuiObject.PasObject), 0,0, mbLeft, []);
        if Idx > 0 then:
            LCLSendChangedMsg ( TControl ( MuiObject . PasObject ) , Idx )
        //LCLSendMouseUpMsg(TControl(MuiObject.PasObject), 0,0, mbLeft, []);
        LCLSendClickedMsg ( TControl ( MuiObject . PasObject ) )

function DoubleClickFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiObject : TMuiListView
    Result := 0
    if TObject ( Hook ^ . h_Data ) is TMuiListView then:
        MuiObject := TMuiListView ( Hook ^ . h_Data )
        LCLSendMouseMultiClickMsg ( TControl ( MuiObject . PasObject ) , 0 , 0 , mbLeft , 2 )

{ TMuiListView }

constructor TMuiListView . Create ( AStrings : TStrings ; const Tags : TATagList ):
    var
        StrTags : TATagList
    FStrings := TStringList . create
    FStrings . Assign ( AStrings )
    StrTags . Clear
    StrObj := MUI_NewObjectA ( MUIC_List , StrTags )
    Tags . AddTags ( [ MUIA_Listview_List , PtrUInt ( StrObj ) ] )
    inherited Create ( MUIC_ListView , Tags )
    FStrings . OnChange := @ TextChanged

destructor TMuiListView . Destroy:
    var
        i : Integer
    FStrings . Free
    for i := 0 to High ( Texts ) do:
        System . FreeMem ( Texts [ i ] )
    inherited Destroy

procedure TMuiListView . InstallHooks:
    inherited
    ConnectHook ( MUIA_List_Active , LongWord ( MUIV_EveryTime ) , @ ListChangeFunc )
    ConnectHook ( MUIA_ListView_DoubleClick , LongWord ( True ) , @ DoubleClickFunc )

procedure TMuiListView . TextChanged ( Sender : TObject ):
    var
        str : String
        i : Integer
    if Assigned ( FStrings ) then:
        DoMethodObj ( StrObj , [ MUIM_List_Clear ] )
        for i := 0 to High ( Texts ) do:
            System . FreeMem ( Texts [ i ] )
        SetLength ( Texts , FStrings . Count + 1 )
        for i := 0 to FStrings . Count - 1 do:
            str := FStrings [ i ] + #0
            Texts [ i ] := System . AllocMem ( Length ( str ) )
            Move ( str [ 1 ] , Texts [ i ] ^ , Length ( str ) )
        Texts [ FStrings . Count ] := nil
        DoMethodObj ( StrObj , [ PtrUInt ( MUIM_List_Insert ) , PtrUInt ( @ ( Texts [ 0 ] ) ) , FStrings . Count , PtrUInt ( MUIV_List_Insert_Bottom ) ] )
        DoMethodObj ( StrObj , [ PtrUInt ( MUIM_List_Redraw ) , PtrUInt ( MUIV_List_Redraw_All ) ] )

function TMuiListView . GetActive : LongInt:
    var
        Res : NativeUInt
    Result := 0
    GetAttr ( NativeUInt ( MUIA_List_Active ) , StrObj , @ Res )
    if Res = MUIV_List_Active_Off then:
        Result := 0
    else:
        if ( Res >= 0 ) and ( Res < Strings . Count ) then:
            Result := Res
        else:
            if ( Res < 0 ) then:
                Result := 0
            else:
                Result := Strings . Count - 1
            SetActive ( Result )

procedure TMuiListView . SetActive ( const AValue : LongInt ):
    var
        Res : LongInt
        Res1 : NativeUInt
        TagList : TATagList
    if AValue = - 1 then:
        Res := MUIV_List_Active_Off
    else:
        Res := AValue
    GetAttr ( NativeUInt ( MUIA_List_Active ) , StrObj , @ Res1 )
    if LongInt ( Res1 ) <> Res then:
        TagList . AddTags ( [ MUIA_List_Active , Res ] )
        SetAttrsA ( StrObj , TagList )

procedure TMuiListView . SetOwnSize:
    //writeln('Listview set own size: ', FWidth);
    inherited
    //MUI_Layout(FObject, FLeft, FTop, FHeight, FHeight, 0);
    //MUI_Layout(StrObj, FLeft, FTop, FWidth, FHeight, 0);

    //MUI_Layout(StrObj, FLeft, FTop, FWidth, FHeight, 0);

{ TMuiButton }

constructor TMuiButton . Create ( const Params : TAParamList ):
    inherited Create ( MUIO_Button , Params )

{ TMuiText }

constructor TMuiText . Create ( const Tags : TATagList ):
    //AddTags(Tags, [LongInt(MUIA_BACKGROUND), MUII_BACKGROUND]);
    //AddTags(Tags, [LongInt(MUIA_BACKGROUND), MUII_FILLSHINE]);
    inherited Create ( MUIC_Text , Tags )

{ TMuiCheckMark }

function CheckFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiObject : TMuiObject
        SendMessages : Boolean
    Result := 0
    SendMessages := True
    if TObject ( Hook ^ . h_Data ) is TMuiObject then:
        MuiObject := TMuiObject ( Hook ^ . h_Data )
        if MUIObject is TMUIArea then:
            if TMUIArea ( MUIObject ) . FBlockChecked then:
                SendMessages := False
        if MuiObject is TMUIRadioButton then:
            if TMUIRadioButton ( MUIObject ) . Checked then:
                TMUIRadioButton ( MUIObject ) . Checked := True
            else:
                TMUIRadioButton ( MUIObject ) . MakeOneChecked
        if SendMessages then:
            LCLSendChangedMsg ( TControl ( MuiObject . PasObject ) , 0 )

constructor TMuiCheckMark . Create ( const Params : TAParamList ):
    var
        Tags : TATagList
        ObjType : LongInt
    if self is TMUIRadioButton then:
        FCheckWidth := 16
        ObjType := MUIO_Radio
    else:
        FCheckWidth := 20
        ObjType := MUIO_Checkmark
    if ObjType = MUIO_Radio then:
        Tags . AddTags ( [ MUIA_InputMode , MUIV_InputMode_Immediate , MUIA_ShowSelState , TagFalse , MUIA_Image_Spec , MUII_RadioButton ] )
        inherited Create ( MUIC_Image , Tags )
    else:
        inherited Create ( ObjType , Params )
    Tags . Clear
    CheckLabel := TMuiText . Create ( Tags )
    CheckLabel . Visible := False

destructor TMuiCheckMark . Destroy:
    CheckLabel . Free
    CheckLabel := Nil
    inherited

procedure TMuiCheckMark . InstallHooks:
    inherited
    ConnectHook ( MUIA_Selected , LongWord ( MUIV_EveryTime ) , @ CheckFunc )

function TMuiCheckMark . GetCaption : string:
    Result := ''
    if Assigned ( CheckLabel ) then:
        Result := CheckLabel . Caption

procedure TMuiCheckMark . SetCaption ( const AValue : string ):
    if Assigned ( CheckLabel ) then:
        CheckLabel . Caption := AValue
        CheckLabel . Visible := ( AValue <> '' ) and Visible

procedure TMuiCheckMark . SetParent ( const AValue : TMUIObject ):
    inherited
    if Assigned ( CheckLabel ) then:
        CheckLabel . Parent := AValue

procedure TMuiCheckMark . SetLeft ( ALeft : Integer ):
    inherited
    if Assigned ( CheckLabel ) then:
        CheckLabel . Left := Left + Height + 2

procedure TMuiCheckMark . SetTop ( ATop : Integer ):
    inherited
    if Assigned ( CheckLabel ) then:
        CheckLabel . Top := Top + ( FCheckWidth div 2 - CheckLabel . Height div 2 )

procedure TMuiCheckMark . SetWidth ( AWidth : Integer ):
    FullWidth := AWidth
    inherited SetWidth ( FCheckWidth )
    if Assigned ( CheckLabel ) and ( CheckLabel . Visible ) then:
        CheckLabel . Left := Left + FCheckWidth + 2
        CheckLabel . Width := FullWidth - ( FCheckWidth + 2 )

procedure TMuiCheckMark . SetHeight ( AHeight : Integer ):
    inherited SetHeight ( FCheckWidth )
    SetWidth ( FullWidth )
    if Assigned ( CheckLabel ) and ( CheckLabel . Visible ) then:
        CheckLabel . Height := Height

function TMuiCheckMark . GetWidth ( ) : Integer:
    Result := FullWidth

procedure TMuiCheckMark . SetOwnSize:
    var
        w : Integer
        MinMax : TMUI_MinMax
    // try to get current Width from the Item
    w := GetAttribute ( MUIA_Width )
    // ups Width is zero -> inital Size so we ask for min max
    if w = 0 then:
        // ask the checkmark for min max
        FillChar ( MinMax , SizeOf ( MinMax ) , 0 )
        DoMethod ( [ MUIM_AskMinMax , NativeUInt ( @ MinMax ) ] )
        // in principle we only want the width
        w := MinMax . DefWidth
    // better recheck if the width and height is really set
    if w > 0 then:
        // strange on Amiga the height is sometimes the Height = 0
        // sadly read the MinMax does not work always return 0, so we just put a default here
        if CheckLabel . Height = 0 then:
            CheckLabel . Height := 16
        FCheckWidth := w
        // set the coords for the label
        if Assigned ( CheckLabel ) and CheckLabel . Visible then:
            if CheckLabel . caption = '' then:
                CheckLabel . Visible := False
            else:
                CheckLabel . Left := Left + FCheckWidth + 2
                CheckLabel . Width := FullWidth - ( FCheckWidth + 2 )
                CheckLabel . Top := Top + w div 2 - CheckLabel . Height div 2
                // lets do it :-)
                CheckLabel . SetOwnSize
    // let the checkmark set its size
    inherited

procedure TMuiCheckMark . SetVisible ( const AValue : Boolean ):
    inherited
    if Assigned ( CheckLabel ) then:
        CheckLabel . Visible := AValue and ( Caption <> '' )

procedure TMuiCheckMark . SetColor ( const AValue : TColor ):
    CheckLabel . Color := AValue

{ TMuiToggleButton }

constructor TMuiToggleButton . Create ( ObjType : LongInt ; const Params : TAParamList ):
    inherited Create ( MUIO_Button , Params )
    SetAttribute ( MUIA_InputMode , MUIV_InputMode_Toggle )

procedure TMuiToggleButton . InstallHooks:
    inherited
    ConnectHook ( MUIA_Selected , LongWord ( MUIV_EveryTime ) , @ CheckFunc )

{ TMuiStringEdit }

function TextDoneFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiObject : TMuiObject
        CharCode : Word
    Result := 0
    if TObject ( Hook ^ . h_Data ) is TMuiObject then:
        MuiObject := TMuiObject ( Hook ^ . h_Data )
        if MUIObject is TMUISpinEdit then:
            TMUISpinEdit ( MUIObject ) . CurValue := TMUISpinEdit ( MUIObject ) . CurValue
        CharCode := VK_RETURN
        LCLSendKeyDownEvent ( MUIObject . PasObject , CharCode , 0 , True , False )
        LCLSendKeyUpEvent ( MUIObject . PasObject , CharCode , 0 , True , False )

function TextChangedFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiObject : TMuiObject
    Result := 0
    //writeln('edit text changed');
    if TObject ( Hook ^ . h_Data ) is TMuiObject then:
        MuiObject := TMuiObject ( Hook ^ . h_Data )
        SendSimpleMessage ( MuiObject . PasObject , CM_TEXTCHANGED )

function TextEditFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    //var
    //  MuiObject: TMuiObject;
    //writeln('edit text Event');
    Result := 0
    if TObject ( Hook ^ . h_Data ) is TMuiObject then:
        //MuiObject := TMuiObject(Hook^.h_Data);
        //SendSimpleMessage(MuiObject.PasObject, CM_TEXTCHANGED);

function TMuiStringEdit . GetText : string:
    var
        Pc : PChar
    Result := ''
    if Obj = nil then:
        Exit
    Pc := PChar ( GetAttribute ( MUIA_String_Contents ) )
    if Assigned ( PC ) then:
        Result := string ( Pc )

procedure TMuiStringEdit . SetText ( const AValue : string ):
    if AValue <> GetText then:
        FreeMem ( FText )
        FText := System . AllocMem ( Length ( AValue ) + 1 )
        Move ( AValue [ 1 ] , FText ^ , Length ( AValue ) )
        SetAttribute ( MUIA_String_Contents , FText )

constructor TMuiStringEdit . Create ( const Tags : TATagList ):
    //var
    //  p: Pointer;
    SetHook ( EditHook , @ TextEditFunc , Self )
    //EditHook.h_Entry := NativeUInt(@TextEditFunc);
    //EditHook.h_SubEntry := 0;
    //EditHook.h_Data := Self;
    //P := @EditHook;
    // Edithook does not work currently
    //,
    //MUIA_String_EditHook, P,
    //MUIA_String_LonelyEditHook, 1
    Tags . AddTags ( [ MUIA_Background , MUII_TextBack , MUIA_Font , NativeUInt ( MUIV_Font_Button ) , MUIA_Frame , MUIV_Frame_String ] )
    inherited Create ( MUIC_String , Tags )
    //
    FNumbersOnly := False
    FText := System . AllocMem ( 2048 )

destructor TMuiStringEdit . Destroy:
    FreeMem ( FText )
    inherited

procedure TMuiStringEdit . InstallHooks:
    inherited
    ConnectHook ( MUIA_String_Contents , LongWord ( MUIV_EveryTime ) , @ TextChangedFunc )
    ConnectHook ( MUIA_String_Acknowledge , LongWord ( MUIV_EveryTime ) , @ TextDoneFunc )

function TMuiStringEdit . GetNumbersOnly : Boolean:
    Result := FNumbersOnly

var
    IntegerChars : string = '0123456789-'
    FloatChars : string = '0123456789-.,'
    NoChars : string = ''
procedure TMuiStringEdit . SetNumbersOnly ( const AValue : Boolean ):
    var
        StrTxt : String
    if FNumbersOnly = AValue then:
        Exit
    FNumbersOnly := AValue
    if FNumbersOnly then:
        StrTxt := GetText
        SetAttribute ( MUIA_String_Integer , StrToIntDef ( StrTxt , 0 ) )
        SetAttribute ( MUIA_String_Accept , PChar ( IntegerChars ) )
    else:
        SetAttribute ( MUIA_String_Accept , PChar ( NoChars ) )

{ TMuiSpinEdit }

function BtnDownClickFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiSpin : TMuiSpinEdit
    Result := 0
    if TObject ( Hook ^ . h_Data ) is TMuiSpinEdit then:
        MuiSpin := TMuiSpinEdit ( Hook ^ . h_Data )
        MuiSpin . CurValue := MuiSpin . CurValue - MuiSpin . Increment

function BtnUpClickFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiSpin : TMuiSpinEdit
    Result := 0
    if TObject ( Hook ^ . h_Data ) is TMuiSpinEdit then:
        MuiSpin := TMuiSpinEdit ( Hook ^ . h_Data )
        MuiSpin . CurValue := MuiSpin . CurValue + MuiSpin . Increment

function TMuiSpinEdit . GetNumValue : Double:
    var
        PC : PChar
        strValue : string
    Result := 0
    if Assigned ( Edit ) then:
        PC := PChar ( GetAttObj ( Edit , MUIA_String_Contents ) )
        if Assigned ( PC ) then:
            // we accept , and . :-P but set it to the system set DECIMALSEPARATOR
            strValue := StringReplace ( string ( PC ) , ',' , FormatSettings . DECIMALSEPARATOR , [ rfReplaceAll ] )
            strValue := StringReplace ( strValue , '.' , FormatSettings . DECIMALSEPARATOR , [ rfReplaceAll ] )
            Result := StrToFloatDef ( string ( PC ) , 0 )
            Result := Min ( FMaxValue , Max ( FMinValue , Result ) )

procedure TMuiSpinEdit . SetNumValue ( const AValue : Double ):
    var
        StrValue : String
        Val : Double
    Val := Min ( FMaxValue , Max ( FMinValue , AValue ) )
    StrValue := FloatToStrF ( Val , ffFixed , 8 , FDecimals )
    FillChar ( FText ^ , Length ( StrValue ) + 2 , 0 )
    Move ( StrValue [ 1 ] , FText ^ , Length ( strValue ) )
    SetAttObj ( Edit , [ NativeUInt ( MUIA_String_Contents ) , NativeUInt ( PChar ( FText ) ) ] )
    SetAttObj ( Edit , [ NativeUInt ( MUIA_String_BufferPos ) , Length ( FText ) ] )

constructor TMuiSpinEdit . Create ( const Tags : TATagList ):
    var
        GrpTags : TATagList
        BtnUpTags : TATagList
        BtnDownTags : TATagList
        BtnGroupTags : TATagList
        EditTags : TATagList
    FIncrement := 1
    FMinValue := - 1e308
    FMaxValue := 1e308
    FDecimals := 2
    // BUTTON DOWN  ##################################
    FText := System . AllocMem ( 100 )
    //MUIA_Frame, MUIV_Frame_ImageButton,
    BtnUpTags . AddTags ( [ MUIA_InputMode , MUIV_InputMode_RelVerify , MUIA_ShowSelState , NativeUInt ( True ) , MUIA_InnerLeft , 0 , MUIA_InnerRight , 0 , MUIA_InnerTop , 0 , MUIA_InnerBottom , 0 , MUIA_Image_Spec , MUII_ArrowUp ] )
    btnUp := MUI_NewObjectA ( MUIC_Image , BtnUpTags . GetTagPointer )

    // BUTTON UP #######################################
    //MUIA_Frame, MUIV_Frame_ImageButton,
    BtnDownTags . AddTags ( [ MUIA_InputMode , MUIV_InputMode_RelVerify , MUIA_ShowSelState , NativeUInt ( True ) , MUIA_InnerLeft , 0 , MUIA_InnerRight , 0 , MUIA_InnerTop , 0 , MUIA_InnerBottom , 0 , MUIA_Image_Spec , MUII_ArrowDown ] )
    btndown := MUI_NewObjectA ( MUIC_Image , BtnDownTags . GetTagPointer )

    // BUTTON GROUP ####################################
    //MUIA_Group_Horiz, NativeUInt(False)
    BtnGroupTags . AddTags ( [ MUIA_Background , MUII_TextBack , MUIA_Group_Child , NativeUInt ( BtnUp ) , MUIA_Group_Child , NativeUInt ( BtnDown ) , MUIA_InnerLeft , 0 , MUIA_InnerRight , 0 , MUIA_InnerTop , 0 , MUIA_InnerBottom , 0 , MUIA_Group_Spacing , 0 , MUIA_Group_Horiz , NativeUInt ( LTrue ) ] )

    UpDownPanel := MUI_NewObjectA ( MUIC_Group , BtnGroupTags . GetTagPointer )
    //
    // Editor ###########################################
    EditTags . AddTags ( [ MUIA_String_Format , MUIV_String_Format_Right , MUIA_Background , MUII_TextBack , MUIA_Frame , MUIV_Frame_String , MUIA_Font , NativeUInt ( MUIV_Font_Fixed ) , MUIA_Group_Spacing , 0 , MUIA_String_MaxLen , 100 , MUIA_String_Accept , NativeUInt ( PChar ( FloatChars ) ) ] )
    Edit := MUI_NewObjectA ( MUIC_String , EditTags . GetTagPointer )
    //
    // Group #############################################
    GrpTags . AddTags ( [ MUIA_InnerLeft , 0 , MUIA_InnerRight , 0 , MUIA_InnerTop , 0 , MUIA_InnerBottom , 0 , MUIA_Group_Spacing , 0 , MUIA_Group_Child , NativeUInt ( Edit ) , MUIA_Group_Child , NativeUInt ( UpDownPanel ) , MUIA_Frame , MUIV_Frame_string , MUIA_Group_Horiz , NativeUInt ( True ) ] )
    inherited Create ( MUIC_Group , GrpTags )

destructor TMuiSpinEdit . Destroy:
    System . FreeMem ( FText )
    inherited

procedure TMuiSpinEdit . InstallHooks:
    inherited
    ConnectHookObject ( btnUp , MUIA_Timer , LongWord ( MUIV_EveryTime ) , @ BtnUpClickFunc )
    ConnectHookObject ( btnDown , MUIA_Timer , LongWord ( MUIV_EveryTime ) , @ BtnDownClickFunc )
    //
    ConnectHookObject ( Edit , MUIA_String_Contents , LongWord ( MUIV_EveryTime ) , @ TextChangedFunc )
    ConnectHookObject ( Edit , MUIA_String_Acknowledge , LongWord ( MUIV_EveryTime ) , @ TextDoneFunc )

procedure TMuiSpinEdit . SetMinValue ( const AValue : Double ):
    if FMinValue = AValue then:
        Exit
    FMinValue := AValue
    if CurValue < FMinValue then:
        CurValue := FMinValue

procedure TMuiSpinEdit . SetMaxValue ( const AValue : Double ):
    if FMaxValue = AValue then:
        Exit
    FMaxValue := AValue
    if CurValue > FMaxValue then:
        CurValue := FMaxValue

procedure TMuiSpinEdit . SetIncrement ( const AValue : Double ):
    FIncrement := AValue

procedure TMuiSpinEdit . SetDecimals ( const AValue : Integer ):
    if FDecimals = AValue then:
        Exit
    if FDecimals = 0 then:
        if AValue <> 0 then:
            SetAttObj ( Edit , [ MUIA_String_Accept , NativeUInt ( PChar ( FloatChars ) ) ] )
    else:
        if AValue = 0 then:
            SetAttObj ( Edit , [ MUIA_String_Accept , NativeUInt ( PChar ( IntegerChars ) ) ] )
    FDecimals := AValue
    CurValue := CurValue

function TMuiSpinEdit . GetTabStop : boolean:
    Result := GetAttObj ( Edit , NativeUInt ( MUIA_CycleChain ) ) <> 0

procedure TMuiSpinEdit . SetTabStop ( const AValue : boolean ):
    var
        Val : Integer
    if AValue then:
        Val := 1
    else:
        Val := 0
    SetAttObj ( Edit , [ MUIA_CycleChain , Val ] )
    SetAttribute ( MUIA_CycleChain , 0 )

function TMuiSpinEdit . GetFocusObject : PObject_:
    Result := Edit

{ TMuiCycle }

function ActiveItemChangedFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiObject : TMuiCycle
        ItemIndex : Integer
    Result := 0
    if TObject ( Hook ^ . h_Data ) is TMuiCycle then:
        MuiObject := TMuiCycle ( Hook ^ . h_Data )
        ItemIndex := MuiObject . Active
        LCLSendChangedMsg ( MuiObject . PasObject , ItemIndex )

function TextEnteredFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MuiObject : TMuiCycle
        ItemIndex : Integer
    Result := 0
    if TObject ( Hook ^ . h_Data ) is TMuiCycle then:
        MuiObject := TMuiCycle ( Hook ^ . h_Data )
        ItemIndex := MuiObject . Active
        if MuiObject . Editable then:
            if ItemIndex < 0 then:
                Exit
        LCLSendChangedMsg ( MuiObject . PasObject , ItemIndex )

function TMuiCycle . GetActive : LongInt:
    var
        str : string
    if FEditable then:
        str := PChar ( GetAttObj ( StrObj , MUIA_String_Contents ) )
        Result := FStrings . IndexOf ( str )
    else:
        Result := LongInt ( GetAttribute ( MUIA_Cycle_Active ) )

procedure TMuiCycle . SetActive ( const AValue : LongInt ):
    if FEditable then:
        SetAttObj ( StrObj , [ MUIA_String_Contents , NativeUInt ( PChar ( FStrings [ AValue ] ) ) ] )
    else:
        SetAttribute ( MUIA_Cycle_Active , AValue )

function TMuiCycle . GetText : string:
    var
        Idx : Integer
    Result := ''
    if FEditable then:
        Result := PChar ( GetAttObj ( StrObj , MUIA_String_Contents ) )
    else:
        Idx := GetActive
        if ( Idx >= 0 ) and ( Idx < FStrings . Count ) then:
            Result := FStrings [ Idx ]

procedure TMuiCycle . SetText ( const AText : string ):
    var
        Idx : Integer
    if FEditable then:
        SetAttObj ( StrObj , [ MUIA_String_Contents , NativeUInt ( PChar ( AText ) ) ] )
    else:
        Idx := FStrings . IndexOf ( AText )
        if ( Idx >= 0 ) and ( Idx < FStrings . Count ) then:
            SetActive ( Idx )

procedure TMuiCycle . ChangedItems ( Sender : TObject ):
    //sysdebugln('recreate Cycle ' + HexStr(Self));
    // on change -> recreate the combobox (items only set on initialization in MUI)
    RecreateWnd ( TWinControl ( PasObject ) )

constructor TMuiCycle . Create ( ACaption : PChar ; AStrings : TStrings ; AEditable : Boolean ):
    var
        str : string
        Len : Integer
        i : LongInt
        ListTags : TATagList
        BtnTags : TATagList
        StrTags : TATagList
        Params : TAParamList
    FEditable := AEditable
    //
    FStrings := TMuiStrings . create
    if AStrings . Count = 0 then:
        SetLength ( StringPtrs , 2 )
        str := ' ' + #0
        FStrings . Add ( str )
        Len := Length ( Str )
        StringPtrs [ 0 ] := System . AllocMem ( Len + 1 )
        Move ( Str [ 1 ] , StringPtrs [ 0 ] ^ , Len )
    else:
        SetLength ( StringPtrs , AStrings . Count + 1 )
        for i := 0 to AStrings . Count - 1 do:
            str := AStrings . strings [ i ] + #0
            FStrings . Add ( str )
            Len := Length ( Str )
            StringPtrs [ i ] := System . AllocMem ( Len + 1 )
            Move ( Str [ 1 ] , StringPtrs [ i ] ^ , Len )
    StringPtrs [ High ( StringPtrs ) ] := nil
    if FEditable then:
        BtnTags . AddTags ( [ MUIA_InputMode , MUIV_InputMode_RelVerify , MUIA_ShowSelState , TagTrue , MUIA_Frame , MUIV_Frame_Button , MUIA_Image_Spec , MUII_PopUp ] )
        BtnObj := MUI_NewObjectA ( MUIC_Image , BtnTags . GetTagPointer )

        StrTags . AddTags ( [ MUIA_Frame , MUIV_Frame_String ] )
        StrObj := MUI_NewObjectA ( MUIC_String , StrTags . GetTagPointer )

        ListTags . AddTags ( [ MUIA_Popstring_String , NativeUInt ( StrObj ) , MUIA_Popstring_Button , NativeUInt ( BtnObj ) , MUIA_PopList_Array , NativeUInt ( @ ( StringPtrs [ 0 ] ) ) ] )

        inherited Create ( MUIC_PopList , ListTags )
    else:
        Params . SetParams ( [ NativeUInt ( PChar ( ACaption ) ) , NativeUInt ( @ ( StringPtrs [ 0 ] ) ) ] )
        inherited Create ( MUIO_Cycle , Params )
    FStrings . OnChange := @ ChangedItems

Destructor TMuiCycle . Destroy:
    inherited
    FStrings . Free

procedure TMuiCycle . InstallHooks:
    inherited
    if FEditable then:
        ConnectHookObject ( StrObj , MUIA_String_Contents , LongWord ( MUIV_EveryTime ) , @ TextEnteredFunc )
        ConnectHookObject ( StrObj , MUIA_String_Acknowledge , LongWord ( MUIV_EveryTime ) , @ ActiveItemChangedFunc )
    else:
        // event for item changed
        ConnectHook ( MUIA_Cycle_Active , LongWord ( MUIV_EveryTime ) , @ ActiveItemChangedFunc )

{ TMuiTextEdit }

const
    TextEditor_Dummy = $ad000000
    MUIA_TextEditor_Contents = TextEditor_Dummy + $2
    MUIA_TextEditor_CursorX = TextEditor_Dummy + $4
    MUIA_TextEditor_CursorY = TextEditor_Dummy + $5
    MUIA_TextEditor_ReadOnly = TextEditor_Dummy + $19
    MUIA_TextEditor_Slider = TextEditor_Dummy + $1a
    MUIM_TextEditor_ClearText = TextEditor_Dummy + $24
    MUIM_TextEditor_ExportText = TextEditor_Dummy + $25
    MUIM_TextEditor_InsertText = TextEditor_Dummy + $26

    MUIV_TextEditor_InsertText_Cursor = 0
    MUIV_TextEditor_InsertText_Top = 1
    MUIV_TextEditor_InsertText_Bottom = 2

constructor TMuiTextEdit . Create ( AStrings : TStrings ; const Tags : TATagList ):
    var
        Scroll : PObject_
        CreateTags : TATagList
    FStrings := TFlowString . Create
    FStrings . FMuiObject := Self
    //
    FTextObj := MUI_NewObjectA ( PChar ( 'TextEditor.mcc' ) , Tags . GetTagPointer )
    //
    Tags . Clear
    Scroll := MUI_NewObjectA ( MUIC_ScrollBar , Tags . GetTagPointer )
    //
    CreateTags . AddTags ( [ MUIA_Group_Horiz , TagTrue , MUIA_Group_Child , NativeUInt ( FTextObj ) , MUIA_Group_Child , NativeUInt ( Scroll ) ] )
    inherited Create ( MUIC_Group , CreateTags )
    SetAttObj ( FTextObj , [ MUIA_TextEditor_Slider , NativeUInt ( scroll ) ] )
    //Create(PChar('TextEditor.mcc'), Tags);
    FText := AStrings . GetText
    SetAttribute ( MUIA_TextEditor_Contents , NativeUInt ( FText ) )

Destructor TMuiTextEdit . Destroy:
    FStrings . FMUIObject := nil
    FStrings . Free
    inherited

procedure TMuiTextEdit . SetReadOnly ( AReadOnly : Boolean ):
    SetAttribute ( MUIA_TextEditor_ReadOnly , AReadOnly )

function TMuiTextEdit . GetReadOnly : Boolean:
    Result := Boolean ( GetAttribute ( MUIA_TextEditor_ReadOnly ) )

{ TFlowString }

constructor TFlowString . Create:
    inherited
    SL := TStringList . Create

destructor TFlowString . Destroy:
    SL . Free
    inherited

function TFlowString . GetMUIText : string:
    var
        PC : PChar
        //Param: array[0..2] of DWord;
    PC := nil
    Result := ''
    if Assigned ( FMuiObject ) then:
        //sysdebugln('-->GetMUIText: ');
        //Param[0] := MUIM_TextEditor_ExportText; //$ad000025;
        //Param[1] := 0;
        //Param[2] := 0;
        //PC := PChar(AmigaLib.DoMethodA(FMuiObject.FTextObj, @Param[0])); // crashes later
        //PC := PChar(AmigaLib.DoMethod(FMuiObject.FTextObj, [MUIM_TextEditor_ExportText, 0, 0])); // crashes later sometimes
        PC := PChar ( CallHook ( PHook ( OCLASS ( FMuiObject . FTextObj ) ) , FMuiObject . FTextObj , [ MUIM_TextEditor_ExportText ] ) )
        if Assigned ( PC ) then:
            Result := PC
        //sysdebugln('<--GetMUIText: ' + Result + ' ' + HexStr(PC));
        FreeVec ( PC )

function TFlowString . GetCount : Integer:
    Result := 0
    if Assigned ( FMuiObject ) then:
        SL . BeginUpdate
        SL . Text := GetMUIText
        Result := SL . Count
        SL . EndUpdate

function TFlowString . Add ( const S : String ) : Integer:
    var
        PC : PChar
    Result := - 1
    if Assigned ( FMuiObject ) then:
        {SL.BeginUpdate;
    SL.Text := GetMUIText;
    Result := SL.Add(S);
    //sysdebugln('Add: ' + s);
    PC := SL.GetText;
    FMuiObject.SetAttObj(FMuiObject.FTextObj,[MUIA_TextEditor_Contents, NativeUInt(PC)]);
    //FText := SL.Text;
    //FMuiObject.SetAttObj(FMuiObject.FTextObj,[MUIA_TextEditor_Contents, NativeUInt(@(FText[1]))]);
    SL.EndUpdate;
    // Hacky jump to end on Add :-P
    FMuiObject.SetAttObj(FMuiObject.FTextObj,[MUIA_TextEditor_CursorY, NativeUInt(SL.Count)]);}

        // New Method, directly use the Add of TextObject:
        //DoMethod(FMuiObject.FTextObj, [MUIM_TextEditor_InsertText, PtrUInt(PChar(s + #13)), MUIV_TextEditor_InsertText_Bottom]);
        CallHook ( PHook ( OCLASS ( FMuiObject . FTextObj ) ) , FMuiObject . FTextObj , [ MUIM_TextEditor_InsertText , PtrUInt ( PChar ( s + #13 ) ) , MUIV_TextEditor_InsertText_Bottom ] )

procedure TFlowString . Clear:
    //var
    //  Param: array[0..2] of PtrUInt;
    if Assigned ( FMuiObject ) then:
        SL . BeginUpdate
        SL . Clear
        //Param[0] := MUIM_TextEditor_ClearText;
        //Param[1] := 0;
        //Param[2] := 0;
        //sysdebugln('Clear ' + FText);
        //DoMethodA(FMuiObject.FTextObj, @Param[0]);
        CallHook ( PHook ( OCLASS ( FMuiObject . FTextObj ) ) , FMuiObject . FTextObj , [ MUIM_TextEditor_ClearText ] )
        SL . EndUpdate

procedure TFlowString . Delete ( Index : Integer ):
    var
        PC : PChar
    if Assigned ( FMuiObject ) then:
        SL . BeginUpdate
        SL . Clear
        SL . Text := GetMUIText
        SL . Delete ( Index )
        //sysdebugln('Delete' + FText);
        PC := SL . GetText
        FMuiObject . SetAttObj ( FMuiObject . FTextObj , [ MUIA_TextEditor_Contents , NativeUInt ( PC ) ] )
        //FText := SL.Text;
        //FMuiObject.SetAttObj(FMuiObject.FTextObj,[MUIA_TextEditor_Contents, NativeUInt(@(FText[1]))]);
        SL . EndUpdate

procedure TFlowString . Exchange ( Index1 : Integer ; Index2 : Integer ):
    var
        PC : PChar
    if Assigned ( FMuiObject ) then:
        SL . BeginUpdate
        SL . Clear
        SL . Text := GetMUIText
        SL . Exchange ( Index1 , Index2 )
        //sysdebugln('Exchange ' + FText);
        PC := SL . GetText
        FMuiObject . SetAttObj ( FMuiObject . FTextObj , [ MUIA_TextEditor_Contents , NativeUInt ( PC ) ] )
        //FText := SL.Text;
        //FMuiObject.SetAttObj(FMuiObject.FTextObj,[MUIA_TextEditor_Contents, NativeUInt(@(FText[1]))]);
        SL . EndUpdate

function TFlowString . Get ( Index : Integer ) : string:
    Result := ''
    if Assigned ( FMuiObject ) then:
        SL . BeginUpdate
        SL . Clear
        SL . Text := GetMUIText
        //sysdebugln('Get ' + FText);
        Result := SL . strings [ Index ]
        SL . EndUpdate

procedure TFlowString . Put ( Index : Integer ; const S : string ):
    var
        PC : PChar
    inherited Put ( Index , S )
    if Assigned ( FMuiObject ) then:
        SL . BeginUpdate
        SL . Clear
        SL . Text := GetMUIText
        SL . strings [ Index ] := S
        //sysdebugln('Put ' + FText);
        PC := SL . GetText
        FMuiObject . SetAttObj ( FMuiObject . FTextObj , [ MUIA_TextEditor_Contents , NativeUInt ( PC ) ] )
        //FText := SL.Text;
        //FMuiObject.SetAttObj(FMuiObject.FTextObj,[MUIA_TextEditor_Contents, NativeUInt(@(FText[1]))]);
        SL . EndUpdate

procedure TFlowString . Insert ( Index : Integer ; const S : String ):
    var
        PC : PChar
    if Assigned ( FMuiObject ) then:
        SL . BeginUpdate
        SL . Clear
        SL . Text := GetMUIText
        SL . Insert ( Index , S )
        //sysdebugln('Insert ' + FText);
        PC := SL . GetText
        FMuiObject . SetAttObj ( FMuiObject . FTextObj , [ MUIA_TextEditor_Contents , NativeUInt ( PC ) ] )
        //FText := SL.Text;
        //FMuiObject.SetAttObj(FMuiObject.FTextObj,[MUIA_TextEditor_Contents, NativeUInt(@(FText[1]))]);
        SL . EndUpdate

procedure TFlowString . LoadFromFile ( const FileName : String ):
    var
        PC : PChar
    if Assigned ( FMuiObject ) then:
        SL . BeginUpdate
        SL . Clear
        SL . LoadFromFile ( FileName )
        //sysdebugln('LoadFromFile ' + FText);
        PC := SL . GetText
        FMuiObject . SetAttObj ( FMuiObject . FTextObj , [ MUIA_TextEditor_Contents , NativeUInt ( PC ) ] )
        //FText := SL.Text;
        //FMuiObject.SetAttObj(FMuiObject.FTextObj,[MUIA_TextEditor_Contents, NativeUInt(@(FText[1]))]);
        SL . EndUpdate

{TMUIGroupBox}

constructor TMUIGroupBox . Create ( const Tags : TATagList ):
    //Tags.AddTags([
    //  MUIA_FillArea, LFalse
    //  ]);
    inherited Create ( LCLGroupClass , Tags )
    MUIDrawing := True
    FText := nil

destructor TMUIGroupBox . Destroy:
    FreeMem ( FText )
    inherited

function TMUIGroupBox . GetCaption : string:
    Result := FText
    //PChar(GetAttribute(MUIA_FrameTitle));

procedure TMUIGroupBox . SetCaption ( const AValue : string ):
    //Set is not supported
    //SetAttribute([MUIA_FrameTitle, AValue]);

function TMUIGroupBox . GetClientRect : TRect:
    //writeln(TGroupBox(pasobject).caption);
    Result . Left := GetAttribute ( MUIA_InnerLeft )
    Result . Top := GetAttribute ( MUIA_InnerTop )
    Result . Right := FWidth - ( GetAttribute ( MUIA_InnerRight ) + Result . Left + 1 )
    Result . Bottom := FHeight - ( GetAttribute ( MUIA_InnerBottom ) + Result . Top + 1 )
    //writeln('get clientrect ', Result.Top, ' ', Result.Bottom);
    //writeln('               ', Result.Left, ' ', Result.Right);

end.
