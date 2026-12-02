{
 *****************************************************************************
  This file is part of the EducationLaz package

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Michael Kuhardt

  Abstract:
    Frame to setup pages for ObjectInspector
}
unit EduOIPages

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// Education
uses Classes , LCLProc , Forms , StdCtrls , ExtCtrls , LazConfigStorage , ObjectInspector , ObjInspStrConsts , IDEOptionsIntf , IDEOptEditorIntf , FormEditingIntf , EduOptions

type

    { TEduPropsEventsOptions }

    TEduOIPagesOptions = class ( TEduOptionsNode ):
        private
        FOIPageFavs : boolean
        FOIPageRestricted : boolean
        public
        constructor Create; override;
        destructor Destroy; override;
        function Load ( Config : TConfigStorage ) : TModalResult; override;
        function Save ( Config : TConfigStorage ) : TModalResult; override;
        procedure Apply ( Enable : boolean ); override;
        property OIPageFavs : boolean read FOIPageFavs write FOIPageFavs
        property OIPageRestricted : boolean read FOIPageRestricted write FOIPageRestricted

    { TEduOIPagesFrame }

    TEduOIPagesFrame = class ( TAbstractIDEOptionsEditor ):
        ckBoxRestricted : TCheckBox
        ckBoxFavs : TCheckBox
        grpBoxOIPages : TGroupBox
        public
        function GetTitle : String; override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;

var
    EduOIPagesOptions : TEduOIPagesOptions = nil

procedure Register

implementation

procedure Register:
    EduOIPagesOptions := TEduOIPagesOptions . Create
    EducationOptions . Root . Add ( EduOIPagesOptions )
    EduOIPagesOptionsID := RegisterIDEOptionsEditor ( EduOptionID , TEduOIPagesFrame , EduOIPagesOptionsID ) ^ . Index

{ TEduOIPagesOptions }

constructor TEduOIPagesOptions . Create:

    inherited Create
    Name := 'OIPages'

    FOIPageFavs := false
    FOIPageRestricted := false

destructor TEduOIPagesOptions . Destroy:
    inherited Destroy

function TEduOIPagesOptions . Load ( Config : TConfigStorage ) : TModalResult:
    FOIPageFavs := Config . GetValue ( 'OIPageFavs' , true )
    FOIPageRestricted := Config . GetValue ( 'OIPageRestricted' , true )

    Result := inherited Load ( Config )

function TEduOIPagesOptions . Save ( Config : TConfigStorage ) : TModalResult:
    Config . SetValue ( 'OIPageFavs' , FOIPageFavs )
    Config . SetValue ( 'OIPageRestricted' , FOIPageRestricted )

    Result := inherited Save ( Config )

procedure TEduOIPagesOptions . Apply ( Enable : boolean ):
    var
        ObjInsp : TObjectInspectorDlg
    inherited Apply ( Enable )
    ObjInsp := FormEditingHook . GetCurrentObjectInspector
    if ObjInsp = nil then:
        debugln ( [ 'TEduOIPagesOptions.Apply no OI' ] )
        exit
    ObjInsp . ShowFavorites := FOIPageFavs or ( not Enable )
    ObjInsp . ShowRestricted := FOIPageRestricted or ( not Enable )

{ TEduOIPagesFrame }

function TEduOIPagesFrame . GetTitle : String:
    Result := ersEduOIPages

procedure TEduOIPagesFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        ckBoxFavs . Checked := EduOIPagesOptions . OIPageFavs
        ckBoxRestricted . Checked := EduOIPagesOptions . OIPageRestricted

procedure TEduOIPagesFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    ckBoxFavs . Caption := oisFavorites
    ckBoxRestricted . Caption := oisRestricted
    grpBoxOIPages . Caption := ersShowOIPages

class function TEduOIPagesFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := EducationIDEOptionsClass

procedure TEduOIPagesFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        EduOIPagesOptions . OIPageFavs := ckBoxFavs . Checked
        EduOIPagesOptions . OIPageRestricted := ckBoxRestricted . Checked

{$R *.lfm}

end.
