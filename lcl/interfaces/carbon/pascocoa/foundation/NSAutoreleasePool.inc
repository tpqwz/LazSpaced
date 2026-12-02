{%MainUnit Foundation.pas}
{	NSAutoreleasePool.h
	Copyright (c) 1994-2005, Apple, Inc. All rights reserved.
}

{$ifdef HEADER}
{$ifndef NSAUTORELEASEPOOL_PAS_H}
{$define NSAUTORELEASEPOOL_PAS_H}

{$include NSObject.inc}

const
    Str_NSAutoreleasePool = 'NSAutoreleasePool'

    {$endif}
    {$endif}
    {$ifdef CLASSES}
    {$ifndef NSAUTORELEASEPOOL_PAS_C}
    {$define NSAUTORELEASEPOOL_PAS_C}

    {$include NSObject.inc}

    { Extra binding functions }
    //+ (void)addObject:(id)anObject;
    //- (void)addObject:(id)anObject;
    //#if MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4
    //- (void)drain;
    //#endif
    NSAutoreleasePool = class ( NSObject ) public class function getClass : lobjc . id ; override ; public end ; {$endif} {$endif} {$ifdef IMPLEMENTATION} class function NSAutoreleasePool . getClass : lobjc . id ; begin Result := objc_getClass ( Str_NSAutoreleasePool ) ; end ; {$endif}
