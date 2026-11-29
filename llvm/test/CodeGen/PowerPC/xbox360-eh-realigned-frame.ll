; RUN: llc -mtriple=powerpc64-ibm-xbox360 -mcpu=xenon %s -o - | FileCheck %s --check-prefixes=CHECK,CPP
; RUN: sed 's/__CxxFrameHandler/__C_specific_handler/g' %s | llc -mtriple=powerpc64-ibm-xbox360 -mcpu=xenon -o - | FileCheck %s --check-prefixes=CHECK,SEH

; CHECK-LABEL: realigned_frame:
; CHECK: mr 30, 1
; CHECK: clrldi 12, 1, 59
; CHECK: subfic 12, 12, -[[SIZE:[0-9]+]]
; CHECK: stwux 1, 1, 12
; CHECK: mr 31, 1
; CHECK: addi 3, 31, [[OFFSET:[0-9]+]]
; CHECK: bl use
; CHECK: mr 1, 30
; CHECK: .section .xseh
; CHECK: .long [[SIZE]]
; CPP: .long 1280
; SEH: .long 1284
; CHECK: # %cleanup
; CHECK: std 31, -16(1)
; CHECK: rldicr 31, 12, 0, 58
; CHECK: addi 31, 31, -[[SIZE]]
; CHECK: stwu 1, -[[FUNCLET_SIZE:[0-9]+]](1)
; CHECK: ld 3, {{[0-9]+}}(31)
; CHECK: bl use
; CHECK: addi 1, 1, [[FUNCLET_SIZE]]
; CHECK: .section .xseh
; CHECK: .long [[SIZE]]
; CHECK: .long 1281

declare i32 @__CxxFrameHandler(...)
declare void @use(ptr)
define void @realigned_frame() #0 personality ptr @__CxxFrameHandler {
entry:
  %object = alloca i8, align 32
  invoke void @use(ptr %object) to label %return unwind label %cleanup
return:
  ret void
cleanup:
  %pad = cleanuppad within none []
  call void @use(ptr %object) [ "funclet"(token %pad) ]
  cleanupret from %pad unwind to caller
}

attributes #0 = { "xbox360-libunwind" }
