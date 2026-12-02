{
 *****************************************************************************
 *                            WinCEWSCheckLst.pp                             *
 *                            ------------------                             * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WinCEWSCheckLst

{$mode objfpc}
{$H+}

interface

////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
////////////////////////////////////////////////////
uses Classes , CheckLst , StdCtrls , WSCheckLst , WSLCLClasses , WinCEInt , WinCEProc , Windows

type

    { TWinCEWSCheckListBox }

    { TWinCEWSCustomCheckListBox }

    TWinCEWSCustomCheckListBox = class ( TWSCustomCheckListBox ):
        published
        class function GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings; override;
        class function GetState ( const ACheckListBox : TCustomCheckListBox ; const AIndex : integer ) : TCheckBoxState; override;
        class procedure SetState ( const ACheckListBox : TCustomCheckListBox ; const AIndex : integer ; const AState : TCheckBoxState ); override;

implementation

class function TWinCEWSCustomCheckListBox . GetStrings ( const ACustomListBox : TCustomListBox ) : TStrings:
    var
        Handle : HWND
    Handle := ACustomListBox . Handle
    Result := TWinCECheckListBoxStrings . Create ( Handle , ACustomListBox )
    GetWindowInfo ( Handle ) ^ . List := Result

class function TWinCEWSCustomCheckListBox . GetState ( const ACheckListBox : TCustomCheckListBox ; const AIndex : integer ) : TCheckBoxState:
    Result := TWinCECheckListBoxStrings ( ACheckListBox . Items ) . State [ AIndex ]

class procedure TWinCEWSCustomCheckListBox . SetState ( const ACheckListBox : TCustomCheckListBox ; const AIndex : integer ; const AState : TCheckBoxState ):
    var
        SizeRect : Windows . RECT
        Handle : HWND
    TWinCECheckListBoxStrings ( ACheckListBox . Items ) . State [ AIndex ] := AState

    // redraw control
    Handle := ACheckListBox . Handle
    Windows . SendMessage ( Handle , LB_GETITEMRECT , AIndex , LPARAM ( @ SizeRect ) )
    Windows . InvalidateRect ( Handle , @ SizeRect , false )

end.
