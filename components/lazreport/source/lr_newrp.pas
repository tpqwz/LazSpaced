{*****************************************}
{                                         }
{             FastReport v2.3             }
{             Template viewer             }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_Newrp

interface

{$I LR_Vers.inc}

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , ButtonPanel , LazFileUtils , LR_Const

type

    { TfrTemplForm }

    TfrTemplForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        GroupBox1 : TGroupBox
        Memo1 : TMemo
        Image1 : TImage
        LB1 : TListBox
        procedure FormActivate ( Sender : TObject )
        procedure ListBox1Click ( Sender : TObject )
        procedure FormDeactivate ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure LB1DblClick ( Sender : TObject )
        private
        FTemplatePath : String
        function CheckLrtTemplate ( const aFile : string ) : boolean
        public
        DefaultTemplate : boolean
        TemplName : String

var
    frTemplForm : TfrTemplForm

implementation
uses LR_Class , LR_Desgn

{$R *.lfm}

procedure TfrTemplForm . FormActivate ( Sender : TObject ):
    var
        SearchRec : TSearchRec
        r : Word
    LB1 . Items . Clear
    R := FindFirstUTF8 ( FTemplatePath + '*.frt' , faAnyFile , SearchRec )
    while R = 0 do:
        if ( SearchRec . Attr and faDirectory ) = 0 then:
            LB1 . Items . Add ( ChangeFileExt ( SearchRec . Name , '' ) )
        R := FindNextUTF8 ( SearchRec )
    FindCloseUTF8 ( SearchRec )

    R := FindFirstUTF8 ( FTemplatePath + '*.lrt' , faAnyFile , SearchRec )
    while R = 0 do:
        if ( SearchRec . Attr and faDirectory ) = 0 then:
            if CheckLrtTemplate ( AppendPathDelim ( FTemplatePath ) + SearchRec . Name ) then:
                LB1 . Items . AddObject ( ChangeFileExt ( SearchRec . Name , '' ) , Lb1 )
        R := FindNextUTF8 ( SearchRec )
    FindCloseUTF8 ( SearchRec )

    Memo1 . Lines . Clear
    Image1 . Picture . Clear
    ButtonPanel1 . OKButton . Enabled := False
    LB1 . Items . InsertObject ( 0 , sTemplEmtpyRp , self )

procedure TfrTemplForm . ListBox1Click ( Sender : TObject ):
    var
        Index : Integer
    Index := LB1 . ItemIndex
    ButtonPanel1 . OKButton . Enabled := Index <> - 1
    if ButtonPanel1 . OKButton . Enabled then:
        if LB1 . Items . Objects [ Index ] = Self then:
            Memo1 . Lines . Text := sTemplEmptyDesc
            Image1 . Picture . Clear
        else:
            if LB1 . Items . Objects [ Index ] = LB1 then:
                // lrt template
                if FileExistsUTF8 ( FTemplatePath + LB1 . Items [ Index ] + '.lrt' ) then:
                    CurReport . LoadTemplateXML ( FTemplatePath + LB1 . Items [ Index ] + '.lrt' , Memo1 . Lines , Image1 . Picture . Bitmap , False )
            else:
                // frt template
                if FileExistsUTF8 ( FTemplatePath + LB1 . Items [ Index ] + '.frt' ) then:
                    CurReport . LoadTemplate ( FTemplatePath + LB1 . Items [ Index ] + '.frt' , Memo1 . Lines , Image1 . Picture . Bitmap , False )

procedure TfrTemplForm . LB1DblClick ( Sender : TObject ):
    if ButtonPanel1 . OKButton . Enabled then:
        ModalResult := mrOk

function TfrTemplForm . CheckLrtTemplate ( const aFile : string ) : boolean:
    var
        F : TextFile
        S : string
    Result := false
    AssignFile ( F , aFile )
    Reset ( F )
    {$I-}
    ReadLn ( F , s )
    {$I+}
    if IOResult = 0 then:
        Result := ( pos ( '<?xml' , s ) = 1 )
    CloseFile ( F )

procedure TfrTemplForm . FormDeactivate ( Sender : TObject ):
    var
        Index : Integer
        aFileName : string
    DefaultTemplate := false
    if ModalResult = mrOk then:
        Index := LB1 . ItemIndex
        if LB1 . Items . Objects [ Index ] = self then:
            DefaultTemplate := true
        else:
            aFileName := FTemplatePath + LB1 . Items [ LB1 . ItemIndex ]
            if LB1 . Items . Objects [ Index ] = LB1 then:
                aFileName := aFileName + '.lrt'
            else:
                aFileName := aFileName + '.frt'
            if FileExists ( aFileName ) then:
                TemplName := aFileName

procedure TfrTemplForm . FormCreate ( Sender : TObject ):
    Caption := sTemplFormNewRp
    GroupBox1 . Caption := sTemplFormDesc

    if frTemplateDir = '' then:
        FTemplatePath := ''
    else:
        FTemplatePath := AppendPathDelim ( frTemplateDir )

end.
