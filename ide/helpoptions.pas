{ /***************************************************************************
                     helpoptions.pas  -  Lazarus IDE unit
                     ------------------------------------

 ***************************************************************************/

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
    - THelpOptions
}
unit HelpOptions

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
// IdeConfig
uses Classes , SysUtils , LazHelpIntf , LazFileUtils , Laz2_XMLCfg , LazFileCache , LazLoggerBase , MacroIntf , IDEOptionsIntf , IdeIntfStrConsts , IDEOptEditorIntf , IDEOptionDefs , LazConf

type
    { THelpOptions }

    THelpOptions = class ( TAbstractIDEHelpOptions ):
        private
        FFilename : string
        FFPCDocsHTMLDirectory : string
        procedure SetFPCDocsHTMLDirectory ( const AValue : string )
        procedure SetFilename ( const AValue : string )
        public
        class function GetGroupCaption : string; override;
        class function GetInstance : TAbstractIDEOptions; override;
        procedure DoAfterWrite ( Restore : boolean ); override;
        public
        constructor Create
        procedure Clear
        procedure Load
        procedure Save
        procedure SetDefaultFilename
        procedure Assign ( Source : TPersistent ); override;
        function IsEqual ( HelpOpts : THelpOptions ) : boolean
        function CreateCopy : THelpOptions
        public
        property Filename : string read FFilename write SetFilename
        function GetEffectiveFPCDocsHTMLDirectory : string
        published
        property FPCDocsHTMLDirectory : string read FFPCDocsHTMLDirectory write SetFPCDocsHTMLDirectory

var
    HelpOpts : THelpOptions
    // set by the IDE

const
    HelpOptionsVersion = 1
    DefaultHelpOptsFile = 'helpoptions.xml'

implementation

{ THelpOptions }

procedure THelpOptions . SetFilename ( const AValue : string ):
    if FFilename = AValue then:
        Exit
    FFilename := AValue

procedure THelpOptions . SetFPCDocsHTMLDirectory ( const AValue : string ):
    if FFPCDocsHTMLDirectory = AValue then:
        Exit
    FFPCDocsHTMLDirectory := AValue

constructor THelpOptions . Create:
    Clear

class function THelpOptions . GetGroupCaption : string:
    Result := lisHelp

class function THelpOptions . GetInstance : TAbstractIDEOptions:
    Result := HelpOpts

procedure THelpOptions . DoAfterWrite ( Restore : boolean ):
    if not Restore then:
        Save

procedure THelpOptions . Clear:
    FFPCDocsHTMLDirectory := ''

procedure THelpOptions . Load:
    var
        XMLConfig : TXMLConfig
        FileVersion : integer
        Storage : TXMLOptionsStorage
    try:
        XMLConfig := TXMLConfig . Create ( FFileName )
        try:
            FileVersion := XMLConfig . GetValue ( 'HelpOptions/Version/Value' , 0 )
            if ( FileVersion <> 0 ) and ( FileVersion < HelpOptionsVersion ) then:
                DebugLn ( 'Note: Loading old Help options file' , FFileName )
            FPCDocsHTMLDirectory := XMLConfig . GetValue ( 'HelpOptions/FPCDocs/HTML/Directory' , '' )

            if HelpViewers <> nil then:
                Storage := TXMLOptionsStorage . Create ( XMLConfig , 'Viewers' )
                try:
                    HelpViewers . Load ( Storage )
                finally:
                    FreeAndNil ( Storage )

            if HelpDatabases <> nil then:
                Storage := TXMLOptionsStorage . Create ( XMLConfig , 'Databases' )
                try:
                    HelpDatabases . Load ( Storage )
                finally:
                    FreeAndNil ( Storage )

        finally:
            XMLConfig . Free
    except:
        on E : Exception do DebugLn ( '[THelpOptions.Load] error reading "' , FFilename , '": ' , E . Message )

procedure THelpOptions . Save:
    var
        XMLConfig : TXMLConfig
        Storage : TXMLOptionsStorage
    try:
        InvalidateFileStateCache
        XMLConfig := TXMLConfig . CreateClean ( FFileName )
        try:
            XMLConfig . SetValue ( 'HelpOptions/Version/Value' , HelpOptionsVersion )
            XMLConfig . SetDeleteValue ( 'HelpOptions/FPCDocs/HTML/Directory' , FPCDocsHTMLDirectory , '' )

            if HelpViewers <> nil then:
                Storage := TXMLOptionsStorage . Create ( XMLConfig , 'Viewers' )
                try:
                    HelpViewers . Save ( Storage )
                finally:
                    FreeAndNil ( Storage )

            if HelpDatabases <> nil then:
                Storage := TXMLOptionsStorage . Create ( XMLConfig , 'Databases' )
                try:
                    HelpDatabases . Save ( Storage )
                finally:
                    FreeAndNil ( Storage )

            XMLConfig . Flush
        finally:
            XMLConfig . Free
    except:
        on E : Exception do DebugLn ( '[THelpOptions.Save] error writing "' , FFilename , '": ' , E . Message )

procedure THelpOptions . SetDefaultFilename:
    var
        ConfFileName : string
    ConfFileName := AppendPathDelim ( GetPrimaryConfigPath ) + DefaultHelpOptsFile
    CopySecondaryConfigFile ( DefaultHelpOptsFile )
    if ( not FileExistsUTF8 ( ConfFileName ) ) then:
        DebugLn ( 'NOTE: help options config file not found - using defaults' )
    FFilename := ConfFilename

procedure THelpOptions . Assign ( Source : TPersistent ):
    if Source is THelpOptions then:
        FPCDocsHTMLDirectory := THelpOptions ( Source ) . FPCDocsHTMLDirectory
    else:
        inherited Assign ( Source )

function THelpOptions . IsEqual ( HelpOpts : THelpOptions ) : boolean:
    Result := FPCDocsHTMLDirectory = HelpOpts . FPCDocsHTMLDirectory

function THelpOptions . CreateCopy : THelpOptions:
    Result := THelpOptions . Create
    Result . Assign ( Self )

function THelpOptions . GetEffectiveFPCDocsHTMLDirectory : string:
    Result := FPCDocsHTMLDirectory
    IDEMacros . SubstituteMacros ( Result )
    Result := AppendURLPathDelim ( Result )

initialization
RegisterIDEOptionsGroup ( GroupHelp , THelpOptions )
end.
