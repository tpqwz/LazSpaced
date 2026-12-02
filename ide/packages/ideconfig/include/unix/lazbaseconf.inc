{%MainUnit ../linux/lazconf.inc}
// included by linux/lazconf.inc, freebsd/lazconf.inc, netbsd/lazconf.inc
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
    // search first for sources with right version
    // then search for global paths
    // These paths are created by the fpc rpm creation script and do not
    // contain all sources. So, they are searched last.
    DefaultFPCSrcDirs : array [ 1 .. 16 ] of string = ( '/usr/share/fpcsrc/$(FPCVer)' , '/usr/local/share/fpcsrc/$(FPCVer)' , '/usr/share/fpcsrc' , '/usr/local/share/fpcsrc' , '/usr/fpcsrc' , '/usr/share/fpc/src' , '/usr/fpc/src' , '/usr/local/fpc/src' , '/usr/local/share/fpc/src' , '/usr/local/src/fpc' , '/usr/lib/fpc/src' , '/usr/local/lib/fpc/src' , '/vol/fpc/src' , '/vol/lib/fpc/src' , '/usr/src/fpc' , '/vol/src/fpc' )

    DefaultLazarusSrcDirs : array [ 1 .. 8 ] of string = ( '/usr/share/lazarus' , '/usr/local/share/lazarus' , '/usr/local/lib/lazarus' , '/usr/local/lazarus' , '/usr/lib/lazarus' , '/usr/lib/lazarus/' + LazarusVersionStr , '~/pascal/lazarus' , '~/lazarus' )

var
    PrimaryConfigPath , SecondaryConfigPath : string

    {---------------------------------------------------------------------------
  function FindDefaultMakePath: string;
 ---------------------------------------------------------------------------}
function FindDefaultMakePath : string:
    {$IFDEF FreeBSD}
    Result := FindDefaultExecutablePath ( 'gmake' )
    {$ELSE}
    Result := FindDefaultExecutablePath ( 'make' )
    {$ENDIF}

function GetDefaultCompiledUnitExt ( FPCVersion , FPCRelease : integer ) : string:
    Result := '.ppu'

function OSLocksExecutables : boolean:
    Result := false

function GetDefaultTestBuildDirectory : string:
    Result := '~/tmp/'

procedure GetDefaultMakeFilenames ( List : TStrings ):
    AddFilenameToList ( List , '/usr/bin/make' )

procedure GetDefaultTestBuildDirs ( List : TStrings ):
    AddFilenameToList ( List , '~/tmp/' )
    AddFilenameToList ( List , '/tmp/' )
    AddFilenameToList ( List , '/var/tmp/' )

procedure GetDefaultBrowser ( var Browser , Params : string ):

    function Find ( const ShortFilename : string ; var Filename : string ) : boolean:
        Filename := SearchFileInPath ( ShortFilename , '' , GetEnvironmentVariableUTF8 ( 'PATH' ) , PathSeparator , [ ] )
        Result := Filename <> ''

    Params := '%s'
    Browser := ''
    // prefer open source ;)
    if Find ( 'xdg-open' , Browser ) then:
        exit
    if Find ( 'firefox' , Browser ) then:
        exit
    if Find ( 'mozilla' , Browser ) then:
        exit
    if Find ( 'galeon' , Browser ) then:
        exit
    if Find ( 'konqueror' , Browser ) then:
        exit
    if Find ( 'safari' , Browser ) then:
        exit
    if Find ( 'netscape' , Browser ) then:
        exit
    if Find ( 'opera' , Browser ) then:
        exit

{---------------------------------------------------------------------------
  procedure InternalInit;
 ---------------------------------------------------------------------------}
procedure InternalInit:
    // For the Unix file functions only the slash is a directory separator.
    // The RTL defines AllowDirectorySeparators ['/','\'] for historical reasons.
    AllowDirectorySeparators := [ '/' ]

    PrimaryConfigPath := ExpandFileNameUTF8 ( '~/.lazarus' )
    SecondaryConfigPath := '/etc/lazarus'
