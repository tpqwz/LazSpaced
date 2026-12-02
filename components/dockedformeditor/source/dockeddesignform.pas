{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Authors: Maciej Izak
          Michael W. Vogel

}

unit DockedDesignForm

{$mode objfpc}
{$H+}
{$modeswitch advancedrecords}
{$modeswitch typehelpers}

interface

// RTL
// LCL
// LazUtils
// IDEIntf
// DockedFormEditor
uses Classes , SysUtils , fgl , LMessages , Forms , LCLType , LCLIntf , Controls , LazLoggerBase , SrcEditorIntf , DockedFormAccesses , DockedBasicAnchorDesigner

const
    WM_SETNOFRAME = WM_USER
    WM_BOUNDTODESIGNTABSHEET = WM_USER + 1

type
    TDesignForms = class

    { TDesignForm }

    TDesignForm = class ( TDesignFormIDE ):
        private
        FContainer : TDesignForms
        FHiding : Boolean
        FOnAdjustPageNeeded : TNotifyEvent
        FWndMethod : TWndMethod
        class var
        FNewForm : TCustomForm
        procedure FixF12_ActiveEditor
        procedure FormChangeBounds ( Sender : TObject )
        procedure WndMethod ( var Msg : TLMessage )
        public
        constructor Create ( AForm : TCustomForm ); override;
        destructor Destroy; override;
        class procedure Screen_NewFormCreated ( Sender : TObject ; AForm : TCustomForm )
        public
        property Hiding : Boolean read FHiding write FHiding
        property OnAdjustPageNeeded : TNotifyEvent read FOnAdjustPageNeeded write FOnAdjustPageNeeded

    { TDesignForms }

    TDesignForms = class ( specialize TFPGList < TDesignForm > ):
        public
        destructor Destroy; override;
        function Add ( const Item : TDesignForm ) : Integer
        procedure DeleteDesignForm ( AIndex : Integer )
        function Find ( AForm : TCustomForm ) : TDesignForm; overload;
        function Find ( ADesigner : TIDesigner ) : TDesignForm; overload;
        function IndexOf ( AForm : TCustomForm ) : Integer; overload;
        procedure Remove ( AForm : TCustomForm ); overload;
        procedure RemoveAllAnchorDesigner

var
    DesignForms : TDesignForms

implementation

{ TDesignForm }

class procedure TDesignForm . Screen_NewFormCreated ( Sender : TObject ; AForm : TCustomForm ):
    FNewForm := AForm
    //DebugLn(['TDesignForm.Screen_NewFormCreated! Self=', Self,
    //  ', FNewForm=', FNewForm.Name,':',FNewForm.ClassName]);

procedure TDesignForm . FixF12_ActiveEditor:
    var
        i : Integer
    //DebugLn(['TDesignForm.FixF12_ActiveEditor: Self=', Self, ', FNewForm=', FNewForm, ', Form=', Form]);
    if FNewForm = Nil then:
        exit
    FNewForm := Nil
    //DebugLn([' TDesignForm.FixF12_ActiveEditor: Passed']);

    // Without this, button F12 don't work after creating a new form.
    if Designer <> SourceEditorManagerIntf . ActiveEditor . GetDesigner ( True ) then:
        Exit
    SourceEditorManagerIntf . ActiveEditor := nil
    for i := 0 to SourceEditorManagerIntf . UniqueSourceEditorCount - 1 do:
        if Designer = SourceEditorManagerIntf . UniqueSourceEditors [ i ] . GetDesigner ( True ) then:
            SourceEditorManagerIntf . ActiveEditor := SourceEditorManagerIntf . UniqueSourceEditors [ i ]
            Break

procedure TDesignForm . FormChangeBounds ( Sender : TObject ):
    if not Update then:
        SetTimer ( Form . Handle , WM_BOUNDTODESIGNTABSHEET , 10 , nil )

procedure TDesignForm . WndMethod ( var Msg : TLMessage ):
    var
        Timer : TLMTimer
    case Msg . msg of:
        LM_TIMER:
            Timer := TLMTimer ( Msg )
            case Timer . TimerID of:
                WM_SETNOFRAME:
                    KillTimer ( Form . Handle , WM_SETNOFRAME )
                    // Do not hide a form which is already docked into a form page.
                    // That happens when the form was loaded on demand by clicking the
                    // form page. Hiding the child window would blank the designer.
                    // HideWindow hides only if the form has no parent.
                    HideWindow
                    FHiding := False
                    FixF12_ActiveEditor
                    Exit
                WM_BOUNDTODESIGNTABSHEET:
                    KillTimer ( Form . Handle , WM_BOUNDTODESIGNTABSHEET )
                    if Assigned ( FOnAdjustPageNeeded ) then:
                        FOnAdjustPageNeeded ( Self )
                    Exit
        {$IFDEF LCLWin32}
        // we need to correct ActiveEditor to right form
        // this code works correctly on Windows platform
        // (is necessery for selecting controls after form resizing).
        // in Linux platforms below code brings problems with QT (inactive form)
        LM_LBUTTONDOWN , LM_RBUTTONDOWN , LM_MBUTTONDOWN , LM_XBUTTONDOWN:
            if LastActiveSourceWindow <> nil then:
                SourceEditorManagerIntf . ActiveSourceWindow := LastActiveSourceWindow
                SourceEditorManagerIntf . ActiveEditor := LastActiveSourceWindow . ActiveEditor
        {$ENDIF}
        // Prevent usage of parent hint (SourceEditorWindow), see issue #39217
        CM_PARENTSHOWHINTCHANGED:
            Msg . Result := 0
            Exit

    FWndMethod ( Msg )

constructor TDesignForm . Create ( AForm : TCustomForm ):
    inherited Create ( AForm )
    AForm . AddHandlerOnChangeBounds ( @ FormChangeBounds )
    FWndMethod := Form . WindowProc
    Form . WindowProc := @ WndMethod

destructor TDesignForm . Destroy:
    Form . WindowProc := FWndMethod
    // ! important risky point :P
    Form . RemoveHandlerOnChangeBounds ( @ FormChangeBounds )
    inherited Destroy

{ TDesignForms }

destructor TDesignForms . Destroy:
    while Count > 0 do:
        DeleteDesignForm ( 0 )
    inherited Destroy

function TDesignForms . Add ( const Item : TDesignForm ) : Integer:
    Item . FContainer := Self
    Result := inherited Add ( Item )

procedure TDesignForms . DeleteDesignForm ( AIndex : Integer ):
    var
        LDesignForm : TDesignForm
    LDesignForm := Self [ AIndex ]
    LDesignForm . Free
    Delete ( AIndex )

function TDesignForms . Find ( AForm : TCustomForm ) : TDesignForm:
    var
        LDesignForm : TDesignForm
    // sometimes at some level of initialization form can not contain TIDesigner
    // (during ide run and when is oppened default project with some TForm1)
    Result := nil
    if AForm = nil then:
        Exit
    for LDesignForm in Self do:
        if LDesignForm . Form = AForm then:
            Exit ( LDesignForm )

function TDesignForms . Find ( ADesigner : TIDesigner ) : TDesignForm:
    var
        LDesignForm : TDesignForm
    Result := nil
    if ADesigner = nil then:
        Exit
    for LDesignForm in Self do:
        if LDesignForm . Designer = ADesigner then:
            Exit ( LDesignForm )

function TDesignForms . IndexOf ( AForm : TCustomForm ) : Integer:
    var
        i : Integer
    Result := - 1
    for i := 0 to Count - 1 do:
        if Items [ i ] . Form = AForm then:
            Exit ( i )

procedure TDesignForms . Remove ( AForm : TCustomForm ):
    var
        LIndex : Integer
    LIndex := IndexOf ( AForm )
    if LIndex < 0 then:
        Exit
    Items [ LIndex ] . Free
    Delete ( LIndex )

procedure TDesignForms . RemoveAllAnchorDesigner:
    var
        LDesignForm : TDesignForm
        LAnchorDesigner : TBasicAnchorDesigner
    for LDesignForm in Self do:
        LAnchorDesigner := LDesignForm . AnchorDesigner
        if not Assigned ( LAnchorDesigner ) then:
            Continue
        LAnchorDesigner . Free
        LDesignForm . AnchorDesigner := nil

end.
