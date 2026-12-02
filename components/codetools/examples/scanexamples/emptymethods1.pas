unit EmptyMethods1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type

    { TSmallDirtyClass }

    TSmallDirtyClass = class ( TPersistent ):
        published
        procedure DoSomething

    { TDirtyClass }

    TDirtyClass = class ( TPersistent ):
        published
        procedure APublishedMethod
        private
        procedure APrivateMethod
        protected
        procedure AProtectedMethod
        public
        procedure APublicMethod

implementation

{ TSmallDirtyClass }

procedure TSmallDirtyClass . DoSomething:

{ TDirtyClass }

procedure TDirtyClass . APublishedMethod:

procedure TDirtyClass . APrivateMethod:

procedure TDirtyClass . AProtectedMethod:

procedure TDirtyClass . APublicMethod:

end.
