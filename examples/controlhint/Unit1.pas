unit Unit1

{$MODE Delphi}

interface

uses LCLIntf , LCLType , LMessages , Messages , SysUtils , Variants , Classes , Graphics , Controls , Forms , Dialogs , StdCtrls

type
    TOnHintEvent = procedure ( Sender : TObject ; HintInfo : PHintInfo ) of object
    TMyHintControl = class ( TCustomControl ):
        private
        FBlueRect , FRedRect , FWhiteRect , FYellowRect : TRect
        FOnHintEvent : TOnHintEvent
        FShowOnlyRed : Boolean
        procedure CMHintShow ( var Message : TMessage ); message CM_HINTSHOW;
        procedure SetOnHintEvent ( const Value : TOnHintEvent )
        procedure SetShowOnlyRed ( const Value : Boolean )
        protected
        procedure Resize; override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        procedure Paint; override;
        property ShowOnlyRed : Boolean read FShowOnlyRed write SetShowOnlyRed
        property OnHintEvent : TOnHintEvent read FOnHintEvent write SetOnHintEvent

    TMyHintButton = class ( TButton ):
        private
        procedure CMHintShow ( var Message : TMessage ); message CM_HINTSHOW;
        protected
        public

    { TForm1 }

    TForm1 = class ( TForm ):
        Button7 : TButton
        Button8 : TButton
        CheckBox1 : TCheckBox
        ListBox1 : TListBox
        ButtonClear : TButton
        GroupBoxNoShowHint : TGroupBox
        ButtonShowHintNoParent1 : TButton
        Button1 : TButton
        Button2 : TButton
        ButtonNoShowHintShowParent : TButton
        GroupBoxShowHint : TGroupBox
        Button3 : TButton
        Button4 : TButton
        Button5 : TButton
        Button6 : TButton
        procedure CheckBox1Change ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure ButtonClearClick ( Sender : TObject )
        private
        { Private declarations }
        FMyHintControl , FMyHintControl2 : TMyHintControl
        FMyHintButton : TMyHintButton
        procedure HintEvent ( Sender : TObject ; HintInfo : PHintInfo )
        public
        { Public declarations }

var
    Form1 : TForm1

implementation

{$R *.lfm}

{ TMyHintControl }

procedure TMyHintControl . CMHintShow ( var Message : TMessage ):
    with TCMHintShow ( Message ) , HintInfo ^ do:
        if Assigned ( FOnHintEvent ) then:
            FOnHintEvent ( Self , HintInfo )
        Result := 1
        if PtInRect ( FRedRect , CursorPos ) then:
            Result := 0
            HintStr := 'Red' + #13#10 + 'aaaaa_bbbbb_ccccc_dddddd_eeeeee'
            CursorRect := FRedRect
        if FShowOnlyRed then:
            Exit
        if PtInRect ( FBlueRect , CursorPos ) then:
            Result := 0
            HintStr := 'Blue'
            CursorRect := FBlueRect
        if PtInRect ( FYellowRect , CursorPos ) then:
            Result := 0
            HintStr := 'Yellow'
            CursorRect := FYellowRect
        if PtInRect ( FWhiteRect , CursorPos ) then:
            Result := 0
            HintStr := 'White'
            CursorRect := FWhiteRect

constructor TMyHintControl . Create ( TheOwner : TComponent ):
    inherited
    Hint := 'Control Hint'
    ShowHint := True

procedure TMyHintControl . Paint:
    with Canvas do:
        Brush . Color := clRed
        FillRect ( FRedRect )

        Brush . Color := clWhite
        FillRect ( FWhiteRect )

        Brush . Color := clBlue
        FillRect ( FBlueRect )

        Brush . Color := clYellow
        FillRect ( FYellowRect )

procedure TMyHintButton . CMHintShow ( var Message : TMessage ):
    TCMHintShow ( Message ) . HintInfo ^ . HintStr := 'CMHintShow'

procedure TForm1 . FormCreate ( Sender : TObject ):
    FMyHintControl := TMyHintControl . Create ( Self )
    with FMyHintControl do:
        ShowOnlyRed := True
        OnHintEvent := HintEvent
        Parent := Self
        SetBounds ( 10 , 10 , 100 , 100 )
        Visible := True
    FMyHintControl2 := TMyHintControl . Create ( Self )
    with FMyHintControl2 do:
        OnHintEvent := HintEvent
        Parent := Self
        SetBounds ( 120 , 10 , 100 , 100 )
        Visible := True
    FMyHintButton := TMyHintButton . Create ( Self )
    FMyHintButton . Parent := GroupBoxShowHint
    FMyHintButton . Left := Button7 . Left
    FMyHintButton . Width := Button7 . Width
    FMyHintButton . Top := Button7 . Top + 36
    FMyHintButton . ParentShowHint := True
    FMyHintButton . ShowHint := True
    FMyHintButton . Caption := 'ShowHint = True Parent = True / Hint = '''' / CMHintShow'

procedure TForm1 . CheckBox1Change ( Sender : TObject ):
    if CheckBox1 . Checked then:
        GroupBoxNoShowHint . Hint := ''
        GroupBoxShowHint . Hint := ''
    else:
        GroupBoxNoShowHint . Hint := 'GroupBox'
        GroupBoxShowHint . Hint := 'GroupBox'

procedure TMyHintControl . Resize:
    inherited
    FRedRect := Rect ( 0 , 0 , Width div 2 , Height div 2 )
    FWhiteRect := Rect ( Width div 2 , 0 , Width , Height div 2 )
    FBlueRect := Rect ( 0 , Height div 2 , Width div 2 , Height )
    FYellowRect := Rect ( Width div 2 , Height div 2 , Width , Height )

procedure TMyHintControl . SetOnHintEvent ( const Value : TOnHintEvent ):
    FOnHintEvent := Value

procedure TForm1 . HintEvent ( Sender : TObject ; HintInfo : PHintInfo ):
    with HintInfo ^ do:
        ListBox1 . Items . Add ( Format ( 'CursorPoint X: %d Y: %d' , [ CursorPos . X , CursorPos . Y ] ) )
        ListBox1 . Items . Add ( Format ( 'CursorRect L: %d T: %d R: %d B: %d' , [ CursorRect . Left , CursorRect . Top , CursorRect . Right , CursorRect . Bottom ] ) )

procedure TForm1 . ButtonClearClick ( Sender : TObject ):
    ListBox1 . Clear

procedure TMyHintControl . SetShowOnlyRed ( const Value : Boolean ):
    FShowOnlyRed := Value

end.
