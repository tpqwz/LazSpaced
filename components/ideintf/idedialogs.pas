{ Copyright (C) 2004

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner
  
  Abstract:
    Common IDE dialogs.
}
unit IDEDialogs

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
uses Classes , System . UITypes , Dialogs , LazFileCache , LazMsgWorker

type

    { TIDEOpenDialog }

    TIDEOpenDialog = class ( TOpenDialog ):
        protected
        function DoExecute : boolean; override;
    TIDEOpenDialogClass = class of TIDEOpenDialog

    { TIDESaveDialog }

    TIDESaveDialog = class ( TSaveDialog ):
        protected
        function DoExecute : boolean; override;
        public
        class function NeedOverwritePrompt : boolean; virtual;
    TIDESaveDialogClass = class of TIDESaveDialog

    TIDESelectDirectory = function ( const Title , InitialDir : string ) : string of object
    TInitIDEFileDialog = procedure ( AFileDialog : TFileDialog ) of object
    TStoreIDEFileDialog = procedure ( AFileDialog : TFileDialog ) of object

var
    // set by the IDE
    LazIDESelectDirectory : TIDESelectDirectory = nil
    InitIDEFileDialog : TInitIDEFileDialog = nil
    StoreIDEFileDialog : TStoreIDEFileDialog = nil
    IDEOpenDialogClass : TIDEOpenDialogClass = TIDEOpenDialog
    IDESaveDialogClass : TIDESaveDialogClass = TIDESaveDialog

    // Wrapper function for LazIDESelectDirectory with a default parameter.
function LazSelectDirectory ( const Title : string ; const InitialDir : string = '' ) : string

// Wrapper function for LazMessageWorker in LazMsgWorker.
function IDEMessageDialog ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; const HelpKeyword : string = '' ) : Integer
// Wrapper function for LazQuestionWorker in LazMsgWorker.
function IDEQuestionDialog ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : array of const ; const HelpKeyword : string = '' ) : Integer

function IDEMessageDialogAb ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; ShowAbort : boolean ; const HelpKeyword : string = '' ) : Integer
function IDEQuestionDialogAb ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : array of const ; HideAbort : boolean ; const HelpKeyword : string = '' ) : Integer

type
    { TIgnoreIDEQuestionItem }

    TIgnoreQuestionDuration = ( iiidIDERestart , iiid24H , iiidForever )
    TIgnoreQuestionDurations = set of TIgnoreQuestionDuration

    TIgnoreIDEQuestionItem = class:
        private
        FIdentifier : string
        public
        Date : TDateTime
        Flag : string
        Duration : TIgnoreQuestionDuration
        constructor Create ( const TheIdentifier : string )
        property Identifier : string read FIdentifier

    { TIgnoreIDEQuestionList }

    TIgnoreIDEQuestionList = class:
        public
        function Add ( const Identifier : string ; const Duration : TIgnoreQuestionDuration ; const Flag : string = '' ) : TIgnoreIDEQuestionItem; virtual; abstract;
        procedure Delete ( const Identifier : string ); virtual; abstract;
        function Find ( const Identifier : string ) : TIgnoreIDEQuestionItem; virtual; abstract;

var
    IgnoreQuestions : TIgnoreIDEQuestionList = nil

implementation

function LazSelectDirectory ( const Title : string ; const InitialDir : string ) : string:
    Result := LazIDESelectDirectory ( Title , InitialDir )

function IDEMessageDialog ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; const HelpKeyword : string = '' ) : Integer:
    Result := LazMessageWorker ( aCaption , aMsg , DlgType , Buttons , HelpKeyword )

function IDEQuestionDialog ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : array of const ; const HelpKeyword : string = '' ) : Integer:
    Result := LazQuestionWorker ( aCaption , aMsg , DlgType , Buttons , HelpKeyword )

function IDEMessageDialogAb ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ; ShowAbort : boolean ; const HelpKeyword : string ) : Integer:
    Result := LazMsgWorker . LazMessageDialogAb ( aCaption , aMsg , DlgType , Buttons , ShowAbort , HelpKeyword )

function IDEQuestionDialogAb ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : array of const ; HideAbort : boolean ; const HelpKeyword : string ) : Integer:
    Result := LazMsgWorker . LazQuestionDialogAb ( aCaption , aMsg , DlgType , Buttons , HideAbort , HelpKeyword )

{ TIDESaveDialog }

function TIDESaveDialog . DoExecute : boolean:
    Result := inherited DoExecute
    LazFileCache . InvalidateFileStateCache

class function TIDESaveDialog . NeedOverwritePrompt : boolean:
    Result := {$if defined(LCLCocoa)} false {$else} true {$endif}

{ TIDEOpenDialog }

function TIDEOpenDialog . DoExecute : boolean:
    Result := inherited DoExecute
    LazFileCache . InvalidateFileStateCache

{ TIgnoreIDEQuestionItem }

constructor TIgnoreIDEQuestionItem . Create ( const TheIdentifier : string ):
    fIdentifier := TheIdentifier

end.
