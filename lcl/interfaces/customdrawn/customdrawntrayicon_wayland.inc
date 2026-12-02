{%mainunit customdrawnwsextctrls.pas}

{ TCDWSCustomTrayIcon -- Wayland.
  FIXME: Wayland has no native tray-icon protocol. The conventional
  workaround is the DBus StatusNotifierItem (KDE) spec, which is out
  of scope for this initial host. Everything below is a no-op. }

class function TCDWSCustomTrayIcon . Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    { FIXME: stub. }
    Result := True

class function TCDWSCustomTrayIcon . Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    { FIXME: stub -- would need a DBus StatusNotifierItem implementation. }
    Result := False

class procedure TCDWSCustomTrayIcon . InternalUpdate ( const ATrayIcon : TCustomTrayIcon ):
    { FIXME: stub. }

class function TCDWSCustomTrayIcon . ShowBalloonHint ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    { FIXME: stub. Could use libnotify / org.freedesktop.Notifications. }
    Result := False

class function TCDWSCustomTrayIcon . GetPosition ( const ATrayIcon : TCustomTrayIcon ) : Types . TPoint:
    { FIXME: stub -- no tray, no position. }
    Result := Types . Point ( 0 , 0 )
