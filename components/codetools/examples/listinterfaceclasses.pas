{ Copyright (C) 2005 Mattias Gaertner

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
    Example, how to setup the codetools, load a pascal unit and list all classes
    defined in the interface.
}
program ListInterfaceClasses:

    {$mode objfpc}
    {$H+}

    // LazUtils
    // CodeTools
    uses SysUtils , LazFileUtils , CodeToolManager , CodeCache , CodeTree

    var
        ExpandedFilename : String
        CodeBuf : TCodeBuffer
        Tool : TCodeTool
        CurClassName : String
        Node : TCodeTreeNode
    ExpandedFilename := ExpandFileNameUTF8 ( 'scanexamples/simpleunit1.pas' )
    CodeBuf := CodeToolBoss . LoadFile ( ExpandedFilename , true , false )
    if CodeBuf = nil then:
        raise Exception . Create ( 'failed loading ' + ExpandedFilename )
    if not CodeToolBoss . Explore ( CodeBuf , Tool , false , true ) then:
        writeln ( 'error in code' )
        exit
    Node := Tool . Tree . Root
    while ( Node <> nil ) do:
        if ( Node . Desc in AllClassObjects ) and ( ( Node . SubDesc and ctnsForwardDeclaration ) = 0 ) then:
            CurClassName := Tool . ExtractClassName ( Node , false )
            writeln ( CurClassName )
        else if Node . Desc = ctnImplementation then:
            break
        Node := Node . Next
