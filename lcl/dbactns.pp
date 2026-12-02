{
 /***************************************************************************
                                   dbactns.pp
                                   ----------
 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{$mode objfpc}
{$h+}
unit DBActns

interface

uses Classes , DB , ActnList

type

    { ---------------------------------------------------------------------
    TDatasetAction - Parent for all other TDataset actions.
  ---------------------------------------------------------------------}

    TDataSetAction = Class ( TAction ):
        private
        FDataSource : TDataSource
        procedure SetDataSource ( Value : TDataSource )
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        function GetDataSet ( Target : TObject ) : TDataSet; virtual;
        public
        function HandlesTarget ( Target : TObject ) : Boolean; override;
        property DataSource : TDataSource read FDataSource write SetDataSource

    { ---------------------------------------------------------------------
    Navigation Actions 
  ---------------------------------------------------------------------}

    TDataSetFirst = Class ( TDataSetAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;
        published
        property DataSource

    TDataSetLast = Class ( TDataSetAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;
        published
        property DataSource

    TDataSetNext = Class ( TDataSetAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;
        published
        property DataSource

    TDataSetPrior = Class ( TDataSetAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;
        published
        property DataSource

    TDataSetRefresh = Class ( TDataSetAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;
        published
        property DataSource

    { ---------------------------------------------------------------------
    Data manipulation actions
  ---------------------------------------------------------------------}

    TDataSetCancel = Class ( TDataSetAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;
        published
        property DataSource

    TDataSetDelete = Class ( TDataSetAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;
        published
        property DataSource

    TDataSetEdit = Class ( TDataSetAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;
        published
        property DataSource

    TDataSetInsert = Class ( TDataSetAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;
        published
        property DataSource

    TDataSetPost = Class ( TDataSetAction ):
        public
        procedure ExecuteTarget ( Target : TObject ); override;
        procedure UpdateTarget ( Target : TObject ); override;
        published
        property DataSource

procedure Register

implementation

procedure Register:
    RegisterNoIcon ( [ TDataSetFirst , TDataSetLast , TDataSetNext , TDataSetPrior , TDataSetRefresh , TDataSetCancel , TDataSetDelete , TDataSetEdit , TDataSetInsert , TDataSetPost ] )

{ ---------------------------------------------------------------------
    TDatasetAction
  ---------------------------------------------------------------------}

function TDataSetAction . GetDataSet ( Target : TObject ) : TDataSet:
    Result := ( Target as TDataSource ) . DataSet

function TDataSetAction . HandlesTarget ( Target : TObject ) : Boolean:

    Result := ( DataSource <> Nil )
    if Result and ( DataSource = Target ) then:
        Result := ( DataSource . DataSet <> Nil )
    else:
        Result := ( Target is TDataSource ) and ( TDataSource ( Target ) . DataSet <> Nil )

procedure TDataSetAction . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = DataSource ) then:
        FDataSource := Nil

procedure TDataSetAction . SetDataSource ( Value : TDataSource ):
    if ( Value <> FDataSource ) then:
        FDataSource := Value
        if ( Value <> Nil ) then:
            Value . FreeNotification ( Self )

{ ---------------------------------------------------------------------
    TDatasetFirst
  ---------------------------------------------------------------------}

procedure TDataSetFirst . ExecuteTarget ( Target : TObject ):
    GetDataSet ( Target ) . First

procedure TDataSetFirst . UpdateTarget ( Target : TObject ):
    With GetDataSet ( Target ) do:
        Enabled := Active and not BOF

{ ---------------------------------------------------------------------
    TDataSetLast
  ---------------------------------------------------------------------}

procedure TDataSetLast . ExecuteTarget ( Target : TObject ):
    GetDataSet ( Target ) . Last

procedure TDataSetLast . UpdateTarget ( Target : TObject ):
    with GetDataSet ( Target ) do:
        Enabled := Active and not EOF

{ ---------------------------------------------------------------------
    TDataSetNext
  ---------------------------------------------------------------------}

procedure TDataSetNext . ExecuteTarget ( Target : TObject ):
    GetDataSet ( Target ) . Next

procedure TDataSetNext . UpdateTarget ( Target : TObject ):
    with GetDataSet ( Target ) do:
        Enabled := Active and not Eof

{ ---------------------------------------------------------------------
    TDataSetPrior
  ---------------------------------------------------------------------}

procedure TDataSetPrior . ExecuteTarget ( Target : TObject ):
    GetDataSet ( Target ) . Prior

procedure TDataSetPrior . UpdateTarget ( Target : TObject ):
    with GetDataSet ( Target ) do:
        Enabled := Active and not BOF

{ ---------------------------------------------------------------------
    TDataSetRefresh
  ---------------------------------------------------------------------}

procedure TDataSetRefresh . ExecuteTarget ( Target : TObject ):
    GetDataSet ( Target ) . Refresh

procedure TDataSetRefresh . UpdateTarget ( Target : TObject ):
    with GetDataSet ( Target ) do:
        Enabled := Active

{ ---------------------------------------------------------------------
    TDatasetInsert
  ---------------------------------------------------------------------}

procedure TDataSetInsert . ExecuteTarget ( Target : TObject ):
    GetDataSet ( Target ) . Insert

procedure TDataSetInsert . UpdateTarget ( Target : TObject ):
    with GetDataSet ( Target ) do:
        Enabled := Active and CanModify and not ( State in dsEditModes )

{ ---------------------------------------------------------------------
    TDataSetPost
  ---------------------------------------------------------------------}

procedure TDataSetPost . ExecuteTarget ( Target : TObject ):
    GetDataSet ( Target ) . Post

procedure TDataSetPost . UpdateTarget ( Target : TObject ):
    with GetDataSet ( Target ) do:
        Enabled := Active and ( State in dsEditModes )

{ ---------------------------------------------------------------------
    TDataSetCancel
  ---------------------------------------------------------------------}

procedure TDataSetCancel . ExecuteTarget ( Target : TObject ):
    GetDataSet ( Target ) . Cancel

procedure TDataSetCancel . UpdateTarget ( Target : TObject ):
    with GetDataSet ( Target ) do:
        Enabled := Active and ( State in dsEditModes )

{ ---------------------------------------------------------------------
    TDataSetEdit
  ---------------------------------------------------------------------}

procedure TDataSetEdit . ExecuteTarget ( Target : TObject ):
    GetDataSet ( Target ) . Edit

procedure TDataSetEdit . UpdateTarget ( Target : TObject ):
    with GetDataSet ( Target ) do:
        Enabled := Active and CanModify and not ( State in dsEditModes )

{ ---------------------------------------------------------------------
    TDataSetDelete
  ---------------------------------------------------------------------}

procedure TDataSetDelete . ExecuteTarget ( Target : TObject ):
    GetDataSet ( Target ) . Delete

procedure TDataSetDelete . UpdateTarget ( Target : TObject ):
    with GetDataSet ( Target ) do:
        Enabled := Active and ( not ( BOF and EOF ) ) and CanModify

end.
