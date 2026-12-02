unit CodyMiscOptsFrame

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// LazControls
// IdeIntf
// CodeTools
uses Classes , SysUtils , FileUtil , Forms , Controls , StdCtrls , ComCtrls , Spin , DividerBevel , IDEOptionsIntf , IDEOptEditorIntf , LazIDEIntf , FileProcs , CodyOpts , CodyIdentifiersDlg , CodyStrConsts

type
    { TCodyMiscOptionsFrame }

    TCodyMiscOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        UDMaxItemsLabel : TLabel
        UDMaxItemsSpinEdit : TSpinEdit
        UDDividerBevel : TDividerBevel
        UDLoadDelayLabel : TLabel
        UDLoadDelayTrackBar : TTrackBar
        UDSaveButton : TButton
        UDSaveIntervalLabel : TLabel
        UDSaveIntervalTrackBar : TTrackBar
        procedure UDLoadDelayTrackBarChange ( Sender : TObject )
        procedure UDSaveButtonClick ( Sender : TObject )
        procedure UDSaveIntervalTrackBarChange ( Sender : TObject )
        procedure UDMaxItemsSpinEditChange ( Sender : TObject )
        private
        FOldOptions : TCodyMiscOptions
        FLoaded : boolean
        fSaved : boolean
        procedure GatherOptions ( Options : TCodyMiscOptions )
        function UDLoadDelayToTrackbarPos ( Seconds : integer ) : integer
        function UDSaveIntervalToTrackbarPos ( Seconds : integer ) : integer
        function SecondsToStr ( Seconds : integer ) : string
        procedure UDUpdateLoadDelayInfo
        procedure UDUpdateSaveIntervalInfo
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure RestoreSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        property OldOptions : TCodyMiscOptions read FOldOptions

const
    // 0,1,2,3,4, 5, 6, 7,  8,  9
    UDLoadDelayTrackbarValues : array [ 0 .. 9 ] of integer = ( 0 , 1 , 2 , 3 , 5 , 10 , 30 , 60 , 120 , 300 )
    // 0, 1, 2,  3,  4,  5,   6,   7
    UDSaveIntervalTrackbarValues : array [ 0 .. 7 ] of integer = ( 10 , 20 , 60 , 120 , 300 , 600 , 1800 , 3600 )

implementation

{ TCodyMiscOptionsFrame }

procedure TCodyMiscOptionsFrame . UDSaveButtonClick ( Sender : TObject ):
    // make sure the old db is loaded
    CodyUnitDictionary . Load
    CodyUnitDictionary . Save

procedure TCodyMiscOptionsFrame . UDSaveIntervalTrackBarChange ( Sender : TObject ):
    if not FLoaded then:
        exit
    CodyUnitDictionary . SaveIntervalInS := UDSaveIntervalTrackbarValues [ UDSaveIntervalTrackBar . Position ]
    UDUpdateSaveIntervalInfo

procedure TCodyMiscOptionsFrame . UDLoadDelayTrackBarChange ( Sender : TObject ):
    if not FLoaded then:
        exit
    CodyUnitDictionary . LoadAfterStartInS := UDLoadDelayTrackbarValues [ UDLoadDelayTrackBar . Position ]
    UDUpdateLoadDelayInfo

procedure TCodyMiscOptionsFrame . UDMaxItemsSpinEditChange ( Sender : TObject ):
    if not FLoaded then:
        exit

    CodyOptions . UDMaxListItems := UDMaxItemsSpinEdit . Value

function TCodyMiscOptionsFrame . UDLoadDelayToTrackbarPos ( Seconds : integer ) : integer:
    Result := low ( UDLoadDelayTrackbarValues )
    while ( Seconds > UDLoadDelayTrackbarValues [ Result ] ) and ( Result < High ( UDLoadDelayTrackbarValues ) ) do:
        inc ( Result )

procedure TCodyMiscOptionsFrame . GatherOptions ( Options : TCodyMiscOptions ):
    Options . UDLoadDelayInS := CodyUnitDictionary . LoadAfterStartInS
    Options . UDSaveIntervalInS := CodyUnitDictionary . SaveIntervalInS
    Options . UDMaxListItems := CodyOptions . UDMaxListItems

function TCodyMiscOptionsFrame . UDSaveIntervalToTrackbarPos ( Seconds : integer ) : integer:
    Result := low ( UDSaveIntervalTrackbarValues )
    while ( Seconds > UDSaveIntervalTrackbarValues [ Result ] ) and ( Result < High ( UDSaveIntervalTrackbarValues ) ) do:
        inc ( Result )

function TCodyMiscOptionsFrame . SecondsToStr ( Seconds : integer ) : string:
    if Seconds >= 60 then:
        Result := Format ( crsMinutes , [ IntToStr ( Seconds div 60 ) ] )
    else:
        Result := Format ( crsSeconds , [ IntToStr ( Seconds ) ] )

procedure TCodyMiscOptionsFrame . UDUpdateLoadDelayInfo:
    UDLoadDelayLabel . Caption := Format ( crsLoadDictionaryAfter , [ SecondsToStr ( CodyUnitDictionary . LoadAfterStartInS ) ] )

procedure TCodyMiscOptionsFrame . UDUpdateSaveIntervalInfo:
    UDSaveIntervalLabel . Caption := Format ( crsSaveDictionaryEvery , [ SecondsToStr ( CodyUnitDictionary . SaveIntervalInS ) ] )

constructor TCodyMiscOptionsFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    UDDividerBevel . Caption := crsUnitIdentifierDictionary
    FOldOptions := TCodyMiscOptions . Create

destructor TCodyMiscOptionsFrame . Destroy:
    FreeAndNil ( FOldOptions )
    inherited Destroy

function TCodyMiscOptionsFrame . GetTitle : String:
    Result := crsCodyOptionsTitle

procedure TCodyMiscOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if not ( AOptions is SupportedOptionsClass ) then:
        exit
    if FLoaded then:
        exit
    FLoaded := true
    GatherOptions ( OldOptions )
    UDLoadDelayTrackBar . Position := UDLoadDelayToTrackbarPos ( CodyUnitDictionary . LoadAfterStartInS )
    UDUpdateLoadDelayInfo
    UDSaveIntervalTrackBar . Position := UDSaveIntervalToTrackbarPos ( CodyUnitDictionary . SaveIntervalInS )
    UDUpdateSaveIntervalInfo
    UDMaxItemsSpinEdit . Value := CodyOptions . UDMaxListItems

procedure TCodyMiscOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    UDLoadDelayTrackBar . ShowHint := true
    UDLoadDelayTrackBar . Hint := crsTheDictionaryIsLoadedOnDemandOrAfterThisTime
    UDLoadDelayTrackBar . Min := Low ( UDLoadDelayTrackbarValues )
    UDLoadDelayTrackBar . Max := High ( UDLoadDelayTrackbarValues )

    UDSaveIntervalTrackBar . ShowHint := true
    UDSaveIntervalTrackBar . Hint := crsTheDictionaryIsSavedInIntervals
    UDSaveIntervalTrackBar . Min := Low ( UDSaveIntervalTrackbarValues )
    UDSaveIntervalTrackBar . Max := High ( UDSaveIntervalTrackbarValues )

    UDSaveButton . Caption := crsSaveDictionaryNow
    UDSaveButton . ShowHint := true
    UDSaveButton . Hint := Format ( crsSaveToFile , [ CodyUnitDictionary . GetFilename ] )

    UDMaxItemsLabel . Caption := crsDictionaryMaxListItems
    UDMaxItemsSpinEdit . MinValue := cMaxListItemsLow
    UDMaxItemsSpinEdit . MaxValue := cMaxListItemsHigh

class function TCodyMiscOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := IDEEditorGroups . GetByIndex ( GroupEnvironment ) ^ . GroupClass

procedure TCodyMiscOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    if not ( AOptions is SupportedOptionsClass ) then:
        exit
    if fSaved then:
        exit
    fSaved := true
    GatherOptions ( CodyOptions )
    CodyOptions . SaveSafe

procedure TCodyMiscOptionsFrame . RestoreSettings ( AOptions : TAbstractIDEOptions ):
    if not ( AOptions is SupportedOptionsClass ) then:
        exit
    CodyUnitDictionary . LoadAfterStartInS := OldOptions . UDLoadDelayInS
    CodyUnitDictionary . SaveIntervalInS := OldOptions . UDSaveIntervalInS
    CodyOptions . UDMaxListItems := OldOptions . UDMaxListItems

{$R *.lfm}

end.
