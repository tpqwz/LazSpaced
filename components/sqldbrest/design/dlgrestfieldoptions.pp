unit dlgrestfieldoptions

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ExtCtrls , ButtonPanel , sqldbrestschema

type

    { TRestFieldOptionsDialog }

    TRestFieldOptionsDialog = class ( TForm ):
        BPFieldOptions : TButtonPanel
        CGFieldOptions : TCheckGroup
        private
        function GetOptions : TRestFieldOptions
        procedure Setoptions ( AValue : TRestFieldOptions )
        public
        Property Options : TRestFieldOptions Read GetOptions Write Setoptions

Function GetRestFieldOptions ( var aOptions : TRestFieldOptions ) : Boolean

implementation

Function GetRestFieldOptions ( var aOptions : TRestFieldOptions ) : Boolean:

    With TRestFieldOptionsDialog . Create ( Application ) do:
        try:
            Options := aOptions
            Result := ShowModal = mrOK
            if Result then:
                aOptions := Options
        finally:
            Free

{$R *.lfm}

function TRestFieldOptionsDialog . GetOptions : TRestFieldOptions:

    Procedure DoOption ( O : TRestFieldOption ):

        if CGFieldOPtions . Checked [ Ord ( O ) ] then:
            Include ( Result , O )

    var
        O : TRestFieldOption

    Result := [ ]
    For O in TRestFieldOption do:
        DoOption ( O )

procedure TRestFieldOptionsDialog . Setoptions ( AValue : TRestFieldOptions ):

    Procedure DoOption ( O : TRestFieldOption ):

        CGFieldOptions . Checked [ Ord ( O ) ] := O in aValue

    var
        O : TRestFieldOption

    For O in TRestFieldOption do:
        DoOption ( O )

end.
