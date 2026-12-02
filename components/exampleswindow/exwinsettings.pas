unit ExWinSettings
{
 **********************************************************************
  This file is part of a Lazarus Package, Examples Window.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 **********************************************************************

This unit makes a frame that is poked into Lazarus's Options Tree. At present
all it gets back is the user's preference as to where the Example Projects
working space is. Easily extended.  David Bannon, Feb 2022

}

{$mode ObjFPC}
{$H+}

interface

// LazUtils
// LCL
// BuildIntf
// IdeIntf
//
uses Classes , SysUtils , LazConfigStorage , LazFileUtils , LazLoggerBase , Controls , StdCtrls , EditBtn , Dialogs , IDEOptionsIntf , baseIDEIntf , LazIDEIntf , IDEOptEditorIntf , UConst

{ TExWinSettings }

// -------- The Options Group ID, and, perhaps, a place in the Tree View -------

type
    // needed by options group.
    TExWinSettings = class ( TAbstractIDEEnvironmentOptions ):
        private

        public
        constructor Create ( const {%H-} pbReadRegFile : boolean )
        destructor Destroy; override;
        class function GetGroupCaption : String; override;
        class function GetInstance : TAbstractIDEOptions; override;
        procedure DoAfterWrite ( {%H-} Restore : boolean ); override;

    // ------ This is the Frame displayed when user clicks the Tree View note ------
type
    { TExWinSettingsFrame }
    TExWinSettingsFrame = class ( TAbstractIDEOptionsEditor ):
        ButtonDefault : TButton
        DirectoryEdit1 : TDirectoryEdit
        Label1 : TLabel
        procedure ButtonDefaultClick ( Sender : TObject )

        private
        DefaultExamplesHome : string

        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure RestoreSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;

var
    ExWindowOptionsGroup : integer
    ExWinOptionsFrameID : integer

implementation

{$R *.lfm}

{ TExWinSettings }

constructor TExWinSettings . Create ( const pbReadRegFile : boolean ):
    // inherited Create;

destructor TExWinSettings . Destroy:
    inherited Destroy

class function TExWinSettings . GetGroupCaption : String:
    Result := rsExampleProjects

class function TExWinSettings . GetInstance : TAbstractIDEOptions:
    //result := TAbstractIDEOptions(self);    // Nope, it does not like that !
    result := nil

procedure TExWinSettings . DoAfterWrite ( Restore : boolean ):
    inherited DoAfterWrite ( Restore )

{ TExWinSettingsFrame }

procedure TExWinSettingsFrame . ButtonDefaultClick ( Sender : TObject ):
    DirectoryEdit1 . Text := DefaultExamplesHome

constructor TExWinSettingsFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    DefaultExamplesHome := AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) + AppendPathDelim ( cExamplesDir )

destructor TExWinSettingsFrame . Destroy:
    inherited Destroy

function TExWinSettingsFrame . GetTitle : String:
    Result := rsGeneral

procedure TExWinSettingsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        Config : TConfigStorage
    try:
        Config := GetIDEConfigStorage ( cConfigFileName , true )
        try:
            DirectoryEdit1 . Text := Config . GetValue ( 'Examples/Directory' , DefaultExamplesHome )

        finally:
            Config . Free
    except:
        on E : Exception do:
            DebugLn ( 'TExWinSettingsFrame.ReadSettings Loading ' + cConfigFileName + ' failed: ' + E . Message )

// Maybe the initial settings before we have a config file ?  Labels and Captions.
procedure TExWinSettingsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    Label1 . Caption := rsDirWhereExamplesGo
    ButtonDefault . Caption := rsDefault

class function TExWinSettingsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := nil

// Gets called whenever user opens Options tree.
procedure TExWinSettingsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        Config : TConfigStorage
    try:
        Config := GetIDEConfigStorage ( cConfigFileName , false )
        try:
            Config . SetDeleteValue ( 'Examples/Directory' , DirectoryEdit1 . Text , DefaultExamplesHome )
        finally:
            Config . Free
    except:
        on E : Exception do:
            DebugLn ( 'TExWinSettingsFrame.ReadSettings Saving ' + cConfigFileName + ' failed: ' + E . Message )

procedure TExWinSettingsFrame . RestoreSettings ( AOptions : TAbstractIDEOptions ):
    inherited RestoreSettings ( AOptions )

initialization
ExWindowOptionsGroup := GetFreeIDEOptionsGroupIndex ( GroupEditor )
RegisterIDEOptionsGroup ( ExWindowOptionsGroup , TExWinSettings , False )
// F cos I get Index from above line. I think.

end.
