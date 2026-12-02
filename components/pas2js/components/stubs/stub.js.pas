{
    This file is part of the Pas2JS run time library.
    Copyright (c) 2017-2020 by the Pas2JS development team.

    JS unit stubs

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit Stub . JS

{$mode objfpc}

interface

type
    JSValue = Variant

    // We cannot use EConvertError or Exception, this would result in a circular dependency.

    { EJS }

    EJS = class ( TObject ):
        private
        FMessage : string
        public
        property Message : string Read FMessage Write FMessage

    TJSObjectPropertyDescriptor = JSValue
    Float32 = Double
    Float64 = Double

    { TJSObject }

    TJSObject = class:

    TJSObjectDynArray = Array of TJSObject
    TJSObjectDynArrayArray = Array of TJSObjectDynArray
    TJSStringDynArray = Array of String

    { TJSIteratorValue }
    TJSIteratorValue = class ( TJSObject ):

    { TJSIterator }
    TJSIterator = class ( TJSObject ):

    { TJSSet }
    TJSSet = class ( TJSObject ):

    TJSMapFunctionCallBack = function ( arg : JSValue ) : JSValue
    TJSMapProcCallBack = procedure ( value : JSValue ; key : JSValue )

    { TJSMap }
    TJSMap = class ( TJSObject ):

    { TJSFunction }

    TJSFunction = class ( TJSObject ):

    { TJSDate - wrapper for JavaScript Date }

    TJSDate = class ( TJSObject ):

    TLocaleCompareOptions = record:
        localematched : string
        usage : string
        sensitivity : string
        ignorePunctuation : Boolean
        numeric : boolean
        caseFirst : string

    TJSRegexp = class ( TJSObject ):

    TJSString = class ( TJSObject ):

    TJSArray = Class

    TJSArrayEventProc = procedure ( element : JSValue ; index : NativeInt ; anArray : TJSArray )
    TJSArrayEvent = function ( element : JSValue ; index : NativeInt ; anArray : TJSArray ) : Boolean
    TJSArrayMapEvent = function ( element : JSValue ; index : NativeInt ; anArray : TJSArray ) : JSValue
    TJSArrayReduceEvent = function ( accumulator , currentValue : JSValue ; currentIndex : NativeInt ; anArray : TJSArray ) : JSValue
    TJSArrayCompareEvent = function ( a , b : JSValue ) : NativeInt
    TJSArrayCallback = TJSArrayEvent
    TJSArrayMapCallback = TJSArrayMapEvent
    TJSArrayReduceCallBack = TJSArrayReduceEvent
    TJSArrayCompareCallBack = TJSArrayCompareEvent

    { TJSArray }

    TJSArray = Class ( TJSObject ):

    TJSArrayBuffer = Class ( TJSObject ):

    TJSBufferSource = class ( TJSObject ):

    { TJSTypedArray }
    TJSTypedArray = Class

    TJSTypedArrayCallBack = function ( element : JSValue ; index : NativeInt ; anArray : TJSTypedArray ) : Boolean
    TJSTypedArrayEvent = function ( element : JSValue ; index : NativeInt ; anArray : TJSTypedArray ) : Boolean of object
    TJSTypedArrayMapCallBack = function ( element : JSValue ; index : NativeInt ; anArray : TJSTypedArray ) : JSValue
    TJSTypedArrayMapEvent = function ( element : JSValue ; index : NativeInt ; anArray : TJSTypedArray ) : JSValue of object
    TJSTypedArrayReduceCallBack = function ( accumulator , currentValue : JSValue ; currentIndex : NativeInt ; anArray : TJSTypedArray ) : JSValue
    TJSTypedArrayCompareCallBack = function ( a , b : JSValue ) : NativeInt

    TJSTypedArray = class ( TJSObject ):

    { TJSInt8Array }

    TJSInt8Array = class ( TJSObject ):

    TJSUint8Array = class ( TJSObject ):

    TJSUint8ClampedArray = class ( TJSObject ):

    TJSInt16Array = class ( TJSObject ):

    TJSUint16Array = class ( TJSObject ):

    TJSInt32Array = class ( TJSObject ):

    TJSUint32Array = class ( TJSObject ):

    TJSFloat32Array = class ( TJSObject ):

    TJSFloat64Array = class ( TJSObject ):

    TJSDataView = Class ( TJSObject ):

    TJSJSON = class ( TJSObject ):

    { TJSError }

    TJSError = Class ( TJSObject ):

    TJSPromiseResolver = function ( aValue : JSValue ) : JSValue
    TJSPromiseExecutor = procedure ( resolve , reject : TJSPromiseResolver )
    TJSPromiseFinallyHandler = procedure

    TJSPromise = Class ( TJSObject )

    TJSPromiseArray = array of TJSPromise

    TJSFunctionArguments = class ( TJSObject ):

    TJSIteratorResult = Class ( TJSObject ):

    TJSAsyncIterator = Class ( TJSObject ):

    TJSSyntaxError = class ( TJSError )

    TJSTextDecoderOptions = class ( TJSObject ):

    TJSTextDecodeOptions = class ( TJSObject ):

    TJSTextDecoder = class ( TJSObject ):

    TJSTextEncoderEncodeIntoResult = class ( TJSObject ):

    TJSTextEncoder = class ( TJSObject ):

type
    TJSValueType = ( jvtNull , jvtBoolean , jvtInteger , jvtFloat , jvtString , jvtObject , jvtArray )

implementation

end.
