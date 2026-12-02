{
 /***************************************************************************
                                Printers.pas
                                ------------
                            Basic Printer object
                               
 ****************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Olivier Guilbaud
}
unit Printers

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
uses {$IF FPC_FULLVERSION >= 30300} System . UITypes , {$ENDIF} Classes , SysUtils , LazLoggerBase , LazUTF8 , LCLProc , Graphics

type
    {$IF FPC_FULLVERSION >= 30300}
    TPrinterOrientation = System . UITypes . TPrinterOrientation
    TPrinterCapability = System . UITypes . TPrinterCapability
    TPrinterCapabilities = System . UITypes . TPrinterCapabilities
    {$ELSE}
    TPrinterOrientation = ( poPortrait , poLandscape , poReverseLandscape , poReversePortrait )
    TPrinterCapability = ( pcCopies , pcOrientation , pcCollation )
    TPrinterCapabilities = Set of TPrinterCapability
    {$ENDIF}
    TPrinterState = ( psNoDefine , psReady , psPrinting , psStopped )
    TPrinterType = ( ptLocal , ptNetWork )

    {$IF FPC_FULLVERSION >= 30300}
const
    poPortrait = System . UITypes . poPortrait
    poLandscape = System . UITypes . poLandscape
    poReverseLandscape = System . UITypes . poReverseLandscape
    poReversePortrait = System . UITypes . poReversePortrait

    pcCopies = System . UITypes . pcCopies
    pcOrientation = System . UITypes . pcOrientation
    pcCollation = System . UITypes . pcCollation
    {$ENDIF}

type
    TPrinter = Class
    EPrinter = class ( Exception )

    {
   This object it's a base class for TCanvas for TPrinter Object.
   Few properties it's replicate for can create an TPrinterCavas not
   associated with TPrinter or override few values.
   
   BeginDoc,NewPage and EndDoc it's called in Printer.BeginDoc ...

   PaperWidth:  physical width of paper
   PaperHeight: Physical height of paper
   PageWidth:   Printable width on page
   PageHeight:  Printable height of paper
  }

    { TPrinterCanvas }

    TPrinterCanvas = class ( TCanvas ):
        private
        fPrinter : TPrinter
        fTitle : String
        fPageNum : Integer
        fTopMargin : Integer
        fLeftMargin : Integer
        fBottomMargin : Integer
        fRightMargin : Integer
        fPaperWidth : Integer
        fPaperHeight : Integer
        fOrientation : TPrinterOrientation
        fXDPI , fYDPI : Integer

        function GetOrientation : TPrinterOrientation
        function GetPageHeight : Integer
        function GetPageWidth : Integer
        function GetPaperHeight : Integer
        function GetPaperWidth : Integer
        function GetTitle : string
        function GetXDPI : Integer
        function GetYDPI : Integer
        procedure SetOrientation ( const AValue : TPrinterOrientation )
        procedure SetPaperHeight ( const AValue : Integer )
        procedure SetPaperWidth ( const AValue : Integer )
        procedure SetTitle ( const AValue : string )
        function HasDefaultMargins : boolean
        procedure SetXDPI ( const AValue : Integer )
        procedure SetYDPI ( const AValue : Integer )
        protected
        function GetLeftMargin : Integer
        function GetTopMargin : Integer
        function GetBottomMargin : Integer
        function GetRightMargin : Integer
        public
        constructor Create ( APrinter : TPrinter ); virtual;
        procedure BeginDoc; virtual;
        procedure NewPage; virtual;
        procedure BeginPage; virtual;
        procedure EndPage; virtual;
        procedure EndDoc; virtual;
        procedure Changing; override;
        property Printer : TPrinter read fPrinter

        property Title : string read GetTitle write SetTitle
        property PageHeight : Integer read GetPageHeight
        property PageWidth : Integer read GetPageWidth
        property PaperWidth : Integer read GetPaperWidth write SetPaperWidth
        property PaperHeight : Integer read GetPaperHeight write SetPaperHeight
        property PageNumber : Integer read fPageNum
        property TopMargin : Integer read GetTopMargin write FTopMargin
        property LeftMargin : Integer read GetLeftMargin write FLeftMargin
        property BottomMargin : Integer read GetBottomMargin write FBottomMargin
        property RightMargin : Integer read GetRightMargin write FRightMargin
        property Orientation : TPrinterOrientation read GetOrientation Write SetOrientation
        property XDPI : Integer read GetXDPI write SetXDPI
        property YDPI : Integer read GetYDPI write SetYDPI

    TPrinterCanvasRef = Class of TPrinterCanvas

    { TFilePrinterCanvas }

    TFilePrinterCanvas = class ( TPrinterCanvas ):
        protected
        FOutputFileName : string
        public
        property OutputFileName : string read FOutputFileName write FOutputFileName

    TFilePrinterCanvasClass = class of TFilePrinterCanvas

    TPaperRect = Record:
        PhysicalRect : TRect
        WorkRect : TRect

    TPaperItem = record:
        PaperName : string [ 40 ]
        PaperRect : TPaperRect

    TCustomPaperItem = record:
        PaperSet : boolean
        Item : TPaperItem

    { TPaperSize }

    TPaperSize = Class ( TObject ):
        private
        //The width and length are in points;
        //there are 72 points per inch.

        fOwnedPrinter : TPrinter
        fSupportedPapers : TStringList
        //List of Paper supported by the current printer
        fLastPrinterIndex : Integer
        //Last index of printer used

        function GetDefaultPaperName : string
        function GetPhysPaperHeight : Integer
        function GetPaperName : string
        function GetPaperRect : TPaperRect
        function GetPhysPaperWidth : Integer
        function GetSupportedPapers : TStrings
        procedure SetPaperName ( const AName : string )
        function PaperRectOfName ( const AName : string ) : TPaperRect
        procedure CheckSupportedPapers
        private
        fInternalPapers : array of TPaperItem
        fDefaultPapers : boolean
        fDefaultPaperIndex : Integer
        fCustomPaper : TCustomPaperItem
        procedure CreateInternalPapers
        procedure FillDefaultPapers
        function GetDefaultPaperRect ( const AName : string ; var APaperRect : TPaperRect ) : Integer
        function IndexOfDefaultPaper ( const AName : string ) : Integer
        procedure SetPaperRect ( AValue : TPaperRect )
        public
        constructor Create ( aOwner : TPrinter ); overload;
        destructor Destroy; override;
        property DefaultPapers : boolean read fDefaultPapers
        property Width : Integer read GetPhysPaperWidth
        property Height : Integer read GetPhysPaperHeight
        property PaperName : string read GetPaperName write SetPaperName
        property DefaultPaperName : string read GetDefaultPaperName

        property PaperRect : TPaperRect read GetPaperRect write SetPaperRect
        property SupportedPapers : TStrings read GetSupportedPapers

        property PaperRectOf [ aName : string ] : TPaperRect read PaperRectOfName

    //Printing
    //Abort  process
    //Printer object is being destroyed
    //fPrinters list is valid
    //Printer is in raw mode
    TPrinterFlags = set of ( pfPrinting , pfAborted , pfDestroying , pfPrintersValid , pfRawMode )

    { TPrinter }

    TPrinter = class ( TObject ):
        private
        fCanvas : TCanvas
        //Active canvas object
        FFileName : string
        //Filename for output file
        fFonts : TStrings
        //Accepted font by printer
        fPageNumber : Integer
        //Current page number
        fPrinters : TStrings
        //Printers names list
        fPrinterIndex : Integer
        //selected printer index
        fTitle : string
        //Title of current document
        //fCapabilities: TPrinterCapabilities;
        fPaperSize : TPaperSize
        fCanvasClass : TPrinterCanvasRef
        fBins : TStrings
        fFlags : TPrinterFlags

        function GetAborted : Boolean
        function GetCanvas : TCanvas
        procedure CheckPrinting ( Value : Boolean )
        function GetCanvasClass : TPrinterCanvasRef
        function GetCopies : Integer
        function GetFonts : TStrings
        function GetOrientation : TPrinterOrientation
        function GetPageHeight : Integer
        function GetPageWidth : Integer
        function GetPaperSize : TPaperSize
        Function GetBinName : string
        function GetDefaultBinName : string
        function GetPrinterIndex : integer
        function GetPrinterName : string
        function GetPrinters : TStrings
        function GetPrinting : Boolean
        function GetRawMode : boolean
        procedure SetCanvasClass ( const AValue : TPrinterCanvasRef )
        procedure SetCopies ( AValue : Integer )
        procedure SetOrientation ( const AValue : TPrinterOrientation )
        procedure SetPrinterIndex ( AValue : integer )
        procedure SetRawMode ( const AValue : boolean )
        procedure SetBinName ( const aName : string )
        protected
        procedure SelectCurrentPrinterOrDefault

        procedure DoBeginDoc; virtual;
        procedure DoNewPage; virtual;
        procedure DoBeginPage; virtual;
        procedure DoEndPage; virtual;
        procedure DoEndDoc ( aAborted : Boolean ); virtual;
        procedure DoAbort; virtual;
        procedure DoResetPrintersList; virtual;
        procedure DoResetFontsList; virtual;
        procedure DoEnumPrinters ( Lst : TStrings ); virtual;
        procedure DoEnumFonts ( Lst : TStrings ); virtual;
        procedure DoEnumPapers ( Lst : TStrings ); virtual;
        procedure DoEnumBins ( Lst : TStrings ); virtual;
        procedure DoInitialization; virtual;
        function DoSetPrinter ( aName : string ) : Integer; virtual;
        function DoGetCopies : Integer; virtual;
        procedure DoSetCopies ( aValue : Integer ); virtual;
        function DoGetOrientation : TPrinterOrientation; virtual;
        procedure DoSetOrientation ( aValue : TPrinterOrientation ); virtual;
        function DoGetDefaultPaperName : string; virtual;
        function DoGetPaperName : string; virtual;
        procedure DoSetPaperName ( aName : string ); virtual;
        function DoGetDefaultBinName : string; virtual;
        function DoGetBinName : string; virtual;
        procedure DoSetBinName ( aName : string ); virtual;
        function DoGetPaperRect ( aName : string ; Var aPaperRc : TPaperRect ) : Integer; virtual;
        function DoSetPaperRect ( aPaperRc : TPaperRect ) : boolean; virtual;
        function DoGetPrinterState : TPrinterState; virtual;
        procedure DoDestroy; virtual;
        function GetPrinterType : TPrinterType; virtual;
        function GetCanPrint : Boolean; virtual;
        function GetCanRenderCopies : Boolean; virtual;
        function GetXDPI : Integer; virtual;
        function GetYDPI : Integer; virtual;
        function GetBins : TStrings; virtual;
        procedure CheckRawMode ( const Value : boolean ; Msg : string = '' )
        procedure RawModeChanging; virtual;
        procedure PrinterSelected; virtual;
        function DoGetDefaultCanvasClass : TPrinterCanvasRef; virtual;
        property PrinterFlags : TPrinterFlags read fFlags write fFlags
        public
        constructor Create; virtual;
        destructor Destroy; override;
        procedure Abort
        procedure BeginDoc
        procedure EndDoc
        procedure NewPage
        procedure BeginPage
        procedure EndPage
        procedure Refresh
        procedure SetPrinter ( aName : String )
        Procedure RestoreDefaultBin; virtual;
        function Write ( const Buffer ; Count : Integer ; out Written : Integer ) : Boolean; virtual;
        function Write ( const s : ansistring ) : boolean; overload;
        property PrinterIndex : integer read GetPrinterIndex write SetPrinterIndex
        property PrinterName : string read GetPrinterName
        property PaperSize : TPaperSize read GetPaperSize
        property Orientation : TPrinterOrientation read GetOrientation write SetOrientation
        property PrinterState : TPrinterState read DoGetPrinterState
        property Copies : Integer read GetCopies write SetCopies
        property Printers : TStrings read GetPrinters
        property FileName : string read FFileName write FFileName
        property Fonts : TStrings read GetFonts
        property Canvas : TCanvas read GetCanvas
        property CanvasClass : TPrinterCanvasRef read GetCanvasClass write SetCanvasClass
        property PageHeight : Integer read GetPageHeight
        property PageWidth : Integer read GetPageWidth
        property PageNumber : Integer read fPageNumber
        property Aborted : Boolean read GetAborted
        property Printing : Boolean read GetPrinting
        property Title : string read fTitle write fTitle
        property PrinterType : TPrinterType read GetPrinterType
        property CanPrint : Boolean read GetCanPrint
        property CanRenderCopies : Boolean read GetCanRenderCopies
        property XDPI : Integer read GetXDPI
        property YDPI : Integer read GetYDPI
        property RawMode : boolean read GetRawMode write SetRawMode
        property DefaultBinName : string read GetDefaultBinName
        property BinName : string read GetBinName write SetBinName
        property SupportedBins : TStrings read GetBins

    // TPrinter it's an basic object. If you override this object,
    // you must create an instance.
var
    Printer : TPrinter = nil

implementation

const
    CUSTOM_PAPER_NAME = 'LCLCustomPaper'

    { TPrinter }

constructor TPrinter . Create:
    if ClassType = TPrinter then:
        raise Exception . Create ( 'TPrinter is an abstract base class.' + ' Please use a printer implementation like the package printers4lazarus.' )
    Inherited Create
    fPrinterIndex := - 1
    //By default, use the default printer
    fCanvas := nil
    fPaperSize := nil
    fBins := nil
    fTitle := ''

destructor TPrinter . Destroy:
    Include ( fFlags , pfDestroying )
    DoDestroy
    inherited Destroy

//Abort the current document
procedure TPrinter . Abort:
    //Check if Printer print otherwise, exception
    CheckPrinting ( True )

    DoAbort

    Include ( fFlags , pfAborted )
    EndDoc

//Begin a new document
procedure TPrinter . BeginDoc:
    //Check if Printer not printing otherwise, exception
    CheckPrinting ( False )

    //If not selected printer, set default printer
    SelectCurrentPrinterOrDefault

    Include ( fFlags , pfPrinting )
    Exclude ( fFlags , pfAborted )
    fPageNumber := 1

    if not RawMode then:
        Canvas . Refresh
        TPrinterCanvas ( Canvas ) . BeginDoc
    //Call the specifique Begindoc
    DoBeginDoc

    BeginPage

    // Set font resolution
    if not RawMode then:
        Canvas . Font . PixelsPerInch := YDPI

//End the current document
procedure TPrinter . EndDoc:

    EndPage

    //Check if Printer print otherwise, exception
    CheckPrinting ( True )

    if not RawMode then:
        TPrinterCanvas ( Canvas ) . EndDoc

    DoEndDoc ( pfAborted in fFlags )

    Exclude ( fFlags , pfPrinting )
    Exclude ( fFlags , pfAborted )
    fPageNumber := 0

//Create an new page
procedure TPrinter . NewPage:
    Inc ( fPageNumber )
    if TMethod ( @ Self . DoNewPage ) . Code = Pointer ( @ TPrinter . DoNewPage ) then:
        // DoNewPage has not been overriden, use the new method
        EndPage
        BeginPage
    else:
        // Use the old method as DoNewPage has been overriden in descendat TPrinter
        CheckPrinting ( True )
        if not RawMode then:
            TPrinterCanvas ( Canvas ) . NewPage
        DoNewPage

procedure TPrinter . BeginPage:
    CheckPrinting ( True )
    if not RawMode then:
        TPrinterCanvas ( Canvas ) . BeginPage
    DoBeginPage

procedure TPrinter . EndPage:
    if not RawMode then:
        TPrinterCanvas ( Canvas ) . EndPage
    DoEndPage

//Clear Printers & Fonts list
procedure TPrinter . Refresh:
    var
        OldPrinter : string
    //Check if Printer not printing otherwise, exception
    CheckPrinting ( False )

    if FPrinterIndex >= 0 then:
        OldPrinter := fPrinters [ FPrinterIndex ]
    else:
        OldPrinter := ''

    if Assigned ( fPrinters ) then:
        DoResetPrintersList
        FreeAndNil ( fPrinters )

    if Assigned ( fFonts ) then:
        DoResetFontsList
        FreeAndNil ( fFonts )

    // need to refill printers here otherwise
    // it wont be filled on getting printers
    // due to only one initialization
    GetPrinters

    fPrinterIndex := - 1

    // try to locate old selected printer
    if OldPrinter <> '' then:
        SetPrinter ( OldPrinter )

//Set the current printer
procedure TPrinter . SetPrinter ( aName : String ):
    var
        i , oldIndex : Integer
    if aName = '*' then:
        // select default printer
        OldIndex := FPrinterIndex
        fPrinterIndex := - 1
        // avoid to remember last printer
        Refresh
        if Printers . count > 0 then:
            i := doSetprinter ( FPrinters [ 0 ] )
            // now first printer is default
            if i <> 0 then:
                // something went wrong, try to restore old printer
                if OldIndex >= 0 then:
                    FPrinterIndex := doSetPrinter ( FPrinters [ OldIndex ] )
                raise EPrinter . Create ( 'Unable to set default printer!' )
            else:
                FPrinterIndex := i
    else if ( Printers . Count > 0 ) then:
        if ( aName <> '' ) then:
            //Printer changed ?
            if fPrinters . IndexOf ( aName ) <> fPrinterIndex then:
                i := DoSetPrinter ( aName )
                if i < 0 then:
                    raise EPrinter . Create ( Format ( 'Printer "%s" doesn''t exist.' , [ aName ] ) )
                fPrinterIndex := i
    PrinterSelected

procedure TPrinter . RestoreDefaultBin:
    DoSetBinName ( DoGetDefaultBinName )

function TPrinter . Write ( const Buffer ; Count : Integer ; out Written : Integer ) : Boolean:
    result := False
    Written := 0

function TPrinter . Write ( const s : ansistring ) : boolean:
    var
        Written : integer
    Result := Write ( S [ 1 ] , Length ( S ) , Written )

//Return an Canvas object
function TPrinter . GetCanvas : TCanvas:
    Result := nil

    CheckRawMode ( False , 'Canvas not allowed in Raw Mode' )

    if not Assigned ( fCanvas ) then:
        if not Assigned ( CanvasClass ) then:
            raise Exception . Create ( 'Canvas Class not defined.' )

        fCanvas := CanvasClass . Create ( Self )

    Result := fCanvas

function TPrinter . GetAborted : Boolean:
    Result := ( pfAborted in fFlags )

//Raise error if Printer.Printing is not Value
procedure TPrinter . CheckPrinting ( Value : Boolean ):
    if Printing <> Value then:
        if Value then:
            raise EPrinter . Create ( 'Printer is not printing' )
        else:
            raise Eprinter . Create ( 'Printer is printing' )

function TPrinter . GetCanvasClass : TPrinterCanvasRef:
    if RawMode then:
        result := nil
    else if FCanvasClass = nil then:
        Result := DoGetDefaultCanvasClass
    else:
        Result := FCanvasClass

procedure TPrinter . CheckRawMode ( const Value : boolean ; Msg : string ):
    if RawMode <> Value then:
        if msg = '' then:
            if Value then:
                Msg := 'Printer is in Raw Mode'
            else:
                Msg := 'Printer is not in Raw Mode'
        raise EPrinter . Create ( msg )

procedure TPrinter . RawModeChanging:
    //

procedure TPrinter . PrinterSelected:

function TPrinter . DoGetDefaultCanvasClass : TPrinterCanvasRef:
    result := TPrinterCanvas

//Get current copies number
function TPrinter . GetCopies : Integer:
    var
        i : Integer
    Result := 1
    i := DoGetCopies
    if i > 0 then:
        Result := i

//Return & initialize the Fonts list
function TPrinter . GetFonts : TStrings:
    if not Assigned ( fFonts ) then:
        fFonts := TStringList . Create
    Result := fFonts

    //Only 1 initialization
    if fFonts . Count = 0 then:
        DoEnumFonts ( fFonts )

function TPrinter . GetOrientation : TPrinterOrientation:
    Result := DoGetOrientation

// Returns the height in points (pixels) of printable area
function TPrinter . GetPageHeight : Integer:
    Result := 0
    if ( Printers . Count > 0 ) then:
        with PaperSize . PaperRect . WorkRect do:
            Result := Bottom - Top

// Returns the width in points (pixels) of the printable area
function TPrinter . GetPageWidth : Integer:
    Result := 0
    if ( Printers . Count > 0 ) then:
        with PaperSize . PaperRect . WorkRect do:
            // PageWidth is the size in "pixels" of the printable area
            Result := Right - Left

function TPrinter . GetPaperSize : TPaperSize:
    if not Assigned ( fPaperSize ) then:
        fPaperSize := TPaperSize . Create ( self )
    Result := fPaperSize

function TPrinter . GetBinName : string:
    result := doGetBinName

function TPrinter . GetDefaultBinName : string:
    result := doGetDefaultBinName

//Return the current selected printer
function TPrinter . GetPrinterIndex : integer:
    Result := fPrinterIndex
    if ( Result < 0 ) and ( Printers . Count > 0 ) then:
        Result := 0
    //printer by default

function TPrinter . GetPrinterName : string:
    if PrinterIndex < 0 then:
        result := ''
    else:
        result := Printers [ PrinterIndex ]

//Return & initialize the printers list
function TPrinter . GetPrinters : TStrings:
    if not Assigned ( fPrinters ) then:
        fPrinters := TStringListUTF8Fast . Create
    Result := fPrinters

    //Only 1 initialization
    if [ pfPrintersValid , pfDestroying ] * fFlags = [ ] then:
        Include ( fFlags , pfPrintersValid )
        DoEnumPrinters ( fPrinters )
        if FPrinters . Count > 0 then:
            SelectCurrentPrinterOrDefault
        DoInitialization

function TPrinter . GetPrinting : Boolean:
    result := ( pfPrinting in fFlags )

function TPrinter . GetRawMode : boolean:
    result := ( pfRawMode in fFlags )

procedure TPrinter . SetCanvasClass ( const AValue : TPrinterCanvasRef ):
    FCanvasClass := AValue

//Return XDPI
function TPrinter . GetXDPI : Integer:
    Result := 1

//Return YDPI
function TPrinter . GetYDPI : Integer:
    Result := 1

function TPrinter . GetBins : TStrings:
    if fBins = nil then:
        fBins := TStringList . Create

    doEnumBins ( fBins )

    result := fBins

//Set copies number
procedure TPrinter . SetCopies ( AValue : Integer ):
    CheckPrinting ( False )
    if aValue < 1 then:
        aValue := 1
    if Printers . Count > 0 then:
        DoSetCopies ( aValue )
    else:
        raise EPrinter . Create ( 'No printers found.' )

procedure TPrinter . SetOrientation ( const AValue : TPrinterOrientation ):
    DoSetOrientation ( aValue )

//Set selected printer
procedure TPrinter . SetPrinterIndex ( AValue : integer ):
    var
        aName : String
    if fPrinterIndex = AValue then:
        exit
    CheckPrinting ( False )
    if Printers . Count > 0 then:
        if AValue = - 1 then:
            aName := '*'
        else if ( AValue >= 0 ) and ( AValue < Printers . Count ) then:
            aName := Printers . Strings [ AValue ]
        else:
            raise EPrinter . Create ( 'Printer index out of range!' )
        SetPrinter ( aName )
        DoResetFontsList
    else:
        raise EPrinter . Create ( 'No printers defined!' )

procedure TPrinter . SetRawMode ( const AValue : boolean ):
    if AValue <> RawMode then:
        CheckPrinting ( False )
        RawModeChanging
        if AValue then:
            Include ( fFlags , pfRawMode )
        else:
            Exclude ( fFlags , pfRawMode )

procedure TPrinter . SetBinName ( const aName : string ):
    CheckPrinting ( False )
    DoSetBinName ( aName )

//If not Printer selected, Select the default printer
procedure TPrinter . SelectCurrentPrinterOrDefault:
    if ( fPrinterIndex < 0 ) and ( Printers . Count > 0 ) then:
        PrinterIndex := 0

procedure TPrinter . DoBeginDoc:
    //Override this method

procedure TPrinter . DoNewPage:
    //Override this method

procedure TPrinter . DoBeginPage:
    //Override this method

procedure TPrinter . DoEndPage:
    //Override this method

procedure TPrinter . DoEndDoc ( aAborted : Boolean ):
    //Override this method

procedure TPrinter . DoAbort:
    //Override this method

procedure TPrinter . DoResetPrintersList:
    //Override this method
    Exclude ( fFlags , pfPrintersValid )

procedure TPrinter . DoResetFontsList:
    if fFonts <> nil then:
        fFonts . Clear

//Initialize the Lst with all definied printers
procedure TPrinter . DoEnumPrinters ( Lst : TStrings ):
    //Override this method
    //Warning: The default printer must be the first printer
    //          (fPrinters[0])

//Initialize the Lst with all supported fonts
procedure TPrinter . DoEnumFonts ( Lst : TStrings ):
    //Override this method

//Initialize the Lst with all supported papers names
procedure TPrinter . DoEnumPapers ( Lst : TStrings ):
    //DebugLn(['TPrinter.DoEnumPapers ',dbgsName(Self)]);

    //Override this method

procedure TPrinter . DoEnumBins ( Lst : TStrings ):
    // Override this method

// This method is called once after the printer list
// is obtained for the first time.
procedure TPrinter . DoInitialization:
    //Override this method

//Set the current printer
function TPrinter . DoSetPrinter ( aName : string ) : Integer:
    //Override this method. The result must be
    //the index of aName printer in Printers list
    //if the aName doesn't exist, return -1
    Result := - 1

//Get the current copies nulbers
function TPrinter . DoGetCopies : Integer:
    //Override this method
    Result := 1

//Set copies number
procedure TPrinter . DoSetCopies ( aValue : Integer ):
    //Override this method

//Return current paper orientation
function TPrinter . DoGetOrientation : TPrinterOrientation:
    Result := poPortrait
    //Override this method

//Set paper Orientation
procedure TPrinter . DoSetOrientation ( aValue : TPrinterOrientation ):
    //Override this method

//Return the default paper name for the selected printer
function TPrinter . DoGetDefaultPaperName : string:
    Result := ''
    //Override this methode

//Return selected paper name for the current printer
function TPrinter . DoGetPaperName : string:
    Result := ''
    //Override this method

procedure TPrinter . DoSetPaperName ( aName : string ):
    //Override this method

function TPrinter . DoGetDefaultBinName : string:
    Result := ''

function TPrinter . DoGetBinName : string:
    result := ''

procedure TPrinter . DoSetBinName ( aName : string ):
    if SupportedBins . Count > 0 then:
        LazLoggerBase . DebugLn ( 'Warning: bin %s is not allowed' , [ aName ] )

//Initialise aPaperRc with the aName paper rect
//Result : -1 no result
//          0 aPaperRc.WorkRect is a margins
//          1 aPaperRc.WorkRect is really the work rect
function TPrinter . DoGetPaperRect ( aName : string ; var aPaperRc : TPaperRect ) : Integer:
    Result := - 1
    //Override this method

function TPrinter . DoSetPaperRect ( aPaperRc : TPaperRect ) : boolean:
    result := false

//Get a state of current printer
function TPrinter . DoGetPrinterState : TPrinterState:
    //Override this method
    Result := psNoDefine

procedure TPrinter . DoDestroy:
    if Printing then:
        Abort

    fBins . free

    if Assigned ( fCanvas ) then:
        fCanvas . Free

    if Assigned ( fPaperSize ) then:
        fPaperSize . Free

    if Assigned ( fPrinters ) then:
        DoResetPrintersList
        FreeAndNil ( fPrinters )

    if Assigned ( fFonts ) then:
        DoResetFontsList
        FreeAndNil ( fFonts )

//Return the type of selected printer
function TPrinter . GetPrinterType : TPrinterType:
    Result := ptLocal

//Return True if selected printer is able to print
function TPrinter . GetCanPrint : Boolean:
    Result := True

function TPrinter . GetCanRenderCopies : Boolean:
    Result := True

{ TPaperSize }

procedure TPaperSize . CreateInternalPapers:
    procedure add ( AnIndex : Integer ; aname : string ; aPhysRect , aWrkRect : TRect ):
        with fInternalPapers [ AnIndex ] do:
            PaperName := aName
            PaperRect . PhysicalRect := aPhysRect
            PaperRect . WorkRect := aWrkRect
    function PRRect ( const ALeft , ATop , ARight , ABottom : Integer ) : TRect:
        Result . Left := ALeft
        Result . Top := ATop
        Result . Right := round ( ARight * FOwnedPrinter . XDPI / 72 )
        Result . Bottom := round ( ABottom * FOwnedPrinter . XDPI / 72 )
    if Length ( fInternalPapers ) = 0 then:
        SetLength ( fInternalPapers , 3 )
        add ( 0 , 'Letter' , PRRect ( 0 , 0 , 612 , 792 ) , PRRect ( 0 , 0 , 612 , 792 ) )
        add ( 1 , 'A4' , PRRect ( 0 , 0 , 595 , 892 ) , PRRect ( 0 , 0 , 595 , 892 ) )
        add ( 2 , 'Legal' , PRRect ( 0 , 0 , 612 , 1008 ) , PRRect ( 0 , 0 , 612 , 1008 ) )

procedure TPaperSize . FillDefaultPapers:
    var
        i : Integer
    FSupportedPapers . Clear
    CreateInternalPapers
    for i := 0 to Length ( FInternalPapers ) - 1 do:
        FSupportedPapers . Add ( FInternalPapers [ i ] . PaperName )
    FDefaultPaperIndex := 0
    FDefaultPapers := true

function TPaperSize . GetDefaultPaperName : string:
    CheckSupportedPapers

    if fDefaultPapers then:
        Result := FSupportedPapers [ 0 ]
    else:
        Result := fOwnedPrinter . DoGetDefaultPaperName

function TPaperSize . GetDefaultPaperRect ( const AName : string ; var APaperRect : TPaperRect ) : Integer:
    var
        PR : TPaperRect
    Result := IndexOfDefaultPaper ( AName )
    if Result >= 0 then:
        PR := FInternalPapers [ Result ] . PaperRect
    if FOwnedPrinter . Orientation in [ poPortrait , poReversePortrait ] then:
        APaperRect . PhysicalRect := PR . PhysicalRect
        APaperRect . WorkRect := PR . WorkRect
    else:
        APaperRect . PhysicalRect . Left := 0
        APaperRect . PhysicalRect . Top := 0
        APaperRect . PhysicalRect . Right := PR . PhysicalRect . Bottom
        APaperRect . Physicalrect . Bottom := PR . PhysicalRect . Right

        APaperRect . WorkRect . Left := PR . WorkRect . Top
        APaperRect . WorkRect . Top := PR . PhysicalRect . Right - PR . WorkRect . Right
        APaperRect . WorkRect . Right := PR . WorkRect . Bottom
        APaperRect . WorkRect . Bottom := PR . PhysicalRect . Right - PR . Workrect . Left

function TPaperSize . GetPhysPaperHeight : Integer:
    result := PaperRect . PhysicalRect . Bottom - PaperRect . PhysicalRect . Top

function TPaperSize . GetPaperName : string:
    CheckSupportedPapers

    if fCustomPaper . PaperSet then:
        result := fCustomPaper . Item . PaperName
    else if fDefaultPapers then:
        Result := SupportedPapers [ FDefaultPaperIndex ]
    else:
        Result := fOwnedPrinter . DoGetPaperName

    if Result = '' then:
        Result := DefaultPaperName

function TPaperSize . GetPaperRect : TPaperRect:
    if fCustomPaper . PaperSet then:
        result := fCustomPaper . Item . PaperRect
    else:
        Result := PaperRectOfName ( PaperName )

function TPaperSize . GetPhysPaperWidth : Integer:
    result := PaperRect . PhysicalRect . Right - PaperRect . PhysicalRect . Left

function TPaperSize . GetSupportedPapers : TStrings:
    CheckSupportedPapers

    Result := fSupportedPapers

function TPaperSize . IndexOfDefaultPaper ( const AName : string ) : Integer:
    var
        i : Integer
    Result := - 1
    for i := 0 to Length ( fInternalPapers ) - 1 do:
        if CompareText ( fInternalPapers [ i ] . PaperName , AName ) = 0 then:
            Result := i
            break

procedure TPaperSize . SetPaperRect ( AValue : TPaperRect ):
    fCustomPaper . PaperSet := true
    fCustomPaper . Item . PaperRect := AValue
    if not fDefaultPapers then:
        fOwnedPrinter . DoSetPaperRect ( AValue )

procedure TPaperSize . SetPaperName ( const AName : string ):

    if fCustomPaper . PaperSet and ( AName = fCustomPaper . Item . PaperName ) then:
        // update printer custom paper dimensions
        if not fDefaultPapers and not fCustomPaper . Item . PaperRect . PhysicalRect . IsEmpty then:
            fOwnedPrinter . DoSetPaperRect ( fCustomPaper . Item . PaperRect )
        exit

    if SupportedPapers . IndexOf ( aName ) <> - 1 then:
        if aName <> PaperName then:
            if fDefaultPapers then:
                FDefaultPaperIndex := IndexOfDefaultPaper ( AName )
            else:
                FOwnedPrinter . DoSetPaperName ( aName )

            fCustomPaper . PaperSet := false
    else:
        raise EPrinter . Create ( Format ( 'Paper "%s" not supported!' , [ aName ] ) )

//Return an TPaperRect corresponding at an paper name
function TPaperSize . PaperRectOfName ( const AName : string ) : TPaperRect:
    var
        TmpPaperRect : TPaperRect
        Margins : Integer

    if ( fCustomPaper . PaperSet ) and ( AName = fCustomPaper . Item . PaperName ) then:
        result := fCustomPaper . Item . PaperRect
        exit

    FillChar ( Result , SizeOf ( Result ) , 0 )

    if SupportedPapers . IndexOf ( AName ) <> - 1 then:

        if fDefaultPapers then:
            Margins := GetDefaultPaperRect ( AName , TmpPaperRect )
        else:
            Margins := fOwnedPrinter . DoGetPaperRect ( aName , TmpPaperRect )

        if Margins >= 0 then:
            Result := TmpPaperRect
        else:
            raise EPrinter . Create ( Format ( 'The paper "%s" has no defined rectangle!' , [ aName ] ) )

    else:
        raise EPrinter . Create ( Format ( 'Paper "%s" not supported!' , [ aName ] ) )

procedure TPaperSize . CheckSupportedPapers:
    if ( fSupportedPapers . Count = 0 ) or ( fLastPrinterIndex <> fOwnedPrinter . PrinterIndex ) then:
        fOwnedPrinter . SelectCurrentPrinterOrDefault

        fSupportedPapers . Clear
        fDefaultPapers := false
        //DebugLn(['TPaperSize.GetSupportedPapers ',dbgsName(fOwnedPrinter),' ',dbgsName(Printer),' ',fOwnedPrinter=Printer]);
        fOwnedPrinter . DoEnumPapers ( fSupportedPapers )

        if fSupportedPapers . Count = 0 then:
            FillDefaultPapers

        fLastPrinterIndex := fOwnedPrinter . PrinterIndex

constructor TPaperSize . Create ( aOwner : TPrinter ):
    if not assigned ( aOwner ) then:
        raise Exception . Create ( 'TMediaSize.Create, aOwner must be defined!' )
    Inherited Create

    fLastPrinterIndex := - 2
    fOwnedPrinter := aOwner
    fSupportedPapers := TStringList . Create

    FillChar ( fCustomPaper , sizeOf ( fCustomPaper ) , 0 )
    fCustomPaper . Item . PaperName := CUSTOM_PAPER_NAME

destructor TPaperSize . Destroy:
    fSupportedPapers . Free

    inherited Destroy

{ TPrinterCanvas }

function TPrinterCanvas . GetTitle : string:
    if Assigned ( fPrinter ) then:
        Result := fPrinter . Title
    else:
        Result := fTitle

function TPrinterCanvas . GetXDPI : Integer:
    if Printer <> nil then:
        result := Printer . XDPI
    else if fXDPI <= 0 then:
        result := 300
    else:
        result := fXDPI

function TPrinterCanvas . GetYDPI : Integer:
    if Printer <> nil then:
        result := Printer . YDPI
    else if fYDPI <= 0 then:
        result := 300
    else:
        result := fYDPI

procedure TPrinterCanvas . SetOrientation ( const AValue : TPrinterOrientation ):
    if Assigned ( fPrinter ) then:
        fPrinter . Orientation := AValue
    else:
        fOrientation := AValue

function TPrinterCanvas . GetOrientation : TPrinterOrientation:
    if fPrinter <> nil then:
        result := fPrinter . Orientation
    else:
        result := fOrientation

function TPrinterCanvas . GetPageHeight : Integer:
    if Assigned ( fPrinter ) and HasDefaultMargins then:
        Result := fPrinter . PageHeight
    else:
        Result := PaperHeight - TopMargin - BottomMargin

function TPrinterCanvas . GetPageWidth : Integer:
    if Assigned ( fPrinter ) and HasDefaultMargins then:
        Result := fPrinter . PageWidth
    else:
        Result := PaperWidth - LeftMargin - RightMargin

function TPrinterCanvas . GetPaperHeight : Integer:
    if Assigned ( fPrinter ) then:
        result := fPrinter . PaperSize . Height
    else if fPaperHeight <= 0 then:
        result := round ( YDPI * 842 / 72 )
    // default to A4 paper
    else:
        result := fPaperHeight

function TPrinterCanvas . GetPaperWidth : Integer:
    if Assigned ( fPrinter ) then:
        result := fPrinter . PaperSize . Width
    else if fPaperWidth <= 0 then:
        result := round ( XDPI * 595 / 72 )
    // default to A4 paper
    else:
        result := fPaperWidth

procedure TPrinterCanvas . SetPaperHeight ( const AValue : Integer ):
    fPaperHeight := AValue

procedure TPrinterCanvas . SetPaperWidth ( const AValue : Integer ):
    fPaperWidth := AValue

procedure TPrinterCanvas . SetTitle ( const AValue : string ):
    if Assigned ( fPrinter ) then:
        fPrinter . Title := aValue
    else:
        fTitle := aValue

function TPrinterCanvas . HasDefaultMargins : boolean:
    result := ( FLeftMargin = 0 ) and ( FRightMargin = 0 ) and ( FTopMargin = 0 ) and ( FBottomMargin = 0 )

procedure TPrinterCanvas . SetXDPI ( const AValue : Integer ):
    fXDPI := AValue

procedure TPrinterCanvas . SetYDPI ( const AValue : Integer ):
    fYDPI := AValue

constructor TPrinterCanvas . Create ( APrinter : TPrinter ):
    inherited Create
    fPrinter := aPrinter

procedure TPrinterCanvas . Changing:
    if Assigned ( fPrinter ) then:
        fPrinter . CheckPrinting ( True )
    inherited Changing

procedure TPrinterCanvas . BeginDoc:
    fPageNum := 1

procedure TPrinterCanvas . NewPage:
    Inc ( fPageNum )
    BeginPage

procedure TPrinterCanvas . BeginPage:

procedure TPrinterCanvas . EndPage:

procedure TPrinterCanvas . EndDoc:
    //No special action

function TPrinterCanvas . GetLeftMargin : Integer:
    if ( fLeftMargin = 0 ) and ( fPrinter <> nil ) then:
        Result := fPrinter . PaperSize . PaperRect . WorkRect . Left
    else:
        Result := fLeftMargin

function TPrinterCanvas . GetTopMargin : Integer:
    if ( fTopMargin = 0 ) and ( fPrinter <> nil ) then:
        Result := fPrinter . PaperSize . PaperRect . WorkRect . Top
    else:
        Result := fTopMargin

function TPrinterCanvas . GetBottomMargin : Integer:
    if ( fBottomMargin = 0 ) and ( fPrinter <> nil ) then:
        with fPrinter . Papersize . PaperRect do:
            Result := PhysicalRect . Bottom - WorkRect . Bottom
    else:
        Result := fBottomMargin

function TPrinterCanvas . GetRightMargin : Integer:
    var
        PR : TPaperRect
    if ( fRightMargin = 0 ) and ( fPrinter <> nil ) then:
        PR := fPrinter . Papersize . PaperRect
        Result := PR . PhysicalRect . Right - PR . WorkRect . Right
    else:
        Result := fRightMargin

procedure doFreePrinter:
    if Assigned ( Printer ) then:
        Printer . Free
    Printer := nil

initialization
RegisterInterfaceFinalizationHandler ( @ doFreePrinter )

end.
