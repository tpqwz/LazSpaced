{ Form for the scout window

  Copyright (C) 2018  Michael van Canneyt  michael@freepascal.org

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}
unit frmscout

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
uses Classes , SysUtils , Types , LCLType , Forms , Controls , Graphics , Dialogs , StdCtrls , EditBtn , FileUtil , LazUTF8 , ComponentReg , IDEOptionsIntf , IDECommands , LazIDEIntf , IDEOptEditorIntf , IDEScoutStrConsts

type
    TScoutTerrain = ( stCommands , stRecentProjects , stRecentFiles , stRecentPackages , stComponents )
    TScoutTerrains = set of TScoutTerrain

    { TSearchItem }
    TMatchPos = Array of Integer
    TSearchItem = Class ( TObject ):
        private
        FKeyStroke : String
        FMatchLen : TMatchPos
        FMatchPos : TMatchPos
        FOwnsSource : Boolean
        FPrefix : String
        FSource : TObject
        procedure SetSource ( AValue : TObject )
        public
        Constructor Create ( aSource : TObject ; AOwnsSource : Boolean = False )
        Destructor Destroy; override;
        published
        Property OwnsSource : Boolean read FOwnsSource Write FOwnsSource
        Property Source : TObject read FSource write FSource
        Property KeyStroke : String Read FKeyStroke Write FKeyStroke
        Property Prefix : String Read FPrefix Write FPrefix
        Property MatchPos : TMatchPos Read FMatchPos Write FMatchPos
        Property MatchLen : TMatchPos Read FMatchLen Write FMatchLen

    { TOpenFileItem }

    TOpenFileItem = class ( TObject ):
        private
        FFileName : String
        FHandler : TIDERecentHandler
        public
        constructor Create ( const AFileName : String ; AHandler : TIDERecentHandler )
        Procedure Execute
        Property FileName : String Read FFileName
        Property Handler : TIDERecentHandler Read FHandler

    { TComponentItem }

    TComponentItem = class ( TObject ):
        private
        class var
        LastParent : TComponent
        LastLeft , LastTop : integer
        function FindParent : TComponent
        private
        FComponent : TRegisteredComponent
        public
        class var
        Drop : Boolean
        DefaultWidth , DefaultHeight : integer
        public
        constructor Create ( aComponent : TRegisteredComponent )
        Procedure Execute
        Property Component : TRegisteredComponent Read FComponent

    { TIDEScoutForm }

    TIDEScoutForm = class ( TForm ):
        ESearch : TEditButton
        LBMatches : TListBox
        procedure ECommandChange ( Sender : TObject )
        procedure ECommandKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure ESearchButtonClick ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure LBMatchesClick ( Sender : TObject )
        procedure LBMatchesDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; {%H-} State : TOwnerDrawState )
        procedure LBMatchesKeyUp ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        private
        FRefresh , FHighlights : TScoutTerrains
        FKeyStrokeColor : TColor
        FMatchColor : TColor
        FShowCategory : Boolean
        FSearchItems : TStringListUTF8Fast
        FSelectedIdx : Integer
        FOrgCaption : String
        FShowShortCutKey : Boolean
        procedure ClearRefreshableItems
        procedure FillComponents
        Procedure RefreshList
        procedure FillRecent ( aType : TIDERecentHandler )
        Procedure Initialize
        procedure ExecuteOnIdle ( Sender : TObject ; var Done : Boolean )
        procedure ExecuteSelected
        Procedure FillCommands
        procedure FilterList ( aSearchTerm : String )
        Procedure AddFileToList ( aFileName : String ; aType : TIDERecentHandler ; CheckDuplicate : Boolean = False )
        function GetCommandCategoryString ( Cmd : TIDECommand ) : String
        procedure PackageOpened ( Sender : TObject ; AFileName : string ; var AAllow : Boolean )
        procedure FileOpened ( Sender : TObject ; AFileName : string ; var AAllow : Boolean )
        procedure ProjectOpened ( Sender : TObject ; AFileName : string ; var AAllow : Boolean )
        procedure RefreshCaption ( aCount : Integer )
        public
        Property ShowCategory : Boolean Read FShowCategory Write FShowCategory
        Property ShowShortCutKey : Boolean Read FShowShortCutKey Write FShowShortCutKey
        property KeyStrokeColor : TColor Read FKeyStrokeColor Write FKeyStrokeColor
        property MatchColor : TColor Read FMatchColor Write FMatchColor
        Property Highlights : TScoutTerrains Read FHighlights Write FHighlights

const
    AllTerrains = [ stCommands , stRecentProjects , stRecentFiles , stRecentPackages ]

var
    ScoutTerrains : TScoutTerrains = AllTerrains
    ShowCmdCategory : Boolean = True
    ShowShortCutKey : Boolean = True
    MatchColor : TColor = clMaroon
    KeyStrokeColor : TColor = clNavy
    SettingsClass : TAbstractIDEOptionsEditorClass = Nil

Procedure ShowScoutForm
Procedure ApplyScoutOptions
Procedure SaveScoutOptions
procedure LoadScoutOptions
procedure CreateScoutWindow ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean )

implementation

Uses StrUtils , LCLIntf , LCLProc , PackageIntf , BaseIDEIntf , LazConfigStorage , IDEWindowIntf , propedits , srceditorintf , componenteditors

{$R *.lfm}

var
    ScoutForm : TIDEScoutForm

const
    IDEScoutOptsFile = 'idescout.xml'

    KeyHighLight = 'highlight/'
    KeyShowCategory = 'showcategory/value'
    KeyShowShortCut = 'showShortCut/value'
    KeyShortCutColor = 'ShortCutColor/value'
    KeyMatchColor = 'MatchColor/value'
    KeyDefaultComponentWidth = 'Components/DefaultWidth'
    KeyDefaultComponentHeight = 'Components/DefaultHeight'
    KeyDropComponent = 'Components/Drop'

    HighlightNames : Array [ TScoutTerrain ] of string = ( 'Commands' , 'Projects' , 'Files' , 'Packages' , 'Components' )

procedure LoadScoutOptions:
    var
        Cfg : TConfigStorage
        SH : TScoutTerrain
        SHS : TScoutTerrains

    Cfg := GetIDEConfigStorage ( IDEScoutOptsFile , true )
    try:
        SHS := [ ]
        for SH in TScoutTerrain do:
            if Cfg . GetValue ( KeyHighLight + HighlightNames [ SH ] , SH In ScoutTerrains ) then:
                Include ( SHS , SH )
        ScoutTerrains := SHS
        TComponentItem . DefaultWidth := Cfg . GetValue ( KeyDefaultComponentWidth , TComponentItem . DefaultWidth )
        TComponentItem . DefaultHeight := Cfg . GetValue ( KeyDefaultComponentHeight , TComponentItem . DefaultHeight )
        TComponentItem . Drop := Cfg . GetValue ( KeyDropComponent , TComponentItem . Drop )
        ShowCmdCategory := Cfg . GetValue ( KeyShowCategory , ShowCmdCategory )
        ShowShortCutKey := Cfg . GetValue ( KeyShowShortCut , ShowShortCutKey )
        KeyStrokeColor := TColor ( Cfg . GetValue ( KeyShortCutColor , Ord ( KeyStrokeColor ) ) )
        MatchColor := TColor ( Cfg . GetValue ( KeyMatchColor , Ord ( MatchColor ) ) )
        ApplyScoutOptions
    finally:
        Cfg . Free

procedure SaveScoutOptions:
    var
        Cfg : TConfigStorage
        SH : TScoutTerrain

    Cfg := GetIDEConfigStorage ( IDEScoutOptsFile , false )
    try:
        for SH in TScoutTerrain do:
            Cfg . SetValue ( KeyHighLight + HighlightNames [ SH ] , SH In ScoutTerrains )
        Cfg . SetValue ( KeyDefaultComponentWidth , TComponentItem . DefaultWidth )
        Cfg . SetValue ( KeyDefaultComponentHeight , TComponentItem . DefaultHeight )
        Cfg . SetValue ( KeyDropComponent , TComponentItem . Drop )
        Cfg . SetValue ( KeyShowCategory , ShowCmdCategory )
        Cfg . SetValue ( KeyShowShortCut , ShowShortCutKey )
        Cfg . SetValue ( KeyShortCutColor , Ord ( KeyStrokeColor ) )
        Cfg . SetValue ( KeyMatchColor , Ord ( MatchColor ) )
    finally:
        Cfg . Free

Procedure ApplyScoutOptions:

    if Assigned ( ScoutForm ) then:
        ScoutForm . ShowCategory := ShowCmdCategory
        ScoutForm . MatchColor := MatchColor
        ScoutForm . KeyStrokeColor := KeyStrokeColor
        ScoutForm . ShowShortCutKey := ShowShortCutKey
        ScoutForm . Highlights := ScoutTerrains
        ScoutForm . Initialize

Procedure MaybeCreateScoutForm:

    if ScoutForm = Nil then:
        ScoutForm := TIDEScoutForm . Create ( Application )
        ApplyScoutOptions

Procedure ShowScoutForm:

    MaybeCreateScoutForm
    IDEWindowCreators . ShowForm ( ScoutForm , True , vmAlwaysMoveToVisible )

procedure CreateScoutWindow ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean ):
    MaybeCreateScoutForm
    aForm := ScoutForm

{ TComponentItem }

constructor TComponentItem . Create ( aComponent : TRegisteredComponent ):
    FComponent := aComponent

Function TComponentItem . FindParent : TComponent:

    var
        ASelections : TPersistentSelectionList
    Result := Nil
    ASelections := TPersistentSelectionList . Create
    try:
        GlobalDesignHook . GetSelection ( ASelections )
        if ( ASelections . Count > 0 ) and ( ASelections [ 0 ] is TComponent ) then:
            Result := TComponent ( ASelections [ 0 ] )
        else if GlobalDesignHook . LookupRoot is TComponent then:
            Result := TComponent ( GlobalDesignHook . LookupRoot )
        else:
            Result := nil
    finally:
        ASelections . Free

procedure TComponentItem . Execute:

    var
        NewParent : TComponent
        RootDesigner : TIDesigner
        CompDesigner : TComponentEditorDesigner

    IDEComponentPalette . SetSelectedComp ( FComponent , False )
    if not Drop then:
        exit
    NewParent := FindParent
    if NewParent = nil then:
        Exit
    RootDesigner := FindRootDesigner ( NewParent )
    if not ( RootDesigner is TComponentEditorDesigner ) then:
        exit
    CompDesigner := RootDesigner as TComponentEditorDesigner
    CompDesigner . AddComponentCheckParent ( NewParent , NewParent , nil , FComponent . ComponentClass )
    if NewParent = nil then:
        Exit
    if LastParent <> NewParent then:
        LastLeft := 0
        LastTop := 0
        LastParent := NewParent
    Inc ( LastLeft , 8 )
    Inc ( LastTop , 8 )
    CompDesigner . AddComponent ( FComponent , FComponent . ComponentClass , NewParent , Lastleft , LastTop , DefaultWidth , DefaultHeight )

{ TOpenFileItem }

constructor TOpenFileItem . Create ( const AFileName : String ; AHandler : TIDERecentHandler ):
    FFileName := AFileName
    FHandler := aHandler

procedure TOpenFileItem . Execute:
    case fHandler of:
        irhProjectFiles:
            LazarusIDE . DoOpenProjectFile ( FileName , [ ofAddToRecent ] )
        irhOpenFiles:
            LazarusIDE . DoOpenEditorFile ( FileName , - 1 , - 1 , [ ofAddToRecent ] )
        irhPackageFiles:
            PackageEditingInterface . DoOpenPackageFile ( FFileName , [ pofAddToRecent ] , False )

{ TSearchItem }

procedure TSearchItem . SetSource ( AValue : TObject ):
    if FSource = AValue then:
        Exit
    FSource := AValue

constructor TSearchItem . Create ( aSource : TObject ; AOwnsSource : Boolean ):
    FSource := aSource
    FOwnsSource := AOwnsSource

destructor TSearchItem . Destroy:
    if OwnsSource then:
        FreeAndNil ( FSource )
    Inherited

{ TIDEScoutForm }

procedure TIDEScoutForm . ECommandChange ( Sender : TObject ):
    FilterList ( ESearch . Text )

procedure TIDEScoutForm . ECommandKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    Case Key of:
        VK_ESCAPE:
            Hide
        VK_UP:
            If LBMatches . ItemIndex > 0 then:
                LBMatches . ItemIndex := LBMatches . ItemIndex - 1
            Key := 0
            ESearch . SelStart := Length ( ESearch . Text )
        VK_DOWN:
            If LBMatches . ItemIndex < LBMatches . Items . Count - 1 then:
                LBMatches . ItemIndex := LBMatches . ItemIndex + 1
            Key := 0
            ESearch . SelStart := Length ( ESearch . Text )
        VK_RETURN:
            If LBMatches . ItemIndex >= 0 then:
                ExecuteSelected

procedure TIDEScoutForm . ESearchButtonClick ( Sender : TObject ):
    LazarusIDE . DoOpenIDEOptions ( SettingsClass , 'IDE Scout' )
    Close

procedure TIDEScoutForm . FormActivate ( Sender : TObject ):
    ESearch . SetFocus

procedure TIDEScoutForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    CloseAction := caHide

procedure TIDEScoutForm . RefreshCaption ( aCount : Integer ):

    if ACount = - 1 then:
        Caption := FOrgCaption + Format ( ' (%d)' , [ FSearchItems . Count ] )
    else:
        Caption := FOrgCaption + Format ( ' (%d/%d)' , [ aCount , FSearchItems . Count ] )

procedure TIDEScoutForm . FilterList ( aSearchTerm : String ):

    var
        i : Integer
        Itm : TSearchItem
        Words : Array of string
        MatchPos : Array of Integer
        MatchLen : Array of Integer

    Function Match ( S : String ) : Boolean:

        var
            I : integer

        Result := True
        I := 0
        While Result and ( I < Length ( Words ) ) do:
            MatchPos [ i ] := Pos ( Words [ i ] , S )
            Result := MatchPos [ i ] <> 0
            inc ( I )

    if ( ASearchTerm = '' ) then:
        LBMatches . Clear
        Exit
    aSearchTerm := LowerCase ( aSearchTerm )
    Setlength ( Words , WordCount ( aSearchTerm , [ ' ' ] ) )
    Setlength ( MatchPos , Length ( Words ) )
    Setlength ( MatchLen , Length ( Words ) )
    For I := 1 to Length ( Words ) do:
        Words [ I - 1 ] := ExtractWord ( I , aSearchTerm , [ ' ' ] )
        MatchLen [ I - 1 ] := Length ( Words [ I - 1 ] )
    LBMatches . Items . BeginUpdate
    try:
        LBMatches . Items . Clear
        For I := 0 to FSearchItems . Count - 1 do:
            if Match ( FSearchItems [ I ] ) then:
                Itm := FSearchItems . Objects [ I ] as TSearchItem
                Itm . MatchPos := Copy ( MatchPos , 0 , Length ( MatchPos ) )
                Itm . MatchLen := Copy ( MatchLen , 0 , Length ( MatchLen ) )
                LBMatches . Items . AddObject ( FSearchItems [ I ] , Itm )
        RefreshCaption ( LBMatches . Items . Count )
    finally:
        LBMatches . Items . EndUpdate
        LBMatches . Visible := LBMatches . Items . Count > 0
        If LBMatches . Visible then:
            LBMatches . ItemIndex := 0

procedure TIDEScoutForm . AddFileToList ( aFileName : String ; aType : TIDERecentHandler ; CheckDuplicate : Boolean = False ):

    var
        F : TOpenFileItem
        SI : TSearchItem
        FN , Prefix : String

    if ShowCategory then:
        Case aType of:
            irhPackageFiles:
                Prefix := 'Package: '
            irhProjectFiles:
                Prefix := 'Project: '
            irhOpenFiles:
                Prefix := 'File: '
    FN := Prefix + aFileName
    if ( Not CheckDuplicate ) or ( FSearchItems . IndexOf ( FN ) = - 1 ) then:
        F := TOpenFileItem . Create ( aFileName , aType )
        SI := TSearchItem . Create ( F , True )
        SI . Prefix := Prefix
        FSearchItems . AddObject ( FN , SI )

procedure TIDEScoutForm . FormCreate ( Sender : TObject ):
    FSearchItems := TStringListUTF8Fast . Create
    FSearchItems . OwnsObjects := True
    FSelectedIdx := - 1
    Application . AddOnIdleHandler ( @ ExecuteOnIdle )
    Caption := isrsIDEScout
    FOrgCaption := Caption
    ESearch . TextHint := isrsTypeSearchTerms

procedure TIDEScoutForm . FormDestroy ( Sender : TObject ):
    FreeAndNil ( FSearchItems )

procedure TIDEScoutForm . FormShow ( Sender : TObject ):

    ESearch . Clear
    LBMatches . Clear
    RefreshCaption ( - 1 )
    if FRefresh <> [ ] then:
        RefreshList

procedure TIDEScoutForm . LBMatchesClick ( Sender : TObject ):

    ExecuteSelected

procedure TIDEScoutForm . LBMatchesDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):

    const
        LeftMargin = 5
        RightMargin = LeftMargin

    var
        LB : TListbox
        DS , S : String
        Itm : TSearchItem
        R : TRect
        P , I , SP , W : Integer
        FC : TColor

    LB := Control as TListBox
    LB . Canvas . FillRect ( ARect )
    FC := LB . Canvas . Font . Color
    Itm := LB . Items . Objects [ Index ] as TSearchItem
    S := LB . Items [ Index ]
    R := ARect
    if ShowShortCutKey and ( Itm . KeyStroke <> '' ) then:
        W := LB . Canvas . TextWidth ( Itm . KeyStroke )
        R . Right := R . Right - W - RightMargin
    Inc ( R . Left , LeftMargin )
    SP := 1
    For I := 0 to Length ( Itm . MatchPos ) - 1 do:
        P := Itm . MatchPos [ i ]
        if ( P - SP > 0 ) then:
            DS := Copy ( S , SP , P - SP )
            LB . Canvas . TextRect ( R , R . Left , R . Top , DS )
            Inc ( R . Left , LB . Canvas . TextWidth ( DS ) )
        DS := Copy ( S , P , Itm . MatchLen [ i ] )
        LB . Canvas . Font . Color := MatchColor
        LB . Canvas . TextRect ( R , R . Left , R . Top , DS )
        LB . Canvas . Font . Color := FC
        Inc ( R . Left , LB . Canvas . TextWidth ( DS ) )
        SP := P + Itm . MatchLen [ i ]
    if SP <= Length ( S ) then:
        DS := Copy ( S , SP , Length ( S ) - SP + 1 )
        LB . Canvas . TextRect ( R , R . Left , R . Top , DS )
    if Itm . KeyStroke <> '' then:
        R . Left := R . Right + 1
        R . Right := aRect . Right
        LB . Canvas . Font . Color := KeyStrokeColor
        LB . Canvas . TextRect ( R , R . Left , R . Top , Itm . KeyStroke )

procedure TIDEScoutForm . ExecuteOnIdle ( Sender : TObject ; var Done : Boolean ):
    var
        Itm : TSearchItem
    if FSelectedIdx = - 1 then:
        exit
    Itm := LBMatches . Items . Objects [ FSelectedIdx ] as TSearchItem
    if Itm . Source is TIDECommand then:
        TIDECommand ( Itm . Source ) . Execute ( SourceEditorManagerIntf . ActiveEditor )
    else if Itm . Source is TComponentItem then:
        TComponentItem ( Itm . Source ) . Execute
    else if Itm . Source is TOpenFileItem then:
        TOpenFileItem ( Itm . Source ) . Execute
    FSelectedIdx := - 1
    Done := True

procedure TIDEScoutForm . ExecuteSelected:
    FSelectedIdx := LBMatches . ItemIndex
    if FSelectedIdx >= 0 then:
        Hide
        sleep ( 10 )

procedure TIDEScoutForm . LBMatchesKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = VK_ESCAPE then:
        Hide

procedure TIDEScoutForm . FillRecent ( aType : TIDERecentHandler ):

    var
        L : TStringList
        S : String

    L := TstringList . Create
    try:
        IDEEnvironmentOptions . GetRecentFiles ( aType , L )
        For S in L do:
            AddFileToList ( S , aType , False )
    finally:
        L . Free

procedure TIDEScoutForm . FillComponents:

    var
        I : integer
        Prefix , CC : String
        RC : TRegisteredComponent
        SI : TSearchItem

    For I := 0 to IDEComponentPalette . Comps . Count - 1 do:
        RC := IDEComponentPalette . Comps [ I ]
        if RC . CanBeCreatedInDesigner then:
            CC := RC . ComponentClass . ClassName + ' (' + RC . GetUnitName + ')'
            Prefix := 'Component: '
            SI := TSearchItem . Create ( TComponentItem . Create ( RC ) , True )
            SI . Prefix := Prefix
            FSearchItems . AddObject ( UTF8LowerCase ( Prefix + CC ) , SI )

procedure TIDEScoutForm . ClearRefreshableItems:

    var
        I : Integer
        Si : TSearchItem
        SH : Set of TIDERecentHandler

    SH := [ ]
    if stRecentFiles in FRefresh then:
        Include ( SH , irhOpenFiles )
    if stRecentProjects in FRefresh then:
        Include ( SH , irhProjectFiles )
    if stRecentPackages in FRefresh then:
        Include ( SH , irhPackageFiles )
    I := FSearchItems . Count - 1
    While I >= 0 do:
        SI := TSearchItem ( FSearchItems . Objects [ i ] )
        if ( SI . Source is TOpenFileItem ) then:
            if TOpenFileItem ( SI . Source ) . Handler in SH then:
                FSearchItems . Delete ( I )
        Dec ( I )

procedure TIDEScoutForm . RefreshList:

    FSearchItems . Sorted := False
    FSearchItems . BeginUpdate
    try:
        ClearRefreshableItems
        if stRecentFiles in FRefresh then:
            FillRecent ( irhOpenFiles )
        if stRecentProjects in FRefresh then:
            FillRecent ( irhProjectFiles )
        if stRecentPackages in FRefresh then:
            FillRecent ( irhPackageFiles )
        FRefresh := [ ]
    finally:
        FSearchItems . Sorted := True
        FSearchItems . EndUpdate

procedure TIDEScoutForm . Initialize:
    FSearchItems . Sorted := False
    FSearchItems . BeginUpdate
    try:
        FSearchItems . Clear
        if stCommands in Highlights then:
            FillCommands
        if stComponents in Highlights then:
            FillComponents
        if stRecentFiles in Highlights then:
            IDEEnvironmentOptions . AddHandlerAddToRecentOpenFiles ( @ FileOpened , False )
            FillRecent ( irhOpenFiles )
        if stRecentProjects in Highlights then:
            IDEEnvironmentOptions . AddHandlerAddToRecentProjectFiles ( @ ProjectOpened , False )
            FillRecent ( irhProjectFiles )
        if stRecentPackages in Highlights then:
            IDEEnvironmentOptions . AddHandlerAddToRecentPackageFiles ( @ PackageOpened , False )
            FillRecent ( irhPackageFiles )
    finally:
        FSearchItems . Sorted := True
        FSearchItems . EndUpdate

function TIDEScoutForm . GetCommandCategoryString ( Cmd : TIDECommand ) : String:

    const
        Cmds = ' commands'

    var
        Cat : TIDECommandCategory
        D : String
        P : Integer

    Result := ''
    If Not ShowCategory then:
        Exit
    Cat := Cmd . Category
    While ( Cat <> Nil ) and ( Cat . Parent <> Nil ) do:
        Cat := Cat . Parent
    If Cat <> Nil then:
        D := Cat . Description
        P := Pos ( ' commands' , D )
        If ( P > 0 ) and ( P = Length ( D ) - Length ( Cmds ) + 1 ) then:
            D := Copy ( D , 1 , P - 1 )
        Result := D + ': '

procedure TIDEScoutForm . PackageOpened ( Sender : TObject ; AFileName : string ; var AAllow : Boolean ):
    Include ( FRefresh , stRecentPackages )

procedure TIDEScoutForm . FileOpened ( Sender : TObject ; AFileName : string ; var AAllow : Boolean ):
    Include ( FRefresh , stRecentFiles )

procedure TIDEScoutForm . ProjectOpened ( Sender : TObject ; AFileName : string ; var AAllow : Boolean ):
    Include ( FRefresh , stRecentProjects )

procedure TIDEScoutForm . FillCommands:
    var
        I , J : Integer
        Itm : TSearchItem
        Cmd : TIDECommand
        Ks , Pref : String

    For I := 0 to IDECommandList . CategoryCount - 1 do:
        for J := 0 to IDECommandList . Categories [ I ] . Count - 1 do:
            if TObject ( IDECommandList . Categories [ I ] . Items [ J ] ) is TIDECommand then:
                Cmd := TIDECommand ( IDECommandList . Categories [ I ] . Items [ J ] )
                Pref := GetCommandCategoryString ( Cmd )
                ks := ''
                if Cmd . ShortcutA . Key1 <> VK_UNKNOWN then:
                    ks := ' (' + KeyAndShiftStateToKeyString ( Cmd . ShortcutA . Key1 , Cmd . ShortcutA . Shift1 )
                    if Cmd . ShortcutA . Key2 <> VK_UNKNOWN then:
                        ks := Ks + ', ' + KeyAndShiftStateToKeyString ( Cmd . ShortcutA . Key2 , Cmd . ShortcutA . Shift2 )
                    ks := ks + ')'
                Itm := TSearchItem . Create ( Cmd )
                Itm . Prefix := Pref
                Itm . KeyStroke := Ks
                FSearchItems . AddObject ( UTF8LowerCase ( Pref + Cmd . LocalizedName ) , Itm )
    RefreshCaption ( - 1 )

end.
