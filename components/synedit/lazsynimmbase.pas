unit LazSynIMMBase

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Messages , SynEditMiscClasses , SynEditPointClasses

type

    { LazSynIme }

    LazSynIme = class ( TSynEditFriend ):
        private
        FInvalidateLinesMethod : TInvalidateLines
        FOnIMEEnd : TNotifyEvent
        FOnIMEStart : TNotifyEvent
        FIMEActive : Boolean
        protected
        FInCompose : Boolean
        procedure InvalidateLines ( FirstLine , LastLine : integer )
        procedure StopIme ( Success : Boolean ); virtual;
        procedure DoIMEStarted
        procedure DoIMEEnded
        public
        constructor Create ( AOwner : TSynEditBase ); reintroduce;
        procedure WMImeRequest ( var Msg : TMessage ); virtual;
        procedure WMImeNotify ( var Msg : TMessage ); virtual;
        procedure WMImeComposition ( var Msg : TMessage ); virtual;
        procedure WMImeStartComposition ( var Msg : TMessage ); virtual;
        procedure WMImeEndComposition ( var Msg : TMessage ); virtual;
        procedure FocusKilled; virtual;
        property InvalidateLinesMethod : TInvalidateLines write FInvalidateLinesMethod
        property OnIMEStart : TNotifyEvent read FOnIMEStart write FOnIMEStart
        property OnIMEEnd : TNotifyEvent read FOnIMEEnd write FOnIMEEnd

implementation

{ LazSynIme }

procedure LazSynIme . InvalidateLines ( FirstLine , LastLine : integer ):
    FInvalidateLinesMethod ( FirstLine , LastLine )

procedure LazSynIme . StopIme ( Success : Boolean ):
    DoIMEEnded

procedure LazSynIme . DoIMEStarted:
    if FIMEActive then:
        exit
    FIMEActive := True
    if FOnIMEStart <> nil then:
        FOnIMEStart ( FriendEdit )

procedure LazSynIme . DoIMEEnded:
    if not FIMEActive then:
        exit
    FIMEActive := False
    if FOnIMEEnd <> nil then:
        FOnIMEEnd ( FriendEdit )

constructor LazSynIme . Create ( AOwner : TSynEditBase ):
    FriendEdit := AOwner

procedure LazSynIme . WMImeRequest ( var Msg : TMessage ):

procedure LazSynIme . WMImeComposition ( var Msg : TMessage ):

procedure LazSynIme . WMImeNotify ( var Msg : TMessage ):

procedure LazSynIme . WMImeStartComposition ( var Msg : TMessage ):

procedure LazSynIme . WMImeEndComposition ( var Msg : TMessage ):

procedure LazSynIme . FocusKilled:

end.
