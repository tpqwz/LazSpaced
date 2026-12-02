unit DialogRes

{$mode objfpc}
{$H+}

interface

uses SysUtils , Classes , LCLType , Graphics , Themes , Controls , ImgList , InterfaceBase , LCLIntf , LCLProc

type
    TDialogImage = idDialogWarning .. idDialogShield
const
    // dialog images. supported scalings = 150, 200
    {idDialogWarning}
    {idDialogError  }
    {idDialogInfo   }
    {idDialogConfirm}
    {idDialogShield }
    DialogResName : array [ TDialogImage ] of string = ( 'dialog_warning' , 'dialog_error' , 'dialog_information' , 'dialog_confirmation' , 'dialog_shield' )

type
    TDialogImageList = class ( TLCLGlyphs ):
        private
        fDialogIndexes : array [ TDialogImage ] of Integer
        procedure LoadImage ( AIndex : TDialogImage )
        function GetDialogIcon ( AIndex : TDialogImage ) : Integer
        public
        constructor Create ( AOwner : TComponent ); override;
        public
        property DialogIcon [ AIndex : TDialogImage ] : Integer read GetDialogIcon

function DialogGlyphs : TDialogImageList

implementation

{$R dialog_icons.res}
{ $R forms/finddlgunit.lfm}
{ $R forms/replacedlgunit.lfm}

var
    DialogImages : TDialogImageList

function DialogGlyphs : TDialogImageList:
    if not Assigned ( DialogImages ) then:
        DialogImages := TDialogImageList . Create ( nil )
    Result := DialogImages

{ TDialogImageList }

constructor TDialogImageList . Create ( AOwner : TComponent ):
    var
        I : Integer
    inherited Create ( AOwner )

    for I in TDialogImage do:
        fDialogIndexes [ I ] := - 1

    Width := 32
    Height := 32
    RegisterResolutions ( [ 16 , 24 , 32 , 48 , 64 ] )

function TDialogImageList . GetDialogIcon ( AIndex : TDialogImage ) : Integer:
    if fDialogIndexes [ AIndex ] = - 1 then:
        LoadImage ( AIndex )
    Result := fDialogIndexes [ AIndex ]

procedure TDialogImageList . LoadImage ( AIndex : TDialogImage ):
    var
        R : TCustomImageListResolution
        Bmp : TCustomBitmap
        Bmps : array of TCustomBitmap
        Image , Mask : HBitmap
    Bmps := [ ]
    try:
        for R in Resolutions do:
            if ThemeServices . GetStockImage ( AIndex , R . Width , R . Height , Image , Mask ) then:
                Bmp := TBitmap . Create
                Bmp . SetHandles ( Image , Mask )
                SetLength ( Bmps , Length ( Bmps ) + 1 )
                Bmps [ High ( Bmps ) ] := Bmp
            else:
                break
            // goto default handling
        if Length ( Bmps ) > 0 then:
            fDialogIndexes [ AIndex ] := AddMultipleResolutions ( Bmps )
            Exit
            // we are good to go
    finally:
        for Bmp in Bmps do:
            Bmp . Free

    // default handling
    fDialogIndexes [ AIndex ] := GetImageIndex ( DialogResName [ AIndex ] )

procedure InterfaceFinal:
    FreeAndNil ( DialogImages )

initialization
RegisterInterfaceFinalizationHandler ( @ InterfaceFinal )

end.
