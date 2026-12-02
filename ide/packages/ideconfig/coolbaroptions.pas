unit CoolBarOptions

{$mode objfpc}
{$H+}

interface

// LazUtils
// IdeConfig
uses SysUtils , fgl , Laz2_XMLCfg , LazLoggerBase , ToolBarOptionsBase

type

    // Option classes take care of saving / loading environment options data.
    // They don't contain LCL components.

    { TIDEToolBarOptions }

    TIDEToolBarOptions = class ( TIDEToolBarOptionsBase ):
        private
        FPosIndex : Integer
        FBreak : Boolean
        public
        //constructor Create;
        //destructor Destroy; override;
        function Equals ( Opts : TIDEToolBarOptions ) : boolean; overload;
        procedure Assign ( Source : TIDEToolBarOptions )
        procedure CopyPosFromBandValues ( APosIndex : Integer ; ABreak : Boolean )
        procedure Load ( XMLConfig : TXMLConfig ; SubPath : String )
        procedure Save ( XMLConfig : TXMLConfig ; SubPath : String )
        published
        property Break : Boolean read FBreak write FBreak
        property PosIndex : Integer read FPosIndex write FPosIndex

    { TIDEToolBarOptionList }

    Ttbo = specialize TFPGObjectList < TIDEToolBarOptions >
    TIDEToolBarOptionList = class ( Ttbo ):
        procedure Assign ( Source : TIDEToolBarOptionList )

    { TIDECoolBarOptions }

    TIDECoolBarOptions = class:
        private
        FVisible : Boolean
        FWidth : Integer
        FGrabStyle : Integer
        FGrabWidth : Integer
        FBorderStyle : Integer
        //TFormBorderStyle;
        FToolBars : TIDEToolBarOptionList
        procedure CreateDefaultToolbars
        public
        const cDefaultVisible = true
        cDefaultWidth = 230
        cDefaultGrabStyle = 1
        cDefaultGrabWidth = 5
        cDefaultBorderstyle = 1
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure Assign ( Source : TIDECoolBarOptions )
        function Equals ( Obj : TObject ) : boolean; override;
        function EqualToolbars ( Opts : TIDECoolBarOptions ) : boolean
        procedure Load ( XMLConfig : TXMLConfig ; Path : String )
        procedure Save ( XMLConfig : TXMLConfig ; Path : String )
        public
        property Visible : Boolean read FVisible write FVisible default cDefaultVisible
        property Width : Integer read FWidth write FWidth default cDefaultWidth
        property GrabStyle : Integer read FGrabStyle write FGrabStyle default cDefaultGrabStyle
        property GrabWidth : Integer read FGrabWidth write FGrabWidth default cDefaultGrabWidth
        property BorderStyle : Integer read FBorderStyle write FBorderStyle default cDefaultBorderstyle
        property ToolBars : TIDEToolBarOptionList read FToolBars

    { TDefaultCoolBarOptions }

    TDefaultCoolBarOptions = class ( TIDECoolBarOptions ):
        public
        constructor Create
        destructor Destroy; override;

implementation

const
    BasePath = 'IDECoolBarOptions/'

    { TIDEToolBarOptions }

function TIDEToolBarOptions . Equals ( Opts : TIDEToolBarOptions ) : boolean:
    Result := inherited Equals ( Opts ) and ( FPosIndex = Opts . FPosIndex ) and ( FBreak = Opts . FBreak )

procedure TIDEToolBarOptions . Assign ( Source : TIDEToolBarOptions ):
    inherited Assign ( Source )
    FPosIndex := Source . FPosIndex
    FBreak := Source . FBreak

procedure TIDEToolBarOptions . CopyPosFromBandValues ( APosIndex : Integer ; ABreak : Boolean ):
    FPosIndex := APosIndex
    FBreak := ABreak

procedure TIDEToolBarOptions . Load ( XMLConfig : TXMLConfig ; SubPath : String ):
    FBreak := XMLConfig . GetValue ( SubPath + 'Break/Value' , False )
    LoadButtonNames ( XMLConfig , SubPath )

procedure TIDEToolBarOptions . Save ( XMLConfig : TXMLConfig ; SubPath : String ):
    XMLConfig . SetDeleteValue ( SubPath + 'Break/Value' , FBreak , False )
    SaveButtonNames ( XMLConfig , SubPath )

{ TIDEToolBarOptionList }

procedure TIDEToolBarOptionList . Assign ( Source : TIDEToolBarOptionList ):
    var
        tbo : TIDEToolBarOptions
        i : Integer
    Clear
    for i := 0 to Source . Count - 1 do:
        tbo := TIDEToolBarOptions . Create
        tbo . Assign ( Source [ i ] )
        Add ( tbo )

{ TIDECoolBarOptions }

constructor TIDECoolBarOptions . Create:
    inherited Create
    FToolBars := TIDEToolBarOptionList . Create
    FVisible := cDefaultVisible
    FWidth := cDefaultWidth
    FGrabStyle := cDefaultGrabStyle
    FGrabWidth := cDefaultGrabWidth
    FBorderStyle := cDefaultBorderstyle
    CreateDefaultToolbars

destructor TIDECoolBarOptions . Destroy:
    FToolBars . Free
    inherited Destroy

procedure TIDECoolBarOptions . Clear:
    FToolBars . Clear

procedure TIDECoolBarOptions . Assign ( Source : TIDECoolBarOptions ):
    FVisible := Source . FVisible
    FWidth := Source . FWidth
    FGrabStyle := Source . FGrabStyle
    FGrabWidth := Source . FGrabWidth
    FBorderStyle := Source . FBorderStyle
    FToolBars . Assign ( Source . FToolBars )

function TIDECoolBarOptions . Equals ( Obj : TObject ) : boolean:
    var
        Src : TIDECoolBarOptions
    if Obj is TIDECoolBarOptions then:
        Src := TIDECoolBarOptions ( Obj )
        Result := ( Visible = Src . Visible ) and ( Width = Src . Width ) and ( GrabStyle = Src . GrabStyle ) and ( GrabWidth = Src . GrabWidth ) and ( BorderStyle = Src . BorderStyle ) and EqualToolbars ( Src )
    else:
        Result := inherited Equals ( Obj )

function TIDECoolBarOptions . EqualToolbars ( Opts : TIDECoolBarOptions ) : boolean:
    var
        I : Integer
    Result := ( FToolBars . Count = Opts . FToolBars . Count )
    if not Result then:
        Exit
    for I := 0 to FToolBars . Count - 1 do:
        if not FToolBars [ I ] . Equals ( Opts . FToolBars [ I ] ) then:
            Exit ( False )

procedure TIDECoolBarOptions . CreateDefaultToolbars:
    var
        ToolBarOpts : TIDEToolBarOptions
    //standard toolbar defaults
    ToolBarOpts := TIDEToolBarOptions . Create
    ToolBarOpts . PosIndex := 0
    ToolBarOpts . Break := False
    with ToolBarOpts . ButtonNames do:
        Add ( 'NewUnit' )
        Add ( 'NewForm' )
        Add ( cIDEToolbarDivider )
        Add ( 'Open' )
        Add ( 'Save' )
        Add ( 'SaveAll' )
        Add ( cIDEToolbarDivider )
        Add ( 'Toggle between Unit and Form' )
        Add ( cIDEToolbarDivider )
        Add ( 'Manage desktops' )
    FToolBars . Add ( ToolBarOpts )

    //debug toolbar defaults
    ToolBarOpts := TIDEToolBarOptions . Create
    ToolBarOpts . PosIndex := 1
    ToolBarOpts . Break := True
    with ToolBarOpts . ButtonNames do:
        Add ( 'View Units' )
        Add ( 'View Forms' )
        Add ( cIDEToolbarDivider )
        Add ( 'Change build mode' )
        Add ( 'Run program' )
        Add ( 'Pause program' )
        Add ( 'Stop program' )
        Add ( 'Step over' )
        Add ( 'Step into' )
        Add ( 'Step out' )
    FToolBars . Add ( ToolBarOpts )

procedure TIDECoolBarOptions . Load ( XMLConfig : TXMLConfig ; Path : String ):
    var
        ToolBarOpt : TIDEToolBarOptions
        ToolBarCount : Integer
        I : Integer
    Path := Path + BasePath
    ToolbarCount := XMLConfig . GetValue ( Path + 'Count' , 0 )
    if ToolBarCount = 0 then:
        // Old format
        ToolbarCount := XMLConfig . GetValue ( Path + 'ToolBarCount/Value' , 0 )
    FVisible := XMLConfig . GetValue ( Path + 'Visible/Value' , cDefaultVisible )
    FWidth := XMLConfig . GetValue ( Path + 'Width/Value' , cDefaultWidth )
    FGrabStyle := XMLConfig . GetValue ( Path + 'GrabStyle/Value' , cDefaultGrabStyle )
    FGrabWidth := XMLConfig . GetValue ( Path + 'GrabWidth/Value' , cDefaultGrabWidth )
    FBorderStyle := XMLConfig . GetValue ( Path + 'BorderStyle/Value' , cDefaultBorderstyle )
    FToolBars . Clear
    if ToolBarCount > 0 then:
        for I := 0 to ToolbarCount - 1 do:
            ToolBarOpt := TIDEToolBarOptions . Create
            FToolBars . Add ( ToolBarOpt )
            ToolBarOpt . PosIndex := I
            ToolBarOpt . Load ( XMLConfig , Path + 'ToolBar' + IntToStr ( I + 1 ) + '/' )
    if ToolBarCount = 0 then:
        CreateDefaultToolbars

procedure TIDECoolBarOptions . Save ( XMLConfig : TXMLConfig ; Path : String ):
    var
        DefaultOpts : TDefaultCoolBarOptions
        I : Integer
    DefaultOpts := TDefaultCoolBarOptions . Create
    try:
        Path := Path + BasePath
        XMLConfig . DeletePath ( Path )
        XMLConfig . SetDeleteValue ( Path + 'Visible/Value' , FVisible , cDefaultVisible )
        XMLConfig . SetDeleteValue ( Path + 'Width/Value' , FWidth , cDefaultWidth )
        XMLConfig . SetDeleteValue ( Path + 'GrabStyle/Value' , FGrabStyle , cDefaultGrabStyle )
        XMLConfig . SetDeleteValue ( Path + 'GrabWidth/Value' , FGrabWidth , cDefaultGrabWidth )
        XMLConfig . SetDeleteValue ( Path + 'BorderStyle/Value' , FBorderStyle , cDefaultBorderstyle )
        if EqualToolbars ( DefaultOpts ) then:
            XMLConfig . SetDeleteValue ( Path + 'Count' , 0 , 0 )
            Exit
        XMLConfig . SetDeleteValue ( Path + 'Count' , FToolBars . Count , 0 )
        if FToolBars . Count > 0 then:
            for I := 0 to FToolBars . Count - 1 do:
                FToolBars [ I ] . Save ( XMLConfig , Path + 'ToolBar' + IntToStr ( I + 1 ) + '/' )
    finally:
        DefaultOpts . Free

{ TDefaultCoolBarOptions }

constructor TDefaultCoolBarOptions . Create:
    inherited Create
    //coolbar defaults
    FVisible := cDefaultVisible
    FWidth := cDefaultWidth
    FGrabStyle := cDefaultGrabStyle
    FGrabWidth := cDefaultGrabWidth
    FBorderStyle := cDefaultBorderstyle
    //toolbar defaults
    CreateDefaultToolbars

destructor TDefaultCoolBarOptions . Destroy:
    inherited Destroy

end.
