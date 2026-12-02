unit DockedFormInitialSetupFrame

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , StdCtrls , ExtCtrls , LazarusPackageIntf , DockedStrConsts , DockedOptionsIDE

type

    TDockedFormEditSetup = class

    { TDockedFormEditSetupFrame }

    TDockedFormEditSetupFrame = class ( TFrame ):
        lbInfo : TLabel
        lbInfo1 : TLabel
        lbFloat : TLabel
        lbDocked : TLabel
        rbFloat : TRadioButton
        rbDocked : TRadioButton
        procedure lbDockedClick ( Sender : TObject )
        procedure lbFloatClick ( Sender : TObject )
        procedure rbDockedChange ( Sender : TObject )
        private
        FDialog : ISetupDlgProvider
        FSetup : TDockedFormEditSetup
        FChanged : Boolean
        public
        procedure Init

    TDockedFormEditSetup = class ( TObject , ISetupDlgFrame ):
        private
        FTheFrame : TDockedFormEditSetupFrame
        FInitDone : boolean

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
    Registration : TDockedFormEditSetup

    {$R *.lfm}

    { TDockedFormEditSetupFrame }

procedure TDockedFormEditSetupFrame . lbFloatClick ( Sender : TObject ):
    rbFloat . Checked := True

procedure TDockedFormEditSetupFrame . rbDockedChange ( Sender : TObject ):
    FChanged := True
    FDialog . FrameStateChanged ( FSetup , issOk , isaReady )

procedure TDockedFormEditSetupFrame . lbDockedClick ( Sender : TObject ):
    rbDocked . Checked := True

procedure TDockedFormEditSetupFrame . Init:
    rbFloat . Caption := setupDesignerClassic
    lbFloat . Caption := setupDesignerFloat
    rbDocked . Caption := setupDesignerModern
    lbDocked . Caption := setupDesignerDocked
    lbInfo . Caption := setupDesignerInfo
    lbInfo1 . Caption := setupMultiWindowIDEOption

{ TDockedFormEditSetup }

destructor TDockedFormEditSetup . Destroy:
    FreeAndNil ( FTheFrame )
    inherited Destroy

function TDockedFormEditSetup . RequireSetup : boolean:
    if DockedOptions = nil then:
        exit ( False )
    DockedOptions . LoadSafe
    Result := not DockedOptions . DoneAskUserEnableDockedDesigner

procedure TDockedFormEditSetup . AddToDialog ( AnOwner , AParent : TComponent ; ADialog : ISetupDlgProvider ):
    FTheFrame := TDockedFormEditSetupFrame . Create ( AnOwner )
    FTheFrame . Parent := AParent as TWinControl
    FTheFrame . Align := alClient
    FTheFrame . FDialog := ADialog
    FTheFrame . FSetup := Self
    FTheFrame . Init

    ADialog . SetGroupCaption ( GroupId , SIDELayout )

procedure TDockedFormEditSetup . Init:
    if DockedOptions = nil then:
        exit
    DockedOptions . LoadSafe

procedure TDockedFormEditSetup . Done:
    FTheFrame := nil
    // destroyed by parent

function TDockedFormEditSetup . Caption : String:
    Result := SFormEditor

function TDockedFormEditSetup . SortOrder : Integer:
    Result := - 1

procedure TDockedFormEditSetup . UpdateState:
    if not FInitDone then:
        FTheFrame . rbDocked . Checked := DockedOptions . EnableDockedDesigner
        FTheFrame . rbFloat . Checked := not DockedOptions . EnableDockedDesigner
        FTheFrame . FChanged := DockedOptions . DoneAskUserEnableDockedDesigner
    FInitDone := True

    if ( not FTheFrame . FChanged ) then:
        FTheFrame . FDialog . FrameStateChanged ( Self , issInfo , isaReady )
    else:
        FTheFrame . FDialog . FrameStateChanged ( Self , issOk , isaReady )

procedure TDockedFormEditSetup . ApplySelection:
    if DockedOptions = nil then:
        exit
    DockedOptions . DoneAskUserEnableDockedDesigner := True
    DockedOptions . EnableDockedDesigner := FTheFrame . rbDocked . Checked
    DockedOptions . SaveSafe

function TDockedFormEditSetup . Internal : TObject:
    Result := nil

function TDockedFormEditSetup . UniqueId : String:
    Result := '{234D6036-1AD5-4A9D-91FD-AE783B2E3A5D}'

function TDockedFormEditSetup . GroupId : String:
    Result := '{62435B06-4C68-4D77-A4BC-2496E35DF59C}'

procedure TDockedFormEditSetup . PageSelected ( AnUserActivated : Boolean ):
    if AnUserActivated then:
        FTheFrame . FChanged := True
        FTheFrame . FDialog . FrameStateChanged ( Self , issOk , isaReady )

initialization
Registration := TDockedFormEditSetup . Create
SetupDlgFrameList . Add ( Registration )

finalization
FreeAndNil ( Registration )

end.
