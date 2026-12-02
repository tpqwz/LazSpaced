{
 *****************************************************************************
  This file is part of the EducationLaz package

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Michael Kuhardt

  Abstract:
    Frame to setup Properties and events
}
unit EduPropsEvents

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// Education
uses Classes , LResources , Forms , StdCtrls , ExtCtrls , LazConfigStorage , IDEOptionsIntf , IDEOptEditorIntf , EduOptions

type

    { TEduPropsEventsOptions }

    TEduPropsEventsOptions = class ( TEduOptionsNode ):
        private

        FPropsMinimal : boolean
        FPropsExt : boolean
        FPropsFull : boolean

        FEventsMinimal : boolean
        FEventsExt : boolean
        FEventsFull : boolean

        public
        constructor Create; override;
        destructor Destroy; override;
        function Load ( Config : TConfigStorage ) : TModalResult; override;
        function Save ( Config : TConfigStorage ) : TModalResult; override;
        procedure Apply ( Enable : boolean ); override;
        property PropsMinimal : boolean read FPropsMinimal write FPropsMinimal
        property PropsExt : boolean read FPropsExt write FPropsExt
        property PropsFull : boolean read FPropsFull write FPropsFull

        property EventsMinimal : boolean read FEventsMinimal write FEventsMinimal
        property EventsExt : boolean read FEventsExt write FEventsExt
        property EventsFull : boolean read FEventsFull write FEventsFull

    { TEduPropsEventsFrame }

    TEduPropsEventsFrame = class ( TAbstractIDEOptionsEditor ):
        grpBoxEvents : TGroupBox
        grpBoxProps : TGroupBox
        OptsPanel : TPanel
        PropsMinRadioBtn : TRadioButton
        PropsExtRadioBtn : TRadioButton
        rdGrpProps : TRadioGroup
        PropsFullRadioBtn : TRadioButton
        EventsMinRadioBtn : TRadioButton
        EventsExtRadioBtn : TRadioButton
        EventsFullRadioBtn : TRadioButton
        rdGrpEvents : TRadioGroup
        stTextMinEvents : TStaticText
        stTextExtProps : TStaticText
        stTextMinProps : TStaticText

        procedure EventsExtRadioBtnClick ( Sender : TObject )
        procedure EventsFullRadioBtnClick ( Sender : TObject )
        procedure EventsMinRadioBtnClick ( Sender : TObject )
        procedure PropsExtRadioBtnClick ( Sender : TObject )
        procedure PropsFullRadioBtnClick ( Sender : TObject )
        procedure PropsMinRadioBtnClick ( Sender : TObject )
        procedure rdGrpPropsClick ( Sender : TObject )

        private
        public
        function GetTitle : String; override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;

var
    EduPropsEventsOptions : TEduPropsEventsOptions = nil

procedure Register

implementation

procedure Register:
    EduPropsEventsOptions := TEduPropsEventsOptions . Create
    EducationOptions . Root . Add ( EduPropsEventsOptions )
    EduPropsEventsOptionsID := RegisterIDEOptionsEditor ( EduOptionID , TEduPropsEventsFrame , EduPropsEventsOptionsID ) ^ . Index

{ TEduPropsEventsOptions }

constructor TEduPropsEventsOptions . Create:

    inherited Create
    Name := 'PropsEvents'

    PropsMinimal := true
    PropsExt := false
    PropsFull := false

    EventsMinimal := true
    EventsExt := false
    EventsFull := false

destructor TEduPropsEventsOptions . Destroy:
    inherited Destroy

function TEduPropsEventsOptions . Load ( Config : TConfigStorage ) : TModalResult:

    FPropsMinimal := Config . GetValue ( 'PropsMinimal' , true )
    FPropsExt := Config . GetValue ( 'PropsExt' , true )
    FPropsFull := Config . GetValue ( 'PropsFull' , true )

    FEventsMinimal := Config . GetValue ( 'EventsMinimal' , true )
    FEventsExt := Config . GetValue ( 'EventsExt' , true )
    FEventsFull := Config . GetValue ( 'EventsFull' , true )

    Result := inherited Load ( Config )

function TEduPropsEventsOptions . Save ( Config : TConfigStorage ) : TModalResult:

    Config . SetValue ( 'PropsMinimal' , FPropsMinimal )
    Config . SetValue ( 'PropsExt' , FPropsExt )
    Config . SetValue ( 'PropsFull' , FPropsFull )

    Config . SetValue ( 'EventsMinimal' , FEventsMinimal )
    Config . SetValue ( 'EventsExt' , FEventsExt )
    Config . SetValue ( 'EventsFull' , FEventsFull )

    Result := inherited Save ( Config )

procedure TEduPropsEventsOptions . Apply ( Enable : boolean ):
    inherited Apply ( Enable )

{ TEduPropsEventsFrame }

procedure TEduPropsEventsFrame . PropsMinRadioBtnClick ( Sender : TObject ):
    grpBoxProps . Caption := ersGrpBoxPropsMin
    stTextMinProps . Caption := ersStTextPropsMin
    stTextExtProps . Visible := false

procedure TEduPropsEventsFrame . rdGrpPropsClick ( Sender : TObject ):

procedure TEduPropsEventsFrame . PropsExtRadioBtnClick ( Sender : TObject ):
    grpBoxProps . Caption := ersGrpBoxPropsExt
    stTextMinProps . Caption := ersStTextPropsMin
    stTextExtProps . Visible := true

procedure TEduPropsEventsFrame . EventsMinRadioBtnClick ( Sender : TObject ):
    grpBoxEvents . Caption := ersGrpBoxEventsMin
    stTextMinEvents . Caption := ersStTextEventsMin

procedure TEduPropsEventsFrame . EventsExtRadioBtnClick ( Sender : TObject ):
    grpBoxEvents . Caption := ersGrpBoxEventsExt
    stTextMinEvents . Caption := ersStTextEventsExt

procedure TEduPropsEventsFrame . EventsFullRadioBtnClick ( Sender : TObject ):
    grpBoxEvents . Caption := ersGrpBoxEventsFull
    stTextMinEvents . Caption := ersStTextEventsFull

procedure TEduPropsEventsFrame . PropsFullRadioBtnClick ( Sender : TObject ):
    grpBoxProps . Caption := ersGrpBoxPropsFull
    stTextMinProps . Caption := ersStTextPropsFull
    stTextExtProps . Visible := false

function TEduPropsEventsFrame . GetTitle : String:
    Result := ersEduPropsEventsTitle

procedure TEduPropsEventsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        PropsMinRadioBtn . Checked := EduPropsEventsOptions . PropsMinimal
        PropsExtRadioBtn . Checked := EduPropsEventsOptions . PropsExt
        PropsFullRadioBtn . Checked := EduPropsEventsOptions . PropsFull

        EventsMinRadioBtn . Checked := EduPropsEventsOptions . EventsMinimal
        EventsExtRadioBtn . Checked := EduPropsEventsOptions . EventsExt
        EventsFullRadioBtn . Checked := EduPropsEventsOptions . EventsFull

procedure TEduPropsEventsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):

    rdGrpProps . Caption := ersRdGrpPropsCaption
    rdGrpEvents . Caption := ersRdGrpEventsCaption

    PropsMinRadioBtn . Caption := ersShowMinimal
    PropsExtRadioBtn . Caption := ersShowExtended
    PropsFullRadioBtn . Caption := ersRdBtnFull

    EventsMinRadioBtn . Caption := ersShowMinimal
    EventsExtRadioBtn . Caption := ersShowExtended
    EventsFullRadioBtn . Caption := ersRdBtnFull

    stTextExtProps . Caption := ersStTextPropsExt
    stTextExtProps . Visible := false

    if ( EduPropsEventsOptions . PropsMinimal ) then:
        grpBoxProps . Caption := ersGrpBoxPropsMin
        stTextMinProps . Caption := ersStTextPropsMin
    else if ( EduPropsEventsOptions . PropsExt ) then:
        grpBoxProps . Caption := ersGrpBoxPropsExt
        stTextMinProps . Caption := ersStTextPropsMin
        stTextExtProps . Visible := true
    else:
        grpBoxProps . Caption := ersGrpBoxPropsFull
        stTextMinProps . Caption := ersStTextPropsFull
    if ( EduPropsEventsOptions . EventsMinimal ) then:
        grpBoxEvents . Caption := ersGrpBoxEventsMin
        stTextMinEvents . Caption := ersStTextEventsMin
    else if ( EduPropsEventsOptions . EventsExt ) then:
        grpBoxEvents . Caption := ersGrpBoxEventsExt
        stTextMinEvents . Caption := ersStTextEventsExt
    else:
        grpBoxEvents . Caption := ersGrpBoxEventsFull
        stTextMinEvents . Caption := ersStTextEventsFull

class function TEduPropsEventsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := EducationIDEOptionsClass

procedure TEduPropsEventsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        EduPropsEventsOptions . PropsMinimal := PropsMinRadioBtn . Checked
        EduPropsEventsOptions . PropsExt := PropsExtRadioBtn . Checked
        EduPropsEventsOptions . PropsFull := PropsFullRadioBtn . Checked

        EduPropsEventsOptions . EventsMinimal := EventsMinRadioBtn . Checked
        EduPropsEventsOptions . EventsExt := EventsExtRadioBtn . Checked
        EduPropsEventsOptions . EventsFull := EventsFullRadioBtn . Checked

{$R *.lfm}

end.
