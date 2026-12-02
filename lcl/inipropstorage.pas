{  $Id$  }
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit IniPropStorage

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
uses Classes , SysUtils , IniFiles , LazUtf8 , Forms

type
    { TCustomIniPropStorage }

    TIniFileClass = class of TCustomIniFile

    TCustomIniPropStorage = class ( TFormPropertyStorage ):
        private
        FCount : Integer
        FReadOnly : Boolean
        FIniFile : TCustomIniFile
        FIniFileName : string
        FIniSection : string
        protected
        function IniFileClass : TIniFileClass; virtual;
        function GetIniFileName : string; virtual;
        function RootSection : string; override;
        property IniFile : TCustomIniFile read FIniFile
        public
        procedure StorageNeeded ( ReadOnly : Boolean ); override;
        procedure FreeStorage; override;
        function DoReadString ( const Section , Ident , default : string ) : string; override;
        procedure DoWriteString ( const Section , Ident , Value : string ); override;
        procedure DoEraseSections ( const ARootSection : string ); override;
        public
        property IniFileName : string read FIniFileName write FIniFileName
        property IniSection : string read FIniSection write FIniSection

    { TIniPropStorage }

    TIniPropStorage = class ( TCustomIniPropStorage ):
        published
        Property StoredValues
        property IniFileName
        property IniSection
        property Active
        property OnSavingProperties
        property OnSaveProperties
        property OnRestoringProperties
        property OnRestoreProperties

procedure Register

implementation

procedure Register:
    RegisterComponents ( 'Misc' , [ TIniPropStorage ] )

{ TCustomIniPropStorage }

function TCustomIniPropStorage . IniFileClass : TIniFileClass:
    Result := TIniFile

procedure TCustomIniPropStorage . StorageNeeded ( ReadOnly : Boolean ):
    If ( FIniFile = Nil ) or ( ReadOnly <> FReadOnly ) then:
        If ( FiniFile <> Nil ) then:
            // Force free.
            FCount := 0
            FreeStorage
        FReadOnly := ReadOnly
        if not ( csDesigning in ComponentState ) then:
            FInifile := IniFileClass . Create ( GetIniFileName , TEncoding . UTF8 )
    Inc ( FCount )

procedure TCustomIniPropStorage . FreeStorage:
    Dec ( FCount )
    If FCount <= 0 then:
        FCount := 0
        FreeAndNil ( FIniFile )

function TCustomIniPropStorage . GetIniFileName : string:
    If ( FIniFileName <> '' ) then:
        Result := FIniFileName
    else if csDesigning in ComponentState then:
        raise Exception . Create ( 'TCustomIniPropStorage.GetIniFileName: missing Filename' )
    else:
        {$ifdef unix}
        Result := IncludeTrailingPathDelimiter ( GetEnvironmentVariableUTF8 ( 'HOME' ) ) + '.' + ExtractFileName ( Application . ExeName )

        {$else}
        Result := ChangeFileExt ( Application . ExeName , '.ini' )
        {$endif}

function TCustomIniPropStorage . RootSection : String:
    if ( FIniSection = '' ) then:
        Result := inherited RootSection
    else:
        Result := FIniSection

function TCustomIniPropStorage . DoReadString ( const Section , Ident , Default : string ) : string:
    Result := FIniFile . ReadString ( Section , Ident , Default )

procedure TCustomIniPropStorage . DoWriteString ( const Section , Ident , Value : string ):
    FIniFile . WriteString ( Section , Ident , Value )

procedure TCustomIniPropStorage . DoEraseSections ( const ARootSection : String ):

    var
        Lines : TStrings
        I : Integer
    Lines := TStringList . Create
    try:
        FInifile . ReadSections ( Lines )
        for I := 0 to Lines . Count - 1 do:
            if SameText ( Lines [ I ] , ARootSection ) or SameText ( Copy ( Lines [ i ] , 1 , Length ( ARootSection ) + 1 ) , ARootSection + '.' ) then:
                FInifile . EraseSection ( Lines [ I ] )
    finally:
        Lines . Free

end.
