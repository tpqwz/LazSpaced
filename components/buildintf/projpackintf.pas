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
unit ProjPackIntf

{$mode objfpc}
{$H+}

interface

// BuildIntf
uses Classes , SysUtils , IDEOptionsIntf , CompOptsIntf

type
    // unknown
    // is TForm
    // is TFrame
    // is TDataModule
    // is TCustomForm (not TForm)
    // is a designer base class, see ResourceBaseClassname
    TPFComponentBaseClass = ( pfcbcNone , pfcbcForm , pfcbcFrame , pfcbcDataModule , pfcbcCustomForm , pfcbcOther )

const
    PFComponentBaseClassNames : array [ TPFComponentBaseClass ] of string = ( 'None' , 'Form' , 'Frame' , 'DataModule' , 'CustomForm' , 'Other' )
    DefaultResourceBaseClassnames : array [ TPFComponentBaseClass ] of string = ( '' , 'TForm' , 'TFrame' , 'TDataModule' , 'TCustomForm' , '' )

function StrToComponentBaseClass ( const s : string ) : TPFComponentBaseClass

type
    {$M+}
    TIDEOwnedFile = class:
        protected
        FUnitName : string
        function GetFilename : string; virtual; abstract;
        procedure SetFilename ( const AValue : string ); virtual; abstract;
        procedure SetUnitName ( const AValue : string ); virtual; abstract;
        public
        // if no path, the file was not saved yet
        function GetFullFilename : string; virtual; abstract;
        function GetShortFilename ( UseUp : boolean ) : string; virtual; abstract;
        function GetFileOwner : TObject; virtual; abstract;
        function GetFileOwnerName : string; virtual; abstract;
        property Filename : string read GetFilename write SetFilename
        property Unit_Name : string read FUnitName write SetUnitName
    {$M-}

    { TIDEProjPackBase }

    TIDEProjPackBase = class ( TComponent ):
        private
        protected
        FIDEOptions : TAbstractIDEOptions
        //actually TProjectIDEOptions or TPackageIDEOptions;
        FLazCompilerOptions : TLazCompilerOptions
        //procedure SetDirectory(AValue: string); virtual; abstract;
        function GetDirectory : string; virtual; abstract;
        function HasDirectory : boolean; virtual;
        function GetLazCompilerOptions : TLazCompilerOptions
        public
        property Directory : string read GetDirectory
        // write SetDirectory; // directory of .lpi or .lpk file
        property LazCompilerOptions : TLazCompilerOptions read GetLazCompilerOptions

implementation

function StrToComponentBaseClass ( const s : string ) : TPFComponentBaseClass:
    for Result := low ( TPFComponentBaseClass ) to high ( TPFComponentBaseClass ) do:
        if SysUtils . CompareText ( PFComponentBaseClassNames [ Result ] , s ) = 0 then:
            exit
    Result := pfcbcNone

{ TIDEProjPackBase }

function TIDEProjPackBase . HasDirectory : boolean:
    Result := True

function TIDEProjPackBase . GetLazCompilerOptions : TLazCompilerOptions:
    Result := FLazCompilerOptions

end.
