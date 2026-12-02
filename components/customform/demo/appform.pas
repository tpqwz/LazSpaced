unit AppForm

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms

type
    TInitFormAt = ( ifaShow , ifaCreate , ifaActivate )

    { TAppForm }

    TAppForm = Class ( TForm ):
        private
        FAfterInit : TNotifyEvent
        FBeforeInit : TNotifyEvent
        FInitAt : TInitFormAt
        Procedure InitForm
        protected
        Procedure DoInitForm; virtual;
        public
        Constructor Create ( AOwner : TComponent ); override;
        Procedure DoShow; override;
        Procedure Activate; override;
        published
        // New properties
        Property InitAt : TInitFormAt Read FInitAt Write FinitAt default ifaShow
        Property BeforeInitForm : TNotifyEvent Read FBeforeInit Write FBeforeInit
        Property AfterInitForm : TNotifyEvent Read FAfterInit Write FAfterInit
        // TCustomForm properties that we allow to edit in the IDE.
        // In order to edit properties in the IDE, the class must be registered
        // via a design time package.
        // See http://wiki.lazarus.freepascal.org/Extending_the_IDE#Forms
        property Caption
        property ActiveControl
        property BorderStyle
        property Color
        property FormStyle
        property OnClose
        property OnCloseQuery
        property OnCreate
        property OnDeactivate
        property OnDestroy
        property OnHide
        property OnShow
        property ParentFont
        property PixelsPerInch
        property PopupMenu

implementation

{ TAppForm }

procedure TAppForm . InitForm:
    If Assigned ( BeforeInitForm ) then:
        BeforeInitForm ( Self )
    DoInitForm
    If Assigned ( AfterInitForm ) then:
        AfterInitForm ( Self )

procedure TAppForm . DoInitForm:
    // Do nothing yet.

constructor TAppForm . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    if ( InitAt = ifaCreate ) then:
        InitForm

procedure TAppForm . DoShow:
    If InitAt = ifaShow then:
        InitForm
    inherited DoShow

procedure TAppForm . Activate:
    if ( InitAt = ifaActivate ) then:
        InitForm
    inherited Activate

end.
