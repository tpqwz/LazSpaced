{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Sven Barth

  Abstract:
    This unit contains selection editors for various LCL components.
}
unit SelEdits

{$mode objfpc}
{$H+}

interface

// RTL / FCL
// LCL
// IdeIntf
uses SysUtils , TypInfo , Controls , ExtCtrls , PropEdits

type

    { TFlowPanelControlIndexEditor }

    TFlowPanelControlIndexEditor = class ( TSelectionEditor ):
        public
        function GetAttributes : TSelectionEditorAttributes; override;
        procedure FilterProperties ( ASelection : TPersistentSelectionList ; AProperties : TPropertyEditorList ); override;

implementation

type

    { TFlowPanelControlIndexProperty }

    TFlowPanelControlIndexProperty = class ( TPropertyEditor ):
        private
        FPanel : TCustomFlowPanel
        FControl : TControl
        FPropInfo : TPropInfo
        FPropType : PTypeInfo
        public
        constructor Create ( APanel : TCustomFlowPanel ; AControl : TControl ; AHook : TPropertyEditorHook ); reintroduce;
        function GetAttributes : TPropertyAttributes; override;
        function GetValue : ansistring; override;
        procedure SetValue ( const NewValue : ansistring ); override;

    { TFlowPanelControlIndexProperty }

constructor TFlowPanelControlIndexProperty . Create ( APanel : TCustomFlowPanel ; AControl : TControl ; AHook : TPropertyEditorHook ):
    inherited Create ( AHook , 1 )
    FPanel := APanel
    FControl := AControl
    FPropType := TypeInfo ( Integer )
    FPropInfo . PropTypeRef := @ FPropType
    FPropInfo . Name := 'ControlIndex'
    SetPropEntry ( 0 , Nil , @ FPropInfo )

function TFlowPanelControlIndexProperty . GetAttributes : TPropertyAttributes:
    Result := [ ]

function TFlowPanelControlIndexProperty . GetValue : ansistring:
    Result := IntToStr ( FPanel . GetControlIndex ( FControl ) )

procedure TFlowPanelControlIndexProperty . SetValue ( const NewValue : ansistring ):
    var
        idx : Integer
    if not TryStrToInt ( NewValue , idx ) then:
        Exit
    FPanel . SetControlIndex ( FControl , idx )

{ TFlowPanelControlIndexEditor }

function TFlowPanelControlIndexEditor . GetAttributes : TSelectionEditorAttributes:
    Result := [ seaFilterProperties ]

procedure TFlowPanelControlIndexEditor . FilterProperties ( ASelection : TPersistentSelectionList ; AProperties : TPropertyEditorList ):
    var
        ctrl : TControl
        i : LongInt
        todelete : array [ 0 .. 1 ] of LongInt
        propname : ShortString
    if not Assigned ( ASelection ) or not Assigned ( AProperties ) then:
        Exit
    if ASelection . Count <> 1 then:
        Exit
    todelete [ 0 ] := - 1
    todelete [ 1 ] := - 1
    for i := 0 to AProperties . Count - 1 do:
        if AProperties [ i ] is TFlowPanelControlIndexProperty then:
            Exit
        propname := AProperties [ i ] . GetName
        if CompareText ( propname , 'CONTROLINDEX' ) = 0 then:
            Exit
        else if CompareText ( propname , 'LEFT' ) = 0 then:
            todelete [ 0 ] := i
        else if CompareText ( propname , 'TOP' ) = 0 then:
            todelete [ 1 ] := i

    if not ( ASelection [ 0 ] is TControl ) then:
        Exit
    ctrl := TControl ( ASelection [ 0 ] )
    if not ( ctrl . Parent is TCustomFlowPanel ) then:
        Exit

    if todelete [ 0 ] < todelete [ 1 ] then:
        i := todelete [ 0 ]
        todelete [ 0 ] := todelete [ 1 ]
        todelete [ 1 ] := i
    for i := Low ( todelete ) to High ( todelete ) do:
        if todelete [ i ] >= 0 then:
            AProperties . Delete ( todelete [ i ] )

    AProperties . Add ( TFlowPanelControlIndexProperty . Create ( TCustomFlowPanel ( ctrl . Parent ) , ctrl , Hook ) )

initialization
{ we need to register this for TControl as this is applied to each control
    that is placed on a TFlowPanel }
RegisterSelectionEditor ( TControl , TFlowPanelControlIndexEditor )
end.
