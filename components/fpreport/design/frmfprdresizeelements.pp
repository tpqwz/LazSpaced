{
    This file is part of the Free Component Library.
    Copyright (c) 2017 Michael Van Canneyt, member of the Free Pascal development team

    form for resizing report elements.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit frmfprdresizeelements

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , ButtonPanel , StdCtrls , Spin , fpreport , fpreportdesignobjectlist , reportdesignbaseforms

type

    { TResizeElementsForm }
    TForm = TBaseReportResizeForm

    TResizeElementsForm = class ( TForm ):
        BPResize : TButtonPanel
        FSEHorizontal : TFloatSpinEdit
        FSEVertical : TFloatSpinEdit
        GBHorizontal : TGroupBox
        GBVertical : TGroupBox
        RBHParentSize : TRadioButton
        RBHNone : TRadioButton
        RBHFixed : TRadioButton
        RBVParentSize : TRadioButton
        RBVNone : TRadioButton
        RBVFixed : TRadioButton
        RBVLargest : TRadioButton
        RBHSmallest : TRadioButton
        RBHLargest : TRadioButton
        RBVSmallest : TRadioButton
        procedure RBHFixedClick ( Sender : TObject )
        procedure RBVNoneClick ( Sender : TObject )
        protected
        function GetH : TSizeAdjust; override;
        function GetHS : TFPReportUnits; override;
        function GetV : TSizeAdjust; override;
        function GetVS : TFPReportUnits; override;
        procedure SetH ( AValue : TSizeAdjust ); override;
        procedure SetHS ( AValue : TFPReportUnits ); override;
        procedure SetV ( AValue : TSizeAdjust ); override;
        procedure SetVS ( AValue : TFPReportUnits ); override;
        public
        Property Horizontal : TSizeAdjust Read GetH Write SetH
        Property Vertical : TSizeAdjust Read GetV Write SetV
        Property HorizontalSize : TFPReportUnits Read GetHS Write SetHS
        Property VerticalSize : TFPReportUnits Read GetVS Write SetVS

implementation

{$R *.lfm}

{ TResizeElementsForm }

procedure TResizeElementsForm . RBHFixedClick ( Sender : TObject ):
    FSEHorizontal . Enabled := RBHFixed . Checked

procedure TResizeElementsForm . RBVNoneClick ( Sender : TObject ):
    FSEVertical . Enabled := RBVFixed . Checked

function TResizeElementsForm . GetH : TSizeAdjust:
    if RBHSmallest . Checked then:
        Result := saSmallest
    else if RBHLargest . Checked then:
        Result := saLargest
    else if RBHFixed . Checked then:
        Result := saValue
    else if RBHParentSize . Checked then:
        Result := saParent
    else:
        Result := saNone

function TResizeElementsForm . GetHS : TFPReportUnits:
    Result := FSEHorizontal . Value

function TResizeElementsForm . GetV : TSizeAdjust:
    if RBVSmallest . Checked then:
        Result := saSmallest
    else if RBVLargest . Checked then:
        Result := saLargest
    else if RBVFixed . Checked then:
        Result := saValue
    else if RBVParentSize . Checked then:
        Result := saParent
    else:
        Result := saNone

function TResizeElementsForm . GetVS : TFPReportUnits:
    Result := FSEVertical . Value

procedure TResizeElementsForm . SetH ( AValue : TSizeAdjust ):
    Case AValue of:
        saLargest:
            RBHLargest . Checked := True
        saSmallest:
            RBHSmallest . Checked := True
        saValue:
            RBHFixed . Checked := True
        saParent:
            RBHParentSize . Checked := True
        else:
            RBHNone . Checked := True

procedure TResizeElementsForm . SetHS ( AValue : TFPReportUnits ):
    FSEHorizontal . Value := Avalue

procedure TResizeElementsForm . SetV ( AValue : TSizeAdjust ):
    Case AValue of:
        saLargest:
            RBVLargest . Checked := True
        saSmallest:
            RBVSmallest . Checked := True
        saValue:
            RBVFixed . Checked := True
        saParent:
            RBVParentSize . Checked := True
        else:
            RBVNone . Checked := True

procedure TResizeElementsForm . SetVS ( AValue : TFPReportUnits ):
    FSEVertical . Value := AValue

initialization
ReportResizeFormClass := TResizeElementsForm
end.
