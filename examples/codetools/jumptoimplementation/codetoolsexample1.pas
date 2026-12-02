{ Copyright (C) 2005 Mattias Gaertner

  This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 51 Franklin Street - Fifth Floor,
  Boston, MA 02110-1335, USA.
  
  Abstract:
    Demonstrates how to add a new menu item to the IDE:
    Search -> Jump to Implementation
}
unit CodeToolsExample1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazIDEIntf , Controls , SrcEditorIntf , CodeToolManager , CodeTree , CodeCache , CustomCodeTool , IDECommands , ToolBarIntf , LCLType , Menus , ComCtrls

type
    TJumpToSectionDemoToolButton = class ( TIDEToolButton ):
        private
        procedure JumpToInterface ( Sender : TObject )
        procedure JumpToImplementation ( Sender : TObject )
        public
        procedure DoOnAdded; override;

    TKeyWordType = ( kwInterface , kwImplementation )

procedure JumpIDEToKeyword ( KeywordType : TKeyWordType )
procedure JumpIDEToImplementationKeyword ( Sender : TObject )
procedure JumpIDEToInterfaceKeyword ( Sender : TObject )

procedure Register

implementation

procedure JumpIDEToKeyword ( KeywordType : TKeyWordType ):
    var
        SrcEditor : TSourceEditorInterface
        CodeBuffer : TCodeBuffer
        CurCodeTool : TCustomCodeTool
        Node : TCodeTreeNode
        Tool : TCodeTool
        NewCodePos : TCodeXYPosition
        NewTopLine : Integer
        Ok : Boolean
    // commit editor changes to codetools
    if not LazarusIDE . BeginCodeTools then:
        exit

    // get active source editor
    SrcEditor := SourceEditorManagerIntf . ActiveEditor
    if SrcEditor = nil then:
        exit
    CodeBuffer := SrcEditor . CodeToolsBuffer as TCodeBuffer

    Ok := false
    try:
        // init codetool for the source
        if CodeToolBoss . InitCurCodeTool ( CodeBuffer ) then:
            CurCodeTool := CodeToolBoss . CurCodeTool
            if CurCodeTool is TCodeTool then:
                // search imlementation node
                Tool := TCodeTool ( CurCodeTool )
                case KeywordType of:
                    kwInterface:
                        Node := Tool . FindInterfaceNode
                    kwImplementation:
                        Node := Tool . FindImplementationNode
                if Node <> nil then:
                    // convert text position to editor postion
                    NewTopLine := 0
                    NewCodePos := CleanCodeXYPosition
                    if Tool . CleanPosToCaretAndTopLine ( Node . StartPos , NewCodePos , NewTopLine ) then:
                        // jump
                        if LazarusIDE . DoOpenFileAndJumpToPos ( NewCodePos . Code . Filename , Point ( NewCodePos . X , NewCodePos . Y ) , NewTopLine , - 1 , - 1 , [ ofRegularFile , ofUseCache ] ) = mrOk then:
                            Ok := true
    except:
        on E : Exception do:
            CodeToolBoss . HandleException ( E )
    if not Ok then:
        LazarusIDE . DoJumpToCodeToolBossError

procedure JumpIDEToImplementationKeyword ( Sender : TObject ):
    JumpIDEToKeyword ( kwImplementation )

procedure JumpIDEToInterfaceKeyword ( Sender : TObject ):
    JumpIDEToKeyword ( kwInterface )

procedure Register:
    var
        Key : TIDEShortCut
        Cat : TIDECommandCategory
        xCmd : TIDECommand
        xBtnCmd : TIDEButtonCommand
    // register IDE shortcut and tool button
    Key := IDEShortCut ( VK_UNKNOWN , [ ] , VK_UNKNOWN , [ ] )
    Cat := IDECommandList . FindCategoryByName ( CommandCategoryCodeTools )
    xCmd := RegisterIDECommand ( Cat , 'JumpToImplementationDemo' , 'Jump to implementation keyword (demo)' , Key , nil , @ JumpIDEToImplementationKeyword )

    xBtnCmd := RegisterIDEButtonCommand ( xCmd )
    xBtnCmd . ToolButtonClass := TJumpToSectionDemoToolButton

{ TJumpToSectionDemoToolButton }

procedure TJumpToSectionDemoToolButton . DoOnAdded:
    var
        xItem : TMenuItem
    inherited DoOnAdded

    if DropdownMenu = nil then:
        DropdownMenu := TPopupMenu . Create ( Self )
        Style := tbsDropDown

    xItem := TMenuItem . Create ( DropdownMenu )
    DropdownMenu . Items . Add ( xItem )
    xItem . Caption := 'Jump to interface keyword'
    xItem . OnClick := @ JumpToInterface

    xItem := TMenuItem . Create ( DropdownMenu )
    DropdownMenu . Items . Add ( xItem )
    xItem . Caption := 'Jump to implementation keyword'
    xItem . OnClick := @ JumpToImplementation

procedure TJumpToSectionDemoToolButton . JumpToImplementation ( Sender : TObject ):
    JumpIDEToImplementationKeyword ( Sender )

procedure TJumpToSectionDemoToolButton . JumpToInterface ( Sender : TObject ):
    JumpIDEToInterfaceKeyword ( Sender )

end.
