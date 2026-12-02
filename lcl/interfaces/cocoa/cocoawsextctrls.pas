{ $Id: cocoawsextctrls.pp 15459 2008-06-18 20:23:05Z sekelsenmat $}
{
 *****************************************************************************
 *                              CocoaWSExtCtrls.pp                           *
 *                              -------------------                          *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CocoaWSExtCtrls

{$mode delphi}
{$modeswitch objectivec1}
{$include cocoadefines.inc}

interface

// libs
// LCL
// widgetset
// LCL Cocoa
uses MacOSAll , CocoaAll , Classes , Controls , ExtCtrls , LCLType , LCLProc , Graphics , SysUtils , WSExtCtrls , WSLCLClasses , CocoaPrivate , CocoaCommonCallback , CocoaGDIObjects , CocoaConfig , Cocoa_Extra , CocoaCustomControl , CocoaMenus , CocoaUtils

type

    { TCocoaWSPage }

    TCocoaWSPage = class ( TWSPage ):
        private
        protected
        public

    { TCocoaWSNotebook }

    TCocoaWSNotebook = class ( TWSNotebook ):
        private
        protected
        public

    { TCocoaWSCustomShape }

    TCocoaWSCustomShape = class ( TWSCustomShape ):
        private
        protected
        public

    { TCocoaWSCustomSplitter }

    TCocoaWSCustomSplitter = class ( TWSCustomSplitter ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

    { TCocoaWSSplitter }

    TCocoaWSSplitter = class ( TWSSplitter ):
        private
        protected
        public

    { TCocoaWSPaintBox }

    TCocoaWSPaintBox = class ( TWSPaintBox ):
        private
        protected
        public

    { TCocoaWSCustomImage }

    TCocoaWSCustomImage = class ( TWSCustomImage ):
        private
        protected
        public

    { TCocoaWSImage }

    TCocoaWSImage = class ( TWSImage ):
        private
        protected
        public

    { TCocoaWSBevel }

    TCocoaWSBevel = class ( TWSBevel ):
        private
        protected
        public

    { TCocoaWSCustomRadioGroup }

    TCocoaWSCustomRadioGroup = class ( TWSCustomRadioGroup ):
        private
        protected
        public

    { TCocoaWSRadioGroup }

    TCocoaWSRadioGroup = class ( TWSRadioGroup ):
        private
        protected
        public

    { TCocoaWSCustomCheckGroup }

    TCocoaWSCustomCheckGroup = class ( TWSCustomCheckGroup ):
        private
        protected
        public

    { TCocoaWSCheckGroup }

    TCocoaWSCheckGroup = class ( TWSCheckGroup ):
        private
        protected
        public

    { TCocoaWSCustomLabeledEdit }

    TCocoaWSCustomLabeledEdit = class ( TWSCustomLabeledEdit ):
        private
        protected
        public

    { TCocoaWSLabeledEdit }

    TCocoaWSLabeledEdit = class ( TWSLabeledEdit ):
        private
        protected
        public

    { TCocoaWSCustomPanel }

    TCocoaWSCustomPanel = class ( TWSCustomPanel ):
        private
        protected
        public

    { TCocoaWSPanel }

    TCocoaWSPanel = class ( TWSPanel ):
        private
        protected
        public

    { TCocoaWSCustomTrayIcon }

    TCocoaWSCustomTrayIcon = class ( TWSCustomTrayIcon ):
        private
        class function newUserNotify ( const ATrayIcon : TCustomTrayIcon ) : Boolean
        class function legacyUserNotify ( const ATrayIcon : TCustomTrayIcon ) : Boolean
        published
        class function Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class procedure InternalUpdate ( const ATrayIcon : TCustomTrayIcon ); override;
        class function ShowBalloonHint ( const ATrayIcon : TCustomTrayIcon ) : Boolean; override;
        class function GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint; override;

implementation

{$include cocoatrayicon.inc}

{ TCocoaWSCustomSplitter }

type

    { TCocoaSplitterOwnerControl }

    // todo: this should be removed with theme drawing
    TCocoaSplitterOwnerControl = objcclass ( TCocoaCustomControl ):
        splitter : NSSplitView
        procedure drawRect ( dirtyRect : NSRect ); override;
        procedure dealloc; override;

    { TCocoaSplitterOwnerControl }

procedure TCocoaSplitterOwnerControl . drawRect ( dirtyRect : NSRect ):
    var
        r : NSRect
    splitter . setVertical ( frame . size . height > frame . size . width )
    r := frame
    r . origin . x := 0
    r . origin . y := 0
    splitter . drawDividerInRect ( r )
    inherited drawRect ( dirtyRect )

procedure TCocoaSplitterOwnerControl . dealloc:
    splitter . release
    inherited dealloc

class function TCocoaWSCustomSplitter . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        ctrl : TCocoaSplitterOwnerControl
        lcl : TLCLCommonCallback
    ctrl := TCocoaSplitterOwnerControl ( TCocoaSplitterOwnerControl . alloc . lclInitWithCreateParams ( AParams ) )

    ctrl . splitter := NSSplitView . alloc . initWithFrame ( ctrl . frame )
    // The "pane" decoration doesn't always look good
    //ctrl.splitter.setDividerStyle(NSSplitViewDividerStylePaneSplitter);

    lcl := TLCLCommonCallback . Create ( ctrl , AWinControl )
    lcl . traits := [ TCocoaCbTrait . blockUpDown ]
    ctrl . callback := lcl

    Result := TLCLHandle ( ctrl )

end.
