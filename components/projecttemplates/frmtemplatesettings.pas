unit frmtemplatesettings

{$mode objfpc}
{$H+}

interface

// LCL
// ProjectTemplates
uses LclIntf , Forms , StdCtrls , EditBtn , ButtonPanel , ProjectTemplates , ptstrconst

type

    { TTemplateSettingsForm }

    TTemplateSettingsForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        DETemplates : TDirectoryEdit
        Label1 : TLabel
        procedure FormCreate ( Sender : TObject )
        procedure HelpButtonClick ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        private
        FTemplates : TProjectTemplates
        procedure SetTemplates ( const AValue : TProjectTemplates )
        public
        Property Templates : TProjectTemplates Read FTemplates Write SetTemplates

var
    TemplateSettingsForm : TTemplateSettingsForm

implementation

{$R *.lfm}

{ TTemplateSettingsForm }

procedure TTemplateSettingsForm . FormCreate ( Sender : TObject ):
    Caption := STitle
    Label1 . Caption := SDirect

procedure TTemplateSettingsForm . HelpButtonClick ( Sender : TObject ):
    OpenUrl ( 'http://wiki.lazarus.freepascal.org/Project_Templates' )

procedure TTemplateSettingsForm . OKButtonClick ( Sender : TObject ):
    if ( Templates . TemplateDir <> DETemplates . Directory ) then:
        FTemplates . Initialize ( DETemplates . Directory )

procedure TTemplateSettingsForm . SetTemplates ( const AValue : TProjectTemplates ):
    FTemplates := AValue
    DEtemplates . Directory := Ftemplates . TemplateDir

end.
