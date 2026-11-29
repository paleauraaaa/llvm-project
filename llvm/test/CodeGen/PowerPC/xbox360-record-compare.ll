; RUN: llc -mtriple=powerpc64-ibm-xbox360 -mcpu=xenon -O1 -verify-machineinstrs < %s | FileCheck %s
; RUN: llc -mtriple=powerpc64-ibm-xbox360 -mcpu=xenon -O2 -verify-machineinstrs < %s | FileCheck %s

declare void @fail()
declare i64 @llvm.ctlz.i64(i64, i1 immarg)

define void @normalize(ptr %out, i64 %value) {
; CHECK-LABEL: normalize:
; CHECK: sld [[RESULT:[0-9]+]],
; CHECK: cmpdi {{([0-9]+, )?}}[[RESULT]], 0
  %shift = call i64 @llvm.ctlz.i64(i64 %value, i1 false)
  %normalized = shl i64 %value, %shift
  %negative = icmp slt i64 %normalized, 0
  br i1 %negative, label %done, label %error
error:
  call void @fail()
  br label %done
done:
  store i64 %normalized, ptr %out
  ret void
}

define void @high_half_nonzero(i64 %value) {
; CHECK-LABEL: high_half_nonzero:
; CHECK: rldic{{[a-z]*}} [[RESULT:[0-9]+]],
; CHECK: cmpldi {{([0-9]+, )?}}[[RESULT]], 0
  %high = and i64 %value, -4294967296
  %nonzero = icmp ne i64 %high, 0
  br i1 %nonzero, label %done, label %error
error:
  call void @fail()
  br label %done
done:
  ret void
}
