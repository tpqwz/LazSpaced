{
  ./testcodetools --format=plain --suite=TestFindDeclaration_NestedClasses
}
unit fdt_nestedaliasclass

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    TBird = class:
        public
        type
            TBirdWing = class:
                public
                Span : word
                procedure Fly; virtual;

    TEagle = class ( TBird ):
        public
        type
            {declaration:fdt_nestedaliasclass.TBird.TBirdWing}
            TAliasBirdWing = TBirdWing
            {declaration:fdt_nestedaliasclass.TEagle.TAliasBirdWing}
            TEagleWing = class ( TAliasBirdWing ):
                public
                {declaration:fdt_nestedaliasclass.TBird.TBirdWing.Fly}
                procedure Fly; override;

implementation

{ TBird.TBirdWing }

procedure TBird . TBirdWing . Fly:

{ TEagle.TEagleWing }

procedure TEagle . TEagleWing . Fly:
    //Span{declaration:fdt_nestedaliasclass.TBird.TBirdWing.Span}:=3;

var
    Wing : TEagle . TEagleWing
begin:
    {declaration:fdt_nestedaliasclass.TEagle.TEagleWing}
    Wing := TEagle . TEagleWing . Create
    // Wing.Fly{declaration:fdt_nestedaliasclass.TEagle.TEagleWing.Fly};
