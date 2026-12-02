program tgeneric_nested:

    {$mode objfpc}
    {$H+}
    {$notes off}

    uses Classes

    type

        TRec0 = record:
            r0a : integer
            r0glob : integer
        TRec1 = record:
            r1a : integer
            r1glob : integer
        TRec2 = record:
            r2a : integer
            r2glob : integer

        { TClass1 }

        TClass1 = class:
            public
            type
                TRec2 = record:
                    r2a : integer
                    r2c1 : integer
                TRec3 = record:
                    r3a : integer
                    r3c1 : integer
                // Only in TBase

        { TClass2 }

        TClass2 = class ( TClass1 ):
            public
            type
                TRec1 = record:
                    r1a : integer
                    r1c2 : integer

        { GEN_Field }

        generic GEN_Field < _F1 > = class:
            public
            type
                T_F1 = _F1
            public
            FField1 : _F1

        (* Generics *)

        { GEN_1 }

        generic GEN_1 < _REC > = class:
            public
            type
                TFld0 = class ( specialize GEN_Field < _REC > ):
                    {declaration:GEN_1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                TFld1 = class ( specialize GEN_Field < TRec1 > ):
                    {declaration:GEN_1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // Global TRec2
                TFld2 = class ( specialize GEN_Field < TRec2 > ):
                    {declaration:GEN_1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
            public
            class var
            {declaration:GEN_1._REC}
            fv : _REC
            public
            {declaration:GEN_1._REC}
            fx : _REC
            procedure Bar

        (* Generics with Base *)

        { GENB_1 }

        generic GENB_1 < _B1 : TObject ; _REC > = class ( _B1 ):
            public
            type
                TFldB0 = class ( specialize GEN_Field < _REC > ):
                    {declaration:GENB_1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // Global (can be specialized to TClass2.TRec1)
                TFldB1 = class ( specialize GEN_Field < TRec1 > ):
                    {declaration:GENB_1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // Global TRec2 (can be specialized to TClass1.TRec2)
                TFldB2 = class ( specialize GEN_Field < TRec2 > ):
                    {declaration:GENB_1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                //TFldB3 = class(specialize GEN_Field<TRec3>)  // not yet known
                //  procedure Foo;
                //end;
            public
            class var
            {declaration:GENB_1._REC}
            fv : _REC
            public
            {declaration:GENB_1._REC}
            fx : _REC
            procedure Bar

        { GENB_2 }

        generic GENB_2 < _B2 : TClass1 ; _REC > = class ( _B2 ):
            public
            type
                TFldB0 = class ( specialize GEN_Field < _REC > ):
                    {declaration:GENB_2._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // Global (can be specialized to TClass2.TRec1)
                TFldB1 = class ( specialize GEN_Field < TRec1 > ):
                    {declaration:GENB_2._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // TClass1.TRec2
                TFldB2 = class ( specialize GEN_Field < TRec2 > ):
                    {declaration:GENB_2._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // TClass1.TRec3
                TFldB3 = class ( specialize GEN_Field < TRec3 > ):
                    {declaration:GENB_2._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
            public
            class var
            {declaration:GENB_2._REC}
            fv : _REC
            public
            {declaration:GENB_2._REC}
            fx : _REC
            procedure Bar

        (* Inherhited Generics *)

        { GENI_1 }

        generic GENI_1 < _IB1 : TObject ; _REC > = class ( specialize GENB_1 < _IB1 , _REC > ):
            public
            type
                TFldI0 = class ( specialize GEN_Field < _REC > ):
                    {declaration:GENI_1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // Global (can be specialized to TClass2.TRec1)
                TFldI1 = class ( specialize GEN_Field < TRec1 > ):
                    {declaration:GENI_1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // Global TRec2
                TFldI2 = class ( specialize GEN_Field < TRec2 > ):
                    {declaration:GENI_1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                //TFldX3 = class(specialize GEN_Field<TRec3>)  // not yet known
                //  procedure Foo;
                //end;
            public
            class var
            {declaration:GENI_1._REC}
            fIv : _REC
            public
            {declaration:GENI_1._REC}
            fIx : _REC
            procedure Bar

        { GENI_2B1 }

        generic GENI_2B1 < _IB2 : TClass1 ; _REC > = class ( specialize GENB_1 < _IB2 , _REC > ):
            public
            type
                TFldI0 = class ( specialize GEN_Field < _REC > ):
                    {declaration:GENI_2B1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // Global (can be specialized to TClass2.TRec1)
                TFldI1 = class ( specialize GEN_Field < TRec1 > ):
                    {declaration:GENI_2B1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // TClass1.TRec2
                TFldI2 = class ( specialize GEN_Field < TRec2 > ):
                    {declaration:GENI_2B1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // TClass1.TRec3
                TFldI3 = class ( specialize GEN_Field < TRec3 > ):
                    {declaration:GENI_2B1._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
            public
            class var
            {declaration:GENI_2B1._REC}
            fIv : _REC
            public
            {declaration:GENI_2B1._REC}
            fIx : _REC
            procedure Bar

        { GENI_2 }

        generic GENI_2 < _IB2 : TClass1 ; _REC > = class ( specialize GENB_2 < _IB2 , _REC > ):
            public
            type
                TFldI0 = class ( specialize GEN_Field < _REC > ):
                    {declaration:GENI_2._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // Global (can be specialized to TClass2.TRec1)
                TFldI1 = class ( specialize GEN_Field < TRec1 > ):
                    {declaration:GENI_2._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // TClass1.TRec2
                TFldI2 = class ( specialize GEN_Field < TRec2 > ):
                    {declaration:GENI_2._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
                // TClass1.TRec3
                TFldI3 = class ( specialize GEN_Field < TRec3 > ):
                    {declaration:GENI_2._REC}
                    fx : _REC
                    {declaration:GEN_Field.T_F1}
                    fy : T_F1
                    procedure Foo
            public
            class var
            {declaration:GENI_2._REC}
            fIv : _REC
            public
            {declaration:GENI_2._REC}
            fIx : _REC
            procedure Bar

        (* specialized classes *)

        (* Gen_1 *)

        TClassG1R0 = class ( specialize Gen_1 < TRec0 > ):
            procedure Abc

        TClassG1R1 = class ( specialize Gen_1 < TRec1 > ):
            procedure Abc

        TClassG1Rb1 = class ( specialize Gen_1 < TClass2 . TRec1 > ):
            procedure Abc

        (* GenB_1 *)

        TClassB1 = class ( specialize GenB_1 < TObject , TRec0 > ):
            procedure Abc

        TClassB1C1 = class ( specialize GenB_1 < TClass1 , TRec0 > ):
            procedure Abc

        TClassB1C2 = class ( specialize GenB_1 < TClass2 , TRec0 > ):
            procedure Abc

        (* GenB_2 *)

        TClassB2C1 = class ( specialize GenB_2 < TClass1 , TRec0 > ):
            procedure Abc

        TClassB2C2 = class ( specialize GenB_2 < TClass2 , TRec0 > ):
            procedure Abc

        (* GenI_1 *)

        TClassI1 = class ( specialize GenI_1 < TObject , TRec0 > ):
            procedure Abc

        TClassI1C1 = class ( specialize GenI_1 < TClass1 , TRec0 > ):
            procedure Abc

        TClassI1C2 = class ( specialize GenI_1 < TClass2 , TRec0 > ):
            procedure Abc

        (* GenI_2B1 *)

        TClassI2bC1 = class ( specialize GenI_2B1 < TClass1 , TRec0 > ):
            procedure Abc

        TClassI2bC2 = class ( specialize GenI_2B1 < TClass2 , TRec0 > ):
            procedure Abc

        (* GenI_2 *)

        TClassI2C1 = class ( specialize GenI_2 < TClass1 , TRec0 > ):
            procedure Abc

        TClassI2C2 = class ( specialize GenI_2 < TClass2 , TRec0 > ):
            procedure Abc

        (* directly specialized classes *)

        (* Gen_1 *)
        TXClassG1R0 = specialize Gen_1 < TRec0 >
        TXClassG1R1 = specialize Gen_1 < TRec1 >
        TXClassG1Rb1 = specialize Gen_1 < TClass2 . TRec1 >

        (* GenB_1 *)
        TXClassB1 = specialize GenB_1 < TObject , TRec0 >
        TXClassB1C1 = specialize GenB_1 < TClass1 , TRec0 >
        TXClassB1C2 = specialize GenB_1 < TClass2 , TRec0 >

        (* GenB_2 *)
        TXClassB2C1 = specialize GenB_2 < TClass1 , TRec0 >
        TXClassB2C2 = specialize GenB_2 < TClass2 , TRec0 >

        (* GenI_1 *)
        TXClassI1 = specialize GenI_1 < TObject , TRec0 >
        TXClassI1C1 = specialize GenI_1 < TClass1 , TRec0 >
        TXClassI1C2 = specialize GenI_1 < TClass2 , TRec0 >

        (* GenI_2B1 *)
        TXClassI2bC1 = specialize GenI_2B1 < TClass1 , TRec0 >
        TXClassI2bC2 = specialize GenI_2B1 < TClass2 , TRec0 >

        (* GenI_2 *)
        TXClassI2C1 = specialize GenI_2 < TClass1 , TRec0 >
        TXClassI2C2 = specialize GenI_2 < TClass2 , TRec0 >

        ////////////////////////////////////////////////////////////////
        ////////////////////////////////////////////////////////////////
        ////////////////////////////////////////////////////////////////

        { GEN_1.TFld0 }

    procedure GEN_1 . TFld0 . Foo:
        var
            {declaration:GEN_1._REC}
            a : _REC
            {declaration:GEN_1.TFld0}
            a0 : TFld0
            {declaration:GEN_1.TFld1}
            a1 : TFld1
            {declaration:GEN_1.TFld2}
            a2 : TFld2
        {declaration:GEN_1.fv}
        {declaration:GEN_1._REC}
        fv := default ( _REC )

        {declaration:GEN_1.TFld0.fy}
        {declaration:GEN_1._REC}
        fy := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:GEN_1._REC}
        FField1 := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GEN_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1}
        a1 . FField1 := default ( TRec1 )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GEN_1.TFld1 }

    procedure GEN_1 . TFld1 . Foo:
        var
            {declaration:GEN_1._REC}
            a : _REC
            //the test finds it and yet we can not jump there
            {declaration:GEN_1.TFld0}
            a0 : TFld0
            {declaration:GEN_1.TFld1}
            a1 : TFld1
            {declaration:GEN_1.TFld2}
            a2 : TFld2
        {declaration:GEN_1.fv}
        {declaration:GEN_1._REC}
        fv := default ( _REC )

        {declaration:GEN_1.TFld1.fy}
        {declaration:TRec1.r1a}
        fy . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        FField1 . r1a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GEN_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GEN_1.TFld2 }

    procedure GEN_1 . TFld2 . Foo:
        var
            {declaration:GEN_1._REC}
            a : _REC
            {declaration:GEN_1.TFld0}
            a0 : TFld0
            {declaration:GEN_1.TFld1}
            a1 : TFld1
            {declaration:GEN_1.TFld2}
            a2 : TFld2
        {declaration:GEN_1.fv}
        {declaration:GEN_1._REC}
        fv := default ( _REC )

        {declaration:GEN_1.TFld2.fy}
        {declaration:TRec2.r2a}
        fy . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        FField1 . r2a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GEN_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GEN_1 }

    procedure GEN_1 . Bar:
        var
            {declaration:GEN_1._REC}
            a : _REC
            {declaration:GEN_1.TFld0}
            a0 : TFld0
            {declaration:GEN_1.TFld1}
            a1 : TFld1
            {declaration:GEN_1.TFld2}
            a2 : TFld2
        {declaration:GEN_1.fv}
        {declaration:GEN_1._REC}
        fv := default ( _REC )
        {declaration:GEN_1.fx}
        {declaration:GEN_1._REC}
        fx := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GEN_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENB_1.TFldB0 }

    procedure GENB_1 . TFldB0 . Foo:
        var
            {declaration:GENB_1._REC}
            a : _REC
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENB_1._REC}
        fv := default ( _REC )

        {declaration:GENB_1.TFldB0.fy}
        {declaration:GENB_1._REC}
        fy := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:GENB_1._REC}
        FField1 := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GENB_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENB_1.TFldB1 }

    procedure GENB_1 . TFldB1 . Foo:
        var
            {declaration:GENB_1._REC}
            a : _REC
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENB_1._REC}
        fv := default ( _REC )

        {declaration:GENB_1.TFldB1.fy}
        {declaration:TRec1.r1a}
        fy . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        FField1 . r1a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENB_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENB_1.TFldB2 }

    procedure GENB_1 . TFldB2 . Foo:
        var
            {declaration:GENB_1._REC}
            a : _REC
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENB_1._REC}
        fv := default ( _REC )

        {declaration:GENB_1.TFldB2.fy}
        {declaration:TRec2.r2a}
        fy . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        FField1 . r2a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENB_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENB_1 }

    procedure GENB_1 . Bar:
        var
            {declaration:GENB_1._REC}
            a : _REC
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENB_1._REC}
        fv := default ( _REC )
        {declaration:GENB_1.fx}
        {declaration:GENB_1._REC}
        fx := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GENB_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENB_2.TFldB0 }

    procedure GENB_2 . TFldB0 . Foo:
        var
            {declaration:GENB_2._REC}
            a : _REC
            {declaration:GENB_2.TFldB0}
            a0 : TFldB0
            {declaration:GENB_2.TFldB1}
            a1 : TFldB1
            {declaration:GENB_2.TFldB2}
            a2 : TFldB2
        {declaration:GENB_2.fv}
        {declaration:GENB_2._REC}
        fv := default ( _REC )

        {declaration:GENB_2.TFldB0.fy}
        {declaration:GENB_2._REC}
        fy := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:GENB_2._REC}
        FField1 := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GENB_2._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENB_2.TFldB1 }

    procedure GENB_2 . TFldB1 . Foo:
        var
            {declaration:GENB_2._REC}
            a : _REC
            {declaration:GENB_2.TFldB0}
            a0 : TFldB0
            {declaration:GENB_2.TFldB1}
            a1 : TFldB1
            {declaration:GENB_2.TFldB2}
            a2 : TFldB2
        {declaration:GENB_2.fv}
        {declaration:GENB_2._REC}
        fv := default ( _REC )

        {declaration:GENB_2.TFldB1.fy}
        {declaration:TRec1.r1a}
        fy . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        FField1 . r1a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENB_2._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENB_2.TFldB2 }

    procedure GENB_2 . TFldB2 . Foo:
        var
            {declaration:GENB_2._REC}
            a : _REC
            {declaration:GENB_2.TFldB0}
            a0 : TFldB0
            {declaration:GENB_2.TFldB1}
            a1 : TFldB1
            {declaration:GENB_2.TFldB2}
            a2 : TFldB2
        {declaration:GENB_2.fv}
        {declaration:GENB_2._REC}
        fv := default ( _REC )

        {declaration:GENB_2.TFldB2.fy}
        {declaration:TClass1.TRec2.r2a}
        fy . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        FField1 . r2a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENB_2._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENB_2.TFldB3 }

    procedure GENB_2 . TFldB3 . Foo:
        var
            {declaration:GENB_2._REC}
            a : _REC
            {declaration:GENB_2.TFldB0}
            a0 : TFldB0
            {declaration:GENB_2.TFldB1}
            a1 : TFldB1
            {declaration:GENB_2.TFldB2}
            a2 : TFldB2
        {declaration:GENB_2.fv}
        {declaration:GENB_2._REC}
        fv := default ( _REC )

        {declaration:GENB_2.TFldB3.fy}
        {declaration:TClass1.TRec3.r3a}
        fy . r3a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec3.r3a}
        FField1 . r3a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENB_2._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENB_2 }

    procedure GENB_2 . Bar:
        var
            {declaration:GENB_2._REC}
            a : _REC
            {declaration:GENB_2.TFldB0}
            a0 : TFldB0
            {declaration:GENB_2.TFldB1}
            a1 : TFldB1
            {declaration:GENB_2.TFldB2}
            a2 : TFldB2
        {declaration:GENB_2.fv}
        {declaration:GENB_2._REC}
        fv := default ( _REC )
        {declaration:GENB_2.fx}
        {declaration:GENB_2._REC}
        fx := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GENB_2._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_1.TFldI0 }

    procedure GENI_1 . TFldI0 . Foo:
        var
            {declaration:GENI_1._REC}
            a : _REC
            {declaration:GENI_1.TFldI0}
            b0 : TFldI0
            {declaration:GENI_1.TFldI1}
            b1 : TFldI1
            {declaration:GENI_1.TFldI2}
            b2 : TFldI2
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENI_1._REC}
        fv := default ( _REC )
        {declaration:GENI_1.fIv}
        {declaration:GENI_1._REC}
        fIv := default ( _REC )

        {declaration:GENI_1.TFldI0.fy}
        {declaration:GENI_1._REC}
        fy := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:GENI_1._REC}
        FField1 := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GENI_1._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_1.TFldI1 }

    procedure GENI_1 . TFldI1 . Foo:
        var
            {declaration:GENI_1._REC}
            a : _REC
            {declaration:GENI_1.TFldI0}
            b0 : TFldI0
            {declaration:GENI_1.TFldI1}
            b1 : TFldI1
            {declaration:GENI_1.TFldI2}
            b2 : TFldI2
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENI_1._REC}
        fv := default ( _REC )
        {declaration:GENI_1.fIv}
        {declaration:GENI_1._REC}
        fIv := default ( _REC )

        {declaration:GENI_1.TFldI1.fy}
        {declaration:TRec1.r1a}
        fy . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        FField1 . r1a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENI_1._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_1.TFldI2 }

    procedure GENI_1 . TFldI2 . Foo:
        var
            {declaration:GENI_1._REC}
            a : _REC
            {declaration:GENI_1.TFldI0}
            b0 : TFldI0
            {declaration:GENI_1.TFldI1}
            b1 : TFldI1
            {declaration:GENI_1.TFldI2}
            b2 : TFldI2
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENI_1._REC}
        fv := default ( _REC )
        {declaration:GENI_1.fIv}
        {declaration:GENI_1._REC}
        fIv := default ( _REC )

        {declaration:GENI_1.TFldI2.fy}
        {declaration:TRec2.r2a}
        fy . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        FField1 . r2a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENI_1._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_1 }

    procedure GENI_1 . Bar:
        var
            {declaration:GENI_1._REC}
            a : _REC
            {declaration:GENI_1.TFldI0}
            b0 : TFldI0
            {declaration:GENI_1.TFldI1}
            b1 : TFldI1
            {declaration:GENI_1.TFldI2}
            b2 : TFldI2
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENI_1._REC}
        fv := default ( _REC )
        {declaration:GENI_1.fIv}
        {declaration:GENI_1._REC}
        fIv := default ( _REC )
        {declaration:GENB_1.fx}
        {declaration:GENI_1._REC}
        fx := default ( _REC )
        {declaration:GENI_1.fIx}
        {declaration:GENI_1._REC}
        fIx := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GENI_1._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_2B1.TFldI0 }

    procedure GENI_2B1 . TFldI0 . Foo:
        var
            {declaration:GENI_2B1._REC}
            a : _REC
            {declaration:GENI_2B1.TFldI0}
            b0 : TFldI0
            {declaration:GENI_2B1.TFldI1}
            b1 : TFldI1
            {declaration:GENI_2B1.TFldI2}
            b2 : TFldI2
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENI_2B1._REC}
        fv := default ( _REC )

        {declaration:GENI_2B1.TFldI0.fy}
        {declaration:GENI_2B1._REC}
        fy := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2B1._REC}
        FField1 := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GENI_2B1._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2B1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_2B1.TFldI1 }

    procedure GENI_2B1 . TFldI1 . Foo:
        var
            {declaration:GENI_2B1._REC}
            a : _REC
            {declaration:GENI_2B1.TFldI0}
            b0 : TFldI0
            {declaration:GENI_2B1.TFldI1}
            b1 : TFldI1
            {declaration:GENI_2B1.TFldI2}
            b2 : TFldI2
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENI_2B1._REC}
        fv := default ( _REC )
        {declaration:GENI_2B1.fIv}
        {declaration:GENI_2B1._REC}
        fIv := default ( _REC )

        {declaration:GENI_2B1.TFldI1.fy}
        {declaration:TRec1.r1a}
        fy . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        FField1 . r1a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENI_2B1._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2B1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_2B1.TFldI2 }

    procedure GENI_2B1 . TFldI2 . Foo:
        var
            {declaration:GENI_2B1._REC}
            a : _REC
            {declaration:GENI_2B1.TFldI0}
            b0 : TFldI0
            {declaration:GENI_2B1.TFldI1}
            b1 : TFldI1
            {declaration:GENI_2B1.TFldI2}
            b2 : TFldI2
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENI_2B1._REC}
        fv := default ( _REC )

        {declaration:GENI_2B1.TFldI2.fy}
        {declaration:TClass1.TRec2.r2a}
        fy . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        FField1 . r2a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENI_2B1._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2B1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_2B1.TFldI3 }

    procedure GENI_2B1 . TFldI3 . Foo:
        var
            {declaration:GENI_2B1._REC}
            a : _REC
            {declaration:GENI_2B1.TFldI0}
            b0 : TFldI0
            {declaration:GENI_2B1.TFldI1}
            b1 : TFldI1
            {declaration:GENI_2B1.TFldI2}
            b2 : TFldI2
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENI_2B1._REC}
        fv := default ( _REC )

        {declaration:GENI_2B1.TFldI3.fy}
        {declaration:TClass1.TRec3.r3a}
        fy . r3a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec3.r3a}
        FField1 . r3a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENI_2B1._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2B1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_2B1 }

    procedure GENI_2B1 . Bar:
        var
            {declaration:GENI_2B1._REC}
            a : _REC
            {declaration:GENI_2B1.TFldI0}
            b0 : TFldI0
            {declaration:GENI_2B1.TFldI1}
            b1 : TFldI1
            {declaration:GENI_2B1.TFldI2}
            b2 : TFldI2
            {declaration:GENB_1.TFldB0}
            a0 : TFldB0
            {declaration:GENB_1.TFldB1}
            a1 : TFldB1
            {declaration:GENB_1.TFldB2}
            a2 : TFldB2
        {declaration:GENB_1.fv}
        {declaration:GENI_2B1._REC}
        fv := default ( _REC )
        {declaration:GENI_2B1.fIv}
        {declaration:GENI_2B1._REC}
        fIv := default ( _REC )
        {declaration:GENB_1.fx}
        {declaration:GENI_2B1._REC}
        fx := default ( _REC )
        {declaration:GENI_2B1.fIx}
        {declaration:GENI_2B1._REC}
        fIx := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GENI_2B1._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2B1._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_2.TFldI0 }

    procedure GENI_2 . TFldI0 . Foo:
        var
            {declaration:GENI_2._REC}
            a : _REC
            {declaration:GENI_2.TFldI0}
            b0 : TFldI0
            {declaration:GENI_2.TFldI1}
            b1 : TFldI1
            {declaration:GENI_2.TFldI2}
            b2 : TFldI2
            {declaration:GENB_2.TFldB0}
            a0 : TFldB0
            {declaration:GENB_2.TFldB1}
            a1 : TFldB1
            {declaration:GENB_2.TFldB2}
            a2 : TFldB2
        {declaration:GENB_2.fv}
        {declaration:GENI_2._REC}
        fv := default ( _REC )
        {declaration:GENI_2.fIv}
        {declaration:GENI_2._REC}
        fIv := default ( _REC )

        {declaration:GENI_2.TFldI0.fy}
        {declaration:GENI_2._REC}
        fy := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2._REC}
        FField1 := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GENI_2._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_2.TFldI1 }

    procedure GENI_2 . TFldI1 . Foo:
        var
            {declaration:GENI_2._REC}
            a : _REC
            {declaration:GENI_2.TFldI0}
            b0 : TFldI0
            {declaration:GENI_2.TFldI1}
            b1 : TFldI1
            {declaration:GENI_2.TFldI2}
            b2 : TFldI2
            {declaration:GENB_2.TFldB0}
            a0 : TFldB0
            {declaration:GENB_2.TFldB1}
            a1 : TFldB1
            {declaration:GENB_2.TFldB2}
            a2 : TFldB2
        {declaration:GENB_2.fv}
        {declaration:GENI_2._REC}
        fv := default ( _REC )
        {declaration:GENI_2.fIv}
        {declaration:GENI_2._REC}
        fIv := default ( _REC )

        {declaration:GENI_2.TFldI1.fy}
        {declaration:TRec1.r1a}
        fy . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        FField1 . r1a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENI_2._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_2.TFldI2 }

    procedure GENI_2 . TFldI2 . Foo:
        var
            {declaration:GENI_2._REC}
            a : _REC
            {declaration:GENI_2.TFldI0}
            b0 : TFldI0
            {declaration:GENI_2.TFldI1}
            b1 : TFldI1
            {declaration:GENI_2.TFldI2}
            b2 : TFldI2
            {declaration:GENB_2.TFldB0}
            a0 : TFldB0
            {declaration:GENB_2.TFldB1}
            a1 : TFldB1
            {declaration:GENB_2.TFldB2}
            a2 : TFldB2
        {declaration:GENB_2.fv}
        {declaration:GENI_2._REC}
        fv := default ( _REC )
        {declaration:GENI_2.fIv}
        {declaration:GENI_2._REC}
        fIv := default ( _REC )

        {declaration:GENI_2.TFldI2.fy}
        {declaration:TClass1.TRec2.r2a}
        fy . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        FField1 . r2a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENI_2._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_2.TFldI3 }

    procedure GENI_2 . TFldI3 . Foo:
        var
            {declaration:GENI_2._REC}
            a : _REC
            {declaration:GENI_2.TFldI0}
            b0 : TFldI0
            {declaration:GENI_2.TFldI1}
            b1 : TFldI1
            {declaration:GENI_2.TFldI2}
            b2 : TFldI2
            {declaration:GENB_2.TFldB0}
            a0 : TFldB0
            {declaration:GENB_2.TFldB1}
            a1 : TFldB1
            {declaration:GENB_2.TFldB2}
            a2 : TFldB2
        {declaration:GENB_2.fv}
        {declaration:GENI_2._REC}
        fv := default ( _REC )

        {declaration:GENI_2.TFldI3.fy}
        {declaration:TClass1.TRec3.r3a}
        fy . r3a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec3.r3a}
        FField1 . r3a := 1

        {declaration:GEN_Field.FField1}
        {declaration:GENI_2._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { GENI_2 }

    procedure GENI_2 . Bar:
        var
            {declaration:GENI_2._REC}
            a : _REC
            {declaration:GENI_2.TFldI0}
            b0 : TFldI0
            {declaration:GENI_2.TFldI1}
            b1 : TFldI1
            {declaration:GENI_2.TFldI2}
            b2 : TFldI2
            {declaration:GENB_2.TFldB0}
            a0 : TFldB0
            {declaration:GENB_2.TFldB1}
            a1 : TFldB1
            {declaration:GENB_2.TFldB2}
            a2 : TFldB2
        {declaration:GENB_2.fv}
        {declaration:GENI_2._REC}
        fv := default ( _REC )
        {declaration:GENI_2.fIv}
        {declaration:GENI_2._REC}
        fIv := default ( _REC )
        {declaration:GENB_2.fx}
        {declaration:GENI_2._REC}
        fx := default ( _REC )
        {declaration:GENI_2.fIx}
        {declaration:GENI_2._REC}
        fIx := default ( _REC )

        {declaration:GEN_Field.FField1}
        {declaration:GENI_2._REC}
        b0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        b1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        b2 . FField1 . r2a := 1
        {declaration:GEN_Field.FField1}
        {declaration:GENI_2._REC}
        a0 . FField1 := default ( _REC )
        {declaration:GEN_Field.FField1}
        {declaration:TRec1.r1a}
        a1 . FField1 . r1a := 1
        {declaration:GEN_Field.FField1}
        {declaration:TClass1.TRec2.r2a}
        a2 . FField1 . r2a := 1

    { TClassG1R0 }

    procedure TClassG1R0 . Abc:

    { TClassG1R1 }

    procedure TClassG1R1 . Abc:

    { TClassG1Rb1 }

    procedure TClassG1Rb1 . Abc:

    { TClassB1 }

    procedure TClassB1 . Abc:

    { TClassB1C1 }

    procedure TClassB1C1 . Abc:

    { TClassB1C2 }

    procedure TClassB1C2 . Abc:

    { TClassB2C1 }

    procedure TClassB2C1 . Abc:

    { TClassB2C2 }

    procedure TClassB2C2 . Abc:

    { TClassI1 }

    procedure TClassI1 . Abc:

    { TClassI1C1 }

    procedure TClassI1C1 . Abc:

    { TClassI1C2 }

    procedure TClassI1C2 . Abc:

    { TClassI2bC1 }

    procedure TClassI2bC1 . Abc:

    { TClassI2bC2 }

    procedure TClassI2bC2 . Abc:

    { TClassI2C1 }

    procedure TClassI2C1 . Abc:

    { TClassI2C2 }

    procedure TClassI2C2 . Abc:
