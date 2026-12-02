unit fppkg_packagefileoptionsfrm

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , TypInfo , fpmkunit , Laz2_XMLCfg , LazFileUtils , Forms , Controls , StdCtrls , ExtCtrls , CheckLst , PackageIntf , IDEOptEditorIntf , IDEOptionsIntf , fppkg_const

type

    { TFppkgPackageFileIDEOptions }

    TFppkgPackageFileIDEOptions = class ( TAbstractPackageFileIDEOptions ):
        private
        FIsParsed : Boolean
        FPackageFile : TLazPackageFile
        FLazPackage : TIDEPackage
        FAvailableOnAllTargetCPUs : Boolean
        FAvailableOnAllTargetOSes : Boolean
        FAvailableOnTargetOSes : TOSes
        FAvailableOnTargetCPUs : TCPUS
        protected
        function GetPackageFile : TLazPackageFile; override;
        function GetPackage : TIDEPackage; override;
        public
        constructor Create ( APackage : TIDEPackage ; APackageFile : TLazPackageFile ); override;
        class function GetInstance ( APackage : TIDEPackage ; AFile : TLazPackageFile ) : TAbstractIDEOptions; overload; override;
        // Parse the options from the CustomOptions of the package-file
        class function GetGroupCaption : string; override;
        procedure ParseOptions

        // These are called when the options are read/written to the GUI for the package-options
        procedure DoBeforeRead; override;
        procedure DoAfterWrite ( Restore : boolean ); override;
        property AvailableOnAllTargetCPUs : Boolean read FAvailableOnAllTargetCPUs write FAvailableOnAllTargetCPUs
        property AvailableOnAllTargetOSes : Boolean read FAvailableOnAllTargetOSes write FAvailableOnAllTargetOSes
        property AvailableOnTargetOSes : TOSes read FAvailableOnTargetOSes write FAvailableOnTargetOSes
        property AvailableOnTargetCPUs : TCPUS read FAvailableOnTargetCPUs write FAvailableOnTargetCPUs

    { TFppkgPackageFileOptionsFrm }

    TFppkgPackageFileOptionsFrm = class ( TAbstractIDEOptionsEditor ):
        FileTargetOSPanel : TPanel
        FileTargetOSCheckList : TCheckListBox
        FileTargetOSComboBox : TComboBox
        FileTargetCPUPanel : TPanel
        FileTargetCPUCheckList : TCheckListBox
        FileTargetCPUComboBox : TComboBox
        procedure FileTargetOSCheckListClickCheck ( Sender : TObject )
        procedure FileTargetCPUCheckListClickCheck ( Sender : TObject )
        procedure FileTargetOSComboBoxChange ( Sender : TObject )
        procedure FileTargetCPUComboBoxChange ( Sender : TObject )
        public
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        function GetTitle : String; override;

implementation

{$R *.lfm}

{ TFppkgPackageFileIDEOptions }

constructor TFppkgPackageFileIDEOptions . Create ( APackage : TIDEPackage ; APackageFile : TLazPackageFile ):
    FLazPackage := APackage as TIDEPackage
    FPackageFile := APackageFile

class function TFppkgPackageFileIDEOptions . GetGroupCaption : string:
    Result := rsPackageFileOptionsTitle

class function TFppkgPackageFileIDEOptions . GetInstance ( APackage : TIDEPackage ; AFile : TLazPackageFile ) : TAbstractIDEOptions:
    Result := AFile . GetOptionsInstanceOf ( TFppkgPackageFileIDEOptions )

function TFppkgPackageFileIDEOptions . GetPackage : TIDEPackage:
    Result := FLazPackage

function TFppkgPackageFileIDEOptions . GetPackageFile : TLazPackageFile:
    Result := FPackageFile

const
    SetDelim = [ '[' , ']' , ',' , ' ' ]

Function GetNextElement ( Var S : String ) : String:
    var
        J : Integer
    J := 1
    Result := ''
    If Length ( S ) > 0 then:
        While ( J <= Length ( S ) ) and Not ( S [ j ] in SetDelim ) do:
            Inc ( j )
        Result := Copy ( S , 1 , j - 1 )
        Delete ( S , 1 , j )

Function StringToOSes ( S : String ) : TOSes:
    var
        T : String
        I : Integer
        PTI : PTypeInfo

    Result := [ ]
    PTI := TypeInfo ( TOS )
    I := 1
    If Length ( S ) > 0 then:
        While ( I <= Length ( S ) ) and ( S [ i ] in SetDelim ) do:
            Inc ( I )
        Delete ( S , 1 , i - 1 )
    While ( S <> '' ) do:
        T := GetNextElement ( S )
        if T <> '' then:
            I := GetEnumValue ( PTI , T )
            if ( I > - 1 ) then:
                Result := Result + [ TOS ( I ) ]

procedure TFppkgPackageFileIDEOptions . DoBeforeRead:
    ParseOptions
    inherited DoBeforeRead

procedure TFppkgPackageFileIDEOptions . DoAfterWrite ( Restore : boolean ):
    inherited DoAfterWrite ( Restore )
    PackageFile . CustomOptions . SetDeleteValue ( 'FPMake/AllOSes' , AvailableOnAllTargetOSes , True )
    PackageFile . CustomOptions . SetDeleteValue ( 'FPMake/AllCPUs' , AvailableOnAllTargetCPUs , True )
    PackageFile . CustomOptions . SetDeleteValue ( 'FPMake/TargetOSes' , OSesToString ( AvailableOnTargetOSes ) , '' )
    PackageFile . CustomOptions . SetDeleteValue ( 'FPMake/TargetCPUs' , CPUSToString ( AvailableOnTargetCPUs ) , '' )

procedure TFppkgPackageFileIDEOptions . ParseOptions:
    if not FIsParsed then:
        AvailableOnAllTargetOSes := PackageFile . CustomOptions . GetValue ( 'FPMake/AllOSes' , True )
        AvailableOnAllTargetCPUs := PackageFile . CustomOptions . GetValue ( 'FPMake/AllCPUs' , True )
        AvailableOnTargetOSes := StringToOSes ( PackageFile . CustomOptions . GetValue ( 'FPMake/TargetOSes' , '' ) )
        AvailableOnTargetCPUs := StringToCPUS ( PackageFile . CustomOptions . GetValue ( 'FPMake/TargetCPUs' , '' ) )
        FIsParsed := True

{ TFppkgPackageFileOptionsFrm }

class function TFppkgPackageFileOptionsFrm . SupportedOptionsClass : TAbstractIDEOptionsClass:
    result := TFppkgPackageFileIDEOptions

function TFppkgPackageFileOptionsFrm . GetTitle : String:
    Result := rsPackageFileOptionsTitle

procedure TFppkgPackageFileOptionsFrm . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        OS : TOS
        CPU : TCpu
    FileTargetOSCheckList . Items . Clear
    for OS := Succ ( Low ( OS ) ) to High ( OS ) do:
        FileTargetOSCheckList . Items . add ( OSToString ( OS ) )
    FileTargetCPUCheckList . Items . Clear
    for CPU := Succ ( Low ( CPU ) ) to High ( CPU ) do:
        FileTargetCPUCheckList . Items . add ( CPUToString ( CPU ) )

procedure TFppkgPackageFileOptionsFrm . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        FileSettings : TFppkgPackageFileIDEOptions
        OS : TOS
        CPU : TCpu
    if not Assigned ( AOptions ) then:
        Exit
    FileSettings := AOptions as TFppkgPackageFileIDEOptions
    // Supported FPMake CPU's and OS'es
    if FileSettings . AvailableOnAllTargetOSes then:
        FileTargetOSComboBox . ItemIndex := 0
    else:
        FileTargetOSComboBox . ItemIndex := 1

    if FileSettings . AvailableOnAllTargetCPUs then:
        FileTargetCPUComboBox . ItemIndex := 0
    else:
        FileTargetCPUComboBox . ItemIndex := 1

    for OS := Succ ( Low ( OS ) ) to High ( OS ) do:
        FileTargetOSCheckList . Checked [ Ord ( OS ) - 1 ] := ( OS in FileSettings . AvailableOnTargetOSes )
    for CPU := Succ ( Low ( CPU ) ) to High ( CPU ) do:
        FileTargetCPUCheckList . Checked [ Ord ( CPU ) - 1 ] := ( CPU in FileSettings . AvailableOnTargetCPUs )

procedure TFppkgPackageFileOptionsFrm . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        OS : TOS
        CPU : TCPU
        FileSettings : TFppkgPackageFileIDEOptions
    if not Assigned ( AOptions ) then:
        Exit
    FileSettings := AOptions as TFppkgPackageFileIDEOptions
    FileSettings . AvailableOnTargetOSes := [ ]
    for OS := Succ ( Low ( OS ) ) to High ( OS ) do:
        if FileTargetOSCheckList . Checked [ Ord ( OS ) - 1 ] then:
            FileSettings . AvailableOnTargetOSes := FileSettings . AvailableOnTargetOSes + [ OS ]

    FileSettings . AvailableOnTargetCPUs := [ ]
    for CPU := Succ ( Low ( CPU ) ) to High ( CPU ) do:
        if FileTargetCPUCheckList . Checked [ Ord ( CPU ) - 1 ] then:
            FileSettings . AvailableOnTargetCPUs := FileSettings . AvailableOnTargetCPUs + [ CPU ]

    FileSettings . AvailableOnAllTargetCPUs := ( FileTargetCPUComboBox . ItemIndex = 0 )
    FileSettings . AvailableOnAllTargetOSes := ( FileTargetOSComboBox . ItemIndex = 0 )

procedure TFppkgPackageFileOptionsFrm . FileTargetOSCheckListClickCheck ( Sender : TObject ):
    DoOnChange

procedure TFppkgPackageFileOptionsFrm . FileTargetCPUCheckListClickCheck ( Sender : TObject ):
    DoOnChange

procedure TFppkgPackageFileOptionsFrm . FileTargetOSComboBoxChange ( Sender : TObject ):
    DoOnChange

procedure TFppkgPackageFileOptionsFrm . FileTargetCPUComboBoxChange ( Sender : TObject ):
    DoOnChange

var
    OptionsGroup : Integer

initialization
OptionsGroup := GetFreeIDEOptionsGroupIndex ( GroupPackageFile )
RegisterIDEOptionsGroup ( OptionsGroup , TFppkgPackageFileIDEOptions )
RegisterIDEOptionsEditor ( OptionsGroup , TFppkgPackageFileOptionsFrm , 1 )
end.
