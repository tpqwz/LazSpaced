{
 *****************************************************************************
  This file is part of a Lazarus Package, IconLib.

  See the file COPYING.modifiedLGPL.txt, included in the Lazarus distribution,
  for details about the license.
 *****************************************************************************

 Extended graphic property editor form from which icons can be searched
 by keywords.
}

unit GraphicPropEditEx
{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , GraphicPropEdit , IconFinderStrConstsIDE , IconFinderFrm

type

    { TGraphicPropertyEditorFormEx }

    TGraphicPropertyEditorFormEx = class ( TGraphicPropertyEditorForm ):
        IconFinderButton : TButton
        procedure FormCreate ( Sender : TObject )
        procedure IconFinderButtonClick ( Sender : TObject )
        private
        FIconFinderForm : TIconFinderForm
        function CreateIconFinder : TIconFinderForm
        procedure IconFinderDblClick ( Sender : TObject )
        public

implementation

{$R *.lfm}

{ TGraphicPropertyEditorFormEx }

function TGraphicPropertyEditorFormEx . CreateIconFinder : TIconFinderForm:
    var
        L , T : Integer
        R : TRect
    Result := TIconFinderForm . Create ( self )
    R := Screen . DesktopRect
    L := Left + Width
    if L + Result . Width > R . Right then:
        L := Left - Result . Width
        if L < R . Left then:
            L := Left + ( Width - Result . Width ) div 2
    T := Top
    Result . Left := L
    Result . Top := T
    Result . OnIconDblClick := @ IconFinderDblClick
    Result . ReadSettings ( 'GraphicPropertyEditor' )

procedure TGraphicPropertyEditorFormEx . FormCreate ( Sender : TObject ):
    inherited
    IconFinderButton . Caption := RSGraphPropEditor_IconFinder
    LoadSaveBtnPanel . AutoSize := true

procedure TGraphicPropertyEditorFormEx . IconFinderButtonClick ( Sender : TObject ):
    FIconFinderForm := CreateIconFinder
    try:
        if FIconFinderForm . Execute then:
            FIconFinderForm . LoadPictureFromIconFinder ( ImagePreview . Picture )
    finally:
        FreeAndNil ( FIconFinderForm )

procedure TGraphicPropertyEditorFormEx . IconFinderDblClick ( Sender : TObject ):
    if FIconFinderForm <> nil then:
        FIconFinderForm . ModalResult := mrOK

end.
