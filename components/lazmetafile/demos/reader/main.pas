unit main

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , IniFiles , Types , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , Buttons , FileCtrl , lmf

type

    { TMainForm }

    TMainForm = class ( TForm ):
        cmbFileName : TComboBox
        cmbMapMode : TComboBox
        Label1 : TLabel
        lblInfo : TLabel
        lblFileName : TLabel
        OpenDialog : TOpenDialog
        PaintBox : TPaintBox
        FileSelectorPanel : TPanel
        Panel1 : TPanel
        sbBrowse : TSpeedButton
        sbOpenFile : TSpeedButton
        procedure cmbFileNameDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState )
        procedure cmbFileNameSelect ( Sender : TObject )
        procedure cmbMapModeChange ( Sender : TObject )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : Boolean )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure PaintBoxPaint ( Sender : TObject )
        procedure sbBrowseClick ( Sender : TObject )
        procedure sbOpenFileClick ( Sender : TObject )
        private
        FLmfImg : TlmfImage
        procedure AddToHistory ( const AFileName : String )
        procedure ImageChanged ( Sender : TObject )

        function CreateIni : TCustomIniFile
        procedure ReadIni
        procedure WriteIni

        public
        procedure OpenFile ( const AFileName : String )

var
    MainForm : TMainForm

implementation

{$R *.lfm}

const
    MAX_HISTORY = 20

    { TMainForm }

procedure TMainForm . AddToHistory ( const AFileName : String ):
    cmbFileName . AddHistoryItem ( cmbFileName . Text , nil , MAX_HISTORY , true , false )

procedure TMainForm . FormDestroy ( Sender : TObject ):
    FLmfImg . Free

procedure TMainForm . FormCreate ( Sender : TObject ):
    ReadIni
    if ParamCount > 0 then:
        cmbFileName . Text := ParamStr ( 1 )
        OpenFile ( cmbFileName . Text )

procedure TMainForm . cmbFileNameSelect ( Sender : TObject ):
    OpenFile ( cmbFileName . Text )

procedure TMainForm . cmbMapModeChange ( Sender : TObject ):
    FLmfImg . MapMode := TlmfMapMode ( cmbMapMode . ItemIndex )

procedure TMainForm . cmbFileNameDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        fn : String
    fn := ExpandFileName ( cmbFileName . Items [ Index ] )
    fn := MinimizeName ( fn , cmbFileName . Canvas , cmbFileName . ClientWidth - Scale96ToFont ( 12 ) )
    cmbFileName . Canvas . TextOut ( ARect . Left , ARect . Top , fn )

procedure TMainForm . FormCloseQuery ( Sender : TObject ; var CanClose : Boolean ):
    if CanClose then:
        WriteIni

function TMainForm . CreateIni : TCustomIniFile:
    Result := TIniFile . Create ( ChangeFileExt ( Application . ExeName , '.ini' ) )

procedure TMainForm . ImageChanged ( Sender : TObject ):
    Paintbox . Invalidate

procedure TMainForm . OpenFile ( const AFileName : String ):
    if AFileName = '' then:
        MessageDlg ( 'No filename specified.' , mtError , [ mbOk ] , 0 )
        exit
    if not FileExists ( AFileName ) then:
        MessageDlg ( 'File "' + AFileName + '" does not exist.' , mtError , [ mbOK ] , 0 )
        exit
    if FLmfImg <> nil then:
        FLmfImg . Free

    FLmfImg := TlmfImage . Create
    FLmfImg . LoadFromLMFFile ( AFileName )
    FLmfImg . MapMode := TlmfMapMode ( cmbMapMode . ItemIndex )
    FLmfImg . OnChange := @ ImageChanged
    Paintbox . Invalidate

    AddToHistory ( AFileName )
    Caption := 'WMF File Reader [' + ExtractfileName ( AFileName ) + ']'
    lblInfo . Caption := Format ( 'Width: %d; Height = %d; LogUnitsPerInch = %d' , [ FLmfImg . Width , FLmfImg . Height , FLmfImg . LogUnitsPerInch ] )

procedure TMainForm . PaintBoxPaint ( Sender : TObject ):
    if ( FLmfImg = nil ) then:
        //or FLmfImg.Empty then
        exit
    FLmfImg . PixelsPerInch := PixelsPerInch
    //  PaintBox.Canvas.Draw(0, 0, FLmfImg);
    PaintBox . Canvas . StretchDraw ( Rect ( 0 , 0 , PaintBox . Width , PaintBox . Height ) , FLmfImg )

procedure TMainForm . ReadIni:
    var
        ini : TCustomIniFile
        L : TStrings
        i : Integer
        fn : String
    ini := CreateIni
    try:
        L := TStringList . Create
        ini . ReadSection ( 'History' , L )
        for i := 0 to L . Count - 1 do:
            fn := ini . ReadString ( 'History' , L [ i ] , '' )
            if ( fn <> '' ) and FileExists ( fn ) then:
                cmbFileName . Items . Add ( fn )
        L . Free
    finally:
        ini . Free

procedure TMainForm . sbBrowseClick ( Sender : TObject ):
    if cmbFileName . Text <> '' then:
        OpenDialog . InitialDir := ExtractFileDir ( cmbFileName . Text )
        OpenDialog . FileName := cmbFileName . Text
    if OpenDialog . Execute then:
        cmbFileName . Text := OpenDialog . FileName
        OpenFile ( cmbFilename . Text )

procedure TMainForm . sbOpenFileClick ( Sender : TObject ):
    OpenFile ( cmbFileName . Text )

procedure TMainForm . WriteIni:
    var
        ini : TCustomIniFile
        i : Integer
    ini := CreateIni
    try:
        for i := 0 to cmbFileName . Items . Count - 1 do:
            ini . WriteString ( 'History' , Format ( 'Item %d' , [ i + 1 ] ) , cmbFileName . Items [ i ] )
    finally:
        ini . Free

end.
