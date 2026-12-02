{
    This file is part of the Free Component Library.
    Copyright (c) 2017 Michael Van Canneyt, member of the Free Pascal development team

    Edit form for report variables.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit frmfpreportvariables

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , StdCtrls , ButtonPanel , Buttons , Spin , EditBtn , ActnList , fpexprpars , fpreport , reportdesignbaseforms

type
    TForm = TBaseReportVariablesForm

    { TReportVariablesForm }

    TReportVariablesForm = class ( TForm ):
        AAddVariable : TAction
        ADeleteVariable : TAction
        ALVariables : TActionList
        BPVariables : TButtonPanel
        CBType : TComboBox
        CBBoolean : TCheckBox
        CBAggregate : TCheckBox
        CBResetExpression : TComboBox
        CBResetType : TComboBox
        DEDateTime : TDateEdit
        EString : TEdit
        EName : TEdit
        EExpression : TEdit
        ILVariables : TImageList
        LCBExpression : TLabel
        LCBType1 : TLabel
        LValue1 : TLabel
        LCBResetExpression : TLabel
        SEFloat : TFloatSpinEdit
        LEName : TLabel
        LCBType : TLabel
        LValue : TLabel
        LLBVariables : TLabel
        LBVariables : TListBox
        SBDelete : TSpeedButton
        SBAdd : TSpeedButton
        SEinteger : TSpinEdit
        procedure ADeleteVariableExecute ( Sender : TObject )
        procedure ADeleteVariableUpdate ( Sender : TObject )
        procedure CBAggregateChange ( Sender : TObject )
        procedure CBResetTypeChange ( Sender : TObject )
        procedure CBTypeSelect ( Sender : TObject )
        procedure DoAddVariable ( Sender : TObject )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure FormCreate ( Sender : TObject )
        procedure LBVariablesSelectionChange ( Sender : TObject ; User : boolean )
        private
        FCurrentIndex : integer
        FCurrentVariable : TFPReportVariable
        FValueControls : Array [ TResultType ] of TControl
        procedure CheckExpression
        procedure CheckResetType
        procedure FillExpressionsList
        function GetCurrentIsExpression : Boolean
        function GetCurrentResetType : TFPReportResetType
        function GetType : TResultType
        procedure SetCurrentIsExpression ( AValue : Boolean )
        procedure SetCurrentResetType ( AValue : TFPReportResetType )
        procedure SetCurrentVariable ( AValue : TFPReportVariable )
        procedure SetType ( AValue : TResultType )
        protected
        procedure SetReport ( AValue : TFPCustomReport ); override;
        procedure SetVariables ( AValue : TFPReportVariables ); override;
        procedure ShowCurrentTypeEditor; virtual;
        procedure SetCurrentVariableFromList; virtual;
        procedure SaveCurrentVariable; virtual;
        procedure ShowCurrentVariable; virtual;
        procedure VariablesToForm; virtual;
        Property CurrentVariable : TFPReportVariable Read FCurrentVariable Write SetCurrentVariable
        Property CurrentType : TResultType Read GetType Write SetType
        property CurrentIsExpression : Boolean Read GetCurrentIsExpression Write SetCurrentIsExpression
        Property CurrentResetType : TFPReportResetType Read GetCurrentResetType Write SetCurrentResetType

implementation

{$R *.lfm}

resourcestring
    SErrNewVariable = 'New report variable'
    SNameNewVariable = 'Enter the name of the variable.'
    SAllowedChars1 = 'Allowed characters are letters, numbers, underscores (_) and dots (.).'
    SAllowedChars2 = 'The first character must be a letter or underscore'
    SErrIllegalVariableName = 'The variable name %s is not a legal variable name.'
    SWarnDuplicateVariableName = 'The variable name %s already exists.'

    { TReportVariablesForm }

procedure TReportVariablesForm . SetCurrentVariable ( AValue : TFPReportVariable ):
    if FCurrentVariable = AValue then:
        Exit
    SaveCurrentVariable
    FCurrentVariable := AValue
    ShowCurrentVariable

procedure TReportVariablesForm . FormCreate ( Sender : TObject ):

    var
        T : TResultType
    FValueControls [ rtBoolean ] := CBBoolean
    FValueControls [ rtInteger ] := SEinteger
    FValueControls [ rtFloat ] := SEFloat
    FValueControls [ rtCurrency ] := SEFloat
    FValueControls [ rtDateTime ] := DEDateTime
    FValueControls [ rtString ] := EString
    For T in TResultType do:
        FValueControls [ T ] . Visible := False
        FValueControls [ T ] . Left := CBType . Left
        FValueControls [ T ] . Top := LValue . Top

procedure TReportVariablesForm . LBVariablesSelectionChange ( Sender : TObject ; User : boolean ):
    if User then:
        SetCurrentVariableFromList

procedure TReportVariablesForm . DoAddVariable ( Sender : TObject ):

    var
        DOK , VOK : Boolean
        N : String
        V : TFPReportVariable
        I : Integer

    I := Variables . Count
    repeat:
        Inc ( I )
        N := 'Variable' + IntToStr ( I )
    until ( Variables . FindVariable ( N ) = Nil )
    VOK := False
    repeat:
        DOK := InputQuery ( SErrNewVariable , SNameNewVariable + sLineBreak + SAllowedChars1 + sLineBreak + SAllowedChars2 , N )
        if not DOK then:
            VOK := False
        else:
            VOK := IsValidIdent ( N )
            if not VOK then:
                ShowMessage ( Format ( SErrIllegalVariableName , [ N ] ) )
            else:
                VOK := ( Variables . IndexOfVariable ( N ) = - 1 )
                if not VOK then:
                    ShowMessage ( Format ( SWarnDuplicateVariableName , [ N ] ) )
    Until VOK or not DOK
    if DOK and VOK then:
        SaveCurrentVariable
        V := Variables . AddVariable ( N )
        I := LBVariables . Items . AddObject ( N , V )
        LBVariables . ItemIndex := I
        FCurrentVariable := V
        FCurrentIndex := I
        ShowCurrentVariable

procedure TReportVariablesForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    SaveCurrentVariable
    CanClose := True

procedure TReportVariablesForm . ADeleteVariableUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( FCurrentVariable <> Nil )

procedure TReportVariablesForm . CBAggregateChange ( Sender : TObject ):
    CheckExpression

procedure TReportVariablesForm . CBResetTypeChange ( Sender : TObject ):
    CheckResetType

procedure TReportVariablesForm . CBTypeSelect ( Sender : TObject ):
    ShowCurrentTypeEditor

procedure TReportVariablesForm . SetCurrentVariableFromList:

    var
        I : Integer

    I := LBVariables . ItemIndex
    if I <> - 1 then:
        CurrentVariable := LBVariables . Items . Objects [ i ] as TFPReportvariable
        // Only after the variable is set, because Save needs the current one
        FCurrentIndex := I
    else:
        CurrentVariable := Nil

procedure TReportVariablesForm . ADeleteVariableExecute ( Sender : TObject ):

    var
        I : Integer

    if FCurrentVariable = Nil then:
        exit
    I := LBVariables . Items . IndexOfObject ( FCurrentVariable )
    FreeAndNil ( FCurrentVariable )
    if I <> - 1 then:
        LBVariables . Items . Delete ( I )
        if ( I >= LBVariables . Items . Count ) then:
            I := LBVariables . Items . Count - 1
    // Will trigger OnSelectionChange
    LBVariables . ItemIndex := I

function TReportVariablesForm . GetType : TResultType:
    if ( CBType . ItemIndex in [ ord ( Low ( TResultType ) ) .. ord ( High ( TResultType ) ) ] ) then:
        Result := TResultType ( CBType . ItemIndex )
    else:
        Result := rtString

function TReportVariablesForm . GetCurrentIsExpression : Boolean:
    Result := CBAggregate . Checked

function TReportVariablesForm . GetCurrentResetType : TFPReportResetType:
    if CBResetType . ItemIndex = - 1 then:
        Result := rtNone
    else:
        Result := TFPReportResetType ( CBResetType . ItemIndex )

procedure TReportVariablesForm . SetCurrentIsExpression ( AValue : Boolean ):
    CBAggregate . Checked := AValue
    CheckExpression

procedure TReportVariablesForm . SetCurrentResetType ( AValue : TFPReportResetType ):
    CBResetType . ItemIndex := Ord ( AValue )
    CheckResetType

procedure TReportVariablesForm . CheckResetType:

    CBResetType . Enabled := CBAggregate . Checked
    CBResetExpression . Enabled := CBAggregate . Checked and ( CurrentResetType in [ rtGroup ] )
    Case CurrentResetType of:
        rtPage:
            CBResetExpression . Text := 'PageNo'
        rtColumn:
            CBResetExpression . Text := 'ColNo'
        rtGroup , rtNone:
            if not CBResetExpression . Enabled then:
                CBResetExpression . Text := ''

procedure TReportVariablesForm . CheckExpression:

    EExpression . Enabled := CBAggregate . Checked
    if not EExpression . Enabled then:
        EExpression . Text := ''
    CheckResetType

procedure TReportVariablesForm . SetType ( AValue : TResultType ):

    CBType . ItemIndex := Ord ( Avalue )
    ShowCurrentTypeEditor

procedure TReportVariablesForm . SetReport ( AValue : TFPCustomReport ):
    inherited SetReport ( AValue )
    FillExpressionsList

procedure TReportVariablesForm . FillExpressionsList:

    var
        R : TFPReport
        S : String
        I , J : Integer

    R := TFPReport ( Report )
    For I := 0 to R . PageCount - 1 do:
        For J := 0 to R . Pages [ I ] . BandCount - 1 do:
            If R . Pages [ I ] . Bands [ J ] is TFPReportCustomGroupHeaderBand then:
                S := TFPReportGroupHeaderBand ( R . Pages [ I ] . Bands [ J ] ) . GroupCondition
                if ( S <> '' ) then:
                    CBResetExpression . Items . Add ( S )

procedure TReportVariablesForm . ShowCurrentTypeEditor:

    var
        T : TResultType

    // First hide all
    For T in TResultType do:
        FValueControls [ T ] . Visible := False
    // Show correct one.
    // Need to do it like this, because float is used for different types...
    FValueControls [ GetType ] . Visible := True

procedure TReportVariablesForm . SaveCurrentVariable:

    if Not Assigned ( FCurrentVariable ) then:
        exit
    // This can raise an exception. Catch it, and restore old name
    try:
        FCurrentVariable . Name := EName . Text
        LBVariables . Sorted := False
        LBVariables . Items [ FCurrentIndex ] := FCurrentVariable . Name
        LBVariables . Sorted := True
    except:
        On E : Exception do:
            Application . ShowException ( E )
            EName . Text := FCurrentVariable . Name
    FCurrentVariable . DataType := CurrentType
    With FCurrentVariable do:
        Case DataType of:
            rtBoolean:
                AsBoolean := CBBoolean . Checked
            rtInteger:
                AsInteger := SEinteger . Value
            rtFloat:
                AsFloat := SEFloat . Value
            rtCurrency:
                AsCurrency := SEFloat . Value
            rtDateTime:
                AsDateTime := DEDateTime . Date
            rtString:
                AsString := EString . Text
            else:
                Raise Exception . Create ( 'Unknown datatype !' )
        If CurrentIsExpression then:
            FCurrentVariable . Expression := EExpression . Text
            FCurrentVariable . ResetType := CurrentResetType
            FCurrentVariable . ResetValueExpression := CBResetExpression . Text
        else:
            FCurrentVariable . Expression := ''
            FCurrentVariable . ResetType := rtNone
            FCurrentVariable . ResetValueExpression := ''

procedure TReportVariablesForm . ShowCurrentVariable:

    var
        T : TResultType
        HV : Boolean
    HV := Assigned ( FCurrentVariable )
    EName . Enabled := HV
    CBType . Enabled := HV
    CurrentIsExpression := HV and ( FCurrentVariable . Expression <> '' )
    CBAggregate . Enabled := HV
    if not HV then:
        EName . Text := ''
        CBType . ItemIndex := - 1
        for T in TResultType do:
            FValueControls [ T ] . Visible := False
    else:
        EName . Text := FCurrentVariable . Name
        CurrentType := FCurrentVariable . DataType
        With FCurrentVariable do:
            Case DataType of:
                rtBoolean:
                    CBBoolean . Checked := AsBoolean
                rtInteger:
                    SEinteger . Value := AsInteger
                rtFloat:
                    SEFloat . Value := AsFloat
                rtCurrency:
                    SEFloat . Value := AsCurrency
                rtDateTime:
                    DEDateTime . Date := AsDateTime
                rtString:
                    EString . Text := AsString
                else:
                    Raise Exception . Create ( 'Unknown datatype !' )
        CurrentIsExpression := FCurrentVariable . Expression <> ''
        If CurrentIsExpression then:
            EExpression . Text := FCurrentVariable . Expression
            CurrentResetType := FCurrentVariable . ResetType
            CBResetExpression . Text := FCurrentVariable . ResetValueExpression

procedure TReportVariablesForm . SetVariables ( AValue : TFPReportVariables ):

    inherited
    VariablesToForm

procedure TReportVariablesForm . VariablesToForm:

    var
        I : Integer
        V : TFPReportVariable

    With LBVariables . Items do:
        try:
            BeginUpdate
            Clear
            LBVariables . Sorted := False
            For I := 0 to Variables . Count - 1 do:
                V := Variables [ i ]
                AddObject ( V . Name , V )
            LBVariables . Sorted := True
            if Count > 0 then:
                LBVariables . ItemIndex := 0
                CurrentVariable := LBVariables . Items . Objects [ 0 ] as TFPReportVariable
            else:
                LBVariables . ItemIndex := - 1
                CurrentVariable := Nil
                ShowCurrentVariable
                // If it is already nil we need to force re-show
        finally:
            EndUpdate

initialization
ReportVariablesFormClass := TReportVariablesForm
end.
