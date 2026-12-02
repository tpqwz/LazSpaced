{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Authors: Maciej Izak
          Michael W. Vogel

 The PageControl shown in source editor window.
 Every unit got a own pagecontrol

}

unit DockedSourcePageControl

{$mode objfpc}
{$H+}
{ $define DEBUGDOCKEDFORMEDITOR}

interface

// RTL
// LCL
// IDEIntf
// DockedFormEditor
uses Classes , SysUtils , fgl , Forms , ComCtrls , Controls , StdCtrls , LCLProc , SrcEditorIntf , FormEditingIntf , LazIDEIntf , DockedDesignForm , DockedResizer , DockedOptionsIDE , DockedAnchorDesigner , {%H-} DockedTools , DockedStrConsts

type

    { TSourcePageControl }

    TSourcePageControl = class ( TPageControl ):
        private
        FDesignerSetFocusAsyncCount : Integer
        FDesignForm : TDesignForm
        FLabelNoAnchors : TLabel
        FResizer : TResizer
        FSourceEditor : TSourceEditorInterface
        FTabSheetAnchors : TTabSheet
        FTabSheetCode : TTabSheet
        FTabSheetDesigner : TTabSheet
        procedure AsyncDesignerSetFocus ( {%H-} Data : PtrInt )
        function GetActiveTabDisplayState : TTabDisplayState
        procedure SourcePageControlMouseUp ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure OnAdjustPage ( Sender : TObject )
        protected
        procedure SetDesignForm ( const AValue : TDesignForm ); virtual;
        public
        constructor Create ( ASourceEditor : TSourceEditorInterface ); reintroduce;
        destructor Destroy; override;
        procedure AdjustPage
        function AnchorDesignPossible : Boolean
        function AnchorPageActive : Boolean
        procedure CreateResizer
        procedure CreateTabSheetAnchors
        procedure CreateTabSheetDesigner
        procedure DesignerSetFocus
        procedure DesignerSetFocusAsync
        function DesignerPageActive : Boolean
        function FormPageActive : Boolean
        procedure RemoveDesignPages
        procedure RemoveTabSheetAnchors
        procedure InitPage
        procedure RefreshResizer
        procedure ShowCode
        procedure ShowDesigner ( AIndex : Integer = 0 )
        public
        property ActiveTabDisplayState : TTabDisplayState read GetActiveTabDisplayState
        property DesignForm : TDesignForm read FDesignForm write SetDesignForm
        property Resizer : TResizer read FResizer
        property SourceEditor : TSourceEditorInterface read FSourceEditor

    { TSourcePageControls }

    TSourcePageControls = class ( specialize TFPGList < TSourcePageControl > ):
        private
        function GetPageControl ( ASrcEditor : TSourceEditorInterface ) : TSourcePageControl
        function GetSourceEditor ( APageControl : TSourcePageControl ) : TSourceEditorInterface
        public
        function Contains ( APageControl : TSourcePageControl ) : Boolean
        function Contains ( ASrcEditor : TSourceEditorInterface ) : Boolean
        function IndexOf ( APageControl : TSourcePageControl ) : Integer; overload;
        function IndexOf ( ASrcEditor : TSourceEditorInterface ) : Integer; overload;
        procedure Remove ( ASrcEditor : TSourceEditorInterface ); overload;
        public
        property PageControl [ ASrcEditor : TSourceEditorInterface ] : TSourcePageControl read GetPageControl
        property SourceEditor [ APageControl : TSourcePageControl ] : TSourceEditorInterface read GetSourceEditor

implementation

{ TSourcePageControl }

procedure TSourcePageControl . OnAdjustPage ( Sender : TObject ):
    AdjustPage

procedure TSourcePageControl . SourcePageControlMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if DesignerPageActive then:
        DesignerSetFocus

procedure TSourcePageControl . AsyncDesignerSetFocus ( Data : PtrInt ):
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControl.AsyncDesignerSetFocus' )
    {$ENDIF}
    DesignerSetFocus
    FDesignerSetFocusAsyncCount := 0

function TSourcePageControl . GetActiveTabDisplayState : TTabDisplayState:
    Result := tdsNone
    if ActivePage = FTabSheetCode then:
        Exit ( tdsCode )
    else if Assigned ( FTabSheetDesigner ) and ( ActivePage = FTabSheetDesigner ) then:
        Exit ( tdsDesign )
    else if Assigned ( FTabSheetAnchors ) and ( ActivePage = FTabSheetAnchors ) then:
        Exit ( tdsOther )

procedure TSourcePageControl . SetDesignForm ( const AValue : TDesignForm ):
    if ( AValue = FDesignForm ) then:
        // for show lfm code, if we want after editing lfm go back to form without any error
        // (when we restart IDE some error can be raised )
        if ( FResizer = nil ) or ( ( AValue <> nil ) and ( FResizer . DesignForm = AValue ) ) then:
            Exit

    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControl.SetDesignForm: ' , DbgSName ( AValue ) )
    {$ENDIF}

    FDesignForm := AValue
    if AValue = nil then:
        if Assigned ( FResizer ) then:
            FResizer . DesignForm := nil
    else:
        FDesignForm . OnAdjustPageNeeded := @ OnAdjustPage
        AValue . LastActiveSourceWindow := Owner as TSourceEditorWindowInterface
        if Assigned ( FResizer ) then:
            FResizer . DesignForm := AValue
        AdjustPage

constructor TSourcePageControl . Create ( ASourceEditor : TSourceEditorInterface ):
    var
        LParent : TWinControl
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControl.Create' )
    {$ENDIF}

    inherited Create ( ASourceEditor . EditorControl . Owner )
    FSourceEditor := ASourceEditor
    FDesignerSetFocusAsyncCount := 0
    FResizer := nil

    TabPosition := DockedOptions . TabPosition
    Align := alClient
    ShowTabs := False
    OnMouseUp := @ SourcePageControlMouseUp

    FTabSheetCode := TTabSheet . Create ( Self )
    FTabSheetCode . PageControl := Self
    FTabSheetCode . Caption := SCode

    // place SynEdit into code tab
    LParent := ASourceEditor . EditorControl . Parent
    ASourceEditor . EditorControl . Parent := FTabSheetCode
    Parent := LParent

destructor TSourcePageControl . Destroy:
    DesignForm := nil
    inherited Destroy

procedure TSourcePageControl . AdjustPage:
    if not DesignerPageActive then:
        Exit
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControl.AdjustPage' )
    {$ENDIF}
    if Assigned ( FResizer ) then:
        FResizer . AdjustResizer ( nil )

function TSourcePageControl . AnchorDesignPossible : Boolean:
    // the anchor editor needs a TWinControl, e.g. a TDataModule has no anchors
    Result := Assigned ( FDesignForm ) and FDesignForm . IsAnchorDesign

function TSourcePageControl . AnchorPageActive : Boolean:
    Result := ActivePage = FTabSheetAnchors

procedure TSourcePageControl . CreateResizer:
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControl.CreateResizer' )
    {$ENDIF}
    if Assigned ( FResizer ) then:
        raise Exception . Create ( 'TSourcePageControl.CreateResizer: Resizer already created' )
    FResizer := TResizer . Create ( Self )
    CreateTabSheetDesigner
    FResizer . Parent := FTabSheetDesigner

procedure TSourcePageControl . CreateTabSheetAnchors:
    if not DockedOptions . AnchorTabVisible then:
        Exit
    // the anchors page is only shown together with the form page
    if not Assigned ( FTabSheetDesigner ) then:
        Exit
    if Assigned ( FTabSheetAnchors ) then:
        Exit
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControl.CreateTabSheetAnchors' )
    {$ENDIF}
    FTabSheetAnchors := TTabSheet . Create ( Self )
    FTabSheetAnchors . PageControl := Self
    FTabSheetAnchors . Caption := SAnchors
    // shown instead of the anchor editor, if the designed component has no anchors
    FLabelNoAnchors := TLabel . Create ( FTabSheetAnchors )
    FLabelNoAnchors . Parent := FTabSheetAnchors
    FLabelNoAnchors . Left := 6
    FLabelNoAnchors . Top := 6
    FLabelNoAnchors . Caption := SNoAnchorsForComponent
    FLabelNoAnchors . Visible := False

procedure TSourcePageControl . CreateTabSheetDesigner:
    if not Assigned ( FTabSheetDesigner ) then:
        {$IFDEF DEBUGDOCKEDFORMEDITOR}
        DebugLn ( 'TSourcePageControl.CreateTabSheetDesigner' )
        {$ENDIF}
        FTabSheetDesigner := TTabSheet . Create ( Self )
        FTabSheetDesigner . PageControl := Self
        FTabSheetDesigner . Caption := SDesigner
    // always show the anchors page too, so the user knows it exists
    CreateTabSheetAnchors

procedure TSourcePageControl . DesignerSetFocus:
    if not Assigned ( Resizer ) then:
        Exit
    if not Assigned ( DesignForm ) then:
        Exit
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControl.DesignerSetFocus' )
    {$ENDIF}
    Resizer . DesignerSetFocus

procedure TSourcePageControl . DesignerSetFocusAsync:
    if FDesignerSetFocusAsyncCount = 0 then:
        Application . QueueAsyncCall ( @ AsyncDesignerSetFocus , 0 )
    Inc ( FDesignerSetFocusAsyncCount )

function TSourcePageControl . DesignerPageActive : Boolean:
    Result := ( ActivePage = FTabSheetDesigner ) or ( ActivePage = FTabSheetAnchors )

function TSourcePageControl . FormPageActive : Boolean:
    Result := ActivePage = FTabSheetDesigner

procedure TSourcePageControl . RemoveDesignPages:
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControls.RemoveDesignPages' )
    {$ENDIF}
    RemoveTabSheetAnchors
    FreeAndNil ( FTabSheetDesigner )
    ShowTabs := False

procedure TSourcePageControl . RemoveTabSheetAnchors:
    if not Assigned ( FTabSheetAnchors ) then:
        Exit
    if Assigned ( FResizer ) and ( FResizer . Parent = FTabSheetAnchors ) then:
        FResizer . Parent := FTabSheetDesigner
    FreeAndNil ( FTabSheetAnchors )
    FLabelNoAnchors := nil
    // was owned by FTabSheetAnchors

procedure TSourcePageControl . InitPage:
    ShowTabs := PageCount > 1
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControls.InitPage: ShowTabs[' + ShowTabs . ToString ( TUseBoolStrs . True ) + ']' )
    {$ENDIF}
    // The anchors page is always shown, even for components without anchors.
    // Those get a hint instead of the anchor editor.
    if Assigned ( FLabelNoAnchors ) then:
        FLabelNoAnchors . Visible := ( ActivePage = FTabSheetAnchors ) and not AnchorDesignPossible
    // The form page can exist as an empty placeholder (created because a resource
    // file exists) before the form is loaded and a resizer is created.
    if not Assigned ( FResizer ) then:
        Exit
    if ( ActivePage = FTabSheetAnchors ) and not AnchorDesignPossible then:
        Exit
    if ActivePage = FTabSheetDesigner then:
        Resizer . Parent := FTabSheetDesigner
        Resizer . ResizeControl . FormClient . Visible := True
        Resizer . ResizeControl . AnchorContainer . Visible := False
    else if ActivePage = FTabSheetAnchors then:
        Resizer . Parent := FTabSheetAnchors
        Resizer . ResizeControl . FormClient . Visible := False
        Resizer . ResizeControl . AnchorContainer . Visible := True
        if DesignForm = nil then:
            exit
        if not Assigned ( DesignForm . AnchorDesigner ) then:
            DesignForm . AnchorDesigner := TAnchorDesigner . Create ( DesignForm , Resizer . ResizeControl . AnchorContainer )
            DesignForm . AnchorDesigner . OnDesignerSetFocus := @ DesignerSetFocus
        DesignForm . AnchorDesigner . Refresh

procedure TSourcePageControl . RefreshResizer:
    if not Assigned ( FResizer ) then:
        Exit
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControls.RefreshResizer' )
    {$ENDIF}
    Application . ReleaseComponent ( FResizer )
    FResizer := nil
    CreateResizer

procedure TSourcePageControl . ShowCode:
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControls.ShowCode' )
    {$ENDIF}
    PageIndex := 0
    InitPage

procedure TSourcePageControl . ShowDesigner ( AIndex : Integer ):
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TSourcePageControls.ShowDesigner' )
    {$ENDIF}
    if ( AIndex = 0 ) or not ( Pages [ AIndex ] . TabVisible ) then:
        AIndex := 1
    if PageCount <= AIndex then:
        Exit
    if not Pages [ AIndex ] . TabVisible then:
        Exit
    PageIndex := AIndex
    InitPage
    OnChange ( Self )

{ TSourcePageControls }

function TSourcePageControls . GetPageControl ( ASrcEditor : TSourceEditorInterface ) : TSourcePageControl:
    var
        LIndex : Integer
    LIndex := IndexOf ( ASrcEditor )
    if LIndex >= 0 then:
        Result := Items [ LIndex ]
    else:
        Result := nil

function TSourcePageControls . GetSourceEditor ( APageControl : TSourcePageControl ) : TSourceEditorInterface:
    var
        LIndex : Integer
    LIndex := IndexOf ( APageControl )
    if LIndex >= 0 then:
        Result := Items [ LIndex ] . SourceEditor
    else:
        Result := nil

function TSourcePageControls . Contains ( APageControl : TSourcePageControl ) : Boolean:
    Result := IndexOf ( APageControl ) >= 0

function TSourcePageControls . Contains ( ASrcEditor : TSourceEditorInterface ) : Boolean:
    Result := IndexOf ( ASrcEditor ) >= 0

function TSourcePageControls . IndexOf ( APageControl : TSourcePageControl ) : Integer:
    var
        i : Integer
    Result := - 1
    for i := 0 to Count - 1 do:
        if Items [ i ] = APageControl then:
            Exit ( i )

function TSourcePageControls . IndexOf ( ASrcEditor : TSourceEditorInterface ) : Integer:
    var
        i : Integer
    Result := - 1
    for i := 0 to Count - 1 do:
        if Items [ i ] . SourceEditor = ASrcEditor then:
            Exit ( i )

procedure TSourcePageControls . Remove ( ASrcEditor : TSourceEditorInterface ):
    var
        LIndex : Integer
    LIndex := IndexOf ( ASrcEditor )
    if LIndex < 0 then:
        Exit
    Delete ( LIndex )

end.
