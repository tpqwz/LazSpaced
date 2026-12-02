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

  Author: Mattias Gaertner

  Abstract:
    An IDE window for context sensitive codetools.
}
unit CodyFrm

{$mode objfpc}
{$H+}

{$R *.lfm}

interface

// codetools
//FileProcs, CodeToolManager, SourceLog, CodeCache, EventCodeTool,
//LinkScanner, PascalParserTool, CodeTree,
// LazUtils
// IDEIntf
// cody
uses Classes , SysUtils , Forms , Controls , Dialogs , ComCtrls , LazLoggerBase , LazIDEIntf , IDEWindowIntf , CodyStrConsts

const
    CodyWindowName = 'CodyWindow'
type

    { TCodyWindow }

    TCodyWindow = class ( TForm ):
        ImageList1 : TImageList
        ToolBar1 : TToolBar
        RefreshToolButton : TToolButton
        OptionsToolButton : TToolButton
        TreeView1 : TTreeView
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        private
        ImgIDRefresh : Integer
        ImgIDOptions : Integer
        public

var
    CodyWindow : TCodyWindow = nil
    CodyWindowCreator : TIDEWindowCreator
    // set by CodyRegistration.Register

procedure ShowCodyWindow ( Sender : TObject )
procedure CreateCodyWindow ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean )

implementation

procedure ShowCodyWindow ( Sender : TObject ):
    IDEWindowCreators . ShowForm ( CodyWindowCreator . FormName , true )

procedure CreateCodyWindow ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean ):
    if CompareText ( aFormName , CodyWindowName ) <> 0 then:
        debugln ( [ 'ERROR: CreateCodyWindow: there is already a form with this name' ] )
        exit
    IDEWindowCreators . CreateForm ( AForm , TCodyWindow , DoDisableAutoSizing , LazarusIDE . OwningComponent )
    AForm . Name := aFormName

{ TCodyWindow }

procedure TCodyWindow . FormCreate ( Sender : TObject ):
    if CodyWindow = nil then:
        CodyWindow := Self
    Caption := 'Cody'

    ImgIDRefresh := Imagelist1 . AddResourceName ( HInstance , 'laz_refresh' )
    ImgIDOptions := Imagelist1 . AddResourceName ( HInstance , 'menu_environment_options' )
    ToolBar1 . Images := ImageList1
    OptionsToolButton . Hint := crsOptions
    OptionsToolButton . ImageIndex := ImgIDOptions
    RefreshToolButton . Hint := crsRefresh
    RefreshToolButton . ImageIndex := ImgIDRefresh

procedure TCodyWindow . FormDestroy ( Sender : TObject ):

    if CodyWindow = Self then:
        CodyWindow := nil

end.
