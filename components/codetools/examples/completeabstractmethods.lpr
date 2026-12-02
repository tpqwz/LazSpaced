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
    Demonstration, how to setup the codetools, FPC and Lazarus Source
    directory to find abstract methods not yet implemented in a class.
}
program CompleteAbstractMethods:

    {$mode objfpc}
    {$H+}

    uses Classes , SysUtils , CodeCache , CodeToolManager

    const
        ConfigFilename = 'codetools.config'
    var
        Code : TCodeBuffer
        X : Integer
        Y : Integer
        Filename : String
        ListOfPCodeXYPosition : TFPList
        i : Integer
        CodeXYPos : TCodeXYPosition
        NewCode : TCodeBuffer
        NewX , NewY , NewTopLine , BlockTopLine , BlockBottomLine : integer
    if ( ParamCount >= 1 ) and ( Paramcount <> 3 ) then:
        writeln ( 'Usage:' )
        writeln ( ' ' , ParamStr ( 0 ) )
        writeln ( ' ' , ParamStr ( 0 ) , ' <filename> <X> <Y>' )

    // setup the Options
    ListOfPCodeXYPosition := nil
    try:
        CodeToolBoss . SimpleInit ( ConfigFilename )

        // Example: complete identifier s,
        //          by adding a local variable declaration (var s: string)
        Filename := GetCurrentDir + '/scanexamples/abstractclass1.pas'
        X := 3
        Y := 18
        if ( ParamCount >= 3 ) then:
            Filename := ExpandFileName ( ParamStr ( 1 ) )
            X := StrToInt ( ParamStr ( 2 ) )
            Y := StrToInt ( ParamStr ( 3 ) )

        // Step 1: load the file
        Code := CodeToolBoss . LoadFile ( Filename , false , false )
        if Code = nil then:
            raise Exception . Create ( 'loading failed ' + Filename )

        // find abstract methods
        if CodeToolBoss . FindAbstractMethods ( Code , X , Y , ListOfPCodeXYPosition , true ) then:
            writeln ( 'FindAbstractMethods succeeded: ' )
            if ListOfPCodeXYPosition <> nil then:
                for i := 0 to ListOfPCodeXYPosition . Count - 1 do:
                    CodeXYPos := PCodeXYPosition ( ListOfPCodeXYPosition [ i ] ) ^
                    writeln ( i , ' ' , CodeXYPos . Code . Filename , '(' , CodeXYPos . Y , ',' , CodeXYPos . X , ')' )
        else:
            writeln ( 'FindAbstractMethods failed: ' , CodeToolBoss . ErrorMessage )

        if CodeToolBoss . AddMethods ( Code , X , Y , 1 , ListOfPCodeXYPosition , true , NewCode , NewX , NewY , NewTopLine , BlockTopLine , BlockBottomLine ) then:
            writeln ( 'AddMethods succeeded: ' , NewCode . Filename , ' (' , NewY , ',' , NewX , ') ' )
            writeln ( Code . Source )
        else:
            writeln ( 'AddMethods failed: ' , CodeToolBoss . ErrorMessage )
    except:
        on E : Exception do:
            writeln ( E . Message )
    CodeToolBoss . FreeListOfPCodeXYPosition ( ListOfPCodeXYPosition )
