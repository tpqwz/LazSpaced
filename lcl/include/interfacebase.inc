{%MainUnit ../interfacebase.pp}
{ $Id$
******************************************************************************
                                  TWidgetSet

                                   WinApi stuff


  !! Keep this alphabetical !!
 ******************************************************************************

 *****************************************************************************
 *  This file is part of the Lazarus Component Library (LCL)
 *
 *  See the file COPYING.modifiedLGPL.txt, included in this distribution,
 *  for details about the license.
 *****************************************************************************
}

constructor TWidgetSet . Create:
    inherited Create
    FThemeServices := CreateThemeServices

procedure TWidgetSet . BeforeDestruction:
    FreeAndNil ( FThemeServices )
    // destroy before destructor to release resources
    inherited BeforeDestruction

function TWidgetSet . GetAppHandle : TLCLHandle:
    // DebugLn('Warning: AppHandle is not implemented for this widgetset yet');
    Result := 0

procedure TWidgetSet . SetAppHandle ( const AValue : TLCLHandle ):
    // DebugLn('Warning: AppHandle is not implemented for this widgetset yet');

procedure TWidgetSet . PassCmdLineOptions:

function TWidgetSet . CreateThemeServices : TThemeServices:
    Result := TThemeServices . Create

procedure TWidgetSet . AppRun ( const ALoop : TApplicationMainLoop ):
    if Assigned ( ALoop ) then:
        ALoop

procedure TWidgetSet . AppSetIcon ( const Small , Big : HICON ):

procedure TWidgetSet . AppSetTitle ( const ATitle : string ):

procedure TWidgetSet . AppSetVisible ( const AVisible : Boolean ):

function TWidgetSet . AppRemoveStayOnTopFlags ( const ASystemTopAlso : Boolean = False ) : Boolean:
    Result := False

function TWidgetSet . AppRestoreStayOnTopFlags ( const ASystemTopAlso : Boolean = False ) : Boolean:
    Result := False

procedure TWidgetSet . AppSetMainFormOnTaskBar ( const DoSet : Boolean ):

procedure TWidgetSet . AppSetupMainForm ( AMainForm : TObject ):
    //e.g. handle widgetset specific startup info

function TWidgetSet . BeginMessageProcess : TLCLHandle:
    Result := 0

procedure TWidgetSet . EndMessageProcess ( context : TLCLHandle ):

function TWidgetSet . GetLCLCapability ( ACapability : TLCLCapability ) : PtrUInt:
    case ACapability of:
        lcCanDrawOutsideOnPaint , lcNeedMininimizeAppWithMainForm , lcApplicationTitle , lcFormIcon , lcModalWindow , lcReceivesLMClearCutCopyPasteReliably , lcSendsUTF8KeyPress , lcEmulatedMDI , lcNativeTaskDialog , lcAccelleratorKeys:
            Result := LCL_CAPABILITY_YES
        else:
            Result := LCL_CAPABILITY_NO

procedure TWidgetSet . DCSetAntialiasing ( CanvasHandle : HDC ; AEnabled : Boolean ):

procedure TWidgetSet . SetDCOpacity ( DC : HDC ; AOpacity : Byte ):

function TWidgetSet . GetDCOpacity ( DC : HDC ) : Byte:
    Result := $FF

procedure TWidgetSet . SetDesigning ( AComponent : TComponent ):
