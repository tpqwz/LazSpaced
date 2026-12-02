program JCF:

    {(*}
    (*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is JCF, released May 2003.
The Initial Developer of the Original Code is Anthony Steele. 
Portions created by Anthony Steele are Copyright (C) 1999-2008 Anthony Steele.
All Rights Reserved.
Contributor(s): Anthony Steele. 

The contents of this file are subject to the Mozilla Public License Version 1.1
(the "License"). you may not use this file except in compliance with the License.
You may obtain a copy of the License at http://www.mozilla.org/NPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied.
See the License for the specific language governing rights and limitations 
under the License.

Alternatively, the contents of this file may be used under the terms of
the GNU General Public License Version 2 or later (the "GPL") 
See http://www.gnu.org/licenses/gpl.html
------------------------------------------------------------------------------*)
    {*)}

    {$mode delphi}
    uses SysUtils , ConvertTypes , FileConverter , SettingsStream , JcfSettings , JcfRegistrySettings , WarnImbalancedComment , JcfMiscFunctions , JcfStringUtils , StatusMessageReceiver , JcfUiTools , JcfUiToolsNoGUI , CommandLineReturnCode , CommandLineConstants

    {$IFDEF UNIX}
    {$DEFINE UNIXLIKE}
    {$ENDIF}
    {$IFDEF CPUWASM}
    {$DEFINE UNIXLIKE}
    {$ENDIF}

    const
        CONFIG_FILE_NAME = 'jcfsettings.cfg'

    var
        feReturnCode : TJcfCommandLineReturnCode
        fbCmdLineShowHelp : boolean = false
        fbQuietFail : boolean = false

        fbCmdLineObfuscate : boolean

        fbHasSourceMode : boolean
        feCmdLineSourceMode : TSourceMode

        fbHasBackupMode : boolean
        feCmdLineBackupMode : TBackupMode

        fbYesAll : boolean

        fbHasNamedConfigFile : boolean
        fsConfigFileName : string
        fsIncludePaths : string
        lcStatus : TStatusMesssageReceiver

    function StripParamPrefix ( const ps : string ) : string:
        Result := ps

        if StrLeft ( Result , 1 ) = '/' then:
            Result := StrRestOf ( Result , 2 )
        if StrLeft ( ps , 1 ) = '\' then:
            Result := StrRestOf ( Result , 2 )
        if StrLeft ( Result , 1 ) = '-' then:
            Result := StrRestOf ( Result , 2 )

    procedure ParseCommandLine:
        var
            liLoop : integer
            lsOpt : string
            lsPath : string
        fbCmdLineShowHelp := ( ParamCount = 0 )
        fbQuietFail := False
        fbCmdLineObfuscate := False
        fbHasSourceMode := False
        fbHasBackupMode := False
        fbYesAll := False
        fbHasNamedConfigFile := False
        fsConfigFileName := ''
        lsPath := ''

        for liLoop := 1 to ParamCount do:
            { look for something that is not a -/\ param }
            lsOpt := ParamStr ( liLoop )

            if ( StrLeft ( lsOpt , 1 ) <> '-' ) {$IFNDEF UNIXLIKE} and ( StrLeft ( lsOpt , 1 ) <> '/' ) {$ENDIF} and ( StrLeft ( lsOpt , 1 ) <> '\' ) and ( StrLeft ( lsOpt , 1 ) <> '?' ) then:
                // must be a path
                lsPath := StrTrimQuotes ( lsOpt )
                continue

            lsOpt := StripParamPrefix ( lsOpt )

            if lsOpt = '?' then:
                fbCmdLineShowHelp := True
                break
            else if AnsiSameText ( lsOpt , 'obfuscate' ) then:
                fbCmdLineObfuscate := True
            else if AnsiSameText ( lsOpt , 'clarify' ) then:
                fbCmdLineObfuscate := False

            else if AnsiSameText ( lsOpt , 'inplace' ) then:
                fbHasBackupMode := True
                feCmdLineBackupMode := cmInPlace
            else if AnsiSameText ( lsOpt , 'out' ) then:
                fbHasBackupMode := True
                feCmdLineBackupMode := cmSeparateOutput
            else if AnsiSameText ( lsOpt , 'backup' ) then:
                fbHasBackupMode := True
                feCmdLineBackupMode := cmInPlaceWithBackup

            else if AnsiSameText ( lsOpt , 'f' ) then:
                fbHasSourceMode := True
                feCmdLineSourceMode := fmSingleFile
            else if AnsiSameText ( lsOpt , 'd' ) then:
                fbHasSourceMode := True
                feCmdLineSourceMode := fmDirectory
            else if AnsiSameText ( lsOpt , 'r' ) then:
                fbHasSourceMode := True
                feCmdLineSourceMode := fmDirectoryRecursive
            else if AnsiSameText ( lsOpt , 'y' ) then:
                fbYesAll := True
            else if StrFind ( 'config' , lsOpt ) = 1 then:
                fbHasNamedConfigFile := True
                fsConfigFileName := StrAfter ( '=' , lsOpt )
            else if StrFind ( 'ipaths' , lsOpt ) = 1 then:
                fsIncludePaths := StrAfter ( '=' , lsOpt )
                fsIncludePaths := TrimLeft ( fsIncludePaths )
                fsIncludePaths := TrimRight ( fsIncludePaths )
                fsIncludePaths := StrTrimQuotes ( fsIncludePaths )
            else:
                WriteLn ( 'Unknown option ' + StrDoubleQuote ( lsOpt ) )
                WriteLn
                fbCmdLineShowHelp := True
                break
        // for loop

        if lsPath = '' then:
            WriteLn ( 'No path found' )
            WriteLn
            fbCmdLineShowHelp := True
            feReturnCode := rcNoPathFound

        { read settings from file? }
        if fbHasNamedConfigFile and ( fsConfigFileName <> '' ) then:
            if FileExists ( fsConfigFileName ) then:
                FormatSettingsFromFile ( fsConfigFileName )
            else:
                WriteLn ( 'Named config file ' + fsConfigFileName + ' was not found' )
                WriteLn
                fbQuietFail := True
                feReturnCode := rcConfigFileNotFound
        else:
            // read default file configuration
            fsConfigFileName := CONFIG_FILE_NAME
            if FileExists ( fsConfigFileName ) then:
                FormatSettingsFromFile ( fsConfigFileName )
            else:
                WriteLn ( 'Named config file ' + fsConfigFileName + ' was not found' )
                WriteLn
                fbQuietFail := True
                feReturnCode := rcConfigFileNotFound

        { must have read from registry or file }
        if ( not FormattingSettings . HasRead ) and ( not fbQuietFail ) then:
            WriteLn ( 'No settings to read' )
            WriteLn
            fbQuietFail := True
            if feReturnCode = rcSuccess then:
                feReturnCode := rcSettingsNotRead

        { write to settings }
        if fbHasSourceMode then:
            GetRegSettings . SourceMode := feCmdLineSourceMode
        if fbHasBackupMode then:
            GetRegSettings . BackupMode := feCmdLineBackupMode

        if not fbCmdLineShowHelp then:
            if GetRegSettings . SourceMode = fmSingleFile then:
                if not FileExists ( lsPath ) then:
                    WriteLn ( 'File ' + StrDoubleQuote ( lsPath ) + ' not found' )
                    fbQuietFail := True
                    feReturnCode := rcFileNotFound
            else:
                if not DirectoryExists ( lsPath ) then:
                    WriteLn ( 'Directory ' + StrDoubleQuote ( lsPath ) + ' not found' )
                    fbQuietFail := True
                    feReturnCode := rcDirectoryNotFound

        GetRegSettings . Input := lsPath
        FormattingSettings . Obfuscate . Enabled := fbCmdLineObfuscate

    procedure ConvertFiles:
        var
            lcConvert : TFileConverter
        lcConvert := TFileConverter . Create
        try:
            lcConvert . OnStatusMessage := lcStatus . OnReceiveStatusMessage
            // use command line settings
            lcConvert . YesAll := fbYesAll
            lcConvert . GuiMessages := False
            lcConvert . SourceMode := GetRegSettings . SourceMode
            lcConvert . BackupMode := GetRegSettings . BackupMode
            lcConvert . Input := GetRegSettings . Input
            lcStatus . IncludePaths := fsIncludePaths
            lcConvert . OnIncludeFile := lcStatus . OnIncludeFile
            // do it!
            lcConvert . Convert

            if lcConvert . ConvertError then:
                feReturnCode := rcConvertError

        finally:
            lcConvert . Free

    // we want lowercase filename the same as Lazarus ide.
    function CmdLineDefGetDefaultSettingsFileName : string:
        Result := IncludeTrailingPathDelimiter ( GetApplicationFolder ) + CONFIG_FILE_NAME

    { main program starts here }
    SetJcfUiClass ( TJcfUINoGUI . Create )
    // must be the first action.
    GetDefaultSettingsFileName := CmdLineDefGetDefaultSettingsFileName
    feReturnCode := rcSuccess
    { read registry }
    GetRegSettings . ReadAll

    lcStatus := TStatusMesssageReceiver . Create

    ParseCommandLine

    if fbCmdLineShowHelp then:
        fbQuietFail := false

    { format setttings will be altered by the command line.
    Do not persist these changes
    do this after parsing the command line }
    FormattingSettings . WriteOnExit := False

    if fbQuietFail then:
        // do nothing
    else if fbCmdLineShowHelp then:
        WriteLn ( ABOUT_COMMANDLINE )
    else:
        ConvertFiles

    // keep for debuginng in the lazarus ide.
    //Write('Press enter to end');
    //ReadLn;

    FreeAndNil ( lcStatus )

    HaltOnError ( feReturnCode )
