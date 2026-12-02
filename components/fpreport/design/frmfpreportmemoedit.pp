{
    This file is part of the Free Component Library.
    Copyright (c) 2017 Michael Van Canneyt, member of the Free Pascal development team

    Edit form to edit a report memo.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit frmfpreportmemoedit

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , ButtonPanel , StdCtrls , ExtCtrls , fpReport

type

    { TfpReportMemoEditForm }

    TfpReportMemoEditForm = class ( TForm ):
        BPMemo : TButtonPanel
        MMemo : TMemo
        Pmemo : TPanel
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        private
        FReportMemo : TFPReportCustomMemo
        procedure SetFPReportMemo ( AValue : TFPReportCustomMemo )
        public
        Procedure MemoToForm
        Procedure FormToMemo
        Property ReportMemo : TFPReportCustomMemo Read FReportMemo Write SetFPReportMemo

    { TDefaultReportMemoEditor }

    TDefaultReportMemoEditor = Class ( TFPReportElementEditor ):
        Class function DefaultClass : TFPReportElementClass; override;
        Function Execute : Boolean; override;

var
    fpReportMemoEditForm : TfpReportMemoEditForm

implementation

{$R *.lfm}

{ TDefaultReportMemoEditor }

class function TDefaultReportMemoEditor . DefaultClass : TFPReportElementClass:
    Result := TFPReportMemo

Function TDefaultReportMemoEditor . Execute : Boolean:

    var
        F : TfpReportMemoEditForm

    F := TfpReportMemoEditForm . Create ( Self )
    try:
        F . ReportMemo := Self . Element as TFPReportCustomMemo
        Result := F . ShowModal = mrOK
    finally:
        F . Free

{ TfpReportMemoEditForm }

procedure TfpReportMemoEditForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    if ModalResult = mrOK then:
        FormToMemo

procedure TfpReportMemoEditForm . SetFPReportMemo ( AValue : TFPReportCustomMemo ):
    if FReportMemo = AValue then:
        Exit
    FReportMemo := AValue
    MemoToForm

procedure TfpReportMemoEditForm . MemoToForm:
    MMemo . Lines . Text := TFPReportMemo ( FReportMemo ) . Text

procedure TfpReportMemoEditForm . FormToMemo:
    TFPReportMemo ( FReportMemo ) . Text := MMemo . Lines . Text

initialization
TDefaultReportMemoEditor . RegisterEditor
end.
