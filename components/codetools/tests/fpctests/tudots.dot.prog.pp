{%fail}
{%norun}
program tudots . dot . prog:

    {$mode delphi}

    {declaration:tudots}
    uses tudots

    // this must fail because we have a namespace tudots.dot and it has no unit test
    { todo declaration:tudots.dot.test}
    tudots . dot . test := 1
