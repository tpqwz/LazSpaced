{***************************************************************************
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

  Abstract:
    Frame to edit custom options and conditionals of compiler options
    (project+packages).
}
unit Compiler_Other_Options

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// Codetools
// BuildIntf
// IdeIntf
// SynEdit
// IdeConfig
// IDE
uses Classes , SysUtils , Math , AVL_Tree , Forms , Controls , Graphics , Dialogs , StdCtrls , ComCtrls , ExtCtrls , Buttons , LCLType , LazUTF8 , LazLoggerBase , CodeToolsCfgScript , KeywordFuncLists , IDEOptionsIntf , CompOptsIntf , IDEOptEditorIntf , IDECommands , LazIDEIntf , SynEdit , SynEditKeyCmds , SynCompletion , ParsedCompilerOpts , CompilerOptions , Compiler , LazarusIDEStrConsts , AllCompilerOptions , DefinesGui , EditorOptions , PackageDefs , SourceSynEditor

type

    { TCompilerOtherOptionsFrame }

    TCompilerOtherOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        btnDefines : TBitBtn
        btnAllOptions : TBitBtn
        btnFcUTF8 : TBitBtn
        grpCustomOptions : TGroupBox
        grpConditionals : TGroupBox
        CondStatusbar : TStatusBar
        CondSynEdit : TSynEdit
        CustomSplitter : TSplitter
        memoCustomOptions : TMemo
        procedure btnAllOptionsClick ( Sender : TObject )
        procedure btnDefinesClick ( Sender : TObject )
        procedure btnFcUTF8Click ( Sender : TObject )
        procedure CondSynEditChange ( Sender : TObject )
        procedure CondSynEditKeyPress ( Sender : TObject ; var {%H-} Key : char )
        procedure CondSynEditProcessUserCommand ( Sender : TObject ; var Command : TSynEditorCommand ; var {%H-} AChar : TUTF8Char ; {%H-} Data : pointer )
        procedure CondSynEditStatusChange ( Sender : TObject ; {%H-} Changes : TSynStatusChanges )
        procedure memoCustomOptionsChange ( Sender : TObject )
        private
        FCompOptions : TBaseCompilerOptions
        FIdleConnected : Boolean
        FIsPackage : boolean
        FLocalOtherDefines : TStrings
        FCompletionHistory : TStrings
        FCompletionValues : TStrings
        FDefaultVariables : TCTCfgScriptVariables
        FHighlighter : TIDESynFreePasSyn
        FStatusMessage : string
        fEngine : TIDECfgScriptEngine
        fSynCompletion : TSynCompletion
        FOptionsReader : TCompilerOptReader
        FOptionsThread : TCompilerOptThread
        FUseComments : boolean
        procedure SetIdleConnected ( AValue : Boolean )
        procedure SetStatusMessage ( const AValue : string )
        procedure StartCompletion
        procedure UpdateCompletionValues
        function GetCondCursorWord : string
        procedure UpdateMessages
        procedure UpdateStatusBar
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure SynCompletionCancel ( Sender : TObject )
        procedure SynCompletionExecute ( Sender : TObject )
        procedure SynCompletionKeyCompletePrefix ( Sender : TObject )
        procedure SynCompletionKeyDelete ( Sender : TObject )
        procedure SynCompletionKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure SynCompletionKeyNextChar ( Sender : TObject )
        procedure SynCompletionKeyPrevChar ( Sender : TObject )
        procedure SynCompletionSearchPosition ( var Position : integer )
        procedure SynCompletionUTF8KeyPress ( Sender : TObject ; var {%H-} UTF8Key : TUTF8Char )
        procedure SynCompletionValidate ( Sender : TObject ; {%H-} KeyChar : TUTF8Char ; {%H-} Shift : TShiftState )
        protected
        procedure SetVisible ( Value : Boolean ); override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function Check : Boolean; override;
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        function NoUtf8RtlSupportYet : Boolean
        property StatusMessage : string read FStatusMessage write SetStatusMessage
        property DefaultVariables : TCTCfgScriptVariables read FDefaultVariables
        property CompletionValues : TStrings read FCompletionValues
        property CompletionHistory : TStrings read FCompletionHistory
        property IdleConnected : Boolean read FIdleConnected write SetIdleConnected
        property OptionsReader : TCompilerOptReader read FOptionsReader

implementation

{$R *.lfm}

const
    FcUTF8 = '-FcUTF8'

    { TCompilerOtherOptionsFrame }

procedure TCompilerOtherOptionsFrame . btnAllOptionsClick ( Sender : TObject ):
    var
        AllOpts : TfrmAllCompilerOptions
    try:
        FOptionsReader . FromCustomOptions ( memoCustomOptions . Lines )
        AllOpts := TfrmAllCompilerOptions . Create ( Nil )
        try:
            AllOpts . OptionsReader := FOptionsReader
            AllOpts . OptionsThread := FOptionsThread
            AllOpts . cbUseComments . Checked := FUseComments
            if AllOpts . ShowModal = mrOK then:
                // Synchronize with custom options memo
                FUseComments := AllOpts . cbUseComments . Checked
                AllOpts . ToCustomOptions ( memoCustomOptions . Lines )
                memoCustomOptions . Invalidate
        finally:
            AllOpts . Free
    except:
        on E : Exception do ShowMessage ( 'Error parsing custom options: ' + E . Message )

procedure TCompilerOtherOptionsFrame . btnDefinesClick ( Sender : TObject ):
    var
        EditForm : TDefinesGuiForm
    EditForm := TDefinesGuiForm . Create ( Nil )
    try:
        try:
            EditForm . OptionsReader := FOptionsReader
            EditForm . OptionsThread := FOptionsThread
            EditForm . CustomOptions := memoCustomOptions . Lines
            EditForm . DefinesCheckList . Items . Assign ( FLocalOtherDefines )
            EditForm . UseComments := FUseComments
            if EditForm . ShowModal = mrOK then:
                FLocalOtherDefines . Assign ( EditForm . DefinesCheckList . Items )
                // Synchronize with custom options memo
                EditForm . ToCustomOptions ( memoCustomOptions . Lines )
                memoCustomOptions . Invalidate
        except:
            on E : Exception do ShowMessage ( 'Error parsing custom options: ' + E . Message )
    finally:
        EditForm . Free

procedure TCompilerOtherOptionsFrame . btnFcUTF8Click ( Sender : TObject ):
    if NoUtf8RtlSupportYet then:
        memoCustomOptions . Lines . Add ( FcUTF8 )

function TCompilerOtherOptionsFrame . NoUtf8RtlSupportYet : Boolean:
    Result := Pos ( FcUTF8 , memoCustomOptions . Text ) = 0

// Events dealing with conditionals SynEdit :

procedure TCompilerOtherOptionsFrame . memoCustomOptionsChange ( Sender : TObject ):
    btnFcUTF8 . Enabled := NoUtf8RtlSupportYet

procedure TCompilerOtherOptionsFrame . CondSynEditChange ( Sender : TObject ):
    UpdateStatusBar
    IdleConnected := True

procedure TCompilerOtherOptionsFrame . CondSynEditKeyPress ( Sender : TObject ; var Key : char ):
    //debugln(['TCompilerOtherOptionsFrame.CondSynEditKeyPress ',ord(Key)]);

procedure TCompilerOtherOptionsFrame . CondSynEditProcessUserCommand ( Sender : TObject ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ):
    if ( Command = ecWordCompletion ) or ( Command = ecIdentCompletion ) then:
        StartCompletion

procedure TCompilerOtherOptionsFrame . CondSynEditStatusChange ( Sender : TObject ; Changes : TSynStatusChanges ):
    if fSynCompletion . TheForm . Visible then:
        //debugln(['TCompilerOtherOptionsFrame.CondSynEditStatusChange ']);
        fSynCompletion . CurrentString := GetCondCursorWord
    UpdateStatusBar

procedure TCompilerOtherOptionsFrame . SynCompletionCancel ( Sender : TObject ):
    {$IFDEF VerboseCOCondSynCompletion}
    debugln ( [ 'TCompilerOtherOptionsFrame.OnSynCompletionCancel ' , fSynCompletion . TheForm . Visible ] )
    {$ENDIF}
    if fSynCompletion . TheForm . Visible then:
        fSynCompletion . Deactivate
    fSynCompletion . RemoveEditor ( CondSynEdit )
    //fSynCompletion.Editor:=nil;

procedure TCompilerOtherOptionsFrame . SynCompletionExecute ( Sender : TObject ):
    {$IFDEF VerboseCOCondSynCompletion}
    debugln ( [ 'TCompilerOtherOptionsFrame.OnSynCompletionExecute ' ] )
    {$ENDIF}

procedure TCompilerOtherOptionsFrame . SynCompletionKeyCompletePrefix ( Sender : TObject ):
    {$IFDEF VerboseCOCondSynCompletion}
    debugln ( [ 'TCompilerOtherOptionsFrame.OnSynCompletionKeyCompletePrefix ToDo' ] )
    {$ENDIF}

procedure TCompilerOtherOptionsFrame . SynCompletionKeyDelete ( Sender : TObject ):
    {$IFDEF VerboseCOCondSynCompletion}
    debugln ( [ 'TCompilerOtherOptionsFrame.OnSynCompletionKeyDelete' ] )
    {$ENDIF}

procedure TCompilerOtherOptionsFrame . SynCompletionKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    {$IFDEF VerboseCOCondSynCompletion}
    debugln ( [ 'TCompilerOtherOptionsFrame.OnSynCompletionKeyDown ' ] )
    {$ENDIF}
    if Key = VK_BACK then:
        Key := VK_UNKNOWN
        if fSynCompletion . CurrentString <> '' then:
            CondSynEdit . CommandProcessor ( ecDeleteLastChar , #0 , nil )

procedure TCompilerOtherOptionsFrame . SynCompletionKeyNextChar ( Sender : TObject ):
    var
        XY : TPoint
        StartX : integer
        EndX : integer
        Line : string
    {$IFDEF VerboseCOCondSynCompletion}
    debugln ( [ 'TCompilerOtherOptionsFrame.OnSynCompletionKeyNextChar ' ] )
    {$ENDIF}
    XY := CondSynEdit . LogicalCaretXY
    if XY . Y > CondSynEdit . Lines . Count then:
        exit
    CondSynEdit . GetWordBoundsAtRowCol ( XY , StartX , EndX )
    if EndX <= XY . X then:
        exit
    Line := CondSynEdit . Lines [ XY . Y - 1 ]
    inc ( XY . X , UTF8CodepointSize ( @ Line [ XY . X - 1 ] ) )
    CondSynEdit . LogicalCaretXY := XY

procedure TCompilerOtherOptionsFrame . SynCompletionKeyPrevChar ( Sender : TObject ):
    var
        XY : TPoint
        StartX : integer
        EndX : integer
        Line : string
    {$IFDEF VerboseCOCondSynCompletion}
    debugln ( [ 'TCompilerOtherOptionsFrame.OnSynCompletionKeyPrevChar ' ] )
    {$ENDIF}
    XY := CondSynEdit . LogicalCaretXY
    if XY . Y > CondSynEdit . Lines . Count then:
        exit
    CondSynEdit . GetWordBoundsAtRowCol ( XY , StartX , EndX )
    if StartX >= XY . X then:
        exit
    Line := CondSynEdit . Lines [ XY . Y - 1 ]
    XY . X := UTF8FindNearestCharStart ( PChar ( Line ) , length ( Line ) , XY . X - 2 ) + 1
    CondSynEdit . LogicalCaretXY := XY

procedure TCompilerOtherOptionsFrame . SynCompletionSearchPosition ( var Position : integer ):
    var
        sl : TStringList
        Prefix : String
        s : string
        i : Integer
    {$IFDEF VerboseCOCondSynCompletion}
    debugln ( [ 'TCompilerOtherOptionsFrame.OnSynCompletionSearchPosition "' , fSynCompletion . CurrentString , '"' ] )
    {$ENDIF}
    Prefix := fSynCompletion . CurrentString
    sl := TStringList . Create
    try:
        Position := - 1
        for i := 0 to CompletionValues . Count - 1 do:
            s := CompletionValues [ i ]
            if SysUtils . CompareText ( Prefix , copy ( s , 1 , length ( Prefix ) ) ) <> 0 then:
                continue
            if ( Position < 0 ) or ( length ( Prefix ) = length ( s ) ) then:
                Position := sl . Count
            sl . AddObject ( s , TObject ( {%H-} Pointer ( PtrUInt ( i ) ) ) )
        fSynCompletion . ItemList . Assign ( sl )
    finally:
        sl . Free

procedure TCompilerOtherOptionsFrame . SynCompletionUTF8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char ):
    {$IFDEF VerboseCOCondSynCompletion}
    debugln ( [ 'TCompilerOtherOptionsFrame.OnSynCompletionUTF8KeyPress ' ] )
    {$ENDIF}

procedure TCompilerOtherOptionsFrame . SynCompletionValidate ( Sender : TObject ; KeyChar : TUTF8Char ; Shift : TShiftState ):
    var
        i : LongInt
        s : string
        p : LongInt
        TxtXY : TPoint
        TxtStartX : integer
        TxtEndX : integer
    {$IFDEF VerboseCOCondSynCompletion}
    debugln ( [ 'TCompilerOtherOptionsFrame.OnSynCompletionValidate ' ] )
    {$ENDIF}
    i := fSynCompletion . Position
    if ( i >= 0 ) and ( i < fSynCompletion . ItemList . Count ) then:
        i := PtrUInt ( fSynCompletion . ItemList . Objects [ i ] )
        if ( i >= 0 ) and ( i < CompletionValues . Count ) then:
            s := CompletionValues [ i ]
            p := System . Pos ( #9 , s )
            if p > 0 then:
                s := copy ( s , 1 , p - 1 )
            TxtXY := CondSynEdit . LogicalCaretXY
            CondSynEdit . GetWordBoundsAtRowCol ( TxtXY , TxtStartX , TxtEndX )
            CondSynEdit . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TCompilerOtherOptionsFrame.OnSynCompletionValidate' ) {$ENDIF}
            try:
                CondSynEdit . BlockBegin := Point ( TxtStartX , TxtXY . Y )
                CondSynEdit . BlockEnd := Point ( TxtEndX , TxtXY . Y )
                CondSynEdit . SelText := s
            finally:
                CondSynEdit . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TCompilerOtherOptionsFrame.OnSynCompletionValidate' ) {$ENDIF}
            FCompletionHistory . Insert ( 0 , s )
            if FCompletionHistory . Count > 100 then:
                FCompletionHistory . Delete ( FCompletionHistory . Count - 1 )

    fSynCompletion . Deactivate

procedure TCompilerOtherOptionsFrame . SetVisible ( Value : Boolean ):
    inherited SetVisible ( Value )
    // Read all compiler options when the page is shown for the first time.
    if Value then:
        if Assigned ( fOptionsThread ) then:
            fOptionsThread . EndParsing
            // Make sure the thread has finished running.
            if FOptionsReader . UpdateTargetParam then:
                FOptionsReader . Clear
                fOptionsThread . StartParsing
                // Read new options.
        else:
            FOptionsReader . CompilerExecutable := LazarusIDE . GetCompilerFilename
            fOptionsThread := TCompilerOptThread . Create ( FOptionsReader )
            fOptionsThread . StartParsing

procedure TCompilerOtherOptionsFrame . SetStatusMessage ( const AValue : string ):
    if FStatusMessage = AValue then:
        exit
    FStatusMessage := AValue
    CondStatusbar . Panels [ 2 ] . Text := FStatusMessage

procedure TCompilerOtherOptionsFrame . SetIdleConnected ( AValue : Boolean ):
    if csDestroying in ComponentState then:
        AValue := false
    if FIdleConnected = AValue then:
        exit
    FIdleConnected := AValue
    if FIdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

procedure TCompilerOtherOptionsFrame . StartCompletion:

    function EditorRowColumnToCompletionXY ( ScreenRowCol : TPoint ; AboveRow : boolean ) : TPoint:
        if not AboveRow then:
            inc ( ScreenRowCol . Y , 1 )
        Result := CondSynEdit . RowColumnToPixels ( ScreenRowCol )
        Result := CondSynEdit . ClientToScreen ( Result )
        if fSynCompletion . TheForm . Parent <> nil then:
            Result := fSynCompletion . TheForm . Parent . ScreenToClient ( Result )

    var
        LogStartX : integer
        LogEndX : integer
        LogXY : TPoint
        ScreenXY : TPoint
        XY : TPoint
        Line : String
    {$IFDEF VerboseCOCondSynCompletion}
    debugln ( [ 'TCompOptBuildMacrosFrame.StartCompletion START' ] )
    {$ENDIF}
    UpdateCompletionValues
    fSynCompletion . ItemList . Assign ( CompletionValues )

    // get row and column of word start at cursor
    LogXY := CondSynEdit . LogicalCaretXY
    CondSynEdit . GetWordBoundsAtRowCol ( LogXY , LogStartX , LogEndX )
    LogEndX := Min ( LogEndX , LogXY . X )
    // convert text row,column to screen row,column
    ScreenXY := CondSynEdit . PhysicalToLogicalPos ( Point ( LogStartX , LogXY . Y ) )
    // convert screen row,column to coordinates for the completion form
    XY := EditorRowColumnToCompletionXY ( ScreenXY , false )

    if XY . Y + fSynCompletion . TheForm . Height > fSynCompletion . TheForm . Parent . ClientHeight then:
        // place completion above text
        XY := EditorRowColumnToCompletionXY ( ScreenXY , true )
        dec ( XY . Y , fSynCompletion . TheForm . Height )

    // show completion box
    //fSynCompletion.AddEditor(CondSynEdit);
    fSynCompletion . Editor := CondSynEdit
    Line := CondSynEdit . LineText
    fSynCompletion . Execute ( copy ( Line , LogStartX , LogEndX - LogStartX ) , XY . X , XY . Y )
    debugln ( [ 'TCompilerOtherOptionsFrame.StartCompletion XY=' , dbgs ( XY ) , ' fSynCompletion.TheForm.BoundsRect=' , dbgs ( fSynCompletion . TheForm . BoundsRect ) ] )

procedure TCompilerOtherOptionsFrame . UpdateCompletionValues:

    function HasWord ( const aName : string ) : Boolean:
        var
            i : Integer
            s : string
            p : LongInt
        for i := 0 to CompletionValues . Count - 1 do:
            s := CompletionValues [ i ]
            p := System . Pos ( #9 , s )
            if p > 0 then:
                s := copy ( s , 1 , p - 1 )
            if SysUtils . CompareText ( s , aName ) = 0 then:
                exit ( true )
        Result := false

    procedure AddKeyword ( aName : string ):
        CompletionValues . Add ( aName )

    procedure AddWord ( aName : string ):
        aName := dbgstr ( aName )
        if aName = '' then:
            exit
        if HasWord ( aName ) then:
            exit
        CompletionValues . Add ( aName )

    procedure AddVar ( aName , aValue : string ):
        var
            s : String
        aName := dbgstr ( aName )
        if aName = '' then:
            exit
        if HasWord ( aName ) then:
            exit
        s := dbgstr ( aValue )
        if length ( s ) > 50 then:
            s := copy ( s , 1 , 50 ) + '...'
        s := aName + #9 + aValue
        CompletionValues . Add ( s )

    var
        Node : TAVLTreeNode
        V : PCTCfgScriptVariable
        s : String
        p : PChar
        AtomStart : PChar
        pcov : TParsedCompilerOptString
        pcouv : TParsedCompilerOptString
        i : Integer
        j : Integer
        Macro : TLazBuildMacro
    CompletionValues . Clear

    // add default variables with values
    Node := DefaultVariables . Tree . FindLowest
    while Node <> nil do:
        V := PCTCfgScriptVariable ( Node . Data )
        AddVar ( V ^ . Name , GetCTCSVariableAsString ( V ) )
        Node := DefaultVariables . Tree . FindSuccessor ( Node )

    // add keywords and operands
    AddKeyword ( 'if' )
    AddKeyword ( 'then' )
    AddKeyword ( 'else' )
    AddKeyword ( 'begin' )
    AddKeyword ( 'end' )
    AddKeyword ( 'not' )
    AddKeyword ( 'and' )
    AddKeyword ( 'or' )
    AddKeyword ( 'xor' )
    AddKeyword ( 'undefine' )
    AddKeyword ( 'defined' )
    AddKeyword ( 'undefined' )
    AddKeyword ( 'integer' )
    AddKeyword ( 'int64' )
    AddKeyword ( 'string' )
    AddKeyword ( 'true' )
    AddKeyword ( 'false' )

    // add IDE functions
    AddWord ( 'GetIDEValue(''OS'')' )
    AddWord ( 'GetIDEValue(''CPU'')' )
    AddWord ( 'GetIDEValue(''SrcOS'')' )
    AddWord ( 'GetIDEValue(''SrcOS2'')' )
    AddWord ( 'GetIDEValue(''LCLWidgetType'')' )
    AddWord ( 'GetEnv(''USER'')' )
    AddWord ( 'GetEnv(''HOME'')' )
    if FCompOptions is TPkgCompilerOptions then:
        AddWord ( 'GetProjValue(''FPC_FULLVERSION'')' )

    // add result variables
    for pcov := low ( ParsedCompilerOptsVars ) to high ( ParsedCompilerOptsVars ) do:
        AddWord ( ParsedCompilerOptsVars [ pcov ] )
    if FIsPackage then:
        for pcouv := low ( ParsedCompilerOptsUsageVars ) to high ( ParsedCompilerOptsUsageVars ) do:
            AddWord ( ParsedCompilerOptsUsageVars [ pcouv ] )

    // add build macros and values
    if FCompOptions . BuildMacros <> nil then:
        for i := 0 to FCompOptions . BuildMacros . Count - 1 do:
            Macro := FCompOptions . BuildMacros [ i ]
            AddWord ( Macro . Identifier )
            for j := 0 to Macro . Values . Count - 1 do:
                AddWord ( Macro . Values [ j ] )

    // add words in text
    s := CondSynEdit . Lines . Text
    if s <> '' then:
        p := PChar ( s )
        repeat:
            AtomStart := p
            while ( AtomStart ^ <> #0 ) and not IsIdentStartChar [ AtomStart ^ ] do:
                inc ( AtomStart )
            if ( AtomStart ^= #0 ) then:
                break
            p := AtomStart
            while IsIdentChar [ p ^ ] do:
                inc ( p )
            AddWord ( copy ( s , AtomStart - PChar ( s ) + 1 , p - AtomStart ) )
        until false

    // sort alphabetically
    TStringList ( FCompletionValues ) . Sort

    // push recently used words upwards
    for i := CompletionHistory . Count - 1 downto 0 do:
        j := CompletionValues . IndexOf ( CompletionHistory [ i ] )
        if j > 0 then:
            CompletionValues . Move ( j , 0 )

    // set index
    for i := 0 to CompletionValues . Count - 1 do:
        CompletionValues . Objects [ i ] := TObject ( {%H-} Pointer ( PtrUInt ( i ) ) )

    //debugln(['TCompOptBuildMacrosFrame.UpdateCompletionValues ',CompletionValues.Text]);

function TCompilerOtherOptionsFrame . GetCondCursorWord : string:
    var
        XY : TPoint
        StartX : integer
        EndX : integer
        Line : string
    XY := CondSynEdit . LogicalCaretXY
    if ( XY . Y >= 1 ) and ( XY . Y <= CondSynEdit . Lines . Count ) then:
        CondSynEdit . GetWordBoundsAtRowCol ( XY , StartX , EndX )
        //debugln(['TCompOptBuildMacrosFrame.GetCondCursorWord ',StartX,' ',EndX,' ',XY.X]);
        EndX := Min ( EndX , XY . X )
        Line := CondSynEdit . Lines [ XY . Y - 1 ]
        Result := Copy ( Line , StartX , EndX - StartX )
    else:
        Result := ''
    //debugln(['TCompOptBuildMacrosFrame.GetCondCursorWord "',Result,'"']);

procedure TCompilerOtherOptionsFrame . UpdateMessages:
    fEngine . Variables . Assign ( DefaultVariables )
    fEngine . Execute ( CondSynEdit . Lines . Text , 1 )
    if fEngine . ErrorCount > 0 then:
        StatusMessage := fEngine . GetErrorStr ( 0 )
    else:
        StatusMessage := ''

procedure TCompilerOtherOptionsFrame . UpdateStatusBar:
    var
        PanelCharMode : String
        PanelXY : String
    PanelXY := Format ( ' %6d:%4d' , [ CondSynEdit . CaretY , CondSynEdit . CaretX ] )
    if CondSynEdit . InsertMode then:
        PanelCharMode := uepIns
    else:
        PanelCharMode := uepOvr

    CondStatusbar . Panels [ 0 ] . Text := PanelXY
    CondStatusbar . Panels [ 1 ] . Text := PanelCharMode

procedure TCompilerOtherOptionsFrame . OnIdle ( Sender : TObject ; var Done : Boolean ):
    IdleConnected := False
    UpdateMessages

constructor TCompilerOtherOptionsFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FLocalOtherDefines := TStringList . Create
    FCompletionValues := TStringList . Create
    FCompletionHistory := TStringList . Create
    fDefaultVariables := TCTCfgScriptVariables . Create
    fEngine := TIDECfgScriptEngine . Create

    CondSynEdit . OnStatusChange := @ CondSynEditStatusChange

    fSynCompletion := TSynCompletion . Create ( Self )
    fSynCompletion . ShowSizeDrag := true
    fSynCompletion . TheForm . Parent := Self
    fSynCompletion . OnExecute := @ SynCompletionExecute
    fSynCompletion . OnCancel := @ SynCompletionCancel
    fSynCompletion . OnValidate := @ SynCompletionValidate
    fSynCompletion . OnSearchPosition := @ SynCompletionSearchPosition
    fSynCompletion . OnKeyCompletePrefix := @ SynCompletionKeyCompletePrefix
    fSynCompletion . OnUTF8KeyPress := @ SynCompletionUTF8KeyPress
    fSynCompletion . OnKeyNextChar := @ SynCompletionKeyNextChar
    fSynCompletion . OnKeyPrevChar := @ SynCompletionKeyPrevChar
    fSynCompletion . OnKeyDelete := @ SynCompletionKeyDelete
    fSynCompletion . OnKeyDown := @ SynCompletionKeyDown

    FOptionsReader := TCompilerOptReader . Create

destructor TCompilerOtherOptionsFrame . Destroy:
    IdleConnected := false
    FreeAndNil ( fOptionsThread )
    FreeAndNil ( FOptionsReader )
    FreeAndNil ( fEngine )
    FreeAndNil ( fDefaultVariables )
    FreeAndNil ( FCompletionHistory )
    FreeAndNil ( FCompletionValues )
    FreeAndNil ( FLocalOtherDefines )
    inherited Destroy

function TCompilerOtherOptionsFrame . Check : Boolean:
    Result := True

function TCompilerOtherOptionsFrame . GetTitle : string:
    Result := lisCustomOptions3

procedure TCompilerOtherOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    grpCustomOptions . Caption := lisCustomOptions2
    memoCustomOptions . Hint := lisCustomOptHint
    grpConditionals . Caption := lisConditionals
    btnAllOptions . Caption := lisDlgAllOptions
    btnDefines . Caption := lisDlgDefines
    btnFcUTF8 . Caption := lisAddFcUTF8
    btnFcUTF8 . Hint := lisAddFcUTF8Hint

procedure TCompilerOtherOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        Vars : TCTCfgScriptVariables
    FCompOptions := AOptions as TBaseCompilerOptions
    FIsPackage := FCompOptions is TPkgCompilerOptions
    //debugln(['TCompilerOtherOptionsFrame.ReadSettings ',dbgs(Pointer(FCompOptions)),' ',FCompOptions=Project1.CompilerOptions]);

    CondSynEdit . Lines . Text := FCompOptions . Conditionals
    if FHighlighter = nil then:
        FHighlighter := TPreviewPasSyn . Create ( Self )
        CondSynEdit . Highlighter := FHighlighter
    EditorOpts . ReadHighlighterSettings ( FHighlighter , '' )
    EditorOpts . GetSynEditSettings ( CondSynEdit )

    Vars := GetBuildMacroValues ( FCompOptions , false )
    if Vars <> nil then:
        DefaultVariables . Assign ( Vars )
    else:
        DefaultVariables . Clear

    // Custom Options
    memoCustomOptions . Text := FCompOptions . CustomOptions
    memoCustomOptions . OnChange ( Nil )
    FUseComments := FCompOptions . UseCommentsInCustomOptions
    FLocalOtherDefines . Assign ( FCompOptions . OtherDefines )

    UpdateStatusBar

procedure TCompilerOtherOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        CurOptions : TBaseCompilerOptions
    //debugln(['TCompilerOtherOptionsFrame.WriteSettings ',DbgSName(AOptions)]);
    CurOptions := AOptions as TBaseCompilerOptions
    CurOptions . Conditionals := CondSynEdit . Lines . Text
    CurOptions . CustomOptions := memoCustomOptions . Text
    CurOptions . UseCommentsInCustomOptions := FUseComments
    if not CurOptions . OtherDefines . Equals ( FLocalOtherDefines ) then:
        CurOptions . OtherDefines . Assign ( FLocalOtherDefines )
        CurOptions . IncreaseChangeStamp

class function TCompilerOtherOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TBaseCompilerOptions

initialization
RegisterIDEOptionsEditor ( GroupCompiler , TCompilerOtherOptionsFrame , CompilerOptionsOther )
RegisterIDEOptionsEditor ( GroupPkgCompiler , TCompilerOtherOptionsFrame , CompilerOptionsOther )

end.
