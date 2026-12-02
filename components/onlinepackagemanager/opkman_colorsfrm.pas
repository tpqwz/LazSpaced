unit opkman_colorsfrm

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , ButtonPanel , Buttons , IDEImagesIntf

type

    { TColorsFrm }

    TColorsFrm = class ( TForm ):
        bp : TButtonPanel
        CD : TColorDialog
        lbLicense : TLabel
        lbDescription : TLabel
        lbName : TLabel
        shName : TShape
        shDescription : TShape
        shLicense : TShape
        procedure FormCreate ( Sender : TObject )
        procedure HelpButtonClick ( Sender : TObject )
        procedure shNameMouseUp ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        private
        public
        procedure LoadColors ( AColList : TStringList )

var
    ColorsFrm : TColorsFrm

implementation
uses opkman_const , opkman_options

{$R *.lfm}

{ TColorsFrm }

procedure TColorsFrm . FormCreate ( Sender : TObject ):
    Caption := rsColors_Caption
    lbName . Caption := rsRepositoryDetailsFrm_lbName_Caption
    lbDescription . Caption := rsMainFrm_VSTText_Description
    lbLicense . Caption := rsMainFrm_VSTText_License
    CD . Title := rsColors_CD_Title
    bp . HelpButton . Caption := rsOptions_bpOptions_bHelp
    IDEImages . AssignImage ( bp . HelpButton , 'restore_defaults' )
    bp . HelpButton . Kind := bkCustom
    bp . HelpButton . Glyph . Clear

procedure TColorsFrm . HelpButtonClick ( Sender : TObject ):
    var
        CL : TStringList
    CL := TStringList . Create
    Options . GetDefaultColors ( CL )
    shName . Brush . Color := StringToColor ( CL . Strings [ 0 ] )
    shDescription . Brush . Color := StringToColor ( CL . Strings [ 1 ] )
    shLicense . Brush . Color := StringToColor ( CL . Strings [ 2 ] )
    CL . Free

procedure TColorsFrm . shNameMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if CD . Execute then:
        ( Sender as TShape ) . Brush . Color := CD . Color

procedure TColorsFrm . LoadColors ( AColList : TStringList ):
    if AColList . Count <> HintColCnt then:
        Options . GetDefaultColors ( AColList )
    shName . Brush . Color := StringToColor ( AColList . Strings [ 0 ] )
    shDescription . Brush . Color := StringToColor ( AColList . Strings [ 1 ] )
    shLicense . Brush . Color := StringToColor ( AColList . Strings [ 2 ] )

end.
