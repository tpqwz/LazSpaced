{
 *****************************************************************************
 *                            WinCEWSExtCtrls.pp                             *
 *                            ------------------                             * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WinCEWSExtCtrls

{$mode objfpc}
{$H+}

interface

// RTL, FCL
// Compatibility
// LCL
// widgetset
uses Windows , SysUtils , commctrl , {$ifdef Win32} win32compat , {$endif} ExtCtrls , Classes , Controls , ImgList , Forms , LCLType , LCLIntf , LCLMessageGlue , LazUTF8 , WSControls , WSExtCtrls , WSLCLClasses , WinCEInt , WinCEProc , InterfaceBase , WinCEWSControls , WSProc

type

    { TWinCEWSPage }

    TWinCEWSPage = class ( TWSPage ):
        private
        protected
        public

    { TWinCEWSNotebook }

    TWinCEWSNotebook = class ( TWSNotebook ):
        private
        protected
        public

    { TWinCEWSCustomShape }

    TWinCEWSCustomShape = class ( TWSCustomShape ):
        private
        protected
        public

    { TWinCEWSCustomSplitter }

    TWinCEWSCustomSplitter = class ( TWSCustomSplitter ):
        private
        protected
        public

    { TWinCEWSSplitter }

    TWinCEWSSplitter = class ( TWSSplitter ):
        private
        protected
        public

    { TWinCEWSPaintBox }

    TWinCEWSPaintBox = class ( TWSPaintBox ):
        private
        protected
        public

    { TWinCEWSCustomImage }

    TWinCEWSCustomImage = class ( TWSCustomImage ):
        private
        protected
        public

    { TWinCEWSImage }

    TWinCEWSImage = class ( TWSImage ):
        private
        protected
        public

    { TWinCEWSBevel }

    TWinCEWSBevel = class ( TWSBevel ):
        private
        protected
        public

    { TWinCEWSCustomRadioGroup }

    TWinCEWSCustomRadioGroup = class ( TWSCustomRadioGroup ):
        private
        protected
        public

    { TWinCEWSRadioGroup }

    TWinCEWSRadioGroup = class ( TWSRadioGroup ):
        private
        protected
        public

    { TWinCEWSCustomCheckGroup }

    TWinCEWSCustomCheckGroup = class ( TWSCustomCheckGroup ):
        private
        protected
        public

    { TWinCEWSCheckGroup }

    TWinCEWSCheckGroup = class ( TWSCheckGroup ):
        private
        protected
        public

    { TWinCEWSCustomLabeledEdit }

    TWinCEWSCustomLabeledEdit = class ( TWSCustomLabeledEdit ):
        private
        protected
        public

    { TWinCEWSLabeledEdit }

    TWinCEWSLabeledEdit = class ( TWSLabeledEdit ):
        private
        protected
        public

    { TWinCEWSCustomPanel }

    TWinCEWSCustomPanel = class ( TWSCustomPanel ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;

    { TWinCEWSPanel }

    TWinCEWSPanel = class ( TWSPanel ):
        private
        protected
        public

implementation

uses LMessages

{ TWinCEWSCustomPanel }

class function TWinCEWSCustomPanel . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ ClsName
        SubClassWndProc := nil
        //    DebugLn(Format('CustomPanel.Create Flags: %d FlagsEx: %d', [Flags, FlagsEx]));
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

end.
