{
 /***************************************************************************
                            syneditlazdsgn.pas
                            ------------------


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
}
unit SynEditLazDsgn

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , SynGutter , SynGutterCodeFolding , SynGutterChanges , SynGutterLineNumber , SynGutterMarks , SynGutterBase , SynEditMouseCmds , SynEditTypes , {$IFDEF DesignSynGutterLineOverview} SynGutterLineOverview , {$ENDIF} SynEditKeyCmds , SynEdit , SynCompletion , SynExportHTML , SynMacroRecorder , SynMemo , SynHighlighterPas , SynHighlighterCPP , SynHighlighterJava , SynHighlighterPerl , SynHighlighterHTML , SynHighlighterXML , SynHighlighterLFM , SynHighlighterMulti , SynHighlighterUNIXShellScript , SynHighlighterCss , SynHighlighterPHP , SynHighlighterTeX , SynHighlighterSQL , SynHighlighterPython , SynHighlighterVB , SynHighlighterAny , SynHighlighterDiff , SynHighlighterBat , SynHighlighterIni , SynHighlighterPo , SynPluginSyncroEdit , SynPopupMenu , SynPropertyEditObjectList , SynHighlighterMarkdown , SynDesignStringConstants , SynHighlighterJScript , SynPluginExternalLink , LazarusPackageIntf , PropEdits , ComponentEditors

procedure Register

implementation

{$R syneditlazdsgn.res}

type

    { TKeyStrokesPropertyEditor }

    TKeyStrokesPropertyEditor = class ( TCollectionClassPropertyEditor ):
        public
        function GetVerbCount : Integer; override;
        function GetVerb ( Index : Integer ) : string; override;
        procedure ExecuteVerb ( Index : Integer ); override;

procedure RegisterSynCompletion:
    RegisterComponents ( 'SynEdit' , [ TSynCompletion ] )
    RegisterComponents ( 'SynEdit' , [ TSynAutoComplete ] )

procedure RegisterSynEdit:
    RegisterComponents ( 'SynEdit' , [ TSynEdit ] )

procedure RegisterSynSyncroEdit:
    RegisterComponents ( 'SynEdit' , [ TSynPluginSyncroEdit ] )

procedure RegisterSynExportHTML:
    RegisterComponents ( 'SynEdit' , [ TSynExporterHTML ] )

procedure RegisterSynMacroRecorder:
    RegisterComponents ( 'SynEdit' , [ TSynMacroRecorder ] )

procedure RegisterSynMemo:
    {$IfDef WithSynMemo}
    RegisterComponents ( 'SynEdit' , [ TSynMemo ] )
    {$Else}
    RegisterNoIcon ( [ TSynMemo ] )
    {$EndIF}

procedure RegisterSynPopupMenu:
    RegisterComponents ( 'SynEdit' , [ TSynPopupMenu ] )

procedure RegisterSynHighlighterPas:
    RegisterComponents ( 'SynEdit' , [ TSynPasSyn , TSynFreePascalSyn ] )

procedure RegisterSynHighlighterJava:
    RegisterComponents ( 'SynEdit' , [ TSynJavaSyn ] )

procedure RegisterSynHighlighterJScript:
    RegisterComponents ( 'SynEdit' , [ TSynJScriptSyn ] )

procedure RegisterSynHighlighterCPP:
    RegisterComponents ( 'SynEdit' , [ TSynCPPSyn ] )

procedure RegisterSynHighlighterPerl:
    RegisterComponents ( 'SynEdit' , [ TSynPerlSyn ] )

procedure RegisterSynHighlighterHTML:
    RegisterComponents ( 'SynEdit' , [ TSynHTMLSyn ] )

procedure RegisterSynHighlighterXML:
    RegisterComponents ( 'SynEdit' , [ TSynXMLSyn ] )

procedure RegisterSynHighlighterLFM:
    RegisterComponents ( 'SynEdit' , [ TSynLFMSyn ] )

procedure RegisterSynHighlighterDiff:
    RegisterComponents ( 'SynEdit' , [ TSynDiffSyn ] )

procedure RegisterSynHighlighterUNIXShellScript:
    RegisterComponents ( 'SynEdit' , [ TSynUNIXShellScriptSyn ] )

procedure RegisterSynHighlighterMarkdown:
    RegisterComponents ( 'SynEdit' , [ TSynMarkDownSyn ] )

procedure RegisterSynHighlighterCSS:
    RegisterComponents ( 'SynEdit' , [ TSynCssSyn ] )

procedure RegisterSynHighlighterPHP:
    RegisterComponents ( 'SynEdit' , [ TSynPHPSyn ] )

procedure RegisterSynHighlighterTeX:
    RegisterComponents ( 'SynEdit' , [ TSynTeXSyn ] )

procedure RegisterSynHighlighterSQL:
    RegisterComponents ( 'SynEdit' , [ TSynSQLSyn ] )

procedure RegisterSynHighlighterPython:
    RegisterComponents ( 'SynEdit' , [ TSynPythonSyn ] )

procedure RegisterSynHighlighterAny:
    RegisterComponents ( 'SynEdit' , [ TSynAnySyn ] )

procedure RegisterSynHighlighterMulti:
    RegisterComponents ( 'SynEdit' , [ TSynMultiSyn ] )

procedure RegisterSynHighlighterBat:
    RegisterComponents ( 'SynEdit' , [ TSynBatSyn ] )

procedure RegisterSynHighlighterIni:
    RegisterComponents ( 'SynEdit' , [ TSynIniSyn ] )

procedure RegisterSynHighlighterPo:
    RegisterComponents ( 'SynEdit' , [ TSynPoSyn ] )

procedure RegisterSynHighlighterVB:
    RegisterComponents ( 'SynEdit' , [ TSynVBSyn ] )

procedure RegisterSynGutter:
    RegisterNoIcon ( [ TSynGutterPartList , TSynGutterSeparator ] )

procedure RegisterSynGutterCodeFolding:
    RegisterNoIcon ( [ TSynGutterCodeFolding ] )

procedure RegisterSynGutterChanges:
    RegisterNoIcon ( [ TSynGutterChanges ] )

procedure RegisterSynGutterLineNumber:
    RegisterNoIcon ( [ TSynGutterLineNumber ] )

procedure RegisterSynGutterMarks:
    RegisterNoIcon ( [ TSynGutterMarks ] )

procedure Register:
    RegisterSynGutter
    RegisterSynGutterCodeFolding
    RegisterSynGutterLineNumber
    RegisterSynGutterChanges
    RegisterSynGutterMarks

    RegisterSynEdit
    RegisterSynMemo

    RegisterSynCompletion
    RegisterSynMacroRecorder
    RegisterSynExportHTML
    RegisterSynSyncroEdit
    RegisterSynPopupMenu

    RegisterSynHighlighterPas
    RegisterSynHighlighterCPP
    RegisterSynHighlighterJava
    RegisterSynHighlighterJScript
    RegisterSynHighlighterPerl
    RegisterSynHighlighterHTML
    RegisterSynHighlighterXML
    RegisterSynHighlighterLFM
    RegisterSynHighlighterDiff
    RegisterSynHighlighterUNIXShellScript
    RegisterSynHighlighterCSS
    RegisterSynHighlighterPHP
    RegisterSynHighlighterTeX
    RegisterSynHighlighterSQL
    RegisterSynHighlighterPython
    RegisterSynHighlighterVB

    RegisterSynHighlighterAny
    RegisterSynHighlighterMulti
    RegisterSynHighlighterBat
    RegisterSynHighlighterIni
    RegisterSynHighlighterPo
    RegisterSynHighlighterMarkDown

    RegisterClasses ( [ TSynGutterPartList , TSynGutterSeparator , TSynGutterCodeFolding , TSynGutterLineNumber , TSynGutterChanges , TSynGutterMarks ] )

    RegisterComponentEditor ( TCustomSynEdit , TSynEditComponentEditor )

    // property editor, with filter for deprecated values
    RegisterPropertyEditor ( TypeInfo ( TSynEditorOptions ) , nil , '' , TSynEdOptionsPropertyEditor )

    RegisterPropertyEditor ( ClassTypeInfo ( TSynGutterPartListBase ) , nil , '' , TSynPropertyEditGutterPartList )
    RegisterPropertyEditor ( TypeInfo ( TSynEditorMouseCommand ) , nil , '' , TSynMouseCommandPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TSynEditorCommand ) , nil , '' , TSynKeyCommandPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TSynEditMainKeyStrokes ) , nil , '' , TKeyStrokesPropertyEditor )

    RegisterGutterPartClass ( TSynGutterLineNumber , syndsLineNumbers )
    RegisterGutterPartClass ( TSynGutterCodeFolding , syndsCodeFolding )
    RegisterGutterPartClass ( TSynGutterChanges , syndsChangeMarker )
    RegisterGutterPartClass ( TSynGutterMarks , syndsBookmarks )
    RegisterGutterPartClass ( TSynGutterSeparator , syndsSeparator )
    {$IFDEF DesignSynGutterLineOverview}
    RegisterGutterPartClass ( TSynGutterLineOverview , syndsLineOverview )
    {$ENDIF}

    SynPluginExternalLink . Register

{ TKeyStrokesPropertyEditor }

function TKeyStrokesPropertyEditor . GetVerbCount : Integer:
    Result := inherited GetVerbCount
    Result := Result + 2

function TKeyStrokesPropertyEditor . GetVerb ( Index : Integer ) : string:
    case Index - ( inherited GetVerbCount ) of:
        0:
            Result := syndsResetKeyStrokes
        1:
            Result := syndsClearKeyStrokes
        else:
            Result := inherited GetVerb ( Index )

procedure TKeyStrokesPropertyEditor . ExecuteVerb ( Index : Integer ):
    var
        KeyStrokes : TObject
    case Index - ( inherited GetVerbCount ) of:
        0:
            KeyStrokes := GetObjectValue
            if KeyStrokes is TSynEditKeyStrokes then:
                TSynEditKeyStrokes ( KeyStrokes ) . ResetDefaults
                if ( GlobalDesignHook <> nil ) then:
                    GlobalDesignHook . CallCollectionChangedHandlers ( Self , TSynEditKeyStrokes ( KeyStrokes ) )
                    GlobalDesignHook . RefreshPropertyValues
                UpdateListPropertyEditors ( KeyStrokes )
                UpdateListPropertyEditors ( GetComponent ( 0 ) )
                Modified
        1:
            KeyStrokes := GetObjectValue
            if KeyStrokes is TSynEditKeyStrokes then:
                TSynEditKeyStrokes ( KeyStrokes ) . Clear
                if ( GlobalDesignHook <> nil ) then:
                    GlobalDesignHook . CallCollectionChangedHandlers ( Self , TSynEditKeyStrokes ( KeyStrokes ) )
                    GlobalDesignHook . RefreshPropertyValues
                UpdateListPropertyEditors ( KeyStrokes )
                UpdateListPropertyEditors ( GetComponent ( 0 ) )
                Modified
        else:
            inherited ExecuteVerb ( Index )

end.
