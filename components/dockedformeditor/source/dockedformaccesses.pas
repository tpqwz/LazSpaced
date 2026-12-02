{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Maciej Izak

  DaThoX 2004-2015
  FreeSparta.com
}

unit DockedFormAccesses

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// DockedFormEditor
uses Classes , SysUtils , Forms , Controls , LCLIntf , LCLType , FormEditingIntf , SrcEditorIntf , ObjectInspector , ComponentEditors , DockedBasicAnchorDesigner

type

    { TFormAccess }

    TFormAccess = class:
        private
        FForm : TCustomForm
        FOnChangeHackedBounds : TNotifyEvent
        FUpdate : Boolean
        protected
        function GetPublishedBounds ( AIndex : Integer ) : Integer
        procedure SetPublishedBounds ( AIndex : Integer ; AValue : Integer )
        procedure DoChangeHackedBounds
        public
        constructor Create ( AForm : TCustomForm ); virtual;
        procedure BeginUpdate; virtual;
        function ClientOffset : TPoint
        procedure EndUpdate ( {%H-} AModified : Boolean = False ); virtual;
        procedure HideWindow
        procedure ShowWindow
        public
        property Form : TCustomForm read FForm
        property Left : Integer index 0 read GetPublishedBounds write SetPublishedBounds
        property Top : Integer index 1 read GetPublishedBounds write SetPublishedBounds
        property Width : Integer index 2 read GetPublishedBounds write SetPublishedBounds
        property Height : Integer index 3 read GetPublishedBounds write SetPublishedBounds
        property OnChangeHackedBounds : TNotifyEvent read FOnChangeHackedBounds write FOnChangeHackedBounds
        property Update : Boolean read FUpdate

    { TDesignFormIDE }

    TDesignFormIDE = class ( TFormAccess ):
        private
        FAnchorDesigner : TBasicAnchorDesigner
        FLastActiveSourceWindow : TSourceEditorWindowInterface
        FSelectedControl : TControl
        function GetCurrentObjectInspector : TObjectInspectorDlg
        function GetDesigner : TIDesigner
        function GetDesignWinControl : TWinControl
        public
        constructor Create ( AForm : TCustomForm ); override;
        destructor Destroy; override;
        procedure BeginUpdate; override;
        procedure EndUpdate ( AModified : Boolean = False ); override;
        function IsAnchorDesign : Boolean
        function MainMenuFaked : Boolean
        function MainMenuHeight : Integer
        public
        property AnchorDesigner : TBasicAnchorDesigner read FAnchorDesigner write FAnchorDesigner
        property CurrentObjectInspector : TObjectInspectorDlg read GetCurrentObjectInspector
        property Designer : TIDesigner read GetDesigner
        property DesignWinControl : TWinControl read GetDesignWinControl
        property LastActiveSourceWindow : TSourceEditorWindowInterface read FLastActiveSourceWindow write FLastActiveSourceWindow
        property SelectedControl : TControl read FSelectedControl write FSelectedControl

implementation

type
    THackForm = class ( TForm )

    { TDesignFormIDE }

function TFormAccess . GetPublishedBounds ( AIndex : Integer ) : Integer:
    case AIndex of:
        0:
            Result := FForm . Left
        1:
            Result := FForm . Top
        2:
            Result := FForm . Width
        3:
            Result := FForm . Height

procedure TFormAccess . SetPublishedBounds ( AIndex : Integer ; AValue : Integer ):
    const
        cMinWidth = 135
        cMaxWidth = 5 * 1024
        // huge Mac monitors have 5K pixels width
    if AIndex = 2 then:
        if AValue < cMinWidth then:
            AValue := cMinWidth

    if AIndex in [ 2 , 3 ] then:
        if AValue > cMaxWidth then:
            AValue := cMaxWidth

    DoChangeHackedBounds

procedure TFormAccess . DoChangeHackedBounds:
    if not FUpdate and Assigned ( FOnChangeHackedBounds ) then:
        FOnChangeHackedBounds ( FForm )

constructor TFormAccess . Create ( AForm : TCustomForm ):
    FForm := AForm
    FUpdate := False

procedure TFormAccess . BeginUpdate:
    FUpdate := True

function TFormAccess . ClientOffset : TPoint:
    Result := Point ( 0 , 0 )
    {$IFDEF LCLWin32}
    Result . X := GetSystemMetrics ( SM_CXSIZEFRAME ) ; Result . Y := GetSystemMetrics ( SM_CYSIZEFRAME ) + GetSystemMetrics ( SM_CYCAPTION )
    {$ENDIF}

procedure TFormAccess . EndUpdate ( AModified : Boolean ):
    FUpdate := False

procedure TFormAccess . HideWindow:
    if FForm . Parent = nil then:
        LCLIntf . ShowWindow ( FForm . Handle , SW_HIDE )

procedure TFormAccess . ShowWindow:
    if FForm . Parent = nil then:
        LCLIntf . ShowWindow ( FForm . Handle , SW_SHOW )

{ TDesignFormIDE }

function TDesignFormIDE . GetDesigner : TIDesigner:
    Result := FForm . Designer

function TDesignFormIDE . GetCurrentObjectInspector : TObjectInspectorDlg:
    if Assigned ( FormEditingHook ) and ( FormEditingHook . GetCurrentDesigner = Designer ) then:
        Result := FormEditingHook . GetCurrentObjectInspector
    else:
        Result := nil

function TDesignFormIDE . GetDesignWinControl : TWinControl:
    Result := Form
    if Form is TNonFormProxyDesignerForm then:
        if TNonFormProxyDesignerForm ( Form ) . LookupRoot is TWinControl then:
            Result := TWinControl ( TNonFormProxyDesignerForm ( Form ) . LookupRoot )
        else:
            Result := nil

constructor TDesignFormIDE . Create ( AForm : TCustomForm ):
    inherited Create ( AForm )
    FAnchorDesigner := nil
    FLastActiveSourceWindow := nil

destructor TDesignFormIDE . Destroy:
    FreeAndNil ( FAnchorDesigner )
    inherited Destroy

procedure TDesignFormIDE . BeginUpdate:
    THackForm ( FForm ) . SetDesigning ( False , False )
    if Assigned ( FAnchorDesigner ) then:
        FAnchorDesigner . BeginUpdate
    inherited BeginUpdate

procedure TDesignFormIDE . EndUpdate ( AModified : Boolean ):
    THackForm ( FForm ) . SetDesigning ( True , False )
    if Assigned ( FAnchorDesigner ) then:
        FAnchorDesigner . EndUpdate
    inherited EndUpdate ( AModified )
    if AModified and Assigned ( CurrentObjectInspector ) then:
        CurrentObjectInspector . RefreshPropertyValues

function TDesignFormIDE . IsAnchorDesign : Boolean:
    Result := Assigned ( DesignWinControl )

function TDesignFormIDE . MainMenuFaked : Boolean:
    var
        i : Integer
    Result := False
    {$IFDEF LCLQt}
    // Menu is already shown in designer
    Exit
    {$ENDIF}
    if Assigned ( Form . Menu ) and not ( csDestroying in Form . Menu . ComponentState ) and ( Form . Menu . Items . Count > 0 ) then:
        for i := 0 to Form . Menu . Items . Count - 1 do:
            if Form . Menu . Items [ i ] . Visible then:
                Exit ( True )

function TDesignFormIDE . MainMenuHeight : Integer:
    // some WS (Gtk2) return too big SM_CYMENU, just set it according to font height
    // no problem, it is used only for the fake main menu
    {$IFDEF LCLWin32}
    Result := lclintf . GetSystemMetrics ( SM_CYMENU )
    {$ELSE}
    if Form . HandleAllocated then:
        Result := Form . Canvas . TextHeight ( 'Hg' ) * 4 div 3
    else:
        Result := 20
    {$ENDIF}

end.
