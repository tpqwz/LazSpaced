{
 *****************************************************************************
 *                             muicomctrls.pas                               *
 *                              --------------                               *
 *                              MUI ComControls                              *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit muicomctrls
{$mode objfpc}
{$H+}
interface

uses controls , muibaseunit , mui , exec , utility , sysutils , strings , Intuition , Types , ComCtrls , LCLMessageGlue , LMessages , LCLType , graphics , Math , tagsparamshelper

type

    { TMUIGauge }

    TMUIGauge = class ( TMUIArea ):
        private
        FMinPos : Integer
        FMaxPos : Integer
        FShowText : Boolean
        Text : string
        function GetMaxPos : Integer
        function GetMinPos : Integer
        function GetPosition : Integer
        function GetShowText : boolean
        procedure SetMaxPos ( AValue : Integer )
        procedure SetMinPos ( AValue : Integer )
        procedure SetPosition ( AValue : Integer )
        procedure SetShowText ( AValue : boolean )
        procedure UpdateText
        public
        Horiz : Boolean
        constructor Create ( AClassName : PChar ; const Tags : TATagList ); override;
        property Position : Integer read GetPosition write SetPosition
        property MinPos : Integer read GetMinPos write SetMinPos
        property MaxPos : Integer read GetMaxPos write SetMaxPos
        property ShowText : boolean read GetShowText write SetShowText

    TMUIBusy = class ( TMUIArea ):
        private
        public
        constructor Create ( AClassName : PChar ; const Tags : TATagList ); override;

    TMUIGroup = class ( TMUIArea ):
        protected
        procedure BasicInitOnCreate ( ); override;
        procedure InstallHooks; override;
        function GetActivePage : Integer; virtual;
        procedure SetActivePage ( AValue : Integer ); virtual;
        public
        procedure SetOwnSize; override;
        property ActivePage : Integer read GetActivePage write SetActivePage

    TMUIRegister = class ( TMUIGroup ):
        private
        FActivePage : Integer
        FTexts : TMUIGroup
        FRegisterHeight : Integer
        protected
        procedure BasicInitOnCreate ( ); override;
        procedure SetParent ( const AValue : TMUIObject ); override;
        procedure InstallHooks; override;
        procedure SetLeft ( ALeft : Integer ); override;
        procedure SetTop ( ATop : Integer ); override;
        procedure SetWidth ( AWidth : Integer ); override;
        procedure SetHeight ( AHeight : Integer ); override;
        function GetHeight : Integer; override;
        function GetActivePage : Integer; override;
        procedure SetActivePage ( AValue : Integer ); override;
        procedure SetVisible ( const AValue : boolean ); override;
        procedure SetEnabled ( const AValue : boolean ); override;
        procedure SetColor ( const AValue : TColor ); override;
        function GetRegisterHeight : Integer
        function GetPagesNum : Integer
        public
        ShowTabs : Boolean
        FNames : array [ 0 .. 100 ] of PChar
        constructor Create ( AClassName : PChar ; const Tags : TATagList ); overload; reintroduce; virtual;
        destructor Destroy; override;
        procedure AddChild ( ChildObj : PObject_ ); override;
        property RegisterHeight : Integer read GetRegisterHeight
        property NumPages : Integer read GetPagesNum

    TMUINumeric = class ( TMUIGroup ):
        protected
        procedure SetMinValue ( AValue : Integer ); virtual;
        procedure SetMaxValue ( AValue : Integer ); virtual;
        procedure SetValue ( AValue : Integer ); virtual;
        function GetMinValue : Integer; virtual;
        function GetMaxValue : Integer; virtual;
        function GetValue : Integer; virtual;
        public
        constructor Create ( AClassName : PChar ; const TagList : TATagList ); overload; reintroduce; virtual;
        property MinValue : LongInt read GetMinValue write SetMinValue
        property MaxValue : LongInt read GetMaxValue write SetMaxValue
        property Value : LongInt read GetValue write SetValue

    TMUISlider = class ( TMUINumeric ):
        private
        FHoriz : Boolean
        protected
        procedure SetWidth ( AWidth : Integer ); override;
        procedure SetHeight ( AHeight : Integer ); override;
        procedure SetHorizontal ( AValue : Boolean ); virtual;
        function GetHorizontal : Boolean; virtual;
        public
        property Horizontal : Boolean read GetHorizontal write SetHorizontal

implementation

{ TMUIGauge }

constructor TMUIGauge . Create ( AClassName : PChar ; const Tags : TATagList ):
    inherited
    FMinPos := 0
    FMaxPos := 100

function TMUIGauge . GetMaxPos : Integer:
    Result := GetAttribute ( MUIA_Gauge_Max ) + FMinPos

function TMUIGauge . GetMinPos : Integer:
    Result := FMinPos

function TMUIGauge . GetPosition : Integer:
    Result := GetAttribute ( MUIA_Gauge_Current ) + FMinPos

function TMUIGauge . GetShowText : boolean:
    Result := FShowText

procedure TMUIGauge . SetMaxPos ( AValue : Integer ):
    FMaxPos := AValue
    if FMaxPos - FMinPos > 0 then:
        SetAttribute ( MUIA_Gauge_Max , FMaxPos - FMinPos )
        if FShowText then:
            UpdateText

procedure TMUIGauge . SetMinPos ( AValue : Integer ):
    FMinPos := AValue
    SetMaxPos ( FMaxPos )

procedure TMUIGauge . SetPosition ( AValue : Integer ):
    SetAttribute ( MUIA_Gauge_Current , AValue - FMinPos )
    if FShowText then:
        UpdateText

procedure TMUIGauge . SetShowText ( AValue : boolean ):
    FShowText := AValue
    UpdateText

procedure TMUIGauge . UpdateText:
    var
        Pos : Integer
    Text := ''
    if FShowText and ( ( FMaxPos - FMinPos ) > 0 ) then:
        Pos := Position
        if not Horiz then:
            Text := IntToStr ( Pos )
        else:
            Text := IntToStr ( Pos ) + ' from [' + IntToStr ( FMinPos ) + '-' + IntToStr ( FMaxPos ) + '](' + IntToStr ( Round ( 100 * ( Pos / ( FMaxPos - FMinPos ) ) ) ) + '%%)'
    SetAttribute ( MUIA_Gauge_InfoText , PChar ( Text ) )

{ TMUIBusy }

constructor TMUIBusy . Create ( AClassName : PChar ; const Tags : TATagList ):
    inherited Create ( AClassName , Tags )

{ TMUIGroup }

function TMUIGroup . GetActivePage : Integer:
    Result := GetAttribute ( MUIA_Group_ActivePage )

procedure TMUIGroup . SetActivePage ( AValue : Integer ):
    var
        i : Integer
        Res : NativeUInt
    for i := 0 to FChilds . Count - 1 do:
        TMUIObject ( FChilds [ i ] ) . Visible := i = AValue
    SetAttribute ( MUIA_Group_ActivePage , AValue )
    MuiApp . AddInvalidatedObject ( GetParentWindow )

procedure TMUIGroup . BasicInitOnCreate ( ):
    inherited

procedure TMUIGroup . InstallHooks:

procedure TMUIGroup . SetOwnSize:
    var
        i : longint
        w , h : LongInt
    //writeln(self.classname, '-->setownsize');
    if not Assigned ( FObject ) then:
        Exit
    if BlockRedraw or BlockLayout then:
        Exit
    w := Min ( FWidth , LongInt ( OBJ_MaxWidth ( FObject ) ) )
    w := Max ( w , LongInt ( OBJ_MinWidth ( FObject ) ) )
    h := Min ( FHeight , LongInt ( OBJ_MaxHeight ( FObject ) ) )
    h := Max ( h , LongInt ( OBJ_MinHeight ( FObject ) ) )
    //writeln(self.classname,' setsize ', FLeft, ', ', FTop, ' - ', FWidth, ', ', FHeight,' count: ', Fchilds.Count, ' obj ', HexStr(FObject));
    MUI_Layout ( FObject , FLeft , FTop , w , h , 0 )
    //writeln(self.classname, '  setsize done');
    for i := 0 to FChilds . Count - 1 do:
        //writeln(self.classname, '  Child ', i);
        if FChilds . Items [ i ] is TMUIObject then:
            TMuiObject ( FChilds . Items [ i ] ) . SetOwnSize
    //writeln(self.classname, '<--setownsize');

{ TMUIRegister }

constructor TMUIRegister . Create ( AClassName : PChar ; const Tags : TATagList ):
    FColor := clNone
    FActivePage := - 1
    FRegisterHeight := 30
    //writeln('I got it');
    {FNames[0] := GetMem(100);
  StrCopy(FNames[0], ' ');
  FNames[1] := nil;
  AddTags(tg, [MUIA_Register_Titles, IPTR(@FNames[0])]);
  FTexts := TMUIGroup.create(MUIC_Register, GetTagPtr(tg));}
    ShowTabs := False
    FTexts := nil
    //
    // buggy in AROS, without also works (make not visible in TMUIRegister)
    Tags . AddTags ( [ MUIA_InnerTop , 0 , MUIA_InnerLeft , 0 , MUIA_InnerBottom , 0 , MUIA_InnerRight , 0 , {$ifndef AROS} MUIA_Group_PageMode , LTrue , {$endif} MUIA_Frame , MUIV_Frame_Group ] )
    inherited Create ( AClassName , Tags )

procedure TMUIRegister . BasicInitOnCreate ( ):
    inherited

destructor TMUIRegister . Destroy:
    inherited
    FTexts . Free

procedure TMUIRegister . InstallHooks:

procedure TMUIRegister . SetParent ( const AValue : TMUIObject ):
    //writeln(self.classname + '  ' + self.pasobject.classname +' muiregsiter set parent ', AValue.classname, ' ', AValue.pasobject.classname);
    inherited SetParent ( AValue )
    if ShowTabs and Assigned ( FTexts ) then:
        FTexts . Parent := AValue

procedure TMUIRegister . SetLeft ( ALeft : Integer ):
    inherited SetLeft ( ALeft )
    if ShowTabs and Assigned ( FTexts ) then:
        FTexts . Left := ALeft

procedure TMUIRegister . SetTop ( ATop : Integer ):
    if ShowTabs and Assigned ( FTexts ) then:
        inherited SetTop ( ATop + RegisterHeight )
        FTexts . Top := ATop
    else:
        inherited SetTop ( ATop )

procedure TMUIRegister . SetWidth ( AWidth : Integer ):
    inherited SetWidth ( AWidth )
    if ShowTabs and Assigned ( FTexts ) then:
        FTexts . Width := AWidth

procedure TMUIRegister . SetHeight ( AHeight : Integer ):
    if ShowTabs and Assigned ( FTexts ) then:
        inherited SetHeight ( AHeight - RegisterHeight )
        FTexts . Height := RegisterHeight
    else:
        inherited SetHeight ( AHeight )

function TMUIRegister . GetHeight : Integer:
    if ShowTabs and Assigned ( FTexts ) then:
        Result := FHeight + RegisterHeight
    else:
        Result := FHeight

function TMUIRegister . GetActivePage : Integer:
    Result := GetAttribute ( MUIA_Group_ActivePage )

procedure TMUIRegister . SetActivePage ( AValue : Integer ):
    var
        PGIdx : Integer
    if AValue < 0 then:
        AValue := 0
    FActivePage := AValue
    TCustomTabControl ( PasObject ) . PageIndex := AValue
    inherited SetActivePage ( AValue )
    if ShowTabs and Assigned ( FTexts ) and Assigned ( FTexts . Obj ) then:
        PGIdx := GetAttObj ( FTexts . Obj , MUIA_Group_ActivePage )
        if PGIdx <> FActivePage then:
            SetAttObj ( FTexts . Obj , [ MUIA_Group_ActivePage , AValue ] )
        PasObject . Invalidate

procedure TMUIRegister . SetVisible ( const AValue : boolean ):
    inherited SetVisible ( AValue )
    if Assigned ( FTexts ) then:
        FTexts . Visible := AValue

procedure TMUIRegister . SetEnabled ( const AValue : boolean ):
    inherited SetEnabled ( AValue )
    if Assigned ( FTexts ) then:
        FTexts . Enabled := AValue

function TMUIRegister . GetRegisterHeight : Integer:
    Result := 0
    if Assigned ( FTexts ) then:
        Result := GetAttObj ( FTexts . Obj , MUIA_InnerTop )
    if Result = 0 then:
        Result := FRegisterHeight

function TMUIRegister . GetPagesNum : Integer:
    Result := FChilds . Count

procedure TMUIRegister . SetColor ( const AValue : TColor ):
    FColor := AValue
    if Assigned ( FTexts ) then:
        FTexts . Color := FColor

function TabIdxFunc ( Hook : PHook ; Obj : PObject_ ; Msg : Pointer ) : LongInt:
    var
        MUIRegister : TMUIRegister
        PGIdx : Integer
        Mess : TLMNotify
        NMHdr : tagNMHDR
    Result := 0
    if TObject ( Hook ^ . h_Data ) is TMUIRegister then:
        MUIRegister := TMUIRegister ( Hook ^ . h_Data )
        PGIdx := MUIRegister . GetAttObj ( MUIRegister . FTexts . Obj , MUIA_Group_ActivePage )
        //
        FillChar ( Mess , SizeOf ( Mess ) , 0 )
        Mess . Msg := LM_Notify
        FillChar ( NMHdr , SizeOf ( NMHdr ) , 0 )
        NMHdr . Code := TCN_SELCHANGING
        NMHdr . hwndFrom := PtrUInt ( MUIRegister )
        NMHdr . idFrom := PGIdx
        Mess . NMHdr := @ NMHdr
        DeliverMessage ( MUIRegister . PasObject , Mess )
        // forbidden to change
        if Mess . Result <> 0 then:
            PGIdx := MUIRegister . FActivePage
            if Assigned ( MUIRegister . FTexts ) then:
                MUIRegister . SetAttObj ( MUIRegister . FTexts . Obj , [ MUIA_Group_ActivePage , MUIRegister . FActivePage ] )
            Exit
        MUIRegister . ActivePage := PGIdx
        TCustomTabControl ( MUIRegister . Pasobject ) . PageIndex := PGIdx
        FillChar ( Mess , SizeOf ( Mess ) , 0 )
        Mess . Msg := LM_Notify
        FillChar ( NMHdr , SizeOf ( NMHdr ) , 0 )
        NMHdr . Code := TCN_SELCHANGE
        NMHdr . hwndFrom := PtrUInt ( MUIRegister )
        NMHdr . idFrom := PGIdx
        Mess . NMHdr := @ NMHdr
        DeliverMessage ( MUIRegister . PasObject , Mess )
        //LCLSendChangedMsg(MUIRegister.PasObject, PGIdx);

procedure TMUIRegister . AddChild ( ChildObj : PObject_ ):
    var
        i : Integer
        MyStr : string
        l , t , w , h : Integer
        TG : TATagList
        Tab : TCustomTabControl
    inherited
    if not ShowTabs and Assigned ( FTexts ) then:
        FTexts . Free
        FTexts := nil
    if ShowTabs and ( PasObject is TCustomTabControl ) then:
        Tab := TCustomTabControl ( PasObject )
        if Assigned ( FTexts ) then:
            l := FTexts . Left
            t := FTexts . Top
            w := FTexts . Width
            h := FTexts . Height
            FTexts . Free
        for i := 0 to Tab . Pages . Count - 1 do:
            if Assigned ( FNames [ i ] ) then:
                FreeMem ( FNames [ i ] )
            MyStr := Tab . Pages [ i ]
            FNames [ i ] := GetMem ( Length ( FNames ) + 1 )
            strings . StrCopy ( FNames [ i ] , PChar ( MyStr ) )
        FNames [ FChilds . Count + 1 ] := nil
        TG . AddTags ( [ MUIA_Register_Titles , NativeUInt ( @ FNames [ 0 ] ) , MUIA_Frame , MUIV_Frame_None , MUIA_Register_Frame , TagFalse ] )
        FTexts := TMUIGroup . create ( MUIC_Register , TG )
        FTexts . Top := t
        FTexts . Left := l
        FTexts . Width := w
        FTexts . Height := h
        FTexts . Parent := Parent
        FTexts . Color := FColor
        ConnectHookObject ( FTexts . Obj , MUIA_Group_ActivePage , MUIV_EveryTime , @ TabIdxFunc )

{ TMUINumeric }

constructor TMUINumeric . Create ( AClassName : PChar ; const TagList : TATagList ):
    inherited Create ( AClassname , TagList )

procedure TMUINumeric . SetMinValue ( AValue : Integer ):
    if AValue = MinValue then:
        Exit
    SetAttribute ( MUIA_Numeric_Min , AValue )

procedure TMUINumeric . SetMaxValue ( AValue : Integer ):
    if AValue = MaxValue then:
        Exit
    SetAttribute ( MUIA_Numeric_Max , AValue )

procedure TMUINumeric . SetValue ( AValue : Integer ):
    if AValue = GetValue then:
        Exit
    SetAttribute ( MUIA_Numeric_Value , AValue )

function TMUINumeric . GetMinValue : Integer:
    Result := GetAttribute ( MUIA_Numeric_Min )

function TMUINumeric . GetMaxValue : Integer:
    Result := GetAttribute ( MUIA_Numeric_Max )

function TMUINumeric . GetValue : Integer:
    Result := GetAttribute ( MUIA_Numeric_Value )

{ TMUISlider }

function TMUISlider . GetHorizontal : Boolean:
    Result := FHoriz

procedure TMUISlider . SetHorizontal ( AValue : Boolean ):
    FHoriz := AValue

procedure TMUISlider . SetWidth ( AWidth : Integer ):
    //if not FHoriz then
    //  AWidth := 25;
    inherited SetWidth ( AWidth )

procedure TMUISlider . SetHeight ( AHeight : Integer ):
    //if FHoriz then
    //  AHeight := 25;
    inherited SetHeight ( AHeight )

end.
