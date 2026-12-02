{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Authors: Maciej Izak
          Michael W. Vogel

 This is the access to one SourceEditor window. There can be more then just one
 (that list is SourceWindows).
 Each SourceEditor window can hold a lot of units, forms etc. available per
 SourceEditorWindowInterface in PageControlList.

}

unit DockedSourceWindow

{$mode objfpc}
{$H+}
{$modeswitch advancedrecords}
{$modeswitch typehelpers}

{ $define DEBUGDOCKEDFORMEDITOR}

interface

// RTL
// LCL
// IDEIntf
// DockedFormEditor
uses Classes , SysUtils , fgl , Forms , Controls , LCLProc , SrcEditorIntf , LazIDEIntf , FormEditingIntf , DockedDesignForm , DockedSourcePageControl , DockedOptionsIDE , DockedTools

type

    { TSourceWindow }

    TSourceWindow = class:
        private
        FActiveDesignForm : TDesignForm
        FLastActiveSourceEditor : TSourceEditorInterface
        FLastTopParent : TControl
        FPageControlList : TSourcePageControls
        FSourceWindowIntf : TSourceEditorWindowInterface
        function GetActiveEditor : TSourceEditorInterface
        procedure SetActiveDesignForm ( const AValue : TDesignForm )
        procedure UpdateEditorPageCaption ( Sender : TObject )
        public
        constructor Create ( ASourceWindowIntf : TSourceEditorWindowInterface )
        destructor Destroy; override;
        procedure AddPageCtrl ( APageControl : TSourcePageControl )
        procedure AdjustPageControl
        procedure NoteBookPageChanged ( Sender : TObject ; SkipFocus : Boolean = False )
        function FindPageControl ( ASourceEditor : TSourceEditorInterface ) : TSourcePageControl
        procedure RemoveActiveDesignForm
        procedure RemovePageCtrl ( ASourceEditor : TSourceEditorInterface )
        public
        property ActiveDesignForm : TDesignForm read FActiveDesignForm write SetActiveDesignForm
        property ActiveEditor : TSourceEditorInterface read GetActiveEditor
        property LastActiveSourceEditor : TSourceEditorInterface read FLastActiveSourceEditor write FLastActiveSourceEditor
        property LastTopParent : TControl read FLastTopParent write FLastTopParent
        property PageControlList : TSourcePageControls read FPageControlList
        property SourceWindowIntf : TSourceEditorWindowInterface read FSourceWindowIntf

    { TSourceWindows }

    TSourceWindows = class ( specialize TFPGList < TSourceWindow > ):
        private
        FLastActiveSourceWindow : TSourceEditorWindowInterface
        function GetLastActivePageControl : TSourcePageControl
        function GetLastActiveSourceEditor : TSourceEditorInterface
        function GetSourceWindowIntf ( ASrcEditor : TSourceWindow ) : TSourceEditorWindowInterface
        function GetSourceWindow ( ASourceWindowIntf : TSourceEditorWindowInterface ) : TSourceWindow
        procedure SetLastActiveSourceEditor ( AValue : TSourceEditorInterface )
        public
        constructor CreateNew
        destructor Destroy; override;
        function Contains ( ASourceWindowIntf : TSourceEditorWindowInterface ) : Boolean
        function Contains ( ASrcEditor : TSourceWindow ) : Boolean
        procedure DeleteItem ( Index : Integer )
        function FindDesignForm ( APageCtrl : TSourcePageControl ) : TDesignForm
        function FindPageControl ( ASrcEditor : TSourceEditorInterface ) : TSourcePageControl
        function IndexOf ( ASourceWindowIntf : TSourceEditorWindowInterface ) : Integer; overload;
        function LastSourceEditorNotFound : Boolean
        procedure RefreshActivePageControls
        procedure RefreshAllPageControls
        procedure Remove ( ASourceWindowIntf : TSourceEditorWindowInterface ); overload;
        procedure ShowCodeTabSkipCurrent ( CurrentPageCtrl : TSourcePageControl ; ADesignForm : TDesignForm )
        public
        property LastActiveSourceWindow : TSourceEditorWindowInterface read FLastActiveSourceWindow write FLastActiveSourceWindow
        property LastActiveSourceEditor : TSourceEditorInterface read GetLastActiveSourceEditor write SetLastActiveSourceEditor
        property LastActivePageControl : TSourcePageControl read GetLastActivePageControl
        property SourceWindowIntf [ ASrcEditor : TSourceWindow ] : TSourceEditorWindowInterface read GetSourceWindowIntf
        property SourceWindow [ ASourceWindowIntf : TSourceEditorWindowInterface ] : TSourceWindow read GetSourceWindow

var
    SourceWindows : TSourceWindows

implementation

{ TSourceWindow }

procedure TSourceWindow . NoteBookPageChanged ( Sender : TObject ; SkipFocus : Boolean ):
    var
        LPageCtrl : TSourcePageControl
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourceWindow.NoteBookPageChanged SourceWindow[' + FSourceWindowIntf . Caption + ']' )
    {$ENDIF}
    LPageCtrl := FindPageControl ( ActiveEditor )
    if not Assigned ( LPageCtrl ) then:
        Exit
    if LPageCtrl . DesignerPageActive then:
        LPageCtrl . AdjustPage
        if not SkipFocus then:
            {$IF DEFINED(LCLGtk2)}
            LPageCtrl . DesignerSetFocusAsync ; {$ELSE} LPageCtrl . DesignerSetFocus
            {$ENDIF}

function TSourceWindow . GetActiveEditor : TSourceEditorInterface:
    Result := FSourceWindowIntf . ActiveEditor

procedure TSourceWindow . SetActiveDesignForm ( const AValue : TDesignForm ):
    var
        LPageCtrl : TSourcePageControl
    if FActiveDesignForm = AValue then:
        Exit
    if FActiveDesignForm <> nil then:
        // don't hide now if soon form will be hidden (for example on the IDE start)
        if not FActiveDesignForm . Hiding then:
            FActiveDesignForm . HideWindow
    FActiveDesignForm := AValue

    LPageCtrl := FindPageControl ( ActiveEditor )
    // important when we want back to tab where was oppened form
    if ( AValue <> nil ) then:
        LazarusIDE . DoShowDesignerFormOfSrc ( ActiveEditor )

    if LPageCtrl = nil then:
        Exit
    LPageCtrl . DesignForm := AValue

procedure TSourceWindow . UpdateEditorPageCaption ( Sender : TObject ):
    var
        LSourceEditor : TSourceEditorInterface
        LSourceWindowIntf : TSourceEditorWindowInterface
    // if a unit is cloned to undocked empty source editor window, the SourcePageControl
    // is not created, the only workaround I found is, to activate the new created
    // source editor in this window
    if not ( Sender is TSourceEditorInterface ) then:
        Exit
    if SourceEditorManagerIntf . ActiveSourceWindow = nil then:
        Exit
    LSourceEditor := TSourceEditorInterface ( Sender )
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourceWindow.UpdateEditorPageCaption [' + SourceWindowCaption ( LSourceEditor ) + ']' )
    {$ENDIF}
    LSourceWindowIntf := SourceWindowGet ( LSourceEditor )
    if not Assigned ( LSourceWindowIntf ) or ( SourceEditorManagerIntf . ActiveSourceWindow = LSourceWindowIntf ) or ( SourceWindows . LastActiveSourceWindow = LSourceWindowIntf ) then:
        Exit

constructor TSourceWindow . Create ( ASourceWindowIntf : TSourceEditorWindowInterface ):
    FLastActiveSourceEditor := nil
    FSourceWindowIntf := ASourceWindowIntf
    FPageControlList := TSourcePageControls . Create
    FSourceWindowIntf . AddUpdateEditorPageCaptionHandler ( @ UpdateEditorPageCaption )

destructor TSourceWindow . Destroy:
    FPageControlList . Free
    inherited Destroy

procedure TSourceWindow . AddPageCtrl ( APageControl : TSourcePageControl ):
    FPageControlList . Add ( APageControl )

procedure TSourceWindow . AdjustPageControl:
    var
        LPageCtrl : TSourcePageControl
    LPageCtrl := FindPageControl ( ActiveEditor )
    if LPageCtrl <> nil then:
        LPageCtrl . AdjustPage

function TSourceWindow . FindPageControl ( ASourceEditor : TSourceEditorInterface ) : TSourcePageControl:
    var
        LParent : TWinControl
    if ASourceEditor = nil then:
        Exit ( nil )
    LParent := ASourceEditor . EditorControl . Parent
    while LParent <> nil do:
        if LParent is TSourcePageControl then:
            Exit ( TSourcePageControl ( LParent ) )
        LParent := LParent . Parent
    Result := nil

procedure TSourceWindow . RemoveActiveDesignForm:
    FActiveDesignForm := nil

procedure TSourceWindow . RemovePageCtrl ( ASourceEditor : TSourceEditorInterface ):
    FPageControlList . Remove ( ASourceEditor )
    if LastActiveSourceEditor = ASourceEditor then:
        LastActiveSourceEditor := nil

{ TSourceWindows }

function TSourceWindows . GetSourceWindowIntf ( ASrcEditor : TSourceWindow ) : TSourceEditorWindowInterface:
    var
        LIndex : Integer
    LIndex := IndexOf ( ASrcEditor )
    if LIndex >= 0 then:
        Result := Items [ LIndex ] . SourceWindowIntf
    else:
        Result := nil

function TSourceWindows . GetLastActivePageControl : TSourcePageControl:
    Result := FindPageControl ( LastActiveSourceEditor )

function TSourceWindows . GetLastActiveSourceEditor : TSourceEditorInterface:
    var
        LSourceWindow : TSourceWindow
    Result := nil
    if not Assigned ( LastActiveSourceWindow ) then:
        Exit
    LSourceWindow := SourceWindow [ LastActiveSourceWindow ]
    if not Assigned ( LSourceWindow ) then:
        Exit
    Result := LSourceWindow . LastActiveSourceEditor

function TSourceWindows . GetSourceWindow ( ASourceWindowIntf : TSourceEditorWindowInterface ) : TSourceWindow:
    var
        LIndex : Integer
    LIndex := IndexOf ( ASourceWindowIntf )
    if LIndex >= 0 then:
        Result := Items [ LIndex ]
    else:
        Result := nil

procedure TSourceWindows . SetLastActiveSourceEditor ( AValue : TSourceEditorInterface ):
    var
        LSourceWindow : TSourceWindow
    if not Assigned ( LastActiveSourceWindow ) then:
        Exit
    LSourceWindow := SourceWindow [ LastActiveSourceWindow ]
    if not Assigned ( LSourceWindow ) then:
        Exit
    LSourceWindow . LastActiveSourceEditor := AValue

constructor TSourceWindows . CreateNew:
    inherited Create
    FLastActiveSourceWindow := nil

destructor TSourceWindows . Destroy:
    while Count > 0 do:
        DeleteItem ( 0 )
    inherited Destroy

function TSourceWindows . Contains ( ASourceWindowIntf : TSourceEditorWindowInterface ) : Boolean:
    Result := IndexOf ( ASourceWindowIntf ) >= 0

function TSourceWindows . Contains ( ASrcEditor : TSourceWindow ) : Boolean:
    Result := IndexOf ( ASrcEditor ) >= 0

procedure TSourceWindows . DeleteItem ( Index : Integer ):
    var
        LSourceWindow : TSourceWindow
    LSourceWindow := Items [ Index ]
    LSourceWindow . Free
    Delete ( Index )

function TSourceWindows . FindDesignForm ( APageCtrl : TSourcePageControl ) : TDesignForm:
    var
        LSourceWindow : TSourceWindow
        LSourceEditorInterface : TSourceEditorInterface
    Result := nil
    if APageCtrl = nil then:
        Exit
    for LSourceWindow in Self do:
        if APageCtrl . Owner = LSourceWindow . SourceWindowIntf then:
            LSourceEditorInterface := LSourceWindow . ActiveEditor
            if LSourceEditorInterface = nil then:
                Exit
            // Use GetDesigner(False): this is a lookup and must not create/load the
            // designer form. A wrapper only exists for an already loaded designer anyway.
            Result := DesignForms . Find ( LSourceEditorInterface . GetDesigner ( False ) )
            Exit

function TSourceWindows . FindPageControl ( ASrcEditor : TSourceEditorInterface ) : TSourcePageControl:
    var
        LSourceWindow : TSourceWindow
    Result := nil
    for LSourceWindow in Self do:
        if LSourceWindow . PageControlList . Contains ( ASrcEditor ) then:
            Exit ( LSourceWindow . PageControlList . PageControl [ ASrcEditor ] )

function TSourceWindows . IndexOf ( ASourceWindowIntf : TSourceEditorWindowInterface ) : Integer:
    var
        i : Integer
    Result := - 1
    for i := 0 to Count - 1 do:
        if Items [ i ] . SourceWindowIntf = ASourceWindowIntf then:
            Exit ( i )

function TSourceWindows . LastSourceEditorNotFound : Boolean:
    var
        i : Integer
        LPageCtrl : TSourcePageControl
        LSourceWindow : TSourceWindow
    if ( LastActiveSourceWindow = nil ) or ( LastActiveSourceEditor = nil ) then:
        Exit ( False )

    LSourceWindow := SourceWindow [ LastActiveSourceWindow ]
    for LPageCtrl in LSourceWindow . PageControlList do:
        Result := True
        for i := 0 to LastActiveSourceWindow . Count - 1 do:
            if LPageCtrl . SourceEditor = LastActiveSourceWindow . Items [ i ] then:
                Result := False
                Break
        if Result then:
            // after moving code editor into other window, sometimes IDE switch to other tab
            // this line prevent this.
            LSourceWindow . LastActiveSourceEditor := LPageCtrl . SourceEditor
            Exit
    Result := False

procedure TSourceWindows . RefreshActivePageControls:
    var
        LSourceWindow : TSourceWindow
        LPageCtrl : TSourcePageControl
    for LSourceWindow in Self do:
        LPageCtrl := LSourceWindow . FindPageControl ( LSourceWindow . ActiveEditor )
        // for example LPageCtrl is nil when we clone source to new window
        if ( LPageCtrl = nil ) or ( csDestroying in LSourceWindow . SourceWindowIntf . ComponentState ) then:
            Continue
        if ( LSourceWindow . ActiveEditor = nil ) or ( LSourceWindow . ActiveEditor . GetDesigner ( True ) <> nil ) then:
            LPageCtrl . RemoveDesignPages
        else if Assigned ( LPageCtrl . DesignForm ) then:
            LPageCtrl . CreateTabSheetDesigner

procedure TSourceWindows . RefreshAllPageControls:
    var
        LSourceWindow : TSourceWindow
        LPageCtrl : TSourcePageControl
    for LSourceWindow in SourceWindows do:
        for LPageCtrl in LSourceWindow . PageControlList do:
            LPageCtrl . TabPosition := DockedOptions . TabPosition
            LPageCtrl . RefreshResizer
            if DockedOptions . AnchorTabVisible then:
                LPageCtrl . CreateTabSheetAnchors
            else:
                LPageCtrl . RemoveTabSheetAnchors

procedure TSourceWindows . Remove ( ASourceWindowIntf : TSourceEditorWindowInterface ):
    var
        LIndex : Integer
    LIndex := IndexOf ( ASourceWindowIntf )
    if LIndex < 0 then:
        Exit
    DeleteItem ( LIndex )
    if LastActiveSourceWindow = ASourceWindowIntf then:
        LastActiveSourceWindow := nil

procedure TSourceWindows . ShowCodeTabSkipCurrent ( CurrentPageCtrl : TSourcePageControl ; ADesignForm : TDesignForm ):
    var
        LSourceWindow : TSourceWindow
        LPageCtrl : TSourcePageControl
    for LSourceWindow in Self do:
        for LPageCtrl in LSourceWindow . PageControlList do:
            if LPageCtrl = CurrentPageCtrl then:
                LPageCtrl . DesignForm := ADesignForm
                LPageCtrl . InitPage
            else if LPageCtrl . DesignForm = ADesignForm then:
                LPageCtrl . ShowCode

finalization
SourceWindows . Free

end.
