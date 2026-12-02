{
 *****************************************************************************
 *                              MuiWSComCtrls.pp                              *
 *                              ---------------                              *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.LCL, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit MuiWSComCtrls

{$mode objfpc}
{$H+}

interface

// Bindings
// LCL
// Widgetset
uses muicomctrls , muibaseunit , muistdctrls , tagsparamshelper , dos , exec , math , Classes , ComCtrls , Controls , LCLType , mui , WSComCtrls , WSLCLClasses

type

    { TGtk2WSCustomTabControl }

    TMUIWSCustomTabControl = class ( TWSCustomTabControl ):
        private
        protected
        published
        //class function GetDefaultClientRect(const AWinControl: TWinControl; const {%H-}aLeft, {%H-}aTop, aWidth, aHeight: integer; var aClientRect: TRect): boolean; override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure AddPage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AIndex : integer ); override;
        class procedure SetPageIndex ( const ATabControl : TCustomTabControl ; const AIndex : integer ); override;
        class procedure ShowTabs ( const ATabControl : TCustomTabControl ; AShowTabs : boolean ); override;
        class function GetNotebookMinTabHeight ( const AWinControl : TWinControl ) : integer; override;
        class function GetNotebookMinTabWidth ( const AWinControl : TWinControl ) : integer; override;
        class function GetCapabilities : TCTabControlCapabilities; override;
        (*class procedure MovePage(const ATabControl: TCustomTabControl;
      const AChild: TCustomPage; const NewIndex: integer); override;

    class function GetTabIndexAtPos(const ATabControl: TCustomTabControl; const AClientPos: TPoint): integer; override;
    class function GetTabRect(const ATabControl: TCustomTabControl; const AIndex: Integer): TRect; override;
    class procedure SetTabPosition(const ATabControl: TCustomTabControl; const ATabPosition: TTabPosition); override;

    class procedure UpdateProperties(const ATabControl: TCustomTabControl); override;*)
        class procedure GetPreferredSize ( const {%H-} AWinControl : TWinControl ; var {%H-} PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;

    { TmuiWSCustomPage }

    TmuiWSCustomPage = class ( TWSCustomPage ):
        private
        protected
        public

    { TmuiWSCustomNotebook }

    TmuiWSCustomNotebook = class ( TWSCustomTabControl ):
        private
        protected
        published
        //class function  CreateHandle(const AWinControl: TWinControl;
        //      const AParams: TCreateParams): HWND; override;
        //class procedure DestroyHandle(const AWinControl: TWinControl); override;

    { TmuiWSStatusBar }

    TmuiWSStatusBar = class ( TWSStatusBar ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure PanelUpdate ( const AStatusBar : TStatusBar ; PanelIndex : integer ); override;
        class procedure SetPanelText ( const AStatusBar : TStatusBar ; PanelIndex : integer ); override;
        class procedure Update ( const AStatusBar : TStatusBar ); override;
        class procedure GetPreferredSize ( const {%H-} AWinControl : TWinControl ; var {%H-} PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;
        class procedure SetSizeGrip ( const AStatusBar : TStatusBar ; {%H-} SizeGrip : Boolean ); override;

    { TmuiWSTabSheet }

    TmuiWSTabSheet = class ( TWSTabSheet ):
        private
        protected
        public

    { TmuiWSPageControl }

    TmuiWSPageControl = class ( TWSPageControl ):
        private
        protected
        public

    { TmuiWSCustomListView }

    TmuiWSCustomListView = class ( TWSCustomListView ):
        private
        protected
        public
        published
        //
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure ItemSetText ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AItem : TListItem ; const {%H-} ASubIndex : Integer ; const {%H-} AText : String ); override;

    { TmuiWSListView }

    TmuiWSListView = class ( TWSListView ):
        private
        protected
        public

    { TmuiWSProgressBar }

    TmuiWSProgressBar = class ( TWSProgressBar ):
        private
        protected
        public
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure ApplyChanges ( const AProgressBar : TCustomProgressBar ); override;
        //    class procedure SetStyle(const AProgressBar: TCustomProgressBar; const NewStyle: TProgressBarStyle); override;
        class procedure SetPosition ( const AProgressBar : TCustomProgressBar ; const NewPosition : integer ); override;

    { TmuiWSCustomUpDown }

    TmuiWSCustomUpDown = class ( TWSCustomUpDown ):
        private
        protected
        public

    { TmuiWSUpDown }

    TmuiWSUpDown = class ( TWSUpDown ):
        private
        protected
        public

    { TmuiWSToolButton }

    TmuiWSToolButton = class ( TWSToolButton ):
        private
        protected
        public

    { TmuiWSToolBar }

    TmuiWSToolBar = class ( TWSToolBar ):
        private
        protected
        public

    { TmuiWSTrackBar }

    TMUIWSTrackBar = class ( TWSTrackBar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure ApplyChanges ( const ATrackBar : TCustomTrackBar ); override;
        class function GetPosition ( const ATrackBar : TCustomTrackBar ) : integer; override;
        class procedure SetPosition ( const ATrackBar : TCustomTrackBar ; const NewPosition : integer ); override;
        class procedure SetOrientation ( const ATrackBar : TCustomTrackBar ; const {%H-} AOrientation : TTrackBarOrientation ); override;

    { TmuiWSCustomTreeView }

    TmuiWSCustomTreeView = class ( TWSCustomTreeView ):
        private
        protected
        public

    { TmuiWSTreeView }

    TmuiWSTreeView = class ( TWSTreeView ):
        private
        protected
        public

implementation

class function TMUIWSCustomTabControl . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        MUIRegister : TMUIRegister
        TagList : TATagList
    //writeln('Create Tabcontrol');
    TagList . Clear
    MUIRegister := TMUIRegister . Create ( MUIC_Group , TagList )
    With MUIRegister do:
        ShowTabs := TCustomTabControl ( AWinControl ) . ShowTabs
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl
        Caption := PChar ( AParams . Caption )
        Color := AWinControl . Color
    if AWinControl . Parent <> NIL then:
        MUIRegister . Parent := TMuiObject ( AWinControl . Parent . Handle )
    Result := HWND ( MUIRegister )

class procedure TMUIWSCustomTabControl . AddPage ( const ATabControl : TCustomTabControl ; const AChild : TCustomPage ; const AIndex : integer ):
    var
        MUIRegister : TMUIRegister
        MUIObj : TMUIObject
    //Writeln('Add now page ', AChild.Caption, ' ', HexStr(ATabControl));
    MUIRegister := TMUIRegister ( ATabControl . Handle )
    MUIObj := TMUIObject ( AChild . Handle )
    MUIObj . Parent := MUIRegister
    //AChild.Parent := ATabControl;

class procedure TMUIWSCustomTabControl . SetPageIndex ( const ATabControl : TCustomTabControl ; const AIndex : integer ):
    var
        MUIRegister : TMUIRegister
    //writeln('Set Pageidx to ', AIndex);
    MUIRegister := TMUIRegister ( ATabControl . Handle )
    if Assigned ( MUIRegister ) then:
        MuiRegister . ActivePage := AIndex

class procedure TMUIWSCustomTabControl . ShowTabs ( const ATabControl : TCustomTabControl ; AShowTabs : boolean ):
    //RecreateWnd(ATabControl);

class function TMUIWSCustomTabControl . GetNotebookMinTabHeight ( const AWinControl : TWinControl ) : integer:
    Result := 30

class function TMUIWSCustomTabControl . GetNotebookMinTabWidth ( const AWinControl : TWinControl ) : integer:
    Result := 50

class function TMUIWSCustomTabControl . GetCapabilities : TCTabControlCapabilities:
    Result := [ ]

class procedure TMUIWSCustomTabControl . GetPreferredSize ( const {%H-} AWinControl : TWinControl ; var {%H-} PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ):
    var
        MUIRegister : TMUIRegister
    MUIRegister := TMUIRegister ( AWinControl . Handle )
    if Assigned ( MUIRegister ) then:
        PreferredHeight := MUIRegister . RegisterHeight
        PreferredWidth := MUIRegister . NumPages * 50

{ TmuiWSStatusBar }

class function TmuiWSStatusBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MUIText : TMUIText
        TagList : TATagList
    TagList . AddTags ( [ MUIA_Frame , MUIV_Frame_Text ] )
    MUIText := TMUIText . Create ( TagList )
    with MUIText do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl
        Caption := TStatusBar ( AWinControl ) . SimpleText
    if AWinControl . Parent <> NIL then:
        MUIText . Parent := TMuiObject ( AWinControl . Parent . Handle )
    Result := TLCLHandle ( MUIText )

class procedure TmuiWSStatusBar . PanelUpdate ( const AStatusBar : TStatusBar ; PanelIndex : integer ):
    //

class procedure TmuiWSStatusBar . SetPanelText ( const AStatusBar : TStatusBar ; PanelIndex : integer ):
    var
        Area : TMUIText
    Area := TMUIText ( AStatusBar . Handle )
    if Assigned ( Area ) then:
        Area . Caption := AStatusbar . SimpleText

class procedure TmuiWSStatusBar . Update ( const AStatusBar : TStatusBar ):

class procedure TmuiWSStatusBar . GetPreferredSize ( const {%H-} AWinControl : TWinControl ; var {%H-} PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ):
    PreferredHeight := 22
    PreferredWidth := 100

class procedure TmuiWSStatusBar . SetSizeGrip ( const AStatusBar : TStatusBar ; {%H-} SizeGrip : Boolean ):

{ TmuiWSCustomListView }

class function TmuiWSCustomListView . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        ListView : TMUIArea
        TagList : TATagList
    TagList . AddTags ( [ MUIA_Frame , MUIV_Frame_String ] )
    ListView := TMUIArea . Create ( MUIC_Area , TagList )
    With ListView do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl
        Caption := PChar ( AParams . Caption )

    if AWinControl . Parent <> NIL then:
        ListView . Parent := TMuiObject ( AWinControl . Parent . Handle )
    Result := TLCLHandle ( ListView )

class procedure TmuiWSCustomListView . ItemSetText ( const ALV : TCustomListView ; const AIndex : Integer ; const {%H-} AItem : TListItem ; const {%H-} ASubIndex : Integer ; const {%H-} AText : String ):
    //writeln('SetText(',AIndex,',',ASubIndex,') = ', AText);

{ TmuiWSProgressBar }

class function TmuiWSProgressBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        TagList : TATagList
        Gauge : TMUIGauge
        MUIBusy : TMUIBusy
        Horiz : Boolean
        AsBusy : Boolean
    AsBusy := False
    if AWinControl is TProgressBar then:
        AsBusy := TProgressBar ( AWinControl ) . Style = pbstMarquee
        Horiz := ( TProgressBar ( AWinControl ) . Orientation = pbHorizontal ) or ( TProgressBar ( AWinControl ) . Orientation = pbRightToLeft )
        if not AsBusy then:
            TagList . AddTags ( [ MUIA_Gauge_Horiz , IfThen ( Horiz , TagTrue , TagFalse ) ] )
        else:
            TagList . AddTags ( [ MUIA_Group_Horiz , IfThen ( Horiz , TagTrue , TagFalse ) ] )
    if AsBusy then:
        MUIBusy := TMUIBusy . Create ( 'Busy.mcc' , TagList )
        //MUIBusy.Horiz := Horiz;
        With MUIBusy do:
            Left := AParams . X
            Top := AParams . Y
            Width := AParams . Width
            Height := AParams . Height
            PasObject := AWinControl
        if AWinControl . Parent <> NIL then:
            MUIBusy . Parent := TMuiObject ( AWinControl . Parent . Handle )
        Result := TLCLHandle ( MUIBusy )
    else:
        TagList . AddTags ( [ MUIA_Frame , MUIV_Frame_Gauge , MUIA_Font , NativeUInt ( MUIV_Font_List ) , MUIA_Gauge_InfoText , NativeUInt ( PChar ( '' ) ) ] )
        Gauge := TMUIGauge . Create ( MUIC_Gauge , TagList )
        Gauge . Horiz := Horiz
        With Gauge do:
            Left := AParams . X
            Top := AParams . Y
            Width := AParams . Width
            Height := AParams . Height
            PasObject := AWinControl
            Caption := PChar ( AParams . Caption )
        if AWinControl . Parent <> NIL then:
            Gauge . Parent := TMuiObject ( AWinControl . Parent . Handle )
        Result := TLCLHandle ( Gauge )

class procedure TmuiWSProgressBar . DestroyHandle ( const AWinControl : TWinControl ):
    TMUIGauge ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

class procedure TmuiWSProgressBar . ApplyChanges ( const AProgressBar : TCustomProgressBar ):
    var
        Gauge : TMUIGauge
    if TMUIObject ( AProgressBar . Handle ) is TMUIGauge then:
        if TProgressBar ( AProgressBar ) . Style = pbstMarquee then:
            RecreateWnd ( AProgressBar )
            Exit
        Gauge := TMUIGauge ( AProgressBar . Handle )
        Gauge . MinPos := AProgressBar . Min
        Gauge . MaxPos := AProgressBar . Max
        Gauge . ShowText := AProgressBar . BarShowText
        SetPosition ( AProgressBar , AProgressBar . Position )
    else:
        if TProgressBar ( AProgressBar ) . Style <> pbstMarquee then:
            RecreateWnd ( AProgressBar )
            Exit

class procedure TmuiWSProgressBar . SetPosition ( const AProgressBar : TCustomProgressBar ; const NewPosition : integer ):
    if TMUIObject ( AProgressBar . Handle ) is TMUIGauge then:
        TMUIGauge ( AProgressBar . Handle ) . Position := NewPosition

class function TMUIWSTrackBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MUISlider : TMUISlider
        TagList : TATagList
        ATrackBar : TCustomTrackBar absolute AWinControl
        Horiz : Boolean
    Horiz := ATrackBar . Orientation = trHorizontal
    TagList . AddTags ( [ MUIA_Slider_Horiz , ifthen ( Horiz , TagTrue , TagFalse ) ] )
    MUISlider := TMUISlider . Create ( MUIC_Slider , TagList )
    with MUISlider do:
        Horizontal := Horiz
        Left := AParams . X
        Top := AParams . Y
        if Horiz then:
            Width := AParams . Width
            Height := 22
        else:
            Width := 22
            Height := AParams . Height
        PasObject := AWinControl
        MinValue := ATrackBar . Min
        MaxValue := ATrackBar . Max
        Value := ATrackBar . Position
    if AWinControl . Parent <> NIL then:
        MUISlider . Parent := TMuiObject ( AWinControl . Parent . Handle )
    Result := TLCLHandle ( MUISlider )

class procedure TMUIWSTrackBar . ApplyChanges ( const ATrackBar : TCustomTrackBar ):
    var
        MUISlider : TMUISlider
    MUISlider := TMUISlider ( ATrackBar . Handle )
    if Assigned ( MUISlider ) then:
        with MUISlider do:
            MinValue := ATrackBar . Min
            MaxValue := ATrackBar . Max
            Value := ATrackBar . Position

class function TMUIWSTrackBar . GetPosition ( const ATrackBar : TCustomTrackBar ) : integer:
    var
        MUISlider : TMUISlider
    Result := 0
    MUISlider := TMUISlider ( ATrackBar . Handle )
    if Assigned ( MUISlider ) then:
        Result := MUISlider . Value

class procedure TMUIWSTrackBar . SetPosition ( const ATrackBar : TCustomTrackBar ; const NewPosition : integer ):
    var
        MUISlider : TMUISlider
    MUISlider := TMUISlider ( ATrackBar . Handle )
    if Assigned ( MUISlider ) then:
        MUISlider . Value := NewPosition

class procedure TMUIWSTrackBar . SetOrientation ( const ATrackBar : TCustomTrackBar ; const {%H-} AOrientation : TTrackBarOrientation ):
    var
        MUISlider : TMUISlider
        h : Boolean
    MUISlider := TMUISlider ( ATrackBar . Handle )
    h := AOrientation = trHorizontal
    if Assigned ( MUISlider ) then:
        if MUISlider . Horizontal <> h then:
            RecreateWnd ( ATrackBar )

end.
