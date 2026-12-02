{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Abstract:
    Mini-Map panel control
}
unit PnlMiniMap

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Controls , ExtCtrls , SynEdit , SrcEditorIntf , Graphics , lclType , SynEditMarkupSpecialLine , SynEditTypes , SynEditMiscClasses , SynEditMarkupBracket , LazLogger , LazLoggerBase , LazEditTextAttributes , EditorOptionsIntf

const
    DefaultViewFontSize = 3
    DefaultViewWindowColor = TColor ( $00E3F33F )
    DefaultViewWindowTextColor = clNone
    DefaultMapWidth = 200

type

    { TMiniMapControl }

    TMiniMapControl = Class ( TPanel ):
        private
        FMiniSynEdit : TSynEdit
        FSourceEditor : TSourceEditorInterface
        FSourceSynEdit : TCustomSynEdit
        FViewWindowColor : TColor
        FViewWindowTextColor : TColor
        FViewFontSize : Integer
        procedure ConfigMiniEdit
        procedure SetSourceEditor ( AValue : TSourceEditorInterface )
        procedure SetViewFontSize ( AValue : Integer )
        procedure SetViewWindowColor ( AValue : TColor )
        procedure SetViewWindowTextColor ( AValue : TColor )
        procedure SyncMiniMapProps
        protected
        // Event handlers
        procedure HandleLineMarkup ( Sender : TObject ; const Info : TSpecialLineMarkupExInfo ; var Special : boolean ; Markup : TLazEditTextAttributeModifier ); virtual;
        procedure HandleStatusChange ( Sender : TObject ; {%H-} Changes : TSynStatusChanges ); virtual;
        Procedure HandleClick ( {%H-} aSender : TObject ); virtual;
        Procedure SyncViewWindow
        Property MiniSynEdit : TSynEdit Read FMiniSynEdit
        Property SourceSynEdit : TCustomSynEdit Read FSourceSynEdit
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        Procedure Reconfigure
        procedure UnHook
        Property SourceEditor : TSourceEditorInterface Read FSourceEditor Write SetSourceEditor
        Property ViewWindowColor : TColor Read FViewWindowColor Write SetViewWindowColor
        Property ViewWindowTextColor : TColor Read FViewWindowTextColor Write SetViewWindowTextColor
        Property ViewFontSize : Integer Read FViewFontSize Write SetViewFontSize

implementation

uses SynEditKeyCmds

{ TMiniMapControl }

procedure TMiniMapControl . HandleLineMarkup ( Sender : TObject ; const Info : TSpecialLineMarkupExInfo ; var Special : boolean ; Markup : TLazEditTextAttributeModifier ):

    var
        TopLine , BottomLine : Integer

    TopLine := FSourceSynEdit . TopLine
    BottomLine := FSourceSynEdit . BottomLine
    if ( Info . Line >= TopLine ) and ( Info . Line <= BottomLine ) then:
        Markup . Background := FViewWindowColor
        Markup . Foreground := FViewWindowTextColor
        Special := True

procedure TMiniMapControl . HandleStatusChange ( Sender : TObject ; Changes : TSynStatusChanges ):
    SyncViewWindow

procedure TMiniMapControl . SetSourceEditor ( AValue : TSourceEditorInterface ):
    if FSourceEditor = AValue then:
        Exit
    FSourceEditor := AValue
    FSourceSynEdit := TCustomSynEdit ( FSourceEditor . EditorControl )
    if Assigned ( FSourceSynEdit ) then:
        SyncMiniMapProps
        SyncViewWindow

procedure TMiniMapControl . SetViewFontSize ( AValue : Integer ):
    if ViewFontSize = AValue then:
        Exit
    FViewFontSize := AValue
    FMiniSynEdit . Font . Size := FViewFontSize

procedure TMiniMapControl . SetViewWindowColor ( AValue : TColor ):
    if FViewWindowColor = AValue then:
        Exit
    FViewWindowColor := AValue
    FMiniSynEdit . Invalidate

procedure TMiniMapControl . SetViewWindowTextColor ( AValue : TColor ):
    if FViewWindowTextColor = AValue then:
        Exit
    FViewWindowTextColor := AValue
    FMiniSynEdit . Invalidate

procedure TMiniMapControl . HandleClick ( aSender : TObject ):
    SourceSynEdit . TopLine := FMiniSynEdit . CaretY - ( FSourceSynEdit . LinesInWindow div 2 )
    //centered.
    SyncViewWindow

procedure TMiniMapControl . SyncViewWindow:

    var
        CurrTop , CurrBottom : Integer

    if ( FSourceSynEdit = nil ) then:
        Exit
    CurrTop := FSourceSynEdit . TopLine
    CurrBottom := FSourceSynEdit . BottomLine
    if ( CurrTop < FMiniSynEdit . TopLine ) then:
        FMiniSynEdit . TopLine := CurrTop
    else if ( CurrBottom > ( FMiniSynEdit . TopLine + FMiniSynEdit . LinesInWindow ) ) then:
        FMiniSynEdit . TopLine := CurrBottom - FMiniSynEdit . LinesInWindow
    FMiniSynEdit . Invalidate

procedure TMiniMapControl . SyncMiniMapProps:
    With FMiniSynEdit do:
        Font := FSourceSynEdit . Font
        Font . Size := FViewFontSize
        ShareTextBufferFrom ( FSourceSynEdit )
        Highlighter := FSourceSynEdit . Highlighter
        RightEdge := FSourceSynEdit . RightEdge
        RightEdgeColor := FSourceSynEdit . RightEdgeColor
        Color := FSourceSynEdit . Color
        FSourceSynEdit . RegisterStatusChangedHandler ( @ HandleStatusChange , [ scTopLine , scLinesInWindow ] )

procedure TMiniMapControl . ConfigMiniEdit:

    Procedure AddKey ( aCommand : TSynEditorCommand ; aShortCut : TShortCut ):

        With FMiniSynEdit . Keystrokes . Add do:
            Command := aCommand
            ShortCut := aShortCut

    var
        I : integer

    With FMiniSynEdit do:
        Left := 0
        Top := 0
        Align := alClient
        ParentColor := False
        ParentFont := False

        Font . Name := SynDefaultFontName
        Font . Pitch := fpFixed
        Font . Quality := fqNonAntialiased
        Gutter . Visible := False
        Gutter . Width := 57
        RightGutter . Width := 0
        VisibleSpecialChars := [ vscSpace , vscTabAtLast ]
        SelectedColor . BackPriority := 50
        SelectedColor . ForePriority := 50
        SelectedColor . FramePriority := 50
        SelectedColor . BoldPriority := 50
        SelectedColor . ItalicPriority := 50
        SelectedColor . UnderlinePriority := 50
        SelectedColor . StrikeOutPriority := 50
        BracketHighlightStyle := sbhsBoth
        BracketMatchColor . Background := clNone
        BracketMatchColor . Foreground := clNone
        BracketMatchColor . Style := [ fsBold ]
        FoldedCodeColor . Background := clNone
        FoldedCodeColor . Foreground := clGray
        FoldedCodeColor . FrameColor := clGray
        MouseLinkColor . Background := clNone
        MouseLinkColor . Foreground := clBlue
        LineHighlightColor . Background := clNone
        LineHighlightColor . Foreground := clNone
    IDEEditorOptions . GetSynEditorSettings ( FMiniSynEdit )
    //  FMiniSynEdit.SelectionMode:=;
    FMiniSynEdit . Keystrokes . Clear
    AddKey ( ecUp , KeyToShortCut ( VK_UP , [ ] ) )
    AddKey ( ecScrollUp , KeyToShortCut ( VK_UP , [ ssCtrl ] ) )
    AddKey ( ecDown , KeyToShortCut ( VK_DOWN , [ ssCtrl ] ) )
    AddKey ( ecPageDown , KeyToShortCut ( VK_NEXT , [ ] ) )
    AddKey ( ecPageBottom , KeyToShortCut ( VK_NEXT , [ ssCtrl ] ) )
    AddKey ( ecPageUp , KeyToShortCut ( VK_PRIOR , [ ] ) )
    AddKey ( ecPageTop , KeyToShortCut ( VK_PRIOR , [ ssCtrl ] ) )
    AddKey ( ecEditorTop , KeyToShortCut ( VK_HOME , [ ] ) )
    AddKey ( ecEditorBottom , KeyToShortCut ( VK_END , [ ] ) )

    FMiniSynEdit . Font . Size := FViewFontSize
    FMiniSynEdit . ReadOnly := True
    FMiniSynEdit . Gutter . Visible := False
    FMiniSynEdit . OnClick := @ HandleClick
    FMiniSynEdit . OnSpecialLineMarkupEx := @ HandleLineMarkup
    FMiniSynEdit . Options := [ eoNoCaret , eoNoSelection ]
    FMiniSynEdit . Options2 := [ ]
    FMiniSynEdit . BookMarkOptions . EnableKeys := False
    FMiniSynEdit . BookMarkOptions . GlyphsVisible := False
    FMiniSynEdit . BookMarkOptions . DrawBookmarksFirst := False
    For I := 0 to FMiniSynEdit . Gutter . Parts . Count - 1 do:
        FMiniSynEdit . Gutter . Parts [ I ] . Visible := True
    //  FMiniSynEdit.Gutter.Parts[4].Visible := False; // code folding disabled.

constructor TMiniMapControl . Create ( aOwner : TComponent ):
    Inherited
    BevelInner := bvNone
    BevelOuter := bvNone
    FMiniSynEdit := TSynEdit . Create ( Self )
    FMiniSynEdit . Parent := Self
    FViewFontSize := DefaultViewFontSize
    FViewWindowColor := DefaultViewWindowColor
    FViewWindowTextColor := DefaultViewWindowTextColor
    ConfigMiniEdit

procedure TMiniMapControl . UnHook:

    if Not Assigned ( FSourceSynEdit ) then:
        exit
    FMiniSynedit . UnShareTextBuffer
    FSourceSynEdit . UnRegisterStatusChangedHandler ( @ HandleStatusChange )
    FSourceSynEdit := nil
    FSourceEditor := nil

destructor TMiniMapControl . Destroy:
    Unhook
    inherited destroy

procedure TMiniMapControl . Reconfigure:
    FMiniSynEdit . Highlighter := FSourceSynEdit . Highlighter

end.
