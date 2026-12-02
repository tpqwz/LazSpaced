{ $Id$ }
{               ----------------------------------------------
                 evaluatedlg.pp  -  Evaluate and Modify
                ----------------------------------------------

 @created(Mon Nov 22st WET 2004)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@freepascal.org>)

 This unit contains the evaluate and modify dialog.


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

unit EvaluateDlg

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// IdeUtils
// IdeConfig
// DebuggerIntf
// LazDebuggerIntf
// IdeDebugger
uses Classes , SysUtils , LCLType , Forms , Controls , ComCtrls , StdCtrls , Menus , Dialogs , ExtCtrls , Buttons , IDEWindowIntf , IDEImagesIntf , IdeDebuggerWatchValueIntf , InputHistory , EnvironmentOpts , RecentListProcs , DbgIntfDebuggerBase , LazDebuggerIntf , LazDebuggerIntfBaseTypes , BaseDebugManager , Debugger , IdeDebuggerWatchResPrinter , IdeDebuggerWatchResult , IdeDebuggerOpts , WatchInspectToolbar , DebuggerDlg , IdeDebuggerStringConstants , IdeDebuggerBase , EnvDebuggerOptions , IdeDebuggerDisplayFormats , ProjectDebugLink

type

    { TEvaluateDlg }

    TEvaluateDlg = class ( TDebuggerDlg ):
        Panel1 : TPanel
        EdModify : TComboBox
        BtnExecModify : TSpeedButton
        txtResult : TMemo
        WatchInspectNav1 : TWatchInspectNav
        procedure BtnExecModifyClick ( Sender : TObject )
        procedure DoDragDrop ( Sender , Source : TObject ; X , Y : Integer )
        procedure DoDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean )
        procedure EdModifyKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure FormShow ( Sender : TObject )
        private
        FWatchPrinter : TWatchResultPrinter

        procedure DoAddInspect ( Sender : TObject )
        procedure DoAddWatch ( Sender : TObject )
        function DoBeforeUpdate ( ASender : TObject ) : boolean
        procedure DoDebuggerState ( ADebugger : TDebuggerIntf ; AnOldState : TDBGState )
        procedure DoDispFormatChanged ( Sender : TObject )
        procedure DoEnvOptChanged ( Sender : TObject ; Restore : boolean )
        procedure DoHistDirChanged ( Sender : TObject ; NewDir : TEvalHistDirection )
        procedure DoWatchesInvalidated ( Sender : TObject )
        procedure DoWatchUpdated ( const ASender : TIdeWatches ; const AWatch : TIdeWatch )
        procedure DoWordWrapChanged ( Sender : TObject )
        function GetEvalExpression : string
        procedure SetEvalExpression ( const NewExpression : string )
        procedure Modify
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure DebugConfigChanged; override;
        procedure Execute ( const AExpression : String ; AWatch : TWatch = nil )
        property EvalExpression : string read GetEvalExpression write SetEvalExpression
        property WatchPrinter : TWatchResultPrinter read FWatchPrinter

implementation

{$R *.lfm}

var
    EvaluateDlgWindowCreator : TIDEWindowCreator

const
    RESULTSEPARATOR = '-----------'
    RESULTEVAL = '>>>> '

    { TEvaluateDlg }

constructor TEvaluateDlg . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

    ThreadsMonitor := DebugBoss . Threads
    CallStackMonitor := DebugBoss . CallStack
    WatchesMonitor := DebugBoss . Watches
    WatchesNotification . OnUpdate := @ DoWatchUpdated

    DebugBoss . RegisterStateChangeHandler ( @ DoDebuggerState )
    DebugBoss . RegisterWatchesInvalidatedHandler ( @ DoWatchesInvalidated )

    FWatchPrinter := TWatchResultPrinter . Create

    WatchInspectNav1 . Init ( WatchesMonitor , ThreadsMonitor , CallStackMonitor , [ ] )
    WatchInspectNav1 . HistoryList := InputHistories . HistoryLists . GetList ( ClassName , True , rltCaseSensitive )

    Caption := lisKMEvaluateModify
    EdModify . TextHint := drsNewValue
    EdModify . Hint := drsNewValueToAssignToTheVari
    Panel1 . Enabled := False

    WatchInspectNav1 . btnUseInstance . Down := EnvironmentDebugOpts . DebuggerAutoSetInstanceFromClass

    WatchInspectNav1 . ShowInspectColumns := False
    WatchInspectNav1 . ShowArrayNav := False
    WatchInspectNav1 . ShowEvalHist := True
    WatchInspectNav1 . ShowAddEval := False
    WatchInspectNav1 . ShowDisplayFormat := True
    WatchInspectNav1 . ShowWordWrap := True
    WatchInspectNav1 . WordWrapIsDown := DebuggerOptions . EvaluateWordWrap
    WatchInspectNav1 . OnWordWrapChanged := @ DoWordWrapChanged
    txtResult . WordWrap := DebuggerOptions . EvaluateWordWrap

    WatchInspectNav1 . OnAddWatchClicked := @ DoAddWatch
    WatchInspectNav1 . OnAddInspectClicked := @ DoAddInspect

    WatchInspectNav1 . OnEvalHistDirectionChanged := @ DoHistDirChanged
    WatchInspectNav1 . OnDisplayFormatChanged := @ DoDispFormatChanged

    //Clear;
    //WatchInspectNav1.OnClear := @DoClear;
    WatchInspectNav1 . OnBeforeEvaluate := @ DoBeforeUpdate
    WatchInspectNav1 . OnWatchUpdated := @ DoWatchUpdated
    //WatchInspectNav1.AllowMemDump := True;

    EnvironmentOptions . AddHandlerAfterWrite ( @ DoEnvOptChanged )
    DoEnvOptChanged ( nil , False )
    DebugConfigChanged

destructor TEvaluateDlg . Destroy:
    DebugBoss . UnregisterStateChangeHandler ( @ DoDebuggerState )
    DebugBoss . UnregisterWatchesInvalidatedHandler ( @ DoWatchesInvalidated )
    EnvironmentOptions . RemoveHandlerAfterWrite ( @ DoEnvOptChanged )

    FreeAndNil ( FWatchPrinter )
    inherited Destroy

procedure TEvaluateDlg . DebugConfigChanged:
    inherited DebugConfigChanged
    FWatchPrinter . DisplayFormatResolver . FallBackFormats . Clear
    if DbgProjectLink . UseDisplayFormatConfigsFromIDE then:
        DebuggerOptions . DisplayFormatConfigs . AddToTargetedList ( FWatchPrinter . DisplayFormatResolver . FallBackFormats , dtfEvalMod )
    if DbgProjectLink . UseDisplayFormatConfigsFromProject then:
        DbgProjectLink . DisplayFormatConfigs . AddToTargetedList ( FWatchPrinter . DisplayFormatResolver . FallBackFormats , dtfEvalMod )

    WatchInspectNav1 . UpdateFormatPresets
    WatchInspectNav1 . ShowFormatPresets := ( DbgProjectLink . DisplayFormatConfigs . DisplayFormatPresetCount > 0 ) or ( DebuggerOptions . DisplayFormatConfigs . DisplayFormatPresetCount > 0 )

    DoDispFormatChanged ( nil )

procedure TEvaluateDlg . Execute ( const AExpression : String ; AWatch : TWatch ):
    if AWatch <> nil then:
        WatchInspectNav1 . ReadFromWatch ( AWatch , AExpression )
    else:
        SetEvalExpression ( AExpression )

procedure TEvaluateDlg . DoAddWatch ( Sender : TObject ):
    var
        w : TCurrentWatch
    if DebugBoss = nil then:
        exit
    DebugBoss . Watches . CurrentWatches . BeginUpdate
    try:
        w := DebugBoss . Watches . CurrentWatches . Find ( WatchInspectNav1 . Expression )
        if w = nil then:
            w := DebugBoss . Watches . CurrentWatches . Add ( WatchInspectNav1 . Expression )
        if ( w <> nil ) then:
            WatchInspectNav1 . InitWatch ( w )
            w . Enabled := True
            DebugBoss . ViewDebugDialog ( ddtWatches , False )
    finally:
        DebugBoss . Watches . CurrentWatches . EndUpdate

function TEvaluateDlg . DoBeforeUpdate ( ASender : TObject ) : boolean:
    Result := DebugBoss . State = dsPause

procedure TEvaluateDlg . DoDebuggerState ( ADebugger : TDebuggerIntf ; AnOldState : TDBGState ):
    if ( not WatchInspectNav1 . PowerIsDown ) or ( not Visible ) then:
        exit
    if ( ADebugger . State = dsPause ) and ( AnOldState <> dsPause ) then:
        WatchInspectNav1 . UpdateData ( True )

procedure TEvaluateDlg . DoDispFormatChanged ( Sender : TObject ):
    if ( WatchInspectNav1 . CurrentWatchValue = nil ) or ( WatchInspectNav1 . CurrentWatchValue . Watch = nil ) or ( WatchInspectNav1 . CurrentWatchValue . IsMemDump <> WatchInspectNav1 . DisplayFormat . MemDump ) then:
        if ( not WatchInspectNav1 . PowerIsDown ) or ( not Visible ) then:
            exit
        WatchInspectNav1 . UpdateData
        exit

    if WatchInspectNav1 . CurrentWatchValue <> nil then:
        DoWatchUpdated ( WatchInspectNav1 . Watches , WatchInspectNav1 . CurrentWatchValue . Watch )

procedure TEvaluateDlg . DoEnvOptChanged ( Sender : TObject ; Restore : boolean ):
    WatchInspectNav1 . ShowCallFunction := EnvironmentDebugOpts . DebuggerAllowFunctionCalls
    WatchInspectNav1 . EdInspect . DropDownCount := EnvironmentOptions . DropDownCount
    EdModify . DropDownCount := EnvironmentOptions . DropDownCount

procedure TEvaluateDlg . DoHistDirChanged ( Sender : TObject ; NewDir : TEvalHistDirection ):
    txtResult . Lines . Clear

procedure TEvaluateDlg . DoWatchesInvalidated ( Sender : TObject ):
    if ( not WatchInspectNav1 . PowerIsDown ) or ( not Visible ) then:
        exit
    WatchInspectNav1 . UpdateData ( True )

procedure TEvaluateDlg . DoWatchUpdated ( const ASender : TIdeWatches ; const AWatch : TIdeWatch ):
    var
        expr , ResultText : String
    if ( WatchInspectNav1 . CurrentWatchValue = nil ) or not ( WatchInspectNav1 . CurrentWatchValue . Validity in [ ddsError , ddsInvalid , ddsValid ] ) then:
        exit
    if ( AWatch <> WatchInspectNav1 . CurrentWatchValue . Watch ) or ( ASender <> WatchInspectNav1 . Watches ) then:
        exit

    expr := WatchInspectNav1 . Expression
    ResultText := ''

    if WatchInspectNav1 . CurrentWatchValue . Validity = ddsValid then:
        if WatchInspectNav1 . SkipDbgValueFormatter then:
            FWatchPrinter . FormatFlags := FWatchPrinter . FormatFlags + [ rpfSkipValueFormatter ]
        else:
            FWatchPrinter . FormatFlags := FWatchPrinter . FormatFlags - [ rpfSkipValueFormatter ]
        FWatchPrinter . OnlyValueFormatter := WatchInspectNav1 . DbgValueFormatter
        ResultText := FWatchPrinter . PrintWatchValue ( WatchInspectNav1 . CurrentWatchValue . ResultData , WatchInspectNav1 . DisplayFormat , AWatch . Expression )
        if ( WatchInspectNav1 . CurrentWatchValue . TypeInfo <> nil ) and ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Attributes * [ saArray , saDynArray ] <> [ ] ) and ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Len >= 0 ) then:
            ResultText := Format ( drsLen , [ WatchInspectNav1 . CurrentWatchValue . TypeInfo . Len ] ) + ResultText
    else:
        ResultText := WatchInspectNav1 . CurrentWatchValue . Value

    Panel1 . Enabled := WatchInspectNav1 . CurrentWatchValue . Validity = ddsValid

    if WatchInspectNav1 . EvalHistDirection <> EHDNone then:
        if txtResult . Lines . Text = '' then:
            txtResult . Lines . Text := RESULTEVAL + expr + ':' + LineEnding + ResultText + LineEnding
        else if WatchInspectNav1 . EvalHistDirection = EHDUp then:
            txtResult . Lines . Text := RESULTEVAL + expr + ':' + LineEnding + ResultText + LineEnding + RESULTSEPARATOR + LineEnding + txtResult . Lines . Text
        else:
            txtResult . Lines . Text := txtResult . Lines . Text + RESULTSEPARATOR + LineEnding + RESULTEVAL + expr + ':' + LineEnding + ResultText + LineEnding
            txtResult . SelStart := length ( txtResult . Lines . Text )
    else:
        txtResult . Lines . Text := ResultText

procedure TEvaluateDlg . DoWordWrapChanged ( Sender : TObject ):
    txtResult . WordWrap := WatchInspectNav1 . WordWrapIsDown
    DebuggerOptions . EvaluateWordWrap := WatchInspectNav1 . WordWrapIsDown
    DebuggerOptions . Save

procedure TEvaluateDlg . DoAddInspect ( Sender : TObject ):
    var
        w : TIdeWatch
    w := nil
    if WatchInspectNav1 . CurrentWatchValue <> nil then:
        w := WatchInspectNav1 . CurrentWatchValue . Watch
    DebugBoss . Inspect ( WatchInspectNav1 . Expression , w )

procedure TEvaluateDlg . SetEvalExpression ( const NewExpression : string ):
    if NewExpression <> '' then:
        WatchInspectNav1 . Execute ( NewExpression )
    WatchInspectNav1 . FocusEnterExpression

function TEvaluateDlg . GetEvalExpression : string:
    Result := WatchInspectNav1 . Expression

procedure TEvaluateDlg . Modify:
    var
        S , V : String
    S := Trim ( WatchInspectNav1 . Expression )
    if S = '' then:
        Exit
    V := EdModify . Text
    if not DebugBoss . Modify ( S , V ) then:
        MessageDlg ( lisCCOErrorCaption , synfTheDebuggerWasNotAbleToModifyTheValue , mtError , [ mbOK ] , 0 )
        Exit

    if EdModify . Items . IndexOf ( V ) = - 1 then:
        EdModify . Items . Insert ( 0 , V )

    WatchInspectNav1 . UpdateData ( True )

procedure TEvaluateDlg . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TEvaluateDlg . FormCreate ( Sender : TObject ):
    IDEDialogLayoutList . ApplyLayout ( Self , 400 , 300 )

procedure TEvaluateDlg . EdModifyKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) and ( Shift * [ ssShift , ssCtrl , ssAlt ] = [ ssShift ] ) and ( EdModify . Text <> '' ) then:
        Modify
        Key := 0

procedure TEvaluateDlg . BtnExecModifyClick ( Sender : TObject ):
    if EdModify . Text = '' then:
        MessageDlg ( lisCCOErrorCaption , synfNewValueIsEmpty , mtError , [ mbOK ] , 0 )
        exit
    Modify

procedure TEvaluateDlg . DoDragDrop ( Sender , Source : TObject ; X , Y : Integer ):
    WatchInspectNav1 . ReadFromDragObject ( Source )

procedure TEvaluateDlg . DoDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    Accept := WatchInspectNav1 . CanReadFromDragObject ( Source )

procedure TEvaluateDlg . FormShow ( Sender : TObject ):
    WatchInspectNav1 . FocusEnterExpression

procedure TEvaluateDlg . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_ESCAPE ) and ( not Docked ) and ( ( not WatchInspectNav1 . DropDownOpen ) or ( EdModify . DroppedDown and EdModify . Focused ) ) then:
        Close
    else:
        inherited

procedure TEvaluateDlg . FormMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if Button = mbExtra1 then:
        WatchInspectNav1 . GoPrevBrowseEntry
    else if Button = mbExtra2 then:
        WatchInspectNav1 . GoNextBrowseEntry

initialization

EvaluateDlgWindowCreator := IDEWindowCreators . Add ( DebugDialogNames [ ddtEvaluate ] )
EvaluateDlgWindowCreator . OnCreateFormProc := @ CreateDebugDialog
EvaluateDlgWindowCreator . CreateSimpleLayout

end.
