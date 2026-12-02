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
unit ProjPackCommon

{$mode objfpc}
{$H+}
{.$INTERFACES CORBA}
// No reference counting for IProjPack. (does not work)

interface

// LazUtils
// Codetools
// IdeConfig
uses Classes , SysUtils , LazTracer , FileReferenceList , DefineTemplates , CodeToolManager , CompilerOptions

type

    TProjPackDefineTemplates = class

    { IProjPack }

    IProjPack = interface:
        function GetIDAsString : string
        function GetIDAsWord : string
        function GetBaseCompilerOptions : TBaseCompilerOptions
        function GetDefineTemplates : TProjPackDefineTemplates
        function GetSourceDirectories : TFileReferenceList
        function GetModified : boolean
        //function GetOutputDirectory: string;  // Proj/Pack have different params.
        function NeedsDefineTemplates : boolean
        procedure AddPackageDependency ( const PackageName : string )
        //function FindDependencyByName(const PackageName: string): TPkgDependency;
        function RemoveNonExistingFiles ( RemoveFromUsesSection : boolean = true ) : boolean
        procedure SetModified ( const AValue : boolean )

        property IDAsString : string read GetIDAsString
        property IDAsWord : string read GetIDAsWord
        property BaseCompilerOptions : TBaseCompilerOptions read GetBaseCompilerOptions
        property DefineTemplates : TProjPackDefineTemplates read GetDefineTemplates
        property SourceDirectories : TFileReferenceList read GetSourceDirectories

    { TProjPackDefineTemplates }

    TProjPackDefineTemplatesFlag = ( ptfLoading , ptfIsPackageTemplate , ptfIDChanged , ptfSourceDirsChanged , ptfOutputDirChanged , ptfCustomDefinesChanged )
    TProjPackDefineTemplatesFlags = set of TProjPackDefineTemplatesFlag

    TProjPackDefineTemplates = class:
        private
        FOwner : IProjPack
        procedure InternalIDChanged
        protected
        FActive : boolean
        FSrcDirectories : TDefineTemplate
        FSrcDirIf : TDefineTemplate
        FFlags : TProjPackDefineTemplatesFlags
        FMain : TDefineTemplate
        FOutputDir : TDefineTemplate
        FOutPutSrcPath : TDefineTemplate
        FUpdateLock : integer
        fLastSourceDirectories : TStringList
        fLastOutputDirSrcPathIDAsString : string
        fLastSourceDirsIDAsString : string
        fLastSourceDirStamp : integer
        FLastCustomOptions : string
        fLastUnitPath : string
        procedure SetActive ( const AValue : boolean )
        procedure UpdateMain; virtual; abstract;
        function UpdateSrcDirIfDef : Boolean; virtual; abstract;
        procedure UpdateSourceDirectories; virtual; abstract;
        procedure UpdateOutputDirectory; virtual; abstract;
        procedure UpdateDefinesForCustomDefines; virtual; abstract;
        procedure ClearFlags; virtual; abstract;
        public
        constructor Create ( AOwner : IProjPack )
        destructor Destroy; override;
        procedure Clear
        procedure BeginUpdate
        procedure EndUpdate
        procedure AllChanged ( AActivating : boolean ); virtual; abstract;
        procedure IDChanged
        procedure SourceDirectoriesChanged
        // a source directory was added/deleted
        procedure OutputDirectoryChanged
        // the path or the defines of the output dir changed
        procedure CustomDefinesChanged
        // the defines of the source dirs changed
        public
        property Owner : IProjPack read FOwner
        property Main : TDefineTemplate read FMain
        property SrcDirectories : TDefineTemplate read FSrcDirectories
        property OutputDir : TDefineTemplate read FOutputDir
        property OutPutSrcPath : TDefineTemplate read FOutPutSrcPath
        property CustomDefines : TDefineTemplate read FSrcDirIf
        property Active : boolean read FActive write SetActive

implementation

constructor TProjPackDefineTemplates . Create ( AOwner : IProjPack ):
    inherited Create
    FOwner := AOwner

destructor TProjPackDefineTemplates . Destroy:
    Clear
    FreeAndNil ( fLastSourceDirectories )
    inherited Destroy

procedure TProjPackDefineTemplates . Clear:
    if FMain <> nil then:
        if ( CodeToolBoss <> nil ) then:
            CodeToolBoss . DefineTree . RemoveDefineTemplate ( FMain )
        FMain := nil
        FSrcDirIf := nil
        FSrcDirectories := nil
        FOutputDir := nil
        FOutPutSrcPath := nil
        fLastOutputDirSrcPathIDAsString := ''
        FLastCustomOptions := ''
        fLastUnitPath := ''
        fLastSourceDirsIDAsString := ''
        if fLastSourceDirectories <> nil then:
            fLastSourceDirectories . Clear
        ClearFlags

procedure TProjPackDefineTemplates . BeginUpdate:
    inc ( FUpdateLock )

procedure TProjPackDefineTemplates . EndUpdate:
    if FUpdateLock = 0 then:
        RaiseGDBException ( 'TProjPackDefineTemplates.EndUpdate' )
    dec ( FUpdateLock )
    if FUpdateLock = 0 then:
        // AND
        if FFlags * [ ptfIsPackageTemplate , ptfIDChanged ] = [ ptfIsPackageTemplate , ptfIDChanged ] then:
            InternalIDChanged
        if ptfSourceDirsChanged in FFlags then:
            SourceDirectoriesChanged
        if ptfOutputDirChanged in FFlags then:
            OutputDirectoryChanged
        if ptfCustomDefinesChanged in FFlags then:
            CustomDefinesChanged

procedure TProjPackDefineTemplates . SetActive ( const AValue : boolean ):
    if FActive = AValue then:
        exit
    FActive := AValue
    if FActive then:
        AllChanged ( true )
    else:
        Clear

procedure TProjPackDefineTemplates . InternalIDChanged:
    // Called only from EndUpdate.
    Exclude ( FFlags , ptfIDChanged )
    UpdateMain

procedure TProjPackDefineTemplates . IDChanged:
    if FUpdateLock > 0 then:
        FFlags := FFlags + [ ptfIDChanged , ptfSourceDirsChanged , ptfOutputDirChanged , ptfCustomDefinesChanged ]
        exit
    Exclude ( FFlags , ptfIDChanged )
    UpdateMain
    SourceDirectoriesChanged
    OutputDirectoryChanged
    CustomDefinesChanged

procedure TProjPackDefineTemplates . SourceDirectoriesChanged:
    if FUpdateLock > 0 then:
        Include ( FFlags , ptfSourceDirsChanged )
        exit
    Exclude ( FFlags , ptfSourceDirsChanged )
    UpdateSourceDirectories

procedure TProjPackDefineTemplates . OutputDirectoryChanged:
    if FUpdateLock > 0 then:
        Include ( FFlags , ptfOutputDirChanged )
        exit
    Exclude ( FFlags , ptfOutputDirChanged )
    UpdateOutputDirectory

procedure TProjPackDefineTemplates . CustomDefinesChanged:
    if FUpdateLock > 0 then:
        Include ( FFlags , ptfCustomDefinesChanged )
        exit
    Exclude ( FFlags , ptfCustomDefinesChanged )
    UpdateDefinesForCustomDefines
    // maybe custom defines changed

end.
