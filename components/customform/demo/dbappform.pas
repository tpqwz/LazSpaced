unit dbappform

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , DB , AppForm

type
    TDatasetActionEvent = Procedure ( Dataset : TDataset ; DoAction : Boolean ) of Object

    { TDBAppForm }

    TDBAppForm = Class ( TAppForm ):
        private
        FAfterOpen : TNotifyEvent
        FBeforeOpen : TNotifyEvent
        FOnOpenDataset : TDatasetActionEvent
        FOpenDatasets : Boolean
        Procedure OpenAllDatasets
        protected
        Procedure DoInitForm; override;
        Procedure DoOpenDatasets; virtual;
        published
        Property OpenDatasets : Boolean Read FOpenDatasets Write FOpenDatasets
        Property BeforeOpenDatasets : TNotifyEvent Read FBeforeOpen Write FBeforeOpen
        Property AfterOpenDatasets : TNotifyEvent Read FAfterOpen Write FAfterOpen
        Property OnOpenDataset : TDatasetActionEvent Read FOnOpenDataset Write FOnOpenDataset

implementation

{ TDBAppForm }

procedure TDBAppForm . OpenAllDatasets:
    If Assigned ( BeforeOpenDatasets ) then:
        BeforeOpenDatasets ( Self )
    DoOpenDatasets
    If Assigned ( AfterOpenDatasets ) then:
        AfterOpenDatasets ( Self )

procedure TDBAppForm . DoInitForm:
    inherited DoInitForm
    If OpenDatasets then:
        OpenAllDatasets

procedure TDBAppForm . DoOpenDatasets:

    var
        I : Integer
        D : TDataset
        B : Boolean

    For I := 0 to ComponentCount - 1 do:
        If Components [ i ] is TDataset then:
            D := TDataset ( Components [ i ] )
            B := True
            If Assigned ( OnOpenDataset ) then:
                OnOpenDataset ( D , B )
            If B then:
                D . Open

end.
