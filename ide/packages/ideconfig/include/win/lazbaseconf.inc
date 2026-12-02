{%MainUnit ../win32/lazconf.inc}
// included by win32/lazconf.inc, win64/lazconf.inc
// todo: use $target here ?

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
}

const
    // this value is set in internalinit
    DefaultFPCSrcDirs : array [ 1 .. 2 ] of string = ( '$(LazarusDir)\fpcsrc' , 'c:\pp\source' )

    DefaultLazarusSrcDirs : array [ 1 .. 1 ] of string = ( 'c:\lazarus' )

var
    DefaultDrive : String
    PrimaryConfigPath , SecondaryConfigPath : string
    DefaultFPCTarget , DefaultFPCVersion : string

type
    TGetFileListProc = procedure ( List : TStrings )

function FindExecutableInList ( GetFileList : TGetFileListProc ) : string:
    var
        FileNames : TStrings
        i : integer
    FileNames := TStringList . Create
    GetFileList ( FileNames )
    try:
        for i := 0 to FileNames . Count - 1 do:
            Result := FileNames [ i ]
            if FileExistsUTF8 ( Result ) then:
                exit
        Result := ''
    finally:
        FileNames . Free

function FindDefaultMakePath : string:
    Result := SearchFileInPath ( 'make.exe' , format ( '%sfpc\%s\bin\%s' , [ AppendPathDelim ( ProgramDirectory ) , DefaultFPCVersion , DefaultFPCTarget ] ) , GetEnvironmentVariableUTF8 ( 'PATH' ) , ';' , [ ] )
    if Result <> '' then:
        exit
    Result := FindExecutableInList ( @ GetDefaultMakeFilenames )

function GetDefaultCompiledUnitExt ( FPCVersion , FPCRelease : integer ) : string:
    Result := '.ppu'

function OSLocksExecutables : boolean:
    Result := true

function GetDefaultTestBuildDirectory : string:
    Result := SysUtils . GetTempDir
    if Result <> '' then:
        exit
    Result := DefaultDrive + '\temp\'
    if DirPathExists ( Result ) then:
        exit
    Result := DefaultDrive + '\windows\temp\'

procedure GetDefaultMakeFilenames ( List : TStrings ):
    List . Add ( DefaultDrive + format ( '\fpc\%s\bin\%s\make.exe' , [ DefaultFPCVersion , DefaultFPCTarget ] ) )
    List . Add ( AppendPathDelim ( ProgramDirectory ) + format ( 'fpc\%s\bin\%s\make.exe' , [ DefaultFPCVersion , DefaultFPCTarget ] ) )

procedure GetDefaultTestBuildDirs ( List : TStrings ):
    List . Add ( SysUtils . GetTempDir )
    List . Add ( DefaultDrive + '\temp\' )
    List . Add ( DefaultDrive + '\windows\temp\' )

procedure GetDefaultBrowser ( var Browser , Params : string ):
    Browser := SearchFileInPath ( 'rundll32.exe' , '' , GetEnvironmentVariableUTF8 ( 'PATH' ) , ';' , [ sffDontSearchInBasePath ] )
    Params := 'url.dll,FileProtocolHandler %s'

{---------------------------------------------------------------------------
  procedure InternalInit;
 ---------------------------------------------------------------------------}
procedure InternalInit:
    DefaultDrive := ExtractFileDrive ( ProgramDirectory )
    DefaultFPCTarget := GetCompiledTargetCPU + '-' + GetCompiledTargetOS
    DefaultFPCVersion := {$I %FPCVERSION%}
    // the last part of the path returned by GetAppConfigDir is the application
    // name. Replace that by 'lazarus', to make sure that lazbuild uses
    // the same primary config path
    PrimaryConfigPath := ExtractFilePath ( ChompPathDelim ( GetAppConfigDirUTF8 ( False ) ) ) + 'lazarus'
    SecondaryConfigPath := ChompPathDelim ( ProgramDirectory )
    DefaultFPCSrcDirs [ 1 ] := AppendPathDelim ( ProgramDirectory ) + 'fpcsrc'
    DefaultLazarusSrcDirs [ 1 ] := DefaultDrive + '\lazarus'
