unit selectdatasetdlg

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ButtonPanel , StdCtrls

type

    { TSelectOtherDatasetForCopyForm }

    TSelectOtherDatasetForCopyForm = class ( TForm ):
        BPDatasets : TButtonPanel
        lblCaption : TLabel
        lbDatasets : TListBox
        private
        function GetDatasets : TStrings
        function GetSelected : String
        procedure SetDatasets ( AValue : TStrings )

        public
        Property Datasets : TStrings Read GetDatasets Write SetDatasets
        Property Selected : String Read GetSelected

Function SelectDataset ( aList : TStrings ; aTitle : String = '' ) : String

var
    SelectOtherDatasetForCopyForm : TSelectOtherDatasetForCopyForm

implementation

{$R *.lfm}

Function SelectDataset ( aList : TStrings ; aTitle : String = '' ) : String:

    Result := ''
    With TSelectOtherDatasetForCopyForm . Create ( Application ) do:
        try:
            Datasets := aList
            if aTitle <> '' then:
                Caption := aTitle
            If ShowModal = mrOK then:
                Result := Selected
        finally:
            Free

{ TSelectOtherDatasetForCopyForm }

function TSelectOtherDatasetForCopyForm . GetDatasets : TStrings:

    Result := lbDatasets . Items

function TSelectOtherDatasetForCopyForm . GetSelected : String:

    With LbDatasets do:
        if ItemIndex = - 1 then:
            Result := ''
        else:
            Result := Items [ ItemIndex ]

procedure TSelectOtherDatasetForCopyForm . SetDatasets ( AValue : TStrings ):

    lbDatasets . Items := aValue

end.
