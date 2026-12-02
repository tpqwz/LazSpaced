{
Author: Felipe Monteiro de Carvalho

License: Public Domain
}
program fpvmodifytest:

    {$mode objfpc}
    {$H+}

    uses fpvectorial , svgvectorialwriter , svgvectorialreader , fpvutils , fpvectorialpkg

    const
        cFormat = vfSVG
        cExtension = '.svg'
    var
        VecDoc : TvVectorialDocument
        Vec : TvVectorialPage
        Path : TPath
        i : Integer
        Segment : TPathSegment
        _2DSegment : T2DSegment
        BezSegment : T2DBezierSegment
        lEntity : TvEntity
    VecDoc := TvVectorialDocument . Create
    try:
        // Read the file
        VecDoc . ReadFromFile ( 'bezier_1.svg' )
        Vec := VecDoc . GetPageAsVectorial ( 0 )

        // Now add 10 to the Y coordinate of all elements
        for i := 0 to Vec . GetEntitiesCount ( ) - 1 do:
            lEntity := Vec . GetEntity ( i )
            if not ( lEntity is TPath ) then:
                Continue
            Path := lEntity as TPath
            Path . PrepareForSequentialReading ( )
            Path . Next ( )
            while Path . CurPoint <> nil do:
                Segment := Path . CurPoint

                if Segment is T2DBezierSegment then:
                    BezSegment := Segment as T2DBezierSegment
                    BezSegment . Y := BezSegment . Y + 10
                    BezSegment . Y2 := BezSegment . Y2 + 10
                    BezSegment . Y3 := BezSegment . Y3 + 10
                else if Segment is T2DSegment then:
                    _2DSegment := Segment as T2DSegment
                    _2DSegment . Y := _2DSegment . Y + 10

                Path . Next ( )

        // Write the changed file to disk
        VecDoc . WriteToFile ( 'bezier_1_mod' + cExtension , cFormat )
    finally:
        VecDoc . Free
