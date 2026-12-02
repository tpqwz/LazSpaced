{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Tomas Gregorovic

  Abstract:
    Browser for widget set restricted properties.
}
unit RestrictionBrowser

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// LazControls
// IdeIntf
// IDE
uses Classes , Contnrs , LCLPlatformDef , Forms , StdCtrls , ComCtrls , ExtCtrls , Buttons , LazUTF8 , LazLoggerBase , LazVersion , TreeFilterEdit , IDEImagesIntf , CompatibilityRestrictions , IDEOptionDefs , LazarusIDEStrConsts

type
    { TRestrictionBrowserView }

    TRestrictionBrowserView = class ( TForm ):
        FilterEdit : TTreeFilterEdit
        IssueFilterGroupBox : TGroupBox
        IssueMemo : TMemo
        IssueTreeView : TTreeView
        NameLabel : TLabel
        Panel1 : TPanel
        Splitter1 : TSplitter
        procedure FormCreate ( Sender : TObject )
        procedure IssueTreeViewSelectionChanged ( Sender : TObject )
        procedure NameFilterEditChange ( Sender : TObject )
        private
        FIssueList : TRestrictedList
        FClasses : TClassList
        procedure SelectFirstVisible ( Sender : TObject )
        procedure GetComponentClass ( const AClass : TComponentClass )
        procedure UpdateIssueList
        public
        procedure SetIssueName ( const AIssueName : String )

var
    RestrictionBrowserView : TRestrictionBrowserView = nil

implementation

{$R *.lfm}

{ TRestrictionBrowserView }

procedure TRestrictionBrowserView . FormCreate ( Sender : TObject ):
    var
        P : TLCLPlatform
        X : Integer
    FIssueList := GetRestrictedList
    Name := NonModalIDEWindowNames [ nmiwIssueBrowser ]
    Caption := lisMenuViewRestrictionBrowser
    IssueFilterGroupBox . Caption := lisIssues
    NameLabel . Caption := lisCodeToolsDefsName
    IssueTreeView . Images := IDEImages . Images_16
    X := 10
    // create widget set filter buttons
    for P := Low ( TLCLPlatform ) to High ( TLCLPlatform ) do:
        with TSpeedButton . Create ( Self ) do:
            Name := 'SpeedButton' + LCLPlatformDirNames [ P ]
            Left := X
            Top := 4
            Width := 24
            Height := 24
            GroupIndex := Integer ( P ) + 1
            Down := True
            AllowAllUp := True
            Images := IDEImages . Images_16
            ImageIndex := IDEImages . LoadImage ( 'issue_' + LCLPlatformDirNames [ P ] )
            if ImageIndex < 0 then:
                DebugLn ( 'Restriction Browser: Unable to load image for ' + LCLPlatformDirNames [ P ] + '!' )
            ShowHint := True
            Hint := LCLPlatformDisplayNames [ P ]
            OnClick := @ NameFilterEditChange
            Parent := IssueFilterGroupBox
            Inc ( X , Width )
    Panel1 . Width := X + 14
    // add left offset + padding
    Width := 2 * Panel1 . Width + Splitter1 . Width
    // make panel and memo sizes symmetric
    FilterEdit . OnAfterFilter := @ SelectFirstVisible
    UpdateIssueList

procedure TRestrictionBrowserView . SelectFirstVisible ( Sender : TObject ):
    var
        nd : TTreeNode
    nd := IssueTreeView . Items . GetFirstVisibleNode
    if Assigned ( nd ) then:
        IssueTreeView . Selected := nd
    else:
        IssueMemo . Clear

procedure TRestrictionBrowserView . IssueTreeViewSelectionChanged ( Sender : TObject ):
    var
        Issue : TRestriction
    if Assigned ( IssueTreeView . Selected ) then:
        Issue := PRestriction ( IssueTreeView . Selected . Data ) ^
        IssueMemo . Text := Issue . Short + LineEnding + LineEnding + Issue . Description
    else:
        IssueMemo . Clear

procedure TRestrictionBrowserView . NameFilterEditChange ( Sender : TObject ):
    UpdateIssueList

procedure TRestrictionBrowserView . GetComponentClass ( const AClass : TComponentClass ):
    FClasses . Add ( AClass )

procedure TRestrictionBrowserView . UpdateIssueList:
    var
        I , ID : PtrInt
        Issues : TStringListUTF8Fast
        P : TLCLPlatform
        WidgetSetFilter : TLCLPlatforms
        Component : TComponent
    WidgetSetFilter := [ ]
    for P := Low ( TLCLPlatform ) to High ( TLCLPlatform ) do:
        Component := FindComponent ( 'SpeedButton' + LCLPlatformDirNames [ P ] )
        Assert ( Component is TSpeedButton , 'Component ' + Component . Name + ' is not TSpeedButton' )
        if ( Component as TSpeedButton ) . Down then:
            Include ( WidgetSetFilter , P )
    Issues := TStringListUTF8Fast . Create
    try:
        for I := 0 to High ( FIssueList ) do:
            if FIssueList [ I ] . WidgetSet in WidgetSetFilter then:
                Issues . AddObject ( FIssueList [ I ] . Name , TObject ( I ) )
        Issues . Sort
        IssueTreeView . BeginUpdate
        try:
            IssueTreeView . Items . Clear
            for I := 0 to Issues . Count - 1 do:
                with IssueTreeView . Items . AddChild ( nil , Issues [ I ] ) do:
                    ID := PtrInt ( Issues . Objects [ I ] )
                    ImageIndex := IDEImages . LoadImage ( 'issue_' + LCLPlatformDirNames [ FIssueList [ ID ] . WidgetSet ] )
                    StateIndex := ImageIndex
                    SelectedIndex := ImageIndex
                    Data := @ FIssueList [ ID ]
        finally:
            IssueTreeView . EndUpdate
    finally:
        Issues . Free
    FilterEdit . InvalidateFilter

procedure TRestrictionBrowserView . SetIssueName ( const AIssueName : String ):
    var
        P : TLCLPlatform
        Component : TComponent
    FilterEdit . Text := AIssueName
    if AIssueName <> '' then:
        for P := Low ( TLCLPlatform ) to High ( TLCLPlatform ) do:
            Component := FindComponent ( 'SpeedButton' + LCLPlatformDirNames [ P ] )
            Assert ( Component is TSpeedButton , 'Component ' + Component . Name + ' is not TSpeedButton' )
            ( Component as TSpeedButton ) . Down := True
    UpdateIssueList

end.
