{
  ./testcodetools --format=plain --suite=TestFindDeclaration_Generics_FindDeclaration
}
program fdt_generics_finddeclaration:

    {$mode objfpc}
    {$H+}

    type

        { TEnumerator }

        generic TEnumerator < T > = class abstract:
            public
            property Current : T read DoGetCurrent

        { TEnumerable }

        generic TEnumerable < T > = class abstract:
            public
            function GetEnumerator : specialize TEnumerator < T >; virtual; abstract;

        { TEnumerableWithPointers }

        generic TEnumerableWithPointers < T > = class ( specialize TEnumerable < T > ):

        { TCustomList }

        generic TCustomList < T > = class abstract ( specialize TEnumerableWithPointers < T > ):

        { TCustomListEnumerator }

        generic TCustomListEnumerator < T > = class abstract ( specialize TEnumerator < T > ):
            protected
            function GetCurrent : T; virtual; abstract;

        { TCustomListWithPointers }

        generic TCustomListWithPointers < T > = class ( specialize TCustomList < T > ):

        { TListP1 }

        generic TListP1 < B , B2 , B3 > = class ( specialize TCustomListWithPointers < B > ):
            private
            function GetItem ( Index : SizeInt ) : B
            procedure SetItem ( Index : SizeInt ; AValue : B )
            public
            type
                TEnumerator = class ( specialize TCustomListEnumerator < B > )
            function GetEnumerator : TEnumerator; virtual; abstract;
            property Items [ Index : SizeInt ] : B read GetItem write SetItem
            default

        { TListP2 }

        generic TListP2 < B2 , B , B3 > = class ( specialize TCustomListWithPointers < B > ):
            private
            function GetItem ( Index : SizeInt ) : B
            procedure SetItem ( Index : SizeInt ; AValue : B )
            public
            type
                TEnumerator = class ( specialize TCustomListEnumerator < B > )
            function GetEnumerator : TEnumerator; virtual; abstract;
            property Items [ Index : SizeInt ] : B read GetItem write SetItem
            default

        { TListP3 }

        generic TListP3 < B2 , B3 , B > = class ( specialize TCustomListWithPointers < B > ):
            private
            function GetItem ( Index : SizeInt ) : B
            procedure SetItem ( Index : SizeInt ; AValue : B )
            public
            type
                TEnumerator = class ( specialize TCustomListEnumerator < B > )
            function GetEnumerator : TEnumerator; virtual; abstract;
            property Items [ Index : SizeInt ] : B read GetItem write SetItem
            default

        generic TObjectListP1_1 < A : class ; A2 , A3 > = class ( specialize TListP1 < A , A2 , A3 > ):
        generic TObjectListP1_2 < A : class ; A2 , A3 > = class ( specialize TListP2 < A2 , A , A3 > ):
        generic TObjectListP1_3 < A : class ; A2 , A3 > = class ( specialize TListP3 < A2 , A3 , A > ):

        generic TObjectListP2_1 < A2 ; A : class ; A3 > = class ( specialize TListP1 < A , A2 , A3 > ):
        generic TObjectListP2_2 < A2 ; A : class ; A3 > = class ( specialize TListP2 < A2 , A , A3 > ):
        generic TObjectListP2_3 < A2 ; A : class ; A3 > = class ( specialize TListP3 < A2 , A3 , A > ):

        generic TObjectListP3_1 < A2 , A3 ; A : class > = class ( specialize TListP1 < A , A2 , A3 > ):
        generic TObjectListP3_2 < A2 , A3 ; A : class > = class ( specialize TListP2 < A2 , A , A3 > ):
        generic TObjectListP3_3 < A2 , A3 ; A : class > = class ( specialize TListP3 < A2 , A3 , A > ):

        XYZ = Integer

        TObj = class:
            X : XYZ
            Y : Integer
            function Z : String
        TObj1 = class:
        TObj2 = class:

        TOL_P1_1 = specialize TObjectListP1_1 < TObj , TObj1 , TObj2 >
        TOL_P1_2 = specialize TObjectListP1_2 < TObj , TObj1 , TObj2 >
        TOL_P1_3 = specialize TObjectListP1_3 < TObj , TObj1 , TObj2 >
        TOL_P2_1 = specialize TObjectListP2_1 < TObj1 , TObj , TObj2 >
        TOL_P2_2 = specialize TObjectListP2_2 < TObj1 , TObj , TObj2 >
        TOL_P2_3 = specialize TObjectListP2_3 < TObj1 , TObj , TObj2 >
        TOL_P3_1 = specialize TObjectListP3_1 < TObj1 , TObj2 , TObj >
        TOL_P3_2 = specialize TObjectListP3_2 < TObj1 , TObj2 , TObj >
        TOL_P3_3 = specialize TObjectListP3_3 < TObj1 , TObj2 , TObj >
        TOL_2 = class ( specialize TObjectListP1_1 < TObj , TObj1 , TObj2 > )
        TOL_3 = TOL_2
        TOL_4 = class ( TOL_2 )

        generic TArray < T > = array of T

    var
        OL_P1_1 : TOL_P1_1
        OL_P1_2 : TOL_P1_2
        OL_P1_3 : TOL_P2_3
        OL_P2_1 : TOL_P2_1
        OL_P2_2 : TOL_P2_2
        OL_P2_3 : TOL_P2_3
        OL_P3_1 : TOL_P3_1
        OL_P3_2 : TOL_P3_2
        OL_P3_3 : TOL_P3_3
        OL2 : TOL_2
        OL3 : TOL_3
        OL4 : TOL_4
        A : specialize TArray < TObj >

    function TListP1 . GetItem ( Index : SizeInt ) : B:

    procedure TListP1 . SetItem ( Index : SizeInt ; AValue : B ):

    function TListP2 . GetItem ( Index : SizeInt ) : B:

    procedure TListP2 . SetItem ( Index : SizeInt ; AValue : B ):

    function TListP3 . GetItem ( Index : SizeInt ) : B:

    procedure TListP3 . SetItem ( Index : SizeInt ; AValue : B ):

    function TObj . Z : String:

    {declaration:TObj.X}
    o_p1_1_x := OL_P1_1 [ 0 ] . X
    {declaration:TObj.Y}
    o_p1_1_y := OL_P1_1 [ 0 ] . Y
    {declaration:TObj.Z}
    o_p1_1_z := OL_P1_1 [ 0 ] . Z
    {declaration:TObj.X}
    o_p1_2_x := OL_P1_2 [ 0 ] . X
    {declaration:TObj.Y}
    o_p1_2_y := OL_P1_2 [ 0 ] . Y
    {declaration:TObj.Z}
    o_p1_2_z := OL_P1_2 [ 0 ] . Z
    {declaration:TObj.X}
    o_p1_3_x := OL_P1_3 [ 0 ] . X
    {declaration:TObj.Y}
    o_p1_3_y := OL_P1_3 [ 0 ] . Y
    {declaration:TObj.Z}
    o_p1_3_z := OL_P1_3 [ 0 ] . Z
    {declaration:TObj.X}
    o_p2_1_x := OL_P2_1 [ 0 ] . X
    {declaration:TObj.Y}
    o_p2_1_y := OL_P2_1 [ 0 ] . Y
    {declaration:TObj.Z}
    o_p2_1_z := OL_P2_1 [ 0 ] . Z
    {declaration:TObj.X}
    o_p2_2_x := OL_P2_2 [ 0 ] . X
    {declaration:TObj.Y}
    o_p2_2_y := OL_P2_2 [ 0 ] . Y
    {declaration:TObj.Z}
    o_p2_2_z := OL_P2_2 [ 0 ] . Z
    {declaration:TObj.X}
    o_p2_3_x := OL_P2_3 [ 0 ] . X
    {declaration:TObj.Y}
    o_p2_3_y := OL_P2_3 [ 0 ] . Y
    {declaration:TObj.Z}
    o_p2_3_z := OL_P2_3 [ 0 ] . Z
    {declaration:TObj.X}
    o_p3_1_x := OL_P3_1 [ 0 ] . X
    {declaration:TObj.Y}
    o_p3_1_y := OL_P3_1 [ 0 ] . Y
    {declaration:TObj.Z}
    o_p3_1_z := OL_P3_1 [ 0 ] . Z
    {declaration:TObj.X}
    o_p3_2_x := OL_P3_2 [ 0 ] . X
    {declaration:TObj.Y}
    o_p3_2_y := OL_P3_2 [ 0 ] . Y
    {declaration:TObj.Z}
    o_p3_2_z := OL_P3_2 [ 0 ] . Z
    {declaration:TObj.X}
    o_p3_3_x := OL_P3_3 [ 0 ] . X
    {declaration:TObj.Y}
    o_p3_3_y := OL_P3_3 [ 0 ] . Y
    {declaration:TObj.Z}
    o_p3_3_z := OL_P3_3 [ 0 ] . Z
    {declaration:TObj.X}
    o2_x := OL2 [ 0 ] . X
    {declaration:TObj.Y}
    o2_y := OL2 [ 0 ] . Y
    {declaration:TObj.Z}
    o2_z := OL2 [ 0 ] . Z
    {declaration:TObj.X}
    o3_x := OL3 [ 0 ] . X
    {declaration:TObj.Y}
    o3_y := OL3 [ 0 ] . Y
    {declaration:TObj.Z}
    o3_z := OL3 [ 0 ] . Z
    {declaration:TObj.X}
    o4_x := OL4 [ 0 ] . X
    {declaration:TObj.Y}
    o4_y := OL4 [ 0 ] . Y
    {declaration:TObj.Z}
    o4_z := OL4 [ 0 ] . Z
    {declaration:TObj.X}
    o_x := A [ 0 ] . X
    {declaration:TObj.Y}
    o_y := A [ 0 ] . Y
    {declaration:TObj.Z}
    o_z := A [ 0 ] . Z
