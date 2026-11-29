; RUN: split-file %s %t
; RUN: not --crash llc -mtriple=powerpc64-ibm-xbox360 -mcpu=xenon %t/dynamic.ll -o - 2>&1 | FileCheck %s --check-prefix=DYNAMIC
; RUN: not --crash llc -mtriple=powerpc64-ibm-xbox360 -mcpu=xenon %t/escape.ll -o - 2>&1 | FileCheck %s --check-prefix=ESCAPE
; RUN: not --crash llc -mtriple=powerpc64-ibm-xbox360 -mcpu=xenon %t/probe.ll -o - 2>&1 | FileCheck %s --check-prefix=PROBE
; RUN: not --crash llc -mtriple=powerpc64-ibm-xbox360 -mcpu=xenon %t/huge-align.ll -o - 2>&1 | FileCheck %s --check-prefix=HUGE

; DYNAMIC: Xbox 360 exception handling does not support stack realignment with variable-sized objects
; ESCAPE: Xbox 360 exception handling does not support escaped locals with stack realignment
; PROBE: Xbox 360 exception handling does not support stack realignment with stack probes
; HUGE: Xbox 360 exception handling stack alignment exceeds 32768 bytes

;--- dynamic.ll
declare i32 @__C_specific_handler(...)
declare void @use(ptr)
define void @dynamic(i32 %n) personality ptr @__C_specific_handler {
entry:
  %aligned = alloca i8, align 64
  %dynamic = alloca i8, i32 %n, align 16
  call void @use(ptr %dynamic)
  invoke void @use(ptr %aligned) to label %return unwind label %cleanup
return:
  ret void
cleanup:
  %pad = cleanuppad within none []
  cleanupret from %pad unwind to caller
}

;--- probe.ll
declare i32 @__C_specific_handler(...)
declare void @use(ptr)
define void @probed() personality ptr @__C_specific_handler {
entry:
  %aligned = alloca [8192 x i8], align 64
  invoke void @use(ptr %aligned) to label %return unwind label %cleanup
return:
  ret void
cleanup:
  %pad = cleanuppad within none []
  cleanupret from %pad unwind to caller
}

;--- escape.ll
declare i32 @__C_specific_handler(...)
declare void @use(ptr)
declare void @llvm.localescape(...)
define void @escaped() personality ptr @__C_specific_handler {
entry:
  %aligned = alloca i8, align 64
  call void (...) @llvm.localescape(ptr %aligned)
  invoke void @use(ptr %aligned) to label %return unwind label %cleanup
return:
  ret void
cleanup:
  %pad = cleanuppad within none []
  cleanupret from %pad unwind to caller
}

;--- huge-align.ll
declare i32 @__C_specific_handler(...)
declare void @use(ptr)
define void @huge_align() personality ptr @__C_specific_handler {
entry:
  %aligned = alloca i8, align 65536
  invoke void @use(ptr %aligned) to label %return unwind label %cleanup
return:
  ret void
cleanup:
  %pad = cleanuppad within none []
  cleanupret from %pad unwind to caller
}
