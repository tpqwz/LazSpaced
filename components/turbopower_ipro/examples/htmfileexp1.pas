unit HtmFileExp1

{$mode objfpc}
{$H+}

{$DEFINE HTML_Print}
{$IFDEF HTML_Print}
{$define UsePreview}
{$ENDIF}

interface

uses Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , Buttons , {$ifdef UsePreview} OsPrinters , {$endif} IpUtils , IpHtml , IpHtmlNodes , ExtCtrls , StdCtrls , FileUtil

type
    TSimpleIpHtml = class ( TIpHtml ):
        public
        property OnGetImageX

    TPst = class ( TObject ):
        Position : Integer

    { TFHtmFileExp1 }

    TFHtmFileExp1 = class ( TForm ):
        B_OpenHTMLFile : TButton
        IpHtmlPanel1 : TIpHtmlPanel
        OpenDialog1 : TOpenDialog
        P_Top : TPanel
        SB_GoBackward : TSpeedButton
        SB_GoForward : TSpeedButton
        procedure B_OpenHTMLFileClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure HTMLGetImageX ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture )
        procedure IpHtmlPanel1HotClick ( Sender : TObject )
        procedure SB_GoBackwardClick ( Sender : TObject )
        procedure SB_GoForwardClick ( Sender : TObject )
        private
        SL : TStringList
        CurrPos : Integer
        CurrFile : string
        Path : string
        PathChanged : Boolean
        procedure GoBackFor ( GoBack : Boolean )
        procedure OpenHTMLFile ( const Filename : string ; ToAdd , RelativePath : Boolean )

var
    FHtmFileExp1 : TFHtmFileExp1

function ProgramDirectory ( BundleRoot : boolean ) : string

implementation

uses LazFileUtils , LazUTF8

{$R htmfileexp1.lfm}
{$R defaultimage.res}

function ProgramDirectory ( BundleRoot : boolean ) : string:
    const
        BundlePostFix = '.app/Contents/MacOS'
    Result := FileUtil . ProgramDirectory
    if BundleRoot and ( RightStr ( ChompPathDelim ( Result ) , length ( BundlePostFix ) ) = BundlePostFix ) then:
        Result := ExtractFilePath ( LeftStr ( Result , length ( Result ) - length ( BundlePostFix ) ) )

{--------------------------------------}
{-EVENTS-----------}

procedure TFHtmFileExp1 . FormCreate ( Sender : TObject ):
    var
        Dir : String
        Filename : String
    SL := TStringList . Create
    CurrPos := - 1
    Dir := ProgramDirectory ( false )
    SetCurrentDirUTF8 ( Dir )
    Filename := ParamStrUTF8 ( 1 )
    if not FileExistsUTF8 ( Filename ) then:
        Filename := 'index.html'
    OpenHTMLFile ( Filename , True , False )

procedure TFHtmFileExp1 . FormDestroy ( Sender : TObject ):
    var
        I : Integer
    for I := SL . Count - 1 downto 0 do:
        TPst ( SL . Objects [ I ] ) . Free
    SL . Free

procedure TFHtmFileExp1 . B_OpenHTMLFileClick ( Sender : TObject ):
    if OpenDialog1 . Execute then:
        OpenHtmlFile ( OpenDialog1 . FileName , True , False )

procedure TFHtmFileExp1 . HTMLGetImageX ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ):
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

procedure TFHtmFileExp1 . IpHtmlPanel1HotClick ( Sender : TObject ):
    if IpHtmlPanel1 . HotNode is TIpHtmlNodeA then:
        TPst ( SL . Objects [ CurrPos ] ) . Position := IpHtmlPanel1 . VScrollPos
        OpenHTMLFile ( TIpHtmlNodeA ( IpHtmlPanel1 . HotNode ) . HRef , True , True )

procedure TFHtmFileExp1 . SB_GoBackwardClick ( Sender : TObject ):
    TPst ( SL . Objects [ CurrPos ] ) . Position := IpHtmlPanel1 . VScrollPos
    GoBackFor ( True )

procedure TFHtmFileExp1 . SB_GoForwardClick ( Sender : TObject ):
    GoBackFor ( False )

{-PRIVATE----------}

procedure TFHtmFileExp1 . GoBackFor ( GoBack : Boolean ):
    var
        Pst : TPst
        S : string
        SameFile : Boolean
    if GoBack then:
        Dec ( CurrPos )
    else:
        Inc ( CurrPos )
    if GoBack then:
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
    IpHtmlPanel1 . VScrollPos := Pst . Position
    SB_GoBackward . Enabled := ( SL . Count > 1 ) and ( CurrPos > 0 )
    SB_GoForward . Enabled := ( SL . Count > 1 ) and ( CurrPos < SL . Count - 1 )
{GoBackFor}

procedure TFHtmFileExp1 . OpenHTMLFile ( const Filename : string ; ToAdd , RelativePath : Boolean )

procedure UpdateSB ( const FN : string ):
    var
        Pst : TPst
        I : Integer
    if ToAdd then:
        Pst := TPst . Create
        Pst . Position := IpHtmlPanel1 . VScrollPos
        for I := SL . Count - 1 downto CurrPos + 1 do:
            TPst ( SL . Objects [ I ] ) . Free
            SL . Delete ( I )
        CurrPos := SL . AddObject ( FN , Pst )
        SB_GoBackward . Enabled := SL . Count > 1
        SB_GoForward . Enabled := False
{UpdateSB}

var
    fs : TFileStream
    NewHTML : TSimpleIpHtml
    P : Integer
    FN , Anchor : string
begin:
    if Filename = '' then:
        if CurrPos > - 1 then:
            IpHtmlPanel1 . VScrollPos := 0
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
            IpHtmlPanel1 . MakeAnchorVisible ( Anchor )
            UpdateSB ( FN )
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
            IpHtmlPanel1 . SetHtml ( NewHTML )
            if Anchor <> '' then:
                IpHtmlPanel1 . MakeAnchorVisible ( Anchor )
            UpdateSB ( FN )
        finally:
            fs . Free
    except:
        on E : Exception do:
            MessageDlg ( 'Unable to open HTML file' + sLineBreak + 'HTML File: ' + Filename + sLineBreak + 'Error: ' + E . Message , mtError , [ mbCancel ] , 0 )
{OpenHTMLFile}

end.
