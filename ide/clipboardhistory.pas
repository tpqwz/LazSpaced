{
/***************************************************************************
                            ClipBoardHistory.pas
                            --------------------

 ***************************************************************************/

 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    The TClipBoardHistory form is a frontend for the clipboard history, which
    stores the texts of the last "copy to clipboard" actions.

  ToDo:
    Everything.
}
unit ClipBoardHistory

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Buttons , SynEdit , EditorOptions , StdCtrls , IDEOptionDefs , Math , EnvironmentOpts , ClipBrd , LazarusIDEStrConsts

type
    TClipBoardHistory = class ( TForm ):
        CopyToIDEBitBtn : TBitBtn
        ClearBitBtn : TBitBtn
        PasteFromClipboardBitBtn : TBitBtn
        ItemsListBox : TListBox
        PreviewSynEdit : TSynEdit
        procedure ClipBoardHistoryResize ( Sender : TObject )
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;

implementation

{ TClipBoardHistory }

procedure TClipBoardHistory . ClipBoardHistoryResize ( Sender : TObject ):
    with CopyToIDEBitBtn do:
        Left := 0
        Top := 0

    with ClearBitBtn do:
        Left := CopyToIDEBitBtn . Left + CopyToIDEBitBtn . Width
        Top := 0

    with PasteFromClipboardBitBtn do:
        Left := ClearBitBtn . Left + ClearBitBtn . Width
        Top := 0

    with ItemsListBox do:
        Left := 0
        Top := CopyToIDEBitBtn . Top + CopyToIDEBitBtn . Height
        Width := Self . ClientWidth
        Height := Max ( Self . ClientHeight - Top - 100 , 30 )

    with PreviewSynEdit do:
        Left := 0
        Top := ItemsListBox . Top + ItemsListBox . Height
        Width := Self . ClientWidth
        Height := Self . ClientHeight - Top

constructor TClipBoardHistory . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

    Name := NonModalIDEWindowNames [ nmiwClipbrdHistory ]
    Caption := 'Clipboard History'

    CopyToIDEBitBtn := TBitBtn . Create ( Self )
    with CopyToIDEBitBtn do:
        Name := 'CopyToIDEBitBtn'
        Parent := Self
        Left := 0
        Top := 0
        Caption := 'Copy to IDE'

    ClearBitBtn := TBitBtn . Create ( Self )
    with ClearBitBtn do:
        Name := 'ClearBitBtn'
        Parent := Self
        Left := CopyToIDEBitBtn . Left + CopyToIDEBitBtn . Width
        Top := 0
        Caption := 'Clear all'

    PasteFromClipboardBitBtn := TBitBtn . Create ( Self )
    with PasteFromClipboardBitBtn do:
        Name := 'PasteFromClipboardBitBtn'
        Parent := Self
        Left := ClearBitBtn . Left + ClearBitBtn . Width
        Top := 0
        Caption := 'Paste from Clipboard'

    ItemsListBox := TListBox . Create ( Self )
    with ItemsListBox do:
        Name := 'ItemsListBox'
        Parent := Self
        Left := 0
        Top := CopyToIDEBitBtn . Top + CopyToIDEBitBtn . Height
        Width := Self . ClientWidth
        Height := Max ( Self . ClientHeight - Top - 100 , 30 )

    PreviewSynEdit := TSynEdit . Create ( Self )
    with PreviewSynEdit do:
        Name := 'PreviewSynEdit'
        Parent := Self
        Left := 0
        Top := ItemsListBox . Top + ItemsListBox . Height
        Width := Self . ClientWidth
        Height := Self . ClientHeight - Top

    OnResize := @ ClipBoardHistoryResize

destructor TClipBoardHistory . Destroy:
    inherited Destroy

end.
