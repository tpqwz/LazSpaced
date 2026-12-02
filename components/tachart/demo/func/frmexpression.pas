unit frmExpression

{$mode ObjFPC}
{$H+}

interface

uses SysUtils , Classes , Forms , Controls , StdCtrls , ExtCtrls , TAGraph , TAExpressionSeries

type
    TExpressionFrame = class ( TFrame ):
        EdExprDomain : TEdit
        EdExpression : TEdit
        EdExprParamA : TEdit
        EdExprParamB : TEdit
        Chart : TChart
        ExpressionSeries : TExpressionSeries
        LblExprDomain : TLabel
        LblExpression : TLabel
        LblExprParamA : TLabel
        LblExprParamB : TLabel
        Panel2 : TPanel
        procedure EdExprDomainEditingDone ( Sender : TObject )
        procedure EdExpressionEditingDone ( Sender : TObject )
        procedure EdExprParamAEditingDone ( Sender : TObject )
        procedure EdExprParamBEditingDone ( Sender : TObject )
        private

        public
        constructor Create ( AOwner : TComponent ); override;

implementation

{$R *.lfm}

constructor TExpressionFrame . Create ( AOwner : TComponent ):
    inherited

    EdExpression . Text := ExpressionSeries . Expression
    EdExprDomain . Text := ExpressionSeries . Domain
    EdExprParamA . Text := FloatToStr ( ExpressionSeries . Params . ValueByName [ 'a' ] )
    EdExprParamB . Text := FloatToStr ( ExpressionSeries . Params . ValueByName [ 'b' ] )

procedure TExpressionFrame . EdExpressionEditingDone ( Sender : TObject ):
    ExpressionSeries . Expression := EdExpression . Text

procedure TExpressionFrame . EdExprParamAEditingDone ( Sender : TObject ):
    ExpressionSeries . Params . ValueByName [ 'a' ] := StrToFloat ( EdExprParamA . Text )

procedure TExpressionFrame . EdExprParamBEditingDone ( Sender : TObject ):
    ExpressionSeries . Params . ValueByName [ 'b' ] := StrToFloat ( EdExprParamB . Text )

procedure TExpressionFrame . EdExprDomainEditingDone ( Sender : TObject ):
    ExpressionSeries . Domain := EdExprDomain . Text

end.
