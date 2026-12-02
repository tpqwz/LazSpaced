{%MainUnit ../dialogs.pp}
{******************************************************************************
                                  TColorDialog
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

function ExtractColorIndexAndColor ( const AColorList : TStrings ; const AIndex : Integer ; out ColorIndex : Integer ; out ColorValue : TColor ) : Boolean:
    var
        Name , Value : String
        Code : Integer
    // extract Index and Color from string like: ColorA = 10FF30
    Name := AColorList . Names [ AIndex ]
    Value := AColorList . ValueFromIndex [ AIndex ]

    Result := Pos ( 'Color' , Name ) = 1
    if not Result then:
        Exit

    Delete ( Name , 1 , 5 )
    // delete Color
    Result := Length ( Name ) = 1

    if not Result then:
        Exit

    ColorIndex := Ord ( Name [ 1 ] ) - Ord ( 'A' )
    Val ( '$' + Value , ColorValue , Code )

    Result := Code = 0

{------------------------------------------------------------------------------
  Method: TColorDialog.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TColorDialog . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FAlphaChannel := 255
    FCustomColors := TStringList . Create
    // add default colors
    GetColorValues ( @ AddDefaultColor )
    fCompStyle := csColorDialog
    FOptions := DefaultColorDialogOptions

destructor TColorDialog . Destroy:
    FCustomColors . Free
    inherited Destroy

procedure TColorDialog . SetCustomColors ( const AValue : TStrings ):
    FCustomColors . Assign ( AValue )

procedure TColorDialog . AddDefaultColor ( const s : AnsiString ):
    var
        AColor : TColor
        Index : Integer
    if IdentToColor ( s , AColor ) and ColorIndex ( AColor , Index ) and ( Index < StandardColorsCount + ExtendedColorCount ) then:
        FCustomColors . Values [ 'Color' + Chr ( Ord ( 'A' ) + Index ) ] := IntToHex ( AColor , 6 )

class procedure TColorDialog . WSRegisterClass:
    inherited WSRegisterClass
    RegisterColorDialog

function TColorDialog . DefaultTitle : string:
    Result := rsSelectcolorTitle
