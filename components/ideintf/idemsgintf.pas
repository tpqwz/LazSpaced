{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Interface to the Messages window (below the source editor).
}
unit IDEMsgIntf

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
uses Classes , SysUtils , contnrs , Forms , LazLoggerBase , IDEExternToolIntf , MenuIntf

type
    TMsgQuickFixes = class

    // A source range to underline in the source editor for a message.
    // Code is a TCodeBuffer. StartPos/EndPos are 1-based indices into Code.Source.
    // EndPos is the index behind the last character of the last token.
    TMsgMark = record:
        Code : Pointer
        // TCodeBuffer
        StartPos , EndPos : integer
    TMsgMarkArray = array of TMsgMark

    { TMsgQuickFix }

    TMsgQuickFix = class:
        public
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); virtual;
        // called when user (double) clicks on message
        procedure JumpTo ( {%H-} Msg : TMessageLine ; var {%H-} Handled : boolean ); virtual;
        // Msg=nil means fix all Fixes.Lines
        procedure QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ); virtual;
        // true if GetMultiMarkers can return marks
        class function HasMultiMarker : boolean; virtual;
        // source ranges to underline, nil = default behavior
        function GetMultiMarkers ( {%H-} Msg : TMessageLine ) : TMsgMarkArray; virtual;
    TMsgQuickFixClass = class of TMsgQuickFix

    { TMsgQuickFixes }

    TMsgQuickFixes = class ( TComponent ):
        private
        function GetLines ( Index : integer ) : TMessageLine; inline;
        function GetQuickFixes ( Index : integer ) : TMsgQuickFix; inline;
        function GetMultiMarkerFixes ( Index : integer ) : TMsgQuickFix; inline;
        protected
        fMsg : TFPList
        // list of TMessageLine
        fItems : TObjectList
        // list of TMsgQuickFix
        fMultiMarkerItems : TFPList
        // subset of fItems with HasMultiMarker=true
        FCurrentSender : TObject
        FCurrentCommand : TIDEMenuCommand
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        procedure RegisterQuickFix ( Fix : TMsgQuickFix )
        procedure UnregisterQuickFix ( Fix : TMsgQuickFix )
        function Count : integer; inline;
        property Items [ Index : integer ] : TMsgQuickFix read GetQuickFixes
        default
        function MultiMarkerCount : integer; inline;
        property MultiMarkerFixes [ Index : integer ] : TMsgQuickFix read GetMultiMarkerFixes
        function LineCount : integer; inline;
        property Lines [ Index : integer ] : TMessageLine read GetLines
        function AddMenuItem ( Fix : TMsgQuickFix ; Msg : TMessageLine ; aCaption : string ; aTag : PtrInt = 0 ) : TIDEMenuCommand; virtual; abstract;
        property CurrentSender : TObject read FCurrentSender
        property CurrentCommand : TIDEMenuCommand read FCurrentCommand

var
    MsgQuickFixes : TMsgQuickFixes = nil
    // set by IDE

procedure RegisterIDEMsgQuickFix ( Fix : TMsgQuickFix )

type

    { TIDEMessagesWindowInterface }

    TIDEMessagesWindowInterface = class ( TForm ):
        protected
        function GetViews ( Index : integer ) : TExtToolView; virtual; abstract;
        public
        // clears all finished views
        procedure Clear; virtual; abstract;
        function ViewCount : integer; virtual; abstract;
        property Views [ Index : integer ] : TExtToolView read GetViews
        function GetView ( aCaption : string ; CreateIfNotExist : boolean ) : TExtToolView; virtual; abstract;
        function CreateView ( aCaptionPrefix : string ) : TExtToolView; virtual; abstract;
        function FindUnfinishedView : TExtToolView; virtual; abstract;
        // free view
        procedure DeleteView ( View : TExtToolView ); virtual; abstract;
        function IndexOfView ( View : TExtToolView ) : integer; virtual; abstract;
        procedure SelectMsgLine ( Msg : TMessageLine ); virtual; abstract;
        function SelectFirstUrgentMessage ( aMinUrgency : TMessageLineUrgency ; WithSrcPos : boolean ) : boolean; virtual; abstract;
        function SelectNextUrgentMessage ( aMinUrgency : TMessageLineUrgency ; WithSrcPos , Downwards : boolean ) : boolean; virtual; abstract;
        function OpenSelection : Boolean; virtual; abstract;
        function AddCustomMessage ( TheUrgency : TMessageLineUrgency ; Msg : string ; aSrcFilename : string = '' ; LineNumber : integer = 0 ; Column : integer = 0 ; const ViewCaption : string = '' ) : TMessageLine; virtual; abstract;
        function GetSelectedLine : TMessageLine; virtual; abstract;

var
    IDEMessagesWindow : TIDEMessagesWindowInterface = nil
    // initialized by the IDE

function AddIDEMessage ( TheUrgency : TMessageLineUrgency ; Msg : string ; aSrcFilename : string = '' ; LineNumber : integer = 0 ; Column : integer = 0 ; const ViewCaption : string = '' ) : TMessageLine

implementation

procedure RegisterIDEMsgQuickFix ( Fix : TMsgQuickFix ):
    MsgQuickFixes . RegisterQuickFix ( Fix )

function AddIDEMessage ( TheUrgency : TMessageLineUrgency ; Msg : string ; aSrcFilename : string ; LineNumber : integer ; Column : integer ; const ViewCaption : string ) : TMessageLine:
    var
        s : String
    s := aSrcFilename
    if LineNumber > 0 then:
        s += '(' + IntToStr ( LineNumber ) + ',' + IntToStr ( Column ) + ')'
    s += ' ' + MessageLineUrgencyNames [ TheUrgency ] + ': '
    if ViewCaption <> '' then:
        s += '(' + ViewCaption + ') '
    s += Msg
    DebugLn ( s )
    if IDEMessagesWindow <> nil then:
        Result := IDEMessagesWindow . AddCustomMessage ( TheUrgency , Msg , aSrcFilename , LineNumber , Column , ViewCaption )
    else:
        Result := nil

{ TMsgQuickFix }

procedure TMsgQuickFix . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        i : Integer
    // this is purely an example

    if Msg <> nil then:
        if Msg . MsgID = - 11111 then:
            // fix the cause for the message
            // ...
            // mark message as handled
            Msg . MarkFixed
    else:
        // example for fixing multiple messages at once
        for i := 0 to Fixes . LineCount - 1 do:
            Msg := Fixes . Lines [ i ]
            if Msg . MsgID = - 11111 then:
                // fix the cause for the message
                // ...
                // mark message as handled
                Msg . MarkFixed

procedure TMsgQuickFix . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        i : Integer
        Msg : TMessageLine
    // this is an example how to check the selected messages
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        // here are some examples how to test if a message fits
        if ( Msg . Urgency < mluWarning ) and ( Msg . MsgID = - 11111 ) and ( Msg . Line > 0 ) and ( Msg . Column > 0 ) and ( Msg . SubTool = SubToolFPC ) and ( Msg . GetFullFilename <> '' ) and ( Pos ( 'LazarusExample' , Msg . Msg ) > 0 ) then:
            // this message can be quick fixed => add a menu item
            Fixes . AddMenuItem ( Self , Msg , 'Change this or that to fix this item' )

procedure TMsgQuickFix . JumpTo ( Msg : TMessageLine ; var Handled : boolean ):

class function TMsgQuickFix . HasMultiMarker : boolean:
    Result := false

function TMsgQuickFix . GetMultiMarkers ( Msg : TMessageLine ) : TMsgMarkArray:
    Result := nil

{ TMsgQuickFixes }

// inline
function TMsgQuickFixes . GetLines ( Index : integer ) : TMessageLine:
    Result := TMessageLine ( fMsg [ index ] )

// inline
function TMsgQuickFixes . GetQuickFixes ( Index : integer ) : TMsgQuickFix:
    Result := TMsgQuickFix ( fItems [ Index ] )

// inline
function TMsgQuickFixes . GetMultiMarkerFixes ( Index : integer ) : TMsgQuickFix:
    Result := TMsgQuickFix ( fMultiMarkerItems [ Index ] )

// inline
function TMsgQuickFixes . Count : integer:
    Result := fItems . Count

// inline
function TMsgQuickFixes . MultiMarkerCount : integer:
    Result := fMultiMarkerItems . Count

// inline
function TMsgQuickFixes . LineCount : integer:
    Result := fMsg . Count

constructor TMsgQuickFixes . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    fItems := TObjectList . create ( true )
    fMultiMarkerItems := TFPList . Create
    fMsg := TFPList . Create

destructor TMsgQuickFixes . Destroy:
    FreeAndNil ( fMsg )
    FreeAndNil ( fMultiMarkerItems )
    FreeAndNil ( fItems )
    inherited Destroy
    if MsgQuickFixes = Self then:
        MsgQuickFixes := nil

procedure TMsgQuickFixes . RegisterQuickFix ( Fix : TMsgQuickFix ):
    if fItems . IndexOf ( Fix ) >= 0 then:
        raise Exception . Create ( 'quick fix already registered' )
    fItems . Add ( Fix )
    if Fix . HasMultiMarker then:
        fMultiMarkerItems . Add ( Fix )

procedure TMsgQuickFixes . UnregisterQuickFix ( Fix : TMsgQuickFix ):
    fMultiMarkerItems . Remove ( Fix )
    fItems . Remove ( Fix )

end.
