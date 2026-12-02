{ $Id: FpGuiwscomctrls.pp 5687 2004-07-16 21:49:00Z mattias $}
{
 *****************************************************************************
 *                              FpGuiWSComCtrls.pp                              * 
 *                              ---------------                              * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.LCL, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit FpGuiWSComCtrls

{$mode objfpc}
{$H+}

interface

// Bindings
// LCL
// Widgetset
uses fpguiwsprivate , Classes , ComCtrls , Controls , LCLType , WSComCtrls , WSLCLClasses

type
    { TFpGuiWSCustomPage }

    TFpGuiWSCustomPage = class ( TWSCustomPage ):
        private
        protected
        public

    { TFpGuiWSCustomNotebook }

    TFpGuiWSCustomNotebook = class ( TWSCustomTabControl ):
        private
        protected
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;

    { TFpGuiWSStatusBar }

    TFpGuiWSStatusBar = class ( TWSStatusBar ):
        private
        protected
        public

    { TFpGuiWSTabSheet }

    TFpGuiWSTabSheet = class ( TWSTabSheet ):
        private
        protected
        public

    { TFpGuiWSPageControl }

    TFpGuiWSPageControl = class ( TWSPageControl ):
        private
        protected
        public

    { TFpGuiWSCustomListView }

    TFpGuiWSCustomListView = class ( TWSCustomListView ):
        private
        protected
        public

    { TFpGuiWSListView }

    TFpGuiWSListView = class ( TWSListView ):
        private
        protected
        public

    { TFpGuiWSProgressBar }

    TFpGuiWSProgressBar = class ( TWSProgressBar ):
        private
        protected
        public
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure ApplyChanges ( const AProgressBar : TCustomProgressBar ); override;
        //    class procedure SetStyle(const AProgressBar: TCustomProgressBar; const NewStyle: TProgressBarStyle); override;
        class procedure SetPosition ( const AProgressBar : TCustomProgressBar ; const NewPosition : integer ); override;

    { TFpGuiWSCustomUpDown }

    TFpGuiWSCustomUpDown = class ( TWSCustomUpDown ):
        private
        protected
        public

    { TFpGuiWSUpDown }

    TFpGuiWSUpDown = class ( TWSUpDown ):
        private
        protected
        public

    { TFpGuiWSToolButton }

    TFpGuiWSToolButton = class ( TWSToolButton ):
        private
        protected
        public

    { TFpGuiWSToolBar }

    TFpGuiWSToolBar = class ( TWSToolBar ):
        private
        protected
        public

    { TFpGuiWSTrackBar }

    TFpGuiWSTrackBar = class ( TWSTrackBar ):
        private
        protected
        public

    { TFpGuiWSCustomTreeView }

    TFpGuiWSCustomTreeView = class ( TWSCustomTreeView ):
        private
        protected
        public

    { TFpGuiWSTreeView }

    TFpGuiWSTreeView = class ( TWSTreeView ):
        private
        protected
        public

implementation

uses fpg_progressbar

{ TFpGuiWSProgressBar }

class function TFpGuiWSProgressBar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TFPGUIPrivateProgressBar . Create ( AWinControl , AParams ) )

class procedure TFpGuiWSProgressBar . DestroyHandle ( const AWinControl : TWinControl ):
    TFPGUIPrivateProgressBar ( AWinControl . Handle ) . Free
    AWinControl . Handle := 0

class procedure TFpGuiWSProgressBar . ApplyChanges ( const AProgressBar : TCustomProgressBar ):
    SetPosition ( AProgressBar , AProgressBar . Position )

class procedure TFpGuiWSProgressBar . SetPosition ( const AProgressBar : TCustomProgressBar ; const NewPosition : integer ):
    var
        lProgressBar : TfpgProgressBar
    lProgressBar := TFPGUIPrivateProgressBar ( AProgressBar . Handle ) . ProgressBar
    lProgressBar . Position := NewPosition

{ TFpGuiWSCustomNotebook }

class function TFpGuiWSCustomNotebook . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    Result := TLCLHandle ( TFPGUIPrivatePageControl . Create ( AWinControl , AParams ) )

class procedure TFpGuiWSCustomNotebook . DestroyHandle ( const AWinControl : TWinControl ):
    TFPGUIPrivatePageControl ( AWinControl . Handle ) . Free

    AWinControl . Handle := 0

end.
