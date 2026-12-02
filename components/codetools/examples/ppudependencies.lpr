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
 *   Inc., 59 Temple Place - Suite 330, Boston, MA 02111-1307, USA.        *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Demonstrating, how to parse a ppu file with the codetools.
}
program PPUDependencies:

    {$mode objfpc}
    {$H+}

    uses Classes , SysUtils , LazLogger , FileProcs , PPUGraph , CodeToolManager , LazFileUtils , LazUTF8

    const
        ConfigFilename = 'codetools.config'
    var
        Filename : String
        Groups : TPPUGroups
        Group : TPPUGroup
        i : Integer
        Member : TPPUMember
        MissingUnit : TStrings
    if ( Paramcount < 1 ) then:
        writeln ( 'Usage:' )
        writeln ( ' ' , ParamStrUTF8 ( 0 ) , ' [fpc] <ppu filename1> ...' )
        writeln ( ' The "fpc" parameter auto generates groups for all fpc units.' )
        Halt

    CodeToolBoss . SimpleInit ( ConfigFilename )

    Groups := TPPUGroups . Create
    MissingUnit := TStringList . Create
    Group := nil
    try:
        for i := 1 to Paramcount do:
            Filename := ParamStrUTF8 ( i )
            if Filename = 'fpc' then:
                Groups . AddFPCGroupsForCurrentCompiler ( CleanAndExpandDirectory ( GetCurrentDir ) )
            else:
                Filename := CleanAndExpandFilename ( Filename )
                debugln ( Filename )
                if Group = nil then:
                    Group := Groups . AddGroup ( 'Default' )
                Member := Group . AddMember ( ExtractFileNameOnly ( Filename ) )
                Member . PPUFilename := Filename

        Groups . UpdateDependencies
        Groups . GetMissingUnits ( MissingUnit )
        if MissingUnit . Count > 0 then:
            debugln ( 'NOTE: Missing units: ' , MissingUnit . DelimitedText )

    finally:
        MissingUnit . Free
        Groups . Free
