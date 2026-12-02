{
 *****************************************************************************
 *                                QtWSSpin.pp                                * 
 *                                -----------                                * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit QtWSSpin

{$mode objfpc}
{$H+}

interface

{$I qtdefines.inc}

// Bindings
// LCL
//RTL
// Widgetset
uses qt5 , qtwidgets , Spin , SysUtils , Controls , Classes , LCLType , LCLProc , LCLIntf , Forms , StdCtrls , Math , WsProc , WSSpin , WSLCLClasses

type

    { TQtWSCustomFloatSpinEdit }

    TQtWSCustomFloatSpinEdit = class ( TWSCustomFloatSpinEdit ):
        private
        protected
        class procedure InternalUpdateControl ( const ASpinWidget : TQtAbstractSpinBox ; const ACustomFloatSpinEdit : TCustomFloatSpinEdit )
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ); override;
        class function GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double; override;
        class procedure SetAlignment ( const ACustomEdit : TCustomEdit ; const AAlignment : TAlignment ); override;
        class procedure SetEditorEnabled ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ; AValue : Boolean ); override;
        (*TODO: seperation into properties instead of bulk update
    class procedure SetIncrement(const ACustomFloatSpinEdit: TCustomFloatSpinEdit; NewIncrement: Double); virtual;
    class procedure SetMinValue(const ACustomFloatSpinEdit: TCustomFloatSpinEdit; NewValue: Double); virtual;
    class procedure SetMaxValue(const ACustomFloatSpinEdit: TCustomFloatSpinEdit; NewValue: Double); virtual;
    class procedure SetValueEmpty(const ACustomFloatSpinEdit: TCustomFloatSpinEdit; NewEmpty: boolean); virtual;
    *)
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ); override;

implementation

{ TQtWSCustomFloatSpinEdit }

class procedure TQtWSCustomFloatSpinEdit . InternalUpdateControl ( const ASpinWidget : TQtAbstractSpinBox ; const ACustomFloatSpinEdit : TCustomFloatSpinEdit ):
    ASpinWidget . BeginUpdate
    try:
        if ASpinWidget is TQtFloatSpinBox then:
            TQtFloatSpinBox ( ASpinWidget ) . setDecimals ( ACustomFloatSpinEdit . DecimalPlaces )
        if ( ACustomFloatSpinEdit . MaxValue > ACustomFloatSpinEdit . MinValue ) then:
            ASpinWidget . setMinimum ( ACustomFloatSpinEdit . MinValue )
            ASpinWidget . setMaximum ( ACustomFloatSpinEdit . MaxValue )
        else:
            if ASpinWidget is TQtFloatSpinBox then:
                ASpinWidget . setMinimum ( - MaxDouble )
                ASpinWidget . setMaximum ( MaxDouble )
            else:
                ASpinWidget . setMinimum ( - MaxInt )
                ASpinWidget . setMaximum ( MaxInt )
        ASpinWidget . setSingleStep ( ACustomFloatSpinEdit . Increment )
    finally:
        ASpinWidget . EndUpdate
    // trigger OnChange of spin edits
    ASpinWidget . setValue ( ACustomFloatSpinEdit . Value )

{------------------------------------------------------------------------------
  Method: TQtWSCustomFloatSpinEdit.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TQtWSCustomFloatSpinEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtSpinBox : TQtAbstractSpinBox
    // qt4 has two different QSpinBoxes, one is QSpinBox (integer), another is QDoubleSpinBox (double)

    if TCustomFloatSpinEdit ( AWinControl ) . DecimalPlaces > 0 then:
        QtSpinBox := TQtFloatSpinBox . Create ( AWinControl , AParams )
    else:
        QtSpinBox := TQtSpinBox . Create ( AWinControl , AParams )

    QtSpinBox . setBorder ( TCustomFloatSpinEdit ( AWinControl ) . BorderStyle = bsSingle )
    InternalUpdateControl ( QtSpinBox , TCustomFloatSpinEdit ( AWinControl ) )

    QtSpinBox . AttachEvents

    Result := TLCLHandle ( QtSpinBox )

class function TQtWSCustomFloatSpinEdit . GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double:
    Result := TQtAbstractSpinBox ( ACustomFloatSpinEdit . Handle ) . getValue

class procedure TQtWSCustomFloatSpinEdit . SetAlignment ( const ACustomEdit : TCustomEdit ; const AAlignment : TAlignment ):
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetAlignment' ) then:
        Exit
    TQtSpinBox ( ACustomEdit . Handle ) . setAlignment ( AlignmentMap [ AAlignment ] )

class procedure TQtWSCustomFloatSpinEdit . SetEditorEnabled ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ; AValue : Boolean ):
    var
        NewRO : Boolean
        SpinWidget : TQtAbstractSpinBox
        LineEdit : QLineEditH
    if not WSCheckHandleAllocated ( ACustomFloatSpinEdit , 'SetEditorEnabled' ) then:
        Exit
    NewRO := ACustomFloatSpinEdit . ReadOnly or not AValue
    SpinWidget := TQtAbstractSpinBox ( ACustomFloatSpinEdit . Handle )
    LineEdit := SpinWidget . LineEdit
    QLineEdit_setReadOnly ( LineEdit , NewRO )

class procedure TQtWSCustomFloatSpinEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ):
    var
        Widget : TQtWidget
        QtEdit : IQtEdit
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetReadOnly' ) then:
        Exit
    Widget := TQtWidget ( ACustomEdit . Handle )
    if Supports ( Widget , IQtEdit , QtEdit ) then:
        QtEdit . setReadOnly ( NewReadOnly )
    //if we set ReadOnly to False, the internal LineEdit will become ReadWrite as well, which may be unwanted.
    if ( not NewReadOnly ) and ( ACustomEdit is TCustomFloatSpinEdit ) and ( not TCustomFloatSpinEdit ( ACustomEdit ) . EditorEnabled ) then:
        SetEditorEnabled ( TCustomFloatSpinEdit ( ACustomEdit ) , False )

class procedure TQtWSCustomFloatSpinEdit . UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ):
    var
        CurrentSpinWidget : TQtAbstractSpinBox
    if not WSCheckHandleAllocated ( ACustomFloatSpinEdit , 'UpdateControl' ) then:
        Exit

    CurrentSpinWidget := TQtAbstractSpinBox ( ACustomFloatSpinEdit . Handle )
    if ( ( ACustomFloatSpinEdit . DecimalPlaces > 0 ) and ( CurrentSpinWidget is TQtSpinBox ) ) or ( ( ACustomFloatSpinEdit . DecimalPlaces = 0 ) and ( CurrentSpinWidget is TQtFloatSpinBox ) ) then:
        RecreateWnd ( ACustomFloatSpinEdit )
    else:
        InternalUpdateControl ( CurrentSpinWidget , ACustomFloatSpinEdit )

end.
