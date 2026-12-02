{
    This file is part of the Free Component Library.
    Copyright (c) 2017 Michael Van Canneyt, member of the Free Pascal development team

    Frame to display the data in a report.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit frafpreportdata

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , LazUTF8 , Forms , Controls , ComCtrls , StdCtrls , {$ifdef VER3_0} fprepexprpars , {$ELSE} fpexprpars , {$endif} fpreport , fpreportdesignobjectlist

type

    { TReportDataDisplay }

    TReportDataDisplay = class ( TFrame ):
        PCData : TPageControl
        TabSheet1 : TTabSheet
        TVVariables : TTreeView
        TSVariables : TTabSheet
        TVData : TTreeView
        TSData : TTabSheet
        TVFunctions : TTreeView
        procedure LBVariablesStartDrag ( Sender : TObject ; var DragObject : TDragObject )
        procedure TVDataMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure TVDataStartDrag ( Sender : TObject ; var DragObject : TDragObject )
        procedure TVFunctionsStartDrag ( Sender : TObject ; var DragObject : TDragObject )
        procedure TVVariablesMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        private
        FIdentifiers : TFPExprIdentifierDefs
        FUserVariables : TTreeNode
        FBuiltinVariables : TTreeNode
        FDataLastDown : TPoint
        FVariablesLastDown : TPoint
        FReport : TFPReport
        FReportData : TFPReportDataCollection

        procedure AddBuiltInVariables ( aParent : TTreeNode )
        procedure AddUserVariables ( aParent : TTreeNode ; Vars : TFPReportVariables )
        procedure SetReport ( AValue : TFPReport )
        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        Procedure RefreshData
        Procedure RefreshVariables
        Procedure RefreshDisplay
        procedure RefreshFunctions
        Property Report : TFPReport Read FReport Write SetReport

implementation

{$R *.lfm}

resourcestring
    SUnNamedData = 'Unnamed data %d'
    SBuiltIn = 'Built in'
    SUserDefined = 'User-defined'

    { TReportDataDisplay }

procedure TReportDataDisplay . TVDataStartDrag ( Sender : TObject ; var DragObject : TDragObject ):

    var
        S : String
        M : TMemoDragDrop
        N : TTreeNode

    DragObject := Nil
    if ( FDataLastDown . Y <> 0 ) then:
        N := TVData . GetNodeAt ( FDataLastDown . X , FDataLastDown . Y )
        if ( N <> Nil ) and ( TVData . Selected <> N ) then:
            TVData . Selected := N
    if ( TVData . Selected <> Nil ) then:
        S := TVData . Selected . Text
        if Assigned ( TVData . Selected . Data ) and ( TObject ( TVData . Selected . Data ) . InheritsFrom ( TFPReportData ) ) then:
            S := TFPReportData ( TVData . Selected . Data ) . Name + '.' + S
        S := '[' + S + ']'
        M := TMemoDragDrop . Create ( TVData , S , [ ] )
        DragObject := M
    FDataLastDown . X := 0
    FDataLastDown . Y := 0

procedure TReportDataDisplay . TVFunctionsStartDrag ( Sender : TObject ; var DragObject : TDragObject ):

    Function TypeName ( R : TResultType ) : String:
        Result := ResultTypeName ( R )
        Delete ( Result , 1 , 2 )

    var
        A , S : String
        J : Integer
        M : TMemoDragDrop
        N : TTreeNode
        D : TFPBuiltInExprIdentifierDef

    DragObject := Nil
    N := TVFunctions . Selected
    if ( N <> Nil ) then:
        S := TVFunctions . Selected . Text
        if Assigned ( N . Data ) and ( TObject ( N . Data ) . InheritsFrom ( TFPBuiltInExprIdentifierDef ) ) then:
            D := TFPBuiltInExprIdentifierDef ( N . Data )
            S := D . Name
            A := ''
            if D . ArgumentCount <> 0 then:
                For J := 1 to D . ArgumentCount do:
                    if J > 1 then:
                        A := A + ','
                    A := A + TypeName ( CharToResultType ( D . ParameterTypes [ J ] ) )
            If ( A <> '' ) then:
                S := S + '(' + A + ')'
            M := TMemoDragDrop . Create ( TVData , S , [ mddShowEditor ] )
            DragObject := M

procedure TReportDataDisplay . TVVariablesMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    FVariablesLastDown := Point ( X , Y )

procedure TReportDataDisplay . LBVariablesStartDrag ( Sender : TObject ; var DragObject : TDragObject ):

    var
        S : String
        M : TMemoDragDrop
        O : TObject
        N : TTreeNode

    if ( FVariablesLastDown . Y <> 0 ) then:
        N := TVData . GetNodeAt ( FVariablesLastDown . X , FVariablesLastDown . Y )
        if ( N <> Nil ) and ( TVVariables . Selected <> N ) then:
            TVVariables . Selected := N
    if ( TVVariables . Selected <> Nil ) then:
        O := TObject ( TVVariables . Selected . Data )
        if Assigned ( o ) then:
            if ( O . InheritsFrom ( TFPReportVariable ) ) then:
                S := TFPReportVariable ( O ) . Name
            else if ( O ) . InheritsFrom ( TFPExprIdentifierDef ) then:
                S := TFPExprIdentifierDef ( O ) . Name
        if ( S <> '' ) then:
            S := '[' + S + ']'
            M := TMemoDragDrop . Create ( TVVariables , S , [ ] )
            DragObject := M
    FVariablesLastDown . X := 0
    FVariablesLastDown . Y := 0

procedure TReportDataDisplay . TVDataMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    FDataLastDown := Point ( X , Y )

procedure TReportDataDisplay . RefreshFunctions:

    const
        CatNames : Array [ TBuiltInCategory ] of string = ( 'Strings' , 'DateTime' , 'Math' , 'Boolean' , 'Conversion' , 'Data' , 'Varia' , 'User' , 'Aggregate' )

    Function TypeName ( R : TResultType ) : String:
        Result := ResultTypeName ( R )
        Delete ( Result , 1 , 2 )

    var
        N : TTreeNode
        S , A : String
        I , J : integer
        ID : TFPBuiltInExprIdentifierDef
        CatNodes : Array [ TBuiltInCategory ] of TTreeNode
        C : TBuiltInCategory
        L : TStringList

    L := Nil
    With TVFunctions . Items do:
        try:
            BeginUpdate
            Clear
            if not Assigned ( Report ) then:
                exit
            L := TStringListUTF8Fast . Create
            For I := 0 to BuiltinIdentifiers . IdentifierCount - 1 do:
                L . AddObject ( BuiltinIdentifiers . Identifiers [ i ] . Name , BuiltinIdentifiers . Identifiers [ i ] )
            L . Sort
            For C in TBuiltInCategory do:
                CatNodes [ C ] := AddChild ( Nil , CatNames [ C ] )
            For I := 0 to L . Count - 1 do:
                ID := TFPBuiltInExprIdentifierDef ( L . Objects [ i ] )
                S := ID . Name
                A := ''
                For J := 1 to ID . ArgumentCount do:
                    if J > 1 then:
                        A := A + ','
                    A := A + TypeName ( CharToResultType ( ID . ParameterTypes [ J ] ) )
                If ( A <> '' ) then:
                    S := S + '(' + A + ')'
                S := S + ':' + TypeName ( ID . ResultType )
                N := AddChild ( CatNodes [ ID . Category ] , S )
                N . Data := ID
            For C in TBuiltInCategory do:
                if CatNodes [ C ] . Count = 0 then:
                    FreeAndNil ( CatNodes [ C ] )
                else:
                    CatNodes [ C ] . Expand ( True )
        finally:
            EndUpdate
            FreeAndNil ( L )

procedure TReportDataDisplay . SetReport ( AValue : TFPReport ):
    if FReport = AValue then:
        Exit
    FReport := AValue
    RefreshVariables
    RefreshData
    RefreshFunctions

constructor TReportDataDisplay . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FReportData := TFPReportDataCollection . Create ( TFPReportDataItem )
    FIdentifiers := TFPExprIdentifierDefs . Create ( TFPExprIdentifierDef )

destructor TReportDataDisplay . Destroy:
    FreeAndNil ( FIdentifiers )
    FreeAndNil ( FReportData )
    inherited Destroy

procedure TReportDataDisplay . RefreshData:

    var
        DN , N : TTreeNode
        D : TFPReportData
        FN , RDN : String
        I , J : integer
        L : TStringList

    L := Nil
    With TVData . Items do:
        try:
            BeginUpdate
            Clear
            L := TStringListUTF8Fast . Create
            if not Assigned ( Report ) then:
                exit
            For I := 0 to Report . ReportData . Count - 1 do:
                D := Report . ReportData [ i ] . Data
                if Assigned ( D ) then:
                    RDN := D . Name
                    if RDN = '' then:
                        RDN := Format ( SUnNamedData , [ i + 1 ] )
                    DN := AddChild ( Nil , RDN )
                    DN . Data := D
                    L . Clear
                    For J := 0 to D . FieldCount - 1 do:
                        L . Add ( D . FieldNames [ J ] )
                    L . Sort
                    For J := 0 to L . Count - 1 do:
                        FN := L [ J ]
                        N := AddChild ( DN , FN )
                        N . Data := D
                    DN . Expand ( True )
        finally:
            L . Free
            EndUpdate

procedure TReportDataDisplay . AddUserVariables ( aParent : TTreeNode ; Vars : TFPReportVariables ):

    var
        V : TFPReportVariable
        I : Integer
        N : TTreeNode
        L : TStringList

    L := TStringListUTF8Fast . Create
    try:
        For I := 0 to Vars . Count - 1 do:
            L . AddObject ( Vars [ i ] . Name , Vars [ i ] )
        L . Sort
        For I := 0 to FReport . Variables . Count - 1 do:
            V := TFPReportVariable ( L . Objects [ i ] )
            N := TVVariables . Items . AddChild ( aParent , V . Name )
            N . Data := V
    finally:
        L . Free
    AParent . Expand ( false )

procedure TReportDataDisplay . AddBuiltInVariables ( aParent : TTreeNode ):

    var
        V : TFPExprIdentifierDef
        I : Integer
        N : TTreeNode
        L : TStringList

    if Assigned ( Fidentifiers ) then:
        FIdentifiers . Clear
    else:
        FIdentifiers := TFPExprIdentifierDefs . Create ( TFPExprIdentifierDef )
    if Assigned ( FReport ) then:
        FReport . AddBuiltinsToExpressionIdentifiers ( FIdentifiers )
    if FIdentifiers . FindIdentifier ( 'PageCount' ) = Nil then:
        FIdentifiers . AddIntegerVariable ( 'PageCount' , - 1 )
    L := TStringListUTF8Fast . Create
    try:
        For I := 0 to Fidentifiers . Count - 1 do:
            L . AddObject ( Fidentifiers [ i ] . Name , Fidentifiers [ i ] )
        L . Sort
        For I := 0 to L . Count - 1 do:
            V := TFPExprIdentifierDef ( L . Objects [ i ] )
            N := TVVariables . Items . AddChild ( aParent , V . Name )
            N . Data := V
    finally:
        L . Free
    AParent . Expand ( false )

procedure TReportDataDisplay . RefreshVariables:

    With TVVariables . Items do:
        try:
            BeginUpdate
            Clear
            If Not Assigned ( FReport ) then:
                Exit
            FUserVariables := AddChild ( Nil , SUserDefined )
            FBuiltinVariables := AddChild ( Nil , SBuiltIn )
            AddBuiltInVariables ( FBuiltinVariables )
            AddUservariables ( FUserVariables , FReport . Variables )
        finally:
            EndUpdate

procedure TReportDataDisplay . RefreshDisplay:
    RefreshVariables
    RefreshData

end.
