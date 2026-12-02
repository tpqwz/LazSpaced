{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author:
    Joost van der Sluis

  Abstract:
    Change the resource type (e.g. .lfm) of forms.
    Every unit can have one resource file. Default is .lfm.
    This unit allows to define other formats, like .xib.
}
unit UnitResources

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
uses Classes , SysUtils , Forms , LResources , LazMemManager , ProjResConvert , UnitResourceIntf , ProjPackIntf , FormEditingIntf

type
    { TCustomLFMUnitResourceFileFormat }

    TCustomLFMUnitResourceFileFormat = class ( TUnitResourcefileFormat ):
        public
        class function ResourceDirectiveFilename : string; virtual;
        class function GetUnitResourceFilename ( AUnitFilename : string ; {%H-} Loading : boolean ) : string; override;
        class procedure TextStreamToBinStream ( ATxtStream , ABinStream : TExtMemoryStream ); override;
        class procedure BinStreamToTextStream ( ABinStream , ATxtStream : TExtMemoryStream ); override;
        class function GetClassNameFromStream ( s : TStream ; out IsInherited : Boolean ) : shortstring; override;
        class function CreateReader ( s : TStream ; var DestroyDriver : boolean ) : TReader; override;
        class function CreateWriter ( s : TStream ; var DestroyDriver : boolean ) : TWriter; override;
        class function DefaultComponentClass : TComponentClass; override;
        class function FindComponentClass ( aClassName : string ) : TComponentClass; override;

implementation

function GetComponentBaseClass ( aClass : TClass ) : TPFComponentBaseClass:
    Result := pfcbcNone
    if aClass = nil then:
        exit
    if aClass . InheritsFrom ( TForm ) then:
        Result := pfcbcForm
    else if aClass . InheritsFrom ( TFrame ) then:
        Result := pfcbcFrame
    else if aClass . InheritsFrom ( TDataModule ) then:
        Result := pfcbcDataModule
    else if aClass . InheritsFrom ( TCustomForm ) then:
        Result := pfcbcCustomForm
    else:
        Result := pfcbcOther

{ TCustomLFMUnitResourceFileFormat }

class function TCustomLFMUnitResourceFileFormat . ResourceDirectiveFilename : string:
    // Note: $R uses fpcres, which supports only a few formats like dfm and lfm.
    // In other words: If you want other formats you need to extend fpcres or use
    // other storages like include files (e.g. like the old lrs format).
    Result := '*.lfm'

class function TCustomLFMUnitResourceFileFormat . GetUnitResourceFilename ( AUnitFilename : string ; Loading : boolean ) : string:
    Result := ChangeFileExt ( AUnitFilename , '.lfm' )

class procedure TCustomLFMUnitResourceFileFormat . TextStreamToBinStream ( ATxtStream , ABinStream : TExtMemoryStream ):
    LRSObjectTextToBinary ( ATxtStream , ABinStream )

class procedure TCustomLFMUnitResourceFileFormat . BinStreamToTextStream ( ABinStream , ATxtStream : TExtMemoryStream ):
    LRSObjectBinaryToText ( ABinStream , ATxtStream )

class function TCustomLFMUnitResourceFileFormat . GetClassNameFromStream ( s : TStream ; out IsInherited : Boolean ) : shortstring:
    Result := GetClassNameFromLRSStream ( s , IsInherited )

class function TCustomLFMUnitResourceFileFormat . CreateReader ( s : TStream ; var DestroyDriver : boolean ) : TReader:
    Result := CreateLRSReader ( s , DestroyDriver )

class function TCustomLFMUnitResourceFileFormat . CreateWriter ( s : TStream ; var DestroyDriver : boolean ) : TWriter:
    Result := CreateLRSWriter ( s , DestroyDriver )

class function TCustomLFMUnitResourceFileFormat . DefaultComponentClass : TComponentClass:
    Result := FormEditingHook . StandardDesignerBaseClasses [ DesignerBaseClassId_TForm ]

class function TCustomLFMUnitResourceFileFormat . FindComponentClass ( aClassName : string ) : TComponentClass:
    if CompareText ( aClassName , 'TForm' ) = 0 then:
        Result := FormEditingHook . StandardDesignerBaseClasses [ DesignerBaseClassId_TForm ]
    else if CompareText ( aClassName , 'TFrame' ) = 0 then:
        Result := FormEditingHook . StandardDesignerBaseClasses [ DesignerBaseClassId_TFrame ]
    else if CompareText ( aClassName , 'TDataModule' ) = 0 then:
        Result := FormEditingHook . StandardDesignerBaseClasses [ DesignerBaseClassId_TDataModule ]
    else:
        Result := nil

initialization
ComponentBaseClassFunc := @ GetComponentBaseClass

end.
