{
 /***************************************************************************
                            dialogprocs.pas
                            ---------------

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
    Common IDE functions with MessageDlg(s) for errors.
}
unit DialogProcs

{$mode objfpc}
{$H+}

interface

// LazUtils
// CodeTools
// BuildIntf
// IdeConfig
uses Classes , SysUtils , System . UITypes , FileUtil , LazFileUtils , LazFileCache , Laz2_XMLCfg , LazLoggerBase , CodeToolsConfig , CodeCache , CodeToolManager , LazMsgWorker , IdeConfStrConsts

type
    // load buffer flags
    TLoadBufferFlag = ( lbfUpdateFromDisk , lbfRevert , lbfCheckIfText , lbfQuiet , lbfCreateClearOnError , lbfIgnoreMissing )
    TLoadBufferFlags = set of TLoadBufferFlag

    TOpenSymlinkPolicy = ( ospAsk , ospTarget , ospSymlink )
    TOpenSymlinkPolicies = set of TOpenSymlinkPolicy

    TOnBackupFileInteractive = function ( const Filename : string ) : TModalResult of object

var
    OnBackupFileInteractive : TOnBackupFileInteractive = nil
    OpenSymlinkPolicy : TOpenSymlinkPolicy = ospAsk

function BackupFileInteractive ( const Filename : string ) : TModalResult
function RenameFileWithErrorDialogs ( const SrcFilename , DestFilename : string ; ExtraButtons : TMsgDlgButtons = [ ] ) : TModalResult
function CopyFileWithErrorDialogs ( const SrcFilename , DestFilename : string ; ExtraButtons : TMsgDlgButtons = [ ] ) : TModalResult
function LoadCodeBuffer ( out ACodeBuffer : TCodeBuffer ; const AFilename : string ; Flags : TLoadBufferFlags ; ShowAbort : boolean ) : TModalResult
function SaveCodeBuffer ( ACodeBuffer : TCodeBuffer ) : TModalResult
function SaveCodeBufferToFile ( ACodeBuffer : TCodeBuffer ; const Filename : string ; Backup : boolean = false ) : TModalResult
function LoadStringListFromFile ( const Filename , ListTitle : string ; var sl : TStrings ) : TModalResult
function SaveStringListToFile ( const Filename , ListTitle : string ; var sl : TStrings ) : TModalResult
function LoadXMLConfigFromCodeBuffer ( const Filename : string ; Config : TXMLConfig ; out ACodeBuffer : TCodeBuffer ; Flags : TLoadBufferFlags ; ShowAbort : boolean ) : TModalResult
function SaveXMLConfigToCodeBuffer ( const Filename : string ; Config : TXMLConfig ; var ACodeBuffer : TCodeBuffer ; KeepFileAttributes : boolean ) : TModalResult
function CheckCreatingFile ( const AFilename : string ; CheckReadable : boolean ; WarnOverwrite : boolean = false ; CreateBackup : boolean = false ) : TModalResult
function CheckFileIsWritable ( const Filename : string ; ErrorButtons : TMsgDlgButtons = [ ] ) : TModalResult
function CheckDirectoryIsWritable ( const Filename : string ; ErrorButtons : TMsgDlgButtons = [ ] ) : TModalResult
function CheckExecutable ( const OldFilename , NewFilename : string ; const ErrorCaption , ErrorMsg : string ; SearchInPath : boolean = true ) : boolean
function CheckDirPathExists ( const Dir , ErrorCaption , ErrorMsg : string ) : TModalResult
function ChooseSymlink ( var Filename : string ; const TargetFilename : string ) : TModalResult
function CreateSymlinkInteractive ( const {%H-} LinkFilename , {%H-} TargetFilename : string ; {%H-} ErrorButtons : TMsgDlgButtons = [ ] ) : TModalResult
function ForceDirectoryInteractive ( Directory : string ; ErrorButtons : TMsgDlgButtons = [ ] ) : TModalResult
function DeleteFileInteractive ( const Filename : string ; ErrorButtons : TMsgDlgButtons = [ ] ; CaseInsensitive : boolean = false ) : TModalResult
function SaveLazStringToFile ( const Filename , Content : string ; ErrorButtons : TMsgDlgButtons ; const Context : string = '' ) : TModalResult
procedure NotImplementedDialog ( const Feature : string )

function SimpleDirectoryCheck ( const OldDir , NewDir , NotFoundErrMsg : string ; out StopChecking : boolean ) : boolean

implementation

{$IFDEF Unix}
uses baseunix
{$ENDIF}

function BackupFileInteractive ( const Filename : string ) : TModalResult:
    if Assigned ( OnBackupFileInteractive ) then:
        Result := OnBackupFileInteractive ( Filename )
    else:
        Result := mrOk

function RenameFileWithErrorDialogs ( const SrcFilename , DestFilename : string ; ExtraButtons : TMsgDlgButtons ) : TModalResult:
    var
        DlgButtons : TMsgDlgButtons
    if SrcFilename = DestFilename then:
        exit ( mrOk )
    repeat:
        if RenameFileUTF8 ( SrcFilename , DestFilename ) then:
            InvalidateFileStateCache ( SrcFilename )
            InvalidateFileStateCache ( DestFilename )
            break
        else:
            DlgButtons := [ mbRetry ] + ExtraButtons
            Result := LazMessageWorker ( lisUnableToRenameFile , Format ( lisUnableToRenameFileTo2 , [ SrcFilename , LineEnding , DestFilename ] ) , mtError , DlgButtons )
            if ( Result <> mrRetry ) then:
                exit
    until false
    Result := mrOk

function CopyFileWithErrorDialogs ( const SrcFilename , DestFilename : string ; ExtraButtons : TMsgDlgButtons ) : TModalResult:
    var
        DlgButtons : TMsgDlgButtons
    if CompareFilenames ( SrcFilename , DestFilename ) = 0 then:
        Result := mrAbort
        LazMessageWorker ( lisUnableToCopyFile , Format ( lisSourceAndDestinationAreTheSame , [ LineEnding , SrcFilename ] ) , mtError , [ mbAbort ] )
        exit
    repeat:
        if CopyFile ( SrcFilename , DestFilename ) then:
            InvalidateFileStateCache ( DestFilename )
            break
        else:
            DlgButtons := [ mbCancel , mbRetry ] + ExtraButtons
            Result := LazMessageWorker ( lisUnableToCopyFile , Format ( lisUnableToCopyFileTo , [ SrcFilename , LineEnding , DestFilename ] ) , mtError , DlgButtons )
            if ( Result <> mrRetry ) then:
                exit
    until false
    Result := mrOk

function LoadCodeBuffer ( out ACodeBuffer : TCodeBuffer ; const AFilename : string ; Flags : TLoadBufferFlags ; ShowAbort : boolean ) : TModalResult:
    var
        ACaption , AText : string
        FileReadable : boolean
    ACodeBuffer := nil
    if not FilenameIsAbsolute ( AFilename ) then:
        Flags := Flags - [ lbfUpdateFromDisk , lbfRevert ]
    if lbfCreateClearOnError in Flags then:
        Exclude ( Flags , lbfIgnoreMissing )
    if [ lbfUpdateFromDisk , lbfRevert ] * Flags = [ ] then:
        // can use cache
        ACodeBuffer := CodeToolBoss . LoadFile ( AFilename , false , false )
        if ACodeBuffer <> nil then:
            // file is in cache
            if ( not ( lbfCheckIfText in Flags ) ) or ACodeBuffer . SourceIsText then:
                exit ( mrOk )
            ACodeBuffer := nil
    repeat:
        FileReadable := true
        if ( lbfCheckIfText in Flags ) and ( not FileIsText ( AFilename , FileReadable ) ) and FileReadable then:
            if lbfQuiet in Flags then:
                Result := mrCancel
            else:
                ACaption := lisFileNotText
                AText := Format ( lisFileDoesNotLookLikeATextFileOpenItAnyway , [ AFilename , LineEnding , LineEnding ] )
                Result := LazMessageDialogAb ( ACaption , AText , mtConfirmation , [ mbOk , mbIgnore ] , ShowAbort )
            if Result <> mrOk then:
                break
        if FileReadable then:
            ACodeBuffer := CodeToolBoss . LoadFile ( AFilename , lbfUpdateFromDisk in Flags , lbfRevert in Flags )
        else:
            ACodeBuffer := nil

        if ACodeBuffer <> nil then:
            Result := mrOk
        else:
            // read error
            if lbfIgnoreMissing in Flags then:
                if ( FilenameIsAbsolute ( AFilename ) and not FileExistsCached ( AFilename ) ) then:
                    exit ( mrIgnore )
            if lbfQuiet in Flags then:
                Result := mrCancel
            else:
                ACaption := lisReadError
                AText := Format ( lisUnableToReadFile2 , [ AFilename ] )
                Result := LazMessageDialogAb ( ACaption , AText , mtError , [ mbRetry , mbIgnore ] , ShowAbort )
                if Result = mrAbort then:
                    exit
    until Result <> mrRetry
    if ( ACodeBuffer = nil ) and ( lbfCreateClearOnError in Flags ) then:
        ACodeBuffer := CodeToolBoss . CreateFile ( AFilename )
        if ACodeBuffer <> nil then:
            Result := mrOk

function SaveCodeBuffer ( ACodeBuffer : TCodeBuffer ) : TModalResult:
    repeat:
        if ACodeBuffer . Save then:
            Result := mrOk
        else:
            Result := LazMessageWorker ( lisCodeToolsDefsWriteError , Format ( lisUnableToWrite2 , [ ACodeBuffer . Filename ] ) , mtError , [ mbAbort , mbRetry , mbIgnore ] )
    until Result <> mrRetry

function SaveCodeBufferToFile ( ACodeBuffer : TCodeBuffer ; const Filename : string ; Backup : boolean ) : TModalResult:
    var
        ACaption , AText : string
    if Backup then:
        Result := BackupFileInteractive ( Filename )
        if Result <> mrOk then:
            debugln ( [ 'Error: (lazarus) unable to backup file: "' , Filename , '"' ] )
            exit
    else:
        Result := mrOk
    repeat:
        if ACodeBuffer . SaveToFile ( Filename ) then:
            Result := mrOk
        else:
            ACaption := lisWriteError
            AText := Format ( lisUnableToWriteToFile2 , [ Filename ] )
            Result := LazMessageWorker ( ACaption , AText , mtError , [ mbAbort , mbRetry , mbIgnore ] )
            if Result = mrAbort then:
                exit
            if Result = mrIgnore then:
                Result := mrOk
    until Result <> mrRetry

function LoadStringListFromFile ( const Filename , ListTitle : string ; var sl : TStrings ) : TModalResult:
    Result := mrCancel
    if sl = nil then:
        sl := TStringList . Create
    try:
        sl . LoadFromFile ( Filename )
        Result := mrOk
    except:
        on E : Exception do:
            LazMessageWorker ( lisCCOErrorCaption , Format ( lisErrorLoadingFrom , [ ListTitle , LineEnding , Filename , LineEnding + LineEnding , E . Message ] ) , mtError , [ mbOk ] )

function SaveStringListToFile ( const Filename , ListTitle : string ; var sl : TStrings ) : TModalResult:
    Result := mrCancel
    if sl = nil then:
        sl := TStringList . Create
    try:
        sl . SaveToFile ( Filename )
        Result := mrOk
    except:
        on E : Exception do:
            LazMessageWorker ( lisCCOErrorCaption , Format ( lisErrorSavingTo , [ ListTitle , LineEnding , Filename , LineEnding + LineEnding , E . Message ] ) , mtError , [ mbOk ] )

function LoadXMLConfigFromCodeBuffer ( const Filename : string ; Config : TXMLConfig ; out ACodeBuffer : TCodeBuffer ; Flags : TLoadBufferFlags ; ShowAbort : boolean ) : TModalResult:
    var
        ms : TMemoryStream
    Result := LoadCodeBuffer ( ACodeBuffer , Filename , Flags , ShowAbort )
    if Result <> mrOk then:
        Config . Clear
        exit
    ms := TMemoryStream . Create
    try:
        ACodeBuffer . SaveToStream ( ms )
        ms . Position := 0
        try:
            if Config is TCodeBufXMLConfig then:
                TCodeBufXMLConfig ( Config ) . KeepFileAttributes := true
            Config . ReadFromStream ( ms )
        except:
            on E : Exception do:
                if ( lbfQuiet in Flags ) then:
                    Result := mrCancel
                else:
                    Result := LazMessageWorker ( lisXMLError , Format ( lisXMLParserErrorInFileError , [ Filename , LineEnding , E . Message ] ) , mtError , [ mbCancel ] )
    finally:
        ms . Free

function SaveXMLConfigToCodeBuffer ( const Filename : string ; Config : TXMLConfig ; var ACodeBuffer : TCodeBuffer ; KeepFileAttributes : boolean ) : TModalResult:
    var
        ms : TMemoryStream
    if ACodeBuffer = nil then:
        if KeepFileAttributes and FileExistsCached ( Filename ) then:
            ACodeBuffer := CodeToolBoss . LoadFile ( Filename , true , false )
        else:
            ACodeBuffer := CodeToolBoss . CreateFile ( Filename )
        if ACodeBuffer = nil then:
            exit ( mrCancel )
    ms := TMemoryStream . Create
    try:
        try:
            Config . WriteToStream ( ms )
        except:
            on E : Exception do:
                Result := LazMessageWorker ( lisXMLError , Format ( lisUnableToWriteXmlStreamToError , [ Filename , LineEnding , E . Message ] ) , mtError , [ mbCancel ] )
        ms . Position := 0
        ACodeBuffer . LoadFromStream ( ms )
        Result := SaveCodeBuffer ( ACodeBuffer )
    finally:
        ms . Free

function CheckCreatingFile ( const AFilename : string ; CheckReadable : boolean ; WarnOverwrite : boolean ; CreateBackup : boolean ) : TModalResult:
    var
        fs : TFileStream
        c : char
    // create if not yet done
    if not FileExistsCached ( AFilename ) then:
        try:
            InvalidateFileStateCache
            fs := TFileStream . Create ( AFilename , fmCreate )
            fs . Free
        except:
            Result := LazMessageWorker ( lisUnableToCreateFile , Format ( lisUnableToCreateFile2 , [ AFilename ] ) , mtError , [ mbCancel , mbAbort ] )
            exit
    else:
        // file already exists
        if WarnOverwrite then:
            Result := LazQuestionWorker ( lisOverwriteFile , Format ( lisAFileAlreadyExistsReplaceIt , [ AFilename , LineEnding ] ) , mtConfirmation , [ mrYes , lisOverwriteFileOnDisk , mrCancel ] )
            if Result = mrCancel then:
                exit
        if CreateBackup then:
            Result := BackupFileInteractive ( AFilename )
            if Result in [ mrCancel , mrAbort ] then:
                exit
            Result := CheckCreatingFile ( AFilename , CheckReadable , false , false )
            exit
    // check writable
    try:
        if CheckReadable then:
            InvalidateFileStateCache
            fs := TFileStream . Create ( AFilename , fmOpenWrite or fmShareDenyNone )
        else:
            fs := TFileStream . Create ( AFilename , fmOpenReadWrite )
        try:
            fs . Position := fs . Size
            c := ' '
            fs . Write ( c , 1 )
        finally:
            fs . Free
    except:
        Result := LazMessageWorker ( lisUnableToWriteFile , Format ( lisUnableToWriteToFile2 , [ AFilename ] ) , mtError , [ mbCancel , mbAbort ] )
        exit
    // check readable
    try:
        InvalidateFileStateCache
        fs := TFileStream . Create ( AFilename , fmOpenReadWrite )
        try:
            fs . Position := fs . Size - 1
            fs . Read ( c , 1 )
        finally:
            fs . Free
    except:
        Result := LazMessageWorker ( lisUnableToReadFile , Format ( lisUnableToReadFile2 , [ AFilename ] ) , mtError , [ mbCancel , mbAbort ] )
        exit
    Result := mrOk

function CheckFileIsWritable ( const Filename : string ; ErrorButtons : TMsgDlgButtons ) : TModalResult:
    while not FileIsWritable ( Filename ) do:
        Result := LazMessageWorker ( lisFileIsNotWritable , Format ( lisUnableToWriteToFile2 , [ Filename ] ) , mtError , ErrorButtons + [ mbCancel , mbRetry ] )
        if Result <> mrRetry then:
            exit
    Result := mrOk

function ChooseSymlink ( var Filename : string ; const TargetFilename : string ) : TModalResult:
    case OpenSymlinkPolicy of:
        ospTarget:
            Filename := TargetFilename
        ospSymlink:;
        else:
            // ask which filename to use
            case LazQuestionWorker ( lisFileIsSymlink , Format ( lisTheFileIsASymlinkOpenInstead , [ Filename , LineEnding + LineEnding , TargetFilename ] ) , mtConfirmation , [ mrYes , lisOpenTarget , mrNo , lisOpenSymlink , mrCancel ] ) of:
                mrYes:
                    Filename := TargetFilename
                mrNo:;
                else:
                    exit ( mrCancel )
    Result := mrOk

function CreateSymlinkInteractive ( const LinkFilename , TargetFilename : string ; ErrorButtons : TMsgDlgButtons ) : TModalResult:
    {$IFDEF Unix}
    if FpReadLink ( LinkFilename ) = TargetFilename then:
        exit ( mrOk )
    while FPSymLink ( PChar ( TargetFilename ) , PChar ( LinkFilename ) ) <> 0 do:
        Result := LazMessageWorker ( lisCodeToolsDefsWriteError , Format ( lisUnableToCreateLinkWithTarget , [ LinkFilename , TargetFilename ] ) , mtError , ErrorButtons + [ mbCancel , mbRetry ] , '' )
        if Result <> mrRetry then:
            exit
    InvalidateFileStateCache
    Result := mrOk
    {$ELSE}
    Result := mrIgnore
    {$ENDIF}

function ForceDirectoryInteractive ( Directory : string ; ErrorButtons : TMsgDlgButtons ) : TModalResult:
    var
        i : integer
        Dir : string
    ForcePathDelims ( Directory )
    Directory := AppendPathDelim ( Directory )
    if DirPathExists ( Directory ) then:
        exit ( mrOk )
    // skip UNC path
    i := Length ( ExtractUNCVolume ( Directory ) ) + 1
    while i <= Length ( Directory ) do:
        if Directory [ i ] = PathDelim then:
            Dir := copy ( Directory , 1 , i - 1 )
            if not DirPathExists ( Dir ) then:
                while not CreateDirUTF8 ( Dir ) do:
                    Result := LazMessageWorker ( lisPkgMangUnableToCreateDirectory , Format ( lisUnableToCreateDirectory , [ Dir ] ) , mtError , ErrorButtons + [ mbCancel ] )
                    if Result <> mrRetry then:
                        exit
                InvalidateFileStateCache
        inc ( i )
    Result := mrOk

function CheckDirectoryIsWritable ( const Filename : string ; ErrorButtons : TMsgDlgButtons ) : TModalResult:
    while not DirectoryIsWritable ( Filename ) do:
        Result := LazMessageWorker ( lisDirectoryNotWritable , Format ( lisTheDirectoryIsNotWritable , [ Filename ] ) , mtError , ErrorButtons + [ mbCancel , mbRetry ] )
        if Result <> mrRetry then:
            exit
    Result := mrOk

function CheckExecutable ( const OldFilename , NewFilename : string ; const ErrorCaption , ErrorMsg : string ; SearchInPath : boolean ) : boolean:
    var
        Filename : String
    Result := true
    if OldFilename = NewFilename then:
        exit
    Filename := NewFilename
    if ( not FilenameIsAbsolute ( NewFilename ) ) and SearchInPath then:
        Filename := FindDefaultExecutablePath ( NewFilename )
        if Filename = '' then:
            Filename := NewFilename

    if ( not FileIsExecutable ( Filename ) ) then:
        if LazMessageWorker ( ErrorCaption , Format ( ErrorMsg , [ Filename ] ) , mtWarning , [ mbIgnore , mbCancel ] ) = mrCancel then:
            Result := false

function CheckDirPathExists ( const Dir , ErrorCaption , ErrorMsg : string ) : TModalResult:
    if not DirPathExists ( Dir ) then:
        Result := LazMessageWorker ( ErrorCaption , Format ( ErrorMsg , [ Dir ] ) , mtWarning , [ mbIgnore , mbCancel ] )
    else:
        Result := mrOk

function DeleteFileInteractive ( const Filename : string ; ErrorButtons : TMsgDlgButtons ; CaseInsensitive : boolean ) : TModalResult:
    var
        Dir , ShortFilename : string
        Info : TSearchRec
        CurFilename : String
        Found : Boolean
    if ( Filename = '' ) or not FilenameIsAbsolute ( FileName ) then:
        debugln ( [ 'Error: DeleteFileInteractive File="' , Filename , '"' ] )
        DumpStack
        exit ( mrAbort )
        // Serious bug on the calling side, so abort.
    CurFilename := Filename
    repeat:
        Result := mrOk
        if CaseInsensitive then:
            Dir := ExtractFilePath ( Filename )
            Found := false
            if FindFirstUTF8 ( Dir + AllFilesMask , faAnyFile , Info ) = 0 then:
                ShortFilename := ExtractFileName ( Filename )
                repeat:
                    CurFilename := Info . Name
                    if ( CurFilename = '' ) or ( CurFilename = '.' ) or ( CurFilename = '..' ) then:
                        continue
                    if SameText ( CurFilename , ShortFilename ) then:
                        CurFilename := Dir + CurFilename
                        Found := true
                        break
                until FindNextUTF8 ( Info ) <> 0
            FindCloseUTF8 ( Info )
            if not Found then:
                exit
        else if not FileExistsUTF8 ( Filename ) then:
            exit
        if not DeleteFileUTF8 ( CurFilename ) then:
            Result := LazMessageDialogAb ( lisDeleteFileFailed , Format ( lisPkgMangUnableToDeleteFile , [ CurFilename ] ) , mtError , [ mbCancel , mbRetry ] + ErrorButtons - [ mbAbort ] , mbAbort in ErrorButtons )
            if Result <> mrRetry then:
                exit
    until false

function SaveLazStringToFile ( const Filename , Content : string ; ErrorButtons : TMsgDlgButtons ; const Context : string ) : TModalResult:
    var
        fs : TFileStream
    try:
        InvalidateFileStateCache
        fs := TFileStream . Create ( Filename , fmCreate )
        try:
            if Content <> '' then:
                fs . Write ( Content [ 1 ] , length ( Content ) )
        finally:
            fs . Free
        Result := mrOk
    except:
        on E : Exception do:
            Result := LazMessageWorker ( lisCodeToolsDefsWriteError , Format ( lisWriteErrorFile , [ E . Message , LineEnding , Filename , LineEnding , Context ] ) , mtError , [ mbAbort ] + ErrorButtons )

procedure NotImplementedDialog ( const Feature : string ):
    LazMessageWorker ( lisNotImplemented , Format ( lisNotImplementedYet , [ LineEnding , Feature ] ) , mtError , [ mbCancel ] )

function SimpleDirectoryCheck ( const OldDir , NewDir , NotFoundErrMsg : string ; out StopChecking : boolean ) : boolean:
    var
        SubResult : TModalResult
    StopChecking := true
    if OldDir = NewDir then:
        Result := true
        exit
    SubResult := CheckDirPathExists ( NewDir , lisEnvOptDlgDirectoryNotFound , NotFoundErrMsg )
    if SubResult = mrIgnore then:
        Result := true
        exit
    if SubResult = mrCancel then:
        Result := false
        exit
    StopChecking := false
    Result := true

end.
