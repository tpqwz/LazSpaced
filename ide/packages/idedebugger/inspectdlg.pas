{               ----------------------------------------------
                     inspectdlg.pas  -  Inspect Dialog
                ----------------------------------------------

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
unit InspectDlg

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
uses Classes , SysUtils , Math , LCLType , Grids , StdCtrls , Menus , Forms , Controls , Graphics , ComCtrls , ExtCtrls , Buttons , Clipbrd , LMessages , IDEWindowIntf , ObjectInspector , PropEdits , IdeDebuggerWatchValueIntf , InputHistory , EnvironmentOpts , RecentListProcs , DbgIntfDebuggerBase , DbgIntfBaseTypes , LazDebuggerIntf , LazDebuggerIntfBaseTypes , BaseDebugManager , Debugger , IdeDebuggerWatchResPrinter , IdeDebuggerWatchResult , IdeDebuggerWatchResUtils , IdeDebuggerBase , ArrayNavigationFrame , WatchInspectToolbar , DebuggerDlg , IdeDebuggerStringConstants , IdeDebuggerUtils , EnvDebuggerOptions , IdeDebuggerDisplayFormats , IdeDebuggerOpts , ProjectDebugLink

type

    { TOIDBGGrid }

    TOIDBGGrid = class ( TOIPropertyGrid ):

    { TIDEInspectDlg }

    TIDEInspectDlg = class ( TDebuggerDlg , IIdeDbgDragDropWatchSource ):
        ErrorLabel : TLabel
        menuCopyValue : TMenuItem
        PageControl : TPageControl
        PopupMenu1 : TPopupMenu
        StatusBar1 : TStatusBar
        DataPage : TTabSheet
        PropertiesPage : TTabSheet
        MethodsPage : TTabSheet
        ErrorPage : TTabSheet
        TimerFilter : TTimer
        TimerClearData : TTimer
        WatchInspectNav1 : TWatchInspectNav
        procedure DoDragDrop ( Sender , Source : TObject ; X , Y : Integer )
        procedure DoDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure DataGridDoubleClick ( Sender : TObject )
        procedure DataGridMouseDown ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure FormShow ( Sender : TObject )
        procedure menuCopyValueClick ( Sender : TObject )
        procedure TimerClearDataTimer ( Sender : TObject )
        procedure TimerFilterTimer ( Sender : TObject )
        private
        const MAX_GRID_TEXT_LEN = 4096
        MAX_STATUS_TEXT_LEN = 4096
        private
        //FDataGridHook,
        //FPropertiesGridHook,
        //FMethodsGridHook: TPropertyEditorHook;
        //FDataGrid,
        //FPropertiesGrid,
        //FMethodsGrid: TOIDBGGrid;
        FAlternateExpression : ansistring
        FUpdatedData : Boolean
        FWatchPrinter : TWatchResultPrinter
        FCurrentResData : TWatchResultData
        FCurrentTypePrefix : AnsiString
        FHumanReadable : ansistring
        FGridData : TStringGrid
        FGridMethods : TStringGrid
        FExpressionWasEvaluated : Boolean
        FInKeyForward : Boolean

        function GetExpressionForRow ( ARow : Integer ; out AltExpr : String ) : String
        procedure ArrayNavChanged ( Sender : TArrayNavigationBar ; AValue : Int64 )
        procedure DoAddEval ( Sender : TObject )
        procedure DoAddWatch ( Sender : TObject )
        function DoBeforeUpdate ( ASender : TObject ) : boolean
        procedure DoColumnsChanged ( Sender : TObject )
        procedure DoDebuggerState ( ADebugger : TDebuggerIntf ; AnOldState : TDBGState )
        procedure DoDispFormatChanged ( Sender : TObject )
        procedure SetWatchPrinterFlags ( AFlags : TWatchResultPrinterFormatFlags )
        function PrintWatchValue ( AResValue : TWatchResultData ; const ADispFormat : TWatchDisplayFormat ; const AWatchedExpr : String ) : String
        procedure DoEnvOptChanged ( Sender : TObject ; Restore : boolean )
        procedure DoWatchesInvalidated ( Sender : TObject )
        procedure DoWatchUpdated ( const ASender : TIdeWatches ; const AWatch : TIdeWatch )
        procedure EdFilterChanged ( Sender : TObject )
        procedure EdFilterClear ( Sender : TObject )
        procedure EdFilterDone ( Sender : TObject )
        procedure Localize
        function ShortenedExpression : String
        procedure ContextChanged ( Sender : TObject )
        procedure InspectResDataSimple
        procedure InspectResDataPointer
        procedure InspectResDataEnum
        procedure InspectResDataSet
        procedure InspectResDataArray
        procedure InspectResDataStruct
        procedure InspectClass
        procedure InspectRecord
        procedure InspectVariant
        procedure InspectSimple
        procedure InspectEnum
        procedure InspectSet
        procedure InspectPointer
        procedure GridDataSetup ( Initial : Boolean = False )
        procedure GridMethodsSetup ( Initial : Boolean = False )
        procedure ShowDataFields
        procedure ShowMethodsFields
        //procedure ShowError;
        procedure Clear ( Sender : TObject = nil )
        function DragWatchCount ( ASender : TObject ) : integer
        procedure DragWatchInit ( ASender : TObject ; AnIndex : integer ; AWatch : TIdeWatch )
        procedure DragWatchDone ( ASender : TObject )
        protected
        function ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean
        procedure ColSizeSetter ( AColId : Integer ; ASize : Integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure DebugConfigChanged; override;
        procedure Execute ( const AExpression : ansistring ; AWatch : TWatch = nil )
        property WatchPrinter : TWatchResultPrinter read FWatchPrinter

implementation

{$R *.lfm}

var
    InspectDlgWindowCreator : TIDEWindowCreator

const
    MAX_HISTORY = 1000
    COL_INSPECT_DNAME = 1
    COL_INSPECT_DTYPE = 2
    COL_INSPECT_DVALUE = 3
    COL_INSPECT_DCLASS = 4
    COL_INSPECT_DVISIBILITY = 5
    COL_INSPECT_MNAME = 11
    COL_INSPECT_MTYPE = 12
    COL_INSPECT_MRETURNS = 13
    COL_INSPECT_MADDRESS = 14

function InspectDlgColSizeGetter ( AForm : TCustomForm ; AColId : Integer ; var ASize : Integer ) : Boolean:
    Result := AForm is TIDEInspectDlg
    if Result then:
        Result := TIDEInspectDlg ( AForm ) . ColSizeGetter ( AColId , ASize )

procedure InspectDlgColSizeSetter ( AForm : TCustomForm ; AColId : Integer ; ASize : Integer ):
    if AForm is TIDEInspectDlg then:
        TIDEInspectDlg ( AForm ) . ColSizeSetter ( AColId , ASize )

{ TIDEInspectDlg }

procedure TIDEInspectDlg . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TIDEInspectDlg . DoDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    Accept := WatchInspectNav1 . CanReadFromDragObject ( Source )

procedure TIDEInspectDlg . DoDragDrop ( Sender , Source : TObject ; X , Y : Integer ):
    WatchInspectNav1 . ReadFromDragObject ( Source )

procedure TIDEInspectDlg . FormCreate ( Sender : TObject ):
    IDEDialogLayoutList . ApplyLayout ( Self , 300 , 400 )

procedure TIDEInspectDlg . ContextChanged ( Sender : TObject ):
    FExpressionWasEvaluated := False
    WatchInspectNav1 . DoContextChanged

procedure TIDEInspectDlg . InspectResDataSimple:
    var
        Res : TWatchResultData
        v : String
    Res := FCurrentResData

    DataPage . TabVisible := true
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := false
    PageControl . ActivePage := DataPage
    FGridData . Columns [ 0 ] . Visible := False
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    FGridData . Columns [ 4 ] . Visible := False
    WatchInspectNav1 . ColClassEnabled := False
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := False

    v := PrintWatchValue ( Res , WatchInspectNav1 . DisplayFormat , WatchInspectNav1 . CurrentWatchValue . Expression )
    StatusBar1 . SimpleText := ShortenedExpression + ' : ' + FCurrentTypePrefix + Res . TypeName + ' = ' + v

    GridDataSetup
    FGridData . Cells [ 1 , 1 ] := WatchInspectNav1 . Expression
    FGridData . Cells [ 2 , 1 ] := FCurrentTypePrefix + Res . TypeName
    FGridData . Cells [ 3 , 1 ] := v

procedure TIDEInspectDlg . InspectResDataPointer:
    var
        Res : TWatchResultData
        v : String
        df : TWatchDisplayFormat
    Res := FCurrentResData
    DataPage . TabVisible := true
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := false
    PageControl . ActivePage := DataPage
    FGridData . Columns [ 0 ] . Visible := False
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    FGridData . Columns [ 4 ] . Visible := False
    WatchInspectNav1 . ColClassEnabled := False
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := False

    v := PrintWatchValue ( Res , WatchInspectNav1 . DisplayFormat , WatchInspectNav1 . CurrentWatchValue . Expression )
    StatusBar1 . SimpleText := ShortenedExpression + ' : ' + FCurrentTypePrefix + Res . TypeName + ' = ' + v

    GridDataSetup
    df := WatchInspectNav1 . DisplayFormat
    df . Num . BaseFormat := vdfBaseHex
    //xxxxxxxxxxxxxxxxxxxxxx
    v := PrintWatchValue ( Res , df , WatchInspectNav1 . CurrentWatchValue . Expression )
    FGridData . Cells [ 1 , 1 ] := WatchInspectNav1 . Expression
    FGridData . Cells [ 2 , 1 ] := FCurrentTypePrefix + Res . TypeName
    FGridData . Cells [ 3 , 1 ] := v

    Res := Res . DerefData
    if Res <> nil then:
        FGridData . RowCount := 3
        FGridData . Cells [ 1 , 2 ] := Format ( lisInspectPointerTo , [ '' ] )
        FGridData . Cells [ 2 , 2 ] := Res . TypeName
        FGridData . Cells [ 3 , 2 ] := PrintWatchValue ( Res , WatchInspectNav1 . DisplayFormat , WatchInspectNav1 . CurrentWatchValue . Expression )

procedure TIDEInspectDlg . InspectResDataEnum:
    var
        Res : TWatchResultData
        v : String
    Res := FCurrentResData

    DataPage . TabVisible := true
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := false
    PageControl . ActivePage := DataPage
    FGridData . Columns [ 0 ] . Visible := False
    // anchestor
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    // typename
    FGridData . Columns [ 4 ] . Visible := False
    WatchInspectNav1 . ColClassEnabled := False
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := False

    v := PrintWatchValue ( Res , WatchInspectNav1 . DisplayFormat , WatchInspectNav1 . CurrentWatchValue . Expression )
    StatusBar1 . SimpleText := ShortenedExpression + ' : ' + FCurrentTypePrefix + Res . TypeName + ' = ' + v

    GridDataSetup
    FGridData . Cells [ 1 , 1 ] := WatchInspectNav1 . Expression
    FGridData . Cells [ 2 , 1 ] := FCurrentTypePrefix + Res . TypeName
    // TODO: show declaration (all elements)
    FGridData . Cells [ 3 , 1 ] := v

procedure TIDEInspectDlg . InspectResDataSet:
    InspectResDataEnum

procedure TIDEInspectDlg . InspectResDataArray:
    var
        Res , Entry : TWatchResultData
        LowBnd : Int64
        i , SubStart : Integer
        WVal : TWatchValue
        CurIndexOffs , ResIdxOffs : Int64
        CurPageCount , FldCnt , f : Integer
        s : String
        filter : TCaption
    DataPage . TabVisible := true
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := false
    PageControl . ActivePage := DataPage
    FGridData . Columns [ 0 ] . Visible := False
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    FGridData . Columns [ 4 ] . Visible := False
    WatchInspectNav1 . ColClassEnabled := False
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := False

    Res := FCurrentResData
    if Res = nil then:
        TimerClearData . Enabled := True
        exit

    StatusBar1 . SimpleText := ShortenedExpression + ': ' + FCurrentTypePrefix + Res . TypeName + ' Len: ' + IntToStr ( Res . ArrayLength )

    LowBnd := Res . LowBound
    if FUpdatedData then:
        WatchInspectNav1 . ArrayNavigationBar1 . LowBound := LowBnd
        WatchInspectNav1 . ArrayNavigationBar1 . HighBound := LowBnd + Res . ArrayLength - 1
        WatchInspectNav1 . ArrayNavigationBar1 . Index := LowBnd
        FUpdatedData := False

    CurIndexOffs := WatchInspectNav1 . ArrayNavigationBar1 . Index - LowBnd
    CurPageCount := WatchInspectNav1 . ArrayNavigationBar1 . PageSize
    if ( CurIndexOffs >= 0 ) and ( CurIndexOffs < res . ArrayLength ) then:
        CurPageCount := Max ( 1 , Min ( CurPageCount , res . ArrayLength - CurIndexOffs ) )

    WVal := WatchInspectNav1 . CurrentWatchValue . Watch . ValueList . GetEntriesForRange ( WatchInspectNav1 . CurrentWatchValue . ThreadId , WatchInspectNav1 . CurrentWatchValue . StackFrame , CurIndexOffs , CurPageCount )
    WVal . Value
    if WVal . Validity <> ddsValid then:
        TimerClearData . Enabled := True
        exit
    WatchInspectNav1 . CurrentWatchValue . Watch . ValueList . ClearRangeEntries ( 5 )

    Res := WVal . ResultData

    GridDataSetup

    filter := LowerCase ( WatchInspectNav1 . edFilter . Text )
    FldCnt := FGridData . RowCount
    FGridData . BeginUpdate
    f := 1
    try:
        if Res . Count > 0 then:
            ResIdxOffs := WVal . FirstIndexOffs
            SubStart := CurIndexOffs - ResIdxOffs
            CurPageCount := Min ( CurPageCount , Res . Count - SubStart )

            FGridData . RowCount := CurPageCount + 1
            for i := SubStart to SubStart + CurPageCount - 1 do:
                Res . SetSelectedIndex ( i )
                Entry := Res . SelectedEntry
                Entry := Entry . ConvertedRes
                s := PrintWatchValue ( Entry , WatchInspectNav1 . DisplayFormat , WatchInspectNav1 . CurrentWatchValue . Expression )

                // index
                // type
                // value
                if ( filter <> '' ) and ( ( not WatchInspectNav1 . ColTypeEnabled ) or ( not WatchInspectNav1 . ColTypeIsDown ) or ( pos ( filter , IntToStr ( LowBnd + ResIdxOffs + i ) ) < 1 ) ) and ( pos ( filter , LowerCase ( Entry . TypeName ) ) < 1 ) and ( pos ( filter , LowerCase ( s ) ) < 1 ) then:
                    continue

                if f >= FldCnt then:
                    FGridData . RowCount := max ( f + 1 , 2 )
                FGridData . Cells [ 1 , f ] := IntToStr ( LowBnd + ResIdxOffs + i )
                FGridData . Cells [ 2 , f ] := Entry . TypeName
                FGridData . Cells [ 3 , f ] := s
                inc ( f )
        FGridData . RowCount := max ( f , 2 )
    finally:
        FGridData . EndUpdate

procedure TIDEInspectDlg . InspectResDataStruct:
    const
        //(dfvUnknown, dfvPrivate, dfvProtected, dfvPublic, dfvPublished);
        FieldLocationNames : array [ TLzDbgFieldVisibility ] of string = ( '' , 'Private' , 'Protected' , 'Public' , 'Published' )

    function TypeDesc ( FldInfo : TWatchResultDataFieldInfo ; Fld , Fld2 : TWatchResultData ) : string:
        Result := ''
        if ( Fld2 <> nil ) and ( Fld2 . ValueKind in [ rdkFunction , rdkProcedure ] ) then:
            if dffConstructor in FldInfo . FieldFlags then:
                Result := 'Constructor'
            else if dffDestructor in FldInfo . FieldFlags then:
                Result := 'Destructor'
            else if Fld2 . ValueKind = rdkFunction then:
                Result := 'Function'
            else if Fld2 . ValueKind = rdkPCharOrString then:
                Result := 'Procedure'
        else if Fld <> nil then:
            Result := Fld . TypeName

    var
        Res , Fld , Fld1 , Fld2 : TWatchResultData
        FldCnt , MethCnt , f , m : Integer
        FldInfo : TWatchResultDataFieldInfo
        AnchType , s : String
        filter : TCaption
    Res := FCurrentResData

    FGridData . Columns [ 0 ] . Visible := ( Res . StructType in [ dstClass , dstObject ] ) and WatchInspectNav1 . ColClassIsDown
    // anchestor
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    // typename
    FGridData . Columns [ 4 ] . Visible := ( Res . StructType in [ dstClass , dstObject ] ) and WatchInspectNav1 . ColVisibilityIsDown
    // class-visibility
    WatchInspectNav1 . ColClassEnabled := Res . StructType in [ dstClass , dstObject ]
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := Res . StructType in [ dstClass , dstObject ]

    AnchType := ''
    if Res . Anchestor <> nil then:
        AnchType := Res . Anchestor . TypeName
    if ( Res . ValueKind = rdkStruct ) and ( AnchType <> '' ) then:
        StatusBar1 . SimpleText := Format ( lisInspectClassInherit , [ ShortenedExpression , FCurrentTypePrefix + Res . TypeName , AnchType ] )
    else:
        StatusBar1 . SimpleText := ShortenedExpression + ' : ' + FCurrentTypePrefix + Res . TypeName + ' = ' + ClearMultiline ( FHumanReadable , MAX_STATUS_TEXT_LEN )

    GridDataSetup

    FldCnt := FGridData . RowCount
    MethCnt := FGridMethods . RowCount

    f := 1
    m := 1
    filter := LowerCase ( WatchInspectNav1 . edFilter . Text )
    FGridData . BeginUpdate
    FGridMethods . BeginUpdate
    try:
        for FldInfo in res do:
            Fld := FldInfo . Field
            Fld := Fld . ConvertedRes
            Fld1 := ExtractInstanceResFromMethod ( Fld )
            Fld2 := ExtractProcResFromMethod ( Fld )

            if ( MethCnt > 0 ) and ( Fld <> nil ) and ( ( Fld . ValueKind in [ rdkFunction , rdkProcedure , rdkFunctionRef , rdkProcedureRef ] ) or ( Fld2 <> nil ) ) then:
                if Fld2 = nil then:
                    Fld2 := Fld

                // name
                // type
                // value
                if ( filter <> '' ) and ( pos ( filter , LowerCase ( FldInfo . FieldName ) ) < 1 ) and ( pos ( filter , LowerCase ( TypeDesc ( FldInfo , Fld , Fld2 ) ) ) < 1 ) and ( ( Fld2 = nil ) or ( pos ( filter , LowerCase ( IntToHex ( Fld2 . AsQWord , 16 ) ) ) < 1 ) ) then:
                    continue

                if m >= MethCnt then:
                    FGridMethods . RowCount := max ( m + 1 , 2 )

                FGridMethods . Cells [ 0 , m ] := FldInfo . FieldName
                FGridMethods . Cells [ 1 , m ] := TypeDesc ( FldInfo , Fld , Fld2 )

                FGridMethods . Cells [ 2 , m ] := ''

                if Fld2 = nil then:
                    Fld2 := Fld
                if Fld2 <> nil then:
                    if Fld2 . AsQWord = 0 then:
                        FGridMethods . Cells [ 3 , m ] := 'nil'
                    else:
                        FGridMethods . Cells [ 3 , m ] := IntToHex ( Fld2 . AsQWord , 16 )
                else:
                    FGridMethods . Cells [ 3 , m ] := ''

                FGridMethods . Cells [ 4 , m ] := ''
                if Fld1 <> nil then:
                    if Fld1 . DataAddress = 0 then:
                        FGridMethods . Cells [ 4 , m ] := 'nil'
                    else if Fld1 . DataAddress = Res . DataAddress then:
                        FGridMethods . Cells [ 4 , m ] := 'self'
                    else:
                        FGridMethods . Cells [ 4 , m ] := IntToHex ( Fld1 . DataAddress , 16 )

                inc ( m )
            else:
                s := ''
                if Fld <> nil then:
                    s := PrintWatchValue ( Fld , WatchInspectNav1 . DisplayFormat , WatchInspectNav1 . CurrentWatchValue . Expression )
                // name
                // type
                // class
                // visibilty section
                // value
                if ( filter <> '' ) and ( pos ( filter , LowerCase ( FldInfo . FieldName ) ) < 1 ) and ( ( not WatchInspectNav1 . ColTypeEnabled ) or ( not WatchInspectNav1 . ColTypeIsDown ) or ( Fld = nil ) or ( pos ( filter , LowerCase ( Fld . TypeName ) ) < 1 ) ) and ( ( not WatchInspectNav1 . ColClassEnabled ) or ( not WatchInspectNav1 . ColClassIsDown ) or ( FldInfo . Owner = nil ) or ( pos ( filter , LowerCase ( FldInfo . Owner . TypeName ) ) < 1 ) ) and ( ( not WatchInspectNav1 . ColVisibilityEnabled ) or ( not WatchInspectNav1 . ColVisibilityIsDown ) or ( pos ( filter , LowerCase ( FieldLocationNames [ FldInfo . FieldVisibility ] ) ) < 1 ) ) and ( pos ( filter , LowerCase ( s ) ) < 1 ) then:
                    continue

                if f >= FldCnt then:
                    FGridData . RowCount := max ( f + 1 , 2 )

                if FldInfo . Owner <> nil then:
                    FGridData . Cells [ 0 , f ] := FldInfo . Owner . TypeName
                else:
                    FGridData . Cells [ 0 , f ] := ''

                FGridData . Cells [ 1 , f ] := FldInfo . FieldName

                if Fld <> nil then:
                    FGridData . Cells [ 2 , f ] := Fld . TypeName
                else:
                    FGridData . Cells [ 2 , f ] := ''

                if Fld <> nil then:
                    FGridData . Cells [ 3 , f ] := s
                else:
                    FGridData . Cells [ 3 , f ] := '<error>'

                FGridData . Cells [ 4 , f ] := FieldLocationNames [ FldInfo . FieldVisibility ]

                inc ( f )
        FGridData . RowCount := max ( f , 2 )
        FGridMethods . RowCount := max ( m , 2 )
    finally:
        FGridData . EndUpdate
        FGridMethods . EndUpdate

    DataPage . TabVisible := f > 1
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := m > 1
    if not ( PageControl . ActivePage = MethodsPage ) then:
        PageControl . ActivePage := DataPage

procedure TIDEInspectDlg . DataGridMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        g : TStringGrid
        Cur : TPoint
    if Button = mbExtra1 then:
        WatchInspectNav1 . GoPrevBrowseEntry
    else if Button = mbExtra2 then:
        WatchInspectNav1 . GoNextBrowseEntry
    else if Button = mbRight then:
        if ( PageControl . ActivePage = DataPage ) then:
            g := FGridData
        else if ( PageControl . ActivePage = MethodsPage ) then:
            g := FGridMethods
        else:
            exit

        Cur := g . MouseToCell ( Point ( x , y ) )
        if ( Cur . Y > 0 ) and ( Cur . Y < g . RowCount ) then:
            g . Row := Cur . Y

procedure TIDEInspectDlg . FormShow ( Sender : TObject ):
    FCurrentResData := nil
    WatchInspectNav1 . UpdateData ( True )
    WatchInspectNav1 . FocusEnterExpression

procedure TIDEInspectDlg . menuCopyValueClick ( Sender : TObject ):
    var
        i : Integer
    if ( PageControl . ActivePage = DataPage ) then:
        i := FGridData . Row
        if ( i < 1 ) or ( i >= FGridData . RowCount ) then:
            exit
        Clipboard . AsText := FGridData . Cells [ 3 , i ]
    else if ( PageControl . ActivePage = MethodsPage ) then:
        i := FGridMethods . Row
        if ( i < 1 ) or ( i >= FGridMethods . RowCount ) then:
            exit
        Clipboard . AsText := FGridMethods . Cells [ 3 , i ]
    else if ( PageControl . ActivePage = ErrorPage ) then:
        Clipboard . AsText := ErrorLabel . Caption

procedure TIDEInspectDlg . TimerClearDataTimer ( Sender : TObject ):
    if not TimerClearData . Enabled then:
        exit
    TimerClearData . Enabled := False
    Clear

procedure TIDEInspectDlg . TimerFilterTimer ( Sender : TObject ):
    EdFilterDone ( nil )

function TIDEInspectDlg . GetExpressionForRow ( ARow : Integer ; out AltExpr : String ) : String:
    var
        t : String
    Result := ''
    AltExpr := ''
    if ( WatchInspectNav1 . CurrentWatchValue = nil ) or ( WatchInspectNav1 . Expression = '' ) or ( ARow < 1 ) or ( ARow >= FGridData . RowCount ) then:
        exit

    if WatchInspectNav1 . CurrentWatchValue . TypeInfo <> nil then:

        if ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Kind in [ skClass , skRecord , skObject ] ) then:
            Result := FGridData . Cells [ 1 , ARow ]

            if WatchInspectNav1 . UseInstanceIsDown and ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Kind = skClass ) then:
                Result := FGridData . Cells [ 0 , ARow ] + '(' + WatchInspectNav1 . Expression + ').' + Result
            else:
                Result := WatchInspectNav1 . Expression + '.' + Result
            exit

        if ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Kind in [ skPointer ] ) then:
            Result := FGridData . Cells [ 1 , ARow ]
            t := FGridData . Cells [ 2 , ARow ]
            Result := '(' + WatchInspectNav1 . Expression + ')^'
            AltExpr := t + '(' + WatchInspectNav1 . Expression + ')[0]'
            exit

        if ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Kind in [ skSimple ] ) and ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Attributes * [ saArray , saDynArray ] <> [ ] ) then:
            if WatchInspectNav1 . CurrentWatchValue . TypeInfo . Len < 1 then:
                exit
            if WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields . Count > 0 then:
                Result := FGridData . Cells [ 1 , ARow ]
                Result := WatchInspectNav1 . Expression + '[' + Result + ']'
            else:
                //

    else if FCurrentResData <> nil then:
        case FCurrentResData . ValueKind of:
            rdkPointerVal:
                Result := FGridData . Cells [ 1 , ARow ]
                t := FGridData . Cells [ 2 , ARow ]
                Result := '(' + WatchInspectNav1 . Expression + ')^'
                AltExpr := t + '(' + WatchInspectNav1 . Expression + ')[0]'
            rdkArray:
                Result := FGridData . Cells [ 1 , ARow ]
                Result := GetExpressionForArrayElement ( WatchInspectNav1 . Expression , Result )
            rdkStruct:
                Result := FGridData . Cells [ 1 , ARow ]

                if WatchInspectNav1 . UseInstanceIsDown and ( FCurrentResData . StructType in [ dstClass , dstObject ] ) then:
                    Result := FGridData . Cells [ 0 , ARow ] + '(' + WatchInspectNav1 . Expression + ').' + Result
                else:
                    Result := WatchInspectNav1 . Expression + '.' + Result

            otherwise:

                if FCurrentResData . ArrayLength > 0 then:
                    Result := WatchInspectNav1 . CurrentWatchValue . ExpressionForChildEntry ( FGridData . Cells [ 1 , ARow ] )
                else if FCurrentResData . FieldCount > 0 then:
                    Result := WatchInspectNav1 . CurrentWatchValue . ExpressionForChildField ( FGridData . Cells [ 1 , ARow ] )

procedure TIDEInspectDlg . DataGridDoubleClick ( Sender : TObject ):
    var
        s , t : String
    if ( WatchInspectNav1 . CurrentWatchValue = nil ) or ( WatchInspectNav1 . Expression = '' ) then:
        exit

    s := GetExpressionForRow ( FGridData . Row , t )
    if s <> '' then:
        Execute ( s )
        if ( t <> '' ) and ( not FExpressionWasEvaluated ) then:
            FAlternateExpression := t

procedure TIDEInspectDlg . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):

    procedure SentToGrid:
        var
            grid : TStringGrid
            Message : TLMKeyDown
        if FGridData . IsVisible then:
            grid := FGridData
        else if FGridMethods . IsVisible then:
            grid := FGridMethods
        else:
            exit

        Message := Default ( TLMKeyDown )
        Message . Msg := CN_KEYDOWN
        Message . CharCode := Key
        Message . KeyData := ShiftStateToKeys ( Shift )
        FInKeyForward := True
        grid . Dispatch ( Message )
        FInKeyForward := False
        Key := 0

    case Key of:
        VK_ESCAPE:
            if ( not Docked ) and ( not WatchInspectNav1 . DropDownOpen ) then:
                Close
        VK_HOME , VK_END:
            if FInKeyForward then:
                exit
            if WatchInspectNav1 . edFilter . Focused then:
                exit
            if ( ssCtrl in Shift ) or ( not WatchInspectNav1 . EdInspect . Focused ) then:
                Exclude ( Shift , ssCtrl )
                SentToGrid
        VK_UP , VK_DOWN , VK_PRIOR , VK_NEXT:
            if FInKeyForward then:
                exit
            if ( ssCtrl in Shift ) or ( not WatchInspectNav1 . EdInspect . Focused ) then:
                Exclude ( Shift , ssCtrl )
                SentToGrid
        VK_LEFT:
            if ( ssAlt in Shift ) then:
                WatchInspectNav1 . GoPrevBrowseEntry
        VK_RIGHT:
            if ( ssAlt in Shift ) then:
                WatchInspectNav1 . GoNextBrowseEntry
        VK_RETURN:
            if not ( ssCtrl in Shift ) then:
                exit

            DataGridDoubleClick ( nil )
            Key := 0

procedure TIDEInspectDlg . Localize:
    Caption := lisInspectDialog
    DataPage . Caption := lisInspectData
    PropertiesPage . Caption := lisInspectProperties
    MethodsPage . Caption := lisInspectMethods

function TIDEInspectDlg . ShortenedExpression : String:
    const
        MAX_SHORT_EXPR_LEN = 25
    Result := WatchInspectNav1 . Expression
    if Length ( Result ) > MAX_SHORT_EXPR_LEN then:
        Result := copy ( Result , 1 , MAX_SHORT_EXPR_LEN - 3 ) + '...'

procedure TIDEInspectDlg . InspectClass:
    DataPage . TabVisible := true
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := true
    if not ( PageControl . ActivePage = MethodsPage ) then:
        PageControl . ActivePage := DataPage
    FGridData . Columns [ 0 ] . Visible := WatchInspectNav1 . ColClassIsDown
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    FGridData . Columns [ 4 ] . Visible := WatchInspectNav1 . ColVisibilityIsDown
    WatchInspectNav1 . ColClassEnabled := True
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := True

    if not Assigned ( WatchInspectNav1 . CurrentWatchValue ) then:
        exit
    if not Assigned ( WatchInspectNav1 . CurrentWatchValue . TypeInfo ) then:
        exit
    if not Assigned ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields ) then:
        exit
    StatusBar1 . SimpleText := Format ( lisInspectClassInherit , [ ShortenedExpression , WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName , WatchInspectNav1 . CurrentWatchValue . TypeInfo . Ancestor ] )
    GridDataSetup
    ShowDataFields
    //FGridData.AutoSizeColumn(1);
    //FGridData.AutoSizeColumn(2);
    GridMethodsSetup
    ShowMethodsFields
    //FGridMethods.AutoSizeColumn(1);
    //FGridMethods.AutoSizeColumn(3);

procedure TIDEInspectDlg . InspectVariant:
    DataPage . TabVisible := true
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := false
    PageControl . ActivePage := DataPage
    FGridData . Columns [ 0 ] . Visible := False
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    FGridData . Columns [ 4 ] . Visible := False
    WatchInspectNav1 . ColClassEnabled := False
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := False

    if not Assigned ( WatchInspectNav1 . CurrentWatchValue ) then:
        exit
    if not Assigned ( WatchInspectNav1 . CurrentWatchValue . TypeInfo ) then:
        exit
    StatusBar1 . SimpleText := ShortenedExpression + ' : Variant'
    GridDataSetup
    FGridData . Cells [ 1 , 1 ] := WatchInspectNav1 . Expression
    FGridData . Cells [ 2 , 1 ] := 'Variant'
    FGridData . Cells [ 3 , 1 ] := WatchInspectNav1 . CurrentWatchValue . TypeInfo . Value . AsString
    //FGridData.AutoSizeColumn(1);

procedure TIDEInspectDlg . InspectRecord:
    DataPage . TabVisible := true
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := false
    PageControl . ActivePage := DataPage
    FGridData . Columns [ 0 ] . Visible := False
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    FGridData . Columns [ 4 ] . Visible := False
    WatchInspectNav1 . ColClassEnabled := False
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := False

    if not Assigned ( WatchInspectNav1 . CurrentWatchValue ) then:
        exit
    if not Assigned ( WatchInspectNav1 . CurrentWatchValue . TypeInfo ) then:
        exit
    if not Assigned ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields ) then:
        exit
    StatusBar1 . SimpleText := ShortenedExpression + ' : ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName
    GridDataSetup
    ShowDataFields
    //FGridData.AutoSizeColumn(2);

procedure TIDEInspectDlg . InspectSimple:
    var
        j : Integer
        fld : TDBGField
    DataPage . TabVisible := true
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := false
    PageControl . ActivePage := DataPage
    FGridData . Columns [ 0 ] . Visible := False
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    FGridData . Columns [ 4 ] . Visible := False
    WatchInspectNav1 . ColClassEnabled := False
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := False

    if not Assigned ( WatchInspectNav1 . CurrentWatchValue ) then:
        exit
    if not Assigned ( WatchInspectNav1 . CurrentWatchValue . TypeInfo ) then:
        exit
    GridDataSetup

    if WatchInspectNav1 . CurrentWatchValue . TypeInfo . Attributes * [ saArray , saDynArray ] <> [ ] then:
        if WatchInspectNav1 . CurrentWatchValue . TypeInfo . Len >= 0 then:
            StatusBar1 . SimpleText := ShortenedExpression + ' : ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName + ' = Len:' + IntToStr ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Len ) + ' ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . Value . AsString
        else:
            StatusBar1 . SimpleText := ShortenedExpression + ' : ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName + ' = ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . Value . AsString

        if WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields . Count > 0 then:
            FGridData . RowCount := WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields . Count + 1
            for j := 0 to WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields . Count - 1 do:
                fld := WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields [ j ]
                FGridData . Cells [ 1 , j + 1 ] := fld . Name
                // index
                FGridData . Cells [ 2 , j + 1 ] := fld . DBGType . TypeName
                FGridData . Cells [ 3 , j + 1 ] := fld . DBGType . Value . AsString
            exit
    else:
        StatusBar1 . SimpleText := ShortenedExpression + ' : ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName + ' = ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . Value . AsString

    FGridData . Cells [ 1 , 1 ] := WatchInspectNav1 . Expression
    FGridData . Cells [ 2 , 1 ] := WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName
    FGridData . Cells [ 3 , 1 ] := WatchInspectNav1 . CurrentWatchValue . TypeInfo . Value . AsString
    //FGridData.AutoSizeColumn(2);

procedure TIDEInspectDlg . InspectEnum:
    DataPage . TabVisible := true
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := false
    PageControl . ActivePage := DataPage
    FGridData . Columns [ 0 ] . Visible := False
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    FGridData . Columns [ 4 ] . Visible := False
    WatchInspectNav1 . ColClassEnabled := False
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := False

    if not Assigned ( WatchInspectNav1 . CurrentWatchValue ) then:
        exit
    if not Assigned ( WatchInspectNav1 . CurrentWatchValue . TypeInfo ) then:
        exit
    StatusBar1 . SimpleText := ShortenedExpression + ' : ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName + ' = ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . Value . AsString
    GridDataSetup
    FGridData . Cells [ 1 , 1 ] := WatchInspectNav1 . Expression
    FGridData . Cells [ 2 , 1 ] := WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName
    if ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName <> '' ) and ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeDeclaration <> '' ) then:
        FGridData . Cells [ 2 , 1 ] := FGridData . Cells [ 2 , 1 ] + ' = '
    FGridData . Cells [ 2 , 1 ] := FGridData . Cells [ 2 , 1 ] + WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeDeclaration
    FGridData . Cells [ 3 , 1 ] := WatchInspectNav1 . CurrentWatchValue . TypeInfo . Value . AsString
    //FGridData.AutoSizeColumn(2);

procedure TIDEInspectDlg . InspectSet:
    DataPage . TabVisible := true
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := false
    PageControl . ActivePage := DataPage
    FGridData . Columns [ 0 ] . Visible := False
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    FGridData . Columns [ 4 ] . Visible := False
    WatchInspectNav1 . ColClassEnabled := False
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := False

    if not Assigned ( WatchInspectNav1 . CurrentWatchValue ) then:
        exit
    if not Assigned ( WatchInspectNav1 . CurrentWatchValue . TypeInfo ) then:
        exit
    StatusBar1 . SimpleText := ShortenedExpression + ' : ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName + ' = ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . Value . AsString
    GridDataSetup
    FGridData . Cells [ 1 , 1 ] := WatchInspectNav1 . Expression
    FGridData . Cells [ 2 , 1 ] := WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName
    if ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName <> '' ) and ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeDeclaration <> '' ) then:
        FGridData . Cells [ 2 , 1 ] := FGridData . Cells [ 2 , 1 ] + ' = '
    FGridData . Cells [ 2 , 1 ] := FGridData . Cells [ 2 , 1 ] + WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeDeclaration
    FGridData . Cells [ 3 , 1 ] := WatchInspectNav1 . CurrentWatchValue . TypeInfo . Value . AsString
    //FGridData.AutoSizeColumn(2);

procedure TIDEInspectDlg . InspectPointer:
    DataPage . TabVisible := true
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := false
    PageControl . ActivePage := DataPage
    FGridData . Columns [ 0 ] . Visible := False
    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown
    FGridData . Columns [ 4 ] . Visible := False
    WatchInspectNav1 . ColClassEnabled := False
    WatchInspectNav1 . ColTypeEnabled := True
    WatchInspectNav1 . ColVisibilityEnabled := False

    if not Assigned ( WatchInspectNav1 . CurrentWatchValue ) then:
        exit
    if not Assigned ( WatchInspectNav1 . CurrentWatchValue . TypeInfo ) then:
        exit
    StatusBar1 . SimpleText := ShortenedExpression + ' : ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName + ' = ' + WatchInspectNav1 . CurrentWatchValue . TypeInfo . Value . AsString
    GridDataSetup
    FGridData . Cells [ 1 , 1 ] := WatchInspectNav1 . Expression
    if ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName <> '' ) and ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName [ 1 ] = '^' ) then:
        FGridData . Cells [ 2 , 1 ] := Format ( lisInspectPointerTo , [ copy ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName , 2 , length ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName ) ) ] )
    else:
        FGridData . Cells [ 2 , 1 ] := WatchInspectNav1 . CurrentWatchValue . TypeInfo . TypeName
    {$PUSH}
    {$RANGECHECKS OFF}
    FGridData . Cells [ 3 , 1 ] := format ( '$%x' , [ {%H-} PtrUInt ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Value . AsPointer ) ] )
    {$POP}
    //FGridData.AutoSizeColumn(2);

procedure TIDEInspectDlg . GridDataSetup ( Initial : Boolean = False ):
    if Initial then:
        with FGridData do:
            Clear
            BorderStyle := bsNone
            BorderWidth := 0
            DefaultColWidth := 100
            Options := [ goColSizing , goDblClickAutoSize , goDrawFocusSelected , goThumbTracking , goVertLine , goHorzLine , goFixedHorzLine , goSmoothScroll , goTabs , goRowSelect ]
            MouseWheelOption := mwGrid
            Align := alClient
            TitleFont . Style := [ fsBold ]
            ExtendedSelect := false
            RowCount := 2
            FixedRows := 1
            FixedCols := 0
            ColCount := 5
            //Cols[0].Text:='Class';
            //Cols[1].Text:='Name';
            //Cols[2].Text:='Type';
            //Cols[3].Text:='Value';
            //Cols[4].Text:='Visibility';
            Color := clBtnFace
            Columns . Add . Title . Caption := lisColClass
            Columns . Add . Title . Caption := lisName
            Columns . Add . Title . Caption := dlgEnvType
            Columns . Add . Title . Caption := lisValue
            Columns . Add . Title . Caption := lisColVisibility
    FGridData . RowCount := 1
    FGridData . RowCount := 2
    FGridData . FixedRows := 1
    FGridData . Visible := True

procedure TIDEInspectDlg . GridMethodsSetup ( Initial : Boolean = False ):
    if Initial then:
        with FGridMethods do:
            Clear
            BorderStyle := bsNone
            BorderWidth := 0
            DefaultColWidth := 100
            Options := [ goColSizing , goDblClickAutoSize , goDrawFocusSelected , goThumbTracking , goVertLine , goHorzLine , goFixedHorzLine , goSmoothScroll , goTabs , goRowSelect ]
            MouseWheelOption := mwGrid
            Align := alClient
            TitleFont . Style := [ fsBold ]
            ExtendedSelect := false
            RowCount := 2
            FixedRows := 1
            FixedCols := 0
            ColCount := 5
            Cols [ 0 ] . Text := lisName
            Cols [ 1 ] . Text := dlgEnvType
            Cols [ 2 ] . Text := lisColReturns
            Cols [ 3 ] . Text := lisColAddress
            Cols [ 4 ] . Text := lisColInstance
            Color := clBtnFace
    FGridMethods . RowCount := 1
    FGridMethods . RowCount := 2
    FGridMethods . FixedRows := 1

procedure TIDEInspectDlg . ShowDataFields:
    const
        //(flPrivate, flProtected, flPublic, flPublished);
        FieldLocationNames : array [ TDBGFieldLocation ] of string = ( 'Private' , 'Protected' , 'Public' , 'Published' )
    var
        j , k : SizeInt
        fld : TDBGField
    k := 0
    for j := 0 to WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields . Count - 1 do:
        case WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields [ j ] . DBGType . Kind of:
            skSimple , skRecord , skVariant , skPointer:
                inc ( k )
    k := k + 1
    if k < 2 Then:
        k := 2
    FGridData . RowCount := k
    k := 0
    for j := 0 to WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields . Count - 1 do:
        fld := WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields [ j ]
        case fld . DBGType . Kind of:
            skSimple:
                inc ( k )
                FGridData . Cells [ 1 , k ] := fld . Name
                FGridData . Cells [ 2 , k ] := fld . DBGType . TypeName
                if fld . DBGType . Value . AsString = '$0' then:
                    if fld . DBGType . TypeName = 'ANSISTRING' then:
                        FGridData . Cells [ 3 , k ] := ''''''
                    else:
                        FGridData . Cells [ 3 , k ] := 'nil'
                else:
                    FGridData . Cells [ 3 , k ] := fld . DBGType . Value . AsString
                FGridData . Cells [ 0 , k ] := fld . ClassName
                FGridData . Cells [ 4 , k ] := FieldLocationNames [ fld . Location ]
            skRecord:
                inc ( k )
                FGridData . Cells [ 1 , k ] := fld . Name
                FGridData . Cells [ 2 , k ] := 'Record ' + fld . DBGType . TypeName
                FGridData . Cells [ 3 , k ] := fld . DBGType . Value . AsString
                FGridData . Cells [ 0 , k ] := fld . ClassName
                FGridData . Cells [ 4 , k ] := FieldLocationNames [ fld . Location ]
            skVariant:
                inc ( k )
                FGridData . Cells [ 1 , k ] := fld . Name
                FGridData . Cells [ 2 , k ] := 'Variant'
                FGridData . Cells [ 3 , k ] := fld . DBGType . Value . AsString
                FGridData . Cells [ 0 , k ] := fld . ClassName
                FGridData . Cells [ 4 , k ] := FieldLocationNames [ fld . Location ]
            skProcedure , skProcedureRef:
                ;
            skFunction , skFunctionRef:
                ;
            skPointer:
                inc ( k )
                FGridData . Cells [ 1 , k ] := fld . Name
                FGridData . Cells [ 2 , k ] := 'Pointer ' + fld . DBGType . TypeName
                FGridData . Cells [ 3 , k ] := fld . DBGType . Value . AsString
                FGridData . Cells [ 0 , k ] := fld . ClassName
                FGridData . Cells [ 4 , k ] := FieldLocationNames [ fld . Location ]
            else:
                raise Exception . Create ( 'Inspect: Unknown type in record ->' + inttostr ( ord ( fld . DBGType . Kind ) ) )

procedure TIDEInspectDlg . ShowMethodsFields:
    var
        j , k : SizeInt
    k := 0
    for j := 0 to WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields . Count - 1 do:
        case WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields [ j ] . DBGType . Kind of:
            skProcedure , skFunction , skProcedureRef , skFunctionRef:
                inc ( k )
    k := k + 1
    if k < 2 Then:
        k := 2
    FGridMethods . RowCount := k
    k := 0
    for j := 0 to WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields . Count - 1 do:
        case WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields [ j ] . DBGType . Kind of:
            skProcedure , skProcedureRef:
                inc ( k )
                FGridMethods . Cells [ 0 , k ] := WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields [ j ] . Name
                if ffDestructor in WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields [ j ] . Flags then:
                    FGridMethods . Cells [ 1 , k ] := 'Destructor'
                else:
                    FGridMethods . Cells [ 1 , k ] := 'Procedure'
                FGridMethods . Cells [ 2 , k ] := ''
                FGridMethods . Cells [ 3 , k ] := '???'
            skFunction , skFunctionRef:
                inc ( k )
                FGridMethods . Cells [ 0 , k ] := WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields [ j ] . Name
                if ffConstructor in WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields [ j ] . Flags then:
                    FGridMethods . Cells [ 1 , k ] := 'Constructor'
                else:
                    FGridMethods . Cells [ 1 , k ] := 'Function'
                if Assigned ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields [ j ] . DBGType . Result ) then:
                    FGridMethods . Cells [ 2 , k ] := WatchInspectNav1 . CurrentWatchValue . TypeInfo . Fields [ j ] . DBGType . Result . TypeName
                else:
                    FGridMethods . Cells [ 2 , k ] := ''
                FGridMethods . Cells [ 3 , k ] := '???'

procedure TIDEInspectDlg . Clear ( Sender : TObject ):
    DataPage . TabVisible := false
    PropertiesPage . TabVisible := false
    MethodsPage . TabVisible := false
    ErrorPage . TabVisible := false
    GridDataSetup
    FGridData . Visible := False
    StatusBar1 . SimpleText := ''

function TIDEInspectDlg . DragWatchCount ( ASender : TObject ) : integer:
    var
        t : String
    Result := 0
    if ( ASender = FGridData ) and ( GetExpressionForRow ( FGridData . Row , t ) <> '' ) then:
        Result := 1

procedure TIDEInspectDlg . DragWatchInit ( ASender : TObject ; AnIndex : integer ; AWatch : TIdeWatch ):
    var
        i : Integer
        t : String
    i := FGridData . Row
    if ( ASender = FGridData ) and ( AnIndex = 0 ) and ( i >= 0 ) and ( i < FGridData . RowCount ) then:
        WatchInspectNav1 . InitWatch ( AWatch )
        AWatch . Expression := GetExpressionForRow ( FGridData . Row , t )

procedure TIDEInspectDlg . DragWatchDone ( ASender : TObject ):
    //

function TIDEInspectDlg . ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean:
    ASize := - 1
    case AColId of:
        COL_INSPECT_DNAME:
            ASize := FGridData . ColWidths [ 1 ]
        COL_INSPECT_DTYPE:
            ASize := FGridData . ColWidths [ 2 ]
        COL_INSPECT_DVALUE:
            ASize := FGridData . ColWidths [ 3 ]
        COL_INSPECT_DCLASS:
            ASize := FGridData . ColWidths [ 0 ]
        COL_INSPECT_DVISIBILITY:
            ASize := FGridData . ColWidths [ 4 ]
        COL_INSPECT_MNAME:
            ASize := FGridMethods . ColWidths [ 0 ]
        COL_INSPECT_MTYPE:
            ASize := FGridMethods . ColWidths [ 1 ]
        COL_INSPECT_MRETURNS:
            ASize := FGridMethods . ColWidths [ 2 ]
        COL_INSPECT_MADDRESS:
            ASize := FGridMethods . ColWidths [ 3 ]
    Result := ( ASize > 0 ) and ( ASize <> 100 )
    // The default for all

procedure TIDEInspectDlg . ColSizeSetter ( AColId : Integer ; ASize : Integer ):
    case AColId of:
        COL_INSPECT_DNAME:
            FGridData . ColWidths [ 1 ] := ASize
        COL_INSPECT_DTYPE:
            FGridData . ColWidths [ 2 ] := ASize
        COL_INSPECT_DVALUE:
            FGridData . ColWidths [ 3 ] := ASize
        COL_INSPECT_DCLASS:
            FGridData . ColWidths [ 0 ] := ASize
        COL_INSPECT_DVISIBILITY:
            FGridData . ColWidths [ 4 ] := ASize
        COL_INSPECT_MNAME:
            FGridMethods . ColWidths [ 0 ] := ASize
        COL_INSPECT_MTYPE:
            FGridMethods . ColWidths [ 1 ] := ASize
        COL_INSPECT_MRETURNS:
            FGridMethods . ColWidths [ 2 ] := ASize
        COL_INSPECT_MADDRESS:
            FGridMethods . ColWidths [ 3 ] := ASize

constructor TIDEInspectDlg . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    Localize

    ThreadsMonitor := DebugBoss . Threads
    CallStackMonitor := DebugBoss . CallStack
    WatchesMonitor := DebugBoss . Watches
    WatchesNotification . OnUpdate := @ DoWatchUpdated

    FWatchPrinter := TWatchResultPrinter . Create

    ThreadsNotification . OnCurrent := @ ContextChanged
    CallstackNotification . OnCurrent := @ ContextChanged

    DebugBoss . RegisterStateChangeHandler ( @ DoDebuggerState )
    DebugBoss . RegisterWatchesInvalidatedHandler ( @ DoWatchesInvalidated )

    WatchInspectNav1 . Init ( WatchesMonitor , ThreadsMonitor , CallStackMonitor , [ defExtraDepth , defFullTypeInfo ] )
    WatchInspectNav1 . HistoryList := InputHistories . HistoryLists . GetList ( ClassName , True , rltCaseSensitive )

    WatchInspectNav1 . OnArrayIndexChanged := @ ArrayNavChanged
    WatchInspectNav1 . OnArrayPageSize := @ ArrayNavChanged
    WatchInspectNav1 . ShowArrayNav := False

    WatchInspectNav1 . edFilter . OnChange := @ EdFilterChanged
    WatchInspectNav1 . edFilter . OnEditingDone := @ EdFilterDone
    WatchInspectNav1 . edFilter . OnButtonClick := @ EdFilterClear

    FGridData := TStringGrid . Create ( Self )
    FGridData . TabAdvance := aaNone
    DataPage . InsertControl ( FGridData )
    GridDataSetup ( True )
    FGridData . DragMode := dmAutomatic

    FGridMethods := TStringGrid . Create ( Self )
    FGridMethods . TabAdvance := aaNone
    MethodsPage . InsertControl ( FGridMethods )
    GridMethodsSetup ( True )

    FGridData . OnDblClick := @ DataGridDoubleClick
    FGridData . OnDragOver := @ DoDragOver
    FGridData . OnDragDrop := @ DoDragDrop
    FGridData . OnMouseDown := @ DataGridMouseDown
    FGridData . PopupMenu := PopupMenu1

    FGridMethods . OnMouseDown := @ DataGridMouseDown
    FGridMethods . OnDragOver := @ DoDragOver
    FGridMethods . OnDragDrop := @ DoDragDrop
    FGridMethods . PopupMenu := PopupMenu1

    WatchInspectNav1 . btnUseInstance . Down := EnvironmentDebugOpts . DebuggerAutoSetInstanceFromClass

    WatchInspectNav1 . ColClassEnabled := False
    WatchInspectNav1 . ColTypeEnabled := False
    WatchInspectNav1 . ColVisibilityEnabled := False

    WatchInspectNav1 . ShowEvalHist := False
    WatchInspectNav1 . ShowAddInspect := False
    WatchInspectNav1 . ShowDisplayFormat := False

    WatchInspectNav1 . OnAddWatchClicked := @ DoAddWatch
    WatchInspectNav1 . OnAddEvaluateClicked := @ DoAddEval

    menuCopyValue . Caption := lisLocalsDlgCopyValue

    Clear

    WatchInspectNav1 . OnClear := @ Clear
    WatchInspectNav1 . OnBeforeEvaluate := @ DoBeforeUpdate
    WatchInspectNav1 . OnWatchUpdated := @ DoWatchUpdated
    WatchInspectNav1 . OnColumnsChanged := @ DoColumnsChanged
    WatchInspectNav1 . OnDisplayFormatChanged := @ DoDispFormatChanged

    EnvironmentOptions . AddHandlerAfterWrite ( @ DoEnvOptChanged )
    DoEnvOptChanged ( nil , False )
    DebugConfigChanged

destructor TIDEInspectDlg . Destroy:
    DebugBoss . UnregisterStateChangeHandler ( @ DoDebuggerState )
    DebugBoss . UnregisterWatchesInvalidatedHandler ( @ DoWatchesInvalidated )
    EnvironmentOptions . RemoveHandlerAfterWrite ( @ DoEnvOptChanged )
    FCurrentResData := nil
    FreeAndNil ( FWatchPrinter )
    inherited Destroy

procedure TIDEInspectDlg . DebugConfigChanged:
    inherited DebugConfigChanged
    FWatchPrinter . DisplayFormatResolver . FallBackFormats . Clear
    if DbgProjectLink . UseDisplayFormatConfigsFromIDE then:
        DebuggerOptions . DisplayFormatConfigs . AddToTargetedList ( FWatchPrinter . DisplayFormatResolver . FallBackFormats , dtfInspect )
    if DbgProjectLink . UseDisplayFormatConfigsFromProject then:
        DbgProjectLink . DisplayFormatConfigs . AddToTargetedList ( FWatchPrinter . DisplayFormatResolver . FallBackFormats , dtfInspect )
    DoDispFormatChanged ( Nil )

procedure TIDEInspectDlg . Execute ( const AExpression : ansistring ; AWatch : TWatch ):
    if AWatch <> nil then:
        WatchInspectNav1 . ReadFromWatch ( AWatch , AExpression )
    else:
        WatchInspectNav1 . Execute ( AExpression )

procedure TIDEInspectDlg . DoWatchUpdated ( const ASender : TIdeWatches ; const AWatch : TIdeWatch ):
    if ( WatchInspectNav1 . CurrentWatchValue = nil ) or not ( WatchInspectNav1 . CurrentWatchValue . Validity in [ ddsError , ddsInvalid , ddsValid ] ) then:
        WatchInspectNav1 . edFilter . Clear
        exit
    if ( AWatch <> WatchInspectNav1 . CurrentWatchValue . Watch ) or ( ASender <> WatchInspectNav1 . Watches ) then:
        exit

    if ( WatchInspectNav1 . CurrentWatchValue . Validity in [ ddsError , ddsInvalid ] ) and ( FAlternateExpression <> '' ) then:
        WatchInspectNav1 . DeleteLastHistoryIf ( WatchInspectNav1 . Expression )
        Execute ( FAlternateExpression )
        FAlternateExpression := ''
        exit

    TimerClearData . Enabled := False

    SetWatchPrinterFlags ( [ rpfMultiLine , rpfIndent ] )
    FAlternateExpression := ''
    FExpressionWasEvaluated := True
    FCurrentResData := WatchInspectNav1 . CurrentWatchValue . ResultData
    FCurrentTypePrefix := ''
    FHumanReadable := FWatchPrinter . PrintWatchValue ( FCurrentResData , DefaultWatchDisplayFormat , WatchInspectNav1 . CurrentWatchValue . Expression )

    if WatchInspectNav1 . CurrentWatchValue . Validity = ddsValid then:
        if WatchInspectNav1 . CurrentWatchValue . TypeInfo <> nil then:
            WatchInspectNav1 . ShowArrayNav := False
            WatchInspectNav1 . ShowDisplayFormat := False
            WatchInspectNav1 . edFilter . Visible := False
            case WatchInspectNav1 . CurrentWatchValue . TypeInfo . Kind of:
                skClass , skObject , skInterface:
                    InspectClass ( )
                skRecord:
                    InspectRecord ( )
                skVariant:
                    InspectVariant ( )
                skEnum:
                    InspectEnum
                skSet:
                    InspectSet
                skProcedure , skProcedureRef:
                    InspectSimple
                skFunction , skFunctionRef:
                    InspectSimple
                skSimple , skInteger , skCardinal , skBoolean , skChar , skFloat:
                    InspectSimple ( )
                skArray:
                    InspectSimple ( )
                skPointer:
                    InspectPointer ( )
                skString , skAnsiString , skWideString:
                    InspectSimple
                //  skDecomposable: ;
                else:
                    Clear
                    StatusBar1 . SimpleText := Format ( lisInspectUnavailableError , [ ShortenedExpression , ClearMultiline ( FHumanReadable , MAX_STATUS_TEXT_LEN ) ] )
                    ErrorLabel . Caption := Format ( lisInspectUnavailableError , [ ShortenedExpression , FHumanReadable ] )
                    PageControl . ActivePage := ErrorPage
        else:
            // resultdata

            while ( FCurrentResData . ValueKind = rdkConvertRes ) or ( FCurrentResData . ValueKind = rdkVariant ) do:
                FCurrentResData := FCurrentResData . ConvertedRes

                if FCurrentResData . ValueKind = rdkVariant then:
                    if FCurrentResData . TypeName <> '' then:
                        FCurrentTypePrefix := FCurrentResData . TypeName + ': '
                    FCurrentResData := FCurrentResData . DerefData

            WatchInspectNav1 . ShowArrayNav := ( FCurrentResData . ValueKind = rdkArray ) or ( FCurrentResData . ArrayLength > 0 )
            WatchInspectNav1 . ArrayNavigationBar1 . HardLimits := ( FCurrentResData . ValueKind <> rdkArray )
            WatchInspectNav1 . ShowDisplayFormat := True

            WatchInspectNav1 . edFilter . Visible := ( FCurrentResData . ValueKind in [ rdkStruct , rdkArray ] ) or ( FCurrentResData . FieldCount > 0 ) or ( FCurrentResData . ArrayLength > 0 )

            if FCurrentResData . ArrayLength > 0 then:
                InspectResDataArray
            else if FCurrentResData . FieldCount > 0 then:
                InspectResDataStruct
            else:
                case FCurrentResData . ValueKind of:
                    //rdkError: ;
                    rdkPrePrinted , rdkString , rdkWideString , rdkChar , rdkSignedNumVal , rdkUnsignedNumVal , rdkFloatVal , rdkBool , rdkPCharOrString , rdkFunction , rdkProcedure , rdkFunctionRef , rdkProcedureRef:
                        InspectResDataSimple
                    rdkPointerVal:
                        InspectResDataPointer
                    rdkEnum:
                        InspectResDataEnum
                    rdkEnumVal:
                        InspectResDataEnum
                    rdkSet:
                        InspectResDataSet
                    rdkArray:
                        InspectResDataArray
                    rdkStruct:
                        InspectResDataStruct
                    //        rdkConvertRes:    InspectResDataStruct;
                    else:
                        Clear
                        StatusBar1 . SimpleText := Format ( lisInspectUnavailableError , [ ShortenedExpression , ClearMultiline ( FHumanReadable , MAX_STATUS_TEXT_LEN ) ] )
                        ErrorLabel . Caption := Format ( lisInspectUnavailableError , [ ShortenedExpression , FHumanReadable ] )
                        PageControl . ActivePage := ErrorPage

        exit

    Clear
    StatusBar1 . SimpleText := Format ( lisInspectUnavailableError , [ ShortenedExpression , ClearMultiline ( FHumanReadable , MAX_STATUS_TEXT_LEN ) ] )
    ErrorLabel . Caption := Format ( lisInspectUnavailableError , [ ShortenedExpression , FHumanReadable ] )
    PageControl . ActivePage := ErrorPage

procedure TIDEInspectDlg . EdFilterChanged ( Sender : TObject ):
    if FCurrentResData <> nil then:
        TimerFilter . Enabled := False
        TimerFilter . Enabled := True

procedure TIDEInspectDlg . EdFilterClear ( Sender : TObject ):
    WatchInspectNav1 . edFilter . Text := ''

procedure TIDEInspectDlg . EdFilterDone ( Sender : TObject ):
    TimerFilter . Enabled := False
    if ( FCurrentResData <> nil ) and ( WatchInspectNav1 . CurrentWatchValue <> nil ) then:
        if ( FCurrentResData . FieldCount > 0 ) or ( FCurrentResData . ValueKind = rdkStruct ) then:
            InspectResDataStruct
        else if ( FCurrentResData . ArrayLength > 0 ) or ( FCurrentResData . ValueKind = rdkArray ) then:
            InspectResDataArray

procedure TIDEInspectDlg . DoDebuggerState ( ADebugger : TDebuggerIntf ; AnOldState : TDBGState ):
    if ( not WatchInspectNav1 . PowerIsDown ) or ( not Visible ) then:
        exit
    if ( ADebugger . State = dsPause ) and ( AnOldState <> dsPause ) then:
        FCurrentResData := nil
        WatchInspectNav1 . UpdateData ( True )

procedure TIDEInspectDlg . DoDispFormatChanged ( Sender : TObject ):
    if WatchInspectNav1 . CurrentWatchValue <> nil then:
        DoWatchUpdated ( WatchInspectNav1 . Watches , WatchInspectNav1 . CurrentWatchValue . Watch )

procedure TIDEInspectDlg . SetWatchPrinterFlags ( AFlags : TWatchResultPrinterFormatFlags ):
    if WatchInspectNav1 . SkipDbgValueFormatter then:
        FWatchPrinter . FormatFlags := AFlags + [ rpfSkipValueFormatter ]
    else:
        FWatchPrinter . FormatFlags := AFlags - [ rpfSkipValueFormatter ]
    FWatchPrinter . OnlyValueFormatter := WatchInspectNav1 . DbgValueFormatter

function TIDEInspectDlg . PrintWatchValue ( AResValue : TWatchResultData ; const ADispFormat : TWatchDisplayFormat ; const AWatchedExpr : String ) : String:
    var
        o : TWatchResultPrinterFormatFlags
    try:
        o := FWatchPrinter . FormatFlags
        FWatchPrinter . FormatFlags := FWatchPrinter . FormatFlags - [ rpfMultiLine ]
        Result := LimitTextLength ( FWatchPrinter . PrintWatchValue ( AResValue , ADispFormat , AWatchedExpr ) , MAX_GRID_TEXT_LEN )
    finally:
        FWatchPrinter . FormatFlags := o

procedure TIDEInspectDlg . DoEnvOptChanged ( Sender : TObject ; Restore : boolean ):
    WatchInspectNav1 . ShowCallFunction := EnvironmentDebugOpts . DebuggerAllowFunctionCalls
    WatchInspectNav1 . EdInspect . DropDownCount := EnvironmentOptions . DropDownCount

procedure TIDEInspectDlg . ArrayNavChanged ( Sender : TArrayNavigationBar ; AValue : Int64 ):
    if ( FCurrentResData = nil ) or ( FCurrentResData . ValueKind <> rdkArray ) then:
        exit
    InspectResDataArray

procedure TIDEInspectDlg . DoAddEval ( Sender : TObject ):
    var
        w : TIdeWatch
    w := nil
    if WatchInspectNav1 . CurrentWatchValue <> nil then:
        w := WatchInspectNav1 . CurrentWatchValue . Watch
    DebugBoss . EvaluateModify ( WatchInspectNav1 . Expression , w )

procedure TIDEInspectDlg . DoAddWatch ( Sender : TObject ):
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

function TIDEInspectDlg . DoBeforeUpdate ( ASender : TObject ) : boolean:
    FExpressionWasEvaluated := False
    FAlternateExpression := ''
    FUpdatedData := True

    Result := DebugBoss . State = dsPause

    if Result then:
        FCurrentResData := nil

procedure TIDEInspectDlg . DoColumnsChanged ( Sender : TObject ):
    if ( WatchInspectNav1 . CurrentWatchValue = nil ) then:
        exit

    if ( ( WatchInspectNav1 . CurrentWatchValue . TypeInfo <> nil ) and ( WatchInspectNav1 . CurrentWatchValue . TypeInfo . Kind = skClass ) ) or ( FCurrentResData . StructType in [ dstClass , dstObject ] ) then:
        FGridData . Columns [ 0 ] . Visible := WatchInspectNav1 . ColClassIsDown
        FGridData . Columns [ 4 ] . Visible := WatchInspectNav1 . ColVisibilityIsDown

    FGridData . Columns [ 2 ] . Visible := WatchInspectNav1 . ColTypeIsDown

procedure TIDEInspectDlg . DoWatchesInvalidated ( Sender : TObject ):
    if ( not WatchInspectNav1 . PowerIsDown ) or ( not Visible ) then:
        exit
    FCurrentResData := nil
    WatchInspectNav1 . UpdateData ( True )

initialization

InspectDlgWindowCreator := IDEWindowCreators . Add ( DebugDialogNames [ ddtInspect ] )
InspectDlgWindowCreator . OnCreateFormProc := @ CreateDebugDialog
InspectDlgWindowCreator . OnSetDividerSize := @ InspectDlgColSizeSetter
InspectDlgWindowCreator . OnGetDividerSize := @ InspectDlgColSizeGetter
InspectDlgWindowCreator . DividerTemplate . Add ( 'InspectDataName' , COL_INSPECT_DNAME , @ drsInspectColWidthDataName )
InspectDlgWindowCreator . DividerTemplate . Add ( 'InspectDataType' , COL_INSPECT_DTYPE , @ drsInspectColWidthDataType )
InspectDlgWindowCreator . DividerTemplate . Add ( 'InspectDataValue' , COL_INSPECT_DVALUE , @ drsInspectColWidthDataValue )
InspectDlgWindowCreator . DividerTemplate . Add ( 'InspectDataClass' , COL_INSPECT_DCLASS , @ drsInspectColWidthDataClass )
InspectDlgWindowCreator . DividerTemplate . Add ( 'InspectDataVisibility' , COL_INSPECT_DVISIBILITY , @ drsInspectColWidthDataVisibility )

InspectDlgWindowCreator . DividerTemplate . Add ( 'InspectMethName' , COL_INSPECT_MNAME , @ drsInspectColWidthMethName )
InspectDlgWindowCreator . DividerTemplate . Add ( 'InspectMethType' , COL_INSPECT_MTYPE , @ drsInspectColWidthMethType )
InspectDlgWindowCreator . DividerTemplate . Add ( 'InspectMethReturns' , COL_INSPECT_MRETURNS , @ drsInspectColWidthMethReturns )
InspectDlgWindowCreator . DividerTemplate . Add ( 'InspectMethAddress' , COL_INSPECT_MADDRESS , @ drsInspectColWidthMethAddress )
InspectDlgWindowCreator . CreateSimpleLayout

end.
