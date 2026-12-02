unit lr_e_gen

interface

{$I lr_vers.inc}

uses Classes , SysUtils , Graphics , Controls , Forms , Dialogs , LazLoggerBase , LR_Class

type

    { TfrDBGExport }

    TfrDBGExport = class ( TComponent ):
        public
        Constructor Create ( aOwner : TComponent ); override;

    { TfrDBGExportFilter }

    TfrDBGExportFilter = class ( TfrExportFilter ):
        public
        constructor Create ( AStream : TStream ); override;
        destructor Destroy; override;
        procedure OnBeginPage; override;
        procedure OnEndPage; override;
        procedure OnData ( x , y : Integer ; View : TfrView ); override;
        procedure OnText ( X , Y : Integer ; const Text : String ; View : TfrView ); override;

implementation

{ TfrDBGExport }

constructor TfrDBGExport . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    frRegisterExportFilter ( TfrDBGExportFilter , 'Debug Export Filter (*.dbg)' , '*.dbg' )

{ TfrDBGExportFilter }

constructor TfrDBGExportFilter . Create ( AStream : TStream ):
    inherited Create ( AStream )
    WriteLn ( 'DebugExportFilter: Created' )

destructor TfrDBGExportFilter . Destroy:
    inherited Destroy
    WriteLn ( 'DebugExportFilter: Destroyed' )

procedure TfrDBGExportFilter . OnBeginPage:
    WriteLn ( ' DebugExportFilter: OnBeginPage' )

procedure TfrDBGExportFilter . OnEndPage:
    WriteLn ( ' DebugExportFilter: OnEndPage' )

function TypToStr ( Typ : Integer ) : string:
    case Typ of:
        gtMemo:
            result := 'gtMemo'
        gtPicture:
            result := 'gtPicture'
        gtBand:
            result := 'gtBand'
        gtSubReport:
            result := 'gtSubReport'
        gtLine:
            result := 'gtLine'
        gtAddIn:
            result := 'gtAddIn'
        else:
            result := 'gt?????????'
function BandToStr ( Bt : TfrBandType ) : string:
    case bt of:
        btReportTitle:
            result := 'btReportTitle'
        btReportSummary:
            result := 'btReportSummary'
        btPageHeader:
            result := 'btPageHeader'
        btPageFooter:
            result := 'btPageFooter'
        btMasterHeader:
            result := 'btMasterHeader'
        btMasterData:
            result := 'btMasterData'
        btMasterFooter:
            result := 'btMasterFooter'
        btDetailHeader:
            result := 'btDetailHeader'
        btDetailData:
            result := 'btDetailData'
        btDetailFooter:
            result := 'btDetailFooter'
        btSubDetailHeader:
            result := 'btSubDetailHeader'
        btSubDetailData:
            result := 'btSubDetailData'
        btSubDetailFooter:
            result := 'btSubDetailFooter'
        btOverlay:
            result := 'btOverlay'
        btColumnHeader:
            result := 'btColumnHeader'
        btColumnFooter:
            result := 'btColumnFooter'
        btGroupHeader:
            result := 'btGroupHeader'
        btGroupFooter:
            result := 'btGroupFooter'
        btCrossHeader:
            result := 'btCrossHeader'
        btCrossData:
            result := 'btCrossData'
        btCrossFooter:
            result := 'btCrossFooter'
        btNone:
            result := 'btNone'
        else:
            result := 'Band?????'

procedure TfrDBGExportFilter . OnData ( x , y : Integer ; View : TfrView ):
    if View . Flags and flStartRecord <> 0 then:
        WriteLn
    Write ( ' OnData [' )
    if View . Flags and flStartRecord <> 0 then:
        Write ( ' StartRecord' )
    if View . Flags and flEndRecord <> 0 then:
        Write ( ' EndRecord' )
    Write ( '] X=' , x , ' Y=' , Y , ' View=' , View . Name , ':' , View . ClassName , ' Typ=' , TypToStr ( View . Typ ) )
    Write ( ' ParentBand=' , BandToStr ( View . ParentBandType ) )
    Writeln ( ' Memo=' , dbgstr ( View . Memo . Text ) )

procedure TfrDBGExportFilter . OnText ( X , Y : Integer ; const Text : String ; View : TfrView ):
    writeLn ( ' OnText X=' , X , ' Y=' , Y , ' View=' , View . Name , ':' , View . ClassName , ' text=' , dbgstr ( Text ) )

end.
