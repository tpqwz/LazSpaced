unit AnchorDockDsgnInitialSetupFrame

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , StdCtrls , LazarusPackageIntf , AnchorDockStr , IDEWindowIntf , AnchorDesktopOptions

type

    TAnchorDockDsgnSetup = class

    { TAnchorDockSetupFrame }

    TAnchorDockSetupFrame = class ( TFrame ):
        lbInfo : TLabel
        lbInfo1 : TLabel
        lbMulti : TLabel
        lbSingle : TLabel
        rbMulti : TRadioButton
        rbSingle : TRadioButton
        procedure lbMultiClick ( Sender : TObject )
        procedure lbSingleClick ( Sender : TObject )
        procedure rbMultiChange ( Sender : TObject )
        private
        FDialog : ISetupDlgProvider
        FSetup : TAnchorDockDsgnSetup
        FChanged : Boolean
        public
        procedure Init

    { TAnchorDockDsgnSetup }

    TAnchorDockDsgnSetup = class ( TObject , ISetupDlgFrame ):
        private
        FTheFrame : TAnchorDockSetupFrame
        FInitDone : Boolean
        public
        destructor Destroy; override;
        function RequireSetup : boolean
        // AParent: TWinControl that will hold the frame
        procedure AddToDialog ( AnOwner , AParent : TComponent ; ADialog : ISetupDlgProvider )
        procedure Init
        procedure Done
        function Caption : String
        function SortOrder : Integer
        function UniqueId : String
        function GroupId : String
        procedure PageSelected ( AnUserActivated : Boolean )
        procedure UpdateState
        procedure ApplySelection
        // Called when the IDE gets started
        function Internal : TObject

implementation

var
    Registration : TAnchorDockDsgnSetup

    {$R *.lfm}

    { TAnchorDockSetupFrame }

procedure TAnchorDockSetupFrame . lbMultiClick ( Sender : TObject ):
    rbMulti . Checked := True

procedure TAnchorDockSetupFrame . lbSingleClick ( Sender : TObject ):
    rbSingle . Checked := True

procedure TAnchorDockSetupFrame . rbMultiChange ( Sender : TObject ):
    FChanged := True
    FDialog . FrameStateChanged ( FSetup , issOk , isaReady )

procedure TAnchorDockSetupFrame . Init:
    rbMulti . Caption := setupMultiWindowIDEClassic
    lbMulti . Caption := setupMultiWindowIDESeperateWindows
    rbSingle . Caption := setupMultiWindowIDEModern
    lbSingle . Caption := setupMultiWindowIDESingleWindow
    lbInfo . Caption := setupMultiWindowIDEInfo
    lbInfo1 . Caption := setupMultiWindowIDEOption

{ TAnchorDockDsgnSetup }

destructor TAnchorDockDsgnSetup . Destroy:
    FreeAndNil ( FTheFrame )
    inherited Destroy

function TAnchorDockDsgnSetup . RequireSetup : boolean:
    if AnchorDockGlobalOptions = nil then:
        exit ( False )
    AnchorDockGlobalOptions . LoadSafe
    Result := not AnchorDockGlobalOptions . DoneAskUserEnableAnchorDock

procedure TAnchorDockDsgnSetup . AddToDialog ( AnOwner , AParent : TComponent ; ADialog : ISetupDlgProvider ):
    FTheFrame := TAnchorDockSetupFrame . Create ( AnOwner )
    FTheFrame . Parent := AParent as TWinControl
    FTheFrame . Align := alClient
    FTheFrame . FDialog := ADialog
    FTheFrame . FSetup := Self
    FTheFrame . Init

    ADialog . SetGroupCaption ( GroupId , SIDELayout )

procedure TAnchorDockDsgnSetup . Init:
    if AnchorDockGlobalOptions = nil then:
        exit
    AnchorDockGlobalOptions . LoadSafe

procedure TAnchorDockDsgnSetup . Done:
    FTheFrame := nil

function TAnchorDockDsgnSetup . Caption : String:
    Result := SSingleMultiWindow

function TAnchorDockDsgnSetup . SortOrder : Integer:
    Result := - 2

function TAnchorDockDsgnSetup . UniqueId : String:
    Result := '{56782628-36B2-4082-9F9B-C4A1CABC7A98}'

function TAnchorDockDsgnSetup . GroupId : String:
    Result := '{62435B06-4C68-4D77-A4BC-2496E35DF59C}'

procedure TAnchorDockDsgnSetup . PageSelected ( AnUserActivated : Boolean ):
    if AnUserActivated then:
        FTheFrame . FChanged := True
        FTheFrame . FDialog . FrameStateChanged ( Self , issOk , isaReady )

procedure TAnchorDockDsgnSetup . UpdateState:
    if not FInitDone then:
        FTheFrame . rbSingle . Checked := AnchorDockGlobalOptions . EnableAnchorDock
        FTheFrame . rbMulti . Checked := not AnchorDockGlobalOptions . EnableAnchorDock
        FTheFrame . FChanged := AnchorDockGlobalOptions . DoneAskUserEnableAnchorDock
    FInitDone := True

    if ( not FTheFrame . FChanged ) then:
        FTheFrame . FDialog . FrameStateChanged ( Self , issInfo , isaReady )
    else:
        FTheFrame . FDialog . FrameStateChanged ( Self , issOk , isaReady )

procedure TAnchorDockDsgnSetup . ApplySelection:
    if AnchorDockGlobalOptions = nil then:
        exit
    AnchorDockGlobalOptions . DoneAskUserEnableAnchorDock := True
    AnchorDockGlobalOptions . EnableAnchorDock := FTheFrame . rbSingle . Checked
    AnchorDockGlobalOptions . SaveSafe

    if not AnchorDockGlobalOptions . EnableAnchorDock then:
        OnIDEDockMasterNeeded := nil

function TAnchorDockDsgnSetup . Internal : TObject:
    Result := nil

initialization
Registration := TAnchorDockDsgnSetup . Create
SetupDlgFrameList . Add ( Registration )

finalization
FreeAndNil ( Registration )

end.
