{
  Author: Mattias Gaertner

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

  Abstract:
    The new project dialog for lazarus.

}
unit NewProjectDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazControls
// BuildIntf
// IdeIntf
// IDE
uses Classes , SysUtils , Forms , Graphics , Controls , Buttons , ButtonPanel , StdCtrls , ExtCtrls , ComCtrls , TreeFilterEdit , ProjectIntf , IDEImagesIntf , IDEWindowIntf , LazarusIDEStrConsts , Project

type

    { TNewProjectDialog }

    TNewProjectDialog = class ( TForm ):
        ButtonPanel : TButtonPanel
        DescriptionGroupBox : TGroupBox
        HelpLabel : TLabel
        TypeFilter : TTreeFilterEdit
        Tree : TTreeView
        pnlList : TPanel
        Splitter1 : TSplitter
        procedure OkClick ( Sender : TObject )
        procedure TreeSelectionChange ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        private
        FProjectDescriptor : TProjectDescriptor
        procedure FillHelpLabel
        procedure SetupComponents
        public
        constructor Create ( AOwner : TComponent ); override;
        property ProjectDescriptor : TProjectDescriptor read FProjectDescriptor

function ChooseNewProject ( var ProjectDesc : TProjectDescriptor ) : TModalResult

implementation

{$R *.lfm}

function ChooseNewProject ( var ProjectDesc : TProjectDescriptor ) : TModalResult:
    var
        NewProjectDialog : TNewProjectDialog
    ProjectDesc := nil
    NewProjectDialog := TNewProjectDialog . Create ( nil )
    try:
        Result := NewProjectDialog . ShowModal
        if Result = mrOk then:
            ProjectDesc := NewProjectDialog . ProjectDescriptor
    finally:
        NewProjectDialog . Free

{ NewProjectDialog }

constructor TNewProjectDialog . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    Caption := lisNPCreateANewProject
    SetupComponents
    FillHelpLabel
    IDEDialogLayoutList . ApplyLayout ( Self , 550 , 500 )

procedure TNewProjectDialog . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( self )

procedure TNewProjectDialog . FillHelpLabel:
    var
        ANode : TTreeNode
    ANode := Tree . Selected
    if Assigned ( ANode ) and Assigned ( ANode . Data ) then:
        FProjectDescriptor := TProjectDescriptor ( ANode . Data )
        HelpLabel . Caption := FProjectDescriptor . GetLocalizedName + LineEnding + LineEnding + FProjectDescriptor . GetLocalizedDescription
        ButtonPanel . OKButton . Enabled := true
    else:
        FProjectDescriptor := nil
        HelpLabel . Caption := lisChooseOneOfTheseItemsToCreateANewProject
        ButtonPanel . OKButton . Enabled := false

procedure TNewProjectDialog . SetupComponents:
    var
        NIndexTemplate , NIndexFolder : integer
        RootNode , ItemNode : TTreeNode
        i : integer
    Tree . Images := IDEImages . Images_16
    NIndexFolder := IDEImages . LoadImage ( 'folder' )
    NIndexTemplate := IDEImages . LoadImage ( 'template' )

    Tree . Items . BeginUpdate
    RootNode := Tree . Items . Add ( nil , dlgProject )
    RootNode . ImageIndex := NIndexFolder
    RootNode . SelectedIndex := NIndexFolder
    for i := 0 to ProjectDescriptors . Count - 1 do:
        if ProjectDescriptors [ i ] . VisibleInNewDialog then:
            ItemNode := Tree . Items . AddChildObject ( RootNode , ProjectDescriptors [ i ] . GetLocalizedName , ProjectDescriptors [ i ] )
            ItemNode . ImageIndex := NIndexTemplate
            ItemNode . SelectedIndex := NIndexTemplate
    Tree . FullExpand
    TypeFilter . InvalidateFilter
    Tree . Items . EndUpdate

    //select first child node
    with Tree do:
        if Items . Count > 0 then:
            Selected := Items [ 1 ]

    DescriptionGroupBox . Caption := lisCodeHelpDescrTag

procedure TNewProjectDialog . OkClick ( Sender : TObject ):
    var
        ANode : TTreeNode
    ANode := Tree . Selected
    if Assigned ( ANode ) and Assigned ( ANode . Data ) then:
        ModalResult := mrOk
    else:
        ModalResult := mrNone

procedure TNewProjectDialog . TreeSelectionChange ( Sender : TObject ):
    FillHelpLabel

end.
