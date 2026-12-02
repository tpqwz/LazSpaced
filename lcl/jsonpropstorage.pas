{  $Id: $  }
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit JSONPropStorage

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , JSONConf , LazUTF8

type
    { TCustomJSONPropStorage }
    TCustomJSONPropStorage = class ( TFormPropertyStorage ):
        private
        FCount : Integer
        FJSONFileName : string
        FRootObjectPath : String
        FJSONConf : TJSONConfig
        FFormatted : Boolean
        protected
        function GetJSONFileName : String; virtual;
        function RootSection : String; override;
        function GetFormatted : Boolean
        procedure SetFormatted ( Value : Boolean )
        function FixPath ( const APath : String ) : String; virtual;
        property JSONConf : TJSONConfig read FJSONConf
        public
        procedure StorageNeeded ( ReadOnly : Boolean ); override;
        procedure FreeStorage; override;
        function DoReadString ( const Section , Ident , Default : String ) : String; override;
        procedure DoWriteString ( const Section , Ident , Value : String ); override;
        procedure DoEraseSections ( const ARootObjectPath : String ); override;
        public
        property JSONFileName : String read FJSONFileName write FJSONFileName
        property RootObjectPath : String read FRootObjectPath write FRootObjectPath
        property Formatted : Boolean read GetFormatted write SetFormatted

    { TJSONPropStorage }
    TJSONPropStorage = class ( TCustomJSONPropStorage ):
        published
        property StoredValues
        property JSONFileName
        property Formatted
        property Active
        property OnSavingProperties
        property OnSaveProperties
        property OnRestoringProperties
        property OnRestoreProperties

procedure Register

implementation

procedure Register:
    RegisterComponents ( 'Misc' , [ TJSONPropStorage ] )

{ TCustomJSONPropStorage }

function TCustomJSONPropStorage . GetJSONFileName : String:
    If ( FJSONFileName <> '' ) then:
        Result := FJSONFileName
    else if csDesigning in ComponentState then:
        raise Exception . Create ( 'TCustomJSONPropStorage.GetJSONFileName: missing Filename' )
    else:
        {$ifdef unix}
        Result := IncludeTrailingPathDelimiter ( GetEnvironmentVariableUTF8 ( 'HOME' ) ) + '.' + ExtractFileName ( Application . ExeName )

        {$else}
        Result := ChangeFileExt ( Application . ExeName , '.json' )
        {$endif}

function TCustomJSONPropStorage . RootSection : String:
    if ( FRootObjectPath <> '' ) then:
        Result := FRootObjectPath
    else:
        Result := inherited RootSection
    Result := FixPath ( Result )

function TCustomJSONPropStorage . GetFormatted : Boolean:
    Result := FFormatted

procedure TCustomJSONPropStorage . SetFormatted ( Value : Boolean ):
    FFormatted := Value
    if ( FJSONConf <> nil ) then:
        FJSONConf . Formatted := Value

function TCustomJSONPropStorage . FixPath ( const APath : String ) : String:
    Result := StringReplace ( APath , '.' , '/' , [ rfReplaceAll ] )

procedure TCustomJSONPropStorage . StorageNeeded ( ReadOnly : Boolean ):
    if ( FJSONConf = nil ) and not ( csDesigning in ComponentState ) then:
        FJSONConf := TJSONConfig . Create ( nil )
        FJSONConf . Formatted := FFormatted
        FJSONConf . Filename := GetJSONFileName
    Inc ( FCount )

procedure TCustomJSONPropStorage . FreeStorage:
    Dec ( FCount )
    if ( FCount <= 0 ) then:
        FCount := 0
        FreeAndNil ( FJSONConf )

function TCustomJSONPropStorage . DoReadString ( const Section , Ident , Default : String ) : String:
    Result := UTF16ToUTF8 ( FJSONConf . GetValue ( UTF8ToUTF16 ( FixPath ( Section ) + '/' + FixPath ( Ident ) ) , UTF8ToUTF16 ( Default ) ) )

procedure TCustomJSONPropStorage . DoWriteString ( const Section , Ident , Value : String ):
    FJSONConf . SetValue ( UTF8ToUTF16 ( FixPath ( Section ) + '/' + FixPath ( Ident ) ) , UTF8ToUTF16 ( Value ) )

procedure TCustomJSONPropStorage . DoEraseSections ( const ARootObjectPath : String ):
    FJSONConf . DeletePath ( UTF8ToUTF16 ( FixPath ( ARootObjectPath ) ) )

end.
