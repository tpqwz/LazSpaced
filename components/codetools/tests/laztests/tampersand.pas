{findrefs:9,1;10,61;11,62;4,63;5,94;6,117}
program &tampersand:
    {$mode ObjFPC}
    {$H+}
    {completion:procedure|completion:-1=procedure|completion:+1=procedure|declaration:procedure/procedure}
    uses &procedure

    type
        xyz = integer
        {declaration:procedure/&procedure.var}
        // previous declaration
        {declaration:tampersand/var}
        {declaration:tampersand/var}
        {declaration:tampersand/var}
        {declaration:tampersand/var}
        &var = ( &array , &begin , foo , &bar )
        {declaration:procedure/&procedure.end}
        // previous declaration
        {declaration:tampersand/end}
        {declaration:tampersand/end}
        {declaration:tampersand/end}
        &end = array of ( &abc , def , &uses )
        {declaration:tampersand/program}
        {declaration:tampersand/program}
        &program = set of ( &set , &_ )

        &for = boolean
        &if = class:
            public
            type
                {declaration:tampersand/for}
                // previous declaration
                &for = integer

        &record = record:
            abc : integer
            {declaration:tampersand/if}
            {completion:&for|completion:-1=&for|declaration:tampersand/if.for}
            &array : record x , y , &case : &if . &for ; end

    {completion:&var,xyz|completion:-1=&var,xyz|declaration:tampersand/var}
    {declaration:tampersand/end}
    {completion:&program,xyz|completion:-1=&program,xyz|declaration:tampersand/program}
    function &function ( &type : &var ; &begin : &end ) : &program:
        var
            &then : &var
            &if : &program
        {guesstype:&tampersand/var}
        &then := &type
        {guesstype:&tampersand/program}
        &if := &result

    {completion:&var,xyz|completion:-1=&var,xyz|declaration:tampersand/var}
    {declaration:tampersand/end}
    {completion:&tampersand,&program,xyz|completion:-1=&tampersand,&program,xyz|declaration!:&tampersand}
    {completion:&program,xyz|completion:-1=&program,xyz|declaration:tampersand/program}
    function fun ( &type : &tampersand . &var ; &begin : tampersand . &end ) : &tampersand . &program:
        var
            &then : &var
            &if : &program
        {guesstype:&tampersand/var}
        &then := &type
        {guesstype:&tampersand/program}
        &if := &result

    {declaration:procedure/&procedure.var}
    {declaration:procedure/&procedure.end}
    {declaration!:procedure/&procedure.interface}
    function &name ( &type : &procedure . &var ; &begin : &procedure . &end ) : &procedure . &interface:
        var
            &then : &procedure . &var
            &if : &procedure . &interface
        {guesstype:&procedure/var}
        &then := &type
        {guesstype:&procedure/interface}
        &if := &result

    var
        {completion:&tampersand,&program,xyz|completion:-1=&tampersand,&program,xyz|declaration:tampersand/program}
        &class : &program
        {declaration:tampersand/program}
        fun1 : &tampersand . &program
        {declaration:tampersand/program}
        fun2 : &program
        {declaration!:procedure/&procedure.interface}
        n1 , n2 : &procedure . &interface
        {declaration:tampersand/end}
        &const : &end
        {declaration:tampersand/record}
        &case , cast : &record
        &then : integer
    {guesstype:&tampersand/program}
    {completion:&tampersand,&function,fun,&program,xyz|completion:-1=&tampersand,&function,fun,&program,xyz|completion:+1=&function,fun|declaration!:tampersand/&function}
    {completion:&tampersand,&function,fun,&array,xyz|completion:-1=&tampersand,&function,fun,&array,xyz|completion:+1=&array|declaration!:tampersand/var}
    &class := &function ( &array , &const )
    {completion:&tampersand,&function,fun,&program,xyz|completion:-1=&tampersand,&function,fun,&program,xyz|completion:+1=&function,fun|declaration!:tampersand/fun}
    fun1 := &fun ( &var . &begin , [ &tampersand . &uses , &uses ] )
    fun2 := fun ( &foo , [ def , &def , abc , &abc ] )
    &name ( &procedure . &var . &foo , [ &procedure . &def ] )
    name ( &procedure . &var . foo , [ &procedure . def ] )
    {completion:&procedure,&tampersand,other,more,&program,xyz|completion:-1=&procedure,&tampersand,other,more,&program,xyz|completion:+1=other|declaration!:procedure/&procedure.other}
    n1 := &other ( &procedure . &var . &end , [ &procedure . def ] )
    n2 := other ( &procedure . &var . &end , [ &procedure . &def ] )
    &more ( &procedure . &var . &foo , [ new ] )

    {completion:&case,cast,n1|completion:-1=&case,cast,n1|completion:+1=&case,&const}
    cast . abc := &2
    cast . &abc := 2
    cast . &array := &case . &array
    cast . &array . x := 2
    cast . &array . &case := 2

    {completion:&case,cast,n1|completion:-1=&case,cast,n1|completion:+1=&case,&const}
    &cast . abc := 2
    &cast . &abc := 2
    &cast . &array := &case . &array
    &cast . &array . x := 2
    &cast . &array . &case := 2

    &case . abc := 2
    &case . &abc := &2
    &case . &array := cast . &array
    &case . &array . x := 2
    { TODO: guesstype:tampersand/if.for}
    {completion:&case|completion:-1=&case|completion:+1=&case,&const}
    {completion:&array,abc|completion:-1=&array,abc|completion:+1=&array,abc|declaration:tampersand/record.array}
    {completion:&case,x,y|completion:-1=&case,x,y|completion:+1=&case|declaration:tampersand/record.array.case}
    &then := &case . &array . &case
