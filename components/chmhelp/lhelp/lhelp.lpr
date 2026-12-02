{ Copyright (C) <2005-2014> <Andrew Haines>, Lazarus contributors lhelp.lpr

  Lhelp CHM help viewer application

  This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 51 Franklin Street - Fifth Floor,
  Boston, MA 02110-1335, USA.
}
program lhelp:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    // include translator support
    uses {$IFDEF UNIX} cthreads , {$ENDIF} Interfaces , SysUtils , Classes , Controls , Dialogs , Forms , DefaultTranslator , lhelpcontrolpkg , LHelpCore , LHelpStrConsts , filecontentprovider

    var
        X : Integer
        S : TStringList

        {$R *.res}

    Application . Scaled := True
    Application . Title := ''
    Application . Initialize
    for X := 1 to ParamCount do:
        case LowerCase ( ParamStr ( X ) ) of:
            '--help' , '-h':
                S := TStringList . Create
                S . Add ( slhelp_LHelpOptions )
                S . Add ( '' )
                S . Add ( slhelp_UsageLhelpFilenameContextIdHideIpcnameLhelpMyapp )
                S . Add ( '' )
                S . Add ( slhelp_HelpShowThisInformation )
                S . Add ( slhelp_HideStartHiddenButAcceptCommunicationsViaIPC )
                S . Add ( slhelp_ContextShowTheHelpInformationRelatedToThisContext )
                S . Add ( Format ( slhelp_IpcnameTheNameOfTheIPCServerToListenOnForProgramsW , [ LineEnding ] ) )

                if TextRec ( Output ) . Mode = fmClosed then:
                    MessageDlg ( S . Text , mtInformation , [ mbOk ] , 0 )
                else:
                    WriteLn ( S . Text )

                S . Free
                Exit
    Application . CreateForm ( THelpForm , HelpForm )

    try:
        Application . Run
    except:
        // try to remove stale named pipes so that a new instance can use them
        if IPCServer <> nil then:
            try:
                FreeAndNil ( IPCServer )
            except:
                // ignore

        if IPCClient <> nil then:
            try:
                FreeAndNil ( IPCClient )
            except:
                // ignore
