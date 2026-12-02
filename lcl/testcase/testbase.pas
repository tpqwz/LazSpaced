unit TestBase

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Forms , ComCtrls , ExtCtrls , StdCtrls , Controls , fpcunit

type

    (* Test versions of LCL components
     - keep track of calls to SetBounds: Allow to test how often this gets called in a single autosize.
  *)

    { TTestScrollBox }

    TTestScrollBox = class ( TScrollBox ):
        protected
        FDoSetBoundsCount : integer
        procedure DoSetBounds ( ALeft , ATop , AWidth , AHeight : Integer ); override;

    { TTestTabControl }

    TTestTabControl = class ( TTabControl ):
        protected
        FDoSetBoundsCount : integer
        procedure DoSetBounds ( ALeft , ATop , AWidth , AHeight : Integer ); override;

    { TTestPanel }

    TTestPanel = class ( TPanel ):
        protected
        FDoSetBoundsCount : integer
        procedure DoSetBounds ( ALeft , ATop , AWidth , AHeight : Integer ); override;

    { TTestLabel }

    TTestLabel = class ( TLabel ):
        protected
        FDoSetBoundsCount : integer
        procedure DoSetBounds ( ALeft , ATop , AWidth , AHeight : Integer ); override;

    (* Common test helpers *)

    TExpectedInt = record:
        vmin , vmax : integer

    { TTestBase }

    TTestBase = class ( TTestCase ):
        protected
        type
            TCreateFlag = ( cfFreeOld , cfNoAutoSize )
            TCreateFlags = set of TCreateFlag
        protected
        FTestForm : TForm

        public
        // New Asserts
        class procedure AssertTrue ( const AMessage : string ; ACondition : boolean ; AnErrorAddress : Pointer = nil ); overload;
        class procedure AssertTrue ( const AMessage : string ; const AFormatArgs : array of const ; ACondition : boolean ; AnErrorAddress : Pointer = nil ); overload;
        class procedure AssertFalse ( const AMessage : string ; ACondition : boolean ; AnErrorAddress : Pointer = nil ); overload;
        class procedure AssertFalse ( const AMessage : string ; const AFormatArgs : array of const ; ACondition : boolean ; AnErrorAddress : Pointer = nil ); overload;
        class procedure AssertEquals ( const AMessage : string ; Expected : TExpectedInt ; Actual : integer ); overload;
        class procedure AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected : TExpectedInt ; Actual : integer ); overload;
        class procedure AssertEquals ( const AMessage : string ; Expected , Actual : string ); overload;
        class procedure AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected , Actual : string ); overload;
        class procedure AssertEquals ( const AMessage : string ; Expected , Actual : Boolean ); overload;
        class procedure AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected , Actual : Boolean ); overload;
        public
        function CreateTestForm ( x , y , w , h : integer ) : TForm
        function CreateTestForm ( AClass : TControlClass ; x , y , w , h : integer ) : TForm
        procedure CreateTestControl ( var AVar ; AClass : TControlClass ; ABounds : TRect ; ACreateFLags : TCreateFlags = [ ] )
        procedure CreateTestControl ( var AVar ; AClass : TControlClass ; ABounds : TRect ; AParent : TWinControl ; ACreateFLags : TCreateFlags = [ ] )
        procedure CreateTestControl ( var AVar ; AClass : TControlClass ; x , y , w , h : integer ; ACreateFLags : TCreateFlags = [ ] )
        procedure CreateTestControl ( var AVar ; AClass : TControlClass ; x , y , w , h : integer ; AParent : TWinControl ; ACreateFLags : TCreateFlags = [ ] )
        public
        procedure ResetSetBoundsCounts ( ACtrl : TControl )
        procedure ResetSetBoundsCounts ( ACtrl : array of TControl )
        procedure AssertSetBoundsCount ( AName : String ; ACtrl : TControl ; AnExpSetBoundCount : TExpectedInt )
        procedure AssertBounds ( AName : String ; ACtrl : TControl ; const b : TRect )
        procedure AssertBounds ( AName : String ; ACtrl : TControl ; const b : TRect ; AnExpSetBoundCount : TExpectedInt )
        procedure AssertBounds ( AName : String ; ACtrl : TControl ; x , y , w , h : integer )
        procedure AssertBounds ( AName : String ; ACtrl : TControl ; x , y , w , h : integer ; AnExpSetBoundCount : TExpectedInt )

const
    SKIP_TST = low ( integer )

function ToAnchors ( i : integer ) : TAnchors

operator := ( i : integer ) : TExpectedInt
operator := ( i : array of integer ) : TExpectedInt
operator := ( e : TExpectedInt ) : String
operator = ( i : integer ; e : TExpectedInt ) : Boolean
operator <> ( i : integer ; e : TExpectedInt ) : Boolean

implementation

function ToAnchors ( i : integer ) : TAnchors:
    Result := [ ]
    if ( i and 1 ) <> 0 then:
        Result := Result + [ akLeft ]
    if ( i and 2 ) <> 0 then:
        Result := Result + [ akTop ]
    if ( i and 4 ) <> 0 then:
        Result := Result + [ akRight ]
    if ( i and 8 ) <> 0 then:
        Result := Result + [ akBottom ]

operator := ( i : integer ) : TExpectedInt:
    Result . vmin := i
    Result . vmax := i

operator := ( i : array of integer ) : TExpectedInt:
    assert ( Length ( i ) = 2 , ':=: Length(i)=2' )
    Result . vmin := i [ 0 ]
    Result . vmax := i [ 1 ]

operator := ( e : TExpectedInt ) : String:
    Result := IntToStr ( e . vmin )
    if e . vmax <> e . vmin then:
        Result := Result + '..' + IntToStr ( e . vmax )

operator <> ( i : integer ; e : TExpectedInt ) : Boolean:
    Result := ( i < e . vmin ) or ( i > e . vmin )

operator = ( i : integer ; e : TExpectedInt ) : Boolean:
    Result := ( i >= e . vmin ) and ( i <= e . vmax )

{ TTestScrollBox }

procedure TTestScrollBox . DoSetBounds ( ALeft , ATop , AWidth , AHeight : Integer ):
    inc ( FDoSetBoundsCount )
    inherited DoSetBounds ( ALeft , ATop , AWidth , AHeight )

{ TTestTabControl }

procedure TTestTabControl . DoSetBounds ( ALeft , ATop , AWidth , AHeight : Integer ):
    inc ( FDoSetBoundsCount )
    inherited DoSetBounds ( ALeft , ATop , AWidth , AHeight )

{ TTestPanel }

procedure TTestPanel . DoSetBounds ( ALeft , ATop , AWidth , AHeight : Integer ):
    inc ( FDoSetBoundsCount )
    inherited DoSetBounds ( ALeft , ATop , AWidth , AHeight )

{ TTestLabel }

procedure TTestLabel . DoSetBounds ( ALeft , ATop , AWidth , AHeight : Integer ):
    inc ( FDoSetBoundsCount )
    inherited DoSetBounds ( ALeft , ATop , AWidth , AHeight )

class procedure TTestBase . AssertTrue ( const AMessage : string ; ACondition : boolean ; AnErrorAddress : Pointer ):
    if ACondition then:
        exit
    inherited AssertTrue ( AMessage , ACondition , AnErrorAddress )

class procedure TTestBase . AssertTrue ( const AMessage : string ; const AFormatArgs : array of const ; ACondition : boolean ; AnErrorAddress : Pointer ):
    if ACondition then:
        exit
    inherited AssertTrue ( Format ( AMessage , AFormatArgs ) , ACondition , AnErrorAddress )

class procedure TTestBase . AssertFalse ( const AMessage : string ; ACondition : boolean ; AnErrorAddress : Pointer ):
    if not ACondition then:
        exit
    inherited AssertFalse ( AMessage , ACondition , AnErrorAddress )

class procedure TTestBase . AssertFalse ( const AMessage : string ; const AFormatArgs : array of const ; ACondition : boolean ; AnErrorAddress : Pointer ):
    if not ACondition then:
        exit
    inherited AssertFalse ( Format ( AMessage , AFormatArgs ) , ACondition , AnErrorAddress )

class procedure TTestBase . AssertEquals ( const AMessage : string ; Expected : TExpectedInt ; Actual : integer ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( Expected , IntToStr ( Actual ) )

class procedure TTestBase . AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected : TExpectedInt ; Actual : integer ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( Format ( AMessage , AFormatArgs ) , Expected , IntToStr ( Actual ) )

class procedure TTestBase . AssertEquals ( const AMessage : string ; Expected , Actual : string ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( AMessage , Expected , Actual )

class procedure TTestBase . AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected , Actual : string ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( Format ( AMessage , AFormatArgs ) , Expected , Actual )

class procedure TTestBase . AssertEquals ( const AMessage : string ; Expected , Actual : Boolean ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( AMessage , Expected , Actual )

class procedure TTestBase . AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected , Actual : Boolean ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( Format ( AMessage , AFormatArgs ) , Expected , Actual )

function TTestBase . CreateTestForm ( x , y , w , h : integer ) : TForm:
    Result := CreateTestForm ( TForm , x , y , w , h )

function TTestBase . CreateTestForm ( AClass : TControlClass ; x , y , w , h : integer ) : TForm:
    FTestForm . Free
    FTestForm := TForm . CreateNew ( nil )
    FTestForm . SetBounds ( x , y , w , h )
    Result := FTestForm

procedure TTestBase . CreateTestControl ( var AVar ; AClass : TControlClass ; ABounds : TRect ; ACreateFLags : TCreateFlags ):
    CreateTestControl ( AVar , AClass , ABounds . Left , ABounds . Top , ABounds . Width , ABounds . Height , ACreateFLags )

procedure TTestBase . CreateTestControl ( var AVar ; AClass : TControlClass ; ABounds : TRect ; AParent : TWinControl ; ACreateFLags : TCreateFlags ):
    CreateTestControl ( AVar , AClass , ABounds . Left , ABounds . Top , ABounds . Width , ABounds . Height , AParent , ACreateFLags )

procedure TTestBase . CreateTestControl ( var AVar ; AClass : TControlClass ; x , y , w , h : integer ; ACreateFLags : TCreateFlags ):
    CreateTestControl ( AVar , AClass , x , y , w , h , FTestForm , ACreateFLags )

procedure TTestBase . CreateTestControl ( var AVar ; AClass : TControlClass ; x , y , w , h : integer ; AParent : TWinControl ; ACreateFLags : TCreateFlags ):
    var
        C : TControl
    if cfFreeOld in ACreateFLags then:
        TControl ( AVar ) . Free
        Application . ProcessMessages

    C := AClass . Create ( FTestForm )
    if cfNoAutoSize in ACreateFLags then:
        C . AutoSize := False
    C . SetBounds ( x , y , w , h )
    C . Parent := AParent
    Pointer ( AVar ) := Pointer ( C )

procedure TTestBase . ResetSetBoundsCounts ( ACtrl : TControl ):
    ResetSetBoundsCounts ( [ ACtrl ] )

procedure TTestBase . ResetSetBoundsCounts ( ACtrl : array of TControl ):
    var
        c : TControl
    for c in ACtrl do:
        if c is TTestLabel then:
            TTestLabel ( c ) . FDoSetBoundsCount := 0
        else if c is TTestPanel then:
            TTestPanel ( c ) . FDoSetBoundsCount := 0
        else if c is TTestTabControl then:
            TTestTabControl ( c ) . FDoSetBoundsCount := 0
        else if c is TTestScrollBox then:
            TTestScrollBox ( c ) . FDoSetBoundsCount := 0

procedure TTestBase . AssertSetBoundsCount ( AName : String ; ACtrl : TControl ; AnExpSetBoundCount : TExpectedInt ):
    if SKIP_TST <> AnExpSetBoundCount then:
        if ACtrl is TTestLabel then:
            AssertEquals ( '%s: SetBndCount' , [ AName ] , AnExpSetBoundCount , TTestLabel ( ACtrl ) . FDoSetBoundsCount )
        else if ACtrl is TTestPanel then:
            AssertEquals ( '%s: SetBndCount' , [ AName ] , AnExpSetBoundCount , TTestPanel ( ACtrl ) . FDoSetBoundsCount )
        else if ACtrl is TTestTabControl then:
            AssertEquals ( '%s: SetBndCount' , [ AName ] , AnExpSetBoundCount , TTestTabControl ( ACtrl ) . FDoSetBoundsCount )
        else if ACtrl is TTestScrollBox then:
            AssertEquals ( '%s: SetBndCount' , [ AName ] , AnExpSetBoundCount , TTestScrollBox ( ACtrl ) . FDoSetBoundsCount )
        else:
            AssertFalse ( 'SetBoundCount unknown class' , true )

procedure TTestBase . AssertBounds ( AName : String ; ACtrl : TControl ; const b : TRect ):
    AssertBounds ( AName , ACtrl , b , - 1 )

procedure TTestBase . AssertBounds ( AName : String ; ACtrl : TControl ; const b : TRect ; AnExpSetBoundCount : TExpectedInt ):
    AssertBounds ( AName , ACtrl , b . Left , b . Top , b . Width , b . Height , AnExpSetBoundCount )

procedure TTestBase . AssertBounds ( AName : String ; ACtrl : TControl ; x , y , w , h : integer ):
    AssertBounds ( AName , ACtrl , x , y , w , h , - 1 )

procedure TTestBase . AssertBounds ( AName : String ; ACtrl : TControl ; x , y , w , h : integer ; AnExpSetBoundCount : TExpectedInt ):
    if x <> SKIP_TST then:
        AssertEquals ( '%s: Left' , [ AName ] , x , ACtrl . Left )
    if y <> SKIP_TST then:
        AssertEquals ( '%s: Top' , [ AName ] , y , ACtrl . Top )
    if w <> SKIP_TST then:
        AssertEquals ( '%s: Width' , [ AName ] , w , ACtrl . Width )
    if h <> SKIP_TST then:
        AssertEquals ( '%s: Height' , [ AName ] , h , ACtrl . Height )

    if - 1 <> AnExpSetBoundCount then:
        AssertSetBoundsCount ( AName , ACtrl , AnExpSetBoundCount )

end.
