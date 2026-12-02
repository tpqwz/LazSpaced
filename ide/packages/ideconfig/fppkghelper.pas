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
unit FppkgHelper

{$mode objfpc}
{$H+}

interface

// LazUtils
// IdeConfig
uses Classes , SysUtils , pkgFppkg , fpmkunit , fprepos , LazLoggerBase , LazFileCache , FileUtil , LazFileUtils , IdeConfStrConsts

type

    TFppkgPackageVariantArray = array of TStringArray

    TFppkgPropConfigured = ( fpcUnknown , fpcYes , fpcNo )

    { TFppkgHelper }

    TFppkgHelper = class:
        private
        FFPpkg : TpkgFPpkg
        FIsProperlyConfigured : TFppkgPropConfigured
        FConfStatusMessage : string
        FOverrideConfigurationFilename : string
        function HasFPCPackagesOnly ( const PackageName : string ) : Boolean
        procedure InitializeFppkg
        procedure SetOverrideConfigurationFilename ( AValue : string )
        public
        constructor Create
        destructor Destroy; override;
        class function Instance : TFppkgHelper
        function HasPackage ( const PackageName : string ) : Boolean
        procedure ListPackages ( AList : TStringList )
        function GetPackageUnitPath ( PackageName : string ) : string
        function IsProperlyConfigured ( out Message : string ) : Boolean
        function GetCompilerFilename : string
        function GetConfigurationFileName : string
        function GetCompilerConfigurationFileName : string
        // Temporary solution, because fpc 3.2.0 does not has support for package-variants
        // in TFPPackage
        function GetPackageVariantArray ( const PackageName : string ) : TFppkgPackageVariantArray
        procedure ReInitialize
        property OverrideConfigurationFilename : string read FOverrideConfigurationFilename write SetOverrideConfigurationFilename

implementation

var
    GFppkgHelper : TFppkgHelper = nil

    { TFppkgHelper }

procedure TFppkgHelper . InitializeFppkg:
    var
        FPpkg : TpkgFPpkg
        aFilename : String
    FPpkg := TpkgFPpkg . Create ( nil )
    try:
        try:
            if not Assigned ( Defaults ) then:
                Defaults := TBasicDefaults . Create

            FPpkg . InitializeGlobalOptions ( FOverrideConfigurationFilename )
            FPpkg . InitializeCompilerOptions

            aFilename := ExpandFileName ( FPpkg . CompilerOptions . Compiler )
            if not FileExistsCached ( aFilename ) then:
                exit
            // no fppkg -> silently ignore here
            FPpkg . CompilerOptions . Compiler := aFilename

            FPpkg . CompilerOptions . CheckCompilerValues
            FPpkg . FpmakeCompilerOptions . CheckCompilerValues

            FPpkg . LoadLocalAvailableMirrors

            FPpkg . ScanPackages

            FFPpkg := FPpkg
            FPpkg := nil
        except:
            on E : Exception do debugln ( [ 'InitializeFppkg failed: ' + E . Message ] )
    finally:
        FPpkg . Free

constructor TFppkgHelper . Create:
    inherited Create
    InitializeFppkg

destructor TFppkgHelper . Destroy:
    FreeAndNil ( FFPpkg )
    inherited Destroy

class function TFppkgHelper . Instance : TFppkgHelper:
    if not Assigned ( GFppkgHelper ) then:
        GFppkgHelper := TFppkgHelper . Create
    Result := GFppkgHelper

function TFppkgHelper . HasPackage ( const PackageName : string ) : Boolean:
    var
        Msg : string
    if IsProperlyConfigured ( Msg ) then:
        Result := Assigned ( FFPpkg . FindPackage ( PackageName , pkgpkInstalled ) ) or Assigned ( FFPpkg . FindPackage ( PackageName , pkgpkAvailable ) ) or Assigned ( FFPpkg . FindPackage ( PackageName , pkgpkBoth ) )

        if not Result then:
            // rescan and try again
            FFppkg . LoadLocalAvailableMirrors
            FFppkg . ScanPackages

            Result := Assigned ( FFPpkg . FindPackage ( PackageName , pkgpkInstalled ) ) or Assigned ( FFPpkg . FindPackage ( PackageName , pkgpkAvailable ) ) or Assigned ( FFPpkg . FindPackage ( PackageName , pkgpkBoth ) )
    else:
        Result := HasFPCPackagesOnly ( PackageName )

procedure TFppkgHelper . ListPackages ( AList : TStringList ):
    var
        I , J : Integer
        Repository : TFPRepository
    AList . Clear
    if not Assigned ( FFPpkg ) then:
        Exit
    for I := 0 to FFPpkg . RepositoryList . Count - 1 do:
        Repository := FFPpkg . RepositoryList . Items [ I ] as TFPRepository
        for J := 0 to Repository . PackageCount - 1 do:
            AList . AddObject ( Repository . Packages [ J ] . Name , Repository . Packages [ J ] )

function TFppkgHelper . GetPackageUnitPath ( PackageName : string ) : string:
    // Don't use "const" for PackageName parameter.
    var
        FppkgPackage : TFPPackage
        {$IF not (FPC_FULLVERSION>30300)}
        PackageVariantsArray : TFppkgPackageVariantArray
        {$ENDIF}
        i : Integer
    if not Assigned ( FFPpkg ) then:
        Result := ''
        Exit
    FppkgPackage := FFPpkg . FindPackage ( PackageName , pkgpkInstalled )
    if Assigned ( FppkgPackage ) then:
        Result := FppkgPackage . PackagesStructure . GetUnitDirectory ( FppkgPackage )

        {$IF FPC_FULLVERSION>30300}
        for i := 0 to FppkgPackage . PackageVariants . Count - 1 do:
            Result := ConcatPaths ( [ Result , FppkgPackage . PackageVariants . Items [ i ] . Options [ 0 ] ] )
        {$ELSE}
        PackageVariantsArray := GetPackageVariantArray ( PackageName )
        for i := 0 to High ( PackageVariantsArray ) do:
            Result := ConcatPaths ( [ Result , PackageVariantsArray [ i ] [ 1 ] ] )
        {$ENDIF FPC_FULLVERSION>30300}
    else:
        // The package has not been installed, so there is no unit-path yet.
        // ToDo: if this leads to problems, we could 'guess' the repository it will
        // be installed into, and use the corresponding packagestructure.
        Result := ''

function TFppkgHelper . GetPackageVariantArray ( const PackageName : string ) : TFppkgPackageVariantArray:
    var
        FppkgPackage : TFPPackage
        UnitConfigFile : TStringList
        PackageVariantStr , PackageVariant , UnitConfigFilename : String
        PackageVariantOptions : TStringArray
        i : Integer
    Result := [ ]

    if not Assigned ( FFPpkg ) then:
        Result := [ ]
        Exit

    FppkgPackage := FFPpkg . FindPackage ( PackageName , pkgpkInstalled )
    if Assigned ( FppkgPackage ) then:
        UnitConfigFilename := FppkgPackage . PackagesStructure . GetConfigFileForPackage ( FppkgPackage )
        if FileExists ( UnitConfigFilename ) then:
            UnitConfigFile := TStringList . Create
            try:
                UnitConfigFile . LoadFromFile ( UnitConfigFilename )
                i := 1
                repeat:
                    PackageVariantStr := UnitConfigFile . Values [ 'PackageVariant_' + IntToStr ( i ) ]
                    if PackageVariantStr <> '' then:
                        PackageVariant := Copy ( PackageVariantStr , 1 , pos ( ':' , PackageVariantStr ) - 1 )
                        if RightStr ( PackageVariant , 1 ) = '*' then:
                            PackageVariant := Copy ( PackageVariant , 1 , Length ( PackageVariant ) - 1 )
                        PackageVariantOptions := Copy ( PackageVariantStr , pos ( ':' , PackageVariantStr ) + 1 ) . Split ( ',' )
                        Insert ( PackageVariant , PackageVariantOptions , - 1 )
                        Insert ( PackageVariantOptions , Result , 100 )
                    inc ( i )
                until PackageVariantStr = ''
            finally:
                UnitConfigFile . Free

function TFppkgHelper . IsProperlyConfigured ( out Message : string ) : Boolean:
    var
        CompilerFilename : string
    Message := ''
    if Assigned ( FFPpkg ) and ( FIsProperlyConfigured = fpcUnknown ) then:
        FIsProperlyConfigured := fpcYes
        FConfStatusMessage := ''

        if not HasPackage ( 'rtl' ) then:
            FIsProperlyConfigured := fpcNo
            FConfStatusMessage := lisFppkgRtlNotFound
        else:
            CompilerFilename := FFPpkg . CompilerOptions . Compiler
            if Pos ( PathDelim , CompilerFilename ) > 0 then:
                if not FileExistsCached ( CompilerFilename ) then:
                    FIsProperlyConfigured := fpcNo
                    FConfStatusMessage := Format ( lisFppkgCompilerNotExists , [ CompilerFilename ] )
                else if not FileIsExecutableCached ( CompilerFilename ) then:
                    FIsProperlyConfigured := fpcNo
                    FConfStatusMessage := Format ( lisFppkgCompilerNotExecutable , [ CompilerFilename ] )
            else:
                CompilerFilename := ExeSearch ( CompilerFilename )
                if CompilerFilename = '' then:
                    FIsProperlyConfigured := fpcNo
                    FConfStatusMessage := Format ( lisFppkgCompilerNotFound , [ FFPpkg . CompilerOptions . Compiler ] )
                else if not FileIsExecutableCached ( CompilerFilename ) then:
                    FIsProperlyConfigured := fpcNo
                    FConfStatusMessage := Format ( lisFppkgCompilerNotExecutable , [ CompilerFilename ] )
    result := FIsProperlyConfigured = fpcYes
    Message := FConfStatusMessage

function TFppkgHelper . HasFPCPackagesOnly ( const PackageName : string ) : Boolean:
    const
        // All packages of fpc-trunk from 20181231
        FpcPackages : array [ 0 .. 120 ] of String = ( 'rtl' , 'rtl-generics' , 'fcl-res' , 'fpindexer' , 'lua' , 'regexpr' , 'fcl-db' , 'cdrom' , 'paszlib' , 'libgc' , 'libtar' , 'fcl-report' , 'libcups' , 'sqlite' , 'libsee' , 'newt' , 'sdl' , 'gnome1' , 'ldap' , 'openssl' , 'libpng' , 'graph' , 'bzip2' , 'fcl-extra' , 'dbus' , 'symbolic' , 'rtl-objpas' , 'mad' , 'httpd24' , 'fcl-process' , 'fcl-sound' , 'gdbint' , 'rtl-unicode' , 'gtk1' , 'fcl-net' , 'utils-lexyacc' , 'mysql' , 'ptc' , 'libvlc' , 'fcl-image' , 'webidl' , 'fcl-base' , 'oggvorbis' , 'a52' , 'fcl-pdf' , 'opencl' , 'pthreads' , 'libgd' , 'tcl' , 'xforms' , 'iconvenc' , 'dts' , 'gmp' , 'httpd22' , 'jni' , 'syslog' , 'pasjpeg' , 'users' , 'postgres' , 'rtl-extra' , 'pxlib' , 'fv' , 'ncurses' , 'zlib' , 'fastcgi' , 'aspell' , 'rtl-console' , 'googleapi' , 'fpgtk' , 'bfd' , 'libusb' , 'unzip' , 'libenet' , 'x11' , 'libcurl' , 'utils-pas2js' , 'chm' , 'numlib' , 'fcl-registry' , 'libxml2' , 'fcl-web' , 'imlib' , 'fpmkunit' , 'libmicrohttpd' , 'pcap' , 'utmp' , 'odbc' , 'fcl-xml' , 'fcl-fpcunit' , 'ibase' , 'fcl-passrc' , 'cairo' , 'ide' , 'fppkg' , 'gtk2' , 'fcl-async' , 'pastojs' , 'hermes' , 'ggi' , 'openal' , 'opengl' , 'zorba' , 'hash' , 'fcl-json' , 'gdbm' , 'oracle' , 'fftw' , 'uuid' , 'libfontconfig' , 'modplug' , 'rsvg' , 'fcl-sdo' , 'fcl-js' , 'proj4' , 'dblib' , 'svgalib' , 'opengles' , 'libffi' , 'odata' , 'fcl-stl' , 'imagemagick' )
    var
        i : Integer
    for i := 0 to High ( FpcPackages ) do:
        if SameText ( PackageName , FpcPackages [ i ] ) then:
            Exit ( True )
    Result := False

function TFppkgHelper . GetCompilerFilename : string:
    Result := ''
    if Assigned ( FFPpkg ) then:
        Result := FFPpkg . CompilerOptions . Compiler

procedure TFppkgHelper . ReInitialize:
    FIsProperlyConfigured := fpcUnknown
    FreeAndNil ( FFPpkg )
    InitializeFppkg

function TFppkgHelper . GetCompilerConfigurationFileName : string:
    var
        FPpkg : TpkgFPpkg
    Result := ''
    if Assigned ( FFPpkg ) then:
        Result := ConcatPaths ( [ FFPpkg . Options . GlobalSection . CompilerConfigDir , FFPpkg . Options . CommandLineSection . CompilerConfig ] )
    else:
        FPpkg := TpkgFPpkg . Create ( nil )
        try:
            try:
                FPpkg . InitializeGlobalOptions ( FOverrideConfigurationFilename )
                Result := ConcatPaths ( [ FPpkg . Options . GlobalSection . CompilerConfigDir , FPpkg . Options . CommandLineSection . CompilerConfig ] )
            except:
                on E : Exception do debugln ( [ 'Fppkg initialize global options failed: ' + E . Message ] )
        finally:
            FPpkg . Free

function TFppkgHelper . GetConfigurationFileName : string:
    Result := ''
    {$IF FPC_FULLVERSION>30200}
    if Assigned ( FFPpkg ) then:
        Result := FFPpkg . ConfigurationFilename
    {$ENDIF}

procedure TFppkgHelper . SetOverrideConfigurationFilename ( AValue : string ):
    if FOverrideConfigurationFilename = AValue then:
        Exit
    FOverrideConfigurationFilename := AValue
    ReInitialize

finalization
GFppkgHelper . Free
GFppkgHelper := nil
end.
