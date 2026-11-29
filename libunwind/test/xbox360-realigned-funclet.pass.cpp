//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

// REQUIRES: target={{.*xbox360.*}}
// ADDITIONAL_COMPILE_FLAGS: -mxbox360-libunwind

#undef NDEBUG
#include <assert.h>
#include <stdint.h>
#include <stdlib.h>
#include <unwind.h>

extern "C" int DbgPrint(const char *, ...);

static _Unwind_Exception exception;
static unsigned finallyCalls;
static unsigned deletedExceptions;

static void deleteException(_Unwind_Reason_Code, _Unwind_Exception *) {
  ++deletedExceptions;
}

__attribute__((noinline)) static void touch(volatile char *object) {
  assert((reinterpret_cast<uintptr_t>(object) & 63) == 0);
  *object = 42;
}

__attribute__((noinline)) static void realignedFrame(bool raise) {
  alignas(64) volatile char object[64];
  touch(object);
  __try {
    if (raise) {
      _Unwind_RaiseException(&exception);
      abort();
    }
  } __finally {
    ++finallyCalls;
  }
  assert(object[0] == 42);
}

int main() {
  exception.exception_cleanup = deleteException;
  realignedFrame(false);
  assert(finallyCalls == 1);
  __try {
    realignedFrame(true);
    abort();
  } __except (1) {
    assert(finallyCalls == 2);
  }
  assert(deletedExceptions == 1);
  DbgPrint("xbox360 realigned funclet: PASS\n");
}
