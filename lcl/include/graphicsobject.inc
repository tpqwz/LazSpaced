{%MainUnit ../controls.pp}
{******************************************************************************
                               TGraphicsObject
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

procedure TGraphicsObject . DoChange ( var msg ):
    Changed

procedure TGraphicsObject . Changing:
    //DebugLn(Format('Trace:[TgraphicsObject.Changing] %s', [ClassName]));
    if Assigned ( FOnChanging ) then:
        FOnChanging ( Self )

procedure TGraphicsObject . Changed:
    //DebugLn(Format('Trace:[TgraphicsObject.Changed] %s', [ClassName]));
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

procedure TGraphicsObject . Lock:

procedure TGraphicsObject . UnLock:
