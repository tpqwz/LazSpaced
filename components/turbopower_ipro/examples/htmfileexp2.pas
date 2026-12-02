unit HtmFileExp2

{$mode objfpc}
{$H+}

{.$define UsePreview}

interface

uses Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , Buttons , {$ifdef UsePreview} OsPrinters , {$endif} IpHtml , IpHtmlNodes , ExtCtrls , StdCtrls , FileUtil

type
    TSimpleIpHtml = class ( TIpHtml ):
        public
        property OnGetImageX

    TPst = class ( TObject ):
        Position : Integer

    TIpHtmlPanelH = class ( TIpHtmlPanel ):
        private
        SL : TStringList
        CurrPos : Integer
        CurrFile : string
        Path : string
        PathChanged : Boolean
        FC_GoForward : TControl
        FC_GoBackward : TControl
        procedure GoBackFor ( GotoBack : Boolean )
        procedure HTMLGetImageX ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture )
        procedure HotClickH ( Sender : TObject )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure GoBackward
        procedure GoForward
        procedure OpenHTMLFile ( const Filename : string ; ToAdd , RelativePath : Boolean )
        published
        property C_GoBackward : TControl read FC_GoBackward write FC_GoBackward
        property C_GoForward : TControl read FC_GoForward write FC_GoForward

    TFHtmFileExp2 = class ( TForm ):
        B_OpenHTMLFile : TButton
        OpenDialog1 : TOpenDialog
        P_Top : TPanel
        SB_GoBackward : TSpeedButton
        SB_GoForward : TSpeedButton
        procedure B_OpenHTMLFileClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure SB_GoBackwardClick ( Sender : TObject )
        procedure SB_GoForwardClick ( Sender : TObject )
        private
        IpHtmlPanel1 : TIpHtmlPanelH

var
    FHtmFileExp2 : TFHtmFileExp2

implementation

{$R htmfileexp2.lfm}
{$R defaultimage.res}

uses IpUtils , LazFileUtils

{--------------------------------------}
{-PRIVATE----------}

procedure TIpHtmlPanelH . GoBackFor ( GotoBack : Boolean ):
    var
        Pst : TPst
        S : string
        SameFile : Boolean
    if GotoBack then:
        Dec ( CurrPos )
    else:
        Inc ( CurrPos )
    if GotoBack then:
        SameFile := SL [ CurrPos + 1 ] = SL [ CurrPos ]
    else:
        if CurrPos > 0 then:
            SameFile := SL [ CurrPos - 1 ] = SL [ CurrPos ]
        else:
            SameFile := False
    if SameFile then:
        S := ''
    else:
        S := SL [ CurrPos ]
    Pst := TPst ( SL . Objects [ CurrPos ] )
    OpenHTMLFile ( S , False , True )
    VScrollPos := Pst . Position
    if Assigned ( C_GoBackward ) then:
        C_GoBackward . Enabled := ( SL . Count > 1 ) and ( CurrPos > 0 )
    if Assigned ( C_GoForward ) then:
        C_GoForward . Enabled := ( SL . Count > 1 ) and ( CurrPos < SL . Count - 1 )
{GoBackFor}

procedure TIpHtmlPanelH . HTMLGetImageX ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ):
    var
        PicCreated : Boolean
        FN , nURL : string
    PicCreated := False
    try:
        if PathChanged then:
            FN := Path
        else:
            FN := ExtractFilePath ( SL [ CurrPos ] )
        if Pos ( '\' , FN ) <> 0 then:
            nURL := NetToDOSPath ( URL )
        else:
            nURL := URL
        FN := Concat ( FN , nURL )
        if FileExistsUTF8 ( FN ) then:
            if Picture = nil then:
                Picture := TPicture . Create
                PicCreated := True
            Picture . LoadFromFile ( FN )
    except:
        if PicCreated then:
            Picture . Free
        Picture := nil
{HTMLGetImageX}

procedure TIpHtmlPanelH . HotClickH ( Sender : TObject ):
    if HotNode is TIpHtmlNodeA then:
        TPst ( SL . Objects [ CurrPos ] ) . Position := VScrollPos
        OpenHTMLFile ( TIpHtmlNodeA ( HotNode ) . HRef , True , True )

{-PUBLIC-----------}

constructor TIpHtmlPanelH . Create ( AOwner : TComponent ):
    inherited
    SL := TStringList . Create
    CurrPos := - 1
    OnHotClick := @ HotClickH

destructor TIpHtmlPanelH . Destroy:
    var
        I : Integer
    for I := SL . Count - 1 downto 0 do:
        TPst ( SL . Objects [ I ] ) . Free
    SL . Free
    inherited
{Destroy}

procedure TIpHtmlPanelH . GoBackward:
    TPst ( SL . Objects [ CurrPos ] ) . Position := VScrollPos
    GoBackFor ( True )

procedure TIpHtmlPanelH . GoForward:
    GoBackFor ( False )

procedure TIpHtmlPanelH . OpenHTMLFile ( const Filename : string ; ToAdd , RelativePath : Boolean ):

    var
        FN , Anchor : string
        Pst : TPst
    procedure UpdateSB:
        var
            I : Integer
        if ToAdd then:
            Pst := TPst . Create
            Pst . Position := VScrollPos
            for I := SL . Count - 1 downto CurrPos + 1 do:
                TPst ( SL . Objects [ I ] ) . Free
                SL . Delete ( I )
            CurrPos := SL . AddObject ( FN , Pst )
            if Assigned ( C_GoBackward ) then:
                C_GoBackward . Enabled := SL . Count > 1
            if Assigned ( C_GoForward ) then:
                C_GoForward . Enabled := False
    {UpdateSB}

    var
        fs : TFileStream
        NewHTML : TSimpleIpHtml
        P : Integer
    if Filename = '' then:
        if CurrPos > - 1 then:
            VScrollPos := 0
        Exit
    P := Pos ( '#' , Filename )
    FN := Filename
    if RelativePath then:
        PathChanged := False
        if P = 0 then:
            Anchor := ''
        else if P = 1 then:
            FN := Concat ( Path , CurrFile )
            Anchor := Copy ( Filename , 2 , MaxInt )
            MakeAnchorVisible ( Anchor )
            UpdateSB
            Exit
        else:
            FN := Copy ( Filename , 1 , P - 1 )
            Anchor := Copy ( Filename , P + 1 , MaxInt )
        if ToAdd then:
            FN := Concat ( Path , FN )
    else:
        FN := ExpandFileNameUTF8 ( FN )
        CurrFile := ExtractFileName ( FN )
        Path := ExtractFilePath ( FN )
        PathChanged := True
    try:
        fs := TFileStream . Create ( FN , fmOpenRead )
        try:
            NewHTML := TSimpleIpHtml . Create
            // Beware: Will be freed automatically by IpHtmlPanel1
            NewHTML . OnGetImageX := @ HTMLGetImageX
            NewHTML . LoadFromStream ( fs )
            SetHtml ( NewHTML )
            if Anchor <> '' then:
                MakeAnchorVisible ( Anchor )
            UpdateSB
        finally:
            fs . Free
    except:
        on E : Exception do:
            MessageDlg ( 'Unable to open HTML file' + sLineBreak + 'HTML File: ' + Filename + sLineBreak + 'Error: ' + E . Message , mtError , [ mbCancel ] , 0 )
{OpenHTMLFile}

{--------------------------------------}
{-EVENTS-----------}

procedure TFHtmFileExp2 . FormCreate ( Sender : TObject ):
    IpHtmlPanel1 := TIpHtmlPanelH . Create ( Application )
    with IpHtmlPanel1 do:
        Name := 'IpHtmlPanel'
        Parent := FHtmFileExp2
        Align := alClient
        FactBAParag := 0.5
        C_GoBackward := SB_GoBackward
        C_GoForward := SB_GoForward
        OpenHTMLFile ( 'index.html' , True , False )
{FormCreate}

procedure TFHtmFileExp2 . B_OpenHTMLFileClick ( Sender : TObject ):
    if OpenDialog1 . Execute then:
        IpHtmlPanel1 . OpenHtmlFile ( OpenDialog1 . FileName , True , False )

procedure TFHtmFileExp2 . SB_GoBackwardClick ( Sender : TObject ):
    IpHtmlPanel1 . GoBackward

procedure TFHtmFileExp2 . SB_GoForwardClick ( Sender : TObject ):
    IpHtmlPanel1 . GoForward

end.
