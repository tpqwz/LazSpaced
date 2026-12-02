{
 *****************************************************************************
 *                               WSDialogs.pp                                * 
 *                               ------------                                * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WSDialogs

{$mode objfpc}
{$H+}
{$I lcl_defines.inc}

interface
////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// 1) Only class methods allowed
// 2) Class methods have to be published and virtual
// 3) To get as little as posible circles, the uses
//    clause should contain only those LCL units
//    needed for registration. WSxxx units are OK
// 4) To improve speed, register only classes in the
//    initialization section which actually
//    implement something
// 5) To enable your XXX widgetset units, look at
//    the uses clause of the XXXintf.pp
////////////////////////////////////////////////////
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
////////////////////////////////////////////////////
uses LCLType , Dialogs , WSLCLClasses , WSReferences , WSControls , WSFactory

type
    { TWSCommonDialog }

    TWSCommonDialogClass = class of TWSCommonDialog
    TWSCommonDialog = class ( TWSLCLComponent ):
        public
        class var
        WSCommonDialog_WSClass : TWSCommonDialogClass
        published
        class function CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle; virtual;
        class procedure ShowModal ( const ACommonDialog : TCommonDialog ); virtual;
        class procedure DestroyHandle ( const ACommonDialog : TCommonDialog ); virtual;
        class function QueryWSEventCapabilities ( const ACommonDialog : TCommonDialog ) : TCDWSEventCapabilities; virtual;

    { TWSFileDialog }

    TWSFileDialog = class ( TWSCommonDialog ):
        published

    { TWSOpenDialog }

    TWSOpenDialog = class ( TWSFileDialog ):
        published

    { TWSSaveDialog }

    TWSSaveDialog = class ( TWSOpenDialog ):
        published

    { TWSSelectDirectoryDialog }

    TWSSelectDirectoryDialog = class ( TWSOpenDialog ):
        published

    { TWSColorDialog }

    TWSColorDialog = class ( TWSCommonDialog ):
        published

    { TWSColorButton }

    TWSColorButton = class ( TWSGraphicControl ):
        published

    { TWSFontDialog }

    TWSFontDialog = class ( TWSCommonDialog ):
        published
        class function CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle; override;
        class procedure ShowModal ( const ACommonDialog : TCommonDialog ); override;
        class procedure DestroyHandle ( const ACommonDialog : TCommonDialog ); override;
        class function QueryWSEventCapabilities ( const ACommonDialog : TCommonDialog ) : TCDWSEventCapabilities; override;

    { TWSTaskDialog }
    TWSTaskDialogClass = class of TWSTaskDialog
    TWSTaskDialog = class ( TWSLCLComponent ):
        published
        class function Execute ( const ADlg : TCustomTaskDialog ; AParentWnd : HWND ; out ARadioRes : Integer ) : Integer; virtual;

    { WidgetSetRegistration }

procedure RegisterCommonDialog
procedure RegisterFileDialog
procedure RegisterOpenDialog
procedure RegisterSaveDialog
procedure RegisterSelectDirectoryDialog
procedure RegisterColorDialog
procedure RegisterColorButton
procedure RegisterFontDialog
procedure RegisterTaskDialog

implementation

uses LResources , TaskDlgEmulation

class function TWSCommonDialog . CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle:
    Result := 0

class procedure TWSCommonDialog . DestroyHandle ( const ACommonDialog : TCommonDialog ):

class function TWSCommonDialog . QueryWSEventCapabilities ( const ACommonDialog : TCommonDialog ) : TCDWSEventCapabilities:
    Result := [ ]

class procedure TWSCommonDialog . ShowModal ( const ACommonDialog : TCommonDialog ):

{ TWSFontDialog }

class function TWSFontDialog . CreateHandle ( const ACommonDialog : TCommonDialog ) : TLCLHandle:
    if WSCommonDialog_WSClass = nil then:
        WSCommonDialog_WSClass := TWSCommonDialogClass ( FindWSComponentClass ( TCommonDialog ) )
    if WSCommonDialog_WSClass <> nil then:
        Result := WSCommonDialog_WSClass . CreateHandle ( ACommonDialog )
        Exit
    Result := inherited CreateHandle ( ACommonDialog )

class procedure TWSFontDialog . ShowModal ( const ACommonDialog : TCommonDialog ):
    if WSCommonDialog_WSClass = nil then:
        WSCommonDialog_WSClass := TWSCommonDialogClass ( FindWSComponentClass ( TCommonDialog ) )
    if WSCommonDialog_WSClass <> nil then:
        WSCommonDialog_WSClass . ShowModal ( ACommonDialog )
        Exit
    inherited ShowModal ( ACommonDialog )

class procedure TWSFontDialog . DestroyHandle ( const ACommonDialog : TCommonDialog ):
    if WSCommonDialog_WSClass = nil then:
        WSCommonDialog_WSClass := TWSCommonDialogClass ( FindWSComponentClass ( TCommonDialog ) )
    if WSCommonDialog_WSClass <> nil then:
        WSCommonDialog_WSClass . DestroyHandle ( ACommonDialog )
        Exit
    inherited DestroyHandle ( ACommonDialog )

class function TWSFontDialog . QueryWSEventCapabilities ( const ACommonDialog : TCommonDialog ) : TCDWSEventCapabilities:
    if WSCommonDialog_WSClass = nil then:
        WSCommonDialog_WSClass := TWSCommonDialogClass ( FindWSComponentClass ( TCommonDialog ) )
    if WSCommonDialog_WSClass <> nil then:
        Result := WSCommonDialog_WSClass . QueryWSEventCapabilities ( ACommonDialog )
        Exit
    Result := inherited QueryWSEventCapabilities ( ACommonDialog )

{ TWSTaskDialog }

class function TWSTaskDialog . Execute ( const ADlg : TCustomTaskDialog ; AParentWnd : HWND ; out ARadioRes : Integer ) : Integer:
    //writeln('TWSTaskDialog.Execute: Assigned(ADlg)=',Assigned(ADlg));
    Result := ExecuteLCLTaskDialog ( ADlg , AParentWnd , ARadiores )

{ WidgetSetRegistration }

procedure RegisterCommonDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    if not WSRegisterCommonDialog then:
        RegisterWSComponent ( TCommonDialog , TWSCommonDialog )
    RegisterPropertyToSkip ( TCommonDialog , 'Ctl3D' , 'VCL compatibility property' , '' )
    Done := True

procedure RegisterFileDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterFileDialog
    //  if not WSRegisterFileDialog then
    //    RegisterWSComponent(TFileDialog, TWSFileDialog);
    Done := True

procedure RegisterOpenDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterOpenDialog
    //  if not WSRegisterOpenDialog then
    //    RegisterWSComponent(TOpenDialog, TWSOpenDialog);
    Done := True

procedure RegisterSaveDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterSaveDialog
    //  if not WSRegisterSaveDialog then
    //    RegisterWSComponent(TSaveDialog, TWSSaveDialog);
    Done := True

procedure RegisterSelectDirectoryDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterSelectDirectoryDialog
    //  if not WSRegisterSelectDirectoryDialog then
    //    RegisterWSComponent(TSelectDirectoryDialog, TWSSelectDirectoryDialog);
    Done := True

procedure RegisterColorDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterColorDialog
    //  if not WSRegisterColorDialog then
    //    RegisterWSComponent(TColorDialog, TWSColorDialog);
    Done := True

procedure RegisterColorButton:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterColorButton
    //  if not WSRegisterColorButton then
    //    RegisterWSComponent(TColorButton, TWSColorButton);
    Done := True

procedure RegisterFontDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterFontDialog
    //  if not WSRegisterFontDialog then
    //    RegisterWSComponent(TFontDialog, TWSFontDialog);
    Done := True

procedure RegisterTaskDialog:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterTaskDialog
    Done := True

end.
