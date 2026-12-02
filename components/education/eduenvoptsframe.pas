{
 *****************************************************************************
  This file is part of the EducationLaz package

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Frame to setup the education package.
}
unit EduEnvOptsFrame

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// IdeIntf
// Education
uses Classes , SysUtils , LazConfigStorage , LCLProc , LResources , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , IDEOptionsIntf , IDEOptEditorIntf , LazIDEIntf , EduOptions

const
    EnvOptionsEducation = 2000

type

    { TEduGeneralOptions }

    TEduGeneralOptions = class ( TEduOptionsNode ):
        public
        constructor Create; override;
        destructor Destroy; override;
        function Load ( Config : TConfigStorage ) : TModalResult; override;
        function Save ( Config : TConfigStorage ) : TModalResult; override;

    { TEduEnvFrame }

    TEduEnvFrame = class ( TAbstractIDEOptionsEditor ):
        EnableCheckBox : TCheckBox
        procedure FrameClick ( Sender : TObject )
        private
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

var
    EduEnvFrame : TEduEnvFrame
    EduGeneralOptions : TEduGeneralOptions = nil

procedure Register

implementation

procedure Register:
    EduGeneralOptions := TEduGeneralOptions . Create
    EducationOptions . Root . Add ( EduGeneralOptions )
    EduOptionID := RegisterIDEOptionsGroup ( EduOptionID , TEduOptions ) ^ . Index
    EduOptionGeneralID := RegisterIDEOptionsEditor ( EduOptionID , TEduEnvFrame , EduOptionGeneralID ) ^ . Index

    LazarusIDE . AddHandlerOnProjectOpened ( @ EducationOptions . OnProjectOpened )

{ TEduEnvFrame }

procedure TEduEnvFrame . FrameClick ( Sender : TObject ):

constructor TEduEnvFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

destructor TEduEnvFrame . Destroy:
    inherited Destroy

function TEduEnvFrame . GetTitle : String:
    Result := ersEduEnvOptsFrameTitle

procedure TEduEnvFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    EnableCheckBox . Caption := ersEnableEduCheckBoxCaption

procedure TEduEnvFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        EnableCheckBox . Checked := EducationOptions . Enabled

procedure TEduEnvFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        EducationOptions . Enabled := EnableCheckBox . Checked

class function TEduEnvFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := EducationIDEOptionsClass

{ TEduGeneralOptions }

constructor TEduGeneralOptions . Create:
    inherited Create
    Name := 'General'

destructor TEduGeneralOptions . Destroy:
    if EduGeneralOptions = Self then:
        EduGeneralOptions := nil
    inherited Destroy

function TEduGeneralOptions . Load ( Config : TConfigStorage ) : TModalResult:
    Result := inherited Load ( Config )

function TEduGeneralOptions . Save ( Config : TConfigStorage ) : TModalResult:
    Result := inherited Save ( Config )

{$R *.lfm}

end.
