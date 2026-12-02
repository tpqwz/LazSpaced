unit BreakPropertyDlgGroups

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IDE
uses Classes , Forms , Controls , ButtonPanel , StdCtrls , CheckLst , LazUTF8 , Debugger , IdeDebuggerStringConstants

type

    TBreakPointGroupAction = ( bgaEnable , bgaDisable )

    { TBreakPointGroupDlg }

    TBreakPointGroupDlg = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        CheckListBox1 : TCheckListBox
        Label1 : TLabel
        protected
        FBrkPointPoint : TIdeTracePoint
        FGroupList : TStringListUTF8Fast
        FAvailableGroups : TIDEBreakPointGroups
        public
        { public declarations }
        constructor Create ( ABrkPointPoint : TIdeTracePoint ; AGroupList : String ; AAvailableGroups : TIDEBreakPointGroups ; AAction : TBreakPointGroupAction ); reintroduce;
        destructor Destroy; override;
        function ShowModal : Integer; override;

function ExecuteBreakPointGroupDlg ( ABrkPointPoint : TIdeTracePoint ; var AGroupList : String ; AAvailableGroups : TIDEBreakPointGroups ; AAction : TBreakPointGroupAction ) : TModalResult

implementation

function ExecuteBreakPointGroupDlg ( ABrkPointPoint : TIdeTracePoint ; var AGroupList : String ; AAvailableGroups : TIDEBreakPointGroups ; AAction : TBreakPointGroupAction ) : TModalResult:
    var
        dlg : TBreakPointGroupDlg
    Result := mrAbort
    dlg := TBreakPointGroupDlg . Create ( ABrkPointPoint , AGroupList , AAvailableGroups , AAction )
    try:
        Result := dlg . ShowModal
        if Result = mrOK then:
            AGroupList := dlg . FGroupList . DelimitedText
    finally:
        dlg . Free

{ TBreakPointGroupDlg }

constructor TBreakPointGroupDlg . Create ( ABrkPointPoint : TIdeTracePoint ; AGroupList : String ; AAvailableGroups : TIDEBreakPointGroups ; AAction : TBreakPointGroupAction ):
    var
        g : TIDEBreakPointGroup
        i , j : Integer
    inherited Create ( nil )
    FBrkPointPoint := ABrkPointPoint
    FAvailableGroups := AAvailableGroups
    FGroupList := TStringListUTF8Fast . Create
    FGroupList . Delimiter := ';'
    FGroupList . DelimitedText := AGroupList

    Caption := dbgBreakGroupDlgCaption
    case AAction of:
        bgaEnable:
            Label1 . Caption := dbgBreakGroupDlgHeaderEnable
        bgaDisable:
            Label1 . Caption := dbgBreakGroupDlgHeaderDisable

    for i := 0 to FAvailableGroups . Count - 1 do:
        g := FAvailableGroups [ i ]
        j := CheckListBox1 . Items . Add ( g . Name )
        CheckListBox1 . Checked [ j ] := FGroupList . IndexOf ( g . Name ) >= 0

destructor TBreakPointGroupDlg . Destroy:
    inherited Destroy
    FGroupList . Free

function TBreakPointGroupDlg . ShowModal : Integer:
    var
        i , j : Integer
        g : TIDEBreakPointGroup
    Result := inherited ShowModal

    FGroupList . Clear
    if Result = mrOK then:
        for i := 0 to FAvailableGroups . Count - 1 do:
            g := FAvailableGroups [ i ]
            j := CheckListBox1 . Items . IndexOf ( g . Name )
            if j < 0 then:
                continue

            if CheckListBox1 . Checked [ j ] then:
                FGroupList . Add ( g . Name )

{$R *.lfm}

end.
